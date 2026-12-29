# Longsong, the monastery of the History Monks: the new house

Owner's request, 2026-12-28: revamp the interior of Longsong to the standard of the Xanadu palace. A proper grand entry for
visitors; pillars further apart; a logical progression, so that novices and visitors stay out of what matters to the Order's
operations or holds its secrets; every area marked today kept; the sim carried over (the house lives by its monks' labour and the
hamlets' tax); the hamlets redesigned, each with one landmark, spread more widely; the Alt / Ctrl / E interface of the Fulcrum and
the palace; a week with a martial demonstration on Vensḍē (Wednesday) and a day of meditation on Tarsḍē (Thursday); pilgrims,
dignitaries, operatives; the quarterly Gifts; no hungry monks; things to use everywhere; a library worth reading.

**The work was paused on 2026-12-29: what is finished, what is not, and how to take it up again is in `wip/README.md`.**

This file is the design. What is built and how it is run is in `README.md`; what was learned is in `NOTES.md`. The plan as data,
with its audit, is `ls_plan.gd`: where this file and the data differ, the data is right. Lore made for this build and not yet the
owner's is marked *proposed*.

---------------------------------------------------------------------------------------------------------------------------------

## 1. The building in one sentence

**The house is an hourglass.** The Order's sign is an eight-spoked wheel round an hourglass, and the building is that sign: a wheel
of eight in plan, an hourglass in section.

- **The upper glass** is the Great Assembly Hall: a brick drum 34 m across under a tall cone with the parabola's line (the Order
  builds no domes), open at the crown. A glass of sand hangs in the opening and lets a thread fall, five grams a second, through 26
  metres of air into a well-head in the middle of the floor. Over the glass stands **the sun-turner**, a brass mirror on clockwork
  that follows the sun and sends it straight down along the thread: the one light of the hall, of the neck, and of the star below.
- **The neck** is the shaft under the well-head: 68 metres of it, with two stairs wound round each other and round the falling sand,
  one for going down and one for coming up. The archives hang on it, ring under ring.
- **The lower glass** is the Procrastinator's cavern, on the same axis, 26 m in radius, 34 m high. Time is slow there, so the sand
  is slow there: the thread that was too thin to see at the top arrives as a standing pillar of grains, hardly moving.

Visitors see sand go into the floor. Nobody hides it and nobody explains it. At the very end one stands at the foot of the pillar,
looks up a hundred metres, and there is the same hole, as big as a star.

**The movement in one line:** *everybody climbs; those who are trusted are let down.*

**The sun over the house** (`krator/sky_model.gd`, at the seat): 62 degrees south, so the noon sun is never high: 28 degrees at the
equinox, 51 in midsummer, 5 in midwinter, always due north. For ten weeks round each equinox the Giant stands in front of it from
about ten to ten until ten to twelve: **the Dark**. The game begins on the spring equinox, a Manḍē. So on a visitor's first morning
the sun goes out at ten to ten; the house lights its lamps and goes on (*in the Dark one may finish a thing; one does not begin it*);
it comes back ten minutes before noon; and at noon, on that day and one other in the year, the disc that comes in at the round window
over the gallery's north door has crept along the brass line in the Assembly's floor as far as the well-head, and falls in.

**Five grams a second is 432 kilograms a day.** Every night at the twenty-third hour the youngest keepers carry the day up again on
their backs, by the up-stair, and pour it in at the crown: *the putting back*. In the sim it is a good with a weight and a carrier.

### The spine of the story: eight customs, eight reasons

The drum has eight doors, to the eight houses of the monastery. The cavern has eight niches, under the same eight points of the
compass, holding what the register calls LS-001 to LS-008. **Each house above was founded to answer what lies below it, and has
forgotten.** Upstairs one meets a harmless custom; downstairs its reason. All eight reasons are the procedures already written in
the vault's register (`settlements/longsong/src/40-ls-plan.js`, P.SEALED); the customs are *proposed*.

