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
| 10.9 to 14.5 | The outfits come home (fourteen hours of another worker's, beside all this); the looking tests group by group, four rounds of cures; the Sanctum proved unharmed | a shared test run in passing (the Sanctum's own walk) failed, and it was the test's better choice of a place to stand that had found two deeds on one heap, twelve hundredths apart. Compare with a copy of the project as it was, and swap the files one at a time |
| 14.5 to 17.5 | The hundred and eight standard views, and what each showed: the stairs that read as quilts, the valley put out by an open porch, a hill like a curtain; a second layer for the kitchen, the wash house and the maskmaker | a list of rooms "built" is not a list of rooms looked at |
| 17.5 to 17.8 | For the first time the whole house in one flood and one walk | six floods of its parts had skipped every cell that lies beside a passage (they are in no room's outline) and one mask that was two: see section 5 |
| 17.8 to 18.8 | The rest of the views, room by room; the notes in a row; the air of fifteen rooms; lamps asked whether they pass through walls | a question that no test had put yet found four lit rooms with no lamp in them |
| 18.8 to 21 | The sleepers' storey hung anew; the Ancients' machine given a skin; chalk, snow, sticks, boots; which lamps draw their shadows again in every frame, and what makes them | two of the dojo's eight moving limbs had been thirty kilometres under the house in every picture of it, and no picture, flood or walk had said so |
| 21 to 24.5 | Whose light stops at whose border, whose walls stand in whose rooms, what a standard view leaves out, what nobody can see; the sleepers hung in pale wool, each with his face, his sword and his wick by the wall; the finished outfits in the house for the first time | what no test has asked yet is wrong somewhere. Four new questions, and each found between ten and forty places on its first evening |
| 24.5 to 27 | All the standard views once more, frozen, seven with people in them; sheets the house drew of itself; then a stranger's hour with them | see section 6. The five things the stranger asked nobody to touch were worth as much as the sixty to be cured: they said what the house is about |
| 27 to 37 | The second draft: sixty findings given out by place to five workers at once; then the light that each room throws back, reckoned anew for the whole house; one command for its pictures, one for its tests; handed on to somebody with a graphics card | a cure uncovers. Behind the haze lay a hole, behind the hole a lamp that shone through a floor, and when that was stopped a library stood in the dark |
| 2026-12-29 (GPU pass, RTX 5060 Laptop) | First real-GPU verification on NVIDIA GeForce RTX 5060 Laptop GPU (8 GB): `white_sun.gd` proved (13/260 unclamped → 0/260 clamped); `bn_bounce.gd` inactive `VoxelGIData` GPU streaming cut VRAM from >9.5 GB to `4,628 MB` (`15×–26×` faster); direct-listened & fixed 4 of 72 tracks in `bn_audio.gd`; adopted `"once": true` bounce across 7 more zones; rendered all 122 views + 34 people scenes at `1280 x 720` and all 7 drawings; fresh blind second critic (`38` findings); single cure round verified side-by-side (`v2` vs `v3`, `p2` vs `p3`), `1600 x 900` RTX `frame_time.gd`, and 122-view sign audit | streaming inactive `VoxelGIData` off GPU saves an 8 GB card from PCIe paging; an interior `VoxelGI` box protruding even `0.5 m` past an outer wall turns that facade flat black; lowering a lamp's direct `energy` shifts `sn_light.choose()` unless `gi` compensates; a narrow `bright_day_k()` curve turns midday lanterns matte while preserving dusk frames bit-for-bit |

## 2. What it weighs

`../sanctum/tools/weigh.gd` counts it; every zone built at once, as nobody ever sees it.

| Zone | Triangles | Placed parts | Lamps | with a shadow | all round | Solid bodies | Deeds | To read or look at | Hold something | To take |
|---|---|---|---|---|---|---|---|---|---|---|
| the road and the gorge | 1,491,347 | 2,933 | 22 | 10 | 9 | 235 | 12 | 20 | 1 | 7 |
| gate and two courts | 1,097,604 | 8,099 | 52 | 11 | 9 | 456 | 14 | 59 | 5 | 11 |
| temple | 1,821,123 | 4,623 | 38 | 7 | 3 | 100 | 8 | 17 | 1 | 5 |
| kora, vault, bench, pillar | 2,285,080 | 5,804 | 85 | 20 | 10 | 440 | 14 | 34 | 5 | 7 |
| the Mouth | 478,296 | 929 | 32 | 16 | 2 | 131 | 6 | 8 | 0 | 4 |
| undercroft | 939,165 | 4,484 | 79 | 25 | 3 | 466 | 39 | 52 | 5 | 7 |
| the deep | 616,805 | 3,920 | 41 | 11 | 1 | 399 | 17 | 27 | 1 | 6 |
| quarters | 1,028,398 | 3,140 | 40 | 14 | 0 | 159 | 24 | 40 | 4 | 8 |
| dojo | 873,237 | 1,942 | 48 | 22 | 0 | 124 | 18 | 15 | 4 | 4 |
| the course | 433,171 | 1,898 | 35 | 18 | 0 | 305 | 4 | 20 | 2 | 7 |
| II, the Library of Errors | 506,247 | 1,779 | 44 | 15 | 0 | 149 | 8 | 30 | 7 | 9 |
| III, the Counting House | 476,244 | 2,051 | 18 | 5 | 0 | 141 | 8 | 19 | 2 | 10 |
| IV, the Garden | 537,787 | 2,003 | 57 | 7 | 0 | 156 | 12 | 23 | 2 | 7 |
| V, the Wardrobe | 1,132,542 | 1,769 | 55 | 12 | 0 | 130 | 22 | 26 | 2 | 15 |
| VI, the Sleepers | 1,101,323 | 1,026 | 54 | 18 | 0 | 74 | 8 | 27 | 4 | 4 |
| VII, the Veil | 411,538 | 886 | 29 | 11 | 2 | 114 | 8 | 11 | 1 | 6 |
| VIII, the Nine Abbots | 645,447 | 672 | 14 | 4 | 1 | 69 | 18 | 10 | 0 | 4 |
| IX, the black room | 514,212 | 590 | 26 | 10 | 2 | 146 | 17 | 25 | 0 | 8 |
| the outside: tower, roofs, walls, hill | 2,254,104 | 19,813 | 74 | 3 | 0 | 153 | 0 | 0 | 0 | 0 |
| **all** | 18,643,670 | 68,361 | 843 | 239 | 42 | 3,947 | 257 | 463 | 46 | 129 |

**Shown at once:** the zone one is in and what can be seen from there (`sees` and `JOINTS` in `bn_plan.gd`): two to five of nineteen, and behind a shut door none. The temple is always drawn from the
upper court, for its doors stand open.

**Time to build:** 21 s for all nineteen on four cores, headless; a zone's light bake 1 to 5 s, once. With pictures, four cores and no graphics card, a minute and a half for three zones.

**The residents:** 118 and up to 33 visitors: .09 to .28 ms a frame headless, 2.8 at the worst (when somebody dresses). A robe in cloth costs 2.4 to 7.3 ms on this machine, so three have it.

**What each part costs at its heaviest standard view.** Counted by the engine with the software renderer, 28 and 29 December, shadows and people included; milliseconds only a card can say (`tools/shoot.py costs <folder>` prints this table for the pictures in a folder).

| Zone | Its heaviest view | Draw calls | Triangles, millions | Textures, MB |
|---|---|---:|---:|---:|
| gorge | 07 gate front | 6,025 | 12.3 | 1,997 |
| court | 16 lower court, market day | 5,869 | 12.9 | 2,134 |
| temple | 21 porch, looking out | 6,558 | 14.6 | 2,125 |
| kora | 34 hollow pillar | 3,875 | 12.8 | 2,587 |
| mouth | 40 bridge | 4,714 | 10.0 | 2,078 |
| s2 | 42 library from the south | 5,472 | 12.7 | 2,157 |
| s3 | 46 the balance | 2,034 | 2.2 | 2,420 |
| s4 | 54 outside stair, down | 5,664 | 9.2 | 2,285 |
| s5 | 55 wardrobe | 6,749 | 7.2 | 2,161 |
| s6 | 59 sleepers | 9,290 | 9.4 | 1,860 |
| s7 | 64 veil, kneeling | 2,624 | 4.3 | 1,958 |
| s8 | 69 white room from the side | 2,540 | 5.1 | 1,972 |
| s9 | 76c morning over the courts | 3,964 | 5.8 | 2,595 |
| under | 81 the keeper | 2,791 | 4.9 | 2,976 |
| deep | 89 the Guest from above | 998 | 1.9 | 1,713 |
| quarters | 93 chant hall | 2,216 | 3.7 | 2,437 |
| dojo | 98 training hall | 2,143 | 3.0 | 2,305 |
| course | 102 the blink | 3,134 | 7.8 | 2,338 |

The five to look at first on a card are the sleepers, the wardrobe (its glass behind glass), the porch looking out over the whole gorge, the gate's front, and the lower court on market day. The memory is that of one load of three to six zones with the textures unpacked (`KRATOR_VRAM=none`, which the software renderer wants); in play all nineteen are loaded, for a zone out of sight is hidden and not let go (`sanctum.gd`), and on a card `krator/kmat.gd` packs the stones to about a quarter.

**Measured on a real GPU (2026-12-29, NVIDIA GeForce RTX 5060 Laptop GPU 8 GB, Godot 4.7.2-stable Forward+).**
Before streaming inactive `VoxelGIData` off GPU (`bn_bounce.gd`), all 39 baked `VoxelGI` boxes stayed resident even on hidden zones, overflowing 8 GB VRAM (~9.5+ GB) and causing `15×–26×` PCIe-paging stalls. Detaching `v.data = null` on inactive boxes (cached in GDScript RAM, reattached on demand for ≤ 6 active boxes) plus capping mirror `positional_shadow_atlas_size = 512` and staggering secondary mirrors (`bn_crooked.gd`) dropped full-house VRAM to **`4,628 MB`** (`5,133 MB` pre-cure).

*Per-zone heaviest RTX `1280 x 720` view (`shoot.py costs` across merged `v2`/`v3`):*

| Zone | Its heaviest view | Draw calls (w/ shadows) | Triangles, M | Textures, MB |
|---|---|---:|---:|---:|
| gorge | 07 gate front | 6,176 | 11.4 | 1,907 |
| court | 16 lower court market | 4,537 | 8.9 | 2,197 |
| temple | 21 porch looking out | 6,129 | 11.6 | 2,197 |
| kora | 34 hollow pillar | 2,774 | 5.9 | 2,916 |
| mouth | 40 bridge | 4,489 | 7.7 | 1,881 |
| under | 85 vats from the gallery | 2,053 | 2.8 | 1,668 |
| deep | 87 quiet | 1,497 | 3.3 | 2,324 |
| quarters | 94 comb | 995 | 0.8 | 2,027 |
| dojo | 99 dojo the far end | 988 | 0.8 | 1,722 |
| course | 108 course from the gallery | 1,906 | 5.6 | 1,871 |
| s2 | 42 library from the south | 4,289 | 5.8 | 1,890 |
| s3 | 46 counting house the balance | 4,520 | 5.0 | 1,680 |
| s4 | 52 garden south | 2,591 | 4.6 | 1,642 |
| s5 | 56 wardrobe the audience | 8,530 | 3.6 | 1,704 |
| s6 | 61b sleepers the shrine | 896 | 1.7 | 1,607 |
| s7 | 64 veil kneeling | 2,557 | 5.6 | 1,785 |
| s8 | 69 white room from the side | 2,514 | 6.2 | 1,818 |
| s9 | 76 morning | 4,092 | 9.5 | 1,833 |

*Full-house `1600 x 900` frame times (`sanctum/tools/frame_time.gd`, all 19 zones loaded + 151 residents, post-cure `4,628 MB` VRAM; `07_gate_front` from the pre-cure 23-view run at `5,133 MB` VRAM was `17.24 ms` GPU / `18.49 ms` frame):*

| View | Card, ms | 95% | Engine, ms | Frame, ms | Drawn | For shadows |
|---|---:|---:|---:|---:|---:|---:|
| 59_sleepers | 31.39 | 32.03 | 7.98 | 31.84 | 3,451 | 6,500 |
| 55_wardrobe | 30.85 | 31.39 | 7.18 | 37.16 | 2,952 | 9,413 |
| 102_course_the_blink | 29.49 | 30.41 | 3.28 | 30.39 | 1,162 | 2,252 |
| 93_chant_hall | 25.54 | 27.72 | 3.46 | 26.41 | 1,672 | 570 |
| 23_hall | 24.79 | 25.81 | 2.70 | 25.65 | 1,402 | 779 |
| 42_library_from_the_south | 23.01 | 24.10 | 2.08 | 25.03 | 1,044 | 1,304 |
| 88_guest | 21.16 | 24.09 | 1.21 | 22.60 | 529 | 175 |
| 16_lower_court_market | 21.08 | 22.83 | 4.97 | 46.62 | 1,796 | 3,969 |
| 49_garden | 20.28 | 21.42 | 1.43 | 20.87 | 1,129 | 770 |
| 71_black_room | 19.12 | 20.34 | 2.30 | 20.02 | 957 | 567 |
| 63_veil | 19.09 | 20.04 | 2.16 | 19.76 | 1,199 | 203 |
| 98_dojo | 18.79 | 19.67 | 3.27 | 19.27 | 1,852 | 718 |
| 45_counting_house | 18.72 | 19.97 | 2.69 | 19.26 | 1,647 | 727 |
| 107_course_the_bell | 18.38 | 19.91 | 1.39 | 20.05 | 485 | 366 |
| 54_outside_stair_down | 18.33 | 19.50 | 7.67 | 20.24 | 2,638 | 7,728 |
| 77_where_one_falls | 14.35 | 15.70 | 0.88 | 15.23 | 524 | 7 |
| 68_white_room | 13.46 | 14.07 | 1.12 | 13.96 | 548 | 127 |
| 35_mouth | 13.17 | 13.75 | 0.69 | 18.24 | 512 | 25 |
| 82_store | 12.52 | 14.00 | 2.45 | 13.39 | 1,638 | 265 |
| 21_porch_looking_out | 12.37 | 13.42 | 5.11 | 17.90 | 1,892 | 4,980 |
| 27_kora_what_was_taken | 11.08 | 12.23 | 1.51 | 11.90 | 975 | 30 |
| 84_vats | 10.27 | 11.92 | 1.00 | 11.04 | 592 | 95 |

Note: during full-crowd zone swaps and `frame_time.gd` transitions, Godot logs a harmless engine error `ERROR: geom->softshadow_count==0 - BUG!` from off-limits `godot/krator/sim_crowd.gd:_far_swap` (left untouched per perf-branch freeze; tracked for post-merge cleanup).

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

**What nobody can see is not in the house.** Eleven white faces hung behind a quilt, because each had been tilted by four degrees about a frame whose origin was at the floor, 1.6 m below it. The heap of needles
that a note speaks of stood inside the cavern's rock, with its broom and two stools; a lamp burned in the crag by the bridge, and only its light was to be seen; two coils of rope hung under their floors, since a coil of that
kind has its nail at the top. The looking test had printed all of them for a day, among six thousand faces that are hidden behind their own neighbours. Now it names the things of which *nothing* is seen (`whole:` in
`--part=unseen`). Nineteen were faults; the fifty that are left are hidden rightly: boards that throw shadows, goods behind goods, what a roof covers. A list that is too long to read is no list.

**An image of dark things before a dark ceiling does not read.** The sleepers were in black, in black nets, under black beams, and the best room of the house was a blue box. In undyed wool, in the same nets, with the moon on
the floor under them, they are what one sees first; and their faces, swords and folded blacks by the wall say what they are when they are awake.

**A hall with an open door is seen through from its far end.** The temple's door stands open day and night; the yard behind it was drawn from thirteen metres off, and from the wheel one looked into nothing.

**The light of one zone stops at its border.** A lamp shines on its own zone and on people: whatever else stands before it stays black, a door's other leaf, the rock beside a bridge, a wall one metre off. Nobody looks for that
where a lamp hangs. `../sanctum/tools/borders.py` sends rays out of every lamp and says what of a neighbour they fall on; forty-one lamps were let through (`lights_too`), and those without a shadow got one, or they would have shone
through the neighbour's walls.

**A cure lands beside something.** Every round of cures made two or three new faults, most of them a face a millimetre from another. The same tools, the same evening. And a checker that ends with code 0 has not said that it
found nothing, nor is yesterday's list today's: look into the file, and at its hour.

**Fire needs range.** A flame whose colours are all about 1 comes out of the tone curve as parchment. What is hot must be ten times as strong as its edge, and only its small heart hot; coals are a dark crust with thin cracks.

**Few robes need cloth.** Every figure within seven metres had its robe simulated, two to seven milliseconds each. Three are enough, the nearest three: the first rule that was tried kept the first three in the list, and its own test said so.

**Test the whole of it at least once.** Nineteen zones headless take 2.2 GB and fifty seconds to flood, two minutes to walk; that had been thought too much, and so parts were tested for sixteen hours. The first
time all of it ran it found a sleeper in his own cushions and a way to supper that led through a table (both in places that a run of parts leaves out, because they lie beside a room and not in one), and that the Maskmaker's
plain mask and the Abbot's were one flag: whoever had tried on the first on the ground floor found the stand at the top bare. No part of a house can show that.

**A way that is free down its middle is not a way that is free.** The flood sweeps every link of the residents' graph once, along its axis, with the furniture that always stands there. People keep to a side,
give way, cut corners; and on Firaiḍē there are nine tables in the yard. So a week was let go by, two minutes at a time, and everybody who was on his feet was asked what he stood in (`--part=folk`, 77,262 places;
`--part=week` for the yard with its tables, wet cloth, loot and beasts). A dozen customers came to the tables through the tables; the old man swept through a column every morning; two men went down to the Guest by
way of the vat's wall, which had been laid as one line because "nobody sees it there", in the week before there was a stair in the vat that everybody sees. The first run took a minute.

**A way round something is drawn on a map, not in the head.** The way round that table was first laid by the drawing, straight into two baskets and a stove. `flood_map.gd` prints the floor in letters in ten seconds.

**Whoever steps into the open goes on having the air of a room.** The porch's air was written as that of a room with a window (`pane`), and the whole valley before it went black. And a hill whose height jumps by twenty metres from one
square of its grid to the next stands over the wall like a curtain: it needs a slope, or a face of its own.

**One sheet of rock, twenty times side by side, is a printed cloth.** Shift it by a slow noise and mix it with a second at another scale. And heaps that are laid in rings round their middle draw the scan out into ribs: lay it from above.

**The air glows by itself, and in brown.** The engine lets the fog glow with a room's bounced light, at more than half its strength if nobody says otherwise. The skill's own list says .1 for a small room and .2 for a lit one; it had been
read, and not done: eighteen of nineteen zones ran at .6 until the temple's hall was looked at with nothing else in mind.

**Two people made his mask, and the shared stool was too low.** Whatever several hands use must have one maker and one measure: the seat at 43 cm, the mask the tailor's, the colour of an Order out of one table.

**What is lit, alone and symmetrical is read as a sign.** Look at every such thing with the eyes of somebody who has not been told.

**Read all the words in one sitting.** Room by room every note was right. All thirty thousand words in a row (a script writes them out in walking order) contradicted each other a dozen times: twenty-seven sleepers and sixty-four,
a captive woman with a man's pockets, one inventory number on three things, one broom a year or two. A visitor reads them in that order.

**A lamp whose shadow knows only some things shines through everything else.** Lamps that throw one figure on a wall draw only what is marked (`casts`), and the walls are not. Four rooms were lit through their walls: the porch by the
great fire of the temple, the armoury by the dojo's floor lamps, the first cells by the quay's fire, the Comb by the chant hall's. A marked board inside such a wall stops them, and the lamp test asks this now (`its_casts`). One
lamp stood in the middle of a rock: `../sanctum/tools/lamps_in.py` shoots two hundred rays from each and counts how many meet the back of something.

**What is carved from the front is a plank from behind.** The Mouth's teeth are a relief; whoever stands on its tongue looked at an edge eighteen centimetres deep. They have backs now, and gums.

**A heap is made of its things.** Gilt leaf on a mound is sand from four metres off. What says money is the edge of each coin, its own slope and the dark between: a picture of fourteen hundred of them, thrown by a seed
(`tools/make_coins.py`), and real ones strewn where the mound ends.

**Land is not cliff, and snow is not height.** Heights on a grid make a cliff a row of planks set on end; it needs a sheet that stands (`bn_crag.gd`). And snow laid by height and slope alone ran down the walls of the hollow like icing: on
steep rock it lies along the beds.

**A view is drawn with all it looks into.** Two of the standard views showed a black door because the room behind it had not been asked for. A fault of the picture, looked for in the house.

**What turns while nobody looks should stand still.** A lamp keeps its shadow until something moves in its reach; then all that stands there is drawn again, six times over for a lamp that shines every way. The temple's wheel did that
to the kora next door, a balance to its counting house, fourteen leaves in the wind to a garden: more than half of all that was drawn. A room asks now whether it is being looked at (`watched`, `seen_through` in `bn_zone.gd`). A doorway in
view is not yet a thing seen through it: the line from the eye to the thing has to pass the opening. And a leaf whose shader reads the clock where it places its corners counts as moving, blown or not; read
through a function of its own (`float clock() { return TIME; }`), it does not, and the garden's leaves may still throw the shadow they had.

**A lamp wakes for whatever its light is meant for.** The sleepers' storey asked for 9,700 draw calls and showed 1,900. One man turning over in his net woke every lamp of the storey under him, with two hundred coats in their reach: his
shadow lay on the layer of all people, and so do the lights of every room. What a lamp's shadow leaves out does not help (measured on one lamp and sixty boxes: its *light's* mask decides). A shadow lies on the layer of its own room now
(`under_him` in `bn_folk.gd`), and on the eight storeys nothing wakes a lamp any more but the storey's own people.

