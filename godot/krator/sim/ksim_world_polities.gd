class_name KSimWorldPolities
extends RefCounted
## Canonical Krator Faction & Settlement Governance Graph (denominated in Izani Talents)
## Connects all 8 Godot-native Settlements, 3 Tribes, 4 Orders/Guilds, and 5 Countries
## in one shared closed-conservation world so every settlement scene runs on the exact
## same interchangeable governance & faction layer.

var factions: Dictionary = {}    # id -> KSimOrganization (extends KSimFaction)
var governances: Dictionary = {} # settlement_id -> KSimGovernance
var initial_world_talents: float = 0.0
var xanadu_orgs_registered: bool = false
var _last_xanadu_org_day: int = -999999


static func build_xanadu_world() -> KSimWorldPolities:
	var w := build_canonical_world()
	return register_xanadu_organizations(w)


static func register_xanadu_organizations(w: KSimWorldPolities) -> KSimWorldPolities:
	KSimXanaduOrganizations.register_all(w)
	return w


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

	# 4. All 8 Godot-Native Settlements (each with an interchangeable KSimGovernance archetype)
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
	viejo.suzerain_id = "talia_keepwell"
	w.attach_governance("tiguantin_viejo", "IMPERIAL_VASSAL")

	var solta := w._add("solta", "Solta (Salt Works)", "settlement", "esper", 5600.0)
	solta.suzerain_id = "xanadu_sultanate"
	w.attach_governance("solta", "FREE_TOWN_COUNCIL")

	var mantis := w._add("mantis", "Mantis (Bowl Oasis City)", "settlement", "esper", 10400.0)
	mantis.suzerain_id = "xanadu_sultanate"
	w.attach_governance("mantis", "FREE_TOWN_COUNCIL")

	# 4b. Xanadu Sphere Open-World Polities (Erehwon, Theodiga, Gihon, Strongbow, Opal Valley, God's Hearth, Twins)
	var erewhon := w._add("erewhon", "Erehwon (Lake of Dreams)", "settlement", "xanadu", 22000.0)
	erewhon.suzerain_id = "qiblai_prismarchy"
	w.attach_governance("erewhon", "FREE_TOWN_COUNCIL")

	var theodiga_city := w._add("theodiga_city", "Theodiga (Cascade Conclave)", "settlement", "theodiga", 19500.0)
	theodiga_city.suzerain_id = "theodiga"
	w.attach_governance("theodiga_city", "MONASTIC_COUNCIL")

	var gihon := w._add("gihon", "Gihon (Lower Basin & Fifth Mint)", "settlement", "xanadu", 26000.0)
	gihon.suzerain_id = "xanadu_sultanate"
	w.attach_governance("gihon", "IMPERIAL_VASSAL")

	var strongbow := w._add("strongbow", "Strongbow (Oidong Cataract Hold)", "settlement", "oidong", 11800.0)
	strongbow.suzerain_id = "xanadu_sultanate"
	w.attach_governance("strongbow", "TRIBAL_CONFEDERACY")

	var lightwall := w._add("lightwall", "Lāitwāl (Opal Valley Sinter Guilds)", "settlement", "xanadu", 14200.0)
	lightwall.suzerain_id = "xanadu_sultanate"
	w.attach_governance("lightwall", "FREE_TOWN_COUNCIL")

	var godshearth := w._add("godshearth_camp", "God's Hearth (Thermal Basin Outpost)", "settlement", "theodiga", 6400.0)
	godshearth.suzerain_id = "theodiga"
	w.attach_governance("godshearth_camp", "FREE_TOWN_COUNCIL")

	var twins_pass := w._add("twins_pass", "Twins Pass (Weighbridge & Cisterns)", "settlement", "desert_nomads", 7800.0)
	twins_pass.suzerain_id = "xanadu_sultanate"
	w.attach_governance("twins_pass", "TRIBAL_CONFEDERACY")

	# 5. Canonical Initial Treaties (Settlement <-> Tribe <-> Order <-> Country)
	KSimFaction.establish_treaty(longsong, qiblai, "prismarchy_seat", 25.0)
	KSimFaction.establish_treaty(history_monks, qiblai, "prismarchy_seat", 25.0)
	KSimFaction.establish_treaty(longsong, prismatic_7, "intel_sharing", 15.0)
	KSimFaction.establish_treaty(longsong, xanadu, "tribute", 18.0) # Gifts of Fealty / Esteem
	KSimFaction.establish_treaty(longsong, oidong_clans, "pasture_rights", 12.0)
	KSimFaction.establish_treaty(longsong, yuni_geo, "intel_sharing", 10.0)
	KSimFaction.establish_treaty(longsong, devisers, "trade_charter", 10.0)
	KSimFaction.establish_treaty(esper, catch_bowl, "escort_pact", 10.0)
	KSimFaction.establish_treaty(solta, catch_bowl, "escort_pact", 10.0)
	KSimFaction.establish_treaty(solta, esper, "trade_charter", 14.0)
	KSimFaction.establish_treaty(airuna, hill_talei, "pasture_rights", 18.0)
	KSimFaction.establish_treaty(guari, hill_talei, "trade_charter", 12.0)
	KSimFaction.establish_treaty(skywatch, talia, "trade_charter", 15.0)
	KSimFaction.establish_treaty(viejo, talia, "vassalage", 10.0)
	KSimFaction.establish_treaty(mantis, catch_bowl, "escort_pact", 12.0)
	KSimFaction.establish_treaty(mantis, esper, "trade_charter", 16.0)
	KSimFaction.establish_treaty(theodiga, devisers, "trade_charter", 20.0)
	# Xanadu Sphere trade, diplomacy & frontier treaties
	KSimFaction.establish_treaty(erewhon, qiblai, "prismarchy_seat", 22.0)
	KSimFaction.establish_treaty(erewhon, xanadu, "tribute", 18.0)
	KSimFaction.establish_treaty(erewhon, theodiga_city, "trade_charter", 16.0)
	KSimFaction.establish_treaty(theodiga_city, devisers, "trade_charter", 24.0)
	KSimFaction.establish_treaty(theodiga_city, gihon, "trade_charter", 18.0)
	KSimFaction.establish_treaty(gihon, xanadu, "tribute", 24.0)
	KSimFaction.establish_treaty(gihon, lightwall, "trade_charter", 16.0)
	KSimFaction.establish_treaty(gihon, strongbow, "trade_charter", 14.0)
	KSimFaction.establish_treaty(strongbow, oidong_clans, "pasture_rights", 20.0)
	KSimFaction.establish_treaty(strongbow, longsong, "escort_pact", 15.0)
	KSimFaction.establish_treaty(lightwall, qiblai, "intel_sharing", 14.0)
	KSimFaction.establish_treaty(godshearth, devisers, "intel_sharing", 16.0)
	KSimFaction.establish_treaty(godshearth, lightwall, "trade_charter", 12.0)
	KSimFaction.establish_treaty(twins_pass, catch_bowl, "escort_pact", 18.0)
	KSimFaction.establish_treaty(twins_pass, gihon, "trade_charter", 15.0)
	KSimFaction.establish_treaty(twins_pass, esper, "trade_charter", 14.0)
	longsong.shift_relation(lizardmen.id, -65.0)
	lizardmen.shift_relation(longsong.id, -65.0)
	gihon.shift_relation(lizardmen.id, -58.0)
	lizardmen.shift_relation(gihon.id, -58.0)
	erewhon.shift_relation(lizardmen.id, -42.0)
	lizardmen.shift_relation(erewhon.id, -42.0)

	w.initial_world_talents = w.total_world_talents()
	return w


