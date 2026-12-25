# The critique, and the second draft

A building one has just made cannot be seen by who made it. A fresh agent found 56 things in the Sanctum after its maker had looked at every
picture and passed every test; four of the first ten were faults of plan, not of finish. This page says how to get such a report, what to do
with it, and what it will probably say, so that the next first draft does not have to be told.

## 1. The views

- **Fifty to seventy, numbered in the order one walks**: `NN_zone_what.png`. Three or four a zone: from the door, from the far end looking back,
  the one thing in the room, and one ugly one (along a wall, up at the ceiling, into a corner). Leave out no room because it is weak.
- Write the cameras in each **room's own axes** (across, up from its floor, along the way in) and turn them into the world by the plan. When a
  room moves in the second draft its views move with it, and the same picture can be taken again.
- After the last change shoot every view again and lay each beside the approved one (`tools/beside.py`; without numbers it lists all pairs, the
  most changed first). What a change made for one room has done to another is found here, or by the owner.
- A picture that needs something to have happened says so: a prompt pressed (`use`), a state set (`do`), a person waited for (`until`).
- **And one from every place the building sends people to.** The views are the maker's choice, and the maker stands where it is good. A prompt is where a player will stop, stand close and look. After sixty-five views, two
  critics and thirty rounds the worst spot of the Sanctum was the one that every way over the square leads past, and no picture had ever been taken there. The walk test knows where a body stands for each prompt and writes
  the batches: `tests/sanctum_walk_test.gd -- --part=reach --prompts=<folder>` (one file a zone; 117 views; at 640 x 360 half a minute each even without a graphics card; look at them six to a sheet). Do it before the first critique, not after the second.
- **Load the neighbours a player would have loaded.** The great hall shot without the gate was a sixth darker on the floor: the day that comes in by the open door is in its reflections and its bounce.
- Freeze the draft that is under review (a copy of the project folder), or half the pictures will show the next one.
- Add the building's own drawings. The best findings came from holding a picture against the section.

## 2. The brief for the critic

Fill in and hand over whole. **It gets the building's idea, the laws and the pictures. It does not get your list of faults, your doubts, or
your reasons**: tell it one thing you are unsure of, and it will come back confirmed.

> You are reviewing a building you have not seen before. Nobody will tell you what is wrong with it: that is what you are for.
>
> **What it is.** (Six lines: whose it is, what one walks through and in what order, the season and the hour, what the visitor finds out by
> walking it.) **The style.** (Two lines.) **The laws of style, which are not open to criticism, but whose breach is.** (A list.)
>
> **What you are given.** The pictures, all of which you open; the drawings, to check what the pictures show; the plan as intended, which you
> read *after* writing down your first impressions, so that you judge what is there and not what was meant. How the pictures were made, and what
> therefore not to judge. What is missing here and is known to be (the good people, the sound).
>
> **How to look.** With two pairs of eyes, saying which one speaks. *An architect's*: sequence, axes and what ends them, proportion, what holds
> this up, how wall meets floor and stair meets landing, thickness, where coats and queues and rubbish go, whether the room can be used for what
> it is said to be for, whether plan and section agree with the pictures. *A game designer's*: what one sees first, where one wants to go,
> whether the light leads, a reason to stop, dead ends, things that look usable and are not, whether the story can be read without text. And the
> **background**, where procedural buildings give themselves away: things floating or standing in each other, gaps, light with no lamp and lamps
> with no light, tiling, identical neighbours, doors to nowhere, reflections of things that are not there, sizes beside a person of 1.75 m.
> Crop and enlarge before you accuse. If you cannot tell a fault from a choice, say so.
>
> **What to hand back.** (1) A verdict in five sentences. (2) Every problem, ranked by how much curing it would improve the whole: a name, a
> grade (A breaks the place, B weakens a room, C detail), the picture and where in it, whose eye, what is wrong, the likely cause, one concrete
> cure with a number in it. Layout before light before dressing. (3) A mark out of ten for each zone, with the one change worth two points.
> (4) The rubric (`VISUAL-BAR.md` section 7), the same way. (5) **Five things that must not be touched.** Be specific and be hard: a polite
> report is useless here.

Ask for (5). It is what stops a second draft from curing the best things to death.

## 3. What to do with it

1. **Check every finding before believing it.** Two of the Sanctum's ten worst had been cured while the critic was reading; a few were the picture's
   fault (a neighbour not loaded). The rest were true.
2. **Work in its order: layout, then light, then dressing.** A moved door throws away the lamp one has just tuned.
3. **Take the finding, not always the cure.** The critic knows what is wrong better than why. (It wanted a lens to explain a giant shadow; one bare
   lamp and a flat figure explain it better. Of twin rooms with the same furniture it said they shared a kit of props; the cure was to give each its
   own story, a workshop here and a place to take one's shoes off there, and the furniture followed.)
4. Write what was done beside each finding, and why where nothing was.
5. **Shoot the same views again**, all of them, and look at both. A cure that does not show in the picture is not one.
6. **Put each new picture beside the old one of the same view**, the five that must not be touched first. In the Sanctum two of those five had lost
   something by a cure in another room: a stone that burned less once its lamp was a real one, a view from a door that was black since one came in three
   metres higher. When the place one stands changes, light what is now in view, and check that the old cameras do not stand in a wall (`near.py`).
7. Then ask what the building still lacks that no critic would ask for. The second draft's best rooms (a workshop, a servant's cell, a tea room on the
   roof) answered no finding: they came of having to think about the place again.

