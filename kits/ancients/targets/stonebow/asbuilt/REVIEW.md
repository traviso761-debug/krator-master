# Stonebow (the canyon-bridge arcology in the Ching-Ma Shut-In), as built: review (2026-12-07)

`tools/asbuilt` (adapter `ancients`, `--index-per-unit`) on `kits/ancients/dist/stonebow.html` (origin/main dfee8f43c): every
interiors site the page plans (`AIK.sites[].plan`, from targets/stonebow 8av1-stonebow-interiors.js on kits/ancients-interiors'
plates). Three sites: the intact arcology (`stonebow.<zone>`: crown, bow, city, tourist, pylons, vaults-w, vaults-e), the
refurbished one (`refurb.<zone>`) and the ruin (`stonebow.1`, one unit). `FINDINGS.md` lists every finding;
`<unit>/NN-y<level>.png` are the sheets (460, not committed). Nothing in the build was changed.

The run: page ready in 7 s, no page errors; 15 units, 5,912 rooms; 248,698 triangles indexed per unit; 23,547 findings;
55 minutes on the arc lane.

## 1. The plan has no way between storeys (5,808 of 5,912 rooms "cut off"): real, in the plan

Each storey is a plate with its own corridor, and the bar plates end in a `core` room (the stair and service core,
35-ai-plates.js `ends`). The adapter links a core to the nearest core over it (within 15 m up, outlines overlapping): on
Stonebow almost none stands over another, so the plan holds no route up or down.

- The bow (`sb.bow.l<n><n|s><w|e>`, 8av1 lines 74-88) shrinks level by level (half-lengths 220, 180, 136, 92 m), and each bar's
  core is at its outer end (`ends:['core','store']` west, `['store','core']` east): the cores of successive levels are 40 m or
  more apart.
- The crown's bar storeys (`sb.crown.s1n`, `s1s`, y 508) end in a core at x -64; the storey under them is three halls
  (`hall`, `galw`, `gale`, y 496) and the one over is the observatory hall (`obs`, y 520, x -26..26). No core of the crown's
  meets another storey.
- The city and tourist blocks (`sb.city.b<n><n|s>`, `sb.tour.*`) and the vaults the same way: 548 cut-off groups, each one
  storey's corridor with its rooms.

Only the rooms on a storey with a street door are reached (104, from 104 entrances). The kit may draw stairs or lifts the plan
does not record; if it does, the plan should carry them (`B.stairs[].rooms` [lower, upper], as `planBuilding` gives), because
`kits/interiors` life navigation (47-life.js `IX.life.nav({rooms, plans, stairs})`) walks the plan, not the drawing. If it does
not, stack the cores (one column per block, the same x and z on every level) or give each level a stair room over the one
below. Not checked: whether the page joins these storeys some other way.

## 2. In the ruin, the broken partitions close their doorways (374 "not opened"), and the refurbished vaults (63)

374 of 437 uncut doorways are in the ruin (`stonebow.1`: the city's bars 107, the bow's 109 and on), 0.06 m from the door line:
the shared ruin pass (8zz-interiors.js `interiorPass`, a broken partition's stub drawn with `door: null`), as on Arckibuz and
Arcodiga. The other 63 are in the refurbished site's vaults (`refurb.vaults-e` 36, `refurb.vaults-w` 27: the bars'
`>corr` doors, `sb.vw.bar0n.*`), where the refurbished state keeps (or redraws) a broken partition: check which pass draws the
vaults' partitions in the refurbished state.

## 3. The kit's floors stand inside the rooms (1,382 "shell inside"), and the storeys are far shorter than the kit's (5,857 "taller")

- 1,198 rooms of the ruin, and the refurbished vaults (182), hold faces of the outer architecture: in the vaults a floor at
  y 342.4 inside the bars' storey (a 51 m² run through the corridor `sb.vw.bar0n.corr`). The ruin's are the rubble and
  fallen slabs (expected in a ruin, unless they block a room's only door).
- The crown's observatory hall (`sb.crown.obs.hall`, every site) has 2,040 m² of the kit's architecture inside it at y 523.7
  and its ceiling 3.9 m under the record's top (523.6 against 527.5): the hall's 7.5 m is drawn as 3.6 m; the kit's roof or a
  slab of the crown cuts it.
- 5,857 rooms see their first ceiling 3 to 57 m over their top (most 7 to 10 m, 348 by 57 m): the plates' storeys (4.2 to 5.2 m)
  sit in the kit's taller volumes, the space over them claimed by no room. Harmless for walking; a light hung from the
  record's top floats.

## 4. Unclaimed volume (10,060 "enclosed")

Enclosed space no plan room claims, over every unit: the truss, the pylons and the space over the short storeys of section 3.
As on Arckibuz and Arcodiga, read it with the plan: the solid structure is expected; a hall the kit draws and the plan
leaves out is not.

Every furnished room holds pieces; no piece found over a void or clashing.
