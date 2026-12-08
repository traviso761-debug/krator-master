# Arcoforte, as built: review (2026-12-08)

`tools/asbuilt` (adapter `arcoforte`) on `kits/arcoforte/dist/arcoforte.html` (origin/main e28e98461): every cutaway unit
opened (`ARCOFORTE_HOST.showUnit`), its storeys' partitions read from `af:storey:*` despite probeSkip, and the pieces read
from the page's tag registry (`AF_TAGS.records`, class `furniture`), because `AI.furnishPlan` does not go through
`furnishRoom`. Each core room is linked to the nearest core over it (`coreLinks`), since the plates keep no stairs.
`FINDINGS.md` lists every finding; the sheets (236) are not committed. Nothing in the build was changed.

The run: page ready in 21 s, no page errors; 12 units, 788 rooms, 8,534 pieces; the index read 103 meshes (60.5 k
triangles) as architecture, the storeys' partitions among them; 3,219 findings; 132 s. One sheet failed to render
(`harbour_works/00-y5_9`, a screenshot protocol error); its SVG is there.

## 1. Whole blocks with no way in (633 rooms "cut off" in 15 groups)

Reach: 155 of 788 rooms from 155 entrances, and the 155 are the rotunda's rooms (145) and a few others, each with its own
door out. Every other block is cut off whole: the west and east cities (all 126 and 124 rooms), the west and east
linear blocks (100 of 101, 72 of 74), the two bastions (78 each), the central tower (30 of 31), the harbour works (22 of
23). The core links join each block's storeys into one group (one group a block), so the stairs are not what is
missing here: **no room in those blocks records a door to the outside** (the cut-off rooms carry one door each, to their
corridor, and no `>out`). The plates (kits/ancients-interiors 35-ai-plates.js) end a bar in `core` rooms but give the block
no entrance: a street door, a bridge to the rotunda or a lift to the deck is needed in the plan. The same holds for the
other targets on the plates (Arcodiga and Stonebow's reviews, the Ancients' cores).

## 2. The rotunda's doors open onto space no room claims (145 "onto unclaimed")

Each of the rotunda's 145 entrances (`af.rot.s*.r*>out`) comes out in enclosed space under the deck (`arcoforte:pave`):
the rotunda's own ring hall or light well, which the plan does not record as a room. 528 of the 1,351 "enclosed" findings
are the same space. Record the ring as a room (then the rotunda's rooms reach each other through it) or open it to
the sky. The rotunda's core doors run into the shell 0.99 m beyond their line (2, storeys 0 and 1); its top core
(storey 5, y 186.4) has nothing drawn over it; and ten of its light stems (`yuni_ancient_light_stem`) stand outside the
core's outline.

## 3. Heights

- 577 "taller": mostly harmless. The storey slab over a room stands 0.58 m over its record's top (the harbour works,
  the cities, the bastions); the top storeys reach the deck (`arcoforte:pave`, up to +12.4 m).
- 169 "shorter", all in the linear blocks: the deck (`arcoforte:pave`, y 91.5) runs through the upper storey's rooms 1.7 m
  under their tops (93.2): `af.lw.s1.*` and `af.le.s1.*`. The linear blocks' top storey stands into the deck; lower it or
  cut the deck over them.
- 317 "shell inside": the rotunda (147) and the bastions (78 each): the outer shell's curve and the concrete standing in
  the rooms' volume (the bastions' battered walls). Harmless if no tall piece stands at the wall.
- The promenade's upper hall: the floor drawn 1.2 m over the record (160.2 against 159).

## 4. The rest

- 8 baths in the west city's storey 3 (`af.cw.s3.r0`, `r12`, `r14` ..., 136 m² each) hold no piece.
- `linear_east:af.le.s1.hall>out` is not cut in the shell.
- 1,351 "enclosed": the rotunda's ring (528) and the harbour works' vaults under the deck (450, fallen lintels among them),
  then the central tower, the cities and the linear blocks: volume the plates do not plan.
