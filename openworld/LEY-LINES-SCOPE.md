# Krator Ley Lines & Megalith Network — Scope (`openworld/LEY-LINES-SCOPE.md`)

Published `2026-12-02` for cross-session inspection (specifically for the **Tiguantin / Eastern Highlands** session).
Machine-readable companion: `openworld/ley_lines_scope.json` (Scale Model `5.1`, `1 px = 2.0 km`).

## 1. Tiguantin & Eastern Highlands (`MR-0`) Inspection Callout

- **`LEY-1` (*Highland-Opal Meridian*, cyan)** threads directly down the Eastern Highlands spine from `Apu's Pasture` (`px 1119, 742`, `+6,167 m`) through:
  1. **`mg_umapampa_circle`** — *Umapampa Lunar Stone Circle* (`px 1104, 828`, `+3,751 m`, `circle`, `crown_halo`, `semi`, `cyan`, `lunar (double)`, sightline `az 199.0°` → Viejo).
  2. **`mg_viejo_vault`** — *Tiguantin Viejo Buried Vault* (`px 1093, 860`, `+2,682 m`, `circle (excavated)`, `wafer_caged`, `buried`, `cyan`, sightline `az 176.1°` → Qoripata). Aligns with `settlements/tiguantin-viejo/PLAN.md` Stage V4 (`godot/krator/kmegalith.gd`, `state: "buried"`) inside the lava tube `tube_lesser_06`.
  3. **`es_tiguantin_pass`** — *Tiguantin Pass Eye-Stone* (`px 1095, 890`, `+2,800 m`, `cyan`, `az 176.1°` → Qoripata): cloud-forest saddle wayside marker on the Guari–Viejo road.
  4. **`mg_qoripata_brink`** — *Qoripata Switchback Spire* (`px 1097, 919`, `+3,392 m`, `twins`, `circuit_spire`, `semi`, `cyan`, `az 191.8°` → Godsgate).
  5. **`es_nurzkeita_gate`** (`px 1084, 954`, `+2,532 m`), **`es_samarfera_drove`** (`px 1094, 990`, `+3,350 m`), and the **Airuna** plateau hub (`mg_ai_north_gate`, `px 1032, 1046.8`, junction of **`LEY-2`** and **`LEY-3`**).
- **Cross-check items for the Tiguantin session:**
  - **Lunar festival / phase check (`mg_umapampa_circle`)**: `LORE.md` §4 notes Umapampa honors the *Double Bright* (*Iru-Veḷi*) while Guari keeps the *Double Dark*; `kmegalith.gd` uses `mega_lunar_cyan` (`lunar_mode = 1.0`). Confirm whether Umapampa's circle peaks on Double Bright (`phase = 1.0`) while `LEY-1` surges couple to lunar syzygy.
  - **Viejo V4 buried circle orientation**: `mg_viejo_vault` is listed as `wafer_caged` / `buried` with sightline `az 176.1°` toward Qoripata; confirm whether V4 uses `kmegalith.gd` `state: "buried"` circle geometry aligned to `176.1°` inside `tube_lesser_06`.
  - **Wayside Eye-Stones along `MR-0` roads**: `es_tiguantin_pass`, `es_nurzkeita_gate`, and `es_samarfera_drove` can be placed as trailside setpieces along the Guari–Viejo, Nurzkeita, and Samarfera roads.
  - **Shader/material contract (`godot/krator/kmegalith.gd`)**: `glow=cyan` → `mega_glow_cyan` (or `mega_lunar_cyan` when `cycle` is lunar, `mega_ruined_cyan` when `state=ruined`), `glow=amber` → `mega_glow_amber` / `mega_ruined_amber`, `glow=none` → `mega_inert` / `mega_pale`.

## 2. Primary Ley Lines (5 Chords)