**A clock that has not begun stands in the past.** "Not yet" was written as 99 seconds *from now*, and the formula squared it. Whoever loaded the house and walked to the dojo within two minutes missed two limbs of eight. The walk
test lets two minutes pass in every zone and asks each drawn thing whether it is still among its own rooms.

**An image must be there on the night one comes.** The storey of the twelve sleepers was photographed by itself, and was full. In a visit that begins at the gate one gets there at two in the night after the great raid went out, and there were two of
them at home. Ask the plan of the week who is in a room at the hour at which it will be seen.

**A trap wants somebody who springs it.** The disc in the white room dropped whoever bowed, and one asked how it knew. Behind the wall there is a landing now with two holes at the height of a man's eyes, a leather pad, a handle, and half a loaf.

**Light leaves a room by the box it was baked in.** A box that reached forty centimetres past its wall gave every tread of the dark stair behind it a white end. Black lacquer beside a thin wall shows the bright room on the other side along
its edges. And the kit's window pane, laid round a loaf as a bell of glass, is milk.

**A machine without a skin is a balloon.** The Ancients' ring was smooth, and from a metre off it was inflated. With lines of growth, pits and one crack it was turned wood; with the lines nearly gone and a brown band where forty years of hands have
pushed it, it is ivory. All of it is written in the shader and fades with distance.

