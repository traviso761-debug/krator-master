# The Dalab set, as built: review (2026-12-10)

`tools/asbuilt` (adapter `dalab`, the Xanadu base with `classify: 'generic'`) on `settlements/dalab/dist/dalab-set.html`
(origin/main e28e98461): every building of the set and the rooms core/furnish's `interior()` furnishes (kept through
`sets.furnish`), the modular houses (`dalab_mod_*@<seed>`) included. `FINDINGS.md` lists every finding; the sheets (133)
are not committed. Rerun 2026-12-10 (the towns session, after the palace mound's fixes): 544 findings (635 before, 565 after the first fix); section 2 says what changed.

The run (rerun on `claude/asbuilt-checks-2` 80d7744ac's tools/asbuilt, which takes the kit's closed door leaves, `vDoorLeaf`,
`vDoorGlass`, `vDoorHw`, as leaves by mesh): page ready in 9 s, no page errors (the `dist/dalab-set.tex.*.js` bundles pulled
from LFS first); 73 units, 227 rooms; the index read 170 meshes, 1.08 M triangles, as architecture, and the leaves apart;
635 findings; 28 s.

## 0. Read first: the first run's blocked street doors were the tool's; 24 doors were blocked in the build (22 on 2026-12-10)

The first run (the tool before 80d7744ac) read every closed door leaf as wall: the leaves share the kit's unit box, so the
probe's geometry match for leaves missed them, and 84 street doors read "into a wall" with 221 of 227 rooms cut off. With
the leaves read as leaves: reach 171 of 227 rooms from 101 entrances; 56 cut off in 24 groups. 38 ways out now come out in
enclosed space no room claims (porches, courts and walled yards the plans do not record).

The 24 doors still "into a wall" are the build's: something of the kit stands across the doorway, 0.2 to 1.2 m outside it
(each finding gives the triangle hit, `hitTri`):
- relief panels (`dRelief`, `dReliefCh`, `dReliefTq`, `dReliefRd`): the halls' east and west cells (five dormitory doors
  onto one 34 m panel), the noble house A's living room, the healers' ward, the tithe barn's counting house, the guildhall,
  the temple's and the palace's and the high mound's sanctums (`dalab_prompt`); a mural (`dMural2`) on the priest compound's
  chapel door;
- earth walls (`dEarth`, `dEarthDrumB`): the shops' third shop, the warehouse's second store, the tithe barn's store, the
  windmill's base;
- stone and timber (`vStone`, `vWood`, `vPost`): the Voth embassy's audience hall (1.18 m out), the palace mound's middle
  hall and upper living room, the scribes' prompt room;
- a tank (`vTank`) before hut B's door, rust plate (`vRustB`) at the specimen house's guard room, a glazed tun (`dGlazeTun`)
  at the giant hall's hormone dispensary.

The cut-off rooms are the rooms behind these doors: the palace mound (10), the halls (7), the tithe barn (7), noble house A
(6), the guildhall (6), the Voth embassy (4), the scribes, the specimen house, the healers. Move the panels and tanks off
the doorways (or the doors off them) and these open.

## 1. Doors not cut (8 "not opened" on 2026-12-10, 9 before; the first run's 45 were mostly leaves)

The rowhouse's party walls (`dEarth`: both doors between cottage and cottage 2, and between 2 and 3, 0.04 to 0.42 m off),
the halls' west third dormitory (`vStone`, on the line) and the great rotunda (`dRelief`), the palace mound's audience hall
and library, the cryo sanctum's rotunda: the drawn wall has no opening on the record's door line.
## 2. The palace mound (fixed, 2026-12-10)

The three terraces' bodies (kits/interiors/sets/dalab.js, dalab_palace_mound) stand on the drawn floors (lower y 4.59, mid
9.26, upper 13.21: they stood 1.0 to 1.46 m under), and a build check keeps them there: `targets/set/89y` hooks the
Vernacular's `vnHollowFlush` and records every lowest block floored over its plan's storey in `KBUILDCHECK['storey-y'].dalab`
(42 checked, none bad).

The owner's ruling (2026-12-10): hollow the mound round the rooms. Done in the builder (kits/dalab):
- `dnMound` (69e) takes `o.hollow`, boxes in the mound's frame: all the earth over a box's footprint is pressed under its
  floor, on a finer lathe (`o.seg` 240 round, `o.rad` 44 out) so the cut follows the walls. Only the palace mound asks; every
  other mound draws as before.
- The landing in front of each upper range was a solid block from the slope up to its paving, standing through the range
  below; and each lower range's cornice and roof rose 2.4 m over its top, 2 m above the next floor and across the next door.
  Now the lower two ranges are roofed by the landing above them (a 0.2 m roof under the next range's body, paved at the next
  floor; the landing's flanks beyond the range below still stand on the slope), and their bodies are held under it (lower
  4.47 m, mid 3.74 m, from 4.5 and 4.3). Only the top range keeps its cornice and crest.
- The front colonnade's beam stood 1.3 m into the rooms; it runs from the face out.

The rerun: the mound is out of every room's findings, the three terraces' ceilings clear (no "shorter"), their doors open and
all seven rooms are reached (reach 178 of 227 rooms, 173 before; 49 cut off, 54). Left: 4.6 m2 of stone at about y 8.4
standing into the lower audience hall and antechamber (not found; a slab or the gate's lintel), and the mid hall's way out
reads as enclosed under its colonnade's beam (a porch: the sides are open). The east wing's library (its door meets stone)
and the sanctum (its door meets a relief) stay cut off, as before.

## 3. Ceilings and shells (50 "shorter", 112 "shell inside", 16 "taller" on 2026-12-10; 53, 142, 17 before)

- The huts and the compound's huts read their drawn ceiling 0.55 to 0.62 m under the record's top (1.65 to 2.33 m from
  the floor), and 142 rooms have the outer architecture inside them (122 to 225 m² of faces in a single hut): the thatch
  cone or dome reaching down into the room. A tall piece goes through it. Either the record's top is set for a box room
  under a sloped roof (harmless if no piece is tall), or the roof sits low.
- The tower of noble house C, the windmill's base and the watchtower's foot (5 to 8 m over the record), the smithy (1 m):
  the space above no room claims. Expected for towers and mills.

## 4. The rest

- 214 "enclosed": volume no room claims, most in the halls (`dalab_halls`): the halls' inner courts and aisles.
- 38 ways out onto unclaimed space (section 0): the smithy (2.28 m up), the weaver's loom hall, the biogel vat hall among them.
- 16 rooms furnished more sparsely than their kind's target (the tool's new "sparse" check): the flesh clinic (3), two
  studies, a living room, a bath, the library, the vat hall, the cryo room, the tholos ...
- 1 overlap: the giant hall's kitchen and hormone dispensary share 5.4 m².
