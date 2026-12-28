# The House of the Ninth Spoke: the build log

How it was made, in order, what each step taught, what was decided and why, and what is open. The method is the skill `.claude/skills/grand-interiors`; what the house is,
is in `PLAN.md`; how to run and test it, in `README.md`. The Sanctum's log (`../sanctum/NOTES.md`) is the first half of this one: what it had learned was not learned again.

## 1. In order (2026-12-28, one session, one container: 4 cores, 16 GB, no GPU)

| Hours in | What | What it taught |
|---|---|---|
| 0 to 0.4 | The owner's brief, five reference pictures, a pack of masks; the lore of the Decree, the eight Orders and bandit faction BF-11; the design in one sentence; the plan as data, audited | a heresy is a better plan than a style. Once "eight lights make white, eight dyes make black" stood, every storey had its colour, every trap its victim (the well-mannered) and the house its direction (against the hand) |
| 0.4 to 1.4 | The Sanctum's host opened by seams for a second house; nine masks as height fields; the ornament kit; stuffs; the script; the sculptor; the first temple hall | a second building needs the first one's `const` to become a `var` in fourteen places, and nothing else |
| 1.4 to 2.4 | The Kora, the Mouth, the white room, the stair inside the walls, a colour grade of the house's own | black, red and orange are the three things the tone curve cannot keep apart. A colour is chosen by what comes out at the end (section 5), not by its hex |
| 2.4 to 5.5 | Storeys two to seven and nine; beside them, as jobs of their own, the deep with its Guest, the dojo and the course, the undercroft and the quarters, the courts, the residents, the outfits | eleven zones at once share two render lanes: whoever writes the next thing while the last one renders loses nothing |
| 5.5 to 7.8 | The hill, the gorge of the eight, the tower from outside, seventy-two sounds, a walk test of the whole way | the first walk with real keys found nineteen faults, of which eighteen were one |
| 7.8 to 8.8 | The two courts and their seven different days; a shape round everything one can touch | a thing made from memory hangs in the air: 164 loose things were laid down by a probe that lets them fall |
| 8.8 to 10.9 | Undercroft and quarters joined on; every secret door walked through from both sides; the Abbot's mask taken from his tailor | two people had made his mask, and the tailor's was better |

## 2. What it weighs

`../sanctum/tools/weigh.gd` counts it; every zone built at once, as nobody ever sees it.

| Zone | Triangles | Placed parts | Lamps | with a shadow | Solid bodies | Deeds | To read or look at | Hold something | To take |
|---|---|---|---|---|---|---|---|---|---|
| the road and the gorge | 1,384,785 | 3,438 | 19 | 8 | 247 | 12 | 20 | 1 | 7 |
| gate and two courts | 1,009,764 | 8,958 | 48 | 10 | 450 | 14 | 57 | 5 | 11 |
| temple | 1,613,319 | 4,826 | 31 | 4 | 97 | 8 | 16 | 1 | 5 |
| kora, vault, bench, pillar | 2,282,562 | 6,944 | 68 | 20 | 439 | 14 | 30 | 5 | 7 |
| the Mouth | 457,255 | 894 | 31 | 15 | 117 | 4 | 8 | 0 | 4 |
| undercroft | 834,607 | 4,038 | 62 | 22 | 431 | 37 | 47 | 5 | 7 |
| the deep | 530,478 | 3,700 | 34 | 10 | 392 | 16 | 23 | 1 | 6 |
| quarters | 912,154 | 2,086 | 33 | 13 | 130 | 22 | 34 | 4 | 8 |
| dojo | 857,652 | 2,334 | 48 | 19 | 122 | 18 | 15 | 4 | 4 |
| the course | 368,154 | 1,729 | 28 | 13 | 293 | 4 | 18 | 2 | 7 |
| II, the Library of Errors | 437,078 | 1,647 | 25 | 11 | 131 | 8 | 13 | 7 | 9 |
| III, the Counting House | 482,307 | 2,169 | 12 | 5 | 139 | 8 | 19 | 2 | 10 |
| IV, the Garden | 389,847 | 2,718 | 33 | 6 | 130 | 12 | 21 | 2 | 7 |
| V, the Wardrobe | 1,063,295 | 1,933 | 45 | 12 | 110 | 22 | 26 | 2 | 15 |
| VI, the Sleepers | 941,012 | 1,434 | 29 | 7 | 73 | 8 | 24 | 4 | 4 |
| VII, the Veil | 382,478 | 1,166 | 20 | 9 | 114 | 8 | 11 | 1 | 6 |
| VIII, the Nine Abbots | 527,162 | 160 | 8 | 1 | 63 | 16 | 9 | 0 | 4 |
| IX, the black room | 304,698 | 484 | 21 | 8 | 137 | 15 | 21 | 0 | 8 |
| the outside: tower, roofs, walls, hill | 2,038,978 | 21,835 | 6 | 3 | 40 | 0 | 0 | 0 | 0 |
| **all** | 16,817,585 | 72,493 | 601 | 196 | 3,655 | 246 | 412 | 46 | 129 |

