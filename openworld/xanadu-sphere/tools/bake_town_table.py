#!/usr/bin/env python3
"""The Xanadu sphere's town table (milestone X1, step 6; sub-session 01).

One record per place the open world mounts: its id and pin, its seat height and mount radius, the scene or kit that
builds it, and its sim ids. 02 mounts towns from it; 03 and 04 key their records on its ids; 06 reads the same fields.

  python openworld/xanadu-sphere/tools/bake_town_table.py [--check]

Writes godot/data/xanadu-sphere/towns.json (tracked: small). `--check` runs the table's checks only (each with a negative).

Sources, in order of authority (D8, the owner 2026-12-03: "current pins win, but do sanity check"):
- the scale model's pins (tools/scale-model/model/src/60-settlements.js `defSetts`: every SETT_ADDED / SETT_MOVED entry of
  the Xanadu box is already folded into it, which `--check` asserts);
- the lake towns, which are not pins on the model, from XAN_TUNE.lake (core/region/data/xan-tune.js), as
  settlements/xanadu-lake/tools/export_godot_lake_towns.js reads them;
- a town's own ground bake (godot/data/<site>/ground.json `datum_m`) for its seat height where one exists; else the scale
  model's height at the pin (2 km a sample: provisional, `seat_src` says so, and the X1 ground bake replaces it).

The frame is the sphere's (godot/data/xanadu-sphere/meta.json): metres east (x) and south (z) of px 960,1540 at 2,000 m a
pixel, so the table, the coarse sphere and the streamed ground agree. Godot -Z is north.

Ids: `id` is the scale model's pin id (the lake towns, which have none, take `xl.<tune key>`). `sim_id` is the shared sim's
id (XAN_TUNE's `xan.<key>` where the tune has one; else proposed in the same pattern, `sim_id_src: "proposed"`, for the Sim
master to confirm). The Sim master's settled ids (claude/sim-master-1203 cd357969c, 2026-12-04) replace them where it named one:
SIM_IDS below (Erehwon is s57bkv9741: xan.citadel is the Citadel inside it), every lake town's `lk.<key>` and the xan. ids
that are the sim's own (SIM_KEEP), all `sim_id_src: "sim"`; the sim's separate settlements inside a town are its `parts`; the tune's key stays in `tune_id`. `polity_node` is the Godot polity graph's id (krator/sim/ksim_world_polities.gd), where one exists.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import re
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path[:0] = [os.path.join(REPO, "tools", "scale-model")]
import smodel.page as P  # noqa: E402
import smodel.geom as G  # noqa: E402

OUT = os.path.join(REPO, "godot", "data", "xanadu-sphere", "towns.json")
M_PER_PX = 2000.0
ORIGIN_PX = (960.0, 1540.0)
LAKE_M = -520.0

# the mount radius by kind (metres from the seat): EH mounts its towns at 9 km and lets them go at 16 km
MOUNT_R = {"city": 9000.0, "arcology": 9000.0, "town": 6000.0, "lake-town": 3500.0, "village": 4000.0,
           "monastery": 4000.0, "fort": 3500.0, "outpost": 2500.0}
DROP_K = 16.0 / 9.0

# The places of the brief (01-brief.md, "the town table first") plus the houses of the orders and the Landing, which 02 and 04
# need. Each: pin id on the model, kind, scene/kit, sim id (tune's or proposed), the polity node, a ground bake to seat on.
# scene "" = no Godot scene yet (02 builds it); `kit` names what would build it.
PLACES = [
    # id on the model, kind, scene, scene args, kit, sim id, polity node, own ground (godot/data/...), note
    ("s57bkv9741", "city", "res://erewhon.tscn", "", "xanadu", "xan.citadel", "erewhon", "erewhon/ground.json",
     "the capital; its station bake godot/data/erehwon-vale/ is its own ground (D10)"),
    ("skm4jjo2vl", "city", "res://qiblai.tscn", "", "qiblai", "xan.qiblai", "qiblai_prismarchy", "", "the Prismarchy's seat"),
    ("s4zvgepuru", "arcology", "", "", "kits/ancients theodiga-today", "xan.theodiga", "theodiga_city", "",
     "the Vale seat (D5); the modern town on the east bench above the dam (edit 53, the owner's A+), mounted by xa_dam.gd"),
    ("sgihon00001", "city", "res://gihon.tscn", "", "xanadu", "xan.gihon", "gihon", "", "the Mint (D7)"),
    ("sfgtxw10kr", "arcology", "res://strongbow.tscn", "", "strongbow", "xan.strongbow", "strongbow",
     "oidong-valley/cataract/ground.json", "7,000, a city under the Sultan (D4); seats on Oidong's cataract station"),
    ("sl758m2396", "town", "", "", "xanadu", "xan.kirstabal", "", "", "the barge port; no Godot scene yet"),
    ("slaitwal0001", "town", "res://lightwall.tscn", "", "lightwall", "xan.laitwal", "", "", "the Light Wall"),
    ("shvo49k0y2", "town", "res://thalaba.tscn", "", "xanadu", "xan.thalaba", "", "",
     "the spring-line town of the Rare Devisers & Dalab Mission at the mouth of Godshearth; mounted by xa_thalaba_mount.gd"),
    ("spher0north1", "town", "res://pher.tscn", "", "xanadu", "xan.pher", "", "",
     "the north shore's town, seat of Province P7 North-Shor; Lower & Upper Main Squares mounted by xa_pher_mount.gd"),
    ("sxan7r1sln", "fort", "res://xanadu_march_post.tscn", "--post=strongwall", "xanadu", "xan.strongwall", "", "",
     "the Master of Mines' fort"),
    ("sgretail0001", "monastery", "res://xanadu_lake_town.tscn", "--town=great-isle", "xanadu", "xan.great-isle", "", "",
     "the Azure Dream's head monastery on Mount Abora's south flank (edits 46-47)"),
    ("smarchw0001", "fort", "res://xanadu_march_post.tscn", "--post=march-west", "xanadu", "xan.march.w", "", "",
     "the Marches' west watch fort (edit 47)"),
    ("smarchs0001", "fort", "res://xanadu_march_post.tscn", "--post=march-south", "xanadu", "xan.march.s", "", "",
     "the Marches' south watch fort (edit 48)"),
    ("sbeacon00001", "fort", "res://xanadu_march_post.tscn", "--post=beacon-fort", "xanadu", "xan.beacon", "", "",
     "the Order of the Beacon's head house, the Sultan's watch fort over the Rift (the Marches' east fort)"),
    # the orders' houses and the Landing (02 step 4, 04's Prismarchy)
    ("sflasheye01", "monastery", "", "", "xanadu", "xan.flashingeye", "", "", "the Flashing Eye's Red Monastery"),
    ("sviridian001", "monastery", "", "", "xanadu", "xan.viridian", "", "", "the Order of Viridian Thought; tea estate"),
    ("siridesc0001", "monastery", "", "", "xanadu", "xan.iridescent", "", "", "the Iridescent Order's head monastery"),
    ("stempest0001", "monastery", "", "", "xanadu", "xan.tempest", "", "", "the Violet Storm's house"),
    ("slanding001", "town", "", "", "xanadu", "xan.landing", "", "", "the barges' stop and the portage road's head"),
]

# the pins this table refuses: the stale copies D8's check listed (a record at one of them is a bug)
STALE = {"s57bkv9741": [(841, 1517), (805, 1516)], "sgretail0001": [(852, 1492), (845, 1504), (846.075, 1508.493)],
         "smarchw0001": [(818, 1554)], "sttkxo9ndy": [(1035, 1535)],
         "s4zvgepuru": [(908, 1535)]}   # Theodiga's pin before edit 53: drawn under Lake Theodiga


# a SETT_MOVED entry that disagrees with defSetts, known and sent to the map-edit session (the default pin is the one D8 checked)
KNOWN_MOVES = {"s57bkv9741": "SETT_MOVED 5.1e19 says 841,1507.64; defSetts and the station bake say 841,1507.9 (D8). A browser "
               "holding a saved list applies the move: 520 m off. Proposed to the map-edit session 2026-12-03"}


def tune():
    js = ("const fs=require('fs'),vm=require('vm');const c={};vm.runInNewContext(fs.readFileSync(process.argv[1],'utf8'),c);"
          "const T=c.XAN_TUNE;process.stdout.write(JSON.stringify({lake:T.lake,islands:T.islands||[]}))")
    out = subprocess.run(["node", "-e", js, os.path.join(REPO, "core", "region", "data", "xan-tune.js")],
                         capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return json.loads(out)


def bilinear(A, px, py):
    h, w = A.shape
    x0, y0 = int(math.floor(px)), int(math.floor(py))
    fx, fy = px - x0, py - y0
    x0, y0 = max(0, min(w - 2, x0)), max(0, min(h - 2, y0))
    return float((A[y0, x0] * (1 - fx) + A[y0, x0 + 1] * fx) * (1 - fy) + (A[y0 + 1, x0] * (1 - fx) + A[y0 + 1, x0 + 1] * fx) * fy)


# the Sim master's settled sim ids (claude/sim-master-1203 cd357969c, relayed by the coordinator 2026-12-04); a lake town's is lk.<key>
SIM_IDS = {"xan.qiblai": "skm4jjo2vl", "xan.theodiga": "s4zvgepuru", "xan.strongbow": "sfgtxw10kr", "xan.kirstabal": "sl758m2396",
           "xan.laitwal": "slaitwal0001", "xan.strongwall": "sxan7r1sln", "xan.great-isle": "lk.great-isle",
           "xan.march.w": "march.w", "xan.march.s": "march.s", "xan.viridian": "qb.viridian", "xan.landing": "ll.landing",
           "xan.iridescent": "qb.iridescent",   # qb.iridescent: adopted, not simulated yet
           # Erehwon the city is s57bkv9741 in XAN_TUNE.valley; xan.citadel is the Citadel inside it (the Sim master, 2026-12-04)
           "xan.citadel": "s57bkv9741"}
# the xan. ids that are the sim's own (XAN_TUNE.valley on claude/sim-master-1203; the Sim master, 2026-12-04)
SIM_KEEP = {"xan.gihon", "xan.thalaba", "xan.pher", "xan.beacon", "xan.flashingeye", "xan.tempest"}
# the sim's separate settlements inside a town of the table (by the town's sim id)
SIM_PARTS = {"s57bkv9741": ["xan.citadel", "xan.dome"], "xan.gihon": ["xan.gihon.fort"]}


def settled_sim(sim, src):
    """(sim id, its source): the Sim master's where it settled one"""
    if sim in SIM_IDS:
        return SIM_IDS[sim], "sim"
    if sim in SIM_KEEP:
        return sim, "sim"
    if sim.startswith("xan.lake."):
        return "lk." + sim[len("xan.lake."):], "sim"
    return sim, src


