#!/usr/bin/env python3
"""Copy the core files (and core/charactermodels' pieces) the Godot project vendors (res:// cannot reach outside godot/).

    python3 godot/tools/sync_core.py           # copy core -> godot
    python3 godot/tools/sync_core.py --check   # exit 1 and name the files that drifted
    python3 godot/tools/sync_core.py --take core|godot [names...]   # one side over the other, on purpose

A Godot copy that was edited in place holds text its core file has not got: a plain run does not copy core over it, but
names it and exits 1. --take godot <path> then takes its text over into core, --take core <path> copies core over it.

The character data (core/charactermodels/data <-> godot/data/characters) is edited on both sides, so it is never copied
by a plain run: a difference fails both the run and --check until it is taken on purpose (see TWINS below).
"""
import filecmp, os, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
REPO = os.path.dirname(GODOT)
PAIRS = [(f"core/rand/{f}", f"godot/tests/rand/{f}") for f in ("krand.gd", "krand_test.gd", "golden.json")]
PAIRS += [(f"core/tags/{f}", f"godot/tests/tags/{f}") for f in ("ktags.gd", "ktags_test.gd", "golden.json", "ksound.gd", "ksound_test.gd", "golden-sound.json")]
PAIRS += [(f"core/names/{f}", f"godot/tests/names/{f}") for f in ("knames.gd", "knames_test.gd", "names.json", "golden-names.json")]   # KNAMES.person's twin
PAIRS += [("core/rand/krand.gd", "godot/tests/names/krand.gd")]
PAIRS += [(f"core/mask/{f}", f"godot/tests/mask/{f}") for f in ("kmask.gd", "kmask_test.gd", "golden.json", "kmask_distance_test.gd", "golden-distance.json")]
PAIRS += [(f"core/clock/{f}", f"godot/tests/clock/{f}") for f in ("kseason.gd", "kseason_test.gd", "golden-season.json", "kseason_flush_test.gd", "golden-flush.json")]   # KCLOCK.season's twin
PAIRS += [(f"core/biome/{f}", f"godot/tests/fire/{f}") for f in ("kfire.gd", "kfire_test.gd", "golden-fire.json")]   # KFIRE (38-core-fire.js)
PAIRS += [("core/simulation/ksim.gd", "godot/tests/sim/ksim.gd")]   # SIM.pose's twin (its test reads a world's export: tests/dhelv)
PAIRS += [("core/simulation/params/params.json", "godot/krator/sim/params.json")]   # the Sim master's parameter table (KParams, godot/krator/sim/kparams.gd)
PAIRS += [("core/simulation/params/danger.json", "godot/krator/sim/danger.json")]   # region danger: the encounter rule's inputs (xsphere/xs_danger.gd reads it)
PAIRS += [("core/simulation/params/golden-parity.json", "godot/tests/sim/golden-parity.json")]   # KPARAMS.encounterRate's rows, for the GDScript twin's test
PAIRS += [("core/simulation/params/mods.json", "godot/krator/sim/mods.json")]   # stat mods: the catalogue (items.mods in params.json holds the bonus and the fees)
PAIRS += [(f"core/simulation/ride/{f}", f"godot/tests/ride/{f}") for f in ("kride.gd", "kride_test.gd", "golden-ride.json", "golden-ride-ferry.json")]   # riding's twin (PLAN-RIDING.md)
# KField (class_name: the importer godot/krator/field_import.gd uses it from here)
PAIRS += [(f"core/terrain/{f}", f"godot/tests/terrain/{f}") for f in ("kfield.gd", "kfield_test.gd", "golden-field.json",
                                                                           "kstrata.gd", "kstrata_test.gd", "golden-strata.json",
                                                                           "klava.gd", "klava_test.gd", "golden-lava.json",
    "ktherm.gd", "ktherm_test.gd", "golden-therm.json",
    "klamina.gd", "klamina_test.gd", "golden-lamina.json",
    "kstrata_vary.gd", "kstrata_vary_test.gd", "golden-strata-vary.json",
    "kslab.gd", "kslab_test.gd", "golden-slab.json",
    "kstacks.gd", "kstacks_test.gd", "golden-stacks.json")]   # KLava: 46-core-lava.js; KTherm: 47-core-therm.js; KLamina: 35b-core-lamina.js; KStrataVary: 35c-core-strata-vary.js; KSlab: 38d-core-slab.js; KStacks: 37-core-stacks.js
