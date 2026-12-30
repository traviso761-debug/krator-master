#!/usr/bin/env python3
"""Consolidated single-lock, shared-cache Godot test-suite runner (godot/tests/suite_runner.gd).

Instead of launching N separate Godot engine processes and paying N GPU-lane queue round-trips,
this runner groups compatible tests into one `tools/harness.py lock` call and executes them
sequentially inside a single Godot process via `res://tests/suite_runner.gd`, sharing:
  - Godot engine startup, script/class cache, and ResourceLoader caches
  - Static in-memory caches (`KMat` decoded textures, `KKit` parsed GLB packs, `KCharFigure`
    bodies/clips/gshapes/garment pieces)
  - Explicit read-only scene fixtures registered with `godot/tests/suite_fixture.gd`

Usage:
    python tools/godot_suite.py --preset nightly-godot
    python tools/godot_suite.py --preset fold-delta --with-lints
    python tools/godot_suite.py --preset skywatch
    python tools/godot_suite.py --preset character --only ground
    python tools/godot_suite.py res://tests/kresult_test.gd res://tests/tags/ktags_test.gd
    python tools/godot_suite.py --preset unit --standalone       # A/B compare vs in-process

Safety guarantees:
  - Every Godot run goes through one `tools/harness.py lock` (unless `--no-lock` when already
    inside a lock).
  - Tests with engine flags (`--fixed-fps 30`, `--fixed-fps 60`, windowed GPU) are bucketed
    separately so their exact engine clock/renderer settings are preserved.
  - Crash recovery: if Godot crashes mid-batch, the runner records the crashing test and
    continues the remaining entries in the bucket.
  - Zero false failures (`--verify-fails`, default on): any test that fails in-process is
    re-checked once in a fresh standalone Godot subprocess inside the same lock to distinguish
    real failures from cross-test static state.
"""
from __future__ import annotations

import argparse
import ast
import glob
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
from typing import Any, Dict, List, Optional, Tuple

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
GODOT_DIR = os.path.join(ROOT, "godot")
TESTS_DIR = os.path.join(GODOT_DIR, "tests")
FOLD_LIST = os.path.join(ROOT, "docs", "archive", "fold-tests-to-repeat-2026-12-29.txt")
TEST_ALL = os.path.join(HERE, "test_all.py")

PRESETS = (
    "nightly-godot",
    "fold-delta",
    "fold-all",
    "unit",
    "character",
    "skywatch",
    "towns",
    "xanadu",
    "biome",
    "arena",
    "kits",
    "export",
)

# Fast repo/Godot Python lints (no retired HTML rebuilds, no Chromium)
FAST_LINTS = [
    ("port lint", [sys.executable, "tools/check_port.py"]),
    ("encoding lint", [sys.executable, "tools/check_encoding.py"]),
    ("gd lambda lint", [sys.executable, "tools/check_gd_lambdas.py"]),
    ("godot vendored core in step", [sys.executable, "godot/tools/sync_core.py", "--check"]),
    ("godot export hygiene", [sys.executable, "tools/check_godot_exports.py"]),
    ("character skin cover", [sys.executable, "godot/tools/godot_native_garments/refresh_base_cover.py", "--check"]),
    ("kit manifest check", [sys.executable, "tools/kit_pack.py", "--check-manifest"]),
]

# Minimum per-test timeouts (seconds) for known multi-minute full-world/scene tests
SLOW_TEST_MIN_TIMEOUT = {
    "arena_host_test.gd": 900.0,
    "megalith_connected_test.gd": 1800.0,
    "skywatch_sim_audit_test.gd": 600.0,
    "skywatch_carts_test.gd": 600.0,
    "skywatch_loads_test.gd": 600.0,
    "xanadu_placed_sites_test.gd": 900.0,
}

