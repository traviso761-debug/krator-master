# settlements/blakhed: Blakhed, the Fellgangs' market town at the head of the Blak Riba

The West Rift's market and meeting town at the head of the Blak Riba (Scale Model 5.1, px `441,1400`, `3,653 m`), where the
south road tops out of the Chimes gorge and Dalab, the Fellgangs, the Travellers, and Xanadu's Annual Great Caravan meet.

Graduated onto a standalone `core/engine` + `core/host` build (`settlements/blakhed/build.py` + `settlements/blakhed/verify.py`,
zero `--kit` delegation to `settlements/xanadu/build.py`), scaled up to an **`~8,500` core** (`~6,929` across the 4-ring clustered
town, `992` across `5` river steadings, and `296` at the Stairhead) within **`16,740` Fellgangs** across the West Rift (`2,308`
across `12` bench hamlets, `280` across Dalab's Mission + Stairhead Toll Post, `280` in the Golden Tears compound, and `575`
Travellers in `9` Winterings family circles).

## Build and verify

```bash
python3 ../../tools/build.py settlements/blakhed            # dist/blakhed.html + .tex.*.js sidecars
node test-bk-town.js                                        # 4-ring town, tri-kit KMODHOUSE, 18 villages, Winterings & BK_SIM
node test-bk-economy.js                                     # Blakhed's year, Dalab's stair toll, and the Great Caravan W3 join
KRATOR_GL=gpu python3 verify.py --assert --all-views        # standalone GPU verification across all 19 views
python3 ../../tools/build.py settlements/blakhed --chapter  # dist/blakhed-chapter.html: the Order's chapterhouse (HM-18)
python3 verify.py dist/blakhed-chapter.html --assert       # the kit sheet's checks + hall-records, hall-layouts, chapterhouses
```

**The Order's chapterhouse (HM-18, core/hall PLAN-CHAPTERHOUSES.md; 2026-12-07)** is a separate page on the Vernacular's kit sheet
(`kits/iziz-vernacular/sheet.py`; `build.py --chapter`), not the town's: the record `extra/87hr-bk-hall-record.js` (`BKHALL`, a
`KHALL.spec`: 45 monks, 18 lay brothers, the ice house), the dress `extra/87hs-bk-halls.js` (`bk_hall_chapter`, drawn by the
Vernacular's chapter drawer `vncDraw`) and `targets/chapter/` (the rows, the bind, the views). The battered rim priory in the
town's own stone (the Tungang pack's old stone wall and basalt): rubble on a talus, low basalt-slab hips, the drum in rubble
under a cone laid in stone slabs (the plan's table, the one departure from the Order's terracotta here), the forecourt walled
high as a wind break, a battered tower with a corbelled crown carrying the Order's bell and its aerial, and the ice store beside
the forecourt. Solid, cut at the ground and at the upper storey. The town does not place it yet (core/city, step C5).

## Architecture & Fragments

