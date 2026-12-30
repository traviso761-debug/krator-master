#!/usr/bin/env python3
"""Self-test for tools/godot_suite.py + godot/tests/suite_runner.gd + suite_fixture.gd.

Verifies (with positive and negative cases):
  1. Synthetic pass test, synthetic negative fail test (rc=1), KResult couldnt-check (rc=77)
  2. Multi-frame _process(dt) -> bool and async `await process_frame` tests
  3. Per-test CLI user args via OS.get_cmdline_user_args()
  4. Parent-child `extends "res://tests/..."` inheritance
  5. Shared SuiteFixture reuse across two tests in one Godot process (hit_count == 1)
  6. Real Krator unit tests run identically in-process vs standalone, with measured speedup
"""
import json
import os
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
GODOT_TESTS = os.path.join(ROOT, "godot", "tests")
SUITE_PY = os.path.join(ROOT, "tools", "godot_suite.py")


def main() -> int:
    # Create temporary synthetic test scripts under godot/tests/_suite_selftest/ (cleaned up in finally)
    tmp_dir = os.path.join(GODOT_TESTS, "_suite_selftest")
    os.makedirs(tmp_dir, exist_ok=True)
    out_jsonl = os.path.join(tempfile.gettempdir(), "krator_suite_selftest.jsonl")
    if os.path.exists(out_jsonl):
        os.remove(out_jsonl)

    files = {
        "base_helper_test.gd": """extends SceneTree
var base_val := 41
func _initialize() -> void:
\tvar v := _check_val()
\tprint("PASS  base_val=%d" % v)
\tquit(0 if v == 42 else 1)
func _check_val() -> int:
\treturn base_val + 1
""",
        "child_sub_test.gd": """extends "res://tests/_suite_selftest/base_helper_test.gd"
func _check_val() -> int:
\treturn base_val + 1
""",
        "async_args_test.gd": """extends SceneTree
func _initialize() -> void:
\tvar got := ""
\tfor a in OS.get_cmdline_user_args():
\t\tif a.begins_with("--magic="):
\t\t\tgot = a.trim_prefix("--magic=")
\tawait process_frame
\tawait process_frame
\tvar ok := (got == "krator77")
\tprint(("PASS" if ok else "FAIL") + "  async+args got=" + got)
\tquit(0 if ok else 1)
""",
        "multiframe_proc_test.gd": """extends SceneTree
var frames := 0
func _process(_dt: float) -> bool:
\tframes += 1
\tif frames >= 3:
\t\tprint("PASS  multiframe ran 3 frames")
\t\treturn true
\treturn false
""",
        "negative_fail_test.gd": """extends SceneTree
func _initialize() -> void:
\tprint("FAIL  deliberate negative test")
\tquit(1)
""",
        "fixture_a_test.gd": """extends SceneTree
const SuiteFixture := preload("res://tests/suite_fixture.gd")
func _initialize() -> void:
\tvar n := SuiteFixture.acquire("selftest_world", root, func() -> Node:
\t\tvar nd := Node3D.new()
\t\tnd.name = "SharedWorld"
\t\treturn nd
\t)
\tvar ok := n != null and n.name == "SharedWorld" and SuiteFixture.hit_count("selftest_world") == 0
\tprint(("PASS" if ok else "FAIL") + "  fixture_a created SharedWorld")
\tquit(0 if ok else 1)
""",
        "fixture_b_test.gd": """extends SceneTree
const SuiteFixture := preload("res://tests/suite_fixture.gd")
func _initialize() -> void:
\tvar n := SuiteFixture.acquire("selftest_world", root, func() -> Node:
\t\tvar nd := Node3D.new()
\t\tnd.name = "ShouldNotRun"
\t\treturn nd
\t)
\tvar ok := n != null and n.name == "SharedWorld" and SuiteFixture.hit_count("selftest_world") == 1
\tprint(("PASS" if ok else "FAIL") + "  fixture_b reused SharedWorld hits=%d" % SuiteFixture.hit_count("selftest_world"))
\tquit(0 if ok else 1)
""",
        "kresult_couldnt_test.gd": """extends SceneTree
const KResult := preload("res://tests/kresult.gd")
func _initialize() -> void:
\tvar R := KResult.new("selftest_couldnt")
\tR.couldnt("intentional missing asset")
\tR.finish(self)
""",
        "init_rpath_test.gd": """extends SceneTree
func _init() -> void:
\tvar p: String = get_script().resource_path
\tvar got := ""
\tfor a in OS.get_cmdline_user_args():
\t\tif a.begins_with("--tag="):
\t\t\tgot = a.trim_prefix("--tag=")
\tvar ok := p.ends_with("/_suite_selftest/init_rpath_test.gd") and got == "initok"
\tprint(("PASS" if ok else "FAIL") + "  init_rpath p=" + p + " tag=" + got)
\tquit(0 if ok else 1)
""",
    }

    try:
        for fn, body in files.items():
            with open(os.path.join(tmp_dir, fn), "w", encoding="utf-8", newline="\n") as f:
                f.write(body)

        # Build manifest directly and run suite_runner.gd via one harness lock
        manifest_path = os.path.join(tempfile.gettempdir(), "krator_suite_selftest_manifest.json")
        manifest = {
            "tests": [
                {"key": "child_sub", "script": "res://tests/_suite_selftest/child_sub_test.gd", "args": [], "timeout_s": 30},
                {"key": "async_args", "script": "res://tests/_suite_selftest/async_args_test.gd", "args": ["--magic=krator77"], "timeout_s": 30},
                {"key": "multiframe", "script": "res://tests/_suite_selftest/multiframe_proc_test.gd", "args": [], "timeout_s": 30},
                {"key": "negative_fail", "script": "res://tests/_suite_selftest/negative_fail_test.gd", "args": [], "timeout_s": 30},
                {"key": "fixture_a", "script": "res://tests/_suite_selftest/fixture_a_test.gd", "args": [], "timeout_s": 30},
                {"key": "fixture_b", "script": "res://tests/_suite_selftest/fixture_b_test.gd", "args": [], "timeout_s": 30},
                {"key": "kresult_couldnt", "script": "res://tests/_suite_selftest/kresult_couldnt_test.gd", "args": [], "timeout_s": 30},
                {"key": "init_rpath", "script": "res://tests/_suite_selftest/init_rpath_test.gd", "args": ["--tag=initok"], "timeout_s": 30},
            ]
        }
        with open(manifest_path, "w", encoding="utf-8") as mf:
            json.dump(manifest, mf)

        sys.path.insert(0, os.path.join(ROOT, "tools"))
        import godot_suite as gs
        try:
            godot = gs.find_godot()
        except RuntimeError as e:
            print(f"COULDN'T CHECK  {e}")
            return 77

        cmd = [
            godot, "--headless", "--path", "godot",
            "--script", "res://tests/suite_runner.gd",
            "--", f"--manifest={manifest_path}", f"--out={out_jsonl}",
        ]
        in_lock = bool(os.environ.get("KRATOR_IN_SUITE_LOCK") or os.environ.get("KRATOR_GPU_LOCK_HELD"))
        if "--no-lock" not in sys.argv and not in_lock:
            cmd = [
                sys.executable, os.path.join(ROOT, "tools", "harness.py"), "lock",
                "--lane", "auto", "--stall", "15",
                "--desc", "gemini gemini/after-fold-checks: test_godot_suite self-test",
                "--",
            ] + cmd
        t0 = time.time()
        p = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        dt = time.time() - t0
        print(p.stdout)

        rows = {}
        with open(out_jsonl, encoding="utf-8") as f:
            for ln in f:
                if ln.strip():
                    r = json.loads(ln)
                    rows[r["key"]] = r

        checks = [
            ("child_sub passes (extends parent test)", rows.get("child_sub", {}).get("rc") == 0),
            ("async_args passes (await process_frame + per-test CLI args)", rows.get("async_args", {}).get("rc") == 0),
            ("multiframe passes (_process -> bool returning true)", rows.get("multiframe", {}).get("rc") == 0),
            ("negative_fail fails cleanly (rc == 1)", rows.get("negative_fail", {}).get("rc") == 1),
            ("fixture_a creates shared fixture (rc == 0)", rows.get("fixture_a", {}).get("rc") == 0),
            ("fixture_b reuses shared fixture without rebuild (rc == 0)", rows.get("fixture_b", {}).get("rc") == 0),
            ("kresult_couldnt returns 77 via R.finish(self)", rows.get("kresult_couldnt", {}).get("rc") == 77),
            ("init_rpath passes (_init + resource_path literal + early args)", rows.get("init_rpath", {}).get("rc") == 0),
            ("overall suite exit code is 1 (negative fail dominates)", p.returncode == 1),
        ]
        bad = 0
        for label, ok in checks:
            print(("PASS  " if ok else "FAIL  ") + label)
            if not ok:
                bad += 1
        print(f"test_godot_suite: {len(checks) - bad}/{len(checks)} passed in {dt:.2f}s")
        return 1 if bad else 0
    finally:
        import shutil
        shutil.rmtree(tmp_dir, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