**Shown at once:** the zone one is in and what can be seen from there (`sees` and `JOINTS` in `bn_plan.gd`): two to five of nineteen, and behind a shut door none. The temple is always drawn from the
upper court, for its doors stand open.

**Time to build:** 21 s for all nineteen on four cores, headless; a zone's light bake 1 to 5 s, once. With pictures, four cores and no graphics card, a minute and a half for three zones.

**The residents:** 118 and up to 33 visitors: .09 to .28 ms a frame headless, 2.8 at the worst (when somebody dresses). A robe in cloth costs 2.4 to 7.3 ms on this machine, so three have it.

(Draw calls and triangles for each zone's heaviest view: to come with the last round of pictures.)

## 3. Decisions, and why

- **It is one walk, and its order is the creed.** One goes up through eight colours, each storey one dye, to a black room; the ninth storey's floor is worn through all eight of
  them by the only person who walks there. Nobody is told; the last lamp shows it.
- **Traps are set for good manners.** Turn the wheel the right way, kneel where a cushion is, give to the bowl, tread where others have trodden, drink what the host pours, straighten
  your hat, bow to the master: each of these is what a well-brought-up pilgrim does. Whoever looks closely sees each one beforehand (a hinge, a seam, a clean stone), and whoever
  has paid the storey its thread is let off. None of them kills: they drop, bruise, shame, and lock up.
- **Nobody who lives here uses the stairs one climbs.** A hollow pillar and a stair in the thickness of the walls join every storey; the residents use only those, so that a sworn man
  is upstairs before the visitor is, and one meets it as eyes behind a mask, a warm lamp behind a panel, and in the end as the quick way down.
- **The old man with the broom is met five times before one knows.** At the gate, in the kora, at the dojo's edge, in the white room, in the deep; never named, never pointed at. The
  broom leans by the mask's stand.
- **What the house is for lies under it, and what would end it lies on top.** The prism that the thief of the Rainbow Temple keeps on the ninth storey fits the one empty socket of the
  Ancients' ring in the cavern. The longest way in the house is the one between the two, and it is the reason to walk it twice.
- **One voice.** All the notes are the inventory of a captive who writes everything down, numbered, dry, and does not say what she thinks except by what she leaves out.
- **One hue to a zone, in the stuff and not in the lamps.** Light is fire and tallow; red paper is allowed; nothing glows but the coves of the ceilings, and, in the deep, the one
  machine that nobody here built.
- **Japan is a mood.** Many eaves over a file of stone lanterns, paper, black lacquer, a floor that sings, a moon gate. The bones are Tibetan (battered walls, the twig band
  under each eave, trapezoid window frames, columns in scale-cut cloth), Mughal (cusped arches, pierced screens, roof kiosks), Persian (the porch, the honeycomb, the coffer) and
  cholet (every ceiling a stepped wheel, each step lit from the last).
- **The wheel keeps eight straight spokes that reach the rim, and a ninth that is a sword.** A turned wheel is one bent spoke away from something else. No hooked or broken spoke, no
  nine-armed branch; and whatever stood lit, alone and symmetrical was looked at as a stranger would (one lantern's panes made a cross, and have plain paper now).
- **Whole compound, own scene.** It stands on its real place on the map (px 1038, 1552: the sun, the Giant and the year are that place's), on a hill of its own as the owner asked. It is
  not yet mounted in the open world.

## 4. Proposed, not canon

The heresy's arithmetic; the eight leaning giants and their toy towers; the names of the masks, storeys, days' business and offices; the captive's name for herself; the Guest as what the
Black Ninth drinks, and the ninth dip; that the Shadow Abbot sweeps; every number in `PLAN.md`. The owner rules on them.

## 5. What it taught

**Colour.** AgX bends hues: orange goes to red in dim light, deep blue to violet, a strong glow to white. So the house has a grade of its own (`bn_grade.gd`) which pulls the band between
red and orange back, and each zone says how much of it (`amber` in `bn_plan.gd`). Dyes are chosen by what comes out at the end: a script that puts a cloth's hex under a lamp through the
curve and prints the result saved a picture each time. Gold needs a whiter lamp than anything else.

**Black.** A black room is not a dark room. It wants an edge: a grazing light along the foot of its walls, a lamp's own hood with a line of brass, something pale for the lamp to land on. Black
cloth beside a lamp is brown. A field that glows very faintly behind black things makes them readable where no lamp could.

**A second building on one machinery.** Everything the Sanctum had as a constant and this house needed otherwise became a variable with a name beginning in `its_`; the Sanctum's own tests
were run on every such seam. Two things had to be found out the hard way: a panel's texture coordinate carries a number of its own (four shaders showed blank signs), and a static function called by
the parent is the parent's.

**What moves in the wind costs its shadow.** A hanging that sways by the clock in its vertex shader and throws a shadow makes every shadowed lamp in reach draw its whole shadow anew in each
frame. Nothing that sways throws a shadow here.

**The walk test plays the game.** It turns the wheel wrong, kneels, drinks, bows, is dropped, and says where the body landed. What it found that no picture and no flood had:
a key that only shut the caption one was reading; a door that stayed open because somebody stood in its frame; a trap that dropped one out of the world when the zone below was not loaded; a note that took
the key from the deed beside it at the one place where the deed is the end of the story (the prism, at the ring).

**Traps have to be fair to the test, too.** Each has a rule for when it lets one off, and every such rule is a branch that somebody has to walk.

**Sculpture without a sculptor.** Faces are height fields painted in numpy, figures are distance fields meshed in numpy, stones are balls cut by planes. Cloth is none of these: thin things are sheets of the
kit. Masonry of rounded discs reads as stacked shells; a slab must have split along its bed.

**A looking test must draw together what the game draws together, and stand where it looks.** Two of the zones decide by the visitor's own place which neighbours they show. Asked with nobody there, the
test reported seven hundred holes in one passage that had none; and with each zone alone it passed what only two together get wrong: the shell's black podium drawn right across the course's last door, its
front wall across the shoe room, the temple's floor across the opening in the Abbot's ceiling, a gate whose two leaves belonged to the zone that is not drawn from the other side. A wall is a line from above, so no
flood sees it either: `krator/look_audit.gd` now asks as well what one goes *through sideways* (`across`, on in this house's walk test, off in the Sanctum's).

**"Joined" is no proof of a way.** The stair inside the walls was joined to everything from the first day, by the guests' stairs: ledges of its hulls, a slab in the pillar, a missing sill and a post in every one of
its own seven doorways went unseen until the test asked for a *short* way between two stops (`--part=house`).

**A picture does not show what is inside out.** The palate of the Mouth and its tongue were turned the wrong way through every picture: what lay behind was dark red, too. So were the gilt lip of every coffer, the
edge of the Abbot's table, the insides of bells and hoods, a boat, the coals of a brazier. Three rules found them faster than eyes: an inside runs from its rim down to the middle, an underside from the middle out and
down to the rim, an outside from its foot up to the top; a script that reads the profiles lists every one that falls. What a room is, in letters, out of its triangles (`../sanctum/tools/peep.py`: a view; `floor.py`: a map of what one
would step on) showed in a minute a metre-wide hole at each of the cavern's two doors, which no picture had, because it is dark there.

**The kit's openings have habits.** One that is higher than its wall gets no lintel; one with a stepped head has a plain box for a body; a frame over a wall that steps back is hollow behind; a sill is laid at exactly the height
one says, in the plane of the floor that was there already; a reveal ends where the wall does, whatever depth one asks for.

**A cure lands beside something.** Every round of cures made two or three new faults, most of them a face a millimetre from another. The same tools, the same evening. And a checker that ends with code 0 has not said that it
found nothing, nor is yesterday's list today's: look into the file, and at its hour.

**Fire needs range.** A flame whose colours are all about 1 comes out of the tone curve as parchment. What is hot must be ten times as strong as its edge, and only its small heart hot; coals are a dark crust with thin cracks.

**Few robes need cloth.** Every figure within seven metres had its robe simulated, two to seven milliseconds each. Three are enough, the nearest three: the first rule that was tried kept the first three in the list, and its own test said so.

**What is lit, alone and symmetrical is read as a sign.** Look at every such thing with the eyes of somebody who has not been told.