func _add(p_id: String, p_name: String, p_kind: String, p_culture: String, p_talents: float) -> KSimOrganization:
	var f := KSimOrganization.new(p_id, p_name, p_kind, p_culture, p_talents, p_kind)
	factions[p_id] = f
	return f


func _add_org(p_id: String, p_name: String, p_kind: String, p_culture: String, p_talents: float, p_scope: String) -> KSimOrganization:
	if factions.has(p_id):
		var raw_f: Variant = factions[p_id]
		if raw_f is KSimOrganization:
			var existing := raw_f as KSimOrganization
			existing.display_name = p_name
			existing.kind = p_kind
			existing.culture = p_culture
			existing.org_scope = p_scope
			return existing
		elif raw_f is KSimFaction:
			var old_f := raw_f as KSimFaction
			var upg := KSimOrganization.new(p_id, p_name, p_kind, p_culture, old_f.treasury_talents, p_scope)
			upg.suzerain_id = old_f.suzerain_id
			upg.seat_share = old_f.seat_share
			upg.relations = old_f.relations.duplicate(true)
			upg.treaties = old_f.treaties.duplicate(true)
			factions[p_id] = upg
			if governances.has(p_id):
				(governances[p_id] as KSimGovernance).faction = upg
			return upg
	var org := KSimOrganization.new(p_id, p_name, p_kind, p_culture, p_talents, p_scope)
	factions[p_id] = org
	return org


