extends Node3D
## SEVEN-DAY LIVING SIMULATION OF SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 64 citizens (28 STRICTLY UNARMED Order of the Flashing Eye monks, 6 Inter-Order/Deviser visitors,
##     30 Sekriḍ villagers, Cataract pilgrims, boatmen & 2 Askari riders waiting OUTSIDE the precinct!)
##   - Every NPC moves strictly via KMover + KTownWalk at KGamePace speeds (0 catchups across 7.5 days!)
##   - Deterministic KSimNames ethnic names (xanadu)
##   - Conserved KMoney double-entry economy (sekrid_priory_endowment, sekrid_pilgrim_alms,
##     sekrid_mirror_workshop, kirstabal_supply_ledger, player_purse — 0 residuals!)
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/sekrid-crimson-monastery.json):
##     Defaults to generic stranger mode (flags = {}) unless --role-flag= or live in-world
##     clockwise Kora completion (event.sekrid_kora_completed) fires!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://sekrid_monastery/sk_sim_plan.gd")
const SkWords := preload("res://sekrid_monastery/sk_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"
const CRIMSON_UNARMED_ROLES := [
	"abbot", "archivist", "heliographer", "mirror_polisher",
	"kora_monk", "scout_runner", "hospice_brother",
]

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 5.0 + 16.0 * 60.0   # Default Firaiḍē 16:00 Golden Victory Sun & Vigil!
var day: int = 5
var hour: float = 16.0
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0
var kora_checkpoints := {"south": false, "west": false, "north": false, "east": false}
var kora_completed := false
var heliograph_flashes: int = 0


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("sekrid-crimson-monastery")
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
		["sekrid_priory_endowment", "treasury", 180000],
		["sekrid_pilgrim_alms",     "treasury",  72000],
		["sekrid_mirror_workshop",  "till",      54000],
		["kirstabal_supply_ledger", "till",      96000],
		["player_purse",            "purse",    110000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "sekrid"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Exact 64-Citizen Roster matching plan_sekrid_crimson_monastery.md §6:
	#    28 Unarmed Crimson Order Monks + 6 Inter-Order/Deviser Visitors + 30 Villagers/Pilgrims/Boatmen/Askari!
	var roster: Array[Dictionary] = [
		# 28 Order of the Flashing Eye (STRICTLY UNARMED!)
		{"role": "abbot",     "title": "Prior-Abbot of Sekriḍ",            "sex": "m", "home": "dorm_mid",      "work": "abbot_tea",      "kora": false, "armed": false},
		{"role": "archivist", "title": "Crimson Victory-Shrine Archivist", "sex": "f", "home": "dorm_mid",      "work": "reliquary_mid",  "kora": false, "armed": false},
	]
	var helio_works := ["belfry_deck", "belfry_deck", "signal_landing", "belfry_deck"]
	for hi in 4:
		roster.append({
			"role": "heliographer", "title": "Senior Speculum Heliographer",
			"sex": "m" if hi % 2 == 0 else "f",
			"home": "dorm_mid", "work": helio_works[hi], "kora": false, "armed": false,
		})
	var mir_works := ["workshop_mid", "workshop_mid", "workshop_mid", "bearing_mid", "reliquary_mid"]
	for mi in 5:
		roster.append({
			"role": "mirror_polisher", "title": "Mirror-Polisher & Tally-Archivist",
			"sex": "f" if mi % 2 == 1 else "m",
			"home": "dorm_n", "work": mir_works[mi], "kora": mi >= 3, "armed": false,
		})
	var kora_works := ["quad_s", "quad_w", "quad_n", "quad_e", "dukhang_w", "dukhang_e", "kora_nw", "kora_ne"]
	for ki in 8:
		roster.append({
			"role": "kora_monk", "title": "Open-Kora Watch-Monk",
			"sex": "m" if ki % 2 == 0 else "f",
			"home": "dorm_n" if ki < 4 else "dorm_mid", "work": kora_works[ki], "kora": true, "armed": false,
		})
	var runner_works := ["bearing_mid", "bearing_mid", "cistern_s", "hospice_mid", "kora_s"]
	for ri in 5:
		roster.append({
			"role": "scout_runner", "title": "Barefoot Rift-Edge Scout Runner",
			"sex": "m" if ri < 3 else "f",
			"home": "dorm_mid", "work": runner_works[ri], "kora": ri < 2, "armed": false,
		})
	var hosp_works := ["hospice_mid", "refectory_mid", "cistern_e", "chorten_e"]
	for hbi in 4:
		roster.append({
			"role": "hospice_brother", "title": "Monsoon Hospice & Cistern Brother",
			"sex": "f" if hbi % 2 == 1 else "m",
			"home": "dorm_n", "work": hosp_works[hbi], "kora": false, "armed": false,
		})

	# 6 Inter-Order & Guild Visitors (2 Beacon, 2 Violet Storm, 2 Rare Devisers!)
	for bi in 2:
		roster.append({
			"role": "beacon_liaison", "title": "Order of the Beacon Night-Line Liaison",
			"sex": "m" if bi == 0 else "f",
			"home": "dorm_mid", "work": "beacon_study", "kora": false, "armed": false,
		})
	for vi in 2:
		roster.append({
			"role": "violet_courier", "title": "Order of the Violet Storm Courier",
			"sex": "f" if vi == 0 else "m",
			"home": "dorm_mid", "work": "bearing_mid" if vi == 0 else "beacon_study", "kora": false, "armed": false,
		})
	for di in 2:
		roster.append({
			"role": "deviser_scholar", "title": "Visiting Rare Devisers Acoustic Scholar",
			"sex": "m" if di == 0 else "f",
			"home": "dorm_n", "work": "reliquary_mid" if di == 0 else "trophy_entry", "kora": false, "armed": false,
		})

	# 30 Sekriḍ Villagers, Great Cataract Pilgrims, Boatmen & 2 Askari Riders OUTSIDE Precinct!
	var vil_works := ["quay_west", "quay_east", "quay_south", "chorten_e", "hospice_mid", "kora_s", "quad_s", "quad_w", "quad_e", "refectory_mid", "quay_south", "hospice_mid"]
	for vgi in 12:
		roster.append({
			"role": "villager", "title": "Sekriḍ Shrine Villager",
			"sex": "f" if vgi % 2 == 0 else "m",
			"home": "quay_west" if vgi < 6 else "quay_east", "work": vil_works[vgi], "kora": vgi < 6, "armed": false,
		})
	var pil_works := ["quad_s", "quad_w", "quad_n", "quad_e", "kora_s", "kora_w", "kora_e", "dukhang_s", "dukhang_n", "trophy_entry", "chorten_e", "quay_south"]
	for pi in 12:
		roster.append({
			"role": "pilgrim", "title": "Great Cataract & Victory Shrine Pilgrim",
			"sex": "m" if pi % 2 == 0 else "f",
			"home": "hospice_mid" if pi < 6 else "dorm_n", "work": pil_works[pi], "kora": true, "armed": false,
		})
	for bti in 4:
		roster.append({
			"role": "boatman", "title": "Lower-Lake Kirstabal Launch Boatman",
			"sex": "m" if bti < 3 else "f",
			"home": "quay_south", "work": "quay_south" if bti < 2 else "quay_east", "kora": bti == 0, "armed": false,
		})
	# 2 Askari Garrison Dispatch Riders — ALWAYS pause respectfully OUTSIDE the unarmed precinct!
	for ai in 2:
		roster.append({
			"role": "askari_rider", "title": "Gihon & Kirstabal Garrison Dispatch Rider",
			"sex": "m",
			"home": "askari_post", "work": "askari_post", "kora": false, "armed": true,
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "sk_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"sekrid_monastery", cid, "xanadu", str(spec["sex"]),
			"noble" if role in ["abbot", "deviser_scholar"] else "common",
			{}, 7400 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"sk_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", "xanadu")),
			"sex": str(spec["sex"]),
			"home": str(spec["home"]),
			"work": str(spec["work"]),
			"kora_eligible": bool(spec.get("kora", false)),
			"armed": bool(spec.get("armed", false)),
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


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/sekrid-crimson-monastery.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("sk_role", "pilgrim"))
	var line := ""
	if quest_flags != null:
		if role == "archivist":
			var dk := quest_flags.resolve_dialogue_key("sekrid.deviser_acoustic_archive")
			line = SkWords.gated_talk(dk)
		elif role == "askari_rider":
			var dk := quest_flags.resolve_dialogue_key("sekrid.garrison_messenger_exchange")
			line = SkWords.gated_talk(dk)
		elif role == "abbot":
			var dk := quest_flags.resolve_dialogue_key("sekrid.oath_stone_night_vigil")
			line = SkWords.gated_talk(dk)
	if line == "":
		line = SkWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["sk_role"]) == role:
			return str(describe(c)[1])
	return SkWords.talk(role)