| ID | Name | Colour | Chord (`px`) | Node Sequence | Summary & Ancient-Tech Coupling |
|---|---|---|---|---|---|
| `LEY-1` | **Highland-Opal Meridian** | `cyan` | `(1119,742) → (1016,1654)` | `mg_apu_pasture` → `mg_umapampa_circle` → `mg_viejo_vault` → `mg_qoripata_brink` → `mg_ht_samarfera_arch` → `mg_godsgate_crest` → `mg_w_catch_west` → `mg_twins_sinter` → `mg_strongbow_brink` → `mg_opal_sill` | N-S alpine spine from Apu's Pasture through Umapampa's Double-Dark crown-halo circle, Viejo's buried vault, Samarfera & Airuna plateau web, Godsgate helical shells, and West-Catch wilderness relay to Strongbow & Opal Sill. **Tech:** Drives lunar-phase harmonic gating between Umapampa & Viejo; feeds White Gills ring-cores, Strongbow cliff-lift relays, and Kirstabal crystal Deviser rigs. |
| `LEY-2` | **Ausari-Trans-Bowl-Rift Chord** | `amber` | `(1032,1050) → (775,1590)` | `mg_ai_north_gate` → `mg_ruinsgate_overlook` → `mg_pher_headland` → `mg_gret_ail` → `mg_basilisk_spit` | Runs the exact line of the Ancient Trans-Bowl Highway (Airuna North Gate -> Eidolon d=3 -> severed Ruinsgate d=2) down across Erehwon's Lake to Basilisk's terminal sea, with spurs to Godstep & Godshearth. **Tech:** Explains why Eidolon retains dormant standby systems near Airuna's semi-intact ring while severed Ruinsgate blew its core; intersects LEY-4 at Gret-Ail's crown-halo nexus. |
| `LEY-3` | **Ausari-Stalker-High Rift Chord** | `cyan` | `(1032,1050) → (1572,1643)` | `mg_ai_north_gate` → `mg_mantis_headland` → `mg_solta_sabkha` → `mg_mirror_tarn` → `mg_singing_gjar` | Diagonal chord across Airuna's East/South spokes, Mantis, Solta's caged wafer stack, Mirror-Scarp Tarn's star-spindle, Hub 01's +4,351 m Stalker bowl (with Deep-Catch & Stalker-Divide spurs), and Singing Gjar. **Tech:** Direct feed into Hub 01's mad AI. Surge pulses trigger Stalker wakeups & extend Catch patrol radius; conversely, Stair's ruined reliquary emits 40 m targeting-static blind spots. |
| `LEY-4` | **Trans-Rift Telluric Spine** | `cyan` | `(251,1483) → (1572,1643)` | `mg_paddocks_plinth` → `mg_kimr_hall` → `mg_pile_crag` → `mg_gret_ail` → `mg_strongbow_brink` → `mg_oidong_spur` → `mg_w_oidong_east` → `mg_w_highrift_gap` → `mg_singing_gjar` | 2,640 km W-E tectonic backbone uniting Kimr Labyrinth (with Firebliss & Chaos spurs), Cthonos, The Pile, Gret-Ail, Gihon/Qiblai, Oidong's circuit spire, East-Oidong & High-Rift wilderness relays, and Singing Gjar. **Tech:** Precesses Longsong's Procrastinator Wheel & portable cylinders, steadies Theodiga/Qiblai generators and Erehwon's Pleasure Dome during syzygy peaks. |
| `LEY-5` | **Outer-Wall Bore & Chimes Chord** | `amber` | `(477,1108) → (718,1567)` | `mg_ledge_brink` → `mg_chimes_pinnacle` → `mg_caiman_reliquary` → `mg_gila_spit` → `mg_pile_crag` | Tracks the subterranean Dalab-to-Ledge Rift Line & fault scarp down through Chimes' needle-antenna reliquaries (spurred from Mid-Fells), Caiman's Sea-Head Third Reliquary, Cthonos, and Gila's helical flute into The Pile. **Tech:** Trickle-charges Loj Twenny's hot doors and Ledge's lifts; amber surges at Chimes Pinnacle unlock Station-6 biogel vaults, cycle the Tungang eastern Cthonos bulkhead, and warn Caiman's Interpreters along LEY-5. |

## 3. Megalith Nodes (64 Total)

### MR-0 — Eastern Highlands (Tiguantin, Guari, Hill Talei / Airuna) (26 nodes)

