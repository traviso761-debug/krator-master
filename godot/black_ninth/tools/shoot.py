#!/usr/bin/env python3
"""EVERY PICTURE OF THE BLACK NINTH, a command a set, the same on any machine (from the root of the repository):

    python godot/black_ninth/tools/shoot.py views  <folder> [all | 05,22b,crown ...]      the 122 standard views (views.json), nobody at home
    python godot/black_ninth/tools/shoot.py people <folder> [all | turning,market ...]    the week's scenes with everybody in their own clothes (scenes.json)
    python godot/black_ninth/tools/shoot.py deeds  <folder> [all | s2,tea ...]            from every place where [E] is offered: what one sees of the thing it names
    python godot/black_ninth/tools/shoot.py draw   <folder>                               the seven sheets the house draws of itself, into black_ninth/docs/
    python godot/black_ninth/tools/shoot.py sheet  <out.jpg> <picture or folder> ... [--cols=2] [--width=800]      pictures side by side, each with its name
    python godot/black_ninth/tools/shoot.py pairs  <out folder> <before> <after>          two folders of views laid beside each other, three views to a sheet
    python godot/black_ninth/tools/shoot.py critic <new folder> <views> <people>          the folder a fresh critic is given: the brief, the plan, the rubric, the pictures, the drawings. Put it
                                                                                          outside the repository: they are to hear nothing of the report before theirs

    --size=1280x720   --most=16 (views in one load)   --lane=rtx   --wait=240 (frames a view stands before it is taken)   --again (also what is there already)   --dry (only say it)
    --godot=<program>   --flags="--fx-off=bn_glass --rebake" (handed to the scene)
    --software: without a graphics card (xvfb and a Vulkan renderer on the processor). Then --size=800x450 --most=8 --wait=24, and one to three minutes a view

A view that is there already is left alone, so a round that was broken off goes on where it stopped. Each load writes <folder>/load_N.log; what it printed of draw calls, triangles and textures is
gathered in <folder>/costs.json (heaviest view of each zone: `shoot.py costs <folder>`, a table for NOTES.md). Every load goes through tools/harness.py lock (CLAUDE.md).

WHAT IS WAITED FOR. A view first stands 60 frames small (fog, bounced light and shadows come to rest), then `wait` frames. On a card these are frames of a few milliseconds, so the number is larger
than on a processor: people come into their clothes one after another, about two a second, hence 2400 frames for `people`.
"""
import glob
import json
import os
import re
import shlex
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
HOUSE = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(HOUSE))
SCENE = "res://black_ninth.tscn"
ALL = ["gorge", "court", "temple", "kora", "mouth", "under", "deep", "quarters", "dojo", "course", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "shell"]
# what has to be drawn round a zone for its deeds' pictures
ROUND = {"gorge": "gorge,court,shell", "court": "gorge,court,shell", "temple": "temple,kora,mouth,shell", "kora": "temple,kora,mouth,shell", "mouth": "temple,kora,mouth,shell",
         "s2": "s2,s3,s4,shell", "s3": "s2,s3,s4,shell", "s4": "s2,s3,s4,shell", "s5": "s5,s6,shell", "s6": "s5,s6,shell", "s7": "s7,s8,s9,shell", "s8": "s7,s8,s9,shell", "s9": "s7,s8,s9,shell",
         "under": "under,deep", "deep": "under,deep", "quarters": "quarters,court", "dojo": "dojo,course", "course": "dojo,course"}
DRAWN = ["temple,kora,mouth", "s2,s3,s4", "s5,s6,s7", "s8,s9", "under,deep", "quarters", "dojo,course", "shell,court,gorge"]
OPT = {}


def opt(name, default):
    return OPT.get(name, default)


def wanted(rows, words):
    words = [w for q in words for w in q.split(",") if w and w != "all"]
    words = [("0" + w) if re.fullmatch(r"\d[a-z]?", w) else w for w in words]      # (5 is 05)
    return [v for v in rows if not words or any(v["name"].startswith(w + "_") if w[0].isdigit() else w in v["name"] for w in words)]


def program():
    g = opt("godot", os.environ.get("KRATOR_GODOT", "godot"))
    return [g]


