class_name KSimGovernance
extends RefCounted
## Interchangeable Settlement Governance System
## Any settlement (Longsong, Skywatch, Esper, Guari, Airuna, Tiguantin Viejo, Verge, Dhelv, Isle)
## attaches KSimGovernance with a swappable Archetype so governance, decrees, tribal pacts,
## suzerain/Prismarchy revenue shares, and external diplomacy share ONE unified contract.

const ARCHETYPES := {
	"MONASTIC_COUNCIL": {
		"label": "Monastic Council (Order Head House)",
		"tax_rate": 0.04,
		"tariff_rate": 0.02,
		"industry_cap": 0.25,     # light skilled artisanal only, no heavy industry
		"intel_bonus": 1.6,
		"decrees": ["archive_expansion", "granary_reserve", "vault_vigil", "festival_prep", "envoy_hospitality"],
	},
	"FREE_TOWN_COUNCIL": {
		"label": "Free Town & Merchant Council",
		"tax_rate": 0.08,
		"tariff_rate": 0.06,
		"industry_cap": 0.85,
		"intel_bonus": 1.0,
		"decrees": ["caravan_charter", "granary_reserve", "watch_levy", "market_fair", "road_maintenance"],
	},
	"TRIBAL_CONFEDERACY": {
		"label": "Tribal Elder / Chieftain Moot",
		"tax_rate": 0.03,
		"tariff_rate": 0.05,
		"industry_cap": 0.35,
		"intel_bonus": 1.1,
		"decrees": ["pasture_accord", "drove_road_escort", "winter_herd_reserve", "clan_moot", "border_raid_deterrence"],
	},
	"IMPERIAL_VASSAL": {
		"label": "Imperial Vassal Diwan",
		"tax_rate": 0.12,
		"tariff_rate": 0.08,
		"industry_cap": 0.90,
		"intel_bonus": 1.0,
		"decrees": ["imperial_tithe", "garrison_muster", "granary_reserve", "tax_audit", "road_corvee"],
	},
	"PRISMARCHY_SEAT": {
		"label": "Qiblai Eight-Orders Prismarchy Seat",
		"tax_rate": 0.09,
		"tariff_rate": 0.05,
		"industry_cap": 0.70,
		"intel_bonus": 1.35,
		"decrees": ["eight_orders_dividend", "pilgrim_hospitality", "prism_concord", "canal_upkeep", "envoy_court"],
	},
	"ARTIFICER_CONCLAVE": {
		"label": "Devisers' Artificer Conclave",
		"tax_rate": 0.07,
		"tariff_rate": 0.05,
		"industry_cap": 0.65,
		"intel_bonus": 1.45,
		"decrees": ["reagent_charter", "artifact_catalogue", "guild_apprenticeship", "vault_containment", "expedition_grant"],
	},
	"EIGHTFOLD_PRISMARCHY": {
		"label": "Eightfold Prismarchy of Qiblai (8 Order Seats + Empty 9th Sultan Seat)",
		"tax_rate": 0.08,
		"tariff_rate": 0.05,
		"industry_cap": 0.72,
		"intel_bonus": 1.50,
		"decrees": ["lc06_avenue_electrification", "rainbow_temple_kora_waqf", "cataract_pilgrim_escort", "yuni_ayan_customs_schedule", "ninth_seat_fealty_embassy"],
	},
	"SULTANATE_DIWAN": {
		"label": "Reigning Xanadu Sultanate Diwan & Royal Fifth",
		"tax_rate": 0.20,
		"tariff_rate": 0.05,
		"industry_cap": 0.90,
		"intel_bonus": 1.30,
		"decrees": ["royal_fifth_assay", "chartered_avenue_dynamos", "march_musketeer_muster", "ninth_seat_esteem_grant", "godshearth_haul_audit"],
	},
}

var settlement_id: String = ""
var archetype_id: String = "FREE_TOWN_COUNCIL"
var profile: Dictionary = {}
var active_decree: String = ""
var faction: KSimFaction = null
var day_last_stepped: int = -1

var metrics := {
	"days_governed": 0,
	"decrees_enacted": 0,
	"suzerain_transfers": 0,
	"tribal_pacts_settled": 0,
	"intel_trades": 0,
	"archetype_swaps": 0,
}