| ID | Name | `px` | Elev (m) | Formation / Sil | State / Glow / Cycle | Leys | Az° | Notes |
|---|---|---|---:|---|---|---|---:|---|
| `mg_umapampa_circle` | Umapampa Lunar Stone Circle ★ | `1104.0, 828.0` | 3751 | `circle` / `crown_halo` | `semi` / `cyan` / `lunar (double)` | LEY-1 | 199.0° | Lore-mandated stone circle near an unbuilt Tiguantin highland village; seven verdigris twin-pier arches cradling concentric halo rings tuned to Double Dark lunar phase along LEY-1. |
| `mg_viejo_vault` | Tiguantin Viejo Buried Vault | `1093.0, 860.0` | 2682 | `circle (excavated)` / `wafer_caged` | `buried` / `cyan` / `random` | LEY-1 | 176.1° | Half-excavated horizontal-lamina capacitor ring sealed inside Tiguantin Viejo's cavern/archive complex; acts as a mid-meridian harmonic damper until cleared. |
| `mg_apu_pasture` | Apu's Pasture Rim Beacon ★ | `1119.0, 742.0` | 6167 | `solo` / `tuning_fork` | `intact` / `none` / `random` | LEY-1 | 189.9° | Twin tapered alloy-stone blades on four legs crowning the +5,900 m saddle below the High Shrine; treated as an Apu boundary huaca and northern anchor of LEY-1. |
| `mg_qoripata_brink` | Qoripata Switchback Spire | `1097.0, 919.0` | 3392 | `twins` / `circuit_spire` | `semi` / `cyan` / `random` | LEY-1 | 191.8° | Staggered planar alloy fins with concentric oculus rings & 45 deg diagonal louver vanes on the 3.2 km cliff lip; rings sight south across the crater toward Godsgate. |
| `mg_chakipunku_spur` | Chakipunku Escarpment Pillar | `1170.0, 867.0` | 2364 | `solo` / `gouged_chevron` | `ruined` / `none` / `random` | — | 239.6° | Pale diagonal structural ribs biting into a dark gouged basalt core above the Dasri scree; inert and stripped of bronze inserts. |
| `mg_ai_north_gate` | Airuna North Sanctuary Halo Gate ★ | `1032.0, 1046.8` | 2742 | `solo` / `crown_halo` | `intact` / `cyan` / `random` | LEY-2, LEY-3, SPUR-HT | 235.0° | Primary intact keeper precinct on the northern spur of Airuna; twin verdigris piers cradle the concentric halo from which Ausari town painters copy their house spirals. Hub of LEY-2 & LEY-3. |
| `mg_ai_east_blades` | Airuna East Forge-Valley Blades ★ | `1035.8, 1050.6` | 2673 | `twins` / `tuning_fork` | `semi` / `amber` / `random` | LEY-3, SPUR-HT | 145.2° | Semi-intact bronze-ribbed twin blade pylons tended by Ausari keepers directly east of Airuna's burdinola stream-forges; their cleft aligns down the escarpment onto LEY-3. |
| `mg_ai_west_oculus` | Airuna West Spur Ring-Spire ★ | `1028.4, 1048.4` | 2614 | `solo` / `circuit_spire` | `semi` / `cyan` / `random` | LEY-2, SPUR-HT | 232.3° | Semi-intact concentric ring-spire on the low western ridge above Airuna's autumn fairground; its intact lower target-rings pulse softly beside keeper drystone walls. |
| `mg_ai_south_forge` | Airuna South Valley Caged Stack ★ | `1033.2, 1053.8` | 2530 | `solo` / `wafer_caged` | `semi` / `none` / `random` | LEY-3, SPUR-HT | 173.1° | Semi-intact stratified wafer column clamped in dark cheek-piers amidst Airuna's southern farm-steadings; inert day-to-day yet venerated with sun-flower offerings. |
| `mg_ai_sw_mouth` | Airuna SW Valley-Mouth Helices | `1025.5, 1053.0` | 2376 | `twins` / `helical_shell` | `semi` / `cyan` / `random` | LEY-2 | 242.2° | Semi-intact spiraling ribbon twins flanking the warm valley throat southwest of the capital, sighting straight onto Eidolon (Arckibuz d=3) 26 km down-slope. |
| `mg_ai_tumak` | Tumak Tomb-Cliff Idol ★ | `1030.0, 1028.0` | 3008 | `solo` / `cycladic_idol` | `semi` / `amber` / `random` | SPUR-HT | 173.9° | Semi-intact faceted head-and-bust monolith perched directly above Tumak's sandstone chamber tombs (+3,000 m); watched by Ausari seers during storm omens. |
| `mg_ai_furtxa` | Furtxa Iron-Crest Spindle ★ | `1038.5, 1024.0` | 3652 | `solo` / `star_spindle` | `intact` / `cyan` / `random` | SPUR-HT | 113.5° | Razor-finned 6-blade bronze biconical spindle above Furtxa's high bloomeries (iron 180/255); wind-bloom smiths swear slag separates cleaner when its cyan core brightens. |
| `mg_ht_meri_crest` | High Crest Meri Lightning Spire ★ | `1050.0, 1029.0` | 4240 | `solo` / `circuit_spire` | `intact` / `cyan` / `random` | SPUR-HT | 225.3° | Crown node of the Hill Talei plateau at +4,240 m; attracts sheet lightning during Meri storms, feeding the plateau spur web toward Airuna & Samarfera. |
| `mg_ht_estunerrina` | Estunerrina High-Pasture Stone Ring ★ | `1050.0, 1005.0` | 3302 | `circle` / `crown_halo` | `semi` / `cyan` / `lunar (thirteen)` | SPUR-HT | 180.0° | Five-stone lunar circle on the grassy crest puna (+3,302 m) along the summer drove track; herdsmen drive flocks around its perimeter before shearing. |
| `mg_ht_mid_flute` | Mid-Plateau Scallop-Flute Column | `1058.0, 1041.0` | 3617 | `solo` / `helical_flute` | `semi` / `none` / `random` | SPUR-HT | 257.4° | Serrated twisted stone pillar (+3,616 m) marking the central ridge watershed between Airuna's valley and Uintarfera. |
| `mg_ht_lee_totem` | Uintarfera Winter-Fair Stack | `1080.0, 1052.0` | 2651 | `solo` / `poem_stack` | `semi` / `amber` / `random` | SPUR-HT | 7.3° | Interlocking notched stone blocks beside the winter sheep-fair plains (+2,650 m lee valley); amber glow warms its peepholes during deep frosts. |
| `mg_ht_south_edge` | South Upland Brink Reliquary | `1066.0, 1053.0` | 2792 | `solo` / `reliquary_lantern` | `ruined` / `cyan` / `random` | SPUR-HT | 156.1° | Fractured blued-iron lantern housing on the southern lip (+2,792 m) gazing straight down into Esper and the Bowl sabkhas. |
| `mg_ht_central_cubes` | High Puna Labyrinth Triplets | `1066.0, 1017.0` | 3912 | `triplets` / `labyrinth_cubes` | `ruined` / `none` / `random` | SPUR-HT | 233.1° | Three shattered cube-towers scattered across the +3,911 m high puna barrens; shepherding families build txabola shelters against their leeward bases. |
| `mg_ht_puna_organ` | Upper Drove Organ Crag | `1074.0, 1005.0` | 4115 | `solo` / `organ_pipes` | `semi` / `cyan` / `random` | SPUR-HT | 49.9° | Bundled basalt pipes humming low chords in upland gales at +4,114 m along the drove road east toward Samarfera. |
| `mg_ht_samarfera_arch` | Samarfera Summer-Fair Twin Arches ★ | `1093.0, 989.0` | 3367 | `twins` / `crown_halo` | `semi` / `cyan` / `random` | LEY-1, SPUR-HT | 3.3° | Twin mossy bronze-halo arches bordering Samarfera's summer market meadow (+3,350 m); critical relay coupling Airuna's plateau sub-grid directly into LEY-1. |
| `mg_ht_samarfera_tomb` | Samarfera Tomb-Cliff Chevron | `1083.0, 999.0` | 3479 | `solo` / `gouged_chevron` | `ruined` / `none` / `random` | — | 45.0° | Fallen pale-ribbed chevron monolith beside the summer fair's sandstone necropolis. |
| `mg_ht_north_kerf` | North Crest Tartan-Kerf Stele | `1090.0, 969.0` | 3657 | `solo` / `kerf_grid` | `semi` / `amber` / `random` | SPUR-HT | 8.0° | Deeply saw-grid incised pillar on the northern iron-smuggling ridge (+3,656 m) midway toward Qoripata. |
| `mg_ht_nurzkeita` | Nurzkeita Pass Sentinel | `1084.0, 956.0` | 3081 | `solo` / `spomenik_fin` | `semi` / `cyan` / `random` | SPUR-HT | 19.4° | Cruciform-fin watch-stone standing over the northern toll market where Ausari iron leaves toward Talia and mule strings slip north to Guari. |
| `mg_ht_east_steppe` | East Lee Wind-Cutout | `1106.0, 981.0` | 3542 | `solo` / `wafer_caged` | `ruined` / `none` / `random` | — | 238.4° | Inert louvred monolith on the dry lee bench (+3,542 m) overlooking the eastern scrub drop. |
| `mg_ht_ne_dolmen` | NE Escarpment Totem | `1114.0, 969.0` | 3167 | `solo` / `spomenik_fin` | `ruined` / `none` / `random` | — | 341.2° | Toppled winged stone watching the northeast break above the lowland pastures (+3,167 m). |
| `mg_w_apu_desert` | Trackless NE Puna-Desert Spindle *(wilderness)* | `1168.0, 765.0` | 3239 | `solo` / `star_spindle` | `semi` / `cyan` / `random` | SPUR-NE, LEY-1 | 295.1° | Isolated bronze star-spindle on the +3,239 m wind-scoured eastern puna edge, 150 km from Guari; acts as a remote desert compass landmark feeding LEY-1 via a lateral spur to Apu's Pasture. |

