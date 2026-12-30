class_name KSimXanaduOrganizations
extends RefCounted
## Canonical Xanadu Sultanate, Eightfold-Prismarchy of Qiblai (all 8 Individual Monastic Orders),
## Independent Foreign Concessions (Geomancers & Yuni Merchants' Guild), and Chartered Guild Houses
## (Brotherhood of the Two Horns, House of the Rare Devisers, House of the Golden Tears, Dalab Mission,
## Salvagers of Theodiga, Tungang Glaziers of Lightwall) — built on `KSimOrganization`.
##
## Every daily step (`step_xanadu_organizations_day`) executes:
##   1. Physical workshop & estate batch production (`run_daily_production`)
##   2. Strictly conserved bilateral physical-goods trade (`execute_item_trade`, 0.000000 kg & T residual)
##   3. Conserved `LC-06` West-Bench Oil Concession 20% Sultan Licence / 10% Prismarchy Tithe / 70% Market split
##   4. Conserved Royal Fifth (`20%` gold/opals/rarities, `10%` Godshearth/Bore haul, `5%` Strongbow lift toll) to `'Xanadu Sultanate'`
##   5. Member stipends, property upkeep, and intra-/trans-national objective pursuits
##   6. Eightfold-Prismarchy Council voting (8 Order Prismarchs @ 1/8 vote each + Empty 9th Sultan Honor Seat)
##      and exact `1/8` (`12.5%`) municipal + oil-tithe + customs dividend distribution to all 8 Orders!

const EIGHT_ORDER_IDS := [
	"order_flashing_eye",
	"order_history_monks",
	"order_beacon",
	"order_viridian_thought",
	"order_iridescent_flow",
	"order_azure_dream",
	"order_violet_storm",
	"order_white_lily",
]

const PRISMARCHY_MOTIONS := [
	{
		"id": "lc06_avenue_electrification",
		"title": "LC-06 Oil Tithe Allocation & Avenue Arc-Lamp Upkeep",
		"quorum": 0.625,
		"grant_target": "yuni_geomancers",
		"grant_talents": 14.0,
		"favored_by": ["order_beacon", "order_history_monks", "order_white_lily", "order_flashing_eye", "order_iridescent_flow", "order_azure_dream"],
	},
	{
		"id": "rainbow_temple_kora_waqf",
		"title": "Rainbow Temple Weekly Ritual & Pilgrim Kora Waqf Endowment",
		"quorum": 0.625,
		"grant_target": "order_white_lily",
		"grant_talents": 18.0,
		"favored_by": ["order_beacon", "order_white_lily", "order_viridian_thought", "order_iridescent_flow", "order_azure_dream", "order_flashing_eye", "order_violet_storm"],
	},
	{
		"id": "cataract_pilgrim_escort",
		"title": "Cataract Portage & Scarp Pilgrim Escort Stipend",
		"quorum": 0.625,
		"grant_target": "order_violet_storm",
		"grant_talents": 16.0,
		"favored_by": ["order_violet_storm", "order_flashing_eye", "order_viridian_thought", "order_white_lily", "order_beacon", "order_history_monks"],
	},
	{
		"id": "yuni_ayan_customs_schedule",
		"title": "West-Bench A'yan Bourse & Two-Horns Caravan Tariff Schedule",
		"quorum": 0.75, # Foreign charter motion requires 6/8 supermajority
		"grant_target": "two_horns",
		"grant_talents": 12.0,
		"favored_by": ["order_history_monks", "order_viridian_thought", "order_beacon", "order_iridescent_flow", "order_azure_dream", "order_white_lily"],
	},
	{
		"id": "ninth_seat_fealty_embassy",
		"title": "Gift of Fealty to the Empty Ninth Honor Seat of the Xanadu Sultanate",
		"quorum": 0.625,
		"grant_target": "xanadu_sultanate",
		"grant_talents": 24.0,
		"favored_by": ["order_beacon", "order_history_monks", "order_viridian_thought", "order_iridescent_flow", "order_azure_dream", "order_white_lily", "order_flashing_eye"],
	},
]


## Upgrades & populates `KSimWorldPolities` with the full Xanadu Organization ecosystem while preserving
## exact global Talent conservation (`0.000000 T` residual).
static func register_all(w: KSimWorldPolities) -> void:
	if w == null or w.xanadu_orgs_registered:
		return
	w.xanadu_orgs_registered = true

	# 1. Unbundle lumped `prismatic_seven_orders` (48,000 T) into the 7 distinct sister Monastic Orders
	# so all 8 Orders hold individual 1/8 seats on Qiblai's Eightfold-Prismarchy without creating/destroying 1 cent!
	var pool_7 := 48000.0
	if w.factions.has("prismatic_seven_orders"):
		pool_7 = (w.factions["prismatic_seven_orders"] as KSimFaction).treasury_talents
		w.factions.erase("prismatic_seven_orders")

	# Exact opening split summing to 48,000.0 T across the 7 sister Orders (+ 18,500.0 T on order_history_monks):
	var sister_shares := {
		"order_flashing_eye":     6200.0,
		"order_beacon":           7100.0,
		"order_viridian_thought": 8200.0,
		"order_iridescent_flow":  6400.0,
		"order_azure_dream":      6500.0,
		"order_violet_storm":     6600.0,
		"order_white_lily":       7000.0,
	}
	var scale_k := pool_7 / 48000.0
	var allocated := 0.0
	var sister_keys := sister_shares.keys()
	for idx in range(sister_keys.size()):
		var oid := str(sister_keys[idx])
		var amt := (pool_7 - allocated) if idx == sister_keys.size() - 1 else roundf(float(sister_shares[oid]) * scale_k * 100.0) * 0.01
		allocated += amt
		w._add_org(oid, _order_display_name(oid), "order", "xanadu", amt, "monastic_order")

	# Ensure `order_history_monks` has monastic_order scope
	var hm := w.get_org("order_history_monks")
	hm.org_scope = "monastic_order"
	hm.display_name = "Order of History Monks (Saffron HM-03)"

	# 2. Add the independent guilds, chartered houses, foreign missions & gateway counterparty pool
	var yuni_conv := w._add_org("yuni_convocation", "Convocation of Yuni", "country", "yuni", 44000.0, "reigning_sovereign")
	var yuni_m := w._add_org("yuni_merchants_guild", "Yuni Merchants' Guild (A'yan Trade Mission)", "guild", "yuni", 11200.0, "foreign_merchant_guild")
	var two_horns := w._add_org("two_horns", "Brotherhood of the Two Horns", "guild", "xanadu", 14800.0, "chartered_house")
	var golden_tears := w._add_org("golden_tears", "House of the Golden Tears", "guild", "xanadu", 13400.0, "chartered_house")
	var dalab_m := w._add_org("dalab_bio_mission", "Dalab Gene-Priests' Trade Mission & Bio-Hub", "guild", "dalab", 8600.0, "foreign_mission")
	var salvagers := w._add_org("salvagers_theodiga", "Salvagers' Guild of Theodiga", "guild", "theodiga", 6900.0, "artisan_guild")
	var glaziers := w._add_org("glaziers_lightwall", "Tungang Glaziers' Loj of Laitwal", "guild", "xanadu", 9400.0, "artisan_guild")
	var kirstabal := w._add_org("kirstabal", "Kirstabal (Scarp Barge Seat)", "settlement", "xanadu", 10800.0, "settlement")
	var pher := w._add_org("pher", "Pher (North-Shore Governor's Seat)", "settlement", "xanadu", 12200.0, "settlement")
	var thalaba := w._add_org("thalaba", "Thalaba (Godshearth Spillway Town)", "settlement", "xanadu", 8900.0, "settlement")
	var gateway_pool := w._add_org("gateway_caravan_pool", "Four-Gateways External Caravan Clearing Pool", "guild", "izani", 96000.0, "foreign_merchant_guild")

	kirstabal.suzerain_id = "xanadu_sultanate"
	pher.suzerain_id = "xanadu_sultanate"
	thalaba.suzerain_id = "xanadu_sultanate"
	w.attach_governance("kirstabal", "IMPERIAL_VASSAL")
	w.attach_governance("pher", "IMPERIAL_VASSAL")
	w.attach_governance("thalaba", "FREE_TOWN_COUNCIL")
	w.attach_governance("qiblai_prismarchy", "EIGHTFOLD_PRISMARCHY")
	w.attach_governance("xanadu_sultanate", "SULTANATE_DIWAN")

	# 3. Configure Reigning `'Xanadu Sultanate'`
	_configure_xanadu_sultanate(w)

	# 4. Configure `'Eightfold Prismarchy of Qiblai'` & all 8 Individual Monastic Orders
	_configure_eightfold_prismarchy_and_orders(w)

	# 5. Configure Independent Foreign Organizations (`yuni_geomancers` & `yuni_merchants_guild` + `dalab_bio_mission`)
	_configure_yuni_and_foreign_missions(w, yuni_conv, yuni_m, dalab_m)

	# 6. Configure Chartered Xanadu Houses & Artisan Guilds (`two_horns`, `rare_devisers`, `golden_tears`, `salvagers_theodiga`, `glaziers_lightwall`)
	_configure_chartered_guilds(w, two_horns, golden_tears, salvagers, glaziers)

	# 7. Seed settlement & gateway market inventories so all bilateral item trades conserve 100% of goods & Talents
	_configure_market_pools(w, kirstabal, pher, thalaba, gateway_pool)

	# Re-lock world Talent conservation baseline after additive registrations
	w.initial_world_talents = w.total_world_talents()


static func _order_display_name(oid: String) -> String:
	match oid:
		"order_flashing_eye": return "Order of the Flashing Eye (Crimson Spoke 0)"
		"order_history_monks": return "Order of History Monks (Saffron HM-03 Spoke 1)"
		"order_beacon": return "Order of the Beacon (Gold Spoke 2)"
		"order_viridian_thought": return "Order of Viridian Thought (Green Spoke 3)"
		"order_iridescent_flow": return "Order of the Iridescent Flow (Turquoise Spoke 4)"
		"order_azure_dream": return "Order of the Azure Dream (Blue Spoke 5)"
		"order_violet_storm": return "Order of the Violet Storm (Violet Spoke 6)"
		"order_white_lily": return "Order of the White Lily (White Spoke 7)"
	return oid


