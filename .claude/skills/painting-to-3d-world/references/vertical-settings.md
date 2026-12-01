# Vertical / stacked settings (tree city, cliff town, tower, arcology)

Distilled from Mav's Refuge (`examples/mavs-refuge.html`, source in `examples/mavs-refuge-src/`,
contract in `references/example-api-contract.md`). Use this when the same x,z exists on several
levels, so a 2-D ground mask can no longer be the single source of truth.

## 1. A layout fragment that builds nothing (`30-layout.js`, `32-branches.js`)
Owns every position; every later pass only reads it.
- **Supports as functions, not meshes**: `trunkR(tree,y)` (vertical trunks, centred) and limb skeletons
  `BRANCHES[{tree,kind,pts:[{x,y,z,r}]}]`. Bark skins them exactly; platforms, ramps, spiders and
  flyers are all fitted to the same numbers. State the tolerance (the bark pass used a 32-gon with
  ±1.7 % relief and root flare below +45 m — the carving pass and the lift shaft both needed to know).
- **Platforms with explicit levels**: `levels[k] = {kind, y (floor top), H, Rout, gw (open gallery),
  depth, Rin}`. Each lower level steps IN ~3 m and keeps an open gallery at the rim, so the side view
  is a legible cross-section without cutting anything away.
- **Stair bays**: N radial slots per platform running through every level. Lane A carries the flight
  (descending inward from the gallery), lane B the corridor back out; flights stack scissor-fashion
  with constant headroom. `stairOf(P,bay,k)` returns the geometry; floors get matching wells
  (`RING_HOLES`). Invariant: every flight lands inside its level (`rBot - 1.5 >= Rin`).
- **Lots and rooms are annular sectors** `r0..r1 × a0..a1` cut by streets (bridgeheads + bays).
- **Carried things are planned here**: a satellite platform gets an `under` bough (sits on it) or an
  `over` bough (hangs from it), generated as a Bezier, sampled against every platform volume and
  bridge span, retried at jittered angles, and only then published.
- **Walk graph** `NAV{nodes,edges,adj}`: nodes carry y and a tag (promenade, gallery, stairtop, door,
  bridgehead, spiral, ground…), edges a kind (deck stair bridge spiral ladder ground). Sagging spans
  expose `bridgeY(br,t)`. Insert nodes ON rings at exact angles so spokes are straight. Assert full
  connectivity in the harness; recompute the count in any later fragment that adds nodes.

## 2. A polar frame per structure
`platXZ(P,r,a)`, `platOutDir(P,a)`, `platAngleTo(P,x,z)`; oval = per-axis scale, square = divide by
max(|cos|,|sin|). Angular half-width of something `w` metres wide at radius r is `w/(2r)` — test
EXTENTS against streets, not centres.

## 3. A kit that can express the shapes (`45-kit.js`)
- Instanced primitives with full rotation: `rot` = yaw number, `[rx,ry,rz]` Euler 'YXZ' (sloped
  planks: `[-atan(slope), atan2(dx,dz), 0]`), or a quaternion.
- `BEAM(a→b)` / `ROD(a→b)` need a **no-roll basis**: `Y=dir, X=normalize(up×Y) (fallback 1,0,0),
  Z=X×Y`. `Quaternion.setFromUnitVectors(up,dir)` leaves an arbitrary roll — square struts survive it,
  walls and slabs become diamonds.
- Merged builder, one Mesh per family, vertex colours, world-unit planar UVs chosen from the face
  normal: `SECTOR` (annular-sector prism with a faces mask), `RING_HOLES`, `SECTOR_ROOF` (hipped roof
  over a sector, with overhang and soffit), `MCONE` (cone/frustum tiers), `TUBE` (parallel-transport
  frames, `rfn(i,ang)` radius multiplier for buttresses), `MQUAD/MTRI`.
- Winding checked once by cross product per primitive. For a tube with `B=T×N`, the outward-facing
  quad order is `(a0,b1,b0),(a0,a1,b1)`; the start cap winds opposite to the end cap.
- Bake-order guard: set a flag when the kit is drained; a later push writes to the error panel.

