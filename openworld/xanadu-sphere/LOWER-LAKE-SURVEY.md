# Lower Lake (Lake Qiblai) Site Survey & Placement Proposals (2026-12-20)

Survey for Round 1 (Steps 1, 2 & 5) of `HANDOFF-GEMINI-QIBLAI-GIHON-LOWER-LAKE-2026-12-19.md` on the `1:20` drawn Xanadu sphere (`godot/xanadu_open.tscn --drawn`, `world.k = 20`, `lens = k30L95k4`, Lake Qiblai drawn level **`-780.48 m`**). No ground rasters, pins, `index.json`, or town mounts were edited in this step.

- **Branch / worktree:** `gemini/lower-lake` (`C:\Users\travi\Documents\krator-gemini-lower-lake`, from `claude/merge-1205` at `dcab617a1`)
- **Survey probe:** `godot/tools/lower_lake_survey.gd` (headless, `auto` lane, `KRATOR_COOK=0`, all town mounts off)
- **Sampled int16 decimetre grids** (row-major `z` then `x`, `4.0 m` step, north-aligned at each drawn pin, relative to `datum_m`):
  - `godot/data/lower-lake-survey/qiblai-ground.{bin,json}` (`426 × 426`, `1.7 × 1.7 km`)
  - `godot/data/lower-lake-survey/gihon-ground.{bin,json}` (`551 × 501`, `2.2 × 2.0 km`)
  - `godot/data/lower-lake-survey/kirstabal-ground.{bin,json}` (`401 × 401`, stats on `r ≤ 800 m`)
  - `godot/data/lower-lake-survey/landing-ground.{bin,json}` (`401 × 401`, stats on `r ≤ 800 m`)
  - `godot/data/lower-lake-survey/report.json` (full metrics, 36-azimuth shoreline rays, river/stream/trail traces, frame candidate sweeps)
- **Bare-ground RTX screenshots** (`1600 × 900`, Vulkan Forward+, `NVIDIA GeForce RTX 5060 Laptop GPU`, `shots/lower-lake-survey/<slug>-{noon,dusk,night}.png`, hours `12:00 / 17:30 / 22:00`; all 12 saved & visually inspected via `read_file`).