| Door | House above | The custom one meets | Below | The reason |
|---|---|---|---|---|
| N | Arrival | every visitor is asked what they have come to remember, and it is written down | LS-008 (left blank) | the niche is kept for somebody who has not come yet, and will come in by the gate |
| NE | the Refectory | at the bell one stops where one is; nobody rises or stands in the south door until it has done sounding | LS-001 the Hungry Hour | *do not stand in front of the seal while the bell is ringing* |
| E | the Cells | the sleepers are woken with a wooden clapper; there has never been a bell in this wing | LS-002 the Bell That Rings Backward | *no bell is rung within the hall* |
| SE | the Restoration Halls | waste paper is buried, with a short form of words; it is not put in the stove, however cold it is | LS-003 the Unfinished Fire | *no paper, no book*; the ash under it is the colour of old paper |
| S | the Red Palace | one does not look at the Abbot for longer than a breath; the Order's blue is used in glass and nowhere else | LS-006 the Second Sun | *the keepers wear the blue glass; no one looks at it for longer than one breath* |
| SW | the Catalogue | a reading slip has three lines: name, book, last night's dream | LS-004 the Moth of Many Eyes | those who have dreamed of it describe it accurately |
| W | the School | every basin is wiped dry at dusk; a novice's first lesson is to watch one drop for an hour | LS-005 the Falling Drop | *the basin is kept dry* |
| NW | the Garden and the Debate Court | a door is open or it is shut; whoever passes one left ajar closes it; so is a proposition | LS-007 the Smiling Door | a door a finger's width ajar, with something pushing |

And one number that does not come out: **every night the day weighs a little less than it should.** The sand has eight channels at
the foot of the pillar, one to a niche; seven give back what they are given. The weigh-house book shows it to whoever reads down the
column. The abacus that counts what is missing (LS-014, on the open shelves) agrees with the book. Nobody says so. *Proposed.*

---------------------------------------------------------------------------------------------------------------------------------

## 2. The progression: rings of trust

The wheel is also the clearance. Walking the Round from the north door, every second pair of doors asks more of you; so does every
storey up, and every landing down.

| Ring | Who | Where |
|---|---|---|
| 0 | anybody | the gate, the ward, the market, the hostel, the drill ground on Vensḍē |
| 1 | guests | the Asking (Lower Gate), the Hall of Forty, the Debate Court, the Reading Room, Testimony, Welcome and the guest rooms, the Founders and the Lamp Hall, the north arc of the Round, the Assembly by day, the Garden of Days, the Refectory's guest table |
| 2 | novices | the Cells, the School, the Dojo, the Refectory, the kitchens |
| 3 | monks | the Restoration Halls, the Catalogue, Stacks I and II (by slip), the Hall of Stillness |
| 4 | elders, operatives | the Red Palace: the Lost House, the Chronicle, the Council, the Treasury, the elders' corridor, the Abbot, the Hours; Stack III; behind Brother Silence's door, the radio and the map |
| 5 | keepers | Stack IV, the Neck below it, the Keepers' Round, the lower glass; the Closed Ward |

Each threshold is a person, a door and a small rite; none is a wall with a sign.

1. **The Asking.** The porter writes down what you have come to remember.
2. **The first rope** across the Round, at the north-east and north-west: saffron, with a bell on it. A novice unhooks it for whoever
   is expected.
3. **The second rope**, at the south-east and south-west: one shows both hands. Ink is all right. Butter is not.
4. **The Red Door.** One leaves one's shoes, and says one thing one has been wrong about.
5. **The Keepers' Door** in the Catalogue. One does not go down; the book comes up. A monk with a slip goes down two floors, and
   finds a grille.
6. **The Warden's Gate** on the stair, at the foot of the stacks. One leaves one's watch. There is a wall of them, all going.
7. **Brother Silence's door**, in the elders' corridor. The card says he has been under a vow for sixty-one years. His bowl goes in
   full and comes out empty, and the kitchen's list has him down for eight portions. He is a radio.
8. **The Abbot's antechamber.** One waits. That is the whole of it.

