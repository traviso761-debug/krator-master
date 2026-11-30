# The north basin: data for the open world (2026-10-20)

The scale model's north basin, cut out for the open world that will test overlays over two biomes
(`biomes/nsemiarid/PLAN.md`, section 9, step 6). **Not a build yet:** `data/` is ready for one; no `src/` or `build.py`.

- **The cut:** the biome region "n semiarid" plus three added areas (`source/added-areas.json`): the owner's `floodzone`
  region, and the convex hulls of the east dam lake at 1,050 m (half its bed is in Korona) and of the flood lake at ~834 m
  round the trough (most of it in the NW lowlands). Box px 516..988 x 366..646 on the 5.1 canvas (244..716 x 36..316
  on 4.21's), 2 km a pixel, the origin pinned at px 751, 505 (4.21's 479, 175), so the frame is the first cut's.
- **The source:** re-cut 2026-11-29 on the final scale model (5.1 through edit 42, `tools/scale-model/model/data`);
  `source/regions.json` and `source/settlements.json` are the model's own lists (187 regions, 334 settlements), and
  `source/added-areas.json` the three areas moved onto the 5.1 canvas (+272, +330). The first cut (2026-10-20) was
  scale model 4.21's artifact collections. Jimjam is a settlement there (5.1 px 745, 546).
- **What `data/` holds:** what `tools/scale-model/extract_region.py` writes for every cut (`archive/little-demo/README.md`, the retired first open world),
  plus the two layers of the north basin:
  - `overlay.png` and `region.json` `overlays`: `dam`, `dam 2` (the dam basins overlay) and `floodzone` (the scablands),
    one bit each, as drawn. They are not in `biome.png`.
  - `palaeo.png` and `region.json` `palaeo`: the east dam lake (1,050 m, sill 850 m), the west dam lake (900 m, sill 700 m)
    and the flood lake (833.6 m, from the trough's 429.8 m), one bit each on the height grid; their remnant lakes today;
    the water over and under each sill; the dams; the two breach courses with their beds.

To refresh: write the model's lists into `source/` (`extract_region.load_model_defaults('regions')` and
`('settlements')`, one JSON list each), then

```
python3 tools/scale-model/extract_region.py tools/scale-model/model/data openworld/north-basin/source/regions.json \
  openworld/north-basin/source/settlements.json "n semiarid" openworld/north-basin/data \
  --add openworld/north-basin/source/added-areas.json --origin 751,505
```

The region is not in `openworld/SITES.json`, so `tools/scale-model/cut_site.py` does not cut it.