> **Note on scale & co-mounting:** Lake Qiblai spans `x ∈ [-227,312, -221,056]`, `z ∈ [-57,376, -54,896]` (39 water slices at `-780.48 m`). Drawn inter-site distances are:
> - **Qiblai ↔ Gihon:** `4,431.6 m` (both fall inside each other's `9,000 m` `mount_r`, so both will mount concurrently unless narrowed by `DETAIL_R` / LOD shells).
> - **Gihon ↔ Kirstabal:** `2,588.3 m`
> - **Qiblai ↔ The Landing (current pin):** `2,379.7 m`
> - **The Landing (current pin) ↔ drawn Lake Qiblai outlet (`xd.river.16` head):** `1,444.1 m`

---

## Summary Table

| Site | Table ID | Kind | Drawn pin `(x, z)` | Pin height (vs `-780.48 m`) | Footprint | Min .. Max (Relief) | Mean / p95 slope | Below `-780.48 m` / In lake poly | Nearest shoreline | Rivers / Trails crossing footprint |
|---|---|---|---|---|---|---|---|---|---|---|
| **Qiblai** | `skm4jjo2vl` | city | `-228512.7, -56050.3` | `-826.38 m` (`-45.90 m`) | `1.7 km` sq | `-842.78 .. -642.58 m` (`200.20 m`) | `0.155 / 0.311` | `37.5%` / **`0.0%`** | N/A (below lake level downstream) | `xd.river.16` (*Nahr ash-Shalālāt*) through centre (`10.5 m` S); `xd.river.0` (*Ālph*) clips NE corner (`1,027.5 m`); `xd.trail.1` ends `6.0 m` E |
| **Gihon** | `sgihon00001` | city | `-224226.1, -54926.1` | `-725.14 m` (`+55.34 m`) | `2.2 × 2.0 km` | `-810.62 .. -535.20 m` (`275.44 m`) | `0.130 / 0.341` (dry `0.178 / 0.375`) | `35.3%` / `35.3%` | **`345.5 m` @ `350°` (NNW)** | `xd.river.18` (*Sitār Ḍrāi*, Opal River) on **west** side (`closest = 518.0 m` SW, mouth `769 m` WNW) |
| **Kirstabal** | `sl758m2396` | town | `-221797.7, -55821.6` | `-779.06 m` (`+1.42 m`) | `r = 800 m` | `-802.30 .. -738.44 m` (`63.86 m`, dry `42.04 m`) | `0.050 / 0.122` (dry `0.066 / 0.136`) | `46.9%` / `46.9%` | **`6.0 m` @ `300°` (WNW)** | `xd.river.17` (*Keb Riwā*) & `xd.river.19` (*Jeḍ Ḍrāi*) enter NE edge (`726–729 m` NE) |
| **The Landing** | `slanding001` | town | `-226589.9, -54648.2` | `-748.94 m` (`+31.54 m`) | `r = 800 m` | `-795.64 .. -642.32 m` (`153.32 m`, dry `138.16 m`) | `0.096 / 0.211` (dry `0.107 / 0.215`) | `18.0%` / `18.0%` | **`402.0 m` @ `10°` (NNE)** | **None** (`xd.river.16` outlet is `1,444 m` NW, carved `1,262.5 m`; *Ālph* mouth `1,481 m` NW; *Sitār Ḍrāi* `1,670 m` ENE) |

*(Qiblai's `37.5%` "below `-780.48 m`" is dry valley floor downstream of Lake Qiblai's outlet, not submerged — `lake_poly_share` is `0.0%`.)*

---

## Per-Site Findings, Shots & Proposed Frames

### 1. Qiblai (`skm4jjo2vl`)

- **Survey metrics (`1.7 km` square around pin `-228512.7, -56050.3`, scene `9487.3, 8149.7`):**
  - Full `1.7 km` square: `-842.78 .. -642.58 m` (`200.20 m` relief, median `-774.06 m`), mean slope `0.155`, p95 `0.311`, `0.0%` inside lake polygons.
  - Sub-footprints centred on the pin:
    - `godot_mandala_730m` (`±375 m`): `-837.48 .. -732.64 m` (`104.82 m` relief, mean slope `0.168`).
    - `godot_oilfield_west` (`x -590..-430, z -110..85`): `-821.58 .. -773.50 m` (`48.08 m` relief, mean slope `0.206`).
    - `page_outer_wall_1610m` (`±805 m`): `-841.54 .. -647.28 m` (`194.26 m` relief, mean slope `0.157`).
- **Hydrology & trail:**
  - `xd.river.16` (*Nahr ash-Shalālāt*) runs **directly through the pin** (`closest = 10.5 m` at `rel [-4.0, +9.5]`, `y = -827.55 m`; `127` idx points inside the `1.7 km` box, entering E at `[+839.5, +152.5]` and exiting W at `[-843.5, +444.0]`).
  - `xd.river.0` (*Ālph*) clips only the far NE corner (`enter [+637.0, -842.0]`, `exit [+845.0, -599.0]`, `closest = 1,027.5 m`).
  - `xd.trail.1` (*Theodiga → Qiblai*) enters from the NNE (`[+442.5, -846.0]`, `y = -730.5 m`) and **ends `6.0 m` east of the pin** (`rel [+6.0, +0.5]`, sphere `[-228506.6, -56050.0]`, `y = -826.25 m`).
- **RTX bare-ground shots** (`eye [8318.0, -226.5, 8824.5]`, `at [9487.5, -820.5, 8149.5]`):
  - `shots/lower-lake-survey/qiblai-noon.png`
  - `shots/lower-lake-survey/qiblai-dusk.png`
  - `shots/lower-lake-survey/qiblai-night.png`
  - **Visual read:** Looking NE straight up *Nahr ash-Shalālāt* toward Lake Qiblai, with the Great Cataract on the Oidong scarp prominent in the far distance. The carved river cuts dead-center through the flora-cleared pin area. The **north (left) bank climbs steeply** right behind the river; the **south (right) bank is a wide, gently rolling bench**. At `22:00`, the night sky is clean and starry with zero fog-emission glow (one small bright spot at the Great Cataract plunge base is waterfall mist/foam contrast from `ov_cataract.gd`).
- **Proposed frame decision needed (`north = -z`, `rot_rad = 0.0`):**
  Centering `qb_city.gd` (`±365 m` outer wall) directly on the pin puts `55` river points straight across the Temple Mountain & Kora. Two clean, river-free north-aligned candidates exist (`0` river points in both mandala and west oilfield):

  | Candidate | Offset from pin `(dx, dz)` | Centre sphere `(x, z)` | `centre_h` / `y_shift` (from `-1900 m`) | Mandala `±375 m` range (relief) | Mean / p95 slope | River Chebyshev clearance | Oilfield `x -580..-450` relief | Nearest gate to `xd.trail.1` end |
  |---|---|---|---|---|---|---|---|---|
  | At pin *(rejected)* | `(0, 0)` | `-228512.7, -56050.3` | `-826.38 m` (`+1073.62`) | `-837.5 .. -732.6` (`104.9 m`) | `0.168 / 0.316` | `9.6 m` *(cuts centre!)* | `38.5 m` | N/A |
  | **Option A — North bank (meets trail directly)** | `(0, -390)` | `-228512.7, -56440.3` | `-756.50 m` (`+1143.50`) | `-822.3 .. -658.2` (`164.1 m`) | `0.217 / 0.306` | `395.8 m` (clear) | `42.0 m` (`-735..-693`) | **South Gate `26.0 m`** |
  | **Option B — South bank *(Recommended for low relief)*** | `(+260, +470)` | `-228252.7, -55580.3` | `-774.80 m` (`+1125.20`) | `-821.4 .. -766.0` (`55.4 m`) | **`0.073 / 0.191`** | `381.9 m` (clear) | **`25.3 m`** | North Gate `274.6 m` (`264.9 m` to trail) |

  - **Recommendation:** **Option B (`+260, +470`, sphere `-228252.7, -55580.3`, `rot_rad = 0.0`, `y_shift = +1125.20 m`)** is **3× flatter** (`55.4 m` vs `164.1 m` mandala relief), matches Qiblai's lore of sitting on a gentle bench beside the river, and avoids dramatic cliff-wall terracing cuts. It needs a proposal to the map-edit session to extend `xd.trail.1` across *Nahr ash-Shalālāt* ~`275 m` south to Qiblai's North Gate (with a bridge ford). **If the owner prefers keeping `xd.trail.1` untouched**, **Option A (`0, -390`)** puts the South Gate `26.0 m` from the existing trail end, at the cost of `164.1 m` of stepped retaining-wall terraces up the north slope.
- **Ground cuts & builder notes for Step 3:**
  - `cut_record` (`key: "qiblai"`) cutting flat building pads for each mandala ring, Hall of Decree (`-774.8`), outer wall (`±365 m`), gate markets, and oilfield derrick pads (`x -580..-450`), feathered over `40 m` outside the wall so no lot floats or sinks `> 0.3 m`.
  - Suppress `qb_city.gd`'s standalone flat `NahrAshShalalat` water plane (`x = 680`, `RIVER_Y = -1904.5`) when hosted in `xanadu_open` (the open world's real carved `xd.river.16` replaces it).
  - Add flora keep-out bins over all mandala lots, avenues, kora plaza, meditation gardens, and oilfield pads.
  - Note: `qb_city.gd` uses `qiblai.glb`, `erewhon/kits/xanadu.glb` (switch matching pieces to `res://data/xanadu-lake/kits`), and `data/kits` (`qb_court_house`, `hl_rus_mercenary_bourse`). Remember `qiblai_test.gd` must stay green after any shared-builder edit.