**How the player is let in: three keys that are not keys.**
- **By deeds**: sign the Register; testify truthfully; hold a proposition in the Debate Court; carry a message; be asked.
- **By the broom.** It stands in a cupboard by the Lower Gate. *Nobody is to hinder whoever is sweeping* is the only rule of the
  house that nobody remembers making (Lu-Tze's joke; `LORE.md` 6.24 has their report on the Two Snouts).
- **By the day.** At the twenty-third hour whoever has a pack of the day on their back is let through every door from the wheel to
  the crown. It is the one way to see the whole section in one walk, and it weighs twenty-four kilograms.

Backstage there are the servants' stair (kitchen, tithe barn, laundry, linen room, Red pantry: the broom's own country), the sand
hoist, the Abbot's private stair, and the operatives' stair from the radio room down to the laundry, which opens only from the
inside: loops, so that nothing is walked back through twice.

---------------------------------------------------------------------------------------------------------------------------------

## 3. The way in: tighten, let go, turn

1. **The bridge and the Great Gate** (y -7.5): five arches over the mere, and two white towers with a parabolic vault between them. From the
   far end of the bridge the crown of the house stands exactly in the gap; ten steps on it sinks behind the gate; coming out of the
   passage it is all there at once, and upside down in the pool. Over the gate, outside: what one has come to remember. Inside: what one
   is taking away.
2. **The avenue and the ward**: one long pool as wide as a street and level with its paving (one may walk in it, two fingers deep), 48
   pears, lawns, and the ward behind white walls to both sides. **One follows the water up**: out of a cistern at the end of the terrace,
   down the wall of the Great Stair with a cup at every turn, through the forecourt, down the middle of the broad steps, into the pool,
   under the gate and into the mere. One goes in by the left and out by the right, and has the water at the right hand both ways.
3. **The Great Stair** (0 to 31 m): three long runs across the white wall, wide shallow steps a laden mule can take (192 of them), so the
   walk turns first up the valley, then down it; a landing at each turn with water and a seat. The valley opens as one climbs. At its
   foot the two yards where the house takes in (east) and gives out (west), and the drill ground. At its head the front door between two
   towers, the Great Gate's younger sisters.
4. **The Asking**: a passage 4.8 m wide, 12 m long and 4.2 m high through a wall one could live in. Dark. One lamp, one desk, one
   question. This is the tightening.
5. **The Hall of Forty**: 52 x 30 m and 17 m high, full of sun from over one's shoulder. *Forty pillars, standing in eight*: eight
   great bundles of five shafts leaning round one axis, tied at the waist with a rope of brass: each is an hourglass. They stand 13 and
   18 m apart on centre, so 10 m and more is clear between them and one sees across. (There used to be forty, evenly spaced. Visitors
   got lost. The house's own note says what it cost to gather them, and that the roof was never told: the beams still end in forty
   capitals over nothing, the floor still has forty round stones, and at dusk a novice sets a lamp on each: four go on the lowest step,
   for the four that are under the stair.) Everything in the room stands on the old forty's lines: eight beams, seven windows between
   them, the doors in the bays, each bundle in the middle of four that were. Eight doors: to ask (Debate, Reading Room), to give (Welcome, Testimony), to honour (Founders, Lamps), in, and on.
6. **The White Stair** rises out of the hall's floor between the last two bundles, 9 m, narrowing a little as it goes, and at its
   head, in the dark, is a bright upright line that turns out to be falling.
7. **The Assembly.** Where the axis of the whole house, 290 m long, stands on end.

What the rooms hold as built, and the numbers every note must agree on, are in `NOTES.md`.

**Columns, from here on.** No clear span between columns in a public room under 6 m, none in a great room under 9 m; the audit checks it.

---------------------------------------------------------------------------------------------------------------------------------

## 4. The rooms

Frame: metres in the old page frame (x east and up-valley, z south and uphill, y from the ward), so the site, the valley and the old
data fit. Axis of the hourglass: x 0, z 92. Levels: ward 0; **arrival 31**; **the wheel 40**; terraces 49; council 58; Abbot 67;
hours 76. Down: stacks 31, 22, 13, 4; gate -5; Keepers' Round -14; cavern -28 to -62.

