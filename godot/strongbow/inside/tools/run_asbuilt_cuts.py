#!/usr/bin/env python3
"""Runs Strongbow's real Godot as-built geometry dump (sanctum/tools/dump_tris.gd + dump_plan.gd)
and renders bird's-eye per-level orthographic cut screenshots + vertical cut sections via sanctum.gd's
built-in "cut" camera on RTX 5060.

Usage (always invoke under tools/harness.py lock!):
  Headless dump (--lane auto):
    python godot/strongbow/inside/tools/run_asbuilt_cuts.py dump
  RTX bird's-eye & section cuts (--priority --lane rtx):
    python godot/strongbow/inside/tools/run_asbuilt_cuts.py cuts
"""
import json
import os
import subprocess
import sys

GODOT = r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe"
REPO = r"C:\Users\travi\Documents\krator-gemini-strongbow"
GODOT_DIR = os.path.join(REPO, "godot")
OUT_ROOT = r"C:\Users\travi\.gemini\antigravity\brain\5061078d-0f2e-4f42-9757-8eb80574fc00\scratch\strongbow_asbuilt"
DUMP_DIR = os.path.join(OUT_ROOT, "dump")
CUTS_DIR = os.path.join(OUT_ROOT, "cuts")

os.makedirs(DUMP_DIR, exist_ok=True)
os.makedirs(CUTS_DIR, exist_ok=True)

# Exact bird's-eye per-level cut definitions (shared with asbuilt_overlays.py for sub-pixel registration!)
SQUARE_CUTS = [
    {
        "id": "L1_t3_upper_ring",
        "title": "Level 1 · Terrace Three Upper Ring & Gutted Ruin Arc",
        "sub": "y_floor = 0.0 m (cut at +2.35 m) · Rare Devisers Guildhouse (wedges 0–17), Sunken Garden (-3.18 m), & Gutted Ruin Arc (18–24)",
        "zone": "t3", "show": ["t3"], "cut": "plan", "hour": 9.5,
        "c": [0.0, 2.35, 2.0], "y_floor": 0.0, "y_cut": 1.35,
        "size": 104.0, "deep": 6.6, "bright": 1.05, "cut_amb": 0.36, "cut_dir": 0.52,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L2_t3_lower_storey",
        "title": "Level 2 · Terrace Three Lower Storey & Sunken Garden",
        "sub": "y_floor = -3.18 m (cut at -0.85 m, below upper ring slab) · Store, Archive, Members' Hall, Strongroom Hatch, Dormitory & Garden",
        "zone": "t3", "show": ["t3"], "cut": "plan", "hour": 10.0,
        "c": [0.0, -0.85, 21.0], "y_floor": -3.18, "y_cut": -1.83,
        "size": 68.0, "deep": 3.5, "bright": 1.15, "cut_amb": 0.44, "cut_dir": 0.56,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L3_t3_cellar_and_bridge",
        "title": "Level 3 · Devisers' Cellar & Burned Run Upper Bridge",
        "sub": "y_floor = -5.90 m (cut at -3.90 m) · Strongroom Breach -> LastLamp_Cellar -> 14 m Chasm Plank Bridge -> Intact White Stack",
        "zone": "burned", "show": ["t3", "burned"], "cut": "plan", "hour": 10.0,
        "c": [0.0, -3.90, 11.0], "y_floor": -5.90, "y_cut": -4.55,
        "size": 60.0, "deep": 16.5, "bright": 1.22, "cut_amb": 0.48, "cut_dir": 0.58,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L4_burned_upper_drum40",
        "title": "Level 4 · Burned Run (Delve #6) — Upper Drum 4.0 Ash Floor",
        "sub": "y_floor = -19.79 m (cut at -17.30 m) · Intact White Stack Base, Burnt Hinge Mounds in Ash, Burst Bean Sack & Rope Hole",
        "zone": "burned", "show": ["burned"], "cut": "plan", "hour": 10.0,
        "c": [0.0, -17.30, 0.0], "y_floor": -19.79, "y_cut": -18.44,
        "size": 56.0, "deep": 3.6, "bright": 1.25, "cut_amb": 0.56, "cut_dir": 0.66,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L5_burned_lower_drum41",
        "title": "Level 5 · Burned Run (Delve #6) — Lower Drum 4.1 Hazard Loop",
        "sub": "y_floor = -38.47 m (cut at -35.60 m) · Hearth Rope Landing -> 95 kg Crust Span (2.5 m Ash Pit) -> CO2 Stale Gallery -> Refuge Vault -> 240 kg Stone Rib Return",
        "zone": "burned", "show": ["burned"], "cut": "plan", "hour": 10.0,
        "c": [0.0, -35.60, 0.0], "y_floor": -38.47, "y_cut": -37.12,
        "size": 56.0, "deep": 6.2, "bright": 1.28, "cut_amb": 0.58, "cut_dir": 0.68,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L6_lobby_bazaar_ground",
        "title": "Level 6A · Grand Lobby Bazaar — Ground Floor (83 m Rotunda)",
        "sub": "y_floor = 0.0 m (cut at +4.95 m, below First Gallery) · Pale Core, Electric Avenue, 6 Shops, 10 Stalls, King's Rope & Great Stair Foot",
        "zone": "lobby", "show": ["lobby"], "cut": "plan", "hour": 15.5,
        "c": [0.0, 4.95, 2.0], "y_floor": 0.0, "y_cut": 1.35,
        "size": 94.0, "deep": 6.2, "bright": 1.05, "cut_amb": 0.34, "cut_dir": 0.50,
        "w": 1440, "h": 1440, "wait": 12,
    },
    {
        "id": "L6b_lobby_first_gallery",
        "title": "Level 6B · Grand Lobby — First Gallery Mezzanine & Stair Gap",
        "sub": "y_floor = +6.23 m (cut at +10.15 m) · Broken Great Stair + 2.1 m Air Gap + Cedar Ladder, Rare Devisers' Window & Board of Pictures",
        "zone": "lobby", "show": ["lobby"], "cut": "plan", "hour": 15.5,
        "c": [0.0, 10.15, 2.0], "y_floor": 6.23, "y_cut": 7.58,
        "size": 94.0, "deep": 11.5, "bright": 1.05, "cut_amb": 0.34, "cut_dir": 0.50,
        "w": 1440, "h": 1440, "wait": 12,
    },
]

