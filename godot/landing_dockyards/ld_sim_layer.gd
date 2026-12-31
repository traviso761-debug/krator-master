extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE LANDING DOCKYARDS & QUAY (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 64 harbor citizens moving strictly via KMover + KTownWalk at KGamePace speeds (0 catchups!)
##   - Deterministic KSimNames ethnic names (xanadu)
##   - Conserved KMoney double-entry economy ("qud" accounts: landing_customs_chest,
##     landing_shipyard_till, landing_serai_till, gihon_escrow_vault, player_purse)
##     + live KTrade Harbour Board shop (landing_harbour_board)
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/landing-dockyards.json):
##     Defaults to generic stranger mode (flags = {}) unless --role-flag= or in-world event fires!
##   - Full 7-day harbour choreography (Sande-Sa'arde), including Mande Timbar Timber Unload,
##     Tyusde Drydock Caulking, Vensde Portage Convoy, Tarsde Gihon Bullion Arrival under
##     hired_musketeer escort, Firaide Alph/Oil Barge Day, and Sa'arde Armed Coin-Convoy Muster
##     + Twilight Lighthouse Beacon & Boatmen's Taproom evening gathering!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://landing_dockyards/ld_sim_plan.gd")
const LdWords := preload("res://landing_dockyards/ld_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var harbour_shop: Dictionary = {}
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 4.0 + 10.5 * 60.0   # Default Tarsde 10:30 (Gihon Bullion Barge Arrival!)
var day: int = 4
var hour: float = 10.5
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live cross-zone interactive harbour states
var crane_active := false
var beacon_lit := true
var drydock_drained := false
var signal_mode := 0   # 0 = Clear Berth (Teal), 1 = Bullion Escort (Saffron), 2 = Monsoon Surge (Crimson)


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("landing-dockyards")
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
		["landing_customs_chest",  "treasury", 320000],
		["landing_warehouse_till", "till",      85000],
		["landing_shipyard_till",  "till",     145000],
		["landing_serai_till",     "till",     110000],
		["gihon_escrow_vault",     "treasury", 880000],
		["player_purse",           "purse",    150000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "landing"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	# 4. Initialize live KTrade Harbour Board shop in Zone IV Bonded Warehouse!
	harbour_shop = {
		"id": "landing_harbour_board",
		"name": "The Landing Bonded Warehouse & Harbour Board Counter",
		"keeper": "Harbour Board Tally-Factor",
		"till": "landing_warehouse_till",
		"currency": CURRENCY,
		"stock": {
			"ld_timbar_timber": 18.0,
			"ld_pine_pitch": 24.0,
			"ld_hemp_hawser": 30.0,
			"ld_qiblai_lamp_oil": 22.0,
			"ld_rift_salt": 40.0,
			"ld_saffron_tin": 12.0,
			"ld_wibhar_silk": 10.0,
		},
		"prices": {
			"ld_timbar_timber": 640,
			"ld_pine_pitch": 420,
			"ld_hemp_hawser": 360,
			"ld_qiblai_lamp_oil": 480,
			"ld_rift_salt": 280,
			"ld_saffron_tin": 950,
			"ld_wibhar_silk": 1350,
		},
		"buys": {
			"ld_timbar_timber": 480,
			"ld_pine_pitch": 310,
			"ld_hemp_hawser": 260,
			"ld_qiblai_lamp_oil": 360,
			"ld_rift_salt": 210,
			"ld_saffron_tin": 760,
			"ld_wibhar_silk": 1080,
			"ld_oakum_plug": 140,
		},
		"room": {
			"ld_timbar_timber": 40.0,
			"ld_pine_pitch": 40.0,
			"ld_hemp_hawser": 40.0,
			"ld_qiblai_lamp_oil": 40.0,
			"ld_rift_salt": 60.0,
			"ld_saffron_tin": 30.0,
			"ld_wibhar_silk": 30.0,
			"ld_oakum_plug": 40.0,
		},
	}
	KTrade.open_shop(money, harbour_shop)

	player_inv = KInventory.new(28.0)

	# 5. Roster of 64 Harbor Citizens matching blueprint §6 exact composition:
	#    16 Shipwrights/Caulkers/Sailmakers + 16 Stevedores/Pilots/Keepers +
	#    14 Customs/Askari/Hired Musketeers + 18 Portage Teamsters/Two Horns/Traders = 64!
	var roster: Array[Dictionary] = []

	# 16 Shipwrights, Caulkers & Sailmakers (1 master_shipwright + 7 shipwrights + 4 caulkers + 4 sailmakers)
	roster.append({"role": "master_shipwright", "title": "Master Shipwright of The Landing", "sex": "m", "home": "sw_slipway", "work": "dd_basin_s"})
	var sw_works := ["dd_basin_w", "dd_basin_e", "sw_slipway", "sw_east", "dd_basin_w", "sw_slipway", "dd_east_rim"]
	for i in 7:
		roster.append({
			"role": "shipwright", "title": "Timbar Hull Shipwright & Sawyer",
			"sex": "m" if i % 3 != 1 else "f",
			"home": "sw_slipway" if i < 4 else "sw_east", "work": sw_works[i],
		})
	var caulk_works := ["sw_caulk", "dd_basin_e", "dd_basin_w", "dd_west_rim"]
	for i in 4:
		roster.append({
			"role": "caulker", "title": "Pitch Caulker & Steam-Tender",
			"sex": "m" if i % 2 == 0 else "f",
			"home": "sw_caulk", "work": caulk_works[i],
		})
	var sail_works := ["sail_floor", "sail_floor", "rope_walk_w", "rope_walk_e"]
	for i in 4:
		roster.append({
			"role": "sailmaker", "title": "Sailmaker & Rope-Walk Spinner",
			"sex": "f" if i % 2 == 0 else "m",
			"home": "sail_floor", "work": sail_works[i],
		})

	# 16 Stevedores, Barge Pilots, Lower-Quay Boatman & Lighthouse Keepers (10 stevedores + 3 pilots + 1 lower_quay_boatman + 2 keepers)
	var stev_works := ["pier_crane", "pier_crane", "pier_root", "wh_apron", "wh_apron", "wh_timber", "wh_trade", "oil_yard", "pier_berth", "wh_timber"]
	for i in 10:
		roster.append({
			"role": "stevedore", "title": "Quay Stevedore & Crane Hand",
			"sex": "m" if i % 4 != 2 else "f",
			"home": "wh_timber" if i < 5 else "serai_stables", "work": stev_works[i],
		})
	for i in 3:
		roster.append({
			"role": "barge_pilot", "title": "Lake Qiblai Barge Pilot",
			"sex": "m" if i != 1 else "f",
			"home": "taproom_mid", "work": "pier_berth" if i == 0 else ("pier_root" if i == 1 else "chart_room"),
		})
	roster.append({"role": "lower_quay_boatman", "title": "Lower-Quay Boatman", "sex": "m", "home": "under_pier_w", "work": "contra_bot"})
	roster.append({"role": "lighthouse_keeper", "title": "South Pierhead Lighthouse Keeper", "sex": "m", "home": "light_base", "work": "light_belfry"})
	roster.append({"role": "lighthouse_keeper", "title": "Sluice & Beacon Oil-Keeper", "sex": "f", "home": "light_base", "work": "sluice_vault"})

	# 14 Customs, Escrow & Armed Convoy Guard (1 harbormaster + 3 customs clerks + 6 askari + 4 hired_musketeer)
	roster.append({"role": "harbormaster", "title": "Harbormaster of The Landing", "sex": "m", "home": "customs_hall", "work": "customs_desk"})
	var ck_works := ["customs_hall", "wh_trade", "chart_room"]
	for i in 3:
		roster.append({
			"role": "customs_clerk", "title": "Harbour Customs & Assay Clerk",
			"sex": "f" if i % 2 == 0 else "m",
			"home": "customs_hall", "work": ck_works[i],
		})
	var ask_works := ["pier_root", "customs_ver", "customs_hall", "wh_apron", "serai_arc", "wagon_corral"]
	for i in 6:
		roster.append({
			"role": "askari", "title": "Sultanate Harbour Askari",
			"sex": "m",
			"home": "customs_ver" if i < 3 else "serai_arc", "work": ask_works[i],
		})
	var musk_works := ["pier_crane", "escrow_vault", "escrow_vault", "customs_hall"]
	for i in 4:
		roster.append({
			"role": "hired_musketeer", "title": "Hired Northern Convoy Musketeer",
			"sex": "m",
			"home": "escrow_vault", "work": musk_works[i],
		})

	# 18 Portage Teamsters & Visiting Merchants (10 teamsters + 4 Two Horns factors + 4 visiting traders)
	var team_works := ["wagon_corral", "wagon_corral", "wagon_corral", "serai_court", "serai_court", "serai_stables", "serai_stables", "taproom_mid", "oil_yard", "serai_arc"]
	for i in 10:
		roster.append({
			"role": "teamster", "title": "Rift Portage Ox-Wagon Teamster",
			"sex": "m" if i % 3 != 2 else "f",
			"home": "serai_stables" if i < 5 else "wagon_corral", "work": team_works[i],
		})
	var th_works := ["customs_hall", "wh_trade", "serai_court", "pier_crane"]
	for i in 4:
		roster.append({
			"role": "twohorns_factor", "title": "Two Horns Caravan Factor",
			"sex": "f" if i % 2 == 1 else "m",
			"home": "serai_court", "work": th_works[i],
		})
	var tr_works := ["wh_apron", "serai_arc", "taproom_mid", "customs_ver"]
	for i in 4:
		roster.append({
			"role": "visiting_trader", "title": "Timbar & Alph Lake Trader",
			"sex": "f" if i % 2 == 0 else "m",
			"home": "taproom_mid", "work": tr_works[i],
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "ld_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"landing_dockyards", cid, "xanadu", str(spec["sex"]),
			"noble" if role in ["harbormaster", "twohorns_factor"] else "common",
			{}, 7400 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"ld_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", "xanadu")),
			"sex": str(spec["sex"]),
			"home": str(spec["home"]),
			"work": str(spec["work"]),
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


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/landing-dockyards.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Dockhand"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("ld_role", "stevedore"))
	var line := ""
	if quest_flags != null:
		if role == "harbormaster":
			var dk := quest_flags.resolve_dialogue_key("landing.harbormaster_sealed_manifest")
			line = LdWords.gated_talk(dk)
		elif role == "master_shipwright":
			var dk := quest_flags.resolve_dialogue_key("landing.shipwright_keel_council")
			line = LdWords.gated_talk(dk)
		elif role == "lower_quay_boatman":
			var dk := quest_flags.resolve_dialogue_key("landing.contraband_quay_whisper")
			line = LdWords.gated_talk(dk)
	if line == "":
		line = LdWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


## Helper for automated tests & UI to inspect role-gated NPC line directly by gate role.
func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["ld_role"]) == role:
			return str(describe(c)[1])
	return LdWords.talk(role)


## Cross-Zone Link #3: Pumping the Graving Drydock grants event.landing_drydock_assist!
func set_drydock_drained(drained: bool) -> void:
	drydock_drained = drained
	if drained and quest_flags != null:
		quest_flags.grant_event("event.landing_drydock_assist")


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["ld_role"])
	var idx := int(c["i"])

	# Evening Boatmen's Taproom & Twilight Lighthouse Beacon Lighting (18:30-22:30, every day, peak Sa'arde!)
	if h >= 18.5 and h <= 22.5:
		if role == "lighthouse_keeper":
			return {"node": "light_belfry", "seat": ""}
		if role == "lower_quay_boatman":
			return {"node": "contra_bot", "seat": ""}
		if role == "barge_pilot":
			var ts := "tap_%d" % (1 + (idx % 3))
			return {"node": "taproom_mid", "seat": ts}
		if role == "visiting_trader" and idx % 4 < 3:
			var ts2 := "tap_%d" % (4 + (idx % 3))
			return {"node": "taproom_mid", "seat": ts2}
		if role in ["askari", "hired_musketeer"]:
			return {"node": str(c["work"]), "seat": ""}

	# Night watch / rest hours (22:30..06:00)
	if h >= 22.5 or h < 6.0:
		if role == "lighthouse_keeper":
			return {"node": "light_belfry" if idx % 2 == 0 else "light_base", "seat": ""}
		if role in ["askari", "hired_musketeer"]:
			return {"node": str(c["work"]), "seat": ""}
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 07:30-13:00: Timbar Timber Barge Unloading (crane -> warehouse timber aisle -> sawpit!)
	if d == 1 and h >= 7.5 and h < 13.0:
		if role == "stevedore":
			var nodes := ["pier_crane", "wh_apron", "wh_timber", "sw_east"]
			return {"node": nodes[idx % nodes.size()], "seat": ""}
		if role == "shipwright" and idx % 2 == 0:
			return {"node": "sw_east", "seat": ""}

	# Ṭyūsḍē (2) 08:00-16:00: Drydock Caulking & Steam-Bending Day!
	if d == 2 and h >= 8.0 and h < 16.0:
		if role == "master_shipwright":
			return {"node": "sw_caulk", "seat": ""}
		if role == "shipwright":
			var dnodes := ["dd_basin_w", "dd_basin_e", "sw_slipway", "dd_basin_s", "sw_caulk", "dd_basin_w", "dd_basin_e"]
			return {"node": dnodes[idx % dnodes.size()], "seat": ""}
		if role == "caulker":
			return {"node": "dd_basin_e" if idx % 2 == 0 else "sw_caulk", "seat": ""}

	# Vensḍē (3) 07:00-12:00: Great Portage Convoy Departure (ox-wagons loading at East Serai & Corral!)
	if d == 3 and h >= 7.0 and h < 12.0:
		if role == "teamster":
			return {"node": "wagon_corral" if idx % 2 == 0 else "serai_court", "seat": ""}
		if role == "twohorns_factor":
			return {"node": "wagon_corral" if idx % 2 == 0 else "serai_court", "seat": ""}

	# Tarsḍē (4) 09:30-15:30: GIHON BULLION & OPAL BARGE ARRIVAL (crane hoists coffers under hired_musketeer guard!)
	if d == 4 and h >= 9.5 and h < 15.5:
		if role == "hired_musketeer":
			return {"node": "pier_crane" if idx % 2 == 0 else "escrow_vault", "seat": ""}
		if role == "stevedore" and idx % 2 == 0:
			return {"node": "pier_crane", "seat": ""}
		if role == "harbormaster":
			return {"node": "customs_desk", "seat": ""}
		if role == "twohorns_factor" and idx % 2 == 0:
			return {"node": "customs_hall", "seat": ""}

	# Firaiḍē (5) 08:00-14:00: Alph Hamlets & Qiblai Oil-Licence Barge Day!
	if d == 5 and h >= 8.0 and h < 14.0:
		if role == "stevedore" and idx % 2 == 1:
			return {"node": "oil_yard", "seat": ""}
		if role == "visiting_trader":
			return {"node": "wh_trade" if idx % 2 == 0 else "wh_apron", "seat": ""}

	# Sa'arḍē (6) 08:30-11:30: treasury.gihon ARMED COIN-CONVOY MUSTER (musketeers + teamsters at Serai & Corral!)
	if d == 6 and h >= 8.5 and h < 11.5:
		if role == "hired_musketeer":
			return {"node": "serai_court" if idx % 2 == 0 else "wagon_corral", "seat": ""}
		if role == "teamster" and idx % 2 == 0:
			return {"node": "wagon_corral", "seat": ""}
		if role == "askari" and idx % 2 == 0:
			return {"node": "serai_court", "seat": ""}

	# Sanḍē (0) 09:00-15:00: Quiet rope-walk & sail patching in upper loft + relaxed verandah / taproom seating
	if d == 0 and h >= 9.0 and h < 15.0:
		if role == "sailmaker":
			var ss := "sail_%d" % (1 + (idx % 3))
			return {"node": "sail_floor", "seat": ss}
		if role == "barge_pilot":
			var vs := "ver_%d" % (1 + (idx % 4))
			return {"node": "customs_ver", "seat": vs}

	# Daytime live taproom & verandah seating so vignettes always look lived-in!
	if h >= 10.0 and h < 17.5:
		if role == "visiting_trader" and idx % 2 == 0:
			var ts3 := "tap_%d" % (1 + (idx % 4))
			return {"node": "taproom_mid", "seat": ts3}
		if role == "sailmaker" and idx % 2 == 0:
			var ss2 := "sail_%d" % (1 + (idx % 3))
			return {"node": "sail_floor", "seat": ss2}

	return {"node": str(c["work"]), "seat": ""}