One image, one light, one thing to do for every zone. (Grammars kept apart: the great room for all; the cell for one; the long room;
kitchen and yard; treasury; the way down.)

| Zone | Rooms | The image | The light | To do |
|---|---|---|---|---|
| `front` | gate, avenue, ward, Great Stair, terrace, the façades, roofs | the house over its own reflection | the north sun | walk up; turn round |
| `asking` | the passage, the porter's room, the arms room, the broom cupboard | one lamp on one open book | the lamp, and a slot of day behind | sign the Register |
| `hall` | the Hall of Forty, the White Stair | eight trees of five, and sun between them | a great lattice window over the gate | cross it |
| `chapels` | the Founders (nine chortens), the low way under the stair, the Lamp Hall | nine white forms, the ninth unfinished; a thousand flames | butter lamps only | light one; count |
| `debate` | the Debate Court, its arcades and gallery | two chalked circles, OPEN and SHUT, worn into the stone | the sky | take a side |
| `readers` | the Reading Room of the Order's own archives, as far as it is willing to be read; the Answers | a grey room lit by nine moons in the ceiling, a round table under each | glass discs in the garden over it | read; ask for more |
| `testimony` | Testimony (seen, said, inferred), the Secretary | three desks in three pools of light in a dark room | three lamps | testify |
| `welcome` | the Hall of Welcome, the gift room, the moss court, six guest rooms, guests' bath | gifts from everywhere, each with its card | north windows; the moss court | read the cards; stay the night |
| `assembly` | the Assembly, the gallery, the crown | a bright thread in a great dark drum | the sun-turner's beam; at noon the disc on the brass line | sit; ring; pour |
| `round` | the Round, its eight doors and two ropes | a street bent into a circle, 108 wheels turning | eight wells of daylight, one at each door | turn the wheels |
| `table` | the lavabo, the Refectory | eight tables, 320 bowls, one voice reading | tall north windows; steam | take a bowl; stop at the bell |
| `kitchen` | the round kitchen (eight hearths), bakery, scullery | a small Assembly with fires in it | the fires and the smoke hole | cook; be given something |
| `cells` | the Sleeping House: three tiers of cells on a long court; the baths | a lit lamp over every door that is awake | a ridge of sky; the lamps | read a life from a room |
| `school` | the Hall of Forms, lecture rooms, study rooms, the Room of Slow Water, the small hall | one drop forming over a dry basin | a slot on the drop | wait for it |
| `garden` | the Garden of Days, its cloister | raked sand, with nine glass moons in it | the sky | rake |
| `dojo` | the Floor, the arms wall, the masters' room, the terrace | a bright floor with one worn place on it | paper windows, west | spar; watch on Vensḍē |
| `closed` | the Closed Ward: a garden, a hall, ten rooms | a sunny court with one door | the sky | listen |
| `restore` | instruments and lenses, conservators, binders, seal makers, the stove | a workshop where time is a material | north rooflights | mend something |
| `catalogue` | the Catalogue, the great reading hall, the Archivist, the Keepers' Door | a hill of forty thousand drawers | a waved roof with light in its creases | look somebody up; ask for a book |
| `stacks` | Stack I the Peoples, Stack II the Ancients | shelves like the spokes of a wheel, sand falling in the hub | the neck's windows; carried lamps | read |
| `deep` | Stack III the Order's own, Stack IV the strange | the same room with fewer lamps, and chains | less of both | read what should not be here |
| `red` | the Red Vestibule, the Lost House, the Red Stair | the gate of a house nobody remembers, built three times, three ways | one lamp and the names | say what one was wrong about |
| `chronicle` | the Chronicle Hall, the Treasury of Offerings, the Council of Eleven | one long table with one scroll the length of the year on it | the north; green shades | read today; read ahead |
| `silence` | the elders' corridor, Brother Silence, the radio, the map room, the wardrobe | a cell door with a hum behind it | valves; a lit map | tune; move a marker |
| `abbot` | antechamber, study, bedchamber, the balcony | a very plain bed in a very old room | a window on the valley, a window on the Assembly | wait; talk |
| `stillness` | the Hall of Stillness, the masters' cells, the Garden of Held Water | a cherry whose petals have not finished falling | dusk, always a little late | sit until something moves |
| `hours` | the Hall of Hours, the Observatory, the Eastern Watch, the roof | forty clocks that do not agree, and a card with each | the clocks' lamps; the stars | correct one; find the new planet |
| `keepers` | the Warden's Gate, the Keepers' Round: open vault, closed vault, quiet cells, Oath Room, Sealed Library, Unmaking Room, cistern, weigh-house, the keepers' table | a wall of watches, all going | lamps that burn low and long | weigh the day |
| `glass` | the Long Stair, the Procrastinator, eight niches | a pillar of standing sand over a turning wheel | the wheel's own glyphs; eight lit niches; one star | look up |
| `tithe` | the tithe barn, the weighing floor, stores | a cathedral of grain | slots; the cart gate | weigh a sack |
| `press` | the printing hall, the smiths, the carpenters | one page printed four thousand times | the yard door | pull a print |
| `back` | the servants' stair, laundry, lamp room, linen, the works' hall | the house from behind | cheap lamps, windows on the yard | go anywhere |

