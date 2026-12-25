# The Sanctum, inside: delta log and rubric (`VISUAL-BAR.md`)

Two fresh agents have marked this building. Neither had seen the notes, the code or the other's report; both had the plan, with the order to look at every picture and write
down their impressions before they opened it. The first saw the first draft: 65 pictures, 17 drawings, 56 findings (7 that broke the place, 26 that weakened a room, 23 finishing). The second saw
the second draft, the same 65 views and 17 drawings: 41 findings (4, 23 and 14). This file is what became of them. The first one's layout findings have a table of their own in `PLAN.md` 2; how the
second draft was made is in `NOTES.md` 5.

All pictures are software-rendered (Mesa's lavapipe, 1280 x 720). None has been taken on a GPU.

## 1. Acceptance frames

| Frame | View | What it must show |
|---|---|---|
| ground level | `petitions`: eye 0, 1.62, -9.5 at 0, 6.5, -60, fov 70 | a hall as wide as a street, black and wet-looking underfoot; one burning stone; a giant on it; people as tall as its hand; and the tubes that carry what they ask for up beside it |
| vista | `roof`: eye 0, 4.02, 60.6 at 0, 10.6, 0, fov 76 (`views.json`, `61_roof_behind_the_choir`) | a garden over the clouds under a sky with another world in it; mirrors that show that sky; and the glass they throw it on |

## 2. Delta loop, first draft to second

Ranked by what each took from the picture, or from the walk.

1. ~~**The giant had no cause**~~ *(fixed: light, layout)*: a painted shadow 17 m high, and behind the stone a doll and a lamp that could never have thrown it. One
   bare arc lamp now stands at the feet of a figure as flat as a puppet, on one line with the stone, and the visitor who walks between them is on the stone as well.
2. ~~**The well had a lid**~~ *(fixed: scenery)*: the last look of the walk ended on a blank floor 60 m down. It goes to the farms' white light, 270 m, and sheaves of
   pennants, galleries, the Forum's island and its people are on the way.
3. ~~**Two rooms stood in one another, and the noon ray could not get in**~~ *(fixed: layout)*: the ray was drawn first, as `y(z)`, and three rooms were built round it. Niches are part of the
   plan as data, and the audit counts them.
4. ~~**A skull, and urns**~~ *(fixed: geometry)*: every face is one modelled face now (`sn_face.gd`): lids shut on a level ledge, a philtrum, a lamp from above. White ones on black, dark ones on pale.
5. ~~**Red, rust and glitter**~~ *(fixed: materials)*: one clean bronze, no patina scans on anything larger than a hand, relief at a quarter, highlights filtered (`sn_calm`), no lamp deeper than 2,700 K, and a
   last colour table that lets no red through (`sn_grade`). Measured (`tools/red.py`): twelve of the first draft's 65 pictures had red in them, one of
   them 4.6% of itself; the second draft's have none.
6. ~~**Brown air, and openings that were white cards**~~ *(fixed: light)*: fog cut to a half or less and lit only by lamps; each opening has a light of its own size; glazing has bars and glows with a slope, not a value.
7. ~~**420 m in one line on one level, and nobody on the first 150**~~ *(fixed: layout, sim)*: the queue begins at the road, the Undercroft lies 3 m under what is above it, the way on is shown by a door
   ajar and by whoever goes through it.
8. ~~**The Refuge was an empty white box**~~ *(fixed: dressing)*: one patient, one lamp, twelve faces at a window. It had the lowest mark of the fifteen.
9. ~~**One box of props, one kind of shop, no sign that anyone uses the place**~~ *(fixed in part: dressing)*: six shops one can tell apart, a workshop for the giant's hands, a tea room, a
   servant's cell; tracks worn by feet, mats, drains, dropped forms, a drawer left open. Still short of `VISUAL-BAR.md`'s 7 for variety: too many of the lamps are one lamp.
10. **Residents in the game's own bodies** *(open: characters)*: here the character pieces are not installed, so all 467 wear plain robes. The path that dresses them has been run with a stand-in only.

Found since by the tools the critique led to, in no picture anyone had complained of: 3,000 m2 of faces in one plane (`tools/coplanar.py`), holes in all
zones but two (`tools/holes.py`), and the parapets of a staircase built inside out since the first hour (`tools/holes.py --backs`, `tools/who.py`).
And when the same tools were turned on two rooms at a time, and on the building from outside: ten doorways where two rooms lay in one plane, a great
window whose frame stopped a hand short of its glass, cornices turned inward, and five wells that were a rim with the sea in it. And when they
looked from the corners of the rooms and no longer from the middle: four slits forty centimetres wide at the ends of the Gallery, the arcade's six
corners open behind their piers, the Long Quiet's way out without its first half metre of wall and the last corner of its ceiling, a palm, a hedge's
leaf and every second bust that were drawn only for people who stood a long way off. The last tool asked each small thing for its volume, and found
that the kit's smooth prism had been inside out from the first day: the collar of every giant, the pilgrims' packs, every basket.
And by asking why one gallery was always darker beside the Well than alone: the engine lets 32 lamps into a room's bounced light, the neighbours' among
them, and which 32 it was had hung on the way one came. Eight zones of the fifteen had been over (the kept suite with 79). Every zone names its lamps now, each carrying the
light of those it stands for, and every room was matched again by eye.
And by walking the whole of it again: a visitor who could be wedged at any upright edge in the building until they jumped (`tests/walker_corner_test.gd`).
And, last, by asking why a shuttered room had five small golden faults: the engine's allowance for shadows grows with the lamp's distance, and the sun, 150 m
away, shone through a wall 1.4 m thick. The same distance had filled every closed room behind a sunlit one with a brown haze. The sleeping suite is blue now, the
carving room black round its lamp, and what one sees of the sunlight in the air is worked out from the windows (`shaders/sn_shaft.gdshader`).
And by asking what a view costs: the drum of the Last Light drew 6,400 shadows anew in every frame, because its people's robes breathe and its dust drifts. It is
1,300 draw calls now, from 7,875, and the same picture (`tools/shadow_cost.gd`; the table is in `NOTES.md` 2).

## 2b. Delta loop, the second look

Its verdict: "It works as a building, and better still as a story ... An architect would admire the sequence and about a dozen of the rooms, and would then
find the joints." It put the Forum last, a mark below what the first critic had given it: "a hotel atrium in the evening with no sun in it". Ranked as it ranked them; one round was made
of it, and nobody has marked the building since.

| | Finding | What was done |
|---|---|---|
| A1 | The way on from the great hall cannot be found | The door beside the stone is the brightest thing at the end of its aisle, under a hood of three steps with a line of gold; the light behind it lies on the floor before it |
| A2 | The Forum has no sun | It has one now: noon falls down the middle of the well, from hoop to hoop of mirror leaves, on to the clock and its island; and five leaves of the lowest hoop hang askew, so that five patches of it lie out among the tables, each with its thin leaning column in the dust. For a while all of that was only a haze: the bounced light let the sky into a closed well, and the storeys behind were as bright as the beams. They are dim now, and the square is lit from its own sunlit stone and by the sky straight above it, which reaches the floor and the people and not the storeys, and lays a soft shadow under everybody and a shade under the ginkgos (`--fx-off=sn_noon` for the old state) |
| A3 | Reflections of lamps that are not there | A lamp nobody can see has no shine any more. In the sleeping suite the slits between the shutters are drawn, so that the cold bars in the black floor belong to something. Last found: the sky's own two lamps, ruled rectangles in the forecourt's puddles |
| A4 | Black where the architecture should be | Nine places, each with a cure of its own: a line of metal along a skirting or round a black step, light thrown back by a lit floor, one lamp more where one can see it. 54 stays the blackest picture of all, as the critic asked |
| B5 | The trick behind the screen cannot be read | The lamp's light can be seen in the dust, from the point of fire past the flat figure to the stone (`sn_throw`) |
| B6 | One storey stacked twenty-two times | On each face, once in every rank, two storeys are thrown into one behind a terrace with trees, each a storey above its neighbour's: they climb the well as a stair does. And the dress of the storeys goes from public at the foot to sealed at the top |
| B7 | The gallery built for looking down hides the square | Worse than that: no lift stopped there, and nobody could ever have had the view two drafts had been judged by. It is a storey of its own now, **the Balconies**: lit paper windows with somebody's shadow in them, curtained doors, benches; and on each of the six sides a balcony of glass stands out over the tables, with old forms to fold: a paper bird goes round the square and comes down on the clock's water. The walk test now asks of every standard picture whether one can stand where it was taken, and found five more that nobody could. One was the terrace behind the mirrors, the second of the two pictures the house is judged by: its stair had risers of 30 cm, and has fourteen of 17 now, a rail, and a stone seat along its back. Two were an arm's length past a rail, and one can lean out there now ([E], "Look down"). And the clerks' gallery, once the test was told to begin up there, had a hole beside the head of its stair |
| B8 | The Cut does not squeeze | Three frames, one inside the other, bring it down from 4.4 by 7 m to 2.2 by 3 for its last 23 m, before the ninety metres of the Throat |
| B9 | Steps of 32 cm | Ten risers of 16 in place of five |
| B10 | The roof stands in its own view | Hedges at 0.6 m, the wheel moved beside the axis |
| B11 | An empty forecourt of green boxes | A line of 84 with what they carry; tea, bread, a writer of letters; trees that are trees |
| B12 | Nothing holds up the Forum | Its beams come to rest on three stones out of the wall, each a stride farther out than the one under it |
| B13 | Lit doors that lead nowhere | A cloakroom and a washroom behind the atrium's two; **declined** for the two in the great hall: they lead to the hostel over the aisles, where residents live and are seen going home |
| B14 | The noon ray never reaches the chair | It lies on the seat's back at noon, and can be seen in all three rooms |
| B15 | Patches of light with hard edges | Each traced to its cause by switching off one thing at a time (`tools/culprit.gd`). The yellow one on the Roll's black floor was no lamp: the grid of the bounced light has cells of half a metre there and each is solid, so a handrail of brass was a yellow wall in it, and the floor mirrored that. (A first cure found a brass sill that did the same nearer the door, and left the handrails; this table said "done" for three rounds.) What is thinner than the grid is left out of it now |
| B16 | Saw-tooth shadows | The shadow maps are given out by size, in four times the memory (`sn_atlas`) |
| B17 | Water and marble that mirror nothing | The House's basin has a tiled floor under clear water and a strip of light under its rim; before the black arch of the Unrobing, a hole with a ghost in it, hangs a cloth |
| B18 | The visor looks like a debug view | The grid is gone. The plane that reads a mask is a sheet of cold light stretched in its frame, brightest at the rim; a line goes down it, and at the height of a face are the two shut lids it wants to be shown. (It is not an overlay, which is how the critic took it: it hangs in the passage and one walks through it) |
| B19 | The thing to look at is burnt out | The white face under its shaft is cut from a darker stone, which keeps its features where a weaker lamp only made it grey |
| B20 | Lamps that light nothing, roof lights that are out | A light in every lantern with its pool on floor and ceiling; the panes at the crown of the vault are lit stone, a few of them alive |
| B21 | The gold colossus is crude | Cut again for the distance it is seen from: a crowned bust over the gate, a figure 14 m high in its pool |
| B22 | The stepped arches fall apart into dashes | Steps of one width, a deeper order, a darker reveal and one unbroken gold line, at the gate, the hall and the arcade |
| B23 | The gate's lit stone does not meet at its corners | Mitred |
| B24 | Ringing the bell returns the same picture | The woken screen shows an empty chair, with a paper bird on it: the lamp is lit and nobody has hung the robe |
| B25 | Grime and rust | Clean panels and brushed brass in the servants' passage, brass for the message tubes. Two narrow riveted strips in 22b are left |
| B26 | Cables across the operating floor | They lie in trenches under glass |
| B27 | The plants give the procedure away | Trees with trunks, twigs and leaves at life size (`sn_parts.gd`, `tree`) |
| C28 | The unopened letters lie across the path from the bath | **Declined**: both pictures of this room are on the critic's own list of what must not be touched |
| C29 | Runners that lead nowhere, and a blank bay | Each runs to its door; a hanging of seven metres fills each of the two bays |
| C30 | A causeway without a rail | A chain from bollard to bollard, open where the steps go down |
| C31 | The heads hide behind their own niches | They stand forward in them, each a little turned to whoever comes in |
| C32 | From the water the fallen head is a pile of steps | It has ears now, and they did not help: the boat only ever came at it from behind. So the boat's round was drawn again. It goes up between two rows of piers and comes back nearer in, past the whole face at fifteen metres, and the boatman turns the lamp down for it (16) |
| C33 | A chair with its back to the desk | Turned |
| C34 | The unanswered petitions are a flat print | They are not: 4,511 bronze tags, each on its own hook. From eleven metres they do look like a print, and that is the finding |
| C35 | Forty black rods in front of the Register | One main down a row and four desks to a branch |
| C36 | The same thing again and again | Three ways to stand and three to be wrapped, robes cut one by one, a carver's wall with five kinds of tool. **Declined** for the masks: that they are the same is what the room says |
| C37 | Things that do not touch | The pipes' hangers end in plates on the stone; chips and stepping stones are out; the snow is thick where it meets a wall |
| C38 | A cheap surround on the best wall | Three stepped jambs in the drum's own stone, a lintel, and over it a light of alabaster behind bronze, with the lamp at its foot |
| C39 | Ruled edges in the sky | The towers go into the cloud over their last thirty metres |
| C40 | Beams close to the forbidden sign | gone; there is nothing on the roof that fans out from a face |
| C41 | The route drawing is incomplete | the lift and the Refuge are on it, and all areas come from the plan |

Found on the way, in no picture: the letter-writer could not get behind their own counter, the cloakroom's keeper could not get to their place, and the stand with the
letters stood across a way residents use. The reach test found all three in half a minute; the pictures of both rooms had been looked at and passed.

Found in the last pictures, and neither critic had asked: the servants' passage of the kept suite had one amber wall and no lamp that could have lit it. It was a sconce of the antechamber, shining
through 1.3 m of stone, as a lamp without a shadow does. Of 610 such lamps 38 lit a room they are not in; none does now (`--part=lamps`), and the passage has a lamp of its own. And the sun's
patch on the library's floor was a stain of dots where the window's bars should have been: the engine gives every edge of a far spot's shadow one width, however near the bar, and the sun's own
size at 150 m made that 25 cm. `spot()` takes the edge now (`soft`), and the bars lie on the floor (`--fx-off=sn_sunedge` for the old state).

Found when the last set was looked at for the third time: grey marks on the Balconies' ceiling, a hard diagonal of light on the atrium's wall, ragged cold patches round the Forum. All of them were one fault of the engine: the
shadow of a lamp with a surface is folded on to a flat map corner by corner, and a wall of thirty metres has its corners thirty metres apart, so it did not stand in the map where it stands in the room. All thirteen such
lamps leaked, 6,100 m2 of floor, wall and ceiling between them. What stands before such a lamp is cut into pieces now (`Kit.fit`, 2% more triangles; `--fx-off=sn_folds` for the old state), and
`tools/folded.py` says how much is left.

Found when the whole set was gone through with one question, what a stranger to the place would take each thing for: crosses (two bare robe stands in lit niches, the joints of the stone behind every
head, a face hung where the four panels of the last door meet), "YP" over the bread stand in a script of our own, marks laid across a noon line. Cured, one of the stands became a sword in a stone, and
was cured again: the sleeping suite's niche holds a tailor's form, for somebody nine years old. And the island under the water clock, one white shape in the noon seen from a gallery, has its edges
inlaid in black.

## 2c. The owner's notes on the interface

| Asked for | There now | Where |
|---|---|---|
| "interactible things should use 'e' key from the host wrapper" | every one goes through `KInteract.Picker` and the host map's `k_interact`; the panel's `Shortcuts` has it too | `sn_touch.gd` |
| "alt key to highlight interactible objects" | held, it outlines everything E works on, by colour, with a legend and the name of what one looks at; not through walls | `krator/interact/khighlight.gd`, shared: the Citadel can take it as it is |
| "ctrl to highlight containers and objects that can be grabbed and put in inventory" | 39 that hold things, 22 that can be taken, and nothing else | the same |
| "build off the party yard inventory system" | the yard's window, places, weights, pictures and furniture compartments, for a host with one walker | `krator/items/kbag.gd` |
| "read (books, signs) or observed (statues, machinery, etc)" | 123 notes (110 to look at, 13 to read), standing in 145 places in 15 rooms | `sn_lore.gd` |
| "non-fourth wall breaking lore ... from the POV of a high ranking member of the state bureaucracy" | one person, whom one gets to know; a test keeps the words of the keyboard out of their mouth | `sn_lore.gd`, `PLAN.md` 6.10 |

## 2d. The owner's notes from walking it

With the dressed characters, on a real card: people who change, open hats, black people, flapping robes, an empty map, a door and a mask one cannot make out. What each was and what was done: `NOTES.md` 8. The checks that would
have found them: `tests/sanctum_people_test.gd`, `tests/character/seated_skirt_test.gd`, and `--part=doors` and `--part=map` of the walk test.

## 3. Rubric (`VISUAL-BAR.md` section 7)

The first and third columns are the two critics', of the first and of the second draft. The middle one is what the maker had given the second draft before the
second critic was asked. It was too kind by a mark on average, and by a mark and a half for water and plants: **the maker's own column is worth nothing**, and
is left here to show by how much. The last round answers most of what the last column asks; nobody but the maker has seen it.

| Row | First critic | The maker | Second critic | The change it asks for |
|---|---:|---:|---:|---|
| Terrain and geology | - | - | - | Not an interior's row; the cloud sea and the pinnacles are scenery |
| Buildings up close | 6 | 7.5 | 6.5 | Arches in two or three orders of at least 30 cm, mitred: done at the gate, the hall and the arcade |
| Tree and plant fidelity | 5.5 | 6.5 | 5 | Twigs with leaves at life size: done |
| Variety and clumping | 5 | 6.5 | 6 | Break the well's equal storeys: done. A third and fourth lamp, bench and rail: open |
| Ground detail density | 4 | 6 | 5.5 | Matt tracks where people walk, taken from the sim's walk graph: open |
| Light transport | 5.5 | 7.5 | 6.5 | No shine on any fill light: done. Bounce at twice the resolution in the three largest rooms: open, for a GPU |
| Atmosphere and sky | 6.5 | 7.5 | 7.5 | A shaft of sun in the Forum's air: done |
| Distance fidelity | 4 | 7 | 6.5 | Simpler far versions of arches, tags and storeys: in part (each repeated part has a distance, none has a second model) |
| Water | 5.5 | 6.5 | 5 | A lit floor 40 cm under the surface: done in both basins. Falling water as a sheet: open |
| Motion | 5 | 6.5 | 4.5 | More than one pose in the line: done. Judge it moving: nobody has yet |
| Colour script and composition | 8 | 8.5 | 8 | The Forum as the turn from lamplight to daylight: done |
| Performance | - | - | - | Unmeasured on a GPU; `NOTES.md` 2 has what each view asks for, `tools/frame_time.gd` measures it |

## 4. Room by room

| Zone | First | Second | The change the second one asks for | Done |
|---|---:|---:|---|---|
| I The South Gate | 5 | 6 | the colossus sculpted properly, the crowd camped round its foot | yes |
| II The Hall of Petitions | 7.5 | 8 | a door one can see from the queue | yes |
| II Its near side, store and porters' room | | 6 | the beam visible from lamp to figure to shadow | yes |
| III The Register | 7 | 8 | fewer rods before the tags | yes |
| IV The Undercroft | 7.5 | 8 (the Cut 5) | the white face with its features; a narrower Cut | yes |
| V The Throat | 6.5 | 7 | the visor's view without its grid | yes |
| VI The Roll | 7.5 | 8 | a dim spill from the names on the floor and on the readers' backs | yes |
| VII The Forum and the well | 6.5 | 5.5 | the sun, as one shaft that reaches the tables | yes |
| VII The Hanging Farms | | 7 | light boxes lit along their whole length | yes |
| VIII The Refuge | 4 | 6.5 | light thrown back by the lit floor | yes |
| IX A Gold House | 7.5 | 8 | water with something in it, leaves at life size | yes |
| X The suite, kept | 7 | 8 | clean edges to the sun | yes |
| X The suite, held | 6.5 | 7 | the slits drawn between the shutters, the bars gone from the floor | yes |
| XI The Ancestors' Gallery | 5 | 6.5 | a gold line along both skirtings, a vault one can make out | yes |
| XII The Hall of Last Light | 5 | 7.5 | the ray seen in all three rooms, ending on the chair | yes |
| XIII The Long Quiet | 5.5 | 8 | the letters at the foot of the bath | no (C28) |
| XIV The Lantern | 6 | 6.5 (belvedere 8) | hedges at 0.6 m, the wheel out of the lift's way | yes |

"Yes" says that it was done and can be seen in the picture, not that anybody has given it the two marks.

Five things the first one said must not be touched. They were shot again after every round, and this is what became of them:

- *The giant over the black floor (05).* The picture is the same. What makes it is not: a lamp and a flat figure throw that shadow now.
- *The look back through the Register's door (12).* The stone burns in the doorway as it did, with the doll before it, which nobody could make out before.
  It had been lost for a while: once the giant's shadow was a real one it fell on just that part of the stone. The light the boards throw up at the
  stone's foot brought it back.
- *The shaft of light on the shut-eyed face, and the amber against the cyan at the main (14, 17).* The face is met from a landing three metres up and
  no longer from the water's level, because the room had to be gone down to. The stepped heads over it can be made out; they were black.
- *The wall of masks with one gap (35); the sheeted room that wakes to amber (45, 46).* As they were, and the antechamber's floor and runner can be seen.
- *The House's axis, both ways (32, 33).* As it was; the gold mask over the door keeps its features, where the sun had burnt them out.

Of the second critic's own five, four are on this list again (the giant with the figure in the doorway, the white face, the House's axis) or stand as they were (the Roll's lit
names, the Long Quiet).

