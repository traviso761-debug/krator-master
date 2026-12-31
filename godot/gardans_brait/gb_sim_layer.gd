extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 60 citizens moving strictly via KMover + KTownWalk at KGamePace speeds (0 catchups!)
##   - Deterministic KSimNames ethnic names (xanadu)
##   - Conserved KMoney double-entry economy ("qud" accounts: gardans_shrine_alms,
##     gardans_villa_water_fund, gardans_orchard_coop, player_purse)
##   - Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/gardans-brait-megalith.json):
##     Defaults to generic stranger mode (flags = {}) unless --role-flag= or in-world event fires!
##   - Live Station Orbital Interrupt: whenever sky.state["station"] rises past 14 deg (pass_k > 0.2),
##     22+ citizens break out into a live clockwise Kora procession (walking 1.3x faster at peak pass,
##     and gathering around the Sanctum Choir ring during dark umbra shadow passes!).

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://gardans_brait/gb_sim_plan.gd")
const GbWords := preload("res://gardans_brait/gb_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 2.0 + 11.6 * 60.0
var day: int = 2
var hour: float = 11.6
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live orbital ephemeris state fed from host sky.state["station"]!
var station_pass_k := 0.0
var station_shadow := false
var weir_mode := 0   # 0 = Villa Rills (merchant bias), 1 = Balanced Split, 2 = Poor Terraces & Mirror Dish
var kora_participants: int = 0


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("gardans-brait-megalith")
	if apply_cli:
		quest_flags.apply_cli_args(OS.get_cmdline_user_args())

	# 2. Build KTownWalk graph from SimPlan
	walk = KTownWalk.new()
	for nk: String in SimPlan.WAYPOINTS:
		walk.call("add", SimPlan.WAYPOINTS[nk] as Vector3, "ground", nk)
	for e: Array in SimPlan.EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	walk_m_min = KMover.m_min("walk")

	# 3. Initialize KMoney conserved accounts (qud = 0.05 Talent; 100 subunits = 1 qud)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["gardans_shrine_alms",      "treasury",  95000],
		["gardans_villa_water_fund", "treasury", 240000],
		["gardans_orchard_coop",     "till",      64000],
		["player_purse",             "purse",    120000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "garden"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Roster of 60 Citizens matching blueprint §7 exact composition:
	#    14 Shrine Clergy & Watchers + 8 Covert Singers + 14 Villa Household & Guests + 24 Orchardists/Pilgrims/Boatmen
	var roster: Array[Dictionary] = [
		# 14 Shrine Clergy & Watchers
		{"role": "head_grammarian", "title": "Head Temple Grammarian",             "sex": "m", "home": "study_mid",    "work": "sanctum_n",    "kora": true},
		{"role": "senior_keeper",   "title": "Senior Ephemeris Keeper",            "sex": "f", "home": "study_mid",    "work": "meridian_mid", "kora": false},
		{"role": "historian_monk",  "title": "Visiting Saffron History Monk",      "sex": "m", "home": "cells_mid",    "work": "crypt_root2",  "kora": false},
	]
	var gram_works := ["kora_n", "kora_w", "kora_e", "study_mid", "great_wheel"]
	for gi in 5:
		roster.append({
			"role": "grammarian", "title": "Temple Grammarian & Kora-Keeper",
			"sex": "m" if gi % 2 == 0 else "f",
			"home": "study_mid" if gi < 3 else "cells_mid",
			"work": gram_works[gi], "kora": true,
		})
	var watch_works := ["meridian_w", "meridian_e", "chart_room", "watch_w_walk"]
	for wi in 4:
		roster.append({
			"role": "watcher", "title": "Ephemeris Watcher & Wheel-Oiler",
			"sex": "f" if wi % 2 == 1 else "m",
			"home": "cells_mid", "work": watch_works[wi], "kora": wi >= 2,
		})
	for di in 2:
		roster.append({
			"role": "dairy_steward", "title": "Honey-Milk Alms Steward",
			"sex": "f" if di == 0 else "m",
			"home": "dairy_mid", "work": "honey_niche" if di == 0 else "dairy_mid", "kora": false,
		})

	# 8 Covert Singers Sectarians
	for si in 8:
		roster.append({
			"role": "singer", "title": "Covert Singer Sectarian",
			"sex": "f" if si % 2 == 0 else "m",
			"home": "singers_vest" if si < 4 else "shell_mid",
			"work": "shell_mid" if si < 6 else "singers_vest", "kora": si < 4,
		})

	# 14 Merchant Summer-Villa Household & Secret Guests
	roster.append({"role": "villa_steward", "title": "Summer-Villa Chief Steward", "sex": "m", "home": "villa_tea", "work": "villa_tea", "kora": false})
	for vo in 3:
		roster.append({
			"role": "villa_owner", "title": "Erehwon Merchant-Villa Owner",
			"sex": "f" if vo == 1 else "m",
			"home": "villa_tea", "work": "villa_tea" if vo < 2 else "villa_parley", "kora": false,
		})
	for vg in 4:
		roster.append({
			"role": "villa_gardener", "title": "Villa Rill Gardener",
			"sex": "m" if vg % 2 == 0 else "f",
			"home": "cistern_mid", "work": "cistern_mid" if vg < 2 else "villa_tea", "kora": false,
		})
	for em in 3:
		roster.append({
			"role": "heir_emissary", "title": "Incognito Heir's Emissary",
			"sex": "m" if em != 1 else "f",
			"home": "villa_parley", "work": "villa_parley", "kora": false,
		})
	for gd in 3:
		roster.append({
			"role": "villa_guard", "title": "Summer-Villa Askari Guard",
			"sex": "m",
			"home": "villa_link" if gd == 0 else "villa_parley",
			"work": "villa_link" if gd == 0 else ("cistern_mid" if gd == 1 else "villa_parley"), "kora": false,
		})

	# 24 Orchardists, Pilgrims & Lake Visitors
	var orch_works := ["orchard_w", "orchard_mid", "orchard_e", "weir_mid", "orchard_w", "orchard_e", "weir_mid", "orchard_mid", "orchard_w", "orchard_e"]
	for oi in 10:
		roster.append({
			"role": "orchardist", "title": "Apricot & Citrus Orchardist",
			"sex": "f" if oi % 2 == 1 else "m",
			"home": orch_works[oi], "work": orch_works[oi], "kora": oi < 4,
		})
	var pilg_works := ["sanctum_s", "sanctum_w", "sanctum_e", "mirror_s", "kora_s", "kora_w", "kora_e", "gate_south", "orchard_mid", "meridian_mid"]
	for pi in 10:
		roster.append({
			"role": "pilgrim", "title": "Erehwon Lake Day-Pilgrim",
			"sex": "f" if pi % 2 == 0 else "m",
			"home": "gate_south", "work": pilg_works[pi], "kora": true,
		})
	for bi in 4:
		roster.append({
			"role": "boatman", "title": "Lake Erehwon Launch Boatman",
			"sex": "m" if bi < 3 else "f",
			"home": "gate_south", "work": "gate_south" if bi < 2 else "orchard_e", "kora": bi < 2,
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "gb_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"gardans_brait", cid, "xanadu", str(spec["sex"]),
			"noble" if role in ["head_grammarian", "villa_owner", "heir_emissary", "villa_steward"] else "common",
			{}, 6200 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"gb_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", "xanadu")),
			"sex": str(spec["sex"]),
			"home": str(spec["home"]),
			"work": str(spec["work"]),
			"kora_eligible": bool(spec.get("kora", false)),
			"kora_idx": i % SimPlan.KORA_RING.size(),
			"node": start_node,
			"pos": start_pos,
			"mv_at": start_pos,
			"path": PackedVector3Array(),
			"path_i": 0,
			"moving": false,
			"yaw": 0.0,
			"seat_id": "",
			"seated": false,
		}
		KMover.warp(rec, "setup")
		var r: Dictionary = KMover.follow(rec, start_pos, clock_min, walk_m_min, mover_book)
		rec["pos"] = r["pos"]
		rec["mv_at"] = r["pos"]
		citizens.append(rec)
		_by_id[cid] = rec

	jump_to(day, hour)


func get_player_inv() -> RefCounted:
	return player_inv


func _h(i: int, salt: int) -> float:
	var x := int((i * 1103515245 + salt * 12345) & 0x7fffffff)
	return float(x % 10000) / 10000.0


func _slot_pos(node: String, idx: int) -> Vector3:
	var slots: Array = SimPlan.STATION_SLOTS.get(node, [])
	if not slots.is_empty():
		return slots[idx % slots.size()] as Vector3
	return SimPlan.WAYPOINTS.get(node, Vector3.ZERO) as Vector3


func _cit(id: String) -> Dictionary:
	return _by_id.get(id, {})


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/gardans-brait-megalith.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("gb_role", "pilgrim"))
	var line := ""
	if quest_flags != null:
		if role == "senior_keeper":
			var dk := quest_flags.resolve_dialogue_key("gardans.station_ephemeris_gloss")
			line = GbWords.gated_talk(dk)
		elif role == "villa_steward":
			var dk := quest_flags.resolve_dialogue_key("gardans.villa_coded_letter")
			line = GbWords.gated_talk(dk)
		elif role == "orchardist":
			var dk := quest_flags.resolve_dialogue_key("gardans.water_weir_reaction")
			line = GbWords.gated_talk(dk)
	if line == "":
		line = GbWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