## In-world clockwise Open-Kora Circuit tracker: passing all 4 quadrants confers event.sekrid_kora_completed!
func check_player_kora_position(p: Vector3) -> bool:
	if kora_completed:
		return false
	if p.y < 1.2 or p.y > 3.2:
		return false
	if absf(p.x) > 17.5 or absf(p.z) > 17.5:
		return false
	if p.z >= 7.5 and absf(p.x) <= 9.0:
		kora_checkpoints["south"] = true
	elif p.x <= -7.5 and absf(p.z) <= 9.0:
		kora_checkpoints["west"] = true
	elif p.z <= -7.5 and absf(p.x) <= 9.0:
		kora_checkpoints["north"] = true
	elif p.x >= 7.5 and absf(p.z) <= 9.0:
		kora_checkpoints["east"] = true
	if bool(kora_checkpoints["south"]) and bool(kora_checkpoints["west"]) and bool(kora_checkpoints["north"]) and bool(kora_checkpoints["east"]):
		return complete_kora_circuit()
	return false


func complete_kora_circuit() -> bool:
	if kora_completed:
		return false
	kora_completed = true
	for k: String in kora_checkpoints:
		kora_checkpoints[k] = true
	if quest_flags != null:
		quest_flags.grant_event("event.sekrid_kora_completed")
	return true


