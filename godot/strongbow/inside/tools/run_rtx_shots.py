import json
import os
import subprocess
import sys

GODOT = r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe"
REPO = r"C:\Users\travi\Documents\krator-gemini-strongbow"
GODOT_DIR = os.path.join(REPO, "godot")

BEFORE_DIR = r"C:\Users\travi\.gemini\antigravity\brain\936f6cea-deef-4f9b-90d3-d22926dc445d\scratch\strongbow_before"
PASS1_DIR = r"C:\Users\travi\.gemini\antigravity\brain\936f6cea-deef-4f9b-90d3-d22926dc445d\scratch\strongbow_pass1"
PASS2_DIR = r"C:\Users\travi\.gemini\antigravity\brain\936f6cea-deef-4f9b-90d3-d22926dc445d\scratch\strongbow_pass2"
PASS3_DIR = r"C:\Users\travi\.gemini\antigravity\brain\936f6cea-deef-4f9b-90d3-d22926dc445d\scratch\strongbow_pass3"
RUINS_DIR = r"C:\Users\travi\.gemini\antigravity\brain\5061078d-0f2e-4f42-9757-8eb80574fc00\scratch\strongbow_ruins"
os.makedirs(BEFORE_DIR, exist_ok=True)
os.makedirs(PASS1_DIR, exist_ok=True)
os.makedirs(PASS2_DIR, exist_ok=True)
os.makedirs(PASS3_DIR, exist_ok=True)
os.makedirs(RUINS_DIR, exist_ok=True)

env = os.environ.copy()
env["KRATOR_COOK"] = "0"
env["KRATOR_SHADOW_MESH"] = "0"

mode = sys.argv[1] if len(sys.argv) > 1 else "all"
rc_all = 0

if mode in ("all", "before"):
    print("\n=== STEP 0 BEFORE SHOTS (stand_in_cliff.tscn --legacy-strongbow-rooms) ===", flush=True)
    cmd_before = [
        GODOT, "--rendering-driver", "vulkan", "--audio-driver", "Dummy",
        "--path", GODOT_DIR, "res://strongbow/tools/stand_in_cliff.tscn", "--",
        "--far-houses", "--legacy-strongbow-rooms",
        "--views=res://strongbow/tools/views_today.json",
        f"--out={BEFORE_DIR}",
        "--only=01_lobby_in,05_lobby_night,17_T3_12_garden,17_T3_4_garden,18_T3_12_room,18_T3_4_room,21_terminus_in,23_terminus_break,26_stair_foot",
    ]
    try:
        r = subprocess.run(cmd_before, cwd=REPO, env=env, timeout=240)
        rc_b = r.returncode
    except subprocess.TimeoutExpired:
        print("BEFORE TIMEOUT after 240s!", flush=True)
        rc_b = 124
    print(f"BEFORE_RC={rc_b}", flush=True)
    if rc_b != 0:
        rc_all = rc_b

if mode in ("all", "pass1", "pass1_and_perf", "pass2", "pass2_and_perf", "pass3", "pass3_and_perf", "ruins"):
    is_ruins = mode == "ruins"
    is_p3 = mode in ("pass3", "pass3_and_perf")
    is_p2 = mode in ("pass2", "pass2_and_perf")
    out_dir = RUINS_DIR if is_ruins else (PASS3_DIR if is_p3 else (PASS2_DIR if is_p2 else PASS1_DIR))
    tag = "RUINS" if is_ruins else ("PASS 3" if is_p3 else ("PASS 2" if is_p2 else "PASS 1"))
    views_name = "views_ruins.json" if is_ruins else "views.json"
    print(f"\n=== {tag} AFTER + DAY/DUSK/NIGHT SHOTS (strongbow_inside.tscn) ===", flush=True)
    with open(os.path.join(GODOT_DIR, "strongbow", "inside", views_name), "r", encoding="utf-8") as f:
        views = json.load(f)
    only_arg = [a.split("=", 1)[1] for a in sys.argv[2:] if a.startswith("--only=")]
    if only_arg:
        prefixes = [p.strip() for p in only_arg[0].split(",") if p.strip()]
        views = [v for v in views if any(os.path.basename(v["out"]).startswith(p) for p in prefixes)]
    for v in views:
        v["out"] = os.path.join(out_dir, os.path.basename(v["out"]))
    batch_path = os.path.join(out_dir, "_batch_shots.json")
    with open(batch_path, "w", encoding="utf-8") as f:
        json.dump(views, f, indent=2)
    cmd_p1 = [
        GODOT, "--rendering-driver", "vulkan", "--audio-driver", "Dummy",
        "--path", GODOT_DIR, "res://strongbow_inside.tscn", "--",
        f"--shot-batch={batch_path}",
    ]
    try:
        r = subprocess.run(cmd_p1, cwd=REPO, env=env, timeout=300)
        rc_p1 = r.returncode
    except subprocess.TimeoutExpired:
        print(f"{tag} TIMEOUT after 300s!", flush=True)
        rc_p1 = 124
    print(f"{tag}_RC={rc_p1}", flush=True)
    if rc_p1 != 0:
        rc_all = rc_p1

if mode in ("all", "perf", "pass1_and_perf", "pass2_and_perf", "pass3_and_perf"):
    print("\n=== RTX 5060 REAL FPS / DRAW CALLS / VRAM PROBE ===", flush=True)
    cmd_perf = [
        GODOT, "--rendering-driver", "vulkan", "--audio-driver", "Dummy",
        "--path", GODOT_DIR, "--script", "res://strongbow/inside/tools/perf_probe.gd",
    ]
    try:
        r = subprocess.run(cmd_perf, cwd=REPO, env=env, timeout=180)
        rc_pf = r.returncode
    except subprocess.TimeoutExpired:
        print("PERF TIMEOUT after 180s!", flush=True)
        rc_pf = 124
    print(f"PERF_RC={rc_pf}", flush=True)
    if rc_pf != 0:
        rc_all = rc_pf

sys.exit(rc_all)
