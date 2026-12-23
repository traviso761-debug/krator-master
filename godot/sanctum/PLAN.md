# The Sanctum's interior: the plan as built

The Sanctum is the True Heirs' arcology at the middle of Fulcrum. Its interior was planned in
`kits/ancients/targets/sanctum/PLAN-INTERIORS.md` (2026-12-08, "a plan, nothing built"). This file says what an audit of that
plan found, what was changed and why, and what now stands in `godot/sanctum.tscn`.

**Built:** one continuous way through the building, from the forecourt to the roof garden: 15 zones, 46 rooms, one worked
example of each of the source plan's seven grammars. **Not built:** the rest of its 9.7 M m2 (the Ministries, the Seals, the
Conclave, the Works' plant halls, twenty-nine of the thirty houses).

**Every name, number and rite below is a proposal**, as in the source plan, until the owner rules. Nothing here has been
written into `LORE.md`.

## 1. The idea

> One way up, for people. Six ways round, for the machines that serve them. Six ways down, for the light.
> The section is the organisation chart.

- **Height is rank, and rank is paid for in daylight.** A petitioner stands under 40 lux of lamplight; the sun is behind the
  building when they arrive. The roof has 40,000. Every zone between is lit by how far its people are from the sky.
- **Every important room is cut in two by a screen**, and the way through the building passes from one side to the other: the
  petitioner sees a giant's shadow on onyx; one room later one stands behind it, beside the lamp, the wooden arm that moves it
  and the peg where next year's giant hangs.
- **The light goes straight; the living turn.** The one line in the building that is never bent is the noon ray of the shortest
  day, through the funerary rooms. A person walking the same rooms is turned at every door.

## 2. The audit: what the plan got wrong, and what was changed

The arithmetic is `python3 godot/sanctum/tools/audit_plan.py` (under a second, reads nothing). It was run before a wall was drawn.

