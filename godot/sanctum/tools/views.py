#!/usr/bin/env python3
"""THE STANDARD SET: the 66 views of `sanctum/views.json` (65 of them were what the critics were given; 24b, coming in to the Forum, is of the last round), as batches for the scene's own camera.

    python3 godot/sanctum/tools/views.py <out dir> [05,22b,roof ...] [--size=1280x720]

Another house on the same machinery: --views=godot/black_ninth/views.json --scene=res://black_ninth.tscn --house="the Black Ninth"
Writes one batch for each group of zones that has to be built together (a room is shot with everything one sees from it, or its windows are black and its
sun has no neighbour to stop it) and prints the command that takes it. Shoot the same set after every round: a mend that spoils another room shows in it.
Without a GPU put `xvfb-run -a -s "-screen 0 1920x1200x24"` before `godot`; about an hour for all of them, a view every half minute.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def main(a):
    opt = dict(q[2:].split("=", 1) for q in a if q.startswith("--"))
    a = [q for q in a if not q.startswith("--")]
    if not a:
        sys.exit(__doc__)
    out = os.path.abspath(a[0])
    want = [w for q in a[1:] for w in q.split(",") if w]
    with open(opt.get("views", os.path.join(HERE, "..", "views.json")), encoding="utf-8") as f:
        views = json.load(f)
    views = [v for v in views if not want or any(v["name"].startswith(w + "_") if w[0].isdigit() else w in v["name"] for w in want)]
    os.makedirs(out, exist_ok=True)
    by = {}
    for v in views:
        job = {k: v[k] for k in v if k not in ("name", "build")}
        job.update(wait=24, hide_ui=True, out=os.path.join(out, v["name"] + ".png").replace(os.sep, "/"))
        by.setdefault(v["build"], []).append(job)
    for n, (build, jobs) in enumerate(by.items(), 1):
        path = os.path.join(out, "batch_%d.json" % n).replace(os.sep, "/")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(jobs, f, indent=1)
        print('python3 tools/harness.py lock --desc "%s, views %d of %d" --priority --lane rtx --stall 10 -- godot --path godot --resolution %s '
              "%s -- --zones=%s --shot-batch=%s" % (opt.get("house", "the Sanctum"), n, len(by), opt.get("size", "1280x720"), opt.get("scene", "res://sanctum.tscn"), build, path))
    print("%d views" % len(views))


main(sys.argv[1:])