## Helper for automated tests & UI to inspect role-gated NPC line directly by gate role.
func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["gb_role"]) == role:
			return str(describe(c)[1])
	return GbWords.talk(role)


## Cross-Zone Link #2: Shifting the Bronze Water-Weir Gate grants event.gardans_water_arbitrator!
func set_weir_mode(mode: int) -> void:
	weir_mode = posmod(mode, 3)
	if quest_flags != null:
		quest_flags.grant_event("event.gardans_water_arbitrator")


## Live Orbital Ephemeris Interrupt: updates crowd Kora procession & shadow-pass choir behavior!
func set_station_state(pass_k: float, is_shadow: bool, instant_retarget := false) -> void:
	var prev_active := station_pass_k > 0.20
	var prev_shadow := station_shadow
	station_pass_k = clampf(pass_k, 0.0, 1.0)
	station_shadow = is_shadow and station_pass_k > 0.15
	var now_active := station_pass_k > 0.20
	if instant_retarget or (now_active != prev_active) or (station_shadow != prev_shadow):
		kora_participants = 0
		for c: Dictionary in citizens:
			var t := _assign_target(c, day, hour)
			if bool(t.get("in_kora", false)):
				kora_participants += 1
			_route_citizen(c, str(t["node"]), str(t["seat"]), instant_retarget)


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["gb_role"])
	var idx := int(c["i"])

	# REAL-TIME ORBITAL INTERRUPT: High Station Pass dispatches 22+ citizens into Clockwise Kora / Shadow Choir!
	if station_pass_k > 0.20 and bool(c["kora_eligible"]):
		if station_shadow:
			# Umbra Shadow Pass: priesthood & singers gather in Sanctum Choir ring singing louder!
			var choir_nodes := ["sanctum_s", "sanctum_w", "sanctum_n", "sanctum_e", "mirror_s", "mirror_n"]
			return {"node": choir_nodes[idx % choir_nodes.size()], "seat": "", "in_kora": true}
		var ring_i := int(c["kora_idx"]) % SimPlan.KORA_RING.size()
		return {"node": SimPlan.KORA_RING[ring_i], "seat": "", "in_kora": true}

	# Sa'arḍē (6) 20:00-23:30: Umbra Shadow-Pass Night Choir & Secret Villa Parley (4/4 seated in Tea Pavilion + emissaries at Parley Table!)
	if d == 6 and h >= 20.0 and h <= 23.5:
		if role == "villa_steward":
			return {"node": "villa_tea", "seat": "villa_1"}
		if role == "heir_emissary":
			var em_s := "villa_%d" % (2 + (idx % 3))
			return {"node": "villa_tea", "seat": em_s}
		if role == "villa_owner":
			return {"node": "villa_parley", "seat": ""}
		if role in ["head_grammarian", "grammarian", "singer"]:
			var ch := ["sanctum_s", "sanctum_w", "sanctum_n", "sanctum_e"]
			return {"node": ch[idx % ch.size()], "seat": ""}

	# Quiet night hours (21:30..06:00) outside Sa'arde vigil
	if h >= 21.5 or h < 6.0:
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 08:00-12:00: Orchard Irrigation & Rill-Weir Confrontation at Weir Gatehouse!
	if d == 1 and h >= 8.0 and h < 12.0:
		if role == "orchardist" and idx % 2 == 0:
			return {"node": "weir_mid", "seat": ""}
		if role == "villa_steward" or (role == "villa_guard" and idx % 2 == 0):
			return {"node": "weir_mid", "seat": ""}

	# Ṭyūsḍē (2) 10:00-16:00: Erehwon Pilgrim Launch Day (peak pilgrims + 2 stationary Keepers in Sanctum!)
	if d == 2 and h >= 10.0 and h < 16.0:
		if role == "watcher" and idx % 2 == 0:
			return {"node": "sanctum_s" if idx % 4 == 0 else "mirror_s", "seat": ""}
		if role == "pilgrim":
			var pnodes := ["sanctum_s", "sanctum_w", "sanctum_e", "mirror_s", "meridian_mid", "kora_s"]
			return {"node": pnodes[idx % pnodes.size()], "seat": ""}
		if role == "boatman":
			var bs := "orch_%d" % (1 + (idx % 4))
			return {"node": "orchard_w" if idx % 4 < 2 else "orchard_e", "seat": bs}

	# Vensḍē (3) 08:00-12:00: Visiting Oidong Archivist & Scholars studying in Monks' Guest Cells!
	if d == 3 and h >= 8.0 and h < 12.0:
		if role == "historian_monk" or (role == "grammarian" and idx == 5):
			return {"node": "cells_mid", "seat": ""}

	# Vensḍē (3) 13:00-17:00: Oidong History Monk's Crypt Audit (-3.6 m Resonator Crypt!)
	if d == 3 and h >= 13.0 and h < 17.0:
		if role == "historian_monk":
			return {"node": "crypt_root2", "seat": ""}
		if role == "senior_keeper":
			return {"node": "chart_room", "seat": ""}

	# Tarsḍē (4) 09:00-15:00: Grammarians' Prayer-Wheel Oiling & Sound-Grid Recitation (4/4 seated in Study!)
	if d == 4 and h >= 9.0 and h < 15.0:
		if role == "head_grammarian":
			return {"node": "study_mid", "seat": "study_1"}
		if role == "senior_keeper":
			return {"node": "study_mid", "seat": "study_2"}
		if role == "grammarian":
			if idx == 3: return {"node": "study_east", "seat": "study_3"}
			if idx == 4: return {"node": "study_east", "seat": "study_4"}
			return {"node": SimPlan.KORA_RING[(idx * 3) % SimPlan.KORA_RING.size()], "seat": ""}

	# Firaiḍē (5) 16:00-20:00: The Singers' Acoustic Vigil (6/6 seated in Acoustic Shell + Archivist Singer in Vestry!)
	if d == 5 and h >= 16.0 and h < 20.0:
		if role == "singer":
			var s_i := idx - 14
			if s_i >= 0 and s_i < 6:
				return {"node": "shell_steps", "seat": "sing_%d" % (s_i + 1)}
			return {"node": "singers_vest", "seat": ""}
		if role == "head_grammarian":
			return {"node": "shell_mid", "seat": ""}

	# Sanḍē (0) 07:00-11:00: Quiet Apricot-Blossom Morning & Honey-Milk Offerings
	if d == 0 and h >= 7.0 and h < 11.0:
		if role == "dairy_steward":
			return {"node": "honey_niche", "seat": ""}
		if role == "villa_owner" and idx % 2 == 0:
			return {"node": "villa_tea", "seat": "villa_%d" % (1 + (idx % 4))}

	# Daytime relaxed seating for villa owners & orchardists so vignettes always look alive!
	if h >= 10.0 and h < 17.0:
		if role == "villa_owner":
			var vi := (idx % 3) + 1
			return {"node": "villa_tea", "seat": "villa_%d" % vi}
		if role == "singer" and idx >= 14 and idx <= 17:
			return {"node": "shell_steps", "seat": "sing_%d" % (idx - 13)}

	return {"node": str(c["work"]), "seat": ""}


