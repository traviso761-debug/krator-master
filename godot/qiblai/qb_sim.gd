extends Node
## Embodied Qiblai Prismarchy Sacred Precinct, Weekly Rainbow Temple Schedule & Double Dark Sim (`godot/qiblai/qb_sim.gd`).
## Populates Qiblai's Sacred Precinct & Gate Markets with ~180 living monks across all 8 Orders, pilgrims,
## White Lily healers, Prismarch councillors, Yuni Geomancers/Merchants, Two-Horns factors & lay citizens!
##   - Uses 100% verified `godot_native_peoples.json` `(people, tier)` outfits (`monk_crimson`, `historians:monk`,
##     `monk_beacon`, `monk_viridian`, `monk_iridescent`, `monk_azure`, `monk_violet_storm`, `monk_white_lily`,
##     `qib_prismarch_councillor`, `qib_kora_pilgrim`, `house_two_horns`, `yuni:geomancer`, `yuni:yun_ayan_guild_syndic`)
##   - Drives `KratorSimCrowd` with `external_sim_driven = true` and `exact_y = true` via `KMover.follow` so elevated
##     Council Chamber (`+3.62 m`), White Lily Ward (`+0.92 m`), Monastery Plinth (`+1.0 m`), and Rainbow Temple
##     Podium (`+0.40..2.40 m`) residents NEVER snap underground!
##   - Executes the 7-Day Rainbow Temple Community Activity (`09:30–13:00`) & Sacred Ritual (`16:00–19:00`) rotation
##     across the 7 non-Historian Monasteries, and brings out the History Monks (`HM-03`) for their traditional
##     Rainbow Temple ceremony ONLY on **Double Dark** (`posmod(int(floor(day)) + 1, 91) == 0`).

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")
const QbRituals := preload("res://qiblai/qb_rituals.gd")
const KMover := preload("res://krator/kmover.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const Crowd := preload("res://krator/sim_crowd.gd")

var money := {"decree_treasury": 9500.0, "monasteries": 3200.0, "oil_guild": 2400.0, "pilgrim_waqf": 1800.0}
var initial_sum := 0.0
var kora_turns := 0
var oil_barrels := 0.0
var population := 480
var sim_time := 0.0
var sim_day := 1.0
var sim_hour := 10.4
var clock_min := 1440.0 + 10.4 * 60.0
var walk_m_min := 4.29
var host_ref: Node3D = null
var base_kora_y := -1896.20
var crowd: KratorSimCrowd = null
var active_ritual: Dictionary = {}
var ritual_counts: Dictionary = {}
var metrics := {"mover": {"catchups": 0, "catchup_m_max": 0.0, "warps": 0, "examples": []}}

var _acc := 0.0
var _kora_cits: Array = []
var _robed_walkers: Array = []
var _robed_root: Node3D = null
var _day_crowd_root: Node3D = null
var _night_crowd_root: Node3D = null
var _is_night_crowd := false

const TIER_MAP := {
	"monk_crimson":      ["xanadu", "monk_crimson",      "order_flashing_eye"],
	"monk_saffron":      ["historians", "monk",          "order_history_monks"],
	"monk_beacon":       ["xanadu", "monk_beacon",       "order_beacon"],
	"monk_viridian":     ["xanadu", "monk_viridian",     "order_viridian_thought"],
	"monk_iridescent":   ["xanadu", "monk_iridescent",   "order_iridescent_flow"],
	"monk_azure":        ["xanadu", "monk_azure",        "order_azure_dream"],
	"monk_violet_storm": ["xanadu", "monk_violet_storm", "order_violet_storm"],
	"monk_white_lily":   ["xanadu", "monk_white_lily",   "order_white_lily"],
	"prismarch":         ["xanadu", "qib_prismarch_councillor", ""],
	"pilgrim":           ["xanadu", "qib_kora_pilgrim",  ""],
	"priest":            ["xanadu", "priest",            "order_white_lily"],
	"town":              ["xanadu", "town",              ""],
	"twohorns":          ["xanadu", "house_two_horns",   ""],
	"hired_musketeer":   ["xanadu", "hired_musketeer",   ""],
	"askari":            ["xanadu", "askari",            ""],
	"yuni_geomancer":    ["yuni",   "geomancer",         ""],
	"yuni_merchant":     ["yuni",   "yun_ayan_guild_syndic", ""],
}

const VENUE_PLACES := {
	"transshipment_caravanserai": {"name": "Catch Tank-Wagon & Camel Transshipment Caravanserai", "kind": "transshipment_yard",
		"role": "warehouse", "store": "oil_barrels", "tiers": ["twohorns", "yuni_merchant"]},
	"magistrate_court": {"name": "Prismatic Council Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["prismarch", "town"]},
	"order_chapterhouse": {"name": "Order of Historians HM-03 Saffron Spoke Monastery", "kind": "order_chapterhouse",
		"role": "religious", "tiers": ["monk_saffron", "monk_saffron"]},
	"mercenary_bourse": {"name": "Two Horns Muster Court (Mercenary Bourse #6-South)", "kind": "mercenary_bourse", "role": "hall",
		"tiers": ["hired_musketeer", "askari"]},
}
var places: Array = []


func _add_cit(role_key: String, p0: Vector3, p1: Vector3, extra := {}) -> void:
	var idx := _kora_cits.size()
	var tm: Array = TIER_MAP.get(role_key, TIER_MAP["town"])
	var people := str(tm[0])
	var tier := str(tm[1])
	var ord := str(extra.get("order_id", tm[2]))
	var id := "qb.cit.%03d" % idx
	var name_cult := "historians" if people == "historians" else ("yuni" if people == "yuni" else "xanadu")
	var nrec := KSimNames.draw_person("qiblai", id, name_cult)
	var sex := str(nrec.get("sex", "f" if idx % 3 == 1 else "m"))
	var phase := fposmod(float(idx) * 0.37, 1.0)
	var start_p := p0.lerp(p1, phase)
	if extra.has("interior_y"):
		var iy := float(extra["interior_y"])
		p0.y = iy
		p1.y = iy
		start_p.y = iy
	var ang_temple := float(idx % 24) * TAU / 24.0 + float(idx) * 0.07
	var r_act := 42.0 + float(idx % 5) * 3.2
	var r_rit := 24.0 + float(idx % 4) * 2.8
	var c := {
		"id": id,
		"i": idx,
		"name": str(nrec.get("name", id)),
		"sex": sex,
		"role_key": role_key,
		"people": people,
		"tier": tier,
		"order_id": ord,
		"home": p0,
		"work": p1,
		"activity_spot": Vector3(sin(ang_temple) * r_act, base_kora_y + 0.08, cos(ang_temple) * r_act),
		"ritual_spot": Vector3(sin(ang_temple) * r_rit, base_kora_y + 0.08, cos(ang_temple) * r_rit),
		"pos": start_p,
		"yaw": atan2(p1.x - p0.x, p1.z - p0.z),
		"t": phase,
		"dir": 1.0,
		"walking": true,
		"in_ritual": false,
		"clip": "walk",
		"fixed_interior": extra.has("interior_y"),
	}
	if extra.has("interior_y"):
		c["interior_y"] = float(extra["interior_y"])
	KMover.warp(c, "setup")
	_kora_cits.append(c)


func setup(host: Node3D, base_y: float) -> void:
	host_ref = host
	base_kora_y = base_y
	walk_m_min = KMover.m_min("walk")
	if host != null and host.get("sky") != null:
		sim_day = float(host.get("sky").day)
		sim_hour = float(host.get("sky").hour)
	clock_min = floorf(sim_day) * 1440.0 + sim_hour * 60.0
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	_kora_cits.clear()
	ritual_counts.clear()
	for oid: String in QbRituals.SPOKE_ORDER_IDS:
		ritual_counts[oid] = 0

	var y_pr := base_y - 2.20   # Y_PRECINCT = -1898.40
	var kora_roles := [
		"monk_crimson", "monk_beacon", "monk_viridian", "monk_iridescent",
		"monk_azure", "monk_violet_storm", "monk_white_lily", "pilgrim", "town",
	]

	# 1. Kora Square Circumambulation Pilgrims & Monks (32 walkers along Kora ring & Temple approach!)
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var r := 49.5 + float(i % 4) * 2.2
		var p0 := Vector3(sin(a) * r, base_y + 0.08, cos(a) * r)
		var a_next := a + 0.52
		var p1 := Vector3(sin(a_next) * r, base_y + 0.08, cos(a_next) * r)
		_add_cit(kora_roles[i % kora_roles.size()], p0, p1)

	# 2. Hero Sightline Monks, Pilgrims & Healers
	var hero_walkers := [
		[Vector3(3.5, base_y + 0.08, 42.0),   Vector3(-3.5, base_y + 0.08, 36.5), "monk_crimson"],
		[Vector3(-4.2, base_y + 0.08, 45.5),  Vector3(2.8, base_y + 0.08, 39.0),  "monk_beacon"],
		[Vector3(9.5, base_y + 0.08, 46.0),   Vector3(16.0, base_y + 0.08, 49.0), "monk_white_lily"],
		[Vector3(-9.5, base_y + 0.08, 59.5),  Vector3(-2.0, base_y + 0.08, 61.5), "monk_iridescent"],
		[Vector3(-15.5, base_y + 0.08, 60.5), Vector3(-7.0, base_y + 0.08, 62.5), "monk_beacon"],
		[Vector3(6.0, base_y + 0.08, 62.0),   Vector3(18.0, base_y + 0.08, 62.5), "monk_violet_storm"],
		[Vector3(2.5, base_y + 0.08, 51.5),   Vector3(5.2, base_y + 0.08, 50.8),  "monk_azure"],
		[Vector3(-6.2, base_y + 0.08, 52.5),  Vector3(-9.0, base_y + 0.08, 54.0), "pilgrim"],
		[Vector3(14.5, base_y + 0.08, 56.5),  Vector3(11.8, base_y + 0.08, 57.5), "monk_viridian"],
		[Vector3(-18.5, base_y + 0.08, 57.0), Vector3(-15.0, base_y + 0.08, 58.2),"twohorns"],
		[Vector3(-2.2, y_pr + 0.08, 198.0),   Vector3(-2.2, y_pr + 0.08, 178.0),  "monk_iridescent"],
		[Vector3(2.4, y_pr + 0.08, 192.0),    Vector3(2.4, y_pr + 0.08, 170.0),   "monk_beacon"],
		[Vector3(-3.8, y_pr + 0.08, 184.0),   Vector3(-1.2, y_pr + 0.08, 162.0),  "pilgrim"],
		[Vector3(1.6, y_pr + 0.08, 172.0),    Vector3(1.6, y_pr + 0.08, 152.0),   "monk_white_lily"],
		[Vector3(84.5, y_pr + 0.08, -96.5),   Vector3(90.5, y_pr + 0.08, -102.5), "monk_saffron"],
		[Vector3(99.5, y_pr + 0.08, -87.0),   Vector3(105.5, y_pr + 0.08, -93.0), "monk_saffron"],
		[Vector3(-114.0, y_pr + 1.0, -114.0), Vector3(-118.0, y_pr + 1.0, -121.0),"monk_white_lily", {"interior_y": y_pr + 1.0}],
		[Vector3(-119.0, y_pr + 1.0, -113.0), Vector3(-113.0, y_pr + 1.0, -119.0),"town",            {"interior_y": y_pr + 1.0}],
		[Vector3(-112.0, y_pr + 1.0, -121.0), Vector3(-121.0, y_pr + 1.0, -118.0),"monk_white_lily", {"interior_y": y_pr + 1.0}],
	]
	for hw: Array in hero_walkers:
		_add_cit(str(hw[2]), hw[0] as Vector3, hw[1] as Vector3, hw[3] if hw.size() > 3 else {})

	# 3. All 4 Cardinal Processional Avenues
	var ave_roles := ["monk_iridescent", "monk_beacon", "monk_crimson", "monk_violet_storm"]
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for k_i in range(5):
			var lane_x := (-3.6 + float(k_i % 3) * 3.6) + (0.6 if k_i >= 3 else -0.6)
			var z0 := 104.0 + float(k_i) * 18.0
			var z1 := z0 + (18.0 if k_i % 2 == 0 else -16.0)
			_add_cit(ave_roles[side_i] if k_i % 2 == 0 else "pilgrim", b * Vector3(lane_x, y_pr + 0.08, z0), b * Vector3(lane_x, y_pr + 0.08, z1))

	# 4. All 8 Great Monasteries (6 Order-matched monks per Monastery = 48 dedicated Monastery Brothers & Sisters
	#    who keep their Spoke rule on ordinary days and process to the Rainbow Temple on their Order's ritual day!)
	var mon_defs := [
		["monk_crimson",      Vector3(0.0, y_pr + 1.0, -144.0)],
		["monk_saffron",      Vector3(116.0, y_pr + 1.0, -116.0)],
		["monk_beacon",       Vector3(144.0, y_pr + 1.0, 0.0)],
		["monk_viridian",     Vector3(116.0, y_pr + 1.0, 116.0)],
		["monk_iridescent",   Vector3(0.0, y_pr + 1.0, 144.0)],
		["monk_azure",        Vector3(-116.0, y_pr + 1.0, 116.0)],
		["monk_violet_storm", Vector3(-144.0, y_pr + 1.0, 0.0)],
		["monk_white_lily",   Vector3(-116.0, y_pr + 1.0, -116.0)],
	]
	for md: Array in mon_defs:
		var r_key := str(md[0])
		var mc: Vector3 = md[1]
		for mi in range(6):
			var a0 := float(mi) * TAU / 6.0 + 0.3
			var a1 := a0 + 0.85
			var p0 := mc + Vector3(cos(a0) * 10.5, 0.0, sin(a0) * 10.5)
			var p1 := mc + Vector3(cos(a1) * 12.5, 0.0, sin(a1) * 12.5)
			_add_cit(r_key, p0, p1, {"monastery_brother": true})

	# 5. All 4 Corner Meditation Gardens
	var garden_walkers := [
		[Vector3(166.0, y_pr + 0.08, -155.5), Vector3(177.5, y_pr + 0.08, -155.5), "monk_crimson"],
		[Vector3(156.2, y_pr + 0.08, 162.0),  Vector3(156.2, y_pr + 0.08, 188.0),  "monk_beacon"],
		[Vector3(162.0, y_pr + 0.08, 156.2),  Vector3(188.0, y_pr + 0.08, 156.2),  "monk_iridescent"],
		[Vector3(-176.0, y_pr + 0.08, 165.0), Vector3(-165.0, y_pr + 0.08, 176.0), "monk_azure"],
		[Vector3(-168.0, y_pr + 0.08, -168.0),Vector3(-176.0, y_pr + 0.08, -166.0),"monk_violet_storm"],
	]
	for gw: Array in garden_walkers:
		_add_cit(str(gw[2]), gw[0] as Vector3, gw[1] as Vector3)

	# 6. Grand Prismatic Council Chamber (8 Prismarchs / Councillors on elevated +3.62 m floor — Sultan's 9th Seat stays EMPTY!)
	var y_cc := base_y + 3.62
	var cc_monks := [
		[Vector3(-7.4, y_cc, -6.2), Vector3(-6.2, y_cc, -5.0), "monk_crimson"],
		[Vector3(7.4, y_cc, -6.2),  Vector3(6.2, y_cc, -5.0),  "monk_saffron"],
		[Vector3(5.4, y_cc, -9.2),  Vector3(4.2, y_cc, -8.4),  "monk_beacon"],
		[Vector3(-10.2, y_cc, 2.2), Vector3(-9.2, y_cc, 1.2),  "monk_violet_storm"],
		[Vector3(10.2, y_cc, 2.4),  Vector3(9.0, y_cc, 1.4),   "monk_iridescent"],
		[Vector3(-5.8, y_cc, 8.8),  Vector3(-4.2, y_cc, 8.2),  "monk_azure"],
		[Vector3(5.8, y_cc, 8.6),   Vector3(4.4, y_cc, 8.0),   "monk_viridian"],
		[Vector3(-5.4, y_cc, -9.2), Vector3(-4.2, y_cc, -8.4), "monk_white_lily"],
	]
	for cm: Array in cc_monks:
		_add_cit(str(cm[2]), cm[0] as Vector3, cm[1] as Vector3, {"interior_y": y_cc})

	# White Lily Hospital West Patient Ward (-116, -116 rotated +45 deg, elevated +0.92 m floor)
	var wh_basis := Basis(Vector3.UP, atan2(116.0, 116.0))
	var wh_orig := Vector3(-116.0, y_pr + 0.92, -116.0)
	for wi_h: Array in [[Vector3(-19.4, 0.0, -7.5), Vector3(-19.4, 0.0, -2.5), "monk_white_lily"],
		[Vector3(-19.2, 0.0, 1.0), Vector3(-19.2, 0.0, 6.5), "monk_white_lily"],
		[Vector3(-19.6, 0.0, 8.0), Vector3(-19.6, 0.0, 12.0), "town"]]:
		_add_cit(str(wi_h[2]), wh_orig + wh_basis * (wi_h[0] as Vector3), wh_orig + wh_basis * (wi_h[1] as Vector3), {"interior_y": y_pr + 0.92})

	# 7. Lay Quarter Ring Boulevards, Markets & West Oilfield / Yuni Trade Enclave Envoys
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for bu: float in [-165.0, -95.0, 45.0, 122.0, 152.0, 180.0]:
			var rk := "yuni_merchant" if (side_i == 3 and bu < 0.0) else ("twohorns" if int(abs(bu)) % 2 == 0 else "town")
			_add_cit(rk, b * Vector3(bu, -1899.9, 229.5), b * Vector3(bu + 12.0, -1899.9, 231.5))
	# West Oilfield Geomancers & Yuni Merchants
	_add_cit("yuni_geomancer", Vector3(-428.0, float(host.call("height_at", -428.0, -68.0)), -68.0), Vector3(-416.0, float(host.call("height_at", -416.0, -62.0)), -62.0))
	_add_cit("yuni_merchant",  Vector3(-420.0, float(host.call("height_at", -420.0, -76.0)), -76.0), Vector3(-408.0, float(host.call("height_at", -408.0, -72.0)), -72.0))

	var city: Variant = host.get("city")
	_register_places(city.get("placed_lots") as Array if city is RefCounted else [], base_y)

	active_ritual = QbRituals.active_schedule(sim_day, sim_hour)
	_setup_crowd_or_robed(host, city)
	_apply_schedule_targets(true)


func _setup_crowd_or_robed(host: Node3D, city: Variant) -> void:
	if bool(host.get("enable_crowd")) and Crowd.has_character_pieces():
		crowd = Crowd.new()
		crowd.name = "QiblaiSimCrowd"
		var specs: Array[Dictionary] = []
		for i in _kora_cits.size():
			var c: Dictionary = _kora_cits[i]
			specs.append({
				"id": str(c["id"]),
				"people": str(c["people"]),
				"tier": str(c["tier"]),
				"body": "mpfb_female" if str(c["sex"]) == "f" else "mpfb_male",
				"seed": 71000 + i * 137,
				"group": "qiblai",
				"schedules": {"day": [Crowd._wp(c["pos"] as Vector3, 5.0)]},
			})
		crowd.set("spawn_specs", specs)
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 32)
		crowd.set("cull_dist", 260.0)
		crowd.set("mid_mesh_dist", 14.0)
		crowd.set("far_mesh_dist", 32.0)
		crowd.set("far_share_dist", 42.0)
		add_child(crowd)
	elif bool(host.get("enable_crowd")) and city is RefCounted:
		var pr: RefCounted = city.get("precinct")
		if pr != null and pr.get("mats") is QbMats:
			_spawn_robed_pilgrims(host, pr.get("mats") as QbMats)


func _surface_y(p: Vector3, c: Dictionary) -> float:
	if c.has("interior_y"):
		return float(c["interior_y"])
	if host_ref == null:
		return p.y
	var r := maxf(absf(p.x), absf(p.z))
	# Preserve Monastery plinth height (+1.0 m over Y_PRECINCT) when inside a spoke monastery footprint!
	if r > 88.0 and r < 176.0 and p.y > (base_kora_y - 2.20) + 0.55:
		return (base_kora_y - 2.20) + 1.0
	return float(host_ref.call("surface_height_at", p.x, p.z))


func jump_to_schedule(day: float, hour: float) -> Dictionary:
	sim_day = day
	sim_hour = hour
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	active_ritual = QbRituals.active_schedule(sim_day, sim_hour)
	_apply_schedule_targets(true)
	if host_ref != null and host_ref.get("sky") != null:
		host_ref.get("sky").day = sim_day
		host_ref.get("sky").hour = sim_hour
		host_ref.get("sky")._update()
	return active_ritual


func _apply_schedule_targets(snap_now: bool) -> void:
	var active_oid := str(active_ritual.get("order_id", ""))
	var at_temple := bool(active_ritual.get("active_at_temple", false))
	var phase := str(active_ritual.get("phase", "MONASTERY_ROUTINE"))
	var r_clip := str(active_ritual.get("clip", "talk_open"))
	for oid_k: String in ritual_counts.keys():
		ritual_counts[oid_k] = 0

	for i in _kora_cits.size():
		var c: Dictionary = _kora_cits[i]
		if bool(c.get("fixed_interior", false)):
			c["in_ritual"] = false
			continue
		var ord := str(c.get("order_id", ""))
		# History Monks (`order_history_monks`) NEVER join a weekly Rainbow Temple day — ONLY Double Dark!
		var called := false
		if at_temple and ord != "" and ord == active_oid:
			if ord == "order_history_monks":
				called = bool(active_ritual.get("is_double_dark", false))
			else:
				called = not bool(active_ritual.get("is_double_dark", false))
		if called:
			c["in_ritual"] = true
			ritual_counts[ord] = int(ritual_counts.get(ord, 0)) + 1
			var tgt: Vector3 = c["activity_spot"] if phase in ["MORNING_CALL", "COMMUNITY_ACTIVITY"] else c["ritual_spot"]
			c["ritual_target"] = tgt
			c["ritual_clip"] = r_clip
			if snap_now and phase in ["COMMUNITY_ACTIVITY", "TEMPLE_RITUAL"]:
				c["pos"] = tgt
				c["yaw"] = atan2(-tgt.x, -tgt.z) # face inward toward the Rainbow Temple Broken Wheel!
				c["walking"] = false
				KMover.warp(c, "jump")
		else:
			var was_rit := bool(c.get("in_ritual", false))
			c["in_ritual"] = false
			if snap_now and was_rit:
				var hm: Vector3 = c["home"]
				var wk: Vector3 = c["work"]
				var p := hm.lerp(wk, float(c["t"]))
				p.y = _surface_y(p, c)
				c["pos"] = p
				c["walking"] = true
				KMover.warp(c, "jump")


func _spawn_robed_pilgrims(_host: Node3D, mats: QbMats) -> void:
	_robed_root = Node3D.new()
	_robed_root.name = "QiblaiRobedPilgrims"
	add_child(_robed_root)
	_day_crowd_root = Node3D.new()
	_day_crowd_root.name = "DayPilgrims"
	_robed_root.add_child(_day_crowd_root)
	_night_crowd_root = Node3D.new()
	_night_crowd_root.name = "NightVigils"
	_night_crowd_root.visible = false
	_robed_root.add_child(_night_crowd_root)
	_robed_walkers.clear()

	var tier_style := {
		"monk_crimson":      ["w.cr",     "qb.rug.go",     "b.cr",      true,  true],
		"monk_saffron":      ["w.sf",     "qb.order.blue", "qb.gilt.m", true,  true],
		"monk_beacon":       ["w.sf",     "qb.rug.go",     "qb.gilt.m", true,  true],
		"monk_viridian":     ["w.gr",     "qb.rug.go",     "b.gr",      true,  false],
		"monk_iridescent":   ["w.tq",     "qb.linen",      "b.tq",      false, true],
		"monk_azure":        ["w.bl",     "qb.linen",      "b.bl",      false, true],
		"monk_violet_storm": ["w.vi",     "qb.rug.go",     "b.vi",      true,  false],
		"monk_white_lily":   ["qb.linen", "qb.jade.cloth", "qb.wash",   false, true],
		"prismarch":         ["w.sf",     "qb.gilt.m",     "qb.gilt.m", true,  false],
		"pilgrim":           ["qb.timber","qb.azure.cloth","qb.plinth", false, false],
		"town":              ["qb.timber","qb.azure.cloth","qb.plinth", false, false],
		"twohorns":          ["qb.banco", "qb.rug.cr",     "qb.timber", true,  true],
		"yuni_geomancer":    ["w.tq",     "qb.gilt.m",     "b.tq",      true,  true],
		"yuni_merchant":     ["w.bl",     "qb.rug.go",     "qb.wash",   false, true],
	}
	var baked := {}
	for t_key: String in tier_style.keys():
		var st: Array = tier_style[t_key]
		var k := Kit.new()
		var robe_k := str(st[0])
		var shawl_k := str(st[1])
		var hat_k := str(st[2])
		k.bx("qb.lacq.k", -0.12, 0.005, -0.04, -0.02, 0.13, 0.15, 0.02)
		k.bx("qb.lacq.k", 0.02, 0.005, -0.14, 0.12, 0.13, 0.05, 0.02)
		k.lathe(robe_k, PackedVector2Array([Vector2(0.215, 0.06), Vector2(0.202, 0.28), Vector2(0.178, 0.60), Vector2(0.152, 0.90)]), 14)
		k.prism(shawl_k, Parts.reg_poly(14, 0.222), 0.05, 0.12, {"smooth": true})
		k.lathe(robe_k, PackedVector2Array([Vector2(0.152, 0.90), Vector2(0.188, 1.12), Vector2(0.218, 1.32), Vector2(0.175, 1.41), Vector2(0.072, 1.45)]), 12)
		k.taper(shawl_k, Parts.reg_poly(12, 0.236), 1.20, Parts.reg_poly(12, 0.108), 1.43, {"top": true, "smooth": true})
		k.prism("qb.gilt.m", Parts.reg_poly(12, 0.172), 0.88, 0.96)
		for sx: float in [-1.0, 1.0]:
			var elbow := Vector3(sx * 0.25, 1.13, 0.07)
			var hand := Vector3(sx * 0.18, 1.08, 0.23)
			k.tube(robe_k, PackedVector3Array([Vector3(sx * 0.20, 1.34, 0.0), elbow, hand]), [0.070, 0.064, 0.046], 6, true)
			k.ball("qb.skin", hand + Vector3(0.0, 0.0, 0.02), 0.038, 6)
		k.prism("qb.skin", Parts.reg_poly(8, 0.046), 1.42, 1.50, {"smooth": true})
		k.ball("qb.skin", Vector3(0.0, 1.57, 0.015), 0.092, 10, 1.16)
		k.ball("qb.lacq.k", Vector3(0.0, 1.61, -0.022), 0.090, 8, 1.02)
		if t_key == "monk_white_lily":
			k.taper("qb.linen", Parts.reg_poly(10, 0.135), 1.44, Parts.reg_poly(10, 0.105), 1.68, {"top": true})
		else:
			k.lathe(hat_k, PackedVector2Array([Vector2(0.114, 1.62), Vector2(0.104, 1.69), Vector2(0.062, 1.76), Vector2(0.0, 1.79)]), 10)
		if bool(st[3]):
			k.prism("qb.timber", Parts.reg_poly(6, 0.017, 0.0, Vector2(0.20, 0.24)), 0.0, 1.76)
			k.band("qb.gilt", Parts.reg_poly(10, 0.072, 0.0, Vector2(0.20, 0.24)), Parts.reg_poly(10, 0.044, 0.0, Vector2(0.20, 0.24)), 1.80, true)
		var tmp := Node3D.new()
		k.build(tmp, mats, null, 1)
		var parts_arr: Array = []
		for ch in tmp.get_children():
			if ch is MeshInstance3D:
				parts_arr.append({"mesh": (ch as MeshInstance3D).mesh, "mat": (ch as MeshInstance3D).material_override})
		tmp.free()
		baked[t_key] = parts_arr

	for i in range(_kora_cits.size()):
		var c: Dictionary = _kora_cits[i]
		var rk := str(c.get("role_key", "town"))
		if not baked.has(rk):
			rk = "town"
		var pos: Vector3 = c["pos"]
		pos.y = _surface_y(pos, c)
		c["pos"] = pos
		var fig := Node3D.new()
		fig.name = "Pilgrim_%03d" % i
		var sc := 0.96 + 0.08 * sin(float(i) * 2.1)
		fig.transform = Transform3D(Basis(Vector3.UP, float(c["yaw"])).scaled(Vector3(sc, sc, sc)), pos)
		for pd: Dictionary in (baked[rk] as Array):
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.material_override = pd["mat"] as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			fig.add_child(mi)
		_day_crowd_root.add_child(fig)
		_robed_walkers.append({"node": fig, "cit_idx": i, "sc": sc})


func set_night_mode(is_night: bool) -> void:
	_is_night_crowd = is_night
	# Keep active robed figures visible day & night (Double Dark evening vigil runs until 22:00!)
	if _day_crowd_root != null:
		_day_crowd_root.visible = true
	if _night_crowd_root != null:
		_night_crowd_root.visible = is_night


func _register_places(lots: Array, base_y: float) -> void:
	places.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var vid := str(L.get("venue", ""))
		if vid == "" or not VENUE_PLACES.has(vid):
			continue
		var spec: Dictionary = VENUE_PLACES[vid]
		var fwd := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var door := pos + fwd * (float(L["d"]) * 0.5 + 3.0)
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)
		for t_v: Variant in (spec["tiers"] as Array):
			var door_y := float(host_ref.call("surface_height_at", door.x, door.z)) if host_ref != null else base_y
			_add_cit(str(t_v), Vector3(door.x + fwd.x * 10.0, door_y, door.z + fwd.z * 10.0), Vector3(door.x, door_y, door.z))