**Stand where the thing is used.** From the platform at the ring one saw its nine lights and not the socket one had carried the prism to: the rail was at the height of the hands and the socket under it. A step of forty centimetres.

**Small things in a row are read before they are counted.** Six gilt flowers under a bed were six eyes, and sixty strokes with a stroke across them were sixty little crosses. The flowers have petals, and the strokes go down and up.

**A word that nobody listens to fails in silence.** For two rounds the pictures of the ninth socket asked for `low=8`, and nothing in the house knew the word. The picture was only wrong, not refused.

**A wall beside a burning lamp was black, because the lamp was another zone's.** Four lanterns hang on the outside stair, and the face of the tower between them stayed black; two rounds had looked for paler things to put there. A
lamp lights its own zone and people, and that wall is the tower's. `../sanctum/tools/borders.py` goes out from every lamp and says where the first thing it meets belongs to somebody else: thirty lamps in twelve zones. They are let
into the neighbour now (`lights_too` in `bn_zone.gd`). And a lamp that is let in goes through the neighbour's walls as well: six of the thirty needed a shadow or a board, and the lamp test had not asked other zones' lamps until then.

**A shut door hides from every picture and from every test what stands behind it.** The tower's own outer walls ran straight through the dojo's hall, the lobby of the nine pegs and two doorways: from the yard, with the leaves open, one
would have seen a black wall across the room until one stepped in and the zones changed. A side of the tower's foot, which nobody can see from outside, hung across the temple's nave from eight metres up, over the wheel and
the idol's head, for whoever came in by the porch. Rooms had been photographed with the outside away and the outside with the doors shut. `trespass.py` asks of every room whose things stand in it, from floor to ceiling; and
the other way round, a yard seen through a door had no roofs. `view_zones.gd` and `view_miss.py` ask the same of the standard views: what would the game draw here that this picture was not given.

