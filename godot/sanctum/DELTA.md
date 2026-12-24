# The Sanctum, inside: delta log and rubric (`VISUAL-BAR.md`)

The first draft was marked by a fresh agent that had seen neither the plan nor the notes: 65 pictures, 17 drawings, 56 findings
(7 that broke the place, 26 that weakened a room, 23 finishing). This file is what became of them. The layout findings have a table of
their own in `PLAN.md` 2; how the second draft was made is in `NOTES.md` 5.

All pictures are software-rendered (Mesa's lavapipe, 1280 x 720). None has been taken on a GPU.

## 1. Acceptance frames

| Frame | View | What it must show |
|---|---|---|
| ground level | `petitions`: eye 0, 1.62, -9.5 at 0, 6.5, -60, fov 70 | a hall as wide as a street, black and wet-looking underfoot; one burning stone; a giant on it; people as tall as its hand; and the tubes that carry what they ask for up beside it |
| vista | `roof`: eye 15, 4.02, 59.6 at -10, 9.5, -30, fov 76 | a garden over the clouds under a sky with another world in it; mirrors that show that sky; and the glass they throw it on |

## 2. Delta loop (first draft to second)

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
10. **Residents in the game's own bodies** *(open: characters)*: here the character pieces are not installed, so all 465 wear plain robes. The path that dresses them has been run with a stand-in only.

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

## 3. Rubric (`VISUAL-BAR.md` section 7)

The first column is the critic's. The second is the maker's own and should be read as such.

| Row | First | Second | The next change worth two points |
|---|---:|---:|---|
| Terrain and geology | - | - | Not an interior's row; the cloud sea and the pinnacles are scenery |
| Buildings up close | 6 | 7.5 | A second scale of ornament within arm's reach: the mouldings are right from three metres and plain from one |
| Tree and plant fidelity | 5.5 | 6.5 | The biome kits' own trees in the Forum and the solar, in place of cards on stems |
| Variety and clumping | 5 | 6.5 | A third and fourth lamp, bench and rail; two houses of the thirty instead of one |
| Ground detail density | 4 | 6 | Wear that follows the residents' own paths, painted from the sim's walk graph |
| Light transport | 5.5 | 7.5 | Bounce at twice the resolution in the three largest rooms, on a GPU that can pay for it |
| Atmosphere and sky | 6.5 | 7.5 | Weather that comes and goes: a day when the roof is in the cloud |
| Distance fidelity | 4 | 7 | People and lamps on the far galleries that are the sim's, not specks |
| Water | 5.5 | 6.5 | Ripples from what falls into it: the jet, the boat, the drop from the vault |
| Motion | 5 | 6.5 | Judge it moving: nobody has yet seen this building at more than a frame every ten seconds |
| Colour script and composition | 8 | 8.5 | Nothing before the owner has walked it |
| Performance | - | - | Unmeasured. `sn_full`, `sn_soft` and `sn_depth32` are the first to leave out if it is slow |

## 4. Room by room

| Zone | Critic | Its one change | Done |
|---|---:|---|---|
| I The South Gate | 5 | a queue in the forecourt | yes, from the road; with a tea stand, mats, a rack, families |
| II The Hall of Petitions | 7.5 | the giant's cause | yes, though not by a lens |
| III The Register | 7 | daylight of one colour from every window | yes |
| IV The Undercroft | 7.5 | go down to it, 3 m, to one side | yes |
| V The Throat | 6.5 | a landing every 30 treads, every second one with something on it | yes; every one of the fifteen has |
| VI The Roll | 7.5 | plates grouped by house; one goes out as one passes | yes |
| VII The Forum and the well | 6.5 | open to its foot; something in its middle | yes: a water clock, a lantern, a green line one can read |
| VIII The Refuge | 4 | a grey floor, one pool of light, masks watching | yes |
| IX A Gold House | 7.5 | no fog on the window, no ruled cut in the sun | yes; and a front on the Well |
| X The suite, kept | 7 | the robe in the chair, the lamp beyond it | yes |
| X The suite, held | 6.5 | pegs without masks, a stripped bed, locked doors | yes |
| XI The Ancestors' Gallery | 5 | closed eyes one can see, lit from above | yes |
| XII The Hall of Last Light | 5 | one opening on the sun's line, ending in the basin | yes: three on one slope, ending on the carver's chair |
| XIII The Long Quiet | 5.5 | close the shell, raise the light | yes |
| XIV The Lantern | 6 | mirrors that reflect | yes |

Five things it said must not be touched. They were shot again after every round, and this is what became of them:

- *The giant over the black floor (05).* The picture is the same. What makes it is not: a lamp and a flat figure throw that shadow now.
- *The look back through the Register's door (12).* The stone burns in the doorway as it did, with the doll before it, which nobody could make out before.
  It had been lost for a while: once the giant's shadow was a real one it fell on just that part of the stone. The light the boards throw up at the
  stone's foot brought it back.
- *The shaft of light on the shut-eyed face, and the amber against the cyan at the main (14, 17).* The face is met from a landing three metres up and
  no longer from the water's level, because the room had to be gone down to. The stepped heads over it can be made out; they were black.
- *The wall of masks with one gap (35); the sheeted room that wakes to amber (45, 46).* As they were, and the antechamber's floor and runner can be seen.
- *The House's axis, both ways (32, 33).* As it was; the gold mask over the door keeps its features, where the sun had burnt them out.

## 5. Declined

- **A lens before the giant's lamp.** A lens explains the shadow to a physicist; a bare lamp explains it to anyone.
- **A lower noon sun, to suit the openings.** The site is where it is. The openings moved.
- **The Heir's chair turned to face the petitioners.** Nobody sits in it, and it faces the stone they see from the other side.
- **Less black.** The Roll, the Chamber and the carriage of the Long Quiet stay as dark as they were. They have edges now.
