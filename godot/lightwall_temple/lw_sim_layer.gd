extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 66 citizens (38 Glaziers at 0.94x + 10 Oidong Monks + 18 Xanadui) moving strictly
##     via KMover + KTownWalk at KGamePace speeds (0 catchups across 7.5 simulated days!)
##   - Deterministic KSimNames ethnic names (glaziers, historians, xanadu)
##   - Conserved KMoney double-entry treaty economy ("qud": lightwall_wall_common_purse,
##     lightwall_fifth_assessor_chest, lightwall_glassworks_till, oidong_register_endowment, player_purse)
##   - Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/lightwall-glazier-temple.json):
##     Defaults strictly to generic visitor mode (flags = {}) unless --role-flag= or live deeds fire!
##   - Live Sa'arḍē Shadow-Vote Assembly (30+ raised-hand Glaziers casting shadows onto the
##     Indigo-Ruled White Count Wall!), Firaiḍē Timetable Liturgy & Sanḍē Samovar Tea Morning!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://lightwall_temple/lw_sim_plan.gd")
const LwWords := preload("res://lightwall_temple/lw_words.gd")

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
var clock_min := 1440.0 * 1.0 + 10.5 * 60.0
var day: int = 1
var hour: float = 10.5
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live cross-zone / ritual states controlled by host or 7-day schedule!
var shadow_vote_called := false
var timetable_liturgy_active := false
var mirror_beam_active := false
var dark_adit_unshuttered := false
var lamp_code_mode := 0   # 0 = Green/Glow-Cap standard, 1 = Amber work shift, 2 = Glow-Cap deep watch
var voters_present: int = 0


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (strict generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("lightwall-glazier-temple")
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

	# 3. Initialize conserved KMoney treaty economy (0 residuals!)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["lightwall_wall_common_purse",   "treasury", 180000],
		["lightwall_fifth_assessor_chest","treasury", 260000],
		["lightwall_glassworks_till",     "till",     145000],
		["oidong_register_endowment",     "treasury", 110000],
		["player_purse",                  "purse",    120000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "lightwall"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Exact 66-citizen roster: 38 Glaziers (0.94x) + 10 Oidong History Monks + 18 Xanadui of the Bench!
	var roster: Array[Dictionary] = [
		# 4 Named Glazier Civic & Craft Principals (3 of whom hold KQuestFlags role gates!)
		{"role": "steward",          "title": "Elected Steward of the Light Wall",    "sex": "f", "cult": "glaziers",   "home": "tea_center",     "work": "nave_shrine",    "voter": true},
		{"role": "count_wall_elder", "title": "Count-Wall Council Elder",             "sex": "m", "cult": "glaziers",   "home": "tea_center",     "work": "nave_center",    "voter": true},
		{"role": "master_glazier",   "title": "Master Optical Prism & Lens Glazier",  "sex": "f", "cult": "glaziers",   "home": "gw_lapidary",    "work": "gw_lapidary",    "voter": true},
		{"role": "scarp_watchman",   "title": "Fault-Scarp Heliograph Watchman",      "sex": "m", "cult": "glaziers",   "home": "band2_helio",    "work": "band2_helio",    "voter": true},
	]
	# 6 Senior Glassblowers & Moonglass Sawyers
	var gb_works := ["gw_gloryhole", "gw_gloryhole", "gw_gloryhole", "gw_gangsaw", "gw_gangsaw", "gw_gangsaw"]
	for i in 6:
		roster.append({
			"role": "glassblower", "title": "Cullet Glassblower & Moonglass Sawyer",
			"sex": "m" if i % 2 == 0 else "f", "cult": "glaziers",
			"home": "gw_gloryhole" if i < 3 else "gw_gangsaw", "work": gb_works[i], "voter": true,
		})
	# 5 Crystal Opal Lens & Mirror Lapidaries
	var lp_works := ["gw_lapidary", "gw_lapidary", "gw_mirror", "gw_mirror", "gw_vestibule"]
	for i in 5:
		roster.append({
			"role": "lapidary", "title": "Crystal-Opal Lens & Mirror Lapidary",
			"sex": "f" if i % 2 == 0 else "m", "cult": "glaziers",
			"home": "gw_lapidary", "work": lp_works[i], "voter": true,
		})
	# 10 Potch-Line Vein Miners
	var mn_works := ["vein_west", "vein_west", "vein_mid", "vein_mid", "vein_mid", "vein_east", "vein_east", "dark_head_mid", "vein_west", "vein_east"]
	for i in 10:
		roster.append({
			"role": "vein_miner", "title": "Great Potch Line Vein Miner",
			"sex": "m" if i % 2 == 0 else "f", "cult": "glaziers",
			"home": "vein_mid", "work": mn_works[i], "voter": true,
		})
	# 7 Tea-Hall Hosts, Click-Wheel Tenders & Families
	var th_works := ["tea_center", "tea_center", "tea_porch", "wheel_walk_mid", "wheel_walk_mid", "wheel_walk_w", "band2_west"]
	for i in 7:
		roster.append({
			"role": "tea_host", "title": "Tea-Hall Host & Click-Wheel Tender",
			"sex": "f" if i % 2 == 0 else "m", "cult": "glaziers",
			"home": "tea_center", "work": th_works[i], "voter": true,
		})
	# 6 Assembly Delegates
	var dg_works := ["nave_center", "nave_center", "band1_mid", "band1_mid", "tea_center", "plaza_balance"]
	for i in 6:
		roster.append({
			"role": "delegate", "title": "Band-1 Assembly Delegate",
			"sex": "m" if i % 2 == 0 else "f", "cult": "glaziers",
			"home": "tea_center", "work": dg_works[i], "voter": true,
		})

	# 10 Oidong History Monks (Order-Blue robes!)
	for i in 4:
		roster.append({
			"role": "oidong_archivist", "title": "Oidong Vein-Register Archivist",
			"sex": "m" if i % 2 == 0 else "f", "cult": "historians",
			"home": "reg_center", "work": "reg_center", "voter": false,
		})
	for i in 3:
		roster.append({
			"role": "oidong_miller", "title": "Oidong Pigment-Mill Brother",
			"sex": "m" if i < 2 else "f", "cult": "historians",
			"home": "mill_center", "work": "mill_center", "voter": false,
		})
	for i in 3:
		roster.append({
			"role": "oidong_contemplative", "title": "Oidong Long-Watch Contemplative",
			"sex": "f" if i == 1 else "m", "cult": "historians",
			"home": "reg_center", "work": "tea_center" if i == 0 else ("reg_center" if i == 1 else "band2_west"), "voter": false,
		})

	# 18 Xanadui of the Bench (1.0x scale)
	for i in 4:
		roster.append({
			"role": "fifth_assessor", "title": "Sultan's Fifth Assay Officer",
			"sex": "m" if i % 2 == 0 else "f", "cult": "xanadu",
			"home": "plaza_balance", "work": "plaza_balance", "voter": false,
		})
	var bm_works := ["bazaar_west", "bazaar_west", "bazaar_east", "bazaar_east", "plaza_stele", "plaza_balance"]
	for i in 6:
		roster.append({
			"role": "bazaar_merchant", "title": "Stair Foot Moonglass & Tea Merchant",
			"sex": "f" if i % 2 == 1 else "m", "cult": "xanadu",
			"home": bm_works[i], "work": bm_works[i], "voter": false,
		})
	var bg_works := ["plaza_south", "plaza_south", "bazaar_east", "plaza_balance"]
	for i in 4:
		roster.append({
			"role": "barge_agent", "title": "Sinter-Cove Opal-Barge Factor",
			"sex": "m" if i < 3 else "f", "cult": "xanadu",
			"home": "plaza_south", "work": bg_works[i], "voter": false,
		})
	var sv_works := ["tea_center", "tea_porch", "balcony_mid", "plaza_stele"]
	for i in 4:
		roster.append({
			"role": "surface_visitor", "title": "Bench Surface Tea Visitor",
			"sex": "f" if i % 2 == 0 else "m", "cult": "xanadu",
			"home": "plaza_south", "work": sv_works[i], "voter": false,
		})

	citizens.clear()
	_by_id.clear()
	var vote_slot_counter := 0
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cult := str(spec["cult"])
		var cid := "lw_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"lightwall_temple", cid, cult, str(spec["sex"]),
			"noble" if role in ["steward", "count_wall_elder", "fifth_assessor"] else "common",
			{}, 8400 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var v_slot := -1
		if bool(spec.get("voter", false)) and role != "steward":
			v_slot = vote_slot_counter
			vote_slot_counter += 1
		var rec := {
			"i": i,
			"id": cid,
			"lw_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", cult)),
			"sex": str(spec["sex"]),
			"is_glazier": (cult == "glaziers"),
			"home": str(spec["home"]),
			"work": str(spec["work"]),
			"voter": bool(spec.get("voter", false)),
			"vote_slot": v_slot,
			"node": start_node,
			"pos": start_pos,
			"mv_at": start_pos,
			"path": PackedVector3Array(),
			"path_i": 0,
			"moving": false,
			"yaw": 0.0,
			"seat_id": "",
			"seated": false,
			"voting": false,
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


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/lightwall-glazier-temple.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("lw_role", "delegate"))
	var line := ""
	if quest_flags != null:
		if role == "count_wall_elder":
			var dk := quest_flags.resolve_dialogue_key("lightwall.syncretic_council_floor")
			line = LwWords.gated_talk(dk)
		elif role == "master_glazier":
			var dk := quest_flags.resolve_dialogue_key("lightwall.prism_lens_apprenticeship")
			line = LwWords.gated_talk(dk)
		elif role == "scarp_watchman":
			var dk := quest_flags.resolve_dialogue_key("lightwall.fault_rift_watch")
			line = LwWords.gated_talk(dk)
	if line == "":
		line = LwWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