func _route_citizen(c: Dictionary, target_node: String, seat_id: String, instant: bool) -> void:
	var idx := int(c["i"])
	c["seat_id"] = seat_id
	var dst_pos: Vector3
	var dst_yaw := float(c.get("yaw", 0.0))
	if seat_id != "" and SimPlan.SEATS.has(seat_id):
		var sd: Dictionary = SimPlan.SEATS[seat_id]
		dst_pos = sd["at"] as Vector3
		dst_yaw = float(sd["yaw"])
	else:
		dst_pos = _slot_pos(target_node, idx)
		match target_node:
			"sanctum_s", "mirror_s": dst_yaw = PI
			"sanctum_n", "mirror_n": dst_yaw = 0.0
			"sanctum_w":             dst_yaw = PI * 0.5
			"sanctum_e":             dst_yaw = -PI * 0.5
			"meridian_mid":          dst_yaw = PI
			"chart_room":            dst_yaw = PI * 0.5
			"crypt_root2":           dst_yaw = atan2(-5.37 - dst_pos.x, 3.10 - dst_pos.z)
			"weir_mid":              dst_yaw = atan2(-17.5 - dst_pos.x, 26.0 - dst_pos.z)
	if instant:
		c["node"] = target_node
		c["path"] = PackedVector3Array()
		c["path_i"] = 0
		c["moving"] = false
		c["yaw"] = dst_yaw
		c["seated"] = (seat_id != "")
		KMover.warp(c, "jump")
		var r: Dictionary = KMover.follow(c, dst_pos, clock_min, walk_m_min, mover_book)
		c["pos"] = r["pos"]
		c["mv_at"] = r["pos"]
		return

	if str(c.get("node", "")) == target_node and (c["path"] as PackedVector3Array).is_empty() and (c["pos"] as Vector3).distance_to(dst_pos) < 0.45:
		c["seated"] = (seat_id != "")
		if seat_id != "":
			c["yaw"] = dst_yaw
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
	c["seated"] = false


