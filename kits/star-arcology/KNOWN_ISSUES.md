# kits/star-arcology: known issues

- **No interiors yet.** The decks are records (use, area, height) with glazed ribbons on the walls; no rooms or furniture are drawn. PLAN.md section 3.
- **Placeholder biome.** The gardens' trees are the Northern Highlands kit's; the plain is generic black cinder. Both are to be replaced when the arcology is placed on the map.
- **Unplaced sky.** `89-host-sky.js` passes a placeholder `site` to `ATMOS.skyBiome` until the arcology has a place on the scale model.
- **Metals without reflections.** The page has no environment map on its standard materials, so the hull and facets read darker than the references' polished metal in shade; the gold carries a small emissive term so it reads in shade.
- **Edits.** The plan takes `{set: {id: {...}}}` deltas (`SA.applyEdits`); the host's in-page editor (98-host-edit) is not wired to it yet.
- **Spine overlaps are by design.** Consecutive links of a chevron spine interpenetrate (walls and roofs), like the references' chains; the audit allows only that.