- **Map-edit proposal:** Either (B) shift `skm4jjo2vl` pin to `(-228252.7, -55580.3)` and extend `xd.trail.1` across *Nahr ash-Shalālāt* to Qiblai's North Gate, or (A) shift `skm4jjo2vl` pin to `(-228512.7, -56440.3)` so the pin sits at the mandala centre rather than inside the river channel.

---

### 2. Gihon (`sgihon00001`)

- **Survey metrics (`2.2 × 2.0 km` rect around pin `-224226.1, -54926.1`, scene `13773.9, 9273.9`):**
  - Full rect: `-810.62 .. -535.20 m` (`275.44 m` relief, median `-730.64 m`), mean slope `0.130`, p95 `0.341` (dry mean `0.178`, p95 `0.375`), `35.3%` below `-780.48 m` (all inside Lake Qiblai polygons).
  - Sub-footprints centred on the pin:
    - `godot_gh_city_walled_470m` (`x ±245, z -205..285`): `-763.88 .. -698.96 m` (`64.92 m` relief, mean slope `0.113`, `0.0%` wet).
    - `godot_gh_city_with_quays` (`x -260..460, z -300..290`): `-780.98 .. -694.24 m` (`86.72 m` relief, mean slope `0.119`, `0.0%` wet).
    - `page_walled_square_1160m` (`±580 m`): `-800.20 .. -618.08 m` (`182.12 m` relief, mean slope `0.134`, `22.0%` wet).
