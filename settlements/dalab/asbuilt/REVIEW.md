# The Dalab set, as built: review (2026-12-08)

`tools/asbuilt` (adapter `dalab`, the Xanadu base with `classify: 'generic'`) on `settlements/dalab/dist/dalab-set.html`
(origin/main e28e98461): every building of the set and the rooms core/furnish's `interior()` furnishes (kept through
`sets.furnish`), the modular houses (`dalab_mod_*@<seed>`) included. `FINDINGS.md` lists every finding; the sheets (133)
are not committed. Nothing in the build was changed.

The run: page ready in 10 s, no page errors (the `dist/dalab-set.tex.*.js` bundles pulled from LFS first); 73 units, 227
rooms; the index read 171 meshes, 1.08 M triangles, all as architecture; 842 findings; 36 s.

## 0. Read first: every street door is blocked just outside it (84 "into a wall"), so nearly nothing is reached

Reach: 6 of 227 rooms from 5 entrances; 221 cut off in 118 groups. All 84 "into a wall" doors are ways out (`>out`), and
each meets mesh 0.15 to 1.09 m beyond its wall line (median 0.26 m): the huts (`dalab_hut_a`, `_b`), the compound's
east and west huts, the halls (10), the priest compound, the palace mound, the embassies, the clinic, the giant household.
One house after another, the same few tenths of a metre.

Two readings, not settled by this run:
- **the tool's**: something drawn just outside each door (a step, a sill, a threshold stone, a door leaf standing open,
  the eaves' thatch skirt reaching the ground) is read as wall. The generic classify drops door leaves only by name or
  userData; the index line shows no shell, so every mesh counted as architecture.
- **the build's**: the door records stand on the inner face of walls drawn thicker than the opening, or the opening is cut
  on another line.

Check one hut (`dalab_hut_a`, door at x -22, z 2.83) in the page: what mesh lies 0.26 m out from the door. If it is a step
or a leaf, mark it (name or `userData.kind`) or widen the adapter's classify and rerun; sections 1 to 4 stand either way.

## 1. Doors not cut (45 "not opened")

The rowhouse (`dalab_rowhouse`, 7: `terrace.cottage>out#1` 0.11 m off the line, and the door between the two cottages
0.42 m off), the rich modular houses (3 each in `dalab_mod_rich@1857440384`, `@1425148530`, `@1020859086`,
`@4148368609`), the chapterhouse, the halls, the palace mound, the poor and middle modular houses, the shops' first
street door, the third hut's cottage door (0.03 m off): the drawn wall has no opening on the record's door line.

## 2. The palace mound: every terrace's floor drawn over its records (38 pieces over a void)

`dalab_palace_mound`'s three terraces stand 1.0 to 1.46 m over their rooms' records (lower terrace 4.59 against 3.2, mid
9.26 against 7.8, upper 13.21 against 12.2), and 38 of the 41 "over a void" pieces are there (the upper living room 10,
the mid hall 8, the study 7 ...): placed at the record's floor, inside the terrace's fill. The noble house A's upper
storey is the same (+1.37 m, bedroom, second bedroom and study), and the priest compound, the chapterhouse, the high mound
and the clinic (+0.85 m in noble house B's bed alcove). Set the rooms' `y` to the drawn floor, or the drawing to the
records. The smithy's metate and forge stand over no floor at all (2 pieces).

## 3. Ceilings and shells (53 "shorter", 142 "shell inside", 17 "taller")

- The huts and the compound's huts read their drawn ceiling 0.55 to 0.62 m under the record's top (1.65 to 2.33 m from
  the floor), and 142 rooms have the outer architecture inside them (122 to 225 m² of faces in a single hut): the thatch
  cone or dome reaching down into the room. A tall piece goes through it. Either the record's top is set for a box room
  under a sloped roof (harmless if no piece is tall), or the roof sits low.
- The tower of noble house C, the windmill's base and the watchtower's foot (5 to 8 m over the record), the smithy (1 m):
  the space above no room claims. Expected for towers and mills.

## 4. The rest

- 210 "enclosed": volume no room claims, 77 of them in the halls (`dalab_halls`): the halls' inner courts and aisles.
- 3 ways out onto unclaimed space: the smithy (2.28 m up), the weaver's loom hall, the biogel vat hall.
- 1 overlap: the giant hall's kitchen and hormone dispensary share 5.4 m².
