# Xanadu sphere: guild and merchant fits, props and workstations (scope, 2026-12-07)

The scope for the guilds, merchant houses, state offices and crafts of the Xanadu Sultanate and its towns (Xanadu, Qiblai,
Gihon, Lightwall, Strongbow, Strongwall, Erehwon, Theodiga, Thalaba, Phēr, Kirstabal, Opal Ford, the lake towns). It proposes
only what does not exist yet. The inventory it was checked against is in section 6.

## 1. Who needs dressing (lore and sim)

| Body | Where (headcount) | Source |
|---|---|---|
| Goldsmiths' Guild, "the richest house in the valley" | Erehwon `er.goldsmiths` (300), Qiblai `qb.goldsmiths` (120), Gihon's goldsmiths' and lapidaries' row | `LORE.md` (Guilds), `core/region/data/xan-tune.js`, `settlements/gihon/PLAN.md` |
| Spicers' Guild | Xanadu (`87-xa-spicer.js`), Qiblai; Saphran's saffron | `settlements/xanadu/API.md`, `settlements/xanadu-lake/README.md` |
| Alchemists' Guild | Xanadu (`79-xa-guild.js`) | `settlements/xanadu/DESIGN.md` |
| Masons' Guild | Xanadu, Qiblai | `kits/qiblai/PLAN.md` |
| Weavers and dyers (silk to brocade), silk growers | Erehwon `er.weavers` (200), Daiyar, Wibhar, Malbari, Strongbow terraces | `xan-tune.js` chain `weave`, `xanadu-lake/README.md` |
| Prayer-wheel works | Qiblai `qb.wheels` | `xan-tune.js` chain `wheel` |
| Lacquerers | lacquer sap to lacquerware | trade goods in `xan-tune.js` |
| Cacao, tea and latex houses | Phēr's cacao house, Kirstabal's tea factory and fermentaries, the White Lily's latex house | `settlements/pher/PLAN.md`, `settlements/kirstabal/PLAN.md` |
| Salvagers' Guild | Theodiga breakers' floor `th.salvage` (400), Strongbow hull cutters, glass pullers, licence keepers | `settlements/strongbow/CENSUS.md` |
| Merchants' Guild, money changers, brokers | Strongbow (40 guild, 30 changers), Phēr's fair (about 1,100 brokers and warehousemen) | `strongbow/CENSUS.md`, `pher/PLAN.md` |
| Sultan's factors, toll and customs | Opal Ford toll house, Strongbow lift toll, Lightwall Stair Foot factor's house, Opal Valley landing | `opal-ford/PLAN.md`, `lightwall/PLAN.md`, `xanadu-works/README.md` |
| Strongwall assay house (ore to bullion) | Strongwall `sw.assay` | `xan-tune.js` |
| Golden Tears | head house in Gihon (160), Strongwall court (40), Erehwon factor (30), the rift-gold camp (120) | `LORE.md`, `xan-tune.js` `T.tears` |
| Rare Devisers | Theodiga guild house (80), Thalaba (40), Erehwon factor (15), the Godshearth expedition (150) | `xan-tune.js` `T.devisers` |
| Brotherhood of the Two Horns | Strongbow gate guild house (300), six factor houses | `xan-tune.js` `T.horns` |
| Caravanserai keepers and grooms | `ks.serai`, `gh.serai` | `xan-tune.js` |

## 2. Fits (character tiers)

Today every guild wears the one `guild` tier ("Guildmaster & Bazaar Factor (Goldsmith, Spicer & Alchemist)") in
`core/charactermodels/data/peoples.json` (people `xanadu`), holding the borrowed `strongbow_porter_yoke`. Each house has one tier.
Proposed tiers, each as an M and an F fit, built Godot-native (`godot/tools/godot_native_garments/`, the 1K PBR rules in the
`character-modeling` skill) and added to `peoples.json` (both twins where the HTML side draws them). The Sultanate's base:
Tibetan-layered chuba and robes, Persian and Turkish court detail, saffron and maroon, the eight-spoked wheel. Every guild
mark is a motif or a colour, never lettering (`lore/tongues-of-krator.html` for any script).