### MR-1 — Catch, Bowl & Stalker Range (12 nodes)

| ID | Name | `px` | Elev (m) | Formation / Sil | State / Glow / Cycle | Leys | Az° | Notes |
|---|---|---|---:|---|---|---|---:|---|
| `mg_ruinsgate_overlook` | Ruinsgate Highway Overlook | `972.0, 1184.0` | 850 | `solo` / `labyrinth_cubes` | `ruined` / `amber` / `random` | LEY-2 | 201.2° | Three fractured labyrinth-relief cubes stacked above Ruinsgate (Arckibuz d=2) along the ruined Trans-Bowl Highway; erratic amber static marks where LEY-2 severed. |
| `mg_godsgate_crest` | Godsgate (Bab al-Hawa) Helical Twins | `1027.0, 1255.0` | 3672 | `twins` / `helical_shell` | `semi` / `amber` / `random` | LEY-1 | 183.9° | Twisting double-ribbon cylinders glowing warm amber from their helical interior void above the pass wind-gap; Geomancer needles swing wildly toward them before katabatic gales. |
| `mg_mantis_headland` | Mantis Fresh-Lake Crown Arch | `1116.0, 1166.0` | -849 | `solo` / `crown_halo` | `intact` / `none` / `random` | LEY-3 | 133.7° | Vines & moss drape two bronze-ribbed twin piers cradling a huge slotted bronze halo; its circular sight-bore aligns 135 deg SE over Mirror Tarn toward Hub 01. |
| `mg_solta_sabkha` | Solta Sabkha Caged Wafer-Pillar | `1166.0, 1147.0` | -1167 | `solo` / `wafer_caged` | `ruined` / `cyan` / `random` | LEY-3 | 158.6° | Notched capacitor wafer-stack clamped between two dark flanking piers jutting out of Solta's white salt crust; 1-in-3 nights its cracked plates pulse dim cyan across the brine mirror. |
| `mg_stair_gap` | Stair Interior-Hills Reliquary | `1107.0, 1440.0` | 1813 | `solo` / `reliquary_lantern` | `semi` / `amber` / `random` | SPUR-CE | 82.5° | Blued-iron housing with bowed awning eave, roof needle-finial, and riveted bronze disc bosses. Exposed amber static scrambles Stalker harpoon targeting within ~40 m. |
| `mg_twins_sinter` | Twins Brimstone-Tarn Grid Triplets | `1031.0, 1473.0` | 4418 | `triplets` / `kerf_grid` | `ruined` / `amber` / `random` | LEY-1 | 193.7° | Three rust-patinated rough monoliths deeply saw-cut by glowing orthogonal kerf trenches on the sulfur maar bench; leak ground voltage into volcanic fumaroles during LEY-1 peaks. |
| `mg_mirror_tarn` | SE Outer Wall Star-Spindle | `1208.0, 1254.0` | 4380 | `solo` / `star_spindle` | `intact` / `cyan` / `random` | LEY-3 | 138.7° | Radial 6-fin tapered bronze biconical spindle balanced on razor-thin root tips beside a +3,900 m glacial tarn along LEY-3; brightens in cyan waves moments before Hub 01 wakes Stalkers. |
| `mg_w_godstep_mesa` | Godstep Badlands Lone Idol *(wilderness)* | `940.0, 1125.0` | 2536 | `solo` / `cycladic_idol` | `semi` / `amber` / `random` | SPUR-GS, LEY-2 | 151.5° | Standing alone on empty +2,536 m savanna-rim mesas between Iziz & Ruinsgate; guides lost prospectors and bleeds amber telluric static from LEY-2 across Godstep Valley. |
| `mg_w_mid_bowl_erg` | Central-Bowl Erg Helical Needle *(wilderness)* | `1148.0, 1108.0` | -725 | `solo` / `helical_flute` | `intact` / `cyan` / `random` | SPUR-BW, LEY-3 | 155.2° | Intact fluted column rising cleanly out of empty dunes (-725 m) far north of the Mantis-Solta salt road; visible 25 km across the heat haze and spurred into Solta on LEY-3. |
| `mg_w_catch_west` | West-Catch Deserted Chevron *(wilderness)* | `1012.0, 1380.0` | 1673 | `solo` / `gouged_chevron` | `ruined` / `amber` / `random` | LEY-1 | 168.5° | Solitary +1,673 m bench monolith in trackless western scree midway down the 436 km gap between Godsgate and Twins; sits directly on the main LEY-1 chord. |
| `mg_w_catch_erg` | Deep-Catch Sand-Sea Fork Pylon *(wilderness)* | `1130.0, 1400.0` | 795 | `solo` / `tuning_fork` | `semi` / `cyan` / `random` | SPUR-CE, LEY-3 | 28.1° | Middle-of-nowhere landmark (+794 m) deep in the Stalker-hunted eastern Catch dunes; spurs Mirror-Scarp Tarn (LEY-3) into Stair Gap and warns caravans before Stalker ambushes. |
| `mg_w_stalker_divide` | Bleak Stalker-Divide Grid-Stele *(wilderness)* | `1382.0, 1220.0` | 4591 | `solo` / `kerf_grid` | `intact` / `cyan` / `random` | SPUR-SK, LEY-3 | 191.4° | Uncaptured +4,591 m glacial pass stele 380 km northeast of Hub 01; Ranger patrols note its orthogonal kerfs glow brightly whenever a LEY-3 surge enters the Stalker peaks. |

