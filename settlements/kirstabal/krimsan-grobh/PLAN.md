# Krimsan-Grōbh (*Crimson Grove*, formerly *Timbar*): the Lower Lake lacquer center, temple & panel park (plan, 2026-12-30)

One of the ten shore settlements on the Lower Xanadu Lake (Lake Qiblai, Province P5 the Scarp, hub Kirstabal:
`settlements/kirstabal/PLAN.md` section 2a, `openworld/xanadu-sphere/LOWER-LAKE-SURVEY.md`). Redesigned from the 700-person
logging village *Timbar* (`ll.timbar`) on the owner's direction (2026-12-30): *"let's redesign Timpar into a larger, more
poetically named lacquer center with an elaborate temple and public park with exquisite lacquer panels."* Everything not from
the owner, `LORE.md` or `XAN_TUNE` is *proposed*.

## 1. The record (`XAN_TUNE.lowerLake`, read in place)

| Field | Value |
|---|---|
| Id | `ll.timbar` (kept as the stable record id per repo convention, as `lk.mouth` = *Romāntik-Kāzam*) |
| Name (*proposed*) | **Krimsan-Grōbh** (*Crimson Grove*, Xanadui sound-grid spelling of the tapped lacquer-sumac and cedar groves and its oxblood-vermilion park panels; formerly *Timbar*) |
| px | `938, 1606` (SW shore bay between The Landing and Shāh-Isṭabal, 2 km a pixel); `1:1` sphere `(-44,000 m, +132,000 m)` |
| `1:20` drawn anchor | Sampled shore origin `(-226,260.0, -54,980.0)`, `rot_rad = -0.1963` (`14.07 m` relief, `807.8 m` clear of cities, `~740 m` west of Shāh-Isṭabal's `1:20` shore anchor) |
| People (*proposed*) | `2,200` (~400 households of 5.5, up from 700; the extra 1,500 deducted from P5's rural bulk `prov.p5` so provincial population stays conserved) |
| Province / Hub | P5 (the Scarp), hub Kirstabal (`sl758m2396`), ~104 km by lake barge; ~14 km SE of The Landing |
| Diet | `shore` (`T.diet.shore`): grain, fish, fruit, salt, tea, tools |
| Fishing | `ll.timbar.fishing`, the shore dugouts (`T.fishery`): crew ~200, surplus fish landed at Kirstabal |
| Its make | `timber` `600 t/yr` + `lacquersap` `300 kg/yr` (tapped locally from Scarp *vale-lacquer* groves), refined in `ll.timbar.lacquer_refine` (`1.25 -> 1.0`) and crafted into `~2,000 kg/yr` damp-cured **`lacquerware`** in `ll.timbar.lacquer_works` (`1.0 kg timber + 0.12 kg lacquer -> 1.0 kg lacquerware`), exported by lake barge to Kirstabal and onward to Strongbow (`gate.iziz`) and Qiblai (`gate.yuni`) alongside Erehwon's capital quarter |
| Terraces / plots | `ll.timbar.terraces`: grows 60 % of its own grain (`T.lakeTerraces`) on the shore fans; the rest arrives by barge |
| The round | `round.lower-south` (Kirstabal's south-shore round): final call 5 of 5, after `shahi-istabal` |

## 2. The site and the ground

| | |
|---|---|
| Drawn Lake Qiblai | Lake level `-780.48 m`; south-west bay facing NNE (`water_dir = [0.195, -0.981]`); already sampled in `lower-villages-ground.json` with `inland_wet = 0, inland_riv = 0, harb_wet = 9/9`, relief `14.07 m` |
| Why here | Lacquerware requires both high-grade turned cedar (`1.0 kg` wood per `0.12 kg` refined sap) and warm, humid air for multi-coat damp curing (`~960+ mm/yr` rain, `31 °C`, morning lake mist off Lake Qiblai). Timber rafts already landed here, and the town sits a short barge run from The Landing's portage road to Qiblai and Kirstabal's lift road to Strongbow |

## 3. Architectural character: Lacquer Quarter, Elaborate Temple & Public Panel Park

- **Asymmetric Craft & Merchant Flanks (`x = ±56..±132`):** Formal axial symmetry is reserved for the central Gate → Park → Temple precinct (`|x| <= 46`). Three broad stone quays (`xa_quay` ×3) receive timber rafts and load finished lacquerware onto barges (`xa_lake_barge`, launches, dugouts). On the **West Lacquerers' Yard** (`x = -125..-65`) stand all four `xa_lacquer_works` damp-curing halls, two timber turning `xa_workshop`s, and the carvers' `xa_smithy`; on the **East Guild Wharf & Market Quarter** (`x = +65..+125`) stand twin guild `xa_warehouse`s, two `xa_shops_palopo` trade rows, a `xa_wayside_shrine`, and wealthy lacquer-merchant homes, with twin `xa_teahouse`s flanking the lakeside garden entry.
- **The Elaborate Temple Precinct (`x = 0, z = 140..178`, rising on the upper terrace directly behind the park):**
  - Linked to the Lacquer Park's south portal by a `6.0 m`-wide paved ceremonial walk (`park_to_temple`, `z = 117..138`) crossing `temple_walk` (`z = 132`), centered on **`xa_temple_palopo`** (ornate multi-tier polychrome & gilt Temple of the Decree, `34 × 32 × 19 m`), flanked by twin **`xa_stupa`** shrines (`16 × 16 × 14 m`), an auxiliary **`xa_lhakhang`** hall (`20 × 22 × 13 m`), and twin **`xa_wheel_house`** prayer-wheel kiosks (`8 × 8 × 6 m`).
- **The Public Lacquer-Panel Park (`hero_park: {kind: "lacquer_panel_park"}`, `x = 0, z = 96`, `52 × 42 m`, `clear_r = 36 m`):**
  - Built procedurally in Godot by **`godot/xanadu/xa_lacquer_park.gd`** on a level `56 × 46 m` cut pad (`mask = 1.0`) right between the lakeside garden gate and the grand temple walk:
  - A formal marble-and-flagstone garden esplanade (`52 × 42 m`) ringed by low limewashed balustrades (trimmed cleanly at corners) and four open cardinal portals, each entered via a 5-step dressed-stone stair flight (`8.2 m` wide + ramp collider) flanked by gold-capped stone piers, surrounding a reflective turquoise-coped central water basin (`wave_mosaic` & split `teal_tile` curbs).
  - **Sixteen freestanding Exquisite Lacquer Panels** (two 6-panel `3.6 m` promenades + four grand `4.6 m` corner triptych screen pavilions): seated snugly inside carved dark cedar (`carved_wood`) and beaten-gold (`gold_trim`) frames (0 daylight gaps) on dressed `ashlar_plinth` lion-blocks beneath carved cedar corbel brackets carrying true 4-slope pitched glazed `azure_roof` / `celadon_roof` rain-hood canopies, displaying UV-mapped glossy clearcoat (`roughness = 0.16, clearcoat = 0.82` via `XaPbrMaterials.make_uv_material`) oxblood-crimson, midnight-azure, turquoise, gold-mural, and mandala lacquer artwork in Godot 4 CW winding.
  - **Central Gilded Lacquer Viewing Pavilion:** An octagonal double-eave open pavilion (`r = 4.4 m`) on a stepped marble plinth with full walkable dais & twin stepped-bridge colliders, eight crimson-lacquered columns, coffered temple ceiling (`temple_coffer`, seated cleanly above column capitals), swept double azure eaves, gold drum/spire, and unobstructed Xanadu furnishings (`XaFurnish`).
  - Framed externally by walkable kit garden pieces (`xa_garden_gate`, flanking `xa_baradari` pavilions, `xa_stepped_tank`, and `xa_lily_pond`, all tagged `garden: true` for open portal/deck colliders).

## 4. Layout and pieces (`settlements/kirstabal/world/lay_lower_villages.js`, `trade: "lacquer"`)

Wider town footprint (`targetLots: 66`, cut bench `maxBenchX = 165 m, maxBenchZ = 195 m`, `mount_r = 2800 m, drop_r = 4400 m`, `way_hits = 0`, `lamp_hits = 0`). Uses 100 % verified `xanadu` and `xanadu-garden` pieces plus `XaLacquerPark`.

| Zone | Kit Pieces / Builders | Role |
|---|---|---|
| Waterfront (`z <= 26`) | `xa_quay` (3), `xa_boatshed` (2), `xa_fish_racks` (2), moored `xa_lake_barge` (1) + `xa_launch` (1) + `xa_dugout` (3) | Timber-raft & lacquerware barge quays and fishing skiffs; shore verge lamps clear of lots |
| Public Lacquer-Panel Park (`x = 0, z = 96`, `52 × 42 m`, `clear_r = 36 m`) | **Procedural `XaLacquerPark`** (`hero_park: {kind: "lacquer_panel_park"}`) on level pad (`mask = 1.0`) + flanking `xa_garden_gate` (1), `xa_baradari` (2), `xa_stepped_tank` (1), `xa_lily_pond` (1) (all `garden: true`) | Central formal park with 16 pitched-hood gilded lacquer panels (4 corner triptychs) & octagonal viewing pavilion |
| Elaborate Temple Precinct (`z = 140..178`) | `xa_temple_palopo` (1), `xa_stupa` (2), `xa_lhakhang` (1), `xa_wheel_house` (2) | Multi-tier polychrome Temple of the Decree crowning the town axis south of `temple_walk` (`z = 132`) |
| West Lacquerers' Yard (`x = -125..-65`) | `xa_lacquer_works` (4), `xa_workshop` (2), `xa_smithy` (1), west `xa_teahouse` (1) | Sap-refining houses, damp-curing sheds, turning shops, and gouge smithy |
| East Guild Wharf & Market (`x = +65..+125`) | `xa_warehouse` (2), `xa_shops_palopo` (2), `xa_wayside_shrine` (1), east `xa_teahouse` (1) | Guild lacquer warehouses, lacquerware merchants, and wharf shrine |
| Residential Streets (~35–45 lots, ~65–75 total) | `xa_mid_a/b/c/d`, `xa_rich_a/d`, `xa_andean_mid`, `xa_andean_poor`, `xa_poor_a/b`, `xa_house_turk_a`, `xa_shops` | Prosperous east merchants' and west artisans'/carvers' street-facing houses (`back` road at `z = 194`) |

## 5. Core adoption

| Need | Module / Script | How |
|---|---|---|
| Economy & lacquer chain | `core/region/data/xan-tune.js` (`T.lowerLake`, `lakeTown`, `T.gateWant`) | `ll.timbar` at 2,200 pop. (`timber: 600000`, `lacquersap: 300`, `ll.timbar.lacquer_refine`, `ll.timbar.lacquer_works`); `T.gateWant.lacquerware` raised from `14` to `20 kg/day` so Erehwon + Krimsan-Grōbh exports clear cleanly; proved by `test-xan-economy.js` |
| Kirstabal hamlet list | `settlements/kirstabal/src/42-ks-ring.js` (`KS_RING.lake`) | Updated to `2,200` pop. and held equal to `XAN_TUNE.lowerLake` by `test-ks-ring-checks.js` |
| Drawn shoreline sample | `godot/tools/lower_lake_villages_ground.gd` | Updated `timbar` entry to `name: "Krimsan-Grōbh"`, `pop: 2200`, `trade: "lacquer"` (retains existing clean SW shore anchor `(-226260, -54980)`) |
| Deterministic lot layout | `settlements/kirstabal/world/lay_lower_villages.js` (`TRADE_PLANS.lacquer`) | Cuts level `56 × 46 m` hero pad (`clear_r = 36 m`), lays streets first (`way_hits = 0`, `lamp_hits = 0`), tags `garden: true` on gate & garden pavilions, connects south ceremonial walk to `xa_temple_palopo`, splits West Lacquerers' Yard vs East Guild Wharf; tested by `settlements/kirstabal/test-lower-villages-lay.js` |
| Open-world mount & park | `godot/xanadu/xa_lower_villages_mount.gd` + `godot/xanadu/xa_lacquer_park.gd` | Streams town with `mask = 1.0` flat pad and `mount_r = 2800 m`, builds the CW-wound 16-panel Lacquer Park & gilded pavilion via `XaPbrMaterials` (triplanar + `make_uv_material` clearcoat), complete `XaShapeBody` box colliders (0 trimesh), and `XaFurnish` |

## 6. Quest hooks (*proposed*)

1. **The Missing Thirteenth Panel.** On the eve of the Sultan's autumn procession, the master gilder of Krimsan-Grōbh unveils sixteen freshly cured panels in the public park — only for the thirteenth panel (depicting the Broken Wheel over Lake Qiblai) to be stolen overnight before its final gold leaf dries. Traces of toxic raw *urushi* sap lead toward a rival merchant's barge moored off The Landing.
2. **The Cure-Mist Dispute.** A dry warm wind off the Scarp threatens to crack three months' worth of royal temple panels inside the curing lofts. The Lacquerers' Guild petitions the temple abbots to divert the garden rills into misting troughs — angering the park keepers who refuse to let the reflecting basin run low before the festival.
