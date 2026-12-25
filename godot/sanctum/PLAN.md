# The Sanctum's interior: the plan as built

The Sanctum is the True Heirs' arcology at the middle of Fulcrum. Its interior was planned in
`kits/ancients/targets/sanctum/PLAN-INTERIORS.md` (2026-12-08, "a plan, nothing built"). This file says what an audit of that
plan found, what was changed and why, and what now stands in `godot/sanctum.tscn`.

**Built:** one continuous way through the building, from the forecourt to the roof garden: 15 zones, 52 rooms, one worked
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
| 18 | A line of white stone from the road to the Hall's door | It stopped at a door | It is the State's own way, never stepped on, and goes on: across the Hall as a runner nobody uses beside a worn track everybody does, through the Register, and out over the roof's north parapet, where it ends above the clouds |

Checked in the running scene as well: `Plan.audit()` (no room in the star's wall, no two in one volume, every way at least 0.9 by
2.1 m, every room reached and every one left again, and at least 0.6 m of solid behind every niche) finds no fault in 52 rooms and
56 links.

### What a fresh eye found in the plan, and the second draft

A second agent, given the brief and the laws and 65 pictures but none of the notes above, marked the first draft. Its verdict: "as a
story told in space it works; as a building it does not work yet". These are its findings about the layout and what became of each.

| Found | Done |
|---|---|
| **The giant has no cause.** A figure of a metre stood behind the screen, and nothing said how it came to be eighteen metres tall | One bare arc lamp at the figure's feet, the figure as flat as a shadow puppet, the light's own wedge on the floor and up the wall. Whoever walks between lamp and stone is eighteen metres tall as well. (The critic proposed a lens. A lens would explain it to a physicist; a lamp explains it to everyone) |
| **Two rooms stand in one another**: the Gallery's niches came out in the Unrobing | The Gallery's last bays on that side are blank and uncut; niches and alcoves are now part of the plan as data, and the audit counts them |
| **The light does not go straight, and the living do not turn** | The ray was drawn first. Three shafts lined with gilt lie on one slope of 28.7 degrees, from the last window to the carver's chair. The doors are gone from that line: at each wall one leaves by a corner, goes through a dark lobby with a bend in it, and comes in by another corner |
| **420 m in one straight line on one level** | The Undercroft lies under something now: one comes in 3 m up on a landing with a prow, sees all of it on the axis, goes down a flight along the wall and has to walk back. The Cut climbs the 3 m again, without a step |
| **Two empty courts before the first room** | The queue begins at the road. Eighty-four places on one worn line, in families and knots, with mats, bundles, a rack and a tea stand; the visitor joins it and has it for company as far as the screen |
| **The way on is not shown, twice** | In the Hall the aisle's last door is ajar, a bar of lamplight lies across the dark floor, and an usher goes in there, or comes out nine minutes later: through one or the other of the two doors every eleven minutes of the building's day (43 times in the eight hours counted), which is every 35 seconds of a visitor's. In the Forum the lift is a lit cage two storeys high at the end of a green line |
| **The Refuge is an empty white box** | One operating lamp over one patient, a dark ring, twelve white faces in a row at the window above, and a wall with hands on it. Nearly all the Ancient strips are dead |
| **The Throat is 450 treads and three events** | Fifteen flights of 30, a landing after each, and one thing on every landing |
| **The Gallery keeps one beat for 79 m** | A crossing at the thirteenth bay, 12 m wide and 14 m high, with one figure who has her back to everybody; the floors beyond it uncut, waiting. One lamp in ten, and eight that follow the visitor |
| **The held suite is the kept one in a mirror** | Pegs and no masks; the two leaves at the far end tied shut with a line of light under them; a bed that has been stripped, a mattress rolled up |
| **The bedchamber is not a bedchamber** | A bed of state on two steps under a crown, opposite a lit court; a lobby with leaves across the servitors' passage. And, on no drawing the State has, a cell 2.4 m wide behind a panel: an iron bed, still warm |
| **The Forum's galleries have a wall for a rail** | An open rail whose bars turn to make the pattern |

Two of its findings (no floor edge in the Long Quiet, a lid on the well) had been cured while it was reading.