**Four lamps stood inside solid piers,** and the tool that looks for that had been asked with a threshold that let them pass: only a fifth of their rays met the back of something, the rest came out through the open
top. Ask a new tool once without a threshold, and read the whole list.

**Gold as pale as gold is, is popcorn from five metres.** A leaf of gold under a white lamp is nearly white. A heap wants the colour of its shadows, a deep one, and only the edges of the coins bright.

**Snow lies where the wind leaves it:** along the foot of a wall, in a corner, on a window's hood, on the open side of a tread, with a ragged edge. Ovals in the middle of a floor are spilt plaster. And a black stair needs it: nothing else
out there is pale enough for a lantern to land on.

**Forty letters without gaps are one pale shape.** Many sheets on a wall want air between them, three or four papers, and each its own turn. Teeth that are round at the gum are gourds on a string: from behind, a front tooth is a shovel.

**A stuff knows by itself which way is up.** On the dyeing day eight widths of wet cloth hung in the lower court like panes of glass with swirls in them. They had been
given the dye's own material, which is written for a vat: it takes its light from above whatever the mesh says, and its skin goes round with the clock. Wet cloth has a shader of its
own now (`bn_wet.gdshader`), and `sanctum/tools/lying.py` asks every face that stands whether its stuff was made for lying down. It found nothing at first, because the dump it reads
leaves out what is hidden, and on a Monday the cloth is: `--hidden`.