static func _configure_xanadu_sultanate(w: KSimWorldPolities) -> void:
	var xs := w.get_org("xanadu_sultanate")
	xs.display_name = "Xanadu Sultanate"
	xs.org_scope = "reigning_sovereign"
	xs.home_nation_id = "xanadu_sultanate"
	xs.money_account_id = "sultanate_imperial_treasury"
	var er := w.get_org("erewhon")
	if er != null:
		er.suzerain_id = "xanadu_sultanate"

	xs.add_property({"id": "citadel.erehwon", "name": "Citadel of Erehwon & Imperial Treasury-Court Mint", "settlement_id": "erehwon", "kind": "royal_citadel", "lot_ids": ["citadel:palace", "citadel:treasury", "citadel:diwan", "citadel:gate_company"], "area_m2": 68400.0, "headcount": 1200, "value_talents": 42000.0, "upkeep_talents_day": 11.5, "charter_status": "sovereign_crown"})
	xs.add_property({"id": "dome.erehwon_bay", "name": "Pleasure Dome of the Bay Islet", "settlement_id": "erehwon", "kind": "royal_pleasure_dome", "lot_ids": ["er:pleasure_dome_bay"], "area_m2": 18200.0, "headcount": 260, "value_talents": 16500.0, "upkeep_talents_day": 4.8, "charter_status": "sovereign_crown"})
	xs.add_property({"id": "gihon.forbidden_city", "name": "Gihon Forbidden City (Heir's Domain, Royal Mint & Fifth Assessors)", "settlement_id": "gihon", "kind": "royal_mint_fortress", "lot_ids": ["gh:forbidden_city", "gh:mint", "gh:assessors"], "area_m2": 34000.0, "headcount": 1000, "value_talents": 24000.0, "upkeep_talents_day": 6.4, "charter_status": "heir_apanage"})
	xs.add_property({"id": "strongwall.assay_fort", "name": "Strongwall Fort & Gold-March Assay House", "settlement_id": "gihon", "kind": "frontier_fort", "lot_ids": ["sw:fort", "sw:assay"], "area_m2": 9600.0, "headcount": 250, "value_talents": 7500.0, "upkeep_talents_day": 2.4, "charter_status": "sovereign_crown"})
	xs.add_property({"id": "marches.watch_forts", "name": "West, South & Rift-Beacon Watch Forts (march.w / march.s / march.e)", "settlement_id": "erehwon", "kind": "watch_fort_chain", "lot_ids": ["march.w", "march.s", "march.e"], "area_m2": 11400.0, "headcount": 450, "value_talents": 9200.0, "upkeep_talents_day": 3.0, "charter_status": "sovereign_crown"})

	xs.populate_roster("erehwon", [
		{"rank": "leader", "role": "sultan", "title": "Sultan of Xanadu", "people": "xanadu", "tier": "sultan_of_xanadu", "sex": "m", "count": 1, "stipend_qud_day": 24.0},
		{"rank": "officer", "role": "grand_vizier", "title": "Grand Vizier of the Diwan", "people": "xanadu", "tier": "grand_vizier_of_xanadu", "sex": "m", "count": 1, "stipend_qud_day": 14.0},
		{"rank": "officer", "role": "sultan_heir", "title": "Heir Apparent & Lord of Gihon", "people": "xanadu", "tier": "sultan_court", "settlement_id": "gihon", "sex": "m", "count": 1, "stipend_qud_day": 16.0},
		{"rank": "officer", "role": "chancellor", "title": "Chancellor of the Fifth & Court Mint", "people": "xanadu", "tier": "vizier", "count": 3, "stipend_qud_day": 6.0},
		{"rank": "member", "role": "mint_assessor", "title": "Royal Fifth Assessor", "people": "xanadu", "tier": "mint_assessor", "settlement_id": "gihon", "count": 8, "stipend_qud_day": 2.4},
		{"rank": "member", "role": "courtier", "title": "Citadel Diwan Scribe & Chamberlain", "people": "xanadu", "tier": "sultan_court", "count": 10, "stipend_qud_day": 1.8},
		{"rank": "guard", "role": "askari_captain", "title": "Citadel Gate Askari & Hired Northern Musketeer", "people": "xanadu", "tier": "hired_musketeer", "count": 16, "stipend_qud_day": 1.5},
	], 3160)

	xs.seed_inventory({
		"grain": 18000.0, "gold": 85.0, "opal": 140.0, "coin": 28000.0,
		"silk": 650.0, "brocade": 320.0, "saffron": 95.0, "cacao": 1400.0,
		"tea": 1200.0, "arms": 260.0, "powder": 2400.0, "petroleum": 4200.0,
		"kerosene": 2600.0, "rarities": 42.0, "wheels": 48.0, "goldwork": 36.0, "honey": 640.0,
	})
	xs.add_production_line({
		"id": "citadel_and_gihon_mints", "name": "Gihon & Citadel Royal Mints (Gold Fifth -> Qud Coinage)",
		"settlement_id": "gihon", "inputs": {"gold": 0.35}, "outputs": {"coin": 87.5}, "daily_batches": 1.0,
	})
	xs.set_import("arms", 400.0, 18.0, 6.0)
	xs.set_import("powder", 3200.0, 6.5, 25.0)
	xs.set_import("silk", 900.0, 14.0, 12.0)
	xs.set_import("tea", 1800.0, 7.5, 22.0)

	xs.configure_governance({
		"model": "SULTANATE_DIWAN",
		"leader_title": "Sultan of Xanadu",
		"council_title": "Imperial Diwan of the Citadel & Fifth",
		"quorum_share": 0.5,
		"succession_rule": "dynastic_heir_of_gihon",
		"dividend_rule": "crown_treasury_and_avenue_power_lit_shares",
		"seats": [
			{"seat_no": 1, "org_id": "xanadu_sultanate", "title": "Throne of the Citadel", "vote_weight": 0.50, "dividend_share": 0.70, "status": "reigning"},
			{"seat_no": 2, "org_id": "gihon", "title": "Heir's Domain & Gihon Royal Mint", "vote_weight": 0.25, "dividend_share": 0.20, "status": "active"},
			{"seat_no": 3, "org_id": "erehwon", "title": "Grand Vizierate & Capital Diwan", "vote_weight": 0.25, "dividend_share": 0.10, "status": "active"},
		],
		"active_motion": "Enforce Royal Fifth Assay & Electrify Seven Chartered Avenues",
	})

	xs.set_diplomatic_stance("qiblai_prismarchy", "intra_national", "sacred_autonomy_ninth_honor_seat", "Fealty & Esteem Compact", 34.0)
	xs.set_diplomatic_stance("rare_devisers", "intra_national", "royal_scrap_and_relic_charter", "10% Haul / 20% Rarities Fifth", 28.0)
	xs.set_diplomatic_stance("two_horns", "transnational", "pass_and_caravan_charter", "5% Strongbow Lift Toll", 26.0)
	xs.set_diplomatic_stance("golden_tears", "intra_national", "gold_march_prospecting_charter", "20% Gold Fifth & Great Caravan Escort", 30.0)
	xs.set_diplomatic_stance("yuni_geomancers", "transnational", "oil_concession_suzerain", "LC-06 20% Royal Oil Licence", 16.0)
	xs.set_diplomatic_stance("yuni_merchants_guild", "transnational", "treaty_gateway_bourse", "Qiblai West-Bench Trade Mission", 14.0)
	xs.set_diplomatic_stance("dalab_bio_mission", "transnational", "godshearth_grove_licence", "10% Hearthseed & Wax Haul Share", 15.0)
	xs.set_diplomatic_stance("lizardmen_depths", "transnational", "hostile_frontier_containment", "March Forts & Beacon Watch", -62.0)

	xs.add_objective({"id": "xs.march_garrisons", "title": "Maintain March Watch Forts & Hired Musketeer Companies", "kind": "frontier_defense", "level": "intra_national", "target_id": "gihon", "beneficiary_id": "gihon", "settlement_id": "erehwon", "goal": 90.0, "daily_budget_talents": 6.5})
	xs.add_objective({"id": "xs.ninth_seat_esteem", "title": "Sustain Qiblai Grants of Esteem & Sacred Equilibrium", "kind": "sacred_diplomacy", "level": "intra_national", "target_id": "qiblai_prismarchy", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "qiblai", "goal": 120.0, "daily_budget_talents": 4.0})


