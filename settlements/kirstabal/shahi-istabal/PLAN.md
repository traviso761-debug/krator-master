# Shāh-Isṭabal (*Iṣṭabl al-Sulṭān* / *Hurspāḍ*): the mixed Xanadu/Dasri royal horse & herds town on Lake Qiblai (plan, 2026-12-30)

One of the ten shore settlements on the Lower Xanadu Lake (Lake Qiblai, Province P5 the Scarp, hub Kirstabal:
`settlements/kirstabal/PLAN.md` section 2a, `openworld/xanadu-sphere/LOWER-LAKE-SURVEY.md`). The owner, 2026-12-30:
*"px (944, 1608) will be a town in a mixed Xanadu/Dasri style as it containts the royal horse and other herds ; the Sultan has
long tried to entice the best horse breeders and handlers down to the exotic south."* Architectural register confirmed by the
owner (2026-12-30): **Mixed Bowl & Free Dasri** alongside **Xanadu** — Jabal-style stone/gypsum houses for royal
master-handlers alongside Free Dasri stockmen's paddocks and courtyard stables. Everything not from the owner, `LORE.md` or
`XAN_TUNE` is *proposed*.

## 1. The record (`XAN_TUNE.lowerLake`, read in place)

| Field | Value |
|---|---|
| Id | `ll.shahi-istabal` |
| Name (*proposed*) | **Shāh-Isṭabal** (Xanadui court name "the Sultan's Stables", echoing Bowl Dasri *Iṣṭabl al-Sulṭān* and worn English *stable*; Free Dasri stockmen call it ***Hurspāḍ***, "Horse-Pad") |
| px | `944, 1608` (SW shore meadow between Timbar and Gihon, 2 km a pixel); `1:1` sphere `(-32,000 m, +136,000 m)` |
| `1:20` drawn anchor | Raw pin maps to `(-226,207.5, -54,844.4)` (`145 m` from Timbar's shifted anchor); `1:20` shore search box anchors on the open south-shore meadow at `(-225,520, -54,980)` (`~740 m` east of Timbar, `~920 m` west of Gihon's box, clear of *Sitār Ḍrāi*'s mouth) |
| People (*proposed*) | `2,000` (~364 households of 5.5, deducted from P5's rural bulk `prov.p5` so provincial population stays conserved) |
| Province / Hub | P5 (the Scarp), hub Kirstabal (`sl758m2396`), ~91 km by lake barge; ~23 km W of Gihon (`xan.gihon`) |
| Diet | `shore` (`T.diet.shore`): grain, fish, fruit, salt, tea, tools |
| Fishing | `ll.shahi-istabal.fishing`, the shore dugouts (`T.fishery`): crew ~200, surplus fish landed at Kirstabal |
| Its make (*proposed*) | `fodder` `120 t/yr` + `dairy` `90 t/yr` (hay, lucerne, mare's-milk & cattle dairy), plus breeding & remounting the **Royal Horse and Crown herds** (warhorses, ceremonial coursers, mule & pack strings for Erehwon's court, Gihon's garrison, and the House of the Tempest) |
| Terraces / plots | `ll.shahi-istabal.terraces`: grows 60 % of its own grain (`T.lakeTerraces`) on the rain-fed meadow; the rest arrives by barge |
| The round | `round.lower-south` (Kirstabal's south-shore round): call 4 of 5, between `xan.gihon` and `timbar` |

## 2. The site and the ground

| | |
|---|---|
| Scale-model cell | `-1,646.9 m` (`0.9%` mean slope); lush rain-fed lake meadow (`~973 mm/yr` rain, `31 °C`) |
| Drawn Lake Qiblai | Lake level `-780.48 m`; south shore looking north (`side: "south"` march into Lake Qiblai, auto-oriented to local 16-ray shoreline normal by `godot/tools/lower_lake_villages_ground.gd`) |
| Spacing | `~12.6 km` (1:1) east of Timbar (`938, 1606`), `~23 km` (1:1) west of Gihon (`955.7, 1607.9`), and west of Gihon's farming ring (`gh.ring.ots` at `950.4, 1609.1`). At `1:20` drawn, `~740 m` east of Timbar and `~920 m` west of Gihon's exclusion box |
| Why here | Broad, nearly flat south-shore grasslands with nearly a metre of rain a year grow rich forage year-round, with direct barge quays to ferry royal mounts and fodder to Gihon's garrison, Kirstabal, and up the portage to Qiblai and Erehwon |

## 3. Lore and mixed Xanadu / Dasri character

- **The Sultan's invitation (`LORE.md` §6.8, §6.13, `lore/PLAN-DASRI-SPLIT.md`):** Highland Xanadu excels at gold, tea, silk, and terraced grain, not steppe horsemanship. For generations, the Sultans have offered generous *qud* stipends, tax-free pasture charters, and gilded lakefront plots to draw the finest **Dasri** horse-breeders, trainers, and farriers down through the Catch gateway (`gate.dasri` via Strongbow) into the warm, exotic Scarp.
- **Two Dasri strands under the Crown (*proposed*):**
  1. **Bowl Dasri master-ostlers & bloodline brokers** (from Jabal and Mulberry's horse fair): keep the Sultan's studbooks, oversee royal breeding lines, tack-makers, and veterinary apothecaries, and build tall **Jabal-register** basalt-and-terracotta tower-houses (`ds_jabal_*`) crowned with whitewashed *qadad* gypsum friezes, *qamariya* stained-glass fanlights, and horned *shurfat* pinnacles along the eastern avenue.
  2. **Free Dasri handlers & stockmen** (recruited from Nomad Country — *Horsewell* / *Hurswał* and *Shade*): break colts, run the open lakefront and inland paddocks, dig animal-drawn *saqiya* watering wells, and settle in low **Dasri village-register** mudbrick compounds, shaded *sablah* loggias, and fortified oasis *qasr* enclosures (`ds_vil_*`) beside the western corrals.
  3. **Xanadu Crown presence:** The Sultan's Master of Horse holds court at the gilded `xa_governor` (`(0, 70)`) terminating the arrival spine in a Crown forecourt framed by `xa_baradari` and `xa_stepped_tank` (`garden: true`), flanked by `xa_beast_stable` ranges, a `xa_temple` of the Decree, a royal `xa_smithy` & `xa_teahouse`, and heavy horse-barge slips (`xa_quay` ×3), while visiting horse buyers lodge at the Bowl Dasri `ds_jabal_caravanserai` in the east quarter.

## 4. Layout and pieces (`settlements/kirstabal/world/lay_lower_villages.js`, `trade: "stud"`)

Larger town footprint (`targetLots: 72`, ~78 total lots, cut bench `maxBenchX = 165 m, maxBenchZ = 195 m`, `mount_r = 2800 m, drop_r = 4400 m`, `way_hits = 0`, `lamp_hits = 0`). Uses verified pieces from `xanadu`, `xanadu-garden`, and `dasri` (`res://data/kits/dasri.glb`, resolved automatically by `XsLakeTownBuild`'s `extra_kit_dirs = [GLOBAL_KIT_DIR, ...]`).

| Quarter | Kit Pieces | Role |
|---|---|---|
| Royal Quays & Xanadu Waterfront (`z <= 28`) | `xa_quay` (3), `xa_boatshed` (2), `xa_fish_racks` (1), moored `xa_lake_barge` (1) + `xa_launch` (1) + `xa_dugout` (3), strictly Xanadu shore houses | Horse barges, fodder lighters, shore skiffs, and Xanadu waterfront frontage (zero tall Jabal towers on the beach) |
| Crown Forecourt & Parade (`|x| <= 44, z = 34..104`) | `xa_governor` (1) at spine terminus `(0, 70)`, flanking `xa_baradari` (1, `garden: true`), `xa_stepped_tank` (1, `garden: true`), `xa_temple` (1), `xa_smithy` (1), `xa_teahouse` (1), flanked by N–S transit avenues at `x = ±36` | Master of Horse's seat, water-garden parade forecourt, royal farrier, and decree temple |
| Royal Stables & Free Dasri Paddocks (`x <= -20` & `z = 104..185`) | `xa_beast_stable` (3), `xa_corral` (3, enterable `corral: true`), `ds_vil_oasis_qasr` (1), `ds_vil_saqiya_well` (2), `ds_vil_shade_loggia` (2) | Coherent Crown horse stables, mare/foal paddocks, Free Dasri stud *qasr*, watering wheels, and paddock shades |
| Bowl Dasri Breeders' Quarter (`x >= 52, z = 44..180`) | `ds_jabal_bazaar_gate` (1, `gate: true` straddling east lane `ce` at `x = 84`), `ds_jabal_rock_palace` (1), `ds_jabal_caravanserai` (1), `ds_jabal_mansion_stepped` (1), `ds_jabal_spice_khan` (1), plus tight `12–13 m`-spaced `ds_jabal_house_poor/mid/rich`, `ds_jabal_corner_tower`, `ds_jabal_souq_row`, `ds_jabal_bakery` | Dense basalt-brick-gypsum stone-tower district and souq lanes for the recruited Bowl Dasri master-breeders |
| Free Dasri & Xanadu Mixed Housing (`x <= -18` & outer rows) | `ds_vil_compound`, `ds_vil_house_poor/mid/elder`, `xa_mid_a/b`, `xa_poor_a/b`, `xa_andean_poor`, `xa_shops` | Mixed stockmen, grooms, saddlers, and Xanadui merchants facing their lanes |

## 5. Core adoption

| Need | Module / Script | How |
|---|---|---|
| Economy & census | `core/region/data/xan-tune.js` (`T.lowerLake`, `T.lowerRounds`) | `ll.shahi-istabal`, 2,000 people out of `prov.p5`, `fodder: 120000, dairy: 90000`, `round.lower-south`; proved by `core/region/tests/test-xan-economy.js` |
| Kirstabal hamlet list | `settlements/kirstabal/src/42-ks-ring.js` (`KS_RING.lake`) | Held equal to `XAN_TUNE.lowerLake` by `settlements/kirstabal/test-ks-ring-checks.js` |
| Drawn shoreline sample | `godot/tools/lower_lake_villages_ground.gd` | Samples `-780.48 m` Lake Qiblai south shore between Timbar and Gihon into `lower-villages-ground.{json,bin}` + `mask.bin` |
| Deterministic lot layout | `settlements/kirstabal/world/lay_lower_villages.js` (`TRADE_PLANS.stud`) | Multi-kit layout (`xanadu` + `xanadu-garden` + `dasri`), 3 quays, Crown forecourt, tight east Bowl Dasri quarter behind open `gate: true` bazaar gate, west/inland royal stables & enterable `corral: true` paddocks (`way_hits = 0`, `lamp_hits = 0`); tested by `settlements/kirstabal/test-lower-villages-lay.js` |
| Open-world mount | `godot/xanadu/xa_lower_villages_mount.gd` | Streams town in `xanadu_open.tscn --drawn` with wider cut/keep radii (`165 x 195 m`), `mount_r = 2800 m`, and `dasri` prototypes resolved through `XsLakeTownBuild`'s shared city (`GLOBAL_KIT_DIR`) |

## 6. Pins (scale-model edit queue; listed, not edited)

- Proposed `town` pin `lshahiist01`, **Shāh-Isṭabal**, `px 944, 1608`, polity Sultanate of Xanadu (P5 the Scarp).

## 7. Quest hooks (*proposed*)

1. **The Bloodline Dispute.** A Bowl Dasri master-ostler from Jabal and a Free Dasri horseman lured down from Horsewell each claim credit for the year's fastest grey colt — and accuse the other of doctoring the Sultan's studbook before the Grand Vizier's barge arrives from Erehwon to inspect the Royal Horse.
2. **Saddles for the Gold Road.** After a Goldclaws ambush (`LORE.md` §6.20) crippled two escort companies between Strongwall and Gihon, Gihon's fortress commander demands thirty remounts at once — forcing the Master of Horse to decide whether to break into the Sultan's ceremonial white-coat string or bargain with Free Dasri drovers for half-wild steppe mares.
