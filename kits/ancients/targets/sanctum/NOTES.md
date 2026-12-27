# The Sanctum — hand-back notes

Target `sanctum` (`dist/sanctum.html`). The Eternal State's capital arcology (`LORE.md` §6.19, `kits/eternian/PLAN.md`
§7), as the True Heirs keep it, in **the owner's form of 2026-10-22**, with the solid, the stalk, the towers and the
ministries made **stars on 2026-12-08** (the owner: "give the sanctum itself an architectural punch-up to make it more
star-like"). The spiral drum that was the Sanctum before is a separate arcology now, the Podium (`targets/podium`).

**What the star pass changed, and what it kept.** Kept: the hexagonal podium and its 400 m, the six gates and their
atria, the courts, the line of heads, the stalk a sixth and the solid two thirds of the podium's width, the points of
the solid over the gates, the six light wells, the roof garden, a central tower and six on the roof, and the mass
between Plymouth and Hexahedron. Changed: the solid is a six-pointed star in three tiers that step back to terraces
(it was a hexagon with 36 m fillets, 48 storeys; it is 54), its points cut flat to lit bronze prows and its valleys
filled by lit alabaster seams; the stalk is a star flaring into a star corbel; the central tower is a spire of two stars,
the lower turned against the solid so the plan reads as twelve points; the Six Ministries and every tower are stars with
folded bronze roofs; a gold face stands on each point of the lower terrace over its gate and a pinnacle on each point of
the upper; the wells moved in (150 to 120 m out, 34 to 28 m) to stay inside the star's valleys at every tier; the
heads and the atria's ancestors are the Eternian kit's cast ones (below). **The star's depth is held by the mass**: the
valleys stand at 0.70 of the points (a hexagon's are 0.866, a true hexagram's 0.577). A true hexagram would bring the
volume under Plymouth's 45.8 Mm³ (the node test proves it as a negative), so 0.70 is the sharpest star the owner's
ruling on the mass allows at this height; a sharper star needs more storeys or a ruling.

**Its interiors are planned** (the owner, 2026-12-08), **and one walk through them is built in Godot** (2026-12-23:
`godot/sanctum/`, whose `PLAN.md` audits the plan): `PLAN-INTERIORS.md` beside this file zones the
building by height and by point (suites with machine servants, cybernetics bays, funerary chambers, ancestor galleries,
meeting and public space, infrastructure, government), each function with its own plan grammar, from what the
Forbidden City's as-built runs taught. Proposed throughout; its section 11 lists the forks.

## The form (the owner's brief, from the bottom)

| | |
|---|---|
| podium | a hexagon, corner radius 400 m (800 m across), six storeys (30 m); corners at 0 + 60k degrees |
| gates | one in the middle of each face: a hexagonal opening flat on the ground, 28 m wide, 24 m tall, in a gold and a stone ring; a passage lined in onyx through to the atrium; a gold face 17 m tall (the front's 20) on the roof over it; the State's banners either side |
| atria | behind each gate, a hexagonal court open to the sky (corner radius 34 m, centre 300 m out), a pool and an ancestor on a plinth (gold at the front, bronze else). They lie outside the solid's plan, so they get the sky |
| ministries | the Six Ministries (2026-10-22; stars 2026-12-08): on the podium's corners, 340 m out, each in a bay of the star, a point outward: two tapering six-pointed tiers (52 to 45 m over 70 m, 40 to 26 m over 90 m; valleys at 0.75), a ledge with its parapet between, balcony bands every 24 m, a folded bronze roof to about 224 m, a gold face on each of the two long faces either side of the outward point. Works (east), Revenue, Rites, Justice, War, Offices, round through the south |
| courts | twelve garden courts (2026-10-22), one between each atrium and each ministry beside it (15 degrees off the atrium, 300 m out, corner radius 26 m): walled, open to the sky, lawn, six trees and a bronze head on a plinth |
| heads | the podium lined with them: one every 15 m along each face's parapet on a 2 m pedestal (132), facing out, clear of the gates' faces, bronze, silver or gunmetal by a hash of where each stands |
| floors | the apron, the avenue, the passages and the courts are 0.5 m up, clear of the ground's plane (they fought it at a distance under the 30 km far plane) |
| stalk | a six-pointed star a sixth of the podium's width (points at 66.7 m), nine storeys from the podium's roof (30 to 75 m), a bronze arris on each point; its last 25 m flare into a star corbel 112 m to a point under the solid |
| solid | a six-pointed star two thirds of the podium's width (points at 266.7 m, valleys at 0.70 of them), its points over the gates, in three tiers: 24, 18 and 12 storeys (75 to 195, 285 and 345 m), each stepping back 20 m at the points (13 m on the long faces) to a terrace with a walk, a lawn and a row of trees; 54 storeys, most of the mass (67%). Each point is cut flat (16 m on the lowest tier, 12 m above): a bronze prow with a strip of lit alabaster up it. Each valley is filled 8 m wide: a seam of lit alabaster between bronze jambs. The twelve long faces of each tier: a balcony band every 30 m, four or five great onyx lancets a face between bands, in a dark reveal with bronze bars, on the Heirs' wall skin |
| points | going up each point: a gold face 16 m tall on the lower terrace, over its gate; a star pinnacle on the upper terrace; a star tower on the roof |
| wells | six hexagonal light wells through the solid from roof to underside, on its valleys' axes 120 m out (corner radius 28 m), walled in the skin; inside the top tier with 10 m of wall to spare, so inside every tier; clear of the stalk's corbel |
| roof | a garden on the top tier (trees on it, on the terraces, on the podium's roof and in the courts; a ring path round the spire, spokes to the towers), the spire: two tapering stars (50 to 42 m over 56 m, its points over the solid's valleys; 30 to 20 m over 54 m, its points over the solid's), a folded bronze roof to 501 m; six star towers, one behind each point |
| mass | 48.4 Mm³ from the plan (56.2 as a hexagon): between Plymouth (45.8) and Hexahedron (two pyramids of 480 and 320 m on a 1 km triangle, about 85) |

## The fragments

| Fragment | Tag | What |
|---|---|---|
| `89z-rows.js` | [G data] | the site table: one row, `sanctum` |
| `8ar0-sanctum-plan.js` | [G data] | `SANCTUM.plan()`: every part as a record with a stable id (the tiers, each tier's 24 faces as `prow`, `seam` or `wall` records with their normals, the terraces, the bands and windows hung on wall faces, the towers and pinnacles); the star's outline (`SANCTUM.star`, `star12`, `outline(tier)`), the membership test (`inSolid(x, z, inset, tier)`) and the volume as plain functions; the trees from KRAND hashed by (seed, salt, node). Another build that draws the Sanctum reads these records (the Forbidden City's stand-in does) |
| `8ar3-sanctum-draw.js` | [draw] | `buildSanctum`: register every record in core/tags (`KTAGS.sanctum`), then draw it: merge-buffer quads per material, kit instances for the small things |
| `91z-views.js` | [G data] | the presets, derived from `SCN_SITE` |
| `test-sanctum.js` | | `node kits/ancients/targets/sanctum/test-sanctum.js`: the brief as checks |

It reads in place (`build.py` `TARGET_READS`) the Eternian kit's head generator (`kits/eternian/src/42-et-head.js`), its
**cast heads and cast statues** (`42b-et-head-cast.js`, `43b-et-statue-cast.js`, 2026-12-08: MakeHuman heads and
deco-robed statues, `kits/eternian/heads/HEADS.md`) and the Podium's skins and materials
(`targets/podium/8aq2-podium-skins.js`: `MAT.sn*`, the head kit `snHead*`), and takes `core/rand` and `core/tags`
(`TAGS_TARGETS`). With 42b and 43b in the page the generator gives a cast head for every closed-eyed whole head and a
cast statue for a standing figure, so the Podium's head kit and the atria's ancestors come out cast here with no line
of the drawing naming them; the Podium's own page does not load them and keeps its faceted heads (HEADS.md, open).

## The checks

- `node kits/ancients/targets/sanctum/test-sanctum.js`: 46 checks on `tools/ktest.js`, four of them negatives (a fault
  and its fix): determinism, the volume (a true hexagram is under Plymouth's), the proportions, the star (three tiers of
  24 points, the points over the gates and the valleys toward the ministries, every tier stepping back to a terrace, the
  bands and windows on the long walls), atria open to the sky, wells inside the top tier and clear of the corbel, the
  towers, pinnacles and gold faces each on its own level, the spire's two stars, the ministries in the star's bays,
  trees clear of wells, atria and courts and each on its own terrace, unique ids.
- `python3 verify.py dist/sanctum.html --assert --views "The Sanctum,A valley of the star,The star from above"`: OK
  (2026-12-08, software GL), 0.23 M triangles of the 'mega' guide's 700 k, 31 draw calls (the cast heads are most of
  the rise from 148 k). The page is 1,287 KB (443 KB before the casts: the twelve heads are 246 KB of it, the statues 569 KB).
