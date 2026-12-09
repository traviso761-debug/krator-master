# The Sim master: first handout

A **domain session**, not under the Xanadu sphere master: it serves every region (architecture doc, section 2c, which
is its charter; read that first). It is here because the Xanadu sphere is its first big customer.

## State (2026-12-03, session `claude/sim-master-1203`, worktree `krator-sim-master`)

**Done**
- **Steps 1-2, the registry**: `core/simulation/params/` (`params.json` the table, `ledger.json` the tuning ledger,
  `kparams.js` and `godot/krator/sim/kparams.gd` the readers, `test-params.js` the checks with a negative each,
  `README.md` the rules, `INVENTORY.md` where every number lived and the order they move in). `sync_core.py` copies
  the table into `godot/krator/sim/`.
- **The worked example**: KCombatNeeds (the party's needs) reads all fourteen of its tables from the registry
  (`needs.*`, `harm.want`). Its Voth, Blakhed and isle-demo sources are mirrors that the test checks are equal.
  Proof (headless): the old constants and the new tables are equal in value and type (15 of 15), and 120 cases give
  one digest before and after. The cases are four activities × five temperatures × three labours × a fire, 30 hours
  each, covering meters, limbs, harm, happiness, band, need_k, morale_shift and describe. The new
  `godot/tests/params_test.gd` keeps that digest, with a negative. The Party Yard tests (`needs_test`, `morale_test`,
  `party_test`, `party_combat_test`) **could not run in this skip-smudge worktree**: they need LFS models and the
  git-ignored kit packs. Run them at integration.
- **The ledger's first 16 entries** (21 with the 2026-12-04 findings), from the tunes: 3 accepted (Blakhed's flat cold, the road's REST without water,
  the giant's diet) and 13 under review (none accepted as a bare multiplier).
- **Travel pacing**, for 06 (superseded 2026-12-04 by one pace and 1:30, below): the entries `clock.*`, `travel.*` and `encounter.road_per_h` are proposed, and
  `KPARAMS.gap` checks them. Compression at 1:13 with a 0.5 km 1:1 apron at each end gives 14.3 real minutes for a
  55 km gap, so I propose **1:20** (10.3 real minutes, 5.1 game hours at the median 6 m/s run). The run is
  6.0 m/s × (1 ± 0.25 for athletics) × (1 − 0.25 × burden), clamped to 4.5-7.5. Encounters: **0.06 an hour** (27% a gap) against
  06's stand-in 0.12 (48%).
- **The 13 sim ids**: ruled (the table below). Grēṭ-Āil's seat in `XAN_TUNE.islands` moved to 845.075,1502.493.
  This is a source change only: its six builds (26 pages, `tools/reach.py`) are rebuilt at integration. The year of
  `test-xan-economy` is the same, line for line, before and after; its one failure, the four-minute speed check, fails
  both ways on a loaded machine. `test-south-integration` passes 13/0.

**The 13 ids from 01's town table.** The rule: a town has one id, the one the sim's valley spec already gives it.
01's `xan.*` aliases are refused wherever the sim has an id; one is adopted.

| 01 proposed | Ruling | Sim id |
|---|---|---|
| xan.qiblai | rename | `skm4jjo2vl` |
| xan.theodiga | rename | `s4zvgepuru` |
| xan.strongbow | rename | `sfgtxw10kr` |
| xan.kirstabal | rename | `sl758m2396` |
| xan.laitwal | rename | `slaitwal0001` |
| xan.strongwall | rename | `sxan7r1sln` |
| xan.great-isle | rename | `lk.great-isle` |
| xan.march.w / xan.march.s | rename | `march.w` / `march.s` |
| xan.viridian | rename | `qb.viridian` |
| xan.landing | rename | `ll.landing` |
| xan.lake.<key> | rename | `lk.<key>` (all 21, Ōlḍ-Thalaba included) |
| xan.iridescent | **adopt** as `qb.iridescent` (the Orders' family, beside `qb.viridian`) | not in `XAN_TUNE.valley` yet: 01 shows it unsimulated until the tune adds it (economy sub-session) |

The `xan.*` ids that are the sim's stay (`xan.gihon`, `xan.pher`, `xan.thalaba`, `xan.tempest`, `xan.beacon`,
`xan.flashingeye`). **Erehwon is `s57bkv9741`** (the city, 25,000; 2026-12-04, answered to 01): `xan.citadel` is the
court inside it (1,200) and `xan.dome` the Pleasure Dome (260), each its own sim settlement, listed by 01 as Erehwon's
parts, never as its id. Gihon's fortress is `xan.gihon.fort` likewise.

**In flight:** nothing running.

**Next three steps**
1. **The peer check** (step 3): **done 2026-12-04, and its findings worked off the same day** (the owner handed them to
   the Sim master). `tools/peer_check.js` (core/simulation/params/README.md, "The peer check"). Diets on
   `needs.diet_energy` (base x heavy work x bodies: Shumar's giants, the Lizardmen's castes by height, the owner's ruling);
   crafts on `economy.craft_rate` (crews follow the tunes' outputs, `H.valleyCrafts`). The static check holds no flag;
   `test-peer.js` 15/0. Page re-cuts ride with the all-builds rebuild (nine builds; told to the coordinator).
   The run's one flag, the Pleasure Dome at 90.3%, was its imports never reaching it (not the shared `oil`; 7d2c83573
   said otherwise on figures written before its runs finished: reverted, ledger.json `errata`). Fixed at the causes
   (Shelf's pool, stores at the year's opening, feeders' wants, the Dome's road) and `oil` split into `cookingoil` and
   `petroleum` (the owner) with the `role` and bare-name checks: 100% over 120 days, 99.8% over a year
   (`test-dome-imports.js`). Open: a second year's cooking oil (no road inward from Strongbow), honey region-wide.
   **06's growth numbers** (5ae18eaaa, 2026-12-04): reviewed against the clock and registered as `growth.progress`,
   `growth.training`, `growth.dojo` (proposed); the shape accepted. Paced by the owner's ruling (ledger `growth-pace`):
   `growth.use` (10 to 100 in at least 90 game days of real use), training at 0.2-0.4x use capped at 50 with a taper
   (a dummy 10 to 30 in 88 days, never 50), the dojo at 0.4x; the readings in `growth-pace-choices` (for the owner).
   06 and the combat owner told what to read (the fight's grant is about 1,100x the use rate today).
   **Stat mods** (the owner, 2026-12-04): `mods.json` (28 basic cyber and bio mods, 16 visible) and `items.mods` (10% a
   stat, fitted only at a cyber clinic or flesh-shaper, no cap, the n-th fee 100 x 2^(n-1)); ledger `mods-rules`,
   `mods-cost` (for the owner). 06 to wire it; the looks owed by core/charactermodels.
2. **The parity test** (step 4). Fixed records (a party of three, a week of needs, a fight's wounds, a crime and its
   arrest, a day of unrest) go through the JS (`77-sim-6-needs.js`, `-crime`, `-unrest`) and the Godot
   (`kcombat_needs.gd`, `crime.gd`, `unrest.gd`) and must give the same numbers. Golden vectors go in
   `core/simulation/params/golden-parity.json`, synced like the other twins. Rows that differ today (crime: seen base
   .05 vs .1, arrest .6 vs .7, reach 300 vs 400) are listed first and settled, not hidden.
3. **The harm model** (step 5). One `harm.*` block: limb hp, wound kinds (cut, puncture, burn, bruise, fracture, want,
   cold, smoke), bleed and clot, pain to consciousness (KO 100, wake 55, blood .45 / .25), healing and infection, and
   the morale shock of a wound. The zealous-wiles mechanics (now on `godot-unity` cdd953abb and `main`) are reviewed as
   proposed mechanics and moved in table by table, as KCombatNeeds was. `KHazardWorld` and `kburnable` then write
   wounds through it, so a burn and a cut sit on one scale. Negative: a hazard that deals hp outside the model is caught.

**The owner's answers (2026-12-04), done**
- **Encounters by region danger.** The rule (`encounter.rule`, `encounter.kinds`, `encounter.party`; `KPARAMS.encounterRate`)
  is a meeting rate. Its inputs per region are in `core/simulation/params/danger.json`: kind, groups out, size and ground,
  never a factor, and the test refuses a `mult`. First source: the Tin-Skulls, with my group counts as a guess. A 55 km
  gap on their trunk comes out at 8% leaving at 08:00 and 15% at dusk; it is 0 where no threat lives. Sneaking lowers it,
  more groups raise it, the clock step does not touch it. 06 writes the GDScript twin as each source's `roll_fn`, and its
  stand-in is `encounter.standin_per_h` until the sources exist.
- **Trudge.** `travel.trudge_ms` 1.1 m/s at labour 1. Thirst reaches 60 in 3.9 game hours (4.7 running). A 55 km gap
  laden is 56 real minutes and 28 game hours: a camp. An 8 km gap is 20.5 real minutes and 10.2 game hours, with one
  drink from the packs.
- **Run by default** (the owner, 2026-12-04: "Yes run by default"; no town clock). `travel.default_gait`: run, walk as a
  player toggle (06 builds it), trudge when overloaded; ledger `gait-run-default`. Checked: a game day of running about
  a town (16 h awake) costs 4 skin draughts of 6 and 3 rations, the night's sleep undoes it, a party is first thirsty
  4.7 game hours after a full drink, and a 1 km town is 1.4 game hours across (`KPARAMS.day`, `KPARAMS.crossKm`).
- **06's encounter twin reviewed** (2026-12-04, `godot/xsphere/xs_danger.gd` at 33055a446): it gives all 28 rows of
  `golden-parity.json` (the four kinds × seven contexts, written by `golden-parity.gen.js`) within 1e-12. Signed off to
  switch on, on one condition: the party's kmh and the reach gate are world (scale-model) km, so on compressed ground the
  twin multiplies by the local ratio first. On today's 1:1 sphere it is right as it stands. `sync_core.py` now carries
  `danger.json` (to `godot/krator/sim/`) and the golden (to `godot/tests/sim/`). `test-params.js` fails a golden not
  re-cut after the table moves. This is the first part of the parity test (step 4).
- **Building destruction's numbers ruled** (2026-12-04, `claude/building-destruction-b558c7` a10808b86,
  `KDestructParams`): `destruct.material`, `destruct.fire`, `destruct.body_fill`, `destruct.crush_k`, all proposed (owner:
  hazards; the body's fill: combat). Adopted as sent except for two changes. Fire runs on the game clock: the session's
  seconds at 1x became game minutes, so it looks the same at 1x. Brick's rupture went from 90 to 70 kPa. `crush_k` and
  `body_fill` are proxies: crush goes into the harm model (step 5), and a body's mass comes from its kit record.
  `radiant_m` mirrors KBurnable. `test-params.js` checks the materials make physical sense, with a negative.
- **Crime settled** (2026-12-04, ledger `godot-js-crime` refused): `crime.seen`, `crime.arrest` and `crime.jail` hold the isle demo's
  values (seen .1, arrest .7 at 400 m, a week). Those are the benchmark's, and Godot already used them. `crime.gd` reads the table, and
  `crime_test` gives the same 13/0 before and after. The JS fallbacks (.05, .6, 300) are used by no caller, because every
  `SIM.crime` passes its tune's numbers. They take the table at the all-builds rebuild. Four entries are new, refused the same day:
  `drum-crime-odds` and `torus-crime-odds` (their own seen and arrest odds), `godot-crime-reach` (hosts set reach to the
  scene's size: 40, 60 and 120 m) and `godot-jail-days` (1-day sentences in Skywatch and the Battered Port; allowed as a
  polity's law, never by scene). Each owner changes its own call.
- **The held sub-sessions' entries settled by the master** (2026-12-04, the owner: "settle them"). Each entry now says what was ruled.
  - Refused, with what the build comes back to:
    - `bk-vital-eat`: 60.
    - `isle-drink-rate`: 5, re-cut on purpose at the isle's rebuild.
    - `secperminute-per-town`: one clock.
    - `drum-site-yield`: a resource grade.
    - `torus-site-yield`: CROPS.at under the dome's air.
    - `bk-season-salt`: a seasoned meal is happier, not fuller, for every kitchen.
    - `um-circuit-boost`: renown.
    - `godot-four-days`: 48 minutes and the step.
    - `godot-run-speed`: one body's speeds (`travel.walk_ms`, `travel.run_ms`) and `movement.run_over`.
    - `godot-notice-14m`: `sense.notice_m`.
    - `traits-two-meanings`: Voth's meaning; the party gets wakeful and sound_sleeper.
  - Accepted:
    - `diet-grain-by-tune`: culture, held to the peer check's energy band.
    - `xan-terraces-fishk`, `xan-province-yield`, `lz-place-make`: proxies, inputs named.
    - `lt-meal`: culture, moving to the fungus food.
    - `er-caravan-keep`: input, under the rule `trade.caravan_keep`.
  - `godot-gaits-travel`, the owner's call: **one pace** (below).
  - `test-params.js` fails a ruling with no reason written.
- **One pace, compression 1:30** (the owner, 2026-12-04: "One pace, re-pick compression"; ledger `godot-gaits-travel`).
  A body walks 1.9 m/s and runs 4.4 (athletics ±25%, a full load −25%, clamped 3.3-5.5) in a scene and on the road alike.
  The road came to the scene, because the scene's speeds are the ones the player watches. At 4.4 the old 1:20 gave a 55 km
  gap 14 real minutes, with the slowest runner's needs at 94. **1:30** gives 10.6 real minutes and 5.3 game hours (8.5 for
  the top runner, 14.1 for the slowest, needs at most 77), 24.6 walking and 42 trudging. A 1 km town is 1.9 game hours
  across at the run. The encounter odds are unchanged (7.7% on the trunk from 08:00). `movement.fight_run` became
  `movement.run_over` (6 m). **Approved by the owner on 01's k30c cut** (2026-12-04, 01's 19366e218): k30d is refused, and k30c's
  sawtooth skyline, edge rectangles, cliff cells and the 230 m strait at Abora-Phēr are 01's to fix. 06 wired one pace (cdf4c4674). `test-params.js` 26/0, and the old 1:20 is now a negative.
- **1:20 and a 60-minute day** (the owner, 2026-12-09, through the Master Build Session while no Sim master ran: "Option 2"; ledger
  `travel-pace-1to20`). 01 drew the sphere at 1:20, so `travel.compress.far` is 20 and a 55 km gap is 14.0 real minutes at 1x
  whatever the sim does (11.2 the top runner, 18.7 the slowest, 7.0 at 2x). Of four options (a 72-minute day, a 60-minute day,
  the 48-minute day with a waterskin draught on the road, a lighter run labour) the owner took the 60-minute day:
  `clock.day_real_min` 60, a gap 5.6 game hours, the slowest runner's needs at most 80, walking 13.0 game hours, a 1 km town
  1.5 game hours across at the run; encounter odds a gap unchanged. Growth's rates moved by 48/60 (the peak stays 90 game days).
  Refused: needs slowed on the road alone (two clocks) and a pace band by road (the ground's scale is 01's; one pace).
  `test-params.js`: the median's band 12-16 real minutes. Branch `claude/travel-pace-1to20-a9cfab`.
- **The parity test, crime** (step 4, 2026-12-04). `golden-parity.gen.js` lifts `hash`, `inHours`, `seenOdds` and `arrestOdds`
  out of `77-sim-6-crime.js` by name and runs them in a sandbox on the table's `crime.*`, so the page isn't edited. It writes
  91 rows: seen odds over witnesses, guards and hours; arrest odds over distance; and 54 rolls with their sentences.
  `godot/tests/sim_parity_test.gd` holds KCrime to every row. It is 4/0, and its negatives are a drifted seen base and the
  JS's old 300 m reach. The known differences are printed, not hidden: the JS's sleepers in a burglary, its unrest factor on
  arrests, and its abstract towns, none of which KCrime has. `test-params.js` (27/0) fails a golden cut from another crime table.
  **Not twins, so there are no rows:** KUnrest (Godot, the bowl of PLAN-POLITICS section 1) and `SIM.unrest` (JS, stages
  from a town's shortages) are two models. So are KCombatNeeds (the party on the road) and `77-sim-6-needs` (a town's
  people). Making either pair one model is a design step: the bowl is the plan's, and the JS predates it.
- **A ride goes at its vessel's own speed** (2026-12-04, for 06's `XsRide.hull_speed`, 6c134fb45). The hull's spec (`speed_mps`, `turn`) is
  the input, so there's no ferry constant in the registry: the sculled long-tail makes 3.0 m/s, and the Lake Erehwon round
  takes 43,429 world seconds (12.1 game hours, 24 real minutes at 1x, 5 at 5x). XsRide's 7.0 is an engine's speed, and stays
  only as the fallback for a hull with no spec. Game hours come from world km at the hull's speed, as they do on foot. In the registry as `travel.ride` (the
  spec is the speed; 7.0 the fallback), and `travel.labour.ride` 0.1: a passenger thirsts 5.4 an hour against the trudge's 9.0.
  A ferry slower than the run (4.4) is right: it crosses water, and it carries a laden party at 3.0 against the trudge's 1.1.