func get_org(org_id: String) -> KSimOrganization:
	if factions.has(org_id):
		return factions[org_id] as KSimOrganization
	# Backward-compat fallback if a caller queries `prismatic_seven_orders` after 8-order unbundling:
	if org_id == "prismatic_seven_orders" and factions.has("order_beacon"):
		return factions["order_beacon"] as KSimOrganization
	return null


func organizations_in_settlement(settlement_id: String) -> Array:
	var out: Array = []
	for fid: String in factions.keys():
		var org := factions[fid] as KSimOrganization
		if org == null:
			continue
		if org.id == settlement_id or org.host_settlements.has(settlement_id):
			out.append(org)
	return out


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
	var org_rep := {}
	if xanadu_orgs_registered and day != _last_xanadu_org_day:
		_last_xanadu_org_day = day
		org_rep = KSimXanaduOrganizations.step_xanadu_organizations_day(day, self)
	return {
		"day": day,
		"settlements_stepped": stepped,
		"organizations_report": org_rep,
		"world_talents": total_world_talents(),
		"conservation_residual": conservation_residual(),
	}


func total_world_talents() -> float:
	var s := 0.0
	for fid: String in factions.keys():
		s += (factions[fid] as KSimFaction).treasury_talents
	return s


func conservation_residual() -> float:
	return absf(total_world_talents() - initial_world_talents)


## Additive registration for Mav's Refuge (`Maabin Erepyuj`), the Beast Rider Confederacy,
## Girder Freeport, Iziz Republic, Kautoa Isles, Shell/Goto Rivals, and the Yuni Geomancer Oil Lease IV treaty.
static func register_mavs_refuge(w: KSimWorldPolities) -> KSimGovernance:
	if w.governances.has("mavs_refuge"):
		return w.governances["mavs_refuge"] as KSimGovernance

	var br_conf := w._add("beast_rider_confederacy", "Beast Rider Confederacy (Quetzal Council)", "country", "beast_riders", 34000.0)
	var girder := w._add("girder_freeport", "Girder Scrap-Iron Freeport", "city_state", "girder", 19000.0)
	var iziz := w._add("iziz_republic", "Iziz Canal Republic", "country", "izani", 52000.0)
	var kautoa := w._add("kautoa_isles", "Kautoa Voyaging Chiefdoms", "tribe", "islanders", 8400.0)
	var shell_goto := w._add("shell_goto_tribes", "Shell & Goto Hostile Bands", "tribe", "beast_riders", 5200.0)

	var mavs := w._add("mavs_refuge", "Mav's Refuge (Maabin Erepyuj)", "settlement", "beast_riders", 18500.0)
	mavs.suzerain_id = "beast_rider_confederacy"
	var gov := w.attach_governance("mavs_refuge", "TRIBAL_CONFEDERACY")

	if w.factions.has("yuni_geomancers"):
		var yuni_geo: KSimFaction = w.factions["yuni_geomancers"]
		KSimFaction.establish_treaty(mavs, yuni_geo, "trade_charter", 24.0) # Lease IV 10% oil royalty + 20% lamp-oil discount
	KSimFaction.establish_treaty(mavs, girder, "trade_charter", 22.0)
	KSimFaction.establish_treaty(mavs, iziz, "trade_charter", 16.0)
	KSimFaction.establish_treaty(mavs, kautoa, "escort_pact", 18.0)
	KSimFaction.establish_treaty(mavs, br_conf, "pasture_rights", 28.0)

	mavs.shift_relation(shell_goto.id, -62.0)
	shell_goto.shift_relation(mavs.id, -62.0)

	w.initial_world_talents = w.total_world_talents()
	return gov