def frame(px, py):
    return round((px - ORIGIN_PX[0]) * M_PER_PX, 1), round((py - ORIGIN_PX[1]) * M_PER_PX, 1)


def ground_datum(rel):
    if not rel:
        return None, None
    p = os.path.join(REPO, "godot", "data", *rel.split("/"))
    if not os.path.exists(p):
        return None, None
    g = json.load(open(p, encoding="utf-8"))
    return float(g["datum_m"]), [float(v) for v in g["px"]]


XG = os.path.join(REPO, "godot", "data", "xanadu-ground")   # the X1 ground bake (bake_xanadu_ground.py; git-ignored)
XG_SRC = "the X1 ground bake godot/data/xanadu-ground (16 m tiles: the median within 48 m of the pin)"


def xg_seat(x, z):
    """the X1 bake's ground at a seat (the median of its 16 m samples within 48 m), or None where no tile is baked"""
    import zlib
    i, j = int(math.floor(x / 16000.0)), int(math.floor(z / 16000.0))
    p = os.path.join(XG, "tiles", "t_%d_%d_h.z" % (i, j))
    if not os.path.exists(p):
        return None
    G = np.frombuffer(zlib.decompress(open(p, "rb").read()), "<u2").reshape(1001, 1001).astype(float) / 65535.0 * 12000.0 - 3000.0
    ci, cj = (x - i * 16000.0) / 16.0, (z - j * 16000.0) / 16.0
    vals = [G[b, a] for b in range(max(0, int(cj) - 3), min(1001, int(cj) + 5)) for a in range(max(0, int(ci) - 3), min(1001, int(ci) + 5))
            if math.hypot(a - ci, b - cj) <= 3.0]
    return float(np.median(vals)) if vals else None


