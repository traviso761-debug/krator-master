import os
import subprocess
import sys

GODOT = r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe"
REPO = r"C:\Users\travi\Documents\krator-gemini-strongbow"
GODOT_DIR = os.path.join(REPO, "godot")
SRC_ROOT = r"C:\Users\travi\Documents\krator-godot-exe\godot\data"

JUNCTIONS = [
    (os.path.join(GODOT_DIR, "data", "xanadu-drawn"), os.path.join(SRC_ROOT, "xanadu-drawn")),
    (os.path.join(GODOT_DIR, "data", "kits"), os.path.join(SRC_ROOT, "kits")),
]


def make_junctions():
    created = []
    for dst, src in JUNCTIONS:
        if os.path.exists(dst):
            print(f"[junction] already exists (leaving untouched): {dst}", flush=True)
            continue
        if not os.path.isdir(src):
            raise RuntimeError(f"Missing junction source: {src}")
        r = subprocess.run(["cmd", "/c", "mklink", "/J", dst, src], capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"mklink failed for {dst}: {r.stdout} {r.stderr}")
        created.append(dst)
        print(f"[junction] created: {dst} -> {src}", flush=True)
    return created


def remove_junctions(created):
    for dst in created:
        if os.path.exists(dst):
            r = subprocess.run(["cmd", "/c", "rmdir", dst], capture_output=True, text=True)
            print(f"[junction] removed ({r.returncode}): {dst}", flush=True)
        if os.path.exists(dst):
            print(f"[junction] WARNING: still exists: {dst}", flush=True)


def run_step(title, cmd, limit_s, env):
    print(f"\n==================== {title} ====================", flush=True)
    try:
        res = subprocess.run(cmd, cwd=REPO, env=env, timeout=limit_s)
        rc = res.returncode
    except subprocess.TimeoutExpired:
        print(f"[{title}] TIMEOUT after {limit_s}s!", flush=True)
        rc = 124
    print(f"[{title}] EXIT={rc}", flush=True)
    return rc


def main():
    fast = "--fast-parity" in sys.argv
    env = os.environ.copy()
    env["KRATOR_COOK"] = "0"
    env["CD_TEX"] = "8"
    failed = []
    created = []
    try:
        if fast:
            for title, script in [
                ("Step 4/6 Full Interior Test", "res://tests/strongbow_inside_test.gd"),
                ("Step 5 Turned Mount Test", "res://tests/strongbow_mount_test.gd"),
            ]:
                rc = run_step(title, [GODOT, "--headless", "--quit-after", "30", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", script], 120, env)
                if rc != 0:
                    failed.append((title, rc))
        else:
            rc_h = run_step("All 5 Standalone Headless Checks", [sys.executable, os.path.join(GODOT_DIR, "strongbow", "inside", "tools", "run_all_headless.py")], 420, env)
            if rc_h != 0:
                failed.append(("All 5 Standalone Headless Checks", rc_h))

        # Mount temporary junctions for real open-world xanadu_strongbow_test.gd
        created = make_junctions()
        rc_ow_new = run_step(
            "Open-World xanadu_strongbow_test (New Strongbow GrandInterior Default)",
            [GODOT, "--headless", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://tests/xanadu_strongbow_test.gd", "--", "--drawn", "--no-grass", "--no-flora"],
            360,
            env,
        )
        if rc_ow_new != 0:
            failed.append(("Open-World xanadu_strongbow_test (New Default)", rc_ow_new))

        if not fast:
            rc_ow_leg = run_step(
                "Open-World xanadu_strongbow_test (--legacy-strongbow-rooms Parity)",
                [GODOT, "--headless", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://tests/xanadu_strongbow_test.gd", "--", "--drawn", "--no-grass", "--no-flora", "--legacy-strongbow-rooms"],
                360,
                env,
            )
            if rc_ow_leg != 0:
                failed.append(("Open-World xanadu_strongbow_test (Legacy Parity)", rc_ow_leg))
    finally:
        remove_junctions(created)

    print("\n==================== FINAL REGRESSION SUMMARY ====================", flush=True)
    if not failed:
        print("ALL STANDALONE + OPEN-WORLD REGRESSION CHECKS PASSED!", flush=True)
        sys.exit(0)
    for t, rc in failed:
        print(f"FAILED: {t} (exit {rc})", flush=True)
    sys.exit(1)


if __name__ == "__main__":
    main()