TALL_CUTS = [
    {
        "id": "L7_terminus_and_crushed_end",
        "title": "Level 7 · Terminus Hall & Crushed-End Delve #1",
        "sub": "y_floor = 0.0 m (cut at +3.35 m) · Three Travertine Platforms, Twin Railbeds, LastLamp_Terminus -> Fallen Hull -> 130 kg Shifting Ribs vs Bypass -> Carters' Carriage",
        "zone": "terminus", "show": ["terminus"], "cut": "plan", "hour": 15.5,
        "c": [-66.0, 3.35, 0.0], "y_floor": 0.0, "y_cut": 1.35,
        "size": 140.0, "deep": 6.8, "bright": 1.18, "cut_amb": 0.50, "cut_dir": 0.62,
        "w": 1080, "h": 1920, "wait": 12, "rotate_cw": True,
    },
]

WIDE_SECTIONS = [
    {
        "id": "S1_burned_run_section",
        "title": "Section A · Vertical Cut Through T3 Guildhouse & Burned Run (Drums 4.0 & 4.1)",
        "sub": "Longitudinal section along x = 0 looking North (-X): Hall Dome (+9.6 m) -> Lower Members' Hall (-3.18 m) -> Cellar (-5.90 m) -> White Stack -> Drum 4.0 (-19.79 m) -> Drum 4.1 (-38.47 m)",
        "zone": "burned", "show": ["t3", "burned"], "cut": "long", "hour": 9.5,
        "c": [0.0, -16.5, 16.0], "y_floor": -38.47, "y_cut": 0.0,
        "size": 58.0, "deep": 44.0, "bright": 1.18, "cut_amb": 0.48, "cut_dir": 0.58,
        "w": 1920, "h": 1080, "wait": 12,
    },
    {
        "id": "S2_terminus_crushed_section",
        "title": "Section B · Vertical Cut Through Terminus Last Lamp & Crushed-End Delve #1",
        "sub": "Cross section along z = 0.2 m looking North (-Z): Standing Hall (-66..-79.7 m) -> LastLamp Bulkhead -> Fallen Hull Slanted Ribs -> 130 kg Shifting Ribs & 2.6 m Pit -> Pinned Carters' Carriage",
        "zone": "terminus", "show": ["terminus"], "cut": "cross", "hour": 15.5,
        "c": [-99.0, 3.0, 0.2], "y_floor": 0.0, "y_cut": 0.2,
        "size": 40.0, "deep": 24.0, "bright": 1.22, "cut_amb": 0.52, "cut_dir": 0.64,
        "w": 1920, "h": 1080, "wait": 12,
    },
]