### MR-2 — Xanadu, East Rift & Oidong (9 nodes)

| ID | Name | `px` | Elev (m) | Formation / Sil | State / Glow / Cycle | Leys | Az° | Notes |
|---|---|---|---:|---|---|---|---:|---|
| `mg_gret_ail` | Gret-Ail Caldera Halo Arch (Nexus) ★ | `846.1, 1509.0` | -575 | `solo` / `crown_halo` | `intact` / `cyan` / `lunar (thirteen)` | LEY-2, LEY-4 | 222.0° | Tarnished bronze/verdigris double halo over mossy twin piers at the crossing of LEY-2 and LEY-4; venerated by Azure Dream monks as an axle-shard of the Broken Wheel. |
| `mg_pher_headland` | Pher North-Cove Beacons | `839.5, 1491.0` | -597 | `twins` / `flared_beacon` | `semi` / `none` / `random` | LEY-2 | 159.9° | Basalt promontory twins sheltering Pher's north-shore market cove; merchants use the cleft bearing straight south onto Gret-Ail as a night fog lead. |
| `mg_opal_sill` | Opal Valley Spillway Totem ★ | `1016.0, 1654.0` | 1220 | `solo` / `poem_stack` | `intact` / `cyan` / `random` | LEY-1 | 345.5° | Pale carved stone dovetailed stack pierced by geometric cyan-glowing keyholes above the Iridescent Order's cliff sill; southern terminal of LEY-1 perturbing Kirstabal Deviser crystal benches. |
| `mg_strongbow_brink` | Strongbow Abyss Scarp Fin | `996.0, 1598.0` | 86 | `solo` / `spomenik_fin` | `ruined` / `cyan` / `random` | LEY-1, LEY-4 | 256.2° | Cliff-lip monolith 3,060 m above Gihon & Lower Xanadu; Xanadui engineers tap its intermittent cyan induction to steady Strongbow girder cliff-lift relays. |
| `mg_oidong_spur` | Oidong Mirror-Lake Circuit Spire ★ | `1136.0, 1620.0` | 4042 | `solo` / `circuit_spire` | `intact` / `cyan` / `random` | LEY-4 | 93.0° | Precision planar-blade spire with concentric target rings cordoned by History Monk iron seals near Mirror Lake; tracked via mini-Procrastinator cylinders calibrated to Longsong's Great Wheel. |
| `mg_singing_gjar` | Singing Gjar Tuning Forks | `1572.0, 1643.0` | 3684 | `twins` / `tuning_fork` | `semi` / `cyan` / `random` | LEY-3, LEY-4 | 273.0° | Split-blade acoustic alloy pylons bridging LEY-3 and LEY-4 on the quartz tectonic fissure; emit audible standing harmonics in sympathy with High Rift wind. |
| `mg_w_godshearth` | Godshearth Caldera Reliquary *(wilderness)* | `839.0, 1398.0` | 3625 | `solo` / `reliquary_lantern` | `semi` / `amber` / `random` | SPUR-GH, LEY-2 | 179.7° | Lonely metal-clad lantern housing beside steaming +3,625 m caldera vents 130 km north of Thalaba; Rare Devisers use it as their fixed benchmark on LEY-2. |
| `mg_w_oidong_east` | East-Oidong Glacial Steppe Stack *(wilderness)* | `1266.0, 1640.0` | 2445 | `solo` / `poem_stack` | `semi` / `cyan` / `random` | LEY-4 | 91.7° | Wilderness waystone (+2,444 m) standing in empty steppe east of Longsong; relays LEY-4 harmonics across the uninhabited divide toward High Rift. |
| `mg_w_highrift_gap` | High-Rift Wastes Helical Shell *(wilderness)* | `1435.0, 1645.0` | 3018 | `solo` / `helical_shell` | `intact` / `cyan` / `random` | LEY-4 | 89.2° | Intact glowing helix standing on an empty +3,018 m High Rift shelf; sole skyline marker in a 580 km stretch linking Oidong directly to Singing Gjar. |