static func _configure_eightfold_prismarchy_and_orders(w: KSimWorldPolities) -> void:
	var qp := w.get_org("qiblai_prismarchy")
	var xs := w.get_org("xanadu_sultanate")
	qp.display_name = "Eightfold Prismarchy of Qiblai"
	qp.org_scope = "municipal_council"
	qp.home_nation_id = "xanadu_sultanate"
	qp.suzerain_id = "xanadu_sultanate"
	qp.money_account_id = "qiblai_prismarchy_coffers"

	qp.add_property({"id": "qb.temple_mountain", "name": "Temple Mountain, Rainbow Temple & Hall of the Decree", "settlement_id": "qiblai", "kind": "sacred_acropolis", "lot_ids": ["tm:temple", "tm:hall_decree", "tm:treasury", "tm:great_wheel"], "area_m2": 93636.0, "headcount": 320, "value_talents": 55000.0, "upkeep_talents_day": 8.0, "charter_status": "sacred_mandala"})
	qp.add_property({"id": "qb.tithe_gate_power", "name": "West-Gate Oil Tithe Temple & Council Generator Hall", "settlement_id": "qiblai", "kind": "municipal_utility", "lot_ids": ["oil:tithe", "oil:council_gen"], "area_m2": 2200.0, "headcount": 24, "value_talents": 4800.0, "upkeep_talents_day": 2.2, "charter_status": "lc06_tithe_gate"})
	qp.add_property({"id": "qb.four_gate_markets", "name": "Four Cardinal Gate Bazaars, Ghats & Pilgrim Caravanserai", "settlement_id": "qiblai", "kind": "municipal_markets", "lot_ids": ["ghats", "caravanserai"], "area_m2": 28400.0, "headcount": 480, "value_talents": 19500.0, "upkeep_talents_day": 4.5, "charter_status": "municipal_trust"})

	qp.populate_roster("qiblai", [
		{"rank": "leader", "role": "arch_prismarch", "title": "Presiding Arch-Prismarch of the Decree", "people": "xanadu", "tier": "hero_arch_prismarch_of_qiblai", "sex": "f", "count": 1, "stipend_qud_day": 12.0},
		{"rank": "officer", "role": "councillor", "title": "Clerk of the Grand Prismatic Chamber", "people": "xanadu", "tier": "qib_prismarch_councillor", "count": 4, "stipend_qud_day": 4.5},
		{"rank": "member", "role": "tithe_master", "title": "West-Gate Oil Tithe & Customs Assessor", "people": "xanadu", "tier": "mint_assessor", "count": 6, "stipend_qud_day": 2.4},
		{"rank": "member", "role": "cantor", "title": "Rainbow Temple Damsel-Cantor", "people": "xanadu", "tier": "qib_damsel_cantor", "sex": "f", "count": 6, "stipend_qud_day": 1.8},
		{"rank": "guard", "role": "temple_warden", "title": "Temple Mountain Warden", "people": "xanadu", "tier": "qib_temple_mountain_warden", "count": 12, "stipend_qud_day": 1.6},
	], 15600)

	qp.seed_inventory({
		"grain": 32000.0, "salt": 4200.0, "tea": 1800.0, "cacao": 2200.0, "honey": 1100.0,
		"dairy": 2400.0, "fruit": 3600.0, "timber": 5400.0, "charcoal": 2800.0,
		"copper": 1600.0, "gold": 28.0, "iron": 1800.0, "tools": 960.0,
		"petroleum": 2400.0, "kerosene": 1800.0, "power": 4500.0,
		"candles": 1400.0, "books": 320.0, "almanacs": 840.0, "wheels": 95.0,
		"goldwork": 44.0, "pottery": 1500.0, "fish": 2200.0, "medicine": 360.0, "opium": 240.0,
	})
	qp.add_production_line({
		"id": "qb.council_dynamo", "name": "West-Gate Council Oil Generator (Tithe Petroleum -> Municipal Avenue Power)",
		"settlement_id": "qiblai", "inputs": {"petroleum": 24.0}, "outputs": {"power": 72.0}, "daily_batches": 1.0,
	})
	# Qiblai's burgher markets supply raw staples & buy finished liturgical/estate goods from the 8 Orders:
	qp.set_export("grain", 12000.0, 0.55, 420.0)
	qp.set_export("salt", 1500.0, 0.90, 90.0)
	qp.set_export("copper", 500.0, 4.20, 36.0)
	qp.set_export("timber", 1800.0, 0.70, 120.0)
	qp.set_export("charcoal", 900.0, 0.85, 80.0)
	qp.set_export("tools", 350.0, 3.40, 35.0)
	qp.set_export("honey", 400.0, 3.10, 28.0)
	qp.set_export("dairy", 800.0, 1.20, 55.0)

	# Detailed specs for all 8 Individual Monastic Orders
	var order_specs := [
		{
			"id": "order_flashing_eye", "spoke": 0, "color": "Crimson", "weekday": "Tyusde (Day 2)",
			"people": "xanadu", "tier": "monk_crimson", "leader_title": "Crimson Prismarch of the Flashing Eye",
			"manpower": 640,
			"props": [
				{"id": "qb.monastery.0.crimson", "name": "Spoke 0 Crimson Great Monastery & Married Chapel", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:0:crimson"], "area_m2": 14800.0, "headcount": 300, "value_talents": 8200.0, "upkeep_talents_day": 1.4},
				{"id": "xan.flashingeye", "name": "Flashing Eye Volcano Head Monastery (South Crater Bench)", "settlement_id": "erehwon", "kind": "head_monastery", "lot_ids": ["fe:head_house", "fe:terraces"], "area_m2": 11200.0, "headcount": 320, "value_talents": 6400.0, "upkeep_talents_day": 1.1},
				{"id": "ll.sekrid.estate", "name": "Sekrid Lower-Lake Tithe Village Estate", "settlement_id": "kirstabal", "kind": "temple_estate", "lot_ids": ["ll.sekrid"], "area_m2": 22000.0, "headcount": 800, "value_talents": 4800.0, "upkeep_talents_day": 0.7},
			],
			"stocks": {"grain": 3200.0, "sulfur": 520.0, "wax": 420.0, "candles": 960.0, "kerosene": 380.0, "tea": 240.0, "salt": 280.0, "tools": 140.0},
			"lines": [
				{"id": "fe.votive_chandlery", "name": "Crimson Rift-Beacon & Votive Sulfur-Wax Chandlery", "settlement_id": "qiblai", "inputs": {"wax": 5.5, "sulfur": 1.5}, "outputs": {"candles": 14.0}, "daily_batches": 2.0},
				{"id": "fe.sekrid_estate", "name": "Sekrid & Volcano Cone Terrace Harvest", "settlement_id": "kirstabal", "inputs": {}, "outputs": {"grain": 68.0}, "daily_batches": 1.0},
			],
			"exports": [["candles", 320.0, 2.80, 26.0, ["qiblai_prismarchy", "erehwon", "order_beacon"]], ["grain", 1800.0, 0.58, 45.0, ["qiblai_prismarchy"]]],
			"imports": [["wax", 500.0, 2.10, 14.0], ["sulfur", 600.0, 1.65, 10.0], ["tea", 360.0, 7.20, 8.0], ["kerosene", 500.0, 2.40, 10.0]],
			"objective": {"id": "fe.rift_watch", "title": "Operate East-Volcano Mirror Watch Over Lizardmen Rift Approaches", "kind": "frontier_intel", "level": "transnational", "target_id": "xanadu_sultanate", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "qiblai", "goal": 80.0, "daily_budget_talents": 1.6},
		},
		{
			"id": "order_history_monks", "spoke": 1, "color": "Saffron", "weekday": "Double Dark Only (91-Day Cycle)",
			"people": "historians", "tier": "monk", "leader_title": "Saffron Prismarch-Abbot of HM-03",
			"manpower": 630,
			"props": [
				{"id": "qb.monastery.1.saffron", "name": "Spoke 1 Saffron Great Monastery (HM-03) & Mandala Presses", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:1:saffron", "qb.mandala_press", "qb.almanacs"], "area_m2": 15100.0, "headcount": 300, "value_talents": 9600.0, "upkeep_talents_day": 1.6},
				{"id": "th.hm04_gallery", "name": "Theodiga HM-04 Archive & Bore Co-Cataloguing Wing", "settlement_id": "theodiga_city", "kind": "archive_chapter", "lot_ids": ["rd:hm04_gallery"], "area_m2": 3200.0, "headcount": 36, "value_talents": 3400.0, "upkeep_talents_day": 0.6},
				{"id": "sb.order_seal", "name": "Strongbow Leaning-Tower Seal-Watch & Nock Balloon Deck", "settlement_id": "strongbow", "kind": "seal_watch", "lot_ids": ["sb.order_seal"], "area_m2": 2400.0, "headcount": 30, "value_talents": 2900.0, "upkeep_talents_day": 0.5},
			],
			"stocks": {"grain": 2600.0, "timber": 1400.0, "lacquer": 180.0, "books": 620.0, "almanacs": 1800.0, "tea": 310.0, "candles": 260.0, "kerosene": 300.0},
			"lines": [
				{"id": "hm03.scripture_press", "name": "Saffron Mandala Woodblock Scripture & Chronicle Bindery", "settlement_id": "qiblai", "inputs": {"timber": 6.0, "lacquer": 0.6}, "outputs": {"books": 6.8}, "daily_batches": 1.0},
				{"id": "hm03.almanac_press", "name": "Two-Moon Pilgrim & Double-Dark Almanac Press", "settlement_id": "qiblai", "inputs": {"timber": 4.0}, "outputs": {"almanacs": 23.0}, "daily_batches": 1.0},
			],
			"exports": [["books", 240.0, 9.60, 8.0, ["qiblai_prismarchy", "erehwon", "rare_devisers", "yuni_merchants_guild"]], ["almanacs", 600.0, 2.40, 24.0, ["qiblai_prismarchy", "two_horns", "erehwon"]]],
			"imports": [["grain", 3000.0, 0.60, 48.0], ["timber", 1800.0, 0.78, 18.0], ["lacquer", 220.0, 6.40, 4.0], ["tea", 380.0, 7.20, 7.0]],
			"objective": {"id": "hm03.borehole47_and_lc06_audit", "title": "Audit LC-06 1/8 Oil Tithe & Catalogue Borehole #47 / Theodiga Relics", "kind": "archival_audit", "level": "transnational", "target_id": "yuni_geomancers", "beneficiary_id": "longsong_monastery", "settlement_id": "qiblai", "goal": 91.0, "daily_budget_talents": 2.0},
		},
		{
			"id": "order_beacon", "spoke": 2, "color": "Gold", "weekday": "Sande (Day 0)",
			"people": "xanadu", "tier": "monk_beacon", "leader_title": "Gold Prismarch of the Unbroken Beacon",
			"manpower": 600,
			"props": [
				{"id": "qb.monastery.2.gold", "name": "Spoke 2 Gold Great Monastery, Married Chapel & Prayer-Wheel Foundry", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:2:gold", "qb.wheels"], "area_m2": 14900.0, "headcount": 300, "value_talents": 9100.0, "upkeep_talents_day": 1.5},
				{"id": "xan.beacon", "name": "Yellow Monastery Head House & Refurbished Ancient Rift Beacon (march.e)", "settlement_id": "erehwon", "kind": "head_monastery", "lot_ids": ["march.e", "bc.terraces"], "area_m2": 12600.0, "headcount": 300, "value_talents": 8400.0, "upkeep_talents_day": 1.3},
			],
			"stocks": {"grain": 2500.0, "copper": 920.0, "gold": 14.5, "wheels": 140.0, "goldwork": 62.0, "kerosene": 460.0, "tea": 240.0, "candles": 220.0},
			"lines": [
				{"id": "bc.kora_wheels", "name": "Gilt-Copper Kora Prayer-Wheel Works", "settlement_id": "qiblai", "inputs": {"copper": 12.0, "gold": 0.06}, "outputs": {"wheels": 3.0}, "daily_batches": 1.0},
				{"id": "bc.liturgical_gilding", "name": "Beacon Liturgical Goldsmiths' Bench", "settlement_id": "qiblai", "inputs": {"gold": 0.14}, "outputs": {"goldwork": 1.4}, "daily_batches": 1.0},
			],
			"exports": [["wheels", 60.0, 18.0, 3.2, ["qiblai_prismarchy", "gateway_caravan_pool", "erehwon"]], ["goldwork", 28.0, 32.0, 1.6, ["qiblai_prismarchy", "yuni_merchants_guild", "gateway_caravan_pool"]]],
			"imports": [["copper", 1100.0, 4.40, 16.0], ["gold", 18.0, 190.0, 0.30], ["grain", 2900.0, 0.60, 45.0], ["kerosene", 600.0, 2.40, 12.0]],
			"objective": {"id": "bc.ancient_rift_lamp", "title": "Fuel & Tend the Refurbished Ancient High-Intensity Rift Beacon", "kind": "sacred_ritual", "level": "intra_national", "target_id": "xanadu_sultanate", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "erehwon", "goal": 85.0, "daily_budget_talents": 1.8},
		},
		{
			"id": "order_viridian_thought", "spoke": 3, "color": "Green", "weekday": "Tarsde (Day 4)",
			"people": "xanadu", "tier": "monk_viridian", "leader_title": "Green Prismarch of Viridian Thought",
			"manpower": 880,
			"props": [
				{"id": "qb.monastery.3.green", "name": "Spoke 3 Green Great Monastery, Married Chapel & Tea-Steeping Cloister", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:3:green"], "area_m2": 15000.0, "headcount": 300, "value_talents": 8600.0, "upkeep_talents_day": 1.4},
				{"id": "qb.viridian", "name": "Scarp Mist-Slope Head Monastery & 40 t/yr Spring-Flush Tea Estate", "settlement_id": "kirstabal", "kind": "head_monastery_estate", "lot_ids": ["qb.viridian"], "area_m2": 48000.0, "headcount": 400, "value_talents": 12800.0, "upkeep_talents_day": 1.6},
				{"id": "sviridvill01", "name": "Mist-Gardan Valley Rice & Tea Village", "settlement_id": "kirstabal", "kind": "temple_estate", "lot_ids": ["sviridvill01"], "area_m2": 19000.0, "headcount": 180, "value_talents": 4200.0, "upkeep_talents_day": 0.5},
			],
			"stocks": {"tea": 4600.0, "grain": 3800.0, "cacao": 920.0, "pottery": 440.0, "salt": 360.0, "tools": 220.0},
			"lines": [
				{"id": "vt.mist_tea_estate", "name": "Viridian Mist-Slope Tea Gardens & Firing Pans (40 t/yr)", "settlement_id": "kirstabal", "inputs": {}, "outputs": {"tea": 110.0, "grain": 42.0}, "daily_batches": 1.0},
			],
			"exports": [["tea", 1400.0, 6.80, 108.0, ["qiblai_prismarchy", "xanadu_sultanate", "yuni_merchants_guild", "two_horns", "order_flashing_eye", "order_history_monks", "order_violet_storm", "order_white_lily"]]],
			"imports": [["grain", 4200.0, 0.60, 42.0], ["pottery", 640.0, 2.20, 14.0], ["salt", 500.0, 0.95, 10.0], ["tools", 300.0, 3.50, 6.0]],
			"objective": {"id": "vt.spring_flush_convoy", "title": "Expand Scarp Mist-Slope Tea Terraces & Lower-Lake Barge Shipments", "kind": "trade_expansion", "level": "intra_national", "target_id": "kirstabal", "beneficiary_id": "kirstabal", "settlement_id": "qiblai", "goal": 95.0, "daily_budget_talents": 2.1},
		},
		{
			"id": "order_iridescent_flow", "spoke": 4, "color": "Turquoise", "weekday": "Vensde (Day 3)",
			"people": "xanadu", "tier": "monk_iridescent", "leader_title": "Turquoise Prismarch of the Iridescent Flow",
			"manpower": 540,
			"props": [
				{"id": "qb.monastery.4.turquoise", "name": "Spoke 4 Turquoise Great Monastery, Married Chapel & Kashi Glaze Kilns", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:4:turquoise"], "area_m2": 14850.0, "headcount": 300, "value_talents": 8300.0, "upkeep_talents_day": 1.4},
				{"id": "if.alph_watermills", "name": "Sacred River Alph Cataract Mills & Opal-Phord Shrine House", "settlement_id": "gihon", "kind": "hydraulic_estate", "lot_ids": ["sopalford01.han"], "area_m2": 14200.0, "headcount": 240, "value_talents": 6100.0, "upkeep_talents_day": 1.0},
			],
			"stocks": {"pottery": 2200.0, "glass": 780.0, "charcoal": 1100.0, "cookingoil": 480.0, "grain": 2700.0, "tea": 240.0, "salt": 260.0},
			"lines": [
				{"id": "if.kashi_pottery_kilns", "name": "Turquoise Kashi Tile & Tea-Jar Glaze Kilns", "settlement_id": "qiblai", "inputs": {"charcoal": 14.0, "glass": 3.0}, "outputs": {"pottery": 38.0}, "daily_batches": 1.0},
				{"id": "if.cataract_olive_press", "name": "Cataract Water-Wheel Olive & Grain Mill", "settlement_id": "qiblai", "inputs": {}, "outputs": {"cookingoil": 7.5}, "daily_batches": 1.0},
			],
			"exports": [["pottery", 800.0, 2.10, 36.0, ["order_viridian_thought", "order_white_lily", "qiblai_prismarchy", "erehwon"]], ["cookingoil", 220.0, 3.80, 7.0, ["qiblai_prismarchy", "xanadu_sultanate"]]],
			"imports": [["charcoal", 1500.0, 0.90, 18.0], ["glass", 950.0, 2.90, 8.0], ["grain", 3100.0, 0.60, 40.0], ["tea", 320.0, 7.20, 6.0]],
			"objective": {"id": "if.mandala_canal_sluices", "title": "Maintain Qiblai Six-Terrace Sacred Canal Sluices & Ghat Steps", "kind": "kora_waqf", "level": "intra_settlement", "target_id": "qiblai_prismarchy", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "qiblai", "goal": 80.0, "daily_budget_talents": 1.5},
		},
		{
			"id": "order_azure_dream", "spoke": 5, "color": "Blue", "weekday": "Sa'arde (Day 6)",
			"people": "xanadu", "tier": "monk_azure", "leader_title": "Blue Prismarch of the Azure Dream",
			"manpower": 1204,
			"props": [
				{"id": "qb.monastery.5.blue", "name": "Spoke 5 Blue Great Monastery, Married Chapel & Sky-Wheel Observatory", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:5:blue"], "area_m2": 14950.0, "headcount": 300, "value_talents": 8500.0, "upkeep_talents_day": 1.4},
				{"id": "lk.great_isle", "name": "Gret-Ail Head Monastery, Summit Station Watch & 3 Island Villages", "settlement_id": "erehwon", "kind": "head_monastery_island", "lot_ids": ["lk.great-isle", "lk.great-isle-west", "lk.great-isle-north", "lk.great-isle-east"], "area_m2": 52000.0, "headcount": 904, "value_talents": 11400.0, "upkeep_talents_day": 1.5},
			],
			"stocks": {"fish": 3400.0, "lenses": 180.0, "moonglass": 340.0, "almanacs": 640.0, "grain": 2900.0, "salt": 520.0, "tea": 260.0},
			"lines": [
				{"id": "ad.great_isle_fishery", "name": "Gret-Ail & Island Cove Salted-Fish Curing Racks", "settlement_id": "erehwon", "inputs": {"salt": 4.5}, "outputs": {"fish": 72.0}, "daily_batches": 1.0},
				{"id": "ad.observatory_optics", "name": "Broken-Wheel Telescopic Lens & Star-Table Bench", "settlement_id": "qiblai", "inputs": {"moonglass": 2.4}, "outputs": {"lenses": 1.8, "almanacs": 5.0}, "daily_batches": 1.0},
			],
			"exports": [["fish", 1200.0, 1.35, 68.0, ["erehwon", "qiblai_prismarchy", "pher"]], ["lenses", 75.0, 16.5, 1.8, ["rare_devisers", "xanadu_sultanate", "yuni_geomancers"]]],
			"imports": [["moonglass", 460.0, 7.60, 4.0], ["salt", 700.0, 0.95, 10.0], ["grain", 3400.0, 0.60, 46.0], ["tea", 340.0, 7.20, 6.0]],
			"objective": {"id": "ad.pher_pilgrim_launches", "title": "Operate Pher-to-Gret-Ail 26 km Pilgrim Launch Ferry & Sky Tables", "kind": "sacred_ritual", "level": "intra_national", "target_id": "pher", "beneficiary_id": "pher", "settlement_id": "erehwon", "goal": 85.0, "daily_budget_talents": 1.7},
		},
		{
			"id": "order_violet_storm", "spoke": 6, "color": "Violet", "weekday": "Firaide (Day 5)",
			"people": "xanadu", "tier": "monk_violet_storm", "leader_title": "Violet Prismarch-Marshal of the Tempest",
			"manpower": 1040,
			"props": [
				{"id": "qb.monastery.6.violet", "name": "Spoke 6 Violet Great Monastery, Married Chapel & Kora Staff-Dojo", "settlement_id": "qiblai", "kind": "spoke_monastery", "lot_ids": ["qb:chapel:6:violet"], "area_m2": 14900.0, "headcount": 300, "value_talents": 8400.0, "upkeep_talents_day": 1.4},
				{"id": "xan.tempest", "name": "House of the Tempest Central Monastery (West Arm, 181 Warhorses)", "settlement_id": "gihon", "kind": "head_monastery_fort", "lot_ids": ["xan.tempest", "tp.terraces", "tp.meadows"], "area_m2": 36000.0, "headcount": 600, "value_talents": 13200.0, "upkeep_talents_day": 2.0},
				{"id": "xan.gihon.violet", "name": "Gihon Daughter Monastery of Sword & Bow", "settlement_id": "gihon", "kind": "daughter_monastery", "lot_ids": ["xan.gihon.violet"], "area_m2": 6800.0, "headcount": 140, "value_talents": 4100.0, "upkeep_talents_day": 0.7},
			],
			"stocks": {"fodder": 9600.0, "grain": 4200.0, "iron": 420.0, "timber": 640.0, "arms": 190.0, "tools": 260.0, "medicine": 95.0, "tea": 280.0},
			"lines": [
				{"id": "vs.tempest_meadows", "name": "West-Arm Crest Hay Meadows & Terrace Barley", "settlement_id": "gihon", "inputs": {}, "outputs": {"fodder": 165.0, "grain": 48.0}, "daily_batches": 1.0},
				{"id": "vs.monk_armoury", "name": "Tempest Iron-Shod Staff, Bow & Sabre Armoury (Zero Gunpowder)", "settlement_id": "qiblai", "inputs": {"iron": 3.0, "timber": 3.0}, "outputs": {"arms": 2.4}, "daily_batches": 1.0},
			],
			"exports": [["fodder", 4800.0, 0.42, 95.0, ["two_horns", "gihon"]], ["arms", 90.0, 16.0, 2.0, ["xanadu_sultanate", "gihon"]]],
			"imports": [["grain", 5000.0, 0.60, 62.0], ["iron", 540.0, 3.80, 6.0], ["medicine", 140.0, 11.0, 2.5], ["tea", 360.0, 7.20, 7.0]],
			"objective": {"id": "vs.pilgrim_and_march_patrol", "title": "Patrol Gold-March Raid Corridors & Cataract Portage Pilgrim Roads", "kind": "frontier_defense", "level": "intra_national", "target_id": "gihon", "beneficiary_id": "gihon", "settlement_id": "gihon", "goal": 85.0, "daily_budget_talents": 1.9},
		},
		{
			"id": "order_white_lily", "spoke": 7, "color": "White", "weekday": "Mande (Day 1)",
			"people": "xanadu", "tier": "monk_white_lily", "leader_title": "White Prismarch-Archphysician of the Lily",
			"manpower": 690,
			"props": [
				{"id": "qb.monastery.7.white", "name": "Spoke 7 White Great Monastery, Married Chapel & Qiblai Grand Hospital", "settlement_id": "qiblai", "kind": "spoke_monastery_hospital", "lot_ids": ["qb:chapel:7:white"], "area_m2": 16400.0, "headcount": 400, "value_talents": 9800.0, "upkeep_talents_day": 1.8},
				{"id": "qb.white.kirstabal", "name": "Kirstabal Sky-Poppy Latex Drying House (1/20 Share + 200 qud Fee)", "settlement_id": "kirstabal", "kind": "latex_refinery_house", "lot_ids": ["qb.white.kirstabal"], "area_m2": 7400.0, "headcount": 150, "value_talents": 6200.0, "upkeep_talents_day": 0.9},
				{"id": "qb.white.gihon", "name": "Gihon Daughter Physic Monastery & Infirmary", "settlement_id": "gihon", "kind": "daughter_monastery", "lot_ids": ["qb.white.gihon"], "area_m2": 6400.0, "headcount": 140, "value_talents": 3900.0, "upkeep_talents_day": 0.7},
			],
			"stocks": {"latex": 1600.0, "opium": 540.0, "medicine": 480.0, "honey": 620.0, "dairy": 780.0, "pottery": 320.0, "grain": 2800.0, "tea": 260.0},
			"lines": [
				{"id": "wl.kirstabal_latex", "name": "Kirstabal Sky-Poppy Latex Drying Racks & Physic Compounding", "settlement_id": "kirstabal", "inputs": {"latex": 22.0, "honey": 2.5}, "outputs": {"opium": 14.0, "medicine": 6.5}, "daily_batches": 1.0},
			],
			"exports": [["opium", 220.0, 14.5, 13.0, ["gateway_caravan_pool", "two_horns", "kirstabal"]], ["medicine", 180.0, 10.5, 6.0, ["qiblai_prismarchy", "order_violet_storm", "yuni_merchants_guild", "erehwon"]]],
			"imports": [["latex", 2000.0, 4.20, 26.0], ["honey", 760.0, 3.20, 8.0], ["dairy", 900.0, 1.25, 14.0], ["pottery", 420.0, 2.20, 6.0], ["grain", 3200.0, 0.60, 42.0]],
			"objective": {"id": "wl.public_hospital_alms", "title": "Run Free Rainbow-Kora Physic Wards & Honey-Milk Alms Clinics", "kind": "pilgrim_clinic", "level": "intra_settlement", "target_id": "qiblai_prismarchy", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "qiblai", "goal": 75.0, "daily_budget_talents": 2.2},
		},
	]

	var prismarchy_seats: Array = []
	for spec: Dictionary in order_specs:
		var oid := str(spec["id"])
		var o := w.get_org(oid)
		o.suzerain_id = "qiblai_prismarchy"
		o.seat_share = 0.125 # Exact 1/8 governing vote & 1/8 municipal + oil-tithe dividend!
		o.home_nation_id = "xanadu_sultanate"
		o.money_account_id = oid + "_treasury"
		for p_spec: Dictionary in (spec["props"] as Array):
			o.add_property(p_spec)
		o.populate_roster("qiblai", [
			{"rank": "leader", "role": "prismarch", "title": str(spec["leader_title"]), "culture": o.culture, "people": str(spec["people"]), "tier": str(spec["tier"]), "count": 1, "stipend_qud_day": 6.0},
			{"rank": "officer", "role": "prior_steward", "title": "%s Prior & Estate Bursar" % str(spec["color"]), "culture": o.culture, "people": str(spec["people"]), "tier": str(spec["tier"]), "count": 3, "stipend_qud_day": 2.5},
			{"rank": "member", "role": "choir_monk", "title": "%s Liturgical & Craft Monk" % str(spec["color"]), "culture": o.culture, "people": str(spec["people"]), "tier": str(spec["tier"]), "count": 12, "stipend_qud_day": 0.9},
			{"rank": "worker", "role": "lay_artisan", "title": "%s Estate Lay Artisan" % str(spec["color"]), "culture": "xanadu", "people": "xanadu", "tier": "town", "count": 6, "stipend_qud_day": 0.75},
		], int(spec["manpower"]))
		o.seed_inventory(spec["stocks"] as Dictionary)
		for ln: Dictionary in (spec["lines"] as Array):
			o.add_production_line(ln)
		for ex: Array in (spec["exports"] as Array):
			o.set_export(str(ex[0]), float(ex[1]), float(ex[2]), float(ex[3]), ex[4] as Array)
		for im: Array in (spec["imports"] as Array):
			o.set_import(str(im[0]), float(im[1]), float(im[2]), float(im[3]))
		o.add_objective(spec["objective"] as Dictionary)

		KSimFaction.establish_treaty(o, qp, "prismarchy_seat", 30.0)
		KSimFaction.establish_treaty(o, xs, "fealty_esteem", 18.0)
		o.set_diplomatic_stance("qiblai_prismarchy", "intra_settlement", "governing_eighth_seat", "1/8 Vote & 1/8 Revenue Share (" + str(spec["weekday"]) + ")")
		o.set_diplomatic_stance("xanadu_sultanate", "intra_national", "suzerain_ninth_honor_seat", "Gifts of Fealty & Esteem")

		var ldr := o.leader_record()
		o.configure_governance({
			"model": "MONASTIC_CHAPTER",
			"leader_title": str(spec["leader_title"]),
			"leader_name": str(ldr.get("name", "")),
			"council_title": "%s Spoke %d Chapter & Estate Bursary" % [str(spec["color"]), int(spec["spoke"])],
			"quorum_share": 0.6,
			"succession_rule": "chapter_conclave_acclamation",
			"dividend_rule": "reinvest_in_estates_rituals_and_waqf",
			"rainbow_temple_schedule": str(spec["weekday"]),
			"seats": [
				{"seat_no": 1, "org_id": oid, "holder_name": str(ldr.get("name", "")), "title": str(spec["leader_title"]), "vote_weight": 1.0, "dividend_share": 1.0, "status": "active"},
			],
			"active_motion": "Fulfill %s Sacred Rule & Balance Estate Stores" % str(spec["weekday"]),
		})
		prismarchy_seats.append({
			"seat_no": int(spec["spoke"]) + 1,
			"spoke": int(spec["spoke"]),
			"color": str(spec["color"]),
			"org_id": oid,
			"holder_name": str(ldr.get("name", "")),
			"title": str(spec["leader_title"]),
			"vote_weight": 0.125,
			"dividend_share": 0.125,
			"rainbow_day": str(spec["weekday"]),
			"status": "voting_prismarch",
		})

	# Mutual sister-order collegial relations across all 8 spokes
	for i in range(EIGHT_ORDER_IDS.size()):
		for j in range(i + 1, EIGHT_ORDER_IDS.size()):
			var oa := w.get_org(str(EIGHT_ORDER_IDS[i]))
			var ob := w.get_org(str(EIGHT_ORDER_IDS[j]))
			KSimFaction.establish_treaty(oa, ob, "mandala_concord", 20.0)
			oa.set_diplomatic_stance(ob.id, "intra_settlement", "sister_prismarchy_order", "Eight-Spoke Mandala Concord")
			ob.set_diplomatic_stance(oa.id, "intra_settlement", "sister_prismarchy_order", "Eight-Spoke Mandala Concord")

	# Add the Canonical Empty 9th Honor Seat reserved for the Sultan of `'Xanadu Sultanate'`!
	var sultan_ldr := xs.leader_record()
	prismarchy_seats.append({
		"seat_no": 9,
		"spoke": -1,
		"color": "Imperial Gold-on-Crimson",
		"org_id": "xanadu_sultanate",
		"holder_name": str(sultan_ldr.get("name", "Sultan of Xanadu")) + " (Empty Honor Throne)",
		"title": "Suzerain Ninth Seat of Honor (Never Occupied in Ordinary Council)",
		"vote_weight": 0.0,
		"dividend_share": 0.0,
		"rainbow_day": "Annual Fealty & Esteem Exchange",
		"status": "empty_suzerain_honor_seat",
	})

	qp.configure_governance({
		"model": "EIGHTFOLD_PRISMARCHY",
		"leader_title": "Presiding Arch-Prismarch (Primus Inter Pares of 8 Orders)",
		"council_title": "Grand Prismatic Council of Eight Orders (+ Empty 9th Sultan Seat)",
		"quorum_share": 0.625,         # 5/8 Orders required for ordinary decrees
		"charter_quorum_share": 0.750, # 6/8 Orders required for foreign charters (LC-06, A'yan Bourse)
		"succession_rule": "rotating_eight_spoke_primacy",
		"dividend_rule": "strict_one_eighth_per_order_after_municipal_reserve",
		"seats": prismarchy_seats,
		"active_motion": str((PRISMARCHY_MOTIONS[0] as Dictionary)["title"]),
	})
	qp.set_diplomatic_stance("xanadu_sultanate", "intra_national", "autonomous_sacred_mandala_ninth_honor_seat", "Gifts of Fealty & Esteem", 34.0)
	qp.set_diplomatic_stance("yuni_geomancers", "transnational", "lc06_oil_concession_granter", "10% Oil Tithe + 20% Local Fuel Discount", 24.0)
	qp.set_diplomatic_stance("yuni_merchants_guild", "transnational", "west_bench_ayan_mission_host", "5% Gate Customs & Convocation School", 22.0)
	qp.set_diplomatic_stance("two_horns", "transnational", "caravan_and_muster_charter", "Qiblai Muster Court & Catch Brokerage", 22.0)
	qp.add_objective({"id": "qp.mandala_electrification", "title": "Electrify Six-Terrace Mandala Avenues & Kora Prayer-Wheel Arcades", "kind": "kora_waqf", "level": "intra_settlement", "target_id": "order_beacon", "beneficiary_id": "order_beacon", "settlement_id": "qiblai", "goal": 85.0, "daily_budget_talents": 3.0})
	qp.add_objective({"id": "qp.rainbow_ritual_calendar", "title": "Sustain Seven-Weekday Monastery Commons & Double-Dark Sacred Vigil", "kind": "sacred_ritual", "level": "intra_settlement", "target_id": "order_white_lily", "beneficiary_id": "order_white_lily", "settlement_id": "qiblai", "goal": 91.0, "daily_budget_talents": 2.5})


static func _configure_yuni_and_foreign_missions(
	w: KSimWorldPolities,
	yuni_conv: KSimOrganization,
	yuni_m: KSimOrganization,
	dalab_m: KSimOrganization
) -> void:
	var qp := w.get_org("qiblai_prismarchy")
	var xs := w.get_org("xanadu_sultanate")
	var yg := w.get_org("yuni_geomancers")

	# A. Geomancer Technate (`yuni_geomancers`) — independent semi-mystical ley-line & petroleum order!
	yg.display_name = "Geomancer Technate (LC-06 Qiblai Oil Concession & Shingkha/Locus)"
	yg.org_scope = "foreign_technate"
	yg.home_nation_id = "yuni_convocation"
	yg.money_account_id = "geomancer_concession_treasury"
	yg.treasury_talents = maxf(yg.treasury_talents, 10600.0)
	yg.opening_treasury_talents = yg.treasury_talents

	yg.add_property({"id": "qc.lc06_oilfield", "name": "Qiblai West-Bench Oil Concession LC-06 (12 Pumpjacks, Cracking Retort & Blowout Cellar)", "settlement_id": "qiblai", "kind": "oil_concession", "lot_ids": ["oil:refinery", "oil:chapterhouse", "oil:fuel_station", "oil:well0..11"], "area_m2": 59800.0, "headcount": 260, "value_talents": 18400.0, "upkeep_talents_day": 3.2, "charter_status": "lc06_20pct_sultan_10pct_prismarchy"})
	yg.add_property({"id": "qc.geomancer_chapter", "name": "Basalt Ley-Line Chapterhouse & Starfish Carbide Bit Vault", "settlement_id": "qiblai", "kind": "chapterhouse", "lot_ids": ["oil:chapterhouse"], "area_m2": 1800.0, "headcount": 40, "value_talents": 6200.0, "upkeep_talents_day": 0.9, "charter_status": "ruling_70_guarded"})

	yg.populate_roster("qiblai", [
		{"rank": "leader", "role": "chief_diviner", "title": "Chief Ley-Line Diviner & Concession Master", "culture": "yuni", "people": "yuni", "tier": "geomancer", "sex": "m", "count": 1, "stipend_qud_day": 9.0},
		{"rank": "officer", "role": "retort_master", "title": "Fractional Retort & Starfish Bit Warden", "culture": "yuni", "people": "yuni", "tier": "geomancer", "count": 4, "stipend_qud_day": 3.6},
		{"rank": "member", "role": "ley_surveyor", "title": "Sub-Salt Strata & Seismograph Diviner", "culture": "yuni", "people": "yuni", "tier": "geomancer", "count": 6, "stipend_qud_day": 2.2},
		{"rank": "worker", "role": "rig_roughneck", "title": "West-Bench Rig & Tank-Wagon Crewman", "culture": "yuni", "people": "yuni", "tier": "peasant", "count": 18, "stipend_qud_day": 1.1},
		{"rank": "guard", "role": "vault_sentinel", "title": "Ruling #70 Bit-Vault Sentinel", "culture": "yuni", "people": "yuni", "tier": "sentinel", "count": 3, "stipend_qud_day": 1.6},
	], 300)

	yg.seed_inventory({
		"petroleum": 6400.0, "kerosene": 3200.0, "petrol": 1800.0, "lubricant": 1100.0, "bitumen": 2100.0,
		"iron": 960.0, "tools": 540.0, "grain": 2200.0, "tea": 220.0,
	})
	# 400,000 kg/yr crude (~1,096 kg/day): 70% retained after 20% Sultan + 10% Prismarchy raw oil split, cracked into 4 distillates:
	yg.add_production_line({
		"id": "qc.twelve_pumpjacks", "name": "LC-06 Sub-Salt Starfish Rotary Wells (400 t/yr Crude)",
		"settlement_id": "qiblai", "inputs": {}, "outputs": {"petroleum": 1096.0}, "daily_batches": 1.0,
	})
	yg.add_production_line({
		"id": "qc.cracking_retort", "name": "Four-Cut Fireclay Fractional Cracking Still-House",
		"settlement_id": "qiblai", "inputs": {"petroleum": 520.0},
		"outputs": {"kerosene": 234.0, "petrol": 130.0, "bitumen": 104.0, "lubricant": 52.0},
		"daily_batches": 1.0,
	})
	yg.set_export("kerosene", 900.0, 2.20, 180.0, ["qiblai_prismarchy", "xanadu_sultanate", "order_beacon", "order_flashing_eye", "gateway_caravan_pool"])
	yg.set_export("petrol", 500.0, 2.60, 110.0, ["gateway_caravan_pool", "yuni_convocation"])
	yg.set_export("lubricant", 350.0, 3.10, 45.0, ["rare_devisers", "strongbow", "gateway_caravan_pool"])
	yg.set_export("bitumen", 600.0, 1.15, 85.0, ["qiblai_prismarchy", "erehwon"])
	yg.set_export("petroleum", 1800.0, 1.50, 190.0, ["gateway_caravan_pool"])
	yg.set_import("iron", 1200.0, 3.80, 16.0)
	yg.set_import("tools", 700.0, 3.50, 12.0)
	yg.set_import("grain", 2600.0, 0.60, 48.0)

	yg.configure_governance({
		"model": "GEOMANCER_LODGE_CHAPTER",
		"leader_title": "Chief Diviner-Geologist of LC-06",
		"council_title": "Shingkha-Locus Chapterhouse & Ruling #70 Bit Custody Circle",
		"quorum_share": 0.67,
		"succession_rule": "senior_strata_diviner_investiture",
		"dividend_rule": "locus_remittance_and_deep_bore_reserve",
		"active_motion": "Guard Starfish Drill-Bit Monopoly & Probe Borehole #47 Anomaly",
	})
	KSimFaction.establish_treaty(yg, qp, "trade_charter", 24.0) # LC-06 Concession Charter
	KSimFaction.establish_treaty(yg, xs, "trade_charter", 18.0) # 20% Royal Oil Licence
	KSimFaction.establish_treaty(yg, yuni_conv, "homeland_compact", 32.0)
	KSimFaction.establish_treaty(yg, yuni_m, "escort_pact", 22.0) # Fellow Yuni countrymen sharing bathhouse & Catch convoys!
	yg.set_diplomatic_stance("qiblai_prismarchy", "transnational", "lc06_concessionaire", "10% Oil Tithe + 20% Local Fuel Discount")
	yg.set_diplomatic_stance("xanadu_sultanate", "transnational", "licensed_oil_operator", "20% Royal Oil Licence for Town Dynamos")
	yg.set_diplomatic_stance("yuni_merchants_guild", "transnational", "cordial_countrymen_commercial_rivals", "Shared Homeland & Bathhouse; Dynamo vs Kerosene Friction")
	yg.add_objective({"id": "yg.borehole47_seal", "title": "Contain Borehole #47 Living-Grout Stratum & Expand Naphtha Convoys", "kind": "subsurface_survey", "level": "transnational", "target_id": "yuni_convocation", "beneficiary_id": "qiblai_prismarchy", "settlement_id": "qiblai", "goal": 100.0, "daily_budget_talents": 2.4})

	# B. Yuni Merchants' Guild (`yuni_merchants_guild`) — completely independent *A'yan* commercial & diplomatic mission!
	yuni_m.home_nation_id = "yuni_convocation"
	yuni_m.suzerain_id = "yuni_convocation"
	yuni_m.money_account_id = "yuni_mission_treasury"
	yuni_m.add_property({"id": "qc.yuni_cloister", "name": "Yuni Parabolic Trencadis Cloister, A'yan Bourse & 22 m Bell Tower", "settlement_id": "qiblai", "kind": "foreign_trade_mission", "lot_ids": ["oil:mission_gate", "oil:mission_school", "oil:mission_bell", "oil:mission_bath"], "area_m2": 36750.0, "headcount": 64, "value_talents": 14600.0, "upkeep_talents_day": 2.4, "charter_status": "diplomatic_trade_enclave"})

	yuni_m.populate_roster("qiblai", [
		{"rank": "leader", "role": "legate_technate", "title": "Yuni Legate-Technate at Qiblai", "culture": "yuni", "people": "yuni", "tier": "yuni_hero_qiblai_legate", "sex": "f", "count": 1, "stipend_qud_day": 10.0},
		{"rank": "officer", "role": "ayan_syndic", "title": "A'yan Guild Syndic & Bourse Factor", "culture": "yuni", "people": "yuni", "tier": "yun_ayan_guild_syndic", "count": 4, "stipend_qud_day": 4.0},
		{"rank": "member", "role": "school_dynamo", "title": "Convocation Gate-Capital Teacher & Dynamo Fitter", "culture": "yuni", "people": "yuni", "tier": "trade", "count": 5, "stipend_qud_day": 2.0},
		{"rank": "worker", "role": "bath_healer", "title": "Tadelakt Bathhouse-Infirmary & Qanat Tender", "culture": "yuni", "people": "yuni", "tier": "peasant", "count": 6, "stipend_qud_day": 1.1},
		{"rank": "guard", "role": "rifle_escort", "title": "Yuni Convocation Rifle Escort", "culture": "yuni", "people": "yuni", "tier": "trooper", "count": 8, "stipend_qud_day": 1.5},
	], 85)

	yuni_m.seed_inventory({
		"salt": 4800.0, "iron": 2600.0, "arms": 220.0, "powder": 1400.0, "wine": 1100.0,
		"tools": 680.0, "tea": 420.0, "saffron": 45.0, "brocade": 140.0, "opal": 22.0,
		"moonglass": 140.0, "lacquerware": 160.0, "grain": 1800.0,
	})
	# Gateway replenishment line representing inbound NE Yuni-road (`gate.yuni`) caravan arrivals funded by Yuni Convocation:
	yuni_m.add_production_line({
		"id": "ym.catch_caravan_landings", "name": "NE Geomancer-Road Yuni Caravan Landings (Salt, Iron, Powder & Arms)",
		"settlement_id": "qiblai", "inputs": {"tea": 12.0, "brocade": 2.0},
		"outputs": {"salt": 64.0, "iron": 28.0, "powder": 16.0, "arms": 3.0},
		"daily_batches": 1.0,
	})
	yuni_m.set_export("salt", 1400.0, 0.92, 55.0, ["qiblai_prismarchy", "order_viridian_thought", "order_azure_dream"])
	yuni_m.set_export("iron", 800.0, 3.65, 24.0, ["qiblai_prismarchy", "yuni_geomancers", "order_violet_storm"])
	yuni_m.set_export("powder", 450.0, 6.20, 18.0, ["xanadu_sultanate"])
	yuni_m.set_export("arms", 80.0, 17.0, 3.5, ["xanadu_sultanate"])
	yuni_m.set_import("tea", 900.0, 7.40, 26.0)
	yuni_m.set_import("brocade", 320.0, 22.0, 4.0)
	yuni_m.set_import("goldwork", 60.0, 34.0, 1.0)
	yuni_m.set_import("books", 120.0, 10.0, 2.0)

	yuni_m.configure_governance({
		"model": "AYAN_SYNDIC_BOURSE",
		"leader_title": "Legate-Technate of the Convocation",
		"council_title": "A'yan Bourse Syndics' Bench (with Elevated Third Emmo Chair)",
		"quorum_share": 0.6,
		"succession_rule": "convocation_appointment_and_syndic_ratification",
		"dividend_rule": "ayan_shareholder_remittance_and_dynamo_research",
		"active_motion": "Promote Oil-Free Copper Dynamos & Expand Catch Caravan Margin",
	})
	KSimFaction.establish_treaty(yuni_m, qp, "trade_charter", 22.0)
	KSimFaction.establish_treaty(yuni_m, xs, "trade_charter", 16.0)
	KSimFaction.establish_treaty(yuni_m, yuni_conv, "vassalage", 38.0)
	KSimFaction.establish_treaty(yuni_m, w.get_org("two_horns"), "trade_charter", 20.0)
	yuni_m.set_diplomatic_stance("yuni_geomancers", "transnational", "cordial_countrymen_commercial_rivals", "Independent Budget & Yard; Shared Bathhouse & Caravan Escort")
	yuni_m.set_diplomatic_stance("qiblai_prismarchy", "transnational", "accredited_trade_mission", "5% West-Gate Customs & Convocation School")
	yuni_m.set_diplomatic_stance("two_horns", "transnational", "caravan_clearing_partner", "3% Two-Horns Trunk Brokerage")
	yuni_m.add_objective({"id": "ym.dynamo_and_vault_telemetry", "title": "Demonstrate Oil-Free Civic Dynamos & Track Grand Vault Dimming (1%->3%)", "kind": "tech_diplomacy", "level": "transnational", "target_id": "qiblai_prismarchy", "beneficiary_id": "two_horns", "settlement_id": "qiblai", "goal": 90.0, "daily_budget_talents": 2.0})

	# C. Dalab Gene-Priests' Bio-Hub at Thalaba (`dalab_bio_mission`)
	dalab_m.add_property({"id": "td.east_bench_biohub", "name": "Green Bench Dalab Trade Mission, Grafting Rotunda & Vat-Biogel Hall", "settlement_id": "thalaba", "kind": "foreign_bio_mission", "lot_ids": ["td:biohub_8zones"], "area_m2": 11544.0, "headcount": 60, "value_talents": 12400.0, "upkeep_talents_day": 1.8, "charter_status": "10pct_sultan_haul_licence"})
	dalab_m.populate_roster("thalaba", [
		{"rank": "leader", "role": "arch_biologist", "title": "Arch-Biologist Mission Head", "culture": "dalab", "people": "dalab", "tier": "priest", "sex": "f", "count": 1, "stipend_qud_day": 8.0},
		{"rank": "officer", "role": "genepriest", "title": "Vat-Fermenter & Caldera Genepriest", "culture": "dalab", "people": "dalab", "tier": "priest", "count": 5, "stipend_qud_day": 3.0},
		{"rank": "guard", "role": "dalab_giant", "title": "Dalab Patrol & Temple Giant", "culture": "dalab", "people": "dalab", "tier": "guard", "sex": "m", "count": 6, "stipend_qud_day": 2.2},
	], 70)
	dalab_m.seed_inventory({"sulfur": 640.0, "grain": 1400.0, "salt": 280.0, "hearthseed": 48.0, "wax": 2400.0, "medicine": 260.0})
	dalab_m.add_production_line({"id": "td.grove_and_vat", "name": "Godshearth Grove Wax/Hearthseed & Vat-Biogel Works", "settlement_id": "thalaba", "inputs": {"sulfur": 4.0, "grain": 8.0}, "outputs": {"medicine": 6.0, "wax": 22.0, "hearthseed": 0.4}, "daily_batches": 1.0})
	dalab_m.set_export("wax", 800.0, 2.00, 20.0, ["order_flashing_eye", "gateway_caravan_pool"])
	dalab_m.set_export("medicine", 100.0, 10.2, 5.0, ["thalaba", "erehwon"])
	dalab_m.configure_governance({"model": "GENEPRIEST_BIOCONCLAVE", "leader_title": "Arch-Biologist", "council_title": "Solar-Eye Genepriest Circle", "active_motion": "Harvest Hearthseed & Maintain Giant Hormone Rations"})
	KSimFaction.establish_treaty(dalab_m, xs, "trade_charter", 16.0)
	KSimFaction.establish_treaty(dalab_m, thalaba_org(w), "trade_charter", 22.0)


static func thalaba_org(w: KSimWorldPolities) -> KSimOrganization:
	return w.get_org("thalaba")


static func _configure_chartered_guilds(
	w: KSimWorldPolities,
	two_horns: KSimOrganization,
	golden_tears: KSimOrganization,
	salvagers: KSimOrganization,
	glaziers: KSimOrganization
) -> void:
	var xs := w.get_org("xanadu_sultanate")
	var qp := w.get_org("qiblai_prismarchy")
	var rd := w.get_org("rare_devisers")

	# A. Brotherhood of the Two Horns (`two_horns`)
	two_horns.home_nation_id = "xanadu_sultanate"
	two_horns.suzerain_id = "xanadu_sultanate"
	two_horns.money_account_id = "two_horns_clearinghouse"
	two_horns.add_property({"id": "th.erehwon_d7_hq", "name": "Grand Fondaco & Pass-Master's House of Tu Xorn-al-ab (Erehwon D7)", "settlement_id": "erehwon", "kind": "capital_fondaco_hq", "lot_ids": ["er:lm:1088"], "coords": Vector3(-701.0, 10.5, -2.0), "area_m2": 6256.0, "headcount": 54, "value_talents": 15800.0, "upkeep_talents_day": 2.4, "charter_status": "royal_fondaco_charter"})
	two_horns.add_property({"id": "th.strongbow_gatehouse", "name": "Strongbow Pass-Gate Operational House & Basalt-Mule Muster Court", "settlement_id": "strongbow", "kind": "pass_gate_hq", "lot_ids": ["horns.strongbow", "sb:hall_bourse"], "area_m2": 8400.0, "headcount": 300, "value_talents": 11200.0, "upkeep_talents_day": 2.0, "charter_status": "twins_pass_custody"})
	two_horns.add_property({"id": "th.qiblai_muster_court", "name": "Qiblai Xanadui Bourse & Mercenary/Caravan Muster Court", "settlement_id": "qiblai", "kind": "muster_bourse", "lot_ids": ["qb.venue.mercenary_bourse"], "area_m2": 2600.0, "headcount": 40, "value_talents": 5400.0, "upkeep_talents_day": 0.9, "charter_status": "prismarchy_factor_licence"})
	two_horns.add_property({"id": "th.provincial_factor_network", "name": "Theodiga, Kirstabal, Pher, Thalaba & Stair Split-Tally Factor Houses", "settlement_id": "theodiga_city", "kind": "factor_chain", "lot_ids": ["horns.theodiga", "horns.kirstabal", "horns.pher", "horns.thalaba", "horns.stair"], "area_m2": 5200.0, "headcount": 140, "value_talents": 6800.0, "upkeep_talents_day": 1.1, "charter_status": "chartered_network"})

	two_horns.populate_roster("erehwon", [
		{"rank": "leader", "role": "grand_dalil", "title": "Grand Dalil al-Qaranayn (Grand Pass-Master)", "culture": "xanadu", "people": "xanadu", "tier": "house_two_horns", "sex": "m", "count": 1, "stipend_qud_day": 11.0},
		{"rank": "officer", "role": "clearing_factor", "title": "Senior Split-Tally & Qud/Talent Clearing Factor", "culture": "xanadu", "people": "xanadu", "tier": "guild", "count": 5, "stipend_qud_day": 4.0},
		{"rank": "member", "role": "pass_guide", "title": "Sworn Twins Lava-Tube & Five-Stones Pass-Master", "culture": "xanadu", "people": "xanadu", "tier": "house_two_horns", "settlement_id": "strongbow", "count": 12, "stipend_qud_day": 2.4},
		{"rank": "worker", "role": "glyptodont_drover", "title": "Pack-Glyptodont & Basalt-Mule Drover", "culture": "xanadu", "people": "xanadu", "tier": "house_two_horns", "count": 8, "stipend_qud_day": 1.3},
		{"rank": "guard", "role": "muster_warden", "title": "Choke-Gauge & Mercenary Muster Warden", "culture": "xanadu", "people": "xanadu", "tier": "hired_musketeer", "count": 4, "stipend_qud_day": 1.7},
	], 480)

	two_horns.seed_inventory({
		"salt": 5400.0, "fodder": 4200.0, "grain": 3400.0, "tea": 900.0, "opium": 260.0,
		"casks": 320.0, "joinery": 480.0, "tools": 440.0, "almanacs": 280.0, "coin": 12000.0,
	})
	two_horns.add_production_line({
		"id": "th.twins_catch_hauls", "name": "Twins Split-Tally Caravan Hauls (Iziz & Dasri Salt/Iron Clearing)",
		"settlement_id": "strongbow", "inputs": {"fodder": 35.0, "tea": 8.0},
		"outputs": {"salt": 95.0, "tools": 14.0},
		"daily_batches": 1.0,
	})
	two_horns.set_export("salt", 1800.0, 0.88, 75.0, ["erehwon", "theodiga_city", "strongbow"])
	two_horns.set_export("tools", 180.0, 3.35, 12.0, ["strongbow", "gihon", "order_viridian_thought"])
	two_horns.set_import("fodder", 5200.0, 0.45, 55.0)
	two_horns.set_import("tea", 1200.0, 7.20, 18.0)
	two_horns.set_import("almanacs", 360.0, 2.50, 8.0)
	two_horns.set_import("opium", 360.0, 15.0, 6.0)

	two_horns.configure_governance({
		"model": "PASS_MASTER_BROTHERHOOD",
		"leader_title": "Grand Dalil al-Qaranayn",
		"council_title": "Tarsde Shifting-Pass Sanctuary Council (Erehwon & Strongbow Masters)",
		"quorum_share": 0.67,
		"succession_rule": "election_by_sworn_twins_pass_masters",
		"dividend_rule": "half_upfront_half_on_counterfoil_match",
		"active_motion": "Update Route A Dark-Tube Clearances & Reconcile Winter Tallies #114",
	})
	KSimFaction.establish_treaty(two_horns, xs, "trade_charter", 26.0)
	KSimFaction.establish_treaty(two_horns, qp, "trade_charter", 22.0)
	KSimFaction.establish_treaty(two_horns, w.get_org("strongbow"), "escort_pact", 30.0)
	KSimFaction.establish_treaty(two_horns, w.get_org("twins_pass"), "escort_pact", 34.0)
	KSimFaction.establish_treaty(two_horns, w.get_org("catch_bowl_nomads"), "escort_pact", 24.0)
	two_horns.set_diplomatic_stance("golden_tears", "intra_national", "chartered_house_rival", "D7 Shared Wall; Caravan Escort Competition", -18.0)
	two_horns.set_diplomatic_stance("rare_devisers", "intra_national", "stiff_expedition_freight_partner", "Across Fondaco Ave; Freight & Strongbow T3 Neighbours", 8.0)
	two_horns.add_objective({"id": "th.great_caravan_clearing", "title": "Clear 3% Trunk & 4% Twins Split-Tally Drafts Across Seven Stops", "kind": "caravan_clearing", "level": "transnational", "target_id": "erehwon", "beneficiary_id": "strongbow", "settlement_id": "erehwon", "goal": 90.0, "daily_budget_talents": 2.6})

	# B. House of the Rare Devisers (`rare_devisers`)
	rd.display_name = "House of the Rare Devisers"
	rd.culture = "xanadu"
	rd.org_scope = "chartered_house"
	rd.home_nation_id = "xanadu_sultanate"
	rd.suzerain_id = "xanadu_sultanate"
	rd.money_account_id = "rare_devisers_treasury"
	rd.treasury_talents = maxf(rd.treasury_talents, 13800.0)
	rd.opening_treasury_talents = rd.treasury_talents

	rd.add_property({"id": "rd.theodiga_bore_hq", "name": "Main Guildhouse, Assay Rotunda & Nine-Lamp Bore-to-Stair Licence Gate (Theodiga Canyon Floor)", "settlement_id": "theodiga_city", "kind": "main_guildhouse_hq", "lot_ids": ["devisers.theodiga", "bore:licence_gate"], "coords": Vector3(176.0, 0.0, 340.0), "area_m2": 7400.0, "headcount": 80, "value_talents": 16400.0, "upkeep_talents_day": 2.5, "charter_status": "royal_scrap_and_rarities_monopoly"})
	rd.add_property({"id": "rd.strongbow_t3_guildhouse", "name": "Strongbow T3 Western Ring Guildhouse & Sealed-Sector Delve Registry", "settlement_id": "strongbow", "kind": "arcology_guildhouse", "lot_ids": ["devisers.strongbow", "sbi:t3_devisers"], "area_m2": 2800.0, "headcount": 40, "value_talents": 7200.0, "upkeep_talents_day": 1.2, "charter_status": "royal_delve_licence"})
	rd.add_property({"id": "rd.erehwon_d7_fondaco", "name": "Erehwon D7 Chartered Fondaco & Scrap Artificers' Quarter", "settlement_id": "erehwon", "kind": "capital_fondaco", "lot_ids": ["er:lm:1090", "er:lm:1094", "er:lm:1095"], "coords": Vector3(-668.0, 35.9, 96.0), "area_m2": 4600.0, "headcount": 35, "value_talents": 8800.0, "upkeep_talents_day": 1.4, "charter_status": "royal_fondaco_charter"})
	rd.add_property({"id": "rd.thalaba_and_godshearth", "name": "Thalaba Expedition House & Godshearth Hot-Lake Summer Camp (exp.godshearth)", "settlement_id": "thalaba", "kind": "expedition_base", "lot_ids": ["devisers.thalaba", "exp.godshearth"], "area_m2": 9200.0, "headcount": 190, "value_talents": 9400.0, "upkeep_talents_day": 1.8, "charter_status": "10pct_haul_20pct_rarities_fifth"})

	rd.populate_roster("theodiga_city", [
		{"rank": "leader", "role": "arch_deviser", "title": "Arch-Deviser & Keeper of the Bore Licence", "culture": "xanadu", "people": "xanadu", "tier": "rare_deviser_theodiga", "sex": "f", "count": 1, "stipend_qud_day": 11.0},
		{"rank": "officer", "role": "relic_assayer", "title": "Master Clockwork & Relic Fifth-Assayer", "culture": "xanadu", "people": "xanadu", "tier": "house_rare_devisers", "count": 5, "stipend_qud_day": 4.2},
		{"rank": "member", "role": "artificer", "title": "Moonglass & Salvage Artificer", "culture": "xanadu", "people": "xanadu", "tier": "rare_deviser_theodiga", "count": 10, "stipend_qud_day": 2.4},
		{"rank": "worker", "role": "bore_lampman", "title": "Hired Bore-to-Stair Hauler & Nine-Lamp Tender", "culture": "xanadu", "people": "xanadu", "tier": "town", "count": 10, "stipend_qud_day": 1.2},
		{"rank": "guard", "role": "licence_warden", "title": "Corrugated Bore-Gate Licence Warden", "culture": "xanadu", "people": "xanadu", "tier": "askari", "count": 4, "stipend_qud_day": 1.6},
	], 345)

	rd.seed_inventory({
		"scrap": 8600.0, "rarities": 34.0, "sulfur": 3200.0, "wax": 1600.0,
		"lenses": 85.0, "moonglass": 260.0, "lubricant": 220.0, "tools": 620.0,
		"iron": 1100.0, "books": 140.0, "grain": 2600.0, "tea": 280.0,
	})
	rd.add_production_line({
		"id": "rd.bore_and_strongbow_delve", "name": "Theodiga Bore-to-Stair & Strongbow Sealed-Sector Licensed Delves",
		"settlement_id": "theodiga_city", "inputs": {"tools": 3.5, "lubricant": 2.0},
		"outputs": {"scrap": 88.0, "rarities": 0.45},
		"daily_batches": 1.0,
	})
	rd.add_production_line({
		"id": "rd.godshearth_vents", "name": "Godshearth Caldera Summer-Road Sulfur & Hearth-Wax Haul",
		"settlement_id": "thalaba", "inputs": {"tools": 2.5},
		"outputs": {"sulfur": 72.0, "wax": 34.0},
		"daily_batches": 1.0,
	})
	rd.set_export("scrap", 2400.0, 1.35, 85.0, ["salvagers_theodiga", "theodiga_city", "erehwon"])
	rd.set_export("sulfur", 1100.0, 1.60, 55.0, ["order_flashing_eye", "gateway_caravan_pool", "dalab_bio_mission"])
	rd.set_export("wax", 600.0, 2.05, 28.0, ["order_flashing_eye", "gateway_caravan_pool"])
	rd.set_export("rarities", 14.0, 96.0, 0.35, ["gateway_caravan_pool", "xanadu_sultanate"])
	rd.set_import("lenses", 120.0, 17.0, 1.5)
	rd.set_import("lubricant", 340.0, 3.30, 8.0)
	rd.set_import("tools", 800.0, 3.50, 12.0)
	rd.set_import("books", 180.0, 10.0, 1.5)

	rd.configure_governance({
		"model": "ARTIFICER_LICENCE_CONCLAVE",
		"leader_title": "Arch-Deviser of Theodiga",
		"council_title": "Conclave of the Bore Seal, Strongbow T3 & Godshearth Factors",
		"quorum_share": 0.6,
		"succession_rule": "masterpiece_trial_and_royal_patent_confirmation",
		"dividend_rule": "expedition_outfitting_and_relic_vault_reserve",
		"active_motion": "Co-Catalogue Bore Relics with HM-04 & Enforce Salvager Portal Boundary",
	})
	KSimFaction.establish_treaty(rd, xs, "trade_charter", 28.0)
	KSimFaction.establish_treaty(rd, w.get_org("order_history_monks"), "intel_sharing", 24.0)
	KSimFaction.establish_treaty(rd, salvagers, "trade_charter", 6.0) # Haulage & scrap-resale contract despite jurisdictional friction!
	rd.set_diplomatic_stance("salvagers_theodiga", "intra_settlement", "licensed_monopoly_vs_domefall_friction", "Salvagers Restricted to Dome-Fall; Hired as Bore Haulers", -8.0)
	rd.set_diplomatic_stance("order_history_monks", "intra_settlement", "hm04_relic_co_cataloguing", "Joint Pre-Cataclysm Safety & Seal Review", 26.0)
	rd.set_diplomatic_stance("two_horns", "intra_national", "expedition_freight_counterparty", "Fondaco Ave Neighbours", 8.0)
	rd.add_objective({"id": "rd.bore_and_godshearth_delve", "title": "Push Lamp-Lit Survey Past 72 m Bore Gate & Outfit Godshearth Vent Convoy", "kind": "relic_expedition", "level": "intra_national", "target_id": "salvagers_theodiga", "beneficiary_id": "salvagers_theodiga", "settlement_id": "theodiga_city", "goal": 95.0, "daily_budget_talents": 2.5})

	# C. House of the Golden Tears (`golden_tears`)
	golden_tears.home_nation_id = "xanadu_sultanate"
	golden_tears.suzerain_id = "xanadu_sultanate"
	golden_tears.money_account_id = "golden_tears_treasury"
	golden_tears.add_property({"id": "gt.gihon_head_house", "name": "Golden Tears Head House (Gihon Forbidden City)", "settlement_id": "gihon", "kind": "head_fondaco", "lot_ids": ["tears.gihon"], "area_m2": 5600.0, "headcount": 160, "value_talents": 12200.0, "upkeep_talents_day": 1.8})
	golden_tears.add_property({"id": "gt.strongwall_and_rift", "name": "Strongwall Forward Court & Rift-Floor Armed Gold Camp", "settlement_id": "gihon", "kind": "armed_prospecting_court", "lot_ids": ["tears.strongwall", "exp.rift-gold"], "area_m2": 6400.0, "headcount": 160, "value_talents": 7400.0, "upkeep_talents_day": 1.6})
	golden_tears.add_property({"id": "gt.erehwon_d7_fondaco", "name": "Golden Tears Fondaco (Erehwon D7 East Half, er:lm:1089)", "settlement_id": "erehwon", "kind": "capital_fondaco", "lot_ids": ["er:lm:1089"], "area_m2": 3800.0, "headcount": 30, "value_talents": 8200.0, "upkeep_talents_day": 1.1})
	golden_tears.populate_roster("gihon", [
		{"rank": "leader", "role": "captain_general", "title": "Captain-Factor of the Golden Tears", "culture": "xanadu", "people": "xanadu", "tier": "house_golden_tears", "sex": "m", "count": 1, "stipend_qud_day": 10.0},
		{"rank": "officer", "role": "lode_master", "title": "Rift-Lode Prospector & Caravan Escort Marshal", "culture": "xanadu", "people": "xanadu", "tier": "house_golden_tears", "count": 4, "stipend_qud_day": 3.8},
		{"rank": "guard", "role": "armed_prospector", "title": "Lizard-March Armed Prospector", "culture": "xanadu", "people": "xanadu", "tier": "hired_musketeer", "count": 12, "stipend_qud_day": 1.6},
	], 350)
	golden_tears.seed_inventory({"goldore": 920.0, "gold": 22.0, "arms": 120.0, "powder": 680.0, "grain": 2400.0})
	golden_tears.add_production_line({"id": "gt.rift_gold_wash", "name": "Rift-Floor Armed Lode Wash & Strongwall Bullion Assay", "settlement_id": "gihon", "inputs": {}, "outputs": {"gold": 0.42}, "daily_batches": 1.0})
	golden_tears.set_export("gold", 8.0, 185.0, 0.34, ["order_beacon", "qiblai_prismarchy", "erehwon"])
	golden_tears.configure_governance({"model": "CHARTERED_MILITARY_HOUSE", "leader_title": "Captain-Factor", "council_title": "Gihon & Strongwall Captains' Table", "active_motion": "Escort Great Caravan & Guard Short Rift Gold Lodes"})
	KSimFaction.establish_treaty(golden_tears, xs, "trade_charter", 30.0)
	golden_tears.set_diplomatic_stance("two_horns", "intra_national", "chartered_house_rival", "Rival Caravan Escorts Across D7 Party Wall", -18.0)
	golden_tears.set_diplomatic_stance("lizardmen_depths", "transnational", "armed_trespass_hostility", "Rift-Floor Unclaimed Gold Lodes", -72.0)

	# D. Salvagers' Guild of Theodiga (`salvagers_theodiga`) & Tungang Glaziers of Lightwall (`glaziers_lightwall`)
	salvagers.add_property({"id": "sv.theodiga_yards", "name": "Theodiga Canyon-Floor Dome-Fall Breakers' Yards & Smelter", "settlement_id": "theodiga_city", "kind": "salvage_yards", "lot_ids": ["th.town.17", "th.salvage", "th.smelter"], "area_m2": 18500.0, "headcount": 460, "value_talents": 7600.0, "upkeep_talents_day": 1.2})
	salvagers.populate_roster("theodiga_city", [
		{"rank": "leader", "role": "yard_master", "title": "Master Breaker of the Dome-Fall", "culture": "xanadu", "people": "xanadu", "tier": "guild", "count": 1, "stipend_qud_day": 6.5},
		{"rank": "member", "role": "smelter_smith", "title": "Canyon Scrap-Smelter & Derrick Rigger", "culture": "xanadu", "people": "xanadu", "tier": "town", "count": 10, "stipend_qud_day": 1.2},
	], 460)
	salvagers.seed_inventory({"scrap": 3400.0, "charcoal": 2200.0, "iron": 1800.0, "tools": 720.0})
	salvagers.add_production_line({"id": "sv.smelt_and_forge", "name": "Theodiga Salvage Smelter & Tool Forge", "settlement_id": "theodiga_city", "inputs": {"scrap": 36.0, "charcoal": 20.0}, "outputs": {"iron": 24.0, "tools": 14.0}, "daily_batches": 1.0})
	salvagers.set_export("iron", 600.0, 3.50, 20.0, ["theodiga_city", "order_violet_storm"])
	salvagers.set_export("tools", 250.0, 3.30, 14.0, ["rare_devisers", "yuni_geomancers", "theodiga_city"])
	salvagers.set_import("scrap", 4500.0, 1.40, 45.0)
	salvagers.configure_governance({"model": "ARTISAN_GUILD_MOOT", "leader_title": "Master Breaker", "council_title": "Hall of What the Dome Lets Fall", "active_motion": "Hold Dome-Fall Custom & Negotiate Bore Haulage Wages with Rare Devisers"})

	glaziers.add_property({"id": "gl.lightwall_adits", "name": "Laitwal Cliff-Wall Glaziers' Hold, Great Potch Adits & Moonglass Kilns", "settlement_id": "lightwall", "kind": "glazier_hold", "lot_ids": ["lw.potch", "lw.glass", "lw.optics", "lw.panes"], "area_m2": 21000.0, "headcount": 780, "value_talents": 11600.0, "upkeep_talents_day": 1.5})
	glaziers.populate_roster("lightwall", [
		{"rank": "leader", "role": "loj_warden", "title": "Tungang Loj Master-Glazier", "culture": "xanadu", "people": "xanadu", "tier": "guild", "count": 1, "stipend_qud_day": 7.5},
		{"rank": "member", "role": "lens_grinder", "title": "Moonglass & Crown-Flint Lens Grinder", "culture": "xanadu", "people": "xanadu", "tier": "town", "count": 10, "stipend_qud_day": 1.4},
	], 780)
	glaziers.seed_inventory({"opal": 95.0, "moonglass": 980.0, "glass": 2400.0, "lenses": 210.0, "grain": 2200.0})
	glaziers.add_production_line({"id": "gl.potch_and_kilns", "name": "Great Potch Line Adits & Moonglass/Pane Kilns", "settlement_id": "lightwall", "inputs": {}, "outputs": {"opal": 1.2, "moonglass": 16.0, "glass": 38.0, "lenses": 4.5}, "daily_batches": 1.0})
	glaziers.set_export("moonglass", 350.0, 7.20, 14.0, ["order_azure_dream", "yuni_merchants_guild", "gateway_caravan_pool"])
	glaziers.set_export("glass", 800.0, 2.75, 28.0, ["order_iridescent_flow", "erehwon"])
	glaziers.set_export("opal", 30.0, 54.0, 0.8, ["yuni_merchants_guild", "gateway_caravan_pool"])
	glaziers.configure_governance({"model": "TUNGANG_LOJ_MEETING", "leader_title": "Loj Master-Glazier", "council_title": "Weekly Wall-Loj Meeting", "active_motion": "Remit Bench Opal Fifth & Ship Moonglass to Gret-Ail and Qiblai"})
	KSimFaction.establish_treaty(glaziers, xs, "trade_charter", 22.0)


static func _configure_market_pools(
	w: KSimWorldPolities,
	kirstabal: KSimOrganization,
	pher: KSimOrganization,
	thalaba: KSimOrganization,
	gateway_pool: KSimOrganization
) -> void:
	var er := w._add_org("erehwon", "Erehwon (Lake of Dreams)", "settlement", "xanadu", 22000.0, "settlement")
	var gh := w._add_org("gihon", "Gihon (Lower Basin & Fifth Mint)", "settlement", "xanadu", 26000.0, "settlement")
	var th := w._add_org("theodiga_city", "Theodiga (Cascade Conclave)", "settlement", "theodiga", 19500.0, "settlement")
	var sb := w._add_org("strongbow", "Strongbow (Oidong Cataract Hold)", "settlement", "oidong", 11800.0, "settlement")

	er.seed_inventory({"grain": 26000.0, "silk": 1400.0, "brocade": 720.0, "lacquer": 360.0, "lacquerware": 840.0, "goldwork": 90.0, "tools": 1100.0, "pottery": 1200.0, "fish": 2400.0})
	er.add_production_line({"id": "er.looms_and_lacquer", "name": "Erehwon Brocade Looms & Lacquerers' Quarter", "settlement_id": "erehwon", "inputs": {"silk": 10.0}, "outputs": {"brocade": 8.0, "lacquer": 4.5}, "daily_batches": 1.0})
	er.set_export("brocade", 280.0, 21.0, 8.0, ["yuni_merchants_guild", "xanadu_sultanate", "gateway_caravan_pool"])
	er.set_export("lacquer", 140.0, 6.10, 5.0, ["order_history_monks"])

	kirstabal.seed_inventory({"latex": 4800.0, "tea": 1600.0, "fish": 2200.0, "grain": 6400.0, "copper": 1800.0})
	kirstabal.add_production_line({"id": "ks.scarp_harvest", "name": "Scarp Poppy-Latex & Gold-March Copper Barge Landings", "settlement_id": "kirstabal", "inputs": {}, "outputs": {"latex": 34.0, "copper": 22.0}, "daily_batches": 1.0})
	kirstabal.set_export("latex", 1200.0, 3.90, 30.0, ["order_white_lily"])
	kirstabal.set_export("copper", 600.0, 4.10, 20.0, ["order_beacon", "qiblai_prismarchy"])

	gh.seed_inventory({"grain": 9200.0, "fish": 1800.0, "gold": 18.0, "brocade": 160.0, "fodder": 2400.0})
	th.seed_inventory({"grain": 8400.0, "charcoal": 3200.0, "timber": 4200.0, "scrap": 2600.0, "saffron": 120.0, "silk": 520.0})
	sb.seed_inventory({"tea": 1200.0, "silk": 640.0, "iron": 1600.0, "tools": 1100.0, "casks": 480.0, "joinery": 820.0})
	pher.seed_inventory({"cacao": 2200.0, "cacaocake": 960.0, "silk": 620.0, "honey": 840.0, "fish": 2600.0})
	thalaba.seed_inventory({"sulfur": 2800.0, "grain": 3200.0})
	gateway_pool.seed_inventory({"salt": 40000.0, "iron": 18000.0, "arms": 1800.0, "powder": 9000.0, "wine": 8000.0, "pearls": 400.0})


# -----------------------------------------------------------------------------
# Daily Simulation Step: Production, Conserved Trade, Royal Fifth & Eightfold-Prismarchy
# -----------------------------------------------------------------------------

static func step_xanadu_organizations_day(day: int, w: KSimWorldPolities) -> Dictionary:
	var xs := w.get_org("xanadu_sultanate")
	var qp := w.get_org("qiblai_prismarchy")
	var yg := w.get_org("yuni_geomancers")
	var ym := w.get_org("yuni_merchants_guild")
	var th := w.get_org("two_horns")
	var rd := w.get_org("rare_devisers")
	var gt := w.get_org("golden_tears")
	var gl := w.get_org("glaziers_lightwall")
	var dm := w.get_org("dalab_bio_mission")

	# 1. Run physical workshop & estate production across every organization
	for fid: String in w.factions.keys():
		var org := w.factions[fid] as KSimOrganization
		if org != null:
			org.run_daily_production()

	# 2. LC-06 West-Bench Oil Concession Canonical In-Kind Split (400 t/yr = ~1096 kg/day):
	#    20% Royal Licence -> Xanadu Sultanate (`219.2 kg/day`), 10% Municipal Tithe -> Qiblai Prismarchy (`109.6 kg/day`)
	if yg != null and xs != null and qp != null:
		KSimOrganization.deliver_in_kind(yg, xs, "petroleum", 219.2, "lc06_royal_20pct_oil_licence", day)
		KSimOrganization.deliver_in_kind(yg, qp, "petroleum", 109.6, "lc06_prismarchy_10pct_oil_tithe", day)

	# 3. Royal Fifth & Licence Remittances to Reigning `'Xanadu Sultanate'`
	if xs != null:
		if gt != null:
			KSimOrganization.deliver_in_kind(gt, xs, "gold", 0.084, "royal_fifth_gold_bullion", day)
		if gl != null:
			KSimOrganization.deliver_in_kind(gl, xs, "opal", 0.24, "royal_fifth_lightwall_opals", day)
		if rd != null:
			KSimOrganization.deliver_in_kind(rd, xs, "rarities", 0.09, "royal_fifth_20pct_rarities", day)
			KSimOrganization.deliver_in_kind(rd, xs, "sulfur", 7.2, "royal_10pct_godshearth_haul", day)
			KSimOrganization.deliver_in_kind(rd, xs, "scrap", 8.8, "royal_10pct_bore_scrap_licence", day)
		if dm != null:
			KSimOrganization.deliver_in_kind(dm, xs, "wax", 2.2, "royal_10pct_dalab_grove_haul", day)
		if th != null:
			KSimOrganization.book_transfer(th, xs, 3.2, "royal_fifth", "royal_fifth_and_licences", "strongbow_5pct_lift_toll", day, 0.25)

	# 4. Execute Strictly Conserved Bilateral Goods Trades Across All Export/Import Schedules
	var trades_executed := 0
	var trade_volume_talents := 0.0
	for sid: String in w.factions.keys():
		var seller := w.factions[sid] as KSimOrganization
		if seller == null or seller.export_schedule.is_empty():
			continue
		for g_v: Variant in seller.export_schedule:
			var good := str(g_v)
			var ex: Dictionary = seller.export_schedule[good]
			var surplus := seller.stock_of(good) - float(ex.get("reserve", 0.0))
			if surplus <= 0.5:
				continue
			var cap := minf(surplus, float(ex.get("daily_cap", surplus)))
			var price_qud := float(ex.get("price_qud", 1.0))
			var buyers: Array = ex.get("buyers", [])
			if buyers.is_empty():
				buyers = ["qiblai_prismarchy", "erehwon", "gateway_caravan_pool"]
			var per_buyer := cap / float(maxi(1, buyers.size()))
			for bid_v: Variant in buyers:
				var buyer := w.get_org(str(bid_v))
				if buyer == null or buyer == seller:
					continue
				var want := per_buyer
				if buyer.import_schedule.has(good):
					var im: Dictionary = buyer.import_schedule[good]
					var deficit := maxf(0.0, float(im.get("target", 0.0)) - buyer.stock_of(good))
					want = minf(float(im.get("daily_cap", per_buyer)), maxf(deficit * 0.35, per_buyer * 0.5))
				if want <= 0.05:
					continue
				# LC-06 20% local fuel discount for Qiblai & its 8 Orders buying from Geomancers!
				var eff_price := price_qud
				if seller.id == "yuni_geomancers" and (buyer.id == "qiblai_prismarchy" or EIGHT_ORDER_IDS.has(buyer.id)):
					eff_price = price_qud * 0.80
				# Apply 5% municipal gate customs when foreign missions trade at Qiblai, or 3% Two-Horns caravan clearing on gateway exports
				var customs_org: KSimOrganization = null
				var customs_rate := 0.0
				if (seller.id == "yuni_merchants_guild" or buyer.id == "yuni_merchants_guild") and qp != null:
					customs_org = qp
					customs_rate = 0.05
				elif buyer.id == "gateway_caravan_pool" and th != null and seller != th:
					customs_org = th
					customs_rate = 0.03
				var tx := KSimOrganization.execute_item_trade(seller, buyer, good, want, eff_price, day, customs_org, customs_rate)
				if float(tx.get("qty", 0.0)) > 0.0:
					trades_executed += 1
					trade_volume_talents += float(tx.get("talents", 0.0))

	# 5. Kirstabal pays White Lily Order its canonical annual/daily-pro-rata poppy-latex house fee (`200 qud/yr` + clinic dues)
	var ks := w.get_org("kirstabal")
	var wl := w.get_org("order_white_lily")
	if ks != null and wl != null:
		KSimOrganization.book_transfer(ks, wl, 0.85, "hospital_and_pilgrim_waqf", "charitable_and_civic_upkeep", "kirstabal_latex_house_fee", day, 0.2)

	# 6. Roster Stipends, Property Upkeep & Active Objective Pursuits (paid into host settlement markets -> 0.000000 T leak!)
	for oid: String in w.factions.keys():
		var org := w.factions[oid] as KSimOrganization
		if org == null or org.id in ["gateway_caravan_pool", "yuni_convocation"]:
			continue
		var host_sid := str(org.host_settlements[0]) if not org.host_settlements.is_empty() else ""
		var host_market := _resolve_host_market(w, host_sid, org)
		if host_market != null and host_market != org:
			var stip := minf(org.daily_roster_stipend_talents() * 0.35, org.treasury_talents * 0.02)
			var upk := minf(org.daily_property_upkeep_talents() * 0.5, org.treasury_talents * 0.02)
			if stip > 0.01:
				KSimOrganization.book_transfer(org, host_market, stip, "trade_sales", "wages_and_stipends", "roster_stipends:" + org.id, day, 0.1)
			if upk > 0.01:
				var exp_cat := "garrison_and_musketeers" if org.id == "xanadu_sultanate" else "charitable_and_civic_upkeep"
				KSimOrganization.book_transfer(org, host_market, upk, "estate_yields", exp_cat, "property_upkeep:" + org.id, day, 0.1)
		org.step_objectives_day(day, w.factions)

	# 7. Eightfold-Prismarchy Governance: Daily 1/8 Revenue Pool Distribution & Weekly Grand Prismatic Council Vote!
	var council_res := _step_eightfold_prismarchy(day, w)

	return {
		"day": day,
		"trades_executed": trades_executed,
		"trade_volume_talents": trade_volume_talents,
		"prismarchy_council": council_res,
		"conservation_residual": w.conservation_residual(),
	}


static func _resolve_host_market(w: KSimWorldPolities, host_sid: String, org: KSimOrganization) -> KSimOrganization:
	if host_sid == "qiblai":
		return w.get_org("qiblai_prismarchy") if org.id != "qiblai_prismarchy" else w.get_org("kirstabal")
	if host_sid != "" and w.factions.has(host_sid):
		var target := w.get_org(host_sid)
		if target != org:
			return target
	return w.get_org("erehwon") if org.id != "erehwon" else w.get_org("gihon")


static func _step_eightfold_prismarchy(day: int, w: KSimWorldPolities) -> Dictionary:
	var qp := w.get_org("qiblai_prismarchy")
	var xs := w.get_org("xanadu_sultanate")
	if qp == null:
		return {}

	# A. Value & monetize Qiblai's daily LC-06 oil tithe + pilgrim Kora fees into the Eightfold Dividend Pool:
	#    Each of the 8 Orders holds an exact 1/8 (`0.125`) governing share!
	var distributable := maxf(0.0, (qp.treasury_talents - 58000.0) * 0.012)
	var per_order := floorf((distributable / 8.0) * 100.0) * 0.01
	var total_dividend := 0.0
	if per_order >= 0.05:
		for oid: String in EIGHT_ORDER_IDS:
			var ord := w.get_org(oid)
			if ord != null:
				var tx := KSimOrganization.book_transfer(
					qp, ord, per_order,
					"prismarchy_dividend", "prismarchy_levy",
					"eightfold_prismarchy_1_8_dividend", day, 0.4
				)
				total_dividend += float(tx.get("amount_talents", 0.0))

	# Also keep Longsong's 1/8 remittance flowing from History Monks (`HM-03`) to `longsong_monastery`!
	var hm := w.get_org("order_history_monks")
	var ls := w.get_org("longsong_monastery")
	if hm != null and ls != null and per_order >= 0.10:
		KSimOrganization.book_transfer(hm, ls, roundf(per_order * 0.25 * 100.0) * 0.01, "prismarchy_dividend", "charitable_and_civic_upkeep", "hm03_longsong_archival_remittance", day, 0.3)

	# B. Weekly Grand Prismatic Council Sitting (every 7 days on Sande, 8 voting seats + Empty 9th Sultan Honor Seat)
	var resolution := {}
	if posmod(day, 7) == 0:
		var m_idx := posmod(int(day / 7), PRISMARCHY_MOTIONS.size())
		var motion: Dictionary = PRISMARCHY_MOTIONS[m_idx]
		var aye_weight := 0.0
		var nay_weight := 0.0
		var votes := {}
		var favored: Array = motion.get("favored_by", [])
		for oid: String in EIGHT_ORDER_IDS:
			var ord := w.get_org(oid)
			if ord == null:
				continue
			var likes := favored.has(oid) or ord.relation_with(str(motion.get("grant_target", ""))) >= 15.0
			if likes:
				aye_weight += ord.seat_share
				votes[oid] = "AYE"
			else:
				nay_weight += ord.seat_share
				votes[oid] = "NAY"
		votes["xanadu_sultanate_seat_9"] = "EMPTY_HONOR_SEAT"
		var quorum := float(motion.get("quorum", 0.625))
		var passed := aye_weight + 1e-6 >= quorum
		if passed:
			var gt_org := w.get_org(str(motion.get("grant_target", "")))
			var grant_t := float(motion.get("grant_talents", 0.0))
			if gt_org != null and gt_org != qp and grant_t > 0.0:
				var rev_cat := "fealty_and_esteem" if gt_org == xs else "hospital_and_pilgrim_waqf"
				KSimOrganization.book_transfer(qp, gt_org, grant_t, rev_cat, "charitable_and_civic_upkeep", "prismarchy_decree:" + str(motion["id"]), day, 1.0)
			# Reciprocal Grant of Esteem from `'Xanadu Sultanate'` to Qiblai (`1/8` passed on to each of the 8 Orders!)
			if str(motion["id"]) == "ninth_seat_fealty_embassy" and xs != null:
				var esteem_each := 2.5
				for oid2: String in EIGHT_ORDER_IDS:
					var ord2 := w.get_org(oid2)
					if ord2 != null:
						KSimOrganization.book_transfer(xs, ord2, esteem_each, "fealty_and_esteem", "charitable_and_civic_upkeep", "sultan_grant_of_esteem_1_8", day, 0.8)

		resolution = {
			"day": day,
			"motion_id": str(motion["id"]),
			"motion": str(motion["title"]),
			"quorum_required": quorum,
			"aye_weight": aye_weight,
			"nay_weight": nay_weight,
			"passed": passed,
			"votes": votes,
		}
		qp.internal_governance["active_motion"] = str(motion["title"])
		(qp.internal_governance["resolutions"] as Array).append(resolution)

	return {
		"dividend_per_order_talents": per_order,
		"total_dividend_talents": total_dividend,
		"resolution": resolution,
	}


## Builds a structured financial & physical-trade report across Qiblai's Eightfold-Prismarchy and all 8 Orders.
static func build_eight_orders_report(w: KSimWorldPolities, days_simulated: int) -> Dictionary:
	var qp := w.get_org("qiblai_prismarchy")
	var orders_out: Array = []
	for oid: String in EIGHT_ORDER_IDS:
		var o := w.get_org(oid)
		if o != null:
			orders_out.append(o.summary_snapshot())
	return {
		"days_simulated": days_simulated,
		"conservation_residual_talents": w.conservation_residual(),
		"world_talents": w.total_world_talents(),
		"prismarchy": qp.summary_snapshot() if qp != null else {},
		"sultanate": w.get_org("xanadu_sultanate").summary_snapshot() if w.get_org("xanadu_sultanate") != null else {},
		"orders": orders_out,
		"geomancers": w.get_org("yuni_geomancers").summary_snapshot() if w.get_org("yuni_geomancers") != null else {},
		"yuni_merchants": w.get_org("yuni_merchants_guild").summary_snapshot() if w.get_org("yuni_merchants_guild") != null else {},
		"two_horns": w.get_org("two_horns").summary_snapshot() if w.get_org("two_horns") != null else {},
		"rare_devisers": w.get_org("rare_devisers").summary_snapshot() if w.get_org("rare_devisers") != null else {},
	}
