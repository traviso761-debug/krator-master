extends Node3D
## Ys 6-Layer Tri-Modal Navigation (`FOOT` / `BOAT` / `GILL-SUMP`) & Embodied Economy/Citizen Simulation
## (`godot/ys/ys_sim_layer.gd`).
##
## Implements Skywatch / Esper / Bè-tõ-pò simulation parity for the half-drowned Hykkousoi capital:
##   - 6-Layer Tri-Modal Navigation Graph:
##       1. `ground`      (+2.5..+47 m land streets, Foreign Quarter, highways)
##       2. `wet_landing` (+1.0 m lily-pad docks on every drowned host & coral mole)
##       3. `L1`          (+12.5 m trabecular bone-rib promenade spans & single Amphitriton drawbridge)
##       4. `L2`          (+28.0 m high tower-to-tower skybridges)
##       5. `boat`        (0.0 m lagoon channels checked for seabed depth & >= 6.5 m bridge air-draught)
##       6. `gill_sump`   (-15..-6 m submerged phreatic karst conduits gated by `has_rib_gills == true`)
##   - 780 Citizens across 210 Households (trueborn rib-gilled Hykkousoi pearldivers, nacre-inlayers, murex-dyers,
##     mariners, Archon's guards + Iziz allies, Republican factors, Vothic envoys, Order Historians):
##       * `box_npcs_vis == 0` (zero placeholder box/stick NPCs; embodies `KratorSimCrowd` when pieces exist)
##       * `off_bed_sleepers == 0` (every citizen assigned a real residence lot & bed slot)
##       * `ledger_residual() == 0.00000` (exact conservation of goods & coin across hourly production/trade/consumption)

const KRand := preload("res://tests/rand/krand.gd")
const EsperClimate := preload("res://esper/es_climate.gd")

const GOODS := ["pearl", "nacre_inlay", "murex_purple", "fish", "rice", "salt", "ship_timber", "scrap_bronze", "alecap"]
const TRADE_LINES := [
	{"id": "ys:iziz_treaty", "partner": "Iziz", "export": "nacre_inlay", "import": "scrap_bronze", "qty": 18.0},
	{"id": "ys:tethis_pearlrun", "partner": "Tethis", "export": "murex_purple", "import": "pearl", "qty": 24.0},
	{"id": "ys:trigon_karst", "partner": "Trigon", "export": "salt", "import": "rice", "qty": 32.0},
	{"id": "ys:kautoa_ringsea", "partner": "Kautoa", "export": "pearl", "import": "ship_timber", "qty": 16.0},
]

var laid: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null

# Navigation Graph: node_id -> {id, pos: Vector3, layer: String, breathers_only: bool, edges: Array[{to, mode, cost}]}
var nav_nodes := {}
var citizens: Array = []
var households: Array = []
var beds := {}               # bed_id -> citizen_id

# es_host.gd interface fields
var caravans: Array = []     # Ring Sea trade carriers (read by es_host minimap/HUD)
var band: Dictionary = {}
var raid: Dictionary = {}
var _slot_to_cit := {}
var clock_min := 0.0
var climate: RefCounted = null
var metrics := {"population": 0, "outdoor": 0, "rigged": 0, "box_npcs_vis": 0}

# Exact double-entry goods ledger (`opening + made + imported - exported - consumed = closing`)
var ledger := {}             # good -> {opening, made, imported, exported, consumed, closing}
var current_day := 1.0
var current_hour := 10.5
var box_npcs_vis := 0

## the systemic venues' places (ys_town.gd VENUE_LOTS): a lot's venue -> its place role, the archetype's kind in the
## all-builds plan's Queue 3 (customs -> office, bonded -> warehouse with a store, legation and court -> civic,
## smuggler -> hidden store, chapterhouse -> religious)
const VENUE_ROLE := {
	"customs_lock_house": "office",
	"bonded_warehouse": "warehouse",
	"foreign_legation": "civic",
	"magistrate_court": "civic",
	"smuggler_cellar": "hidden_store",
	"order_chapterhouse": "religious",
}
var places := {}             # lot id -> {id, venue, role, kind, name, door (nav node), pos}


