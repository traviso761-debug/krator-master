"""Draw the Gallery's missing card pictures (godot/data/home/thumbs/<id>.jpg) with godot/tools/gallery_thumbs.gd, one
Godot process an entry (a scene that hangs or crashes costs only its own picture). Run it under a GPU lane:

    $env:KRATOR_GL='gpu'; $env:KRATOR_GPU_LANE='arc'
    python tools/harness.py lock --lane arc --stall 15 -- python godot/tools/gallery_thumbs.py
        [--ids a,b,...] [--force] [--out <dir>] [--wait S] [--zoom Z] [--poi N|label] [--godot <exe>]

With no --ids it draws every entry the Gallery lists that has no picture (gallery_thumbs.gd --list). On the arc lane
Godot is given --gpu-index 1 (the Intel; Godot's default is the RTX). Prints one line an entry and a summary; the
entries it could not draw are listed with the reason, and it exits 1 when there are any.
"""
import argparse
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT_DIR = os.path.dirname(HERE)
THUMBS = os.path.join(GODOT_DIR, "data", "home", "thumbs")
DEFAULT_GODOT = os.environ.get("GODOT", r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe")
# seconds to let a scene settle once it is up (streamed worlds and biomes fill in over a few seconds)
WAIT_BY_PREFIX = {"kit:": 22.0, "modular:": 22.0, "vehicle:": 20.0, "biome:": 14.0, "native:": 16.0, "stream:": 16.0, "bookmark:": 16.0, "case:": 14.0, "place:": 14.0, "thirdparty:": 20.0}


def list_entries(godot):
    r = subprocess.run([godot, "--headless", "--path", GODOT_DIR, "--script", "res://tools/gallery_thumbs.gd", "--", "--list"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=600)
    rows = []
    for line in r.stdout.splitlines():
        if line.startswith("THUMB\t"):
            _, state, eid, scene, ready = line.split("\t")
            rows.append({"id": eid, "have": state == "HAVE", "scene": scene, "ready": ready == "true"})
    if not rows:
        sys.exit("gallery_thumbs.py: the --list run printed no entries:\n" + r.stdout[-2000:] + r.stderr[-2000:])
    return rows


def draw(godot, eid, out_path, wait, gpu_args, timeout, zoom=None, poi=""):
    cmd = [godot] + gpu_args + ["--path", GODOT_DIR, "--resolution", "1280x720", "--script", "res://tools/gallery_thumbs.gd",
                                "--", "--id=" + eid, "--out=" + out_path, "--wait=%g" % wait, "--timeout=%g" % (timeout - 30)]
    if zoom is not None:
        cmd.append("--zoom=%g" % zoom)
    if poi:
        cmd.append("--poi=" + poi)
    t0 = time.time()
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
    except subprocess.TimeoutExpired:
        return False, "timed out after %ds" % timeout, time.time() - t0
    out = r.stdout + r.stderr
    if "THUMB SAVED" in out and os.path.exists(out_path) and os.path.getsize(out_path) > 1000:
        return True, "", time.time() - t0
    why = [ln.strip() for ln in out.splitlines() if "THUMB " in ln or "SCRIPT ERROR" in ln or "Parse Error" in ln]
    return False, ("; ".join(why[:3]) or "exit %d, no picture" % r.returncode), time.time() - t0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ids", default="")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--out", default=THUMBS)
    ap.add_argument("--wait", type=float, default=0.0)
    ap.add_argument("--timeout", type=float, default=300.0)
    ap.add_argument("--godot", default=DEFAULT_GODOT)
    ap.add_argument("--zoom", type=float, default=None, help="keep this share of the overview camera's distance (smaller is closer)")
    ap.add_argument("--poi", default="", help="an inspector's other camera stop: its index or part of its label")
    a = ap.parse_args()
    lane = os.environ.get("KRATOR_GPU_LANE_HELD", os.environ.get("KRATOR_GPU_LANE", ""))
    gpu_args = ["--gpu-index", "1"] if lane == "arc" else []
    if a.ids:
        todo = [s.strip() for s in a.ids.split(",") if s.strip()]
    else:
        rows = list_entries(a.godot)
        todo = [r["id"] for r in rows if a.force or not r["have"]]
    print("gallery_thumbs: %d to draw (lane %s)" % (len(todo), lane or "default"), flush=True)
    failed = []
    done = 0
    for i, eid in enumerate(todo):
        out_path = os.path.join(a.out, eid.replace(":", "_") + ".jpg")
        if os.path.exists(out_path) and not a.force:
            continue
        wait = a.wait or next((w for p, w in WAIT_BY_PREFIX.items() if eid.startswith(p)), 8.0)
        ok, why, secs = draw(a.godot, eid, out_path, wait, gpu_args, a.timeout, a.zoom, a.poi)
        print("[%d/%d] %s %s %.0fs %s" % (i + 1, len(todo), "OK  " if ok else "FAIL", eid, secs, why), flush=True)
        if ok:
            done += 1
        else:
            failed.append((eid, why))
    print("gallery_thumbs: drew %d, failed %d" % (done, len(failed)))
    for eid, why in failed:
        print("  FAILED %s: %s" % (eid, why))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