| Tier id | Who | Guild mark and key pieces |
|---|---|---|
| `guild_goldsmith` (replaces the shared tier's goldsmith) | master and journeyman goldsmith | leather apron over a short brocade chuba, sleeve guards, a gold-thread wheel on the cap; journeyman without the brocade |
| `guild_spicer` | spice merchant and grinder | saffron-dyed sash, a sleeveless over-robe, a muslin face cloth when grinding; a pomander chain |
| `guild_alchemist` | Alchemists' Guild | a long scorched-hem robe, leather gauntlets, smoked-glass goggles on a band, a reagent bandolier |
| `guild_mason` | Masons' Guild | a felted skull cap, a quilted short coat, a hide kneeling apron; a plumb-line badge |
| `craft_weaver_dyer` | weaver and dyer (both sexes; the dyer with stained forearms) | rolled sleeves, an indigo or madder-stained apron, a head wrap |
| `craft_silk_grower` | Malbari and Strongbow terrace silk growers | a wide-brimmed straw hat, a light wrap coat, a mulberry-leaf basket strap |
| `craft_wheelwright_qiblai` | Qiblai prayer-wheel maker | a copper-smith's leather apron, gilt-dusted cuffs, the Prismarchy spoke colour on the sash |
| `craft_lacquerer` | lacquerer | a long cotton smock (lacquer burns), a cloth mask, sleeve covers |
| `craft_cacao_tea_hand` | Phēr cacao pressers, Kirstabal tea and fermentary hands | a short cotton tunic, a palm-leaf hat, a tea-picking basket or a cacao sack harness |
| `salvager_xanadui` | Salvagers' Guild hull cutter and glass puller | a heavy leather coat, an iron-studded cutting apron, goggles, a licence tag on a chain |
| `merchant_guild` | Strongbow Merchants' Guild merchant | a fur-trimmed long coat, a stiff kavuk, a key and seal chain at the belt |
| `money_changer` | money changer and fair broker | a sleeveless robe over a plain shirt, a coin pouch belt, ear-pen and ink case |
| `warehouseman` | Phēr's warehousemen and porters (beside the existing porter) | a padded shoulder cape, a rope sling and a tally board on a cord |
| `sultan_factor` | the Sultan's factor at a toll or landing | a maroon official robe, a brass badge of the Fifth, a short sword |
| `toll_officer` | customs and toll officer (Opal Ford, Strongbow lift) | a saffron tabard over a mail shirt, a staff of office |
| `assayer_strongwall` | Strongwall assayer and smelter | an asbestos-felt apron, tongs on the belt, a soot-darkened hood |
| `tears_clerk`, `tears_escort` | Golden Tears counting-room clerk; caravan escort (beside the prospector) | the clerk in a plain dark robe with the house's gold tear badge; the escort in a lamellar vest with the badge |
| `deviser_licence_keeper` | Rare Devisers' licence keeper and factor | a scholar's robe with an artifact-tag sash; brass licence plaques at the belt |
| `twohorns_factor` | Two Horns factor (beside the drover) | a felted traveling coat, the two-horn clasp, a tally-stick case |
| `serai_keeper` | caravanserai keeper and groom | a host's long vest, a key ring; the groom in boots and a feed apron |

That is 20 tiers, about 40 fits. The `guild` tier stays as the guildmaster (the rich head of any guild), and its hold
changes from the porter's yoke to a ledger or a seal (section 3).

## 3. Hand props

Built the way the existing culture prop sets are (`core/charactermodels/tools/build_*_props.py` or a Godot-native
`*_props_native.py`), each registered in `props.json` or `godot_native_props.json` and bound in both `activities.json` twins.
Proposed prefix `xg_` (Xanadu guilds), about 30 props:

- **Goldsmith:** `xg_chasing_hammer`, `xg_burnisher`, `xg_gold_leaf_book`, `xg_mouth_blowpipe`, `xg_ring_mandrel`.
- **Spicer:** `xg_spice_scoop`, `xg_saffron_casket`, `xg_spice_balance`, `xg_mortar_pestle` (two-hand, `support`).
- **Alchemist:** `xg_alembic_flask`, `xg_crucible_tongs`, `xg_reagent_vial`.
- **Mason:** `xg_mason_mallet`, `xg_bolster_chisel`, `xg_plumb_bob`.
- **Weaver and dyer:** `xg_dye_stick`, `xg_silk_skein`, `xg_brocade_shuttle` (WEAVE today uses a generic shuttle).
- **Lacquerer, cacao and tea, wheelwright:** `xg_lacquer_brush`, `xg_cacao_paddle`, `xg_tea_picking_basket`,
  `xg_repousse_punch`.
- **Money and office:** `xg_qud_purse`, `xg_changers_tray` (scale, touchstone, coin pans), `xg_factor_fifth_ledger`,
  `xg_toll_seal`.
- **Houses:** `xg_tears_counting_ledger` (the Golden Tears today borrow the Mint's die hammer), `xg_deviser_licence_plaque`,
  `xg_twohorns_badge_tally` (beside the existing split tally).
- **Salvage:** `xg_salvage_cutting_bar`.

Activity bindings to add (`core/charactermodels/data/activities.json` and its Godot twin): BUY and SELL (the purse; the file
marks this as a gap: "coin and goods to hand"), COUNT (the changer's tray on the `count_coins` clip), KEEP_SHOP, COLLECT_TOLL
(the toll seal), WEAVE (shuttle and skein), ALCHEMY (alembic and tongs; also marked as a gap), and a `by_trade` row for each
guild so Xanadu workers stop sharing the Mint's die hammer.

## 4. Workstations and furniture

Stations (`KratorHeroStationRig`, built like `godot/tools/build_xanadu_frontier_assets.py`), seven proposed:

| Station | Pivots (motion tokens the rig understands) | For |
|---|---|---|
| `xg_goldsmith_bench_rig` | bow-drill `Pivot_SpindleDrill`, bellows `Pivot_BalanceBeam` | goldsmiths |
| `xg_spice_quern_rig` | `Pivot_WheelShaft` quern stone, sieve `Pivot_Recoil` slide | spicers |
| `xg_drawloom_rig` | `Pivot_BeamTilt` batten, `Pivot_PullRope` draw cords | weavers |
| `xg_dye_vat_rig` | `Pivot_Jib` skein boom, `Pivot_BucketRope` dip | dyers |
| `xg_prayer_wheel_lathe_rig` | `Pivot_Flywheel` bow lathe, `Pivot_Treadle` | Qiblai's wheel works |
| `xg_cacao_press_rig` | `Pivot_PullBar` lever, `Pivot_PlatenBlock` (sibling, per the press rule) | Phēr |
| `xg_strongwall_assay_furnace_rig` | `Pivot_FireboxDoor`, `Pivot_BalanceBeam` cupel tongs | Strongwall |

Already delivered: `lightwall_lapidary_wheel` (the lapidaries' station, 2026-12-07); the Mint's coin press and bullion scale.

Catalog furniture (`kits/catalog/krator-master-furniture-xanadu.js`, wired into `kits/interiors`): money changer's counter,
goldsmith's display case, spice-sorting table and saffron drying screens, dye-skein rack, lacquer drying cabinet, a Golden
Tears counting desk and an armoury rack, a Rare Devisers' artifact vitrine and licence register, and a serai keeper's
counter and stable tack wall. That is about 12 `FURN` pieces; the Two Horns have three already.

**Delivered (stations, 2026-12-07).** The seven stations above, built by `godot/tools/build_xanadu_guild_stations.py` into
`godot/data/stations/xanadu_guilds/<sid>.glb` (1K library PBR, each passing `audit_station_16_phases_connected`) and registered in
`KratorHeroStationRig.STATION_SPECS`. The lathe adds a third pivot, `Pivot_DrumMandrel`, turning the copper drum. Placed:
the goldsmiths' bench, drawloom and dye vats beside Erehwon's shops, loom house and dye works, and the cacao press beside its
fermentary (`godot/erewhon/er_works.gd`, `GUILD_STATIONS`; Phēr has no Godot scene yet); the lathe by Qiblai's first great-wheel
lot and the quern by its north gate market (`godot/qiblai/qb_city.gd`); the assay furnace in Strongwall's yard
(`godot/xanadu_march_post.gd`). Test: `godot/tests/xanadu_guild_stations_test.gd`; shots: `xanadu_guild_stations_shots.gd`.

## 5. Cargo (real amounts, `godot/krator/CARGO.md`)

- Props for goods that the sim trades but `CANONICAL_TRADE_GOOD_MAP` (`godot/krator/item_catalog.gd`) does not draw: silk bolts
  (silk is mapped today to `spider_silk_hawser_reel`, a Beast Riders rope reel), brocade bolts, a qud coin chest, a
  saffron casket, opal and moonglass crates, cacao-cake stacks, prayer-wheel crates, a gold-ore sack, a honey jar crate, wax cakes,
  a latex jar crate. Each needs its density and a capacity in `cargo_amounts.json`.
- Missing `cargo_amounts.json` entries for props that already exist: `tea_chest`, the two `theodiga_*` crates,
  `throne_clove_cacao_fardel`, `saffron_lichen_dye_bale`, `sulfur_block_stack`, `container_treasury_coffer`. Until these are
  added, `instantiate_cargo` errors on them.

## 6. What already exists (do not rebuild)

- **Tiers:** the shared `guild`, `rich`, `magnate`, `mint_assessor`, the three house tiers, `glazier_mara` (and the Glaziers'
  ten tiers, including an opal assayer), `lake_boatman`, `koldlod_miner`, `hired_musketeer`, the expats (including an Izani
  banker and a pearl comprador), and the caravaneers' silk karavan-bashi and serai factor.
- **Props:** the Mint's balance and die hammer, the gold pan, the decree seal, the mani wheel, tea and cacao cups, the Glaziers'
  opal tools, the Two Horns' goad and split tally, the expats' touchstone case, royalty ledger and hydrometer, and about 60
  more Xanadu, Qiblai and pilgrimage props.
- **Stations:** 11 Xanadu (rites, the Mint's two, diplomacy, pilgrimage), 1 Qiblai, 8 Oidong, plus the six from 2026-12-07
  (balloon, pump and still, kiln, toll gate, wharf crane, lapidary).
- **Furniture:** 161 Xanadu `FURN` pieces (tea works, an assay furnace, caravan and expat counting pieces, three Two Horns
  pieces), 14 Qiblai.

## 7. Suggested order

1. Cargo fixes from section 5 (the missing `cargo_amounts.json` entries and the silk mapping). They are small and make
   `instantiate_cargo` stop erroring.
2. The four guild fits (goldsmith, spicer, alchemist, mason) with their props and activity bindings, since every Xanadu
   town draws them.
3. Money and office: the money changer, the Merchants' Guild, the factor and the toll officer, with the purse, the tray, the
   ledger and the seal. This also fills the BUY, SELL and COLLECT_TOLL gaps.
4. The second tier for each of the three houses, with their badges and ledgers.
5. Crafts by town: weavers and dyers, silk growers, the wheel works, lacquer, cacao and tea, salvagers, serai. Each comes with
   its station from section 4.

## 8. The Prismatic Orders (added 2026-12-07)

The eight great monasteries of the Prismarchy (LORE.md, the Decree's section). Each has fits already (`monk_*` tiers, the
`xan_*_<order>_*` garments, the `xexp_*_prismarch_*` mitre and chuba), but few props, and the Violet Storm has none at all.
Below are only new items. The props already built are listed at the end so they are not built twice. The prefix is `ord_`,
then the order's key. As in section 3, hand props are palm-centred in `pieces/props/` and bound in `godot_native_props.json`
and both `activities.json` twins. The stations go in `STATION_SPECS`, and the `FURN` pieces go in
`kits/catalog/krator-master-furniture-xanadu.js` (or `-qiblai.js` for the Qiblai spokes). In-world marks use the
Sultanate's script, never English.

### 8.1 Shared by every Order: the council and the Rainbow Temple

| Id | What | Binding |
|---|---|---|
| `ord_spoke_banner_staff` | a processional staff with a short silk banner in the house colour (one mesh, eight material swaps by `Socket_Flourish` colour) | PROCESS, the kora's monk escort |
| `ord_council_tally_rod` | a lacquered rod notched with the Order's votes and its share of the council's income (the saffron eighth) | COUNCIL_SIT, LEDGER |
| `ord_abbot_seal_case` | a gilt seal case on a cord, one seal per Order (the colour wheel's spoke cut in the face) | SEAL_DOC; a Prismarch's belt |
| `ord_song_fragment_scroll` | a short scroll on a cedar roller: the Order's portion of the Song, which the prayer wheels sing | CHANT, READ |
| FURN `qb_council_spoke_chair` | the eight councillors' chairs, one per Order, the backrest a colour panel on the wheel's spoke; stands round the council table | Qiblai council hall |

### 8.2 Crimson: the Order of the Flashing Eye (scouts on the Rift)

Already built: `crimson_speculum_spyglass`, the `flashing_eye_heliograph` station, the `xan_*_flashing_*` fit.

| Id | What | Binding |
|---|---|---|
| `ord_crimson_sighting_board` | a scout's board: a sighting rule, a plumb and a wax pad for the bearing of what moves on the Rift floor | OBSERVE, SCOUT_REPORT |
| `ord_crimson_signal_mirror_pair` | two hand mirrors in a shutter frame for the heliograph's relay men in the field | SIGNAL |
| `ord_crimson_tally_cord` | a knotted cord counting Lizardmen bands seen, a knot colour per kind | SCOUT_REPORT |
| `ord_crimson_watch_cloak_roll` | a rolled red-dun hide for lying out on scree (worn on the back slot) | scout fit add-on |
| FURN `xan_scout_bearing_table` | a plane table with the Rift's skyline cut round its rim, in the head house on the east volcano | Sekriḍ, the head house |

### 8.3 Saffron: the History Monks' spoke (the Order of Longsong)

The Order is mostly dressed already (Longsong's clocks and woodblock press, `hist_saffron_keepwell_satchel`,
`hist_saffron_lead_seal_stamp`, the saffron flask and sweet, `xan_saffron_prismarch`). Qiblai's spoke only needs its
council side:

| Id | What | Binding |
|---|---|---|
| `ord_saffron_eighth_coffer` | the iron-bound coffer the council's eighth is paid into, sized by `CARGO.md` for qud | COLLECT, cargo (`coin`) |
| `ord_saffron_chronicle_codex` | a thick bound chronicle on a lectern strap | READ, WRITE |

### 8.4 Gold: the Order of the Beacon (the Ancient beacon fort over the Rift)

Already built: the `beacon_shutter_searchlight` station and the `xan_*_beacon_*` fit. The fort is Ancient, so the
props are Ancient salvage kept in order. Pre-Cataclysm English is allowed only on salvaged Ancient plates, and then only
beside a local label.

| Id | What | Binding |
|---|---|---|
| `ord_beacon_lamp_trimmer_kit` | a roll of shears, wick pins and a soot brush for the great lamp | MAINTAIN |
| `ord_beacon_oil_ewer` | a long-spouted brass ewer for the lamp's reservoir; a `parcels` cargo twin (`oil` 18 L) | REFILL; cargo |
| `ord_beacon_salvage_lens_shard` | a cradled piece of Ancient lens kept as a relic, with a local calibration tag | VENERATE, INSPECT |
| `ord_beacon_watch_hourglass` | a four-hour glass in a gilt frame that sets the shutter watches | TIMEKEEP |
| FURN `xan_beacon_lens_cleaning_rack` | a padded rack for the lens segments when they come down for polishing | the fort's lamp room |

### 8.5 Green: the Order of Viridian Thought (the tea Order)

Already built: `viridian_tea_tray`, the creel in the fit, and the tea works' `FURN` (rolling table, withering rack,
tasting). Missing: the estate's field side and the council's tea.

| Id | What | Binding |
|---|---|---|
| `ord_viridian_plucking_basket` | a small hip basket for the spring flush (two leaves and a bud), smaller than the creel | HARVEST_TEA |
| `ord_viridian_pruning_knife` | a hooked bush knife | TEND_CROP |
| `ord_viridian_brick_press_mould` | a wooden mould for pressed tea bricks, the Order's mark cut in the base | PRESS |
| `ord_viridian_tea_brick_stack` | a `stack` cargo prop: pressed bricks in bamboo leaf, real brick mass (`tea`, by piece_kg) | cargo for the 5-day road to Qiblai (~40 t a year) |
| `ord_viridian_council_kettle` | a soapstone kettle on a brazier ring for the council's tea | BREW, SERVE |
| Station `viridian_tea_brick_screw_press` | a screw press for bricks: `Pivot_PressScrew` (spin_y) and a decoupled `Pivot_PlatenBlock` (platen_drop_y) | the head monastery's estate |

### 8.6 Turquoise: the Iridescent Order (Lāiṭwāl, Opal Valley, Ōpal-Phōrḍ)

Already built: `iridescent_opal_prism`, the `xan_*_iridescent_*` fit, and the Glaziers' opal tools. The new kiln and
lapidary wheel stand in Lāiṭwāl's hall. The Order's props should be about light and the ford, not the trade:

| Id | What | Binding |
|---|---|---|
| `ord_iridescent_light_bowl` | a shallow moonglass bowl of water that throws the sun's spectrum onto a wall | MEDITATE, RITE |
| `ord_iridescent_ford_pole` | a banded sounding pole for the cataract ford at Ōpal-Phōrḍ | GUIDE_CROSSING |
| `ord_iridescent_offering_opal_dish` | a dish of rough potch left at the outlet's shrine | OFFER |
| FURN `xan_spectrum_window_screen` | a jali screen glazed with prism chips, which casts colour onto the floor; a wall piece | Lāiṭwāl house, the head monastery |

### 8.7 Blue: the Order of the Azure Dream (Grēṭ-Āil)

Already built: `azure_hooded_keeper_lamp`, `azure_wax_tablet_diptych`, `azure_lotus_dream_cup`, the
`azure_dream_shutter_and_cot` station, and the dulcimer in the fit. Missing: the fishermonks and the rite's preparation.

| Id | What | Binding |
|---|---|---|
| `ord_azure_night_fishing_lamp` | a prow lamp on a bent pole, for the dugouts by night | FISH_NIGHT |
| `ord_azure_fish_spear` | a three-tined spear (the fishermonks fish "without qualm") | FISH |
| `ord_azure_lotus_mortar` | a stone mortar and pestle for the blue lotus | PREPARE |
| `ord_azure_bathing_ewer` | a ewer and basin for the faster's bath before the Hall | BATHE, RITE |
| `ord_azure_dream_ledger` | the book where sleepers' dreams are taken down at dawn | WRITE |
| FURN `xan_dream_hall_cot_pair` | a pair of cots with a low screen between, for the Hall's 256 cots (32 to a turning) as an instanced set | Hall of Dreaming |

### 8.8 Violet: the Order of the Violet Storm (the House of the Tempest)

Only the `xan_*_tempest_*` fit and `monk_violet_storm` exist, and no props. It is a martial Order of sword and bow, and
by the Decree it makes no war: it keeps the Vale and rides out only to chase a raid. The arms should read as watch and
pursuit, not conquest.

| Id | What | Binding |
|---|---|---|
| `ord_violet_recurve_bow` | a lacquered horn recurve, violet-wrapped grip (the bowpack in the fit holds arrows, not a bow) | ARCHERY, PATROL |
| `ord_violet_practice_sword` | a weighted wooden sword for the forms | TRAIN |
| `ord_violet_dao` | a broad single-edged sword in a lacquered scabbard (`msh_`-style arm, sized to the 2.2 m reach) | GUARD |
| `ord_violet_raid_horn` | a long horn blown to call the riders out | ALARM |
| `ord_violet_vow_cord` | a cord with eight knots, worn at the wrist, for the vow against war-making | idle fidget |
| Station `tempest_archery_butts_and_target_wheel` | earth butts with a turning target wheel (`Pivot_TargetWheel`, spin_z) | the House of the Tempest |
| FURN `xan_tempest_arms_rack` | a rack of bows, swords and staves (unlike the Marches' matchlock rack, no firearms) | the Tempest, its Qiblai daughter |

### 8.9 White: the Order of the White Lily (Qiblai's hospital; the latex house at Kirstabal)

Already built: `white_lily_nushtar_lancet`, `poppy_sap_bowl`, `xanadu_skypoppy_opium_chest` (cargo), and the lily fit.
Missing: the hospital and the latex house.

| Id | What | Binding |
|---|---|---|
| `ord_lily_poppy_scoring_knife` | a little multi-bladed knife for scoring the poppy heads on the Scarp | HARVEST_LATEX |
| `ord_lily_latex_scraper_cup` | a scraper and a tin cup for the dried tears | HARVEST_LATEX |
| `ord_lily_dosing_spoon_set` | graduated horn spoons on a ring, for dosing the sleep | TREAT |
| `ord_lily_bandage_roll` | linen rolls in a lidded basket | TREAT |
| `ord_lily_herb_satchel` | a satchel of simples worn by the visiting nurse | VISIT_SICK |
| `ord_lily_share_ledger` | the ledger of the latex house's share and the seat's fee | LEDGER |
| FURN `xan_lily_hospital_bed` | a framed bed with a raised head, mosquito netting on a hoop | Qiblai's White house (the hospital) |
| FURN `xan_lily_latex_drying_trays` | stacked shallow trays on a frame for drying latex to opium | the latex house, Kirstabal |
| Station `lily_opium_cake_press` | a lever press for latex cakes: `Pivot_PressLever` (press_bar_y), decoupled `Pivot_PlatenBlock` | Kirstabal |

The latex house's output already maps to `opium` through the skypoppy chest. The press only draws it, so no new good is
needed.

### 8.10 Order and size

There are 38 hand props, 8 `FURN` pieces and 3 stations. Suggested order:

1. The Violet Storm's arms and rack: it is the one Order with no props.
2. The White Lily's latex house and hospital (Kirstabal and Qiblai are both built).
3. The shared council set (8.1), since the Qiblai scene draws all eight Prismarchs at once.
4. Viridian's tea bricks with their cargo entry (and the 40 t a year road load), then Azure's fishermonks.
5. Crimson, Beacon, Iridescent and Saffron, which are thinner gaps.

Cargo: `tea` needs a `stack` brick prop (`ord_viridian_tea_brick_stack`) in `cargo_amounts.json`, and `oil` gains the
ewer as a `parcels` twin. Nothing else here makes a new good.

**Delivered (stations, 2026-12-07).** The three stations of this section, in `godot/tools/build_xanadu_guild_stations.py` with the
guild stations (section 4). New pivot tokens, in `hero_station_rig.gd` and `_station_joint_audit.py` alike: `PressScrew`
(spin_y), `PressLever` (press_bar_y), `TargetWheel` (spin_z); the audit now takes any sibling press driver for a
`Pivot_PlatenBlock`. The archery butts add a second pivot, a wicker ball swinging from a gallows (`Pivot_BasketSway`). Placed:
the butts by Qiblai's violet spoke (the Tempest's daughter house) and the cake press by its white spoke (the White Lily's house;
Kirstabal has no Godot scene yet), and the tea-brick press beside Erehwon's tea factory (the Viridian estate has no scene).
