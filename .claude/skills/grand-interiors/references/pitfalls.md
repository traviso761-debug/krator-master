# Pitfalls met on the Sanctum

What was seen, why, and what cured it. Most cost an hour the first time.

## Light

| Seen | Cause | Cure |
|---|---|---|
| Light on a wall no lamp in this room can reach | a lamp without a shadow in the next room | a render layer a zone; lamps cull to it (light.md) |
| Dark bands across a window's sun | another zone's cornices, outside, cast into it | `shadow_caster_mask` as well as `light_cull_mask` |
| The lower half of a room black under a pendant | the lamp stood inside its lantern, whose floor shaded everything | the lamp 0.3 to 0.6 m under the lantern |
| A niche's sides burnt white | a lamp inside the niche | a small spot in the niche's head, aimed at the figure |
| A hard dark line below a coffer | an area light above the coffer's lowest edge | set it level with that edge |
| Amber rooms go red at their edges | deep amber falls off through red | paler amber, and a cool ambient beside it |
| Small brass things are black | pure metal reflects a dark room | metalness at most 0.5, albedo raised |
| Marble blistered round every highlight | the ashlar's normal map at full strength on a polished stone | normal scale 0.18, more roughness |
| Pale cloth is grey | library scans of cloth are mid-grey | a gain of 1.3 to 2 on that material |
| A room "asleep" is still lit | the bake was made with its lamps on | fade `VoxelGI.data.energy` and the fog's share with the lamps |
| Four renderer errors a frame | moving pieces set to `GI_MODE_DYNAMIC` beside a turned VoxelGI box | `GI_MODE_DISABLED` on whatever moves |
| Small rooms full of brown or white milk | the fog takes too much of the bounce | `gif` 0.08 to 0.12 there (light.md, air) |
| A dark room looks misty only in some pictures | the picture before it was of a bright one, and the fog remembers | start the fog afresh after a jump |
| Rugs and velvet shine like a wet mirror | cloth left at the default specular | specular about 0.14 on every cloth |
| Boards black with a wine-dark gleam | mahogany's albedo is nearly black and red: no tint can save it | choose a texture by its linear mean, then tint |
| A blue line on the edges of a black plinth | a window's area light in the next room, without a shadow | give it one, or cut its range at the wall |
| Metal statues sparkle like tinfoil | a faceted scan under many lamps | black bronze, or roughness over 0.45 |
| Gilt close up is crumpled foil | the metal's normal map at full strength | normal scale at most 0.3 on what one stands beside |
| Speckles on robes | figures shadowing themselves | draw their shadow with one simple shape, slightly smaller |
| A white court has turned orange | the bake used the raw colour of a red wood that its shader draws grey | give the stand-in its colour by the shader's own steps: grey first, then tint, then gain. One wrong stand-in tints every room it stands in |
| A hall is right when shot alone and has no bounced light when it is the second one entered | the engine's VoxelGI comes back dark after it has been hidden (4.7.2), and it stays dark | three frames after a zone is shown again, give each volume its own data again (`gi.data = gi.data`); in the same frame is too early |
| Hatched white bands of sun on an inner floor, or a skylight that is black | the picture was made without the neighbour that shades the sun, or that is seen through the glass | a batch loads every zone the room `sees`, not only the one it stands in |
| A thin rail's shadow is a dotted line | the rod is finer than a texel of the sun's shadow map | it casts none (`shadeless`); its posts and handrail do |
| Black glass sparkles in blocks beside a bright window | screen-space reflections breaking up on many small glossy steps | less gloss on small stepped things, gloss on large flat ones |

## Geometry

| Seen | Cause | Cure |
|---|---|---|
| Sun through a solid wall | walls are drawn on one side only | `cast_only` boxes behind them |
| An arch cut off at the top | recessed orders widen outward past the wall's top | check head + orders x os < top |
| Two rooms do not meet by 30 cm | each was measured from its own plan | compute the joint from both plans, in one function |
| A bridge or lift lands in a railing | two scripts each knew where the landing was | one function, used by both ends |
| Six windows of the roof hang over nothing | the roof's edge was guessed | print an outline in the room's own axes before placing anything on it |
| A long view down a shaft ends on a floor that should not be there | each tier of the shell had its roof drawn as a lid, and the shaft goes through all of them | rings, not lids; look down every shaft once |
| Daylight and other people's feet under a door | an opening asked for without a sill has no floor in its reveal | give the recess its own floor; look along the skirting |
| A parapet hides what the gallery is for | it was a solid plate | openwork: a cut-out pattern on a plate, closing to a solid band when a bar is under a pixel (`sn_grille.gdshader`) |
| A ring reads as a polygon | 24 sides, seen from two metres | 72 for anything one stands beside |
| A head on a plinth reads as an urn | a face on a foot with nothing between | shoulders, collar, neck, and the head-cloth's fall behind; turn it toward whoever comes in |
| A statue scaled up looks like plastic | its grain grew with it | seams and grain in world metres, plates for its size |
| Something one placed is nowhere, and nothing complains | its transform was applied twice: once by hand, once by the frame already pushed | a test that every part stands beside the rooms of its own zone (`_strays` in the walk test); it found three at once |
| A railing's ornament is clutter | the figure was laid over the bars | make the figure where the bars change direction, and end every slat on an upright. Draw it flat, in numpy, before building it |
| A line that ties the building together stops at a door | nobody asked where it goes | follow it to its end and make the end a place: here it runs out over the clouds |

