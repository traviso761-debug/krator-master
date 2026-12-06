# The Warden cliff-town kit

The Warden Tribe's buildings on the South Rim's risers (`openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` section 3): the Hall of
Heroes' eastward offshoot, building in three grammars at once: Indian rock-cut chaitya facades, Mesa Verde cliff rooms with the
Hall's round kivas, and their own ochre-roofed eight-sided platforms, with stilt galleries, suspension bridges and counterweight
hoists joining the benches. The plan is `PLAN.md` (its "Core adoption" first).

```
python3 tools/build.py kits/warden-cliff          # dist/warden-cliff.html: the sheet (plus its tex sidecar)
python3 kits/warden-cliff/verify.py kits/warden-cliff/dist/warden-cliff.html --assert
KRATOR_GL=gpu python3 tools/harness.py lock --lane arc -- python3 kits/warden-cliff/verify.py kits/warden-cliff/dist/warden-cliff.html --all-views
```

## The sheet (2026-12-05)

Four rows, sixteen placements: the platforms (four variants); the chaitya portals and the kivas; the alcove pueblos and the
galleries; the bridges and the hoists. `PLAN.md` has the table of defs and variants.

**Real sizes:** people 1.75 m; doors 2.1 m (the T-doors 2.1 m, the chaitya's 2.2 m); rails 1.05 m; stair rises 0.15-0.18 m;
the kiva's numbers are round_kiva's (radius 3.2-7 m, wall 2.2-4 m, a 0.95 m hatch).

**Host API** (so far): `WD.oct(v)`, `WD.chaitya(v)`, `WD.alcove(v)` with `WD.alcovePlan(v)`, `WD.kiva(v)`, `WD.gallery(v)`,
`WD.bridge(v)`, `WD.hoist(v)`: each piece's record (plain data, `src/44-wd-plan.js`, `[G data]`), with its `parts` (what
core/tags registers) and its `box`. The defs `wd-octagon`, `wd-chaitya`, `wd-alcove`, `wd-kiva`, `wd-gallery`, `wd-bridge`,
`wd-hoist` through `place(key, x, z, ry, {v})`.

**The kiva is the Hall's** (`kits/kimr/src/45-km-kiva.js`, read in place: `kmKivaRec`, `kmKiva`, and the ladder `kmRails`): this
kit passes its own material keys (`WD_KIVA_KEYS`) and draws nothing of the kiva itself.

## Read in place, never copied

`core/engine`, `core/pueblo`, `core/rand`, `core/space`, `core/tags`, `core/materials/record`, `core/furnish`, `core/atmos`,
`core/door`, `core/host`, the placeholder sky, and `kits/kimr/src/45-km-kiva.js`. See `PLAN.md`, "Core adoption".
