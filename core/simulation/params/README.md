# core/simulation/params: one parameter table, one tuning ledger

`[G data]`. The Sim master's registry (HANDOFF-SESSION-ARCHITECTURE.md 2c, rule 10.5). **The aim is one sim for every
build, 1:1:** a quantity has one value and one name, here; a place differs from it only through its inputs, or through
a ledger entry with a reason.

| File | What |
|---|---|
| `params.json` | the **parameter table**: one entry per quantity (`needs.rate`, `travel.run_ms`, ...) |
| `ledger.json` | the **tuning ledger**: every place a build differs from the table, with its kind, reason and owner |
| `danger.json` | **region danger**: per region, the threats that live and travel there (kind, groups out, size, ground), the encounter rule's inputs |
| `golden-parity.json` | the golden vectors the Godot twins are held to (step 4), written by `golden-parity.gen.js`: 28 rows of `encounter.rule` over the four kinds (06's `xs_danger.gd`), and 91 crime rows (seen odds, arrest odds, the rolls and sentences) from `77-sim-6-crime.js`'s own functions, run in a sandbox on the table (`godot/tests/sim_parity_test.gd` holds KCrime to them). `test-params.js` fails when the table moves and the golden was not re-cut |
| `kparams.js` | the JS reader, `KPARAMS` (pure; node or a page), and `KPARAMS.gap`, the travel pacing arithmetic |
| `../../../godot/krator/sim/kparams.gd` | the Godot reader (`preload`, `KParams.value(id)`), over `godot/krator/sim/params.json` |
| `test-params.js` | the checks (run by `test_all`: every `core/**/test-*.js`) |
| `INVENTORY.md` | where the numbers lived on 2026-12-03, and the order they move in |

## An entry

```json
"needs.rate": {
  "value": {"eat": 4.0, "drink": 5.0, "sleep": 4.2, "warmth": 3.4},
  "unit": "meter points per world hour", "domain": "needs", "owner": "needs", "status": "moved", "range": [0, 20],
  "source": "Voth TUNE.sim.needs.rate ...", "readers": ["godot/krator/combat/kcombat_needs.gd"],
  "mirrors": [{"file": "settlements/voth/targets/voth-city/15-vc-tune.js", "expr": "TUNE.sim.needs.rate", "keys": ["eat", "drink", "sleep"], "stub": {"SL": {}}}],
  "note": "..."
}
```

- **id**: dotted, lower case; the first part the domain's prefix, the rest the field names `SIM.needs` (and its siblings)
  already use. Both runtimes use the same id and field names; a reader may build its own shape from them (KCombatNeeds
  builds its `[min, label]` bands from the table's `{label, min, eff}`), never its own numbers.
- **unit**: always, in words. **domain**: needs, harm, clock, movement, encounter, economy, items, hazard, morale, crime.
  **owner**: master, or the sub-session that will tune it (needs, economy, combat, hazards).
- **status**: `moved` (the reader takes it from here: the check proves each `.gd` reader calls `KParams.value("<id>")`),
  `mirrored` (the code keeps an equal copy until its build is rebuilt onto the table), `proposed` (a default a build is
  about to take; not yet in code on this line).
- **mirrors**: JS tunes that still hold a copy. `expr` is evaluated in a sandbox (`stub` supplies the globals the file
  touches); `keys` picks members; `at` names the part of the value it mirrors; `grep` reads a literal where the file
  cannot run alone. A mirror that drifts fails `test-params.js`.

## The ledger

Each entry: `id`, `scope {kind, ref}`, `param`, `value`, `kind`, `status`, `owner` (master, needs, economy, combat, hazards: who settles it), `reason`, `source`, `by`, `date`.

- **input**: the difference is an input the place has (a giant's body, no water on the road). Accepted.
- **proxy**: a constant that stands for an input not yet modelled (a province's yield for its soil and climate). Accepted
  only with the input named, and marked to be derived.
- **culture**: a people's way, in the same units (a fungus meal, a potato diet), checked against its peers by the peer check.
- **exception**: none of those. Never accepted without a written reason; the check fails an accepted exception.

**A bare multiplier is never accepted** ("×1.4 for this town"). It becomes an input, or it is refused and the build
comes back to the table.

## Moving a module in

1. Add its entries here (`status: moved`), with the field names its JS twin uses.
2. Change the reader to take each from `KParams.value(id)` (Godot) or `KPARAMS.get(id)` (JS), building any local
   shape from the table's. Keep the old constant names, so nothing else changes.
3. Prove it byte-neutral: its tests give the same output on the same seed before and after (or explain each change).
4. Run `python godot/tools/sync_core.py` (it copies `params.json` beside `kparams.gd`) and `node core/simulation/params/test-params.js`.

The JS pages are not moved yet: a page inlines its tune, and moving one changes its bytes. JS copies stay as `mirrors`
(checked equal) until the all-builds rebuild takes `kparams.js` (TODO.md, the ride-along list).

## Worked example: the party's needs (2026-12-03)

`godot/krator/combat/kcombat_needs.gd` (KCombatNeeds, the party's needs on the road) held fourteen tables copied by hand
from Voth, Blakhed and the isle demo. It now reads every number from here (`needs.*`, `harm.want`); the JS tunes it
came from are mirrors, checked equal. Proof: `godot/tests/params_test.gd` holds the digest of 120 cases (activities,
temperatures, labours, a fire), which the old constants gave before the move. The tables themselves are also equal
in value and type. Found on the
way, in the ledger or the table's notes: the traits `restless` and `steady` mean sleep in the party and relax in Voth;
the isle demo thirsts at 3 where Voth and the party thirst at 5; Blakhed's vital hunger line is 68 against 60.

## Travel pacing (the owner, 2026-12-03 and 04)

Fast travel speeds up the clock (steps pause / 1x / 2x / 5x), and a party can ride; there is no teleport. Numbers:
`clock.day_real_min`, `clock.steps`, `travel.walk_ms`, `travel.run_ms`, `travel.trudge_ms`, `travel.compress`,
`travel.labour`, all `proposed` for 06. A party laden past the run's floor **trudges** (the owner): 1.1 m/s, below the
walk, at full labour, so its needs rise faster. `KPARAMS.gap(km, {athletics, burden, step, walk, sources, party,
hidden, hour})` gives a trip's ground metres, real seconds, game hours, mode, needs at the end and the chance of an
encounter. `test-params.js` holds a 55 km gap (the median between major Xanadu towns) to the owner's band: 8-12 real
minutes and 4-6 game hours at the median run, no need at its second line for the slowest runner, a trudge below the
walk that draws needs faster, and a 5x step that changes real time only. Compression is the owner's pick from 01's
shots (1:7, 1:13, 1:20). On 2026-12-04 the owner made it **one pace**: a body walks 1.9 and runs 4.4 m/s in a scene and on
the road alike, and compression was re-picked to **1:30** (10.6 real min, 5.3 game h a 55 km gap), approved by the owner on 01's k30c cut; the test holds
its band there and catches the old 1:20. On 2026-12-09 the owner drew the Xanadu sphere at **1:20** after all and chose a
**60-minute day** with it (ledger `travel-pace-1to20`): the drawn ground and the one pace fix a 55 km gap at 14.0 real min at 1x
(7.0 at 2x), so the median's real-minute band moved to 12-16; the longer day holds the gap to 5.6 game h (4-6 kept) and the
slowest runner's needs to 80. Growth's rates per world second moved by 48/60 with it (the peak stays 90 game days). The test
now catches 1:20 on the 48-minute day (7 game h, needs at 94) and 1:30 ground under the 1:20 band.

## Encounters by region danger (the owner, 2026-12-04)

Not a flat rate. A region's odds come from its own threats, in `danger.json`: each source a kind (bandits, predators,
patrols, raids), how many groups are out, their size, and the ground they work. The rule (`encounter.rule`, in
`KPARAMS.encounterRate`) is a meeting rate: groups / area × 2 × sighting width × relative speed × the kind's activity at
the hour × its readiness to fight × min(1, its numbers against the party's). A bigger party is seen further, a sneaking
one less far; a faster party meets more an hour but spends fewer hours, so a road's odds per trip follow its threats,
not the pace. No source, no encounter; a region is more dangerous only because more, bigger or nearer groups are in it.
`danger.json` refuses any field that is not an input (a `mult` fails the test). 06's twin, `godot/xsphere/xs_danger.gd`,
takes the rule as each source's `roll_fn`; it gives all 28 golden rows within 1e-12 (2026-12-04). `sync_core.py` copies
`danger.json` to `godot/krator/sim/` and the golden to `godot/tests/sim/`. Along, reach and the party's speed are world
(scale-model) km: on compressed ground a twin multiplies by the local ratio first; the stand-in rate
(`encounter.standin_per_h`) stays only until the sources exist. Owners of the sources: 05 (raids), 08 (predators,
Stalkers), 04 (patrols), the bandit scope.

## Growth: skills, levels, feats, training, the dojo (2026-12-04)

06's system (`kprogress.gd`, `ktraining.gd`, `kdojo.gd`, the owner: skills grow with use "similar to Kenshi", levels
unlocking feats "on an occasional basis") reads `growth.use`, `growth.progress`, `growth.training` and `growth.dojo`.
Its shape is 06's (ledger `growth-structure`: a level every 5 points to 60, a feat point every 3 levels, a bout to 3).
Its pace is the owner's ruling (ledger `growth-pace`): real use takes a skill to its peak in at least 3 game months;
training is 0.2-0.4x real use, capped at half the max (50) with diminishing returns before it; a dummy takes a weak
character to semi-competent, never elite, and stat items are to be coveted.

- `growth.use.per_s` (0.000592 skill points a world second of real use, before the stronger rule): 10 to 100 in 90
  game days always against one 10 stronger, 169 against equals, 68 always against one 20 stronger. A fight exchange of
  e seconds grants per_s x e x its weight (06's director grants about 1,100x that today). The road is real use:
  running takes athletics 10 to 50 in 52 game days, 654 km.
- `growth.training`: a station at k 0.3 of use, taper 1 - (skill/50)^2, nothing at 50 (the gong stops at 35). 10 to 25
  in 58 game days of steady work, 30 in 88, 40 in 184, 45 in 283.
- `growth.dojo`: sparring is training at the band's top (k 0.4), capped and tapered alike; the stronger rule makes the
  better partner the faster teacher: 10 to 40 in 33 game days against a monk of 62, 128 against one of 34.

The three readings the ruling left (the 90 days' anchor, k 0.3 for a dummy, the taper's shape) are the Sim master's,
for the owner's review (ledger `growth-pace-choices`). Days are of steady work every world second.

## Stat mods (2026-12-04)

The owner: basic cyber and bio mods, each 10% to one stat; equipment that only "special means" fit or take out;
visible where it makes sense (cyber eyes); no limit on how many, the install fee rising steeply with each (ledger
`mods-rules`). The catalogue is `mods.json` (synced to `godot/krator/sim/mods.json`): 28 mods, a cyber and a bio for
each of the 14 stats (`KProgress.SKILLS`' names), 16 visible, each naming its look. The rules are `items.mods`:

- a mod adds `stat_bonus` (0.10) of the stat's effective value (after feats); mods on one stat add; never past 100.
  Training stops at 50, so a trained 50 goes to 55, a veteran's 90 to 99;
- the n-th mod a body carries costs `install_base` x `install_growth`^(n-1): 100, 200, 400 ... the 10th 51,200 trade
  units (no currency yet). Taking one out costs `remove_k` (half) of its place's fee and frees the place. The
  prosthetic arms count; a people's own body does not;
- a mod lives in its own store, never on the worn slots, and only a fitter moves it: a cyber clinic (mechanics 40) or
  a flesh-shaper (medicine 40). It is never dropped, traded or looted off a living body.

The doubling, the removal fee, stacking, the fitters' skill and the catalogue's choices are the Sim master's, for the
owner's review (ledger `mods-cost`). The visible mods' looks are descriptions until core/charactermodels authors them.

## The peer check (step 3, 2026-12-04)

`tools/peer_check.js` runs every region's valley spec headless (south, fc, jj, shumar, ehighlands: `REGIONS`) and
holds each settlement against its peers, never against a target. Four checks:

- **work**: every works' output a person-hour (a herd's a head-hour), grouped by kind and good. A group whose middle half
  is more than 1.5x apart has no common rate: one `spread:` flag, and its members are not judged one by one. In a group
  that does share a rate, a works off the median by more than 25% and beyond 2 MAD is flagged. A works whose site names
  a grade is a NOTE (the grade is an input).
- **diet**: energy eaten a head a day, `eats` x `economy.food_energy` (grain-equivalent by kcal, 3,400 a kg), off the
  median by more than 15%.
- **run** (`--run [days]`, 120 by default; nightly): each town's share of its needs met, off its region's by more than 5 points.
- **role** (static, hard: no ledger entry excuses it): a food good (a row in `economy.food_energy`) is never also a fuel:
  burned for power (an input of a batch that makes `power`) or drawn by a fuel works (`FUEL_KINDS`: wells, derricks,
  refineries). A good that is both is two goods. And no good is named bare `oil`, which says neither: `cookingoil` or
  `petroleum` (the owner, 2026-12-04, for disambiguation).

A flag is excused only by a ledger entry with a `peer` field naming its check and the works' kinds or ids
(`fields-by-land`, `extraction-by-resource`, `xan-province-yield`): an entry's reason never excuses anything. What is
left is held in `tools/peer_ratchet.json` (`--write`), keyed static and run, and only a new flag fails: an input, a
ledger entry, or a fix. `test-peer.js` runs the static check and its negatives (a bare x1.4 on one works of a group with
a common rate is flagged; a mill off its peers is flagged where a farm is excused by its land). `test_all --nightly`
runs `--run`.

What it found on 2026-12-04: 87 diets off the band, 17 crafts with no common rate, 9 works off a shared rate, and in the
120-day run the Pleasure Dome at 90.3% of its food. The owner handed them to the Sim master the same day; the rulings:

- **Diets: a head's need follows its inputs** (`needs.diet_energy`). Base 0.452 kg grain-eq a day (the rural row's 165 kg
  of grain a year); x1.15 for a settlement's share at heavy work (`heavy` on its spec: Xanadu's camps, the Catch's and the
  Bowl's works, the Bowl's bands on the move, the Stalker forts and posts, Shumar's cadets and forts); x its bodies' mean
  (`bodies`: Shumar's giants 2.4; the Lizardmen's six castes by height, mass by height cubed from a 1.70 m, 70 kg man and
  need by mass to the 0.75, so Tenders 0.47 to Bulwarks 6.1, a town's mix about 1.7x a man). A diet within 15% of its
  need is culture; outside, its grain is set so it lands on the need (grain is the staple; the rest is the culture). Fixed
  that way: the Bowl's rows (they ate their meat and dairy on top of a full ration of grain), Longsong's herders and
  rift rows, the West Rift's fells, pass, Wildcat and Kimr rows, the Tubes. The dark beds' fungus is counted dried (2,900
  kcal a kg). The Tempest's horses' hay and barley moved from `eats` to `feeds`.
- **Crafts: one rate a person-hour each** (`economy.craft_rate`, the median of its works that day, a proxy until a real
  rate is sourced; one rate a good whatever the works kind is called). The tune names the year's output; the crew
  follows (`H.valleyCrafts`, in `H.simValley`: outputs unchanged, crews restated). Dynamos are machines
  (`extraction-by-resource`); the Bowl's ring farms are land (`fields-by-land`). One works making two goods at one rate
  (the West Rift's `sf.metals`, iron and tin) is two works.

- **The Pleasure Dome's 90.3%: its imports never reached it.** Not the shared `oil` (the owner's first guess): before
  any change (08d65b16c) the Dome was hungry for wine, cacao, honey, silk, fruit, pearls and saffron, and the only oil it
  ate was the wells' crude; with the good split alone it met 82.2%. The chain stopped four ways, each fixed at its cause:
  the West Rift's join dropped the Dalab gateway's pool behind Shelf (no wine or pearls for the Great Caravan: Shelf now
  holds what the heartland sends and Shelf does not make); a Xanadu town stored only grain at the year's opening (now
  `T.startDays` of every good it eats, since cacao, silk and the long caravans come after the fall as the grain does); a
  feeder asked its roads for its fed towns' goods only by hand-set floors (now at least its own and its fed towns'
  eating: the Great Caravan's wine 5.7 a day, was 3); the Dome's road had no list for the Dome, so it loaded the Dome's
  stores back up to the capital (now `[]`). And `oil` is now two goods, `cookingoil` (food) and `petroleum` (the wells,
  the dynamos, the licence and council roads, the Geomancers' exports), with the `role` and bare-name checks (the owner:
  "for disambiguation"). The Dome meets 100% over 120 days and 99.8% over a year, every import landing
  (`core/region/tests/test-dome-imports.js`). Still open: a second year's cooking oil (the capital gets about 250 kg a
  year against the Dome's 1,570: Iziz's oil lands at Strongbow with no road inward, Yuni's guild reaches Qiblai once),
  and honey, short across the region (the capital itself goes short). Sixteen other roads leave a stop without a goods
  list (the marches, the beacon, the Flashing Eye, the Tempest, Gihon to Opal Ford, the gold road, the Order's, the
  Train's home, the rangers' gates): some rely on it (the gold comes back that way); not changed.

After them the static and the run checks hold no flag.