### MR-3 — Central Rift & Lizardmen (7 nodes)

| ID | Name | `px` | Elev (m) | Formation / Sil | State / Glow / Cycle | Leys | Az° | Notes |
|---|---|---|---:|---|---|---|---:|---|
| `mg_basilisk_spit` | Basilisk Terminal-Sea Relief Core | `775.0, 1590.0` | -2600 | `solo` / `labyrinth_cubes` | `buried` / `amber` / `random` | LEY-2 | 41.3° | Dark basalt pillar carved in chaotic L-shaped interlocks half-sunk in salt crust along the dense 2.21 atm terminal sea; warded and shunned by Lizardman Interpreters. |
| `mg_caiman_reliquary` | Caiman Sea-Head Reliquary Core | `506.0, 1431.0` | -2311 | `solo` / `labyrinth_cubes` | `buried` / `amber` / `random` | LEY-5 | 315.7° | Half-sunk cyclopean core beside Caiman's Third Reliquary at the Western Rift Sea head; whenever Dalab energizes Station-6 or the Chimes Megaliths up-gorge, Caiman's Interpreters feel the linear-time surge along LEY-5 and dispatch Bulwark/Raptor war-camps to crush any Dalab push east of Chimes. |
| `mg_pile_crag` | The Pile (Loj Nahn) Caged Twins | `718.0, 1567.0` | -276 | `twins` / `wafer_caged` | `semi` / `cyan` / `random` | LEY-4, LEY-5 | 280.3° | Junction of LEY-4 and LEY-5 above Iguana and the sealed Tungang upper levels inside The Pile; maintains trickle power along the deep Cthonos-to-Tubes bore. |
| `mg_tuatara_mesa` | Tuatara Volcanic Idol | `816.0, 1550.0` | -1790 | `solo` / `cycladic_idol` | `ruined` / `none` / `random` | — | 226.3° | Weathered geometric Cycladic-plane face monolith gazing over the Marches savanna escarpment; inert boundary sentinel from an unknown pre-Cataclysm wave. |
| `mg_gila_spit` | Gila Salt-Lake Helical Flute | `652.0, 1486.0` | -1625 | `solo` / `helical_flute` | `ruined` / `cyan` / `random` | LEY-5 | 140.8° | Serrated scallop-fluted twisted column on an evaporite peninsula opposite Gila's West Reliquary; faint cyan sputters coincide with Cthonos tunnel seismic rumblings. |
| `mg_w_rift_bench` | Mid-Rift Barren Rim Fin *(wilderness)* | `704.0, 1510.0` | 221 | `solo` / `spomenik_fin` | `ruined` / `cyan` / `random` | SPUR-RB, LEY-5 | 166.2° | Wind-stripped basalt fin on the uninhabited +220 m Rift-Rim shelf north of The Pile; spurs LEY-5 seismic telemetry down toward Gila & Cthonos. |
| `mg_w_rift_south` | South-Rift Salt Waste Pillar *(wilderness)* | `676.0, 1590.0` | -1639 | `solo` / `labyrinth_cubes` | `semi` / `amber` / `random` | SPUR-RS, LEY-4 | 61.3° | Lone dark relief-column in the -1,639 m southern evaporite badlands; shunned by Lizardman foragers yet softly spurs telluric current into The Pile. |

### MR-4 — West Rift, Firebliss & Kimr Labyrinth (10 nodes)