**His mask was a cloud of sparks.** Black lacquer shows nothing but the shine on it, so everything rests on that one highlight, and from four metres it came apart into sixty burning
points. Two causes, and the first one found was the smaller. The figures' textures are read at run time, and the engine makes no smaller copies then (`krator/glb_mips.gd` says so, and does
it for props); the project had left characters out on purpose, for the graphics memory. And the tailor had put a clear coat over the lacquer, which looks right under a sun: the engine draws every clear
coat as a mirror, whatever roughness one gives it, so that a lamp a metre and a half off is one burnt point on each wrinkle. A bench settled it in a minute (his head, the lamp,
twelve pictures, one layer of the stuff switched off in each) after two rounds of guessing at the lamp had not. `KCharFigure.mips` and `.coat` are switches, as they were for everybody else.

**A light that is all highlight, and only for people.** The lamp in the bowl was made broad and strong so that the mask would catch it, and burnt a white bar into the polished floor. Two
lamps in one place now: the fire, which lights and has no shine, and one of a twentieth of its strength whose highlight counts twelvefold and whose mask holds the people's layer alone.

**Sit where the public sits.** At the Turning the Abbot stood behind his fire, masked, with the giant's eight arms for a shadow, and from the mats one saw the back of an officer.
The three of them had been set out by a man who was looking at the plan. Now they kneel two and two with a gap in the middle, and since that makes four places, the fourth is empty,
which has become the best thing about the evening.

