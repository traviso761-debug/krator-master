# The house of the Black Ninth: delta log and rubric (`VISUAL-BAR.md`)

A fresh agent has marked the first draft. It had the brief, the pictures (109 standard views and seven with the residents in them) and, only after its first impressions were
on paper, the plan; it had neither the code nor the notes, nor the maker's own list of faults. It found sixty things in the pictures (ten that broke the place, thirty-four that
weakened a room, sixteen for the finish), fourteen in the drawings, eight where it could not tell a choice from a fault, and five things it asked nobody to touch. This file is what became
of them.

All pictures are software-rendered (Mesa's lavapipe, 800 x 450). None has been taken on a GPU, and nobody has heard the sound but a test.

## 1. Acceptance frames

| Frame | View | What it must show |
|---|---|---|
| ground level | `23_hall`: eye 0, 1.65, 29.2 at 0, 4.9, -6, fov 66 | a giant with his back to whoever comes in, black against a wall one can see; an eight-spoked shadow with a sword in it across thirty metres of red carpet; air as clear as water |
| arrival | `10_lower_court`: 18.2 h | nine black eaves over an avenue of stone lanterns, the ninth lantern in the middle and dark, the planet off the axis |
| the deepest | `88_guest` | a grin in a ring of eight colours, one of the nine places empty |
| vista | `76c_morning_over_the_courts`: from the end of the planks | the whole way one came, from above, at sunrise, and one man with a broom |

## 2. Delta loop, first draft to second

The ten that broke the place, as they were ranked.

1. ~~**The god had neither a back nor a face**~~ *(fixed: geometry, light)*: the first joke of the house is that he sits with his back to the door, and from the door nobody could tell; whoever walked
   round him met an egg. He has shoulder blades, a sash knotted behind and a plait of two metres; and a looking-glass for a face, in which the lamps on his table make two eyes and a grin, and from
   near by oneself.
2. ~~**Black without an edge**~~ *(fixed: light, dressing)*: in 45 of the 109 pictures there was a hole (more than a fifth of the picture under 12 of 255, or one black box over 3 %).
   `sanctum/tools/dark.py` counts them. The rule: no black wider than three metres without a gilt line, a gloss with a lamp in it, or something paler behind it.
3. ~~**The crown looked at nothing**~~ *(fixed: layout)*: planks over the tiles to the only place from which one sees the whole house, and three things to find down there.
4. ~~**Key and lock could not be known for what they are**~~ *(fixed: geometry, light, layout)*: a crystal a metre long that shows its triangular end and throws eight bands on a black board; a socket with the same
   thirty centimetres, on a ring that rests when it comes round.
5. ~~**The way out of the counting house could not be found**~~ *(fixed: layout)*: a balance in old gilt, all of it in view; one pan down, with a worn rug in it, under a clean green opening.
6. ~~**The ninth vat kept its secret too well**~~ *(fixed: layout, light)*: from five metres it is full; from two there are two treads, a red carpet over the sill, and light on the inside of the staves.
7. ~~**The wheel threw no shadow, and the air ate the rest**~~ *(fixed: light)*: one small flame behind the hub, every other lamp at an eighth of it, a thin double of the wheel to throw the shadow. The haze was not
   the fog: it was a light we had drawn into the air ourselves.
8. ~~**Sand by day, denim by night**~~ *(fixed: light)*: one air worked out for the outside. By day the tower measures 58 of 255 (before: 101) and the house 41, under a sky of 132.
9. ~~**There was no hollow under the house**~~ *(fixed: terrain, light)*: cliffs paler at the foot than at the top, scree under the gullies, a road with cairns and a lamp at its last bend, a ring of
   mountains with strata of their own.
10. ~~**The lord could not be seen in his chair**~~ *(fixed: light, story)*: a silk behind the great seat and a shielded wick before it: his shadow, two metres high, does not turn round. Until ten at night it is a
    coat on a lath.

### What weakened a room, and what wanted finishing, by the way one walks

**The road, the gorge, the gate.** ~~The first word is burnt out~~ *(fixed: light)*: a boulder with the letters cut in, the lamp to one side. ~~The giants have no heads~~ *(fixed: geometry, light)*:
a neck, a collar of pale stone round every mask, rust and eight bolts, and the chin lit by the little tower in his own hands. ~~The ninth niche is a stain~~ *(fixed: geometry)*: a metre deep, in the shape of a
standing man, the cramps still in the rock, one wick on the empty plinth. ~~The gate hides its emblem~~ *(fixed: layout, material)*: rim and spokes gilt, the ninth in iron. ~~Pools without a lamp~~ *(fixed: light)*: the giants' lamps
end at their own rock.

**The two courts.** ~~The landing nobody sees~~ *(fixed: layout)*: a real one, half way up the great stair, with eleven sticks, a parasol and an oar that people left there. ~~A flagpole before the porch~~ *(fixed: layout)*.
~~Puddles and snow like cut paper~~ *(fixed: material)*: a damp margin, water that mirrors what stands over it, snow that ends in single crystals. ~~The twig-work has no twigs~~ *(fixed: geometry, material)*: bundles seen end on.
~~Nobody lives on this hill~~ *(fixed: dressing)*: a yard door and an ash hatch in the outer wall, forty-eight logs beside it, and under the hatch the ash and shards of forty years as a second hill.
~~Steps of dough~~ *(fixed: material)*: a straight edge, a hollow worn in the middle, snow only in the corners. ~~A stable for no animal~~ *(fixed: dressing)*. ~~The black third of the muster~~ *(fixed: light)*: a second fire;
mean 7.6 of 255 before, 28 now.

**The temple, the walk of three halls, the Mouth.** ~~The vault of the porch~~ *(fixed: geometry)*: a true honeycomb, seven tiers. ~~Tiles one can count~~ *(fixed: dressing)*: in the wall of 689 jars every ninth place as one
walks stands open and has none; in the shoe racks no pair stands beside its like. ~~The portrait that hangs head down may be a mistake~~ *(fixed: story)*: the gilt eyes and the torn silk hang at its wrong end now.
~~Dead water~~ *(fixed: material)*: a true mirror on its back, and the grin stands in it. ~~Behind the eyes there is nothing to do~~ *(fixed: layout)*: a plank to each eye, and from the right one the god's face, through two doors.
~~One bent man some forty times~~ *(fixed: motion)*: five ways to kneel, by what each of them is like.

**Below.** ~~Piers with nothing under them~~ *(fixed: geometry)*: the tower's two eastern piers go down through the water to the rock. ~~Where did I fall from?~~ *(fixed: light, geometry)*: a red square on the water, the shaft over it, and the
hole itself in the mirror. ~~Arches that are holes with a head~~ *(fixed: geometry)*: nine to thirteen cut stones, a keystone, imposts. ~~The Guest all at once~~ *(fixed: layout)*: a carpet hangs across the way; first the colours, then two red points,
and the grin only from the platform. ~~The ring reads as a banister~~ *(fixed: geometry, light)*: half a metre lower than the platform, bone that has grown, and a lamp of its own past which it goes. ~~The kitchen cooks for nobody~~ *(fixed: dressing, layout)*: a range with
two stoke holes, a hatch into the hall where they eat, a yard door barred from inside. ~~The forge is a hall with an anvil~~ *(fixed: layout)*: two rooms, the anvil a step from the fire, and in the blackest corner a pit where the ninth
bell is still in its clay, with the eight that cracked along the wall. ~~The hall of the scripts faces nowhere~~ *(fixed: layout, light)*: eight falls, the mats at their ends, and a head: the one pale wall, lit from behind the ninth.

**The storeys.** ~~Eight times the same box~~ *(fixed: layout)*: the counting house lies under a ceiling of beaten gold one can nearly touch. ~~A library whose lamp hangs before its table, and without an error~~ *(fixed: layout, story)*: the
lamp low over the table, the menders at the side, and every ninth bay wrong in its own way. ~~A tea room from another country~~ *(fixed: dressing)*: felt, bolsters, a brass churn, a carved platform. ~~The way down cannot be seen~~ *(fixed: light)*:
four lamps a hand high at the heads of the outside stair. ~~Eighteen times the same coat~~ *(fixed: geometry)*: eighteen cuts. ~~The sleepers' shelves~~ *(fixed: dressing, light)*: eleven things and two wicks beside each; the twelfth has the wicks. ~~The white room is a white room~~
*(fixed: geometry, dressing)*: frames that lean in, a band of peeled twigs, dust on eight and none on the ninth. ~~A speedometer over the bed~~ *(fixed: geometry)*: a lotus of eight petals round nothing.
~~A pillar on the way to the cushions~~ *(fixed: layout)*: behind the veil the southern pair stands a metre and a half further on.

**The school and the Eight Kindnesses.** ~~Logs that end at the rock~~ *(fixed: geometry)*: forty centimetres into it, with a collar and wedges. ~~The ice has an outline~~ *(fixed: material)*: grey floes on water that mirrors the torch; the frozen fall
grows from an overhang. ~~The bell cannot be seen for its own lamp~~ *(fixed: light)*: the lamp stands behind it. ~~A pool of light round the sword without a lamp~~ *(fixed: light)*: it was the sky in the polish; velvet does not mirror.

**In the drawings** (fourteen): what stands on what is drawn now, because the stone is drawn: `docs/01_tower.jpg` to `06_the_hollow.jpg`, cut by the scene's own camera, with the fill between the rooms taken from the triangles; `00_route.jpg` is
the whole way unrolled, with its hours and what good manners cost along it. The walls that carried nothing were built (piers through the cistern, an arch of seventeen stones under the tower's south wall, ground under both courts, a ceiling of beams in the white room).

### What the tools found since

- A light that shone through every wall of its own zone wherever its shadow was lent to a stand-in (`borders.py`), and black patches where a lamp's layer ended at a door: `lights_too`.
- The two places behind the Mouth's eyes could be seen into and not reached: the cheeks' bodies filled them (the walk test's flood, drawn in letters by `flood_map.gd`).
- Two uses on one leaf: standing open it offered the word of its other side. A use can say from which side it is meant (`front`).
- Nine burnt spots on the kora's floor were the lamps of nine masks, mirrored (`mirrored.py`).
- **What has no standard view is judged by nobody.** The stair inside the wall, 150 metres of it and the way everybody who lives here goes, was in none of the 109 pictures: right beside its lamps, and pitch
  black between them. Now four lamps a storey, each in sight of the next; a rib of bone on every step; a wick at the foot of the stone; along the boards the pale line that forty years of left hands have rubbed;
  two threads of light through every pair of peepholes; and an air of its own, for an eye that has got used to the dark (`54c_inside_the_wall`).
- The best view in the house, down over the last rail, was a picture of a rail. "Look down" is a lean now: the eye goes an arm's length past it.
- Somebody of the week walked through a led mule, two evenings out of seven. The other two places the test complained of were its own exceptions, which it knew by their measures: we had moved a road by five
  centimetres and a veil by ten.
- The boxes in which the engine keeps each room's bounced light were larger than written, lay in one another's storeys and took one another's place; eight rooms had none (`sanctum/tools/cut_rooms.gd`,
  `bn_bounce.gd`, the walk test's `--part=bounce`; NOTES.md, "The light of a room lay in the storey above it").
- One of the two houses opened after the other had no outlines at all, or the other's lamps and figures: what a script keeps in static tables outlives its scene (`tests/two_houses_test.gd`).
- Four small rooms stood in no picture either: the broom cupboard, the dyers' lane, the inside of the ninth vat, the nine pegs (`70b`, `84b`, `86b`, `94b`). The Abbot's working coat hung in the first as a
  kneeling man.
- One name for two stuffs, where nobody would have found it: a zone that asks first whether a name is given takes what is there. The white room's disc of ink would have been drawn in the school's ink blots as
  soon as the whole house stood (`tools/name_clash.gd`; the walk test asks for it).
- From the end of the planks over the crown one looked down into the roof of the nave: its southern end had never been closed, and two pieces of flat roof beside the great front were missing. The looking test had said
  so from the first week, among a thousand honest lines into the sky. `sanctum/tools/open_below.py` asks the one question that has no honest answer: which line of sight goes *down* and meets nothing.
- What stands in a room many times over (lamps, stools, jars) stood in its bounced light twice, once in its colour and once chalk white: the engine takes such copies along by itself and does not know their stuff.
  That was the greenish milk on polished floors. A box can say `"once": true` now (`sn_light.gd` `_box`; the training hall, the library and the garden do; the other rooms have not been looked at both ways yet).
- A white sun on the Guest, in one look of sixteen, from the first day on. Not its hide, as a commit message says (d0f170496), but the glow at the roots of its thorns: with four samples a pixel a shader is asked for points beside its triangle too, and on a thorn seen from its end that was far enough
  beside for `exp(-along * 15.0)` to have no bound. 16 of 260 looks before, none of the same 260 after. The first cure was for the wrong cause, and only the same looks before and after it said so. Whatever goes into an `exp` is bounded now in every shader of the house (`nu_spine`, `nu_hide`, `nu_tooth`, `nu_hair`,
  `bn_cove`, `bn_prints`, and the Sanctum's `sn_scan`).
- The mountains three kilometres off were brick by day and a flat sheet of slate by night: the engine's haze, whose colour up here is nearly black, took seventy per cent of their light. They reckon their own light and air now.

## 2b. The second look

*To be written after the second critic's report (`critique/BRIEF.md`; how to go about it: `HANDOFF-GEMINI-BLACK-NINTH-2026-12-29.md`): what they found, what was done, what was declined and why.*

## 3. Rubric (`VISUAL-BAR.md` section 7)

The first critic's marks are for the first draft. The maker gives none: on the Sanctum his were a mark too kind on average and a mark and a half for water and plants. The last column is what the first
critic asked for, and whether the second draft did it; "done" says that it can be seen in a picture, not that anybody has given it the two marks.

| Row | First critic | Second critic | The change it asked for |
|---|---:|---:|---|
| Terrain and geology | 4.5 | | Joints every 8 to 15 m and scree at 35 degrees: done |
| Buildings up close | 7.5 | | A band of twigs, 90 cm, under every eave: done |
| Tree and plant fidelity | 4.5 | | Three forms of each plant, leaves down to the soil, a fifth of it holes: done |
| Variety and clumping | 5 | | Stones in fans below where they broke off: done. Coats, shoes, kneeling men: done |
| Ground detail density | 6 | | A dull track 80 cm wide where feet go, dust in the corners: done (`bn_tread.gd`) |
| Light transport | 6 | | A shadow for every lamp: declined as a rule, there are 600 of them; the lamps whose light one saw behind a wall are cured, and every room has its own bounced light. What still comes through, .34 at the brightest and mostly the stair in the wall lighting its own next lane, is listed in `NOTES.md` section 7 |
| Atmosphere and sky | 6 | | Fog at 0.8 of the horizon's tone outside, a quarter of it inside: done |
| Distance fidelity | 4.5 | | A road, cairns and one lamp in the valley: done |
| Water | 5 | | The true mirror: done in the Mouth, under the Guest, in the puddles |
| Motion | not marked | | Nobody has seen it move |
| Colour script and composition | 8.5 | | An end to the script, the last picture: done (`76c`) |
| Performance | not marked | | Unmeasured on a card; `NOTES.md` 2 has what each view asks for |

## 4. Room by room

| Zone | First | Second | The one change the first critic named | Done |
|---|---:|---:|---|---|
| The road, the gorge, the gate's front (01-07) | 6 | | iron masks on pale chiselled stone for the giants | yes |
| Gate and two courts (08-19) | 7 | | ten per cent of haze at 100 m, so that the tower is black in the sun | yes |
| Porch and temple (20-26) | 5.5 | | one flame behind the wheel in clear air: nine shadows on the carpet | yes |
| The passage of masks and relics (27-35) | 8.5 | | break the wall of jars: every ninth niche | yes |
| The Mouth and the bridge (36-40) | 8 | | the mirror | yes |
| II, the library (41-44) | 7.5 | | the long lamp down to 1.15 m, lighting the table | yes |
| III, the counting house (45-48) | 5 | | the balance in gilt, in the open | yes |
| IV, the garden (49-54) | 7 | | the green out of the light; eight poisons, eight colours of berry, each under its own bell glass | yes |
| V, the wardrobe (55-58) | 7 | | mirrors that mirror, and light the right half of the room | yes |
| VI, the sleepers (59-62) | 7.5 | | light what each of them keeps | yes |
| VII, the veil (63-67) | 8 | | clear the entry of its column | yes |
| VIII, the white room (68-70) | 7.5 | | frames that lean, a band of white twigs, dust on eight | yes |
| IX and the crown (71-76) | 5.5 | | a step out over the edge of the crown | yes, as planks |
| Below (77-85) | 7.5 | | real arches | yes |
| Under the ninth vat (86-92) | 7 | | shadows first, two red points next, the grin last | yes |
| Quarters (93-97) | 8 | | a fire in the kitchen | yes |
| School and course (98-108) | 8 | | the logs into the rock | yes |

Five things the first critic asked nobody to touch, and what became of them:

- *The lower court at dusk (10) and its answer from the porch (21).* As it was; the ninth lantern is dark and the paving empty. The mountains behind it have strata now.
- *The Mouth (35 to 37).* As it was, no prop and no lamp added, and its grin stands in the water once more, upside down.
- *The veil from the cushions (64) and from behind (65).* As they were, but for hair-thin veins in the floor.
- *The half wheel in the cistern (77).* As it was. The water stays still.
- *The old man's cell (74).* As it was. The floor before his bed is scrubbed pale; nothing was put in.

## 5. Declined, or accepted as it is

- **A shadow for every lamp.** Some six hundred lamps; two hundred have one. The others were asked, one by one, whether they light a room through its wall (`--part=lamps`).
- **A free strip of 1.2 m under the balance.** The beam has to cross there. It is a hand wide and gilt now.
- **A hatch of 1.5 m from the kitchen into the hall.** 1.05: no more fits between the second fall of the scripts and the gong.
- **The height taken from the counting house given to the veil's storey.** The eaves outside would no longer stand evenly, and that was asked for elsewhere.
- **An arch for the northern pier in the cistern.** Nobody can get there.
- **A lamp in the powder's bay.** The Keeper's No. 432 says why there is none.
- **Black over the rule, on purpose:** 31, 64 and 65 (the critic's own exceptions), 36b, 54c, 71, 72 and 89. Each of its holes has an edge.
- **More light in the lower court, things on its paving.** See above: not to be touched.
- **The pale rectangle in 81, the spots in 78 and 86.** Honest light: a passage's lamp through an openwork door, the fire on the quay, the hole in the vault.

## 6. The next round, if there is one

What the second critic says comes first. What the five who made this draft would do, in the order of what it would bring:

1. See it on a card: the colour of everything, the speed, the glasses, the water, the cloth of whoever walks by.
2. `"once"` for the bounced light of the rooms that do not have it yet, each looked at both ways.
3. The course, the vats and the courts by day; most rooms have been seen at one hour only.
4. The places no picture has shown: the end of the screen in the Quiet, the skin of black in the ninth vat from five metres, the ninth bell in its clay, the cistern's piers from the water, the store's south end.
5. The Sleeper's ram's horns on all of his masks (temple, tower, gorge, gate): one word each, `{"ram": "n.horn6"}`.
6. The stair behind the white room: worn treads, and the grease of a hand along one wall. An edge of light on the roof of the Guest's cave.
7. What each package's maker left in `critique/SECOND-DRAFT-*.md` under "the next round".
