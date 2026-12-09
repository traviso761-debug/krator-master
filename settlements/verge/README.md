# Verge

Twin cities at the far southeast of the crater, where the high desert's river falls about 860 m down seven cataracts
into the Eastern Abyss, at the easiest descent from the western trade routes to the abyssal floor. **Upper Verge**
fills the canyon floor at the top: it is run by a governor sent from Iziz and built in the Iziz Vernacular. **Lower
Verge** spreads round the plunge pool and the river at the bottom: it is run by a mayor its residents elect and is
built in the Yuni and Eastern Abyssal styles, like Locus. The two cities are joined by a switchback trail of about 16 long,
irregular legs and about 7 km, with a toll house and a small palisade at each end and four rest stops at the 200, 400, 600 and 800 m marks
of the descent. The rusted, broken remnants of an Ancient funicular run steeply down the same spur's north edge, above the gorge. Salt
lakes lie far to the east. Upper Verge has about 1,140 buildings packed into the canyon, Lower Verge about 1,520 strung
along the river highway on the floor.

**The streets and lots are core/city's** (2026-10-15; `core/city/README.md`), the street and alley infill Voth is laid
out with, one instance a level (`src/70-verge-place.js` `cityPlan`). Avenues are routed over the ground from the market
and the trailhead to each landmark's door (`KCITY.site.routeAvenues`): they keep to the floor (no stretch steeper than
20%, none climbing above both its ends: the `avenues-keep-to-the-floor` check), merge where two would run within 30 m
(`avenues-merge`), and bridge the river where they must. Main streets, side streets, alleys and the lots along them are
the module's steps 7-12. Lower Verge's edge is a ragged ring round the trailhead, a corridor along the highway and a
disc round each landmark. This is a new layout, not the grown lanes' (840 and 728 buildings, 1,668 short streets): the
landmarks are hunted as before, and the record ids, doors and the sim's places are kept.

`DESIGN.md` reads the brief back as decisions. `API.md` is the contract every fragment keeps. `KNOWN_ISSUES.md` lists
what is still open. `PORT.md` says how each fragment reaches Godot.

## What Verge owns, and what it reads from home

Verge's `src/` holds only its host: the layout, the stage, the placement, the life layer, the probe and the take (the camera,
the loop, the panel and the inspector are `core/host`'s).
Every kit, biome and core module is **read from its own folder at build time**, never copied. A building added for Verge
went into its culture's kit and interior set, so it is there for every other build:

| From | What | Added for Verge |
|---|---|---|
| `settlements/iziz/src` (the IZV bundle) | the Iziz Vernacular kit with its Ancients core | `74b-vern-frontier.js`: the governor's palace, the guard tower and barracks, the watch house, the toll house, the palisade and its gate, the mustering ground, the **rest stop** (cut into the rock, or built out on a cliff) |
| `kits/ancients/src` (in the IZV bundle) | the Ancients kit | `8ap-funicular.js`: the funicular ruin (plan as data, draw through the kit) |
| `settlements/locus/src` (the YKIT bundle) | the Yuni base assets, the Locus kit, the Eastern Abyssal kit, the Yuni engine's night light | `65-abyss-75-verge.js`: the **Mayor's compound**, the guard tower, the toll house, the palisade and its gate |
| `kits/interiors/sets` | the interiors of every building | `iziz.js` (all 36 vernacular keys), `yuni.js` (the Yuni assets Verge places), additions to `abyss.js` |
| `kits/catalog` | the furniture, through `core/furnish` | none |
| `biomes/sedesert`, `biomes/eastabyss` | the flora and fauna: the plateau and canyon, the abyss floor | deer and coyotes (sedesert), flamingos and frilled lizards (eastabyss) |
| `core/` | rand, walk, sched, clock, mask, tags, furnish, biome, host (minimap) | none |
| `settlements/locus/src/21-sky.js`, `82-daynight.js` | the lighting system (vendored copies `81`, `82`) | none |

## Build and verify

```
cd settlements/verge
python3 build.py                                   # dist/verge.html; port lint, syntax check
python3 verify.py dist/verge.html --assert         # the error panel, the counters, the checks and their negatives
python3 verify.py dist/verge.html --views "On the trail,The plunge pool" --hour 21 --out shots
python3 verify.py dist/verge.html --export ../../godot/data/verge   # the Godot export (below)
node tests/test-layout.js                          # the layout in node: no browser, no THREE
```

`?flora=0` skips the biomes and `?interiors=0` skips the furnishing, for a quick look.
`?hour=21` sets the clock and `?time=run` starts it.
`?furnishR=500` furnishes interiors out to 500 m from the camera; the default is 320 m.

A headless load takes 2 to 4 minutes under SwiftShader with everything on (about 40 s with
`flora=0&interiors=0`), and each screenshot about 30 s. `--eval-out FILE` writes a whole `--eval` result to a file.

Two views find their subject when picked: 'A caravan on the trail' and 'A caravanserai yard'.

**The Order's chapterhouse (HM-09, core/hall PLAN-CHAPTERHOUSES.md; 2026-12-07)** has its own page: `python3 ../../tools/build.py
settlements/verge --chapter` builds `dist/verge-chapter.html` on the Vernacular's kit sheet (`kits/iziz-vernacular/sheet.py`), and
`python3 verify.py dist/verge-chapter.html --assert` runs the sheet's checks and the halls' (`hall-records`, `hall-layouts`,
`chapterhouses`). The record is `extra/87hr-vg-hall-record.js` (`VGHALL`, a `KHALL.spec`: 65 monks, 26 lay brothers, the field
chroniclers' room), the dress `extra/87hs-vg-halls.js` (`vg_hall_chapter`, drawn by the Vernacular's chapter drawer `vncDraw`):
Yuni's banco (the Locus pack's earth.banco), a talus at the foot of the outer walls, torons, pinnacle-buttresses through
pinnacled parapets, flat roofs, the Sankore spire with the Order's bell and its aerial; the chapter stands on a lower terrace
three metres above the street, its back range and spire built into a laterite scarp that rises to the upper terrace. Solid, cut
at the ground and at the upper storey (`targets/chapter/`). Verge's own page does not place it yet (core/city, step C5).

## Godot

The page's world is data before it is drawn, and `verify.py --export` writes these files:

- `terrain.json` (krator-heightfield)
- `place.json` (every building, street, bridge, plaza, the trail and the funicular's plan)
- `tags.json` (core/tags)
- `walk.json` (core/walk)
- `sim.json` (krator-sim: the factions, places and slots, roles, the nav graph, and every timetabled group)
- `golden.json` (the members' poses at five motion times)

The spike's `verge` case (`godot/spike.gd`, key 6) builds stand-ins from these files. `godot/krator/verge_sim.gd` is
`SIM.memberPose` in GDScript, and the following test replays the timetable against the golden trace:

```
godot --headless --path godot --script res://tests/verge/verge_sim_test.gd
```

## Compass

x east, z south, north is -z; metres; y up.
The origin is on the abyss floor; the lower trailhead is about 490 m west of it, at the spur's toe. Upper Verge spans x -2780..-1404, and the lip of the escarpment is at x ≈ -1400.
