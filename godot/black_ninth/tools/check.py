#!/usr/bin/env python3
"""EVERY CHECK OF THE BLACK NINTH THAT NEEDS NO PICTURE, by name, the same on any machine (from the root of the repository):

    python godot/black_ninth/tools/check.py <folder for the logs> [quick | house | sanctum | look | lamps | unseen | faces | all, or single names, with spaces between]

    quick      plan names things reach bounce            (about 6 minutes) after any change
    house      quick, and two walk week folk sim audit sound                (about 15) before a commit
    sanctum    the other house on the same machinery: after any change in godot/sanctum/, godot/krator/, godot/tests/sanctum_*
    look       from everywhere one can stand, a few hundred looks: holes, backs of faces, drawn things one walks through; eleven groups of zones, about 25 minutes. It always prints FAIL,
               because of finds that were looked at and accepted: compare with NOTES.md, "Accepted finds", and with the logs of the round before
    lamps      which lamp without a shadow lights a room through its wall (accepted ones: the same list)
    unseen     placed things that are seen from nowhere (lines `whole: <zone> <part>`)
    faces      two stuffs in one plane, things inside out, scans drawn out, over the triangles of the whole house (`shoot.py dump <folder>/tris` is run first where they are missing)

    --zones=s4,s5 --in=s4      names, things, reach, look, lamps, unseen: only these are built, only these are asked (edges at doors into zones that are not built are then reported: no faults)
    --godot=<program>  --lane=auto  --dry

A line for each: what it said, and what it said last time everything was right. The logs stay in the folder. Two Godot jobs on a machine and no more: every one goes through tools/harness.py lock.
"""
import glob
import os
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shoot  # noqa: E402

WALK = ["--fixed-fps", "60", "--script", "res://tests/black_ninth_walk_test.gd", "--"]
SANCTUM = ["--fixed-fps", "60", "--script", "res://tests/sanctum_walk_test.gd", "--"]
FIXED = ["--fixed-fps", "60", "--script"]
# name: arguments, what it says when all is well
ONE = {
    "plan": (["--script", "res://black_ninth/tools/audit_plan.gd"], "72 rooms, 90 ways, 0 faults"),
    "names": (WALK + ["--part=names"], "6 passed, 0 failed"),
    "things": (WALK + ["--part=things"], "14 passed, 0 failed"),
    "reach": (WALK + ["--part=reach"], "22 passed, 0 failed"),
    "bounce": (WALK + ["--part=bounce"], "4 passed, 0 failed"),
    "walk": (WALK + ["--part=walk"], "182 passed, 0 failed"),
    "week": (WALK + ["--part=week"], "7 passed, 0 failed"),
    "folk": (WALK + ["--part=folk"], "1 passed, 0 failed"),
    "sim": (FIXED + ["res://tests/black_ninth_sim_test.gd"], "35 passed, 0 failed"),
    "audit": (FIXED + ["res://tests/sim/town_audit.gd", "--", "--town=black_ninth"], "25 passed, 0 failed, 0 missing"),
    "sound": (FIXED + ["res://tests/black_ninth_sound_test.gd"], "5 passed, 0 failed"),
    "two": (FIXED + ["res://tests/two_houses_test.gd"], "13 passed, 0 failed"),
    "sn_names": (SANCTUM + ["--part=names"], "5 passed, 0 failed"),
    "sn_things": (SANCTUM + ["--part=things"], "16 passed, 0 failed (13 and 3 where the furniture's files are missing)"),
    "sn_reach": (SANCTUM + ["--part=reach"], "20 passed, 0 failed"),
    "sn_lamps": (SANCTUM + ["--part=lamps"], "1 passed, 0 failed"),
    "sn_walk": (SANCTUM + ["--part=walk"], "125 passed, 0 failed"),
    "sn_sim": (FIXED + ["res://tests/sanctum_sim_test.gd"], "28 passed, 0 failed"),
    "sn_audit": (FIXED + ["res://tests/sim/town_audit.gd", "--", "--town=sanctum"], "0 failed"),
}
# what each room is drawn with when somebody looks round in it: name, the zones that are built, those that are asked
GROUPS = [
    ("ground", "temple,kora,mouth,course,court,shell", "temple,kora"), ("mouth", "mouth,kora,s2,shell,temple", "mouth"), ("court", "court,shell,temple,dojo,quarters,under", "court"),
    ("yards", "dojo,course,court,shell,kora", "dojo,course"), ("deep", "under,quarters,deep,court,kora,shell", "under,quarters,deep"), ("low", "s2,s3,s4,mouth,kora,shell", "s2,s3"),
    ("s4", "s3,s4,s5,shell,court", "s4"), ("s5", "s4,s5,s6,shell,court", "s5"), ("mid", "s5,s6,s7,s8,shell", "s6,s7"), ("top", "s7,s8,s9,shell,court", "s8,s9"), ("gorge", "gorge,shell,court", "gorge")]
