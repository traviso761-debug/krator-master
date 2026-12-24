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

- Nothing is built outside the wall line but the forebuilding on the cliff (Z -52..0, X -34..34), the outfall under it, and the last arches of
  the aqueduct (X 214..262, Z 236..400), which stand where the town has no lots.
- The drawn ground meets the town's own heights along the wall.
- Every zone builder takes a transform, a height function and nothing else from the scene. `cd_mount.gd` puts the whole at a frame; its
  test compares the seams. What the mount removes: the town's lots, props and stations inside the wall line (listed in the mount).
- The Pleasure Dome stays black and white, with gold.

## 2a. The tone (the owner, 2026-12-24)

*"This is interesting but I'd prefer to avoid it looking like a kid's show."* Said of the first draft, and right: laid beside the
owner's references it had flat bright paint, all eight colours at once, faces on things, and props that were jokes. This is a
palace of grown people: faith, money, power, sleeplessness, death. The rules that follow from it outrank every idea in section 7:

1. **Nothing has a face.** No eyes with lids, no grins, no sun that smiles. Where the palace looks like a body or an eye it does so
   at the *second* glance, by where its openings, lamps and shadows lie; by day one may miss it.
2. **No prop is a joke and none is a toy.** Nothing small is made large (flower, insect, bead, seal, towel, clock). Great size is for
   buildings, water and trees. The wit goes into the lore a visitor reads, dry, and not into the shape of things.
3. **A place has one chord:** a stone or a pigment, a metal, an accent. The eight colours of the wheel stand in order in one place,
   the Wheel House; elsewhere never as a rainbow.
4. **Colour is pigment:** clouded, worn, and dark enough for gilding to shine on it (`cd_wall.gdshader`; `cd_mats.gd HUES`). It is
   bright only where light itself is coloured, in glass and water, and in flowers.
5. **Ornament is small and close:** from the gate a wall is one colour, at arm's length it is ten thousand pieces. No bold outlines.
6. **The strange is made of** repetition carried too far, symmetry, reflection, emptiness, one lamp in a great dark, things laid out
   for a use one is not told, and light that moves.
7. **People have been here for centuries:** soot over the lamps, hollowed thresholds, streaked lime, mended cloth.

The test: could it be photographed in Isfahan, Samarkand, Lhasa, Cusco or Mysore, at an hour nobody else was there?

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
- **The queue.** A thousand people at 0.6 m are 600 m: two arms of 300 m, *twice five miles* at the court's mile of 60 m. At 45 petitions a week the
  thousandth waits 22 weeks, so nobody stands in it: places are held by stones, and are bought, sold and inherited *(p)*.
- **The Sultan** and his litter are 280 kg: 70 kg a bearer. Every door on his way is at least 2.4 m wide and has no step; the litter hoist does the rest.

## 5. The site

North at the top. The court of ceremony is the axis, pleasure and prayer lie west of it, work east, and a chasm divides the palace from the government.

