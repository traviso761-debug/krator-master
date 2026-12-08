# Gold: mining and processing props, stations and furniture (scope, 2026-12-07)

The Sultanate runs on gold ("gold is on everything wealthy, religious or civic; the valley's mines pay for it", LORE.md).
This scope follows the gold from the ground to the coin and the gilt roof. At each stage it lists the props, stations,
furniture and cargo that do not exist yet. The inventory it was checked against is in section 9.

The chain, as the sim and the plans have it:

| Stage | Where | Who | Record |
|---|---|---|---|
| Hard-rock mining | **Kōlḍ-Lōḍ**, the Cold Lode (`smgxtultfq`, 911,1665, about 4,800 m, high tundra): the adit camp on the lode | 950 miners in two camps (`koldlod_miner`) | `T.mine.goldore` 6,400 kg of ore a year; `mine.gold` route to Strongwall, 50 km |
| Milling | Kōlḍ-Lōḍ's mill camp, 2-3 km down the valley at the water | the millmen | `xa_stamp_mill` and `xa_sorting_shed` (`kits/xanadu/src/88l-xa-mine-works.js`) |
| Placer washing | the Golden Tears' armed camp on the Rift floor (`exp.rift-gold`), in the rift season | 120 Tears | 70 kg of gold a year from about 2.1 t of ore; `xa_placer_sluice` |
| Assay and smelting | **Strongwall**'s assay court (`xa_fort_assay`: furnace hall, weighing hall, strongroom, ore shed) | 20 assayers, refiners, furnace men, the Sultan's weigher and sealers | `T.chain.assay` 30 kg of ore to 1 kg of gold in 20 h; about 277 kg of gold a year |
| The bullion road | Strongwall to Gihon, 130 km (`road.sw-gh`) | the Golden Tears' escort | all the assay's gold |
| The Fifth and the Mint | **Gihon**'s forbidden city: the assessors, the Mint, the treasury | `mint_assessor`, the Mint's 20 | `T.chain.mint` 1 kg of gold to 250 qud (4 g a coin) |
| Goldwork and gilding | Erehwon's goldsmiths (300), Qiblai's (120), Gihon's goldsmiths' row; every gilt roof and prayer wheel | `guild_goldsmith` | `T.chain.goldsmith` 0.1 kg of gold to one piece in 600 h |

**The owner's answers (2026-12-07), which override the sections below where they differ:**
1. **(a): the sim's `goldore` is the mill's concentrate.** The miners break and mill thousands of tonnes at Kōlḍ-Lōḍ;
   what goes down `mine.gold` to Strongwall is the stamp mill's sorted concentrate, a small, guarded load. The good's id
   stays `goldore` (no sim number moves); its name, its cargo prop's look and the docs say concentrate.
2. **No mercury.** Xanadu's gold is won by washing and smelting only. Dropped: the `AMALGAMATE` activity,
   `xau_amalgamation_table`, `xau_mercury_retort_furnace`, `xau_amalgam_squeeze_cloth`, `xau_quicksilver_flask_hand`,
   `xau_retort_sponge`, `xau_fire_gilding_brush`, the cargo `xau_quicksilver_flask` (and the good `mercury`) and
   `xau_retort_sponge_box`. In their place the mill ships `xau_concentrate_sack_sealed` (the sealed concentrate sack) and
   gilding is leaf laid on size.
3. **Gold leaf and gold thread are props only, not goods**, but gold is an input to what uses them: the Xanadu chains
   that make gilt or gold-thread things take gold (the prayer wheels already do; the brocade gains a small gold input for
   its thread). `xau_gold_leaf_packet_crate` and `xau_gold_thread_spool_case` stay as props drawn at the goldbeaters' and
   the weavers', holding no sim stock.