### Every area marked today, and where it went

| Marked today | Now |
|---|---|
| Lower Gate, threshold desk | `asking` | 
| Hall of Pillars, Hall of Arrival | `hall`: the forty pillars in eight bundles |
| Debate Court | `debate` |
| Great Assembly Hall | `assembly` |
| Dining hall, kitchen, tea hall | `table`, `kitchen`, and six small halls (section 5) |
| Dojo, gym, drill hall | `dojo`; the drill ground stays in the ward |
| Lecture halls, study rooms, Hall of Forms, Room of Slow Water | `school` |
| Monks' cells, baths, monks' infirmary | `cells` |
| Reading rooms, Register reading room | `readers` (the owner, 2026-12-07: the White Palace's emptied library becomes the Order's own archives) |
| The Grand Library (81 desks, 36 shelves of lore) | the ward, west of the avenue, on the plot found for it (x -81.5, z -175): the owner's ruling of 2026-12-07 |
| Hall of Testimony, Secretary of the Order | `testimony` |
| Hall of Welcome, guest rooms, scholars' rooms, Diplomatic Pavilion | `welcome` |
| Zen gardens (the raked court; the Garden of Held Water) | `garden`, `stillness`, the moss court in `welcome` |
| Founders, Lamp Hall | `chapels` |
| Red Vestibule, Chapel of the Lost Monastery, kora, guardians' gallery | `red`, `round` |
| Restoration Halls, conservators, illuminators, seal makers, cold store | `restore` |
| Printing House, paper mill, smiths, carpenters, lens workshop | `press`, `restore` |
| Catalogue, Archivist, Keepers' Door, archive lobbies, reading hall | `catalogue` |
| Stacks I to IV | `stacks`, `deep` |
| Chronicle Hall, Treasury, Council | `chronicle` |
| Radio Room, Map Room, map makers | `silence` |
| Abbot's antechamber, study, bedchamber; senior monks | `abbot`, `silence` |
| Hall of Stillness, masters' cells | `stillness` |
| Hall of Hours, Observatory, Eastern Watch | `hours` |
| Deep Stair, Warden's gate, vaults, Oath Room, Sealed Library, Unmaking Room, cistern | `keepers`, `glass` |
| Procrastinator and its eight | `glass` |
| Closed Ward, specimen hall | `closed` |
| Granaries, stores, laundry, servants | `tithe`, `back` |
| The ward: gate, avenue, pools, market, tea houses, hostel, caravanserai, barracks, infirmary, Geomancers' lodge, orchards | `front`, and the valley scene as it stands |

---------------------------------------------------------------------------------------------------------------------------------

## 5. The day, the week, the quarter

**The offices** are named for what is done to the day (*proposed names*; the hours are the ones the house keeps now).