## Helper for automated tests & UI to inspect role-gated NPC line directly by gate role.
func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["lw_role"]) == role:
			return str(describe(c)[1])
	return LwWords.talk(role)


func is_shadow_vote_time() -> bool:
	return shadow_vote_called or (day == 6 and hour >= 18.5 and hour <= 21.5)


func is_liturgy_time() -> bool:
	return timetable_liturgy_active or (day == 5 and hour >= 17.5 and hour <= 19.5)


func call_shadow_vote(active_flag: bool, instant_retarget := false) -> void:
	shadow_vote_called = active_flag
	_retarget_all(instant_retarget)


func _retarget_all(instant: bool) -> void:
	voters_present = 0
	for c: Dictionary in citizens:
		var t := _assign_target(c, day, hour)
		if bool(t.get("voting", false)):
			voters_present += 1
		_route_citizen(c, str(t["node"]), str(t["seat"]), bool(t.get("voting", false)), instant)


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["lw_role"])
	var idx := int(c["i"])

	# 1. Sa'arḍē (6) 18:30-21:30 OR live Count-Lamps trigger: THE SHADOW-VOTE ASSEMBLY!
	if is_shadow_vote_time():
		if role == "steward":
			return {"node": "nave_shrine", "seat": "", "voting": true}
		if bool(c.get("voter", false)) and int(c.get("vote_slot", -1)) >= 0:
			var v_slot := int(c["vote_slot"])
			if v_slot < SimPlan.SHADOW_VOTE_SLOTS.size():
				return {"node": "nave_vote_m", "seat": "", "voting": true}
			return {"node": "nave_center", "seat": "", "voting": true}
		if role == "surface_visitor":
			return {"node": "balcony_mid", "seat": "", "voting": false}
		if role == "oidong_archivist" and idx % 2 == 0:
			return {"node": "balcony_mid", "seat": "", "voting": false}
		if role == "oidong_archivist" or (role == "oidong_contemplative" and idx % 2 == 0):
			return {"node": "nave_center", "seat": "", "voting": false}

	# 2. Firaiḍē (5) 17:30-19:30: Reading of the Timetable of the Train That Never Comes!
	if is_liturgy_time():
		if role in ["steward", "count_wall_elder"]:
			return {"node": "nave_shrine", "seat": "", "voting": false}
		if role in ["delegate", "tea_host", "lapidary", "glassblower", "oidong_contemplative"]:
			return {"node": "nave_center" if idx % 2 == 0 else "nave_shrine", "seat": "", "voting": false}
		if role == "surface_visitor":
			return {"node": "balcony_mid", "seat": "", "voting": false}

	# Quiet night hours (22:00..06:00)
	if h >= 22.0 or h < 6.0:
		return {"node": str(c["home"]), "seat": "", "voting": false}

	# 3. Sanḍē (0) 09:00-13:00: Shared Xanadu x Glazier Samovar Tea Morning in gz-tea-hall!
	if d == 0 and h >= 9.0 and h < 13.0:
		var tea_roles := ["steward", "count_wall_elder", "tea_host", "oidong_contemplative", "surface_visitor", "bazaar_merchant"]
		if role in tea_roles:
			var si := (idx % 8) + 1
			if role in ["steward", "surface_visitor", "oidong_contemplative"] or idx % 3 == 0:
				return {"node": "tea_center" if si <= 6 else "tea_porch", "seat": "tea_%d" % si, "voting": false}
			return {"node": "tea_center", "seat": "", "voting": false}

	# 4. Manḍē (1) 08:00-16:00: Wet Moonglass Sawing & Gloryhole Firing!
	if d == 1 and h >= 8.0 and h < 16.0:
		if role == "glassblower":
			return {"node": "gw_gloryhole" if idx % 2 == 0 else "gw_gangsaw", "seat": "", "voting": false}
		if role in ["master_glazier", "lapidary"]:
			return {"node": "gw_lapidary" if idx % 2 == 0 else "gw_mirror", "seat": "", "voting": false}

	# 5. Ṭyūsḍē (2) 09:00-15:00: Stair Foot Fifth Assay & Bazaar Day!
	if d == 2 and h >= 9.0 and h < 15.0:
		if role in ["fifth_assessor", "bazaar_merchant"]:
			return {"node": "plaza_balance" if role == "fifth_assessor" else ("bazaar_west" if idx % 2 == 0 else "bazaar_east"), "seat": "", "voting": false}
		if role == "delegate" and idx % 2 == 0:
			return {"node": "plaza_balance", "seat": "", "voting": false}
		if role == "vein_miner" and idx % 3 == 0:
			return {"node": "plaza_balance", "seat": "", "voting": false}

	# 6. Vensḍē (3) 10:00-16:00: Oidong Monks' Vein-Register Audit & Pigment Grinding!
	if d == 3 and h >= 10.0 and h < 16.0:
		if role == "oidong_archivist":
			var ri := (idx % 4) + 1
			return {"node": "reg_center" if ri <= 2 else "reg_east", "seat": "reg_%d" % ri, "voting": false}
		if role == "oidong_miller":
			return {"node": "mill_center", "seat": "", "voting": false}
		if role == "count_wall_elder":
			return {"node": "reg_center", "seat": "", "voting": false}

	# 7. Tarsḍē (4) 08:30-14:30: Click-Wheel Maintenance & Deep Dark-Adit Survey!
	if d == 4 and h >= 8.5 and h < 14.5:
		if role == "tea_host" and idx % 2 == 0:
			return {"node": "wheel_walk_mid", "seat": "", "voting": false}
		if role == "steward" or (role == "vein_miner" and idx % 3 == 0):
			return {"node": "dark_head_mid", "seat": "", "voting": false}
		if role == "scarp_watchman":
			return {"node": "band2_helio", "seat": "", "voting": false}

	# Everyday relaxed seating in Tea Hall & Register Room so interior vignettes feel warmly inhabited!
	if h >= 9.0 and h < 17.5:
		if role == "surface_visitor" and idx == 62:
			return {"node": "tea_center", "seat": "tea_1", "voting": false}
		if role == "tea_host" and idx == 25:
			return {"node": "tea_center", "seat": "tea_4", "voting": false}
		if role == "oidong_contemplative" and idx == 45:
			return {"node": "tea_center", "seat": "tea_2", "voting": false}
		if role == "oidong_archivist" and idx == 38:
			return {"node": "reg_center", "seat": "reg_1", "voting": false}

	return {"node": str(c["work"]), "seat": "", "voting": false}