**One list for all the pictures.** Nine shells that wait for one lock are served in no order at all. One text file, read anew for every job, can be put in another order while it runs; the most telling picture is always the next one.

## 6. The critique, and the second draft

A fresh agent got the brief of `critique.md`, 109 pictures and seven with people in them, and the plan to be opened last. Two hours later there were sixty findings with the pixel where each could be seen, fourteen on the
drawings, a mark for every zone, and five things not to be touched. What became of each stands in [DELTA.md](DELTA.md). The sixty were given out by place, not by kind, to five workers at once (ground floor and top; outside; lower
tower and school; upper tower; below), layout first, then light, then dressing; each finding was looked at in its own picture before it was believed, and each cure laid beside the picture the critic had seen (`pair.py`).

**The maker knows what it is; so he cannot see it.** Of the ten findings that broke the place not one was on the maker's own list. Six of them were the things the whole walk turns on: the god, the lift, the ninth vat, the lord in his chair, the
crystal, the crown. He had looked at each of them a dozen times and had seen what he meant.

**Of thirty "lights without a lamp" most were honest, and only their lamp was out of the picture.** `whose_light.py` names, for a pixel, the lamps that light it and by how much. An honest light whose cause nobody can see is a fault all the same: show the
lamp or drop the light. What was left were cold pools beside warm lamps: lamps that hang a hand's breadth from a wall burn out the little cubes in which the engine keeps a room's bounced light, and a burnt cube is ice-blue
(`Light.clear_of` keeps lamps that near out of the bake, and the room gets its bounce from the others).

**The haze was our own.** For a day the air of the temple was thinned, setting by setting, and stayed milk. It was a light drawn into the air by hand, the wheel's spokes as beams of dust: a third of it is left. Trying one room in several lights in one load
(`moods.gd`) found it in ten minutes: switch off what one does not suspect.

**When the haze went, there was a piece of evening sky under the god's elbows.** From the hall's far end one looks through two doors into a zone that was drawn only from twenty metres off. The haze had hidden that, too. A cure uncovers.

**A shadow is five to twenty times larger than the thing that throws it close to a lamp.** The wheel's spokes, 5 cm wide, gave bars of a metre. What one sees throws no shadow now, and a double that nobody sees, with spokes a third as wide, does.

**The burnt points on a polished floor are the lamps themselves.** `mirrored.py` takes a pixel, turns the ray at the floor and names the lamp it meets. Lower that one's shine, not the floor's.

**A face of glass, made of the lamps before it.** The god had an egg for a head. A mirror that bulges shows everything in front of it, small: two trees of lamps and a crescent of seventeen on his table are his eyes and his grin, from where one first sees him; from the
table one is in there oneself. The mirrors had to be told that lamps belong in them (they lie on a layer of their own), and that somebody stands before them: a visitor of this house had thrown no shadow and had no image for the whole of the first draft.

**The same mirror on its back is water.** The first try was cut by its corners, two triangles that end where the camera's sides cut them. It is cut as a polygon now.

**A map as smooth as its heights is whipped cream.** The Sultanate on the Abbot's table had come from the scale model, and at one metre it was icing. Ridges and rain were cut into it, and it was laid in four sands: white, yellow, ash and coal.

**Things in a drawing are stone or air, and somebody has to say which.** Walls here have one face, the one that looks into the room, so a cut through the house was lines on black, and nobody could tell night from masonry. `solid.py` asks each line of the cut which side its air is on,
votes along rows and columns, and takes the plan's rooms for the rest. It found, in passing, a crawl that opens into the void behind the walls.

**The visitor who looks at a leaf that stands open sees both of its sides,** and the key took the word that belongs to the other one. A use can say which way it faces now (`front`).

**The light of a room lay in the storey above it.** A pale strip in the stair inside the wall, beside the white room, led to the engine's own shader, and that to the house's oldest fault. A box of bounced light is
larger than it is written (its short sides are rounded up to a half or a quarter of the longest); a wall takes the light of two boxes and no more, by whether its mesh's bounds touch them; outside every box there is none.
So the wardrobe had 57 % of its room in the garden's box, the sleepers 63 % in the wardrobe's, the counting house 75 % in the library's; the undercroft, one mesh a stone through six rooms, had whichever two were
built first; and eight rooms had no box at all, the Abbot's black room among them, which a second call for its little cupboard had put out. No picture had said so. They were dark rooms in a dark house, and the
critic wrote "its second illness is light". Now every box is as large as it says and ends inside its own walls, each zone's meshes are cut by its rooms (`sn_kit.gd`, `apart`), somebody chooses before every
picture which boxes are lit (`bn_bounce.gd`), and a test stands in each of 54 rooms and asks whether its own light is lit there, and no other's (`--part=bounce`).

**And then the library was dark.** What had lit its ceiling were the counting house's lamps, through the floor. A leak that is stopped is a lamp one has to buy.