## 5. Declined

- **A lens before the giant's lamp.** A lens explains the shadow to a physicist; a bare lamp explains it to anyone.
- **A lower noon sun, to suit the openings.** The site is where it is. The openings moved.
- **The Heir's chair turned to face the petitioners.** Nobody sits in it, and it faces the stone they see from the other side.
- **Less black.** The Roll, the Chamber and the carriage of the Long Quiet stay as dark as they were. They have edges now.
- **Masks that differ.** Thirty alike on a wall are what the wall is there to say.
- **The hostel's doors taken out.** They are doors: people come home through them.
- **The letters moved to the bath's foot.** The room is on the list of what is not to be touched, and it is right.

## 6. The next round, if there is one

In the order of what they would bring.

1. Its frame rate with everybody dressed, on a GPU. The owner's pictures show 27 frames a second in the Register and 58 in the Throat (before the last changes); where the time goes has not been measured there (`tools/frame_time.gd`).
2. Worn tracks on the floors from the sim's own walk graph: it knows where people go.
3. Falling water as a sheet, and rings where something drops into still water.
4. A second model for what is seen from afar (arches, tags, storeys): the parts have distances, not levels.
5. A third and a fourth lamp, bench and rail; a porter with a chest on their shoulder.
6. The rest of the plan: five more bays of the Refuge and the Hall of the Call, the other five wells, twenty-nine of the thirty houses, the Conclave, the Works' plant halls.
7. Small things known and left: a faint hatching of light beside some pilasters, reflections on the side aisles' floors that end in a hard line
   (the engine's, for what is off the screen), a dark ring on the ceiling over two hanging lamps, and rivets on two narrow strips of the visor.
