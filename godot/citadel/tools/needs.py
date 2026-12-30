#!/usr/bin/env python3
"""needs.py: which of the shared pictures (core/materials, in Git LFS) the citadel draws with, and which of them are still pointers in this checkout.

    python3 godot/citadel/tools/needs.py            # what is missing, and the one command that fetches it
    python3 godot/citadel/tools/needs.py --all      # every set it uses

A set is used when its name stands in the citadel's own scripts, in the Sanctum's table of stuffs (sanctum/sn_mats.gd, whose keys the citadel takes over), or in the plant library's entry for a species
that cd_plants.gd or cd_town.gd plants. A set that is only a pointer shows as white squares (a leaf), as a plain colour (a wall), or is left out. Exit 1 when something is missing."""
import glob, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.normpath(os.path.join(HERE, "..", ".."))
MATS = os.path.normpath(os.path.join(GODOT, "..", "core", "materials"))
WORD = re.compile(r'"([A-Za-z0-9_.\-/]+)"')


def text(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def sets():
    """every set there is: name as the scripts write it -> its folder"""
    out = {}
    for d in os.listdir(os.path.join(MATS, "library")):
        out[d] = "library/" + d
    for people in os.listdir(os.path.join(MATS, "patterns")):
        p = os.path.join(MATS, "patterns", people)
        if os.path.isdir(p):
            for d in os.listdir(p):
                if os.path.isdir(os.path.join(p, d)):
                    out["patterns/%s/%s" % (people, d)] = "patterns/%s/%s" % (people, d)
    return out


def species():
    """the plant library: species -> the text of its entry"""
    out = {}
    for p in glob.glob(os.path.join(GODOT, "krator", "lplant", "*.gd")):
        t = text(p)
        at = [(m.start(), m.group(1)) for m in re.finditer(r'^\t+"([a-z]+\.[A-Za-z0-9_]+)"\s*:', t, re.M)]
        at += [(m.start(), m.group(1)) for m in re.finditer(r'^\t+"([a-z0-9_]+)"\s*:\s*\{', t, re.M)]
        at.sort()
        for j, (a, nm) in enumerate(at):
            out.setdefault(nm.split(".")[-1], "")
            out[nm.split(".")[-1]] += t[a:at[j + 1][0] if j + 1 < len(at) else len(t)]
    return out


def used():
    have, sp = sets(), species()
    words = set()
    for p in glob.glob(os.path.join(GODOT, "citadel", "*.gd")) + [os.path.join(GODOT, "citadel.gd")]:
        t = text(p)
        words |= set(WORD.findall(t))
        for pre, base in (("X", "patterns/xanadu/"), ("A", "patterns/xanadu-atitlan/")):
            for m in re.finditer(r'\b%s\s*\+\s*"([A-Za-z0-9_.\-/]+)"' % pre, t):
                words.add(base + m.group(1))
    sky = os.path.join(GODOT, "xanadu", "xa_sky.gd")
    if os.path.exists(sky):
        words |= set(WORD.findall(text(sky)))
    for k in have:
        if k.startswith("sky.moon."):
            words.add(k)
    for m in re.finditer(r'^\t"([^"]+)": (\{.*)$', text(os.path.join(GODOT, "sanctum", "sn_mats.gd")), re.M):      # (of the Sanctum's table only what is asked for here)
        if m.group(1) in words:
            words |= set(WORD.findall(m.group(2)))
    for w in list(words):
        if re.match(r"^[a-z]{2}\.[A-Za-z0-9_]+$", w) and w.split(".")[1] in sp:
            words |= set(WORD.findall(sp[w.split(".")[1]]))
    return sorted(have[w] for w in words if w in have)


def pointer(p):
    if os.path.getsize(p) > 400:
        return False
    with open(p, "rb") as f:
        return f.read(40).startswith(b"version https://git-lfs")


def main():
    u = used()
    miss = {}
    for s in u:
        for f in sorted(glob.glob(os.path.join(MATS, s, "*.*"))):
            if f.endswith((".jpg", ".png")) and pointer(f):
                miss.setdefault(s, []).append(os.path.basename(f))
    if "--all" in sys.argv:
        for s in u:
            print("%-58s %s" % (s, "MISSING " + " ".join(miss[s]) if s in miss else ""))
    print("%d sets in use, %d of them not (or not wholly) fetched" % (len(u), len(miss)))
    for s, l in miss.items():
        if "--all" not in sys.argv:
            print("   %-54s %s" % (s, " ".join(l)))
    if miss:
        print('\ngit lfs pull --include="%s"' % ",".join("core/materials/%s/*" % s for s in miss))
    return 1 if miss else 0


if __name__ == "__main__":
    sys.exit(main())