| Hour | Office | Where | Light | Sound |
|---|---|---|---|---|
| 4:30 | the clapper | the Cells | one lamp after another over the doors | wood on wood, three and three |
| 5:00 | **the Opening** | the Assembly, on 740 cushions in rings; butter tea and tsampa are carried round, so nobody begins the day empty | crown grey to gold | horns, the low voices |
| 6:30 | first work, study, debate, by the week's rota | everywhere | morning | |
| 11:30, 12:30, 13:30 | **the Table**, three sittings of 320 | the Refectory | noon | the reader; one bell |
| 9:50 to 11:50, ten weeks round each equinox | **the Dark**: the lamplighters go round a second time; two people who may not speak to each other write down the minute it begins | everywhere | lamps | the wheels, louder than usual |
| 12:00 | **the Halving**: the sun's disc crosses the brass line in the Assembly floor; its place on the line is the date | the Assembly | the disc and the thread | one gong |
| 14:30 | second work | | | |
| 16:00 | **the Hearing**: the day's testimony is read out | the Assembly | long | one voice |
| 19:00 | **the Closing**: the day's page of the Chronicle is signed | the Assembly | lamps | the horns |
| 21:00 | silence | | | |
| 23:00 | **the Putting Back** | from the lower glass to the crown | eighteen packs on eighteen backs | bare feet |

**The Table, by arithmetic.** Of about 1,270 who live here, 600 monks, 160 novices, 40 elders, 80 operatives, 8 masters of arms and
the wardens off duty (50) eat their main meal in the Refectory, with the 50 scholars at the guest table: 988 people in three sittings
of 320 and a guest table of 24, which is **78 in a hundred**. The rest eat where they work: the works' hall in the undercroft (100
seats, twice: servants, artisans), the school's small hall (80, novices' second bread), the archive pantry (24), the keepers' table
(12), the wardens' table at the gate (50), the field hall in the orchard (40), the hostel's table (60).