SETS = {"quick": ["plan", "names", "things", "reach", "bounce"], "house": ["plan", "names", "things", "reach", "bounce", "two", "walk", "week", "folk", "sim", "audit", "sound"],
        "sanctum": ["sn_names", "sn_things", "sn_reach", "sn_lamps", "sn_walk", "sn_sim", "sn_audit"]}


def last(said):
    m = re.findall(r"^.*(?:\d+ passed|\d+ faults).*$", said, re.M)
    return re.sub(r"^\s*\w+(?: \w+)?: ", "", m[-1].strip()) if m else "NO SUMMARY"


def one(out, name):
    args, right = ONE[name]
    args = list(args)
    if name in ("names", "things", "reach"):
        args += ["--%s=%s" % (k, shoot.OPT[k]) for k in ("zones", "in") if k in shoot.OPT]
    if name == "reach":
        args.append("--cells=" + os.path.join(out, "cells.json").replace(os.sep, "/"))
    t = time.time()
    code, said = shoot.lock("check: " + name, args, headless=True, log=os.path.join(out, name + ".log"))
    if "dry" in shoot.OPT:
        return 0
    ended = "KTEST-END code=0" in said      # (a test says itself how it went; the engine may still stumble over what is left lying about when it shuts down, and that is another matter)
    good = (code == 0 or ended) and ("0 failed" in last(said) or "0 faults" in last(said))
    print("%-9s %s  %s   [%d s; when all is well: %s]%s" % (name, "ok  " if good else "LOOK", last(said), time.time() - t, right, "   (the engine itself ended with %d, after the test's own end)" % code if good and code else ""))
    for line in [q for q in said.splitlines() if "FAIL" in q or "SCRIPT ERROR" in q][:8]:
        print("         ", line.strip()[:300])
    return 0 if good else 1


def groups(out, part):
    bad = 0
    mine = [("own", shoot.OPT["zones"], shoot.OPT.get("in", shoot.OPT["zones"]))] if "zones" in shoot.OPT else GROUPS
    for name, build, asked in mine:
        code, said = shoot.lock("check: %s, %s" % (part, name), WALK + ["--part=" + part, "--zones=" + build, "--in=" + asked], headless=True, log=os.path.join(out, "%s_%s.log" % (part, name)))
        if "dry" in shoot.OPT:
            continue
        print("%s %-7s %s, %d lines to read in %s_%s.log" % (part, name, last(said), len(re.findall(r"^\s+(?:whole:|FAIL|--|\d)", said, re.M)), part, name))
        bad += code != 0
    return bad


def faces(out):
    tris = os.path.join(out, "tris")
    if not glob.glob(os.path.join(tris, "*.bin")):
        shoot.dump(tris)
    tools = os.path.join(shoot.ROOT, "godot", "sanctum", "tools")
    for t, more in (("coplanar", []), ("inside_out", []), ("stretched", []), ("coplanar", ["--doors", "--plan=" + os.path.join(shoot.HOUSE, "bn_plan.gd")])):      # (one after another: three at once want more memory than 16 GB have)
        name = t + ("_doors" if more else "")
        if "dry" in shoot.OPT:
            print(name)
            continue
        with open(os.path.join(out, name + ".txt"), "w", encoding="utf-8", newline="\n") as f:
            for z in ([None] if more else [q for q in shoot.ALL if "in" not in shoot.OPT or q in shoot.OPT["in"].split(",")]):
                f.flush()
                subprocess.run([sys.executable, t + ".py", os.path.abspath(tris)] + ([z] if z else []) + more, cwd=tools, stdout=f, stderr=subprocess.STDOUT)
        said = open(os.path.join(out, name + ".txt"), encoding="utf-8", errors="replace").read()
        if t == "coplanar":
            m = sorted(((float(a), b.strip()[:150]) for a, b in re.findall(r"^\s+([\d.]+) m2\s+(.*)$", said, re.M)), reverse=True)
            print("%s: %d pairs of stuffs over 0.10 m2, the largest:" % (name, sum(a >= 0.1 for a, _ in m)))
            for a, b in m[:6]:
                print("    %.2f m2  %s" % (a, b))
        else:
            print("%s: %d lines to read in %s.txt" % (name, len([q for q in said.splitlines() if q.startswith("   ")]), name))
    return 0


def main(argv):
    words = []
    for a in argv:
        if a.startswith("--"):
            k, _, v = a[2:].partition("=")
            shoot.OPT[k] = v or "yes"
        else:
            words.append(a)
    if not words:
        sys.exit(__doc__)
    out = os.path.abspath(words[0])
    os.makedirs(out, exist_ok=True)
    todo = []
    for w in words[1:] or ["quick"]:
        todo += SETS["house"] + SETS["sanctum"] + ["look", "lamps", "unseen", "faces"] if w == "all" else SETS.get(w, [w])
    bad = 0
    for w in todo:
        if w in ONE:
            bad += one(out, w)
        elif w in ("look", "lamps", "unseen"):
            groups(out, w)
        elif w == "faces":
            faces(out)
        else:
            sys.exit("no check of this name: %s\n%s" % (w, __doc__))
    return bad


if __name__ == "__main__":
    sys.exit(1 if main(sys.argv[1:]) else 0)