- **Shoreline & hydrology:**
  - Nearest Lake Qiblai shoreline: **`345.5 m` at bearing `350°` (NNW)** (`rel [-60.0, -340.0]`). Bearings `280°..70°` all hit Lake Qiblai (`345.5..1,581 m`).
  - `xd.river.18` (*Sitār Ḍrāi*, Opal River) runs **`518.0 m` SW/west** of the pin (`rel [-432.0, +286.0]`, `y = -735.0 m`), entering Lake Qiblai at `rel [-769.0, -216.5]` (`y = -790.0 m`). **Important mismatch vs `gh_city.gd`:** Gihon's standalone scene and page assume the Opal River flows on the **east** side (`x > 340`). On the drawn sphere it flows on the **west** side.
- **RTX bare-ground shots** (`eye [14123.5, -125.0, 7970.0]`, `at [13774.0, -719.0, 9274.0]`):
  - `shots/lower-lake-survey/gihon-noon.png`
  - `shots/lower-lake-survey/gihon-dusk.png`
  - `shots/lower-lake-survey/gihon-night.png`
  - **Visual read:** Looking SSW across Lake Qiblai toward the south shore. The shoreline curve in front of Gihon is clean and even. *Sitār Ḍrāi* is clearly visible entering the lake on the right (**west**) side. On the left (**east**) side towers a bare stratified cliff face (Opal Valley flank) with a small bright **white steam plume** on its lower spur that remains luminous in `gihon-night.png` (outside Gihon's buildable footprint; flag for the Opal/atmosphere session). Night sky at `22:00` is clean with zero fog-emission glow.
- **Proposed frame (`water_bearing = 350°`, `rot_y = +10.0° = +0.1745 rad`):**
  Placing `gh_city.gd`'s local `-z` waterfront axis toward bearing `350°` (only `10°` CCW from north) puts the Lake Gate quays (`local z = -264 m`) dead-on the drawn `-780.48 m` shoreline with only an **`81.5 m`** shift from the pin:
  - **Origin (sphere):** **`(-224240.2, -55006.3)`** (scene `(13759.8, 9193.7)`, `origin_h = -735.82 m`)
  - **Turn:** **`rot_y = +0.1745 rad` (`+10.0°`)** (`ex` east-northeast along shore, `ez` south-southeast inland)
  - **Vertical shift (`LAKE_Y` locked to Lake Qiblai):** **`y_shift = -780.48 - (-1685.0) = +904.52 m`** — places quays (`LAKE_Y + 2.2`) at **`-778.28 m`**, exactly `2.2 m` above the real lake surface; all inland city lots read `region.height_at` directly through the frame (`Mint` at `-730.90 m`, `ForbiddenCity` centre at `-729.40 m`, rising `~50 m` above the lake vs the standalone scene's `27 m`).
  - **Verified heights at `350°`:**
    - `Quay_L (-68, -264)`: `-780.00 m` (`+0.48` vs lake)
    - `Quay_C (0, -264)`: `-780.40 m` (`+0.08` vs lake)
    - `Quay_R (+68, -264)`: `-781.30 m` (`-0.82` vs lake)
    - Harbour boats (`Boat_W / N / E`, `z = -380..-460`): `-791.70 .. -794.10 m` (**`11.2–13.6 m` deep water, `in_lake = True`**)
    - Outer walled square (`±235 m` around `(0, +40)`): `-772.34 .. -703.44 m` (`68.88 m` relief, **`0` wet samples**).
- **Ground cuts & builder notes for Step 4:**
  - `cut_record` (`key: "gihon"`) cutting: (1) a waterfront quay apron bench at `-779.0 m` (`local z = -264..-240`), (2) terraced pads for the outer walled square (`±235 m`) and inner Forbidden City plateau (`±96 m` around `(0, +40)`), and (3) gentle approach ramp grading from the Lake Gate down to the quay apron (bridging the `~49 m` rise over `~260 m`, `~18.8%` grade; or shifting/terracing the harbour stair).
  - Suppress `gh_city.gd`'s standalone `LowerXanaduLake` and `OpalRiverChannel` flat water planes when hosted in `xanadu_open` (Lake Qiblai and `xd.river.18` replace them), and adjust the reed-skiff/cargo-barge spline paths that previously sailed into the east-side `OpalRiverChannel (x = 415..425)` so they remain inside Lake Qiblai or use the real west-side mouth.
  - Note: No pin move is strictly required for `sgihon00001` (`81.5 m` frame offset is well inside the city wall). If the owner wants `xd.river.18` on Gihon's east side to match the HTML doc, that would be a larger map-edit request — otherwise update Gihon's Godot description/barge routes to match *Sitār Ḍrāi* on the west.

---

### 3. Kirstabal (`sl758m2396`)

- **Survey metrics (`r = 800 m` disc around pin `-221797.7, -55821.6`, scene `16202.3, 8378.4`):**
  - Heights: `-802.30 .. -738.44 m` (**`63.86 m` relief**, dry `-780.48 .. -738.44 m` = `42.04 m`), median `-777.96 m`.
  - Slopes: **mean `0.050`, median `0.038`, p95 `0.122`** (dry mean `0.066`, p95 `0.136`) — by far the flattest site on Lake Qiblai.
  - Water: `46.9%` (`58,959 / 125,629` cells) below `-780.48 m`, all inside Lake Qiblai polygons.
- **Shoreline & hydrology:**
  - Nearest shoreline: **`6.0 m` at `300°` (WNW)** (`rel [-5.5, -3.0]`); shoreline sweeps from `240°` (SW) through `300°` (WNW) to `50°` (NE), with wide open lake to the NW.
  - *Keb Riwā* (`xd.river.17`) and *Jeḍ Ḍrāi* (`xd.river.19`) enter Lake Qiblai together on the NE edge (`closest = 726–729 m` at `rel [+518..+521, -509..-510]`, `y = -782.55 m`). *Sekrid Drāi* (`xd.river.11`) is `1,589 m` N; *Wĩd Drāi* (`xd.river.12`) is `2,132 m` NW.
- **RTX bare-ground shots** (`eye [16612.5, -419.0, 9088.5]`, `at [16202.5, -773.0, 8378.5]`):
  - `shots/lower-lake-survey/kirstabal-noon.png`
  - `shots/lower-lake-survey/kirstabal-dusk.png`
  - `shots/lower-lake-survey/kirstabal-night.png`
  - **Visual read:** Exceptionally clean, flat barge-port apron facing NW across Lake Qiblai, with *Keb Riwā* / *Jeḍ Ḍrāi* mouth visible along the right bay edge. Slight low wet pockets appear at the far-left SE corner of the apron (outside the core walled square). Clean starry night sky at `22:00` with a distant snow-capped peak.
- **Proposed frame (for future Step 5 build — not built this round):**
  - Shore-aligned right-handed frame matching `settlements/kirstabal/src/40-ks-ground.js` (`UX` NE along shore, `VX` SE inland, `-z` / `-v` out into the lake toward bearing **`300°–315°`**, `rot_y ≈ +0.785 rad / +45°`), landing origin shifted **`~350–450 m` SE inland** from the `-780.48 m` waterline so the `660 m` Chiang Mai–style walled square sits wholly dry and the harbour mole/quays reach straight into the `-780.48 m` bay. No pin move required.

---

### 4. The Landing (`slanding001`)

- **Survey metrics (`r = 800 m` disc around current pin `-226589.9, -54648.2`, scene `11410.1, 9551.8`):**
  - Heights: `-795.64 .. -642.32 m` (`153.32 m` relief, dry `138.16 m`), median `-745.48 m`.
  - Slopes: mean `0.096`, median `0.080`, p95 `0.211` (dry mean `0.107`, p95 `0.215`).
  - Water: `18.0%` below `-780.48 m` (`22,638` lake-poly cells); nearest shore **`402.0 m` at `10°` (NNE)**.
  - **Rivers:** **Zero** rivers enter the `800 m` disc. The actual Lake Qiblai outlet (`xd.river.16` *Nahr ash-Shalālāt* start) is **`1,444.1 m` NW** at **`(-227432.8, -55820.8)`** (carved stream closest `1,262.5 m` NW). *Ālph* mouth is **`1,481.0 m` NW** at `(-226977.4, -56077.4)`.
- **Probe at the actual drawn outlet `(-227432.8, -55820.8)`, `r = 800 m`:**
  - Centre height: `-790.32 m`, range `-815.72 .. -740.08 m` (**`75.64 m` relief** — half the current pin's relief!), `35.9%` below `-780.48 m` (`25.9%` Lake Qiblai water polygons).
- **Probe at the *Ālph* mouth `(-226977.4, -56077.4)`, `r = 800 m`:**
  - Centre height: `-783.42 m`, range `-799.36 .. -728.20 m` (`71.16 m` relief), `50.5%` below `-780.48 m` (`46.8%` Lake Qiblai polygons).
- **RTX bare-ground shots** (`eye [11820.0, -389.0, 10262.0]`, `at [11410.0, -743.0, 9552.0]`):
  - `shots/lower-lake-survey/landing-noon.png`
  - `shots/lower-lake-survey/landing-dusk.png`
  - `shots/lower-lake-survey/landing-night.png`
  - **Visual read:** Elevated upland clearing (`+31.5 m` above water) overlooking the SW corner of Lake Qiblai, with the *Ālph* gorge and river mouth plainly visible across the lake (`~1.5 km` NW). Clean `22:00` starry night sky.
- **Map-edit proposal:** Move `slanding001` from `(-226589.9, -54648.2)` **`1,444 m` NW** to the drawn *Nahr ash-Shalālāt* outlet **`(-227432.8, -55820.8)`** (matching `43-gh-landing.js`: *"the barges' stop at the Lower Xanadu Lake's outlet... built along monumental stone piers on either side of the river mouth"*). That puts The Landing right between Lake Qiblai, the *Ālph* mouth (`~520 m` NE), and Qiblai (`~1.1 km` W).

---

## Step 5: Lower Lake Towns Plan & Town-Table Proposals (Propose Only — Not Built)

### Kirstabal Godot Town Plan (`sl758m2396`) — Theodiga/Phēr Method
1. Write `godot/tools/kirstabal_town_ground.gd` (modeled on `pher_town_ground.gd`) to sample the drawn ground in Kirstabal's shore-aligned frame (`rot_y ≈ +45°`, origin on the `-780.48 m` shoreline, `4 m` step) into `godot/data/kirstabal/town-ground.{bin,json}`.
2. Add `settlements/kirstabal/world/lay_town.js` running `KS_TOWN.make` unchanged on the sampled ground via rigid `(dx, dz, d_rot)` search scored by retained census, dry-lot count, and quay-to-lake fit; export `godot/data/kirstabal/town-laid.json`.
3. Add a negative-paired Node test (`test-ks-town-world.js`: no overlaps, dry streets, valid seats, census threshold, deterministic rerun).
4. Write `godot/xanadu/xa_kirstabal_mount.gd` + `xa_kirstabal_town.gd` wired into `xanadu_open.gd` following Phēr's exact hooks (one-worker-at-a-time chain, `extra_cuts` pad record, `keep_plants`, `XaTownLods`, `_drawn_at`, `--no-kirstabal`), reusing `res://data/xanadu-lake/kits`.

### The Landing Plan (`slanding001`)
- `slanding001` **already has a row** in `godot/data/xanadu-sphere/towns.json` (`sim_id: "ll.landing"`, `kind: "town"`, `mount_r: 6000`, `drop_r: 10667`, `kit: "xanadu"`).
- Once the map-edit session approves moving the pin to the drawn outlet `(-227432.8, -55820.8)` (note: confirm spacing against Qiblai Option B / Option A at `~1.1 km` W), sample the outlet banks and lay `settlements/gihon/src/43-gh-landing.js` (`GH_LANDING.make`: north & south bank `core/city` instances + two `220 m` stone piers with `xa_mole_run` and `xa_lighthouse` + ferry/barges).

### Proposed `bake_town_table.py` Rows — Gihon's Ring & The Ālph's Five Hamlets

Source: `settlements/gihon/src/42-gh-ring.js` (`GH_RING.ring`, `GH_RING.alph`). `1:20` drawn coordinates computed with `openworld/xanadu-sphere/tools/world_map.py`. Proposed `mount_r / drop_r` follow `bake_town_table.py` defaults for `kind = "village"` (`4000 / 7111 m`, or narrowed to `~1200 m` under `DETAIL_R`).

| Group | `id` (`sim_id`) | Name | `pin_px` | `1:1` sphere `(x, z)` | `1:20` drawn `(x, z)` | Kind / Focus | People | Dist to Gihon pin |
|---|---|---|---|---|---|---|---|---|
| Gihon ring | `gh.ring.padi` | Padī | `952.6, 1608.2` | `-14800.0, 136400.0` | `-225277.2, -54893.5` | `village` / farming | 240 | `1,052 m` |
| Gihon ring | `gh.ring.barli` | Bārlī | `953.6, 1609.3` | `-12800.0, 138600.0` | `-225178.2, -54782.5` | `village` / farming | 240 | `963 m` |
| Gihon ring | `gh.ring.binz` | Bīnz | `955.4, 1610.3` | `-9200.0, 140600.0` | `-224992.2, -54688.6` | `village` / farming | 240 | `802 m` |
| Gihon ring | `gh.ring.ots` | Ōts | `950.4, 1609.1` | `-19200.0, 138200.0` | `-225522.2, -54778.3` | `village` / farming | 240 | `1,304 m` |
| Gihon ring | `gh.ring.bulak` | Bulak | `958.2, 1609.7` | `-3600.0, 139400.0` | `-224686.4, -54775.5` | `village` / ranch | 145 | `484 m` *(close!)* |
| Ālph | `alph.weyar` | Wēyar | `936.5, 1585.5` | `-47000.0, 91000.0` | `-226820.9, -57233.9` | `village` / farming | 240 | — |
| Ālph | `alph.medo` | Mēdō | `929.5, 1573.5` | `-61000.0, 67000.0` | `-227461.1, -58502.3` | `village` / ranch | 145 | — |
| Ālph | `alph.gorj` | Gōrj-Phut | `919.0, 1565.0` | `-82000.0, 50000.0` | `-228515.4, -59347.2` | `village` / orchard | 240 | — |
| Ālph | `alph.hil-ti` | Hil-Tī | `916.0, 1552.0` | `-88000.0, 24000.0` | `-228682.0, -60818.9` | `village` / tea | 240 | — |
| Ālph | `alph.pheri` | Phērī | `911.5, 1541.0` | `-97000.0, 2000.0` | `-229025.8, -62081.0` | `village` / farming | 240 | — |

### Companion Proposal — Kirstabal's Ring, Jāl & Lake Qiblai Fishing Villages

Source: `settlements/kirstabal/src/42-ks-ring.js` (`KS_RING.ring`, `KS_RING.shore`, `KS_RING.lake`). **Crowding flag at `1:20`:** Kirstabal's 4 ring villages and Jāl all compress to **`195–406 m`** from Kirstabal's pin (inside its `800 m` radius / `660 m` walled square) and will need nudging outward or folding into Kirstabal's outskirts when placed.

| Group | `id` (`sim_id`) | Name | `pin_px` | `1:1` sphere `(x, z)` | `1:20` drawn `(x, z)` | Kind / Focus | People | Dist to Kirstabal pin |
|---|---|---|---|---|---|---|---|---|
| Kirstabal ring | `ks.ring.mil` | Mil | `987.5, 1601.8` | `55000.0, 123600.0` | `-221525.3, -55848.3` | `village` / farming | 240 | `274 m` *(crowded)* |
| Kirstabal ring | `ks.ring.kanal` | Kanāl | `986.5, 1603.0` | `53000.0, 126000.0` | `-221638.0, -55710.4` | `village` / farming | 240 | `195 m` *(crowded)* |
| Kirstabal ring | `ks.ring.grenz` | Grēnz | `988.8, 1602.6` | `57600.0, 125200.0` | `-221394.6, -55769.4` | `village` / farming | 240 | `406 m` *(crowded)* |
| Kirstabal ring | `ks.ring.baiyar` | Bāiyar | `985.5, 1604.5` | `51000.0, 129000.0` | `-221752.9, -55539.8` | `village` / ranch | 145 | `285 m` *(crowded)* |
| Kirstabal shore | `ll.hamlet.jal` | Jāl | `987.05, 1600.45` | `54100.0, 120900.0` | `-221563.5, -55993.1` | `village` / fishing | 150 | `290 m` *(crowded)* |
| Lower Lake | `ll.sekrid` | Sekrid | `986.0, 1588.0` | `52000.0, 96000.0` | `-221590.3, -57357.2` | `village` / fishing | 800 | — |
| Lower Lake | `ll.phishari` | Phisharī | `975.0, 1587.0` | `30000.0, 94000.0` | `-222731.9, -57392.0` | `village` / fishing | 1400 | — |
| Lower Lake | `ll.kako-bagh` | Kāko-Bāgh | `963.0, 1586.0` | `6000.0, 92000.0` | `-223986.8, -57412.1` | `village` / fishing | 1200 | — |
| Lower Lake | `ll.rid` | Rīd | `948.0, 1589.0` | `-24000.0, 98000.0` | `-225610.1, -56953.4` | `village` / fishing | 700 | — |
| Lower Lake | `ll.shel-hirw` | Shel-Hīru (*Tawn Shel-Hirw*, proposed) | `938.0, 1593.0` | `-44000.0, 106000.0` | `-226728.8, -56422.1` | `village` / glyptodonts & fishing | 700 | — |
| Lower Lake | `ll.timbar` | Krimsan-Grōbh *(formerly Timbar)* | `938.0, 1606.0` | `-44000.0, 132000.0` | `-226845.7, -55009.0` | `town` / lacquerware, temple & park | 2200 | — |
| Lower Lake | `ll.shahi-istabal` | Shāh-Isṭabal (proposed) | `944.0, 1608.0` | `-32000.0, 136000.0` | `-226207.5, -54844.4` *(1:20 shore anchor `-225520, -54980`)* | `town` / royal stud & herds | 2000 | — |
| Lower Lake | `ll.rais-teras` | Rāis-Teras | `967.0, 1606.0` | `14000.0, 132000.0` | `-223717.6, -55244.6` | `village` / fishing | 1000 | — |
| Lower Lake | `ll.kattal` | Katal | `979.0, 1605.0` | `38000.0, 130000.0` | `-222439.8, -55440.7` | `village` / fishing | 700 | — |

---

## Owner Additions (2026-12-30) — Three Lower Lake Settlement Updates

1. **Shel-Hīru (*Tawn Shel-Hirw*, `ll.shel-hirw`, `px 938, 1593`, NW shore meadow `937, 1594`–`938, 1593`, 700 pop.):**
   - Kimr-descended glyptodont-herding village (descendants of Kimr champions who marched east during the Great Lizardman Invasion to prove their heroism). Core: a **rounded whitewashed pueblo with a circular inner courtyard, furnished in Xanadu style** (`godot/xanadu/xa_kimr_pueblo.gd`), flanked by glyptodont corrals, pack-stalls, and shore racks. Plan: `settlements/kirstabal/shel-hirw/PLAN.md`.
   - `1:20` drawn target: `(-226728.8, -56422.1)` (`280.3 m` clear of The Landing's `CITY_EXCL` box; `858.5 m` SW of `Rīd`). Search box added to `godot/tools/lower_lake_villages_ground.gd` (`hint (-226680, -56430)`, `search_x [-226900, -226350]`, `search_z [-56850, -56200]`, `side = "north"`).
2. **Shāh-Isṭabal (`ll.shahi-istabal`, `px 944, 1608`, SW shore, 2,000 pop.):**
   - Mixed **Xanadu / Dasri** (Bowl & Free Dasri) royal horse & herds town housing the Sultan's Royal Stud and Crown herds, staffed by recruited Bowl and Free Dasri horse breeders and handlers (`kits/xanadu` + `kits/dasri`). Plan: `settlements/kirstabal/shahi-istabal/PLAN.md`.
   - `1:20` drawn note: raw pin `px (944, 1608)` maps to `(-226207.5, -54844.4)`, only `145 m` from `Krimsan-Grōbh`'s (`timbar`) shifted drawn shore anchor `(-226260, -54980)`. Its `1:20` shore search box in `lower_lake_villages_ground.gd` therefore anchors on the open south-shore meadow between `Krimsan-Grōbh` and `Gihon` (`hint (-225520, -54980)`, `search_x [-225800, -225150]`, `search_z [-55450, -54680]`, `side = "south"` — `~740 m` east of `Krimsan-Grōbh` and `~920 m` west of `Gihon`'s box, clear of *Sitār Ḍrāi*'s mouth).
3. **Krimsan-Grōbh (*Crimson Grove*, formerly *Timbar*, `ll.timbar`, `px 938, 1606`, SW shore, 2,200 pop.):**
   - Expanded from a 700-person logging shore into the Lower Lake's **lacquerware center** (`trade: "lacquer"`), with four damp-curing `xa_lacquer_works`, an elaborate tiered Decree temple precinct (`xa_temple_palopo`, `xa_stupa` ×2, `xa_lhakhang`, `xa_wheel_house` ×2), and a central **public Lacquer-Panel Park** (`godot/xanadu/xa_lacquer_park.gd`) showcasing 16 rain-eaved crimson, azure, and gold-inlaid lacquer gallery panels around a gilded viewing pavilion. Plan: `settlements/kirstabal/krimsan-grobh/PLAN.md`.

---

## Questions / Go-Ahead Needed Before Steps 3–4

1. **Qiblai frame:** **Option B** (south bank `(+260, +470)` -> `-228252.7, -55580.3`, `55.4 m` relief, `mean slope 0.073`, needs `xd.trail.1` extended ~`275 m` across the river to North Gate) **or Option A** (north bank `(0, -390)` -> `-228512.7, -56440.3`, meets `xd.trail.1` at South Gate within `26 m`, steeper `164.1 m` relief)?
2. **Gihon frame:** Approve `water_bearing = 350°` (`rot_y = +10.0°`, origin `(-224240.2, -55006.3)`, `y_shift = +904.52 m` locking quays to `-780.48 m`) and accepting *Sitār Ḍrāi* (`xd.river.18`) on the **west** side of Gihon (updating Gihon's harbour boat splines accordingly)?
3. **The Landing (`slanding001`) pin move:** Forward the proposal to move `slanding001` `1,444 m` NW to Lake Qiblai's drawn outlet `(-227432.8, -55820.8)`?
4. **Town-table proposals:** Approve adding the `gh.ring.*`, `alph.*`, and (with crowding notes) `ks.ring.*` / `ll.*` rows to `bake_town_table.py`?
