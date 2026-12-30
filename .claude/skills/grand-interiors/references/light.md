# Light

The numbers are the Sanctum's, for Godot 4.7.2 Forward+, AgX, exposure 1.0, physical units off. Treat them as starting points
for a room of the same size, and scale by area.

## The parts and what each is for

1. **Say the source.** A window, a lit screen, one lamp. Each gets one light that carries the room.
2. **An `AreaLight3D` for whatever glows** (a window, an onyx wall, a trough). Set `area_normalize_energy = false`; energy is then per
   square metre, so a large panel wants a small number.
3. **A `SpotLight3D` from far away for the sun in a room** (attenuation 0, narrow, shadowed): a real `DirectionalLight3D` cannot be
   given to one room alone. Compute its direction from the site's latitude, day and hour.
4. **VoxelGI for the bounce**, one box a zone, baked at run time from plain-coloured stand-ins and cached by a hash of the geometry.
   SDFGI gave almost black; LightmapGI cannot be baked from a script.
5. **One `ReflectionProbe` a room** (box projection, updated once), and SSR over it on polished floors.
6. **Volumetric fog**, thin: it makes the glow round a lamp and the beam of one that stands near. (Not the sun's: see "The sun in the air".)
   `volumetric_fog_emission_energy` stays 0.
7. **A small ambient that is not black**: cool where the lamps are warm.

| Light | Size | Energy |
|---|---|---|
| Lit onyx or alabaster screen | 16 x 15 m | 0.34 |
| Window in a drum | 4.2 x 25 m | 0.26 |
| A square's daylight, from a gallery's mouth | 7.4 x 8 m | 1.1 |
| Slab of daylight down a corridor | 7.6 x 22 m | 0.13 |
| Lancet window | 1.5 x 5 m | 0.8 to 1.0 |
| Operating lamp | 2.2 x 0.9 m | 1.0 |
| Alabaster ceiling | 8.2 x 3.7 m | 0.17 |
| Lamp trough over a wall of small things | 6.4 x 0.18 m | 5.5 |
| Open sky as a panel | 130 x 90 m | 0.004 |
| Sun through a window (spot, attenuation 0) | | 4 to 9.5 |
| Lamp on a table or under a lantern (omni) | range 7 to 9 m | 0.9 to 2.0 |
| Long lamp over a table, facing down | 0.28 x 1.9 m | 5.0 |
| Cove behind a cornice, facing up at a pale ceiling | 10 x 0.10 m | 5 to 6 |
| Line of light under a door | 2.3 x 0.03 m | 9.0 |
| Skylight over a crossing 14 m high | 3.4 x 3.4 m | 1.5 |
| Shop window, one at the top front of each box (omni) | range 3 m | 1.9 |

**The bake sees plain colours, not shaders.** Each material needs a stand-in of its mean colour as drawn: the scan's linear mean, then
whatever greying, tint and gain its shader applies, in that order. Print the list once and read it: a wood that is brown on the wall and
orange in the list will turn the room orange, and it will look like a lamp's fault.

## Which lamps bounce: thirty-two, and you choose them

The engine takes **32 lamps into a volume's bounce and no more** (4.7.2, measured: with 28 dark lamps set up before its own seventeen a gallery
fell from 132 to 87 of 255; without them it was back at 132). The Undercroft has 84 that could, the kept suite 68. Three things make it worse:

- **Which 32 is chance**: the ones set up first. The same hall is one brightness when one starts there and another when one walks in.
- **The neighbours' lamps take places too**, whatever reaches into the volume's box *in world axes*. A room standing askew has a box twice its size:
  the solar counted 41 lamps of the two suites beside it. A lamp's layers do not keep it out (tried).
- **A volume that is set up takes in every lamp, those marked `BAKE_DISABLED` as well**; the mark is read only when the lamp itself is set up. So a
  zone that has just been shown is brighter than after a restart, until each such lamp has been told once more what it is.

What to do, and where it is done:

1. **Each zone names its lamps** (`choose()` in `sn_light.gd`; how many: `"bounces"` in the plan, 20 if it says nothing, 11 to 14 for rooms that crowd each
   other, 24 to 28 for a great hall alone). It picks them spread over the room, and **each carries the light of those it stands for**
   (`light_indirect_energy`), so nothing is lost: of forty lamps along a causeway eight bounce, each for five.
