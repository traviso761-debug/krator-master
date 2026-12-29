# The citadel of Erewhon, renewed: the plan

The Sultan's citadel on the cliff over the city (`settlements/xanadu/citadel/` holds the older blueprint): the palace, the Pleasure
Dome and its household, the grounds, the Grand Vizier's house, the ministries, the envoys, the guard, the waterworks and the
people. This file says what is built and why. `cd_plan.gd` is the same plan as data, `cd_water.gd` the water, `cd_sim_plan.gd` the
residents; where a number here and a number there differ, the data is right and this file is out of date.

**Lore below marked *(p)* is proposed** and is not in `LORE.md` until the owner rules. The rest is `LORE.md` 6.13, the older
citadel documents and `kits/qiblai/PLAN.md` 2a.

## 1. The idea

> The citadel is the Song, built line by line by people who kept its sound and lost its sense.
> The river it names really runs through it, and is its plumbing. To walk in is to walk upstream.

The Xanadui's scripture is *Kubla Khan*, kept a thousand years by ear (the Decree). Every Sultan is bound to build what the Song
says. Nobody knows what it says. So each part of this place is a line of the poem as the ear has it *(p)*: some parts are right by
luck, some gloriously wrong, and all of them are solid, drained, lit and in daily use. That is where the strangeness comes from.
Nothing here is a hallucination; it is a mistake carried out by excellent masons.

Four rules follow, and they decide everything else:

1. **Rank is nearness to the source.** Water comes in at the south, high up, and leaves by the cliff at the north. The petitioner
   meets it last and used; the Sultan meets it first. Whoever is let further in walks against the stream.
2. **One idea a room.** One image, one light, one family of colour. The riot is in the sum of the rooms, and in plants, cloth, glass and water.
3. **Every marvel has a back door.** The fountain that breathes has a siphon, the cold floor an ice-house, the sun on the carpet a
   window that was measured. The visitor can always go and find how it is done.
4. **Three nets that seldom meet:** the guests' way (above), the household's way (below and behind), the water's way (under both).
   Where they do cross, there is something to see.

## 2. Two fixed rules (the owner, 2026-12-24)

**Standalone first.** *"Make it first as a standalone build so I can inspect it, but make sure it still fits into/will easily slot into
the open world site."* So `godot/citadel.tscn` opens on its own, with its cliff, its lake and its sky.

**It slots into the open-world city.** It is built in that site's own coordinates and on its own ground (`godot/data/erehwon-city/`):

| Local | Town frame |
|---|---|
| X east, Z south, metres | x = X, z = Z + 404 |
| Y = 0 | 170.0 m over the lake |
| wall line X -208..208, Z 0..244 | the present `xa_slate_wall` line, x -208..208, z 404..648 |
| north gate (0, 0), south gate (0, 244) | where the Golden Way and the South March avenue already arrive |

- Nothing is built outside the wall line but the forebuilding on the cliff (Z -52..0, X -34..34), the last stretch of the Golden Way (the Seven Waters, a
  double stair of 322 risers that parts and comes together seven times, Z -106.7..-38, X -13.4..13.4, the uppermost terraces to 17), the outfall over it, and the last arches of the aqueduct with the pool and the cut that feed them (X 209..305, Z 236..408).
- The drawn ground meets the town's own heights along the wall.

**In the open world** it is the same scene, zone for zone, hung where the town of Erehwon has its old palace: `xanadu_open.gd ... -- --drawn --citadel` (off without
the flag). `cd_place.gd` holds the rules, and the standalone scene's town goes by them too:

- *The ground.* The open world's is one sheet with a corner every four metres and cannot have a hole. Within the walls, under the porch and at the four gates it is let
  down half a metre under the lowest floor near each corner (`data/mount.bin`, measured from what is drawn: `tools/make_mount.py`); outside not one corner moves.
- *The town.* `Place.trim` leaves out, by their footprints, what stands on the site: 245 lots (148 of them garden plots; 41 lie outside the walls, under the aqueduct and by the forebuilding), 13 stations, 5 set
  pieces, 12 lamps; the Golden Way's ramp ends at the foot of our stair, two lanes at the forebuilding's sides, and one that comes along the hill meets the stair half way up on either hand. The file of the town is not touched.
- *Coming and going* (`cd_mount.gd`, `cd_mounted.gd`). Every zone is drawn on a worker, then a zone a frame comes into the scene, then the people. It goes when the town
  goes; the household with its stores and purses, one's bag, and what one has seen and done are kept. Its hour is the world's; its walker, camera and sky are the world's.
- *The eye* (`cd_lent.gd`). Within its rooms the citadel has its own exposure, fog and glow, laid over the world's environment at the end of each frame and taken off
  before the next, so that the world never reads them for its own. Out of doors nothing is lent.
- *The origin.* The open world shifts its origin when the eye is 4 km from it. On the road to the citadel it is brought there once, so that it does not move within.

`tests/citadel_mount_test.gd` proves this in a stand-in for the open world (`tools/stand_in_world.gd`), which uses the town's own mount, the region's own arithmetic of
cuts and a shifted origin: the ground outside is the town's to the millimetre and lies under every way and room; nothing of the old palace is left on the site; one
walks from the town's road up the stair and through the gate into the court; the zones are the standalone's, count for count; it comes and goes twice and leaves
nothing behind. **Not proved here:** a run in the open world itself, since the drawn ground (`data/xanadu-drawn/`) and the town's kit packs are baked on the owner's
machine and not in the repo; so neither memory nor frame rate with town and citadel together. **Known:** from beyond the distance at which the town is drawn in full,
its baked likeness still shows the old palace; between the town's coming and the citadel's the hill can stand bare for some seconds.

- The Pleasure Dome stays black and white, with gold.

## 2a. The tone and the colour (the owner, 2026-12-24 and 2026-12-26)

*"This is interesting but I'd prefer to avoid it looking like a kid's show."* (24th.) Said of the first draft, and right: laid beside the
owner's references it had flat bright paint, faces on things, and props that were jokes.

*"The more realistic palace is ok but we don't need to desaturate the whole city. Xanadu is meant to be extravagant and colorful."* (26th.)
Said of the second draft, and right again: "not a toy" had slid into "grey". Measured (mean chroma in CIELAB): the owner's fifty-seven
references 22.5, four hues a picture, a tenth of each picture over 45; the round of 26 December 16.3, not quite two hues, a twenty-fifth.

*"The palace itself should be colorful and a bit psychedelic too, I just wanted to avoid the 'kids show' look it was veering into for a while."* (26th, later.)

All of it holds. What makes a thing childish is its **shape** and its **flatness**, never its colour. So:

