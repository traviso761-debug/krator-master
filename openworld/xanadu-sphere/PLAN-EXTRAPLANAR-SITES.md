# Two more extraplanar sites of Greater Xanadu (plan, proposal, 2026-12-14)

Asked 2026-12-14 (the owner): "can we scope another 2 extraplanar sites". This file is the build plan; the proposal, with the
lore and the open questions, is the doc "Two more extraplanar sites of Greater Xanadu"
(https://claude.ai/artifact/BHeSLB5gAXBG69iNggxxSs). The owner, 2026-12-14: "work on extra 2 extraplanar sites" (the doc's
twelve defaults agreed, among them question 1: extraplanar things come through outside the Valley at the Bowl, the Long Minute and
the Tethered Storm, each by its own opener, and nowhere else). Every name is a working name.

It follows the guarded ruins (`PLAN-GUARDED-RUINS.md`, PR 47), whose Begging Bowl is the first extraplanar site outside the
Ancient's Valley (opened while the Station passes). These two take the openers the Bowl does not: **time** and **weather**.

## 0. Status

| Step | What | State |
|---|---|---|
| X0 | this plan, the proposal doc | done |
| X1 | the openers (`core/delve/21-core-delve-xp.js`), `test-delve-xp.js` 21 | done 2026-12-14 |
| X2 | the presets (`core/hazard/26-core-hazard-xp.js`: `heldTime`, `fastTime`, `strike`, `strikeAt`), `test-hazard-xp.js` 18 | done 2026-12-14 |
| X3 | the site records (`core/delve/sites/31-delve-xanadu-xp.js`), both audited | done 2026-12-14 |
| X4, X5 | one page for both, `kits/ancients` target `xpsites` (`targets/xpsites/NOTES.md` has what it simplifies); `verify.py --assert` passes | done 2026-12-14 |
| X6 | Godot | owed |
| X8 | the dressing, with the guarded ruins' R10 (`core/delve/22-core-delve-dress.js`): the rocket hall, the vault, the menders' shed, the burned party; the lodge, the leat's hand winch, the clock room | done 2026-12-15 |
| X7 | lore and map | owed (waits on the owner's read of the page) |

Stacked on PR 47's branch (the guarded ruins): new files beside its modules rather than edits to them, except two lines in its
builder (`targets/guarded/8gr0-guarded-draw.js`: a guardian on a deck up a mast stands at the deck's height; a cell with `kept`
keeps its roof). The guarded page's scene is unchanged by both (none of its cells uses them).

## 1. The lore it stands on

- Portals, hunters and phenomena: `kits/extraplanar` (`README.md`, `PLAN.md` 4), `biomes/ancientsvalley/PLAN-ANOMALIES.md` 3-4.
- The transdimensional taint: LORE 6.19 ("The Call").
- The Procrastinator and its register: LORE (owner 2026-10-19), `openworld/oidong-highrift/PLAN-MONASTERY.md` M5. LS-008 is
  left blank (UNWRITTEN): the Long Minute is proposed as what it waits for.
- Time zones as records: `core/anomaly` (`kind: 'time'`, `KANOM.owed`, `KANOM.hazardOf`: `time` below 1, `aging` above).
- The Seers' anti-extraplanar ward-gear and superconductors: `core/region/NORTHERN-CARTELS-SCOPE.md`.
- The Order of Longsong's outposts (the Singing Gjar, the White Gills Hermitage): LORE.md, the Historians' list (about l.734-741).

## 2. The sites

Scale model 5.1 pixels (2 km a pixel); heights from `tools/scale-model/smodel/page.py` `heights(D)`, means from `tm`, read
2026-12-14. Neither is on the map yet (X7).

| Id | Name | px | Height | Mean | Nearest | What it was | Opener | Guardians |
|---|---|---|---|---|---|---|---|---|
| `gr-longminute` | the Long Minute | 1252,1626 | 2,903 m (bench ~690 m over the Longsong stream) | +7 C | Longsong 47 km up the gorge; the Begging Bowl 172 km W | the timing station for the Ancients' signals on the gorge road: a white drum, a short mast, a clock room in the rock | `wheel` | `xp_crawler` and `xp_haloed` held in the tear (hunters), `an_lamplighter` (keeper); three Longsong monks (sim people) |
| `gr-tether` | the Tethered Storm ("the Nail") | 1039,1496 | 5,880 m, a lone summit ~1 km over the upland | -9 C | Lasso 98 km E; Dry Hollow 112 km S; White Gills 140 km N | a weather works: a 120 m lightning mast, seeding-rocket racks, a capacitor vault | `strike` | `xp:solid` (phenomenon), `xp_crawler` x0-4 (hunters, counted by strikes), `an_mender` x2 (keepers), `an_tripod` (feigner) |

Kept clear of the five guarded ruins, Godshearth (the outlaw hideout's own thread), the Black Ninth's Dry Hollow, Stair and
Strongbow. The owner's rule (2026-12-10): no black void doors or windows; every opening is drawn (pressure door, painted
door, shutter, hatch, ladder cage), and the tears are lit at their lips.

### The Long Minute

- About 210 years ago a tear opened in the drum's hall; a Crawler and a Haloed came through. Longsong's monks built a wheel
  round it, the **Dawdler**, a small sister of the Procrastinator, turned by a leat from a spring on the bench.
- Time rings (`core/anomaly`): x0.5 at 40 m, x0.1 at 20 m, x0.001 at 8 m, ~1e-5 at the tear. The clock room under the hall
  runs fast (a `time` scale of 60): what the hall loses, the room gains.
- The wheel's states: **wound** (most of the year), **slack** (~40 dry-season days, rate toward 1e-3; the monks hand-wind),
  **stopped** (leat cut, wheel broken, monks dead: the rake lands in 2.4 s, the Haloed steps out, the portal opens).
- Cells (6 inside): the bench gate (entrance, yard), the keepers' lodge, the leat house, the drum porch, the clock hall
  (the Dawdler, the tear), the clock room (fast), the mast roof.
- Finds: the clock lens (~40 kg, Relics `RC-6`; the tear's anchor: carrying it out closes the tear and frees both things
  first), two caesium beam tubes (18 kg each), the slack ledger, the glyph drums (the monks keep them).

### The Tethered Storm

- A `solid` (stellated, ~10 m) turns ~30 m over the mast's crown; its weather has grown into a standing storm cell that does
  not drift. Strikes every 40-90 s; hail most afternoons; about one strike in fifty brings a Crawler down.
- Tells: hair rising, the rails buzzing, St Elmo's fire on the gallery ~3 s before a strike; the solid's chord (90-140 Hz,
  reach 400 m here); from 200 km, a cloud that does not move.
- Cells (6 inside): the fulgurite saddle (entrance, field), the seeding hall, the capacitor vault, the menders' shed, the mast
  foot, the gallery, the crown platform (the strike point and the tear).
- Finds: 24 seeding rockets (~9 kg each), the crown coil (~60 kg, superconductor, non-ferrous; the Seers would buy),
  fulgurites, capacitor cells.

## 3. Core adoption (written first, as the README asks)

| Module | Taken for |
|---|---|
| `core/rand` (`KRAND`) | the strike cadence on (world, day, index), which strike brings a Crawler, the slack's dates, the held poses' seeds |
| `core/tags` | every site, cell, hazard, guardian, portal and find, registered by `KDELVE.register` before drawing |
| `core/delve` (`KDELVE`) | the site records and their audit (PR 47); two new openers |
| `core/hazard` (`KHAZ`) | `time` (slow and fast), `crush`, `fall`, `cold`, `discharge` (PR 47's preset), and the new `heldTime`, `fastTime` and `strike` presets |
| `core/anomaly` (`KANOM`) | `KANOM.owed` on leaving the Long Minute (a host's; the field itself is a `KHAZ` time record, which `KHAZ.timeScale` reads) |
| `core/atmos` | the shared sky; the Tethered Storm's cell pinned to the summit and tinted by `XP.tintAt` |
| `core/ruins` (`KRUINS`) | `watch` on both shells |
| `core/door` | every door, hatch, shutter and cage |
| `core/cavelight` | the clock hall's glow, the clock room's dark, the vault's arcs |
| `kits/ancients` | the shells, on one target `xpsites` (the guarded ruins' builder read in place) |
| `kits/interiors` | the rooms; doors cut and counted in `KDOORCUT`; `tools/asbuilt` on each page |
| `kits/extraplanar` (`KratorExtraplanar`) | the Crawler, the Haloed, the solid, the tears |
| `kits/mechs` (`KratorMechs`) | the lamplighter, menders and tripod |
| `core/charactermodels` | the three monks, in the Order's dress |

## 4. Steps

- **X1 Openers in `core/delve`.** `OPENERS` gains `wheel` (openness from the wheel's rate: `KDELVE.wheelState(rate)` ->
  `wound|slack|stopped`) and `strike` (`KDELVE.strikeOpen(site, t)`: open ~2 s after each strike; the cadence a pure
  function of (world, day, index), host-overridable). Tests with negatives in `test-delve.js`.
- **X2 Presets in `core/hazard/26-core-hazard-xp.js`** (a file of its own beside 25). `KHAZ.strike(o)` (a `trap` whose state is
  the strike schedule, its tell 3 s ahead), `KHAZ.heldTime(o)` (a `time` field whose k is the wheel's), `KHAZ.fastTime(o)` (the
  wheel's fast room: a `time` scale above 1; the vocabulary has no `aging` row, so none is added). Tests beside the file.
- **X3 Site records.** `core/delve/sites/31-delve-xanadu-xp.js`: `KDELVE.SITES.xanaduXP()`; both sites pass the audit.
- **X4 The Long Minute** (on the page `xpsites`), `verify.py --assert`: the rings registered, the held hunters posed
  (a frozen frame of each attack clip), doors cut, nothing floats, budgets.
- **X5 The Tethered Storm** (on the page `xpsites`): the mast, hall, vault, saddle; the pinned storm cell; strikes drawn
  and timed; `verify.py --assert` (the strike's tell precedes it, the cell does not drift).
- **X6 Godot.** The sphere 07 dungeon framework takes the records; the hunters from `extraplanar.glb`; the storm as a pinned
  cloud volume.
- **X7 Lore and map.** LORE lines; two `ruin` records on the scale model; Relics scope rows (the Long Minute tier 3, the
  Tethered Storm tier 2-3); LS-008's note in Longsong's register.

Order: X1-X3 after PR 47 merges (they edit its files); then the Tethered Storm (X5) first, the Long Minute (X4) second.

## 5. Owed

- Textures: none new expected (Ancient white render, lattice steel, the Order's painted timber; the kit's matte bone-grey is
  already noted in `kits/extraplanar/PLAN.md` section 8).
- A new extraplanar body for LS-008 only if the owner asks (question 6): a paid Meshy job in Godot.
- Xanadui forms of the names (`tools/names/tongues/xanadui.py`) once the English is settled.