# core/world's relief twins (core/world/PLAN-RELIEF.md P15): WRELIEF, WSMOOTH, WSTREAMS, WLAND (on kstacks.gd above), WRESIDUAL and their golden
PAIRS += [(f"core/world/{f}", f"godot/tests/relief/{f}") for f in ("wrelief.gd", "wmicro.gd", "wresidual.gd", "wsmooth.gd", "wstreams.gd", "wland.gd", "wrelief_test.gd", "wresidual_test.gd", "golden-relief.json")]
# core/world's version 3 hazard & fixture twins (PLAN-HAZARDS.md, PLAN-SETPIECES.md): WHAZ, WFIX and their golden vectors
PAIRS += [(f"core/world/{f}", f"godot/tests/world_plan/{f}") for f in ("whaz.gd", "wfix.gd", "world_plan_test.gd", "golden-world-plan.json")]
# kits/resources' node field (KResField), its test and vectors, the geology it reads, and krand.gd beside it (it preloads it)
PAIRS += [(f"kits/resources/godot/{f}", f"godot/tests/resources/{f}") for f in ("kres_field.gd", "kres_field_test.gd", "golden-field.json")]
PAIRS += [("kits/resources/data/geology.json", "godot/tests/resources/geology.json"), ("core/rand/krand.gd", "godot/tests/resources/krand.gd")]
# core/kits: multi-kit manifest, KratorKits GDScript twin and golden vectors (MULTI-KIT-SCOPE.md Phase 4)
PAIRS += [(f"core/kits/{f}", f"godot/tests/kits/{f}") for f in ("kkit.gd", "kkit_test.gd", "golden-kits.json")]
PAIRS += [("kits/kits-manifest.json", "godot/data/kits/kits-manifest.json")]
# core/water/tide: KratorTide (KTIDE) GDScript 4.7.2 twin, headless test and 92-day golden vectors
PAIRS += [(f"core/water/tide/{f}", f"godot/tests/water/{f}") for f in ("ktide.gd", "ktide_test.gd", "golden-tide.json")]
# core/water/ext: KratorTsunami (WATER.tsunami) GDScript 4.7.2 twin, headless test and golden vectors
PAIRS += [(f"core/water/ext/{f}", f"godot/tests/water/{f}") for f in ("ktsunami.gd", "ktsunami_test.gd", "golden-tsunami.json")]
# core/audio: the directors' twins (KCUE, KSOUNDSCAPE, KMUSIC; PLAN.md step A7), their parity test and golden vectors, the records
# they read, and krand.gd beside them (they preload it). The game's audio hosts preload them from res://tests/audio/.
PAIRS += [(f"core/audio/{f}", f"godot/tests/audio/{f}") for f in ("kaudio_js.gd", "kcue.gd", "ksoundscape.gd", "kmusic.gd", "kaudio_test.gd", "golden-audio.json")]
PAIRS += [(f"core/audio/data/{f}", f"godot/tests/audio/{f}") for f in ("soundscapes.json", "music.json", "events.json")]
PAIRS += [("core/rand/krand.gd", "godot/tests/audio/krand.gd")]
# Character data: TWINS, written on both sides and never copied by a plain run. Godot's Character Lab saves to
# godot/data/characters; the Python tools, the browser labs' builds and the sessions (audio's combat-cues, the Sim's
# activities, props) write core/charactermodels/data. A one-way copy (godot -> core, 2026-11-29 to 2026-12-04) overwrote
# core-side edits twice. Now a plain run and --check both fail while a pair differs, naming the side changed last; the
# editor brings the other side in step on purpose:
#     python3 godot/tools/sync_core.py --take core  [names...]    # core/charactermodels/data -> godot/data/characters
#     python3 godot/tools/sync_core.py --take godot [names...]    # godot/data/characters -> core/charactermodels/data
# (names: a file's base name, e.g. combat-cues, or its path; none = every twin that differs, and never one of the plain
# copies above: those are taken by name alone). test_all runs --check.
_CH = "core/charactermodels"
_GCH = "godot/data/characters"
_BODIES = sorted(b for b in os.listdir(os.path.join(REPO, _GCH)) if b.startswith("mpfb_") and os.path.isdir(os.path.join(REPO, _GCH, b)))
TWINS = [(f"{_CH}/data/{b}/{f}.json", f"{_GCH}/{b}/{f}.json") for b in _BODIES for f in ("skeleton", "kit")]
TWINS += [(f"{_CH}/data/{f}.json", f"{_GCH}/{f}.json")
          for f in ("peoples", "clips", "props", "posture", "fur", "activities", "combat-links",
                    "sliders", "comments", "anim_reviews", "combat-cues", "donors")
          if os.path.exists(os.path.join(REPO, _GCH, f"{f}.json")) or os.path.exists(os.path.join(REPO, _CH, "data", f"{f}.json"))]