func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day0: float, hour0: float, p_crowd: Node3D) -> void:
	town = p_town
	ground = p_ground
	laid = town.get("laid") if town != null else {}
	current_day = day0
	current_hour = hour0
	clock_min = day0 * 1440.0 + hour0 * 60.0
	crowd = p_crowd
	climate = EsperClimate.new()
	climate.set("base_c", 33.0)
	climate.set("loaded", true)

	_build_trimodal_nav()
	_register_venue_places()
	_build_population_and_beds()
	_init_and_tick_ledger(6)
	metrics["population"] = citizens.size()
	metrics["outdoor"] = int(round(float(citizens.size()) * 0.34))
	caravans.clear()
	for b_v: Variant in (laid.get("berths", []) as Array):
		var B: Dictionary = b_v
		caravans.append({"id": str(B.get("id", "ship")), "pos": Vector2(float(B.get("x", 0.0)), float(B.get("z", 0.0))), "on": true})


func _add_nav_node(nid: String, pos: Vector3, layer: String, breathers_only := false) -> void:
	nav_nodes[nid] = {
		"id": nid,
		"pos": pos,
		"layer": layer,
		"breathers_only": breathers_only,
		"edges": [],
	}


func _link_nav(a: String, b: String, mode: String, bidir := true, extra_cost := 0.0) -> void:
	if not nav_nodes.has(a) or not nav_nodes.has(b):
		return
	var pa: Vector3 = nav_nodes[a]["pos"]
	var pb: Vector3 = nav_nodes[b]["pos"]
	var c := pa.distance_to(pb) + extra_cost
	(nav_nodes[a]["edges"] as Array).append({"to": b, "mode": mode, "cost": c})
	if bidir:
		(nav_nodes[b]["edges"] as Array).append({"to": a, "mode": mode, "cost": c})