| ID | Name | `px` | Elev (m) | Formation / Sil | State / Glow / Cycle | Leys | Az° | Notes |
|---|---|---|---:|---|---|---|---:|---|
| `mg_ledge_brink` | Ledge Cataract Rim Pylon | `436.5, 1330.5` | 1244 | `solo` / `tuning_fork` | `intact` / `cyan` / `random` | LEY-5 | 153.1° | 1.35x-scale twin-blade tuning pylon crowning the 1.4 km waterfall cliff over the Great Lake; its LEY-5 current couples to Loj Fower's cliff-lift relays. |
| `mg_chimes_pinnacle` | Chimes Gorge Reliquary Twins (Flashpoint) | `467.5, 1391.5` | 243 | `twins` / `reliquary_lantern` | `semi` / `amber` / `random` | LEY-5 | 152.3° | Needle-finial blued-iron housings directly over Chimes Excavation. Their amber LEY-5 surges periodically cycle Station-6 biogel locks & the Tungangs' eastern Cthonos bulkhead, sparking Dalab-Lizardman clashes. |
| `mg_blakhed_overlook` | Blakhed Stairhead Stack | `441.5, 1399.5` | 3633 | `solo` / `poem_stack` | `ruined` / `none` / `random` | — | 72.9° | Caravan truce-cairn marking the Great Caravan rim descent into Chimes gorge; Fellgang drovers hang brass clappers inside its interlocking stone keyholes. |
| `mg_copper_glacier` | Copper Glacier Pass Organ Pipes | `352.0, 1262.0` | 2540 | `triplets` / `organ_pipes` | `semi` / `none` / `random` | — | 129.0° | Three rime-encrusted stone pipes in the high glaciated pass guarded by Fellgang pass-keepers. |
| `mg_kimr_hall` | Hall of Heroes Giant Idol ★ | `376.5, 1473.5` | 1113 | `solo` / `cycladic_idol` | `intact` / `amber` / `random` | LEY-4 | 101.2° | 1.45x-scale amber-veined faceted ancestor-visage overlooking Kimr's sacred funeral causeway; untouched under the iron taboo and chanted into the Tellings. |
| `mg_paddocks_plinth` | Paddocks Graben Lake Grid-Stele | `251.0, 1483.0` | 1973 | `solo` / `kerf_grid` | `ruined` / `none` / `random` | LEY-4 | 85.7° | Deeply saw-scored stone stele at the western anchor of LEY-4 above K3 Tawn Padyg's megafauna graben corridors. |
| `mg_w_mid_fells` | Mid-Fells Lonely Halo Arch *(wilderness)* | `526.0, 1400.0` | 3477 | `solo` / `crown_halo` | `ruined` / `amber` / `random` | SPUR-MF, LEY-5 | 278.3° | Broken bronze-halo arch standing alone on +3,476 m Fellgang moorland directly above the subterranean Tungang Hearth Hold; feeds amber interference to Chimes. |
| `mg_w_firebliss` | Firebliss Waste Star-Spindle *(wilderness)* | `230.0, 1350.0` | 4290 | `solo` / `star_spindle` | `semi` / `amber` / `random` | SPUR-FB, LEY-4 | 171.0° | Far-west +4,290 m volcanic-waste spindle beyond the Copper Glacier passes; southernmost wilderness outlier feeding LEY-4 at Paddocks Plinth. |
| `mg_w_deep_labyrinth` | Deep Labyrinth Chaos Caged Pillar *(wilderness)* | `225.0, 1525.0` | 1933 | `solo` / `wafer_caged` | `semi` / `cyan` / `random` | SPUR-DL, LEY-4 | 31.8° | Uninhabited +1,932 m chaos-basin monument SW of K3 Tawn Padyg; Kimr megafauna drovers avoid letting mammoth-herds graze near its humming wafers. |
| `mg_w_south_chaos` | South Chaos Amphitheatre Chevron *(wilderness)* | `300.0, 1525.0` | 1686 | `solo` / `gouged_chevron` | `ruined` / `none` / `random` | SPUR-SC, LEY-4 | 56.1° | Shattered pale-chevron column (+1,686 m) overlooking empty southern chaos buttes below K2 Tawn Shwfl; spurs into the Hall of Heroes on LEY-4. |

## 4. Wayside Eye-Stones (14 Total)

| ID | Name | MR | `px` | Elev (m) | Ley | Glow | Az° | Note |
|---|---|---|---|---:|---|---|---:|---|
| `es_tiguantin_pass` | Tiguantin Pass Eye-Stone | `MR-0` | `1095.0, 890.0` | 2800 | `LEY-1` | `cyan` | 176.1° | Guari-to-Viejo cloud-forest saddle wayside marker; hikers hang wool ribbons below the carved eye-boss. |
| `es_nurzkeita_gate` | Nurzkeita Gate Eye-Stone | `MR-0` | `1084.0, 954.0` | 2532 | `LEY-1` | `none` | 190.7° | Marks the Talia-to-Airuna iron road threshold where Ausari drove-trails split off. |
| `es_samarfera_drove` | Samarfera Drove-Road Eye-Stone | `MR-0` | `1094.0, 990.0` | 3350 | `LEY-1` | `cyan` | 194.2° | Stands beside the summer-fair sheep pens; glows faintly during autumn return. |
| `es_eidolon_causeway` | Trans-Bowl Causeway Eye-Stone | `MR-1` | `994.0, 1122.0` | 129 | `LEY-2` | `amber` | 199.5° | Embedded straight into the cracked Trans-Bowl pavement midway between Eidolon d=3 and Ruinsgate d=2. |
| `es_kolli_fan` | Kolli Snowmelt Eye-Stone | `MR-1` | `1058.0, 1367.0` | 1446 | `LEY-1` | `none` | 166.8° | Half-sandblasted eye-glyph at the edge of Getmastarz's reed well. |
| `es_lasso_ford` | Lasso Geomancer Eye-Stone | `MR-1` | `1083.0, 1474.0` | 1509 | `LEY-1` | `cyan` | 271.1° | Geomancer trailside parties calibrate brass ley-compasses on its concentric pupil before crossing Twins. |
| `es_stalker_cairn` | Rangers' Last Eye-Cairn | `MR-1` | `1278.0, 1332.0` | 8232 | `LEY-3` | `cyan` | 139.4° | Unmarked scree boulder on the Stalker Range ridge; pulses pale teal whenever Hub 01 cycles along LEY-3. |
| `es_thalaba_spillway` | Thalaba Spillway Eye-Stone | `MR-2` | `841.0, 1474.0` | 678 | `LEY-2` | `none` | 171.7° | Roadside stone between Thalaba and Pher's North-Shore market cove. |
| `es_opalford_bridge` | Opal-Phord Bridge Eye-Stone | `MR-2` | `969.0, 1634.0` | -13 | `LEY-1` | `cyan` | 113.1° | Guides Rare Deviser river traffic up toward Opal Sill's spillover. |
| `es_longsong_steps` | Oidong Stair Eye-Stone | `MR-2` | `1202.0, 1621.0` | 2098 | `LEY-4` | `cyan` | 270.9° | Registered in the History Monks' archive; serves as a calibration benchmark for Longsong's Procrastinator Wheel. |
| `es_gila_rim_overlook` | High-Rim Gila Escarpment Eye-Stone | `MR-3` | `671.0, 1452.0` | 2808 | `SPUR-RB / LEY-5` | `cyan` | 150.4° | Perched on the +2,807 m northern rim bench high above Gila & Skink along the Annual Great Caravan road. |
| `es_fowler_rim` | Fowler-Bench Caravan Eye-Stone | `MR-4` | `572.0, 1421.0` | 3827 | `SPUR-MF / LEY-5` | `amber` | 294.5° | Great Caravan high-rim trail milestone (+3,827 m) linking West Watch Fort to the Fellgang Fowler toll & Blakhed. |
| `es_nulab_quay` | Nulab Quay Eye-Stone | `MR-4` | `445.0, 1362.0` | 323 | `LEY-5` | `cyan` | 142.7° | Waystone at the lake-shore head of the gorge path toward Chimes Excavation. |
| `es_leig_geid_neck` | Leig Geid Lookout Eye-Stone | `MR-4` | `318.0, 1466.0` | 1530 | `LEY-4` | `none` | 97.3° | Lichen-covered Kimr boundary eye-marker at K1's gate-lake dike. |