2. **Count the places** with each zone and all it sees lit (`places()`); the reach half of the walk test fails at 33.
3. Tell the others again once a volume has been set up, that is some frames after its zone is shown (`_sort_lamps()` in `sanctum.gd`).
4. Look at every lamp marked to stay out of the bounce. The great stone of the Hall of Petitions, the largest light in the building, had carried the mark
   from an early draft and had bounced all the same, by the fault above: with the fault gone, the hall lost its gold.
5. Only then tune `energy`, zone by zone: shoot each view at 0.4, 1 and 2.2 of it in one batch (`"gi": 0.4` in a line) and choose by eye. Tuned before,
   it is tuned to an accident.
6. A lamp that shines for five others burns the wall it hangs on (the volume keeps eight bits a colour). `sanctum/tools/bounces.gd` finds, for all zones together, how many lamps
   each can let bounce for itself, and names those that change at every frame: for each of them the engine reckons its whole box anew.
7. Of each lot the *strongest* lamp should be the one that shines for the others (`Light.strongest`, off in the Sanctum, whose rooms were tuned without it). The most central one was,
   once, a wick between great lanterns: it shone for thirty-six of its kind and left a white stain on its wall.
8. **An area lamp counts with its size**: energy x width x height. One long lamp along a wall burns the volume by itself, and the polished floor before it shows a pale pool. Three or four small
   ones in its place in the bake, or none (`"nogi": true`) and a neighbour that carries its share.
9. **What a shadow is to be seen on takes next to nothing of the thrown-back light.** A man's shadow on a silk screen was gone (175 of 255 beside 137) as soon as the room had an honest bounce. The
   cloth's shader says it alone: `AO = 0.1; AO_LIGHT_AFFECT = 0.0;` dims ambient and bounce and leaves the lamp behind the man as it is.

## How large a box is, and to which boxes a wall listens

Read out of the engine's own shader (4.7.2, `voxel_gi_compute` and `process_gi`), after six storeys of the Black Ninth had taken up to three quarters of their bounced light from
the storey below them:

- **A box is larger than it is written.** It is cut into cubes, 2^n of them along its longest side; each other side is rounded *up* to the longest over 1, 2, 4, 8 ..., and what is
  added lies at the far end (+x, +y, +z). A room of 22.4 x 6.6 x 22.4 m is given a box 11.2 m high, and half of that is the next storey. Write sides that are halves and quarters
  of the longest from the start; `Light.true_box(s)` says how large one becomes.
- **A wall takes its light from two boxes and no more**: the first two that its *mesh's bounds* touch; and the whole picture has room for eight. One mesh a stone through a zone of
  seven rooms touches seven boxes and takes two, the wrong ones for five of the rooms. The bounds count every corner in the mesh's list, also those that no face uses.
- **Where two overlap they are averaged**, each by how far inside it one is. Two boxes of one hall blend and nobody sees where; a box of another zone that reaches into a room mixes
  black into it.
- **Outside every box a wall has the ambient of the air and nothing else**, and in a dark house that is nothing. Within one marked `interior` (the default) the sky's and the air's
  ambient are gone; `"interior": false` for a room that stands open to the day.

So: one box a room, or two long ones for a cross or a ring, each at its true size and ending strictly inside its own walls and floors (a box poking even `0.5 m` proud of an exterior wall traps that facade in dark interior bounce, turning it flat black — keep exact power-of-two side ratios when shrinking so `true_box` does not silently double a side); the zone's mesh cut by its rooms (`k.apart = [Kit.span(a, b), ...]`
in the builder's first lines); and somebody who chooses. `black_ninth/bn_bounce.gd` lights before every picture the box of the room one stands in, then the nearest, two at most to a mesh, six in
all, and none that reaches into a room where another is at home. On an 8 GB GPU, keeping 30–40 baked `VoxelGIData` resources attached on hidden zones overflows VRAM (~9.5+ GB) and slows frames 15×–26×; detach `v.data = null` on inactive boxes while keeping the `VoxelGIData` cached in GDScript RAM, reattaching only the active six (~4.6–5.1 GB total). `sanctum/tools/cut_rooms.gd` says what each box really covers, what it reaches into and which rooms lie in none; the walk test
(`--part=bounce`) stands in every room and asks whether its own light is lit and nobody else's. Eight rooms had no bounced light at all, and no picture had said so: they were dark rooms in a dark house.