4. **Kōlḍ-Lōḍ gets a small Godot scene**: the adit camp and the mill camp, where the mine, mill and placer pieces stand.
5. **The brocade's gold (the owner, 2026-12-07: "we can ship more gold, make the mine more productive or add a second
   mine")**: the weave takes 2 g of gold a kg of brocade. Erehwon's goldsmiths took every kilo that landed, so the gold
   alone cut the brocade by 72 %. Done: Kōlḍ-Lōḍ's make rises from 6,400 to 8,400 kg of concentrate a year (about 280 kg
   of gold), `road.er-qb` brings 0.6 kg of gold a day to Erehwon (was 0.4), and the weavers' guilds take a tenth each of
   what lands there into their looms' own stores (`cutOn('road.er-qb', ...)` with a `place`, earmarked by `SIM.earmark` so
   the goldsmiths cannot draw it). A year: Strongwall's assay 343 kg of gold (was 277), brocade 10,800 kg as before (Erehwon
   4,320, Wībhar 6,480), Erehwon's goldwork 880 pieces (was 822), Qiblai's 700 as before.

Ids are `xau_` (Au) for hand props, stations and cargo. Hand props are palm-centred in `pieces/props/`, registered in
`godot_native_props.json`, and bound in both `activities.json` twins. Stations go on `KratorHeroStationRig` and are built
like `godot/tools/build_xanadu_guild_stations.py`, each passing `audit_station_16_phases_connected` and 100 % PBR. `FURN`
pieces go in `kits/catalog/krator-master-furniture-xanadu.js`, wired into `kits/interiors`. Cargo follows
`godot/krator/CARGO.md`. Marks use the Sultanate's script and the eight-spoked wheel; no English anywhere.

**Design notes for the whole set:**
- **Altitude and cold.** Kōlḍ-Lōḍ is above the tree line. Every stick of timber and every sack of charcoal comes up by
  mule, so the mine's gear is lean and mended: iron-shod wooden tools, yak-hide buckets, felt-padded handles, dung-cake
  fuel for the bunkhouse stoves, frost on the adit mouths. The mill works only in the months the stream runs.
- **Mercury.** Amalgamation is period-right and the alchemists' guild would supply it. Its users show it: the retort, the
  chamois squeeze bags, stained hands. Treat it as a hazard the world knows, not a hidden one.
- **The Fifth is watched at every step.** The tally house weighs ore at the adit, the mill seals its sponge, the assay
  court weighs and seals bullion, the assessors cut the Fifth at Gihon. Each step has a scale, a seal and a ledger, and
  each should look different: rough at the mine, exact and gilt at the Mint.
- **Theft.** Miners high-grade (pocket rich pieces). Every real gold field searched its workers: a searching house at the
  adit mouth is the period answer.

## 1. Activities (prerequisite)

`activities.json` has 191 activities. `MINE`, `QUARRY`, `SMITH`, `SMELT_BLOWPIPE`, `QUENCH_FORGE`, `HAUL`, `COUNT`,
`CARRY` and `GUARD` exist. Add these keys, each with a clip and a prop binding:
- `DRILL_ROCK`: hammer and steel, one miner holding, one striking (the hammer-and-steel pair, also used single-handed)
- `TRAM_ORE`: pushing an ore car on the adit rails
- `PAN_GOLD`: swirling a pan or batea, crouched at water
- `ROCK_CRADLE`: rocking a cradle while pouring water
- `FEED_STAMPS`: shovelling ore into a stamp battery's mortar
- `AMALGAMATE`: working mercury on a plate, squeezing amalgam through chamois
- `ASSAY_CUPEL`: setting a cupel in the muffle with tongs, reading the button
- `POUR_INGOT`: pouring a crucible into a mould
- `BEAT_LEAF`: goldbeating between skins with a heavy hammer
- `DRAW_WIRE`: pulling gold wire through a draw plate
- `GILD`: laying leaf with a gilder's tip
- `SEARCH_WORKER`: the searcher patting down a miner at the shift's end

## 2. The mine: Kōlḍ-Lōḍ's adit camp

### 2.1 Hand props (`xau_`)
- `xau_drill_steel_set`: three octagonal drill steels of stepped lengths, chisel bits.
- `xau_single_jack` and `xau_double_jack`: the miners' hammers, ash handles bound in rawhide.
- `xau_moil_and_gad`: the pointed moil and the flat gad for splitting along the vein.
- `xau_plug_and_feathers`: iron wedge and feather pairs on a cord.
- `xau_fire_setting_rake`: a long-handled iron rake for drawing the fire away from a heated face. (Fire-setting cracks the
  quartz; the smoke clears overnight.)
