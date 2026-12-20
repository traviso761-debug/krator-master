# Southern Xanadu Bare-Ground Survey (Steps 0–2)

Survey of Opal Valley's settlements, Strongwall and its watch lines, the House of the Tempest, Kōlḍ-Lōḍ (gold mines), and Golden Tears' seasonal Rift camp on the `1:20` drawn Xanadu sphere (`godot/xanadu_open.tscn --drawn`, anchor `Erehwon`, lens `k30L95k4`, `k = 20.0`).

- **Branch / base:** `gemini/south` from `claude/merge-1205` (`8985e5bfd`)
- **Survey probe:** [south_survey.gd](../../godot/tools/south_survey.gd)
- **Generated data (git-ignored):** `shots/south-survey/report.json`, `shots/south-survey/grids/<slug>-ground.{bin,json}` (15 int16 decimetre grids, Theodiga format), `shots/south-survey/shot_batch_main.json` (21 shots), `shots/south-survey/shot_batch_posts.json` (24 shots), and **45 Vulkan Forward+ RTX PNGs** (`15 places × {noon, dusk, night}`).
- **Sun probe:** noon `12.0` (`42.0°`), chosen dusk `18.0` (`9.8°`), night `22.0` (`-15.0°`).
- **Stop gate:** Steps 0–2 only. Nothing has been mounted, no town table or raster was edited, and `xa_strongbow_mount.gd` / Oidong scarp and lower-lake sites (`Qiblai`, `Gihon`, `Kirstabal`, `The Landing`) were left untouched.

---

## 1. Frame & Terrain Summary (15 Places)

Drawn coordinates are metres east (`x`) and south (`z`) of px `(960, 1540)` at `2,000 m/px` (`Godot -Z` = north); heights are post-carve (`xa_opal_sites.gd` + `xa_oidong_sites.gd` active).