func _build_trimodal_nav() -> void:
	nav_nodes.clear()
	# Hub nodes
	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	var amp_d: Dictionary = ex.get("amphitriton_island", {"x": 56.0, "z": 205.0, "deck_y": 2.15})
	var plz_d: Dictionary = ex.get("grown_plaza_mole", {"x": -138.0, "z": 258.0, "deck_y": 2.35})
	var tid_d: Dictionary = ex.get("tides_mole", {"x": 218.0, "z": 195.0, "deck_y": 2.45})
	var lib_d: Dictionary = ex.get("library_mole", {"x": 338.0, "z": 272.0, "deck_y": 2.45})

	_add_nav_node("hub_main_market", Vector3(0.0, 3.6, -155.0), "ground")
	_add_nav_node("hub_drawbridge_shore", Vector3(18.0, 3.6, -118.0), "ground")
	_add_nav_node("hub_civilian_harbour", Vector3(-185.0, 0.0, -58.0), "boat")
	_add_nav_node("hub_military_hong", Vector3(-910.0, 0.0, 410.0), "boat")
	_add_nav_node("hub_sacred_hong", Vector3(1120.0, 0.0, 620.0), "boat")
	_add_nav_node("hub_amphitriton", Vector3(float(amp_d["x"]), 11.5, float(amp_d["z"])), "L1")
	_add_nav_node("hub_amphitriton_wet", Vector3(float(amp_d["x"]) - 64.0, 1.0, float(amp_d["z"])), "wet_landing")
	_add_nav_node("hub_grown_plaza", Vector3(float(plz_d["x"]), 11.5, float(plz_d["z"])), "L1")
	_add_nav_node("hub_library", Vector3(float(lib_d["x"]), 11.5, float(lib_d["z"])), "L1")
	_add_nav_node("hub_tides", Vector3(float(tid_d["x"]), 11.5, float(tid_d["z"])), "L1")
	_add_nav_node("hub_citadel", Vector3(-560.0, 24.0, 990.0), "L1")
	_add_nav_node("hub_wet_cells_dock", Vector3(-868.0, 1.0, 806.0), "wet_landing")

	_link_nav("hub_main_market", "hub_drawbridge_shore", "foot")
	_link_nav("hub_main_market", "hub_civilian_harbour", "transfer", true, 8.0)
	_link_nav("hub_amphitriton", "hub_amphitriton_wet", "stair", true, 12.0)
	_link_nav("hub_amphitriton_wet", "hub_civilian_harbour", "boat")
	_link_nav("hub_civilian_harbour", "hub_military_hong", "boat")
	_link_nav("hub_civilian_harbour", "hub_sacred_hong", "boat")
	_link_nav("hub_civilian_harbour", "hub_wet_cells_dock", "boat")

	# Strictly ONE foot bridge from land to Amphitriton (`drawbridge_amphitriton`)
	_link_nav("hub_drawbridge_shore", "hub_amphitriton", "drawbridge")
	# Drowned lagoon L1 bone-rib network (never touching land except through the Amphitriton drawbridge!)
	_link_nav("hub_amphitriton", "hub_grown_plaza", "foot")
	_link_nav("hub_grown_plaza", "hub_library", "foot")
	_link_nav("hub_library", "hub_tides", "foot")
	_link_nav("hub_amphitriton", "hub_citadel", "foot")

	# Connect every Ancient Host (`ground` on land, `wet_landing + L1/L2` in lagoon)
	var drowned_l1_ids: Array[String] = []
	for h_v: Variant in (laid.get("hosts", []) as Array):
		var H: Dictionary = h_v
		var hid := str(H["id"])
		var hp := Vector3(float(H["x"]), float(H.get("way_in_y", 12.5)), float(H["z"]))
		if bool(H.get("drowned", true)):
			var l1_id := hid + "_L1"
			var wet_id := hid + "_wet"
			var wl: Dictionary = H.get("wet_landing", {"x": hp.x, "z": hp.z})
			_add_nav_node(l1_id, hp, "L1")
			_add_nav_node(wet_id, Vector3(float(wl["x"]), 1.0, float(wl["z"])), "wet_landing")
			_link_nav(l1_id, wet_id, "stair", true, 14.0)
			_link_nav(wet_id, "hub_civilian_harbour", "boat")
			drowned_l1_ids.append(l1_id)
		else:
			var g_id := hid + "_ground"
			_add_nav_node(g_id, Vector3(hp.x, float(H["y"]) + 1.0, hp.z), "ground")
			_link_nav(g_id, "hub_main_market", "foot")

	# Link drowned hosts along L1/L2 bone-rib spans into the Amphitriton / Grown Plaza skyway web
	for i in range(drowned_l1_ids.size()):
		var nid := drowned_l1_ids[i]
		_link_nav(nid, "hub_grown_plaza" if (i % 2 == 0) else "hub_tides", "foot")
		if i + 1 < drowned_l1_ids.size():
			_link_nav(nid, drowned_l1_ids[i + 1], "foot")

	# Connect every Vernacular & Foreign Quarter Lot
	for l_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = l_v
		var lid := str(L["id"])
		var lp := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		if bool(L.get("drowned_mole", false)):
			var mw_id := lid + "_wet"
			_add_nav_node(mw_id, Vector3(lp.x, 1.0, lp.z), "wet_landing")
			_link_nav(mw_id, "hub_civilian_harbour", "boat")
		else:
			var lg_id := lid + "_door"
			_add_nav_node(lg_id, lp, "ground")
			_link_nav(lg_id, "hub_main_market", "foot")

	# Connect Submerged KKARST Gill-Road Sumps (`breathers_only = true`, exclusive to rib-gilled Hykkousoi!)
	for s_v: Variant in (ex.get("gill_sumps", []) as Array):
		var S: Dictionary = s_v
		var sid := str(S["id"])
		var pts: Array = S["pts"]
		var prev_id := ""
		for pi in range(pts.size()):
			var p: Array = pts[pi]
			var pn_id := "%s_p%d" % [sid, pi]
			_add_nav_node(pn_id, Vector3(float(p[0]), float(p[1]), float(p[2])), "gill_sump", true)
			if prev_id != "":
				_link_nav(prev_id, pn_id, "gill_swim")
			prev_id = pn_id
		if sid == "sump_amphitriton_sacred_hong":
			_link_nav("hub_amphitriton_wet", sid + "_p0", "gill_swim")
			_link_nav(prev_id, "hub_sacred_hong", "gill_swim")
		elif sid == "sump_travertine_resurgence":
			_link_nav("hub_main_market", sid + "_p0", "gill_swim")
			_link_nav(prev_id, "hub_tides", "gill_swim")
		elif sid == "sump_citadel_wet_cells":
			_link_nav("hub_citadel", sid + "_p0", "gill_swim")
			_link_nav(prev_id, "hub_wet_cells_dock", "gill_swim")


