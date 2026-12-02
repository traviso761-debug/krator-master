# Grēṭ-Āil: known issues

The page's first pass (2026-11-16, the owner: "build the page next"). What it does not do yet, and the stand-ins it uses.

- [ ] **The cove's headlands are stamped by the page, not by core/world.** core/world reached main (merged here 2026-11-23): the
      page reads its fields from `core/world/41-world-fields.js`, but `src/89zaa-ad-ground.js` still stamps the two headland
      records (`lf_azure_cove_west`, `lf_azure_cove_east`) through `WORLD.landHook` with a copy of 41l's island profile, without
      its waterline's noise wobble. Next: take `core/world/41l-world-landforms.js` with the records, and delete the page's copy.
- [ ] **The cove's records are not in the scale model.** `region/data` is the current model's cut (settled 2026-12-01, the
      owner: "Move to the new isle"): `tools/scale-model/extract_region.py` on `tools/scale-model/model/data` with `region/source`
      (`--upsample 8`), the same rasters as Stage 8 step 18's re-cut (b36dc066d); its frame names the canvas (`map` 5.1). On it
      the long isle is thinner and further north than on the 2026-11-16 cut the pages were first pinned on (edit_517_azure.py's),
      so every pin moved onto it, by the new cut's heights at 1:1 (core/world's fields, read in node), not by a constant:
      - the cove's head (`AD_HEAD`, the isle page's origin) 846.075,1508.493 -> **845.075,1502.493**: the south shore's column
        whose ground north of the waterline best matches the old site's (u 0-600, v -170..300 m: 9.9 m rms); the terraces 76,
        95, 108 and 123.5 m (81.5, 101.5, 113.5, 125 before), the Stair's rise 36 m, the cove 5-8 m deep 60-160 m out;
      - the headlands keep their offsets from the head: 844.91 and 845.24, py 1502.568 (845.91, 846.24, 1508.568 before);
      - the summit 845.05,1504.35 -> **844.545,1499.98** (+303.4 m): a crown of the isle's flat top, 0.9 m under its highest
        (843.52,1499.94, +304.3), which no relay on the road sees over the top; the Dream Road 4.7 km (8.1 km before), 13
        degrees west of north (15 before); the relay lamp and the first chorten 850 m up it (1 km before: from there the relay
        would not see the Hall's lantern roof); `AD_SIGNAL.hall` +136.5, `AD_SIGNAL.watch` +317.4;
      - the villages: see below.
      `edit_517_azure.py` and its report still name the 11-16 head and records: the scale-model session's queue (PLAN.md AD1b)
      takes the new pins and the cove's two records; the model has no settlement pin for Grēṭ-Āil or its villages yet.
- [ ] **Stand-ins among the buildings.** The Hall of Fasting is the grammarians' college (`qb_college`); the refectory and the
      dream-keepers' house are pilgrims' hostels (`qb_hostel`); the dairy is two workshops; the Lotus Garden is two Xanadu
      gardens (`xa_garden`) without its four still lotus ponds; the net loft is a Xanadu warehouse.
- [ ] **The dream cots are builder geometry** in `src/89qa-ad-hall.js`, until the catalog has `xanadu_common_dream_cot`
      (FURNITURE.md's NEW list). The same holds for the azure lamps, the censers, the turnings' screens, the Lulling dais and the
      Damsel's image.
- [ ] **Walking in: the ground storeys only.** The Hall of Dreaming is in `core/walk` (`targets/isle/90ag-ad-walk.js`), its Foot
      Gallery up a stair through a hatch at the east end (`hall-walk-in` reaches it). The other buildings' ground storeys
      (`targets/isle/90ai-ad-interiors.js`, Qiblai's lot-interiors host over this page's places: kits/interiors' plans, the
      catalog's pieces) are built on demand and walked into through their drawn doors (`interiors`, `walk-in-rooms`); the great
      monastery's assembly hall and gate hall too, from the terrace through its gate (`90aj`, `great-rooms`). Not yet:
      upper storeys, the Order's own buildings that
      have no storey stacks (the waking range, the cup house, the fishermonks' house), and the villages' houses.
- [ ] **The Station's nights are a proposed rule.** The Hall's night runs on `core/sched` (`targets/isle/90ah-ad-night.js`), its
      wheels turn and are braked at the Lulling, and the Station's passes come from core/atmos's sky model. At 59.5 S the
      Station never stands overhead (its best passes peak near 66 degrees), so a Station's night is taken as one whose best lit
      pass peaks at 66.3 degrees or more (`AD_STATION_PEAK`: about 21 nights a year here, clustered). PLAN.md Q16 asks the owner.
      The page's own sky (KratorSky) does not draw the Station.
- [ ] **The flora is the Vale of Xanadu's biome over a mask** (`89zaa`'s `adBioMask`: woods on the open slopes, the shore zone by
      the water, nothing on pads, ways or footprints), bound on `BIO.host` as Qiblai's city binds it. The page's fields make the
      isle wooded lowland throughout (the owner, 2026-11-16: "a lot more foliage on this island"): `upland` is height over 5 km, so
      the biome's forest never fades out with height, and `wet` follows a slow noise (`AD_WOODN`), giving forest with glades. The
      far ground wears the same noise as a canopy's dark green. The woods cost triangles: the isle's scene is 10.3M of its 16M
      budget (2.7M before), the summit's 6.7M (0.9M), the floor pass the heaviest. Measured 2026-11-16 (`tools/perf_views.py`,
      the Arc 140T, the Overview, 30 frames): the isle 13.8 ms of GPU a frame (5.4M drawn), the summit 12.4 ms, East End 10.3
      ms, all inside 60 fps on the integrated GPU; nearer views draw less. Beyond the near ground the woods are a colour
      only, with no trees. The terraced orchards (`qb_ad_orchard`: the Vale apricot and the Frost persimmon, named from
      `kits/crops`) and the bee walls (`qb_ad_hives`) are drawn as the page's own builders, not as crop or biome records.
- [ ] **The sheets are redrawn from the pages by hand.** `export_records.py` writes `floors/page-isle.json` and
      `floors/page-summit.json` from the built pages, and `azure_blueprint.py` draws sheets G, W, S and the section from them;
      run both after a layout change (the build does not). H1 and H2 still draw the Hall from their own room data, and three
      rooms of sheet G are not on the page (listed on the sheet).
- [ ] **The Dream Road is on the pages at its two ends only:** its first 1.5 km out of the back gate (the isle's page, with its
      first chorten and the relay lamp) and its last 800 m (the summit's page, with the chorten at the kora). Its other six
      chortens and the Quiet Walk are on neither page. The signal line (the Station Watch, the relay, the Hall's lantern roof:
      `AD_SIGNAL`, `src/89zaa`) clears the 1:1 ground by a few metres only (3.5 m over the Hall's line, 5.9 m over the Watch's), so a re-cut of the region can break it:
      `verify.py`'s `signal-lamp` and `signal-relay` say so. No far form of the summit is drawn from the cove (the dome hides it
      there), and the summit's page does not draw the monastery 4.7 km off.
- [ ] **The fishing villages stand where the 1:1 shore allows, not on the plan's pins.** At 1:1 most of the isle's coast is a
      steep scarp; a probe of the current model's isle (20 m cells) for ground dry and gentle 120 m round (slope 0.2) with the
      water within 450 m found gentle aprons 20-50 m up over the water near each end. West End is on the south-west coast below
      the west tip (834.72, 1498.14; 834.5, 1503.5 on the 11-16 cut), North Shore on the north-east coast (851.48, 1499.2;
      849.7, 1501.3), and East End on the east tip, as the plan has it (856.16, 1501.75; on the 11-16 cut the east end was steep
      and it stood on the south shore at 851.5, 1508.8). The other choices the probe gave: a low flat on the north coast facing
      Phēr (845.33, 1497.45, +5 m, smaller) for North Shore, the south shore 5.6 km east of the cove (847.87, 1503.27) for East
      End. The scale-model session's queue holds the old pins. The fishers' hall is the Farmers' Guild's (`xa_guild_farm`, a stand-in). East End's meadow for the
      Order's herds has its corral and pens but no animals. The footpath round the isle is drawn only on each village's near
      ground.
- [ ] **Not on the page:** the bay isle's Threshold Light, the people asleep in the
      Hall, the textures (delivered, `core/materials/PROMPTS-archived.md`, section 62; not yet wired: the ceiling is a deep-blue lacquer with gold stars
      until then).