func setup(p_settlement_id: String, p_archetype_id: String, p_faction: KSimFaction) -> void:
	settlement_id = p_settlement_id
	faction = p_faction
	swap_archetype(p_archetype_id, false)


func swap_archetype(new_archetype_id: String, count_swap: bool = true) -> bool:
	if not ARCHETYPES.has(new_archetype_id):
		return false
	archetype_id = new_archetype_id
	profile = (ARCHETYPES[new_archetype_id] as Dictionary).duplicate(true)
	var decrees: Array = profile["decrees"]
	active_decree = str(decrees[0]) if not decrees.is_empty() else ""
	if count_swap:
		metrics["archetype_swaps"] = int(metrics["archetype_swaps"]) + 1
	return true


func enact_decree(decree_name: String) -> bool:
	var decrees: Array = profile.get("decrees", [])
	if not decrees.has(decree_name):
		return false
	active_decree = decree_name
	metrics["decrees_enacted"] = int(metrics["decrees_enacted"]) + 1
	if faction != null:
		faction.legitimacy = clampf(faction.legitimacy + 0.01, 0.0, 1.0)
	return true


## Daily governance step: interacts with parent countries/Prismarchy, allied tribes, and peer factions
func step_day(day: int, world_factions: Dictionary) -> Dictionary:
	if faction == null or day == day_last_stepped:
		return {"stepped": false}
	day_last_stepped = day
	metrics["days_governed"] = int(metrics["days_governed"]) + 1

	var events: Array = []

	# 1. Rotate decree every 7 days cleanly from the active archetype's decree table
	var decrees: Array = profile.get("decrees", [])
	if not decrees.is_empty() and (day % 7 == 0):
		var next_d := str(decrees[int(day / 7) % decrees.size()])
		if next_d != active_decree:
			enact_decree(next_d)
			events.append("decree:" + next_d)

	# 2. Suzerain / Qiblai Prismarchy revenue share or vassal tribute (in Talents)
	if faction.suzerain_id != "" and world_factions.has(faction.suzerain_id):
		var suz: KSimFaction = world_factions[faction.suzerain_id]
		if faction.seat_share > 0.0 and faction.has_treaty(suz.id, "prismarchy_seat"):
			# Governing seat receives its canonical share of the Prismarchy's daily revenue pool
			var share_amt := roundf(suz.treasury_talents * 0.004 * faction.seat_share * 100.0) * 0.01
			if share_amt > 0.0:
				KSimFaction.transfer_talents(suz, faction, share_amt, "prismarchy_seat_share", day, 1.0)
				metrics["suzerain_transfers"] = int(metrics["suzerain_transfers"]) + 1
				events.append("prismarchy_share:%.2f T" % share_amt)
		elif archetype_id == "IMPERIAL_VASSAL" and faction.has_treaty(suz.id, "vassalage"):
			var tithe := roundf(faction.treasury_talents * float(profile.get("tax_rate", 0.1)) * 0.1 * 100.0) * 0.01
			if tithe > 0.0:
				KSimFaction.transfer_talents(faction, suz, tithe, "imperial_vassal_tithe", day, 1.5)
				metrics["suzerain_transfers"] = int(metrics["suzerain_transfers"]) + 1
				events.append("vassal_tithe:%.2f T" % tithe)

	# 3. Tribal interactions (pasture_rights, escort_pact, drove-road tolls)
	for other_id: String in faction.treaties.keys():
		if not world_factions.has(other_id):
			continue
		var other: KSimFaction = world_factions[other_id]
		if other.kind == "tribe":
			if faction.has_treaty(other_id, "escort_pact") or faction.has_treaty(other_id, "pasture_rights"):
				var stipend := 12.0 if faction.has_treaty(other_id, "escort_pact") else 6.0
				KSimFaction.transfer_talents(faction, other, stipend, "tribal_accord", day, 1.0)
				metrics["tribal_pacts_settled"] = int(metrics["tribal_pacts_settled"]) + 1
				events.append("tribal_accord:" + other_id)

	return {"stepped": true, "day": day, "decree": active_decree, "events": events}