1. **Extravagant and in full colour.** Facades, courts, gardens, streets, clothes: several strong colours beside one another in every view,
   as in Samarkand, Jaipur, Isfahan, the Majorelle garden, a market in Cusco. The measure is the references: out of doors a view reaches
   their mean (chroma 22, four hues) or there is a reason written down why not (the Dome is black and white by the owner's word; a cell,
   a tunnel, a servants' stair may be bare, so that what comes after them is richer).
2. **The colour is real:** cinnabar, orpiment, malachite, turquoise glaze, lapis, cochineal, indigo, gold, at full strength
   (`cd_mats.gd HUES`), **on something real:** lime, tile, silk, carved wood, stone, petals; clouded, joined, worn, with a grain. A flat
   even coat of one colour on a smooth shape is what a toy has.
3. **Nothing has a face.** No eyes with lids, no grins. Where the palace looks like a body or an eye it does so at the *second* glance.
4. **No prop is a joke and none is a toy.** Nothing small is made large (flower, insect, bead, seal, towel, clock). Great size is for
   buildings, water and trees. The wit goes into the lore a visitor reads, dry, and not into the shape of things.
5. **Ornament is small and rich:** pattern in pattern, down to what one can cover with a thumb. No bold outlines.
6. **The strange is made of** repetition carried too far, symmetry, reflection, emptiness, one lamp in a great dark, things laid out
   for a use one is not told, and light that moves.
7. **People have been here for centuries:** soot over the lamps, hollowed thresholds, streaked lime, mended cloth.

The test: could it be photographed in Isfahan, Samarkand, Jaipur, Lhasa, Cusco or Mysore; and would the photograph make one want to go?

## 3. What the older plan got wrong, and what was changed

| # | It was | Why it could not stay | Now |
|---|---|---|---|
| 1 | The kitchens at the east wall, 150 m from the feast | Hot dishes for two hundred by open yards | The kitchens lie **under** the banquet hall, 9 m by hoist; a servants' tunnel runs to the Dome |
| 2 | Pools and baths, no source | "Flowing water" has to flow from somewhere: the table is dry, 170 m over the lake | An offtake from the Alph at +21 m, an aqueduct, one tower, two streams, one cistern, one outfall (section 6) |
| 3 | A court temple with four minarets | The faith does not call, it sings (`LORE.md` 6.13: no minarets) | Great prayer wheels turned by water |
| 4 | The Dome square to the wall, looking at the forecourt | The one great sight in this sky stands in the north-east all year: the giant, 30 degrees wide | The Dome is turned 45 degrees and looks at it down its own pool |
| 5 | The audience hall lit from its sides | The noon sun stands due north here (59 degrees south) | One window in the north wall, over the door, and its light walks to the throne |
| 6 | Guests, cooks, clerks and the Sultan in the same corridors | A litter and four bearers meet a tray of soup | Three nets (rule 4), audited in the data |
| 7 | The Vizier next door to the Sultan | They cannot bear each other | A chasm between them, and one bridge |
| 8 | "No plain wall above the dado" (`../../settlements/xanadu/citadel/STYLE.md`) | An eye that never rests stops seeing | Plain white, bare adobe and dark passages between the strong rooms. *Proposed, not yet ruled on* |
| 9 | A household of about 450, no beds for the servants | | Dormitories, a servants' hall, a laundry, their own court (section 8) |

## 4. The sums

- **The sun.** Noon stands due north, 31 degrees up at the start of the game (17 Ceppaṭampar), 54 at midsummer, 8 at midwinter. The wheel window's
  middle is 17.5 m over the floor of a hall 44 m long: at noon on day 0 its picture, 16.6 m long, lies 29 m in, on the petitioner's stone;
  it touches the throne when the sun is 24 degrees up (about 28 August and 7 April); at midwinter it stands 11 m up the wall as a halo over the seat.
- **The giant.** Azimuth 41 to 44, 22 to 25 degrees up, always. From the middle of the Hall of Feasts the great arch shows it whole; from the dais
  it fills the arch from side to side. It is full at midnight and wanes till noon: the "waning moon" of the Song is every small hour.
- **The Morning Dark.** For about five weeks from day 0 (and again from day 160) the giant covers the sun from about 08:24 to 10:24.
- **The water.** 300 L/s of the Alph by right. The aqueduct's channel (0.9 by 0.55 m, 2 in 1000) carries twice that. 150 L/s falling 21 m give
  22 kW: 370 lamps. A 12 m jet from a 25 mm nozzle takes 7 L/s and 15 m of head.
- **The cistern.** 36 by 60 by 4.5 m less its columns: 9,500 m3, thirty days' drinking for 15,800 people; the stream fills it in ten and a half hours.
- **The ice.** Three pits, 436 t, enough to take 19 kW of heat out of the Dome for ninety days.
- **The queue.** Two channels of 294 m as they are laid, *twice five miles* at the court's mile of 60 m; on their straight runs a thousand numbered stones, one every
  41 cm. At 45 petitions a week the thousandth waits 22 weeks, so few stand in it: a place is held by a stone, and is bought, sold and inherited *(p)*. By day one
  finds 26 there who do stand, those whose turn may come this week and those who are paid for it.
- **The Sultan** and his litter are 280 kg: 70 kg a bearer. Every door on his ways lets a chair and five people through, which is tried with a body as broad as they are (section 8, "He is carried"); the hoist does the rest.

## 5. The site

North at the top. The court of ceremony is the axis, pleasure and prayer lie west of it, work east, and a chasm divides the palace from the government.

```
            the lake, the Seven Waters (the stair), cliff, outfall
 ----------------------[ North Gate ]--------------------------------
| Harem   the Dome's  |                      | Treasury   Bowl of     |
| house    pool       |  Court of the        |  and mint   Climates    |
|   \    THE DOME     |  Thousand            |                         |
|    \____/   \_door__|  (the queue is a     |__Counting Street________|
|                     |   river)             | Chancellery   Grand     |
| Envoys'  Garden of  |=[ stairs, chadar ]===|  of Seals     Bath      |
| House    the Rills  | Talar                C                         |
|                     | Hall of the Decree   H   the green hill        |
|                     | Waiting | Feast hall A                         |
| Guard    Old Forest | Wheel House          S   Vizier's    Yard,     |
| stables  Temple     | upper garden         M   house       granary   |
 =====aqueduct wall====[ Water Tower / South Gate ]=====aqueduct=======
```

| Level | Y | What |
|---|---|---|
| tower basin | +19.5 | the head of everything |
| palace floor | +4.5 | platform, a *takht* of Andean polygonal ashlar 5 m high |
| gardens | -1.0 to +1.2 | three terraces falling north, as the ground does |
| forecourt | -1.5 | |
| undercroft | -2.5 | kitchens, servants, the under-way |
| ice pits; cistern walk | -9; -8.5 | |
| cistern floor | -14 | water at -9.5 |
| outfall | -10.5 | out of the cliff at Z -16 |

## 6. The water

`cd_water.gd` holds it as a graph with levels, pipe sizes and flows, and refuses to run uphill.

**In.** Offtake at the Alph (304, 811 in the town frame), settling pool, channel along the hill, arches, the **south wall itself** (its top is the
channel, 416 m, two tiers of arches), the **Water Tower** over the south gate. In the tower: the basin, the great siphon, and the sluice room, the
**Water Organ**: eight valve wheels in the eight colours with glass sight-pipes. The visitor can turn them. There is never enough for all at once.

**Three draws.** *The servants' pipe comes off first*, above the Sultan's, which only the Keeper and the cooks know. Then:

- **The tame stream** (60 L/s): upper garden, the black pool of the Wheel House, the rill down the middle of the Hall, the **chadar** between the
  stairs (6 m, carved), the forecourt.
- **The garden stream** (50 L/s): along the wall to the temple's overshot wheels (they have 17 m of fall to spend), the Garden of the Rills in three
  terraces, the Dome's pool, over its sill to the Night Garden, the Swallow.
- **The wild stream** (150 L/s): out of the wall by a stone mouth and 21 m down into the **Chasm**; under its cedars; into the caves. **At sunset the
  Keeper turns it into a pipe**, the Chasm falls silent, and the turbine at its foot lights the lamps. The fall is the light. The Sultan wants the
  roar, the Vizier wants the lamps, and the hour at which it is turned is the oldest quarrel in the palace *(p)*.

**The Threshers' Fountain** *(a mighty fountain momently was forced)*: a bell siphon in the Water Tower (+17.6) fills for a minute and goes over all at once:
35 seconds of five 12 m jets, on which hollow gilt balls leap and clatter (*huge fragments vaulted*). Then a breath, and again. The pipe runs 200 m under the
palace, and so much water stopped at once would break it: so under the great stairs stands **the Lung**, a bronze surge vessel as tall as a house, with a valve that
breathes in when the jets fall and out when they rise. One hears it from the court (*as if this earth in fast thick pants were breathing*). There is a door to it.

**The Five Miles**: the fountain's overflow runs through the forecourt's paving in two stepped-fret channels a hand deep, 300 m each: the queue's line, and a
place-stone every 41 cm along its straight runs. Both arms end at **the Swallow**, a stone funnel three metres across just inside the gate: so the first thing a visitor sees of the Song's
river is its end, turning once round and going down into the dark. The caves and the **Sunless Sea**, the cistern under the court, are what is under it. Its spill
leaves by the cliff and is the upper town's drinking water.

**The Seven Waters** *(proposed)*: 20 L/s of it come down with those who go up. Out of the outfall's basin through six spouts into the carriers' trough, under the floor of the first landing, and from there
through seven mouths, one to a storey of the stair: down a slab cut in scales, into a basin, along a runnel over the landing, and through the floor again. Below the last it goes into the town's own conduit, and what is
over into a trough for the beasts. No pump anywhere: 52 m of fall for 1.6 m of pipe.

**The city's share** *(proposed)*: 271 L/s, all that the basin under the forebuilding does not give to the carriers. It goes west in a channel on the head of the highest terrace wall and then down in the open, beside
the Seven Waters: over twenty walls in twenty leaps, from trough to trough; across the lanes in the floor, under slabs; into half a bowl at the foot, and from there under the streets (`cd_andenes.gd _share`; the
standalone scene only, like the hill it runs down). What the town has not drunk of it, 170 L/s, comes up once more in a half-round pool in the promenade's edge and goes down the **White Water** (`cd_white.gd`): 104 m of
slab, 68 m of fall, into the harbour's drum. From there most of it, 120 L/s, runs on in the open: down the axis of the town's gardens in a canal, through a pool in the shape of a lotus, into a long still pool, and under the quays into
the lake; 9 L/s go in a pipe to each of the two garden houses, and the rest under the boulevard (`cd_water.gd`, `cd_quarters.gd`; the standalone scene only).

**Out.** What is dirty never meets what is sacred: kitchen, bath and privy water have their own drain down the Chasm's foot to a settling pit and a second mouth in the cliff. The
baths' warm water passes under the Bowl of Climates first and warms it.

## 7. The rooms and the grounds

Each place: its image, and what in it is told rather than shown. Lines of the Song in italics. What stands here is what is built (2026-12-25, after the pass for the tone, section 2a); places not yet built are marked.

**The way in**

- **The Seven Waters**, the stair up from the town. *A choice that makes no difference, seven times.* On each landing the stair parts, goes out to a terrace on either hand, and comes together again eight metres higher, round a wall with a
  mouth of water in it. From the lake it is a chain of seven white lozenges with red edges, hung from the forebuilding's door. Each storey has the colour of an Order, on the risers, round its mouth, in its two seats and in what hangs over its
  walls: crimson at the lake, then saffron, gold, green, turquoise, azure, and violet under the porch; the eighth, white, is the porch's own spring, where the first cup is free *(p)*. Fourteen seats in the walls, each with a blanket and a lamp.
  Half way, on either hand, there is a gap in the rail and a path to the town's own terrace: from there one can still go home without anybody having noticed *(p)*. At the head two twin basins: in the western one the water stands; the eastern
  one runs over for nine days in spring, and for the rest of the year somebody dries apricots in it *(p)*.
- **The hill under the town** *(2026-12-28; proposed; the standalone scene only)*. *It is not a slope with houses on it: it is held.* Between the lake and the walls stand forty-six dry walls in eleven banks, two to
  three metres high each, with earth behind them that was carried up; the town's lanes run on the benches between the banks, and where the rock was harder than the people it has stayed. Whatever grows there grows by the
  stretch, ten to twenty metres of one thing. Every house goes down to the ground on a foot of stone, and where that is deep enough there is a door in it, a shop or a stable on the lane below.
  **The gardeners' stair** goes up beside the great one on the east, a flight to a wall, twenty of them, to and fro, from the lowest lane to the uppermost, and all three lanes and the path out of the great stair meet it:
  solid, of the walls' own stone, 17 to 18 cm to a riser and 29 to a tread, a landing at every turn, a rail on the open side, the edges limed. For it the walls step out as far as it needs. Sixteen more of the kind stand
  wherever a bank has room. (The first version was loose stones left sticking out of the walls, as in Pisac. The owner, 2026-12-28: "this does not look like a useable staircase".) On the west, as the stair's
  counterpart, the city's water comes down the same twenty walls. The road from the harbour is an avenue of flags and cobbles between eight pairs of silk standards in the Orders' colours, printed with the Song, and
  the fields beside it are sown in the plots the ground is painted with.
- **The White Water** *(2026-12-29; proposed; the standalone scene only)*. *The eighth Order's stair, up which nobody can go.* The seven storeys above have seven colours; where the axis goes on down to the harbour, as steep
  as a roof, lies one slab of white marble cut in scales (a chadar) with water over all of it, and beside it ninety white planters step down like a stair for giants, with white lilies, edelweiss and bog cotton in them. (A
  paved way of the town's plan lay here, at 41 degrees, which nobody could have walked either; people take the gardeners' stairs.) At its foot a drum with a lily's petals carved round it, nine bronze spouts and a trough
  in which the jars stand: here the harbour comes for its water, and there are always some of them waiting. The banks on either hand are planted with bushes in the colours the hill is painted with, the hedges between the
  plots are hedges.
- **The town's gardens** *(2026-12-29; proposed; the standalone scene only)*. *A carpet, laid four times.* The town's plan has a great public garden in quarters on either hand of the road to the quays, and rills down the axis;
  so far it was painted on the ground, and one saw that it was. (The owner of a painted bed beside the drum, 2026-12-29: "flower bed on the left here looks flat".) Now there are six, with walls and gates: two of 110 by 60 m
  on the flat, two long ones over them, two on the upper road. In each the water crosses in a basin with carved leaves: from a spring under the uphill wall, to either hand in a canal, and on. A quarter is planned once and
  set out four times, so that whoever sits in one has the other three at the edge of the eye; what grows changes from plot to plot, three hues to a bed and never the rainbow. In one of the quarters, and only there, somebody
  has left a hat *(p)*. Between them the **canal** comes down in level reaches: eight threads leap into the open lotus, and one leaps out *(p)*. At the end lies the **still pool**, twenty-seven metres, black, with the whole
  stair and the palace in it upside down (`cd_twin.gd`).
- **The two houses of twelve doors** *(2026-12-29; proposed; the standalone scene only)*, at the outer ends of the two great gardens. *A house that has no walls, twice.* Twelve columns on a stone floor, three stepped roofs, benches,
  carpets, silk that can be let down. In the middle of the floor water comes up, runs out over the front step and falls into the canal, and behind the fall there are five niches with oil lamps in them, which somebody has to
  light from in front. One roof is turquoise with a yellow tile here and there; the other is the same roof with its two glazes exchanged. In the one two people play nard. In the other somebody tells a story of a house with
  twelve doors, and always stops at the eleventh *(p)*.
- **The two squares** on the upper road *(2026-12-29; proposed; the standalone scene only)*. West the **dyers' green**: four vats sunk in a limed platform that has drunk what was spilt over them (red, blue, yellow, and water), and on three
  ropes the silks of the eight Orders, drying. East the **square under the plane tree**, which a Sultan of seven planted *(p)*: a round marble seat about its trunk, four beds to drink tea on, a stall, and four women who have spread
  a cloth each with what they sell: gourds, baskets, cups, bread.
- **The forebuilding and the North Gate.** Banded brick on the cliff, the road coming up inside it. In each tower a prayer wheel turns in an open slot; between them one deep front of tile, and a throat of dark oxblood lacquer behind it. **Each drum stands on one iron shaft, and the shaft in a brass cup full of grease, over a grating with the race running under it** (2026-12-28); it turns without anybody. Two of its bars are for people: whoever comes to turn it waits until one of the two comes by, takes hold, and walks round with it (`cd_sim_layer.gd` `ROUNDS`); four come up from the town for nothing else. The last row of the painted line on the wall is only drawn *(p)*. The company is called the
  **Biwēr** after its cry (*Biwer! Biwer!*) *(p)*. The towers' two round lights go slowly over the lake, so that the boats know where they are *(p)*. No two towers beside each other wear the same figure in their brick *(p)*.
- **The porch at the foot of the way up: the water one stands under.** Its ceiling is a hand of water on panes of the Ancients' glass, in ribs of bronze *(p)*. It comes up at the back in two pipes and goes out over the door, a thread of it
  on each side. On it lie thirty-eight small boats, of reeds, of tin, one of half a nut, each moored to a stone and all with their bows inward, where the water comes from: whoever has come over the lake in bad weather and got out at the right
  end of it puts one there *(p)*. One sees them as the lake does. At noon the sun comes in over the water's edge and lays its net on the spring and on the tiles beside it. The spring's niche is lined with mussels out of the lake, two thousand and some, the good side outwards: a silver that changes with every step one takes, and one shell in nine violet *(p)*. The lime is painted down like the lake, nine coats, a hundred metres
  to a coat: it is 924 m deep in the scale model. What is worn at the belt is left here on a rail, against half a bone tag *(p)*.
- **The Court of the Thousand.** *Five miles meandering with a mazy motion.* A court of red sandstone whose queue is a river: a thousand numbered stones along two stepped channels; from the loggia above one sees the figure whole. One queues against the stream *(p)*.
- **The rooms round the court.** *In a corridor nobody has a face.* The **petition clerks** sit behind a long white wall with eight mouths in it at eight heights: whoever has something to ask says it into the one that fits, and at the other end of the pipe somebody writes it down who
  has not seen who it was *(p)*. Round each mouth breath, foreheads and hands have darkened the lime, and in the floor before it two feet have left their hollow; before the lowest it is knees. The highest is for one who came mounted, and has never been used *(p)*. The mistress of
  music has pointed out that the eight heights are a tune, though not the Damsel's; she was asked not to sing it *(p)*. Behind the wall lie all petitions ever made, and a wheel with eight trays, turned once a week, decides which ministry has to answer; in the corridor hangs a shelf for the answers. One is there: it
  is to a petition of sixty-one years ago *(p)*. The **gate company** has a fire, and round it stand eight cloaks of felt so stiff that there need be nobody in them; they stand no differently with somebody inside, and one is always turned to the door: whoever is on watch *(p)*. Three times round the
  fire on going on watch has polished a ring into the floor *(p)*. The **Keeper of Waters** has papered her walls with what the sea writes: a float in the shaft in her floor holds a pen, and twice a day, at the same two hours, the line rises by a hand. The giant has not moved since the
  world was made, and tides are made by something that moves *(p)*. There is one stretch of nine days on which it did not breathe; she does not speak of it, it is on her wall *(p)*. The court's **two iwans** are one room in two lights: the west one is by night at every hour, the east one by day *(p)*. Under the paving
  is the **lung**: three black bellows with a stone on each, which give the fountain its breath.
- **The stairs and the chadar.** Water comes down between you and those coming away. Thirty-six risers, a maker to each *(p)*: and there they are, cut into the walls on either hand and
  painted, a figure to every second tread, going up with whoever goes up. There is no Sultan among them. The one on the eighteenth step carries nothing, and his cap shines, since everybody touches it in passing *(p)*. On the stairs' **outer walls** is the day on which Samyu was made Sultan,
  in registers that climb with the strides, as at Persepolis: at the top a chair that nobody sits in yet, and coming up to it eight companies, an usher to each, with an ox, sheep, a yak with books, something with a great many feet. To the west there was a ninth, last and lowest. It has been dressed off flat with a claw chisel;
  in a low sun one still sees who stood there; and whoever did it forgot the dog *(p)*. To the east there are only eight, and a door where the stone would have had room for a ninth: that side was cut later, when it was known how many there had been *(p)*.
- **The Talar.** Eighteen thin columns, each from another village *(p)*, under a ceiling of small mirrors, some thousands, a finger long, each set a little askew, over foil of lapis, that catches the water's light. One column is an old wall made to go round.
  On the back wall an orchard at dusk, its fruit in raised gold, and before it eighty-seven people who wait with their backs to whoever comes in, no one of them twice. The tenth Sultan's regents had it painted: the child was seven, and nobody came *(p)*.
  One of them has turned round. The treads are hollowed in two lanes, up and down; the risers have been mended with tiles of another house, or not at all. At the foot sits a woman on her bundle with her child; two porters carry up what people bring *(p)*. The first cup at its spring is free *(p)*.
- **The Hall of the Decree.** *A stately pleasure-dome decree.* **A hall strung like a loom.** Its one motif is line, and the only red in it is thread; every other colour is an hour's (section 2a). In the black floor seventy-two white strings run from the throne to the door, as many as a dulcimer has
  *(p)*, and part round the one place without a line: where somebody stands. In the aisles, behind arches with a cypress and an almond tree painted on their reveals, the threads of seventeen reigns hang from the beam. One petition is heard in a week. Whoever is heard holds up one end of a red thread and the Sultan
  has the other for as long as it takes; granted, it is strung from top to bottom; refused, it is cut over the raised hand and hangs. So one sees from across the hall who gave: under the height of a raised hand the wall is red or it is black *(p)*. After every fifty-second thread there is a gap, so the
  years can be counted: a hundred and ninety-four, of which the ninth reign has twenty, the tenth three and a half and the present one twenty-two so far *(p)*. It is read like a line of writing, from the throne round by the door and back. The first Sultan granted everything, the second had nothing left to grant; the ninth heard more than any other and granted next to none, and whoever comes in has them on the right hand, which the ushers call an accident of arithmetic; the twelfth came
  down once and stood on the stone themselves, with a white thread and nobody at the other end; the present one cannot say no, and on the bare wall that is left the Vizier has worked out in chalk how long there is still room: seven years, each a little wider than the last
  *(p)*. The scissors are the Vizier's; they are oiled every Manḍē and have not been used in this reign *(p)*. No flame may stand nearer to the threads than three paces *(p)*. Over it all a net of ribs with the same lines drawn on inward, 24 m up; one wheel window 10 m
  across, whose picture goes over the floor and up the throne. From the floor the lines are only lines; the few who sit behind the screens upstairs can see what they are the lines of, and it looks back
  *(p)*. Gold begins in the third bay, as a few straps of the carved plaster, and there is more of it in every bay; at the throne the floor's strings go on, up behind the seat, as seventy-three rods of it. Behind them the train of a peacock in gold on black, which is also the door; and behind that, bare lime and trodden boards: whoever sees the dock has seen that the gold is a hand deep *(p)*. The galleries
  have no lamp, one was asked for once; up there they bet on the thread with black and white beans, and the Valide keeps the bank *(p)*.
- **The Dome in Air**, on the Hall's roof: gilt ribs with nothing between them, a rib to each accession: whole from the court, half built from behind *(p)*.

**The palace**

- **The Long Passage.** From noon to night in two minutes, and nobody can say where it gets dark, though everybody has tried. The lamps at its dark end burn by day; four Sultans have each been hung a little further in than the last *(p)*.
  - **How it begins and what is behind the walls** (second pass, 2026-12-28). The bright end is one sheet of alabaster, and the shadow of the almond tree outside stands in it (`tools/make_fine.py sheet`). Every doorway is lined in the colour of the room behind it, and nothing is said about that. Where the paint has come away one sees a white edge and the lime under it.
  Along both its walls, a hundred and twenty metres each, somebody has painted the river: out of a rock no higher than one's eyes, past the town, through meadows, forest and the caverns, to a sea with no sun over it, where riders stand *(p)*. By day the sky is torn gold leaf over blue; further on the leaf
  gets thinner, and what is left of it is stars. The bricks underfoot and the stars and crosses under the picture were drawn by lot out of twelve sacks of glaze, of which each was a little darker than the last, so that there is no place where they change *(p)*.
- **The waiting wing.** One waits in order of what one has come for: a **loggia** whose whole wall is a sundial, so that it tells everybody how long they have been there; the **tent** the family came in, with the palace built round it, since nobody has found the moment to
  take it down, its fire never out *(p)*; the **room of tile**; the **cabinet**; and last the **Glass Room**, whose light goes over the south wall from two and has come to the east one by five: nobody who has watched it all the way has waited less than three hours *(p)*.
- **The Wheel House** (the Sultan's own). Eight rooms of one stone each round a white octagon with a black pool so still that the dome hangs in it: gold (gifts and automata: *a miracle of rare device*), saffron (maps), green (tea), opal, blue (dreams), violet (music and war),
  white (physicians, the scales), crimson (robes, arms). It is the only place where the eight stand in their order.
- **The state bedchamber** over it: a bed that is a barge on a lake of mist, under a dome pierced for the stars of one night; round it a ring that goes through the hours of the sky. Nobody has slept in the barge for eleven years *(p)*. The **room of the pair of dice**
  (*the milk of Paradise*): grey plaster and four hundred and fifty-five white cups turned down in niches that shrink as if the room ran on twice as far; one stands the right way up. He plays there with ambassadors, always loses, and the loser drinks the milk *(p)*. The only
  colour is the red of what is owed, on the cords behind his seat. The **wardrobe**: a coat for every day of the year but one, 363 of them hung in the order of the days, raw silk at midsummer, once more through the walnut for every shorter day, and with more gold; between the last of autumn and the first of
  spring an empty press with a lamp in it *(p)*. The **plain room**: whitewash, a cot, a window on the kitchen garden, on no plan. He sleeps there *(p)*.
- **The Divan**: eight seats under a low black-and-green dome, and four lattices with a lamp behind each, so that nobody knows behind which they are being listened to. The one who really listens is the Valide *(p)*. **The Library**: two storeys of books on two orders of posts, a desk lit by a mirror.
- **The Hall of the Two Horns** (feasts of state): the ceiling is a stepped mountain seen from within, turned over, hollow and lit, above a black floor; at its end hangs the sun, eclipsed. On the high plain they build stairs up to the sun; here somebody turned one over so
  that it may come down *(p)*. Each niche keeps the cup a treaty was drunk from.
- **The Cups' court**, and the room of what was given.

**The Dome**

- **The Pleasure Dome.** Black, white, gold. The door of eight orders; the striped rotunda with its black stair; the **Hall of Feasts**, 40 m square under 28 m of black and white gores, its floor twenty-four rings that breathe cold; the great arch and the giant in it, twice
  (*the shadow of the dome of pleasure floated midway on the waves*). The masons hold that *pelezhā* was a stone laid black and white by turns *(p)*.
- **The Caves of Ice** below it: three pits of packed ice under brick cones; a wind tower drives the air through them and up the floor. Something is in the oldest ice for which nobody has a name *(p)*.
- **The Night Garden**: *a garden for people who cannot sleep.* Black stone, white flowers, grey leaves, and a sheet of black water without a rim, with the Dome in it the other way up. It was ordered without a bottom; the Keeper said that she had none in store: it is a hand deep, and one may walk out into it
  until one stands on the Dome *(p)*. The giant never moves in this sky, it only waxes and wanes, once a day, so it is a clock: along the bank stand four and twenty black stones, and through each a hole is cut in the shape of so much of it as is lit at that hour. The stone of nine in the morning has no hole, and nobody has
  complained *(p)*. Behind the stone of the hour hangs the garden's one lamp, so the hour is lit, and once more in the water; it moves on when nobody looks, and nobody admits to carrying it *(p)*. After dusk nobody is greeted here, whoever they are: whoever is met here has not been met *(p)*. At the water's far end stands a
  white cube, black within, with one bench and two bronze pipes that end where one's ears are: *where was heard the mingled measure from the fountain and the caves.* In one the fountain draws its breath, in the other the ice lets it go *(p)*. A chequer of black slabs and white flowers swells like something asleep. A tower
  that draws the wind down to the ice has a pipe in each of its four and twenty slots; it has prophesied eleven wars, of which there were two *(p)*.

**The household** (the Valide's). *A damsel with a dulcimer in a vision once I saw.* It has its own court, offices and politics; nothing in it is a peep-show. It is commonly thought of as a place one would like to look into. It is the household that looks *(p)*.

- **From without** a long house of rose red lime that tells nobody anything: eleven bays of dark timber in a row over the Night Garden, all alike. By night somebody goes by behind them with a lamp, always the same way; and there is no passage there *(p)*. Behind the lodge the Valide's
  thirty salt pans, stepped as on the high plain, that have so far yielded what a hat holds, since here it rains *(p)*. In a yard that has no door stands a cherry; it is watered from the roof *(p)*. Twenty-four clipped yews, called the Council, because they stand there and are
  cut once a year *(p)*.
- **The Golden Way** from the Dome: gold leaf, worn to the red under it at the heights of poles, shoulders and skirts; eight lamps held out of the walls by eight cast arms, all left ones *(p)*.
- **The lodge.** One door, fifty-four times: three ways out, which look like the rest, a broom cupboard, a wall of bricks, a door behind a door behind a door; and behind eight of them sleep the four who know. All fifty-four keys are alike *(p)*.
- **The court of the consorts.** A game of pachisi as large as the court, played by four families for nine years; nobody has ever seen a piece move *(p)*. (They move when nobody looks.) The Sultan's litter stops at its north side: the walks were made a hand too narrow *(p)*.
- **The consorts' rooms.** The same room twice, the second the photographic negative of the first: madder, black lacquer, a white bed; pale green, lime, a black one. Behind the Sultan's portrait in each is the same hole. They are the best of friends; it is their maids
  who do not speak *(p)*. The first has heard of the hole over the second's bed: on her roof there is a circle, drawn with a string, and a heap of bricks *(p)*.
- **The school of the dulcimer.** The inside of an old instrument, ten times too large: its ribs, its posts, its label; light through two roses. The inside of an instrument is never varnished. Twenty are taught to play as if any of them might be she.
- **The princes' room.** A white box with three of everything and over it the sky as it is: a ball no larger than an orange, the giant, the lamp where the sun is; on walls and ceiling twenty-four curves for the edge of its shadow. Two windows and three princes, which has been the
  cause of all their wars *(p)*.
- **The Valide's salon.** A peacock's tail as wide as the wall and on over the ceiling, but no peacock. Each of its hundred eyes is a funnel aimed at one ring in the floor, where whoever comes in has to stand; there they have no shadow *(p)*. She sits in the dark in a plain
  tent, and before her on a table lies the citadel, alive, thrown there by a lens on the roof.
- **Her night room.** A poor house of salt blocks on a salt flat by night, inside a room; from one place the painted flat and the real one join. She was a salt farmer's child and had her mother's house fetched, block by block; in the Vale it rains, so it could stand nowhere but
  indoors *(p)*. On Vensḍē evenings the most powerful man in the Vale shells beans on its bench *(p)*.
- **The theatre of the Vision.** Thirty arches, each cut from one plank, that look a hundred metres and are seven paces deep; in the last, before a lit pane, a woman a span high with her back to the house. It is right from one stone only. Twice a year at noon the sun goes down the
  whole of it and stands on her back, and on both days the theatre is locked, because the four families could not agree who was to watch *(p)*.
- **The winter garden.** A table for two at the bottom of a pond: the roof is the underside of a great lily's leaf in bronze and opal glass, its stalk comes down through the table, and black water a hand deep doubles it all.

**Under everything**

- **The Sunless Sea.** *Through caverns measureless to man.* Fifty-four columns from fifty-four older buildings in black water; one lamp, on the Keeper's boat; at the far end a slot of cold blue day. The Song says no man may measure it, so the Keeper of Waters is always a woman, and
  she will not tell the Vizier how much there is *(p)*.
- **What the servants' rooms are built of.** The palace stands inside an older wall: dark stones with many corners, laid without mortar by nobody knows whom, which breaks off at the height of a raised arm; over it lime and shallow brick vaults on squat columns. Doors lean
  inward, lamps stand in leaning niches. There is no gold anywhere below stairs. (`cd_old.gd`.)
- **The household below.** *The same people the other way up.* A passage 120 m long. Under its vault hang twenty bells on springs, and a bell trembles when somebody walks in the room above it, so down here they know where everybody is up there; the fourteenth is wrapped in a rag: somebody was tired of
  knowing *(p)*. In its wall is a stone that masons come on their first day to count the corners of, and no two have agreed *(p)*. In the **winch room** the Sultan's lift is wound by whoever walks in a wheel; the stone on the other end of the chain has to weigh what the Sultan weighs, and has a ring for each year,
  nineteen, in two of which he was lighter *(p)*. In the **hall** one table cut from one plank thirty metres long seats a hundred and twenty in the order in which they sit upstairs, the other way up, and one place is always laid; he did come, once: nobody knew where to look and the soup was gone *(p)*. Whoever
  begins here brings a cup, and it hangs on the wall until they leave; one peg is empty *(p)*. In the **men's loft** forty box-beds stand in two storeys, one with no shoes before it; nine of the forty were up all night *(p)*. In the **women's** one quilt of old indigo lies over forty beds, each square by another hand, and in one
  the thread is red *(p)*. The **linen** is a labyrinth of shelves: 4,011 sheets, of which the keeper knows which is which, and one has never come back; it is eighty metres to the middle, which is eight from the door *(p)*. In the **lamp room** a thousand dark lamps stand on steps round one flame, from which every one
  of them is lit at dusk and carried up; one is missing *(p)*.
- **The Under-Way**, to the Dome. *Nobody told them not to.* Whoever starts work here lays a hand on the tunnel's lime on the first day, and somebody blows colour round it through a reed. The undermost are the masons'. One with six fingers is some three generations down, and is on the other wall as well. One is
  wider than the rest: he came down one night in the plain robe and asked for the reed himself, and they are all agreed that they have never seen it *(p)*. There is room for about nine years more; after that they begin again at the kitchens' end *(p)*. A lead tube carries a whisper a hundred and seventy paces. The
  rope along the wall is for when the lamp is out, and its knot says that it is no farther than that. The carts' wheels are bound in felt, since in the Dome nobody is to hear that dinner has a road *(p)*. Sixty covers go over, all alike: under one is the Sultan's dinner and under fifty-nine the same, so that whoever
  wants to poison him has to poison everybody *(p)*.
- **The kitchens.** *Six fires.* A room cut across by one level line: scrubbed white below, as black as three hundred years of dinners above, and the line is as high as the tallest scullion reaches; it is the kitchens' only ornament and it is done again every evening *(p)*. Five fires stand in five arches with nothing behind them but
  the air of the Chasm, which breathes in all day and takes the smoke along; on days when it breathes out nobody cooks *(p)*. They are for five hundred people. The sixth, on a block of stone, is no wider than a hand, has never been let out and is for one egg a day *(p)*. Out of that stone runs a brook, down the middle of a stone
  table twenty metres long, with trout standing in it, into the floor and out under the third fire. On the west wall fifty copper pans hang from one rail, each a twelfth larger than the last; whoever runs a hand along them sets them all going, each at its own pace *(p)*. Of thirty-one knives on a black cloth one is not in its place, and nobody
  has said so aloud *(p)*. In the **confectioner's**, in the dark among a hundred cones of sugar, stands the palace in sugar with a lamp under it, a fifty-fifth of its size, room by room from the masons' own plan. It is eaten every Sa'arḍē and built again; there is a room in it that the palace has not *(p)*. The **scullery** is a
  city of plates, and the people who work in it have never seen one with anything on it *(p)*. In the **larders** forty jars as high as a man stand to their waists in sand, and by the foot of the stairs is the chair of whoever eats first: thirty-one years in the post, and reads *(p)*.

**The grounds**

- **The Garden of the Rills**: *gardens bright with sinuous rills.* One plane, tilted; four quarters: a snake, eight almonds of planting of which the last is dry, a stair, an ear. Nobody who is kept waiting is told what the almonds are like *(p)*. *Where blossomed many an
  incense-bearing tree*: censers hang in the boughs, since the Song says the trees bear them *(p)*.
- **The Old Forest**: *forests ancient as the hills, enfolding sunny spots of greenery*: its path is a slice of every tree that has fallen there *(p)*; in each of seven lawns somebody must lie on a fine day, and the Vizier has tried for years to abolish the seven posts *(p)*. In it
  **the Temple of the Turning**, whose doors are three deep mouths: a well with a hundred and eight lamps in one line, three times round, about a wheel nine metres high. It does not call, it sings: what is sung in the well comes out of the openings in its neck *(p)*. The well was white once and the lamps have been painting it from the top down; the black has got as far as the third round, the abbot has worked out when it will reach the floor and has told nobody *(p)*. In the corridor's black floor lies the whole Song in brass, forty lines in three rounds, so whoever has walked the kora with lowered eyes has read it, or could have; and a lantern on top of the wheel, cut the wrong way round, throws it upon the soot again *(p)*. Black stone, soot, old bronze, one oxblood wool.
- **The Chasm.** *Woman wailing.* A cloaked mourner as high as a house, cut from its own red rock. The cloak is empty: where the body would be a river falls, and in the hood there is nothing. By day she roars, by night the water is off and she weeps, and a lamp is put there so that she is
  not empty *(p)*. In Xanadui *kasam* is an oath: officers are sworn in the middle of a bridge of grass *(p)*.
- **The upper garden.** *A walk for one person, by order.* Between the palace's back and the city's wall, in the palace's shadow for most of the year: a path of trodden clay a hundred and twenty metres long, and no bench. He said that it went uphill, so the physicians had water laid beside it, black, at the
  height of a hand that hangs down, which is level. He said that the water went uphill as well *(p)*. A hundred rounds are a cure: by the door hang ten rods of ten beads, and one bead has been moved, on the day the frame was hung *(p)*. In the clay are his seventy-eight steps, and where they end the four feet of a chair;
  nobody is allowed to rake it *(p)*. They end where one first sees what is at the end. On the far bank stand sixteen cypresses, each planted in the week in which there was a new Sultan, the older the taller; the seventeenth place was dug in the first year, as it always is, so that nobody has to be seen digging, and the gardener has been
  told that it is for a lemon tree *(p)*. The red line he lays it out by is the thread from the Hall of the Decree: he was given the end of it *(p)*. The tree itself stands in a pot behind the tower's corner. It is doing well, and he has been asked not to say so *(p)*. At the west end a honey cake waits under a silver cover, fresh every
  morning and gone every evening, and he has been nowhere near it *(p)*. The channel's water comes down the tower's foot over a black stone that has been leaned back until one could no longer hear it; what he had asked was to have it stopped *(p)*.
- **The Water Tower.** *Where Alph, the sacred river, ran.* The head of everything: whatever runs, falls, stands or boils in the citadel has been up here first. From without a block of plain brick that stands in the old dark stones, one row of panes of thin stone, and between two shoulders a round basin under a ribbed
  dome that was left open at the top; toward the town a shut gate at the end of the broadest street, and the only threshold in the town on which grass grows *(p)*. Behind it is the **Gate of Going Out**, by which Sultans leave: two tarred leaves, a joint of daylight between them, and over the joint sixteen seals of which fifteen are
  broken. Each was laid there when the doors had been shut behind somebody, and the next one breaks them all: that is how it is known that it was he *(p)*. The bier has been let out, twice; its threshold is the only sharp one in the palace; and here, on its shelf, is the lamp room's thousandth lamp *(p)*. Over the gate the **Water Organ**: two hundred
  and fifty-six pipes of lead before walls of stone sawn a finger thick, and in the middle a tank that fills for a minute, goes over by itself and lets them breathe. Eight wheels give out the water. The white one is the servants', and says "ours" *(p)*. On top the **basin**: an egg of lime doubled in black water, with an eye in its crown. A wire
  in the wall is its calendar: on the longest day the sun comes down as far as the walk and stands there for as long as it takes to say so; it has never once touched the water *(p)*. Eight rods go down to eight mouths, each as deep as somebody thought it mattered. When the water falls they go dry one after the other, the servants' last, and nobody
  upstairs has asked what the heights mean *(p)*. Storks nest on the eye's rim and let things fall in *(p)*.
- **The Bowl of Climates.** An amphitheatre with nobody in its seats but plants, and nothing on its stage but steam: eight rings, 7 m down, each warmer than the last. Over a black wall a great marble arm hangs in, as one lets an arm hang over the side of a bed. Behind the wall
  there is no giant, only a broken stone and a pipe *(p)*. A bronze line was to show the year; then somebody built the tower in its sun *(p)*.
- **The Grand Bath.** *One drop.* From without one deep front of tile over a door that drips, and behind it a landscape of white plaster, low domes with eyes of bottle glass. Its roof is the finest walk in the citadel and nobody is allowed on it, since whoever stands up there is seen from below by those who lie on their
  backs *(p)*. Within, white lime, dark stone, undyed linen, black water. In the hall a hundred and fifty lengths of linen hang on twelve lines, every hem at the height of every other *(p)*. The **cold room** is five rings of stone standing in black water, whose other halves are the water's: whoever gets in breaks them; the
  flame at the far end is lit by swimming to it *(p)*. The **warm room**, called the Jar, has no corner anywhere: the masons, who were paid by the corner, went to law, and their plummet still hangs in it because a ladder needs a corner to lean in *(p)*. From the only place from which it can, a drop falls; at the hundredth one goes on
  *(p)*. In the **hot room** the dome's stars of light go over a floor on which the hours are drawn: each has until their star reaches the line. All are of clear glass but one, which on the longest day stands at noon on the stone in the middle *(p)*. The **Sultan's pool**: a crane with seven stones on its other end, an eighth leaning
  by; what runs over the edge when he is let down is led into a glass, and the physicians read it when he has gone: a thread for every year, each higher than the last. He believes it is part of the drains. In the water he weighs nothing *(p)*. The **furnace** eats a week in seven bays; the last is empty on the evening of Sa'arḍē and full
  again in the morning *(p)*. One knocks on the pipe for more heat *(p)*.

**The government** (east of the Chasm)

- **The street**: fifty-one ropes of knotted cords, a rope a year, a cord a village, hung out to air; red is owed, and this year's is all red *(p)*. An **orchard**, the seven days' **kitchen garden**, a pigeon tower, clay hives, Smoke Lane.
- **The Treasury and court mint**: its front is a year, three hundred and sixty-four niches with a lamp for each day whose books closed without a debt: eleven are lit *(p)*. Within, slate, worn bronze and iron. Everything that is paid disappears; what still stands is what is owed: on a floor of ninety-six pale squares the bronze
  weights have come to look like a city, and the Dome's tower has eleven, one more each new year, each a little smaller than the one before, which the Treasurer calls progress *(p)*. The seat up there is older than the Treasury; there are eleven steps to it, and the twelfth is for a year that closes *(p)*. The household's pay hangs on the
  walls in purses and is gone by Accounts day evening *(p)*. In the **strongroom** the first rank of bars is real, the second is sand, and the rest is a painting for auditors, who are shown it from the door; the guard at its far end comes up to one's knee, has never been relieved and has no face, since nobody could ever have seen it *(p)*. In the **mint**
  whoever lays the blanks sits in the pit with his face at the height of the die, has eight fingers, and is considered experienced; every false coin is nailed to the counter *(p)*. The Treasurer's room is papered with an earlier Sultan's paper money: it is the only thing it was ever good for *(p)*.
  **Behind it, inside a white wall, sixteen ginkgos** in rows: the one gold the house has that comes back every year. The clerks rake up what has come down and measure it, one hoop at a time, along the wall: nineteen heaps, each like the next, and the twentieth hoop was not filled *(p)*.
- **The Chancellery of Seals**: eight equal doors for eight kinds of promise; one opens *(p)*. Within, every promise the state has made and still keeps hangs from the ceiling and sinks a finger's width a year; the oldest is the first Sultan's to the river, its end kept wet, and it is the only blue one. What was not kept is cut, and
  nobody ties it again *(p)*. Over a black table the Great Seal hangs on eight ribbons: all eight officers must cut before it falls a hand's breadth. It is as large as a thumb *(p)*. In the **survey** the province lies in layers of board on seventeen stone rollers and walks to the sea a hand's breadth a reign; seventeen brass nails show where it
  stood; the lines of its heights go on over floor and walls and stop where nobody has been *(p)*. The reading glass shows the house one is in, without its roof, and in it somebody bending over a table with a glass *(p)*. A red line went down a hole with the surveyors in the ninth reign and is still running out; three pulls, and three come back
  *(p)*. In the wax room the wax boiled over once, and nobody has scraped it off *(p)*.
- **The Grand Vizier's house**: it is lime; the marble is drawn on it, since the Treasury could not pay for any, and the drawing throws the shadows it would throw at half past two on the first day of the year: at every other hour the house lies *(p)*. Its garden has been approved but for the plants *(p)*. Within, the ornament was drawn instead of
  built and cost a two-hundredth part; the court's shadows had been paid for and were painted, the orchard was not planted, and once a year for a few minutes everything agrees *(p)*. The Vizier by whom one is received is a shadow on a sheet, and says "hm" when a string is pulled *(p)*. The state's account came down the wall of the ledger hall in one red line, and nobody
  had told them to stop at the skirting: it runs over floor, table and stairs into his bedroom *(p)*. On the end wall nine hundred rolls of debts are filed by date and nothing else; in the eighth year somebody stepped back and saw what they were turning into. It is the Pleasure Dome; what will be owed is its right-hand tower, and nobody may fill it in ahead *(p)*.
  A barge stands in the hall, entered as furniture, and carries what it could not carry on water: the accounts *(p)*. On the table for thirty the empty bowls are woven into the cloth: it saves the washing-up *(p)*. Over his bed is the only thing in the house that has kept to its estimate, a crack; there is a date beside every hand's breadth of it *(p)*. In the corner between court and study
  stand eleven birches, which are white, with black on it, and cost nothing; their bark hangs by the wall on a nail, for sums *(p)*.
- **The Envoys' House**: the house where war is put off. The hall's lines have the same number of steps from every door so that all arrive at one moment; the table's top is water: nothing can be laid on it *(p)*. A room for each neighbour as the Xanadui imagine they like it. The
  Lizardmen's bath is made ready every evening and has never been used *(p)*. Dalab's two guests eat light, or so they say here, and lie by day on two flat stones in a floor of moss under a pane of green glass *(p)*. The envoys really live in the pantry *(p)*. Behind it a few firs, black by noon.
- **The guard, the armoury and the glyptodont stable**: twenty-three men polish the helmets every morning, five apiece, and there are a hundred and twenty, all of them bright; the muskets are the ones that are used *(p)*.
  Behind the stable runs **the captain's lane**: ten beds of vegetables for the ladle, all of them sown at twice the distance, and in the sixth a marrow that has been shown to three
  ambassadors *(p)*.
- **The yard** and its Gate of Loads: nobody may be asked their business until they have put down what they are carrying *(p)*. The Treasury allowed it one colour, and the dyers have so far found fifty-seven of it *(p)*.

### The house of Kolariji (2026-12-27)

The history is the owner's and stands in `LORE.md` 6.13: the two kingdoms, the invasion eight hundred years ago, Samyu I proclaimed Sultan of all Xanadu, Oidong given to the Monks in
perpetuity, the Black Ninth fallen out with the eight and never quite gone, and five Sultans with something to their names. The palace had its reigns already, seventeen of them, wound round
the walls of the Hall of the Decree at 29 cm a year. How the two are joined is only *proposed*:

- **The seventeen are the house's, not the Sultanate's.** The palace as it stands is 194 years old. **Nathan IV** built it with the first gold out of Kold-Lod and called his own reign the
  first, having won back what an ancestor of his, Rishtowar VII, had died for. Long before him there were others.
- **Danyu, the Gardener, is the sixth** (fifteen years; three threads in five cut), **Samyu V the seventh** (nine years; hardly a thread cut, and the state's accounts in the red), **Andhoni III
  the ninth** (twenty years; next to every thread cut), **Davit II the twelfth** (thirteen years; he answered in white thread). The other twelve have no names.
- **The wedding was the one feast the ninth ever gave**, and the Black Ninth poured, eighty-eight years ago. The bridegroom would not take the chair where his father had fallen. It was his
  brother who was carried in, who was seven: the tenth reign, three years and a half, in which whoever had brought a story was heard.
- **The Dome is black and white because it is in mourning.** It was all colours until that evening. They did it in one winter, and nobody has given the order to stop.
- Nobody in the house tells any of this in one piece. It is there in things that are a little out of place, and a visitor who has seen five of them knows more than the ushers say.

What there is of it to be seen (`cd_house.gd`, `cd_decree_house.gd`, `cd_dome_servery.gd`; the notes under the ids):

| Where | What | Note |
|---|---|---|
| The Talar, by the usher's desk | The stone the oath was sworn on: nine rounds in a ring, eight with their signs, the ninth taken out with a chisel and since then rubbed as smooth as a cup | `talar/oath`, `talar/ninth` |
| The great stairs, outside | The day of the first Sultan, in nine companies and in eight | `talar/nine eight` |
| The Hall of the Decree | Eight standards in a stone with nine holes, the middle one stopped with lead; a folding chair for the king of Gihon, whom the usher calls three times every Manḍē; the six kings' armour against gold leaf; the ninth reign's last book, with a page for the wedding day; a tag of horn at the head of every reign | `decree/tails ninth chair kings kings.last record reign.tag.*` |
| The Dome | One white stone in the black ring before the great couch; behind the lattice a corner of silk pinned back, and under it the old blue wall with its carnations | `dome/stone old` |
| The Dome's servery | **Never done over**, since nobody had thought of the servants: the old blue all the way round. A tree of tongues that sweats when there is poison. The other end of the four springs: four ropes, and at the wine two buckets | `dome/servery tongues buckets` |
| The Chancellery | The Monks' ribbon, that came down to the floor long ago and is laid in folds between four rods; an opinion on how long perpetuity is | `seals/monks` |
| The guard's yard | The Lizardmen's stone out of the fortress by Kold-Lod, its face to the wall. Nobody turned it. Two half circles are scratched in the paving, and one of them goes in under the wall | `guard/lizard` |
| The guard's table | The book of the Ninth: "This year: none", for a hundred and five years, and then a leaf cut out | `guard/ninth` |
| The Library | Davit's small book of what is held over; the chronicle of the year of the Lizard, with a name gone over in ink | `divan/held lizard` |
| The music school | The fifth Samyu's dulcimer in the middle of the room, a hair flat, as he left it | `harem/school.samyu` |
| The Tea Room | Danyu's vine, and his pruning knife | `wheel/vines knife` |
| Everywhere, for whoever looks | **The Black Ninth's strip of black yak hair with nine knots**: round the foot of the tree of tongues, on the bars of the ice caves' wind, round a jar's neck in the larder, on a nail behind the throne's gold, and on the one small wheel in the temple that turns the other way | `dome/hair ice/hair kitchen/hair decree/hair temple/back` |

### The colours, place by place (2026-12-26, second pass; *proposed*)

Each place has one bold colour that belongs to it, and its neighbour another. All of it is lime, glaze, silk, wood, stone or petals.

| Place | Its colour, and why it is there |
|---|---|
| Hall of the Decree | One day, from the door to the throne. The vault goes from rose and gold through a white noon, turquoise and lapis into night, and every bay under it is in the pigment of its hour: violet, ochre, green, blue, night; glazed stars and crosses below, carved plaster with gilt straps above, and on the reveals of the great arches a cypress with an almond tree in flower round it. No red anywhere but in the thread: it is taken
| Its gallery | Peacock lime, a red runner |
| The waiting wing's back corridor | Its lower wall has the colour of whatever room lies behind it: tent red, tile blue, the cabinet's green, the glass room's ochre. Whoever goes through a hidden door knows where they will come out |
| Its silver room | A jewel case one walks into: midnight velvet from the drawers on one side over the vault to the drawers on the other, and on it 4,242 spoons, each on its own two hooks and turned a hair further than the last, like a shoal; a hoop of flames runs along the crown and a glint goes over them with it; at the end the vault stops short and day falls on a silver tray 3.5 m across, which shows the room upside down |
| Its ushers' room | White below, where people are, and dusk above, where seventy-nine silk robes hang in the air under three strips of glass, row behind row round the door and every one of them turned to it: whoever goes in to the Sultan goes in one, and each errand has its colour. The cords they hang by run over the ceiling and down the wall by the door like the strings of a harp, each to its pin; one can be let down before a glass (`cd_ushers.gd`) *(p)* |
| The head of its back stair | The bedding of the house, folded and laid one on the other for fifty-six winters, a cloth to a winter, in a rack seventeen metres long under a slit of daylight: a river bank of cloth, with gold through it where a Sultan came and black under the gold, as deep as the reigns are long in the Hall of the Decree (`cd_ushers.gd WINTERS`) *(p)* |
| Its stair in the tree | The dye of the mulberry that stands in it, painted plank by plank with its last fruit and a little more lime each time: nearly black at the foot, a blush under the ceiling. On the ceiling its crown, up to where its boughs stop; in the windows the shadow of its leaves; seventy-two cocoons with a lamp in each. The stair is one white ribbon hung round it (`tools/make_mulberry.py`, `cd_wall`'s `lift`) *(p)* |
| Its hall of tiles | Stars and vines of glaze under a dome of night. On the floor a garden carpet from wall to wall, madder on the one side of the stream and indigo on the other, each land in the other's bends; the stream is water, and the tea comes along it (`tools/make_garden_carpet.py`, `shaders/cd_knots.gdshader`) *(p)* |
| The Long Passage | The whole day, along 120 metres: gold leaf and turquoise at the spring, malachite meadows, a madder dusk over the forest, plum and black at the sea; the river in it silver leaf, blue as long as there is a sky for it (`cd_alph.gd`, `tools/make_mural.py`) |
| The Envoys' hall | Two lengths of silk by each door, from whoever lives behind it; a dark blue ceiling; stone flags with lapis and green stone between them |
| Voth's ambassador | Black silk in uneven folds, and before it a sun of beaten gold as high as a man, across which he draws a disc of black glass every evening. In the ceiling the same thing stands still: a ring of day round a black lid. One thing in the room is violet *(p)* (`cd_envoys_voth.gd`) |
| Yuni's room in the Envoys' house | A ceiling of clay drawn with four fingers while it was wet, in rings round seven holes, white earth between the furrows and every third line red (`cd_envoys_clay.gd`, `shaders/cd_comb.gdshader`); a floor of red earth rubbed with a stone; round the walls, as high as one reaches, the black, white and red of a house wall in Yuni, put on by its two guests with a hen's feather (`yuni.w`); a town of clay flasks, half built and half drawn in sand *(p)* |
| The Envoys' kitchen | A sea-blue lime, brown with smoke above; overhead six poles, and on each what one of the six countries sends its people: rings of bread, red peppers, dice of cheese, stockfish, mushrooms, violet shells. Six trunks along the wall |
| The passage behind it | An oxblood throat with a slit of day along its top, and out of one wall 381 horns of brass, from a thimble to a cartwheel. Six of them lead to the guests' rooms; from the door nobody could say which *(p)* (`cd_envoys_pass.gd`) |
| The princes' hall | The blue of a drawing on blue paper, and on it in white, by calculation, where the giant's shadow stands at each of the twenty-four hours. The lines do not stop at the wall: they go on over the floor, let into it in blue, and are sewn on over the three beds *(p)* |
| The temple's works | White lime over oxblood; behind the block press the wall on which its printers have wiped their brushes for a hundred and ninety years (`shaders/cd_wipes.gdshader`); overhead the printed cloth of five batches, madder, saffron, undyed, blue and green, each strip with the whole Song on it; and along the east wall the sixteen blocks that have printed it, from the newest to one that is worn as smooth as a table *(p)* (`cd_temple_works.gd`) |
| The monks' eight cells | Each up to the height of the abbot's hand in the colour of an Order, the one thing the eight have not agreed on; above it white |
| The Treasurer's office | Papered with a former Sultan's money: a course of blue notes, one of red on yellow, one of violet on green, one of rose; the ceiling the same, browner (`tools/make_fine.py pi_notes`) |
| The Vizier's small audience | The red in which it is written what is owed, as far as the paper on which one sees his shadow; behind the paper bare lime |
| His clerks' house | Green, which rests the eyes; a white ceiling ruled in red and blue, twelve columns, with nothing entered |
| The laundry | White lime, and thrown at it, by the bucket, the washing blue that is left at the end of a week: from the door a garden in the rain (`tools/make_fine.py pi_thrown`) |
| The baths' lane | Down its middle the strip of copper over the hot pipe: green along the folds, bright where thirteen cats lie (`shaders/cd_patina.gdshader`) |
| The families' passage | Bare lime, and on it, as high as they reach, what the children of the yard have drawn in chalk (`tools/make_fine.py pi_kids`, `shaders/cd_chalk.gdshader`); on the pegs over it nothing hangs |
| The men's loft | Forty bunks in two storeys, and before each a blanket from home on wooden rings, no two villages alike |
| The guard's stable | Blue lime, renewed every spring, because flies cannot bear it; under it straw, dung, and brown shells as large as a hut, with a head to each (`tools/make_glyptodont.py`) |
| The Divan | Black and green under gilt. In the table's middle the country, cut from the scale model's own heights: a slab of another stone for every step of the land, from obsidian under the lakes to white on the tops, the lakes and rivers in lapis, and what is not ours left rough (`tools/make_realm.py`); over it, in the north-east, the giant, a ball of blue agate in a silver ring. One shaft of day comes down by the eye of the dome, and in it a brighter patch that a mirror carries over the hills from morning to evening *(p)* |
| The Library | Plum walls, a painted cedar ceiling in red and gold, two orders of peacock posts one over the other, a dome with the Song in it in blue, and a yellow floor, worn to the wood on the way to the wheel of what is said and hardly at all on the way to the wheel of what is so. The books lie, as they did in Persia, the title on the edge of the leaves; the monasteries' long ones between them, each in its silk with a tongue hanging out to say which it is |
| The Hall of the Two Horns | Red stone and gold leaf over black: coffers with the stepped cross in them, and by day only what comes in by honey-coloured glass. On the long walls hang lozenges of black feathers; each shows its green, violet or copper only to whoever it faces, so that the colour goes along the wall with one *(p)* (`shaders/cd_plume.gdshader`). Over the tables a lamp of steps, its summit down |
| Its servery | Deep green, for the servers' sake: whoever comes out of a red room sees green spots on everything white. Saffron vaults on green piers, and sixteen mouths of fire under copper lids to keep the dishes hot |
| The Wheel House | Eight rooms in the colours of eight Orders round a hall of mirror mosaic, every piece of glass leaning its own way. Behind each of its doors, but in the black pool only, stands the room's colour; over each wall lies the lime of the room behind it |
| Its room of maps | What one would see from the highest roof if the house were not there, once round the four walls and true to the compass from one place, where the table stands *(p)*: the hills, the lake and its depths in lines of equal height out of the owner's own scale model (`tools/dump_round.gd`, `tools/make_round.py`, `shaders/cd_round.gdshader`), every hundredth metre in leaf; the sky saffron; the giant in the corner where it hangs; and a hair of gold with a spot to every hour, the way of the sun. Beside a place that many fingers have worn down to the lime, the painter's table with the next drawing on it |
| The Dome's pool | In the middle of the black and white floor one step down to a round of black water in which all of it hangs a second time, lamps, stripes and whoever comes to the edge (`cd_twin.gd`) |
| The caves of ice | Whatever is lit there has its lamp behind it: eight syrups before a pane of milk glass, a frozen garden, birds and fish that the carvers have got half out of the block |
| Its Room of Gifts | Leaf gold on red bole, rubbed off as high as a shoulder reaches; in niches of crimson velvet one gift each |
| Its Tea Room | Malachite, dark green lime, old leaf gold for a sky, and one vine out of one tub over all of it |
| Its Room of Opals | Black: 1,104 small niches, in each a lamp and a stone, under pleated black silk. What colour there is comes out of the stones |
| Its Room of Dreams | A tent of white linen dipped in indigo, darkest at the top; one lamp throws a wheel of stars on it |
| Its Room of Strings and Swords | An instrument case: stamped gilt leather below, presses lined with plum velvet; above, plaster from plum into indigo, cut through in the shapes of flasks and lutes, with old gold leaf behind them and a small lamp below each, out of sight |
| Its Physicians' Room | White, all of it: marble, lime, linen, silver. The only colour is what one takes, in 144 bowls on a stair, laid out as a person is, the head's at the top; and over the drawers a picture of somebody cut open like a house (`tools/make_body.py`) |
| Its Room of Robes | Crimson, by the metre: an arcade of presses, robes of state in it all alike, and between them doors that are all looking-glass |
| The Sultan's bath | The inside of a wave: one skin of glazed scales goes from the floor over the ceiling into the crown, black and violet at its foot, white at its head, with every colour of a deep place between them; one in thirty has copper in it and is dull until one moves. Glass stars in the white, a warm pool in green stone, a chair on a crane |
| The Sultan's antechamber | A white floor of felt for the light, and five windows of coloured glass that the sun reaches early and late, one after another; peacock damask under black and gold; a ceiling of 1,625 small round mirrors, in each of which it all is once more, and after dark one candle (`shaders/cd_sheesh.gdshader`) *(p)*. The room at the stair's head saffron over a peacock dado; his linen in a press of red cedar as large as a room |
| The Dome's servery | Blue, with red carnations and gold hearts, over a tiled dado and under a ceiling of painted cedar; two windows in coloured panes: how the whole Dome was before the mourning. The ware on the racks is black or white |
| The household's music school | Gold: the inside of an instrument, flamed maple and straight spruce that have gone the colour of honey, a strip of inlay down the seam and round both roses; bags of silk on the ribs |
| The larders | Ochre jars in ochre sand before blue lime |
| His wardrobe | Malachite lime over walnut, so that 363 coats in every colour have one behind them that none of them has; a painted ceiling |
| His dice room | No colour on the walls, which are painted in greys as rooms that are not there; the floor antique red and black |
| The Bathhouse | A room, a colour: honey (undressing, under a sky of linen dipped in indigo, a line darker than the last), bottle glass in green lime (hot), carmine (the Jar), lapis (cold), jade (tea) |
| The Court of Cups | Rose lime over patterned tile, blind windows in black; the floor is water that has run out from under the stair of bowls, scales in blue and green river pebbles and a thin line of white marble round each ripple |
| Its valets' room | Half yellow and half blue, a line of brass between: on the one side sleep the four who carry him, on the other the two who dress him |
| Its room of given chairs | A box for a present: cinnabar lacquer with seven ranges of mountains in gold dust, along which the chairs have come; the lid black, and polished until the room hangs from it; in the middle a hole in the lid, and a bronze mirror on the roof that throws the sun straight down on a milking stool (`cd_twin.gd lid`, `shaders/cd_makie.gdshader`) *(p)* |
| The Household | The consorts: a red that is nearly black, and a pale turquoise; the princes: blue lime |
| The Chancellery | The hall of ribbons; the map room, painted by the height of the land |
| The Treasury | Its accounts, painted on the wall as a range of hills, a hill a year, each with a pattern of its own, under a sky nobody had ordered |
| The Vizier | Blue in two rooms, saffron in one; everywhere else no colour and no gold |
| The servants' hall | Every trade limes its own pillar (the lime weak, as it is where one rubs against it). The same colour is what the trade wears |
| The kitchens | Blue lime up to the line where the soot begins, since flies will not sit on blue; five fires, each in the tiles that were left over somewhere upstairs, each under a black hood that gathers what the Chasm is to draw out, and behind four of them a slab of black stone that gives the heat back |
| The scullery | Every plate that ever broke in this house, set into the wall by whoever broke it, next to the last one, and on over the vaults (`shaders/cd_shards.gdshader`); those that have not broken yet stand on racks beneath, in eight wares, as they are painted for eight tables (`cd_scullery.gd`, `shaders/cd_ware.gdshader`); a floor that never dries |
| The confectioner's room | Violet lime, and dark: beside white, sugar is not white |
| The palace, outside | Madder hall, white wings, two amber blocks, and a blue rear over the Upper Garden |
| The quarters | Household rose, Embassy yellow, Guard brown-red, Bath turquoise, Treasury green, Chancellery cinnabar, Vizier cobalt under white |
| The great court | A net of pale marble stars and dark crosses in red sandstone, and the ivory wheel with its turquoise water let into it; eight silks on eight poles, an Order, a colour; a blue wall at the back, and arcades in turquoise and blue tile |
| The water tower | The room of the pipes is red: 256 of them in black lead with gilt lips, on four columns of green stone; the basin over it is one turquoise shell with nothing in it but water, the white lip that water leaves, and one gilt line of the Song, twice round and once more under it |
| The gate | Blue and turquoise tile between brick towers, red sandstone before it, a porch painted down like the lake, under a ceiling of water. In its two towers the people of the great stairs walk on, one behind the other, up all four walls: on the way in out of oxblood into gold, on the way out from pale blue down into night, round a wheel of beaten gold and one of beaten silver |
| The gate's ward rooms | The watch: sea-green lime gone brown with smoke over fitted stone. The room of names: every book bound alike, and the leather blackens as it ages, so that the walls go from red to black |
| The gate company | Night-blue lime with their cry in chalk on it, once by everybody who ever joined |
| The Keeper of Waters | A round room under a blue dome, in its floor a shaft, and down the shaft a stair to a disc of black water with the sky in it. Her walls written over by the sea's own pens, a line a day, in ink that is blue when it is new and brown or black when it is old (`cd_court_keeper.gd`, `shaders/cd_tide.gdshader`) |
| The great stairs | Risers in every tile the house has; beside them red sandstone, and in it the makers on what is left of a blue ground, every coat in its own colour where the rain does not get to |
| The court's two iwans | One room twice: silver stars on dark blue, and the same in clay and bronze with the sun out |
| The household's winter garden | The underside of a leaf in milky glass: gold round the stalk, green over the water, amber, and wine red at the rim; the walls plum with the bronze stalks of the other leaves; white flowers along the one consort's way, red along the other's; in the evening six cups of oil on the pads |
| Under the palace | Old stone to the height of a raised arm and lime over it, polished where hands go along; on the Under-Way's walls ten thousand hands, blown on in whatever earth that year had to spare |
| Its two dormitories | The men's: box-beds black with smoke, and to each a curtain that its owner brought from home. The women's: one quilt over forty beds |
| The Upper Garden | Round the foot of each of the sixteen cypresses, the flower that Sultan was fond of; yellow pots along the water |
| The Street | Each of its eight counters in its own lime; apricot orchard walls; a meadow under the orange trees |
| The Garden of the Rills | Old red walls, blue inside their niches, yellow pots; the wistaria ring goes from white in the south to dark in the north, and in each corner outside it stands quinoa in the colour it has not got |
| The forest | Redwoods with orange crowns; under them a lawn of clover with a carpet on it, and what hangs between the trees is silk |
| The families' street | Two limes: cochineal down one side and ochre down the other, so that each has the other's light in its windows; all the shutters one blue |
| The Bowl | Terraces sown in drifts; walks of beaten brick |
| The walks | River pebbles set on edge, as in the gardens of Granada and Suzhou, by `tools/make_pebble.py`: a vine beside the Upper Garden's water, scales on the way to the golden tree and roses across it, stars round it; beside the black water of the Night Garden the giant as it stands through one day |
| The palace's flat roofs | Big slabs with small glazed or coloured ones at their corners, each wing its own two stones; one sees them from the Upper Garden's wall and from the towers |
| The town below | Wards that lean to a colour each, tiled domes, painted friezes, washing, awnings |

What is worn: the trades in dyed wool, a trade a colour; the court in ikat, watered stripes and brocade (`tools/make_silk.py` draws the first two thread by thread, and
the same silks lie on the beds and benches). The Dome and its people stay black and white.

**What was learnt on the way, for whoever paints here next.** A strong lime out of doors is too strong under a lamp: within doors use the `lw.` family, a third weaker. One strong colour on
four walls and the ceiling reads as a screen that has been switched on, so the ceiling goes darker or the walls weaker. Red on a big lit wall keeps its green and blue (linear R:G about 5:1), or
it burns orange; blue keeps its red (1:5 or 1:6), or it turns electric. A flat coat on a flat board is what a toy has, whatever its colour: the board gets a grain, wear and a frame, or goes.
Colours in the order of the rainbow, and wide even bands, are the other two ways to get there. Glass wants to be nearly black, with the lamp's halo in it.
A shape cut in a wall and filled with evenly glowing colour is a balloon: put something behind it that a lamp falls on (gold leaf), and hide the lamp. Four rings one in the other are a
target or an eye, whatever they are made of: a wheel with spokes does the same work. Red sandstone in the sun is a running track unless it is nearly brown (`cu.#926c5f`). What hangs high up
and far off must be plain and strong (damask in one colour); a fine weave turns grey there. A room's box of bounced light has to end behind its own facade, or the stones of the front go dark
with the room.

## 8. The people and their week

**333 are drawn and simulated by name**, standing for a household of some 500 and those who come to it: 204 have a bed of their own here, the others come up from the town, 26 of them to stand on the numbered stones of the great court from eight till five, one behind the other along the water, fifteen to look at the fountain and five to look back at the town from the gate; seven have business in Counting Street, three weed the Bowl; and eleven have been sent for *(p)*. They wait their way through the waiting wing, from the loggia with the sundial in the morning to the Glass Room in the afternoon, in a coat that belongs to a neighbour, and at four they are told tomorrow *(p)*. They live on `KMover`, `KMoney` and the town modules (`godot/krator/sim/town/`): they own, carry, cook, eat, are paid and are late. The week is data (`cd_sim_plan.gd`): a line for each office, a day's book for each line, and the affairs that break into it.

| Day | The state | The house |
|---|---|---|
| Manḍē | **the Petitions** in the Hall of the Decree, ten till one: one is heard a week, everything is granted | the threads are dusted, the hinges oiled; the Valide, the consorts and six of the damsels sit behind the hall's western screens with the beans |
| Ṭyūsḍē | **the Divan** sits, ten till one; the Sultan behind the lattice | the great wash, from before seven till noon |
| Vensḍē | **the Waters**: every channel scoured, and no fountain plays till noon | the bath: men nine to half past eleven, women two to half past four. In the evening the Sultan shells beans at his mother's |
| Tarsḍē | **the Envoys** bring their gifts, eleven till half past twelve; dinner in the Hall of the Two Horns, six till nine | |
| Firaiḍē | the muster at seven; the Grand Vizier **reads the week's ledger aloud**, one till five; pay is called out from three | market at the Gate of Loads, eight till noon |
| Sa'arḍē | **the Feast** in the Pleasure Dome, seven till midnight; its thirty-two cushions are all taken by the household and its guests | the confectioner's building is carried up and eaten |
| Sanḍē | **the Song sung whole** at the temple, ten till half past twelve | those who served sleep on till eight; the household dines together at two |

Every day: the first in the kitchens at five; the Morning Dark in its season; noon, when the wheel of light crosses the brass line and a gong is struck; rest; the stream turned at sunset, the lamps; the night watch.

**Offices** (the lines of `PEOPLE`): the Sultan, four bearers, two valets, his guards; the Grand Vizier, his secretaries and seven clerks of the Ledger Hall; the Treasurer, the Keeper of the Seals, the High Chamberlain and their clerks; two physicians and the one who eats first; the Valide, two consorts, three princes, chamberlains, maids, the mistress of music and her school; the Keeper of Waters and two hands; the head gardener and nine, one of the Enfolded among them; the kitchens, the servery, laundry, linen, lamps, the great wheel; the furnace, the bath, the yard's trades and its gate; the abbot, six monks, the astronomer; the envoys of three peoples, two about a matter of spoons, a History Monk; the Biwēr and the hired company; petitioners, stone-sitters, merchants, a messenger.

**What moves.** Grain, roots, greens, tea, wood and dishes, each a mass with a density, in the containers that are drawn: from the Gate of Loads by cart to the granary, by hand to the larder, cooked where there is a cook, carried up on trays, eaten at a place that is recorded. Nothing is made without its maker or taken from afar; what goes off goes off. Wages, fees and the tea counter's till are accounts that close.

**How they talk.** `[E]` before somebody stops them; they turn and say one line that fits their office, the hour, the affair, the place and what the visitor has done (`cd_talk.gd`: some 500 lines, none twice before all have been said) *(p)*. They talk plainly; the epigrams are the Valuer's.

**On the steps.** The hundred and one who live in the town are not gone when they have left the gate: one sees them walk home over the Seven Waters, each going left or right on every landing as they always do, and come up again in time for their
next line; a third of them sit down for a while in a seat in the wall. Between half past five and six some ninety are on the stair. That much the clock alone draws, and no book knows of it (`cd_steps.gd road`, `cd_sim_layer.gd on_the_steps`).
Thirteen more belong to the stair and not to the house *(p)*: five who carry things up to the porch, where one of the house's takes them; three old people in the seats; two children who jump from scale to scale under the golden mouth; the owner
of the tea, on the wrong side; one who has come for water, and one who looks out for a boat; and ten who wait with their jars at the harbour's drum (`PASSERS`). They can be spoken to; they are in nobody's count.

**In the town** *(2026-12-29; proposed; the standalone scene only)* there are a hundred and fourteen more: shopkeepers before their doors, neighbours on the benches, somebody sweeping, two who have met, children, the dyers, those who
drink tea and those who sell, gardeners on the terraces, and in the gardens people who walk by twos, sit by the water, play, or listen. Each has a front door to come out of and to go home to, and goes by the town's own lanes, squares and
garden walks, which are one net (`cd_lanes.gd`; `cd_squares.gd people`, `cd_quarters.gd people`, `cd_baradari.gd people`). They too go by the clock alone, are in nobody's count, and can be spoken to.

**How they are.** Thin and stout, tall and short, by lot; a trade wears one colour in several washings, so that no two at one bench are alike. Two houses pay their own people and dress them so that nobody takes them for the palace's: the Envoys' in indigo, the Valide's in sea green *(p)*. What a day at a hearth does to an apron is on the cooks' aprons. Whoever serves at a table goes out with a full tray and comes back with the plates. Whoever has waited too long, on a bench outside an office, on the cushions of the room of tile, by the furnace, nods off, and comes up with a start.

**How they are proved.**

```
godot ... -s res://tests/citadel_ways_test.gd                               # every place, seat and bed can be walked to on the ways of data/walk.json
godot ... -s res://tests/citadel_sim_test.gd [-- --paper]                   # the week on paper, then lived for seven days
godot ... --script res://tests/sim/town_audit.gd -- --town=citadel --days=7 --no-crowd --zones=none       # the shared rules: 25 of 25
godot ... -s res://citadel/tools/rollcall.gd -- --day=3 --hour=10.9         # who is where; --who=<office>, --at=<place>, --faults, --rooms (which rooms are empty, hour by hour)
```

**He is carried.** The Sultan does not walk from one part of his house to another. Four men carry him in an open chair on two poles, each pole on the outer shoulder of one man before and one behind (`cd_regalia.gd chair`; the great litter stands in his antechamber and is not used). Between his rooms and the ground a platform goes down with all five of them, let down by the wheel under the house (`under.winch`): the great wheel turns, the chains run, the stone in the shaft rises while it sinks, and the gates above and below open when it stands. A week has twenty-four rides, nearly four kilometres. Whoever comes towards him or has work to do beside his way goes to the side and bows: he has never seen anybody in this house walk towards him, and says so if he is spoken to *(p)*.

- The chair stands in eleven places (`cd_sim_plan.gd CHAIR`): his rooms; behind the throne, where they go back eleven metres with it because there is no room to turn; the lattice over the Divan; the upper garden; the bath; the Room of Gifts, where he stays in it; the Hall of the Two Horns; the kiosk; the household's bank; the Dome; the gate of the forest. From there he goes on foot.
- Its ways were found by a body as broad as the five of them (`tools/chair_ways.gd` writes `data/chair.json`, and ends with an error if a way is wanting or anything is touched). Where there is none he walks. To the bath they go by the great stairs, across the court and down Counting Street: once a week the town sees him.
- For its sake: the door between the hoist and the antechamber lies in line with the shaft; the lamp of the Room of Dreams hangs; the wall between the first two gardens gives way in a bay round the Dome's south tower, and the consorts' swing stands on the other side of the walk; behind the throne the lamps stand further out.

A ride is laid out when it begins and is a function of the clock from then on, so that the clock may be set to any hour and finds him on his way (`cd_sim_chair.gd`).

## 9. What one can do

**The interface is the Sanctum's** (`godot/sanctum/sn_touch.gd`; `godot/krator/interact/README.md`), merged on 2026-12-25 and taken as it is. `[E]` does what is nearest to the eye: doors, seats, valves, prayer wheels, gongs, the scales, the hoist, a page, a drawer. **Hold Alt**: whatever can be used, read, looked at or sat on is outlined. **Hold Ctrl**: whatever holds things, and whatever can be taken. `[I]`: the bag (the party yard's). The citadel writes only what it has to say, and joins it through one adapter, `cd_things.gd`.

**Who speaks** *(p)*. Every note is by one person, the Valuer of the House of Pledges down by the harbour steps: thirty years behind a counter, sent in by the Grand Vizier with a seal to put a figure on every single thing, on the long form, the one that is used *when a house means to be pledged whole*. Dry, exact, never explaining the joke. At the gate things get figures; further in some get none. A pledge is not a sale: it is something one means to come back for.

**What there is.** About 660 things to look at, 100 to read, 130 to sit or lie down on, 60 lids, doors and drawers that open on what is really in them, 40 kinds of thing to take. Single things are gone when they have been taken, and back the next day; nothing holds more than is drawn for it.

**Two things that end** *(p)*. *The long form*: a place is entered on it once three of its things have been looked at; with twelve places on it, it can be left on the Grand Vizier's desk, put on a fire, or posted through the lowest mouth of the petition wall. *Lamp 417*: a lamp girl lost it sixty-one years ago. It stands in the Tower of the Song, where nobody goes; there is a gap for it among the thousand. Nobody says whose it was.

**What one can buy.** The tea counter of Counting Street sells while its clerk stands behind it. A word with the clerk, or a look at the counter, and `[E]` opens the shared trade window (`krator/items/trade_window.gd`) on the till's own books: the bricks are what is really in the store, the price is the residents' own (17.50 quds a brick of a kilo), the coins go from the visitor's purse into the till, and whatever one sells leaves the till again. Quds found lying about in the citadel go into the same purse. It shuts with Escape, when one walks away, and when the clerk goes to dinner.

**The Song** is written once, in Xanadui letters, as one frieze that runs from the gate to the plain room; each place carries its own line, and whoever stops at it hears it as the Xanadui say it (`cd_song.gd`).

| where | what is written there |
|---|---|
| `cd_words.gd` | the head of the table (how an entry is written) and the palace; `cd_words_house.gd` Dome, household, below stairs; `cd_words_state.gd` ministries, guard, bath, yard, street; `cd_words_ground.gd` the gardens |
| `cd_wares_text.gd` | what can be carried, what is in the chests, the long form, the two endings; `cd_wares.gd` draws it, `cd_holds.gd` draws the chests |
| `cd_shapes.gd` | which outline a thing gets where the finder needs telling; what gets none (a floor, a wall, a view) |
| `things.json` | the outlines, found by `sanctum/tools/outline_boxes.gd`: written by the tool, not by hand |

**When a room has been changed**, find its outlines anew and run the two tests:

```
python3 tools/harness.py lock --lane auto --stall 5 -- godot --headless --path godot --script res://sanctum/tools/outline_boxes.gd -- --scene=res://citadel.tscn --no-gi --whole=16 --zones=<zone>
python3 tools/harness.py lock --lane auto --stall 90 -- godot --headless --path godot -s res://tests/citadel_words_test.gd [-- <zone> ...]
python3 tools/harness.py lock --lane auto --stall 90 -- godot --headless --path godot -s res://tests/citadel_hand_test.gd -- --no-gi --zones=court,tower,under,vizier,street
python3 tools/harness.py lock --lane auto --stall 120 -- godot --headless --path godot -s res://tests/citadel_mount_test.gd -- --citadel --no-gi --zones=land,walls,shells,gate,court
```

## 10. How it is built

The method is `.claude/skills/grand-interiors/`, the example `godot/sanctum/`, whose mason's kit, zones and light baker are used in place.

| File | What |
|---|---|
| `citadel.gd`, `citadel.tscn` | the host: sky, zones, walker, prompts, pictures; and what is done at the start, step by step behind Krator's loading screen (`LOAD_STEPS`: a new zone goes into `ORDER` and into two of its lines, or the plan test fails) |
| `cd_plan.gd`, `cd_water.gd`, `cd_song.gd` | the plan, the water and the words as data, each with its audit |
| `cd_kit.gd`, `cd_parts.gd`, `cd_mats.gd`, `cd_zone.gd` | arches, domes, nets of ribs, muqarnas, columns; pieces; materials; a zone |
| `cd_plants.gd`, `cd_flow.gd` | planting by `KLPlantLib`; three trees the library has not, drawn here: the cypress of the old gardens, the willow by the water (its whips: `tools/make_willow.py`), and the plane tree (its leaves: `tools/make_plane.py`); the drawn water |
| `cd_z_*.gd` | one builder a zone; the eight rooms round the Still Water have a file each, `cd_wheel_*.gd` |
| `cd_life.gd`, `tools/make_wings.py` | what lives in the grounds: carp, butterflies where they have flowers, swallows, the two storks of the Keeper's day book; a swarm is one MultiMesh, and its going about is in its shader (off with `--fx-off=cd_life`) |
| `cd_cats.gd`, `tools/make_cat.py`, `shaders/cd_cat.gdshader` | the cats: the fauna's own one (`kits/fauna/models/cat.json`) given bones, and bent once and for all into what a cat does in a palace (rolled up, half rolled up, stretched on its side, on its paws, sitting); six coats out of its one picture, shut eyes for whoever sleeps, and those breathe |
| `cd_traces.gd` | what people leave lying about: seven things that keep places on the numbered stones, a game of hopping in chalk on the great court (and three children from the town at it every morning), felt overshoes by the still water, the mason's ladder and his bucket set fast under the gap in the painted passage, a pair of spectacles |
| `shaders/cd_page.gdshader`, `tools/make_fine.py` (`sg_lines`, `pi_leaf`) | every written paper in the house: lines out of the Song in Xanadui letters, a book of names with its counts in squares of three by three dots, a form with a seal; and the two illuminated leaves of the library's great book, with the owner's own picture of the caves of ice in it |
| `cd_sim_plan.gd`, `cd_sim_layer.gd` | the week as data; the household that lives it (no picture needed: tests run it bare) |
| `cd_relief.gd`, `tools/relief.gd`, `tools/make_relief.py`, `shaders/cd_relief.gdshader` | the stairs' carvings: the residents themselves, measured from the side (how far each point lies from the eye), with the beasts of `kits/fauna/models`, pressed flat as a mason does it (the outline deep, the folds shallow), and drawn as painted stone that the rain has been at |
| `cd_folk.gd`, `cd_folk_looks.gd`, `cd_people.gd`, `cd_talk.gd` | the figures, who wears what, the household drawn as the sim has it, what they say. `data/folk/` is made by `tools/make_folk.py` and `tools/folk_hands.py` from the bodies of `core/charactermodels` (read only), posed in `shaders/cd_folk.gdshader`; looked at with `tools/folk.gd`. Children are a body of their own (`make_folk.py children`: a larger head, a short lower face, nothing painted on it), not small grown-ups. The house has seven lent faces for its people; what makes three hundred of them is that everybody has bones of their own (jaw, cheeks, nose, mouth, brow, eyes), moved in the shader (`bones`). A new cut is tried with `--heads` or `--some=<garments>` in seconds; then all of it, `--dress`, seven minutes |
| `cd_sim_chair.gd`, `data/chair.json`, `tools/chair_ways.gd` | the Sultan carried; the ways of his chair; how they are found, after `data/walk.json` and whenever a floor, a door or a piece of furniture on them has changed |
| `data/walk.json` | the ways, places, seats and beds: `tools/walk_raw.gd` floods the real floors, `tools/places.py` names the places, `tools/make_walk.py` joins them; `tools/drawn.gd`, `tools/tops.py` and `tools/map.py` draw it from above |
| `cd_things.gd` | what can be used, read, opened, taken and spoken to |
| `tools/floors.gd`, `tests/citadel_walk_test.gd` | a visitor's body driven through every room, to every thing and along every edge |
| `tools/make_lamps.py`, `tools/make_borders.py`, `tools/make_body.py` | pictures drawn by code into `data/art/`: the enamel of the mosque lamps and a blue-and-white jar; borders of glazed tile that frame every tiled dado (`cd_rooms.gd framed`, off with `--fx-off=cd_framed`); the physicians' picture |
| `tools/weigh.gd` | what a zone draws, piece by piece, the dearest first. Parts of more than 240 triangles get simpler versions for the distance (`cd_kit.gd`, off with `--fx-off=cd_lod`) |
| `tools/sight.py` | which doors open on something that is not drawn from where one stands; a door with leaves counts as shut (`--open`: as open). None, 2026-12-28 |
| `tools/gi_gaps.gd`, `tools/shades.gd`, `tools/inside_out.gd` | seams between the light boxes, sun-blockers, faces turned the wrong way. (Godot 4.7.2 lights a mesh with two VoxelGI boxes and no more, the first two it was found in: `citadel.gd _own_light_first` sees to it that a room's own box is one of them, and the other of its own zone if there is one; off with `--fx-off=cd_first`) |
| `tools/gi_second.gd` | into whose rooms a zone's light box reaches: only the shaft over the Still Water, round which the Sultan's rooms are built. (`cd_zone.gd _meet` lets the boxes of two rooms meet in the doorway between them, and stops where one would reach out into a court or a garden: a sunlit wall inside a room's box turns black in the shade) |
| `tools/dump_plan.gd`, `tools/draw_plan.py` | the two sheets of the plan, with every room and every way between them (`plans/site-above.png`, `plans/site-below.png`) |
| `tools/needs.py` | which of the shared pictures in Git LFS the citadel draws with (343 sets), which are still pointers in this checkout, and the command that fetches them |
| `tools/draw_section.py` | the citadel cut open on its axis over its ground floor, and its roofs and gardens from above, both by the scene's own camera (`plans/section.jpg`; the second is not drawn yet); and the same from above with the town, small, as the map one carries (`map`) |
| `tools/look_round.gd` | stands an eye wherever a visitor can stand and finds what shows them its back: a wall seen from behind, a stair without an underside, a hole (`krator/look_audit.gd` does the looking) |
| `tools/bad_points.gd` | points of a mesh without a normal or a tangent, or with both along one line: a pixel that comes out of them has no colour, and the glow makes a white ball of it |
| `cd_doors.gd`, `tools/make_lacquer.py` | a door in every doorway that has a frame for one: 103, seven of them nobody sees. Each wears on this side the colour of the room behind it, painted with a plant or inlaid; they open by `[E]`, by walking at them, and before whoever lives here, stand open by day where many go, and what lies behind a shut one is not drawn (off with `--fx-off=cd_doors`) |
| `cd_bay.gd` | the window over the black water: the bay of the state bedroom on the palace's axis, five arches on seven steps of beams, with the only seat the Sultan has worn out |
| `cd_gate_names.gd` | the book of names: a slot in the gate two storeys high, where people are written, loads are notched on split sticks and children are counted as knots in a cord |
| `cd_court_company.gd` | the gate company: eight cloaks round a fire, and over it a roof of sixteen trunks that hold up nothing but one another |
| `cd_envoys_hearth.gd` | the kitchen of the six envoys: a chimney with a table in it |
| `cd_envoys_pass.gd`, `cd_envoys_clay.gd`, `cd_envoys_voth.gd` | the Envoys' house: the wall of horns; the room with the combed ceiling; the eclipse |
| `cd_court_keeper.gd` | the Keeper of Waters: her round room, and the shaft in its floor (`cd_z_sea.gd shaft` draws it on from below) |
| `cd_scullery.gd` | where the plates are washed, and where they go when they break |
| `cd_temple_works.gd` | what the temple's two wheels do besides turning the Song: flour, butter, breath, and the block press |
| `cd_temple_cells.gd` | the monks' eight cells: one room eight times, and eight people |
| `cd_beast.gd`, `tools/make_glyptodont.py`, `shaders/cd_pachy.gdshader`, `cd_foam`, `cd_film` | the stable's beasts, what is hide of them: heads and feet cut by code, lather, spilt water. `Beast.lay` puts any baked part of `data/art/*.bin` into a kit |
| `cd_vizier_seven.gd` | the Grand Vizier's small audience: seven doorways and the benches that sink towards the paper |
| `cd_cups_valets.gd`, `cd_cups_given.gd`, `cd_thrones.gd`, `tools/make_carved.py` | the room of the six who dress and carry him; the room of what was given; its sixteen thrones, and what of them is carved out of one piece |
| `cd_sultan_ante.gd`, `cd_sultan_bath.gd` | the room of five windows and one candle; the bath in the wave |
| `cd_council.gd`, `tools/make_realm.py`, `cd_library.gd` | the council's eight chairs and the giant over its table; the country in stone, out of `data/xanadu-sphere`; what is done in the library |
| `cd_wheel_maps.gd`, `tools/dump_round.gd`, `tools/make_round.py`, `shaders/cd_round.gdshader` | the Wheel House's room of maps: the country round the house measured from its highest roof, out of `data/xanadu-sphere` and the lake's own depths, and painted on four walls in lines of height; the painter's drawing of it on the table |
| `cd_silver.gd`, `cd_mulberry.gd`, `cd_tile_hall.gd`, `cd_ushers.gd` | the waiting wing's own: the shoal of spoons, the stair in the tree, the carpet with the stream, the robes that are lent and the bedding of the house |
| `cd_evening.gd`, `tools/sitters.gd`, `tools/make_evening.py`, `shaders/cd_evening*`, `cd_waiters` | the painted evening on the Talar's wall. Its people are the citadel's own: `sitters.gd` draws residents from behind on nothing, `make_evening.py` turns them into painted ones and sets who stands where |
| `cd_lake_porch.gd`, `shaders/cd_keel*.gdshader`, `cd_web.gdshaderinc` | the water over the porch at the foot of the way up, the boats on it, and the net of light that comes down through it: every point of the wall looks back up to the sun, through the water and between the hulls |
| `cd_twin.gd` | a ceiling or a water that shows the room once more, upside down, and a looking glass one can stand before: a second camera under it, over it, or behind it (`pool`, `lid`, `glass`) |
| `tools/plants.gd` | every plant in a plot of its own with its name under it, twenty to a sheet: a leaf card cut in the wrong places, a grey picture nobody dyed, a mountain cushion passing for blossom; or one tree by itself (`one:<key>`) |
| `tools/leaves_in.gd` | whether a plant that stands out of doors has a leaf in a room (the wall hides it from outside, and nobody looks in every corner) |
| `cd_andenes.gd`, `shaders/cd_anden.gdshader` | the terraced hill as data (`lay`: where every wall's head runs, where the rock has stayed, where there is room for a stair) and as it is drawn: walls, crags, flights of steps, the city's water, what grows there, and bodies for all of it. `under(x, z)` says what the ground does beneath, `top(x, z)` what a foot stands on |
| `cd_white.gd` | the White Water: the slab, the planters beside it, the pool at its head and the drum at its foot. `at(z)` says how high the slab lies |
| `cd_quarters.gd` | the town's gardens as data (`GARDENS`, `PLANTING`) and as they are drawn: walls, gates, basins, rills, beds, the canal on the axis, the lotus and the still pool. `amiss(x, z)` says whether one may stand there |
| `cd_baradari.gd`, `tools/make_amber.py` | the two houses of twelve doors; the roof whose glazes are exchanged |
| `cd_squares.gd`, `shaders/cd_vats.gdshader`, `cd_gourd.gdshader` | the dyers' green with its stained lime; the square under the plane tree |
| `cd_lanes.gd` | who is about in the town, and the net of its ways: streets, squares, garden walks and the gardeners' stair in one graph |
| `cd_guide.gd`, `data/places.json` | the map and the list of places in the panel, when the citadel stands alone: every room by its name. The list is kept by hand; the plan test sees to it that no room is missing, the walk test that a body can stand on every place |
| `cd_joiner.gd` | the joiner's shop: twenty-two of the catalogue's plain pieces (stools, benches, desks, tables, a bed, racks, instruments, a water clock, scales, a wall of tools, a tea copper, a hearth) made here instead, on the same footprint and with their tops at the same height; `cd_zone.gd prop()` asks it first. Five kinds of stool by house, two dyes a house, in the Wheel House the Order's own |
| `cd_cabinet.gd`, `tools/make_chart.py` | the cabinet-maker's shop: twenty more of the catalogue's pieces, the ones that are looked at rather than used (the great divan, a dais to lie on, cots, the seat that is kept for the Sultan, a show case, a wall of flask niches, a herb bench, racks for arms, bows and rolls, the tables for maps, for blanks and for nard), on the same footprints; asked right after the joiner. The chart on the map tables is drawn in ink from the scale model's own rivers, lakes and towns |
| `cd_steps.gd` | the Seven Waters: the stair up from the town, seven storeys alike but for their colour. Its levels and its way are functions (`y(n)`, `z0(n)`, `way(sides)`), which the seam's test walks by; the standalone scene's hill (`cd_z_land.gd`) and the open world's (`cd_z_road.gd`) both call it |
| `cd_alph.gd`, `tools/make_mural.py` with `mural_*.py`, `shaders/cd_alph*.gdshader`, `cd_dusk.gdshader` | the painted river of the Long Passage: what stands where along it, as data; the 71 figures it is made of, drawn by code into one sheet; the wall, the figures and the tiles that darken by lot |
| `cd_audio.gd`, `tools/make_sound.py` with `snd_*.py`, `data/sound/` | what one hears (below, "The sound"): 183 short sounds made by code, none recorded, and the part that says which of them reach one's ear, from where and through what (off with `--fx-off=cd_sound`) |
| `tools/listen.gd`, `tools/snd_see.py` | stands somewhere at an hour and records what the building plays there; draws a sound as a picture |
| `cd_specks.gd` | the last net for such pixels: a compute pass before the glow that gives a pixel without a colour the mean of its neighbours. They also come out of sound meshes, where MSAA works out a sliver seen edge on beyond its own edge (off with `--fx-off=cd_specks`) |
| `tools/hidden.py` | where the ground between the houses lies over a floor (`cd_ground.gd LOW` lets it down there) |
| `tools/poke.py` | what one zone draws inside the rooms of another: a vault that comes up through the floor over it is not seen while one looks at its own zone alone |
| `cd_place.gd`, `cd_mount.gd`, `cd_mounted.gd`, `cd_lent.gd`, `cd_z_road.gd` | the citadel in the open world (section 2): what gives way, its coming and going, the host there, the eye lent and given back, the land as far as it is ours |
| `tools/make_mount.py`, `tools/stand_in_world.gd` | the lowest floors, measured; a stand-in for the open world, for the test of the seam and for pictures |

Order: data and audits; kit; two zones end to end (the brightest, the Hall, and the darkest, the Sunless Sea); the rest by the way in; people; tests and drawings; a fresh critic; the second draft.

**Four things that work in every room, each with its switch.** The flames' light is drawn two fifths of the way to white, as an eye does it that has been indoors a while (`cd_zone.gd used_to`;
`--fx-off=cd_used`). A lamp's shadows are kept as long as nothing in its light stirs, and a cloth in a draught stirs all day: so whatever a shader moves throws its shadow by a twin that hangs still
(`_still_twins`; `cd_still`; with the simpler versions of far things, `cd_lod`, the octagon of the Wheel House takes 3,624 draw calls and 5.0 million triangles instead of 5,428 and 17.0, one view, both ways, 2026-12-28). A polished floor is laid in slabs, each out of another place in the block, turned, not quite level, with dust in the joints (`cd_rooms.gd sawn`,
`shaders/cd_slabs.gdshader`; `cd_slabs`). And whatever stands, stands on its own shadow: most lamps throw none (a shadow costs a drawing of the room), so a chair or a basket under them seems to float; `cd_contact.gd`
reads every solid body of a zone and lays a soft dark patch round its foot, on the floor it stands on, and under everybody near by as they go (`cd_people.gd _feet`; `cd_contact`). A thing without a body gets none: give
it one. The patches of a zone are one sheet, each cut to the top it lies on (else a table's ran on through the air and drew a dark line along the wall behind).

**What the years leave on a wall.** Limed rooms have a band, darker and smoother than the rest, at the height at which one runs a hand along a wall in the dark (`hand` in the family `lw` of `cd_mats.gd`); over
every lamp on an arm there is soot (`cd_sets.gd arm`); and three walls are nothing but what people did to them: the scullery's broken plates, the printers' brushes in the temple, the gate company's cry *(p)*.

### The sound (2026-12-28; *proposed*)

Nothing here is recorded. `tools/make_sound.py` makes each sound from noise, tones and struck bars; `cd_audio.gd` decides sixty times in ten seconds what one hears. Its rules:

- **What runs, falls, burns or turns is heard from where it stands.** The water says so itself when it is drawn (`cd_flow.gd _tell`, `cd_zone.gd hears`), a fire by the size of its embers, a tree or a
  flower bed by the birds in it, a floor by what one treads on. So a new fountain sounds without anyone writing it down, and a fountain that does not stand is silent.
- **A sound comes by the way a person would.** From room to room it loses by its distance, by the size and hardness of every room it crosses, and by every shut leaf (`_walk`); in the court it
  loses by distance alone; over a garden wall or up from below an edge, by the wall (`_between`). What is behind a door is heard at the door, and dully. The kitchen's din comes up the hoist.
- **A room answers as its size and its stuffs make it** (`_echo`, Sabine's sum over the plan's own rooms): the Hall of the Decree 5.4 seconds, the Dome 8.4, the felt tent half a second.
- **People are heard at their work**: hammer, press, broom, chopping, dough, pen, beaten rugs, the pupils of the music school one after the other, the monks at five in the morning and again at dusk; a
  crowd is a murmur as loud as it has talkers. One's own feet and theirs sound on stone, wood, carpet, gravel, grass or in water.
- **The hours are struck by whoever strikes them**: the gate's horns at six and eighteen, the Talar's gong at noon, the company's drum every other hour, the bell of the yard for a load, two small
  bells late at night that answer each other over a court (`HOURS`). The usher knocks three times between two petitions (`WHILES`).
- **The music is the Song.** Every line of the Decree has a phrase, one note to a syllable, by its own metre, in one of five tunings; the dulcimer goes through it line by line in the evening, and stops
  where one is not listening. The birds sing by the hour, each where it would live. At night the temple's bellows breathe, as its note says.

All of it was checked by measuring and by looking at its spectra, not by ear: how it sounds is for the owner to judge.

## 11. Open to the owner

1. The Song as the site plan (section 1), and every *(p)*.
2. Bare walls between the strong rooms (section 3, row 8).
3. The minarets of the older court temple go.
4. The Dome turns 45 degrees and moves 2 m.