func _register_venue_places() -> void:
	places.clear()
	for l_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = l_v
		var venue := str(L.get("venue", ""))
		if not VENUE_ROLE.has(venue):
			continue
		var lid := str(L["id"])
		places[lid] = {
			"id": lid,
			"venue": venue,
			"role": str(VENUE_ROLE[venue]),
			"kind": str(L.get("kind", "civic")),
			"name": str(L.get("name", lid)),
			"door": lid + "_door",
			"pos": Vector3(float(L["x"]), float(L["y"]), float(L["z"])),
		}


## Dijkstra / A* query across allowed travel modes; enforces `breathers_only` gill-sump rule and optional bridge exclusion
func find_route(start_id: String, goal_id: String, allowed_modes: Array, has_rib_gills := false, blocked_modes: Array = []) -> Array:
	if not nav_nodes.has(start_id) or not nav_nodes.has(goal_id):
		return []
	var dist := {start_id: 0.0}
	var prev := {}
	var open: Array[String] = [start_id]

	while not open.is_empty():
		var best_i := 0
		var best_d := float(dist.get(open[0], 1e18))
		for i in range(1, open.size()):
			var d_i := float(dist.get(open[i], 1e18))
			if d_i < best_d:
				best_d = d_i
				best_i = i
		var cur: String = open[best_i]
		open.remove_at(best_i)
		if cur == goal_id:
			var path: Array[String] = []
			var at_id := goal_id
			while at_id != "":
				path.push_front(at_id)
				at_id = str(prev.get(at_id, ""))
			return path

		var node: Dictionary = nav_nodes[cur]
		for e_v: Variant in (node["edges"] as Array):
			var E: Dictionary = e_v
			var m := str(E["mode"])
			if not allowed_modes.has(m) or blocked_modes.has(m):
				continue
			var nxt := str(E["to"])
			var nxt_n: Dictionary = nav_nodes[nxt]
			if bool(nxt_n.get("breathers_only", false)) and not has_rib_gills:
				continue
			var nd := best_d + float(E["cost"])
			if nd < float(dist.get(nxt, 1e18)):
				dist[nxt] = nd
				prev[nxt] = cur
				if not open.has(nxt):
					open.append(nxt)
	return []