| # | The plan said | The check | What was done |
|---|---|---|---|
| 1 | Six light wells, open 75 to 345 m; and the Forum's squares on the wells' floors at 135 m | Both cannot be true: a floor at 135 m shuts the well below it | A Forum is a **ring deck round an open eye** 30 m across. The Hanging Farms, 60 m below, are seen from it, and lit through it |
| 2 | The wells light the inner rooms | From 285 m a well's floor sees 16% of the sky; the Forum 1.6%, 189 lx under cloud; the farms 1.0%. The sun shines straight in only within 14 degrees of the zenith | **The Sunfall**: 24 mirrors round each well's mouth throw the sun onto a faceted glass, and it down the shaft: about 8,900 lx on the Forum. It gives the roof its architecture and the square its weather |
| 3 | A gold suite has the lancet wall | 300 lancets for 5,000 suites, one to seventeen; 11.2 m of front to a gold suite, a lancet's pitch being 24.5 m | A house turns round its **valley**, not along its point: one solar between a well and the seam window, 28 m high, that 42 suites share. A suite's daylight is its lancets' and the solar's |
| 4 | One way in and out: the stalk | 4,700 people, one stair, 270 m of descent | **The Descents**: two cars a well, through its open foot to the podium's garden, 45 m: 14,400 people an hour, and a second way out of every sector |
| 5 | The stalk is full of lifts, stairs and mains | 10.7 Mt stand on 9,343 m2: 45 MPa if a quarter of it is structure | The Throat is one round shaft of 19 m radius; 88% of the stalk stays solid |
| 6 | Twelve lifts pass the three thresholds | A threshold one rides through is not one | **No lift passes them.** The Throat is walked, 450 treads round a shaft; only paper rides, in the tubes beside the stair. (Whoever has climbed once may use the Trunk's car) |
| 7 | 8,000 niches, a row each side: 12 km of gallery | Module H holds 6.8 km | Two rows a side, a figure below and a head above: 6.0 km |
| 8 | The galleries run round the wells and down the points | 120 x root 3 = 207.8 m; the prow is at 219.9: a straight line out of a well's side face ends in the point | The gallery is that line, and the Hall of Last Light stands where it meets the prow |
| 9 | A suite is an enfilade "along its light" | Along the wall every room has its window and none has a view through | The suite has **two axes, hinged on the onyx screen**: one enters along the wall toward the light, and lives at right angles to it, along it |
| 10 | The funerary way: doors never facing | Kept, and given its other half | Above each door is a second opening on the line of the noon sun of the shortest day. One day a year the light walks the whole way |
| 11 | Two doors out of the last room | The room can be the door | The Chamber of Withdrawal **is** the lift. Its one door shuts in the Hall and opens in the Long Quiet, from inside only |
| 12 | The Withdrawn have one door, opening inward; nothing about a visitor who is inside | A room one cannot leave | A mask hangs in the proxy's room. Whoever wears it is let out |
| 13 | Six servitors to a gold suite, among them a lamplighter as steward | A steward who speaks must be met eye to eye | The steward is a robed, masked servitor of a person's height; the lamplighters are the tall ones, and walk the streets |
| 14 | The Hall's screen has two sides | The near side had no rooms: nowhere to keep the lamp oil, the robes, the next giant | A porters' room and a store behind the screen, and the visitor's way goes through |
| 15 | Paper goes up in tubes | From nowhere, in the first draft: the main began in a pier | It has a foot in the Undercroft, with a breech and a rack of capsules; and its other end is in the Long Quiet, where nobody has emptied it |
| 16 | The Undercroft is machines only, reached by seam cores | True of the Heirs; the way in from the Paper Floor crosses it | A causeway over the cistern; the plant stands in the water on both sides. Water steps, the wardens' punt, and a servitors' boat that goes round with a lamp |
| 17 | The roof garden | Five neighbouring wells and a notch in the star's edge take much of it | A belvedere deck bridges the notch; the mirrors stand only opposite the sun, in two tiers |

Checked in the running scene as well: `Plan.audit()` (no room in the star's wall, no two in one volume, every way at least 0.9 by
2.1 m, every room reached and every one left again) finds no fault in 46 rooms and 51 links.

## 3. The way through

The drawing `docs/00_route.jpg` is this table to scale.

| | Zone | Light | What one meets there |
|---|---|---|---|
| I | The South Gate | 08:40, cloud; the sun behind the building; onyx lit from inside | The star stands in a cloud whose top one will walk out over later. A nave of lamp masts; a gate 14 m wide with walls of lit onyx |
| II | The Hall of Petitions | amber, from one screen | A queue down the middle of a black floor; a pneumatic stand at every pier; a giant's shadow that nods. **Fill in a petition** |
| | its near side | bare lamps, a counterweight | the giant is wood; the visitor's shadow is on the screen if they stand by the lamp |
| III | The Register | green shades and brass | Clerks round a talking head; 4,511 tags on a wall for petitions not answered, the last one the visitor's |
| IV | The Undercroft | black water, lamps along it, one cold shaft | 26 m high, piers of 5 m; the great main; a ride in a lamp boat |
| | the Cut | | 2.2 m wide between the podium and the stalk |
| V | The Throat | a drop of daylight at the top | 90 m, walked: the eye, the robing, the visor. The robing gives a petitioner's mask |
| VI | The Roll | 5,000 names as a wall of small lamps | about 1,500 are lit: those at home. One changes while one watches |
| VII | The Forum | the Sunfall, 2,500 lx and moving | the first full daylight since the gate. Tea, benches, six shops (the mask maker's among them), a lift with seven stops |
| VIII | The Refuge | white, cold | a theatre: a chair under a rig, a gallery to look on from |
| IX | A Gold House | 10:00, the seam's sun through 28 m of glass | the shared solar: trees, a fountain, five storeys of balconies, forty-two doors of which nine are lit |
| X | A Gold Suite, kept | shafts from lancets behind onyx | antechamber, audience room, heads, visors, library: nobody is at home, tea is hot |
| | the one beside it, held | slits of cold light, one lamp | the same rooms under sheets. **Ring**: the steward wakes and the suite with it |
| XI | The Ancestors' Gallery | one lamp in ten | 79 m long; walking past, one is lit to the next |
| XII | The Hall of Last Light | noon | the last window; the Unrobing, the Carving Room, the Chamber |
| XIII | The Long Quiet | an onyx ceiling with no window behind it | someone breathing. The petition from II is here, in a tube nobody opened |
| XIV | The Lantern | noon, 40,000 lx | the mirrors, the glass, the other five wells, and the tops of the clouds one walked in under |

## 4. The rooms

From the same data the scene is built on (`sn_plan.gd`; `tools/draw_plan.py rooms` writes this table). Heights are the room's own.

<!-- rooms -->
| Room | Zone | Floor | Area | Height | State |
|---|---|---|---|---|---|
| The Forecourt | I The South Gate | 0.0 m | 8,760 m2 | 60 m | kept |
| The Gate of the Heirs | I The South Gate | 0.5 m | 473 m2 | 24 m | kept |
| The South Atrium | I The South Gate | 0.5 m | 3,003 m2 | 29.5 m | kept |
| The Petitioners' Door | II The Hall of Petitions | 0.5 m | 32 m2 | 13 m | kept |
| The Hall of Petitions | II The Hall of Petitions | 0.5 m | 2,477 m2 | 25 m | kept |
| The Near Side | II The Hall of Petitions | 2.1 m | 158 m2 | 18 m | kept |
| The Porters' Room | II The Hall of Petitions | 0.5 m | 55 m2 | 5 m | kept |
| The Near Side's Store | II The Hall of Petitions | 0.5 m | 55 m2 | 5 m | kept |
| The Register | III The Register | 0.5 m | 1,080 m2 | 14 m | kept |
| The Paper Gate | III The Register | 0.5 m | 80 m2 | 5 m | kept |
| The Undercroft | IV The Undercroft | 0.5 m | 8,372 m2 | 26 m | machine |
| The Cut | IV The Undercroft | 0.5 m | 172 m2 | 7 m | kept |
| The Throat | V The Throat | 0.5 m | 1,121 m2 | 90 m | kept |
| The Trunk's Lobby | VI The Roll | 135.0 m | 36 m2 | 10 m | kept |
| The Roll | VI The Roll | 135.0 m | 707 m2 | 10 m | kept |
| The Forum | VII The Forum | 135.0 m | 2,037 m2 | 30 m | kept |
| The Forum's Arcade | VII The Forum | 135.0 m | 4,262 m2 | 9 m | kept |
| The Hanging Farms | VII The Forum | 75.0 m | 2,037 m2 | 30 m | machine |
| The Well | VII The Forum | 75.0 m | 2,571 m2 | 270 m | kept |
| The Clean Lock | VIII The Refuge | 105.0 m | 35 m2 | 4 m | kept |
| The First Bay | VIII The Refuge | 105.0 m | 585 m2 | 12 m | kept |
| The Solar | IX A Gold House | 255.0 m | 522 m2 | 28 m | kept |
| The Proxies' Antechamber | X A Gold Suite, Kept | 255.0 m | 75 m2 | 9 m | kept |
| The Audience Room | X A Gold Suite, Kept | 255.0 m | 160 m2 | 14 m | kept |
| The Gallery of Heads | X A Gold Suite, Kept | 255.0 m | 46 m2 | 6 m | kept |
| The Visor Room | X A Gold Suite, Kept | 255.0 m | 55 m2 | 8 m | kept |
| The Library | X A Gold Suite, Kept | 255.0 m | 115 m2 | 9 m | kept |
| The Servitors' Passage | X A Gold Suite, Kept | 255.0 m | 81 m2 | 2.5 m | machine |
| The Bedchamber | X A Gold Suite, Kept | 255.0 m | 96 m2 | 5 m | kept |
| The Proxies' Antechamber | X A Gold Suite, Held | 255.0 m | 75 m2 | 9 m | held |
| The Audience Room | X A Gold Suite, Held | 255.0 m | 160 m2 | 14 m | held |
| The Gallery of Heads | X A Gold Suite, Held | 255.0 m | 46 m2 | 6 m | held |
| The Visor Room | X A Gold Suite, Held | 255.0 m | 55 m2 | 8 m | held |
| The Library | X A Gold Suite, Held | 255.0 m | 115 m2 | 9 m | held |
| The Servitors' Passage | X A Gold Suite, Held | 255.0 m | 81 m2 | 2.5 m | machine |
| The Bedchamber | X A Gold Suite, Held | 255.0 m | 96 m2 | 5 m | held |
| The Ancestors' Gallery | XI The Ancestors' Gallery | 285.0 m | 630 m2 | 10 m | kept |
| The Hall of Last Light | XII The Hall of Last Light | 285.0 m | 363 m2 | 28 m | kept |
| The Unrobing | XII The Hall of Last Light | 285.0 m | 127 m2 | 15 m | kept |
| The Carving Room | XII The Hall of Last Light | 285.0 m | 100 m2 | 8 m | kept |
| The Chamber of Withdrawal | XII The Hall of Last Light | 285.0 m | 44 m2 | 4.6 m | kept |
| The Chamber of Withdrawal, Arrived | XIII The Long Quiet | 315.0 m | 44 m2 | 4.6 m | kept |
| The Withdrawn's Room | XIII The Long Quiet | 315.0 m | 90 m2 | 4.8 m | kept |
| The Proxy's Room | XIII The Long Quiet | 315.0 m | 65 m2 | 4.6 m | kept |
| The Long Quiet | XIII The Long Quiet | 315.0 m | 152 m2 | 5.4 m | kept |
| The Lantern | XIV The Lantern | 345.0 m | 14,340 m2 | 60 m | kept |

46 rooms; 30,170 m2 of floor under a roof (the forecourt, the garden and the well's own shaft left out).
<!-- /rooms -->

## 5. The drawings

`docs/` holds a sheet a zone: the section above its plan at one scale, with names, areas and a scale bar. They are not drawn by
hand: the scene's camera is set square on at a cutting plane and the walls, being one-sided, come out black. To make them again:

```
python3 tools/harness.py lock --desc "the Sanctum's plan" --lane auto -- \
  godot --headless --path godot --script res://sanctum/tools/dump_plan.gd -- --out=<dir>/plan.json
python3 godot/sanctum/tools/draw_plan.py cuts <dir>/plan.json <dir>
python3 tools/harness.py lock --desc "the Sanctum's drawings" --priority --lane rtx -- \
  godot --path godot --resolution 1280x720 res://sanctum.tscn -- --zones=<the zones asked for> --shot-batch=<dir>/wide.json
#   and tall.json at 720x1280
python3 godot/sanctum/tools/draw_plan.py sheets <dir>/plan.json <dir> godot/sanctum/docs
python3 godot/sanctum/tools/draw_plan.py rooms <dir>/plan.json godot/sanctum/PLAN.md
```

## 6. For the owner to rule on

The source plan's ten forks stand. This build adds:

1. **The Sunfall**: mirrors on the roof of the Heirs' own house, or a dimmer Forum.
2. **The Descents**: a second way out weakens "one way up"; without it the building cannot be emptied.
3. **The Stillness** (12:00 and 18:00, five minutes in which everyone stops and bows) and **the tally** (the coin; the State's
   currency is unnamed in the lore).
4. **The Trunk's car** for whoever has climbed the Throat once: a kindness to players that the building would not offer.
5. **Outside the gate** the forecourt ends at the Forbidden City's court (`kits/forbidden-city/PLAN.md`), drawn here only as roofs
   in the cloud.