| Slug | Pin / Table ID | Table Row? | Sphere `[x, z]` (m) | Pin h (m) | Pin Slope | Footprint Mean / Med / p95 Slope | Min..Max (Relief m) | Nearest River (`idx.rivers` ≤ 2.5 km) | Nearest Lake / Pool (≤ 3.5 km) | Nearest Trail (≤ 12 km) |
|---|---|---|---|---:|---:|---|---|---|---|---|
| `strongwall` | `sxan7r1sln` | yes | `[-230003.9, -51224.6]` | `-270.78` | `0.1870` | `0.5185 / 0.2670 / 1.266` | `-351.1..156.3` (`507.5`) | `xd.river.14` Āirã Drāi (`2251.5 m`) | none | `xd.trail.1` (`5052.5 m`) |
| `tempest` | `stempest0001` | yes | `[-232849.9, -53215.8]` | `-294.74` | `0.1025` | `0.1870 / 0.1800 / 0.387` | `-471.0..-292.3` (`178.7`) | `xd.river.14` Āirã Drāi (`1614.5 m`) | none | `xd.trail.1` (`5186.0 m`) |
| `laitwal` | `slaitwal0001` | yes | `[-217592.7, -50574.3]` | `-20.64` | `1.4585` | `0.5310 / 0.1815 / 2.312` | `-118.1..1049.5` (`1167.5`) | `xd.river.18` Sitār Ḍrāi (`870.0 m`, 130 pts in fp) | `xa.opal.lowerbed.canyon_pool.0` (`2960.0 m`) | `xd.trail.1` (`11919.0 m`) |
| `renbo_phal` | `siridesc0001` | yes | `[-218857.1, -50299.2]` | `-140.92` | `0.2290` | `0.1815 / 0.1700 / 0.401` | `-229.9..19.0` (`248.9`) | `xd.river.18` Sitār Ḍrāi (`14.5 m`) | `xa.opal.lowerbed.canyon_pool.0` (`1840.0 m`) | `xd.trail.1` (`10991.0 m`) |
| `opal_ford` | `sopalford01` | **no** | `[-223704.5, -52247.2]` | `-449.42` | `0.0000` | `0.3270 / 0.2080 / 1.132` | `-706.5..13.4` (`719.9`) | `xd.river.18` Sitār Ḍrāi (`2.5 m`) | `xa.opal.riftmouth.plunge` (`80.0 m`) | `xd.trail.1` (`5989.0 m`) |
| `opal_mines` | `sjuarjbku0` | **no** | `[-216596.4, -49669.8]` | `-100.04` | `0.0470` | `0.1820 / 0.1760 / 0.363` | `-114.9..115.0` (`229.9`) | `xd.river.18` Sitār Ḍrāi (`112.0 m`) | none | none |
| `koldlod` | `sxangold01` | **no** | `[-230258.7, -48652.6]` | `+675.22` | `0.1335` | `0.2140 / 0.1955 / 0.424` | `493.4..1015.5` (`522.1`) | none | none | `xd.trail.1` (`7602.0 m`) |
| `post_g1` | `sswpostg1` | **no** | `[-229492.6, -50430.4]` | `+355.02` | `0.6005` | `0.6000 / 0.5830 / 1.065` | `156.6..432.2` (`275.6`) | none | none | `xd.trail.1` (`5705.5 m`) |
| `post_g2` | `sswpostg2` | **no** | `[-230194.7, -49880.8]` | `+516.80` | `0.1775` | `0.1835 / 0.1820 / 0.264` | `467.3..548.4` (`81.1`) | none | none | `xd.trail.1` (`6396.0 m`) |
| `post_g3` | `sswpostg3` | **no** | `[-229806.7, -48775.4]` | `+718.64` | `0.3320` | `0.2665 / 0.2710 / 0.438` | `633.9..750.7` (`116.8`) | none | none | `xd.trail.1` (`7390.0 m`) |
| `post_r1` | `sswpostr1` | **no** | `[-230650.1, -51701.8]` | `-319.68` | `0.3255` | `0.3695 / 0.3790 / 0.699` | `-418.9..-247.4` (`171.5`) | `xd.river.14` Āirã Drāi (`1524.0 m`) | none | `xd.trail.1` (`4848.0 m`) |
| `post_r2` | `sswpostr2` | **no** | `[-230702.5, -52625.3]` | `-302.98` | `0.0745` | `0.1470 / 0.1420 / 0.258` | `-345.0..-288.7` (`56.3`) | `xd.river.14` Āirã Drāi (`721.0 m`) | none | `xd.trail.1` (`4068.0 m`) |
| `post_r3` | `sswpostr3` | **no** | `[-231952.0, -52755.4]` | `-325.06` | `0.1015` | `0.1320 / 0.1235 / 0.273` | `-369.9..-317.6` (`52.3`) | `xd.river.14` Āirã Drāi (`795.0 m`) | none | `xd.trail.1` (`4767.0 m`) |
| `tempest_lookout` | `stempestlk01` | **no** | `[-233667.5, -53274.4]` | `-371.98` | `0.4475` | `0.4860 / 0.4780 / 0.770` | `-512.6..-308.8` (`203.8`) | `xd.river.16` Nahr ash-Shalālāt (`1701.5 m`) | none | `xd.trail.1` (`5860.0 m`) |
| `tears_camp` | `stearscamp01` | **no** | `[-237157.7, -52157.5]` | `-674.22` | `0.2620` | `0.3140 / 0.3040 / 0.590` | `-725.3..-535.4` (`189.8`) | none | none | `xd.trail.1` (`9486.5 m`) |

Note: `godot/data/xanadu-drawn/index.json` currently has 39 entries and zero drawn trails south of Qiblai (`xd.trail.1` ends at `[-228506.6, -56050.0]`, 4–12 km away). Zero drawn lakes exist south of `z = -53,904`. Kruk Gill (`r604`) is absent from `idx.rivers`.

---

## 2. Step 0 — Proposed `bake_town_table.py` Rows & Kōlḍ-Lōḍ ID Resolution

