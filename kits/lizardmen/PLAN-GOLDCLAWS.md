# BF-13 The Goldclaws: the Lizardmen's gold-train guerrillas (proposal, 2026-12-14)

Travis, 2026-12-14: *"a different sort of bandit - a guerilla Lizardman detachment that preys on the gold trains of Xanadu.
this group is sponsored by the Lizardmen and if destroyed, they will attempt to reform it within a month's time."*

**Status: F0-F4 and F6 built (2026-12-14, Travis: "commence build", "work on open issues"); F5's Godot packs owed.** Travis, 2026-12-14: the
Goldclaws, led by the Recurrent Interdictor; "agree with defaults otherwise" (section 9). The steps are section 8 (F0-F6).

## 0. As built

| Step | Where | Checks |
|---|---|---|
| F0 | `core/camp/52-camp-outlaw-hq.js`: `o.absent` (only cages, fence, tribute, mounts; fill `none` with its reason, never laid; rule `absent`), `o.castes` (rule `castes`), `o.vault` goods, `o.water`/`o.grain`, gold 19,300 kg/m3, stage `reforming`, `hazards.forge: false` (a cold forge, laid with the calm slots). Every other call unchanged | `test-camp-outlaw-hq.js` 30 pass; tents rebuilt, verified, baseline updated |
| F1 | `core/camp/54-camp-detachment.js` (`KCAMP.detachment`, `KCAMP.DETACH`) | `test-camp-detachment.js` 18 pass (reform 21-30 days over 10,000 seeds) |
| F2 | `kits/lizardmen/src/57f-lf-goldclaws.js`: lf-coil, lf-seat, lf-weighfloor, lf-granary, lf-mend, lf-perch, lf-gate, lf-haulrack, lf-larder, lf-cache, lf-blind (seeds 7431-7441); row "The Goldclaws (BF-13)" | `verify.py --assert` passes all but `life-records` (kits/fauna's bundle is an LFS pointer in the cloud container) |
| F3 | `core/camp/outlaws/56-camp-goldclaws.js` (opt-in): `KCAMP.CULTURES.goldclaws` (12-30, the kit's own keys, no fire, no pen) and `KCAMP.goldclaws.hq` (the HQ from a detachment record: its castes, stage, hoard) | `core/camp/outlaws/test-camp-goldclaws.js` 12 pass (2,000 detachments, open and canyon) |
| F4 | `core/region/55-region-detach.js` (opt-in `V.detachments`), `LZ_JOIN.valley(Px, {detachments})`, `LZ_JOIN.goldclaws(o)` | `core/region/tests/test-lz-goldclaws.js` 9 pass (110 days: 9 ambushes, 22.5 kg taken off the map, broken day 40, reformed day 66 on another site, books balance); `test-lz-join.js` unchanged |

Differences from the plan: the census is 56-88 (the odd ranges below sum to that, not 61-91); the HQ's census is given by caste,
so the contract's stage bands do not size it. The sub-camp row is `56-camp-goldclaws.js` and uses the kit's keys
(`lc-hide`, `lf-blind`, `lf-cache`, `lf-haulrack`), not `lf_*` boxes. The two fall-back HQ sites were surveyed on scale model 5.1
(the steepest 2 km cells 3-9 km off the road's lower half): `west-bench` 933,1622 (-697 m) across the road, and
`lower-gorge` 952,1616 (-1,207 m) near Gihon. The bullion escort's strength (60 a train) is a guess.
The sim strikes a train only past half way down (below sea level); a break from outside (the player, an army) is
`H.detachBreak(id, day, cause, by)` or a scheduled `strikes` entry. F6 done (LORE.md 6.20). The whole HQ is `lf-hq` on the kit page, laid from `KCAMP.goldclaws.hq` (the kit page alone reads core/camp 10, 20, 52, 54, outlaws/56: `build.py` `CAMP_FILES`); 52 widens an open yard's ring until no two slots touch, so the yard is wide (about 240 m: the coil is 80 m by 62 m). F5's repo side: `kits/kits-manifest.json` and its Godot copy list the 12 new pieces, the sealed bundle smokes clean; the `.glb` packs are gitignored and built on the owner's machine. The six Lizardman town pages that read the kit's src were rebuilt and verified (only the fauna checks fail here: kits/fauna is an LFS pointer in the cloud). Owed:
the `.glb` packs, and the HQ on 1:1 ground (the Gihon road's region is not cut yet), with a ravine-shaped layout once it is.
The proposal doc for review: https://claude.ai/artifact/XsTt1q2zg26oyTsSEYpHXV. Every fact below marked *proposed* was this
plan's invention (all agreed with the defaults); the rest is quoted from the files named.

## 1. Lore first

### 1.1 What the Lizardmen allow (LORE.md 6.20, `kits/lizardmen/DESIGN.md`)

A Lizardman band is not a bandit gang, and it cannot behave like one:
- they **never trade or treat**, **take no captives** (their kin always know where they are), butcher the dead of both
  sides as material (DESIGN.md section 5);
- **no banners, drums or signal fires**; their camps are silent (`src/57-lc-camp.js`);
- **no warlord**: travellers' tales of "a warlord who recently united them" are a garbled account of the Interpreters
  acting in concert, one mind remembering what the others will do;
- **pathogenic rebirth**: the dead are reborn with their memories, sometimes into another caste; the "sickly" ones by the
  eggs are hosts mid-transfer; their kin can track their dead;
- **no gold or jade** in their art; bronze, never iron; odd counts; one deliberate flaw in every band;
- they cannot go high: "too high for them to go comfortably: the rift rim".

So the guerrilla detachment is the opposite of a bandit band in every way that matters, and that is its flavour: it does
not rob for gain, it does not bargain, and it does not stay dead.

### 1.2 Why gold (*proposed*)

LORE.md (Xanadu): *"the Sultanate is rather deficient in iron ore and scrap, and their best weapons are always obtained from
Izizian and Yuni traders. If something were to cut that trade off, trouble may well come to paradise"*, and *"the Lizardmen
... seem to have new leadership, and their raids grow increasingly bold."*

The Interpreters remember Rishtowar VII's army (hired Yuni riflemen, shielded Izani auxiliaries) and the ex-Izani
legionaries who took the eastern Rift floor back 200 years later. **Northern guns are what beat them, and Xanadu's gold is
what buys northern guns.** The gold itself is worthless to them. The detachment is denial: every bar that never reaches
the Mint at Gihon is goldwork never sold north for iron, arms and powder (`xan-tune.js` `gate.iziz` and `gate.yuni`: out
goldwork, in iron, arms, powder). The "new leadership" the Xanadui fear is this detachment's Interpreter, misread.

### 1.3 Where the gold goes (*proposed*)

Laid out by weight on the HQ's laying floor in a squared spiral, each train's lot tallied on an oracle bone, then carried
each season on a spur of the Coil Rounds (PLAN-LIZARDMEN.md Z2) to **the east reliquary** (790,1578; -2,599 m), where it is
drawn into wire and beaten into leaf for the reliquary's constructions: a use "that almost makes sense" (gold conducts; the
Ancients wired with it). Never as ornament. Between carries the hoard sits at the HQ, which is what a player who breaks
the HQ can recover.

### 1.4 The name and the people (*proposed*; the Xanadui names, since the Lizardmen's own cannot be spoken)

- **The faction: the Goldclaws** (Xanadui *Ghol-Kalos*, worn by hand by `tools/names/tongues/xanadui.py`'s rules;
  Travis, 2026-12-14). What the Sultanate, the Golden Tears and the game call them. **"The Five-Fifths"** survives only as a
  joke in dialogue: the Sultan's assessors at Gihon take the Fifth of the gold, the Goldclaws take all five. The joke started
  in the Golden Tears' court at Strongwall, and the assessors hate it.
- **The leader: the Recurrent Interdictor** (Travis, 2026-12-14; Xanadui *Riqaraṇṭ Iṇṭarḍikṭar*, worn by hand). An Interpreter (3.03 m, spiral pupils) who stands over each
  ambush and "weighs" the train: he chooses which load is taken and which mules die. He has been killed, the Tears' ledger
  says, four times. He is known each time by **his bronze gorget**, whose leiwen band has **one tooth missing at the same
  place** (the deliberate flaw: the same mind casts the same flaw in every body). When the gorget is seen again, the
  Goldclaws have reformed. He is the "new leadership" of the northern rumours.
- **His lieutenants** (the Tears' names for them):
  - **Millstone** (*Milsatõ*), a Bulwark (3.80 m) who closes the road behind a train.
  - **Odd-Count**, a Line warrior who always leaves an odd number of dead and takes the rest.
  - **The Tally-Bone**, a Tender (1.22 m) who scratches each train's weight on an oracle bone at the ambush site and leaves
    a second bone there, face down: the only message the Goldclaws ever send.
  - **The Porter**, the Drover who leads the haulers carrying the bars away.

## 2. Ground and routes (measured on scale model 5.1, 2 km cells)

The bullion all goes one way now: **`road.sw-gh`**, Strongwall's assay to Gihon's Mint (`core/region/data/xan-tune.js`:
130 km, 3 carriers, `share: {gold: 1}`, about 5 days at 25 km a day), about **343 kg of gold a year** (Strongwall PLAN
section 4, 8,400 kg of concentrate). Trains are donkeys under mounted escort (Strongwall PLAN: the garrison rides horses,
the trains are donkeys).

| Point | px | Elevation | Mean T | Rain |
|---|---|---|---|---|
| Strongwall (assay) | 912,1640 | +755 m | 18 °C | 878 mm |
| the road's line at 40 % | 929,1627 | +65 m | | |
| the road's line at 60 % | 938,1621 | -795 m | | |
| Gihon (Mint) | 955.7,1607.9 | -1,600 m | 31 °C | 1,082 mm |
| Komodo (sponsor) | 865,1617 | -2,452 m | 35 °C | 4,000 mm |
| the east reliquary | 790,1578 | -2,599 m | 36 °C | 1,631 mm |

**The road drops 2,350 m.** Its upper half is highland, which the Lizardmen avoid; **the lower half, below sea level, is
their hunting ground** (about the last 60-70 km into Gihon). The gold mines (4,812 m) and the ore road `road.sw-gold` are
far too high: the Goldclaws never touch the concentrate. The Golden Tears' camp stays Komodo's war band's target (Z4).

**HQ, default (*proposed*): a ravine shelf at about px 942,1623**, -540 m, 25 °C, ~925 mm, some 700 m of relief within
10 km, 7-9 km south of the straight line of the road at its 60 % mark, about 40 km from Gihon. Every figure is a 2 km cell's
and the road's real path is not a straight line: re-pick on the 1:1 ground when the Gold March is cut (F1).

**Sub-camps (2, *proposed*): lying-up places**, 12-30 each, on the road's lower legs: one near the line's 50 % mark where it
crosses sea level, one 15-20 km short of Gihon. Pitched by `KCAMP.outlawCamp` out of the road's sight.

## 3. How a military detachment differs from an outlaw camp

| | An outlaw HQ (`KCAMP.outlawHQ`) | The Goldclaws |
|---|---|---|
| Why it exists | regional `orderliness` falls; loot | a state's war aim (denial); sponsored |
| Who | a census by role: boss, raiders, followers, captives | a census **by caste**: 1 Interpreter, Bulwarks, Line warriors, Drovers, Makers, Tenders; no followers, no young |
| Supply | what it steals | **sent from Komodo** on a Coil Round spur: grain, dried fish and meat, bronze ware; it keeps none of the loot |
| Growth | buds sub-camps from its surplus | never buds from loot; its size is the sponsor's choice (section 5) |
| Captives, fence, tolls | ransom cages, a black-market fence, a tribute post | **none**: no captives, never trades, no tolls; a field larder instead |
| Mounts | pens and picket lines | **none**: on foot like the war bands (PLAN-LIZARDMEN Z4); Drovers' carrying frames |
| Fire and noise | forge, cookfires, a boss's banner | **no fire at all**: a cold mending bench; no banners, drums or signals |
| Death of the boss | the faction shatters; a successor in 90-180 days | **the same Interdictor returns within a month** (section 5) |
| Player talk | bribe, duel, fence, buy back | none: they never treat. Other levers (section 6) |

## 4. The camp kit (`lf`, in `kits/lizardmen`)

On `core/engine`, read in place by the Lizardmen kit's page (no bundle: the kit is not bundled into other pages). One new
fragment, **`kits/lizardmen/src/57f-lf-goldclaws.js`** (prefix `lf`, seeds 7431+), beside `57-lc-camp.js`, plus the
existing tents reused. Every opening has a real leaf: hide flaps, woven reed doors on bone pins, lacquered hide shutters (no
black voids).

| HQ slot | Fill | What it is |
|---|---|---|
| `beds` | `lc-hide` (reused) x n, wound as **`lf-coil`** | the lying-up spiral: hide tents set along a squared spiral, each 1.25x the last, turned 105°, winding in to the Interdictor |
| `boss` | `lc-seer` (reused) | the Interdictor's tent; inside, the gorget's bone stand and the spiral pupils' shade screen |
| `vault` | **`lf-weighfloor`** | the laying floor: fitted polygonal stones in a squared spiral under a hide canopy on bone ribs; bars and dust bags laid by weight in bronze-bound reed trays (capacity by the CARGO rule; gold 19,300 kg/m³ binds on kg); an oracle bone pegged by each lot |
| `store` | **`lf-granary`** | reed baskets on bone stilts: Komodo's grain, dried fish and meat (`TUNE` water 0: a stream at the shelf) |
| `forge` | **`lf-mend`** | the Makers' cold bench: sinew lashing, lacquer pots, bronze blades re-hafted; no hazard |
| `lookouts` | **`lf-perch`** | a reed hide on a bone tripod in the canopy, `KCAMP.lookout` ray-marched to the road |
| `gate` | **`lf-gate`** | a triangular bone gate in a thorn-and-cane screen, its leaf woven reed |
| `mounts` | `none` | (contract amendment, below) the Drovers' bone-and-cane carrying frames racked at **`lf-haulrack`** |
| `cages` | `none` | they take no captives; optional **`lf_larder`**: hide frames and hooks, drawn dried and brown, orderly, no splatter (DESIGN.md section 5): the trains' donkeys and the dead of both sides |
| `fence` | `none` | they never trade |
| `tribute` | `none` | no tolls; optional **`lf_cache`**: a lined pit under a lacquered hide lid, a spiral-glyph stake, where a haul waits for the Coil carry |
| (sub-camps) | **`lf-blind`** | the ambush blind: reed and hide over a bone frame in the undergrowth, a reed door |

**Contract amendment needed** (core/camp/PLAN-OUTLAW-HQ.md; agreed among the kits that use it): a required slot may be
filled `{fill: 'none', why}` when the faction's row says the role does not exist (`captives: 0`, `trades: false`,
`tolls: false`, `mountsPerRider: 0`), and the audit then checks the `why` instead of a piece. Roles gain an optional
`castes` split for a non-human census. Stage gains the faction end state `reforming` (the contract allows a faction's
own end state).

**Census (odd counts):** 56-88 in all at `established` (contract band 60-120): the Interdictor 1, Bulwarks 5-7,
Line warriors 33-51, Drovers 13-21, Makers 3-5, Tenders 1-3. `surge` (after reforms, section 5) to 111.

**The sub-camp row**: `core/camp/outlaws/5x-camp-goldclaws.js`, `KCAMP.CULTURES.goldclaws` (keys `lf_*`, band 12-30,
no fires, no mounts, no tribute piece).

## 5. The sim: the detachment and its reform

A new pure module, **`core/camp/54-camp-detachment.js`** (`KCAMP.detachment`, `[G data]`), generic for any sponsored band
(later: Hooked-Sun privateers, a Vothic death squad), opt-in in the east Rift's joint run (`core/region/data/lz-join.js`).

### 5.1 The record

```js
{id: 'bf13', kind: 'detachment', name: 'The Goldclaws',
 sponsor: {polity: 'lizardmen', seat: 'spnqhezhiw'},              // Komodo
 prey: {roads: ['road.sw-gh'], goods: ['gold'], below_m: 0},       // only legs under sea level
 leader: {id: 'bf13.assessor', caste: 'interpreter', incarnation: 1, flaw: 'gorget-tooth-7'},
 census: {total, castes: {interpreter: 1, bulwark, line, drover, maker, tender}},
 state: 'active' | 'broken' | 'reforming' | 'withdrawn',
 hq: {site, burned: [{site, day}]}, subs: [...],
 hoard: {gold_kg}, memory: {killers: [], sites: []}, reforms: [{day, incarnation}]}
```

### 5.2 Ambush

- At most one ambush per 10 days, on a train on a `prey` road leg below `below_m`.
- **Foresight**: the Interpreter picks the train with the most gold (decoys never work on them).
- Resolution: `KCAMP.resolve` (`core/camp/66-camp-raid.js`) with the train's escort as the defence. Success takes the whole
  load; skirmish half; repulse nothing and costs morale as a repulsed raid does. The donkeys go to the larder.
- The haul goes to `hoard`; each season the Coil spur carries the hoard to the east reliquary (`hoard` to 0).
- The Xanadu books: the gold never lands at Gihon, so the Mint, the Fifth and the goldsmiths' goldwork for the gateways all
  fall short in the tune's own accounts.

### 5.3 Destruction

The detachment is **`broken`** when any of: the HQ is taken (the gate and the laying floor held by the enemy), the Interdictor
is killed, or 60 % of its census is dead. Then:
- the survivors go home to Komodo; the hoard at the HQ is the victor's (the player's or Gihon's);
- the HQ site goes into `hq.burned` with the day; the killers' unit ids into `memory.killers`.

### 5.4 Reform (the "within a month")

- **When**: `reformAt = day + 21 + KRAND.hash(world, id, 'reform', incarnation) % 10`, so **21-30 days**. Lore: the time a
  host in Komodo's nest-hall hospice takes the dead Interdictor's mind (pathogenic rebirth).
- **Gate at `reformAt`** (each a plain function):
  1. Komodo can spare the castes: its garrison of 300 less what its own war band and defence need (Z4's numbers);
  2. the prey is still worth it: at least 20 kg of gold moved on `road.sw-gh` in the last 90 days;
  3. Komodo is not under a punitive expedition that season.
- **Pass**: state `active`, `leader.incarnation + 1` (same id, same flaw), a new census drawn from the hash, a **new HQ site**
  from the candidates excluding any burned in the last 180 days, sub-camps re-pitched; the sponsor's ledger debits the bronze
  ware and grain sent.
- **Fail**: state `reforming`, retried each week; after 4 failed weeks, `withdrawn`, rechecked each season.
- **Memory and grudge**: the reformed band prefers trains escorted by a unit in `memory.killers` (ties broken that way), and
  posts one more lookout.
- **Escalation**: broken twice within 120 days, the next reform comes at `surge` size (up to 111), and Komodo's war band logs
  a reprisal raid on the base of the unit that broke it, under Z4's rules and caps.

### 5.5 Ending it for good (*proposed*)

- **Vigilance**: escorts strong enough that no ambush succeeds for 90 days: the sponsor withdraws them (gate 2's cousin:
  "the gold still flows, but it cannot be stopped").
- **The hospice**: a strike on Komodo inside the 21-30 day window kills the host: that reform fails and the Interdictor's
  incarnation is "lost" for a year. It is a war: it brings Komodo's whole war band and the risk Rishtowar's army met.

### 5.6 The test

`core/camp/test-camp-detachment.js` on `tools/ktest.js`: over 10,000 seeds, reform always lands 21-30 days after a break when
the gate passes; never before; never on a burned site within 180 days; withdrawn after 4 failed weeks; the hoard conserved
(taken = carried + recovered); `T.neg` with a fault and a fix for each.

## 6. Player interaction (they never treat)

- **Recover the hoard** before the season's Coil carry: the HQ's laying floor can hold tens of kilograms of the Sultan's gold.
- **The bounty that keeps paying**: Gihon posts a Tier 3 bounty on the Recurrent Interdictor, and pays it every incarnation.
- **Escort contracts** with the Golden Tears and Gihon's garrison on `road.sw-gh`.
- **The Flashing Eye's warnings**: the Order's mirror line sees a detachment moving on the Rift floor the same day (LORE 6.20,
  *proposed* there).
- **Change the plan on the road** (*proposed*): the Interpreter's foresight reads a train's future; a train whose route or
  load is changed after it leaves makes that future "change retroactively", which they find disgusting (the Lie). Such a
  train is never the one ambushed. Never explained in game.
- **The Tally-Bones**: the face-down oracle bones left at each ambush; the History Monks pay for them.

## 7. Files (proposed)

| File | What |
|---|---|
| `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` | row `BF-13` (done in this PR, marked proposed) |
| `kits/lizardmen/PLAN-GOLDCLAWS.md` | this plan |
| `core/camp/54-camp-detachment.js`, `test-camp-detachment.js` | `KCAMP.detachment` (section 5) |
| `core/camp/52-camp-outlaw-hq.js` | the `fill: 'none'` amendment (PR 38's code; agreed first) |
| `core/camp/outlaws/5x-camp-goldclaws.js` | the sub-camp row |
| `kits/lizardmen/src/57f-lf-goldclaws.js` | the pieces (section 4) |
| `core/region/data/lz-join.js` | opt-in `detachments: ['bf13']` in the joint run |
| `LORE.md` 6.20 | a line for the Goldclaws, once agreed |

## 8. Steps

| Step | What | Checks |
|---|---|---|
| **F0** | the contract amendment (`fill: 'none'`, `castes`, `reforming`) agreed with the bandit kits, written into 52 and its test | `test-camp-outlaw-hq.js`; tents rebuilt, verified, baseline |
| **F1** | `KCAMP.detachment` and its test (section 5); the HQ and sub-camp sites re-picked on the ground | `test-camp-detachment.js` |
| **F2** | the pieces in `57f-lf-goldclaws.js`; the kit's row | `kits/lizardmen` `verify.py --assert` (no voids, z-fight audit), engine fingerprint |
| **F3** | the HQ filled through `KCAMP.outlawHQ` with the kit's pieces; the sub-camp row | the HQ audit; a sheet shot of HQ and a blind |
| **F4** | the joint run: the Goldclaws on `road.sw-gh` in `lz-join.js` | `test-lz-join.js` (new checks: ambushes, a break, a reform in 21-30 days, the hoard conserved); Xanadu's other tests unchanged |
| **F5** | Godot: the pieces through the kit's capture pack; the record exported | Godot tests on 4.7.2 |
| **F6** | LORE.md and the scope row from proposed to agreed | |

## 9. Open questions (answered 2026-12-14: Travis agreed every default, with 3 and 4 renamed)

1. Why gold: **denial of northern iron, arms and powder; the gold worthless to them.**
2. Where the gold goes: **the east reliquary, as wire and leaf; the hoard at the HQ between seasonal carries.**
3. The name: **answered: the Goldclaws in game; "the Five-Fifths" only a joke in dialogue** (Travis).
4. The leader: **answered: the Recurrent Interdictor** (Travis): **an Interpreter, the same mind each incarnation, known by the gorget's missing tooth.**
5. Reform: **21-30 days, the hospice host's time, from Komodo.**
6. The gate on reform: **Komodo can spare them, the prey still worth it, no punitive expedition that season; 4 failed weeks to withdraw.**
7. Escalation: **broken twice in 120 days: bigger, plus a reprisal raid by Komodo's war band.**
8. Ending it for good: **90 days of failed ambushes, or the hospice strike (a war).**
9. Hunting ground: **only `road.sw-gh` below sea level; never the ore road or the mines.**
10. The HQ: **a ravine shelf at about px 942,1623, re-picked on the ground.**
11. Mounts: **none, on foot; donkeys taken go to the larder.** (Pack hexapods from `kits/fauna` are the alternative.)
12. The larder drawn at the HQ: **yes, dried and orderly, as the bone hall.**
13. The trick of changing a train's plan on the road: **in, never explained.**
14. The contract amendment (`fill: 'none'`): **yes, agreed with the other bandit kits first.**