# Scene-level CLI switches read directly by loaded scenes (e.g. xanadu_open.gd, skywatch.gd) via
# OS.get_cmdline_user_args(), which is process-global and immutable after engine launch.
SCENE_CLI_SWITCHES = (
    "--drawn", "--soils", "--no-flora", "--no-grass", "--no-life", "--no-desert",
    "--no-crowd", "--no-oh", "--no-twins", "--no-opal", "--no-rocks", "--no-strongbow",
    "--no-villages", "--no-shrines", "--no-se-flora", "--start=",
)


def find_godot() -> str:
    for cand in (
        os.environ.get("GODOT"),
        shutil.which("godot"),
        shutil.which("godot4"),
        r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe",
    ):
        if cand and os.path.isfile(cand):
            return cand
    raise RuntimeError("Godot executable not found; set GODOT env var or pass --godot")


def norm_res_path(p: str) -> str:
    p = p.replace("\\", "/").strip()
    if p.startswith("res://"):
        return p
    if p.startswith("godot/"):
        return "res://" + p[len("godot/"):]
    if p.startswith("tests/"):
        return "res://" + p
    abs_p = os.path.abspath(p)
    if abs_p.lower().startswith(os.path.abspath(GODOT_DIR).lower()):
        rel = os.path.relpath(abs_p, GODOT_DIR).replace("\\", "/")
        return "res://" + rel
    return "res://" + p


def res_to_disk(res_path: str) -> str:
    return os.path.join(GODOT_DIR, res_path.replace("res://", "").replace("/", os.sep))


def make_key(script: str, args: List[str]) -> str:
    short = script.replace("res://", "")
    return short + ("__" + "_".join(args) if args else "")


def inspect_test_header(script: str) -> Dict[str, Any]:
    """Read a test script's header/body for --fixed-fps, GPU requirement, default switches, and isolation."""
    disk = res_to_disk(script)
    info: Dict[str, Any] = {
        "fixed_fps": 0, "headless": True, "isolated": False, "default_args": [], "exists": os.path.isfile(disk),
    }
    if not info["exists"]:
        return info
    txt = open(disk, encoding="utf-8", errors="replace").read()
    head = "\n".join(txt.splitlines()[:30])
    m_fps = re.search(r"--fixed-fps\s+(\d+)", head)
    if m_fps:
        info["fixed_fps"] = int(m_fps.group(1))
    if re.search(r"never\s+headless|needs\s+a?\s*graphics\s+card|GPU,\s+never\s+headless", head, re.I):
        info["headless"] = False
    # Extract required header user switches (e.g. `--drawn --no-flora --no-grass`) when present
    rel = script.replace("res://", "")
    for line in head.splitlines():
        idx = line.find(rel)
        if idx == -1 or "--script" not in line:
            continue
        after = line[idx + len(rel):]
        m_ua = re.search(r"(?:'--'|\"--\"|\s--)\s+(.+)$", after)
        if not m_ua:
            continue
        raw = re.split(r"\s+(?:exits|#|;|\||\[)", m_ua.group(1))[0].strip()
        try:
            toks = shlex.split(raw)
        except ValueError:
            continue
        clean = [
            t for t in toks
            if t.startswith("--")
            and not any(c in t for c in "<>[]|")
            and not t.startswith(("--out=", "--shots="))
        ]
        if clean:
            info["default_args"] = clean
            break
    # Check if script passes `self` to a non-KResult SceneTree-typed helper or does not extend SceneTree/tests
    if not re.search(r'^extends\s+(?:SceneTree|"res://tests/)', txt, re.M):
        info["isolated"] = True
    # Strip KResult `.finish(self)` and `Callable(self, ...)` before checking for raw SceneTree `self` passing
    cleaned = re.sub(r"[A-Za-z0-9_.\(\)]+\.finish\(\s*self\s*\)", "", txt)
    cleaned = re.sub(r"Callable\(\s*self\s*,", "", cleaned)
    if re.search(r"\(\s*self\s*[,)]|:\s*SceneTree\b", cleaned):
        info["isolated"] = True
    # Tests waiting on NavigationServer3D.map_get_iteration_id() against a fresh-process literal (e.g. `< 2`)
    # need a fresh process so earlier nav tests' iteration counts do not trigger premature queries.
    if re.search(r"NavigationServer3D\.map_get_iteration_id\s*\(", txt):
        info["isolated"] = True
    return info