- `xau_tallow_lamp_clay`: a pinched clay lamp with a hook to stick in the timber sets.
- `xau_kibble_bucket`: a yak-hide ore bucket on an iron bail.
- `xau_ore_hand_sledge`: a short sledge for dragging ore along the drift before the rails.
- `xau_tally_stick_bundle`: notched tally sticks, one per crew, split down the middle (the crew keeps one half).
- `xau_searchers_wand`: the searcher's short staff with the wheel finial.

### 2.2 Stations
- `xau_horse_whim_hoist`: a horse- or yak-driven whim. The animal circles a vertical drum; the rope runs over a head
  frame to a kibble in a shaft. Pivots: `Pivot_WhimDrum` (the drum turns), `Pivot_HeadSheave`, `Pivot_Kibble` (rises and
  falls on the rope). Operator anchors: the driver, the banksman at the collar.
- `xau_adit_ventilation_bellows`: a pair of tall leather bellows at the adit mouth feeding a wooden duct into the drift,
  worked by a rocking beam. Pivots: `Pivot_BalanceBeam`, two `Pivot_BellowsBoard`.
- `xau_rag_and_chain_pump`: the drainage pump: a chain of rag balls drawn up a wooden pipe by a crank wheel.
  `Pivot_CrankWheel` and `Pivot_Chain` (a sliding stand-in).

### 2.3 Furniture (catalog)
- `xanadu_mine_tally_scale_bench`: the tally house's bench with a large steelyard and ore baskets, a chalk tally board
  on the wall.
- `xanadu_mine_searching_booth`: the searching house's bench and booth, a hook row for the miners' felt coats.
- `xanadu_mine_tool_rack`: drill steels in graded slots, hammers on pegs, a sharpening anvil block.
- `xanadu_mine_lamp_niche_shelf`: a wall shelf of clay lamps and a tallow crock.
- `xanadu_mine_bunk_tier`: a three-high bunk for the bunkhouse, felt and yak-hide bedding, a dung-cake stove box at its end.
- `xanadu_mine_shrine_ore_offering`: a small wall shrine where the first ore of a new face is left with butter lamps.

## 3. The mill: Kōlḍ-Lōḍ's mill camp

The building kit has the stamp mill and the sorting shed (`88l`). What the hand needs inside them, and the working parts
as stations:

### 3.1 Stations
- `xau_stamp_battery_rig`: a five-stamp battery: a cam shaft lifting five iron-shod stamps in turn, the mortar box, the
  ore feeder chute above, the screen in front. Water-wheel driven. Pivots: `Pivot_CamShaft` (turns), five
  `Pivot_Stamp_N` (each rises and drops on its cam, out of phase), `Pivot_WaterWheel`. Audio `stamp`. This is the hero of
  the set: it fills a building, so the Godot port of `xa_stamp_mill` should take it rather than repeat it.
- `xau_arrastra`: the cheaper mill, for small crews and the Tears' camp: a circular stone-paved pit with drag stones on
  chains, a centre post with a sweep arm for a mule. `Pivot_Sweep` (turns), the drag stones riding it.
- `xau_amalgamation_table`: a sloped table of copper plates below the battery's screen; the pulp flows over the mercury.
  A small station: a `Pivot_Scraper` for the rubber scraping the amalgam.
- `xau_mercury_retort_furnace`: a small brick furnace with an iron retort and a water-jacketed condenser pipe into a
  bucket. `Pivot_RetortLid` (clamped and opened), `Pivot_FireboxDoor`.

### 3.2 Hand props
- `xau_amalgam_squeeze_cloth`: a chamois twisted round a ball of amalgam.
- `xau_quicksilver_flask_hand`: a small iron flask with a screw stopper (the hand size; the cargo flask is in section 7).
- `xau_vanning_shovel`: a broad shovel for vanning (testing pulp by tossing it in water).
- `xau_pulp_ladle`: an iron ladle for sampling pulp.
- `xau_retort_sponge`: the retorted gold sponge, a porous yellow cake.

### 3.3 Furniture (catalog)
- `xanadu_mill_blanket_strakes`: inclined boards covered with fleece, the gold-catching blankets ("golden fleece"), and a
  wash tub for rinsing them.