**A black ceiling over a rank of lamps wants the lamps' own light, and enough reach.** What a hundred wicks throw up is one long area lamp just over them, facing up, without shine and out of the bake; its
range must be half as long again as the way to the ceiling, or it changes nothing at all and one takes it for too weak. And a shelf or a band that stands out over a row of lamps shades all that is above it: hang the
lamps on arms before it, or let some light back into the shadow (`shadow_opacity` 0.8).

**A leak that is stopped leaves a room dark.** The library had been lit through its ceiling by the lamps of the storey above. Look at every room again afterwards, and give those a lamp.

**What stands there many times over is baked twice, the second time chalk white.** `VoxelGI.bake` takes the copies of every *visible* MultiMeshInstance3D along by itself, whatever its `gi_mode`, and cannot read a shader's colour. So beside the coloured stand-in that `sn_light.gd` makes for each lamp,
stool and jar there stood a white one: a greenish milk on every polished floor, and blacks that were not black. `"once": true` in the box's spec (`z.call("bounce", ...)`) hides them while it bakes. The room grows 5 to 25 per cent darker, for the milk was light: give that back with the box's `energy`, by a third
(a mat hall) to a half (a green garden under glass). Off by default, because the Sanctum and most of the Black Ninth were lit with the white in them: switch it on for a room, look at the room both ways, then keep the better.

## A lamp that stands for the sun

A room cannot have a `DirectionalLight3D` of its own, so the sun in it is a `SpotLight3D` far out on the ray. Six things make it a sun:

1. **It stands on the ray it is to throw**: `position = target + sun_direction * distance`. At any other place the light diverges from the
   axis one has cut all the openings to.
2. **The shadow map needs 32 bits of depth.** `get_viewport().positional_shadow_atlas_16_bits = false` (a 4096 atlas: 32 to 64 MB). With 16 bits
   one step at 160 m is metres deep, and the wall the light goes past shades itself. Brightness up one wall that should be lit from 1.5 to 14 m,
   every metre:

   | | |
   |---|---|
   | 16 bits, range 240 | 93 85 93 95 94 95 95 **71 47 33 30** ... |
   | 32 bits, range 240 | 93 85 93 95 95 95 96 98 93 98 97 96 97 79 83 76 |

   Some ranges happen to work with 16 bits and some do not (400 to 1600 did, 165, 200 and 4000 did not): do not tune it, change the depth.
3. **The cone is no wider than its windows.** One lamp gets at most 1024 x 1024 texels: at 150 m a half angle of 12.6 degrees is a disc 67 m wide,
   65 mm a texel, and every shadow has stairs. Two narrow lamps beat one wide one.
4. **Ask for the width of the shadow's edge, not for the sun's size.** The sun's own disc at 150 m is 1.4 m, and one would think that a `light_size` of
   that does it. It does not, in Godot 4.7.2: a *spot's* soft shadow is meant to widen with the distance between what throws it and where it
   falls, but a `1.0 -` was lost there when depth was reversed (its omni twin has it), and every edge of the lamp's comes out the same, near its wall
   and far from it: **half width = `light_size x shadow_blur x (distance / range)^3`**. The sun's size made that 20 to 30 cm either side: no window had a shape on
   any floor, only a warm stain sown with dots. So turn the rule round: `light_size = soft / (blur x (distance / range)^3)`, with `soft` = 0.0047 x the way
   from the window's edge to the floor, 3 to 5 cm in a room (`soft` in `spot()`, `sn_zone.gd`; switch `sn_sunedge`). The bars of the window lie on
   the floor again, and the dots are gone because the edge is only a few texels wide. The same rule says what a `size` does to any other spot: a lamp
   that hangs at half its range has an eighth of the softness one gave it.
5. **24 samples a pixel for soft shadows** (`RenderingServer.positional_soft_shadow_filter_set_quality(SHADOW_QUALITY_SOFT_HIGH)`, and the
   directional one). At the default 8 a penumbra is a halftone.