- **Ledger**: 27 entries, each with its owner. The findings (four day lengths, two fight run speeds, AGGRO_M/SEE_M,
  Godot against JS crime defaults, the traits) are review entries.

**Open decisions**
- The groups out per source (danger.json): mine until 05, 08 and 04 give their own.
- The rulings land in their builds' files by those files' owners (the ledger names each); the JS ones at each build's rebuild.
- Sub-sessions: on hold (the owner, 2026-12-04).

**Signed off for audio (2026-12-04, events.json on `claude/audio-design-398b7e`; nothing emits yet)**
- `morale.routed`: once per band, at kparty_combat's `_band_broken` point. Payload: {band, side, pos, size}.
- `raid.alarm`: on the state's change into alarm, once per raid. Payload: {settlement, raid, pos}.
- `raid.gate.shut`: fired by a gate record's own close.
- The hit report's `armour` (metal | scale | leather | cloth | none): the struck zone's outer item. Its family table goes in params, with the harm model (step 5).
- `door.opened` / `door.closed`: on the edge, emitted from KDoor.pose. KDoor is the worldbuilding line's.
- `world.hours.signal`: the sim owns the hours (`clock.signals`, per polity with a town override); the soundscape owns the cue. soundscapes.json `signals` is a mirror until it moves.