- `xanadu_mill_ore_bin_chute`: a wooden ore bin with a sliding gate onto a chute.
- `xanadu_mill_screen_rack`: spare iron battery screens on a rack.
- `xanadu_mill_sample_shelf`: a shelf of sealed sample bags, each with a lead tag.

## 4. Placer washing: the Golden Tears' camp

### 4.1 Stations
- `xau_rocker_cradle`: a rocking cradle: a hopper with a punched-iron bottom over an inclined apron and riffles, on
  rockers. `Pivot_Rocker` (tilts side to side), `Pivot_Hopper` (rides it). One operator rocks and pours.
- `xau_long_tom`: a longer trough fed from a wadi ditch, a riddle at its foot. Static with a `Pivot_RiddleShaker`.

### 4.2 Hand props
- `xau_gold_pan_iron`: a sheet-iron pan with a sloped wall (the batea `tk_windward_gold_batea_pan` exists for the
  Windward; the Tears use iron).
- `xau_horn_spoon`: a split horn prospecting spoon.
- `xau_grizzly_sieve`: a hand sieve of iron bars for knocking out cobbles.
- `xau_prospect_sample_bag`: a leather bag with the claim's tally tag.

### 4.3 Furniture (camp; `kits/tents` and the catalog)
- `xanadu_tears_gold_room_chest`: the gold room tent's strongchest: iron-banded, three locks for three keyholders, a
  small hanging scale above it.
- `xanadu_tears_claim_post_bundle`: a stack of claim stakes with the house's tear badge.
- `xanadu_tears_camp_weigh_stand`: a folding stand for the daily clean-up's balance.
- Wire the gold room's props into `kits/interiors/sets/tents.js` for the Xanadu silk dress.

## 5. Assay and smelting: Strongwall's assay court

The assay furnace station (`xg_strongwall_assay_furnace_rig`) and an assay furnace `FURN` (`xanadu_common_assay_furnace`)
exist. The rest of the court:

### 5.1 Stations
- `xau_crucible_tilting_furnace`: a wind furnace with a crucible on a tilting cradle, the pour into a row of ingot
  moulds. `Pivot_CrucibleCradle` (tilts), `Pivot_FireboxDoor`.
- `xau_parting_still`: parting gold from silver with aqua fortis: a glass-and-stoneware still over a sand bath, the
  receiver flask, a fume hood. `Pivot_HoodDamper`. (Saltpeter for the acid comes up with the powder.)
- `xau_cementation_kiln`: the older refinery: earthen pots of gold foil in salt and brick dust in a low kiln.
  `Pivot_KilnDoor`.
- `xau_sultans_assay_balance_case`: the precision balance in its glazed, gilt case, the weights in a velvet tray, a
  `Pivot_BalanceBeam`. The weighing hall's centrepiece, distinct from the Mint's large bullion scale at Gihon.

### 5.2 Hand props
- `xau_cupel_tongs`, `xau_cupel` (a bone-ash cup), `xau_assay_button` (a bead of gold on a pan).
- `xau_scorifier_dish`, `xau_crucible_clay`.
- `xau_ingot_mould_hand`: a one-bar iron mould.
- `xau_bullion_bar`: a 1 kg bar with the assay court's seal and the wheel (the held size of the cargo bar).
- `xau_seal_matrix_strongwall`: the sealer's bronze matrix and a pot of red wax.

### 5.3 Furniture (catalog)
- `xanadu_assay_cupel_mould_bench`: the bench where cupels are pressed from bone ash, the press and drying boards.
- `xanadu_assay_bone_ash_bin`, `xanadu_assay_charcoal_bin`: lidded bins (the plan names both).
- `xanadu_assay_crucible_shelf`: crucibles graded by size on a stepped shelf.
- `xanadu_assay_ingot_mould_rack`: mould rows on an iron rack.
- `xanadu_assay_weighing_table`: the stone table of the weighing hall, the tally boards behind it.
- `xanadu_strongroom_bullion_shelving`: iron-strapped shelving for bar stacks and the Fifth's chests; the strongroom's
  iron door is a building-kit part, not furniture.

## 6. The Mint and the treasury: Gihon

The coin press, the Fifth's bullion scale and the counting trays exist. A mint needs more steps than those. Add them in
order:

### 6.1 Stations
- `xau_mint_rolling_mill`: a horse- or man-driven roller pair flattening cast strips to coin thickness.
  `Pivot_Roller_Top`, `Pivot_Roller_Bottom`, `Pivot_CrankWheel`.
- `xau_mint_blank_cutter`: a screw- or lever-driven punch cutting round blanks from the strip. `Pivot_PressLever`,
  `Pivot_Punch`.
- `xau_mint_annealing_furnace`: blanks annealed in a tray; `Pivot_FurnaceDoor`, `Pivot_Tray` (slides).
- `xau_mint_blanching_vats`: the pickling vats that brighten the blanks, with a dipping basket on a pole.
  `Pivot_DipBasket`.

### 6.2 Hand props
- `xau_coin_strip`, `xau_blank_tray`, `xau_coin_die_pair` (the obverse and reverse dies, the wheel on one face).
- `xau_pyx_box`: the sealed trial box into which sample coins are dropped for the assessors' check.

### 6.3 Furniture (catalog)
- `xanadu_mint_die_chest`: the locked die chest; two keys.
- `xanadu_mint_pyx_cabinet`: the cabinet that holds the sealed pyx boxes until the trial.
- `xanadu_mint_blank_sorting_table`: a table with a weighing board where light or heavy blanks are rejected.
- `xanadu_treasury_coin_shelving`: shelving for coin chests (`coin_bag_strongchest`), each chest's place numbered.

## 7. Goldwork and gilding

The goldsmith's bench station, the display case and the goldsmiths' hand props (chasing hammer, burnisher, leaf book,
blowpipe, ring mandrel) exist. Gold leaf and gold thread are missing, and they are how the gold reaches every roof and
every brocade:

### 7.1 Stations
- `xau_goldbeaters_block`: a stone block set in the floor, the packet of skins on it, and a heavy hammer on a
  `Pivot_Hammer`; the beater's stool.
- `xau_wire_draw_bench`: a draw bench with a windlass pulling gold wire through a plate. `Pivot_Windlass`.
- `xau_gilders_roof_scaffold`: a gilder's light scaffold for a gilt crown or roof finial, a bucket hoist on
  `Pivot_Hoist`. Placed beside a temple roof under repair.