Added by the second draft, asked for by nobody: the workshop on the near side, where somebody makes the giant's hands; the gardeners'
tea room on the roof, with a petition under its teapot that was answered on a window seat ninety metres below; a servant's cupboard with
its lamp lit at the end of the passage; the seed drawers of the Hanging Farms, one of them open.

And one that came of a fault. The wall over the Gold House's door had been drawn for the room and not for the Well: from the walks across,
fourteen by twenty metres of it were missing. Its other side is a front now, six storeys high between the galleries: three niches, two gilt
lines and the window, lit from inside, with the shadow of the sleeper's face in it. From the Forum, the lift and every walk one can see where
one is going, 120 m up, before one knows what it is.

## 3. The way through

The drawing `docs/00_route.jpg` is this table to scale.

| | Zone | Light | What one meets there |
|---|---|---|---|
| I | The South Gate | 08:40, cloud; the sun behind the building; onyx lit from inside | The star stands in a cloud whose top one will walk out over later. A white stripe down the middle of the road that nobody steps on; bales, bundles and a tea urn of people who have waited; a gate 14 m wide with walls of lit onyx |
| II | The Hall of Petitions | amber, from one screen | A queue down the middle of a black floor; a pneumatic stand at every pier; a giant's shadow that nods. **Fill in a petition, and give it up** |
| | its near side | a bare arc lamp, a white line under the door | how it is done: a lamp, a flat wooden figure, a bow that one may work oneself; the visitor's own shadow beside it. The workshop with its nine pairs of hands; the porters' room |
| III | The Register | green shades and brass | 41 clerks round a talking head; 4,511 tags on a wall for petitions not answered, the last one the visitor's. An usher comes through with a tube every half a minute or so and goes back with one |
| IV | The Undercroft | black water, lamps along it, one cold shaft | one comes in three metres up and goes down to the water. 26 m high, piers of 5 m; the great main with a closed-eyed face over it; a ride in a lamp boat, that goes past the face |
| | the Cut | | 2.2 m wide between the podium and the stalk, so that what comes next is high |
| V | The Throat | a drop of daylight at the top | 90 m, walked, with a landing for each thing taken from one: the eyes lowered, the robing (a petitioner's mask, or none), the visor. A trunk car for those who will not walk |
| VI | The Roll | 5,000 names as a wall of small lamps | about 1,500 are lit: those at home. One changes while one watches |
| VII | The Forum | the Sunfall, 2,500 lx and moving | the first full daylight since the gate. A water clock, a hanging lantern, a green line of beds, tea, four shops one can look into, six more; a lift with eight stops |
| | the Balconies, five storeys up | paper windows with a lamp behind them, and the square's own light from below | the walk of those who live over the square; six balconies of glass, from which one sees all of it. **Fold a form, and let it go** |
| | the Hanging Farms, at its foot | what is left of the Sunfall | six walls of beds on six kinds of works: tanks, mushroom racks, drying lofts, a wall of seed drawers. One drawer is open, and has no label |
| VIII | The Refuge | one white lamp | a theatre: a man in a chair under a rig of six arms, two of them at work; twelve who watch from behind glass and are not named; a gallery from which one looks on, too |
| IX | A Gold House | 10:00, the seam's sun through 28 m of glass | the shared solar: trees, a rill, a fountain, five storeys of balconies, forty-two doors of which nine are lit; a gold face on onyx, seen from the window |
| X | A Gold Suite, kept | shafts from lancets, a lamp behind onyx | 24 pegs, 23 faces; a giant on the screen, and behind it an empty robe on a chair; the family's heads; a visor for every birthday; a library whose upper shelves nobody has opened; a bedchamber under gold stars |
| | behind its panelling | a tin shade; a door ajar | the servitors' passage, the lamp room, and the cell of the one person who lives here, with two books read to pieces |
| | the one beside it, held | slits of cold light, one lamp | the same rooms under sheets, the pegs empty. **Ring**: the steward wakes and the suite with it. One door stays tied |
| XI | The Ancestors' Gallery | one lamp in ten | 79 m long; walking past, one is lit to the next. Half way a crossing under a round eye. The last bays are uncut |
| XII | The Hall of Last Light | noon | the last window, and one ray that goes from it, straight, through a gilded shaft in each wall to the carver's chair (section 2); the Unrobing, the Carving Room, the Chamber |
| XIII | The Long Quiet | an onyx ceiling with no window behind it | someone breathing. The petition from II is here, in a tube nobody opened. The way out passes through the proxy's room and a mask one may put on |
| XIV | The Lantern | noon, 40,000 lx | a wheel that turns the mirrors away from the square 210 m below; hedges, a stair to the terrace behind the mirrors, two places to lean out over the well, a tea garden and the gardeners' room, where one petition is answered; the tops of the clouds one walked in under. The white stripe from the gate ends at the north parapet, where a face looks out |

## 4. The rooms

From the same data the scene is built on (`sn_plan.gd`; `tools/draw_plan.py rooms` writes this table). Heights are the room's own.

<!-- rooms -->
| Room | Zone | Floor | Area | Height | State |
|---|---|---|---|---|---|
| The Forecourt | I The South Gate | 0.0 m | 8,880 m2 | 60 m | kept |
| The Gate of the Heirs | I The South Gate | 0.5 m | 473 m2 | 24 m | kept |
| The South Atrium | I The South Gate | 0.5 m | 3,003 m2 | 29.5 m | kept |
| The Cloakroom | I The South Gate | 0.5 m | 29 m2 | 3.2 m | kept |
| The Washroom | I The South Gate | 0.5 m | 29 m2 | 3.2 m | kept |
| The Petitioners' Door | II The Hall of Petitions | 0.5 m | 32 m2 | 13 m | kept |
| The Hall of Petitions | II The Hall of Petitions | 0.5 m | 2,477 m2 | 25 m | kept |
| The Near Side | II The Hall of Petitions | 2.1 m | 158 m2 | 18 m | kept |
| The Porters' Room | II The Hall of Petitions | 0.5 m | 55 m2 | 5 m | kept |
| The Near Side's Store | II The Hall of Petitions | 0.5 m | 55 m2 | 5 m | kept |
| The Register | III The Register | 0.5 m | 1,080 m2 | 14 m | kept |
| The Paper Gate | III The Register | 0.5 m | 80 m2 | 5 m | kept |
| The Undercroft | IV The Undercroft | -2.5 m | 8,372 m2 | 26 m | machine |
| The Cut | IV The Undercroft | -2.5 m | 107 m2 | 7 m | kept |
| The Throat | V The Throat | 0.5 m | 1,121 m2 | 90 m | kept |
| The Trunk's Lobby | VI The Roll | 135.0 m | 36 m2 | 10 m | kept |
| The Roll | VI The Roll | 135.0 m | 707 m2 | 10 m | kept |
| The Forum | VII The Forum | 135.0 m | 2,037 m2 | 30 m | kept |
| The Forum's Arcade | VII The Forum | 135.0 m | 4,262 m2 | 9 m | kept |
| The Hanging Farms | VII The Forum | 75.0 m | 2,037 m2 | 30 m | machine |
| The Well | VII The Forum | 75.0 m | 2,571 m2 | 270 m | kept |
| The Clean Lock | VIII The Refuge | 105.0 m | 31 m2 | 4 m | kept |
| The First Bay | VIII The Refuge | 105.0 m | 585 m2 | 12 m | kept |
| The Solar | IX A Gold House | 255.0 m | 522 m2 | 28 m | kept |
| The Proxies' Antechamber | X A Gold Suite, Kept | 255.0 m | 75 m2 | 9 m | kept |
| The Audience Room | X A Gold Suite, Kept | 255.0 m | 160 m2 | 14 m | kept |
| The Gallery of Heads | X A Gold Suite, Kept | 255.0 m | 46 m2 | 6 m | kept |
| The Visor Room | X A Gold Suite, Kept | 255.0 m | 55 m2 | 8 m | kept |
| The Library | X A Gold Suite, Kept | 255.0 m | 115 m2 | 9 m | kept |
| The Room That Is Used | X A Gold Suite, Kept | 255.0 m | 7 m2 | 2.5 m | kept |
| The Servitors' Passage | X A Gold Suite, Kept | 255.0 m | 81 m2 | 2.5 m | machine |
| The Bedchamber | X A Gold Suite, Kept | 255.0 m | 96 m2 | 5 m | kept |
| The Proxies' Antechamber | X A Gold Suite, Held | 255.0 m | 75 m2 | 9 m | held |
| The Audience Room | X A Gold Suite, Held | 255.0 m | 160 m2 | 14 m | held |
| The Servitors' Passage | X A Gold Suite, Held | 255.0 m | 29 m2 | 2.5 m | machine |
| The Bedchamber | X A Gold Suite, Held | 255.0 m | 96 m2 | 5 m | held |
| The Ancestors' Gallery | XI The Ancestors' Gallery | 285.0 m | 267 m2 | 10 m | kept |
| The One in the Way | XI The Ancestors' Gallery | 285.0 m | 136 m2 | 14 m | kept |
| The Gallery, Not Yet Filled | XI The Ancestors' Gallery | 285.0 m | 267 m2 | 10 m | kept |
| The Hall of Last Light | XII The Hall of Last Light | 285.0 m | 363 m2 | 28 m | kept |
| The Unrobing | XII The Hall of Last Light | 285.0 m | 106 m2 | 15 m | kept |
| The Carving Room | XII The Hall of Last Light | 285.0 m | 100 m2 | 8 m | kept |
| The First Turn | XII The Hall of Last Light | 285.0 m | 34 m2 | 4.6 m | kept |
| The Second Turn | XII The Hall of Last Light | 285.0 m | 21 m2 | 4.2 m | kept |
| The Third Turn | XII The Hall of Last Light | 285.0 m | 32 m2 | 3.8 m | kept |
| The Chamber of Withdrawal | XII The Hall of Last Light | 285.0 m | 44 m2 | 4.6 m | kept |
| The Chamber of Withdrawal, Arrived | XIII The Long Quiet | 315.0 m | 44 m2 | 4.6 m | kept |
| The Withdrawn's Room | XIII The Long Quiet | 315.0 m | 90 m2 | 4.8 m | kept |
| The Proxy's Room | XIII The Long Quiet | 315.0 m | 65 m2 | 4.6 m | kept |
| The Long Quiet | XIII The Long Quiet | 315.0 m | 152 m2 | 5.4 m | kept |
| The Lantern | XIV The Lantern | 345.0 m | 14,340 m2 | 60 m | kept |
| The End of the White Way | XIV The Lantern | 345.0 m | 35 m2 | 40 m | kept |

52 rooms; 30,041 m2 of floor under a roof (the forecourt, the garden and the well's own shaft left out).
<!-- /rooms -->

## 5. The drawings

To begin with: [the route](docs/00_route.jpg), [the well from its farms to its garden](docs/07_well_section.jpg), [the Hall of Petitions](docs/02_petitions.jpg) and
[the kept suite](docs/10_suite_kept.jpg). Then [the levels](docs/00_levels.jpg), [the Gate](docs/01_gate.jpg), [the Register](docs/03_register.jpg),
[the Undercroft](docs/04_undercroft.jpg), [the Throat](docs/05_throat.jpg), [the Roll](docs/06_roll.jpg), [the well's plan](docs/07_well.jpg), [the Refuge](docs/08_refuge.jpg),
[the Gold House](docs/09_house.jpg), [the Ancestors' Gallery](docs/11_gallery.jpg), [the Last Light](docs/12_lastlight.jpg), [the Long Quiet](docs/13_quiet.jpg) and
[the Lantern](docs/14_roof.jpg).

`docs/` holds a sheet a zone: the section above its plan at one scale, with names, areas and a scale bar. They are not drawn by
hand: the scene's own camera looks square on at a cutting plane from four kilometres off (a parallel camera would be lit by the wrong half of each room:
`NOTES.md` 5), and the walls, being one-sided, come out black. The hairline round each room is the plan's data laid over what was built. A
section stands beside the axis where something stands on it, so that a figure is seen whole and not cut open. To make them again:

```
python3 tools/harness.py lock --desc "the Sanctum's plan" --lane auto -- \
  godot --headless --path godot --script res://sanctum/tools/dump_plan.gd -- --out=<dir>/plan.json
python3 godot/sanctum/tools/draw_plan.py cuts <dir>/plan.json <dir>
python3 tools/harness.py lock --desc "the Sanctum's drawings" --priority --lane rtx -- \
  godot --path godot --resolution 1920x1080 res://sanctum.tscn -- --zones=<the zones asked for> --shot-batch=<dir>/wide.json
#   and tall.json at 1080x1920; on 16 GB two or three zones at a time (each zone alone will do, only the gate needs the shell)
python3 godot/sanctum/tools/draw_plan.py sheets <dir>/plan.json <dir> godot/sanctum/docs
python3 godot/sanctum/tools/draw_plan.py rooms <dir>/plan.json godot/sanctum/PLAN.md
```

`maps/` holds the plans the map in the corner of the screen shows (`sn_map.gd`), one a storey and five for the Throat's stair. Nobody draws those either: `tools/dump_tris.gd` writes down
every triangle of the building and the places where people walk, and `tools/floor_maps.py` cuts it 1.35 m over each floor. What the cut meets is wall; what can be reached from where people walk, and the
largest free piece of each planned room, is floor; drops, water, steps and door leaves have their own colours. After a wall has moved:

```
python3 tools/harness.py lock --desc "the Sanctum's triangles" --lane auto -- \
  godot --headless --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>/tris
python3 godot/sanctum/tools/floor_maps.py <dir>/tris <dir>/plan.json godot/sanctum/maps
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
6. **The pinnacle over the north face is left out.** The exterior (`kits/ancients/targets/sanctum/8ar3-sanctum-draw.js`) has six on the
   upper terrace, and the northern one stands exactly between the noon sun and the last window. Either that face goes without, as here, or
   the last window moves up a tier. The exterior has not been changed.
7. **Who works here** (*proposed*, all of it): the joiner who cuts the giant's hands, nine pairs of them; the gardeners, who drink the tea they grow since
   a petition about it was answered. (Who sleeps behind the panelling of the kept suite is 11.)
8. **The Twelve** watch from behind glass at the Refuge as they do everywhere, unnamed. That they were once twelve patients is said by the
   building's own text and by nothing in the lore.
9. **The Sunfall's beams.** The law is "no sun-rays". It is kept in every ornament here, but the noon light thrown down by the mirrors shows in
   the air as beams that spread, on the roof above all. That is light in mist and not a sign. If it reads as the sign, the roof's mist can go down
   to nothing and nothing else changes.

Ruled since:

10. **The visitor and the sister** (the owner, 2026-12-25: fine): the Second Secretary of the Ministry of Offices, thirty-one years in service, let in once by a
    dispensation with a seal on it, who "comes by the way that others go, in the dress that others wear"; and the sister who was given to the masks as a child
    and whose number they have come to ask. Every note in the building is this person's: dry, exact, loyal, and less sure on the roof than at the gate. Both are
    this building's own story and not in `LORE.md`; so is what they carry, and what they signed for in all those years.
11. **The missing Heir, and the Heir who answered petitions** (the owner, 2026-12-25, tentatively; `LORE.md` 6.19). Two Heirs were born in one week; one vanished at
    nine, and the other stayed, sleeps behind the panelling of the kept suite, and has answered eleven petitions without holding the office. The Heir whose office
    it was grew erratic and has just withdrawn: the sleeper of the Long Quiet, beside whom the petitions fall. The building says so on the stand behind the
    stone, on the Register's routing slips (what goes to a ministry comes back), in the book of those withdrawn, and on the wall of answers, which thins out
    from left to right. Still *proposed*: the painted figure on the stone, the proxy who has written the Heir's letters for forty years, and the
    twenty-four who went out to look for the child.
12. **The State is not wholly dysfunctional, and perhaps more so by the century** (the owner, 2026-12-25, tentatively; `LORE.md` 6.19). So a note may show an office
    that is absurd, slow or wrong, and none may say that nothing works: the piers are sounded every spring, the mirrors trimmed every morning, a ministry grants
    or refuses. What stops is whatever waits for an Heir.