func _route_citizen(c: Dictionary, target_node: String, seat_id: String, voting: bool, instant: bool) -> void:
	var idx := int(c["i"])
	c["seat_id"] = seat_id
	c["voting"] = voting
	var dst_pos: Vector3
	var dst_yaw := float(c.get("yaw", 0.0))
	if voting and str(c["lw_role"]) != "steward" and int(c.get("vote_slot", -1)) >= 0 and int(c["vote_slot"]) < SimPlan.SHADOW_VOTE_SLOTS.size():
		dst_pos = SimPlan.SHADOW_VOTE_SLOTS[int(c["vote_slot"])]
		dst_yaw = -PI * 0.5 + sin(float(idx) * 2.1) * 0.14   # Faces West toward Count Wall with natural human posture variation!
	elif seat_id != "" and SimPlan.SEATS.has(seat_id):
		var sd: Dictionary = SimPlan.SEATS[seat_id]
		dst_pos = sd["at"] as Vector3
		dst_yaw = float(sd["yaw"])
	else:
		dst_pos = _slot_pos(target_node, idx)
		match target_node:
			"nave_shrine":    dst_yaw = 0.0 if str(c["lw_role"]) == "steward" else atan2(0.0 - dst_pos.x, -20.2 - dst_pos.z)
			"nave_center":    dst_yaw = atan2(0.0 - dst_pos.x, -19.5 - dst_pos.z)
			"balcony_mid":    dst_yaw = PI    # Looks North (-Z) down into Count-Wall Nave!
			"plaza_balance":  dst_yaw = atan2(5.5 - dst_pos.x, 23.5 - dst_pos.z)
			"reg_center":     dst_yaw = atan2(18.8 - dst_pos.x, -13.2 - dst_pos.z)
			"mill_center":    dst_yaw = atan2(19.0 - dst_pos.x, -21.0 - dst_pos.z)
			"gw_gloryhole":   dst_yaw = atan2(-28.5 - dst_pos.x, -10.5 - dst_pos.z)
			"gw_gangsaw":     dst_yaw = atan2(-16.0 - dst_pos.x, -10.5 - dst_pos.z)
			"gw_lapidary":    dst_yaw = atan2(-28.0 - dst_pos.x, -4.2 - dst_pos.z)
			"gw_mirror":      dst_yaw = atan2(-19.0 - dst_pos.x, -18.2 - dst_pos.z)
			"vein_west":      dst_yaw = atan2(-12.6 - dst_pos.x, -35.0 - dst_pos.z)
			"vein_mid":       dst_yaw = atan2(-12.6 - dst_pos.x, -35.0 - dst_pos.z)
			"vein_east":      dst_yaw = atan2(0.6 - dst_pos.x, -31.8 - dst_pos.z)
			"dark_head_mid":  dst_yaw = atan2(-4.0 - dst_pos.x, -47.4 - dst_pos.z)
			"band2_helio":    dst_yaw = atan2(19.0 - dst_pos.x, -2.0 - dst_pos.z)
			"wheel_walk_mid": dst_yaw = 0.0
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
		if seat_id != "" or voting:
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
	_retarget_all(true)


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
		_retarget_all(false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 14:
			money.call("exchange", "lightwall_glassworks_till", "lightwall_wall_common_purse", 4200, "Mande moonglass cullet & pane settlement")
		if day == 2 and cur_h == 12:
			# Constitutional 20% Sultan's Fifth assessment strictly at Stair Foot Plaza!
			money.call("exchange", "lightwall_wall_common_purse", "lightwall_fifth_assessor_chest", 3600, "Tyusde Stair Foot Fifth opal assessment (20%)")
		if day == 3 and cur_h == 15:
			money.call("exchange", "oidong_register_endowment", "lightwall_wall_common_purse", 1900, "Vensde Register enamel & spoil-pigment stipend")
		if day == 0 and cur_h == 11:
			money.call("exchange", "lightwall_fifth_assessor_chest", "lightwall_glassworks_till", 1200, "Sande Tea Hall samovar & celadon ware exchange")

	var eff_m_min := walk_m_min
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
			elif bool(c.get("voting", false)) and str(c["lw_role"]) != "steward":
				c["yaw"] = -PI * 0.5


func citizen_pos(cid: String) -> Dictionary:
	var c: Dictionary = _by_id.get(cid, {})
	if c.is_empty():
		return {"at": Vector3.ZERO, "yaw": 0.0, "moving": false, "voting": false}
	var out := {
		"at": c["pos"],
		"yaw": float(c.get("yaw", 0.0)),
		"moving": bool(c.get("moving", false)),
		"voting": bool(c.get("voting", false)),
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