func place(vid: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["id"]) == vid:
			return P_v
	return {}


func place_for_lot(lot_id: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["lot_id"]) == lot_id:
			return P_v
	return {}


func step_sim(dt: float, p_day: float = -9999.0, p_hour: float = -1.0) -> void:
	sim_time += dt
	var d_min := dt * KGamePace.game_min_per_s()
	if p_day > -9000.0 and p_hour >= 0.0:
		var want_min := floorf(p_day) * 1440.0 + p_hour * 60.0
		if absf(want_min - clock_min) > 15.0:
			sim_day = p_day
			sim_hour = p_hour
			clock_min = want_min
			active_ritual = QbRituals.active_schedule(sim_day, sim_hour)
			_apply_schedule_targets(true)
		else:
			clock_min += d_min
			sim_day = floorf(clock_min / 1440.0)
			sim_hour = fposmod(clock_min / 60.0, 24.0)
	else:
		clock_min += maxf(d_min, 0.05)
		sim_day = floorf(clock_min / 1440.0)
		sim_hour = fposmod(clock_min / 60.0, 24.0)

	var next_sched := QbRituals.active_schedule(sim_day, sim_hour)
	if str(next_sched.get("phase", "")) != str(active_ritual.get("phase", "")) or str(next_sched.get("order_id", "")) != str(active_ritual.get("order_id", "")):
		active_ritual = next_sched
		_apply_schedule_targets(false)
	else:
		active_ritual = next_sched

	# Step every citizen via KMover at realistic town pace (`walk_m_min`)!
	var step_m := walk_m_min * maxf(d_min, dt * 0.35)
	for i in _kora_cits.size():
		var c: Dictionary = _kora_cits[i]
		var cur: Vector3 = c["pos"]
		var want := cur
		if bool(c.get("in_ritual", false)):
			var rt: Vector3 = c.get("ritual_target", cur)
			var dist := Vector2(rt.x - cur.x, rt.z - cur.z).length()
			if dist > 0.35:
				var flat_next := Vector2(cur.x, cur.z).move_toward(Vector2(rt.x, rt.z), step_m)
				want = Vector3(flat_next.x, cur.y, flat_next.y)
				want.y = _surface_y(want, c)
				c["yaw"] = atan2(rt.x - cur.x, rt.z - cur.z)
				c["walking"] = true
				c["clip"] = "walk"
			else:
				want = rt
				c["yaw"] = atan2(-rt.x, -rt.z)
				c["walking"] = false
				c["clip"] = str(c.get("ritual_clip", "talk_open"))
		else:
			var p0: Vector3 = c["home"]
			var p1: Vector3 = c["work"]
			var seg_len := maxf(0.5, p0.distance_to(p1))
			var nt := float(c["t"]) + float(c["dir"]) * (step_m / seg_len)
			if nt >= 1.0:
				nt = 1.0
				c["dir"] = -1.0
			elif nt <= 0.0:
				nt = 0.0
				c["dir"] = 1.0
			c["t"] = nt
			want = p0.lerp(p1, nt)
			want.y = _surface_y(want, c)
			var dv := (p1 - p0) * float(c["dir"])
			if Vector2(dv.x, dv.z).length() > 0.05:
				c["yaw"] = atan2(dv.x, dv.z)
			c["walking"] = true
			c["clip"] = "walk"
		var mv: Dictionary = KMover.follow(c, want, clock_min, maxf(walk_m_min * 3.0, step_m / maxf(d_min, 0.01)), metrics)
		c["pos"] = mv["pos"]

	# Sync sculpted robed walkers (when pieces/ absent)
	for w_v: Variant in _robed_walkers:
		var w: Dictionary = w_v
		var nd: Node3D = w["node"] as Node3D
		if nd == null:
			continue
		var c_w: Dictionary = _kora_cits[int(w["cit_idx"])]
		var sc := float(w["sc"])
		nd.transform = Transform3D(Basis(Vector3.UP, float(c_w["yaw"])).scaled(Vector3(sc, sc, sc)), c_w["pos"] as Vector3)

	# Sync MakeHuman MPFB2 KratorSimCrowd with `exact_y = true` so interior/podium monks NEVER snap underground!
	if crowd != null:
		var cam_pos := Vector3(0.0, base_kora_y + 2.0, 48.0)
		if host_ref != null and host_ref.get("cam") != null:
			cam_pos = (host_ref.get("cam") as Camera3D).global_position
		var npcs: Array = crowd.get("npcs")
		var bound := {}
		for ci in mini(npcs.size(), _kora_cits.size()):
			var c_m: Dictionary = _kora_cits[ci]
			var e: Dictionary = npcs[ci]
			e["exact_y"] = true
			e["world_pos"] = c_m["pos"]
			e["yaw"] = float(c_m["yaw"])
			var mv_on := bool(c_m["walking"])
			e["moving"] = mv_on
			if mv_on:
				e["move_clip"] = "walk"
			else:
				e["idle_clip"] = str(c_m.get("clip", "talk_open"))
			bound[ci] = true
		crowd.call("step_external_pool", dt, cam_pos, bound)

	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		kora_turns += 12
		oil_barrels += 3.5
		var yard := place("transshipment_caravanserai")
		if yard.has("store"):
			(yard["store"] as Dictionary)["oil_barrels"] = oil_barrels
		var tithe := 22.0
		var alms := 14.0
		var lamp_oil := 8.0
		money["oil_guild"] = float(money["oil_guild"]) - tithe - lamp_oil
		money["decree_treasury"] = float(money["decree_treasury"]) + tithe - alms
		money["monasteries"] = float(money["monasteries"]) + alms + lamp_oil * 0.5
		money["pilgrim_waqf"] = float(money["pilgrim_waqf"]) + lamp_oil * 0.5


func get_ritual_report() -> Dictionary:
	return {
		"schedule": active_ritual.duplicate(true),
		"counts_by_order": ritual_counts.duplicate(true),
		"attending_count": int(ritual_counts.get(str(active_ritual.get("order_id", "")), 0)),
	}


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}