### Kōlḍ-Lōḍ ID Settled
- **Table / pin `id`:** `"sxangold01"` (already present in `tools/scale-model/model/src/60-settlements.js` at `px [911, 1665]` since edit `5.1e14`/`5.1e18`; passing `smgxtultfq` would crash `bake_town_table.py`'s `sett[pid]` lookup).
- **`SIM_IDS["xan.koldlod"]`:** `"smgxtultfq"` (matches `core/region/data/xan-tune.js:463`, `road.sw-gold`, `mine.gold`, `godot/koldlod.gd`, and `godot/koldlod/kl_layout.gd`).

### Proposed `PLACES` Additions (10 primary + 1 optional; not yet edited)

| `id` (pin / table) | `kind` | Pop (approx.) | `px` | `scene` / `scene_args` / `kit` | Proposed `PLACES` sim key → `SIM_IDS` | In `60-settlements.js`? | Note |
|---|---|---:|---|---|---|---|---|
| `sopalford01` | `town` | `1,500` (+~450 `OF.HOUSE`) | `[969, 1634]` | `""` / `""` / `xanadu` (`opal-ford.glb` + `qiblai.glb`) | `xan.opalford` → `sopalford01` (`xan-tune.js:212`) | **no** — needs pin added or `T.opalford` read in `bake_town_table.py` | Uncut `-419.81 m`, post-carve `-449.42 m` inside gorge cut; see Clash 1 |
| `sjuarjbku0` | `village` | `850` (500+350) | `[1038, 1662]` | `""` / `""` / `xanadu` | `xan.opalmines` → `sjuarjbku0` | yes | Opal Valley Mines; matches `opal_valley.json` `middlebed` station; see Clash 2 |
| `sxangold01` | `village` | `950` (500+450) | `[911, 1665]` | `res://koldlod.tscn` / `""` / `koldlod` | `xan.koldlod` → `smgxtultfq` | yes | Gold March mines; `+675.22 m` |
| `sswpostg1` | `outpost` | ~4 rota | `[917, 1648]` | `res://xanadu_march_post.tscn` / `--post=sw-g1` / `xanadu` | `sw.post.g1` (proposed) | yes | Gold-line post 1 (`+355.02 m`, steep 60% slope) |
| `sswpostg2` | `outpost` | ~4 rota | `[911, 1653]` | `res://xanadu_march_post.tscn` / `--post=sw-g2` / `xanadu` | `sw.post.g2` (proposed) | yes | Gold-line post 2 (`+516.80 m`) |
| `sswpostg3` | `outpost` | ~4 rota | `[915, 1664]` | `res://xanadu_march_post.tscn` / `--post=sw-g3` / `xanadu` | `sw.post.g3` (proposed) | yes | Gold-line post 3 (`+718.64 m`) |
| `sswpostr1` | `outpost` | ~4 rota | `[906, 1635]` | `res://xanadu_march_post.tscn` / `--post=sw-r1` / `xanadu` | `sw.post.r1` (proposed) | yes | Rift-line post 1 (`-319.68 m`) |
| `sswpostr2` | `outpost` | ~4 rota | `[905, 1626]` | `res://xanadu_march_post.tscn` / `--post=sw-r2` / `xanadu` | `sw.post.r2` (proposed) | yes | Rift-line post 2 (`-302.98 m`) |
| `sswpostr3` | `outpost` | ~4 rota | `[894, 1624]` | `res://xanadu_march_post.tscn` / `--post=sw-r3` / `xanadu` | `sw.post.r3` (proposed) | yes | Rift-line post 3 (`-325.06 m`) |
| `stempestlk01` | `outpost` | ~6 | `[879, 1618]` | `res://xanadu_march_post.tscn` / `--post=tempest-lk` / `xanadu` | `tempest.lookout` (proposed) | yes | Tempest west-brow lookout (`-371.98 m`, steep 45% slope) |
| `stearscamp01` *(optional)* | `outpost` | `120` (days 300–60) | `[850, 1628]` | `""` / `""` / `xanadu` (seasonal camp) | `xan.tears.camp` → `exp.rift-gold` (`xan-tune.js:319`) | **no** — needs pin or seasonal entry | Golden Tears' seasonal Rift camp (`-674.22 m`, `WORKS-PLAN.md` §3) |

Existing drawn rows already in `index.json` (unchanged): `sxan7r1sln` (`[-230003.9, -51224.6, -270.77, 400.0]`), `stempest0001` (`[-232849.9, -53215.8, -295.1, 400.0]`), `slaitwal0001` (`[-217592.7, -50574.3, -21.28, 800.0]`), `siridesc0001` (`[-218857.1, -50299.2, -140.19, 400.0]`).

---

## 3. `xa_opal_sites.gd` Runtime Records & Clash Resolutions

Runtime reported **`outside = 0`**, all 9 kinds placed (`glacier_tongue: 1, ice_cave: 1, calved_blocks: 1, seracs: 160, tarns: 3, canyon_pools: 3, sinter_terraces: 2, adits: 2, cataract: 1`), cliffs strata box `(10272.0, 7576.0, 35456.0, 21272.0)`, glacier cave rebuilt with `1524` convex hulls of `2.5 m` cells.

| Runtime ID | Kind | Station | Sphere `[x, y, z]` (m) | Key Geometry |
|---|---|---|---|---|
| `glacier.tongue` | `glacier_tongue` | `glacier` | `[-207800.3, 526.4, -48541.1]` | `length=2200, w0=120, w1=210, t=34`, `up=[0.9981, 0.0619]` |
| `upperbed.tarn.0` | `tarn` | `upperbed` | `[-212335.0, 161.8, -48843.9]` | `r=40.80, depth=4.5, reach=46.0` |
| `upperbed.tarn.1` | `tarn` | `upperbed` | `[-211822.3, 168.4, -48819.0]` | `r=42.54, depth=4.5, reach=46.0` |
| `upperbed.tarn.2` | `tarn` | `upperbed` | `[-212498.6, 162.6, -48629.9]` | `r=42.81, depth=4.5, reach=46.0` |
| `lowerbed.canyon_pool.0` | `canyon_pool` | `lowerbed` | `[-220542.5, -334.9, -51007.6]` | `r=32.09, depth=3.5, reach=46.0` |
| `lowerbed.canyon_pool.1` | `canyon_pool` | `lowerbed` | `[-220887.0, -344.7, -51383.0]` | `r=28.67, depth=3.5, reach=46.0` |
| `lowerbed.canyon_pool.2` | `canyon_pool` | `lowerbed` | `[-220996.6, -335.7, -51106.7]` | `r=29.42, depth=3.5, reach=46.0` |
| `middlebed.sinter.0` | `sinter_terraces` | `middlebed` | `[-216534.2, -90.2, -49781.0]` | `pools=7, step=8.5`, `down=[-0.4867, 0.8736]` |
| `middlebed.sinter.1` | `sinter_terraces` | `middlebed` | `[-216643.5, -79.0, -49348.0]` | `pools=7, step=8.5`, `down=[0.0920, -0.9958]` |
| `middlebed.adit.0` | `adit` | `middlebed` | `[-216666.2, 19.7, -48985.4]` | `out=[-0.0263, -0.9997]` (faces N) |
| `middlebed.adit.1` | `adit` | `middlebed` | `[-216437.5, 74.5, -48849.9]` | `out=[0.0361, -0.9993]` (faces N) |
| `riftmouth.cataract` | `cataract` | `riftmouth` | `[-223639.1, -412.4, -52198.8]` | `dir=[-0.6714, -0.7411]`, `drop=30.7 m`, cut `half_w=48, depth=30, gorge_run=420, pool_extra=6, pool_run=46` |
| `riftmouth.plunge` | `plunge_pool` | `riftmouth` | `[-223642.5, -442.7, -52202.5]` | directly below lip (`bed_drop=8.52 m`) |

### Clash 1 — Ōpal-Phōrḍ (`sopalford01`) vs `riftmouth.cataract` / `plunge`
- **Actual separation is `81.5 m` ESE** (to lip) / **`76.5 m`** (to plunge) — far closer than the hand-off's rough `~360 m` estimate. The pin lands **inside the `30 m` carved gorge cut** (`pin_h = -449.42 m`, `pin_sl = 0.0`).
- **Candidate frames (`440×440 m` town footprint):**

| Offset `[dx, dz]` (m) | Centre Sphere `[x, z]` | Mean h (m) | Relief 440 m (m) | Dist to Lip (m) | Dist past Gorge End (m) | Assessment |
|---|---|---:|---:|---:|---:|---|
| `[0, 0]` (raw pin) | `[-223704.5, -52247.2]` | `-414.7` | `70.5` | `81.0` | `341.0` *(inside cut)* | **Reject** — collides with plunge pool & gorge walls |
| `[-300, -150]` | `[-224004.5, -52397.2]` | `-438.6` | `53.4` | `416.0` | `140.0` | **Recommended town core** — flattest bench past gorge end, keeps `OF.HOUSE` (Iridescent Order lowlands house) upstream at the plunge |
| `[-450, -250]` | `[-224154.5, -52497.2]` | `-441.5` | `67.6` | `596.0` | `234.0` | Alternate — more margin from gorge, slightly higher edge relief |
| `[-550, -100]` | `[-224254.5, -52347.2]` | `-422.0` | `104.5` | `633.0` | `371.0` | Too steep |
| `[-250, +200]` | `[-223954.5, -52047.2]` | `-395.9` | `98.8` | `350.0` | `464.0` | Too steep |
| `[-600, -350]` | `[-224304.5, -52597.2]` | `-431.6` | `164.0` | `776.0` | `393.0` | Too steep |

- **Proposed split:** Seat Ōpal-Phōrḍ's main river-town precinct at **`[-224004.5, -52397.2]`** (offset `[-300, -150]`, `mean_h = -438.6 m`, `relief = 53.4 m`), connected by a `~400 m` riverside road to the Iridescent Order's lowlands house (`OF.HOUSE`, ~450) perched clear of the gorge cut beside `riftmouth.plunge` (`[-223642.5, -442.7, -52202.5]`).

### Clash 2 — Opal Valley Mines (`sjuarjbku0`) vs `middlebed`
- `sjuarjbku0` (`[-216596.4, -49669.8]`, `-100.04 m`) sits `112.0 m` from `xd.river.18`, `127.5 m` from `middlebed.sinter.0`, `325.0 m` from `middlebed.sinter.1`, `688.0 m` N of `middlebed.adit.0`, and `835.0 m` NNW of `middlebed.adit.1`.
- **Proposed yard anchors (`80 m` north along each portal's `out` normal — zero collision with sinters):**
  - `middlebed.adit.0` yard: **`[-216668.3, -49065.4]`** (`h = -9.3 m`, `284.0 m` from nearest sinter).
  - `middlebed.adit.1` yard: **`[-216434.6, -48929.8]`** (`h = +41.2 m`, `467.0 m` from nearest sinter).
- Keep the **miners' settlement** at `sjuarjbku0` (`-100.04 m`, `112 m` off the river, outside both sinter footprints) and build **haul yards / sorting sheds / ore tracks** at the two adit yards linked to the settlement by a switchback track. Never overwrite or bury `sinter.0` or `sinter.1`.

---

## 4. Per-Site Findings & Proposed Landing Frames

### Strongwall (`sxan7r1sln`)
- Pin `-270.78 m`, `relief = 507.5 m` across the full `2 km` window because the scarp climbs steeply south: N–S transect at `dx = 0` runs `-306.2 m` (`dz = -650`, north bench) → `-270.8 m` (`dz = 0`) → `-171.1 m` (`dz = +200`) → `-59.1 m` (`dz = +300`) → `+34.9 m` (`dz = +400`) → `+136.1 m` (`dz = +500`) → `+230.7 m` (`dz = +600`). East fault slot appears at `dz = +100` (`dx = +200: -301.8`, `+400: -351.1`, `+600: -398.7`).
- **Best `xa_fort_march` pad:**
  - **Recommended:** offset `[+80, 0]`, `rot_deg = 0.0` → **`[-229923.9, -51224.6]`**, `mean_h = -272.8 m`, `relief = 40.4 m` (`min -297.2, max -256.8`), **`104.2 m` scarp rise behind** (`south_120m_h = -168.6 m`).
  - Alternate: `[0, 0]`, `rot_deg = 0.0` → `mean_h = -264.3 m`, `relief = 47.7 m`, `120.6 m` rise behind.

### House of the Tempest (`stempest0001`)
- Pin `-294.74 m`, broad rounded crest (`mean_sl = 0.1870`, `p95 = 0.387`).
- `godot/data/kits/tempest.glb.json` contains `xa_tempest_outer#0` (`220×320×30 m`, 276,318 tris, 4 storeys, 96 portals, `pack: "qiblai"`) and `xa_tempest_inner#0` (`126×170×30 m`, 67,100 tris, 3 storeys, 14 portals; note `bounds.end.z = 163.45` matches outer — confirm pivot/origin alignment when mounting).
- **Recommended frame:** centred on pin `[-232849.9, -53215.8]`, **`rot_deg = 30.0`** (`relief = 16.6 m`, `mean_h = -298.1 m`, `min -309.0, max -292.4`). Worst rotation is `75.0°` (`relief = 28.9 m`).

### Lāitwāl (`slaitwal0001`)
- Pin `-20.64 m` sits **directly on the fault cliff face** (`pin_sl = 1.4585`, `145.9%` slope!).
- N–S transect: `-800: +1009.2`, `-600: +861.3`, `-400: +422.8`, `-200: +201.8`, `0: -20.6`, `+100: -109.9`, `+200: -112.6`, `+400: -116.1`, `+500: -117.1`, `+600: -116.8`, `+800: -109.8`, `+1000: -95.6`, `+1200: -40.7`, `+1600: +108.8`, `+2800: +451.0`.
- **Recommended frame shift:** **`+160 m` south** → **`[-217592.7, -50414.3]`**:
  - Xanadui lower bench (`z = -8..+125`) lands at `bench_mean_h = -112.3 m` with **`5.9 m` relief**.
  - Glazier wall tiers (`z = -74..-194`) climb **`+151.5 m`** (`-109.3..+39.2 m`) up the fault cliff.
  - Alternate `+100 m` south (`[-217592.7, -50474.3]`): `19.3 m` bench relief, `+229.6 m` wall rise.
- **3 km basin scan (Terrace II Sinter Lake check):** zero drawn lakes within `3.5 km` (`nearest_lake_3500m` hits `xa.opal.lowerbed.canyon_pool.0` at `2,960.0 m` W). Basin drops westward to **`-291.9 m`** (`[-219792.7, -50774.3]`), with `426 / 6,164` cells `< -115 m` and `249` `< -130 m`. Distance to Rēnbō-Phāl `1,294.0 m` (`min_h = -140.9 m`), to Opal Mines `1,346.0 m` (`min_h = -113.6 m`). **See Owner Decision #1 in §7.**

### Rēnbō-Phāl (`siridesc0001`)
- Pin `-140.92 m`, `pin_sl = 0.2290`, `mean_sl = 0.1815`, `relief = 248.9 m`, **`14.5 m`** from `xd.river.18` Sitār Ḍrāi, `1,840.0 m` ESE of `lowerbed.canyon_pool.0`. Dramatic banded opal fault cliff rises immediately across the valley floor to the north. Build plan in §6.

### Kōlḍ-Lōḍ (`sxangold01`)
- Pin `+675.22 m`, `relief = 522.1 m`, `mean_sl = 0.2140`, no rivers or lakes nearby.
- **Best valley headings** (`adit_h`, `mill_h`, gravity drop, outcrop rise behind adit):
  - `rot_deg = 300.0`: `adit = 764.5 m`, `mill = 642.1 m`, `drop = 122.4 m`, `outcrop_rise = 22.7 m`
  - `rot_deg = 330.0`: `adit = 765.3 m`, `mill = 650.9 m`, `drop = 114.4 m`, `outcrop_rise = 34.8 m`
  - **`rot_deg = 0.0` (due north toward Strongwall):** `adit = 754.0 m`, `mill = 649.5 m`, `drop = 104.4 m`, `outcrop_rise = 45.8 m` — **best balance** of gravity haulage + outcrop backing + alignment with `road.sw-gold`.
- **Ore train note:** `kl_ore_train.gd` runs 8 mules along `KlLayout.ROAD` (`z = -430..-1140 m` inside the `2.3 km` scene frame). Needs endpoint stitching to `road.sw-gold` once drawn.
- **Flora / tree-line finding:** Global **`tree_line_m = 2641.5 m`** — Kōlḍ-Lōḍ (`+675.22 m`) sits **`1,966.3 m` below** the global tree line. The headless `south_survey.gd` rerun timed out waiting for `xa_flora`'s background worker in dummy renderer (`flora_ready: false`, `tree_picks = 0/0`, `KRunGuard: 1 worker task(s) still running at exit`), **however** the Vulkan Forward+ RTX shots (`koldlod_noon/dusk/night.png`, `post_g2_noon.png`, `post_g3_noon.png`) visibly confirm dense wild trees, white spires/tufts, and green `forest_far` canopy across the entire Gold March plateau. `xa_koldlod_mount.gd` must add explicit `keep_plants` / `towns_r` suppression (`r ≈ 1,350 m`) plus `forest_far` canopy suppression over the plateau.

### Outposts & Seasonal Camp (`40×40 m` Pads)

| Slug | Pin h (m) | `pad_40m_min..max` (m) | `pad_40m_relief` (m) | `pad_40m_mean_slope` | Masonry / Cut Requirement |
|---|---:|---|---:|---:|---|
| `post_g1` | `+355.0` | `342.1..367.8` | **`25.7`** | **`0.640`** | **Heavy retaining bastion + stepped plinth** |
| `post_g2` | `+516.8` | `512.9..520.9` | `8.0` | `0.200` | Standard pad |
| `post_g3` | `+718.6` | `709.8..726.7` | `16.9` | `0.425` | Moderate retaining plinth |
| `post_r1` | `-319.7` | `-329.5..-312.5` | `17.0` | `0.425` | Moderate retaining plinth |
| `post_r2` | `-303.0` | `-305.5..-301.1` | `4.3` | `0.110` | Standard pad (flattest) |
| `post_r3` | `-325.1` | `-328.1..-322.6` | `5.5` | `0.140` | Standard pad |
| `tempest_lookout` | `-372.0` | `-384.9..-359.0` | **`25.9`** | **`0.650`** | **Heavy cliff-edge retaining bastion** |
| `tears_camp` | `-674.2` | `-679.7..-667.5` | `12.2` | `0.305` | Cleared meadow camp pad (no heavy stone) |

### Watch-Line Sightlines (`+12 m` to `+12 m` eye height, `20 m` step)

| Line | From → To | Dist (m) | Min Clearance (m) | Pinch Frac | Clear? | Fix Needed |
|---|---|---:|---:|---:|---|---|
| `gold_line` | `strongwall` → `post_g1` | `945.0` | `+3.8` | `0.83` | yes | — |
| `gold_line` | `post_g1` → `post_g2` | `892.0` | **`-1.0`** | `0.16` | **no** | Raise signal mast to `≥ 14 m` |
| `gold_line` | `post_g2` → `post_g3` | `1172.0` | `+12.1` | `0.02` | yes | — |
| `gold_line` | `post_g3` → `koldlod` | `468.0` | `+9.8` | `0.22` | yes | — |
| `rift_line` | `strongwall` → `post_r1` | `803.0` | **`-20.7`** | `0.43` | **no** | Ridge pinch — shift `post_r1` south/west off shoulder or add relay beacon on shoulder |
| `rift_line` | `post_r1` → `post_r2` | `925.0` | `+11.2` | `0.91` | yes | — |
| `rift_line` | `post_r2` → `post_r3` | `1256.0` | `+9.2` | `0.82` | yes | — |
| `rift_line` | `post_r3` → `tempest` | `1009.0` | `+6.4` | `0.82` | yes | — |
| `rift_line` | `tempest` → `tempest_lookout` | `820.0` | **`-20.5`** | `0.60` | **no** | Confirms `60-settlements.js` note: add intermediate crest relay |
| `cross` | `post_g1` → `strongwall` | `945.0` | `+3.8` | `0.17` | yes | — |
| `cross` | `post_r3` → `tears_camp` | `5240.0` | `+11.2` | `0.02` | yes | — |

---

## 5. Visual Inspection Notes (45 Vulkan Forward+ RTX PNGs)

- **Main 7 sites (21 PNGs):** `shots/south-survey/{koldlod,laitwal,opal_ford,opal_mines,renbo_phal,strongwall,tempest}_{noon,dusk,night}.png` — all cleanly framed, zero terrain-clipped cameras, zero night volumetric sky/fog glow.
  - `strongwall`: steep dark scarp on the south side, clean narrow bench directly at its toe where `xa_fort_march` slots in; distant Lake Qiblai haze.
  - `tempest`: broad rounded grassy crest with sweeping valley/snow-peak vista; pink/purple flora scattered across footprint (clear on mount).
  - `laitwal`: dramatic horizontal banded-opal fault cliff immediately north of the flat `-112..-117 m` bench; zero drawn lake in front.
  - `renbo_phal`: Sitār Ḍrāi slices right beside the town edge with the banded opal cliff rising across the valley floor behind.
  - `opal_ford`: `riftmouth.cataract` mist plunge sits visibly right next to the ford reach, with a wide bench descending toward Lake Qiblai.
  - `opal_mines`: both `middlebed.sinter.0` (left of river) and `middlebed.sinter.1` (right of river) visible flanking `xd.river.18`, framed by the banded opal cliff.
  - `koldlod`: densely populated with wild trees, white spires, and green `forest_far` canopy at `+675 m`; pale grey-pink ground albedo band visible across the plateau (also visible in `post_g2` and `post_g3`).
- **Outposts & camp (24 PNGs):** `shots/south-survey/{post_g1,post_g2,post_g3,post_r1,post_r2,post_r3,tempest_lookout,tears_camp}_{noon,dusk,night}.png`.
  - `post_g1` & `tempest_lookout`: visibly perched on steep brows (`60%` / `45%` slope) confirming bastion requirement.
  - `post_r1`: flank view directly overlooks Lake Qiblai and the distant banded/cataract cliffs.
  - `post_r3`: flat open saddle with unobstructed sightline toward Tempest & snow peak.
  - `tears_camp`: broad wooded floor at the foot of the Rift escarpment (`-674 m`).
- **Pre-existing visual issues noticed (not modified in survey):**
  1. **Unshaded cataract mist at night:** In `opal_ford_night.png`, `opal_mines_night.png`, and `renbo_phal_night.png`, the `riftmouth.cataract` mist plumes (and a far-distance plume in `opal_ford_night.png`) glow bright opaque white at night.
  2. **Horizontal shader band seam at `tears_camp`:** Visible in both `tears_camp_noon.png` and `tears_camp_night.png` across the left hillside where `es_ground.gdshader`'s elevation/slope transition cuts horizontally.
  3. **12 unpulled `ov_opal_flora` LFS textures** (logged by Godot during `shot_batch_posts.json`), causing pale/untextured cards and trunks on Opal Valley/Gold March flora in survey shots. Pull these in Step 3:
     - `bark.prismgum/{albedo.jpg, normal.jpg, roughness.png}`
     - `card.irisfern/albedo.png`, `card.leaf.photonic/albedo.png`, `card.prismgum/albedo.png`
     - `shell.nacre/{albedo.jpg, normal.jpg, roughness.png}`
     - `stone.ammolite.opalshell/{albedo.jpg, normal.jpg, roughness.png}`

---

## 6. Rēnbō-Phāl Godot-Native Build Plan (Step 6 Deliverable)

Per [settlements/iridescent/PLAN.md](../../settlements/iridescent/PLAN.md) (owner-settled: Rēnbō-Phāl at `siridesc0001` is the head monastery, ~450 population, facing NW so morning sun throws rainbows in the falls' spray; Ōpal-Phōrḍ holds the second great house `OF.HOUSE`).

1. **Architecture & Kits:** Reuse `godot/data/kits/qiblai.glb` in the Turquoise spoke (`QSPOKE` `'Turquoise'`) dress + Xanadu kit base (`opal-ford.glb` / `qiblai.glb` shared masonry) with Glaziers' moonglass (`kits/tungang` `gz` set) on the north wall of the **Hall of the Bow**.
2. **Precinct Programme:**
   - **Landing at the sill** (slack water mooring above the riser lip — contingent on Owner Decision #1 for Sinter Lake).
   - **Hall of the Bow** (assembly hall, north moonglass prism wall aligned NW toward spray).
   - **Monks' cells** stepping down the riser terraces beside the falls.
   - **Kora of the Falls** (stair circuit down to the first plunge pool, back across the outflow by a stone arch bridge).
   - **Guest house & stables** (60 beds) on the valley road toward Terrace III.
   - **Gardens & orchards** using `ov_opal_flora` middle-terrace species (opal-bark, prism-pine).
3. **Water & Riser Falls:** Reuse `OvCataract` / `core/water` riser-falls rig along `xd.river.18` Sitār Ḍrāi immediately past `siridesc0001` (`14.5 m` from pin). Add a shaded mist shader fix (do not self-light at night).
4. **Mount Integration:** Seat on the shelf at `[-218857.1, -50299.2]` (`-140.92 m`), clear wild flora inside the precinct polygon (`keep_plants` / `towns_r`), stitch the valley road west to `lowerbed.canyon_pool.0` / Ōpal-Phōrḍ and east toward Lāitwāl.

---

## 7. Owner / Map-Edit Decisions Required Before Step 3

1. **Lāitwāl's missing Terrace II Sinter Lake:** The drawn map has no lake in front of Lāitwāl (`basin_scan_3km`: basin drops to `-291.9 m` W with `426` cells `< -115 m`).
   - **Option A (Map-edit):** Bake Terrace II's Sinter Lake onto the sphere rasters/index between Lāitwāl and Rēnbō-Phāl's sill (`~-115 m` waterline).
   - **Option B (Local mount):** Leave the sphere rasters untouched and have the Lāitwāl/Rēnbō-Phāl mount carve a local waterfront cove + `OpalSinterLake` water plane.
2. **Missing drawn trails south of Qiblai:** `xd.trail.1` ends `4–12 km` north. Confirm whether to add drawn trails on the sphere for:
   - `road.sw-gold` (Strongwall → `G1` → `G2` → `G3` → Kōlḍ-Lōḍ, meeting `kl_ore_train.gd`),
   - Qiblai → Strongwall → `R1` → `R2` → `R3` → Tempest (and brow track to `stempestlk01`),
   - Gihon → Ōpal-Phōrḍ → Rēnbō-Phāl → Lāitwāl Potch Line gate.
3. **Approval of Step 0 rows & landing frames:**
   - Confirm `sxangold01` / `smgxtultfq` ID split, adding `sopalford01` (and optional `stearscamp01` / `exp.rift-gold`) to `60-settlements.js` / `bake_town_table.py`.
   - Confirm Ōpal-Phōrḍ's `-300, -150` offset (`[-224004.5, -52397.2]`) keeping `OF.HOUSE` at the plunge.
   - Confirm Lāitwāl's `+160 m` south shift (`[-217592.7, -50414.3]`), Strongwall's `[+80, 0]` `rot=0`, Tempest's `rot=30°`, and Kōlḍ-Lōḍ's `rot=0°` (due north).
   - Confirm fixes for the 3 blocked watch-line sightlines (`G1→G2` ≥ 14 m mast; `Strongwall→R1` shift or relay; `Tempest→Lookout` crest relay).
   - Confirm targeted LFS pull of the 12 `ov_opal_flora` textures before Step 3 mounts.
