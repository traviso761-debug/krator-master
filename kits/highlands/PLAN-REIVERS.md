# The Red-Chalk Reivers' holds: the plan (2026-12-14)

The camp kit for bandit faction `BF-04`, the **Red-Chalk / Broken-Kin Reivers** (*Brøkn-Čin*;
`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 2, `LORE.md` section 6.4, `core/region/MERCENARIES-SCOPE.md`
`MC-06`, `core/region/FREE-CLANS-SCOPE.md` clan 9 *Čin Rjet-Kling*). A fifth spec on `core/modhouse` in the Highlands kit
(`RVMOD`) beside `HLREP_MOD`, `HLRUS_MOD` and `HLFR_MOD`, a set of fixed pieces for the hold's code, a tents dress, and a
sub-camp row on `core/camp`. This is a plan only: no source, page or baseline changes until a step is taken (section 10).
The owner's working copy is the doc "Red-Chalk Reivers' holds: camp kit proposal" (https://claude.ai/artifact/NT1DosytmnvyLcXWEmg3DU).

Words marked *(guess)* are mine and wait for the owner; everything else is quoted from the scopes above.

## 1. The idea

**A mercenary company that has stopped being paid, camped like an army that expects to be bought back.** Every other
bandit faction is a gang that lives where it can. The Reivers are a chartered Free-Clan company (`MC-06`, 35 to 80
mounted broadswords and a mule-drawn bronze gun) that turned the disc when an employer left them unpaid for 14 days. So
their hold keeps three layers, and the three together are what keeps it from reading as generic tents:

1. **The company it was.** Felt company tents pitched in drilled lines, the mule lines, the bronze field gun on a
   breastwork, the muster bell, the pay chest, the pennant. Ordered, counted, kept.
2. **The hold it is becoming.** Dry-stone **bastles** (the Border reivers' fortified byre-houses: beasts and loot in a
   vaulted undercroft, men above, reached by an outside stair) and a **barmkin** wall for stolen mules and wagons. They
   build in stone because the gorge gives stone and the stay is getting long. They do **not** raise a full *čip*: a clan
   tower is earned at home after two seasons, so abroad they stop at a crownless **half-peel** *(guess, lore of mine: the
   owner to rule)*.
3. **The reiver code, made into things.** The 10% arrears toll is weighed, not grabbed: a **toll gate** with a bronze
   steelyard. Passage can be won by a first-blood duel: a **duel ring** copied from Ardent's Tolbooth ring. Travellers who
   yield leave "one skein and one blade" at the **yield cairn**. The debt their old employer owes is chalked on a cliff,
   the **arrears wall**, and when it is paid they turn the disc back and march home: so the camp has a **bought-back**
   state, and it is drawn.

**Red chalk** is the gorge's own red bole (the brick-red baked margins of the Arachnoid basalt dikes,
`biomes/arachnoids/PLAN.md` item 2) ground to raddle *(guess)*. It marks everything the band touches: faces (the
`bf04_red_chalk_reiver` outfit), tolled bales (a chalk stripe means "paid"), the arrears tallies, the lookout rocks, the
duel ring's line, a handprint on each bastle's door. It is the one colour on grey stone, felt and bronze.

## 2. Where it stands

| Site | Where | Ground | Pieces |
|---|---|---|---|
| HQ, the hold | the NE Korona / East-Rim gorge `(1035, 390)`, inside the Arachnoid Canyons' envelope (`X 855..1345, Y 180..445`), off the Silk Trail between `Silkhead (934, 424)` and `Ham-Tsek (1055, 219)` | a gorge: basalt dike ribs, red bole margins, gorge hemlock, juniper, evergreen oak, mist-slot bamboo (`biomes/korona` flora read by `arachnoids`) | the full programme (section 5) |
| sub-camp A | `Silkhead <-> Ham-Tsek` leg | canyon benches | lie-up |
| sub-camp B | `Serai <-> Silkhead` leg (Soda-Lake barge road) | dry foothill coulees | lie-up |
| sub-camp C | the `K10` Silk-Trail leg, toward `Salpetervik (866, 526)` on `FC4` | `BSk` horse steppe | lie-up or shieling |
| alternative HQ | an `FC4` spur (the scope's "or") | upland steppe bench | the same programme on `form: 'open'` |

Default: the gorge HQ, with the `FC4` spur as the site the succession step (stage 5 of the lifecycle) moves to.

## 3. Where it sits in the repo

Its own spec on `KMODHOUSE.create` in `kits/highlands`, as `HLFR_MOD` sits beside `HLRUS_MOD`. The Reivers are Hajlandsk
and their pieces are the Rustic set's and the frontier's (the koshki frame, the barred door, basalt column jambs, sod
roofs), so they read those in place rather than starting a new kit *(an open question, section 11)*.

| File (new) | What | Tag |
|---|---|---|
| `core/camp/52-camp-outlaw-hq.js` | `KCAMP.outlawHQ(o)`: the shared HQ programme every bandit kit fills (section 4, `core/camp/PLAN-OUTLAW-HQ.md`) | `[G data]` |
| `kits/highlands/extra/88p-hl-rv-mod-record.js` | `RVMOD`: parts, frames, style, rules, record, interior item for the bastle, half-peel and shieling | `[G data]` |
| `kits/highlands/extra/88q-hl-rv-mod-plan.js` | the planner, record to plain primitives (as `88q-hl-fr-mod-plan.js`) | `[G data]` |
| `kits/highlands/extra/88r-hl-rv-houses.js` | the drawer, defs `rv_bastle`, `rv_halfpeel`, `rv_shieling` | draw |
| `kits/highlands/extra/88s-hl-rv-code.js` | `RVCODE`: the fixed pieces of section 6 as records | `[G data]` |
| `kits/highlands/extra/88t-hl-rv-code-draw.js` | their drawer | draw |
| `kits/highlands/extra/88u-hl-rv-hold.js` | `RVHOLD.hold(o)`: `KCAMP.outlawHQ` filled with Reiver pieces on a gorge spine, and the lie-up | `[G data]` |
| `kits/tents/src/41-tn-dress.js` | a `brokn` dress beside `freeclans` (one row) | `[G data]` |
| `core/camp/10-camp-cultures.js` or a `core/camp/reivers/` row | `KCAMP.CULTURES.reivers`, the sub-camp row (band `[12, 30]`) | `[G data]` |
| `targets/reivers/` | the page `dist/highlands-reivers.html` (`tools/build.py kits/highlands --reivers`) | data, web |
| `tests/test-hl-reivers*.js` | record, programme, draw and interiors tests on `tools/ktest.js` | test |

Opt-in like the frontier: never in `highlands.py`'s `FOUNDATION` or `SETS`, so no other Highlands, Roketstad, Reed Lake,
Dalab or Ys page changes.

## 4. The shared bandit-camp base (step R0)

Agreed with the four sibling bandit kits (BF-05 Salt-Thirsters, BF-06 Glass-Eaters, BF-07 Tin-Skulls, the Xanadui
highland band), each of which cites it as its step 0: **whichever bandit kit builds first writes it.** The contract is
`core/camp/PLAN-OUTLAW-HQ.md`. In short: `KCAMP.outlawHQ(o)` returns a programme of slots (`boss`, `vault`, `store`,
`cages`, `fence`, `forge`, `beds`, `mounts`, `lookouts`, `gate`, `tribute`) sized by a census of 60 to 150, laid on a
site `form` (`open` round a yard, `canyon` along a spine, `shell` into found bays first), with kit slots prefixed by the
kit (`rv_` here). Sub-camps stay on `KCAMP.outlawCamp`.

The Reivers fill the shared slots like this:

| Shared slot | Reiver piece |
|---|---|
| `boss` | the half-peel: the captain's chamber on top, pay chest and colours below, armoury on the ground |
| `vault` | the rock-cut store behind the arrears wall, and the loft of one bastle |
| `store` | silk bales, lodestone crates, brocade chests, silver, each in its own container |
| `cages` | the ransom bastle's vaulted undercroft behind a lattice yett, and a cage cart |
| `fence` | the Silkhead factor's booth, outside the gate by the yield cairn |
| `forge` | the field foundry: a bronze cupola, a casting pit, the farrier's anvil |
| `beds` | bastle halls (officers) and company tents in lines (the rest) |
| `mounts` | the barmkin and the mule lines |
| `lookouts` | `KCAMP.lookout` posts, each a chalk-marked cairn with a horn; the beacon on the half-peel |
| `gate` | the toll gate (section 6) |
| `tribute` | the yield cairn |
| kit slots | `rv_toll` (steelyard), `rv_duel`, `rv_arrears`, `rv_disc`, `rv_gun`, `rv_bell` |

## 5. The programme by census

Census drawn from the seed in the band the lifecycle stage gives (`foothold` 60 to 80, `established` 80 to 120, `surge`
up to 150). Counts are *(guess)* and measured in R2.

| Piece | Count | Holds |
|---|---|---|
| half-peel | 1 | the captain ("Skein-Cutter") and a household guard of 4 to 6 |
| bastle | 1 per 30 people (2 to 5) | 8 to 12 in the upper hall; the undercroft holds mules, loot or captives |
| ransom bastle | 1 (one of the above) | 2 to 12 captives (`SIM.bounty` road-rescue and ransom) |
| company tent | the rest, 6 to 8 sleepers a tent | in lines of 3 to 6 on terraces |
| barmkin | 1 | mounts at 1.2 per rider (horses and pack mules), stolen wagons |
| field gun | 1 (none at sub-camps) | the `MERCENARIES-SCOPE.md` cap: one bronze gun |
| camp followers | 5% | a sutler, a farrier, the fence (no families: it is a company) |

## 6. The pieces of the code (fixed, `RVCODE`)

| Piece | What it is | Notes |
|---|---|---|
| **toll gate** | a chain boom across the gorge road between two dry-stone cairn-towers, a tally hut, a bronze steelyard on a frame | the 10% is weighed; tolled bales take a chalk stripe |
| **arrears wall** | a dressed stretch of cliff, 4 m or more, chalked with tally marks in rows of ten | the tally count is the sim's arrears ledger: it grows as the employer's debt and the tolls do |
| **disc post** | a pair of gateposts studded with every member's bronze clan disc, upside down | righted in the bought-back state |
| **duel ring** | a cobbled ring with a kerb of set stones and a red-chalk line, a bench for witnesses | Ardent's Tolbooth ring in field stones |
| **yield cairn** | a cairn with hooks for skeins and a blade rack, by the fence's booth | `tribute` slot; one at each sub-camp too |
| **field foundry** | a clay-and-stone cupola, a casting pit with moulds, bellows, an anvil under a lean-to | downwind and 12 m or more from beds (the shared `hazard` rule) |
| **gun emplacement** | a dry-stone breastwork at the gorge mouth, the bronze gun and its limber | |
| **muster bell** | a bronze bell on a tripod of poles by the drill ground | rung for the duel and the muster |
| **beacon** | an iron cresset on the half-peel's head | lit when a caravan is sighted |
| **fence's booth** | an awning stall with bale scales and a strongbox | the Silkhead factor who buys at 75% |

## 7. The modular part: `RVMOD`

| Frame | Cells | Wealth | Reads as |
|---|---|---|---|
| `bastle` | 1 vaulted undercroft cell and 1 hall above, 6 to 9 m by 5 to 6 m, an outside stair or ladder | officer, ransom, loot | the Border bastle |
| `halfpeel` | a battered square tower 5.2 m, 2 or 3 storeys, no crown, a timber hoarding or a flat sod top, a lean-to | boss | a *koshki* stopped short |
| `shieling` | 1 or 2 rough dry-stone cells under turf | lie-up | the summer hut of a sub-camp that has stayed |

| Slot | Parts |
|---|---|
| wall | `drystone` (unmortared gorge stone), `rubble` (mud-set), `column` (basalt dike posts) |
| door | `plank` (bronze-studded), `barred`, `yett` (lattice, undercroft only), `hatch` (the stair head) |
| window | `slit`, `grille` (bronze bars), `shutter`; no window under 1.8 m on the road side |
| roof | `turf`, `slab` (stone slabs on poles), `canvas` (a company tarp over a half-built hall) |
| top | `smokehole`, `chimney` (rubble stack), `hoarding` (timber fighting gallery, half-peel), `cresset` |
| annex | `stair` (outside stone stair), `ladder`, `leanTo`, `byreDoor` (wide undercroft door) |
| dress | `chalkHand`, `tally` (chalk marks), `disc` (a turned disc over the door), `bales` (tolled, chalk-striped), `pennant` (company pennant upside down) |

Style axes: `stage` (foothold, established, surge, bought-back, shattered), `wear` (raw, settled, scorched), `ground`
(gorge, steppe).

**Rules** (plain functions, `validate`):
- a bastle undercroft spans at most 5.4 m (a barrel vault in dry-stone);
- every hall above an undercroft is reached by a stair or a ladder from outside, never from the undercroft;
- no window under 1.8 m on a wall that faces the road;
- the half-peel has at most 3 storeys and no crown (the lore guess in section 1);
- a `yett` only on an undercroft, and only with a light inside (no black void behind the bars);
- glass nowhere; grilles and shutters only;
- tents only on ground of slope 0.15 or less; steeper ground takes a dry-stone terrace first;
- the foundry and the powder (the gun's) keep the shared hazard gap from beds;
- the arrears wall needs a cliff face of 4 m or more within 60 m of the spine; on `form: 'open'` it becomes a standing
  slab;
- caps: shieling 3,000, bastle 7,000, half-peel 9,000 triangles *(guess; measured in R2)*.

## 8. The lie-up (sub-camps, 12 to 30)

`KCAMP.CULTURES.reivers` (keys `rv_*`, kinds as the generic `outlaw` row): 2 to 4 company tents in the `brokn` dress, a
picket line, a fire pit and field kitchen, a yield cairn on the road leg, 2 or 3 `KCAMP.lookout` cairns marked in chalk.
A lie-up that has stood for a season (`visit >= 2`) adds a shieling. Pitched by `KCAMP.outlawCamp` out of sight of the
road.

**The `brokn` tent dress:** the `freeclans` dress (oatmeal felt, green and oxblood border, fir emblem) with the valance
and tassels stripped, the fir emblem flown upside down, a red chalk smear on the door flap, and silk loot patches.

## 9. Lifecycle states drawn

| Stage | What changes |
|---|---|
| `foothold` | tents and lines only; one bastle half-built (`kits/construction`); the arrears wall begun |
| `established` | the full programme |
| `surge` | extra tent lines, the loot overflowing into a second bastle loft, more captives |
| `bought-back` | discs righted, the arrears wall washed, tents struck and loaded on mules, the boom down |
| `shattered` | bastles burnt and roofless, the half-peel's hoarding gone, every wreck watched by `core/ruins` |

## 10. Steps

| Step | What | Done when |
|---|---|---|
| R0 (shared) | `core/camp/52-camp-outlaw-hq.js` and `core/camp/test-camp-outlaw-hq.js` per `core/camp/PLAN-OUTLAW-HQ.md`, by whichever bandit kit builds first | the programme holds its census and every rule over 10,000 seeds a form |
| R1 | `88p` record and rules; `tests/test-hl-reivers.js` with `T.neg` (a 6 m undercroft, a road window at 1.2 m, a crowned half-peel, a yett with no light) | every rule holds over 10,000 seeds a frame |
| R2 | `88q`, `88r` for bastle, half-peel, shieling; `88s`, `88t` for the code's pieces; the reivers page; headless draw test | 24 seeds a frame draw under the caps |
| R3 | the `brokn` dress, `KCAMP.CULTURES.reivers`, the lie-up | a lie-up pitches out of sight of a test road |
| R4 | interiors (`RVMOD.interior`), the as-built pass, `ASBUILT_NIGHTLY`, `KDOORCUT` | every room reached, every planned door cut |
| R5 | `88u` `RVHOLD.hold` on a gorge spine; the five stages; `core/ruins` on the shattered state; `verify.py --assert` on a GPU lane | each stage draws; the owner looks at one shot a stage |
| R6 | Godot: capture the defs for the draw-list route (`tools/modhouse/kit_capture.js`, `captured.json`) | the hold draws in Godot |

### As built (2026-12-14)

Travis said "commence Red-Chalk Reiver build" (2026-12-14) and the ten questions below took their defaults.

- **R0** taken from the BF-06 thread's PR 38 (`core/camp/52-camp-outlaw-hq.js`, its test), unchanged.
- **R1** `extra/88p-hl-rv-mod-record.js`, `tests/test-hl-reivers.js` (22 checks, 6 negatives).
- **R2** `extra/88q` (RVPLAN: a house as NBHULK primitives, hollow walls cut at every opening), `88s` (RVCODE: the sixteen
  pieces and the camp gear, stores filled to the CARGO rule), `88r` (the drawer: kit instancing, real door leaves,
  `KDOORCUT['highlands-reivers']`, `RV_JOBS`), the page `dist/highlands-reivers.html` (`build.py --reivers`, `targets/reivers/`).
  The code's pieces went into one file (`88s`), not `88s` and `88t`.
- **R4** `RVMOD.interior` furnished by `targets/reivers/94f`; `tests/test-hl-reivers-interiors.js` (900 houses through the
  stages and roles, every door on its outline, every room reached and furnished to the residence rule; the ransom
  bastle is not a residence); as-built review `asbuilt/reivers/REVIEW.md` (75 rooms, every gated count 0), in
  `ASBUILT_NIGHTLY`. A bastle's hall is a `cottage` (the household's), the ransom bastle's a `dormitory` (the guards').
- **R5** `extra/88u` (RVHOLD: the hold on `KCAMP.outlawHQ`, canyon form, laid along a 46 m gorge with its cliffs, dikes and
  red bole; the lie-up); the five stages are rows of the page, the shattered houses watched by core/ruins (charred joists
  either span the shell or lie on its floor). `verify.py dist/highlands-reivers.html --assert` passes on SwiftShader
  (cloud), not yet on a GPU lane.
- **R3** `kits/tents` dress `brokn` (smoked wool, the sett cut away, red raddle bands; aliases `reivers`, `red-chalk`,
  `broken`); the lie-up's row `KCAMP.CULTURES.reivers` in `core/camp/outlaws/54-camp-reivers.js` (opt-in, as the
  Glass-Eaters' 53: a corporal, a cook, a horseboy, a tollman, 12 to 30, no families), whose keys are RVCODE pieces at
  their lots; `core/camp/outlaws/test-camp-reivers.js` pitches it out of sight of a test road. `RVHOLD.lieUp` takes its
  census from the row when the page loads it. `tests/test-hl-reivers-draw.js` covers the planner, pieces and hold.
- **R6** next: the Godot route (the capture tools are on PR 34's branch, not main).

## 11. Open questions (defaults in brackets)

1. Kit home: an `RVMOD` spec in `kits/highlands`, or its own `kits/reivers`? *(kits/highlands: they are Hajlandsk and reuse
   its parts)*
2. HQ site: the gorge at `(1035, 390)` or an `FC4` spur? *(the gorge; the spur for the successor)*
3. The half-peel: a crownless tower because a *čip* is earned at home? *(yes, as lore)*
4. Where red chalk comes from and what it marks *(the gorge's red bole; faces, tolled bales, tallies, lookouts, doors)*
5. Draw the bought-back state? *(yes)*
6. Captives: decently kept ransom hostages in a bastle undercroft? *(yes; the code spares those who yield)*
7. The bronze gun at the HQ only? *(yes, one gun)*
8. Hum gorge wardens of Ham-Tsek: paid guides who come and go, or kept out of the hold? *(out; a later quest can add
   them)*
9. Camp followers but no families *(yes)*
10. Godot through the capture route after R5 *(yes)*

## 12. Core adoption

`core/camp` (`KCAMP.outlawHQ`, `outlawCamp`, `lookout`, the census), `core/modhouse` (the spec), `core/rand` (every draw
by seed, slot and salt), `core/tags` (every piece registered before it is drawn), `core/door` (real leaves, the yett as a
lattice leaf), `core/ruins` (the shattered state), `core/materials` through `tools/textures/pack.py`, `kits/tents` (the
dress), `kits/construction` (the foothold), `kits/interiors`, the CARGO rule (`KratorItemCatalog.instantiate_cargo` for
every bale and crate in the vault and on the tolled wagons). No new PRNG, noise, sky or harness;
`tools/check_core_use.py` runs before each step is called done.

## 13. Texture gaps

- **Dry-stone walling** (unmortared, gorge basalt and sandstone, tight-packed with pinning stones): none in the library
  (`wall.rubble.limewash` and `wall.slate.coursed` are mortared). Needed by every bastle, the barmkin and the cairns.
- **Red raddle marks** (chalk tallies and handprints on grey stone) as a decal with alpha.

Both are in `core/materials/PROMPTS-NEEDED.md` section 105 with paste-ready prompts (2026-12-14).
