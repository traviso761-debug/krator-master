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
| Speckles on robes | figures shadowing themselves | draw their shadow with one simple shape, slightly smaller |

## Geometry

| Seen | Cause | Cure |
|---|---|---|
| Sun through a solid wall | walls are drawn on one side only | `cast_only` boxes behind them |
| An arch cut off at the top | recessed orders widen outward past the wall's top | check head + orders x os < top |
| Two rooms do not meet by 30 cm | each was measured from its own plan | compute the joint from both plans, in one function |
| A bridge or lift lands in a railing | two scripts each knew where the landing was | one function, used by both ends |
| Six windows of the roof hang over nothing | the roof's edge was guessed | print an outline in the room's own axes before placing anything on it |
| A statue scaled up looks like plastic | its grain grew with it | seams and grain in world metres, plates for its size |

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
| People on the wrong storey | paths searched on a flat graph | nodes with heights; stacked levels joined only by stairs and lifts |

## Working

| Seen | Cause | Cure |
|---|---|---|
| A software render that never starts | two renders at once, or a race in the driver | one at a time, a watchdog, and a script that asks only for the pictures still missing |
| A long view of nothing | the camera was guessed | compute it from the plan |
| The parts of a walk pass and the whole does not | after ten minutes the residents are elsewhere | run it whole once, last |
| A shot shows a moving thing in the wrong place | staged by elapsed time | give each moving thing a function that sets its state, and call that |
| A whole furniture collection fails to load | one Git LFS pointer among its shards | check each file's size before naming a key from it |
| A "hole" that is no hole | one ray, on a seam | three rays before calling it a fault |