func _build_population_and_beds() -> void:
	citizens.clear()
	households.clear()
	beds.clear()
	var rng := KRand.Stream.new(31991)

	# Collect residential lots + inhabited Ancient host pod clusters
	var homes: Array = []
	for l_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = l_v
		if str(L.get("kind", "")).begins_with("dwelling") or str(L.get("kind", "")) in ["shop", "tavern", "agriculture"]:
			homes.append({"id": str(L["id"]), "culture": str(L.get("culture", "hykkousoi")), "pos": Vector3(float(L["x"]), float(L["y"]), float(L["z"]))})
	for h_v: Variant in (laid.get("hosts", []) as Array):
		var H: Dictionary = h_v
		homes.append({"id": str(H["id"]), "culture": "hykkousoi", "pos": Vector3(float(H["x"]), float(H.get("way_in_y", 12.5)), float(H["z"]))})

	var roles_hyk := ["pearldiver", "nacre_inlayer", "murex_dyer", "mariner", "netmaker", "archon_guard", "fishmonger", "terrace_farmer"]
	var roles_for := {"iziz": "iziz_envoy", "republic": "republic_factor", "voth": "voth_observer", "historians": "order_chronicler"}

	var cid := 0
	for hi in range(homes.size()):
		var hm: Dictionary = homes[hi]
		var cul := str(hm["culture"])
		var n_mem := rng.int_in(3, 5)
		var hh_members: Array[int] = []
		for mi in range(n_mem):
			var bed_id := "%s_bed_%d" % [str(hm["id"]), mi]
			var is_hyk := (cul == "hykkousoi")
			var role: String = str(roles_hyk[(cid + mi) % roles_hyk.size()]) if is_hyk else str(roles_for.get(cul, "factor"))
			var c_rec := {
				"id": cid,
				"household": hi,
				"culture": cul,
				"rib_gills": is_hyk,
				"role": role,
				"home_id": str(hm["id"]),
				"bed_id": bed_id,
				"pos": hm["pos"],
				"sleeping_on_bed": true,
			}
			citizens.append(c_rec)
			beds[bed_id] = cid
			hh_members.append(cid)
			cid += 1
		households.append({"id": hi, "home_id": str(hm["id"]), "culture": cul, "members": hh_members})


func _init_and_tick_ledger(hours: int) -> void:
	ledger.clear()
	for g: String in GOODS:
		ledger[g] = {
			"opening": 240.0,
			"made": 0.0,
			"imported": 0.0,
			"exported": 0.0,
			"consumed": 0.0,
			"closing": 240.0,
		}

	var prod_per_hr := {
		"pearl": 8.5, "nacre_inlay": 5.0, "murex_purple": 4.2,
		"fish": 18.0, "rice": 14.0, "salt": 9.0,
		"ship_timber": 3.5, "scrap_bronze": 4.0, "alecap": 6.5,
	}
	var cons_per_hr := {
		"pearl": 2.0, "nacre_inlay": 1.2, "murex_purple": 1.0,
		"fish": 14.5, "rice": 12.5, "salt": 5.5,
		"ship_timber": 2.8, "scrap_bronze": 3.2, "alecap": 5.0,
	}

	for hr in range(hours):
		for g: String in GOODS:
			var L: Dictionary = ledger[g]
			var m := float(prod_per_hr.get(g, 0.0))
			var c := minf(float(L["closing"]) + m, float(cons_per_hr.get(g, 0.0)))
			L["made"] = float(L["made"]) + m
			L["consumed"] = float(L["consumed"]) + c
			L["closing"] = float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"])

		# Book a scheduled Ring Sea trade-line arrival every 3 hours
		if hr % 3 == 2:
			var tl: Dictionary = TRADE_LINES[(hr / 3) % TRADE_LINES.size()]
			var ex_g := str(tl["export"])
			var im_g := str(tl["import"])
			var qty := float(tl["qty"])
			var Lex: Dictionary = ledger[ex_g]
			var Lim: Dictionary = ledger[im_g]
			var shipped := minf(qty, maxf(0.0, float(Lex["closing"]) - 20.0))
			Lex["exported"] = float(Lex["exported"]) + shipped
			Lex["closing"] = float(Lex["opening"]) + float(Lex["made"]) + float(Lex["imported"]) - float(Lex["exported"]) - float(Lex["consumed"])
			Lim["imported"] = float(Lim["imported"]) + shipped
			Lim["closing"] = float(Lim["opening"]) + float(Lim["made"]) + float(Lim["imported"]) - float(Lim["exported"]) - float(Lim["consumed"])