## 4. A light VOLUME
`N` horizontal slabs of `RES²` packed into one RGBA atlas (Mav's: 256² × 40 slabs of 8 m over
±1024 m, 8×5 tiles, ~10 MB). Bake: splat each lamp into its two nearest slabs with linear weights.
Shader (injected before `<aomap_fragment>` on every Lambert material): slab `f=(y-Y0)/DY`, fetch
`floor(f)` and `+1` from their tiles, clamp uv half a texel inside the tile, lerp. Channels:
R warm lamps · G window spill (scaled by the fraction of windows lit now) · B second lamp colour.
Expose `nlMaterial(mat,key,extraHook)` and require it of every pass that creates a material — bark,
foliage and creatures included. Windows: one InstancedMesh of panes, colours re-evaluated every few
sky-minutes from per-window hashed on/off hours (on 17:10–21:00, off 20:50–01:00, 5 % all night).

## 5. Dev tools carry height
Probe and polygon marker return `[x,y,z]` and raycast every pickable mesh. Inspector: per-mesh
`userData.inspectFn(instanceId)`/`inspectLabel` first, then the SMALLEST `REGISTER`ed cylinder
(`{name,label,x,y,z,r,h}`, or a `seg` for bridges) containing the hit, plus the level it sits on,
then the material family. Path viz: a `PATHVIZ` registry any population pushes
`{key,label,color,paths()}` into; one LineSegments, zero draw calls while closed.

## 6. Invariants that earned their keep
nav-connected · bridges-sane (length, heads on rims) · bridges-clear-of-trunks ·
platforms-disjoint (3-D) · stairs-land-on-floor · N-stairs-per-level · ramps-stop-short-of-ground ·
wild-to-occupied tree ratio · trees-out-of-river.

## 7. A city carved under a drawn ground (Dhelv, Oct 2026)

Dhelv (`settlements/dhelv`, on the Zeijani kit) is a city cut into a spur of rock: a hall under a dome, light wells,
tunnels, an outpost on the cliff's foot. The rock is a meshed field (`core/terrain/39-core-cavern.js`); the land over
it is the page's own heightfield.

- **Keep one of the two grounds.** Where the world's heightfield and the cavern's field both draw the ground they
  z-fight. Drop the cavern's ground triangles under the world's (a `groundKeep(x, z, y)` test per triangle) except
  round the openings. Wherever the world then cuts its ground (a mouth, a carved front), the cavern must keep its face
  there instead, or the view goes through the hill; and keep that rock meshed from afar, or the hole shows the sky.
- **A heightfield tile across a sheer step is a ramp.** A 5 m tile from the cliff's foot to its top slants across the
  whole cell, in front of the face, and buries anything carved into the foot. Cut it out over each front (a box with a
  floor and a top in the ground's shader) and keep the rock's own face behind it.
- **Snap a fine tile's edge onto its coarser neighbour's.** A T-junction between tiles of 5 and 10 m leaves cracks the
  sky shows through; lay the fine edge's vertices on the coarse edge's straight line, and hang a skirt under it too.
- **Give the cut-away a top.** A cut-away box opened the rock and the ground above its site as well; stop each box a
  little over the site's own height.
- **A cliff casts no shadow.** A caster larger than the shadow camera's box draws its shadow only inside the box: a
  dark rectangle that moves with the view.
- **Weather with hashes, not sines.** Column facets of random widths, each at its own depth, a slow value noise over
  them and a few broken heads read as rock; three octaves of sine still read as a pattern from afar.
- **Slice a turned footprint for the walk blockers.** Walk blocks are axis-aligned: one round a turned building blocks
  a wide box (a temple's stair went unwalkable). Cut it into pieces under a metre, each its own box.
- **Blend level pads by weight.** Under a grassy hill with level pads for the buildings, taking the strongest pad at
  each point leaves seams and walkers off the floor; a weighted average does not.
- **Invariants that earned their keep here:** the void never open to the sky but at its openings; the ways walked from
  the gate to every district (each with its negative: a way removed must fail); the well floors lit at noon; no trees
  on cliffs or in buildings; headroom on the carved ways; draws and triangles within budget at every view, underground
  and on the surface.