func _route_citizen(c: Dictionary, target_node: String, seat_id: String, instant: bool, slot_rank := -1) -> void:
	var idx := int(c["i"])
	c["seat_id"] = seat_id
	var dst_pos: Vector3
	var dst_yaw := float(c.get("yaw", 0.0))
	if seat_id != "" and SimPlan.SEATS.has(seat_id):
		var sd: Dictionary = SimPlan.SEATS[seat_id]
		dst_pos = sd["at"] as Vector3
		dst_yaw = float(sd["yaw"])
	else:
		dst_pos = _slot_pos(target_node, slot_rank if slot_rank >= 0 else idx)
		match target_node:
			"pier_crane":     dst_yaw = PI
			"dd_basin_w":     dst_yaw = PI * 0.5
			"dd_basin_e":     dst_yaw = -PI * 0.5
			"customs_desk":   dst_yaw = PI
			"contra_bot":     dst_yaw = PI
			"light_belfry":   dst_yaw = -PI * 0.5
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
	var node_counts := {}
	for c: Dictionary in citizens:
		var t := _assign_target(c, day, hour)
		var tn := str(t["node"])
		var ts := str(t["seat"])
		var rk := -1
		if ts == "":
			rk = int(node_counts.get(tn, 0))
			node_counts[tn] = rk + 1
		_route_citizen(c, tn, ts, true, rk)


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
			var t := _assign_target(c, day, hour)
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		# Live conserved KMoney harbour transfers (0 residuals!)
		if day == 1 and cur_h == 11:
			money.call("exchange", "landing_customs_chest", "landing_shipyard_till", 4200, "Mande Timbar timber barge discharge")
		if day == 3 and cur_h == 10:
			money.call("exchange", "landing_serai_till", "landing_customs_chest", 3600, "Vensde Rift portage wagon toll")
		if day == 4 and cur_h == 12:
			money.call("exchange", "gihon_escrow_vault", "landing_customs_chest", 6500, "Tarsde Gihon bullion wharfage & assay fee")
		if day == 6 and cur_h == 10:
			money.call("exchange", "gihon_escrow_vault", "landing_serai_till", 5200, "Sa'arde armed coin-convoy escort & ox-hire")

	# Advance every citizen strictly at KGamePace / KMover speed (0 catchups!)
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
