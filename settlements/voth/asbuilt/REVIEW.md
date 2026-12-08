# Voth's cantons (the Palace and the ten others), as built: review (2026-12-07)

`tools/asbuilt` (adapter `voth`, `--index-per-unit`) on `settlements/voth/dist/voth-city.html` (origin/main dfee8f43c): the
eleven cantons' interiors as the page plans them (`targets/voth-city/40-vc-interiors.js`, `VC.INT.cantons`), every storey
furnished and drawn (56's `VC.intFurnish`, `VC.intDrawStorey`). The rooms, halls, tunnels and passages are the plan's rects; a
core record a storey stands for the core's stair square; the walk joins the open spaces where they meet, climbs the core's
flights, and starts at each bottom door's tunnel and at the stair house on the top deck. `FINDINGS.md` lists every finding;
`<canton>/NN-y<level>.svg` are the sheets (not committed: a rerun rebuilds them). Nothing in the build was changed.

The run: page ready in about 4 minutes, no page errors; 11 units, 5,637 records (5,547 rooms, halls, tunnels and passages, and
90 core records); 13,581 findings; 22 minutes on the arc lane. Three earlier runs failed: the index took the Palace's
furniture batches (33 M triangles) for walls and ran the browser out of memory; once past that, the walk had no links between
the open spaces and counted 5,378 records cut off.

## 0. Can a walker get in? Nine cantons, yes

**Every record of the Arena, Arsenal, Foreign, Fortress, Granary, Guild, Market and Port cantons is reached**, and of the
Ancestry canton all but 53. The cut-off records are in the Palace (2,335) and the Temple (791), and section 1 explains them.

The Ancestry's 53 are rooms on the storey at y 6.0 (`Ancestry.t24` to `t96`) with no door in the plan at all: sealed by
the plan. If they are tombs meant to be shut, that is by design; if not, the planner gave them no door.

## 1. The Palace and the Temple: the dado band is drawn across every doorway: real, and the cause of their "doors"

5,083 of the 5,135 doors "not opened" (Palace 4,308, Temple 827) meet the same thing 0.12 m inside the door line. Checked by
ray at 18 of them, at ten heights from 0.1 to 3.2 m: the wall *is* cut at each door (the rays pass at 0.1-0.4 m and from
1.3 m up), but a **dado band** crosses the doorway: a 0.04 m panel on each face of the wall, 0.44 m tall at 0.61-1.05 m in
the Palace, 1.6 m tall at 0.3-1.9 m in the Temple, white, in the interior panel batch. The band runs the full length of each
side of a room or hall (`56-vc-interiors-host.js` lines 667-674: `P.rooms.concat(P.halls)`, four sides, inset 0.1 m), so it is
never broken at a door: up to 337 m of it in one piece along the Palace's halls. In the Temple it fills most of every doorway.

So the Palace's and Temple's doors are open in the wall and barred by the decoration. The fix is the band's, not the
plan's: gap it at each door (the room's `door` and the blueprint's and suite's doors on that side, as the furnisher matches
them). The reach counts above follow from the band; with it gapped (or left out by the tool, `tools/asbuilt` follow-up) the
two cantons should read as the other nine do.

The other 52 "not opened" stand 0.3 to 0.52 m from the door line, and one way out of the Palace runs into a wall: the
blueprint rooms' outer doors (`Palace.bp0.4>out`, `bp2.13.0.1>out`): checked by ray, a wall stands 0.3 m inside the
record's door line at every height, the band crossing it as well. Read with their sheets.

## 2. Heights

- **The Palace's and the Temple's ceilings are drawn 0.68 m low** in 579 rooms (and 0.8 m in 192 more of the Palace's),
  the Fortress's 0.6 m (43), the Arena's 0.88 m (28), and the Ancestry canton's **2.58 m** low (61 rooms on its lowest storey).
  Harmless to a walker except, perhaps, in the Ancestry, where a 2.6 m shortfall may leave rooms under 2 m: check the
  record heights there.
- **The Palace's upper storeys**: 5 rooms have their drawn floor 1.5 m over the record (y 55.7 against 54.2) and 7 a ceiling
  1.2 to 2.4 m over it: the blueprint's suites and the storeys round them disagree there.

## 3. Overlaps (706): mostly by design

- **269 are the tool's**: the core records overlap the halls that open onto the core. Ignore them.
- **The Temple's sanctuary** (30 m tall) and the halls of the three storeys round it (`hall.7.23`, `8.32`, `9.39`) each claim
  the same 4,160 m²: the galleries round a tall room, recorded as halls standing in it. By design, but the halls' records
  should be the galleries, not the whole plan.
- **The Palace's blueprint rooms** overlap each other (129) and the halls (85) by 30 to 60 m² at a time: the blueprint
  (`40d-vc-blueprint.js`) and the canton's own halls are laid over each other. Real: one of them claims the other's space.

## 4. Furnishing

**Every furnished room holds pieces, and no piece stands over a void or outside its room.** The Palace's furniture alone was
33 M triangles. Whether each room's pieces suit its kind is a reading this run does not make; the sheets show the pieces.

## 5. Volume

About 1.14 M m² of enclosed space across the planes claims no room. The largest pockets are the Temple's top (8,000 m² a plane
from y 211 to 225, under its crown), the Ancestry's upper mass (7,000 to 7,900 m² at y 64-74) and the Fortress (157,000 m²
in all): the cantons' masses are drawn hollow far beyond the rooms. By design for a stone mass, but a planner could put rooms
there.
