# BF-14 The Ifrilen (the Red Frills): Tabisti lizard-rider bandits of the East Abyss floor

A proposal (2026-12-14, doc https://claude.ai/artifact/6v65xAbFt6pY3p4sUhYmKp with 16 open questions; asked by the owner: "scope a lizard riding Tabisti bandit group in the abyss"). Built in part: section 0.
The proposal doc with the open questions and their defaults is the project's doc; this file is the plan the build follows
once the owner agrees. Names, sites and numbers marked *(guess)* are mine and wait on the owner.

## 0. As built (2026-12-14; the owner: "go ahead an build")

| Step | Built | Where | Checks |
|---|---|---|---|
| IF0 | LORE 6.9 paragraph; the BF-14 row agreed (boss the Ostler) | `LORE.md`, the bandit scope | |
| IF1 | `KCAMP.herd(T, o)`: ridden, remounts, pack, breeding, young by year, the great beast; births, replacement, surplus; feed a day; pens from each beast's footprint; `KCAMP.herd.check` | `core/camp/herd/57-camp-herd.js` (opt-in folder) | `node core/camp/herd/test-camp-herd.js` 11 pass |
| IF2 | `o.herd` on `KCAMP.outlawHQ`: the mounts slot pens the ledger on its pens' area, the store keeps the feed, rule `herd`. 52 taken from PR 42's branch (`claude/project-thread-p47qaw`) with its test | `core/camp/52-camp-outlaw-hq.js` | `node core/camp/test-camp-outlaw-hq.js` 30 pass |
| IF4 | `KCAMP.CULTURES.ifrilen` (lie-up 12 to 30), `KCAMP.ifrilen.BEASTS` (checked against the fauna records), `KCAMP.ifrilen.hq` (census first, then the herd on it; salt-rice, fish, fodder in drawn containers; fence absent; lacquer bench gap 30 m) | `core/camp/outlaws/58-camp-ifrilen.js` | `node core/camp/outlaws/test-camp-ifrilen.js` 10 pass (3,000 seeds) |
| IF3 | 17 pieces, row `Ifrilen camp (BF-14)`: every HQ fill, the clutch yard, wallow, breaking ring, and the lie-up keys. In `extra/`, so Locus, Mungo and Verge are untouched | `kits/eastern-abyssal/extra/65t-ifr-camp.js`, `build.py` | `verify.py --assert` and `--query "?interiors=1" --assert` pass (voids 0) |
| IF5 | `KCAMP.ifrilenRide`: rides only by night (19:00 to 05:00, 45 km a night; a driven pack lizard 25); `chase` is `raidChase` at that pace with the lake rule (a column that reaches the salt lake's shore before it is cut off is away, unless the chasers swim; linger 1 h); `clutchTake` (whole clutches, half the yard, never the last), the good `lizard-eggs` (0.75 kg an egg in a sand basket, 360 kg/m3) carried by `raidCarry`, `eggsAlive` (two warm nights, then a quarter a night), `hatch`; `STAGES` with `commissioned` [80, 120], `next` (commission only from established or surge and only once the Ostler is unmasked), `hq` (a commissioned HQ lifts the toll: tribute absent) | `core/camp/outlaws/59-camp-ifrilen-ride.js` (opt-in) | `node core/camp/outlaws/test-camp-ifrilen-ride.js` 19 pass |
| IF6 | the riding lizard in `KMount.SPECIES` and `travel.mount` (saddle = the rig's `Socket_Rider`, 1.07 m), its box in `KCombatBestiary.FAUNA` | `godot/krator/party/kmount.gd`, `godot/krator/combat/kcombat_bestiary.gd` | `godot/tests/ifrilen_mount_test.gd` 7 pass |

`kits/tents` rebuilt and verified (it reads core/camp's top level, which now holds 52). Default `established` HQ (world 7):
105 people, 212 beasts penned (81 ridden, 41 remounts, 14 pack, 3 breeding, 72 young, the great lizard), about 2,800 m2 of
pens, 124 kg of fish and 42 kg of fodder a day.

IF5 note: `raidChase` spreads a night's ride over the whole day, so the column's first-night lead is understated; a host
that wants the exact night timeline uses `ride`. Not yet wired into a region host's raid loop (no host loads the East
Abyss bands yet). Godot `creature_fight_test` fails in the cloud on every species (rigs are not in this checkout, then a
null crash and a hang): not the lizard's doing; run it on the owner's machine.

**Owed:** a region host calling IF5; IF7 (the Clutch on its ground in
`openworld/east-abyss`); the great breed as its own Godot mount (needs a scaled rig and saddle); the crimson-frill tack slot
(`Slot_Tack_IfrilenFrill`, a re-export of `abyss_outlands_fauna_rigged.glb`); the HQ Godot pack (the captured-pack route is
on PR 34's branch); the three trot and run speeds are stand-ins. When PR 38 and PR 42 land, take the union of 52.

## 1. Who they are (lore first)

- **People.** Pure-strain Tabisti of the abyss floor (`LORE.md` 6.9: the *Ibisen*, speakers of Tabist). Mostly the floor's
  **lizard drovers**: the riders who carried the floor's trade on the common riding lizard before the Geomancers licensed
  ghaunt-ox teams and their own great-breed lizards on the Mungo to Lower Verge road (`core/simulation/PROPOSAL-EAST-ABYSS-YUNI.md`
  232) *(my backstory)*. Joined by stable hands from Mungo's caravanserai and Locus's yards, younger sons of the salvage-delta
  villages, and a few deserters from the Geomancers' lizard patrols ("lizard riders patrol in sixes", `LORE.md` 6.9).
- **Name.** *Ifrilen*, "the Frills": Tabist plural of *afril* (English *frill* with the *a-* noun prefix and the *i-…-en*
  plural, `LORE.md` 6.9). Outsiders say **the Red Frills**. They lacquer their mounts' frills crimson with stolen
  *abyss-lac* (Liikofi's lacquer); a raised crimson frill is their stand-and-deliver. *(guess: the owner often renames)*
- **Boss** (chosen by the owner, 2026-12-14): **the Ostler** (Tabist *Awstler*), the stablemaster of Mungo's caravanserai
  court, where every caravan and nomad squad leaves its beasts for the night (`settlements/mungo/DESIGN.md`). He hears every
  cargo, route and guard count and passes them to the band; he never sets foot in the Clutch. In Mungo he is a respected
  neutral, and unmasking him is a quest. The band's one great-breed lizard, stolen from Locus as an egg, is kept for him at
  the Clutch. The HQ's `boss` slot is his deck, held by Sixth.
- **Lieutenants** (agreed 2026-12-14): **Sixth** (*Asikst*), the one rider of a Geomancer six who came back from the hot floor, who
  knows the patrols' rounds and holds the Clutch in the Ostler's name; **Old Cold-Blood**, the breaker, who breaks the four-year-olds to the saddle; **Lacquer-Nails**,
  a Liikofi lac merchant's disowned daughter, the band's fence in Mungo's neutral treaty market.
- **Ethos and gimmick.** They ride by night and lie up by day in wet shade; camels and horses sicken on the floor
  (`PROPOSAL-EAST-ABYSS-YUNI.md` 151), ox teams are slow, and the common riding lizard swims (`kits/fauna`
  `riding-lizard`: walks, runs, swims), so their escape is across a salt lake where nothing else follows. They rob kerosene,
  abyss-lac, swamp-copal and salt-rice trains, steal clutches of eggs from stable yards, and rob **Sfenops' protection gifts
  to the Free Dasri at Furrow** (`PROPOSAL-EAST-ABYSS-YUNI.md` A1), so the Dasri raid Sfenops' upper fields anyway; then they
  sell Sfenops "escort". Reed Lake's watchtowers "against raiders" (`LORE.md` 6.10) watch for them.
- **Player interaction (beyond fighting)** *(guess)*: pay the **Frill Toll** for a **red scale** (a shed riding-lizard scale
  lacquered crimson, tied to the lead beast's bridle); buy a stolen broken lizard cheap (its scale-cut brand gets it seized in
  Locus); race a rider across a salt pan for safe conduct; return a stolen clutch to Locus for a reward; Sfenops hires the
  player to stop the gift robberies.
- **Neighbours** *(guess)*: a wary truce with BF-12 the Dust-Devils at the scarp ("camels above, lizards below", Verge's
  `DESIGN.md`): loot swapped at a scarp spring, neither rides into the other's ground. The Geomancer sixes are the enemy.
- **End state.** Besides `shattered`: **`commissioned`**, the band taken on as Tabisti lancers (the Godot tack slot
  `Slot_Tack_TabistiLancer` already exists), its own form of the Reivers' `bought-back`. *(guess)*

## 2. Ground (probed on the scale model, 2026-12-14; the site choice is a guess)

| Place | px | Ground | Role |
|---|---|---|---|
| **The Clutch** (HQ) | 1290, 898 | about -1,700 m, on the dry foot of a rock spur that rises to +395 m at 1296, 904, between Tafidda's salt lake (-2,100 m) and the hot sump south of it (-2,300 to -2,420 m) | the HQ: hatchery sand on the warm shore, lookouts up the spur, the lake as the way out |
| Mungo to Verge road | 1322,828 to 1268,949 | the trough past Tafidda (1293, 882) | sub-camp leg 1: kerosene, lac, copal |
| The river road | Liikofi 1316,797 to Middle Tabisti 1311,761 to Bir-Sakhr Reed 1293,727 to Sfenops 1282,663 | -1,350 to -1,500 m bench | sub-camp leg 2: lac, salt-rice, rubber |
| The gift track | Sfenops 1282,663 up to Furrow 1276,639 (-593 m) | the scarp | sub-camp leg 3: the protection gifts |
| The Oven | 1290, 930 | -2,300 to -2,420 m | the hot sump crossed only at night: the pursuit's wall |

The open-world cut `openworld/east-abyss` covers all of it (Mungo, Tafidda, Verge, Liikofi, Sfenops are among its 16 sites).

## 3. Mounts, a real feature

What exists: `kits/fauna/krator-fauna-abyss.js` has the **riding lizard** (3.05 m, 340 kg; the **great** breed 1.9x, 2,300 kg,
Locus's and Mungo's; omnivore, swims, docile, a clutch of 14 eggs a year in warm sand, broken to the saddle in its fifth year,
lives 35) and the **pack lizard** (300 kg, draught and pack). `core/camp/50-camp-beasts.js` (S4) sizes a band's beasts from a
culture table (appetite per kg^0.75, pack kg, pace km a day, a kept herd). `core/camp/55-camp-raid.js` counts mounts in raid
strength and drives off beasts. Godot has `abyss_riding_lizard` and `abyss_pack_lizard` rigs (`godot/krator/caravan_spawner.gd`,
tack slots `GeomancerSurvey`, `TabistiLancer`, `AbyssNomad`) and the party's ridden beasts (`godot/krator/party/kmount.gd`), which
has no lizard yet. The outlaw HQ's `mounts` slot today is one number (riders x `mountsPer`) at a flat 6 m2 a beast.

What this adds, all `[G data]`:

1. **A herd ledger** (`KCAMP.herd`, a new core/camp fragment, generic for any mounted band): from a band's riders and a beasts
   table it gives the standing herd by class: ridden mounts, remounts, pack beasts, breeding females, the young by year (to
   the breaking age), the hatch or birth a year, and the surplus sold; the feed a day (`KCAMP.beastNeeds`); and pen area per
   beast from the beast's footprint (length x width plus clearance), not a flat 6 m2.
2. **An opt-in `o.herd` on `KCAMP.outlawHQ`**: the `mounts` slot's need comes from the ledger, and the kit can add herd
   slots: `ifr_hatchery` (warm-sand egg yard, sized by clutches), `ifr_wallow` (mud and water shade: lizards cool in it),
   `ifr_breaking` (the ring), `ifr_feed` (fish, carrion, duck as goods under the CARGO rule), `ifr_tack` (saddles, frill
   lacquer; `hazard` for the lacquer fumes *(guess)*). Default off: every existing HQ reads the same.
3. **Riding in raids**: night pace and the lake crossing as a pursuit rule; `KCAMP.raidDrive` already drives off beasts, and
   egg clutches become a good (`lizard-eggs`, with a density) the raid can carry.
4. **Godot**: `abyss_riding_lizard` (and the great breed) in `KMount.SPECIES`, so the player can ride a bought or stolen
   lizard; a crimson-frill tack slot (`Slot_Tack_IfrilenFrill`) on the rig.

Default census *(guess)*: `established` about 100 people (boss 1, lieutenants 3, riders 48, scouts 8, smiths and lacquerers 3,
cooks 4, followers 27, captives 6); herd about 150: 84 riding lizards (1.5 a rider), 10 pack lizards, 12 breeding females,
about 44 young in four year classes, the boss's one great lizard. Feed about 1 kg a day per riding lizard (a reptile's
appetite, far under a mammal's: the constant is an open question).

## 4. The camp kit (prefix `ifr_`)

Default home: **`kits/eastern-abyssal`** (the salvage-delta culture the band comes from, on Locus's engine fork), a new
fragment block like the frontier kits' extras; the urban `kits/tabisti` is zero-salvage and civic, so only its
`tb_beetle_lizard_kraal` is borrowed as a reference. Pieces *(guess)*:

- `ifr_ostler_deck`: the boss's stilt deck (held by Sixth) under lacquered sun-sails, a stolen ayvan's carved posts (a room: interiors).
- `ifr_clutch_yard`: the hatchery: a walled warm-sand yard, half sail-covered, egg pits, crimson rags on stakes.
- `ifr_shade_line`: the stable: open-sided sail lines over mud wallows, a picket rail per stall, sized by the ledger.
- `ifr_breaking_ring`: a post-and-rope ring with a snubbing post.
- `ifr_salt_vault`: a sunken salt-cut cellar with a plank door (the vault).
- `ifr_stilt_cage`: cages on stilts over the brine (captives cannot wade out).
- `ifr_tack_shed`: saddlery, claw rasp, a lacquer bench and a small forge.
- `ifr_feed_rack`: fish and carrion racks and jars (the feed store).
- `ifr_spur_post`: lookout up the spur, a sail shade and a signal mirror (tin-mirror, `LORE.md` 6.9).
- `ifr_causeway_gate`: a salvage-and-reed gate on the causeway.
- `ifr_toll_post`: the Frill Toll post: knotted red rags and a scale board (tribute).
- `ifr_lieup`: the sub-camp's day lie-up: one sail, one wallow, a picket line.
- Beds: the kit's poor salvage stilt shacks and hammocks under sails.
- Fence: none at the HQ; Lacquer-Nails trades in Mungo's market (`o.absent.fence`, the option PR 42 added).

No black voids: every opening a plank or reed door, a shutter, a sail flap or a lattice with light behind it.

## 5. Steps

| Step | What | Where |
|---|---|---|
| IF0 | Lore and the row: `LORE.md` 6.9 paragraph, the BF-14 row final, names into `core/names` if Tabist names live there | `LORE.md`, `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` |
| IF1 | The herd ledger and its test (`T.neg` with a fault and a fix: a herd short of breeding stock, pens smaller than the beasts) | `core/camp/<next free>-camp-herd.js`, `test-camp-herd.js` |
| IF2 | `o.herd` on `KCAMP.outlawHQ` (opt-in; every existing HQ test unchanged), and the herd slots; folded into `core/camp/PLAN-OUTLAW-HQ.md` | `core/camp/52-camp-outlaw-hq.js` (on whichever branch holds it when built: PR 38 and PR 42 hold amended copies) |
| IF3 | The kit pieces on the sheet, interiors for the deck and the vault, `verify.py --assert`, asbuilt review | `kits/eastern-abyssal` |
| IF4 | The faction row and HQ: `KCAMP.CULTURES.ifrilen` (sub-camps 12 to 30, keys `ifr_*`), the beasts table, `KCAMP.ifrilen.hq` | `core/camp/outlaws/<n>-camp-ifrilen.js` (opt-in, like the Glass-Eaters') |
| IF5 | Sim: mounted raids at night pace, the lake crossing, clutch theft, stages and `commissioned` | `core/camp/55`/`66` callers, the region host |
| IF6 | Godot: the lizard in `KMount`, the frill tack slot, the HQ pack | `godot/krator/party/kmount.gd`, `caravan_spawner.gd` |
| IF7 | The HQ on its ground in `openworld/east-abyss` (the Clutch, the three legs) | `openworld/east-abyss` |

Checks each step: the branch-session lints, node tests for what it touched, rebuild and `verify.py --assert` of every page
the change reaches (`tools/reach.py`), `port_baseline.py`. A core/camp change reaches `kits/tents` (it globs core/camp's top
level): rebuild and verify it too.