## Feet

| Seen | Cause | Cure |
|---|---|---|
| The visitor stops at a sill | a capsule of 0.36 m climbs about 0.13 m, whatever `floor_snap` says | a ramp hull at every step higher than that |
| Falls through a floor that is there | a ray went down the seam between two hulls | ask three rays; let neighbouring hulls overlap |
| Slides off a turning platform | it is an `AnimatableBody3D` with its own velocity | move the visitor by the platform's transform and set `platform_floor_layers = 0` while aboard |
| Held between two people for ever | residents' bodies closed round the visitor | nobody whose body would overlap the visitor is solid, and one who is leaned on gives way |
| Climbs into a forbidden place | a kerb stops a walker, not a jumper | make the place worth visiting, or rail it at 1.1 m |
| Trapped behind a screen pushed shut | doors were tried from one side | every leaf opens from both |
| A gate that sinks into the floor still stops people | its collider was taller than its travel | no higher than it sinks |

## People

| Seen | Cause | Cure |
|---|---|---|
| Robed figures look like chess pawns | a flared cone, a round hood, even pleats | shoulders, a cowl that closes under the chin, folds of uneven width, elbows. Look from behind |
| A square of 70 looks deserted | too few, and spaced evenly | 130 near, in knots of three to five, facing each other |
| A resident walks through a curtain and stays visible | a room beyond it that is not drawn | mark that node of the walk graph as inside: the person is hidden there |
| Residents walk through the masts one has just added | their lanes were drawn before the masts | the flood test after every new thing that stands on a floor; nodes in the gaps, not beside the objects |
| A crowd at a new place empties an old one | the same people, more places | count heads by place through a day before and after |
| People on the wrong storey | paths searched on a flat graph | nodes with heights; stacked levels joined only by stairs and lifts |
| One side of a great hall is full and the other empty | everyone takes the seat nearest the way in | each gets a bay by a hash of who they are (`place["spread"]`) |
| Residents spend their free hour in the lift | the hour was counted from leaving | count a stay from arrival, and go only where there is time to arrive (`_out`); eat where one is when the table is too far |

## Cost

| Seen | Cause | Cure |
|---|---|---|
| One small room draws six million triangles | a quilted door of half a million, drawn again for the shadow of every lamp | count triangles x copies x shadows before looking at anything else. Fewer sides on what is small, no shadow from what hangs flat on a wall |
| Two gigabytes of stone | textures read from their files and kept as plain pixels | the game's cook (`krator/cook.gd`): BC7 for the card, made once, read back after. Do not cook at the door: a first visit takes the pixels and cooks behind the visitor's back |
| The first cook takes minutes | the compressor is slow and uses every core | one thread, one map at a time, a rest after each, stopped on leaving |

## Working

| Seen | Cause | Cure |
|---|---|---|
| A software render that never starts | two renders at once, or a race in the driver | one at a time, a watchdog, and a script that asks only for the pictures still missing |
| The engine stops for good just after the scene is ready | the main thread holds a shader's lock and waits for a compile job, and every worker waits for that lock (few cores, many shaders at once). `gdb -p PID -batch -ex "thread apply all bt 14"` shows it | more workers than shaders in flight: `[threading] worker_pool/max_threads=20` in a local `override.cfg` that is never committed |
| A batch fails at a script that had just been edited | the render was started before the edit was compiled | compile every changed script, the plan's too, before every render |
| A long view of nothing | the camera was guessed | compute it from the plan |
| Two renders at once and neither finishes | four cores, and each wants them all | the smaller one waits; compile checks and tests fit beside a render, a second render does not |
| Half a batch shows one draft and half another | a file was edited while the engine was still loading | render the reviewed draft from a frozen copy; edit the other |
| The parts of a walk pass and the whole does not | after ten minutes the residents are elsewhere | run it whole once, last |
| A shot shows a moving thing in the wrong place | staged by elapsed time | give each moving thing a function that sets its state, and call that |
| A whole furniture collection fails to load | one Git LFS pointer among its shards | check each file's size before naming a key from it |
| A "hole" that is no hole | one ray, on a seam | three rays before calling it a fault |
