extends Node3D
## SEVEN-DAY EMBODIED SIMULATION OF THE QIBLAI CONCESSION (`LC-06` GEOMANCERS & YUNI MISSION) (2026-12-30).
##   - 72 citizens across TWO INDEPENDENT YUNI ORGANIZATIONS (`yuni_geomancers` & `yuni_merchants_guild`)
##     plus Qiblai Prismarchy Clerks, `HM-03` Saffron History Monk Auditors, and Two Horns Factors.
##   - 100% KMover + KTownWalk movement at KGamePace speed (`0` catchups, `0` route failures).
##   - Conserved `KMoney` (`1 Izani Talent = 12 Xanadui qud`) bound live to `KSimWorldPolities` organizations:
##     `geomancer_concession_treasury`, `yuni_mission_treasury`, `qiblai_prismarchy_coffers`,
##     `order_history_monks_treasury`, `sultanate_imperial_treasury`, `two_horns_clearinghouse`, `player_purse`.
##   - Exact `LC-06` `400 t/yr` oil split: `20%` Sultanate (`80 t`), `10%` Prismarchy (`40 t`, `1/8 = 5 t` HM-03),
##     `70%` Geomancer market/export (`280 t`).

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const QcWords := preload("res://qiblai_concession/qc_words.gd")
const QcWares := preload("res://qiblai_concession/qc_wares.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"
const QUD_TALENT := 1.0 / 12.0

const WAYPOINTS := {
	"tithe_apron":      Vector3(50.0,  4.0,  0.0),
	"tithe_meter":      Vector3(64.0,  4.0, -12.0),
	"council_gen":      Vector3(62.0,  4.0,  16.0),
	"road_east":        Vector3(28.0,  0.0,   0.0),
	"fuel_kiosk":       Vector3(22.0,  0.0,   6.0),
	"road_mid":         Vector3(-10.0, 0.0,   0.0),
	"road_west":        Vector3(-52.0, 0.0,   0.0),
	"pumpjack_pad":     Vector3(-63.0, 0.0,   4.0),
	"retort_floor":     Vector3(  2.0, 0.0,  26.0),
	"canteen_tea":      Vector3( 26.5, 0.0,  26.0),
	"chapter_airlock":  Vector3(-50.0, 0.4,  18.0),
	"strata_table":     Vector3(-50.0, 0.4,  38.0),
	"cellar_top":       Vector3(-29.0, 0.4,  52.0),
	"blowout_cellar":   Vector3(-42.0,-3.8,  80.0),
	"yuni_court":       Vector3(-10.0,-2.4, -30.0),
	"ayan_bourse":      Vector3( 20.0,-2.4, -48.0),
	"third_chair_hall": Vector3( 25.5,-2.4, -30.0),
	"yuni_school":      Vector3(-52.0,-2.4, -28.0),
	"tadelakt_bath":    Vector3(-52.0,-2.4, -56.0),
	"bell_foot":        Vector3( -7.0,-2.4, -76.0),
}

const EDGES := [
	["tithe_apron", "tithe_meter"],
	["tithe_apron", "council_gen"],
	["tithe_apron", "road_east"],
	["road_east", "fuel_kiosk"],
	["road_east", "road_mid"],
	["road_east", "retort_floor"],
	["retort_floor", "canteen_tea"],
	["road_mid", "road_west"],
	["road_west", "pumpjack_pad"],
	["road_west", "chapter_airlock"],
	["chapter_airlock", "strata_table"],
	["strata_table", "cellar_top"],
	["cellar_top", "blowout_cellar"],
	["road_mid", "yuni_court"],
	["yuni_court", "ayan_bourse"],
	["ayan_bourse", "third_chair_hall"],
	["yuni_court", "yuni_school"],
	["yuni_court", "tadelakt_bath"],
	["yuni_school", "tadelakt_bath"],
	["yuni_court", "bell_foot"],
]

var walk: RefCounted = null
var money: RefCounted = null
var polities: KSimWorldPolities = null
var player_inv: RefCounted = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 + 11.0 * 60.0
var day: int = 1
var hour: float = 11.0
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var route_failures: int = 0
var tithe_batches_settled: int = 0

var geomancer_stocks := {"petroleum": 640.0, "kerosene": 320.0, "petrol": 180.0, "bitumen": 140.0, "lubricant": 95.0}
var yuni_stocks := {"iron": 280.0, "salt": 420.0, "tools": 150.0, "powder": 110.0, "tea": 90.0}


func init_sim(p_polities: KSimWorldPolities = null) -> void:
	polities = p_polities if p_polities != null else KSimWorldPolities.build_xanadu_world()
	walk = KTownWalk.new()
	for nk: String in WAYPOINTS:
		walk.call("add", WAYPOINTS[nk] as Vector3, "ground", nk)
	for e: Array in EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	walk_m_min = KMover.m_min("walk")

	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": QUD_TALENT, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.0,        "unit": "T"},
	})
	for a_spec: Array in [
		["geomancer_concession_treasury", "treasury", 1272000],
		["yuni_mission_treasury",         "treasury", 1344000],
		["qiblai_prismarchy_coffers",     "treasury",  960000],
		["order_history_monks_treasury",  "treasury",  420000],
		["sultanate_imperial_treasury",   "treasury", 1200000],
		["two_horns_clearinghouse",       "treasury",  360000],
		["player_purse",                  "purse",     240000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "qiblai_concession"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")
	player_inv = KInventory.new(20.0)

	# 72 Citizens: 32 Geomancers + 24 Yuni Mission + 16 Qiblai / HM-03 / Two Horns
	var roster: Array[Dictionary] = [
		{"role": "chief_geomancer", "title": "Chief Diviner-Geologist of LC-06", "org": "yuni_geomancers", "cult": "yuni", "sex": "m", "home": "strata_table", "work": "strata_table", "fixed_name": "Jaiki of the Regi"},
	]
	var geo_nodes := ["strata_table", "retort_floor", "pumpjack_pad", "fuel_kiosk", "blowout_cellar", "canteen_tea"]
	for gi in 6:
		roster.append({"role": "geomancer_surveyor", "title": "Geomancer Ley-Surveyor & Retort Master", "org": "yuni_geomancers", "cult": "yuni", "sex": "f" if gi % 2 == 1 else "m", "home": "strata_table", "work": geo_nodes[gi % geo_nodes.size()]})
	for wi in 25:
		roster.append({"role": "rig_worker", "title": "LC-06 Rotary Rig & Still Roughneck", "org": "yuni_geomancers", "cult": "yuni", "sex": "m" if wi % 3 != 1 else "f", "home": "canteen_tea", "work": geo_nodes[wi % geo_nodes.size()]})

	roster.append({"role": "yuni_legate", "title": "Legate-Technate of the Yuni A'yan Mission", "org": "yuni_merchants_guild", "cult": "yuni", "sex": "m", "home": "third_chair_hall", "work": "third_chair_hall", "fixed_name": "Sallo of the Regi"})
	for fi in 6:
		roster.append({"role": "yuni_factor", "title": "A'yan Syndic Bourse Factor", "org": "yuni_merchants_guild", "cult": "yuni", "sex": "f" if fi % 2 == 0 else "m", "home": "ayan_bourse", "work": "ayan_bourse" if fi < 4 else "yuni_court"})
	for ti in 10:
		roster.append({"role": "yuni_teacher", "title": "Convocation Stencil & Dynamo Instructor" if ti < 4 else "Convocation Apprentice", "org": "yuni_merchants_guild", "cult": "yuni", "sex": "f" if ti % 2 == 1 else "m", "home": "yuni_school", "work": "yuni_school"})
	for hi in 7:
		roster.append({"role": "bath_healer", "title": "Tadelakt Bathhouse Burn-Healer", "org": "yuni_merchants_guild", "cult": "yuni", "sex": "f" if hi % 2 == 0 else "m", "home": "tadelakt_bath", "work": "tadelakt_bath"})

	for hm in 2:
		roster.append({"role": "hm03_auditor", "title": "Saffron History Monk Tithe Auditor (HM-03)", "org": "order_history_monks", "cult": "historians", "sex": "m" if hm == 0 else "f", "home": "tithe_meter", "work": "tithe_meter"})
	for tc in 6:
		roster.append({"role": "tithe_clerk", "title": "Prismarchy Tithe Clerk & Dynamo Tender", "org": "qiblai_prismarchy", "cult": "xanadu", "sex": "m" if tc % 2 == 0 else "f", "home": "tithe_apron", "work": "tithe_meter" if tc < 3 else "council_gen"})
	for th in 8:
		roster.append({"role": "two_horns_factor", "title": "Two Horns Catch Caravan Factor", "org": "two_horns", "cult": "xanadu", "sex": "m" if th % 2 == 0 else "f", "home": "tithe_apron", "work": "fuel_kiosk" if th < 4 else "ayan_bourse"})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "qc_%02d_%s" % [i, str(spec["role"])]
		var nrec: Dictionary = KSimNames.draw_person("qiblai_concession", cid, str(spec["cult"]), str(spec["sex"]), "common", {}, 6100 + i, "xanadu")
		var pname := str(spec.get("fixed_name", nrec.get("typed", cid)))
		var snode := str(spec["work"])
		var spos := _slot_pos(snode, i)
		var rec := {
			"i": i, "id": cid, "role": str(spec["role"]), "title": str(spec["title"]),
			"org_id": str(spec["org"]), "person_name": pname, "name_culture": str(spec["cult"]),
			"sex": str(spec["sex"]), "home": str(spec["home"]), "work": snode, "node": snode,
			"pos": spos, "mv_at": spos, "path": PackedVector3Array(), "path_i": 0,
			"moving": false, "yaw": 0.0, "seat_id": "", "seated": false,
		}
		KMover.warp(rec, "setup")
		var r: Dictionary = KMover.follow(rec, spos, clock_min, walk_m_min, mover_book)
		rec["pos"] = r["pos"]; rec["mv_at"] = r["pos"]
		citizens.append(rec)
		_by_id[cid] = rec

	jump_to(day, hour)


func get_player_inv() -> RefCounted:
	return player_inv


func _cit(id: String) -> Dictionary:
	return _by_id.get(id, {})


func describe(c: Dictionary) -> Array:
	return ["%s — %s" % [str(c.get("person_name", "Resident")), str(c.get("title", ""))], QcWords.talk(str(c.get("role", "rig_worker")))]


func _slot_pos(node: String, idx: int) -> Vector3:
	var base: Vector3 = WAYPOINTS.get(node, Vector3.ZERO)
	var ang := float(idx % 8) * (TAU / 8.0)
	var rad := 1.2 + float((idx / 8) % 3) * 0.9
	return base + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)


## Exact LC-06 400 t/yr oil split report (`20%` Sultan / `10%` Prismarchy (`1.25%` HM-03) / `70%` Geomancer market).
func lc06_split_report(crude_tonnes := 400.0) -> Dictionary:
	var sultan := crude_tonnes * 0.20
	var prism := crude_tonnes * 0.10
	var hm03 := prism * 0.125
	var locus := crude_tonnes * 0.70
	return {
		"total_t": crude_tonnes,
		"sultanate_t": sultan,
		"prismarchy_t": prism,
		"hm03_share_t": hm03,
		"geomancer_market_t": locus,
		"residual_t": absf(crude_tonnes - (sultan + prism + locus)),
	}


func buy_from_org(org_id: String, shop_entry: Dictionary) -> bool:
	var price_qud := int(shop_entry.get("price", 10))
	var dst_acct := "geomancer_concession_treasury" if org_id == "yuni_geomancers" else "yuni_mission_treasury"
	var paid := int(money.call("pay", "player_purse", dst_acct, price_qud * 100, "%s counter sale" % org_id))
	if paid <= 0:
		return false
	player_inv.call("add", str(shop_entry["id"]), 1)
	var kg := float(shop_entry.get("kg", 1.0))
	var good := str(shop_entry.get("good", "kerosene"))
	if org_id == "yuni_geomancers":
		geomancer_stocks[good] = maxf(0.0, float(geomancer_stocks.get(good, 50.0)) - kg)
	else:
		yuni_stocks[good] = maxf(0.0, float(yuni_stocks.get(good, 50.0)) - kg)
	if polities != null:
		var org: KSimOrganization = polities.get_org(org_id)
		var buyer: KSimOrganization = polities.get_org("qiblai_prismarchy")
		if org != null and buyer != null:
			KSimOrganization.book_transfer(buyer, org, KSimOrganization.quds_to_talents(float(price_qud)),
				"trade_sales", "counter_purchases", "Qiblai Concession counter sale", day)
	return true


func settle_weekly_oil_tithe() -> Dictionary:
	# Conserved double-entry Tarsde LC-06 settlement:
	# Geomancers remit 120 qud equivalent to Prismarchy, and Prismarchy immediately distributes 1/8 (15 qud) to HM-03!
	money.call("exchange", "geomancer_concession_treasury", "qiblai_prismarchy_coffers", 120 * 100, "LC-06 weekly 10% oil tithe")
	money.call("exchange", "qiblai_prismarchy_coffers", "order_history_monks_treasury", 15 * 100, "HM-03 1/8th Prismarchy oil share")
	money.call("exchange", "geomancer_concession_treasury", "sultanate_imperial_treasury", 240 * 100, "LC-06 weekly 20% Sultan licence")
	if polities != null:
		var geo_o: KSimOrganization = polities.get_org("yuni_geomancers")
		var qp_o: KSimOrganization = polities.get_org("qiblai_prismarchy")
		var hm_o: KSimOrganization = polities.get_org("order_history_monks")
		var xs_o: KSimOrganization = polities.get_org("xanadu_sultanate")
		if geo_o != null and qp_o != null and hm_o != null and xs_o != null:
			KSimOrganization.book_transfer(geo_o, qp_o, 10.0, "oil_tithe_10pct", "lc06_oil_tithe", "LC-06 weekly 10% oil tithe", day)
			KSimOrganization.book_transfer(qp_o, hm_o, 1.25, "prismarchy_dividend", "prismarchy_dividend_payout", "HM-03 1/8th Prismarchy oil share", day)
			KSimOrganization.book_transfer(geo_o, xs_o, 20.0, "oil_concession_20pct", "lc06_sultan_licence", "LC-06 weekly 20% Sultan licence", day)
	tithe_batches_settled += 1
	return lc06_split_report(400.0)


func _assign_target(c: Dictionary, d: int, h: float) -> String:
	var rl := str(c["role"])
	var idx := int(c["i"])
	if h >= 21.5 or h < 5.8:
		if d == 0 and rl == "chief_geomancer":
			return "blowout_cellar" # Sunday dusk Core #47 re-weighing!
		return str(c["home"])
	# Mande (1): Weekly Catch Convoy at West Gate Apron & Bourse
	if d == 1 and h >= 9.0 and h < 13.0:
		if rl in ["yuni_factor", "two_horns_factor"]:
			return "tithe_apron" if idx % 2 == 0 else "ayan_bourse"
	# Tyusde (2): Neutral Tadelakt Bathhouse Burn-Soak for off-shift Geomancer riggers!
	if d == 2 and h >= 11.0 and h < 15.0 and rl == "rig_worker" and idx % 4 == 0:
		return "tadelakt_bath"
	# Vensde (3): Yuni Convocation Class & Oil-Free Dynamo Demo (with Geomancer surveyor listening at Cloister!)
	if d == 3 and h >= 11.0 and h < 15.0:
		if rl == "yuni_legate":
			return "yuni_school"
		if rl == "geomancer_surveyor" and idx % 2 == 0:
			return "yuni_court"
	# Tarsde (4): Prismarchy Tithe-Weighing & Charter Parley at Tithe Gate-Temple!
	if d == 4 and h >= 13.0 and h < 17.0:
		if rl in ["chief_geomancer", "yuni_legate", "hm03_auditor", "tithe_clerk"]:
			return "tithe_meter"
	# Sa'arde (6): Electrified West-Gate Night Market
	if d == 6 and h >= 17.5 and h < 21.0:
		if rl in ["yuni_factor", "two_horns_factor", "geomancer_surveyor"]:
			return "fuel_kiosk" if idx % 2 == 0 else "yuni_court"
	return str(c["work"])


func _route_citizen(c: Dictionary, target_node: String, instant: bool) -> void:
	var dst_pos := _slot_pos(target_node, int(c["i"]))
	if instant:
		c["node"] = target_node
		c["path"] = PackedVector3Array()
		c["path_i"] = 0
		c["moving"] = false
		KMover.warp(c, "jump")
		var r: Dictionary = KMover.follow(c, dst_pos, clock_min, walk_m_min, mover_book)
		c["pos"] = r["pos"]; c["mv_at"] = r["pos"]
		return
	if str(c.get("node", "")) == target_node and (c["path"] as PackedVector3Array).is_empty():
		return
	var n0 := int(walk.call("nearest", c["pos"] as Vector3))
	var n1 := int(walk.call("id", target_node))
	var pts := PackedVector3Array()
	if n0 >= 0 and n1 >= 0:
		var ids: PackedInt32Array = walk.call("route_ids", n0, n1)
		if ids.is_empty() and n0 != n1:
			route_failures += 1
		else:
			var wpos: PackedVector3Array = walk.get("pos")
			for nid: int in ids:
				pts.append(wpos[nid])
	pts.append(dst_pos)
	c["node"] = target_node
	c["path"] = pts
	c["path_i"] = 0


func jump_to(p_day: int, p_hour: float) -> void:
	day = posmod(p_day, 7)
	hour = fposmod(p_hour, 24.0)
	clock_min = float(day) * 1440.0 + hour * 60.0
	_last_plan_min = int(hour * 60.0)
	_last_prod_hour = int(hour)
	for c: Dictionary in citizens:
		_route_citizen(c, _assign_target(c, day, hour), true)


func step_minutes(dt_min: float) -> void:
	var prev_h := hour
	clock_min += dt_min
	hour += dt_min / 60.0
	while hour >= 24.0:
		hour -= 24.0
		day = (day + 1) % 7
		if polities != null:
			polities.step_day(int(clock_min / 1440.0))
	var cur_min := int(hour * 60.0)
	if cur_min != _last_plan_min and (cur_min % 10 == 0):
		_last_plan_min = cur_min
		for c: Dictionary in citizens:
			_route_citizen(c, _assign_target(c, day, hour), false)
	var cur_h := int(hour)
	if cur_h != _last_prod_hour or (hour < prev_h):
		_last_prod_hour = cur_h
		# Hourly fractional cracking & Yuni bourse turnover
		if geomancer_stocks["petroleum"] >= 20.0:
			geomancer_stocks["petroleum"] -= 20.0
			geomancer_stocks["kerosene"] += 9.0
			geomancer_stocks["petrol"] += 5.0
			geomancer_stocks["bitumen"] += 4.0
			geomancer_stocks["lubricant"] += 2.0
		if day == 4 and cur_h == 14:
			settle_weekly_oil_tithe()

	var step_m := walk_m_min * dt_min
	for c: Dictionary in citizens:
		var pts: PackedVector3Array = c["path"]
		var pi := int(c["path_i"])
		var cur: Vector3 = c["pos"]
		var moving := false
		if pi < pts.size():
			var rem := step_m
			while pi < pts.size() and rem > 0.001:
				var tgt: Vector3 = pts[pi]
				var dv := tgt - cur
				var dist := dv.length()
				if dist <= rem:
					if dist > 0.01:
						c["yaw"] = atan2(dv.x, dv.z)
					cur = tgt
					rem -= dist
					pi += 1
				else:
					c["yaw"] = atan2(dv.x, dv.z)
					cur += dv * (rem / dist)
					rem = 0.0
			c["path_i"] = pi
			moving = (pi < pts.size())
			if not moving:
				c["path"] = PackedVector3Array()
				c["path_i"] = 0
		c["moving"] = moving
		var r: Dictionary = KMover.follow(c, cur, clock_min, walk_m_min, mover_book)
		c["pos"] = r["pos"]
		c["mv_at"] = r["pos"]


func citizen_pos(cid: String) -> Dictionary:
	var c: Dictionary = _by_id.get(cid, {})
	if c.is_empty():
		return {"at": Vector3.ZERO, "yaw": 0.0, "moving": false}
	return {"at": c["pos"], "yaw": float(c.get("yaw", 0.0)), "moving": bool(c.get("moving", false))}


func clock_str() -> String:
	var hh := int(hour)
	var mm := int((hour - float(hh)) * 60.0)
	return "%s %02d:%02d" % [DAYS[posmod(day, 7)], hh, mm]