TWINS += [(f"{_CH}/tests/golden-mpfb.json", f"{_GCH}/golden-mpfb.json")]
# Piece GLBs & GSH1 shapes (gitignored): seed missing legacy pieces into godot/data/characters/pieces/ ONLY when
# not yet present in godot/data/characters/pieces/, so Godot-native 1K PBR re-bakes are never overwritten by 512px WebGL pieces!
_PP = os.path.join(REPO, _CH, "pieces", "props")
PAIRS += [(f"{_CH}/pieces/props/{f}", f"{_GCH}/pieces/props/{f}")
          for f in (sorted(os.listdir(_PP)) if os.path.isdir(_PP) else [])
          if f.endswith(".glb") and not os.path.exists(os.path.join(REPO, _GCH, "pieces", "props", f))]
for _b in _BODIES:
    _pd = os.path.join(REPO, _CH, "pieces", _b)
    if os.path.isdir(_pd):
        PAIRS += [(f"{_CH}/pieces/{_b}/{f}", f"{_GCH}/pieces/{_b}/{f}")
                  for f in sorted(os.listdir(_pd))
                  if (f.endswith(".glb") or f.endswith(".gshapes.bin"))
                  and not os.path.exists(os.path.join(REPO, _GCH, "pieces", _b, f))]
for _src, _dst in ((f"{_CH}/pieces/phil.glb", f"{_GCH}/phil.glb"),
                   (f"{_CH}/pieces/vehicles/fauna_rigged.glb", "godot/data/vehicles/fauna_rigged.glb"),
                   (f"{_CH}/pieces/vehicles/xanadu_palanquin.glb", "godot/data/vehicles/xanadu_palanquin.glb")):
    if os.path.exists(os.path.join(REPO, _src)) and not os.path.exists(os.path.join(REPO, _dst)):
        PAIRS.append((_src, _dst))

def _same(a, b):
    pa, pb = os.path.join(REPO, a), os.path.join(REPO, b)
    return os.path.exists(pa) and os.path.exists(pb) and filecmp.cmp(pa, pb, shallow=False)


def _git(*a):
    import subprocess
    return subprocess.run(["git", *a], cwd=REPO, capture_output=True, text=True).stdout.strip()


def _last(path):
    """(time, 'hash date') of the last commit that changed a file, (0, 'never committed') without one"""
    t = _git("log", "-1", "--format=%ct %h %cs", "--", path)
    return (int(t.split()[0]), t.split(None, 1)[1]) if t else (0, "never committed")