def parse_nightly_godot_tests() -> List[Dict[str, Any]]:
    """Parse GODOT_TESTS list from tools/test_all.py without modifying or executing test_all.py."""
    src = open(TEST_ALL, encoding="utf-8").read()
    tree = ast.parse(src, filename=TEST_ALL)
    entries: List[Dict[str, Any]] = []
    for node in tree.body:
        if isinstance(node, ast.Assign):
            for tgt in node.targets:
                if isinstance(tgt, ast.Name) and tgt.id == "GODOT_TESTS":
                    val = ast.literal_eval(node.value)
                    for item in val:
                        if isinstance(item, str):
                            script, args = item, []
                        else:
                            script, args = item[0], list(item[1:])
                        entries.append(build_entry(script, args))
    return entries


def parse_fold_tests(delta_only: bool = False, include_third_party: bool = False) -> List[Dict[str, Any]]:
    entries: List[Dict[str, Any]] = []
    if not os.path.isfile(FOLD_LIST):
        return entries
    with open(FOLD_LIST, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split("\t")
            if len(parts) < 3:
                continue
            cb, cm, cmd_str = parts[0], parts[1], parts[2]
            if "kyrene_people_test.gd" in cmd_str:
                cmd_str = "--headless --path godot --script res://tests/kyrene_people_test.gd"
            toks = shlex.split(cmd_str)
            script = next((a for a in toks if a.startswith("res://")), "")
            if not script:
                continue
            if not include_third_party and "tests/third_party/" in script:
                continue
            if delta_only:
                # High-signal delta: new tests, cut tests, or worse-than-main failure counts
                keep = cm in ("new", "cut", "-") or cb == "cut"
                if not keep and "/" in cb and "/" in cm:
                    try:
                        bf = int(cb.split("/")[1])
                        mf = int(cm.split("/")[1])
                        if bf > mf:
                            keep = True
                    except ValueError:
                        keep = True
                if not keep:
                    continue
            uargs = toks[toks.index("--") + 1:] if "--" in toks else []
            fixed_fps = 0
            if "--fixed-fps" in toks:
                fixed_fps = int(toks[toks.index("--fixed-fps") + 1])
            headless = "--headless" in toks
            entries.append(build_entry(script, uargs, fixed_fps=fixed_fps, headless=headless,
                                       use_header_defaults=(not uargs),
                                       meta={"cloud_branch": cb, "cloud_main": cm}))
    return entries


def discover_tests(pattern_glob: str, exclude_sub: Tuple[str, ...] = ()) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    for p in sorted(glob.glob(os.path.join(TESTS_DIR, pattern_glob), recursive=True)):
        rel = os.path.relpath(p, GODOT_DIR).replace("\\", "/")
        if any(ex in rel for ex in exclude_sub):
            continue
        out.append(build_entry("res://" + rel, [], use_header_defaults=True))
    return out


def build_entry(script: str, args: List[str], fixed_fps: Optional[int] = None,
                headless: Optional[bool] = None, isolated: Optional[bool] = None,
                timeout_s: float = 300.0, use_header_defaults: bool = False,
                meta: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    script = norm_res_path(script)
    info = inspect_test_header(script)
    eff_args = list(args) if args else (list(info["default_args"]) if use_header_defaults else [])
    base = os.path.basename(script)
    # Full xanadu_open --drawn tests load the sphere without cache in headless (~250-350s)
    min_t = SLOW_TEST_MIN_TIMEOUT.get(base, 900.0 if base.startswith("xanadu_") and "--drawn" in eff_args else 0.0)
    eff_timeout = max(float(timeout_s), min_t)
    # If any user arg is consumed by the loaded scene (OS.get_cmdline_user_args() inside xanadu_open.gd etc.),
    # run standalone inside the same lock so Godot hands the exact process CLI args to the scene.
    scene_needs_cli = any(a == sw or a.startswith(sw) for a in eff_args for sw in SCENE_CLI_SWITCHES)
    eff_isolated = (info["isolated"] or scene_needs_cli) if isolated is None else isolated
    return {
        "key": make_key(script, eff_args),
        "script": script,
        "args": eff_args,
        "fixed_fps": info["fixed_fps"] if fixed_fps is None else fixed_fps,
        "headless": info["headless"] if headless is None else headless,
        "isolated": eff_isolated,
        "timeout_s": eff_timeout,
        "meta": meta or {},
    }


def resolve_preset(name: str, include_third_party: bool = False) -> List[Dict[str, Any]]:
    if name == "nightly-godot":
        return parse_nightly_godot_tests()
    if name == "fold-delta":
        return parse_fold_tests(delta_only=True, include_third_party=include_third_party)
    if name == "fold-all":
        return parse_fold_tests(delta_only=False, include_third_party=include_third_party)
    if name == "character":
        return discover_tests("character/*_test.gd")
    if name == "skywatch":
        return discover_tests("skywatch*_test.gd")
    if name == "arena":
        return discover_tests("arena/*_test.gd")
    if name == "kits":
        return discover_tests("kits/*_test.gd")
    if name == "export":
        return discover_tests("export/*_test.gd")
    if name == "xanadu":
        return (discover_tests("xanadu_*_test.gd", ("sward_pace", "open_perf"))
                + discover_tests("xs_*_test.gd")
                + discover_tests("xa_*_test.gd"))
    if name == "biome":
        return discover_tests("*biome*_test.gd") + discover_tests("wave*_test.gd")
    if name == "towns":
        pats = ("esper*_test.gd", "erewhon*_test.gd", "battered_port*_test.gd",
                "skywatch*_test.gd", "pinnacle_rock*_test.gd", "mavs_refuge*_test.gd",
                "isle_town*_test.gd", "skyroost*_test.gd")
        seen = set()
        out = []
        for pat in pats:
            for e in discover_tests(pat):
                if e["key"] not in seen:
                    seen.add(e["key"])
                    out.append(e)
        return out
    if name == "unit":
        dirs = ("rand", "names", "clock", "fire", "tags", "mask", "atmos", "terrain",
                "water", "door", "anim", "motion", "look", "cells", "occluders", "cook",
                "air", "dress", "audio", "resources", "relief")
        out = [build_entry("res://tests/kresult_test.gd", [])]
        for d in dirs:
            out.extend(discover_tests(f"{d}/*_test.gd", ("river_rapids", "river_widths")))
        return out
    raise ValueError(f"Unknown preset: {name}")


def count_output_checks(text: str) -> Tuple[int, int, List[str]]:
    passed = failed = 0
    fail_lines: List[str] = []
    for line in text.splitlines():
        s = line.strip()
        if re.match(r"^(PASS|OK|ok)\b[:\s\[]", s) or s in ("PASS", "OK") or re.match(r"^\[PASS\]", s):
            passed += 1
        elif re.match(r"^FAIL\b[:\s\[]", s) or s == "FAIL" or re.match(r"^\[FAIL\]", s):
            failed += 1
            if len(fail_lines) < 10:
                fail_lines.append(s[:220])
    return passed, failed, fail_lines


def run_standalone_one(godot: str, entry: Dict[str, Any], log_dir: Optional[str]) -> Dict[str, Any]:
    cmd = [godot]
    if entry["headless"]:
        cmd.append("--headless")
    if entry["fixed_fps"]:
        cmd.extend(["--fixed-fps", str(entry["fixed_fps"])])
    cmd.extend(["--path", "godot", "--script", entry["script"]])
    if entry["args"]:
        cmd.append("--")
        cmd.extend(entry["args"])
    t0 = time.time()
    try:
        p = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           text=True, errors="replace", timeout=entry["timeout_s"])
        rc = p.returncode
        out = p.stdout or ""
        status = "done"
    except subprocess.TimeoutExpired as e:
        rc = 124
        out = (e.stdout.decode("utf-8", "replace") if isinstance(e.stdout, bytes) else (e.stdout or ""))
        status = "timeout"
    elapsed_ms = int((time.time() - t0) * 1000)
    if log_dir:
        safe = re.sub(r"[^A-Za-z0-9._-]+", "_", entry["key"])
        with open(os.path.join(log_dir, f"{safe}.standalone.log"), "w", encoding="utf-8", errors="replace") as lf:
            lf.write(out)
    passed, failed, fail_lines = count_output_checks(out)
    return {
        "key": entry["key"],
        "script": entry["script"],
        "mode": "standalone",
        "rc": rc,
        "elapsed_ms": elapsed_ms,
        "status": status,
        "passed": passed,
        "failed": failed,
        "fail_lines": fail_lines,
    }


def split_suite_output(raw_out: str) -> Dict[str, str]:
    """Split suite_runner.gd stdout into per-test output chunks by SUITE_BEGIN/SUITE_END markers."""
    chunks: Dict[str, str] = {}
    cur_key: Optional[str] = None
    buf: List[str] = []
    for line in raw_out.splitlines():
        mb = re.match(r"^=== SUITE_BEGIN \d+/\d+ (.+) ===$", line)
        if mb:
            if cur_key is not None:
                chunks[cur_key] = "\n".join(buf)
            cur_key = mb.group(1)
            buf = []
            continue
        me = re.match(r"^=== SUITE_END (.+) rc=-?\d+ ms=\d+ status=\S+ ===$", line)
        if me:
            if cur_key is not None:
                chunks[cur_key] = "\n".join(buf)
                cur_key = None
                buf = []
            continue
        if cur_key is not None:
            buf.append(line)
    if cur_key is not None:
        chunks[cur_key] = "\n".join(buf)
    return chunks


def run_inprocess_bucket(godot: str, bucket_entries: List[Dict[str, Any]],
                         headless: bool, fixed_fps: int, log_dir: Optional[str]) -> List[Dict[str, Any]]:
    """Run a bucket of compatible tests inside one Godot process, recovering cleanly from native crashes."""
    results: List[Dict[str, Any]] = []
    pending = list(bucket_entries)
    attempt = 0

    while pending:
        attempt += 1
        with tempfile.TemporaryDirectory(prefix="krator_suite_") as td:
            mpath = os.path.join(td, "manifest.json")
            opath = os.path.join(td, "results.jsonl")
            manifest = {
                "tests": [
                    {"key": e["key"], "script": e["script"], "args": e["args"], "timeout_s": e["timeout_s"]}
                    for e in pending
                ]
            }
            with open(mpath, "w", encoding="utf-8") as mf:
                json.dump(manifest, mf, indent=1)

            cmd = [godot]
            if headless:
                cmd.append("--headless")
            if fixed_fps:
                cmd.extend(["--fixed-fps", str(fixed_fps)])
            cmd.extend([
                "--path", "godot",
                "--script", "res://tests/suite_runner.gd",
                "--",
                f"--manifest={mpath}",
                f"--out={opath}",
            ])

            bucket_timeout = sum(float(e["timeout_s"]) for e in pending) + 120.0
            t0 = time.time()
            raw_lines: List[str] = []
            proc_rc = 0
            p = subprocess.Popen(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors="replace")
            try:
                assert p.stdout is not None
                for line in p.stdout:
                    raw_lines.append(line)
                    s = line.rstrip()
                    if s.startswith("=== SUITE_BEGIN") or s.startswith("=== SUITE_END") or s.startswith("=== SUITE_SUMMARY"):
                        print("  " + s, flush=True)
                proc_rc = p.wait(timeout=max(5.0, bucket_timeout - (time.time() - t0)))
            except subprocess.TimeoutExpired:
                p.kill()
                p.wait()
                proc_rc = 124
            raw_out = "".join(raw_lines)
            elapsed_total = time.time() - t0

            chunks = split_suite_output(raw_out)
            done_records: List[Dict[str, Any]] = []
            if os.path.isfile(opath):
                with open(opath, encoding="utf-8", errors="replace") as of:
                    for ln in of:
                        if ln.strip():
                            try:
                                done_records.append(json.loads(ln))
                            except json.JSONDecodeError:
                                pass

            done_keys = set()
            for rec in done_records:
                k = rec["key"]
                done_keys.add(k)
                txt = chunks.get(k, "")
                if log_dir:
                    safe = re.sub(r"[^A-Za-z0-9._-]+", "_", k)
                    with open(os.path.join(log_dir, f"{safe}.log"), "w", encoding="utf-8", errors="replace") as lf:
                        lf.write(txt)
                passed, failed, fail_lines = count_output_checks(txt)
                rec["mode"] = "in-process"
                rec["passed"] = passed
                rec["failed"] = failed
                rec["fail_lines"] = fail_lines
                results.append(rec)

            remaining = [e for e in pending if e["key"] not in done_keys]
            if not remaining:
                break

            # Godot crashed or exited early during remaining[0]: record crash and resume at remaining[1:]
            crashed = remaining[0]
            txt = chunks.get(crashed["key"], raw_out[-4000:])
            if log_dir:
                safe = re.sub(r"[^A-Za-z0-9._-]+", "_", crashed["key"])
                with open(os.path.join(log_dir, f"{safe}.crash.log"), "w", encoding="utf-8", errors="replace") as lf:
                    lf.write(txt)
            passed, failed, fail_lines = count_output_checks(txt)
            results.append({
                "key": crashed["key"],
                "script": crashed["script"],
                "mode": "in-process",
                "rc": proc_rc if proc_rc != 0 else 1,
                "elapsed_ms": int(elapsed_total * 1000),
                "status": f"crash(rc={proc_rc})",
                "passed": passed,
                "failed": failed,
                "fail_lines": fail_lines,
            })
            print(f"  [suite] Godot exited early (rc={proc_rc}) during {crashed['key']}; resuming {len(remaining) - 1} remaining...", flush=True)
            pending = remaining[1:]

    return results


def run_fast_lints() -> Tuple[int, List[Dict[str, Any]]]:
    out = []
    fails = 0
    print("=== Running fast Python/repo lints ===", flush=True)
    for name, cmd in FAST_LINTS:
        t0 = time.time()
        p = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        dt = time.time() - t0
        ok = p.returncode == 0
        if not ok:
            fails += 1
        tag = "PASS" if ok else f"FAIL(rc={p.returncode})"
        print(f"  {tag:12s} {dt:5.1f}s | {name}", flush=True)
        out.append({"name": name, "rc": p.returncode, "elapsed_s": round(dt, 1), "tail": (p.stdout or "").splitlines()[-8:]})
    return fails, out


def main(argv: Optional[List[str]] = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("scripts", nargs="*", help="Explicit test script path(s) (res://tests/... or godot/tests/...)")
    ap.add_argument("--preset", action="append", choices=PRESETS, default=[], help="Named test preset (repeatable)")
    ap.add_argument("--only", default="", help="Substring filter to include")
    ap.add_argument("--exclude", default="", help="Substring filter to exclude")
    ap.add_argument("--include-third-party", action="store_true", help="Include licensed third_party tests in fold presets")
    ap.add_argument("--standalone", action="store_true", help="Run each test in its own Godot process (still inside one lock)")
    ap.add_argument("--no-verify-fails", action="store_true", help="Do not re-verify in-process failures standalone")
    ap.add_argument("--with-lints", action="store_true", help="Run fast repo/Godot Python lints before Godot tests")
    ap.add_argument("--timeout", type=float, default=300.0, help="Per-test timeout in seconds (default 300)")
    ap.add_argument("--godot", default="", help="Path to Godot 4.7.2 console executable")
    ap.add_argument("--lane", choices=["auto", "arc", "rtx"], default="auto", help="GPU harness lane (default auto)")
    ap.add_argument("--priority", action="store_true", help="Priority queue on RTX lane")
    ap.add_argument("--stall", type=int, default=60, help="Harness stall watchdog minutes (default 60)")
    ap.add_argument("--desc", default="", help="Description for tools/harness.py lock")
    ap.add_argument("--no-lock", action="store_true", help="Skip acquiring harness.py lock (when already inside one)")
    ap.add_argument("--out", default="", help="Write per-test JSONL report to this path")
    ap.add_argument("--log-dir", default="", help="Write per-test logs into this directory")
    ap.add_argument("--list", action="store_true", help="List resolved tests and buckets without running")
    args = ap.parse_args(argv)

    entries: List[Dict[str, Any]] = []
    seen = set()
    for p in args.preset:
        for e in resolve_preset(p, include_third_party=args.include_third_party):
            if e["key"] not in seen:
                seen.add(e["key"])
                base = os.path.basename(e["script"])
                e["timeout_s"] = max(args.timeout, SLOW_TEST_MIN_TIMEOUT.get(base, 0.0))
                entries.append(e)
    for s in args.scripts:
        has_explicit = "::" in s
        if has_explicit:
            sp, raw_a = s.split("::", 1)
            s_args = [x for x in raw_a.split(",") if x]
        else:
            sp, s_args = s, []
        e = build_entry(sp, s_args, timeout_s=args.timeout, use_header_defaults=(not has_explicit))
        if e["key"] not in seen:
            seen.add(e["key"])
            entries.append(e)

    if args.only:
        entries = [e for e in entries if args.only in e["key"]]
    if args.exclude:
        entries = [e for e in entries if args.exclude not in e["key"]]

    if not entries and not args.with_lints:
        ap.error("Specify --preset <name>, explicit test script(s), or --with-lints")

    if args.list:
        print(f"Resolved {len(entries)} test(s):")
        for i, e in enumerate(entries, 1):
            flags = []
            if not e["headless"]:
                flags.append("GPU")
            if e["fixed_fps"]:
                flags.append(f"fps={e['fixed_fps']}")
            if e["isolated"] or args.standalone:
                flags.append("standalone")
            else:
                flags.append("in-process")
            print(f"  {i:3d}. [{', '.join(flags):22s}] {e['key']}")
        return 0

    # Re-exec self inside a single harness.py lock unless --no-lock or already inside a GPU lane lock
    in_lock = bool(os.environ.get("KRATOR_IN_SUITE_LOCK") or os.environ.get("KRATOR_GPU_LOCK_HELD"))
    if entries and not args.no_lock and not in_lock:
        desc = args.desc or f"godot_suite: {','.join(args.preset) or f'{len(entries)} tests'} ({len(entries)} tests)"
        lock_cmd = [
            sys.executable, os.path.join(HERE, "harness.py"), "lock",
            "--lane", args.lane,
            "--stall", str(args.stall),
            "--desc", desc,
        ]
        if args.priority:
            lock_cmd.append("--priority")
        lock_cmd.append("--")
        lock_cmd.extend([sys.executable, os.path.abspath(__file__), "--no-lock"] + (sys.argv[1:] if argv is None else list(argv)))
        env = dict(os.environ)
        env["KRATOR_IN_SUITE_LOCK"] = "1"
        return subprocess.run(lock_cmd, cwd=ROOT, env=env).returncode

    t_all = time.time()
    lint_fails = 0
    if args.with_lints:
        lint_fails, _ = run_fast_lints()

    if not entries:
        return 1 if lint_fails else 0

    godot = args.godot or find_godot()
    log_dir = os.path.abspath(args.log_dir) if args.log_dir else None
    if log_dir:
        os.makedirs(log_dir, exist_ok=True)

    # Partition into standalone vs in-process buckets grouped by (headless, fixed_fps)
    standalone_list: List[Dict[str, Any]] = []
    buckets: Dict[Tuple[bool, int], List[Dict[str, Any]]] = {}
    for e in entries:
        if args.standalone or e["isolated"]:
            standalone_list.append(e)
        else:
            bk = (bool(e["headless"]), int(e["fixed_fps"]))
            buckets.setdefault(bk, []).append(e)

    print(f"=== godot_suite: {len(entries)} tests ({sum(len(v) for v in buckets.values())} in-process across {len(buckets)} bucket(s), {len(standalone_list)} standalone) ===", flush=True)

    by_key: Dict[str, Dict[str, Any]] = {e["key"]: e for e in entries}
    all_results: List[Dict[str, Any]] = []

    for (headless, fixed_fps), blist in buckets.items():
        tag = f"headless={headless} fixed_fps={fixed_fps}"
        print(f"\n--- In-process bucket ({len(blist)} tests, {tag}) ---", flush=True)
        res = run_inprocess_bucket(godot, blist, headless=headless, fixed_fps=fixed_fps, log_dir=log_dir)
        for r in res:
            rc = r["rc"]
            st = "PASS" if rc == 0 else ("COULDN'T" if rc == 77 else f"FAIL(rc={rc})")
            print(f"  {st:12s} {r['passed']:4d}/{r['failed']:<3d} {r['elapsed_ms']/1000:6.2f}s [in-proc] | {r['key']}", flush=True)
        all_results.extend(res)

    if standalone_list:
        print(f"\n--- Standalone tests ({len(standalone_list)} tests, same lock) ---", flush=True)
        for e in standalone_list:
            r = run_standalone_one(godot, e, log_dir)
            rc = r["rc"]
            st = "PASS" if rc == 0 else ("COULDN'T" if rc == 77 else f"FAIL(rc={rc})")
            print(f"  {st:12s} {r['passed']:4d}/{r['failed']:<3d} {r['elapsed_ms']/1000:6.2f}s [solo]    | {r['key']}", flush=True)
            all_results.append(r)

    # Auto-verify any in-process failures standalone so cross-test state never causes a false fail
    if not args.no_verify_fails and not args.standalone:
        to_verify = [r for r in all_results if r["mode"] == "in-process" and r["rc"] not in (0, 77)]
        if to_verify:
            print(f"\n--- Re-verifying {len(to_verify)} in-process failure(s) standalone ---", flush=True)
            for r in to_verify:
                e = by_key[r["key"]]
                solo = run_standalone_one(godot, e, log_dir)
                r["standalone_rc"] = solo["rc"]
                r["standalone_ms"] = solo["elapsed_ms"]
                if solo["rc"] == 0:
                    print(f"  ISOLATION-ONLY (passed standalone in {solo['elapsed_ms']/1000:.2f}s) | {r['key']}", flush=True)
                    r["rc"] = 0
                    r["status"] = "pass_after_isolation"
                    r["passed"] = solo["passed"]
                    r["failed"] = solo["failed"]
                    r["fail_lines"] = []
                else:
                    print(f"  CONFIRMED FAIL (rc={solo['rc']}, {solo['passed']}/{solo['failed']} in {solo['elapsed_ms']/1000:.2f}s) | {r['key']}", flush=True)
                    r["rc"] = solo["rc"]
                    r["passed"] = solo["passed"]
                    r["failed"] = solo["failed"]
                    r["fail_lines"] = solo["fail_lines"]

    if args.out:
        os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
        with open(args.out, "w", encoding="utf-8") as of:
            for r in all_results:
                of.write(json.dumps(r) + "\n")

    n_pass = sum(1 for r in all_results if r["rc"] == 0)
    n_couldnt = sum(1 for r in all_results if r["rc"] == 77)
    n_fail = sum(1 for r in all_results if r["rc"] not in (0, 77))
    dt = time.time() - t_all
    print(f"\n=== godot_suite DONE in {dt:.1f}s: {n_pass} PASS, {n_fail} FAIL, {n_couldnt} COULDN'T CHECK (lint_fails={lint_fails}) ===", flush=True)
    if n_fail:
        print("Failures:", flush=True)
        for r in all_results:
            if r["rc"] not in (0, 77):
                print(f"  - {r['key']} (rc={r['rc']}, {r['passed']}/{r['failed']})", flush=True)
                for fl in r.get("fail_lines", [])[:3]:
                    print(f"      {fl}", flush=True)
    if n_fail or lint_fails:
        return 1
    return 77 if n_couldnt else 0


if __name__ == "__main__":
    sys.exit(main())