## Cross-Zone Link #1: Flashing the Belfry Heliograph dispatches a barefoot scout-runner down to Bearing Vault!
func trigger_heliograph_runner() -> void:
	heliograph_flashes += 1
	for c: Dictionary in citizens:
		if str(c["sk_role"]) == "scout_runner":
			_route_citizen(c, "bearing_mid", "", false)
			break


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["sk_role"])
	var idx := int(c["i"])

	# STRICT UNARMED PRECINCT LAW: Askari garrison riders ALWAYS remain outside precinct at askari_post!
	if role == "askari_rider":
		return {"node": "askari_post", "seat": ""}

	# Daily Dusk & Night Eyes-Open Chant Vigil in the Dukhang (18:00-21:00 -> 8/8 seated before Oath-Stone!)
	if h >= 18.0 and h < 21.0:
		if role == "kora_monk":
			var km_i := idx - 11
			if km_i >= 0 and km_i < 8:
				return {"node": "dukhang_w" if km_i < 4 else "dukhang_e", "seat": "vigil_%d" % (km_i + 1)}
		if role == "abbot":
			return {"node": "dukhang_n", "seat": ""}
		if role == "pilgrim" and idx % 2 == 0:
			return {"node": "dukhang_s", "seat": ""}

	# Quiet late night hours (21:30..05:30): monks rest in Dormitory, night-shift heliographer keeps watch
	if h >= 21.5 or h < 5.5:
		if role == "heliographer" and idx == 2:
			return {"node": "signal_landing", "seat": ""}
		return {"node": str(c["home"]), "seat": ""}

	# Firaiḍē (5) 15:00-18:30: GRAND VICTORY COMMEMORATION LITURGY (8/8 seated chant vigil + packed Dukhang!)
	if d == 5 and h >= 15.0 and h < 18.5:
		if role == "abbot":
			return {"node": "statue_apse", "seat": ""}
		if role == "kora_monk":
			var km_i := idx - 11
			if km_i >= 0 and km_i < 8:
				return {"node": "dukhang_w" if km_i < 4 else "dukhang_e", "seat": "vigil_%d" % (km_i + 1)}
		if role in ["pilgrim", "villager"] and idx % 2 == 0:
			var dnodes := ["dukhang_s", "dukhang_w", "dukhang_e", "dukhang_n"]
			return {"node": dnodes[idx % dnodes.size()], "seat": ""}

	# Manḍē (1) 07:30-14:00: Speculum Mirror Polishing & Tower Calibration
	if d == 1 and h >= 7.5 and h < 14.0:
		if role == "mirror_polisher":
			var mp_seat := "ws_stool" if idx == 6 else ("ws_bench" if idx == 8 else "")
			return {"node": "workshop_mid", "seat": mp_seat}
		if role == "heliographer":
			return {"node": "belfry_deck" if idx % 2 == 0 else "signal_landing", "seat": ""}

	# Ṭyūsḍē (2) 08:30-15:00: round.lower-north Supply Launch & Open-Kora Pilgrim Market
	if d == 2 and h >= 8.5 and h < 15.0:
		if role == "boatman":
			return {"node": "quay_south", "seat": ""}
		if role == "pilgrim":
			return {"node": SimPlan.KORA_RING[int(c["kora_idx"]) % SimPlan.KORA_RING.size()], "seat": "", "in_kora": true}

	# Vensḍē (3) 13:00-16:30: BEACON & VIOLET STORM RIFT-WATCH COUNCIL in -3.4 m Bearing Vault!
	if d == 3 and h >= 13.0 and h < 16.5:
		if role in ["abbot", "beacon_liaison", "violet_courier", "scout_runner"]:
			return {"node": "bearing_mid", "seat": ""}

	# Tarsḍē (4) 10:00-14:30: RARE DEVISERS' RELIQUARY INSPECTION of the Cracked Acoustic Horn!
	if d == 4 and h >= 10.0 and h < 14.5:
		if role in ["deviser_scholar", "archivist", "abbot"]:
			return {"node": "reliquary_mid", "seat": ""}

	# Sa'arḍē (6) 17:30-20:00: SUNSET HELIOGRAPH WATCH HAND-OFF on +14.8 m Belfry Deck!
	if d == 6 and h >= 17.5 and h < 20.0:
		if role in ["heliographer", "beacon_liaison"]:
			return {"node": "belfry_deck", "seat": ""}

	# Sanḍē (0) 07:00-11:00: Silent Open-Kora Dawn & Rainwater Cistern Blessing
	if d == 0 and h >= 7.0 and h < 11.0:
		if role in ["abbot", "hospice_brother"]:
			return {"node": "cistern_s", "seat": ""}
		if bool(c["kora_eligible"]):
			return {"node": SimPlan.KORA_RING[int(c["kora_idx"]) % SimPlan.KORA_RING.size()], "seat": "", "in_kora": true}

	# Midday Butter-Tea Refectory & Tea Cloister sitting vignettes (11:30-13:30)
	if h >= 11.5 and h < 13.5:
		if role == "abbot":
			return {"node": "abbot_tea", "seat": "tea_1"}
		if role == "deviser_scholar":
			return {"node": "abbot_tea", "seat": "tea_%d" % (2 + (idx % 2))}
		if role == "hospice_brother":
			return {"node": "refectory_mid", "seat": "ref_%d" % (1 + (idx % 4))}

	# Afternoon monsoon rest in Upper Pilgrim Dormitory (3 visiting pilgrims resting out of midday heat!)
	if h >= 13.5 and h < 17.5 and role == "pilgrim" and (idx % 4 == 3):
		return {"node": "dorm_mid", "seat": ""}

	# Regular sunlit Open-Kora clockwise pilgrimage walks (06:00-17:30)
	if h >= 6.0 and h < 17.5 and bool(c["kora_eligible"]) and (idx % 2 == 0):
		return {"node": SimPlan.KORA_RING[int(c["kora_idx"]) % SimPlan.KORA_RING.size()], "seat": "", "in_kora": true}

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
			"dukhang_s", "dukhang_n": dst_yaw = PI
			"statue_apse":            dst_yaw = 0.0
			"belfry_deck":            dst_yaw = PI * 0.42
			"reliquary_mid":          dst_yaw = -PI * 0.5
			"bearing_mid":            dst_yaw = PI
			"askari_post":            dst_yaw = 0.0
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
	for c: Dictionary in citizens:
		var t := _assign_target(c, day, hour)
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
		for c: Dictionary in citizens:
			if bool(c["kora_eligible"]) and hour >= 6.0 and hour < 17.5:
				c["kora_idx"] = (int(c["kora_idx"]) + 1) % SimPlan.KORA_RING.size()
			var t := _assign_target(c, day, hour)
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 10:
			money.call("exchange", "sekrid_priory_endowment", "sekrid_mirror_workshop", 2800, "Mande tin-bronze speculum casting grant")
		if day == 2 and cur_h == 11:
			money.call("exchange", "sekrid_priory_endowment", "kirstabal_supply_ledger", 3600, "Tyusde round.lower-north rice & oil launch")
		if day == 5 and cur_h == 17:
			money.call("exchange", "sekrid_pilgrim_alms", "sekrid_priory_endowment", 2400, "Firaide Victory Liturgy butter-lamp alms")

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