func jump_to(p_day: int, p_hour: float) -> void:
	day = posmod(p_day, 7)
	hour = fposmod(p_hour, 24.0)
	clock_min = float(day) * 1440.0 + hour * 60.0
	_last_plan_min = int(hour * 60.0)
	_last_econ_hour = int(hour)
	kora_participants = 0
	for c: Dictionary in citizens:
		var t := _assign_target(c, day, hour)
		if bool(t.get("in_kora", false)):
			kora_participants += 1
		_route_citizen(c, str(t["node"]), str(t["seat"]), true)


func step_minutes(dt_min: float) -> void:
	var prev_h := hour
	clock_min += dt_min
	hour += dt_min / 60.0
	while hour >= 24.0:
		hour -= 24.0
		day = (day + 1) % 7
	var cur_min := int(hour * 60.0)
	if cur_min != _last_plan_min and (cur_min % 10 == 0):
		_last_plan_min = cur_min
		kora_participants = 0
		for c: Dictionary in citizens:
			if station_pass_k > 0.20 and not station_shadow and bool(c["kora_eligible"]):
				# Advance clockwise around the 12-station Octagonal Kora Ring!
				c["kora_idx"] = (int(c["kora_idx"]) + 1) % SimPlan.KORA_RING.size()
			var t := _assign_target(c, day, hour)
			if bool(t.get("in_kora", false)):
				kora_participants += 1
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 10:
			money.call("exchange", "gardans_villa_water_fund", "gardans_shrine_alms", 2200, "Mande spring-head rill upkeep")
		if day == 2 and cur_h == 14:
			money.call("exchange", "gardans_orchard_coop", "gardans_shrine_alms", 1800, "Tyusde pilgrim honey-milk alms")
		if day == 4 and cur_h == 11:
			money.call("exchange", "gardans_villa_water_fund", "gardans_orchard_coop", 4500, "Tarsde apricot & citrus harvest crate settlement")

	# Advance every citizen strictly at KGamePace / KMover speed (1.3x during peak pass -> still strictly below KMover catchup cap!)
	var pace_mul := 1.0 + 0.28 * station_pass_k
	var eff_m_min := walk_m_min * pace_mul
	var step_m := eff_m_min * dt_min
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
		var r: Dictionary = KMover.follow(c, cur, clock_min, eff_m_min, mover_book)
		c["pos"] = r["pos"]
		c["mv_at"] = r["pos"]
		if not moving:
			var sid := str(c.get("seat_id", ""))
			if sid != "" and SimPlan.SEATS.has(sid):
				c["yaw"] = float((SimPlan.SEATS[sid] as Dictionary)["yaw"])
				c["seated"] = true


func citizen_pos(cid: String) -> Dictionary:
	var c: Dictionary = _by_id.get(cid, {})
	if c.is_empty():
		return {"at": Vector3.ZERO, "yaw": 0.0, "moving": false}
	var out := {
		"at": c["pos"],
		"yaw": float(c.get("yaw", 0.0)),
		"moving": bool(c.get("moving", false)),
	}
	if bool(c.get("seated", false)) and str(c.get("seat_id", "")) != "":
		out["seat"] = str(c["seat_id"])
	return out


func day_name() -> String:
	return DAYS[posmod(day, 7)]


func clock_str() -> String:
	var hh := int(hour)
	var mm := int((hour - float(hh)) * 60.0)
	return "%s %02d:%02d" % [day_name(), hh, mm]
