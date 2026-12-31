extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE FAIRGROUND AT PHĒR (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 68 citizens moving strictly via KMover + KTownWalk at KGamePace speeds (0 catchups!)
##   - Deterministic KSimNames ethnic names (xanadu + visiting dalabites caravaners)
##   - Conserved KMoney double-entry economy ("qud" accounts: pher_customs_chest, horns_pher_till,
##     pher_cacao_guild, pher_dynamo_fund, pher_smuggler_kitty, pher_wager_pot, player_purse)
##   - Live twice-weekly Fair-Day Cycle: T.fairDays = [3, 6] (Vensḍē & Sa'arḍē Great Fair surge!)
##   - Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/pher-fairground.json):
##     Defaults to generic fairgoer mode (flags = {}) unless --role-flag= or in-world trial fires!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://pher_fairground/pf_sim_plan.gd")
const PfWords := preload("res://pher_fairground/pf_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const FAIR_DAYS: Array[int] = [3, 6]   # Canon T.fairDays = [3, 6] (Vensḍē & Sa'arḍē!)
const CURRENCY := "qud"

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 3.0 + 11.0 * 60.0   # Default Vensḍē (Day 3) 11:00 Great Fair morning!
var day: int = 3
var hour: float = 11.0
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live cross-zone fairground state!
var fair_day_override: int = -1   # -1 = follow calendar (day in FAIR_DAYS), 0 = off-day, 1 = forced Fair Day
var dynamo_lamps_on: bool = true
var cacao_press_count: int = 0
var cask_chute_open: bool = false


func is_fair_day() -> bool:
	if fair_day_override >= 0:
		return fair_day_override == 1
	return day in FAIR_DAYS


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic fairgoer default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("pher-fairground")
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
		["pher_customs_chest",  "treasury", 320000],
		["horns_pher_till",     "till",     480000],
		["pher_cacao_guild",    "treasury", 260000],
		["pher_dynamo_fund",    "treasury", 140000],
		["pher_smuggler_kitty", "till",      85000],
		["pher_wager_pot",      "till",     180000],
		["player_purse",        "purse",    150000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "pher"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(22.0)

	# 4. Roster of 68 Citizens matching blueprint §6 & core/quest/roles/pher-fairground.json!
	var roster: Array[Dictionary] = [
		# 3 Named Role-Gate Key Citizens
		{"role": "patron_steward",   "title": "Vice-Regal & Patrons' Pavilion Steward",   "sex": "m", "home": "patron_mid",    "work": "patron_mid",    "cult": "xanadu"},
		{"role": "livestock_factor", "title": "Two Horns Senior Livestock Assay Factor",  "sex": "f", "home": "two_horns_mid", "work": "assay_yard",    "cult": "xanadu"},
		{"role": "fair_ringmaster",  "title": "Grand Exhibition Arena Ringmaster",        "sex": "m", "home": "arena_south",   "work": "arena_mid",     "cult": "xanadu"},
	]
	# 14 Cacao & Dynamo Crew (8 cacao workers + 4 dynamo engineers + 2 lamp tenders)
	var cacao_w := ["cacao_roast", "cacao_press", "cacao_roast", "cacao_press", "cacao_roast", "cacao_press", "cacao_alley", "cacao_press"]
	for ci in 8:
		roster.append({
			"role": "cacao_worker", "title": "Cacao Roaster & Hydraulic Press Hand",
			"sex": "m" if ci % 2 == 0 else "f", "home": cacao_w[ci], "work": cacao_w[ci], "cult": "xanadu",
		})
	for di in 4:
		roster.append({
			"role": "dynamo_engineer", "title": "Oil-Licence Dynamo Engineer",
			"sex": "m" if di != 1 else "f", "home": "dynamo_mid", "work": "dynamo_mid" if di < 3 else "oil_yard", "cult": "xanadu",
		})
	for li in 2:
		roster.append({
			"role": "lamp_tender", "title": "Electric Streetlamp & Globe Tender",
			"sex": "f" if li == 0 else "m", "home": "backstage_mid", "work": "backstage_mid" if li == 0 else "arena_south", "cult": "xanadu",
		})

	# 10 Customs, Two Horns & Fair Watch Staff
	for ti in 2:
		roster.append({
			"role": "twohorns_factor", "title": "Two Horns Waterfront Factor (horns.pher)",
			"sex": "m" if ti == 0 else "f", "home": "two_horns_mid", "work": "two_horns_mid", "cult": "xanadu",
		})
	for ki in 3:
		roster.append({
			"role": "customs_clerk", "title": "Phēr Customs Excise Clerk",
			"sex": "f" if ki == 1 else "m", "home": "customs_mid", "work": "customs_mid" if ki < 2 else "bonded_mid", "cult": "xanadu",
		})
	for wi in 3:
		roster.append({
			"role": "warehouseman", "title": "Fair Warehouse & Cacao Crate Porter",
			"sex": "m", "home": "warehouse_mid", "work": "warehouse_mid" if wi < 2 else "quay_crane", "cult": "xanadu",
		})
	for gi in 2:
		roster.append({
			"role": "fair_watchman", "title": "Fairground Askari Watchman",
			"sex": "m", "home": "customs_w", "work": "arena_south" if gi == 0 else "caravan_gate", "cult": "xanadu",
		})

	# 23 Fair Vendors, Ferrymen, Mountain Caravaners & Smugglers
	var stall_w := ["bazaar_w_s", "bazaar_w_n", "bazaar_e_s", "bazaar_e_n", "bazaar_w_s", "bazaar_e_s", "north_prom_mid", "tavern_mid", "bazaar_w_n"]
	for si in 9:
		roster.append({
			"role": "stallkeeper", "title": "Fairground Bazaar Stallkeeper",
			"sex": "f" if si % 2 == 0 else "m", "home": stall_w[si], "work": stall_w[si], "cult": "xanadu",
		})
	var ferry_w := ["quay_mid", "quay_crane", "dragon_slip", "dragon_slip", "west_wharf", "quay_mid"]
	for fi in 6:
		roster.append({
			"role": "ferryman", "title": "Lake Erehwon Ferryman & Dragon-Boat Oarsman",
			"sex": "m" if fi < 4 else "f", "home": ferry_w[fi], "work": ferry_w[fi], "cult": "xanadu",
		})
	var carav_w := ["caravan_gate", "assay_yard", "wagon_yard", "caravan_gate", "assay_yard", "wagon_yard"]
	for vi in 6:
		roster.append({
			"role": "caravaner", "title": "Thalaba-Dalab Mountain Caravaner",
			"sex": "m" if vi % 3 != 1 else "f", "home": carav_w[vi], "work": carav_w[vi], "cult": "dalabites",
		})
	for smi in 2:
		roster.append({
			"role": "smuggler", "title": "Swīṭ Siṭrīm Reed-Cove Boatman",
			"sex": "m" if smi == 0 else "f", "home": "smuggler_cove", "work": "smuggler_cove" if smi == 0 else "west_wharf", "cult": "xanadu",
		})

	# 18 Fairgoers & Azure Dream Pilgrims
	var fg_w := ["arena_south", "arena_mid", "bazaar_w_s", "bazaar_e_s", "bazaar_w_n", "bazaar_e_n", "tavern_mid", "tavern_mid", "patron_mid", "north_prom_mid", "quay_mid", "caravan_gate"]
	for fgi in 12:
		roster.append({
			"role": "fairgoer", "title": "Phēr North-Shore Fairgoer",
			"sex": "f" if fgi % 2 == 1 else "m", "home": "quay_mid", "work": fg_w[fgi], "cult": "xanadu",
		})
	var az_w := ["azure_terrace", "azure_terrace", "azure_terrace", "azure_terrace", "azure_hall", "azure_hall"]
	for azi in 6:
		roster.append({
			"role": "azure_pilgrim", "title": "Azure Dream Lake Pilgrim",
			"sex": "f" if azi % 2 == 0 else "m", "home": "azure_hall", "work": az_w[azi], "cult": "xanadu",
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "pf_%02d_%s" % [i, role]
		var cult := str(spec.get("cult", "xanadu"))
		var nrec: Dictionary = KSimNames.draw_person(
			"pher_fairground", cid, cult, str(spec["sex"]),
			"noble" if role in ["patron_steward", "fair_ringmaster", "twohorns_factor", "livestock_factor"] else "common",
			{}, 7400 + i, cult
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"pf_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", cult)),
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


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/pher-fairground.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("pf_role", "fairgoer"))
	var line := ""
	if quest_flags != null:
		if role == "patron_steward":
			var dk := quest_flags.resolve_dialogue_key("pher.patron_pavilion_wagers")
			line = PfWords.gated_talk(dk)
		elif role == "livestock_factor":
			var dk := quest_flags.resolve_dialogue_key("pher.two_horns_backstage_tally")
			line = PfWords.gated_talk(dk)
		elif role == "fair_ringmaster":
			var dk := quest_flags.resolve_dialogue_key("pher.ringmaster_exhibition_entry")
			line = PfWords.gated_talk(dk)
	if line == "":
		line = PfWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


## Helper for automated tests & UI to inspect role-gated NPC line directly by gate role.
func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["pf_role"]) == role:
			return str(describe(c)[1])
	return PfWords.talk(role)


## In-world Qualifying Caravan & Arena Trial -> grants event.pher_champion_badge!
func grant_champion_badge() -> void:
	if quest_flags != null:
		quest_flags.grant_event("event.pher_champion_badge")


## Cross-Zone Link #1: Pressing Cacao dispatches a warehouse crate carrier down to Two Horns Warehouse!
func dispatch_cacao_carrier() -> void:
	cacao_press_count += 1
	money.call("exchange", "horns_pher_till", "pher_cacao_guild", 2400, "Fresh hydraulic cacao press batch delivery")
	for c: Dictionary in citizens:
		if str(c["pf_role"]) == "warehouseman":
			_route_citizen(c, "two_horns_mid", "", false)
			break


## Live Two Horns Factor House KMoney Purchase (strict conservation!).
func buy_two_horns_item(item_id: String, price_sub: int) -> bool:
	if money == null:
		return false
	var bal := int(money.call("balance", "player_purse"))
	if bal < price_sub:
		return false
	var discount := 0.85 if (quest_flags != null and quest_flags.can_trigger("pher.two_horns_backstage_tally")) else 1.0
	var cost := int(round(float(price_sub) * discount))
	money.call("exchange", "player_purse", "horns_pher_till", cost, "Two Horns Factor purchase: " + item_id)
	if player_inv != null:
		player_inv.call("add", item_id, 1)
	return true


## Live Fairground Wager (public rail 1000 qud-sub vs Patron Tea-Box 5000 qud-sub!).
func place_fair_wager(high_stakes := false) -> bool:
	if money == null:
		return false
	var stake := 5000 if high_stakes else 1000
	if int(money.call("balance", "player_purse")) < stake:
		return false
	money.call("exchange", "player_purse", "pher_wager_pot", stake, "High-stakes Patron Tea-Box wager" if high_stakes else "Public fair-rail exhibition wager")
	return true


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["pf_role"])
	var idx := int(c["i"])
	var fair := is_fair_day()

	# Sa'arḍē (6) 22:00-23:45: Midnight Smuggler Cask-Chute Run!
	if d == 6 and h >= 22.0 and h <= 23.8:
		if role == "smuggler":
			return {"node": "smuggler_cove" if idx % 2 == 0 else "sluice_mid", "seat": ""}
		if role == "fair_watchman":
			return {"node": "arena_south", "seat": ""}

	# Quiet night hours (21:45..06:00) outside Sa'arḍē night market & smuggler run
	if h >= 21.75 or h < 6.0:
		return {"node": str(c["home"]), "seat": ""}

	# GREAT FAIR DAYS (Vensḍē Day 3 & Sa'arḍē Day 6, 07:00-21:30): Peak Exhibition, Bleachers, Patrons' Tea-Box & Roast-Pit Tavern!
	if fair and h >= 7.0 and h <= 21.5:
		if role == "fairgoer":
			# 8 fairgoers pack BOTH West & East Exhibition Bleachers (4+4), 4 enjoy Roast-Pit Tavern trestles!
			var fg_i := idx - 50
			if fg_i >= 0 and fg_i < 4:
				return {"node": "arena_w", "seat": "bleach_w%d" % (fg_i + 1)}
			if fg_i >= 4 and fg_i < 8:
				return {"node": "arena_e", "seat": "bleach_e%d" % (fg_i - 3)}
			if fg_i >= 8 and fg_i < 12:
				return {"node": "tavern_mid", "seat": "tavern_%d" % (fg_i - 7)}
		if role == "patron_steward":
			return {"node": "patron_mid", "seat": ""}
		if role == "twohorns_factor":
			if idx == 17:
				return {"node": "two_horns_mid", "seat": ""}
			return {"node": "patron_mid", "seat": "patron_1"}
		if role == "customs_clerk":
			if idx == 19:
				return {"node": "patron_mid", "seat": "patron_2"}
			return {"node": "customs_mid", "seat": ""}
		if role == "stallkeeper":
			if idx == 27:
				return {"node": "patron_mid", "seat": "patron_3"}
			if idx == 33:
				return {"node": "arena_mid", "seat": ""}
		if role == "ferryman":
			if idx == 41:
				return {"node": "patron_mid", "seat": "patron_4"}
			if idx in [37, 39]:
				return {"node": "customs_mid", "seat": ""}
		if role == "caravaner":
			if idx == 43:
				return {"node": "customs_mid", "seat": ""}
			if idx in [44, 45]:
				return {"node": "arena_mid", "seat": ""}
		if role == "fair_watchman" and idx == 25:
			return {"node": "arena_mid", "seat": ""}
		if role == "warehouseman" and idx == 24:
			return {"node": "two_horns_mid", "seat": ""}
		if role == "azure_pilgrim":
			var az_i := idx - 62
			if az_i >= 0 and az_i < 4:
				return {"node": "azure_terrace", "seat": "azure_%d" % (az_i + 1)}
			return {"node": "azure_hall", "seat": ""}

	# Manḍē (1) 07:30-12:00: Erehwon Salt/Iron Ferry Unloading!
	if d == 1 and h >= 7.5 and h < 12.0:
		if role in ["ferryman", "warehouseman"]:
			return {"node": "quay_crane" if idx % 2 == 0 else "quay_mid", "seat": ""}
		if role == "customs_clerk":
			return {"node": "customs_mid", "seat": ""}

	# Ṭyūsḍē (2) 08:00-17:00: Cacao Roasting Peak + Thalaba/Dalab Mountain Caravan Arrival!
	if d == 2 and h >= 8.0 and h < 17.0:
		if role == "caravaner":
			return {"node": "caravan_gate" if idx % 2 == 0 else "assay_yard", "seat": ""}
		if role == "cacao_worker":
			return {"node": "cacao_roast" if idx % 2 == 0 else "cacao_press", "seat": ""}

	# Tarsḍē (4) 09:00-16:00: Dragon-Boat Rehearsal (09:00-11:30) + Bonded Vault Audit (14:00-16:00)!
	if d == 4 and h >= 9.0 and h < 11.5 and role == "ferryman":
		return {"node": "dragon_slip", "seat": ""}
	if d == 4 and h >= 14.0 and h < 16.0 and role == "customs_clerk":
		return {"node": "bonded_mid", "seat": ""}

	# Firaiḍē (5) 06:30-09:00: Azure Dream Pilgrims' Dawn Lake-Chant (4/4 seated!)
	if d == 5 and h >= 6.5 and h < 9.5 and role == "azure_pilgrim":
		var az_i2 := idx - 62
		if az_i2 >= 0 and az_i2 < 4:
			return {"node": "azure_terrace", "seat": "azure_%d" % (az_i2 + 1)}

	# Daytime steady-state seating on non-fair days so tavern & cloister remain alive
	if h >= 9.0 and h < 18.0:
		if role == "azure_pilgrim":
			var az_i3 := idx - 62
			if az_i3 >= 0 and az_i3 < 4:
				return {"node": "azure_terrace", "seat": "azure_%d" % (az_i3 + 1)}
		if role == "fairgoer":
			var fg_i2 := idx - 50
			if fg_i2 >= 8 and fg_i2 < 12:
				return {"node": "tavern_mid", "seat": "tavern_%d" % (fg_i2 - 7)}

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
			"patron_mid":     dst_yaw = PI
			"arena_mid":      dst_yaw = 0.0
			"quay_mid":       dst_yaw = 0.0
			"cacao_press":    dst_yaw = PI * 0.5
			"dynamo_mid":     dst_yaw = -PI * 0.5
			"caravan_gate":   dst_yaw = 0.0
			"assay_yard":     dst_yaw = PI * 0.5
			"azure_terrace":  dst_yaw = 0.0
			"bonded_mid":     dst_yaw = 0.0
			"smuggler_cove":  dst_yaw = -PI * 0.5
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
			var t := _assign_target(c, day, hour)
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 10:
			money.call("exchange", "horns_pher_till", "pher_customs_chest", 4200, "Mande Erehwon ferry harbour tariff")
		if day == 2 and cur_h == 14:
			money.call("exchange", "horns_pher_till", "pher_cacao_guild", 6800, "Tyusde hydraulic cacao cake batch settlement")
		if day == 3 and cur_h == 18:
			money.call("exchange", "pher_customs_chest", "pher_dynamo_fund", 3500, "Vensde Fair Day 15% Oil-Licence lamp fuel")
		if day == 6 and cur_h == 20:
			money.call("exchange", "pher_wager_pot", "horns_pher_till", 5000, "Sa'arde Great Fair arena purse clearing")
		if day == 6 and cur_h == 23:
			money.call("exchange", "pher_smuggler_kitty", "horns_pher_till", 1600, "Unmanifested reed-cove skiff barter")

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
	var tag := " · GREAT FAIR" if is_fair_day() else ""
	return "%s %02d:%02d%s" % [day_name(), hh, mm, tag]