| Fragment | Tag | What |
|---|---|---|
| `src/00-head.html` | `[web]` | Page shell and `#errs` overlay |
| `src/69bm-bk-ground.js` | `[G data]` | `BK_GROUND`: four Scale Model 5.1 bicubic grids blended round px `441,1400` (`gen/69bk3-bk-model.js`), Blak Riba (`r116`) smoothed and cut with a monotonically falling bed, Icegarth leat, and `6` winter ice ponds |
| `src/69bn-bk-town.js` | `[G data]` | `BK_TOWN.make`: 4-ring radial-concentric Fellgang town (`1,458` records) mixing **`FGMOD`** (`fg-mod-small`, `fg-mod-common`, `fg-mod-welloff`, `place: 'blakhed'`) with fixed Fellgang halls/stores/booths round the `92 x 72 m` Marketplace Truce Sanctuary; `20`-building revamped **Dalab Mission + `DMOD`** (`dalab_temple`, `dalab_healers`, `dalab_seed_bank`, `dalab_noble_c`, `dalab_scribes`, `dalab_inn`, `dalab_mod_*`); `19`-building **Golden Tears + `XMOD`** compound (`xa_serai` with open two-tier colonnade gallery, `xa_rich_c`, `xa_temple`, `xa_barracks`, `xa_mod_*`); Icegarth (`10` great + `4` barrow + `4` dugout icehouses), Ropewalk (`6` 44-m ranges), Folds, Fairfell, cairn hall, and `9` **Winterings** Traveller family circles (`KCAMP.pitch`) |
| `src/69bo-bk-ring.js` | `[G data]` | `BK_RING.make`: `5` river steadings, the `Stairhead` (`3` `fg-stair-hoist` gin wheels), and `12` bench hamlets on `core/hamlet` (mixing `FGMOD` with fixed Fellgang houses), plus Dalab's `6`-building Stairhead Toll Post (`dalab_giant_hall`, `dalab_seed_bank`, `dalab_watchtower`, `dalab_warehouse`, `dalab_priest_house`, `dalab_mod_middle`) and the `2,424`-step gorge switchback stair |
| `src/78-bk-sim.js` | `[G data]` | `BK_SIM`: pure data simulation on `core/simulation` — single-component nav graph (`3,315` nodes), `437` simulated actors across `6` cultural roles, needs (`eat`, `sleep`, `warmth`, `company`, `voice`), dugout/barrow ice-keeping, weekly Double Meeting (`fg-doublehall`), and Market Truce enforcement inside the `16` `fg-truce-post` boundary stones |
| `src/89-rows.js` | `[G data]` | Configures `core/engine` (`KIT.id = 'blakhed'`, `ROWS = []`) for settlement mode |
| `src/89zb-bk-site.js` | `[G data]` | Runs `BK_TOWN.make` and `BK_RING.make`, lays `604` irrigated in-field strips (`BK_FIELDS`), builds the `KSPACE` keep-clear mask `bkBioMask`, and binds `BK_FIELDS_FN` climate fields for `biomes/riftrim` |
| `src/90s-bk-world.js` | `[web]` | `KratorSky`, 4-extent `KGROUND` 8-layer `DataTexture2DArray` terrain (`bkTurf`..`bkFlag`) + `KDRAWN`, `WATER` (`Blak Riba`, leat, `6` ponds), `KHAZ` (`drown` + `fall`), tri-culture default-ON hollow interiors & `KDOOR` doors (`FG` + `DA` + `XA`), and real `biomes/riftrim` (`w` veiled rim) flora across both fells and courtyard/planter beds (zero stand-in citizens, fauna, or flora) |
| `src/90u-bk-life.js` | `[G data]` | `BK_LIFE`: simulation clock & state stepper on `FRAME_HOOKS` (zero stand-in box-person or box-fauna meshes) |
| `src/91z-bk-cut.js` | `[G data]` | Bridges all `1,436` Fellgang, Dalab, and Golden Tears storey cutaway units onto `SVIX` (`X` key) |
| `src/92s-bk-views.js` | `[G data]` | `19` curated views across the Market, Dalab Mission, Healers' Court, Golden Tears, Caravanserai Court, Double Hall, Dugout Ice-house, Icegarth, Ropewalk, Fairfell, Winterings, Folds, Cairn Hall, Ford, Stairhead, Toll Post, and Gorge Falls |
| `src/93e-bk-export.js` | `[G data]` | Registers Blakhed's `terrain`, `city` (`1,458` lots + `18` villages), `buckets`, and `materials` onto `EXPORT.world` alongside `water`, `registry`, `atmos`, and `hazards` |
| `src/99-host-z-blakhed.js` | `[G data]` | Extends `KHOST` orbit reach (`45 km`), tracks directional shadows, enriches click-to-inspect with field & `KHAZ` hazard readout, and exposes `_api.export` |
| `sim/wr-blakhed.js` | `[G data]` | `WR_BLAKHED`: Blakhed's economy adapter over `core/region/data/wr-tune.js` (`16,740` Fellgangs across 25 groups + 12 West Rift neighbours) and W3 Great Caravan join |
