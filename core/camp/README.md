# core/camp: bands and their camps (KCAMP)

The bands that move, and the camps they pitch. Read `PLAN.md` first: it is the whole design (the bands' wander cycle,
the leaders' camps, raids, caravans, expeditions, the world tick), most of which is not built yet.

**Built (2026-10-26):** the census and the pitch, the first of PLAN.md's phase C1, and their first consumer, a band of
the Beast Riders' Raptor tribe camped in the isle demo's east jungle (`openworld/isle-demo`, 48k and 88k).
**2026-11-11 (S4, S6 of `core/simulation/PROPOSAL-LONGSONG-PINNACLE.md`):** the beasts as consumers and capacity (50), the
world tick and the hand-over to the sim (C3, C4: 60), caravans (C6: 65) and raids with their balance caps (C7: 66). Their
first consumer is Pinnacle Rock's year (`settlements/pinnacle-rock/tests/test-pr-economy.js`). Not built: the sites from
the rasters (`extract_sites.py`; a culture's host lays a band's range for now), splits and merges, the leaders' camps,
canopy camps, the march as a `SIM.group` in the window, expeditions (C8).

Everything here is `[G data]`: no three.js, no DOM, records keyed by stable ids. Read in place, never copied: `KRAND`
(core/rand) and `KSPACE` (core/space). A host passes the band's program and the kit's boxes in, so core/camp reads no
kit's globals.

## The API

| Fragment | What |
|---|---|
| `10-camp-cultures.js` | `KCAMP.CULTURES[culture]`: which of a kit's keys is a dwelling, a sleeping tent, the chief's, the council's, a workshop or a pen; household sizes; who works where; the wind (the pens go downwind); the default formation. One row here: `beast-rider` |
| `11-camp-coyote.js` | `KCAMP.CULTURES['coyote-herder']` and `KCAMP.coyoteProgram(season)` (2026-11-16, `kits/coyote` C7): the Sunrise and Sunset goat-and-ostrich nomad bands (`cy_tipi_s/m/l` with `@chief`, `@council`, `@shrine` roles, `cy_feather_rack`, `cy_saddle_rack`, `cy_ostrich_pen`, `cy_fold`, `cy_egg_cache`; `horseshoe` default; `v: 0` summer, `v: 1` winter on stone rings), with declared fallback boxes in `pending`. Own fragment so pages listing only 10 do not move |
| `20-camp-census.js` | `KCAMP.census({id, world, culture, program})` deals the program's dwellings to households and the work to the band's adults: `{pop, adults, children, elders, riders, mounts, households, people}`. `KCAMP.tentIds(id, program)` gives every tent and pen its id, `<band>:<key>:<i>`, the same at every site. `KCAMP.seedOf(world, id)` |
| `30-camp-pitch.js` | `KCAMP.pitch({id, world, culture, program, site, dims(key, v), ground: {ok}, way, wind?, formation?, gap?, common?})` lays the camp out as records: the tents in a ring (or a horseshoe) round the hearth, doors in, the chief's pavilion opposite the way in and the trades by it; the pens downwind beyond the ring; the pasture beyond them; the hedge round it all with its two gates and the pasture's rails with one. `KCAMP.check(camp, ground)` counts overlaps, boxes off the ground and boxes outside the hedge. `KCAMP.box`, `KCAMP.overlaps`, `KCAMP.inPoly` |
| `40-camp-work.js` | **Work camps** (PLAN.md 6.5, 2026-11-02): a crew from a fixed yard that migrates through a range of stands. `KCAMP.stands` (the range on a world grid, stable ids), `KCAMP.workCamp`, `workStart`, `workMove` (strike, march, pitch: the op log), `workNext` (the move rule), `workDue` (down to the seed trees), `workLeft` (a stand's timber: what its last visit took, regrown since), `workAt` (the camp at any hour), `workTree` (a tree's stump, sapling or standing state from what the sim took), `workYield` (what the range gives back a day for ever), `workReplay` (the state from the log). First consumer: the isle demo's lumber crew (`settlements/isle-demo` 47h, `openworld/isle-demo` 88h) |
| `50-camp-beasts.js` | **Beasts as consumers and capacity** (S4 of `core/simulation/PROPOSAL-LONGSONG-PINNACLE.md`, 2026-11-11): from a culture's beast table (the Beast Riders': `settlements/pinnacle-rock/src/15-pr-tune.js` `PR_TUNE.beasts`, a row per `BR_CAMP` mount and the kept herd), `KCAMP.appetite` (kg a day: by diet x mass^0.75 x the table's `lowG`, the owner's low-gravity payoff of 2/3), `beastNeeds`, `packCap`, `pace` (the slowest beast's), `bandBeasts` (the mounts and a kept herd sized for its share of the meat), `meatPlan` (the hunt's and the herd's shares: the owner's 'both') |
| `50-camp-outlaw.js` | **Outlaw bands** (2026-11-09, opt-in; no build lists it yet; Mid Basin's Yuni outlaws, the north-western bandits). `KCAMP.CULTURES.outlaw`: a generic war-camp row, every key pending with a box, its default `program`. A row's `band: [min, max]` sizes the census (10-30 here); `KCAMP.census` is wrapped only for such a row, every other row goes to the old census (`KCAMP.census.base`) bit for bit; `empty` lists the tents no one sleeps in; `idle` names what the adults with no workshop do. `KCAMP.lookout` (ranked lookout records: `sees` the road over the heightfield, `seen` from it, against the sky or by its cover), `KCAMP.lookoutAt`, `KCAMP.outlawCamp` (the census, the lookouts, a hidden site near the best one, the pitch with no pasture or hedge, two of the band on each lookout), `KCAMP.dimsOf` |
| `52-camp-outlaw-hq.js` | **The outlaw HQ programme** (2026-12-14, opt-in; the shared contract `core/camp/PLAN-OUTLAW-HQ.md` of the bandit-faction kits BF-04, BF-05, BF-06, BF-07, BF-11). `KCAMP.outlawHQ({id, world, faction, prefix, stage, census, site:{form 'open' \| 'canyon' \| 'shell', x, z, axis, length, width, wind}, shell, kit, fills, goods, density, containers, road?, ground?})`: a census of 60-150 by stage, split by role; the eleven required slots (boss, vault, store, cages, fence, forge, beds, mounts, lookouts, gate, tribute) sized off it, plus the kit's prefixed slots; fills a piece or a room; laid round a yard, along a canyon's spine (gate at the mouth, boss and vault toward the head, hazard slots downwind past their gap) or into a shell's bays first. `validate` and `RULES` (filled, kinds, census, beds, stores within their containers, hazards, canyon order, shell first), `holds`, `TUNE`. Adds no culture row; reads `KCAMP.lookout` only with a road |
| `outlaws/53-camp-glass-eaters.js` | **The Glass-Eaters (BF-06)** (2026-12-14, opt-in in a subfolder as `fellgang/`; `kits/yuni/PLAN-GLASS-EATERS.md` G4). `KCAMP.CULTURES.glass_eaters`: a sub-camp of 12-30 for `KCAMP.outlawCamp` (keys `ge_tent_chief`, `ge_tent`, `ge_leanto`, `ge_cache`, `ge_still_cart`, `ge_tribute`, `ge_mount_line`, boxed until a kit draws them). `KCAMP.glassEaters.hq(o)`: `KCAMP.outlawHQ` with the band's programme (a 150 m side slot by default, the `yu_ge_*` pieces of `kits/yuni` 59k and Davo's tower as fills, the kiln yard and sulfur shed as kit slots, naphtha, kerosene and sulfur in the magazine's containers). Test `node core/camp/outlaws/test-camp-glass-eaters.js` |
| `54-camp-detachment.js` | **Sponsored detachments** (2026-12-14, opt-in; BF-13 the Goldclaws, `kits/lizardmen/PLAN-GOLDCLAWS.md`): `KCAMP.detachment(spec)`, a state's force by caste that ambushes trains (foresight: the richest, never a changed plan), is broken at 60 % dead or by its HQ burned, and reforms 21-30 days later unless the sponsor cannot spare it, the prey is too thin, its seat is under a punitive expedition or every site is burned; broken twice in 120 days it comes back as a surge with a reprisal. `KCAMP.DETACH` is the tune. 52's `o.absent`, `o.castes`, `o.vault` and `hazards.forge: false` are for it. `core/camp/outlaws/56-camp-goldclaws.js` (opt-in) is the Goldclaws' sub-camp row and HQ; `core/region/55-region-detach.js` runs it on a road |
| `50-camp-tents.js` | **Tents by role and culture** (2026-11-09): the plain-data side of the Tents kit (`kits/tents`: culture-neutral defs `tn-<form>-<size>` and a dress per people). `KCAMP.TENTS` (eleven culture rows: each its dress and the def each role takes; trades by trade; aliases), `KCAMP.tentFor(role, {culture, trade, size})`, `tentKey`/`tentParse` (program keys `tn-yurt-m@workshop:smith`), `tentProgram(o)` (a band's program and its culture row, registered for `pitch` and `census`), `tentDims(dims)` (the kit's boxes grown by each role's yard) and `KCAMP.halt(o)`, a caravan's night halt (PLAN.md 4 and 6.2): a `laager` of wagons round the house's pavilion with the gate on the road, or a `line` along it. First consumer: the Tents kit's sheet (a Scyvoi band's ring, an Iziz caravan's laager); its node test is `kits/tents/tests/test-tents.js` |
| `55-camp-raid.js` | **Raids at the record and abstract levels** (2026-11-17, the Lizardmen's Z4: core/simulation/PROPOSAL-LIZARDMEN.md): PLAN.md section 6.1's rules as pure functions of the two sides' numbers and a hash: `KCAMP.raidStrength`, `raidDefence`, `raidOutcome` (repulsed, skirmish, success; a sack only when the target is broken), `raidTake` (15 % of the movable stock, never the staples' floor), `raidDead` (2 %), `raidStanding` and `raidRecover`, `raidChoose` (hostile, in supply, out of cooldown). Defaults in `KCAMP.RAID`. The host is `core/region/52-region-raid.js` (the valley host's raids, opt-in by a spec's `raids`) |
| `60-camp-world.js` | **The world tick and the hand-over** (C3, C4; S6, 2026-11-11): `KCAMP.world(o)` holds the bands, their range sites and the op log; `KCAMP.tick(W, day)` / `run`: each band not handed over eats (its people by the rules' diet, any food for another; its beasts by 50), forages where it is (its hunters, gatherers and kept herd; its grazers' fodder off the ground; its meat-eating mounts hunting beside their riders), strikes a spent site for the best of its range (`nextSite`, a hash for ties), marches home to be there when the home season opens, and at home is handed over (`load`: its stock lands in its settlement's books; `unload`: it comes back out) through the host (`core/region` `H.valleyHost`). `KCAMP.at` (a band's place, pure of the minute), `books` (made + imported - exported - consumed - lost = closing - opening, across the hand-overs), `travel` (by `core/world` `KTRAVEL`'s links, else across country, marked planned), `plan` (the culture's `assign` names a venture), `fits`, `returnTo`, `siteHas` (regrowth, pure of the day), `hashOf` / `u` (a hash with strings named: `KRAND.hash` floors its arguments) |
| `65-camp-trade.js` | **Caravans on land** (C6): `KCAMP.caravan(spec)` a venture kind: to a market and back, a barter there at its prices (`KCAMP.barter`: sell what it offers, buy what it wants, wanted goods first, within its beasts' load and the market's stock), both ends booked |
| `66-camp-raid.js` | **Raids and their balance caps** (C7): `KCAMP.raids(spec)` a venture kind: parties of bands muster at the target and strike together (`KCAMP.resolve`: strength over defence and a hash pick repulsed, skirmish, success or, only for a broken target, sack); the caps (`KCAMP.RAID_CAPS`: 15 % of a good, staples kept above 14 days, 2 % killed, a budget a season, a 30-day cooldown, standing recovering by the week, fatigue, retaliation logged); the loot booked out of the target through the host and into the bands |

A program is the shape the Beast Riders' kit writes (`kits/beast-riders/src/79-br-camp.js`, `BR_CAMP[tribe].grounds`):
`{tents: [{key, n, v}], pens: [...], hedge: {key, v, gate}, pasture: {fence, ha}}`. The hedge and the rails come back as
closed loops with gate distances; the host cuts them into the kit's pieces with `BR_RUN`.

## Tests

`node core/camp/test-world.js`: the world tick, the hand-over and the caravans (S6), 8 checks with negatives on
`world-fixture.js` (six bands of Pinnacle Rock, two years, a plain host for the sim): every band home every day of the wet
season and out every day of the dry, each in its own range, none starving, the sites regrowing, the books balancing across
every hand-over, a replay from a save writing the same log, a band's place pure of the minute, every barter booked at both
ends within its beasts' load.

`node core/camp/test-raids.js`: the raids' balance proof (C7), 6 checks: ten years from three seeds, no target sacked or
broken, every target's people within 10 %, raided goods under 2 % of what was made, every raid within its caps, the
budgets and the cooldown kept, the raiders paying for a repulse; the negatives the same decade with the caps off.

`node core/camp/test-beasts.js`: the beasts (S4), 7 checks with negatives: a row for every mount, the raptor's ~2.7 kg of meat a day (a third under a full ~4), the one cut on every kind, the diets, the floor's ~90-110 t of meat a year and the grazers outeating their pens, the kept herd sized for its share, a train's pack and pace.

`node kits/tents/tests/test-tents.js` covers `50-camp-tents.js`: every culture row names the Tents kit's defs and dresses, a band of every row pitched whole on the kit's boxes, both halts (laager and line) for every row, each with a negative.

`node core/camp/test-work.js`: the work camp, 10 checks with negatives: stable stand ids, five years of a crew always fed, every pitch at a stand grown back, no stand under its seed trees, the range sustainable, the camp at any hour, replay and determinism, the trees following what was taken.


`node core/camp/test-camp.js`: 18 checks, each with a negative. They cover the census and the pitch on both the Beast Riders' Raptor band (`kits/beast-riders`) and the Coyote herders (`11-camp-coyote.js`, `kits/coyote`): no overlap, inside the hedge, the chief opposite the way in, the doors facing the hearth, the pens downwind, the pasture's hectares, a hole in the ground kept off, the horseshoe's mouth, summer and winter variants, ids stable across sites, and the same camp from the same input.

`node core/camp/test-camp-raid.js`: 11 checks with negatives: the strength and the defence, a fort holding and a village not, a sack only of a broken town, the caps on the take and the dead, the standing's recovery, the choice out of cooldown.

`node core/camp/test-camp-outlaw-hq.js`: the outlaw HQ programme, 23 checks on `tools/ktest.js`: 10,000 seeds a form (open, canyon, shell) with every rule held, the census by stage, the same HQ whatever was drawn first, and a fault and a fix for each rule (a missing cages slot, a store over its containers, a forge beside the beds, works upwind, the boss at a canyon's mouth, a slot too short, a slot outside a shell with room, an unprefixed kit slot, beds or roles off the census, a room fill with no room).
`node core/camp/test-camp-detachment.js`: the detachment, 18 checks (reform 21-30 days over 10,000 seeds, the gates, the surge). `node core/camp/outlaws/test-camp-goldclaws.js`: the Goldclaws' row and HQ, 12 checks.

`node core/camp/test-camp-outlaw.js`: 13 checks with negatives: the Beast Riders' census and pitch unmoved by loading
50, bands within their row's size at 200 seeds (crowded in a small program, tents empty in a big one), on a synthetic
valley a skylined crest scored below a point with ground behind it, a covered point unseen, the chosen lookout seeing
the road unseen, and the camp hidden from the road near its lookout.

## For a host

- **An outlaw band** (adopting 50): list `50-camp-outlaw.js` after `40`; call `KCAMP.outlawCamp({id, world, road,
  ground: {h, ok}, cover, box, water})` with the band's road and the ground it may use; register the lookouts (each
  carries its band's id) and the camp's records in core/tags, stand-ins for every `pending` record until a Yuni camp kit
  lands. A kit's own row names the same kinds and sets its own `band`; the bandits of the dam basins take `outlaw` with
  their own band until they have one.

- Register every record in core/tags before drawing it (88k does: the camp a landmark, its tents and pens children).
- Keep the flora off the camp's ground (88k chains `WORLD.clearHook`). Note that `WORLD.townW` counts what the clear
  hook keeps clear, so a check of the camp's ground has to read it without the camp's own clearing.
- The camp on core/simulation is the host's for now (48k `ISLE_CAMPS.simDeclare`): a settlement of kind `camp`, its
  own walking layer, its places and one actor for each of the census's people. PLAN.md section 7 moves this into
  core/camp with the world tick.