## First work

1. **One parameter table** for every quantity (needs rates, output per worker, yield per resource grade, prices,
   spoilage, damage and recovery), as `[G data]` both runtimes read; inventory where numbers live today (JS tunes,
   Godot constants, Skywatch's and Esper's layers) and move them in, a module at a time, each move byte-neutral or
   explained.
2. **The tuning ledger:** every per-place difference, with its reason. Start with the ones already in the tunes.
3. **The peer check** (`test_all --nightly`, ratcheted): every settlement's sim run headless for a set number of days,
   per-head output, consumption, needs met, surplus and shortage, flagged against its kind's range unless a ledger entry
   explains it.
4. **The parity test:** the same records through the JS sim and the Godot sim give the same week.
5. **The shared harm model** (damage, wounds, morale) that combat and hazards both use. Its first input is
   `claude/zealous-wiles-500c7d` (unmerged at 2026-12-03): morale and leadership, stamina and consciousness, stealth,
   wounds as records, the party's needs. Review it as proposed mechanics and fold it in; the Xanadu sphere's 06 wants
   it.

## Sub-sessions (2c)

1. Needs and daily life. 2. Economy, trade and diplomacy (contracts, treaties, offices: wanted by the sphere's 04).
3. Combat (Lizardman warriors: the sphere's 05). 4. Hazards and weather (ecology rules and weather effects: the
sphere's 08).

## Rules it keeps

Sign-off by its next turn (rule 10.8); a build exploring may change the sim on its branch, and the master generalises,
turns into data, or refuses before integration; outcomes follow from inputs, never a per-town multiplier.