6. **Its two shadow biases are scaled down, because both grow with the distance.** Godot asks for the shadow of a point lifted off its surface by
   about `distance x shadow_normal_bias / 100`, and lets go anything that stands less than about `0.4 x distance x shadow_bias` metres before it.
   With the values that look harmless on a lamp in the room (0.8 and 0.03), at 150 m that is **1.2 m and 1.8 m**: the sun came through a wall 1.4 m thick,
   as dotted lines along posts and gold patches in shuttered rooms, and nothing threw a shadow at its own foot. `spot()` in `sn_zone.gd` does it for
   every lamp: `shadow_normal_bias *= min(1, tan(half angle))`, `shadow_bias *= min(1, 10 / distance)`. Checked by turning the one number
   in the shuttered suite: 0.029 no change, 0.024 one of two leaks shut, 0.01 both; no scratches appeared at 0.002. The same fault sat in
   every lamp that hangs high: 91 m up a shaft, 56 m over a pool.

   **How it hid for so long**: it looked like five small faults (a glint, a wrong highlight, a patch by a door, a stripe on a post, a soft foot) and each
   had been cured where it showed: gloss off, a larger normal bias while the shutters are shut, one more box that only casts. The third cure of
   one kind in one room is the sign that the cause sits elsewhere.

## The sun in the air

The fog cannot do this. For a lamp 150 m away its shadow test lets the light through nearly everything, so a sun with `light_volumetric_fog_energy`
above 0 **lights the air of every room inside its cone**, closed ones too: brown soup in a shuttered antechamber, a grey veil in a cellar with one lamp,
and in the sunlit room itself an even haze with no shape. It looks like "atmosphere" until one switches it off.

- The sun gets fog energy 0, and the light one sees between a window and the floor is drawn: `z.shafts(name, frame, windows, lamp, lo, hi, {...})`,
  `sn_shaft.gdshader`. A box the size of the room; for each pixel, for each window, the stretch of the line of sight that lies inside that window's prism of
  light, ten samples on it, each traced back to the window's own stepped outline on both faces of the wall. No shadow map, no grain, soft edges that widen with the
  distance; ends at whatever solid thing stands in the way. One to four windows a room.
- **Strength is a hair**: `k` 0.0036 a metre in a small room, 0.0008 in a hall thirty metres long. At three times that the statue at the back is gone.
- Its colour is the sun's with a third of the saturation taken out: thin orange light on a dark wall is brown.
- **Look at what the shafts draw.** One for each light of a great window fanned out over it like a sunburst (perspective does that to parallel beams), in a
  house where a sunburst is the enemy's sign. One body of light in the window's outline does not.
- **In front of the sky it must be weaker** (`glass` 0.25 to 0.35). A window's sky is drawn darker than an eye used to the room would see it, or it would be white;
  haze at full strength lies over that blue like milk, and the finest thing in the room is gone.
- Shutters: the same outline with its width times `open`; at 0.016 a blade of light stands in the gap.

## A bar of light through a door

"This way" said without a sign. The door stands ajar, a lamp stands in the next room, and a bar of its light lies across the dark floor.

- Length: lamp at height h, d behind an opening whose head is at y: the bar is d x y / (h - y) long. A lamp at 4.3 m, 3.7 m behind a head at 2.6 m,
  gives six metres.
- Width: the gap as the lamp sees it x (d + D) / d. The leaf that stands ajar is the one on the side away from the lamp.
- **Polished black cannot show a light that lies on it.** Give the way a worn track of its own, a real grey, and the bar lands on that.
- **And a worn track on polished stone has no edge.** The noise that frays a path across flagstones made a spill of it here: a pale river with a shore, the loudest thing in the aisle.
  Feet wear a floor in a slow swell from nothing in the middle of nowhere to a little: no noise, half the paleness, dull rather than light (`worn_rag`, `worn_to.y`).
- Somebody whose own errand goes through that door every minute or so says it better than the lamp does.

## A shadow larger than the thing

