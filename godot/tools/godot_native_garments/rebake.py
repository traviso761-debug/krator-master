"""Bake a few pieces again after a fix to the garment code, without running their cultures' whole scripts.

    python godot/tools/godot_native_garments/rebake.py --rings          every piece with a plate that goes all the way round
    python godot/tools/godot_native_garments/rebake.py --rings --dry    ... only say which they are
    python godot/tools/godot_native_garments/rebake.py --only=eternian_native --rings

The pieces are not in Git (godot/data/characters/pieces/), so a fix to the code that draws them reaches a machine only by baking there.
A culture's own script takes minutes and writes its manifest anew; this writes the named pieces' `.glb` and `.gshapes.bin` and nothing else.
The folder can be hard-linked into other worktrees (CLAUDE.md): a piece is taken away before it is written, so the others keep theirs, and it is put
back as it was if the bake fails.

`--rings` (2026-12-25): a plate whose grid goes once round (a straw hat's cone, a brim) was closed like an open one, with an edge at each end, and
every such hat had a slice missing. `solidify_plate_grid` closes them now and marks them (`Part.col_weld`), which is how this finds them: the
pieces are built up to their compiler and only those with a marked part go into it."""
import importlib
import inspect
import json
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHARS = HERE.parents[1] / "data" / "characters"
BODY = {"m": "mpfb_male", "f": "mpfb_female"}


def _eternian(M, sex):
    with M.eternian_bti_pbr_scope():
        M.set_body(BODY[sex])
        for culture, prefix, specs in (("eternian", "etn", M.get_eternian_tier_specs()), ("battered_isle", "bti", M.get_battered_isle_tier_specs())):
            for _tid, _share, _label, spec in specs:
                M.build_head_slot(culture, f"{prefix}_{sex}_{spec['slug']}_head", spec["head_label"], spec)


def _order_of_battle(M, sex):
    with M.lib.cultural_motif_scope(M.ep.ETNO_HEX, M.ep.ETNO_PATTERNS), M.ep.etno_pbr_hook():
        M.set_body(BODY[sex])
        M.build_all_for_sex(sex, only_tids={"archivist"})


def _cflit(M, sex):
    with M.fleetborn_pbr_scope():
        M.set_body(BODY[sex])
        for _tid, _share, _label, spec in M.get_cflit_qbon_tier_specs():
            M.build_head_slot(M.CULTURE_ID, f"{M.PREFIX}_{sex}_{spec['slug']}_head", spec["head_label"], spec)


def _islanders(M, sex):
    M.set_body(BODY[sex])
    with M.islander_pbr_scope():
        for _tid, _share, _label, spec in M.get_islanders_22_specs():
            if not spec.get("bespoke_heri"):
                M.build_islander_head(M.CULTURE_ID, f"{M.PREFIX}_{sex}_{spec['slug']}_head", spec["head_label"], spec)


def _throne(M, sex):
    M.set_body(BODY[sex])
    with M.islander_pbr_scope(palette_extra=M.TK_HERO_PALETTE, pattern_extra=M.VERIFIED_TK_PATTERNS):
        for culture, prefix, _tid, _label, _zero_iron, spec in M.get_all_10_specs():
            M.build_throne_hero_head(culture, f"{prefix}_{sex}_{spec['slug']}_head", spec["head_label"], spec)


def _kulanewa(M, sex):
    with M.kln_compiler_scope():
        M.set_body(BODY[sex])
        M.build_kln_tier("suudme_tide_pilot", sex)


def _hykkousoi(M, sex):
    with M.hykkousoi_motif_scope():
        M.set_body(BODY[sex])
        M.build_hykkousoi_for_sex(sex)


# the script, the function every piece of it goes through ("ep." = in the module it calls that), what builds its pieces
RUNS = {
    "eternian_native": ("compile_piece", _eternian),
    "eternian_order_of_battle_native": ("ep.compile_etno_piece", _order_of_battle),
    "cflit_qbon_native": ("compile_piece", _cflit),
    "islanders_full_native": ("compile_v2_piece", _islanders),
    "throne_kipuka_heroes_native": ("compile_v2_piece", _throne),
    "kulanewa_native": ("compile_kln_piece", _kulanewa),
    "hykkousoi_native": ("_hyk_compile", _hykkousoi),
}


