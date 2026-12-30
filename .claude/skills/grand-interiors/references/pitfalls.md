# Pitfalls met on the Sanctum

What was seen, why, and what cured it. Most cost an hour the first time.

## Light

| Seen | Cause | Cure |
|---|---|---|
| Light on a wall no lamp in this room can reach | a lamp without a shadow in the next room | a render layer a zone; lamps cull to it (light.md) |
| Dark bands across a window's sun | another zone's cornices, outside, cast into it | `shadow_caster_mask` as well as `light_cull_mask` |
| The sky's sun lights only the exterior's layer, and every room is drawn for it all the same | a sun's `light_cull_mask` says what it lights, not what is drawn into its shadow map | `shadow_caster_mask` there too: a fifth of all draw calls in the drum were for a sun that no room sees |
| The lower half of a room black under a pendant | the lamp stood inside its lantern, whose floor shaded everything | the lamp 0.3 to 0.6 m under the lantern |
| A niche's sides burnt white | a lamp inside the niche | a small spot in the niche's head, aimed at the figure |
| A hard dark line below a coffer | an area light above the coffer's lowest edge | set it level with that edge |
| Amber rooms go red at their edges | deep amber falls off through red | paler amber, and a cool ambient beside it |
| Small brass things are black | pure metal reflects a dark room | metalness at most 0.5, albedo raised |
| Marble blistered round every highlight | the ashlar's normal map at full strength on a polished stone | normal scale 0.18, more roughness |
| Pale cloth is grey | library scans of cloth are mid-grey | a gain of 1.3 to 2 on that material |
| A room "asleep" is still lit | the bake was made with its lamps on | fade `VoxelGI.data.energy` and the fog's share with the lamps |
| Four renderer errors a frame | moving pieces set to `GI_MODE_DYNAMIC` beside a turned VoxelGI box | `GI_MODE_DISABLED` on whatever moves |
| A dark room lit from nowhere, and no lamp without a shadow near it | a lamp whose shadow knows only what is marked shines through the wall; or a lamp stands inside a rock or a pier | a marked board in the wall (light.md); `tools/lamps_in.py` shoots two hundred rays from every lamp and lists those that meet the backs of faces (`--share=0.12`: of a lamp in a pier that is open at the top, only a fifth do) |
| A wall stays black beside a burning lamp, whatever pale things one puts there | the lamp shines on its own zone's layer and on people, and that wall is drawn by the next zone (an outside stair by a storey, the tower's face behind it by the shell; the leaves of a door by the yard) | `tools/borders.py` goes out from every lamp and names each border its light stops at; let the lamp into that zone (`lights_too` in `black_ninth/bn_zone.gd`). It then goes through that zone's walls as well: a shadow, or a marked board, and the lamp test again |
| Small rooms full of brown or white milk | the fog takes too much of the bounce | `gif` 0.08 to 0.12 there (light.md, air) |
| A dark room looks misty only in some pictures | the picture before it was of a bright one, and the fog remembers | start the fog afresh after a jump |
| Rugs and velvet shine like a wet mirror | cloth left at the default specular | specular about 0.14 on every cloth |
| Boards black with a wine-dark gleam | mahogany's albedo is nearly black and red: no tint can save it | choose a texture by its linear mean, then tint |
| A blue line on the edges of a black plinth | a window's area light in the next room, without a shadow | give it one, or cut its range at the wall |
| Metal statues sparkle like tinfoil | a faceted scan under many lamps | black bronze, or roughness over 0.45 |
| Gilt close up is crumpled foil | the metal's normal map at full strength | normal scale at most 0.3 on what one stands beside |
| Speckles on robes | figures shadowing themselves | draw their shadow with one simple shape, slightly smaller |
| A white court has turned orange | the bake used the raw colour of a red wood that its shader draws grey | give the stand-in its colour by the shader's own steps: grey first, then tint, then gain. One wrong stand-in tints every room it stands in |
| A hall is right when shot alone and has little or no bounced light when it is the second one entered | a VoxelGI has room for 32 lamps (4.7.2), and the neighbours' that were there first have taken the places. It is not the volume that "comes back dark" from being hidden, as we believed for a week: with fewer than 32 lamps in reach, hiding and showing the room changes nothing (measured) | choose which lamps bounce, so that a room and all it sees stay under 32 together (`light.md`, "Which lamps bounce") |
| A small room is right alone and dark when its great neighbour stands beside it; a hall is a fifth brighter on a first visit than after a restart | a bounce volume takes 32 lamps and no more, the neighbours' among them, and which ones is chance | choose them, let each carry the light of those it stands for, count the places (light.md, "Which lamps bounce") |
| A storey is grey along one side, or goes dark when its neighbour is not loaded | the bounced light's box of the storey below reaches up into it: the engine rounds a box's shorter sides up to a half or a quarter of the longest | light.md, "How large a box is"; `tools/cut_rooms.gd` names every box that is larger than written, or reaches into another room |
| A room has no bounced light, and nothing says so | four ways, all met in one house: it lies in no box; a second `bounce` took the first one's place; every box of its zone says `more` and none is the first; a test run without a renderer had baked an empty volume and put it into the store under the room's name, where the next real run would have found it and been content | the walk test's `--part=bounce` stands in each room and asks. An empty volume counts as none, and a run without a renderer bakes nothing (`sn_light.gd`) |
| A mesh cut by rooms still has the bounds of the whole house | its list of corners holds some that no face of it uses, and the engine measures the list | cut the list as well: a stretch of it only where every corner lies in the room |
| A floor is black under a great lantern, though the lamp inside it is strong | the lantern's own foot plate: a lamp just above it is a lamp with a lid below | a second lamp just under the foot, straight down, which is where a real one leaks |
| A gold face in the sun is a white blot | leaf that flat throws the sun straight back, over a hand's breadth of the picture | burnished gold for the face alone, matt for crown, frame and collar (roughness + .36): it is also how one would gild it |
| A burnt spot on the polished rim of a basin | the sun again, on stone laid level | honed there (roughness at least .44), polished wherever no sun comes |
| Light through a crack a finger wide is a grain of dots | a lamp with a `size` is a sun with a soft edge, and at such a gap there is nothing but edge | while the shutters are shut the sun is a point (`light_size` 0); it grows as they open |
| The sun shines through a wall over a metre thick: dotted gold lines down a post, a bright patch in a shuttered room | both shadow biases of a lamp grow with its distance: 0.03 lets a blocker go that stands less than 1.8 m before the surface, at 150 m | scale both down where lamps are made (light.md, "A lamp that stands for the sun", 6) |
| Nothing under a high lantern throws a shadow at its own foot | the same | the same |
| A closed room with one lamp has a brown or grey veil, and the great one beside it is evenly pale | the fog takes no notice of a far lamp's shadows | a sun's fog energy 0; draw its shafts (light.md, "The sun in the air") |
| A line of light under a handrail rules a white stripe across the best view | the strip is bare, and from farther off one looks straight at it | a lip before it, as deep as the strip: one sees what it lights |
| A long hall of heads on black stone is black below the chin | the lamps are in the ceiling and everything below is polished | one bronze nosing the length of each wall at sill height with a line of light under it: names, brass and carpet come out of the dark at once |
| Boards look like a barcode laid on the floor | every row of them begins at the same line | shift each row by a hash of its number (`sn_floor.gdshader`) |
| A thin pipe's shadow along a wall is a row of specks | it runs along the lamp's rays, a texel wide | it casts none; the thick thing behind it does |
| Dead strips of light look like white paint | they were given a pale metal | dark glass: a lamp that is off is darker than what it lit |
| A line of light one leans over burns; the same line seen from below is right | near and from above it fills a tenth of the picture | a second key at a third of the energy for where one can put a hand on it |
| Hatched white bands of sun on an inner floor, or a skylight that is black | the picture was made without the neighbour that shades the sun, or that is seen through the glass | a batch loads every zone the room `sees`, not only the one it stands in |
| A thin rail's shadow is a dotted line | the rod is finer than a texel of the sun's shadow map | it casts none (`shadeless`); its posts and handrail do |
| Black glass sparkles in blocks beside a bright window | screen-space reflections breaking up on many small glossy steps | less gloss on small stepped things, gloss on large flat ones |
| A window's sun has a staircase for an edge | a spotlight gets at most 1024 x 1024 of the shadow atlas: a cone of 12.6 degrees at 150 m is 65 mm a texel | the cone no wider than its windows; `size` as big as the sun's disc there (0.0093 x distance) |
| A far lamp that stands for the sun lights a wall only halfway up | lamps' shadow maps keep 16 bits of depth, and at 160 m one step of them is metres | `positional_shadow_atlas_16_bits = false` (light.md has the table) |
| Soft shadows are a halftone of dots | eight samples a pixel by default; or a lamp with a `size` hangs right beside its own shade | 24 samples (`SHADOW_QUALITY_SOFT_HIGH`, lamps and sun both). For a shaded lamp: a spot downward for what the shade lets out, a faint omni without a shadow for what comes through it |
| Honed stone, waxed wood and brocade glitter under a raking sun | the scan's normal map at full strength | normal scale 0.18 to 0.30, a floor of 0.2 under the roughness, the screen-space roughness limiter at 1.0 / 0.40 |
| A white card lies in the polished floor before a door; white eggs hang in black stone | the gloss of the area light in that door, of a bare lamp over the stone | `light_specular` 0.06 to 0.15 for the panel, 0 to 0.1 for the lamp. The fitting itself is still reflected |
| A gallery's handrail is a white line right round the well | polished brass under a shaft of daylight | roughness at least 0.40 there: a key of its own |
| A dash of a colour that is nowhere in the room, one pixel high, along the edge of water or glass | a varying at an antialiased edge is read outside its triangle. A depth or a way through computed from it goes below nought, and `exp(-k * d)` becomes a gain for just the colour the stuff should eat (green water: red) | clamp every length made out of a varying: `max(d, 0.0)`. `red.py` does not see five pixels: look at the far things in the picture at 6x once |
| A white square at the foot of a deep well is blue and even, and every beam of sun in it is a haze | the bounced light's volume ends below the top of the well and is not `interior`: a ray that leaves the box takes the sky with it, though 170 m of wall stand there. It was the largest light in the room and nobody had put it there | `interior: true` for whatever stands under a roof **or inside a shaft**. Ask of each volume what a ray sees that leaves it. The sign: measure a white floor in linear light; if it is bluer than the bluest lamp, something else is lighting it |
| A yellow puddle lies in the polished floor along a brass rail, on one side of the hall only | the bounced light's grid: a voxel is the box's longest side over 128 (half a metre in a hall of 62 m), and is solid however little lies in it. A rail of 6 cm is a yellow wall half a metre thick there, and a polished floor mirrors the grid wherever the screen does not help. On the other side the rail happened to fall between two cells | leave what is thinner than the grid out of the bake: `z.bounce(..., {"without": ["brass"]})` names the stuffs. It was in three drafts' pictures; `culprit.gd` named it in two minutes |
| Milk glass, lampshades and frosted panes are flat white cards | an energy that suits a flame | about half (0.6 for a pane, 1.0 for a bowl, 1.15 for alabaster with bars), whiter, and falling off with height |
| A face on a wall has a moustache | its lamp hangs straight above | a metre out, 41 to 50 degrees up |
| White enamel under an operating lamp is a hole in the picture | it is white, and the only thing lit | a darker porcelain (albedo about 0.45), and something pale below to light the undersides |
| Watchers behind a window are floating ovals | only their faces are lit, and the wall behind them is dark wood: no wash shows on it | a pale wall behind them, then a faint wash on that |
| A shadow thrown by a wide lamp has a saw's edge | a cone of 74 degrees each way lays its shadow map across 49 m at 7 m: 5 cm a texel | `shadow_blur` 1.3 to 2.6, or a narrow lamp for the shadow that matters and a wide one for the rest |
| A straight door throws a shadow with a round edge | an omni's shadow is by default folded into two bowls, and between far-apart corners a straight line comes out bent | `SHADOW_CUBE` for any small lamp beside walls and doors (six faces, drawn once while nothing moves) |
| A ceiling carries the shadows of window bars, and no lamp stands where they could come from; a floor under a floor is lit | an area lamp's shadow is folded in the same way, always: the light goes **through** any face that is long beside its distance from the lamp | lay what stands before such a lamp in pieces of 0.3 of their way from it: `sn_kit.gd` does it by itself (`fit`). `tools/folded.py` finds what gets through ("Ask from everywhere", below) |
| Beside every pilaster of a white room lies a shadow with teeth | an area lamp as wide as a window, with the edge of a small one: what it grazes is drawn in the shadow map's own steps | `shadow_blur` 3 on a lamp that stands for a window; 1 is for a lamp one could hold |
| In a white room lit through its window the wall the window is in is black | it is the one wall that light does not reach: here it had a third of the others', and the bounce, in cells of half a metre, does not make that up | one weak lamp the size of the opposite wall, facing the window, `spec` 0, out of the bake (`WhiteWalls` in `sn_z_suite.gd`). It says no more than what a white wall does anyway |
| Cloth that hangs along a lamp's rays is covered in contour lines | the shadow's depth steps, seen edge on | `shadow_bias` 0.06 and `shadow_normal_bias` 2.4 on that lamp |
| The one tree that stands in the sun is white | leaf cards are painted bright (mean 0.27) and shine through on top of that; a leaf gives back about a seventh | tint the card until its linear mean is 0.10 to 0.15; then the light through it may be generous |
| Eighteen metres of glowing stone do not light the room before them | a shader's glow is no light, and the bounce is coarse | an area light of the wall's own size, facing the room |
| A room meant to be white is yellow | lamp, bounce, tone curve and grade each add a little | lamps slightly cool (0.95, 0.975, 1.0); gilt then wants a white lamp of its own |
| A saw's edge of light down a wall | a lip of 2 cm over it, lit from straight above | no overhang: let the rail into the coping |
| A line of light under a ledge is a dotted line along the ledge's edge | the strip has a front, a millimetre or two of it, and a standing eye sees that | draw only the strip's under side (`bx` with the letters of the faces to leave out) |
| Polished stone just after one comes into a room shows brown smears where it should show the room; the same picture is right a second later. Or a picture of a batch differs from the last one in its reflections alone | reflection probes set to be made once are made one at a time, 18 frames each (six faces, six sides of the first blur, six blurs), only when first in sight, and in whatever order the engine's threads came upon them: with seven of them the floor one stands on can be the last, two seconds on | hand them over oneself, the one whose box one stands in first (`take`, `_tick_probes` in `sanctum.gd`), and let a picture wait for all of them (`rest` in a batch: 60 cheap frames at an eighth of the size). `tools/settle.gd` prints how a patch of the picture settles, frame by frame |
| A pale wall across the room is ruled with fine grey lines, like a barcode | not light: its own recesses, three steps of 14 cm, 4 pixels each at 14 m | two broad steps (0.24). `tools/pixel.py` names what lies behind a pixel: ask it before switching lamps off |
| White marble floors drown the square | it lies where the whole well's light falls | a darker honed stone there |
| A hard line across floor and ceiling, a stride before a door | the bounced light (VoxelGI) of the room behind it: its box lights whatever stands inside, and knows no render layers | the box ends inside the wall |
| A black polished floor under a roof is as blue as a lake; bronze posts look painted blue | in a zone that is open to the sky every surface outside a probe mirrors the sky, through any ceiling, whichever way it faces | probes for the whole of an open court or shaft, stacked, `interior` off (they show the walls across, and the sky only straight up); a smaller one for each covered walk, with an ambient of its own (`ambc`, `ambe` in `sn_zone.gd`) |
| The wet floor of an open court mirrors a blue sky under a grey one | the grey sky is a mesh (a lid of cloud on a dome 3 km off), and a probe looks no farther than its `max_distance` | the probes that see out look farther than the farthest thing that stands for the sky |
| A ruled bright polygon lies on wet paving or a polished floor, and nothing overhead has that shape | an `AreaLight3D` that stands for the sky is mirrored as what it is: a rectangle | `spec` 0 on every lamp that stands for something else. What a floor mirrors of the sky comes from the probe and the sky itself |
| A patch of strong yellow on a black floor, no lamp near it, and it stays with every lamp's shine off | the **bounced light** is mirrored too: a brass sill in daylight, 14 m off, lay in the floor as a patch | a sill that daylight falls on is of stone, or its stuff is left out of the bake (the row on the brass rail). Found by switching off one thing at a time (`culprit.gd`): it went with the lamp that lit the sill and with nothing else. **The sill was one of two**: the handrails did the same farther on, and for three rounds the log said "done". After a cure look at the whole picture, not at the place that was cured |
| The edge of a low sun is a comb, whatever the filter | how large a lamp's shadow map is goes by the size of its cone on the screen **at the end of its range**. A sun 150 m off with a narrow cone gets the smallest share of the atlas | give the atlas out by hand: 8192 with quadrants of 4, 16, 16 and 64 in place of 4096 (`_deep` in `sanctum.gd`, switch `sn_atlas`; 256 MB) |
| A lamp put among the things that hang (mirror leaves, a chandelier's glass) lights nothing | they shade it on every side | under their feet, aimed at where the light is to lie |
| The face everybody is to look at is a white card; with a weaker lamp it is a grey one | stone of albedo 0.8 under the one strong shaft in the room | a darker stone for that one figure and the lamp as it was: the light stays, the features come back |
| White steps on a white wall are loose chips in a row | of each step only the end is in another light | a line of metal along the edge of each, or the whole reveal in a darker stone |
| Water is a hole in the floor; a black polished arch is a hole with a ghost in it | both mirror what little is on the screen and nothing else | water gets a bed one can see (light tiles, 40 cm down, a strip of light under the rim); before the arch hangs a cloth |
| A lamp nobody can see comes to light in the marble, the glass, the varnish | it was put there to fill, and shines like any other | `spec` 0 on all of them; and every lamp that does shine has a thing one can see it come from |
| Ice-blue pools on a wall beside warm lamps, in half the rooms | burnt voxels: a lamp a hand's breadth from a wall fills the little cubes of the bounced light past what they can hold, and what is left of the colour is blue | `Light.clear_of` (0.45 m here): lamps that near a face are left out of the bake, and the room takes its bounce from the others |
| Burnt white points on a polished floor, a metre or two from any lamp | they are the lamps: the floor is a mirror and shows each lamp's highlight | `tools/mirrored.py` takes the pixel, turns the ray at the floor and names the lamp; lower THAT lamp's `spec`, to 0.0 before a polished floor. The floor is right |
| One picture in sixteen has a white sun in it, as wide as an eye | one point of one shader has no bound, and the glow spreads it. **With several samples a pixel (`msaa_3d`) a shader is asked for points beside its triangle too**, and where a surface is seen upon its edge, that is far beside: `along`, 0 at a thorn's root and 1 at its tip, was well under 0 there, and `exp(-along * 15.0)` without end. (Rarer: a point that is not a number, from a vector of no length normalized or a power of something under zero. A software renderer forgives most of those, a card does not) | clamp whatever comes from the corners (`UV`, `COLOR`, every varying) **before** it goes into `exp`, `pow`, a root or a mix: `max(1.0 - UV.y, 0.0)`; ask a vector for its length before normalizing it; `x * x` for `pow(x, 2.0)`. Look for all of them in one go: `grep -n "exp(\|pow(\|sqrt(\|normalize("`. And prove a cause before you name it, on looks that are known to have the sun: once with one sample a pixel, once with a tenth of the light, once with the suspect clamped. The first cure here was for the wrong cause, and only the same 260 looks before and after it said so |
| The hall stays milky at every setting of the fog | the haze was not fog: it was light drawn into the air by hand (beams of dust), added over everything | try one room in several lights in one load (`tools/moods.gd`), and switch off first what you do not suspect |
| Round a hanging lantern the ceiling has a fan of dark stripes, like a clock face | its own hoops and ribs, a few centimetres from the flame, throw shadows ten times their size | a hanging lantern throws no shadow (`k.shadeless`); if the image needs one, give it a hood and one plain rim |
| The wheel's shadow is a wall of black bars | a shadow is as much larger than its thing as the wall is farther off than the lamp: here twenty times | what one sees throws nothing; a double that nobody sees (shadows only, on the `STANDS` layer) with spokes a third as wide throws the shadow, and turns with it |
| A critic lists thirty lights without a lamp | most are honest: their lamp is out of the picture | `tools/whose_light.py` names the lamps behind a pixel and their share. Then show the lamp, or drop the light. An honest light whose cause nobody can see is a fault all the same |
| The room with the shutters open is black in the morning | the table's lamp was put out by the wind, as the story wants, and the window was only a picture | a room lit by a window needs two lights: the sky in the opening (an area lamp as large as it), and what the sunlit country throws back (one from below, warm, a fifth as strong) |
| An exterior facade turns into a flat black slab at dusk (`19_upper_court_looking_back`) | an interior `VoxelGI` box extends even `0.5 m` outside the wall, trapping the outer facade inside its dark interior grid | shrink the box strictly inside the walls while keeping exact power-of-two side ratios (`22 × 11 × 11`, not `21.4 × 12.6 × 11.0`, or `true_box` silently doubles a dimension) |
| Lowering one room lamp's `energy` breaks the 32-lamp bounce limit in a neighbouring zone | `sn_light.choose()` weights candidate lamps by `energy × indirect_energy`; dropping direct `energy` swaps which lamps get picked as static representatives | raise `light_indirect_energy` (`"gi"`) inversely when lowering direct `energy` (e.g. `energy 3.2 → 1.65` with `gi: 1.95`), keeping direct light calmer and bounce selection identical |
| Every exterior red lantern blazes at midnight brightness in midday sun | exterior lanterns share the unmodulated interior paper material (`p.lant`) | split exterior lanterns and stone lanterns onto `p.lant.out` and dim both it and exterior window papers with a narrow midday curve (`smoothstep(6.65, 7.12, h) * (1 - smoothstep(16.5, 17.4, h))`) so dusk hero views (`17.4+`) stay bit-for-bit identical |

## Geometry

| Seen | Cause | Cure |
|---|---|---|
| Sun through a solid wall | walls are drawn on one side only | `cast_only` boxes behind them |
| An arch cut off at the top | recessed orders widen outward past the wall's top | check head + orders x os < top |
| A slit of light beside a doorframe | the opening in the neighbour's skin was cut in the middle of its wall, the door stands four centimetres off it; or the opening is as wide as the wall and has no jamb left | centre every skin's opening on the door itself; leave a jamb of 5 cm at the least |
| A palm, a tub or a statue on a walk is in everybody's way | it stands off the wall where the way is, or across from the pier at the corner | in the corner itself, on its bisector: one, not two along the walls |
| Pilasters stand across a niche | they were set out by a pitch from one end of the wall | set out by the openings first, the pitch fills what is left |
| The upper of two books, cushions or steps has no underside | "nobody sees it": it lies a hand out over the lower one | leave a face off only where it lies on something all over |
| A small light court is open to the void at its top | one draws what is level with the window | stand at the sill and look up |
| Two rooms do not meet by 30 cm | each was measured from its own plan | compute the joint from both plans, in one function |
| A door stands a hand's breadth in front of its wall, or its jamb is as thin as paper | the wall between two rooms was built twice, half a metre thick each, each into the other's room | it is one wall with two faces, its own thickness apart; each side's doorway brings its reveal to the middle (`"deep"` on the opening in `Kit.wall`) |
| A book, a letter or a form that is blank when one bends over it | paper is a colour to its maker | a page is a shader (`sn_page.gdshader`): margins, lines, a hand, days; every copy its own by where it lies. It costs no texture and nobody can walk up to an empty one |
| A bridge or lift lands in a railing | two scripts each knew where the landing was | one function, used by both ends |
| Six windows of the roof hang over nothing | the roof's edge was guessed | print an outline in the room's own axes before placing anything on it |
| A long view down a shaft ends on a floor that should not be there | each tier of the shell had its roof drawn as a lid, and the shaft goes through all of them | rings, not lids; look down every shaft once |
| Daylight and other people's feet under a door | an opening asked for without a sill has no floor in its reveal | give the recess its own floor; look along the skirting |
| A parapet hides what the gallery is for | it was a solid plate | openwork: a cut-out pattern on a plate, closing to a solid band when a bar is under a pixel (`sn_grille.gdshader`) |
| Leaves near by have teeth, a hanging plant across the well ends in a pepper of single pixels, an openwork rail turns into another pattern from 14 m on | cut with `ALPHA_SCISSOR_THRESHOLD`: a pixel is leaf or it is not, and the MSAA does not look inside a triangle | blend the edge. On cards: `ALPHA_ANTIALIASING_EDGE` 0.25 with `ALPHA_TEXTURE_COORDINATE`, and the scissor lowered by as much (the engine adds the two). On a pattern worked out in the shader: how much of the pixel a bar covers, as `ALPHA`, with `render_mode depth_prepass_alpha`. Both are drawn with the glass then, so `render_priority` -50, or their turn against a shaft of light changes with where one stands. Polished floors still mirror them (4.7.2). The engine's `alpha_to_coverage` was tried beside it: dashes. Try such a thing on a bare stage of a few cards at 2, 6, 14 and 26 m: a minute, where the well takes ten |
| A ring reads as a polygon | 24 sides, seen from two metres | 72 for anything one stands beside |
| A head on a plinth reads as an urn | a face on a foot with nothing between | shoulders, collar, neck, and the head-cloth's fall behind; turn it toward whoever comes in |
| A statue scaled up looks like plastic | its grain grew with it | seams and grain in world metres, plates for its size |
| Something one placed is nowhere, and nothing complains | its transform was applied twice: once by hand, once by the frame already pushed | a test that every part stands beside the rooms of its own zone (`_strays` in the walk test); it found three at once |
| A railing's ornament is clutter | the figure was laid over the bars | make the figure where the bars change direction, and end every slat on an upright. Draw it flat, in numpy, before building it |
| A line that ties the building together stops at a door | nobody asked where it goes | follow it to its end and make the end a place: here it runs out over the clouds |
| A floor or a cornice tears and flickers as one walks | two faces in one plane | do not hunt for these by eye: `sanctum/tools/dump_tris.gd` and `coplanar.py` find them all in two minutes (next section) |
| A row of bays has two piers at one end and none at the other | the bay brings its own pier on one side | one closing pier, placed by the row |
| A curved parapet cut off by a straight wall ends in a needle | geometry | a square newel on either side of the opening |
| A beam ends in the air | wall and beam are lit alike | two corbel stones under each end |
| Brass nosings are dashes thirty metres off | a strip let into the tread alone is under a pixel half the time | an angle over the arris, 5 mm proud of both faces |
| A colossal head on a gate is a severed head | it was put down on the parapet | a collar, and shoulders if there is room |
| Rough statues, faceted like cut paper | generated models of 2,000 triangles | PN triangles with a crease angle of 52 degrees and angle-weighted normals (`sn_smooth.gd`): 45 ms a statue. Plinths stay sharp |
| From forty metres an ashlar wall is a diagonal hatch | the scan's veins all run one way, and it repeats | lay it block by block: every block reads another block of the scan (`sn_laid.gdshaderinc`) |
| Two floors meet and their joints miss each other | each stone has a grid of its own | one joint grid a floor: size and origin shared, inlays in whole fractions of it |
| A lattice floats in its window | it was drawn inside the opening, not into the jambs | bars against the jambs |
| A pattern of coloured stripes hides the one line one should follow | they compete | one inlaid band with brass edges on an otherwise plain floor |
| Ninety treads between two rooms are a corridor | nothing happens on them | a landing every 30, each with one thing to look at or do |
| A thing brought in from elsewhere glitters like sand at one metre | its scans have the full normal map of a model made to be seen at four metres in daylight | dress it by the names of its materials in the house's own stone and metal; give each surface its own size first (UV x the root of world area over UV area: `Smooth.metres`) |
| Pipes end in the air between two piers | they were drawn as decoration | ask of each what it feeds. Here half of them now come down on the mains and half go into the wall |
| The great dead in their niches are chess pieces | they were made from the crowd's figure for forty metres off (twenty corners, five folds), and enlarged to four metres and a half | a figure is made for the distance it is seen from, not for its kind: the crowd's near one here |
| A heap of paper has two corners lying out on the carpet | the sheet under it was a rectangle and the heap a half round | an under-layer has the outline of what lies on it, a little less; and it casts no shadow, or one sheet lies in it and is grey |
| A cloth over a head is an egg | a lathe has no folds | tight on the crown, straight across from ear to shoulder, then folds that begin where it stops touching: round outside, tight inside, unevenly spaced (`Parts._shroud`) |
| Three small steps on a corner flicker lit and dark | each step has one face to the lamp and one away | one deep step |
| A crown or hood has a black dot on top | the last row has shrunk to a point and has no normal of its own | set that normal by hand; and wind a lofted sheet one way round for all of it, never quad by quad from its normals |
| A stepped arch falls apart into dashes from across the square | steps cut out of a true arc are as wide as they like, and two shallow orders double them | steps of one width, 30 cm at the least; two deep orders at the most; the reveal darker than the wall; one unbroken line of metal round the whole (`even` in `Kit.wall`, `Kit.fillet`) |
| Hanging cloth is corrugated sheet | a sine | loops: a crest that leans now to one side, now to the other, no two folds as deep, gathered at the rings and free at the hem (`Parts.curtain`). Judge it with the light from the side |
| Over a niche in a coffered room is a slit one sees the outside through | its outer order ends higher than the wall: height + orders x step | keep that sum under the wall's top. No picture showed it, `--part=look` did |
| Clipped trees are green boxes, or a cloud of loose leaves | a texture on a cube; cards with nothing behind them | a dark body, over it a skin of leaf, and a few cards always drawn for the outline; twigs that carry leaves of life size |
| A tower in the cloud ends in ruled lines and smears | fog pales its faces, not its edges | dissolve it upward over its last 30 m into the cloud's own colour |
| A wall of stone, lit from its foot, is a flat grey card | the stone was put on a leaf whose UV runs from 0 to 1 (`panel`): one tile of it drawn out over nine metres | stone goes on `quad` or `face`, UV in metres; `panel` is for what is read or looked at whole. `sanctum/tools/stretched.py` lists the others |
| A passage ends in a hole | its curtain is black velvet, and black cloth in a lamp's last light is no cloth | a mid-grey cloth with a colour of its own (`felt` here), or a lamp behind it. Black velvet only where one is to see a hole |
| "From here it is a heap", and no change to the model helps | one never comes at it from the front | change the way, not the thing: the boat goes round by the face now. Ask of every ride and every stair which side of its subject it shows |
| A colossus is crude, though every part of it is modelled | it was cut for being seen from two metres and is seen from forty | cut it again for the distance: few large planes, one deep shadow under the brow and one under the hood, the smallest thing on it no smaller than two pixels from where one stands |
| One storey twenty-two times | a shaft is built by a loop | once in every rank two storeys are thrown into one, on each face a storey higher than on the last: an event that climbs. And the dress goes from public at the foot to sealed at the top |
| One draws a pool's bed and it cannot be seen | the shared fountain lays its own sheet of water over it | look what a shared rig draws before writing the second one: here it had everything one needed, switched off |
| A strip of nothing over a doorway, beside it or at its foot | the kit's openings have habits (`Kit.wall`): one higher than its wall gets no lintel; `"deep"` is cut off at the wall's thickness without a word; an opening that begins past its wall's end loses that jamb; a stepped head has a plain box for a body; `"round"` is an oculus, no arch; a sill lies at exactly the height one says, in the plane of the floor that was there already | ask each new doorway for its floor, both jambs and its lintel, from both sides (`peep.py`, below), and lay by hand what the kit leaves out |
| Bells, hoods, basins, a boat, a brazier's coals: inside out | the profile of the lathe ran the wrong way | an outside runs from its foot up to the middle of its top; an inside from its rim down to the middle; an underside from the middle out and down to the rim. A script that lists every profile that falls finds them all in a second |
| A ceiling's gilt lip, a table's edge: there and never seen | a closed sweep whose profile runs outward: for a closed path `out` is inward | the same, and `--part=unseen` |
| Fire is parchment, coals are polished agate | all the colours of the flame lie about 1, and the tone curve makes them one | what is hot ten times as strong as its edge, and only its small heart hot; coals a dark crust with thin cracks |
| A stain laid on a floor is not drawn at all | `flat` writes the ZONE's coordinates into the UVs; after a `push` a shader that asks how far it is from its own middle is told: thirty metres | give `flat` the pushed frame's origin as its offset, or use one function that does (`Beds.spill`) |
| A turban moved twice | `Kit.put(name, t)` already adds the pushed frame | "here" is `Transform3D.IDENTITY`; never pass `k.xf` |
| A map on a table, made of true heights, looks like whipped cream | one metre from the eye a height map wants detail that no survey has | cut ridges and rain into it (a fold of noise along the slope, then a few hundred drops that carve), lay it in stuffs by height and steepness |
| A mirror laid down for water is cut off in two triangles | the pane was clipped to a rectangle by its four corners, and two of them lie behind the camera | clip it as a polygon by the camera's four sides (`bn_glass.gd`, `_clip`) |
| Floating black horizontal bars appear across a cave wall (`38b`) | a doorway's upper stone lintel box extends forward past a displaced `Crag.wall` and pokes through two concavities in the rock | keep the doorway soffit solid across the full opening and tuck upper lintel blocks safely behind the rock wall plane |
| Procedural script banners spell accidental Latin words (`C E X E`) | one glyph strip in a script shader happens to resemble Latin characters | read banners at full resolution and skip/remap offending strips consistently across every script shader (`bn_hang.gdshader` and `bn_song.gdshader`) |

## Things drawn many times, and things drawn by others

| Seen | Cause | Cure |
|---|---|---|
| Sixteen capsules fall through sixteen glass pipes in the same instant | one mesh drawn sixteen times, its phase in its UVs | whatever moves by TIME takes its start from where the copy stands (`MODEL_MATRIX[3]`), in whole periods of the pattern that must not move |
| A plaque shows one corner of itself | a loader that lays every surface's UVs in metres for the house's stone, and a surface that keeps a picture of its own | only what gets the house's stuff gets the house's metres (`Smooth.metres(.., but)`). A borrowed model is looked at beside the file it came from |
| A mirror laid on trestles to be cleaned shows a lawn | the shader took the piece's own +z for its face and worked out what lies before it; this one lay on its back | a shader that knows which way a thing hangs is told when it lies (`lying` in `sn_mirror.gdshader`), or takes the face from the normal |
| Eight cups of coloured glass on a black table are not there | glass that only takes light away takes nothing from black | a second pass that gives back its sheen: the edge, and what the lamp leaves on the rim (`sn_sheen.gdshader`, `next_pass`) |
| The edge of melting snow is a row of teeth | an outline out of noise, asked every 28 cm, and the noise's smallest wave is 55 | six points to the smallest wave, not two; and a few crumbs left lying beyond the edge |
| Across a floor, and through its rail, lies an iron beam | a bracket every ten metres up a 270 m guide, begun two centimetres over a floor: thirteen of them met a wall and one a walk | what repeats up a building begins at a height that lies in **every** storey's edge beam: list the storeys' heights beside the row and read down it |
| A borrowed bench glitters like sand at one metre | its scans were made to be seen at four, by day | dress it in the house's stone and metal (`HOUSE` in `sanctum.gd`); its pictures and its light stay its own |

## Things one uses

A picture was taken from every prompt, from where the body stands that presses it (`critique.md`, "The views"). It takes longer than the standard views and finds other things, for it stands where a maker
does not stand to admire. Of 118, some eighteen showed something wrong with the very thing they were about.

| Seen | Cause | Cure |
|---|---|---|
| "Address the Heir" is offered behind the Heir's screen, and pressed there it works | a prompt was offered by distance and by which way one looks | the host looks first (`sees()` in `sanctum.gd`): a ray from the eye to the thing, and one from half a metre higher, over a rail; what stops it within a metre is the thing itself. The reach test asks of every prompt whether it can be seen from somewhere (one could not: it hangs in the middle of a clock two metres thick, and says so now, `"wide"`), and prints the ones with a wall beside them |
| "Lay a hand on its back", and there is nothing within reach | the prompt had been put where the hand would be, not where the mirror is | the prompt sits **on** the thing. The test lists those with nothing solid within 75 cm: ten here, and eight of them honest (a view, a bow, a turn round) |
| "Call the lift", and nothing to pull | the words were written with the lift's brain, the landing with its floor | whatever is asked for has a handle one can see. If the words say pull, there is a lever |
| The lift is a fine piece at the storey where it starts, and at the others there is a gate alone in the open, or a gate with eighteen centimetres of air to each hand | everybody who looked at it looked where it stood | **a picture of each stop with the thing elsewhere**: a lift, a boat, a door, a bridge. A shaft wants a rail all round, a sill, and a pit under its lowest floor, or its own floor comes down exactly onto that one |
| The picture from a prompt shows a pier | the place was the nearest one to stand on | the nearest one from which the thing can be seen: the same `sees()` |
| Held Alt outlines half a counter, or a door without its frame, and the tool that made the shapes reports no fault | the box round the thing was a few centimetres too tight, so that whole triangles fell out of it; or the middle of a box lay just outside the part it was meant to take | **a contact sheet of every outline, alone on grey, looked at once**, before any number is trusted (`tools/outline_sheet.py`); then a few centimetres, or a hint (`seek`, `box`, `like`) |
| Outlines that read well in a cellar cannot be seen in a sunlit hall | a line of light is lost on white marble, however bright it is | **darken the world, not brighten the line**: while the key is held everything goes a step darker, except what is outlined, which stays in its own light |
| A heap of letters is flooded with gold and green in patches | two things had the same shape (look at it; lay one's own on it), and each took the other for something it stands in front of | one shape, one outline: in the colour of what the key would do now. And the largest thing is drawn first, the smallest last |
| Trees and ferns turn into green boards | the leaves are pictures on flat cards, and the outline is that of the cards | leaves are no part of a shape: the trunk, the pot, the bed |
| The largest things in the building have no outline, only a small mark in the air | they are "views", looked at from far off, and the tool gave shapes to what lies within reach | whatever a note is about gets a shape, however far off it is. A mark in the air is for what has none: a sound, a crowd, the city |
| Of a bed only the foot is outlined, of a clock only the case | a piece is one mesh for each material, and all of them were given one name. **Godot keeps the first and calls the others `@MultiMeshInstance3D@10619`**: whoever looks a piece up by name finds a part of it | a name of its own for each, and what it belongs to in a meta. The test counts the meshes in the room itself; asked of the function that was wrong, it passed |
| A drawer opens, its window lists two brass carriers, and nobody can see them | a drawer 35 cm deep, with small things on its floor behind its own front: from standing height one looks over them at the back board | a lined tray a hand under the rim (`TRAY` in `sn_goods.gd`), and the test asks that a thing's top stays under what is above the drawer |
| In a lamplit hall the open drawer is a black hole all the same | no lamp of the room reaches into it | a small lamp without a shadow in whatever is open, its strength divided by the room's exposure, its reach no longer than the thing (`_look_in` in `sn_touch.gd`, switch `sn_glim`) |
| A thing is named under Alt, and has no line | its shape faces away (a drawer's front, seen from the side), or lies deep in a reveal, and the line runs behind the jambs | a second record for the whole case, without a name; `"lift"`: the shape drawn at the front of the reveal |
| Is there anything in it? Three pictures in the building, and still no answer | each takes minutes, from a camera that was guessed | a small room with one of each sort in a row, opened in turn, once lit and once dark: under a minute for all of them |
| One looks at the letter, and is asked to take the brush beside it | the prompt went by distance, with a little for the angle: enough for doors, not for a table | what the eye rests on goes first (within 0.12 rad), of two such the smaller, and by each part's own box (`offers` in `sn_touch.gd`); the test looks straight at every thing from a dozen places (`_gaze` in the walk test) |
| A test hangs for ten minutes and says nothing | a script error ended a function that awaits; the loop outside went on waiting for its end | the loop looks at the clock, says FAIL and quits |
| The residents' stores show green squares in the window | a trade good has no model, so it gets the plain tile of its kind | picture it by what it is kept in: `KItems.register(id, {… "glb"})` for a prop with a file, `KItemModels.register` for one of the catalogue's |
| A railing or a grille fills up with colour | a line goes round every bar of it | outline what the hand lies on: the top rail (`"top": 0.14`) |
| The contact sheet shows six shapes too few, or it shows all, and the game draws nothing | the sheet draws what stands near the prompt, not what the game cuts out of the room | **ask the game**: a test counts what each shape has to draw a line round. It found six empty ones the sheet had not shown |
| Outlines stay in the air where sacks stood | the shape was cut when it was first shown, and the sim has emptied the sacks since | whoever knows that the thing has changed throws its outline away (`hl.forget(id)`); a shape that is a node is followed by itself |
| A drawer opens, gives and takes, and lies there empty | a picture-maker had been asked for the model before the list of things existed, and kept "none" for good | ask whether there is one before asking for it. And test **what is in it** and **what is seen in it** apart: twenty-three passed the first, nine the second |
| A cup hangs in the air above a table, or its foot is in the wood | the height came from the builder's variable, and the table has a cloth, a rim, a slope | look for the place on the dumped triangles (flat, level, free, within an arm's reach), and let a test drop a line from each corner of the thing |
| All the notes of every room have gone, and nothing complains | a cast that the compiler passes and the engine refuses (`list[0] as Vector3` on an Array), in a function every room calls | **count what was put in against what was written**, in a test. A compile check sees neither this nor a shader: a function's parameter with the name of a uniform fails only when the scene is drawn |
| A bronze door is shut, and one goes away again: it opens to whoever wears a mask, and only the note beside it knows that | the condition stood in the door's script and in the text, and nowhere on the door | whatever opens on a condition **says so itself** (`tells()` in `sn_zone.gd`): a sign on the leaf (here the white face of the mask it wants), a word when one looks at it (what it wants, where that is to be had), silence once it is met. `--part=doors` goes up to each from both sides, with and without |
| The thing to be taken hangs among fifty like it, and Alt outlines them all | any one of them would do, and nothing said so | it is held out by somebody, alone, in its own light, on the way to where it is needed |
| A door that never opens looks like all the others | it is one of a pair, and the other one opens | no lamp over it, and a word of its own when one looks at it: once, not on each leaf |
| The third way to end a story cannot be reached | the prompt that takes the thing away stood before the prompt that lays it down | walk each of them in a test, from the bag to the place and back |
| Before a door that stands open the key offers the word that belongs to its other side | both sides' uses can be seen then, and the smaller one wins | `"front": Vector3`, the way the use faces, in the zone's axes: it is offered only from there |
| The thing tested is offered, but on the way through the house it is not | a test that presses from the best place never stands where a visitor comes from | press from the place the walk leaves one at; both are asked now (`--part=reach`, `--part=walk`) |

## Ask from everywhere one can stand

The next three sections are about what a picture hides: holes, backs, two faces in one plane. For a long time every check for them looked from somewhere (the
middle of a room, its corners, a list of places), and round after round the last finds were made where no eye had been put: a covered walk, the head of a
stair, two sills, the finger's breadth behind a pier. What ended it asks from the floors themselves:

```
python3 tools/harness.py lock --desc "look round from everywhere" --lane auto --stall 10 -- godot --headless --audio-driver Dummy --path godot --script res://tests/sanctum_walk_test.gd -- --part=look --rays=0.3 [--in=<zones>] [--verbose]
```

`krator/walk_audit.gd` floods every floor (153,000 cells here). `krator/look_audit.gd` puts an eye over each cell and sends rays at the very triangles that
are drawn: 7.6 million in two and a half minutes on four cores, without a renderer (`--rays=0.05`: one minute, good enough between two mends). What does
each ray meet first: the back of a face, nothing at all, or a face nearer than a hand? Then ten feelers go out from each cell at knee and breast
height: is something drawn where one stands? Every find has its part, its stuff, its place, and where it was seen from. The sections below still say what the
finds mean and how to mend them; the picture finders are for looking at one.

- **What looks solid has to be solid.** Dozens of drawn things could be walked through: the great piers at the corners of a court, cisterns, clipped trees, a
  wardrobe, a desk's stool, a servant's machine. Nobody had noticed, because nobody walks into a pier. They have bodies now; what may be walked through
  (water, snow, a sheet of paper, a curtain in a door) is on a short list in the test.
- **Put the body into the part.** `p.sol_box(...)` called on a repeated part stands at every place of it (`Kit.build`). Set out by hand beside the places, one
  in ten is forgotten, and all of them the day the part is moved. Goods are the exception: their bodies come and go with the stock that is drawn.
- **A new body can close a way.** With its corner pier solid, a whole wing was cut off: the only way round had led through the pier, 63 cm between it and a
  palm tub. The reach test after every new body. `sanctum/tools/flood_map.gd` draws such a place, a letter a cell, and lists what stands in the way.
- **The flood tells who walks out of the building.** Three niches had a filling that was drawn and not solid, and a servant's passage led through their backs into
  the open; a quarter of the cells the fine flood had walked in that suite lay outside it. It had said so from its first run on, in a line one saw only
  with `--verbose`. A check whose numbers nobody reads is no check: a leak fails the test now.
- **Say in the plan how thick a wall is, rather than loosen the check.** A margin of a wall's depth round every room had hidden a strip along the outside of
  each. A room may name what its walls and niches take (`"deep"`, one number or one a side), a link the metres between its two rooms (`"span"`).
- **Mend the check when it is wrong, never wave its finds through.** It reported curtains, sacks beyond the day's stock, doors standing open, cloths drawn as two
  skins cut along different diagonals. Each took ten minutes to teach it, and the list stayed short enough to be read to the end.
- **A lamp without a shadow lights the next room through the wall.** Most lamps have none, and must not: a building of 800 would draw nothing else. A servants'
  passage had one amber wall for two drafts; two critics had that picture before them, and neither asked where the light came from. The lamp stood in the antechamber, behind 1.3 m of stone. `--part=lamps` asks each
  such lamp, from every place one can stand in its reach, whether it can see what it lights: 38 of 610 lit a room they are not in, and hardly anything in their own
  view of it. Three cures: a shadow (a small omni with `"cube": true`: for a lamp near a wall that is thin); a shorter reach; or, for a lamp that stands for a whole lit floor or pool and so has no
  one place to throw a shadow from, `"stands": "<what>"`: the check names it and lets it be. **Then look at the room that has lost its light: it wants a lamp of its own, that one can see.**
- **So does a lamp with a shadow, if its shadow is folded.** The engine keeps an area lamp's shadow (and a round lamp's, unless it is a cube) in a round map, bends the corners of every triangle into it and leaves all between
  them straight: "the fastest but least correct way", says its own shader. The vault of the Forum's walk was two triangles 31 m long, 4.5 m over the lamp in the great window. The light went through it, through the storeys
  above and through the floor, and lay on 1,000 m2 of the well; on the Balconies' ceiling it drew the bars of the Balconies' own windows, from behind. **All thirteen area lamps of the building with a shadow leaked, 6,100 m2 between them**,
  and no test asked, since the test of lamps asks only those without a shadow. `tools/folded.py` draws each such map twice, as the engine does and as it is, and names what is lit through what, in seconds, without an
  engine. The kit now cuts what stands before such a lamp (2 % more triangles; a part that stands in many places is left alone, or it is cut in all of them): 425 m2 are left, nearly all under the open sky, a hundred
  metres from the lamp.
- **Name the shapes before naming the culprit.** Those marks had been explained twice: as somebody's shadow, then as the net of light off the pool, cast at the wrong size. It was at the wrong size, and was mended, and the
  picture did not change by a hair. (It could not: that lamp was out, and always had been; light.md, "The net of light". The hair was the hint.) What found the lamp was asking what the shapes WERE. Two rails and three bars with a stepped end are not a balustrade but a window: so the light stood behind that wall, and lower. Then
  a line drawn from there to the ceiling said what it had to go through. And lay the picture after a cure over the one before it: a cure that changes nothing has cured something else.
- **Draw together what the game draws together, and stand where the eye stands.** A zone that decides by the visitor's own place which neighbours it shows (`"shut"`, a list of its own) was asked with nobody there, and
  reported seven hundred holes in one passage that had none. The other way round, zone by zone everything had passed that only two together get wrong: one zone's outer wall drawn right across another's doorway, a
  terrace's floor through the opening in the ceiling under it, a gate whose leaves belonged to the zone that is not drawn from the far side. A wall is a line from above, so no flood sees it: `across()` in
  `krator/look_audit.gd` asks what one passes through sideways between two cells (`its_across` in a house's walk test).
- **A shut door hides from every test what stands behind it.** A tower's outer walls ran straight through a hall, a lobby and two doorways that other zones had built: the rooms had been looked at with the outside away, the
  outside with the doors shut, and with the leaves open one would have seen a black wall across the room until one stepped in and the zones changed. `sanctum/tools/trespass.py` asks whose things stand where one walks (`--part=reach
  --cells=<file>` writes the places), and with `--rooms=<the plan's dump>` what of other zones stands in a room, from floor to ceiling (a wall eight metres up across a nave). The mirror image of the fault is a yard seen through a
  door without its roofs: whoever shows the yard from there must show what stands round it.
- **A standard view can be a picture of another house.** It is built for the zones somebody wrote beside it; the game draws what it shows from that place. `sanctum/tools/view_zones.gd` puts the visitor at the eye of every view and
  writes down what is shown there, `view_miss.py` says how much of each picture belongs to a zone it was not given. Before the critic sees them, not after.
- **"Joined" is no proof of a way.** A house's own stair, hidden in its walls, was joined to every storey from the first day, by the stairs of the guests: a slab in its shaft, a missing sill and a post in each of its doorways went
  unseen until the test asked for a *short* way between two stops (`_house()` in `tests/black_ninth_walk_test.gd`).
- **What a room is, in letters.** `sanctum/tools/peep.py <dump> <zones> "eye at fov"` prints a view out of the dumped triangles, a letter a stuff, with a mark before every face whose back one sees; `floor.py` a map of what one meets looking
  straight down or up. No lane, some seconds, two or three zones at once, and it does not matter how dark the room is: a hole a metre wide at each of a cavern's two doors had been in every picture of it.
- **A camera in a solid sees floating slabs.** Before believing a picture that shows the impossible, ask what stands where the camera does
  (`sanctum/tools/near.py`, nearest face first).

## Holes one sees through

A room drawn from one-sided faces is full of places where nothing was drawn: under a door in a thick wall, round a door hung before the
last recess, over an arch whose vault starts lower than its crown, behind a wall drawn for the room on its other side only. In a render
they are a dark slit, a bright line or (over the arches of the Hall of Petitions) two pale strips that the maker and a critic both took for
rooflights. The check makes them unmistakable:

```
python3 tools/harness.py lock --desc "look for holes" --lane arc --stall 8 -- xvfb-run -a -s "-screen 0 1280x800x24" godot --rendering-driver vulkan --audio-driver Dummy --path godot --resolution 640x360 --script res://sanctum/tools/find_holes.gd -- --zones=<what to build> --in=<whose rooms to look from> --holes=<dir>
python3 godot/sanctum/tools/holes.py <dir> <sheet.png>
```

From the middle of every room it takes six square pictures with no lights, no probes and nothing behind the building, and keeps the ones
with a see-through point. Small pieces are faults, large ones are windows. It is two minutes for three zones, on any card.

- **Build the neighbours too** (`--zones` wider than `--in`), or every doorway into a room that is not there counts.
- **Lamps, probes and VoxelGI are hidden first**: on a software renderer they are nine tenths of the time.
- What it found in the thirteen closed zones: ten floors missing in the thickness of a wall (`nosill` doors and niches), a vault 1.7 m lower
  than its arches, a wall with no back, a door leaf hung before the last of three recessed orders, both ends of the Roll's two walls left
  open for 2.5 m, a sliver where a corbel met a crossing. Nine of them had been in a picture that was looked at, and passed.
- The eyes stand on the floor a ray finds (a floor may climb, or be a landing). Cast it before the scene is switched off: a body whose
  `process_mode` is disabled leaves the physics, and the ray falls through.
- The kit now warns of a filling that stands in front of an opening's last order.
- Where two floors meet at different heights, even a finger apart, the lower one runs on under the upper, or the step wants a riser.
- An eye placed by formula can stand inside a solid, and then the room passes unseen (three of the Sanctum's had). The tool wants 35 cm of free
  air round the eye, steps aside up to 4 m and prints that it did; "NO ROOM for an eye" is a line to act on, not to scroll past.
- **It looks only where it has eyes.** The Well's four covered walks are ways between rooms, not rooms, so no eye ever stood in them, and they had
  most of what was still wrong in the building: a walk without a ceiling at both its ends, a front that ended in the open sky, a hair of daylight in
  every corner. A zone names such places itself: `z.set_meta("look", [[name, eye], ...])`; `--rooms=<start of the name>` asks only those.
- **And from the corners as well as the middle** (`--corners`: every corner of every room, a step from both walls). The Gallery's long walls came in
  bays of three metres and stopped forty centimetres short of its end walls. A pilaster hid all but a hand of that, the eye in the middle saw seven
  pixels, and a picture taken at the door showed the sky from floor to ceiling. What stands open behind a pilaster shows along the wall only.
- **Round a many-sided court every corner is a wedge nobody laid.** A side is drawn as a straight piece as long as its inner face, and three metres
  farther out the sides are 1.7 m longer at each end. The arcade's walls (`Kit.wall`, `"long"`) and the floors of the works under it (a slab as a
  trapezoid, both its faces) had to be told; a pier stood before each of the gaps, and the only eye that caught one looked in through the door of
  another room. A ring has no middle to stand in: name places in it for the tool.
- **From a roof, a hole in the roofs below hides among a thousand honest lines into the sky.** The looking test says "nothing" for every line that leaves the house, and from a crown
  nobody reads that list. `sanctum/tools/open_below.py <dump> <zones> "x y z" …` asks only what goes DOWN: whoever looks below the horizon must meet a roof, a yard, the hill.
  In half a minute it found two pieces of flat roof and two gables that were missing on either side of a great front, through which one looked at the sky under the horizon; they had
  been there since the first week, in a list that had been waved through. Name every zone that is drawn from there: the dump leaves out what only stands in while a zone is away.

## Backs: the fault no picture shows

A face seen from behind is not drawn. So a solid wound inside out does not vanish: one looks through its near side at the inside of its far
side, and it reads as a slightly odd version of itself, with the right outline, the wrong shading and an edge with teeth. The Throat's
parapets were inside out from the first draft. The critic saw a saw-tooth along them, the maker treated the saw-tooth, and nobody asked
what it was a symptom of. The hole finder does not see it either: something is there.

The same tool with one switch paints every surface twice, and the back of a face that is seen first comes out magenta:

```
... --script res://sanctum/tools/find_holes.gd -- --zones=<build> --in=<look from> --holes=<dir> --backs
python3 godot/sanctum/tools/holes.py <dir> <sheet.png> --backs
```

- What it found in rooms that had passed every look: parapets, handrails and cloaks wound the wrong way round, one end of a vault open to the
  dark, pipes and lampshades without ends, a drum shade with no inside to its hem, a bench without its outer edge, a wall drawn for one of
  the two rooms that see it, the hollow in a statue's hood.
- **Name the face, do not guess it.** `tools/who.py` shoots a ray through each magenta piece at the dumped triangles and prints the first three
  things it meets: part, material, front or back, and the place in the zone's own axes. A second a picture.
- **Ask it with the neighbours built, too.** Alone, a room's wall is a wall; with the room behind it, it was one of two in the same place.
- **And from outside, with the building's own exterior built.** From the forecourt one looks up through the edges of the three terraces: their
  cornices had been swept inward, because the option that was to turn them was read as "do nothing". From the road the tower simply had no
  edge, and maker and critic both took it for the design. (The exterior's skin before a room's great window is turned outward and is not there
  from inside: `SKIN` in the tool leaves it out for eyes that are indoors.)
- **A hole in a roof is a look into whatever is under it.** The building has six wells and one of them is a room; the other five were a rim with
  the sea in it. Line what one can see into, as deep as the flattest and the steepest look from there go, and end it in the dark.
- A back is drawn a hand farther off than it is, so that two walls standing back to back do not count. A line one point wide is the edge two
  faces share: the tool leaves it out.
- Rules that prevent it: a lofted sheet's visible side is (along a row) x (row to row), so give it a sign and look at it once from both
  sides; a wall between two rooms is drawn once, with a back; **every tube, shade and vault has ends**; a pipe ends in something.
- A figure whose cloth is drawn from both sides becomes one-sided when it is cast in stone: `"both": true` in the material's spec, or
  `mats.call("both", key)`, draws the same stuff from either side.
- **A side may be left off when it is inside something, not when "nobody sees it".** Half of all the finds were the underside of a cap, a crown or
  a corbel that was left off at a desk and is looked up at from a floor thirteen metres below.
- The usual slit at a deck's edge: the fascia stands 4 cm proud of the floor's edge and is drawn without its top, 4 mm low "because the floor covers
  it". It does not. The fascia keeps its top, level with the floor.
- **Ask for the fault by its number as well as by sight.** `python3 godot/sanctum/tools/inside_out.py <dump_tris dir>` (no lane, ten seconds a zone)
  takes every loose piece under three metres and asks for the volume its faces enclose: a thing has a positive one, a lining a negative one.
  It found what forty eyes in every room had passed as "a slightly odd version of itself": **the kit's own smooth prism had been inside out from
  the first day**, and with it the collars of all the giants, the pilgrims' packs and every basket; a heap of swept snow, a ring on a shop's floor.
  Niches, reveals and folds are on the list too and are right: read it once, then compare the next one with it.
- **Cloth in two skins has edges.** A curtain drawn as a front and a back a centimetre apart is right from the front and from behind, and from
  beside it one looks in between them, floor to ceiling. The strip that closes it (`Parts.hem`) is two triangles a row.
- Something worn round something flatter than itself (a sash, a hat's band) needs a top and an underside, or one looks down into the hoop.
- **A corner is a line two walls share, and not its points.** Stone laid in courses on one wall and in one piece on the next shares the line and none of
  the points along it, and a thread of the sky a pixel wide flickers in the corner as one walks. `Kit.wall` lays a strip of itself three
  millimetres behind each of its ends (and four and a half behind the other: where two bays meet in line, the two strips meet too).
- The ends of a lathe's profile are flat rings: they take their facing from their own segment. From normals smoothed at the corners a flat
  underside can come out facing up.
- **An opening's orders widen it.** Openings 0.80 wide with two orders of 0.16, at 1.42 from one to the next, leave a mullion of minus 2 cm: inside
  out, and in no picture. The kit now warns when less than 2 cm of stone is left between two openings.

## Drawn, and never seen

What is missing shows in a picture. What is there and cannot be seen does not, and it is always something somebody wanted: nobody draws a line
of gold for the inside of a wall. The Sanctum had had, for two drafts and through 97 findings by two critics:

- **a line of gold on every step of four ceilings, all of it in the plaster.** Its offset had been reckoned by hand, `step x n - 0.05`, and the
  step's face stands at `step x n`. A dressing that follows a profile takes the same path, count, tread and rise as the profile, and works the
  offset out itself (`Kit.lips` beside `Kit.prof_coffer`);
- **forty-two little lamps on a board, a knob, a lock's light, eight cloakroom checks**, each drawn into the wall it was to stand on. Every frame
  of the kit faces +z, and one helper, the drum one puts on a wall, grew toward -z. Of its ten callers four had turned the frame round to make
  it look right, and six had looked at a picture in which nothing was wrong. A helper that goes against the house's one convention is mended at
  the helper, and every caller read again;
- **a lamp over the visors**, hung clear of the frames one walks under, and so above their lintels: from nowhere one can stand is it to be
  seen, and its light had no reason: a bright spot on the soffit of the last frame, which had been in every picture of that landing. Out with it,
  and the landing is as light as before;
- a cove's strip of light inside the step it was to lie on; four books inside the cushion they lay on.

The check asks for them by sight, as a visitor would:

```
python3 tools/harness.py lock --desc "what nobody can see" --lane auto --stall 8 -- godot --headless --audio-driver Dummy --path godot --script res://tests/sanctum_walk_test.gd -- --part=unseen [--in=<zone>,...]
```

It takes every surface of every part apart into what hangs together at its corners (a drum, a bar, a book), and draws sight lines to each front
of it from the places one can really stand (the flood's floors at eye height, the near ones first). What no line reaches is listed: two minutes
for six million triangles, no picture. Then the question that sorts it: **what stopped the lines?** If nearly all of them ended on the *back* of
a face, or right on the thing itself, it lies IN something; if they ended on fronts farther off, it only stands behind something, and that is
an ordinary back of a bookcase. The test fails on light and gilding that lies in something, and prints the rest.

- Nine in ten of what it lists is honest: the end of one wall in the next, the back of a row of books, the underside of a desk lamp, a sill with
  a floor on it. Read it by stuff, not by size: *whatever is precious or gives light and lies in another stuff* is the short list (200 lines
  here, five faults).
- It is also the list of what to save. 6 % of all triangles here can be seen from nowhere; half of that is the far side of things repeated many
  times, and that is where to begin.

## Faces in one plane

Four hundred parts put by formula lay some faces exactly on others, and the picture tears there on a real card long before a still shows
it. The check is a standing step after every round of building:

```
python3 tools/harness.py lock --desc "what is drawn, for the coplanar check" --lane arc --stall 5 -- godot --headless --audio-driver Dummy --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>
python3 godot/sanctum/tools/coplanar.py <dir> <zone> [<zone> ...] [--gap=0.0015] [--min=0.05]
python3 godot/sanctum/tools/coplanar.py <dir> --doors          # every two rooms that are seen together, one against the other
```

It lists pairs of surfaces by their shared area, with a point to go and look at. The rule it enforces: **slabs, soffits, strings and reveals
overlap by centimetres in depth and never share a plane; what lies on a floor that is seen from galleries is 5 mm proud.** What it found
here, largest first, and will find again:

- a paving laid under the edge of its own slab, and a ceiling under a soffit, in every storey of the well: 3,000 m2;
- the undersides of terraces and steps that stand on the ground (leave them off);
- two rooms' floors, both laid through the passage between them;
- the first and the last rib of a vault in the plane of the wall before it;
- a string course level with the floor above; a wall's own sill under a balcony's floor; a frame edge to edge with the stone it stands in;
- one material laid twice with two sets of texture coordinates: it tears as two materials do;
- **things standing in each other**: two stone piers at a shared corner, six pipe flanges, the same mirror put up by two neighbours.

**Then room against room (`--doors`, forty seconds for the building).** Every room here was clean by itself, and at ten of its doorways two rooms
lay in one plane: a jamb that ran a hand into the next room's jamb, two sills on one floor, a pier of the well that came through the House's
front wall and hid the steps of its great window from inside. The rule that prevents it is one line for each doorway in the plan: *here one
room's stone ends and the other's begins*, and both rooms take their numbers from it.

The pairs come from the Sanctum's plan; another house hands its own over: `--doors --plan=<its plan.gd>`. (The tool ends with 0 whatever it finds. Read the file, and look at its hour before believing it.)

Traps in the tool, already dealt with: headless Godot forgets a MultiMesh's transforms (the kit keeps them as metadata when headless); hidden
zones must be dumped too; meshes that only cast shadows do not count; the hidden backs of things hung on a wall are noise, so do not draw them.

## Feet

| Seen | Cause | Cure |
|---|---|---|
| The visitor stops at a sill | a capsule of 0.36 m climbs about 0.13 m, whatever `floor_snap` says | a ramp hull at every step higher than that |
| The visitor stands still at a door jamb whichever way one pushes, and only a jump frees them | a capsule's straight side runs parallel to every upright edge; within a millimetre or two of one the engine's distance test gives up and calls the two stuck. No margin, snap or number of slides cures it | a round foot and a cylinder on it, the same outline and the same kerb climbed (`sn_walker.gd`): held in none of 3,150 tries at corners where the capsule was held in 245 (`tests/walker_corner_test.gd`) |
| Falls through a floor that is there | a ray went down the seam between two hulls | ask three rays; let neighbouring hulls overlap |
| Slides off a turning platform | it is an `AnimatableBody3D` with its own velocity | move the visitor by the platform's transform and set `platform_floor_layers = 0` while aboard |
| Held between two people for ever | residents' bodies closed round the visitor | nobody whose body would overlap the visitor is solid, and one who is leaned on gives way |
| Climbs into a forbidden place | a kerb stops a walker, not a jumper | make the place worth visiting, or rail it at 1.1 m |
| Trapped behind a screen pushed shut | doors were tried from one side | every leaf opens from both |
| One is stopped at nothing: at the corner of a pier, aslant in a doorway, a metre before a shut door | a square body round a thing with steps in it, or a wall's body straight across its own reveal. Nobody sees a collider, and every other test is glad of it | give the body the outline that is drawn (`sol_prism`, the hull of a stepped plan; the kit's walls cut their jambs back with their orders). **`--part=held` goes on in eight directions from wherever one can stand, and where one is stopped something must be drawn** (`held()` in `krator/look_audit.gd`). In a building that had passed everything else it found some sixty places where one stood half a metre and more before anything, and asked more strictly fifty more, at 30 to 40 cm |
| A gate that sinks into the floor still stops people | its collider was taller than its travel | no higher than it sinks |
| A door that has been left ajar on purpose lets nobody through | the gap was drawn, not measured | the walker's width checked in plan (0.72 m and a hand); the room behind it asked for on the fine grid, or the test never finds it |
| A floor's collider sticks out into the next room | it ran on through the wall | end every floor at its own wall |
| A gardener walks through hedges | the way was laid as a radius | through the gap at each corner, and behind whatever stands on the ring |
| Residents walk through a planter that was never in their way | the planter stood off the wall, the way off the parapet, and the wall had since been moved forward | nothing on a walk under 2.4 m; the reach test after every wall that moves, not only after the ones on the visitor's way |
| Nobody can get behind a counter, and every picture of it is lovely | 60 to 90 cm between it and the shelves: enough for a chair in a drawing, not for a body 72 cm wide | 1.3 m from solid to solid, and a way round its end. **Run the reach test after every room that has been furnished, not after every wall** |
| A stand, a tub or a bench sits across a way residents take | it was set out against the picture and the nearest door | the walk graph is part of the plan: draw it into the sheet one furnishes from, or let the reach test sweep it (`nobody's way goes through one`) |
| The picture everybody praises is from a place nobody can get to | a camera needs no floor. Two critics judged the Sanctum's square by the view from a storey where no lift stopped, and the roof by one from a terrace whose stair could not be climbed | the reach test asks of every standard picture whether a body can stand where it was taken, or lean out to there. It found six of sixty-five |
| A rail is walked up to for the view, and the view is a rail | the eye that offers "Look down" stands behind it, 1.65 m high; what is worth seeing lies under it | the use takes the eye an arm's length past the rail and turns it down, the first step brings it back (`sn_zone.gd` `lean`); its outline is a box out in the air where one looks, not on the rail, or the nearer note on the rail wins the key |
| A stair is drawn, seated, lit, and is a wall | risers of 30 cm, each with its own box: a reader sees a stair, the visitor's body a kerb it cannot climb | every stair out of one function that lays a ramp under the treads (`Kit.stair`); 15 to 17 cm a riser; one prompt at its head, so that the reach test has something to ask for up there |
| A gallery is walked on by residents or seen in a picture, and no test has ever stood on it | the way up is a winding stair 1.15 m wide, and a flood in half-metre cells does not get up it | walk it once with a real body, then give the flood one place up there to begin from. In the clerks' gallery it found a hole beside the head of the stair in its first second |
| What is worth seeing lies straight under the rail | a rail has to be a metre high and stand between the eye and the drop | let one lean out: on [E] the eye goes an arm's length past it and down, and the first step brings it back (`sn_zone.gd`, `lean`). No higher drama for twenty lines anywhere in the building |
| One stands inside a door leaf that is ajar | a leaf turned by hand has no body | give each leaf a box in its own turned frame; the ones folded back too |

## People

| Seen | Cause | Cure |
|---|---|---|
| Robed figures look like chess pawns | a flared cone, a round hood, even pleats | shoulders, a cowl that closes under the chin, folds of uneven width, elbows. Look from behind |
| A square of 70 looks deserted | too few, and spaced evenly | 130 near, in knots of three to five, facing each other |
| A resident walks through a curtain and stays visible | a room beyond it that is not drawn | mark that node of the walk graph as inside: the person is hidden there |
| Residents walk through the masts one has just added | their lanes were drawn before the masts | the flood test after every new thing that stands on a floor; nodes in the gaps, not beside the objects |
| Customers walk to a market stall through the stall, a sweeper through a column, although "nobody's way goes through one" is green | that test sweeps each link once, down its middle, with what always stands there. People keep to one side, give way, cut corners, and some furniture comes with the day of the week | let the sim run a whole week, two minutes at a time, and ask at every step whether whoever is under way stands in a body (77,000 questions, 40 s headless: `tests/black_ninth_walk_test.gd --part=folk`, `--part=week`). Leave out who climbs into his bed or sits down. Sellers come to a table from behind and buyers from in front, by two nodes; a beast in a row has a node at its tail for each side |
| Two people sink through a wall or a floor on the way to a hidden room | their way there was one straight link, tagged as not seen, and the real stair was built later | when a stair becomes real, its nodes go down it (one every 35 to 40 degrees of a spiral), out of the function that lays its treads |
| A crowd at a new place empties an old one | the same people, more places | count heads by place through a day before and after |
| People on the wrong storey | paths searched on a flat graph | nodes with heights; stacked levels joined only by stairs and lifts |
| One side of a great hall is full and the other empty | everyone takes the seat nearest the way in | each gets a bay by a hash of who they are (`place["spread"]`) |
| Residents spend their free hour in the lift | the hour was counted from leaving | count a stay from arrival, and go only where there is time to arrive (`_out`); eat where one is when the table is too far |
| A line of people shuffles like a train, or bunches and gaps | the step along the line was one order with waits added up | each stands until his own moment: a second or two after the place before him fell empty. Who finds several empty walks up to the last back in one go; who comes new stands behind the last who **stands** |
| One new resident and two tests fail | nobody had given him a bed | a bed, a seat to eat on and a chest with a meal in it come with the person |
| Everything in the line works and the tea runs out elsewhere | a new priority starved another load | after a new priority, compare what every store held before and after |
| At one metre a robe tears at the elbow, a veil has ears, a crown a hole | nobody had stood that near | a test room with every dress in every pose, looked at from one metre: `--try=<zone>=<script>` puts them on a real floor in real light |
| Hands in someone's sleeves stick out behind the elbow | the sleeve's rings were each turned by themselves | carry one frame along the arm, wrist to shoulder |
| A resident goes home through a blank wall | the wall had been moved and the curtained door had not: the wall is drawn by the room, the door by the residents' plan | whatever two layers both need (a wall's line, a floor's height) is one function in the plan, and both ask it. The coplanar check found this one: the curtain's frame lay in the plane of the wall's back |
| A line of eighty-four is one man eighty-four times | one pose, one wrap, one place for the hands | three ways to stand and three to be wrapped are nine people, and nobody counts to nine. One sitting on a bale and one bent over a bag do the rest |
| Two new residents and the audit says two sleep rough | the wards had a bed for everybody there was | whoever is hired gets a bed in the same edit; the shared audit (C8) counts them |
| One is asked to look at the bales, and there is a bare stone | the sim had the morning's load on that stone and the drawing had never been told: a place whose goods come by boat had no pieces of its own | a place says how many of which pieces it holds (`holds()` in the plan) **even where goods only pass through**, and the sim's test compares, every quarter of an hour for a day: what lies there, what is drawn there |
| Goods lie an hour before anybody fetches them, only on the day one arrives | the first morning's loads had been planned, and then the day began and cleared all plans | whatever a start clears it plans again, in the same function |
| Two porters stand at a stone for an hour | placed there at the start, they kept the time their walk to it would have taken | a person set down in the middle of a task gets what is left of the task, not of the way to it |
| One sack is left on the stone every day | no porter is sent for less than two kilos, and the boat had brought 26.3 | the smallest load is a rule for whoever brings as well as for whoever carries; a remainder is shared between the last two |
| A counter has nobody behind it, in every picture, and the audit says that everyone works | at the start all had been put in their beds and then asked what to do: whoever lives far from his post found that the walk was not worth it any more and sat down to a meal at home. It lasted an hour and forty minutes, from the minute the visit begins | at a start, and at every jump of the clock, one is asked from the place where this hour has him. A test at the opening hour: nobody is anywhere else in the middle of a stretch of work. And have the list of posts in your hand when you read the pictures: that counter had been before two critics and me, and an empty counter is not a fault one sees |
| People turn into other people from one moment to the next, or stand somewhere else at once (24 changes in twenty seconds of standing still, 179 while strolling) | the dressed bodies were dealt out twice a second, to whoever was nearest | **a body is one person's for good**; who has one is settled before the first frame (building-a-zone.md, "People"). The test looks at every body in every frame and counts changes of person, and leaps |
| Dressed people are black in a lit hall; the robed ones are not | each room's lamps light their own layer only, so that none shines through a wall, and the character system draws on layer 1, which no lamp here lights | whoever goes from room to room stands on all the rooms' layers (`KratorSimCrowd.light_layers`). The test takes every mesh of a person and every lamp of the room he is in, and asks for one layer in common |
| The tail of a robe beats up and down under somebody who sits | cloth reckoned live, between a leg and a seat that both push it: it never comes to rest | whoever sits has no live cloth: the seated shape is laid in once (`_sits()` in `kchar_figure.gd`; `tests/character/seated_skirt_test.gd` measures the hem) |
| A clerk sits in the air beside his stool | the clip had been recorded 18 cm beside its own origin, and only a picture from the side shows it | the offset stands with the clip (`KSeats.ASIDE`); the test holds the hips against the middle of the seat |
| A prompt is true at ten o'clock and false at noon | its text was written for the hour the pictures are taken at | a prompt that speaks of what the sim keeps asks the sim (`until`), and says something else when it is gone |
| Forty people bow, and it is one man forty times | one pose, one phase, one depth | five sorts of person (how much of what the others do, how bent besides, how askew), by a hash of who it is: `OWN` in `bn_folk.gd` |
| His lacquered mask is a cloud of sparks | figures' textures are read at run time and have no smaller copies; and the engine draws every clear coat as a mirror, whatever roughness it has | `KCharFigure.mips`, `KCharFigure.coat`: switches, off for everybody else |
| The visitor has no shadow, and no looking-glass shows anybody | a host that writes its own `_build_sim` does not get the parent's `_own`; and one's own body is not drawn at all | make the shadow in that function; for the glasses a stand-in on a layer that only their cameras see, where one's shadow stands |
| A looking-glass shows the room without its lamps' light | the glass's camera asks for the room's layer; lamps are nodes on a layer of their own | add that layer to the camera's mask |
| Seated or crouched figures show invisible thighs or rigid diving-board coat tails (`two_who_hum`, `dojo_at_dawn`) | `KCharSkirt` runs cloth simulation only on near figures (`still` vs `sim` distance threshold); crouched poses outside that radius freeze skirt geometry horizontally | give seated scenes `"run": 0.8` cloth settling plus longer/wider skirt flare, and keep mid-range martial poses (`> 7.5 m`) upright |

## Cost

| Seen | Cause | Cure |
|---|---|---|
| One small room draws six million triangles | a quilted door of half a million, drawn again for the shadow of every lamp | count triangles x copies x shadows before looking at anything else. Fewer sides on what is small, no shadow from what hangs flat on a wall |
| Two gigabytes of stone | textures read from their files and kept as plain pixels | the game's cook (`krator/cook.gd`): BC7 for the card, made once, read back after. Do not cook at the door: a first visit takes the pixels and cooks behind the visitor's back |
| The first cook takes minutes | the compressor is slow and uses every core | one thread, one map at a time, a rest after each, stopped on leaving |
| Things that were certainly put there are nowhere to be seen, or go out as one walks up to them | a repeated part (one `MultiMesh`) with a viewing distance: the engine measures to the middle of the whole group and hides all of it. Seventeen palms on two walks 150 m above one another, the loose leaves of a hundred and seventy hedges and most of the heads on the front were never drawn, in no draft, and nobody missed them | groups by where they stand, half a viewing distance wide, the group's own reach added to its distance, and the distance multiplied by the size a piece is set up at (`herd`, `_seen_from` in `sn_kit.gd`). Then count: for every copy, is it drawn for somebody three metres off? (`_drawn` in `tests/sanctum_walk_test.gd`) |
| A cell of 60,000 triangles asks for eight million | its neighbour is the great hall, and it is built and drawn behind a door that is shut. No engine culls that: it is in the camera's cone | ask the door. A zone behind a lock says so (`z.set_meta("shut", func() -> bool: ...)`), and while it answers yes nothing of its neighbours is drawn. A lock, a visor, a lift's cab are each a place where the building may be swapped behind one's back: plan one before every heavy hall |
| A doorway across the court is a pale empty rectangle | the room behind it is not drawn from that far off, and it took its door leaves with it | each such room says what its doorway looks like from afar (`blind(k)` in its script: the door, shut), and that stands there exactly while the room is away. A finder that shows every room never sees this: shoot across the court from every level |
| Seven robes in one room cost thirty milliseconds | every figure within the hero's distance has its cloth simulated, 2 to 7 ms each | a cap by number (`cloth_max` in `krator/sim_crowd.gd`): the three nearest, chosen anew by distance every frame. The first three of the list are not the nearest three |
| Every zone's first picture costs three times what its second does | the first view after a load draws what is still being sorted out: shadows of everything, all distances at once | when you write a table of costs, shoot the first view twice and take the second |
| Full-house GPU frame time collapses 15×–26× on an 8 GB card despite normal draw counts | 30–40 baked `VoxelGIData` resources stay resident on GPU even on hidden zones (>9.5 GB VRAM paging over PCIe), plus secondary `SubViewport` mirrors run full shadow atlases every frame | detach `v.data = null` on inactive `VoxelGI` boxes in `bn_bounce.gd` while keeping `VoxelGIData` cached in GDScript RAM (drops VRAM from >9.5 GB to ~4.6–5.1 GB), cap mirror `positional_shadow_atlas_size = 512`, and stagger secondary mirror updates |

### Shadows that are drawn again in every frame

A lamp's shadow map is kept until something in its reach moves. That is what makes fifty shadowed lamps in one building possible at all, and it is lost
without a word. The drum of the Last Light asked for 550 draw calls for its picture and **6,379 for shadows, in every frame**, with nobody in it. No
picture shows this, and no test did. `tools/shadow_cost.gd` prints both numbers for any view, then each lamp that is drawn anew and what moves in its reach.
What counts as "moved":

| It counts as moved | Why | Cure |
|---|---|---|
| Anything whose shader uses `TIME` in `vertex()`, in every frame, whether it sways or not | the engine reads the shader and cannot know more | plants, cloth and drops that sway cast nothing, or stand out of the reach of the lamps that matter; the breathing of a robe needs no shadow of its own. Or read the clock through a function (`float clock() { return TIME; }`, called from `vertex()`): the engine does not look into it, the leaf keeps its shadow, and the shadow keeps still (4.7.2: a garden went from every lamp to none) |
| Whatever moves on a layer that the **light** is meant for, though the lamp's shadow leaves that layer out | `light_cull_mask` decides whom a lamp hears of, not `shadow_caster_mask` (measured: one lamp, sixty boxes, one mover) | a figure's shadow (`SHADOWS_ONLY`: no camera sees it) lies on the layer of its own room, not on the layer of all people. One sleeper turning over upstairs had every lamp of the storey below drawn again, two hundred coats in their reach: 7,800 draw calls in every frame |
| What a script moves next door: a wheel that turns, a balance that never quite stops, heads that follow one | it moves | it moves only while somebody can see it: is this room the one that is walked in, or does the line from the eye to the thing pass through the opening (`watched`, `seen_through` in `black_ninth/bn_zone.gd`)? A doorway in the picture is not enough |
| ... and not where the thing is but where its **box** is | a crowd in one `MultiMesh` has a box as wide as the building: the breathing of 21 such robes was in the reach of every lamp there is | a shadow a head, one small node each (`Folk.shade` in `sn_folk.gd`: no clock in its shader, a box a person wide), moved only when its person has moved (3 mm, a third of a degree) |
| A cloud of particles, each and every frame, even motes that are far too thin to throw a shadow | the same | `cast_shadow = OFF` on every one of them |
| Not counted, though it should be: the copies of a `MultiMesh` with a box of its own (`custom_aabb`) | the lamps are told of the node, not of its copies | move the node, or do not give it a box; setting the same transform again is ignored |

So: 6,379 to 1,526 with a shadow a head, to 595 with the dust's switched off; those are one Withdrawn on their way through the noon light, which is what a
shadow is for. A lamp that did change is drawn twice, once for what the camera can see of it and then whole.

## Working

| Seen | Cause | Cure |
|---|---|---|
| A software render that never starts | two renders at once, or a race in the driver | one at a time, a watchdog, and a script that asks only for the pictures still missing |
| The engine stops for good just after the scene is ready | the main thread holds a shader's lock and waits for a compile job, and every worker waits for that lock (few cores, many shaders at once). `gdb -p PID -batch -ex "thread apply all bt 14"` shows it | more workers than shaders in flight: `[threading] worker_pool/max_threads=20` in a local `override.cfg` that is never committed |
| A batch fails at a script that had just been edited | the render was started before the edit was compiled | compile every changed script, the plan's too, before every render |
| A long view of nothing | the camera was guessed | compute it from the plan |
| A render aborts once in some hundreds of runs (`free(): invalid size`), and the log does not say where | not known. None of the scene's own threads: the sound was off, and nothing was being cooked | put a small library before the program (`LD_PRELOAD`) which at `SIGABRT` prints the thread, its name and the modules on its stack into the job's log; run the same batch again, unchanged. If it does not come back, write down that it happened, and what it was not |
| Two renders at once and neither finishes | four cores, and each wants them all | the smaller one waits; compile checks and tests fit beside a render, a second render does not |
| A render dies without a word (`Killed`) | memory: 1.5 GB for the engine and up to 1.7 GB for each large zone built (three of them: 6.5 GB); two such jobs and a small third one ran 16 GB out | two large zones a job when two jobs run, three when it runs alone; the batch by the zones its views see |
| It dies all the same, though everything that runs was weighed and fits | it was weighed at its first view. The same job took 5.4 GB there and 8.7 at its thirteenth, for with a renderer on the processor every new look leaves pictures and shaders behind. Or a large `git` job stood beside it (a fetch, a trial merge): it counts to the same limit | log the peak of every job for as long as it runs (`VmHWM`, every three seconds), take the largest, ten views a load; and no large git job while a round draws |
| Half a batch shows one draft and half another | a file was edited while the engine was still loading | render the reviewed draft from a frozen copy; edit the other |
| The second house opened in one sitting has no outlines on [Alt], or the lamps and the figures of the first | what a script keeps in `static` tables outlives its scene: a table is not read again, a setting is not put back | whoever sets something in a shared script puts it back in `_exit_tree`; a table read from a file is thrown away when the file's name changes. `tests/two_houses_test.gd` opens both, turn about, twice, and counts |
| Every floor's flood is green and the walk is not | a flood asks questions with a shape; it does not move a body | both, and the walk whole whenever a wall has moved. A step that is held up says what it touches; if that is nothing, where it wants to go and what it stands in |
| A new part of the test is green, and so is an old one that has not asked anything since | the new function has the name of one in the test it extends, and has silently taken its place | in a test that extends another, look a name up before using it; and see each part fail once |
| The parts of a walk pass and the whole does not | after ten minutes the residents are elsewhere | run it whole once, last |
| A shot shows a moving thing in the wrong place | staged by elapsed time | give each moving thing a function that sets its state, and call that |
| A whole furniture collection fails to load | one Git LFS pointer among its shards | check each file's size before naming a key from it |
| A "hole" that is no hole | one ray, on a seam | three rays before calling it a fault |
| In a plan or section the light stops on a straight line across a hall, and no such line is in the room | under a parallel camera Godot 4.7.2 looks its bounce light (VoxelGI) up at a point mirrored about the line of sight: x and y have the wrong sign, and each room is lit by its other half. It is seen only where the light differs from end to end, so most drawings "looked fine" | no parallel camera: a real one 4 km off (60 times the sheet's width for a great section), `PROJECTION_FRUSTUM`, its `size` measured at the cut, near = the distance. A room 30 m deep comes out 1 % smaller at its back wall. Lamps' `distance_fade` and parts' `visibility_range` go off for the drawing, the sun's shadow reaches as far as the camera, and whatever asks where the visitor is gets the place of the cut (`sanctum.gd`, `_set_cut`) |
| In a section the thin shafts of light are made of specks, each pixel all or nothing | the shader begins its reckoning at the camera, five kilometres off: from 28 million it takes 28 million, and what is left is rounding | begin near the thing: at the plane of the cut, or where the line of sight enters the mesh |
| ... and the line that did just that was there, and had never once run | it asked `PROJECTION_MATRIX[1][1] > 40` for the drawing's narrow camera. The engine turns the picture over for Vulkan: the number was -120. Four shaders had it, and sixteen drawings had been looked at and called good | `abs()`. A branch is believed when it has been SEEN on both sides, side by side: paint it white and black once. Four shapes in an empty scene show it in 20 seconds; the well takes four minutes |
| Every wall that faces the sun has a bright edge, in inner rooms too | the job was run without the exterior: nothing told the outside sun to keep out | a room with a window has its own sun; the sky's lights the exterior's layer only, and is off when there is no exterior |
| One thing is bright magenta, in one picture of a room and in no other | the rooms share one table of materials and add theirs to it by name. This one drew with a name that only its neighbour gives, and the picture was taken without the neighbour | every zone gives what it draws with, also for a part it borrows from another's script. `mats.gave` and `mats.asked` keep who did what, and the walk test asks (`--part=names`, 20 seconds) |
| A felt mat is another felt than yesterday | the same table: two zones gave one name to two stuffs, and the last one loaded wins, for the whole building | the same test; `tools/key_clash.gd` lists the clashes alone |
| That test is green, and one name still means two stuffs | who makes a stuff on demand asks first whether the name is there, and takes what is: "is there already" hides the clash, and only the whole building shows it, never a zone by itself | give every zone a table of its own and compare the recipes by name (`black_ninth/tools/name_clash.gd`; that house's walk test asks it too) |
| The last picture set differs from the approved one in a room nobody touched | a group was killed for memory and an old picture lay in the folder | the new set goes into an empty folder, and the count is checked before anything is compared |
| A loop that alters an array through `(a[i] as PackedVector3Array)[j] = v` does nothing, and nothing complains. So does `(d["ms"] as PackedFloat64Array).append(x)` | the cast makes a copy | take it out, change it, put it back; or a plain variable for each list |
| A measuring tool handed over with the building had never once come to its end | it compiled, it started, it was slow here in any case; the trap above kept its list empty and its first view waited for ever | run every tool that is handed over to its last line, on the smallest case there is. And let it say every 20 s where it is: silence hid it |
| In the empty niche hangs a cross | a stand without its robe: a pole and a straight bar, with a lamp on it | give it the shape of what is missing: falling shoulders, a closed neck (a collar left open, a ring, throws a wheel on the wall; closed, it throws a head and shoulders). Small, and on a thin pole in a black block, those same shoulders were a crossguard: a sword in a stone. For a small robe take what a tailor takes, a form with a waist, a seam and a turned cap (`Parts.form`): the one shape in a niche that says a garment is missing, and how big it was. Look at whatever is empty, lit and alone as a stranger to the place would: it has become a sign |
| Behind every head in a lit niche stands a cross; the face hung on a double door is a crucifix; so is each mark of a ruler laid in the floor | joints that meet in the middle of what is shown: two slabs by two, four panels, a mark that runs across its line | one pair of slabs, three rows of panels, marks on one side of the line only. Before a thing is hung in the middle of a field, look at what the field's own joints do there |
| A shop sign in an invented script says "YP" | a fork and a knife, from ten steps off | read each sign at the size it has in the pictures, in the reader's alphabet too; take another word |
| A brass drain in a tiled floor cannot be seen | turned on the lathe from the inside out, it faces the floor | the outline runs from the outside in, or from the foot up; `tools/inside_out.py` lists it whatever its size |
| A lit door in a picture is asked for by everybody who sees it | light says there is something | a room behind it, or no lamp over it |
| The turntable shows an empty stage | the function draws a part and returns its name, and nobody has put it anywhere | `--put` |
| Three rounds of a whole zone, a minute's loading each, to shape one curtain | the thing was judged in its room | put it on the turntable first (`tools/see_part.gd`: one part, one lamp, half a minute) |
| A helper comes back in the middle of its work and calls it a partial result | a helper has a limit of turns (200 here) | send it on by its id: nothing is lost. Tell it beforehand to put several patches and the compile check into one call, and not to stand in a queue asking |
| From the hall's far end there is a piece of evening sky under the god's elbows | a zone two doors on is drawn only for whoever is near its door, and the haze had hidden it | the distance at which a neighbour is drawn is measured from the farthest place that can see through both doors; for whoever stands in a third zone, a plain wall in the opening (`Blind_...`) |
| Of the ten faults that break the place not one is on the maker's own list | the maker sees what was meant | the critic gets the pictures and the brief, writes the first impressions down, and opens the plan last |
| A hundred and fifty metres of stair, used by everybody who lives there, turn out to be black | it stood in none of the standard views, and what has no view is judged by nobody, neither maker nor critic | list the rooms and ways of the plan beside the views, and give each that has none one of its own; the servants' way first |
| A drawn section is lines on black, and nobody can tell stone from night | walls have one face, the one that looks into the room | `tools/solid.py`: each line of the cut knows which side its air is on; votes along rows and columns, and the plan's rooms, say what is stone |