A figure a metre high thrown eighteen metres tall on a screen (the Sanctum's giant):

- a pea-sized source at the height of the figure's **feet**, so that the shadow stands on the ground;
- the figure **flat**, a relief a fifth as deep as it is wide: a round one throws a blot. Its face keeps its own depth, or seen from in front it is
  a blank oval;
- one outline shared by the model and the stone's shader. The shader draws the shadow on both faces of the stone; the figure's own shadow casting is off;
- an area light as large as the lit stone, facing the room: the stone's glow alone lights nothing;
- the visitor needs a shadow too, and it should fall on the same stone.

## A beam in the dust

A shadow theatre behind a screen cannot be read from beside it: one sees a lamp, a figure and a wall. What joins them is the light between, and the fog's cells are too coarse to
hold its edge. `sn_throw.gdshader` draws it: a pyramid from the point of fire to the four corners of the stone; for each pixel ten samples along the line of sight inside it, each asking the
figure's own outline whether it is in its shadow. It costs one draw call and fades out by itself where one stands in it (its last metres before the eye). A lamp's
beam in a small room is nearer than one thinks: fade it over 0.5 to 3 m, not over 1.5 to 9.

## The sun at the bottom of a shaft

A well 210 m deep and 50 m wide sees the noon sun for some minutes a year. The Sanctum's square was "a hotel atrium in the evening" until it was given one:

- **A thing that brings it down**: mirrors on the roof, and hoops of mirror leaves hung under the opening. They can be seen, and that is what makes the light believed.
- **One lamp far up** (spot, attenuation 0, 3 degrees, shadowed, 5.2, `gi` 1.6), nearly white (1.0, 0.985, 0.95): after five rooms of amber and green anything warmer is one lamp more.
- **The column of it in the air** (`z.fall`, `sn_fall.gdshader`): a cone from 14 m wide at the top to 5.6 at the floor, `k` 0.015, worked out along the line of sight, so that it has
  an edge at two hundred metres where the fog has cells metres wide.
- **Five patches that have gone astray**, each from one leaf that hangs askew, lying among the tables with a thin leaning column of its own (`"xf"`). They do more than the great one: people sit in them.
- **It is a contrast, so make the room darker and not the shaft thicker.** For two rounds the Forum's column was a haze. Three times its density made milk of it; a sharper edge changed nothing. What did it: the storeys
  behind it lit a tenth as strongly (the hoops give off 2.0 at the crown and 0.2 low down, as daylight dies in a well), and the sky shut out of the bounced light (pitfalls.md, "A white square at the foot of a deep well").
  The beams were there at once; they had been there all along.
- **What comes down a well besides the sun is the sky, and it lands on what lies flat.** With the storeys dark the shaft was there, and the people under it were not: black robes on a grey floor. One wide lamp
  from 45 m up, pale blue, its cone no wider than the square (36 degrees; `att` 0, strength 1.1): floor, tables, hoods and trees have it, the storeys do not. At twice that the shaft began to go again.
- **... and it needs shadows, or everything on the floor hovers.** The darkening in corners (SSAO) does nothing for feet. But a shadow map that wide is drawn anew whenever anybody takes a step, with every storey of the
  well in it. So only what stands about on the floor is in it: `k.put(k.stands("table"), ...)` puts a part in a render layer of its own (people are in all of them), and the lamp has `"casts": Kit.STANDS`, `"soft": 0.12`.
  **Such a lamp goes through every wall that is not on that layer**, into the next room of its own zone: put a hidden board, itself on the layer, into the wall (two centimetres inside its faces and openings), and set `its_casts` in the
  house's walk test, which then asks these lamps too (`--part=lamps`).
  Shadows lie under tables and stools, lean away from the middle at people's feet, and a tree has a shade with holes in it.
- **Somebody will stand in it.** What is a beam from without is milk from within, and the stone one stands on is burnt white: at the clock in the middle of the square one saw neither the storeys nor the lotus. A real eye stops
  down there. So: a box of air round the foot of the shaft (zone meta `airs`: `eye` 0.54 for 1.1, `fog` 1.3 for 3.6), and a column that keeps 0.4 of itself for an eye inside it (`inside` in `sn_fall.gdshader`). From
  within one then sees the *other* beams standing in the dark storeys, which is the best view of them there is. From without nothing changes: no view of the square had ever been taken from in there.
- **Before adding a light, look for the one that drowns it**, and look at the room once with every fill lamp off (`tools/moods.gd`: any lamp's strength or colour by name, several moods from several places in one load). Among the places put one that is not about this light: the shaft was tuned on three views of the shaft, and the people at the tables beside it went black.
- What the lit floor throws back, as one lamp without shine 7 m over it, cool white (0.97, 0.985, 1.0) and **strong** (4.0, reach 32): the square is lit from its own sunlit stone, marble reads as marble, and none of it reaches
  the storeys the beams stand before.
- **The net of light that a pool throws**: a spot out of the pool with a picture in it (`light_projector`), swaying a hand's breadth a second. **Such a lamp needs a shadow, or it is dark**: the engine looks its picture up
  with the matrix of the shadow. `"shadow": true, "casts": 0` gives it one that nothing is drawn into. Ours had none and was out for two drafts. Its meshes had been reckoned, put right in size and written up here, and
  nobody had put the lamp out to see what it did (`tools/moods.gd`, energy 0: both pictures the same). Make the picture as light does: rays bent by a dozen small waves and counted where they land (`sn_z_well.gd`,
  `caustic`: 256 px, no seam, 0.15 s). **Reckon its size where it lands** (2 x tan of the half cone x the distance), and **ask where the water can throw it**: this noon falls straight down, so it comes back straight up,
  on the underside of the clock's head, and on nobody's ceiling.

## Slits between shutters

A room asleep at noon: a blade of cold light the full height between each two leaves (drawn, 3 cm, glowing), a shadowed lamp behind it, its bar on the floor. **Draw the slit first.** With the
lamps alone the bars on the black floor were the brightest things in the room and belonged to nothing.

## Glass, water, mirrors

- **A lit window is not a white card.** One colour to a room; the glass 0.4 m back in its reveal; half the strength one first gives it (.55, not
  1.2), so that the bars and whoever stands behind it can be seen; and one long soft light behind the whole row, down across the room onto the
  opposite wall. What makes it a window is what it does to the far side.
- **A polished wall mirrors only as sharply as its shader allows.** The house's stone is never smoother than .2 (against glitter): a mirror built
  from it was a grey slab until it was given `rough_min .03`, a metal's reflectance and nothing in its normal map.
- **Reflections and bounced light are worked out at half the screen's size by default** (`environment_set_ssr_half_size`,
  `gi_set_use_half_resolution`). In a house of polished floors and narrow reeds ask for both at full size, behind a switch.
- **A black way needs a lamp at foot height.** A ramp lit from its vault stays black: the floor sees the lamp at a glancing angle and throws it on.
  A lamp at the foot of every rib shows the slope and gives the walk a beat.
- **A basin that shows something**: pale tiles with a pattern, 40 cm down; under the rim a strip of light 2 cm high with a small lamp every metre and a half (0.62, range 1.7 m) that
  runs down the tiles beneath it and out over the floor; clear water over it (`KWaterBake.clear_material`, `clear_sigma` 1.4, 0.35, 0.55) and the net of light a moving surface lays on a bed.
- **Coloured glass is what it does**: multiply what is behind it (`blend_mul`, unshaded, deeper at a glancing angle), never a tinted surface.
- **A tall glass of water is a lens**: bend the ray twice and read the screen where it then points (`sn_column.gdshader`).
- **A mirror computes its own reflection** when one must be able to trust it: the sky, the sun, the ground, as formulas (`sn_mirror.gdshader`). A probe
  shows the wrong place. Then say nothing in a text that the mirror cannot show: one set for the sun cannot show the person below it.
- **A shaft of light drawn as a tube comes up softly** out of what throws it over the first metres, or it starts with a hard polygon.
- **A jet of water is drops**, each on its own parabola, lit by the room. One bright sheet is a glowing blob.

## Keep light in its room

Give every zone its own render layer. Its lamps' `light_cull_mask` **and** `shadow_caster_mask` hold that layer and the people's
only. Then no unshadowed lamp shines through a wall into the next room, and another room's cornice throws no bands across this
one's window. People are on every layer. It allows about 18 zones; show only the neighbours of the zone one is in.

## Looks that worked

- **Gold and blue.** Lamps near (1.0, 0.78, 0.50) with an ambient near (0.4, 0.5, 0.7) at a tenth of their strength. Deeper amber
  turns red as it falls off.
- **Backlight.** One figure between a lit screen and the visitor is worth ten lamps.
- **Depth in the dark** comes from rows of small lamps at known distances and their reflections in water or polished stone, not from
  more ambient.
- **A sleeping room**: slits of cold daylight, one warm lamp, dust. When it wakes, raise the lamps **and** the baked bounce
  (`VoxelGI.data.energy`) **and** the fog's share of it, or the walls stay lit by lamps that are off.
- **A tower into cloud**: dome and fog in the same colour in the same colour space (`fog_light_color` is sRGB, a shader's uniform is
  linear: `.linear_to_srgb()`), and `fog_height_density` below 0, so that the fog grows with height.
- **One day a year.** Write the sun's ray as a function of depth, `y(z)`, and cut every opening along the axis from it. Then look what stands
  outside on that line: a pinnacle of our own roof stood sixteen metres before the one window that mattered.
- **One lamp in a dark room**, and everybody who watches stands in what little it gives. Entering should bring a wedge of the last room's light in.
- **White falling to grey**, for a place of the dead: lamps slightly cool, the stone the same all the way, each room a third of the last one's light.
- **A hanging lamp says whose room it is.** Five shapes, kept to: a stepped lantern in public halls, tin where somebody works, cloth where somebody
  lives, alabaster for private state, a long green shade over a table.
- **Mirrors**: normal = the bisector of the ways to the sun and to the target. Compute it; it will look designed because it is.

## Air, room by room

The first draft gave a zone one air, and every small room in it turned to brown or white milk. What did it was not the fog's density but
the **share of the bounce that the fog takes** (`volumetric_fog_gi_inject`, 0.6 by default): a lit small room fills its own air with light.

- A room's own values lie over its zone's: `z.set_meta("airs", [{"box": AABB, "fog", "gif", "exp", "ambe"}])`. The host eases between them.
- `gif` 0.6 in a hall with one great shaft, 0.2 in a lit room, 0.08 to 0.12 in a small one. Density 3 to 6 indoors in every case. **It stands at 0.6 wherever nobody writes it down**: the second house ran
  eighteen of its nineteen zones so, brown, with this list read. Give every zone's row in the plan a `gif` on the day it is written. When a hall still glows brown with it low, the haze comes from its lamps' own `fog` share
  (1.0 for a lamp that names none) and from light drawn into the air: `tools/moods.gd` tries the lot in one load (a mood's `"air"` takes the zone's own keys, `{"gif": 0.1, "fog": 2.2}`).
- A shaft is seen by its lamp's own `fog` energy, not by the room's density. Raise the one, never the other.
- The fog keeps 92% of itself from frame to frame. After a lift, a capsule or a camera put elsewhere, start it afresh as a running mean
  (`sanctum.gd`, `_tick_fog`), or the new room is seen through the last one's air. This also spoils pictures taken in a batch.

## The last guard of a palette

A law such as "no red anywhere" cannot be kept by choosing lamps: warm light falls off through red, and AgX leaves warm darks without
any blue. Put a colour table last (`Environment.adjustment_color_correction`, an `ImageTexture3D` made at start: `sn_grade.gd`) that turns
the forbidden hue to the nearest allowed one and caps the saturation of darks. Choose its numbers on pictures already taken
(`sanctum/tools/grade_preview.py`): seconds a try and no render.

## Cheap and right

- **An overcast sky throws no tree shadows.** One big soft panel does, badly. Let the trees cast nothing and lay a radial stain under each.
- **A lamp that stands for an opening follows the opening**: slits of light go to 0 as the shutters open, or they read as neon.
- **Glass is not a constant glow.** A dark inside, a bright rim, one highlight.
- **Wet paving** gives an open court its contrast and shows every lamp twice.
- **Exterior paper lanterns and windows in bright daylight**: give exterior lanterns a separate material (`p.lant.out`) from interior ones (`p.lant`) and drive both it and exterior window papers with a narrow midday curve (`smoothstep(6.65, 7.12, h) * (1.0 - smoothstep(16.5, 17.4, h))`, zeroed during eclipses). Emission drops to ~`0.02` in bright sun so lanterns read as unlit matte paper, while dusk hero frames (`17.4+`) remain bit-for-bit unchanged.
- **Snow lies where the winter sun cannot reach**: against the foot of whatever stands on the sunward side. It dates the day by itself.

## Exposure

Keep it still and tune the lamps: the Sanctum is at 1.0 nearly everywhere, 0.86 on the roof and 1.1 in the darkest rooms, though its
real lux run from 8 to 40,000. Change zones over about a second at the threshold, exposure, fog and ambient together. Check each zone's hero frame for burnt whites round lamps
and for a floor that is black without a reflection in it.

**A room that is meant to be dark goes black once its leaks are shut.** The sleeping suite had been lit, without anybody knowing, by its neighbours' lamps
through the walls (`--part=lamps`); with those stopped, half of its antechamber was 0. Do not raise the ambient (it greys the whole room and the blades of sun
lose what they are bright against) and do not hang a lamp nobody can see: open the eye. `"eye": 1.6` in the zone's spec multiplies the exposure of every room of it,
and it closes to 1.0 as the lamps come up, as a visitor's would. A box of air with an `exp` of its own (`airs`) needs the factor too, or the change does nothing there.