def build():
    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    E = np.asarray(E, float)
    sett = {s["id"]: s for s in P.settlements()}
    regs = {r["id"]: r for r in P.regions()}
    sult = G.poly([tuple(p) for p in regs["rmufcgvtxatfx"]["points"]], 1.0, 1.0, E.shape)
    T = tune()
    rows = []

    def row(rid, name, kind, px, py, seat, seat_src, scene, args, kit, sim, sim_src, pnode, note, extra=None):
        x, z = frame(px, py)
        r = MOUNT_R[kind]
        ix, iy = int(round(px)), int(round(py))
        tune_id = sim
        sim, sim_src = settled_sim(sim, sim_src)
        rec = {"id": rid, "name": name, "kind": kind, "pin_px": [px, py], "x": x, "z": z,
               "seat_m": round(seat, 2), "seat_src": seat_src, "mount_r": r, "drop_r": round(r * DROP_K),
               "scene": scene, "scene_args": args, "kit": kit, "sim_id": sim, "sim_id_src": sim_src, "tune_id": tune_id, "parts": SIM_PARTS.get(sim, []),
               "polity_node": pnode, "in_sultanate": bool(sult[iy, ix]), "note": note}
        if extra:
            rec.update(extra)
        rows.append(rec)

    for (pid, kind, scene, args, kit, sim, pnode, gfile, note) in PLACES:
        s = sett[pid]
        px, py = float(s["px"]), float(s["py"])
        datum, gpx = ground_datum(gfile)
        if datum is not None:
            seat, src = datum, "own ground bake godot/data/" + gfile + (
                "" if gpx == [px, py] else " (bake seated at px %g,%g)" % tuple(gpx))
        elif xg_seat(*frame(px, py)) is not None:
            seat, src = xg_seat(*frame(px, py)), XG_SRC
        else:
            seat, src = bilinear(E, px, py), "scale model 2 km/px (provisional until the X1 bake covers it)"
        tune_ids = {"xan.citadel", "xan.gihon", "xan.thalaba", "xan.pher", "xan.tempest", "xan.beacon", "xan.flashingeye"}
        row(pid, s["name"], kind, px, py, seat, src, scene, args, kit, sim, "xan-tune" if sim in tune_ids else "proposed",
            pnode, note)

    # the 20 lake towns (XAN_TUNE.lake less Phēr, which is its own place above); not pins on the model
    for t in T["lake"]:
        if t["key"] == "pher":
            continue
        px, py = float(t["px"]), float(t["py"])
        model_id = "soldthalaba1" if t["key"] == "old-thalaba" else None
        if model_id:
            px, py = float(sett[model_id]["px"]), float(sett[model_id]["py"])
        row(model_id or ("xl." + t["key"]), t["name"].split(" (")[0], "lake-town", px, py, LAKE_M,
            "the lake's level (-520 m): a lake town is laid from its shore (xanadu_lake_town.gd's profile)",
            "res://xanadu_lake_town.tscn", "--town=" + t["key"], "xanadu", "xan.lake." + t["key"], "xan-tune", "",
            "lake town, %d people, province %s" % (int(t["people"]), t["prov"]),
            {"people": int(t["people"]), "prov": t["prov"], "tune_key": t["key"]})
    return {"format": "krator-xanadu-town-table", "version": 1, "from": "openworld/xanadu-sphere/tools/bake_town_table.py",
            "scale_model": "5.1e53", "frame": {"origin_px": list(ORIGIN_PX), "m_per_px": M_PER_PX,
            "note": "metres east (x) and south (z) of px 960,1540, the sphere's frame (godot/data/xanadu-sphere/meta.json); Godot -Z is north"},
            "lake_level_m": LAKE_M, "mount_r_by_kind": MOUNT_R, "known": KNOWN_MOVES, "count": len(rows), "towns": rows}, (E, whas, wlev, sett)