## 5. Lateral Ley Spurs (28 Total)

| # | Label | Colour | Endpoint A (`px`) | Endpoint B (`px`) |
|---:|---|---|---|---|
| 1 | Airuna Capital -> Tumak Plateau Spur | `cyan` | `1032.0, 1046.8` | `1030.0, 1028.0` |
| 2 | Tumak -> Furtxa Bloomery Spur | `cyan` | `1030.0, 1028.0` | `1038.5, 1024.0` |
| 3 | Furtxa -> High Crest Meri Spine | `cyan` | `1038.5, 1024.0` | `1050.0, 1029.0` |
| 4 | Meri Crest -> Estunerrina Ring | `cyan` | `1050.0, 1029.0` | `1050.0, 1005.0` |
| 5 | Estunerrina -> Upper Drove Organ | `cyan` | `1050.0, 1005.0` | `1074.0, 1005.0` |
| 6 | Upper Drove -> Samarfera LEY-1 Join | `cyan` | `1074.0, 1005.0` | `1093.0, 989.0` |
| 7 | Samarfera -> North Crest Kerf | `amber` | `1093.0, 989.0` | `1090.0, 969.0` |
| 8 | North Crest -> Nurzkeita Pass | `amber` | `1090.0, 969.0` | `1084.0, 956.0` |
| 9 | Nurzkeita -> Qoripata LEY-1 | `cyan` | `1084.0, 956.0` | `1097.0, 919.0` |
| 10 | Meri Crest -> Mid-Plateau Flute | `cyan` | `1050.0, 1029.0` | `1058.0, 1041.0` |
| 11 | Mid-Plateau -> Uintarfera Lee | `amber` | `1058.0, 1041.0` | `1080.0, 1052.0` |
| 12 | Uintarfera -> South Brink Reliquary | `amber` | `1080.0, 1052.0` | `1066.0, 1053.0` |
| 13 | Airuna Forge-Blades -> Mid-Plateau | `amber` | `1035.8, 1050.6` | `1058.0, 1041.0` |
| 14 | Airuna West Ring -> Tumak | `cyan` | `1028.4, 1048.4` | `1030.0, 1028.0` |
| 15 | SPUR-NE: NE Puna-Desert -> LEY-1 | `cyan` | `1168.0, 765.0` | `1119.0, 742.0` |
| 16 | SPUR-GS: Godstep Badlands -> LEY-2 | `amber` | `940.0, 1125.0` | `972.0, 1184.0` |
| 17 | SPUR-BW: Mid-Bowl Erg -> LEY-3 | `cyan` | `1148.0, 1108.0` | `1166.0, 1147.0` |
| 18 | SPUR-CE: Deep-Catch Erg -> Stair | `amber` | `1130.0, 1400.0` | `1107.0, 1440.0` |
| 19 | SPUR-CE: Deep-Catch Erg -> LEY-3 | `cyan` | `1130.0, 1400.0` | `1208.0, 1254.0` |
| 20 | SPUR-SK: Stalker Divide -> LEY-3 | `cyan` | `1382.0, 1220.0` | `1208.0, 1254.0` |
| 21 | SPUR-GH: Godshearth Caldera -> LEY-2 | `amber` | `839.0, 1398.0` | `839.5, 1491.0` |
| 22 | SPUR-RB: Mid-Rift Bench -> LEY-4/5 | `cyan` | `704.0, 1510.0` | `718.0, 1567.0` |
| 23 | SPUR-RS: South-Rift Salt Waste -> LEY-4 | `amber` | `676.0, 1590.0` | `718.0, 1567.0` |
| 24 | SPUR-MF: Mid-Fells Hearth -> LEY-5 | `amber` | `526.0, 1400.0` | `467.5, 1391.5` |
| 25 | SPUR-FB: Firebliss Waste -> LEY-4 | `amber` | `230.0, 1350.0` | `251.0, 1483.0` |
| 26 | SPUR-DL: Deep Labyrinth -> LEY-4 | `cyan` | `225.0, 1525.0` | `251.0, 1483.0` |
| 27 | SPUR-SC: South Chaos -> LEY-4 | `amber` | `300.0, 1525.0` | `376.5, 1473.5` |
| 28 | SPUR-SK: Stalker Divide -> Hub 01 AI | `cyan` | `1382.0, 1220.0` | `1344.0, 1409.0` |