## 3b. A second critic, after the second draft

Another fresh agent, the same brief, the same views, and **not a word of the first report**.

- **It marks what the maker can no longer see.** The maker had given the second draft marks of its own first. They were a mark too high on average, and a mark and a half for
  the water and the plants. Ask for the marks of somebody else, or write none.
- **It can sink a room one has just worked on.** The square had been given a clock, a lantern and six shops, and fell from 6.5 to 5.5: it had been given no sun. A room that sinks between two
  critics has been furnished and not cured.
- **What two strangers say without knowing of each other is the building's habit.** Eight of its 41 findings had been on the first list too, in other rooms or half cured: a way on that is not shown, black with
  nothing to hold it, ruled edges of light, an empty forecourt, a rail that hides the square, a twin room, rust, beams too near a forbidden sign. Look for those eight in every room, not where the critic
  happened to see them. The other thirty-three had been under the first list all the time (steps of 32 cm, one storey twenty-two times).
- **Both lists of what must not be touched hold.** When a finding of the second stands against the second's own list (letters to be moved in a room it calls untouchable), the list wins.
- **Then stop.** One round of cures, checked with the tools, and no third critic: by then the finds are matters of taste, and what is really open (how it moves, how it runs) no still can say.
- **The cures want checking more than the first draft did.** They are small, quick and all over the building. This round's made a counter nobody could get behind, a stand across a way, two doors drawn
  inside out and a slit in a ceiling, all in pictures that had been looked at and passed; the reach and look tests had them in eight minutes.

## 3c. The last look is for signs

When nothing is left to cure, put the whole set in sheets of four and go through it once with a single question, which is not "is it good" but **"what would somebody who has never heard of this place take this for?"**
Two critics and the maker had passed the Sanctum's pictures; this look found seven things in an hour, all small and none of them wanted:

- two bare robe stands in lit niches (crosses), and then the stand's own shadow (a wheel round a pole), and then the smaller stand, cured, as a sword in a stone: **a cure is a new picture, so ask it the question again**;
- the slabs behind every head in a lit niche, two by two, their joints crossing behind the ear;
- a white face hung where the four panels of a double door meet (a crucifix, on the last door of the building);
- the marks of a noon line, laid across it;
- a sign over a bread stall, in a script of our own, that says "YP" from ten steps off.

Whatever is **lit, alone and symmetrical** is read as a sign. So is whatever hangs in the middle of something. Go through those first: niches, doors, the ends of axes, floors seen from above, shadows on bare walls. And
do it before the last render, not after: each of these is five minutes' work and a picture to take again.

## 4. What it will probably say

These are the findings a next building can have cured before it is shown. In the order of what they cost the Sanctum.

**Layout**

- The way is one straight line on one level. Go down and come up; turn at the doors; let the axis be seen and not walked.
- An effect has no cause in sight. Whatever is spectacular must be explained by what stands behind it.
- Rooms stand in each other where niches and alcoves were not in the plan's data. Put them in, with 0.6 m of solid behind each.
- Big courts are empty. Start the building's subject at the road: here a queue of 84 with their bundles.
- The way on is not shown. Its door is lit and unlike its neighbours, or somebody goes through it, or one line in the floor leads there; best all three.
- A long gallery keeps one beat. Break it at the middle with a room that is wider, higher and holds one thing.
- A stair of more than 30 treads has no landing; a landing has nothing on it.
- The second of two like rooms is the first in a mirror. Give it another state and another story, not other furniture.
- A bedroom is a bed in a corner. Every room has one piece it is for: put that on the axis, and the rest against the walls.

**Light**

- The air glows brown by itself (light.md, air).
- Black with nothing to hold it: raise what one can see by, never the ambient, and leave the black one edge.
- The best room is the darkest. Give the climax two layers of light, not one.
- Windows are cards. A pane sits 15 cm back from the face of the stone, has a sky's gradient on it, and lights its own reveal.
- A sunbeam ends where no opening made it. Draw the ray first, on paper, and cut the openings to it.
- What lies outside the one window that matters is a wall.

**Dressing**

- One box of props. One object in every zone that occurs nowhere else, and one set of lamps that tells whose room it is.
- The way on is a door like any other. It must be the brightest thing at the end of its aisle, and its light lie on the floor before it.
- Things repeated by a loop: storeys, robes, tools, veins in the marble. An event every few of them, not a random tint.
- Stairs whose risers were cut to fit the corner. Count them: 15 to 17 cm, and the run they need goes into the wall.
- The place in front of the building is a car park with trees. Whoever waits there needs tea, bread, somewhere for their coat, and a reason to talk to somebody.
- Shops with nothing in them. A box behind the pane, its own lamp, ten goods of one trade.
- Things that read as something else from ten metres (folded papers as petals, a mask as an egg, a capsule as a candle). Look at the thing at the size it
  has in the picture, not in its test room.
- The key that opens the last door is fifteen pixels wide. Light it alone, on its own wall, where one passes.
- People on a grid, or nobody. Groups of three to five, with a reason to be there; two in every room that has work in it.
- Statues with rough faces (pitfalls.md, geometry), and heads on foot-stones that read as urns.