```
            cliff, outfall, the Golden Way's stair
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
place-stone every 0.6 m. Both arms end at **the Swallow**, a stone funnel three metres across just inside the gate: so the first thing a visitor sees of the Song's
river is its end, turning once round and going down into the dark. The caves and the **Sunless Sea**, the cistern under the court, are what is under it. Its spill
leaves by the cliff and is the upper town's drinking water.

**Out.** What is dirty never meets what is sacred: kitchen, bath and privy water have their own drain down the Chasm's foot to a settling pit and a second mouth in the cliff. The
baths' warm water passes under the Bowl of Climates first and warms it.

## 7. The rooms and the grounds

Each: the image; the light; the colour; what it is for; the way it is done. Lines of the Song in italics.

**The way in**

- **The forebuilding and the North Gate.** Two water-white towers, open slots in them, a great prayer wheel turning in each; between them a throat of
  crimson lacquer. *Light:* low, from the wheels' shafts. *For:* the gate company, who are called the **Biwēr** after their cry (*Biwer! Biwer!*) *(p)*.
- **The Court of the Thousand.** *Five miles meandering with a mazy motion.* A court of red sandstone whose queue is a river. A thousand numbered place-stones along two
  stepped channels; parasol trees in the figure's islands; the fountain that breathes in the middle. From the loggia above the figure is seen whole: an eight-spoked wheel.
- **The stairs and the chadar.** Water comes down between you and those coming away.
- **The Talar.** Eighteen thin columns, each carved by a different village, no two alike, under a ceiling of small mirrors that catches the water's light.
- **The Hall of the Decree.** *A stately pleasure-dome decree.* A white net of ribs 24 m up; a black floor; one window, a wheel of eight coloured
  glasses 10 m across, whose picture crawls over the floor and up the throne. Three circles in the floor round the petitioner's stone (*weave a circle round him thrice*), a red
  thread wound three times on the wrist (*holy thread*) *(p)*. A brass line for noon. Behind the throne: the dock for the litter, the robing room, the silver room, the listening closet.
- **The Dome in Air**, on the Hall's roof: *I would build that dome in air.* A dome of gilt ribs with nothing between them. Each Sultan adds one rib at his accession; seventeen of thirty-two stand *(p)*.

**The Waiting** (west wing; the best rooms, because one spends the longest in them)

- **The Felt Room**: rust and madder, a stove, adobe benches one sinks into: for those who have come up from the court.
- **The Tile Room**: turquoise and cobalt, a rill, urns of blossom: for merchants.
- **The Painted Cabinet**: a green so deep the gold seems to float: for the great families.
- **The Glass Room**: an aviary cabinet of coloured panes over the garden: for envoys. By then it is an honour to be kept waiting.

**The Wheel House** (the Sultan's own). Eight rooms in eight colours round a white octagon with a black pool so still that the dome above hangs in it. Round the wheel from the north: gold
(gifts and automata: *a miracle of rare device*), saffron (maps and chronicles), green (tea), turquoise (opals), blue (dreams), violet (music and war), white (physicians, the scales), crimson (robes and arms). Above:

- **The state bedchamber**: a bed like a barge under a night-blue dome pierced for stars; the hoist; the robe rooms; the bath.
- **The room of the pair of dice** (*the milk of Paradise*): a gaming table where the loser drinks milk *(p)*.
- **The plain room.** Whitewash, a cot, a bowl, a window on the kitchen garden. Not on any plan. He sleeps here *(p)*.

**The Divan**: the council under a low black-and-green dome, eight seats, and the lattice above from which they are, or are not, being listened to. **The Library**, two storeys of cedar, its reading desk lit by a mirror.

**The Hall of the Two Horns** (feasts of state, east wing): an Andean *cholet* ballroom: stepped columns in orange, magenta, lime and sky, mirrors, galleries, coloured glass. Everyone looks well in it. **The kitchens** below: six
hearth domes, copper, white tile and soot, arches over the Chasm; hoists; the confectioner's cool room; the servants' hall, which has the best conversation in the palace.

**The Pleasure Dome.** Black, white, gold. A passage from the court; the garden and the pool all at once; the checkered **door of eight orders**; the striped **rotunda** with its black stair; the **Hall of Feasts**, 40 m square under 28 m of black and white
gores, its floor twenty-four rings that breathe cold; the great arch and the giant in it, twice (*the shadow of the dome of pleasure floated midway on the waves*). The masons hold that *pelezhā* was a stone laid black and white by turns *(p)*.
**The Caves of Ice** below: three pits of packed ice under brick cones, blue light, mist; a wind tower drives the air through them and up the floor.
**The household**: the Valide's salon in peacock and gold, the court of the consorts, the damsels' school of the dulcimer (*a damsel with a dulcimer*), the winter garden under moonglass, the princes' rooms with their painted horizon, the chamberlains' lodge. A household with its own court,
offices and politics; nothing in it is a peep-show.

**Under everything**

- **The Sunless Sea.** *Through caverns measureless to man.* Forty-five columns from forty-five older buildings standing in black water; one lamp, on the Keeper's boat; at the far end a slot of cold blue day where it falls out of the cliff. The Song says no man
  may measure it, so the Keeper of Waters is always a woman, and she will not tell the Vizier how much there is *(p)*.
- **The under-way**: the servants' tunnel, magenta and yellow, because nobody told them not to.

**The grounds**

- **The Garden of the Rills**: *gardens bright with sinuous rills, where blossomed many an incense-bearing tree.* A four-part garden in three terraces, its channels cut as snakes; braidcloud, wisteria, hazeblossom, ginkgo; censers hung in the boughs, since the Song says the trees bear them *(p)*.
- **The Night Garden** round the Dome's pool: white flowers, silver leaves, to be walked before dawn.
- **The Old Forest**: *forests ancient as the hills, enfolding sunny spots of greenery*: dawnredwood and oak, and seven round lawns. By old rule somebody must lie in each on a fine day. The Vizier has tried for years to abolish the seven posts *(p)*. In it the **temple**: a drum of a building round a wheel nine metres high.
- **The Chasm**: *that deep romantic chasm which slanted down the green hill athwart a cedarn cover.* In Xanadui *kasam* is an oath: officers are sworn on its bridge *(p)*. A siphon that sobs (*woman wailing*).
- **The Bowl of Climates**: rings of terraces going down 7 m, as at Moray: warm at the bottom, where the Rift's plants grow over the baths' pipes; Opal Valley's in the middle; Oidong's at the cool rim; strangers from further off in pots, sulking.
- **The Mingled Measure**: a kiosk at the pool's end where the fountain and the caves are heard alike. **The wind tower**: its flues sing before a storm (*ancestral voices prophesying war*).
- **Orchard and kitchen garden**, on the east bank, for use.

**The government** (east of the Chasm)

- **The Vizier's house**: grey slate, white plaster, no gold, one colour: the red ink. The **Ledger Hall**, nine hundred pigeon-holes, a counting frame as long as a boat; the study with one chair.
- **The Treasury and court mint**: a counting hall; a strongroom whose front rank of chests is full, and whose second is sand *(p)*.
- **The Chancellery of Seals**: the map table, eight seals, wax. **The Grand Bath**: warm, hot, cold, under a dome of glass stars, open to all the citadel by turns; the Sultan's pool, whose bed is a picture; the furnace behind.
- **The Envoys' House**: a room for each neighbour as the Xanadui imagine they like it. The Republic's has nothing in it but iron and right angles. The Lizardmen's has a wading pool and has never been slept in *(p)*.
- **The guard, the armoury and the glyptodont stable; the yard** with its Gate of Loads, granary, laundry, ash heap and cats.

## 8. The people and their week

About 160 are drawn and simulated by name, standing for a household of some 500. They live by the town modules (`godot/krator/sim/town/`, `KMover`), and own, carry, eat, are paid and are late.

| Day | The state | The house |
|---|---|---|
| Sanḍē | the Song sung whole at the temple; three rounds, eyes lowered | no work but kitchens and water; the household dines together at noon |
| Manḍē | **Petitions** in the Hall, ten till one | |
| Ṭyūsḍē | **the Divan**: the officers and the lattice | the laundry's great day |
| Vensḍē | **the Waters**: channels scoured, valves greased, fountains off till noon | bath day: men before noon, women after |
| Tarsḍē | **Envoys**: gifts in the gold room, dinner in the Hall of the Two Horns | |
| Firaiḍē | **Accounts**: pay, the mint, the muster; the Vizier reads the week's ledger aloud | market at the Gate of Loads |
| Sa'arḍē | **the Feast** in the Pleasure Dome, from the giant's half-light to midnight | the household's music and washing up |

Every day: fires at five; the wheels and the first verse at sunrise; the Morning Dark in its season (lamps lit, nobody strikes a bargain); noon, when the wheel of light crosses the brass line and a gong is struck; rest from two; the stream turned at sunset, the lamps; the night watch.

Offices: the Sultan and four bearers; the Grand Vizier, four officers of state and their clerks; the Valide, consorts, three princes, chamberlains, the mistress of music and her school; the Keeper of Waters and two hands; the head gardener and twelve, the Enfolded among them; the head cook, cooks, scullions, tray-bearers; laundry, lamps, wardrobe; the
abbot and monks; two physicians; the astronomer; an ambassador or three with their people; a History Monk who knows what the Song is and has been asked not to say; the Biwēr; the stable; petitioners and stone-sitters.

## 9. What one can do

`[E]` is the repo's one contract (`godot/krator/interact/`): doors, people, seats, and here valves, prayer wheels, gongs, dulcimers, lamps, the automaton, the dice, the petitioner's thread, the scales, the hoist.
**Hold Alt:** everything that can be used, read or looked at is outlined, near things strongly, far things faintly. **Hold Ctrl:** what holds things and what can be taken. The inventory is the party yard's.

*(The owner, 2026-12-24: the Alt and Ctrl interface, with what it does to the inventory, is written on the Sanctum's branch, not here. The citadel writes only what it needs to say: which things there are, what kind each is, what a container holds, what one reads. It takes the Sanctum's interface when that is pushed, through one adapter, `cd_things.gd`.)*
**The Song** is written once, in Xanadui letters, as one frieze that runs from the gate to the plain room; each place carries its own line. Whoever stops to read a line hears it as the Xanadui say it, and keeps it in a page of their own.

Things are described as somebody of the house would describe them. Nothing explains itself.

## 10. How it is built

The method is `.claude/skills/grand-interiors/`, the example `godot/sanctum/`, whose mason's kit, zones and light baker are used in place.

| File | What |
|---|---|
| `citadel.gd`, `citadel.tscn` | the host: sky, zones, walker, prompts, pictures |
| `cd_plan.gd`, `cd_water.gd`, `cd_song.gd` | the plan, the water and the words as data, each with its audit |
| `cd_kit.gd`, `cd_parts.gd`, `cd_mats.gd`, `cd_zone.gd` | arches, domes, nets of ribs, muqarnas, columns; pieces; materials; a zone |
| `cd_plants.gd`, `cd_flow.gd` | planting by `KLPlantLib`; the drawn water |
| `cd_z_*.gd` | one builder a zone |
| `cd_sim_plan.gd`, `cd_sim_layer.gd`, `cd_person.gd` | places, week, people |
| `cd_things.gd` | what can be used, read, opened and taken |
| `cd_mount.gd` | the whole at a frame in another scene |

Order: data and audits; kit; two zones end to end (the brightest, the Hall, and the darkest, the Sunless Sea); the rest by the way in; people; tests and drawings; a fresh critic; the second draft.

## 11. Open to the owner

1. The Song as the site plan (section 1), and every *(p)*.
2. Bare walls between the strong rooms (section 3, row 8).
3. The minarets of the older court temple go.
4. The Dome turns 45 degrees and moves 2 m.
