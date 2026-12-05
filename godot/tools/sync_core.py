#!/usr/bin/env python3
"""Copy the core files (and core/charactermodels' pieces) the Godot project vendors (res:// cannot reach outside godot/).

    python3 godot/tools/sync_core.py           # copy core -> godot
    python3 godot/tools/sync_core.py --check   # exit 1 and name the files that drifted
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
# Character data: godot/data/characters/ is now the SINGLE CANONICAL HOME (HTML character viewers are phasing out
# in favor of res://character_lab.tscn). Sync character JSONs ONE-WAY from godot/data/characters -> core/charactermodels/data
# so legacy scripts stay in step without ever overwriting Godot-saved peoples/props/posture/comments/kits.
_CH = "core/charactermodels"
_GCH = "godot/data/characters"
_BODIES = sorted(b for b in os.listdir(os.path.join(REPO, _GCH)) if b.startswith("mpfb_") and os.path.isdir(os.path.join(REPO, _GCH, b)))
PAIRS += [(f"{_GCH}/{b}/{f}.json", f"{_CH}/data/{b}/{f}.json") for b in _BODIES for f in ("skeleton", "kit")]
PAIRS += [(f"{_GCH}/{f}.json", f"{_CH}/data/{f}.json")
          for f in ("peoples", "clips", "props", "posture", "fur", "activities", "combat-links",
                    "sliders", "comments", "anim_reviews", "combat-cues", "donors")
          if os.path.exists(os.path.join(REPO, _GCH, f"{f}.json"))]
PAIRS += [(f"{_GCH}/golden-mpfb.json", f"{_CH}/tests/golden-mpfb.json")]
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

drift = [(a, b) for a, b in PAIRS if not os.path.exists(os.path.join(REPO, b))
         or not filecmp.cmp(os.path.join(REPO, a), os.path.join(REPO, b), shallow=False)]
if "--check" in sys.argv:
    for a, b in drift:
        print(f"drift: {b} differs from {a}")
    sys.exit(1 if drift else 0)
for a, b in drift:
    os.makedirs(os.path.dirname(os.path.join(REPO, b)), exist_ok=True)
    shutil.copyfile(os.path.join(REPO, a), os.path.join(REPO, b))
    print(f"copied {a} -> {b}")
print("in step" if not drift else f"{len(drift)} copied")