## Additive registration for Godot-Native Girder (`Gördar`, `girder_freeport`), central market & refuge
## town for the 2,600-resident scrap-iron, hamlet, and ranch vale and hub for local migratory bands.
static func register_girder_freeport(w: KSimWorldPolities) -> KSimGovernance:
	register_mavs_refuge(w)
	if w.governances.has("girder_freeport"):
		return w.governances["girder_freeport"] as KSimGovernance
	var girder: KSimFaction = w.factions["girder_freeport"]
	girder.suzerain_id = "beast_rider_confederacy"
	var gov := w.attach_governance("girder_freeport", "TRIBAL_CONFEDERACY")
	if w.factions.has("iziz_republic"):
		KSimFaction.establish_treaty(girder, w.factions["iziz_republic"] as KSimFaction, "trade_charter", 20.0)
	if w.factions.has("beast_rider_confederacy"):
		KSimFaction.establish_treaty(girder, w.factions["beast_rider_confederacy"] as KSimFaction, "pasture_rights", 30.0)
	if w.factions.has("yuni_geomancers"):
		KSimFaction.establish_treaty(girder, w.factions["yuni_geomancers"] as KSimFaction, "trade_charter", 14.0)
	if w.factions.has("shell_goto_tribes"):
		var sg: KSimFaction = w.factions["shell_goto_tribes"]
		girder.shift_relation(sg.id, -45.0)
		sg.shift_relation(girder.id, -45.0)
	w.initial_world_talents = w.total_world_talents()
	return gov


## Additive registration for Godot-Native Pinnacle Rock (`Tsé-Íí'áh`, `pinnacle_rock`), Northern
## Beast Rider Confederacy Seat (`3,000` town + `916` clearing hamlets + `18` seasonal nomad & flyer bands).
static func register_pinnacle_rock(w: KSimWorldPolities) -> KSimGovernance:
	register_girder_freeport(w)
	if w.governances.has("pinnacle_rock"):
		return w.governances["pinnacle_rock"] as KSimGovernance

	var dasri := w._add("dasri_shade_oases", "Shade & Dasri Caravan Oases", "country", "dasri", 14500.0)
	var painted := w._add("painted_men_bands", "Painted Men (Payntja-Mana)", "tribe", "beast_riders", 3100.0)
	var pr := w._add("pinnacle_rock", "Pinnacle Rock (Tsé-Íí'áh)", "settlement", "beast_riders", 21500.0)
	pr.suzerain_id = "beast_rider_confederacy"
	var gov := w.attach_governance("pinnacle_rock", "TRIBAL_CONFEDERACY")

	if w.factions.has("beast_rider_confederacy"):
		KSimFaction.establish_treaty(pr, w.factions["beast_rider_confederacy"] as KSimFaction, "pasture_rights", 32.0)
	if w.factions.has("mavs_refuge"):
		KSimFaction.establish_treaty(pr, w.factions["mavs_refuge"] as KSimFaction, "escort_pact", 26.0)
	if w.factions.has("girder_freeport"):
		KSimFaction.establish_treaty(pr, w.factions["girder_freeport"] as KSimFaction, "trade_charter", 24.0)
	if w.factions.has("yuni_geomancers"):
		KSimFaction.establish_treaty(pr, w.factions["yuni_geomancers"] as KSimFaction, "trade_charter", 18.0)
	KSimFaction.establish_treaty(pr, dasri, "trade_charter", 20.0)

	if w.factions.has("shell_goto_tribes"):
		var sg2: KSimFaction = w.factions["shell_goto_tribes"]
		pr.shift_relation(sg2.id, -68.0)
		sg2.shift_relation(pr.id, -68.0)
	pr.shift_relation(painted.id, -74.0)
	painted.shift_relation(pr.id, -74.0)

	w.initial_world_talents = w.total_world_talents()
	return gov