**A lamp may shine for thirty-six others.** The engine takes thirty-two lamps into a volume; a zone has up to seventy. So a few bounce for their neighbours as well (`sn_light.gd` `choose`), and one of those was a wick on the floor of the kora, a hand
from the wall: a white square in the volume, and on the polished floor a pale blue pool that three cures had not reached. The strongest of a group stands for it now (`Light.strongest`), and what burns a hand from a wall does not bounce at all.

**The new light filled the old shadow.** The lord behind his silk is a shadow two metres high. When his room got its own bounced light the silk got it too, and he was gone. A cloth on which somebody's shadow is to be seen must take next to nothing of
what a room throws back (`bn_hang.gdshader`, `thrown`).

**What stands there a hundred times was baked twice, the second time in white.** `VoxelGI.bake` takes the copies of every visible MultiMesh along by itself, whatever its `gi_mode` says, and cannot read their shader. So beside each lamp, stool and jar in its own colour (the stand-in that
`sn_light.gd` makes) there stood a chalk white one: greenish milk on every polished floor. `"once": true` in a box's spec hides them while it is baked. The room gets five to twenty-five per cent darker, for the milk was light; a third more of the box's energy gives that back in the right colours.

**The mountains wore the yard's fog.** The engine's haze is one density for all distances: made for ninety metres of courtyard, it took seventy per cent of the light over four kilometres, and its colour up here is nearly black. So the ring of mountains was brick by day and a sheet of slate by night, whatever was
done to its rock; and it looked different from round to round, because the host keeps the haze's colour of the first place one stands in (`sanctum.gd`, `_air0`), and whoever began at night had black haze all day. The land reckons its own light and its own air now (`bn_rim`, `bn_white`, `bn_air`), and the engine's haze
is off wherever the shell is loaded. The courts lose nothing by it: two of 255 at most.

**A thousand honest lines hide a dishonest one.** From the crown the looking test named "open sky" in hundreds of places, and it was right: the sky was there. Two of them were a hole in the roof of the nave. A test's list that is accepted unread is no test. `open_below.py` asks only for lines
that go down.

**The empty light in the store.** The bake is kept under a name made of the room's own geometry. A test run without a renderer baked as well, got an empty volume from the engine and kept that: three times
the whole house, before anybody saw it. The next real run between the same walls would have found it there and been content, and the house would have had no bounced light until somebody moved a wall. Nothing is baked
without a renderer now, and an empty volume counts as none (`sn_light.gd`; the Sanctum had the same fault).

**What the real GPU and second critic taught (2026-12-29).**
- **Inactive `VoxelGIData` stays resident on the card.** Thirty-nine baked `VoxelGI` boxes across nineteen zones held >9.5 GB in VRAM even when hidden, stalling an 8 GB RTX 5060 `15×–26×` via PCIe paging. Detaching `v.data = null` on inactive boxes in `bn_bounce.gd` while caching `VoxelGIData` in GDScript RAM cut VRAM to `4,628 MB` with zero visual change.
- **A bounce box half a metre outside a wall turns that facade black.** The gatehouse box (`z = 39.8 ± 6.3`) poked `0.5 m` past the south wall and turned `19_upper_court_looking_back` into a flat black slab. Pulling it strictly inside the walls at an exact `2:1:1` power-of-two ratio (`22 × 11 × 11 m`) cured `19` completely (dropped off `dark.py`).
- **Midday lantern shutoff without touching dusk.** Splitting exterior lanterns and stone lanterns onto `p.lant.out` and driving them plus exterior window papers with `bright_day_k()` (`smoothstep(6.65, 7.12, h) * (1 - smoothstep(16.5, 17.4, h))`, muted by eclipses) makes midday courtyards read as unlit matte paper while leaving dusk `10`/`21` bit-for-bit identical.
- **Lowering a lamp's direct `energy` shifts `sn_light.choose()`.** Dropping `31_kora_the_pledges`'s `Page` omni from `3.2 → 1.65` changed kora's 19-lamp bounce selection and pushed `under` to `33` (>32 limit). Setting `"gi": 1.95` kept direct brightness down on the parchment while restoring exact bounce weight and keeping `under` at `32`.
- **Check every script shader for Latin-looking strips.** Skipping strip 3 in `bn_hang.gdshader` fixed wall hangings, but `bn_song.gdshader` still rendered `C E X E` in `93_chant_hall` until mirrored there too.
- **`KCharSkirt` `still` vs `sim` distance.** Mid-range crouched martial poses (`> 7.5 m`) froze unsimulated coat tails horizontally in `dojo_at_dawn`, and seated cloth in `two_who_hum` needed `"run": 0.8` settling plus longer/wider `raw_clothes` skirt flare.
- **Hear every procedural sound.** Direct listening caught synthetic tones in four of the 72 tracks (`turning` drone, `creak`, `mules`, `deep.gone`), fixed cleanly in `bn_audio.gd`.

## 7. Accepted finds

What the tests name every time, and what somebody has looked at and let stand. Compare a new list with this one; only what is not here is news. (Places in metres, in the axes of the zone unless it says "world".)

**Looking round (`--part=look`), which always prints FAIL.**
- *The pillar's peepholes and their cases, seen from inside the stone:* `pil.shaft` `n.lac` (-9.55, 3.10, -8.24), (-8.22, 8.87, -9.70), `n.nich` (-9.95, 4.59, -8.02), (-8.02, 5.54, -9.88), `n.coff` (-18.10, 7.40, -8.32), `n.beam`; `tem.hall` `n.dry` (-7.96, 5.57 to 6.11, -9.8); `s2.wall` `n.dry` (-11.73, 1.33, -9.25);
  `s3.room` `n.lac` (-9.39, .95, -8.76).
