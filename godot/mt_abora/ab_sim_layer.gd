extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE SUMMIT OF MT. ABORA PILGRIMAGE SHRINE.
##   - 54 uniquely named citizens (KSimNames) moving strictly via KMover + KTownWalk at KGamePace (0 catchups!)
##   - 14 Azure-Dream Stewards & Damsel Cantors + 12 Visiting Pan-Prismarchy Delegates & Keepers
##     (incl. 2 symmetric 0.94x Glazier Prism-Keepers!) + 28 Pilgrims & Climb Support
##   - Conserved KMoney double-entry economy ("qud" accounts: abora_refuge_hearth, abora_cloister_treasury,
##     gret_ail_ferry_coop, player_purse -> 0.0000 residual!)
##   - Strict Opt-In Role-Flag Contract (KQuestFlags site "mt-abora-summit-shrine"):
##     defaults to generic stranger mode (flags = {}); completing clockwise 8-spoke Kora confers event.abora_rim_witness!
##   - Live Station Orbital Interrupt (2.4689 h pass -> clockwise Kora wave & Crater Mirror Night Vigil!)

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://mt_abora/ab_sim_plan.gd")
const AbPlan := preload("res://mt_abora/ab_plan.gd")
const AbWords := preload("res://mt_abora/ab_words.gd")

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
var clock_min := 1440.0 * 3.0 + 11.6 * 60.0
var day: int = 3
var hour: float = 11.6
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live Station ephemeris state fed from host sky.state["station"]!
var station_pass_k := 0.0
var station_shadow := false
var kora_participants: int = 0