def _flat(parts):
    for p in parts:
        if isinstance(p, (list, tuple)):
            yield from _flat(p)
        else:
            yield p


def run(job):
    """One script for one sex: its name, the sex, [(piece, what was done)], how long it took, and why it stopped if it did."""
    done, t0 = [], time.perf_counter()
    try:
        _run(done, *job)
        why = ""
    except Exception as e:      # (a script whose pattern sheets are not on this machine does not keep the others from their hats)
        why = f"{type(e).__name__}: {e}"
    return job[0], job[1], done, time.perf_counter() - t0, why


def _run(done, name, sex, dry):
    for p in (HERE, HERE.parent, HERE.parents[2] / "core" / "charactermodels" / "tools"):
        if str(p) not in sys.path:
            sys.path.insert(0, str(p))
    if "--rebuild" not in sys.argv:
        sys.argv.append("--rebuild")      # (kulanewa_native keeps a cache of its own)
    M = importlib.import_module(name)
    where, builder = RUNS[name]
    holder = M
    *path, func = where.split(".")
    for q in path:
        holder = getattr(holder, q)
    real = getattr(holder, func)
    sig = inspect.signature(real)
    recorded = {}
    for f in (CHARS / BODY[sex] / "kit.json", CHARS / BODY[sex] / "kit_godot_native.json"):
        if f.exists():
            recorded.update({i["id"]: i for i in json.loads(f.read_text(encoding="utf-8"))["items"]})

    def only_rings(*a, **k):
        q = sig.bind(*a, **k).arguments
        gid, body = q["gid"], BODY[sex]
        if not any(getattr(p, "col_weld", None) for p in _flat(q["parts"])):
            return dict(recorded.get(gid) or {"id": gid, "slot": q["slot"], "glb": f"pieces/{body}/{gid}.glb"})
        if gid not in recorded:
            done.append((gid, "in no kit: left alone"))
            return {"id": gid, "slot": q["slot"], "glb": f"pieces/{body}/{gid}.glb"}
        if dry:
            done.append((gid, "would be baked"))
            return dict(recorded[gid])
        files = [CHARS / "pieces" / body / f"{gid}{ext}" for ext in (".glb", ".gshapes.bin")]
        was = {f: f.read_bytes() for f in files if f.exists()}
        for f in was:
            f.unlink()
        try:
            ent = real(*a, **k)
        except BaseException:
            for f, b in was.items():
                f.write_bytes(b)
            raise
        new = sorted(x for x in ("slot", "covers_hair", "covers_face", "hide_parts", "open_torso", "detail_layer") if (ent.get(x) or None) != (recorded[gid].get(x) or None))
        done.append((gid, "baked" + (" (its record says otherwise about: %s)" % ", ".join(new) if new else "")))
        return ent

    setattr(holder, func, only_rings)
    try:
        builder(M, sex)
    finally:
        setattr(holder, func, real)


def main():
    args = sys.argv[1:]
    if "--rings" not in args:
        raise SystemExit(__doc__)
    names = [n for n in RUNS if not any(a.startswith("--only=") for a in args) or any(a.startswith("--only=") and n in a[7:].split(",") for a in args)]
    jobs = [(n, s, "--dry" in args) for n in names for s in "mf"]
    t0, n, bad = time.perf_counter(), 0, 0
    with ProcessPoolExecutor(max_workers=min(3, len(jobs))) as pool:
        for name, sex, done, sec, why in pool.map(run, jobs):
            print(f"{name}, {BODY[sex]} ({sec:.0f} s)")
            for gid, what in done:
                print(f"    {gid}: {what}")
                n += what.startswith("baked")
            if why:
                print(f"    STOPPED: {why}")
                bad += 1
    print(f"{n} pieces baked in {time.perf_counter() - t0:.0f} s" + (f"; {bad} of {len(jobs)} runs stopped before their end" if bad else ""))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