def lock(what, args, headless=False, log=None):
    """one Godot run in a lane; returns (exit code, what it printed)"""
    env = dict(os.environ)
    who = opt("who", "gemini gemini/black-ninth")
    front = [sys.executable, os.path.join("tools", "harness.py"), "lock", "--desc", "%s: %s" % (who, what)]
    if not headless and "software" not in OPT:
        front.append("--priority")
    front += ["--lane", "auto" if headless or "software" in OPT else opt("lane", "rtx"),
              "--stall", "60" if headless else "25", "--"]
    run = program()
    if headless:
        run += ["--headless", "--audio-driver", "Dummy"]
    elif "software" in OPT:
        env.setdefault("VK_ICD_FILENAMES", "/opt/lavapipe/lvp_icd.json")
        env.setdefault("KRATOR_VRAM", "none")
        front += ["xvfb-run", "-a", "-s", "-screen 0 1920x1200x24"]
        run += ["--rendering-driver", "vulkan", "--audio-driver", "Dummy"]
    cmd = front + run + ["--path", "godot"] + args
    if "dry" in OPT:
        print(" ".join(shlex.quote(c) for c in cmd))
        return 0, ""
    p = subprocess.run(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    said = p.stdout.decode("utf-8", "replace")
    if log:
        with open(log, "w", encoding="utf-8", newline="\n") as f:
            f.write(said)
    return p.returncode, said


def loads(rows, out, people=False, size=None):
    """rows of views (name, build, zone, eye, at, fov ...) in as few loads as `most` allows; what is there already is left out"""
    most = int(opt("most", 8 if "software" in OPT else 16))
    wait = int(opt("wait", 24 if "software" in OPT else (2400 if people else 240)))
    size = opt("size", size or ("800x450" if "software" in OPT else "1280x720"))
    os.makedirs(out, exist_ok=True)
    by, order = {}, []
    for v in rows:
        pic = os.path.join(out, v["name"] + ".png")
        if os.path.exists(pic) and "again" not in OPT:
            continue
        job = {k: v[k] for k in v if k not in ("name", "build")}
        job.update(wait=wait, hide_ui=True, out=os.path.abspath(pic).replace(os.sep, "/"))
        if v["build"] not in by:
            by[v["build"]] = []
            order.append(v["build"])
        by[v["build"]].append(job)
    n = len(glob.glob(os.path.join(out, "load_*.json")))
    bad = 0
    todo = [(b, by[b][i:i + most]) for b in order for i in range(0, len(by[b]), most)]
    print("%d views in %d loads, %s" % (sum(len(j) for _, j in todo), len(todo), size))
    for build, jobs in todo:
        n += 1
        path = os.path.join(out, "load_%02d.json" % n)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(jobs, f, indent=1)
        t = time.time()
        args = ["--resolution", size, SCENE, "--", "--zones=" + build] + ([] if people else ["--no-crowd"]) + ["--shot-batch=" + os.path.abspath(path).replace(os.sep, "/")] + shlex.split(opt("flags", ""))
        code, said = lock("%d pictures of %s" % (len(jobs), build), args, log=path[:-5] + ".log")
        if "dry" in OPT:
            continue
        made = sum(os.path.exists(j["out"]) and os.path.getmtime(j["out"]) > t for j in jobs)
        bad += len(jobs) - made
        print("%s: %d of %d in %d s (exit %d)" % (build, made, len(jobs), time.time() - t, code))
        for line in sorted(set(re.findall(r"^(?:SCRIPT|USER) ERROR: .*$", said, re.M)))[:5]:
            print("   ", line[:200])
        costs(out, jobs, said)
    return bad


def costs(out, jobs, said):
    f = os.path.join(out, "costs.json")
    have = json.load(open(f, encoding="utf-8")) if os.path.exists(f) else {}
    rows = re.findall(r"^\s*(\S+): (\d+) draw calls, \d+ objects, ([\d.]+) M triangles; (\d+) MB of textures", said, re.M)
    for i, (j, q) in enumerate(zip(jobs, rows)):      # (the first of a load is counted while its shadows are still being drawn for the first time: marked, and left out of the table)
        have[os.path.basename(j["out"])[:-4]] = [q[0], int(q[1]), float(q[2]), int(q[3]), i == 0]
    with open(f, "w", encoding="utf-8", newline="\n") as h:
        json.dump(have, h, indent=0)


def table(folder):
    c = json.load(open(os.path.join(folder, "costs.json"), encoding="utf-8"))
    zone = {q["name"]: q["zone"] for q in read("views.json")}
    best = {}
    for n, (z, calls, tri, tex, first) in c.items():
        z = zone.get(n, z)
        if not first and (z not in best or calls > best[z][1]):
            best[z] = (n, calls, tri, tex)
    print("| Zone | Its heaviest view | Draw calls, shadows included | Triangles, millions | Textures, MB |\n|---|---|---:|---:|---:|")
    for z in ALL:
        if z in best:
            print("| %s | %s | %s | %.1f | %s |" % (z, best[z][0].replace("_", " "), format(best[z][1], ","), best[z][2], format(best[z][3], ",")))


def read(name):
    with open(os.path.join(HOUSE, name), encoding="utf-8") as f:
        return json.load(f)


def deeds(out, words):
    """the walk test knows from where each prompt is offered, and writes a view from there: some eight hundred of them, so say which zones or things"""
    folder = os.path.join(out, "_prompts")
    os.makedirs(folder, exist_ok=True)
    if not glob.glob(os.path.join(folder, "*.json")) or "again" in OPT:
        code, said = lock("from where each prompt is offered", ["--fixed-fps", "60", "--script", "res://tests/black_ninth_walk_test.gd", "--", "--part=reach", "--prompts=" + os.path.abspath(folder).replace(os.sep, "/")],
                          headless=True, log=os.path.join(out, "prompts.log"))
        print("prompts: exit %d, %s" % (code, (re.findall(r"^.*passed.*$", said, re.M) or ["no summary"])[-1].strip()))
    rows = []
    for z in ALL:
        f = os.path.join(folder, z + ".json")
        if os.path.exists(f):
            for v in json.load(open(f, encoding="utf-8")):
                rows.append({"name": re.sub(r"[^A-Za-z0-9_-]", "", v["name"]), "build": ROUND[z], "zone": v["zone"], "eye": [round(q, 3) for q in v["eye"]], "at": [round(q, 3) for q in v["at"]], "fov": v["fov"]})
    return loads(wanted(rows, words), out, size=None if "size" in OPT else ("480x270" if "software" in OPT else "960x540"))


def draw(out):
    os.makedirs(out, exist_ok=True)
    out = os.path.abspath(out)
    plan, cuts, tris = os.path.join(out, "plan.json"), os.path.join(out, "cuts"), os.path.join(out, "tris")
    own = [sys.executable, os.path.join(HERE, "draw_house.py")]
    os.makedirs(tris, exist_ok=True)
    code, said = lock("audit the plan", ["--script", "res://black_ninth/tools/audit_plan.gd", "--", "--dump=" + plan.replace(os.sep, "/")], headless=True, log=os.path.join(out, "plan.log"))
    print("plan: exit %d, %s" % (code, (re.findall(r"^.*fault.*$", said, re.M) or ["?"])[-1].strip()))
    if "dry" not in OPT:
        subprocess.run(own + ["cuts", plan, cuts], check=True, cwd=ROOT)
    for g in DRAWN:
        f = os.path.join(cuts, g.replace(",", "-") + ".json")
        code, _ = lock("cuts through " + g, ["--resolution", "1920x1080", SCENE, "--", "--zones=" + g, "--no-crowd", "--shot-batch=" + f.replace(os.sep, "/")], log=f[:-5] + ".log")
        print("%s: exit %d" % (g, code))
    dump(tris)
    if "dry" not in OPT:
        subprocess.run(own + ["sheets", plan, cuts, os.path.join(HOUSE, "docs"), tris], check=True, cwd=ROOT)
    return 0


def dump(out, groups=("temple,kora,mouth", "court,shell,gorge", "dojo,course,under,quarters,deep", "s2,s3,s4,s5,s6,s7,s8,s9")):
    """the triangles of the whole house as they were laid, for the checkers in godot/sanctum/tools: a folder with <zone>.json, <zone>.bin and one frames.json and lamps.json for all"""
    os.makedirs(out, exist_ok=True)
    whole = {"frames.json": {}, "lamps.json": {}}
    for g in groups:
        code, _ = lock("triangles of " + g, ["--script", "res://sanctum/tools/dump_tris.gd", "--", "--scene=" + SCENE, "--zones=" + g, "--no-gi", "--no-crowd", "--fx-off=sn_folds", "--out=" + os.path.abspath(out).replace(os.sep, "/")],
                       headless=True, log=os.path.join(out, g.replace(",", "-") + ".log"))
        print("triangles of %s: exit %d" % (g, code))
        for f in whole:      # (each run writes these two for its own zones alone)
            p = os.path.join(out, f)
            if os.path.exists(p):
                whole[f].update(json.load(open(p, encoding="utf-8")))
                with open(p, "w", encoding="utf-8", newline="\n") as h:
                    json.dump(whole[f], h)


def sheet(out, pics, cols=2, width=800, names=True):
    from PIL import Image, ImageDraw, ImageFont
    files = []
    for p in pics:
        files += sorted(glob.glob(os.path.join(p, "*.png")) + glob.glob(os.path.join(p, "*.jpg"))) if os.path.isdir(p) else [p]
    try:
        f = ImageFont.truetype("DejaVuSans.ttf", 15)
    except OSError:
        f = ImageFont.load_default()
    ims = []
    for p in files:
        im = Image.open(p).convert("RGB")
        ims.append((os.path.splitext(os.path.basename(p))[0], im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)))
    top = 22 if names else 0
    h = max(i.height for _, i in ims) + top + 4
    rows = -(-len(ims) // cols)
    page = Image.new("RGB", (cols * (width + 4), rows * h), (22, 22, 24))
    d = ImageDraw.Draw(page)
    for n, (name, im) in enumerate(ims):
        x, y = (n % cols) * (width + 4), n // cols * h
        if names:
            d.text((x + 6, y + 3), name, fill=(220, 214, 200), font=f)
        page.paste(im, (x, y + top))
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    page.save(out, quality=88)
    print(out, page.size)


def pairs(out, before, after):
    a = {os.path.splitext(os.path.basename(p))[0]: p for p in glob.glob(os.path.join(before, "*.*")) if p.lower().endswith((".png", ".jpg"))}
    b = {os.path.splitext(os.path.basename(p))[0]: p for p in glob.glob(os.path.join(after, "*.*")) if p.lower().endswith((".png", ".jpg"))}
    both = sorted(set(a) & set(b))
    for i in range(0, len(both), 3):
        sheet(os.path.join(out, "pair_%02d.jpg" % (i // 3)), [p for n in both[i:i + 3] for p in (a[n], b[n])], 2, 800)
    print("%d pairs; only before: %s; only after: %s" % (len(both), " ".join(sorted(set(a) - set(b))) or "none", " ".join(sorted(set(b) - set(a))) or "none"))


def critic(out, views, people):
    from PIL import Image
    if os.path.abspath(out).startswith(ROOT + os.sep):
        sys.exit("outside the repository, please: a critic who looks round in it finds the first one's report")
    how = set()
    for to, frm in (("pics", views), ("people", people), ("drawings", os.path.join(HOUSE, "docs"))):
        os.makedirs(os.path.join(out, to), exist_ok=True)
        files = sorted(glob.glob(os.path.join(frm, "*.png")) + glob.glob(os.path.join(frm, "*.jpg")))
        for p in files:
            im = Image.open(p).convert("RGB")
            if to == "pics":
                how.add("%d by %d" % im.size)
            im.save(os.path.join(out, to, os.path.splitext(os.path.basename(p))[0] + ".jpg"), quality=90)
        print("%s: %d" % (to, len(files)))
    os.makedirs(os.path.join(out, "crops"), exist_ok=True)
    missing = [q["name"] for q in read("views.json") if not os.path.exists(os.path.join(out, "pics", q["name"] + ".jpg"))]
    if missing:
        print("NOT THERE:", " ".join(missing))
    with open(os.path.join(HOUSE, "critique", "BRIEF.md"), encoding="utf-8") as f:
        brief = f.read()
    by = ("by a renderer that works without a graphics card, " if "software" in OPT else "by the game itself on a graphics card, ") + " and ".join(sorted(how))
    with open(os.path.join(out, "BRIEF.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(brief.replace("{HOW}", by))
    for p in (os.path.join(HOUSE, "PLAN.md"), os.path.join(ROOT, "VISUAL-BAR.md")):
        with open(p, encoding="utf-8") as f, open(os.path.join(out, os.path.basename(p)), "w", encoding="utf-8", newline="\n") as g:
            g.write(f.read())


def main(argv):
    words = []
    for a in argv:
        if a.startswith("--"):
            k, _, v = a[2:].partition("=")
            OPT[k] = v or "yes"
        else:
            words.append(a)
    if len(words) < 2:
        sys.exit(__doc__)
    what, out, rest = words[0], words[1], words[2:]
    if what == "views":
        return loads(wanted(read("views.json"), rest), out)
    if what == "people":
        return loads(wanted(read("scenes.json"), rest), out, people=True)
    if what == "deeds":
        return deeds(out, rest)
    if what == "draw":
        return draw(out)
    if what == "dump":
        return dump(out, rest or ("temple,kora,mouth", "court,shell,gorge", "dojo,course,under,quarters,deep", "s2,s3,s4,s5,s6,s7,s8,s9"))
    if what == "costs":
        return table(out)
    if what == "sheet":
        return sheet(out, rest, int(opt("cols", 2)), int(opt("width", 800)))
    if what == "pairs":
        return pairs(out, rest[0], rest[1])
    if what == "critic":
        return critic(out, rest[0], rest[1])
    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(1 if main(sys.argv[1:]) else 0)
