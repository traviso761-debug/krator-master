# The character kit in Krator

Start at `core/charactermodels/README.md` (the pipeline table, the record format, every system), then `KNOWN_ISSUES.md`
(what is accepted as is: don't "fix" those without asking) and `INDEX.md` (fragments and their sections).

## Where things are

The module was `kits/characters` until 2026-10-16. It is a core module that is also a build: `tools/make_index.py` and
`tools/audit_port.py` list it through `CORE_BUILDS`, `.gitattributes` keeps its `dist/*.html` in LFS, and CI
(`tools/test_all.py`) runs `tests/test-rig.js` but not its build (the pieces are gitignored). Its roadmap (citizens'
bodies, activities to clips, the quality pass) is in its README and GODOT-PLAN.md Phase 5.

| Path | What |
|---|---|
| `core/charactermodels/tools/garments/` | Pure-Python procedural garment & forged-plate compiler (`core.py`, `paint.py`, `types/plate_forge.py`, `cultures/*.py` across 35+ cultures) — supersedes legacy Blender `make_garments.py` for new wardrobes |
| `godot/tools/godot_native_garments/` | Godot-native 1K PBR + `ORM` + `TANGENT` + `GSH1` compiler (`compiler.py`, `merge_native_overlay.py`, `*_native.py`) -> `godot/data/characters/` (`KCharNativeKits`) |
| `core/charactermodels/tools/mpfb_build.py` | Blender: builds base MPFB2 bodies and exports base GLBs + per-slider deltas (`morphs.npz`) when base rigs/sliders change |
| `core/charactermodels/tools/make_garments.py` | Legacy Blender loft generator (retained for early 8-culture historical builds; use `tools/garments/` or `godot_native_garments/` for new work) |
| `core/charactermodels/tools/make_mpfb.py` | packs each GLB (textures, alpha, hide sets, morph binaries, Godot `GSH1` `.gshapes.bin`), retargets the clips |
| `core/charactermodels/tools/giant.py`, `mods.py`, `arms2.py` | the giants; arm and gill mods; the lower-arm joints |
| `core/charactermodels/tools/make_props.py` | hand-held props & additive `intake_new_meshy_arms.py` / `build_arsenal_*.py` builders, modelled in the grip frame |
| `core/charactermodels/tools/meshy.py` | Meshy API (rigid hero masks/weapons/shields, beasts, animation library); key from `MESHY_API_KEY_FILE` |
| `core/charactermodels/data/` | sliders, peoples, clips, activities, combat-links, props, posture, per-body kits and skeletons (mirrored to `godot/data/characters/`) |
| `godot/character_lab.tscn`, `godot/character_lab.gd` | **Godot-native Character Lab & Kenshi+ Combat Arena** (primary target as browser HTML labs phase out) |
| `core/charactermodels/src/` | legacy browser HTML lab fragments (`10-rig.js`, `50-figure.js`, `75-extraplanar.js`, `90-editor.js`, `92-animlab.js`, `93-armslab.js`, `94-combat-duel.js`) — entering feature-freeze/phase-out in favor of `godot/character_lab.tscn` |
| `godot/krator/character/` | Godot character runtime (`kchar.gd`, `kchar_figure.gd`, `kchar_native_kits.gd`, `kchar_push.gdshader`, `kchar_skin.gdshader`, `kchar_fur.gdshader`, `kchar_extraplanar.gdshader`) |
| `core/charactermodels/data/fur.json`, `tools/fur.py` | the fur shells' look; the garments' fur rows derived from built pieces (`make_garments.py fur_of` writes them for new ones) |
| `core/charactermodels/prompt-clothes.md` | texture gaps and generation prompts for clothing fabrics |
| `core/materials/library/` | the shared texture sets the garments take (`FABRIC`, `FABRIC_OF`) |

## Commands

```
# asset half (Blender; see setup.md)
blender -b --python tools/make_garments.py -- male|female [--only ids] [--render dir]
blender -b --python tools/mpfb_build.py -- male <export dir>
python3 tools/make_mpfb.py male|female <export dir>
python3 tools/make_mpfb.py giant <the man's export dir>
# a few new garments alone (no whole library here): the base and them, merged into the kit as it stands
blender -b --python tools/mpfb_build.py -- male <export dir> --only <ids>
python3 tools/make_mpfb.py male <export dir> --merge

# pages and checks (in core/charactermodels)
python3 build.py [--thumbs]
python3 verify.py dist/animation-lab.html --assert
python3 verify.py dist/cosmetic-lab.html --assert
node tests/make-golden.js          # the golden records both runtimes must match

# Godot twin (repo root)
python3 godot/tools/sync_core.py   # copies the vendored core files; add new data files to its TWINS list
# data/*.json is edited on BOTH sides (Godot's Character Lab saves to godot/data/characters): it is never copied by a
# plain run, which fails while a pair differs. Edit both, or take one side on purpose:
python3 godot/tools/sync_core.py --take core combat-cues   # or --take godot <name>
godot --headless --path godot --script res://tests/character/kchar_test.gd
```

A turntable or preview that only calls `fig.apply()` shows empty hands: `apply()` leaves props alone, so call
`fig.hold()` for the record's hold too (`godot/tests/character/hero_turnaround.gd` does since a812ab9e6; check any other
preview script). (sweep 2026-12-16, bandit-outfits)

## Adding something that both runtimes read

A new data file: add it to `build.py`'s data dict and inputs, set the static on `KCharFigure` in both pages' scripts
before any figure is built, add it to `sync_core.py`'s list, and load it in `kchar_figure.gd`'s `load_body`. Tag it
`[G data]` in the README's file table.

## Before each commit

1. Both verify runs, the golden, the Godot test.
2. `python3 tools/audit_port.py core/charactermodels` and `python3 tools/make_index.py` (repo root); then
   `git checkout settlements/` (those tools touch unrelated files).
3. `git diff --cached | grep -cE "ms[y]_[A-Za-z0-9]{8,}"` must print 0.
4. No uncommitted changes left at the end of a turn: restore stale generated outputs with `git checkout` rather
   than committing them.

## Publishing

The two labs are artifacts with their pieces served beside the page. A page-only change republishes the page file.
Changed pieces: diff `build-manifest.json` against the commit of the last publish and send those files in batches under
about 55 MB. Never remove a published file an older loader still reads until its replacement is up (section 11 of
pitfalls.md).