def _changed(path):
    """when a file last changed: 'uncommitted' if the working tree differs from HEAD, else its last commit's date"""
    if not os.path.exists(os.path.join(REPO, path)):
        return (0, "missing")
    return (9e12, "uncommitted") if _git("status", "--porcelain", "--", path) else _last(path)


def _ahead(c, g):
    """Why core may not go over a Godot copy that differs from it, '' when it may: the copy may have been edited in place.
    Either in a commit no earlier than core's last (the same one, as in a shallow clone, does not say which is newer), and
    then whatever has been done to core since; or in this checkout, after core was."""
    if not os.path.exists(os.path.join(REPO, g)):
        return ""
    (tc, at_c), (tg, at_g) = _last(c), _last(g)
    in_c, in_g = (_git("rev-parse", "-q", "--verify", "HEAD:" + p) for p in (c, g))
    if in_g and in_g != in_c and tg >= tc:
        return f"last changed in {at_g}; core: {at_c}"
    here_c, here_g = (_git("status", "--porcelain", "--", p) for p in (c, g))
    if here_g and (not here_c or os.path.getmtime(os.path.join(REPO, g)) > os.path.getmtime(os.path.join(REPO, c))):
        return "edited here, after core"
    return ""


twin_drift = [(c, g) for c, g in TWINS if not _same(c, g)]
if "--take" in sys.argv:
    k = sys.argv.index("--take")
    side = sys.argv[k + 1] if k + 1 < len(sys.argv) else ""
    if side not in ("core", "godot"):
        sys.exit("sync_core: --take core|godot [names...]")
    names = {n.replace("\\", "/") for n in sys.argv[k + 2:] if not n.startswith("--")}
    plain = [(c, g) for c, g in PAIRS if os.path.exists(os.path.join(REPO, g)) and not _same(c, g)] if names else []
    for c, g in twin_drift + plain:
        if names and not names & {os.path.splitext(os.path.basename(c))[0], c, g}:
            continue
        a, b = (c, g) if side == "core" else (g, c)
        os.makedirs(os.path.dirname(os.path.join(REPO, b)), exist_ok=True)
        shutil.copyfile(os.path.join(REPO, a), os.path.join(REPO, b))
        print(f"took {a} -> {b}")
    sys.exit(0)
for c, g in twin_drift:
    tc, tg = _changed(c), _changed(g)
    newer = "core" if tc[0] > tg[0] else "godot" if tg[0] > tc[0] else "?"
    print(f"twin drift: {c} ({tc[1]}) and {g} ({tg[1]}) differ; changed last: {newer}. "
          f"Bring the other side in step: --take {newer if newer != '?' else 'core|godot'} "
          f"{os.path.splitext(os.path.basename(c))[0]} (or merge by hand)")

drift = [(a, b) for a, b in PAIRS if not os.path.exists(os.path.join(REPO, b))
         or not filecmp.cmp(os.path.join(REPO, a), os.path.join(REPO, b), shallow=False)]
if "--check" in sys.argv:
    for a, b in drift:
        why = _ahead(a, b)
        print(f"drift: {b} differs from {a}" + (f", which may not have all its text ({why})" if why else ""))
    sys.exit(1 if drift or twin_drift else 0)
kept = 0
for a, b in drift:
    why = _ahead(a, b)
    if why:
        kept += 1
        print(f"not copied: {b} may hold text that {a} has not got ({why}). Compare them, then take its text over into "
              f"core (--take godot {b}) or copy core over it (--take core {b})")
        continue
    os.makedirs(os.path.dirname(os.path.join(REPO, b)), exist_ok=True)
    shutil.copyfile(os.path.join(REPO, a), os.path.join(REPO, b))
    print(f"copied {a} -> {b}")
print("in step" if not drift else f"{len(drift) - kept} copied")
left = ([f"{kept} Godot cop{'y' if kept == 1 else 'ies'} may be ahead of core"] if kept else []) + \
       ([f"{len(twin_drift)} character data twin(s) differ"] if twin_drift else [])
if left:
    sys.exit(f"sync_core: {' and '.join(left)} (above); not copied")
