# Blakhed: known issues & completed upgrades

## Completed in Standalone Graduation & Modular Scale-Up (2026-12-06)

- **Standalone `core/engine` graduation:** Eliminated `kit.json`, `targets/`, and `--kit` delegation to `settlements/xanadu/build.py`. `settlements/blakhed/build.py` now assembles `dist/blakhed.html` + `.tex.*.js` sidecars directly on `core/engine` + `core/host`, and `settlements/blakhed/verify.py` runs directly on `tools/harness.py` (`verify_page`).
- **Population & economy scale-up (`core/region/data/wr-tune.js`):** Scaled Blakhed + Stairhead + 5 river steadings to **`~8,500` core** (`8,217` laid), `12` bench hamlets to `220` each (`2,308` laid), Dalab Mission + Stairhead Toll Post to **`280`** (`20` + `6` buildings), Golden Tears compound to **`280`** (`19` buildings), Winterings Travellers to **`575`** across `9` family circles (`800` regional), and `wr.nulab` to `20,000` (`16,740` total Fellgangs across the West Rift; `test-bk-economy.js` and `test-wr-fellgangs.js` green).
- **Tri-kit `KMODHOUSE` + default-ON hollow interiors across all three cultures:**
  - Mixed **`FGMOD`** (`fg-mod-small`, `fg-mod-common`, `fg-mod-welloff`, `place: 'blakhed'`) alongside fixed Fellgang buildings across all 4 town rings and all `18` `BK_RING` villages (`7,134` catalog pieces, `2,024` operable `KDOOR` plate leaves).
  - Upgraded Dalab's town Mission (`20` buildings) and Stairhead Toll Post (`6` buildings) to revamped `kits/dalab` (`dalab_temple`, `dalab_healers`, `dalab_seed_bank`, `dalab_giant_hall`, etc.) + **`DMOD`** (`dalab_mod_poor/middle/rich`) with **default-ON hollow interiors (`dalab` interior set, `25` buildings, `65` rooms, `522` pieces)** — resolving the previous solid-Dalab limitation.
  - Upgraded the Golden Tears compound (`19` buildings) with **`XMOD`** (`xa_mod_poor/middle/rich`) + open-gallery `xa_serai` (`riwaq` stone colonnade + upper gallery walkway, `17` buildings, `86` rooms, `672` pieces).
- **Zero stand-in citizens, fauna, or flora + real biome flora:** Removed all blocky box-person and box-animal stand-ins (`BK_LIFE` instanced crowds, `xnYak`, `dnAnimal`, `figB`/`figH`) and replaced all stand-in sphere/cone/box foliage (`xnTree`, `xnCypress`, `vnPlanter`, `dnTree`, `dnBioPlant`, `dLeafClump`, `xHedgeB`) with real `core/biome` (`biomes/riftrim` veiled rim `w`) trees, shrubs, and planter herbs.
- **Hazards & Godot export wired:** Registered `KHAZ` (`drown` on Blak Riba & `6` Icegarth ponds, `fall` at the gorge switchback precipice) on `SVTAGS`, and wired `EXPORT.world` (`terrain`, `city`, `buckets`, `materials`, `water`, `registry`, `atmos`, `hazards`).

## Remaining Open Items

- **Open-world West Rift cut (step B0):** Blakhed's pin (`441,1400`) and the Stairhead (`24 km` downstream) await the West Rift open-world region cut in `openworld/SITES.json`. On Scale Model `5.1`, `src/69bm-bk-ground.js` shifts `r116` vertex `440.2,1399.5` within its own `2 km` cell to `440.8,1399.8` so the Blak Riba passes `~0.6 km` north-west of the Market.
- **Rigged characters & fauna:** Stand-in citizens and box-fauna have been removed; rigged `core/charactermodels` citizens (Fellgangs, Travellers, Kradz, Wildcat, Dalab, Xanadui) and rigged `kits/fauna` stock (pack-ponies, herd beasts, Dalab pack-lizards) belong to a dedicated character/fauna rigging pass.
- **Owner questions (`PLAN.md` section 0):** Naming the rim's herd beasts (folds and pens are drawn empty) and the north-rim Chimes Riba crossing form (off-page route record).

## The Order's chapterhouse (HM-18; `build.py --chapter`, 2026-12-07)

- **Not placed in the town.** The chapter is on its own sheet page (`dist/blakhed-chapter.html`, the Vernacular's kit sheet); the
  rim priory's site on the rim above the town is core/city's step C5 (core/hall PLAN-CHAPTERHOUSES.md section 4).
- **The stone-slab cone is laid over the drawer's.** `vncDraw` takes a colour for the cone (`D.cone`, slate here) but not an item,
  so the dress's court hook lays a slab cone (`bkcCone`, the Tungang pack's basalt) 0.15 m proud of it, with three drip courses
  (`extra/87hs-bk-halls.js`). The drum's lantern cap is the drawer's cone in slate.
- **The ice house is the frame's room** (the front range, beside the passage: the desks for the Labyrinth reports); the ice itself
  is in a corbelled, turfed store drawn by the dress east of the forecourt, outside the record (registered as `the ice store`).
- **The tower's slits are dark boxes** (`vDarkB`): the sheet's doors check reports them as 12 dark voids (they are not openings).
- **The porter's lodge's plinth** (the drawer's, 0.15 m proud) shows at the foot of the wind-break wall outside, as on every chapter.

