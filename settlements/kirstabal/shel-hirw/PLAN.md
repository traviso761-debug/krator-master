# Shel-Hīru (*Tawn Shel-Hirw*): the Kimr-descended glyptodont-herding village on Lake Qiblai (plan, 2026-12-30)

One of the ten shore settlements on the Lower Xanadu Lake (Lake Qiblai, Province P5 the Scarp, hub Kirstabal:
`settlements/kirstabal/PLAN.md` section 2a, `openworld/xanadu-sphere/LOWER-LAKE-SURVEY.md`). The owner, 2026-12-30:
*"px (937, 1594) – (938, 1593) This will be a peculiar village descended from Kimr who went east during the Great Lizardman
Invasion to prove their heroism. a rounded whitewashed pueblo with a circular inner courtyard, furnished in Xanadu style is the
core of the settlement."* Everything not from the owner, `LORE.md` or `XAN_TUNE` is *proposed*.

## 1. The record (`XAN_TUNE.lowerLake`, read in place)

| Field | Value |
|---|---|
| Id | `ll.shel-hirw` |
| Name (*proposed*) | **Shel-Hīru** (Kimr *Tawn Shel-Hirw*, "Shell-Hero Town": *shel* glyptodont shell/dome + *Hirw* hero, worn on Xanadui tongues) |
| px | `938, 1593` (on the NW shore meadow `937, 1594` – `938, 1593`, 2 km a pixel); `1:1` sphere `(-44,000 m, +106,000 m)` |
| `1:20` drawn target | `(-226,728.8, -56,422.1)` (`280.3 m` clear of The Landing's `CITY_EXCL` box; `858.5 m` SW of `Rīd`) |
| People (*proposed*) | `700` (~127 households of 5.5, deducted from P5's rural bulk `prov.p5` so provincial population stays conserved) |
| Province / Hub | P5 (the Scarp), hub Kirstabal (`sl758m2396`), ~103 km by lake barge; ~18 km NE of The Landing (`ll.landing`) |
| Diet | `shore` (`T.diet.shore`): grain, fish, fruit, salt, tea, tools |
| Fishing | `ll.shel-hirw.fishing`, the dugouts (`T.fishery`): crew ~158, surplus fish landed at Kirstabal |
| Its make (*proposed*) | `fodder` `40 t/yr` (meadow hay & lake-sedge bales for staging pack-trains) + breeding & breaking the Sultanate's domesticated `pack-glyptodont` strings (`LORE.md` §6.13) |
| Terraces / plots | `ll.shel-hirw.terraces`: grows 60 % of its own grain (`T.lakeTerraces`) on shore flats; the rest comes on the market boat |
| The round | `round.lower-north` (Kirstabal's north-shore round): call 5 of 6, between `rid` and `landing` |

## 2. The site and the ground

| | |
|---|---|
| Scale-model cell | `-1,654.5 m` to `-1,649.4 m` (`0.5%–0.6%` mean slope — the flattest unbuilt shore on Lake Qiblai); warm grassy shore (`~831–847 mm/yr` rain, `31 °C`) |
| Drawn Lake Qiblai | Lake level `-780.48 m`; shoreline faces SE (`side: "north"` march into Lake Qiblai, auto-oriented to local 16-ray normal by `godot/tools/lower_lake_villages_ground.gd`) |
| Spacing | `~15.6–18.4 km` (1:1) NE of The Landing (`932, 1600`); `~19.7 km` (1:1) SW of Rīd (`948, 1589`). At `1:20` drawn, `280+ m` clear of The Landing's exclusion box and `~860 m` from Rīd |
| Why here | Broad, nearly level lakefront meadows allow 2-tonne armored `pack-glyptodont` herds to graze and wallow without steep terracing, immediately adjacent to The Landing's portage road up to Qiblai (`922, 1595`) and the caravan trunk highways |

## 3. Lore and architectural fusion

- **Origin (`LORE.md` §6.13, §6.20, §6.24):** Four centuries ago, when Sultan Rishtowar VII's army breached a Rift reliquary and triggered the **Great Lizardman Invasion**, word of an alien enemy reached the Labyrinth and Wildcat. A warband of Kimr champions — seeking capital-H heroism (*Hirw*) and a worthy count against a new Dark Spirit — marched east across the Rift bringing a breeding string of tame glyptodonts (*Glib*, whose taken virtue *Lib* is guarding and shelter). After the Rift fell into a two-century frontier war, the survivors settled on the Scarp's lower lake under a Sultanate grant, too far from the Hall of Heroes to carry their dead home, and turned their beasts into the Sultanate's prized `pack-glyptodont` caravan trains.
- **Culture (*proposed*):** Four hundred years in the warm south have blended Kimr custom with Xanadu life. Households remain **matrilineal** (`LORE.md` §6.24), women still keep the ancestors' hero-masks in lacquered Xanadu chests, and villagers still speak a softened creole of *Kimr tog* and Xanadui — while turning prayer wheels of the Decree in their courtyard, drinking lake tea, and carpeting their whitewashed rooms in crimson Xanadu rugs.
- **The Great Round Pueblo (*y Rawnd-Haws*, core of the settlement):**
  - **Outer & stepped form (`godot/xanadu/xa_kimr_pueblo.gd`):** A **3-tier circular whitewashed pueblo** (`r_out = 25.0 m` ground ring, `r_in = 14.5 m` circular inner courtyard; tier 2 stepped back to `r_in = 17.8 m`; tier 3 hero's council arc on the rear inland crest `r_in = 20.4 m`) standing on a level `r = 28.5 m` cut terrain pad (`mask = 1.0`, `clear_r = 36.0 m`). Built from snapped 24-gon radial adobe/kaolin-whitewashed walls (`white_stucco` over battered `ashlar_plinth`) in Godot 4 CW winding, entered on the lakeside (`-z`) via a 5-step dressed stone stair apron and a timber-vaulted gateway passage (5 tangential cedar cross-lintels on corbel piers). Deeply recessed cedar doorways, turquoise courtyard display alcoves, Kimr adobe windows across all three tiers, rooftop adobe chimney pots, projecting bronze-capped `vigas`, seven wall-seated lashed timber ladders, and a walkable curved adobe stair rising onto Tier 1's terrace make every storey legible and inhabited.
  - **Circular inner courtyard:** Paved in `flagstone` beneath a shaded perimeter colonnade arcade (`r = 12.3 m` carved posts carrying a continuous cedar ring architrave and covered gallery roof) surrounding a raised circular **glyptodont-shell kiva / council pavilion** (`r = 5.4 m`, cedar ring lintel + radial brackets carrying a closed-apex, non-Z-fighting ribbed carapace dome with gilded crown finial).
  - **Xanadu-style furnishings (`XaFurnish`):** Furnished cleanly (0 overlaps, clear of ladder landings and stair) from the Xanadu catalog (`kits/catalog/krator-master-furniture-xanadu.js` via `godot/xanadu/xa_furnish.gd`): central open council firepit (`xanadu_common_fire`), `xanadu_court_carpet`, `xanadu_court_divan`, `xanadu_court_low_table`, `xanadu_court_floor_cushions`, `xanadu_common_prayer_wheels`, `xanadu_court_lamp`, `xanadu_common_rug`, `xanadu_common_low_table`, `xanadu_common_stool`, `xanadu_common_chest`, `xanadu_common_planter`, plus twin inward-facing `xanadu_trade_glyptodont_stall` pack-stalls flanking the lakeside approach apron.

## 4. Layout and pieces (`settlements/kirstabal/world/lay_lower_villages.js`, `trade: "glyptodont"`)

| Zone | Pieces / Builders | Notes |
|---|---|---|
| Waterfront (`z <= 26`) | `xa_quay` (1), `xa_boatshed` (1), `xa_fish_racks` (1), moored `xa_launch` (1) + `xa_dugout` (2) | Landing for Kirstabal's north-shore market boat and village fishers; shore verge lamps clear of lots |
| Approach & Market (`z = 34..58`) | `xa_teahouse` (1), `xa_warehouse` (1), `xa_wayside_shrine` (1) | Fodder/tack store and tea halt flanking the arrival spine from the quay to the pueblo ring lane |
| Core (`x = 0, z = 98`, `clear_r = 36 m`, `pad_r = 28.5 m`) | **Procedural `XaKimrPueblo`** (`hero_pueblo: {kind: "kimr_xanadu_pueblo"}`) orbited by a 12-vertex circular ring road (`r = 39 m`) | Level hero pad (`mask = 1.0`), 3-tier pueblo, shaded arcade, shell-dome kiva, Xanadu furnishings |
| Herding Flanks (`x = ±82, z = 72..124`) | `xa_corral` (2, open-gate `corral: true`), `xa_beast_stable` (2) | Glyptodont breeding pens, wallow paddocks, and harness/pack-saddle sheds off the radial paddock tracks |
| Outer Ring (`~27` street-facing lots) | `xa_poor_a/b/c`, `xa_andean_poor`, `xa_mid_a/b`, `xa_shops` | Outlying drover, fisher, and saddler households oriented to their lanes (`way_hits = 0`) |

## 5. Core adoption

| Need | Module / Script | How |
|---|---|---|
| Economy & census | `core/region/data/xan-tune.js` (`T.lowerLake`, `T.lowerRounds`) | `ll.shel-hirw`, 700 people out of `prov.p5`, `fodder: 40000`, `round.lower-north`; proved by `core/region/tests/test-xan-economy.js` |
| Kirstabal hamlet list | `settlements/kirstabal/src/42-ks-ring.js` (`KS_RING.lake`) | Held equal to `XAN_TUNE.lowerLake` by `settlements/kirstabal/test-ks-ring-checks.js` |
| Drawn shoreline sample | `godot/tools/lower_lake_villages_ground.gd` | Samples `-780.48 m` Lake Qiblai shore on `xanadu_open.tscn --drawn` into `lower-villages-ground.{json,bin}` + `mask.bin` |
| Deterministic lot layout | `settlements/kirstabal/world/lay_lower_villages.js` (`TRADE_PLANS.glyptodont`) | Cuts level `r = 28.5 m` hero pad, lays circular ring road & radial tracks first (`way_hits = 0`, `lamp_hits = 0`), places enterable `corral: true` paddocks, beast stables, quay, boats, and street-facing lots; tested by `settlements/kirstabal/test-lower-villages-lay.js` |
| Open-world mount & pueblo | `godot/xanadu/xa_lower_villages_mount.gd` + `godot/xanadu/xa_kimr_pueblo.gd` | Streams village with `mask = 1.0` flat pad, builds CW-wound rounded whitewashed pueblo with `XaPbrMaterials` (triplanar PBR, 0 untex), split `XaShapeBody` box colliders (0 trimesh), and `XaFurnish` (Xanadu catalog furniture) |

## 6. Pins (scale-model edit queue; listed, not edited)

- Proposed `village` pin `lshelhirw01`, **Shel-Hīru** (*Tawn Shel-Hirw*), `px 938, 1593`, polity Sultanate of Xanadu (P5 the Scarp).

## 7. Quest hooks (*proposed*)

1. **The Last Mask of the Invasion.** A matron of the Great Round Pueblo keeps the painted tusker-and-shell mask of *Hirw Krag*, who led the Kimr band east against the Lizardmen four centuries ago. A History Monk from Qiblai's saffron monastery wants to record the warband's lost Telling before the last elder who knows the old *Kimr tog* cadence dies — while the village's young drovers argue whether a hero whose body never reached the Hall of Heroes still counts.
2. **The Runaway Bull.** A prized breeding bull glyptodont breaks through the west paddock fence during mist and lumbers down toward The Landing's portage road with a Sultanate gold-fifth harness still strapped to its dome; the drovers need it guided back unharmed before Gihon's musketeers panic and shoot it.