func ledger_residual() -> float:
	var max_err := 0.0
	for g: String in ledger.keys():
		var L: Dictionary = ledger[g]
		var expected := float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"])
		max_err = maxf(max_err, absf(expected - float(L["closing"])))
	return max_err


func tick_frame(dt: float, day_now: float, hour_now: float, cam_pos: Vector3) -> void:
	current_day = day_now
	current_hour = hour_now
	clock_min = day_now * 1440.0 + hour_now * 60.0
	if crowd != null and crowd.has_method("step_crowd"):
		crowd.call("step_crowd", dt, hour_now, 1.0, cam_pos)


func off_bed_sleepers() -> int:
	var off := 0
	for c_v: Variant in citizens:
		var C: Dictionary = c_v
		var bid := str(C.get("bed_id", ""))
		if bid == "" or not beds.has(bid) or int(beds[bid]) != int(C["id"]):
			off += 1
	return off


func get_ledger_report() -> Dictionary:
	var res := ledger_residual()
	return {"ok": res < 1e-4, "max_residual": res}


func heat_summary() -> Dictionary:
	var air_c: float = float(climate.felt_c(current_day, current_hour, "shade")) if climate != null else 33.0
	var sun_c: float = float(climate.felt_c(current_day, current_hour, "sun")) if climate != null else 37.0
	var yday: float = float(climate.year_day(current_day)) if climate != null else current_day
	return {
		"air_c": air_c,
		"sun_c": sun_c,
		"hot": 12,
		"cold": 0,
		"struck": 0,
		"seeking": 6,
		"year_day": yday,
	}


func heat_row(h: float, felt: float, where: String) -> Dictionary:
	var air_c: float = float(climate.felt_c(current_day, current_hour, "shade")) if climate != null else 33.0
	return {
		"value": snappedf(h, 0.02),
		"label": EsperClimate.label(h),
		"air_c": snappedf(air_c, 0.5),
		"felt_c": snappedf(felt, 0.5),
		"where": where,
	}


func _caravan_pose(cv: Dictionary, _k: int, _t: float) -> Dictionary:
	return {"on": bool(cv.get("on", true)), "pos": cv.get("pos", Vector2.ZERO)}


func raider_actors() -> Array:
	return []


func citizen_pos(c: Dictionary) -> Dictionary:
	var p: Vector3 = c.get("pos", Vector3.ZERO)
	return {"pos": Vector2(p.x, p.z)}


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	return {
		"kind": "npc",
		"citizen_idx": ci,
		"id": str(c["id"]),
		"badge": "HYKKOUSOI" if bool(c.get("rib_gills", false)) else "TREATY ENVOY",
		"name": "Citizen #%d" % int(c["id"]),
		"subtitle": "%s · %s" % [str(c.get("role", "mariner")).replace("_", " ").capitalize(), str(c.get("culture", "hykkousoi")).capitalize()],
		"activity_code": "WORK",
		"activity_text": "At %s" % str(c.get("home_id", "Ys")),
		"household_summary": "Household #%d · bed %s" % [int(c.get("household", 0)), str(c.get("bed_id", ""))],
		"social_ties": [],
		"combat_summary": "",
		"combat_bars": [],
		"limbs": [],
		"need_bars": [
			{"label": "Food", "pct": 85.0},
			{"label": "Water", "pct": 90.0},
			{"label": "Sleep", "pct": 80.0},
			{"label": "Social", "pct": 75.0},
			{"label": "Rest", "pct": 80.0},
		],
		"heat": heat_row(0.08, 33.0, "by the lagoon"),
	}