def checks(tab, ctx):
    """each check with a negative: the check run on a copy broken on purpose must fail"""
    E, whas, wlev, sett = ctx
    rows = tab["towns"]
    fails = []

    def c_ids(rs):
        ids = [r["id"] for r in rs]
        return len(ids) == len(set(ids)) and all(ids)

    def c_pins(rs):
        bad = []
        for r in rs:
            if r["id"] in sett and [float(sett[r["id"]]["px"]), float(sett[r["id"]]["py"])] != r["pin_px"]:
                bad.append(r["id"])
            for sp in STALE.get(r["id"], []):
                if abs(r["pin_px"][0] - sp[0]) < 0.01 and abs(r["pin_px"][1] - sp[1]) < 0.01:
                    bad.append(r["id"] + " stale")
        return bad

    def c_land(rs):
        """a town that is not a lake town stands on land: its pin's cell is not lake, or the ground there is over the water"""
        bad = []
        for r in rs:
            if r["kind"] == "lake-town":
                continue
            ix, iy = int(round(r["pin_px"][0])), int(round(r["pin_px"][1]))
            if whas[iy, ix] and not (E[iy, ix] > wlev[iy, ix]):
                bad.append(r["id"])
        return bad

    def c_lake(rs):
        """a lake town stands within 2 px (4 km) of the lake's water: the shore it is laid from is there"""
        bad = []
        for r in rs:
            if r["kind"] != "lake-town":
                continue
            ix, iy = int(round(r["pin_px"][0])), int(round(r["pin_px"][1]))
            w = whas[iy - 2:iy + 3, ix - 2:ix + 3]
            lv = wlev[iy - 2:iy + 3, ix - 2:ix + 3]
            if not (w & (np.abs(np.nan_to_num(lv, nan=0.0) - LAKE_M) < 30.0)).any():
                bad.append(r["id"])
        return bad

    def c_fields(rs):
        need = ("id", "pin_px", "x", "z", "seat_m", "mount_r", "scene", "sim_id")
        return [r.get("id", "?") for r in rs if any(k not in r for k in need) or not (r["mount_r"] > 0)]

    def c_brief(rs):
        names = " | ".join(r["name"] for r in rs)
        want = ["Erehwon", "Qiblai", "Theodiga", "Gihon", "Strongbow", "Kirstabal", "Lāitwāl", "Thalaba", "Phēr",
                "Strongwall", "Grēt-Āil", "west watch fort", "south watch fort", "Beacon"]
        miss = [w for w in want if w not in names]
        if sum(1 for r in rs if r["kind"] == "lake-town") != 20:
            miss.append("20 lake towns")
        return miss

    def c_folded(sv):
        """every SETT_ADDED / SETT_MOVED entry for a table pin agrees with defSetts' (the newest move wins)"""
        s = open(os.path.join(REPO, "tools", "scale-model", "model", "src", "60-settlements.js"), encoding="utf-8").read()
        last = {}
        for blk in ("SETT_ADDED", "SETT_MOVED"):
            i = s.find("const " + blk + "={")
            seg = s[i:]
            seg = seg[:seg.find("\n  };")]
            for m in re.finditer(r"'(5\.1[^']*)':(\[.*?\])(?=,\n|\n)", seg, re.S):
                ver = m.group(1)
                num = int(re.sub(r"\D", "", ver.split("e")[-1]) or 0)
                for a in json.loads(m.group(2)):
                    if isinstance(a, dict) and a.get("id") in sv and "px" in a:
                        if a["id"] not in last or num >= last[a["id"]][0]:
                            last[a["id"]] = (num, (float(a["px"]), float(a["py"])))
        return [k for k, (_, p) in last.items() if k in {r["id"] for r in rows} and k not in KNOWN_MOVES
                and (float(sv[k]["px"]), float(sv[k]["py"])) != p]

    def c_seated(rs):
        """a seat taken from the X1 bake is the bake's ground there now (3 m): a re-bake that moved it is caught"""
        bad = []
        for r in rs:
            if r["seat_src"] == XG_SRC:
                g = xg_seat(r["x"], r["z"])
                if g is None or abs(g - r["seat_m"]) > 3.0:
                    bad.append("%s %.1f vs %s" % (r["id"], r["seat_m"], "none" if g is None else "%.1f" % g))
        return bad

    def c_sim(rs):
        """every id the Sim master settled is the sim's (a lake town's lk.<key>), marked "sim"; none left as a proposed xan. id"""
        bad = []
        for r in rs:
            want = SIM_IDS.get(r["tune_id"]) or ("lk." + r["tune_id"][9:] if r["tune_id"].startswith("xan.lake.") else None) \
                or (r["tune_id"] if r["tune_id"] in SIM_KEEP else None)
            if want and (r["sim_id"] != want or r["sim_id_src"] != "sim"):
                bad.append(r["id"])
            if r["sim_id_src"] != "sim":
                bad.append(r["id"] + " not settled")
            if r["sim_id"].startswith("xan.") and r["sim_id"] not in SIM_KEEP:
                bad.append(r["id"] + " xan.")
            if r.get("parts", []) != SIM_PARTS.get(r["sim_id"], []):
                bad.append(r["id"] + " parts")
        return bad

    def check(name, ok, neg_ok):
        line = "%s %s (negative %s)" % ("PASS" if ok else "FAIL", name, "fails as it should" if not neg_ok else "PASSED: the check is blind")
        print(line)
        if not ok or neg_ok:
            fails.append(name)

    import copy
    check("ids unique", c_ids(rows), c_ids(rows + [copy.deepcopy(rows[0])]))
    neg = copy.deepcopy(rows)
    neg[0]["pin_px"] = [841.0, 1517.0]
    check("pins are the model's, none stale", not c_pins(rows), not c_pins(neg))
    neg = copy.deepcopy(rows)
    for r in neg:
        if r["kind"] != "lake-town":
            r["pin_px"] = [850.0, 1505.0]
            break
    bad = c_land(rows)
    if bad:
        print("  in the water:", bad)
    check("every land town on land", not bad, not c_land(neg))
    neg = copy.deepcopy(rows)
    for r in neg:
        if r["kind"] == "lake-town":
            r["pin_px"] = [900.0, 1560.0]
            break
    bad = c_lake(rows)
    if bad:
        print("  lake towns off the lake:", bad)
    check("every lake town on the lake's shore", not bad, not c_lake(neg))
    neg = copy.deepcopy(rows)
    del neg[3]["sim_id"]
    check("06's and 02's fields on every record", not c_fields(rows), not c_fields(neg))
    neg = copy.deepcopy(rows)
    for r in neg:
        if r["tune_id"] == "xan.qiblai":
            r["sim_id"], r["sim_id_src"] = "xan.qiblai", "proposed"
        if r["tune_id"] == "xan.citadel":
            r["sim_id"] = "xan.citadel"   # Erehwon named by the Citadel inside it
    bad = c_sim(rows)
    if bad:
        print("  sim ids not the Sim master's:", bad)
    check("the Sim master's settled sim ids", not bad, not c_sim(neg))
    neg = [r for r in rows if r["name"] != "Kirstabal"]
    check("every place the brief names", not c_brief(rows), not c_brief(neg))
    bad = c_folded(sett)
    if bad:
        print("  newer move not folded:", bad)
    sneg = dict(sett)
    sneg["sgihon00001"] = dict(sett["sgihon00001"], px=950, py=1600)
    check("the model's moves are folded into its pins", not bad, not c_folded(sneg))
    seated = [r for r in rows if r["seat_src"] == XG_SRC]
    if seated:
        bad = c_seated(rows)
        if bad:
            print("  seats off the bake:", bad)
        neg = copy.deepcopy(rows)
        for r in neg:
            if r["seat_src"] == XG_SRC:
                r["seat_m"] += 20.0
                break
        check("%d seats on the X1 bake's ground" % len(seated), not bad, not c_seated(neg))
    return fails


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="run the checks only, write nothing")
    a = ap.parse_args()
    tab, ctx = build()
    fails = checks(tab, ctx)
    if not a.check:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        with open(OUT, "w", encoding="utf-8", newline="\n") as f:
            json.dump(tab, f, ensure_ascii=False, indent=1)
            f.write("\n")
        print("wrote %s: %d places" % (os.path.relpath(OUT, REPO).replace(os.sep, "/"), tab["count"]))
    for r in tab["towns"]:
        print("  %-14s %-28s %-9s px %8.3f,%9.3f  seat %8.1f m  r %5.0f  %s" % (
            r["id"], r["name"][:28], r["kind"], r["pin_px"][0], r["pin_px"][1], r["seat_m"], r["mount_r"], r["scene"] or "-"))
    print("FAILED: " + ", ".join(fails) if fails else "all checks pass")
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main())