- *Open sky where there is sky:* the crown, S7's door of honour and its east window, beside the court's lions. Ask `sanctum/tools/open_below.py` about anything that looks down from there.
- *Thin or hanging things one walks through or sees from behind:* robes' hems, coats, curtains, dips, felt; coils of rope, climbing ropes, the bridge's ropes; the wardrobe's glass from behind (6.44, .55, -6.17), its hats' irons, a page, `n.plank` (7.16, 2.6 to 4.1, 2.9 to 3.6), `n.tar` (7.34, 4.88, -1.20), a frame (6.34, 2.49, -.12),
  `n.lac` (8.64, 9.76, -3.56), `s5.wall` `n.felt`, the bride's coat and `n.beam` (5.95, 1.46, 10.75); the vat's `Brim`.
- *Low or sharp things a foot goes through:* the kiln, hay (43.15, 4.40, 24.13) and (49.77, .12, 29.78), the edge of a chest, the cage's iron, butter lamps at the columns' feet, the Host's ladle, a rope (9, 1.37, 7.05), boulders `32` and `110` on the road, the gorge's cart, a log (2.95, 3.02, -28.75) in the course,
  the arm of a dummy (12.84, .54, -32.04), a harness.
- *Edges between things:* s4 `n.bas.b` (5.67, .56, 6.05), `n.giltb` (-9.50, -1.53, 15.82), `n.twig` and `l.green` across at the hearth; `n.ganch` (+-3.4, 3.9 to 4.05, -12.8 to -13.0), `n.bas` (+-3.8, .2, -15.5), temple `n.giltb` (3.95, 6.68, -15.60); court `n.wash` (11.83, 23.9, -53.6), `n.giltb` (-7.63, 4.21, 41.30);
  the Mouth `n.tar` (1.84, 6.10, -12.59), `n.gum` (-1.46, 2.93, -13.55), `n.dry` (-2.05, 6.19, -18.19), its bridge `n.lac` (-2.38, 12.97, 8.35), `n.rockd` (9.24, 9.46, .71); the course `s.rock` (1.66, 3.64, -56.16), `n.lac` (-1.14, 7.59, -61.93), `n.wall` (4.02, .53, 37.20); the dojo `n.wall` (-11, 3.5, ...);
  the crown's capitals `n.giltb`, `n.lac` (2.69, 9.19, 1.40), `n.gilt` (.47, 6.51, -.27); `s8.wall` `n.felt` (8.74, 5.51, -.19), `s7.wall` `n.felt` (-2.25, 3.11, 9.92); the maskmaker's faces; `s6.room` `n.lac` (6.33, 4.92, 7.13), (-8.65, 2.19, -7.90); the Quiet `rock.deep` (-15.05, .44, 5.62), (-35.24, 9.00, 23.64), `c.rug`
  (-33.32, 9.47, 20.82); `s3` `n.iron2` (6.05, 1.51, -4.25).

**Lamps without a shadow that reach through a wall (`--part=lamps`)**, average and highest point: the bell .0076 / .233; the still .0007; the Quiet .0001 / .192; the tally .0005 / .149; the temple's "Spokes" seen from the porch .086; the pillar .0001 / .051; the throat .0001 / .126; between S8 and what lies round it .0098 / .164;
`s8.wall` .0075 / .108; `s9.table` .0006 / .111; `s8.room` .0004 / .091; round S5 .337 at (6.15, .56, 11.78); round S4 .177; `s7.wall` .235 at (8.63, 9.25, 9.92); `s5.wall` .180; `s5.glass` .147; S7's `AcrossFromIt` .141; `s6` .133; behind the library's west wall .46, where a board that only shadows see stands in the way. In S5 to S8 sixteen of the twenty-three lines are the lamps of the stair in the wall (`bn_wallway.gd`), which light its own next lane round the corner; whoever wants the rest gone finds each with its cure in `critique/SECOND-DRAFT-upper-tower.md`, section 5.

**Floods of parts of the house (`--part=reach --zones=...`)** name as edges: the doors into zones that are not loaded; four cells on the lowest giant's footing, world (-9.2, -30.4, 213); the terrace's rim without the shell; (-7.8, 15.0, -13.5) on the bridge without the library; the head of S7's stair at (0, 0, -2.75) of S8 without S7;
world (28.2, -5, 78.5) without the dojo; the floor on S5's body at (6.5, 38.5, -9.2). The whole house has none.

**Two stuffs in one plane (`coplanar.py`)**, all of them slivers, unseen, or a thing lying on itself: court `n.bas.b` and `n.lac` 2.04 m2 in 192 pieces, `n.ox` and `n.lime` .37, `n.plank` and `n.beam` .37, `n.lac` and `n.ox` .26; shell `n.lac` and `n.cut` .71; the temple's hidden board 1.63; under .59 and .49; the quarters' lanterns 1.0, their
tag boards .98; dojo up to .38; course up to .26; the gorge's toy tower .29; `s7` `n.tar` and `n.rub` .29; `s9` `n.lac` and `n.lime` .30; between rooms the Mouth and the shell .65, `s5` and the shell .37.

**Outlines with nothing in them, as it should be:** the court's mule and the seven things of the week, the temple's fourth cushion, the Mouth's `clear`, S9's "Look down", the deep's looks into eyes, its guest, ring and pool, S6's thread.