**The week.** (Seven days: Manḍē, Ṭyūsḍē, Vensḍē, Tarsḍē, Firaiḍē, Sa'arḍē, Sanḍē. Weekday 0 is Manḍē.)

| Day | What is different |
|---|---|
| Manḍē | the tithe: the hamlets' carts, the scales, the clerks |
| Ṭyūsḍē | the great debate; the gallery open to guests |
| **Vensḍē** | **the demonstration of arms**, 14:00 to 16:00: the drill ground if dry, the Floor if not; guests, pilgrims, valley children |
| **Tarsḍē** | **the Great Stillness**: from the Opening to the Closing the house sits, in three relays; the workshops shut, the kitchen serves cold, nobody speaks. The wheel turns. The radio does not keep Tarsḍē, because the world does not |
| Firaiḍē | audiences: dignitaries, testimony, the Council |
| Sa'arḍē | market day; pilgrims; the caravans load |
| Sanḍē | the festival of the register, its four programmes in turn |

**The quarter: the Gifts.** The Count's year is four seasons of ninety-one days, and each begins after a Double Dark. In the first
week of every season the Sultan's embassy comes up the valley: it arrives on Firaiḍē, is received on Sa'arḍē, hears the register on
Sanḍē, and leaves on Manḍē. *(Canon has one exchange a year; the owner, 2026-12-28, makes it quarterly.)*

- **The Gift of Fealty** goes out: what the house makes and nobody else can. Books, paper, silk from Dar-ling, saffron, lenses, a
  corrected calendar for the season to come.
- **The Gift of Esteem** comes in: gold leaf, silk, tea, salt, a title for somebody, and one thing the Sultan does not want in his house.
- Neither is priced. Both are weighed, by two clerks, on two scales, back to back. *Everybody knows the sum. Nobody has ever said it.*
- The donors who owe the house (Keepwell, the Singing Gjar, the Mirror Grange, the hamlets' headmen) and those who would like to be
  owed (Yuni, Skywatch, Ys, Dalab, the Izani) come in the same week, because that is when the Order is polite.

In the sim: goods with weights, carried in to the Treasury and the barn, carried out to the caravan, on the house's own account;
they replace today's events every 36 and 48 hours. The game's first week is a Gifts week.

---------------------------------------------------------------------------------------------------------------------------------

## 6. The hamlets

Fifteen, 3,279 people (the region's own figures: twelve till, two herd, one makes paper and silk). They stood within three kilometres
of the house and in one corner of the valley; now they lie on both banks of the river, two to three kilometres from one another and
as far as nine from the house. `ls_valley.gd` is the one table: place, sign, people, dues, landmark. Every site was measured on the
valley's ground: how steep, how near to water, whether it is seen from the threshold, how high the hills stand to the north.

**One landmark each, and it is what the place is for.** Each is built from what the site has, can be used, and has one thing about it
that nobody explains. From the threshold one counts them by their smoke, and nine show their landmark too.

| Hamlet | Where | Landmark | What it does | What nobody explains |
|---|---|---|---|---|
| **Jang**, across the river | 1.3 km N, on the axis of the Great Gate | **The Nine Chains**: an iron chain bridge, 150 m over the river between two gate towers that are also the hamlet's own houses | it is the only way across, and the house's road north goes over it | in every chain one link is of wood |
| **Shingkha**, the fields | 1.7 km S, behind the house | **The Meeting Tree**: a walnut nobody could put their arms round with nineteen others, with floors and ladders in it | the valley's fifteen speakers meet in it, each on their own bough | it has sixteen boughs with a seat |
| **Serpo**, golden | 3.1 km NE | **The Golden Stair**: a grain tower of yellow plaster, 29 m, with a ramp round it five times | donkeys carry the barley up the ramp and it is tipped in at the top; it is let out at the foot | what lies at the very bottom has never been reached |
| **Shar**, east | 4.3 km E | **The Eye of the Day**: a slab of grey stone 17 m high with a hole in it, on the threshing floor | on two mornings of the year the sun comes up behind it, seen from the house's Eastern Watch; its shadow tells the threshers when to stop | it was there before the threshing floor |
| **Nub**, west | 5.0 km W | **The Hand**: the hand of something of the Ancients', open, 15 m out of a barley field, with a house in the palm | washing is dried between its fingers; it is measured every Manḍē | it closes by a finger's breadth in a generation |
| **Lho**, south | 5.9 km SSE | **The Winter Tower**: a tower of ice, 26 m, grown every winter from a pipe that brings the beck down from higher up, and nothing else | it melts until midsummer, and waters the fields when the beck does not | in its middle there is a door |
| **Tsomo**, the lake | 6.1 km N | **The Drowned House**: the spire of a white shrine, 8 m out of the greatest lake in the valley | it is whitewashed every spring from boats, as far down as an arm reaches | the lamp in its top window is lit |
| **Nyima**, the sun | 6.6 km SSW, on the floor of the gorge | **The Borrowed Sun**: a bronze mirror nine metres across on the gorge's south rim, turned by clockwork | for seventy days in winter the sun does not reach the hamlet; the mirror throws it down into the square | in summer it is turned away, and nobody will say from what |
| **Dzo-ling**, the dzo's place | 6.9 km NE | **The Tusk Gate**: two tusks of one beast, each eleven metres, over the road into the pens | the herds are counted through it | what they are from has never been found, and the second one was found first |
| **Ngonpo**, blue water | 7.5 km S, on the shoulder | **The Blue Eye**: a round spring twenty metres across, as blue as nothing else, in basins of white stone that it has made itself | it waters the terraces, and it does not freeze | the line that was let down for the bottom came up dry |
| **Drok-ri**, pasture hill | 8.3 km SE | **The Stone Herd**: forty-one pillars of soft rock with a cap of hard, like beasts lying down | the herders fold their animals between them | in fog there are more |
| **Dongkar**, the white house | 8.3 km SW, on the gorge's rim | **The One Without a Face**: a seated figure 41 m high hewn out of the white cliff, with the scaffold still before it | the hamlet are masons: the house's lime and white stone come from here | the face has been left uncut; there have been eleven drawings |
| **Ribo**, the mountain | 8.9 km W, at the mountain's foot | **The Golden Rock**: a boulder nine metres high, gilded, at the very edge of a cliff | the gold is what is left over from the grant of esteem, a leaf at a time | a thread can be drawn under it, from one side to the other |
| **Chumig**, the spring | 9.0 km SW, at the gorge's head | **The Water Organ**: fifteen spouts in a wall, each into a stone jar of its own size | they are tuned; with a board before each one can play | everybody who has learned it learned the same tune, and it stops in the middle |
| **Dar-ling**, the flags' place | 9.3 km NW, between two lakes | **The Thousand Masts**: a wood of flag masts on the flat, in the river wind; round them the frames with wet paper drying | they were set up to see where the wind goes | the flags on the oldest stand out toward the house, whichever way it blows |

**The dues.** Grain: two sevenths of the harvest from the twelve; dairy: five eighths from the two herders'; paper and silk: nine
tenths from Dar-ling, which is paid for in grain, salt, tea and tools. They come in on Manḍē, the farthest first; their signs stand
over the barn's door in that order, and over the bins. What goes back with the carts: salt, tea, mended tools, prints, seed, a healer's
or a teacher's day.

**No killing and no strong drink** (Rulings #64 and #71): no butcher, no brewhouse; at Tsomo nobody fishes (reeds, lotus root, water
chestnuts, and ice in winter). Today's `ov_village.gd` can still put a butcher and a brewhouse into a hamlet; the new one may not.

**How they are laid out**: the fifteen differ in plan as much as in their landmark, because the landmark decides it: Jang is a street
that ends in a bridge; Shingkha a ring round a tree; Serpo a spiral; Shar a half circle open to the east; Nub steps up an arm; Lho two
rows with a channel between; Tsomo a quay; Nyima a square as large as the mirror's light; Dzo-ling pens with houses in their walls;
Ngonpo terraces under the basins; Drok-ri tents and dry-stone folds among the pillars; Dongkar the giant's lap, knees and feet; Ribo a
stair street that ends at the rock; Chumig both sides of one long trough; Dar-ling a clearing in a wood of masts.

## 7. How it is made

- **Godot only**, on the Sanctum's host through the seams of the Black Ninth's branch: `godot/longsong.tscn`, `longsong.gd`,
  `godot/longsong/ls_*.gd`. A zone is one script `ls_z_<zone>.gd` with `build(z)`. World frame = the old page frame; every zone's
  frame is unturned, so north is always -z and the sun is always where it should be.
- **The plan is data first** (`ls_plan.gd`): audited headless for overlaps, heights, reach, the ring of trust (no way for a guest into
  a ring that is not theirs except through a named threshold), column spans, and every marked area above.
- **The sim is carried over, not rewritten**: `ov_monastery_sim.gd` and `ov_monastery_econ.gd` read one data file; the new plan writes
  a new one in the same format, and the week, sittings, visitors, Gifts and the sand are added.
- **Two zones first, end to end**: `hall` (the brightest) and `glass` (the darkest).

## 8. Laws of the house (for whoever builds a room)

1. Stone, lime, brick, terracotta, granite, timber, brass, gilding. No earth, no dome, no minaret, no bastion (the owner's grammar,
   `kits/qiblai/PLAN-GRAND-CHAPELS.md` section 11). Real pigments on real materials.
2. The Order's blue only in glass and mosaic; saffron only in cloth.
3. The parabola is the Order's arch. The round window is the Order's window. The circle and the eight are its numbers.
4. Nothing has a face. Guardians, founders and gods are shown by what they carried.
5. No English on a wall: the house's script on plaques; English in notes and captions only.
6. No toys, no jokes built in stone. The wit is in the text, and dry.
7. Eight hundred years of use: hollowed steps, a polished rail, the third bowl from the left mended.
8. One named source of light to a room. If a lamp has no cause, it is taken out.
9. No column in anybody's way (section 3).
10. Every door is open or shut.
