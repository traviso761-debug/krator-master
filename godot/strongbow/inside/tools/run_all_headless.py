import os
import subprocess
import sys

GODOT = r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe"
REPO = r"C:\Users\travi\Documents\krator-gemini-strongbow"
GODOT_DIR = os.path.join(REPO, "godot")

TESTS = [
    ("Step 3 Plan & Delve Audit", 60, [GODOT, "--headless", "--quit", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://strongbow/inside/tools/audit_plan.gd"]),
    ("Step 4/6 Full Interior Test", 120, [GODOT, "--headless", "--quit-after", "30", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://tests/strongbow_inside_test.gd"]),
    ("Step 5 Turned Mount Test", 90, [GODOT, "--headless", "--quit", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://tests/strongbow_mount_test.gd"]),
    ("Step 7 Resident Sim 25-Rule Town Audit", 150, [GODOT, "--headless", "--quit-after", "120", "--audio-driver", "Dummy", "--path", GODOT_DIR, "--script", "res://tests/sim/town_audit.gd", "--", "--town=strongbow", "--days=2", "--no-crowd", "--zones=none"]),
    ("Step 0 Stand-in Cliff Map Cross-Check", 150, [GODOT, "--headless", "--audio-driver", "Dummy", "--path", GODOT_DIR, "res://strongbow/tools/stand_in_cliff.tscn", "--", "--far-houses", "--legacy-strongbow-rooms", "--map=-75,45,10,125,233,10;-65,55,-5,115,207,10"]),
]

env = os.environ.copy()
env["KRATOR_COOK"] = "0"
failed = []

for title, limit_s, cmd in TESTS:
    print(f"\n==================== {title} ====================", flush=True)
    try:
        res = subprocess.run(cmd, cwd=REPO, env=env, timeout=limit_s)
        rc = res.returncode
    except subprocess.TimeoutExpired:
        print(f"[{title}] TIMEOUT after {limit_s}s!", flush=True)
        rc = 124
    print(f"[{title}] EXIT={rc}", flush=True)
    if rc != 0:
        failed.append((title, rc))

print("\n==================== SUMMARY ====================", flush=True)
if not failed:
    print("ALL HEADLESS STRONGBOW CHECKS PASSED (5/5)", flush=True)
    sys.exit(0)
else:
    for t, rc in failed:
        print(f"FAILED: {t} (exit {rc})", flush=True)
    sys.exit(1)