### 7.2 Hand props
- `xau_goldbeaters_hammer`, `xau_skin_packet` (gold leaf between goldbeater's skins).
- `xau_gilders_tip` (a flat badger brush), `xau_gilders_cushion` (a leather cushion with a parchment screen),
  `xau_gilders_knife`.
- `xau_draw_plate` and `xau_gold_thread_spool`.
- `xau_fire_gilding_brush`: for mercury fire-gilding (the prayer wheels' gilt bronze). Pairs with the mercury in section 3.

### 7.3 Furniture (catalog)
- `xanadu_guild_goldbeaters_bench`: the bench where the leaf is cut and booked.
- `xanadu_guild_gold_thread_winding_frame`: a winding frame that puts gold thread on spools for the drawloom (the
  brocade's gold comes from here).
- `xanadu_guild_gilders_size_pot_stand`: a stand with the size pots and a brush rest.

## 8. Cargo

`gold_ore_sack` (`goldore`), `placer_gold_pouch` (`gold`), `coin_bag_strongchest` (`coin`) and
`xanadu_goldwork_prayer_chest` (`goldwork`) exist. Gold bullion is still drawn as dust in a pouch. Add:
- `xau_bullion_bar_stack` (stack mode): 1 kg bars (solid gold, 19,300 kg/m³), laid in fill order on a wooden tray. Remap
  `gold` to it for bullion, and keep `placer_gold_pouch` for placer gold.
- `xau_bullion_chest_sealed` (parcels): the bullion road's iron-banded chest with the assay court's seals; it holds its
  rated number of bars.
- `xau_quicksilver_flask` (parcels): the standard iron flask of mercury (about 34.5 kg). New good `mercury`, kg_m3 13,500.
- `xau_retort_sponge_box` (parcels): the mill's sealed box of retorted sponge for Strongwall.
- `xau_gold_leaf_packet_crate` (parcels) and `xau_gold_thread_spool_case` (parcels): new goods `goldleaf` and
  `goldthread`, unit by packet and spool. These would need sim chains to be more than props; see the questions.
- `xau_bone_ash_sack` and `xau_charcoal_pannier` if the existing charcoal cargo does not fit a mule.

## 9. What exists (do not rebuild)

- **Building kit (HTML, `kits/xanadu`):** `xa_mine_head` (the adit with timber sets, rails and cart, the winding frame,
  the ore shed), `xa_placer_sluice`, `xa_stamp_mill` and `xa_sorting_shed` (`88l`), `xa_fort_assay` (Strongwall), the
  fort, smithy and workshops.
- **Stations:** `xg_strongwall_assay_furnace_rig`, `xg_goldsmith_bench_rig`, `gihon_fifth_bullion_scale`,
  `gihon_qud_coin_press`.
- **Hand props:** `xg_crucible_tongs`, `xg_gold_leaf_book`, the goldsmiths' set, `xg_changers_tray` (touchstone),
  `xg_tears_counting_ledger`, `tk_windward_gold_batea_pan`, the expats' `rep_lipp_assay_touchstone_case`, the Mint's
  balance and die hammer, a gold pan.
- **Furniture:** `xanadu_common_assay_furnace`, `xanadu_guild_goldsmith_display_case`, `xanadu_guild_money_changer_counter`,
  `xanadu_tears_counting_desk`, `Gihon_MintQudCountingTrays`; from other cultures `pylon_assay_scale`,
  `pirates_prize_bullion_steelyard_table`, `tungang_common_ore_bins` and `tungang_common_ore_tub`.
- **Cargo:** `gold_ore_sack`, `placer_gold_pouch`, `coin_bag_strongchest`, `xanadu_goldwork_prayer_chest`.
- **Fits:** `koldlod_miner`, `assayer_strongwall`, `mint_assessor`, `guild_goldsmith`, the Golden Tears' tiers.

## 10. Size and order

About 95 pieces: 20 stations, 39 hand props, 27 `FURN` pieces, 6 to 8 cargo props.

| Step | What | Where it can be placed now |
|---|---|---|
| 1 | Activities (section 1) | — |
| 2 | Assay court (section 5) and Mint (section 6) | Strongwall in `xanadu_march_post.gd`; `gihon.gd` |
| 3 | Goldwork and gilding (section 7) | Erehwon's works (`er_works.gd`), Qiblai's goldsmiths, a temple roof |
| 4 | Cargo (section 8), with the bullion road's convoy | the caravan spawner; Strongwall's ore yard |
| 5 | Mill and mine (sections 2, 3) | **no scene yet**: Kōlḍ-Lōḍ has no Godot scene. Stand-in: Strongwall's ore yard, or build the scene |
| 6 | Placer camp (section 4) | **no scene yet**: the Tears' camp is a planned site. Stand-in: the Marches' south post |

## 11. Questions for the owner (answered 2026-12-07, see the top)

1. **The mine's tonnage.** `T.mine.goldore` is 6,400 kg of ore a year at 30 kg of ore per kg of gold. That is about
   17 kg of ore a day for 760 miners, and ore at 33 kg of gold a tonne, a hundred times a rich real lode. A five-stamp
   battery crushes about 10 t a day. Two readings:
   - **(a) the record is concentrate**: the miners break and mill thousands of tonnes, and what goes down the road is the
     mill's sorted concentrate or retorted sponge. The props then show a busy stamp mill and a small, heavily guarded
     load leaving. This changes no sim numbers, only the name of the good on the road.
   - **(b) the record is ore**: raise the tonnage and lower the grade, which moves the sim and its road capacity.
   I recommend (a).
2. **Mercury.** Use amalgamation (the alchemists supply mercury; the retort and the fire-gilding follow), or keep
   Xanadu's gold to gravity, blankets and smelting only?
3. **Gold leaf and gold thread as goods.** Make them sim goods with their own chains (the goldsmiths' gold to leaf and
   thread, feeding the gilders and the weavers' brocade), or keep them as props only?
4. **A Kōlḍ-Lōḍ scene.** The mine and mill pieces need a place. Build a small Godot scene for the two camps, or place
   them as stand-ins for now?