## Player clockwise 8-spoke Kora completion tracker (confers event.abora_rim_witness!)
var kora_spokes_touched := {}
var kora_cw_stage: int = 0


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("mt-abora-summit-shrine")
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

	# 3. Initialize KMoney conserved accounts
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["abora_refuge_hearth",     "till",      78000],
		["abora_cloister_treasury", "treasury", 145000],
		["gret_ail_ferry_coop",     "till",      92000],
		["player_purse",            "purse",    100000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "abora"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Exact 54-citizen roster matching blueprint §5:
	#    14 Azure-Dream Stewards & Damsel Cantors + 12 Visiting Pan-Prismarchy Delegates & Keepers + 28 Pilgrims & Support
	var roster: Array[Dictionary] = [
		# 14 Azure-Dream Stewards & Damsel Cantors
		{"role": "azure_dream_steward", "title": "Senior Azure-Dream Steward",     "sex": "m", "home": "cloister_parlor", "work": "cloister_parlor", "kora": false},
		{"role": "lead_damsel_cantor",  "title": "Lead Damsel Cantor",             "sex": "f", "home": "cloister_workshop","work": "rotunda_stage",  "kora": false},
	]
	var care_works := ["refuge_hearth", "refuge_hearth", "geothermal_mid", "cloister_cellar", "cloister_parlor"]
	for ci in 5:
		roster.append({
			"role": "blue_caretaker", "title": "Azure-Dream Tea-Master & Caretaker",
			"sex": "f" if ci % 2 == 0 else "m",
			"home": "cloister_cells" if ci >= 2 else "refuge_alcoves",
			"work": care_works[ci], "kora": ci >= 3,
		})
	for di in 5:
		roster.append({
			"role": "damsel_cantor", "title": "Damsel Cantor of Mount Abora",
			"sex": "f",
			"home": "cloister_cells",
			"work": "rotunda_stage" if di < 3 else "cloister_workshop", "kora": di >= 3,
		})
	for li in 2:
		roster.append({
			"role": "luthier", "title": "Dulcimer Instrument Luthier",
			"sex": "m" if li == 0 else "f",
			"home": "cloister_workshop", "work": "cloister_workshop", "kora": false,
		})

	# 12 Visiting Pan-Prismarchy Delegates & Keepers (incl. 2 symmetric 0.94x Glaziers!)
	roster.append({"role": "ephemeris_keeper", "title": "Senior History Monk Ephemeris Keeper", "sex": "m", "home": "cloister_cells", "work": "ephemeris_w", "kora": false})
	roster.append({"role": "history_monk",     "title": "Visiting Saffron History Monk",        "sex": "f", "home": "cloister_cells", "work": "armillary_w", "kora": true})
	for gi in 2:
		roster.append({
			"role": "glazier_keeper", "title": "Glazier Moonglass Prism-Keeper",
			"sex": "f" if gi == 0 else "m",
			"home": "cloister_cells", "work": "armillary_e" if gi == 0 else "ephemeris_e", "kora": false,
		})
	for bi in 2:
		roster.append({"role": "beacon_monk",    "title": "Order of the Beacon Signal-Monk", "sex": "m" if bi == 0 else "f", "home": "cloister_cells", "work": "ephemeris_e" if bi == 0 else "kora_3_gold", "kora": true})
	for cr in 2:
		roster.append({"role": "crimson_monk",   "title": "Crimson-Order Pilgrim Delegate",  "sex": "m" if cr == 0 else "f", "home": "cloister_cells", "work": "kora_4_crimson" if cr == 0 else "tun_gallery_w", "kora": true})
	for wh in 2:
		roster.append({"role": "white_healer",   "title": "White-Lily Summit Healer",        "sex": "f" if wh == 0 else "m", "home": "refuge_alcoves", "work": "refuge_hearth" if wh == 0 else "kora_7_white", "kora": true})
	for vi in 2:
		roster.append({"role": "violet_scholar", "title": "Violet-Storm Ephemeris Scholar",  "sex": "f" if vi == 0 else "m", "home": "cloister_cells", "work": "kora_5_violet" if vi == 0 else "tun_gallery_e", "kora": true})

	# 28 Pilgrims & Climb Support (18 everyday pilgrims + 4 noble patrons + 4 pack-porters + 2 orchard poets)
	var pilg_works := [
		"gate_court", "stave_shelter", "refuge_hearth", "sundial_s", "sundial_n",
		"kora_1_blue", "kora_2_saffron", "kora_6_turq", "kora_8_green", "tun_gallery_w",
		"tun_gallery_e", "tun_great", "rotunda_stage", "rotunda_prow", "armillary_s",
		"mirror_mid", "lotus_pier", "switchback_s",
	]
	for pi in 18:
		roster.append({
			"role": "pilgrim", "title": "Xanadui Summit Pilgrim",
			"sex": "f" if pi % 2 == 0 else "m",
			"home": "refuge_alcoves" if pi < 10 else "refuge_hearth",
			"work": pilg_works[pi], "kora": true,
		})
	for ni in 4:
		roster.append({
			"role": "noble_patron", "title": "Erehwon Noble Patron",
			"sex": "m" if ni % 2 == 0 else "f",
			"home": "cloister_parlor",
			"work": "cloister_parlor" if ni < 2 else ("rotunda_prow" if ni == 2 else "mirror_mid"), "kora": ni >= 2,
		})
	for fi in 4:
		roster.append({
			"role": "pack_porter", "title": "Grēṭ-Āil Pack-Porter & Ferryman",
			"sex": "m" if fi < 3 else "f",
			"home": "stave_shelter",
			"work": "hoist_deck" if fi < 2 else ("switchback_s" if fi == 2 else "cloister_cellar"), "kora": false,
		})
	for oi in 2:
		roster.append({
			"role": "orchard_poet", "title": "Wandering Orchard Poet",
			"sex": "f" if oi == 0 else "m",
			"home": "refuge_alcoves",
			"work": "rotunda_prow" if oi == 0 else "lotus_pier", "kora": true,
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "ab_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"mt_abora", cid, "xanadu", str(spec["sex"]),
			"noble" if role in ["azure_dream_steward", "noble_patron", "lead_damsel_cantor"] else "common",
			{}, 8100 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"ab_role": role,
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


## Strict Role-Flag-Aware Dialogue adhering to core/quest/roles/mt-abora-summit-shrine.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Pilgrim"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("ab_role", "pilgrim"))
	var line := ""
	if quest_flags != null:
		if role == "ephemeris_keeper":
			var dk := quest_flags.resolve_dialogue_key("abora_shrine.station_ephemeris_sync")
			line = AbWords.gated_talk(dk)
		elif role == "lead_damsel_cantor":
			var dk := quest_flags.resolve_dialogue_key("abora_shrine.cantor_verse_circle")
			line = AbWords.gated_talk(dk)
		elif role == "azure_dream_steward":
			var dk := quest_flags.resolve_dialogue_key("abora_shrine.patron_libation_rite")
			line = AbWords.gated_talk(dk)
	if line == "":
		line = AbWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["ab_role"]) == role:
			return str(describe(c)[1])
	return AbWords.talk(role)


## Cross-Zone Link #3: Touching all 8 spoke-chortens clockwise OR walking the 8-spoke circuit grants event.abora_rim_witness!
func record_kora_spoke(spoke_idx: int) -> bool:
	var s := posmod(spoke_idx, 8)
	kora_spokes_touched[s] = true
	if s == kora_cw_stage:
		kora_cw_stage += 1
	if kora_spokes_touched.size() >= 8 or kora_cw_stage >= 8:
		if quest_flags != null and not quest_flags.has_flag("event.abora_rim_witness"):
			quest_flags.grant_event("event.abora_rim_witness")
			return true
	return false


func check_player_kora_position(p: Vector3) -> bool:
	if absf(p.y) > 1.2:
		return false
	for ch: Dictionary in AbPlan.CHORTEN_SPECS:
		var cp: Vector3 = ch["pos"]
		if Vector2(p.x - cp.x, p.z - cp.z).length() <= 4.4:
			if record_kora_spoke(int(ch["idx"])):
				return true
	return false


## Live Station Ephemeris Interrupt: dispatches clockwise Kora / Mirror Vigil!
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
	var role := str(c["ab_role"])
	var idx := int(c["i"])

	# Sa'arḍē (6) 18:30-23:30: STATION-MIRROR NIGHT VIGIL (floating blue-lotus lamps on -8.4 m Mirror & Cantors in Rotunda!)
	if d == 6 and h >= 18.5 and h <= 23.5:
		if role in ["lead_damsel_cantor", "damsel_cantor"]:
			var ci := 1 + (idx % 6)
			return {"node": "rotunda_stage", "seat": "cantor_%d" % ci, "in_kora": true}
		if role in ["pilgrim", "noble_patron", "orchard_poet", "azure_dream_steward"]:
			return {"node": "lotus_pier" if idx % 2 == 0 else "mirror_mid", "seat": "", "in_kora": true}
		if role in ["ephemeris_keeper", "glazier_keeper", "history_monk"]:
			return {"node": "armillary_w" if idx % 2 == 0 else "armillary_e", "seat": "", "in_kora": true}

	# LIVE STATION PASS INTERRUPT (Sunlit Cyan or Shadow Amber overhead pass!)
	if station_pass_k > 0.20 and bool(c["kora_eligible"]):
		if station_shadow:
			var vigil_nodes := ["mirror_mid", "lotus_pier", "rotunda_stage", "rotunda_prow", "sundial_n"]
			return {"node": vigil_nodes[idx % vigil_nodes.size()], "seat": "", "in_kora": true}
		var ring_i := int(c["kora_idx"]) % SimPlan.KORA_RING.size()
		return {"node": SimPlan.KORA_RING[ring_i], "seat": "", "in_kora": true}

	# Quiet alpine night hours (21:30..06:00) outside Sa'arḍē Vigil
	if h >= 21.5 or h < 6.0:
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 09:00-12:00: SE Supply Hoist delivery & Dawn Dulcimer Tuning
	if d == 1 and h >= 9.0 and h < 12.0:
		if role == "pack_porter" or (role == "blue_caretaker" and idx % 2 == 0):
			return {"node": "hoist_deck", "seat": ""}
		if role in ["lead_damsel_cantor", "damsel_cantor"]:
			return {"node": "rotunda_stage", "seat": "cantor_%d" % (1 + (idx % 6))}

	# Ṭyūsḍē (2) 09:00-13:00: Glazier Moonglass Prism Alignment on +5.6 m Armillary Spire!
	if d == 2 and h >= 9.0 and h < 13.0:
		if role == "glazier_keeper":
			return {"node": "armillary_w" if idx % 2 == 0 else "armillary_e", "seat": ""}
		if role == "ephemeris_keeper":
			return {"node": "ephemeris_w", "seat": "ephem_1"}
		if role == "history_monk":
			return {"node": "ephemeris_e", "seat": ""}

	# Vensḍē (3) 10:00-15:00: MID-WEEK PHĒR PILGRIM FERRY WAVE! (Bustling Butter-Tea Refuge + Prayer-Wheel Tunnel!)
	if d == 3 and h >= 10.0 and h < 15.0:
		if role == "pilgrim":
			var p_i := idx - 26
			if p_i >= 0 and p_i < 6:
				return {"node": "refuge_hearth", "seat": "hearth_%d" % (p_i + 1)}
			if p_i >= 6 and p_i < 12:
				return {"node": "tun_gallery_w" if p_i % 2 == 0 else "tun_gallery_e", "seat": ""}
			if p_i == 12:
				return {"node": "geothermal_mid", "seat": ""}
			return {"node": "gate_court" if p_i % 2 == 0 else "sundial_s", "seat": ""}
		if role == "blue_caretaker":
			return {"node": str(c["work"]), "seat": ""}

	# Tarsḍē (4) 11:00-13:00: Pan-Prismarchy Quiet Council in Z7 Steward's Parlor (4/4 seated!)
	if d == 4 and h >= 11.0 and h < 13.0:
		if role == "azure_dream_steward":
			return {"node": "cloister_parlor", "seat": "council_1"}
		if role == "beacon_monk" and idx % 2 == 0:
			return {"node": "cloister_parlor", "seat": "council_2"}
		if role == "crimson_monk" and idx % 2 == 0:
			return {"node": "cloister_parlor", "seat": "council_3"}
		if role == "violet_scholar" and idx % 2 == 0:
			return {"node": "cloister_parlor", "seat": "council_4"}
	if d == 4 and h >= 16.5 and h < 19.0:
		if role in ["azure_dream_steward", "noble_patron", "white_healer"]:
			return {"node": "mirror_w" if idx % 2 == 0 else "mirror_mid", "seat": ""}

	# Firaiḍē (5) 15:00-18:30: Damsel Cantors' Acoustic Rehearsal & Poetry Recitation (6/6 seated in Rotunda!)
	if d == 5 and h >= 15.0 and h < 18.5:
		if role == "lead_damsel_cantor":
			return {"node": "rotunda_stage", "seat": "cantor_3"}
		if role == "damsel_cantor":
			var d_seats := ["cantor_1", "cantor_2", "cantor_4", "cantor_5", "cantor_6"]
			return {"node": "rotunda_stage", "seat": d_seats[(idx - 7) % d_seats.size()]}
		if role == "orchard_poet":
			return {"node": "rotunda_prow", "seat": ""}

	# Sanḍē (0) 06:30-09:30: Silent Eyes-Lowered Dawn Kora & Shared Warm Spiced Milk!
	if d == 0 and h >= 6.5 and h < 9.5:
		if bool(c["kora_eligible"]):
			return {"node": SimPlan.KORA_RING[int(c["kora_idx"]) % SimPlan.KORA_RING.size()], "seat": "", "in_kora": true}
		if role == "blue_caretaker":
			return {"node": str(c["work"]), "seat": ""}

	# Everyday daytime lived-in vignettes (seated luthiers, seated refuge pilgrims, ephemeris keeper at desk!)
	if h >= 9.0 and h < 18.0:
		if role == "luthier":
			return {"node": "cloister_workshop", "seat": "bench_%d" % (1 + (idx % 2))}
		if role == "ephemeris_keeper":
			return {"node": "ephemeris_w", "seat": "ephem_1"}
		if role == "pilgrim" and idx >= 26 and idx <= 29:
			return {"node": "refuge_hearth", "seat": "hearth_%d" % (idx - 25)}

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
		if target_node.begins_with("kora_"):
			var kdx := dst_pos.x
			var kdz := dst_pos.z - 3.0
			dst_yaw = atan2(-kdz, kdx)
		else:
			match target_node:
				"rotunda_stage", "rotunda_prow", "lotus_pier": dst_yaw = PI
				"sundial_s": dst_yaw = PI
				"sundial_n": dst_yaw = 0.0
				"armillary_w": dst_yaw = PI * 0.5
				"armillary_e": dst_yaw = -PI * 0.5
				"mirror_mid": dst_yaw = PI
				"tun_gallery_w", "tun_gallery_e": dst_yaw = 0.0
				"tun_great": dst_yaw = 0.0 if dst_pos.z < -24.5 else PI
				"gate_court":
					var gc_yaws := [-1.05, 2.75, -2.55, -0.45, 0.55, -2.80]
					dst_yaw = float(gc_yaws[idx % gc_yaws.size()])
				"switchback_s":
					var sw_yaws := [2.85, 3.05, -2.85, 2.65, 3.10]
					dst_yaw = float(sw_yaws[idx % sw_yaws.size()])
				"geothermal_mid":
					var g_yaws := [2.65, -2.55, PI]
					dst_yaw = float(g_yaws[idx % g_yaws.size()])
				"hoist_deck":
					var h_yaws := [0.42, -0.38, 0.15]
					dst_yaw = float(h_yaws[idx % h_yaws.size()])
				"refuge_hearth":
					var r_yaws := [-2.85, 0.22, -2.85, 0.22, 1.35, 0.12]
					dst_yaw = float(r_yaws[idx % r_yaws.size()])
				"cloister_parlor":
					var p_yaws := [PI * 0.5, 0.15, PI, 1.25]
					dst_yaw = float(p_yaws[idx % p_yaws.size()])
				"cloister_workshop":
					var w_yaws := [-PI * 0.5, 0.45, -1.85]
					dst_yaw = float(w_yaws[idx % w_yaws.size()])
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
			if (station_pass_k > 0.20 and not station_shadow) or (day == 0 and hour >= 6.5 and hour < 9.5):
				if bool(c["kora_eligible"]):
					c["kora_idx"] = (int(c["kora_idx"]) + 1) % SimPlan.KORA_RING.size()
			var t := _assign_target(c, day, hour)
			if bool(t.get("in_kora", false)):
				kora_participants += 1
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 10:
			money.call("exchange", "abora_cloister_treasury", "gret_ail_ferry_coop", 3200, "Mande SE hoist honey, milk-curd & tea delivery")
		if day == 3 and cur_h == 13:
			money.call("exchange", "gret_ail_ferry_coop", "abora_refuge_hearth", 2400, "Vensde Pher pilgrim ferry hearth alms")
		if day == 6 and cur_h == 19:
			money.call("exchange", "abora_refuge_hearth", "abora_cloister_treasury", 1800, "Saarde lotus-lamp & beeswax vigil settlement")

	var pace_mul := 1.0 + 0.26 * station_pass_k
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