def to_batch(specs):
    out = []
    for s in specs:
        c = s["c"]
        out.append({
            "zone": s["zone"],
            "show": s["show"],
            "cut": s["cut"],
            "c": c,
            "size": s["size"],
            "deep": s["deep"],
            "bright": s["bright"],
            "cut_amb": s["cut_amb"],
            "cut_dir": s["cut_dir"],
            "hour": s["hour"],
            "eye": c,
            "at": [c[0], c[1] - 1.0, c[2]],
            "wait": s["wait"],
            "hide_ui": True,
            "out": os.path.join(CUTS_DIR, s["id"] + ".png"),
        })
    return out


def save_manifest():
    manifest = {"square": SQUARE_CUTS, "tall": TALL_CUTS, "sections": WIDE_SECTIONS}
    with open(os.path.join(OUT_ROOT, "cuts_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)


def run_dump():
    env = os.environ.copy()
    env["KRATOR_COOK"] = "0"
    env["KRATOR_SHADOW_MESH"] = "0"
    print("=== 1. REAL AS-BUILT TRIANGLE DUMP (sanctum/tools/dump_tris.gd --scene=res://strongbow_inside.tscn) ===", flush=True)
    cmd1 = [
        GODOT, "--headless", "--audio-driver", "Dummy", "--path", GODOT_DIR,
        "--script", "res://sanctum/tools/dump_tris.gd", "--",
        "--scene=res://strongbow_inside.tscn", f"--out={DUMP_DIR}",
    ]
    r1 = subprocess.run(cmd1, cwd=REPO, env=env, timeout=180)
    print(f"DUMP_TRIS_RC={r1.returncode}", flush=True)
    if r1.returncode != 0:
        return r1.returncode

    print("=== 2. STRONGBOW PLAN DATA DUMP (strongbow/inside/tools/dump_plan.gd) ===", flush=True)
    cmd2 = [
        GODOT, "--headless", "--audio-driver", "Dummy", "--path", GODOT_DIR,
        "--script", "res://strongbow/inside/tools/dump_plan.gd", "--",
        f"--out={os.path.join(DUMP_DIR, 'plan.json')}",
    ]
    r2 = subprocess.run(cmd2, cwd=REPO, env=env, timeout=120)
    print(f"DUMP_PLAN_RC={r2.returncode}", flush=True)
    save_manifest()
    return r2.returncode


def run_cuts():
    save_manifest()
    env = os.environ.copy()
    env["KRATOR_COOK"] = "0"
    env["KRATOR_SHADOW_MESH"] = "0"
    rc = 0
    for tag, res, specs in [
        ("SQUARE_PLANS", "1440x1440", SQUARE_CUTS),
        ("TALL_TERMINUS", "1080x1920", TALL_CUTS),
        ("WIDE_SECTIONS", "1920x1080", WIDE_SECTIONS),
    ]:
        batch_path = os.path.join(CUTS_DIR, f"_batch_{tag.lower()}.json")
        with open(batch_path, "w", encoding="utf-8") as f:
            json.dump(to_batch(specs), f, indent=2)
        print(f"\n=== RTX BIRD'S-EYE CUTS: {tag} ({res}, {len(specs)} views) ===", flush=True)
        cmd = [
            GODOT, "--rendering-driver", "vulkan", "--audio-driver", "Dummy",
            "--resolution", res, "--path", GODOT_DIR, "res://strongbow_inside.tscn", "--",
            f"--shot-batch={batch_path}",
        ]
        r = subprocess.run(cmd, cwd=REPO, env=env, timeout=300)
        print(f"{tag}_RC={r.returncode}", flush=True)
        if r.returncode != 0:
            rc = r.returncode
    return rc


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "dump"
    if mode == "dump":
        sys.exit(run_dump())
    elif mode == "cuts":
        sys.exit(run_cuts())
    else:
        sys.exit(f"Unknown mode: {mode}")
