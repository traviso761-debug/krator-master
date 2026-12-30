# The house of the Black Ninth: delta log and rubric (`VISUAL-BAR.md`)

A fresh agent has marked the first draft. It had the brief, the pictures (109 standard views and seven with the residents in them) and, only after its first impressions were
on paper, the plan; it had neither the code nor the notes, nor the maker's own list of faults. It found sixty things in the pictures (ten that broke the place, thirty-four that
weakened a room, sixteen for the finish), fourteen in the drawings, eight where it could not tell a choice from a fault, and five things it asked nobody to touch. This file is what became
of them.

All first-draft pictures were software-rendered (Mesa's lavapipe, 800 x 450). In the final GPU pass (2026-12-29), all 122 standard views, 34 people scenes, and 7 architectural drawings were rendered on an NVIDIA GeForce RTX 5060 Laptop GPU (1280 x 720 for views/people, 1920 x 1080 for drawing cuts), frame times were benchmarked at 1600 x 900, all 72 procedural sounds were listened to directly and refined, and a fresh blind second critic reviewed the GPU renders before one final cure round.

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

A fresh blind critic (`critique/SECOND-REPORT.md`), given only `BRIEF.md`, `PLAN.md`, `VISUAL-BAR.md`, all 122 RTX `1280 x 720` standard views (`v2`), all 34 RTX `1280 x 720` people scenes (`p2`), and all 7 architectural drawings, logged **38 findings** (11 Grade A, 21 Grade B, 6 Grade C) and named 5 untouchables. One cure round followed, verified on RTX `1280 x 720` side-by-side (`v2` vs `v3` and `p2` vs `p3`), followed by a final 122-view sign audit.

### Grade A — Breaks the place (9 cured/mitigated, 2 declined/scoped)

1. ~~**A1. Zone-culling holes in `market`, `toll_party_leaves`, `turning*`, `course_*`**~~ *(cured: layout/scenes)*: expanded `scenes.json` `"build"` lists for court (`court,shell,temple`), temple/kora (`temple,kora,mouth,court,shell`), and course/dojo (`course,dojo,shell`), and bumped `bn_plan.gd` `JOINTS` distances for `temple↔court/shell/mouth` from `44–47 m` to `54 m`. Porch muqarnas vault and crimson Mouth cavern behind the idol now draw solidly with zero starry-sky leaks.
2. ~~**A2. Prayer-flag cable slicing across the high walking bridge (`40`)**~~ *(cured: geometry)*: raised bridge cable anchors in `bn_z_mouth.gd` from `y = 16.0..18.2` to `19.2..21.2` (`>= 2.0 m` above the rail and `>= 3.0 m` above deck).
3. **A3. East cliff wall along the lower gorge stair** *(declined)*: `PLAN.md` deliberately opens the gorge stair eastward to the Dry Hollow vista and mountain ring (`01`–`05`); enclosing the east flank would erase that sightline.
4. ~~**A4. Floor 6 ladder hanging unreachable and 12th sleeper clipping hatch (`62`)**~~ *(cured: layout, light)*: shifted `MEN[11]` hammock toe Z `5.12 → 4.62` (`22 cm` clear of the hatch) with matching `twelfth6` note bounds, thickened the lowering pulley ropes (`Rope60..62`), and raised `Hatch6` omni (`0.60/2.6 → 0.95/3.2`) so the release rope and brass wall ring read clearly.
5. ~~**A5. Crown prism opaque & banded planet missing in `76b`**~~ *(cured: shader, framing)*: lifted `bn_crystal.gdshader` internal transmission and sunlit glow so the Crown prism reads as luminous translucent crystal (`76`), and re-framed `76b_morning_and_the_banded_planet` along the true NE giant azimuth (`+25.66°` alt, `31.8°` NE from `SITE = (1038, 1552)`) clearing the pavilion eave so the ringed planet and sunrise dominate the dawn arch. *(The painted 8-band reference easel stays as built; full projected-decal rebuild is left for a post-standalone pass.)*
6. ~~**A6. Cold blue exterior sky bleeding under the roofed course gallery & waterfall shelf seam (`108`, `104`)**~~ *(cured: light, geometry)*: shifted the unshadowed `Strip` AreaLight in `bn_z_course.gd` east (`x = -0.6 → 2.6`, `range 24 → 15`, `energy 0.75 → 0.55`, angled east) so warm lantern light rules the covered wooden gallery floor, and widened the frozen waterfall lip icicles across `z0 ± 2.8` to soften the horizontal rock shelf.
7. ~~**A7. Exterior red lanterns & courtyard windows blazing at midnight intensity in midday sun (`15`, `16`, `market*`, `toll_party_leaves`)**~~ *(cured: shader, light — untouchable-safe)*: added `bright_day_k()` in `black_ninth.gd` (`0.0` at dusk `17.4+` and dawn `<= 6.65`, `1.0` at midday), split exterior paper lanterns and courtyard stone lanterns onto `p.lant.out` (`energy 0.66 → 0.02` in bright sun), added `"dim_day"` (`×0.14`) to exterior window papers, and dropped `bn_court_week.gd` midday lamp floor `0.10 → 0.0`. Midday lanterns read as unlit matte red paper while dusk `10`/`21` stay bit-for-bit identical.
8. ~~**A8. Law 2 black-on-black voids (`19` gatehouse wall, `31` desk front, `abbot_in_his_room`)**~~ *(cured: light, GI)*: shrank the gatehouse `VoxelGI` box in `bn_z_court.gd` to `22 × 11 × 11 m` strictly inside the south wall (`z = 34.8..45.8`) — eliminating the flat black gatehouse slab in `19` (`19` dropped off `dark.py` completely); balanced `Page` omni (`1.65`, `"gi": 1.95`) + `"nogi": true` `DeskFill` in `bn_kora_rooms.gd` so `31`'s gilt desk panels and crimson carpet read warmly; raised `s9` VoxelGI bounce (`1.0 → 1.45`) for warm edge separation on the Abbot's black robe while keeping `71`/`73`/`74` intact.
9. ~~**A9. Broken seated/crouched rigs (`two_who_hum`, `dojo_at_dawn`)**~~ *(cured/mitigated: garments, poses)*: lengthened and widened `raw_clothes` (`bf11_undyed` / `bf11_sweeper`) `robe_skirt` in `black_ninth_native.py` (`ANKLE + 0.150 → ANKLE + 0.048`, wider flare) + added `"run": 0.8` settling on `two_who_hum` so seated robes drape over knees/shins without empty voids from the front; removed crouched `guard_block_1` and `kick_front` from `bn_sim_bodies.gd` `FORM` so mid-range `dojo_at_dawn` novices hold clean upright martial stances with zero rigid diving-board coat tails. *(Side-profile thigh gap at seated depth in `two_who_hum_from_afar` is an engine/off-limits `kchar_figure.gd` / `ual_sit` limit, logged for the character pass.)*
10. **A10. Primitive glossy cylinder horses (`14`, `muster`, `great_raid_just_home`)** *(mitigated; full resculpt declined)*: raised beast coat roughness to `0.86` and capped `metallic_specular <= 0.25` in `bn_sim_beasts.gd` to kill the plastic shine. Authoring a sculpted 6k-tri rigged equine GLB is out of scope for one standalone cure round (no paid generators; no rigged horse asset in repo).
11. ~~**A11. Square grass tiling across the Dry Hollow (`06_the_hollow`)**~~ *(cured: shader; full valley rock/scrub scatter deferred to open-world mount)*: blended `37°`-rotated non-commensurate world-space grass UV scales in `bn_land.gdshader` (`1.7` + `2.61`, `1.0` + `1.53`), breaking up the `225 × 226 px` checkerboard in `06_the_hollow.jpg`. Full outer-hollow rock strata and scrub scatter belong to the open-world Dry Hollow mount after graphic updates merge.

### Grade B — Weakens a room (10 cured/partially cured, 11 declined/post-standalone)

- ~~**B1. Drawings: undocumented off-axis Ninth Vat projection (`01_tower`)**~~ *(cured: `draw_house.py`)*: framed the Ninth Vat shaft in a dashed gold projection border labeled `(projected from 37.5 m west)`. *(The cropped tower crown in `02_way_in` is intentional framing of the approach/gorge sequence; full tower elevation lives on `01_tower`.)*
- **B2. Hollow pillar stair (`34`) without central newel** *(declined)*: intentionally hollow down the center for the Abbot's vertical escape rope (`PLAN.md`).
- **B3. Triple-decker postulant shelves (`13b`)** *(declined)*: deliberately cramped three-tier shelves ("eighteen metres", `PLAN.md`).
- **B4. Lockless strongroom cage (`47`)** *(declined)*: deliberate story beat ("no lock on the door, because nothing leaves the hill without permission").
- ~~**B5. Floating Ninth Plinth (`06`)**~~ *(cured: geometry)*: extended the plinth back into the cliff (`x0 = -14.6`), added a solid `n.bas` footing course, and shifted the forecourt puddle forward (`x = -3.6 → -2.2`).
- ~~**B6. Unlit hanging bowls (`32`, `101`, `107b`), harsh spotlight ring (`74`), blown-out stove blobs (`96`)**~~ *(cured: geometry, light)*: added visible `O.flame` inside `P.hanglamp` (`bn_props.gd`), softened `74`'s mask spot (`5.0/13°/edge 0.6 → 3.8/17°/edge 1.6`, keeping UNTOUCHABLE #4 intact), and recessed `96`'s firebox spots into the stokehole mouths (`RZ + 0.69`, `68°`, `size 0.06`).
- **B7. Floor 4 green balance spill into Floor 3 (`46`)** *(declined)*: deliberate vertical colour cue established in Critic 1 Finding 4 so the player notices the balance rises into the green garden.
- ~~**B8. Stray purple wall quad in `65_behind_the_veil`**~~ *(partially cured; veil itself declined)*: `63`–`66` are UNTOUCHABLE #3 from both critics, so the veil geometry and lighting stayed untouched; broke the open shutter leaf into 3 framed `l.violet` panels with `n.tar` cross-rails and `n.giltb` borders (`bn_z_s7.gd`).
- **B9. White Room (`68`–`69`) chroma & dust** *(declined)*: `68`–`69` already carry deliberate dust on 8 seats (`bn_z_s8.gd`) and intentional shadowless flat-paper lighting; altering white-balance risks breaking the pure-white 8th-storey contrast.
- **B10. Ancients' ring 192-segment resculpt (`88`–`91`)**, **B11. 8-variant prop/decal cloning pools**, **B13. Floor 4 ceiling pergola & mulch**, **B15. Recessed wet dye channels**, **B18. Resculpting Abbot mask**, **B20. Wash house MEP & shoe room threshold** *(declined / post-standalone wishlist)*: major asset/kit resculpts beyond a single cure round; preserved for post-merge polish.
- ~~**B12. Poetic environmental details (`18` glowing boots, `54b` raised snow footprints, `95` blocking Comb threads)**~~ *(cured: material, geometry)*: switched `18`'s forge-grate boots to dark matte leather (`P.pair(k, 3)`), sank `54b`'s snow footprints flush (`+0.001`) using weathered wood (`n.worn4`/`n.plank`), and routed `95`'s Comb dream-threads along the hex pod side rims (`±0.90 ± 0.04`) clear of open mouths. *(The larch-needle arc in `18` and `feast.jpg` trays are logged for post-standalone polish.)*
- ~~**B14. Wall sconces impaling thangka (`28`) and green mask (`29`)**~~ *(cured: layout)*: shifted the poet-portrait sconce (`28`) clear of the canvas (`-1.68, 3.65`) and moved the camel-bells sconce (`29`) away from the green Host mask (`+1.15, 2.75`).
- ~~**B16. Ninth Vat carpet riser clipping (`86`)**~~ *(cured: geometry)*: fixed the off-by-one riser height on the spiral stair carpet in `bn_z_deep.gd` so it hugs every wooden tread cleanly. *(The pale triangle on the sill is an intentional turned-back carpet corner in `bn_z_under.gd`.)*
- ~~**B17. Gatehouse mask overlapping windows (`07`), stark white giant collars (`01`–`05`), neon cliff stripe (`54b`)**~~ *(cured: layout, material, light)*: widened gate tower window spacing (`±1.55 → ±1.78`) and scaled masks (`0.78 → 0.58`) clear of frames; muted `gg.raw` rock tint (`W(1.02, 0.96, 0.88) → W(0.56, 0.52, 0.48)`); clamped `_eight_from_above` omnis (`7.5/14.2 → 3.4/8.5`, `att 1.25`) removing `54b`'s cliff stripe.
- ~~**B19. Blown-out ledger (`31`) and `C E X E` Chant Hall scroll (`93`)**~~ *(cured: light, shader)*: dropped `31` `Page` direct energy (`3.2 → 1.65`) so parchment script reads clearly, and added the strip-3 skip to `bn_song.gdshader` removing accidental Latin glyphs in `93`. *(War-table 256×256 terrain subdivision deferred.)*
- ~~**B21. Course stretched rock flap (`103`) and winch rope clipping gallery post (`108`)**~~ *(cured: geometry)*: removed the stretched `2.75×` `_collar` under `103`'s oil jar and adjusted `108`'s winch jib and pulley rope clear of the gallery railing.

### Grade C — Detail (6 cured, 2 untouchable parts preserved)

- ~~**C1. Nine cloaks clipping bench (`94b`)**~~ *(cured: layout)*: raised the peg rail and 9 cloaks by `+0.22 m` (`18.5 cm` clear of the bench).
- ~~**C2. Stray dark quad above S5 door frame (`54`)**~~ *(cured: geometry)*: set `"cloth": false` on S5's exterior turquoise door frame (`bn_z_s5.gd`).
- ~~**C3. Floating black bars in `38b_through_the_other_eye`**~~ *(cured: geometry; `36`/`37` Mouth teeth declined as UNTOUCHABLE #2)*: tucked the upper Mouth portal lintel boxes (`bn_z_mouth.gd:125,127`) behind `Crag.wall` (`z = 0.65..1.46`) while keeping the doorway soffit solid, eliminating both floating black bars and keeping `35`–`37` bit-for-bit identical.
- ~~**C4. Clipped gate-wheel glyphs (`08`), protruding shelf bar & stray floor speck (`09`)**~~ *(cured: material, geometry, layout)*: widened `ctdrum` glyph margin (`0.12 → 0.17`), trimmed the tally cubby gilt cornice rail flush, removed duplicate `O.flame` under `P.hanglamp`, and moved clerk's floor candles onto the clerk's desk.
- ~~**C5. Glowing column base (`24`), horizontal dark wall plane (`spy_among_the_coats`), invisible Abbot (`abbot_round_the_table`)**~~ *(cured: light, timing; `10` dark ninth lantern declined as UNTOUCHABLE #1)*: nudged temple `Foot0..7` lamps outward with lower energy (`1.05 → 0.62`), moved S5's screen omni into its hanging `hexlamp` (`size 0.16, blur 2.0`), and set `abbot_round_the_table` to `hour: 22.501` so the Abbot stands cleanly in frame on the worn rainbow track.
- ~~**C6. Drafting errors on `00_route`, `05_the_stair_in_the_wall`, `06_the_hollow`**~~ *(cured: `draw_house.py`)*: re-coloured Temple bar to crimson `(140, 29, 24)`, shifted `05`'s scale bar clear of text (`x = 280`), and centered `"the lower court"` at `(0, 101)` on the court paving.

### Untouchables and final sign check

Every untouchable named by **both** critics was re-shot on RTX `1280 x 720` and checked side-by-side (`pairs_v2_v3`, `pairs_p2_p3`): `10`/`21` (bit-for-bit identical at dusk), `20`/`23`/`26` (identical, with portal sky leaks behind the idol sealed), `35`–`37` (identical), `63`–`66` & `hand_behind_the_veil` (veil/lighting identical; only shutter leaf framed), `71`/`73`/`74` & `abbot_at_the_window` (preserved; only `74`'s hard spotlight ring softened), `77` (identical), `92` (identical), and `94`/`95` & `comb_asleep` (preserved; blocking threads moved to pod rims).

All 122 final views (`v_final`) were assembled in 31 contact sheets of 4 and inspected for accidental signs (`HANDOFF` §6): zero crosses, torii, eyeballs, circus domes, or stray Latin glyphs remain, and every wheel retains 8 straight spokes reaching the rim plus the 9th black sword point up. `dark.py` dropped to **11 / 122** (down from 17 in `v1` and 45 in draft 1), with `19` completely clear and the remainder either intentional dark rooms (`31`, `36b`, `54c`, `72`) or open night sky strips (`14`, `40`).

## 3. Rubric (`VISUAL-BAR.md` section 7)

The first critic's marks are for the first draft. The maker gives none: on the Sanctum his were a mark too kind on average and a mark and a half for water and plants. The last column is what the first
critic asked for, and whether the second draft did it; "done" says that it can be seen in a picture, not that anybody has given it the two marks.

| Row | First critic | Second critic | The change it asked for |
|---|---:|---:|---|
| Terrain and geology | 4.5 | 3.5 | Joints every 8 to 15 m and scree at 35 degrees: done. Second round: `37°` rotated macro grass breakup (`bn_land.gdshader`) and widened waterfall lip icicles (`104`); full valley rock strata deferred to open-world mount |
| Buildings up close | 7.5 | 6.5 | A band of twigs, 90 cm, under every eave: done. Second round: portal culling sealed (`A1`), plinth grounded (`06`), gatehouse black void cured (`19`), shutter framed (`65`), pegs raised (`94b`) |
| Tree and plant fidelity | 4.5 | 4.5 | Three forms of each plant, leaves down to the soil, a fifth of it holes: done. Second round: Floor 4 pergola/variant skeletons left for post-standalone pass |
| Variety and clumping | 5 | 4.0 | Stones in fans below where they broke off: done. Coats, shoes, kneeling men: done. Second round: multi-variant decal/prop pools left for post-standalone pass |
| Ground detail density | 6 | 5.0 | A dull track 80 cm wide where feet go, dust in the corners: done (`bn_tread.gd`). Second round: snow footprints sunk flush (`54b`), carpet risers aligned (`86`) |
| Light transport | 6 | 5.0 | A shadow for every lamp: declined as a rule, there are 600 of them; `"once": true` adopted across 7 more zones (`s3`, `s4`, `s6`, `kora`, `under`, `quarters`, `deep`); midday exterior lanterns/windows coupled to `bright_day_k()` (`A7`), gallery sky bleed removed (`108`), `31`/`74`/`96`/hanging bowls cured |
| Atmosphere and sky | 6 | 6.5 | Fog at 0.8 of the horizon's tone outside, a quarter of it inside: done. Second round: `76b` re-framed to show the banded planet + rings whole, `54b` cliff light stripe clamped |
| Distance fidelity | 4.5 | 4.0 | A road, cairns and one lamp in the valley: done. Second round: `JOINTS` bumped to `54 m` and `scenes.json` builds expanded so temple/porch never pop out across courts |
| Water | 5 | 6.0 | The true mirror: done in the Mouth, under the Guest, in the puddles |
| Motion | not marked | 4.5 | Measured on RTX; `dojo_at_dawn` stances and `two_who_hum` seated settling fixed; horse coats matted (`0.86` roughness) |
| Colour script and composition | 8.5 | 7.5 | An end to the script, the last picture: done (`76c`). Second round: daytime red lantern shutoff (`A7`) preserves the hour-by-hour colour script |
| Performance | not marked | N/A | Measured at `1600 x 900` on RTX 5060 (`NOTES.md` §2): `bn_bounce.gd` GPU VoxelGI streaming cut VRAM from >9.5 GB to `4,628 MB` (`10.3–31.4 ms` GPU across 22 zone-peak views) |

## 4. Room by room

| Zone | First | Second | The one change the first critic named | Done |
|---|---:|---:|---|---|
| The road, the gorge, the gate's front (01-07) | 6 | 5.5 | iron masks on pale chiselled stone for the giants | yes (+ grounded plinth, window/mask spacing, muted collars) |
| Gate and two courts (08-19) | 7 | 5.5 | ten per cent of haze at 100 m, so that the tower is black in the sun | yes (+ midday lantern shutoff, `19` void cured, `08`/`09`/`18` fixed) |
| Porch and temple (20-26) | 5.5 | 8.0 | one flame behind the wheel in clear air: nine shadows on the carpet | yes (+ `A1` portal leaks sealed, `24` column-base lamp softened) |
| The passage of masks and relics (27-35) | 8.5 | 6.5 | break the wall of jars: every ninth niche | yes (+ `28`/`29` sconces cleared, `31` desk/book balanced, `32` bowl lit) |
| The Mouth and the bridge (36-40) | 8 | 6.5 | the mirror | yes (+ `40` flags raised, `38b` floating lintel bars tucked behind crag) |
| II, the library (41-44) | 7.5 | 7.5 | the long lamp down to 1.15 m, lighting the table | yes |
| III, the counting house (45-48) | 5 | 6.0 | the balance in gilt, in the open | yes (+ `"once": true` bounce) |
| IV, the garden (49-54) | 7 | 6.0 | the green out of the light; eight poisons, eight colours of berry, each under its own bell glass | yes (+ `"once": true`, `54b` footprints & cliff stripe fixed) |
| V, the wardrobe (55-58) | 7 | 7.0 | mirrors that mirror, and light the right half of the room | yes (+ `spy_among_the_coats` screen plane cured, staggered mirrors) |
| VI, the sleepers (59-62) | 7.5 | 7.0 | light what each of them keeps | yes (+ `"once": true`, `62` hammock cleared & pulley rope thickened) |
| VII, the veil (63-67) | 8 | 7.5 | clear the entry of its column | yes (+ `65` shutter leaf framed) |
| VIII, the white room (68-70) | 7.5 | 6.5 | frames that lean, a band of white twigs, dust on eight | yes |
| IX and the crown (71-76) | 5.5 | 7.0 | a step out over the edge of the crown | yes, as planks (+ luminous crystal prism `76`, banded planet `76b`, `74` spot softened, `abbot_round_the_table` timed) |
| Below (77-85) | 7.5 | 6.5 | real arches | yes (+ `"once": true` bounce) |
| Under the ninth vat (86-92) | 7 | 6.5 | shadows first, two red points next, the grin last | yes (+ `"once": true`, `white_sun.gd` GPU-proved, `86` carpet risers fixed, `two_who_hum` skirt lengthened) |
| Quarters (93-97) | 8 | 7.5 | a fire in the kitchen | yes (+ `"once": true`, `93` script fixed, `94b` pegs, `95` threads, `96` stove spots) |
| School and course (98-108) | 8 | 6.5 | the logs into the rock | yes (+ `108` gallery sky bleed & winch rope, `103` flap, `104` icicles, `dojo_at_dawn` stances) |
| Living moments (`people/`, 34 shots) | — | 5.5 | *(added in second critic)* | `A1` culling sealed, `A9` stances/skirts fixed, `abbot_round_the_table` & `spy_among_the_coats` cured |
| Architectural sheets (`drawings/`, `00`–`06`) | — | 7.5 | *(added in second critic)* | `00` crimson bar, `01` dashed Ninth Vat projection, `05` scale bar, `06` label & un-tiled grass |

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

## 6. Post-standalone wishlist (after open-world merge)

The standalone build is complete and stopped after one cure round (`HANDOFF` §6). Items intentionally deferred until after the owner inspects the standalone scene and open-world graphic updates merge:

1. **Pull the remaining 7–9 heaviest views below 20 ms at `1600 x 900` on RTX 5060**: `59_sleepers` (`31.4 ms`, `6,500` shadow draws), `55_wardrobe` (`30.9 ms`, `9,413` shadow draws + 4 live mirror viewports), `102_course_the_blink` (`29.5 ms`), `93_chant_hall` (`25.5 ms`), `23_hall` (`24.8 ms`), `42_library_from_the_south` (`23.0 ms`), `16_lower_court_market` (`21.1 ms`). Merging or toggling shadow casters on high-count hanging racks/hammocks is the main lever.
2. **Off-limits crowd/character cleanup** (when `krator/sim_crowd.gd` and `krator/character/kchar_figure.gd` are no longer locked by the perf branch): investigate the harmless `ERROR: geom->softshadow_count==0 - BUG!` emitted by `sim_crowd.gd:_far_swap` during crowd swaps, and refine seated `ual_sit` thigh/skirt blend in `kchar_figure.gd` for side-profile views (`two_who_hum_from_afar`).
3. **Open-world Dry Hollow terrain & asset-variety pass**: blend outer valley slopes into `es_ground.gdshader` strata and contour scrub upon mounting at `(1038, 1552)`; sculpted equine GLBs (`A10`), multi-variant decal/prop pools (`B11`), recessed glossy dye channels (`B15`), Floor 4 trellis (`B13`), and feast trays (`people/feast.jpg`).
4. **Remaining `"once": true` bounce evaluation**: `temple`, `mouth`, `s2`, `s5`, `s7`, `s8`, `s9`, `court`, `dojo`, `course` still run default bake (already tuned on RTX); evaluate `"once": true` only if lighting is revisited.
