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

## The rerun (2026-12-08), after the fixes

The faults below were fixed in the interiors' fragments (`targets/voth-city` 40, 40b, 40d, 40e, 56; `README.md`, "Decoration
stands on a wall's face" and the bullets after it), the page rebuilt, and the tool run again on it (the same command;
`FINDINGS.md` and `findings.json` are this rerun's). 5,611 records, 4,312 findings (13,581 before), 27 minutes on the arc lane.
The 12-08 column is the page after the terrace exits were shortened to their tiers' faces (below, section 2).

| Finding | 12-07 | 12-08 | What is left |
|---|---|---|---|
| door not opened | 5,135 | 5 | five doors onto tall rooms' galleries (the throne room's balcony, the foyer's gallery) |
| door into a wall / the wrong room | 1 | 1 | `Palace.bp9.44`'s door opens into the judgment hall's void |
| reach: cut off | 3,179 | 28 | the Palace's islands (below) |
| ceiling under the record | 907 | 1 | a foyer gallery strip under the second grand flight: true to the plan |
| ceiling over the record | 31 | 1 | a Temple tunnel where a taller hall crosses it |
| floor off the record | 8 | 1 | the Arena's ground (0.39 m); the seven were the terrace exits across their garden bands |
| overlap | 706 | 486 | the core records (the tool's), and a gallery's strips inside the tall room they hang in |
| shell inside the record | 130 | 32 | |
| walls above the record | 64 | 57 | |
| unclaimed, enclosed | 3,420 | 3,406 | the stone masses: by design |

`sparse/*` findings (294) are a kind the tool has gained since 12-07: rooms it reads as thinly furnished. Not compared.

- **Section 0, the Ancestry's 53 rooms with no door: not sealed tombs.** Seven were the galleries' furnished room copies
  (a great hall or gallery is a hall record and a room record of the same rect, the room carrying the furniture and no
  door, by design) and 46 were the tombs that open onto them. The adapter now reads a copy and its hall as one record.
  All 54 of the Ancestry's records are reached.
- **Section 1, the dado band**: every wall-fixed piece is now laid on the face of a wall that stands there, and stops at
  an opening. The band, and the tapestries, nooks, torches and banners with it, had been drawn on the wall's centre line:
  inside the wall, seen only in the door gaps. The builder checks it at load (`KBUILDCHECK['decor-gaps'].voth`: 7,103
  doorways, 0 bad). The blueprint rooms' outer doors (the wall 0.3 m inside the door line) were the core's own wall,
  never cut at the doors onto the core: cut now.
- **Section 2, heights**: the records were right and the drawing wrong in most (a tunnel's or passage's ceiling laid at
  its storey's height; the stone of the tier above standing about 1 m into each tier's top storey, the Ancestry's steps
  2.6 m into its galleries). A tier's top storey now stops 0.37 m under the stone over it, and the Ancestry's two steps are
  framed outside the catacombs (the galleries stand their full 4.6 m). **"The Palace's upper storeys, floor 1.5 m over
  the record" was not the suites' storeys**: it was the terrace exits (y 55.71 against 54.19), whose tunnels ran out
  across raised garden bands that are not cut for them. **Shortened to the tier's face** (owner, 2026-12-08:
  `VC.faceOut`): an exit whose way out meets a garden band at the tier's foot stops in the tier's wall, its portal
  there. The Temple's north entrance, which had stopped 20 m inside the stone, comes out at the face the same way.
  `KBUILDCHECK['storey-y'].voth`: 12,297 checked, 0 bad (8 before the exits were shortened).
- **Section 3, overlaps**: a gallery is recorded as its ring of strips (the Temple's sanctuary and its three storeys'
  halls no longer claim the same 4,160 m²: a strip overlaps the tall room it hangs in by its own 208 m²), and the
  blueprint's rooms give way to the halls, stairs and tall rooms laid before them.

**Left, each a gap in the plan that wants a design call** (`KNOWN_ISSUES.md`, "The cantons' interiors"):
- a door at a tier's face (the nine shortened exits: the Palace's five on storey 8 and one on storey 11, the Temple's
  three) opens onto a closed walk: the garden band, a platform 1.52 m high and 30 to 37 m wide, rings the tier 1.2 to
  1.4 m out from its face, and a walker takes a step of 0.7 m and a drop of 1.4 m. The old tunnels were barred at the
  same line. Steps from the walk up onto the band, and from the band down to the promenade, want the owner's choice of
  look;
- 28 Palace records with no way in: the "Loggia of the Ruler" and the gallery beside it on storeys 12, 13, 15 and 17
  (14), the throne room's two long balconies on storeys 9 and 10 with the four rooms whose only door is onto them (8),
  the judgment hall's far gallery strip and `Palace.bp9.44` (2), three corridor slivers on storeys 5 to 7 and the "Secret
  Stair foot" (4);
- five doors onto tall rooms' galleries are not cut in the tall room's wall (one full-height box, cut only at its base
  storey's doors);
- no door has a lintel: a door cuts its wall to the wall's full height.

`verify.py dist/voth-city.html --assert` passes all but the embassies (4 of 6, as before: `HANDOFF.md`, "Still failing");
every canton walks from its dock to its top deck, the Arena and the Fortress included. The page is 10.36 MB.

What follows is the review of 2026-12-07 as written, kept for the record.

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
