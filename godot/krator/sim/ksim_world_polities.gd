class_name KSimWorldPolities
extends RefCounted
## Canonical Krator Faction & Settlement Governance Graph
## Connects Settlements, Tribes, Orders/Guilds, and Countries/Polities in one shared
## closed-conservation world so any settlement scene can plug in KSimGovernance and
## interact identically with neighbors, tribes, and sovereign powers.

var factions: Dictionary = {}    # id -> KSimFaction
var governances: Dictionary = {} # settlement_id -> KSimGovernance
var initial_world_silver: float = 0.0


static func build_canonical_world() -> KSimWorldPolities:
	var w := KSimWorldPolities.new()

	# 1. Countries & Major Sovereign Polities
	var xanadu := w._add("xanadu_sultanate", "Xanadu Sultanate", "country", "xanadu", 85000.0)
	var qiblai := w._add("qiblai_prismarchy", "Qiblai Eight-Orders Prismarchy", "city_state", "xanadu", 64000.0)
	var theodiga := w._add("theodiga", "Theodiga Conclave", "country", "theodiga", 42000.0)
	var talia := w._add("talia_keepwell", "Talia / Keepwell", "country", "talia", 38000.0)
	var lizardmen := w._add("lizardmen_depths", "Lizardmen Depths", "country", "lizardmen", 12000.0)

	# 2. Orders & Guilds
	var history_monks := w._add("order_history_monks", "Order of History Monks", "order", "historians", 18500.0)
	history_monks.suzerain_id = "qiblai_prismarchy"
	history_monks.seat_share = 0.125 # canonical 1/8 governing seat & revenue share of Qiblai
	var prismatic_7 := w._add("prismatic_seven_orders", "Seven Sister Prismatic Orders", "order", "xanadu", 48000.0)
	prismatic_7.suzerain_id = "qiblai_prismarchy"
	prismatic_7.seat_share = 0.875
	var yuni_geo := w._add("yuni_geomancers", "Yuni Geomancers (Shingkha Lodge)", "guild", "yuni", 4200.0)
	var devisers := w._add("rare_devisers", "Rare Devisers of Theodiga", "guild", "theodiga", 9500.0)

	# 3. Tribes (Nomadic, Highland & Upland Clans)
	var oidong_clans := w._add("oidong_highland_clans", "Oidong Highland Clans", "tribe", "oidong", 3600.0)
	var hill_talei := w._add("hill_talei_tribes", "Hill Talei Upland Tribes", "tribe", "hill_talei", 4800.0)
	var catch_bowl := w._add("catch_bowl_nomads", "Catch-Bowl Desert Nomads", "tribe", "desert_nomads", 4100.0)

	# 4. Settlements (each with an interchangeable KSimGovernance archetype!)
	var longsong := w._add("longsong_monastery", "Longsong Monastery", "settlement", "historians", 12500.0)
	longsong.suzerain_id = "qiblai_prismarchy"
	longsong.seat_share = 0.125
	w.attach_governance("longsong_monastery", "MONASTIC_COUNCIL")

	var skywatch := w._add("skywatch", "Skywatch", "settlement", "skywatch", 16000.0)
	skywatch.suzerain_id = "talia_keepwell"
	w.attach_governance("skywatch", "FREE_TOWN_COUNCIL")

	var esper := w._add("esper", "Esper", "settlement", "esper", 11000.0)
	esper.suzerain_id = "xanadu_sultanate"
	w.attach_governance("esper", "FREE_TOWN_COUNCIL")

	var guari := w._add("guari", "Guari", "settlement", "guari", 9200.0)
	w.attach_governance("guari", "FREE_TOWN_COUNCIL")

	var airuna := w._add("airuna", "Airuna", "settlement", "hill_talei", 6800.0)
	w.attach_governance("airuna", "TRIBAL_CONFEDERACY")

	var viejo := w._add("tiguantin_viejo", "Tiguantin Viejo", "settlement", "ehighlands", 7400.0)
	w.attach_governance("tiguantin_viejo", "IMPERIAL_VASSAL")

	# 5. Canonical Initial Treaties (Settlement <-> Tribe <-> Order <-> Country)
	KSimFaction.establish_treaty(longsong, qiblai, "prismarchy_seat", 25.0)
	KSimFaction.establish_treaty(history_monks, qiblai, "prismarchy_seat", 25.0)
	KSimFaction.establish_treaty(longsong, prismatic_7, "intel_sharing", 15.0)
	KSimFaction.establish_treaty(longsong, xanadu, "tribute", 18.0) # Gifts of Fealty / Esteem
	KSimFaction.establish_treaty(longsong, oidong_clans, "pasture_rights", 12.0)
	KSimFaction.establish_treaty(longsong, yuni_geo, "intel_sharing", 10.0)
	KSimFaction.establish_treaty(longsong, devisers, "trade_charter", 10.0)
	KSimFaction.establish_treaty(esper, catch_bowl, "escort_pact", 10.0)
	KSimFaction.establish_treaty(airuna, hill_talei, "pasture_rights", 18.0)
	KSimFaction.establish_treaty(guari, hill_talei, "trade_charter", 12.0)
	KSimFaction.establish_treaty(skywatch, talia, "trade_charter", 15.0)
	KSimFaction.establish_treaty(theodiga, devisers, "trade_charter", 20.0)
	longsong.shift_relation(lizardmen.id, -65.0)
	lizardmen.shift_relation(longsong.id, -65.0)

	w.initial_world_silver = w.total_world_silver()
	return w


func _add(p_id: String, p_name: String, p_kind: String, p_culture: String, p_silver: float) -> KSimFaction:
	var f := KSimFaction.new(p_id, p_name, p_kind, p_culture, p_silver)
	factions[p_id] = f
	return f


func attach_governance(settlement_id: String, archetype_id: String) -> KSimGovernance:
	if not factions.has(settlement_id):
		return null
	var g := KSimGovernance.new()
	g.setup(settlement_id, archetype_id, factions[settlement_id] as KSimFaction)
	governances[settlement_id] = g
	return g


func step_world_day(day: int) -> Dictionary:
	var stepped := 0
	for sid: String in governances.keys():
		var g: KSimGovernance = governances[sid]
		var res := g.step_day(day, factions)
		if bool(res.get("stepped", false)):
			stepped += 1
	return {
		"day": day,
		"settlements_stepped": stepped,
		"world_silver": total_world_silver(),
		"conservation_residual": conservation_residual(),
	}


func total_world_silver() -> float:
	var s := 0.0
	for fid: String in factions.keys():
		s += (factions[fid] as KSimFaction).treasury_silver
	return s


func conservation_residual() -> float:
	return absf(total_world_silver() - initial_world_silver)
