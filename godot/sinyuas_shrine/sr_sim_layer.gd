extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE SINYUAS-RILZ MOVING REED SHRINE (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 58 citizens moving strictly via KMover + KTownWalk at KGamePace speeds (0 catchups!)
##   - Dynamic 4-berth Moving Reed Shrine schedule (Sanḍē–Manḍē Berth A, Ṭyūsḍē–Vensḍē Berth B,
##     Tarsḍē–Firaiḍē Berth C, Sa'arḍē Dusk & Night Vigil Berth D, smooth 30-min voyages across
##     the central lagoon with live gangplank bridge edge re-linking at every berth!)
##   - Deterministic KSimNames ethnic names (xanadu)
##   - Conserved KMoney double-entry economy (6 accounts: sinyuas_sect_alms, sinyuas_mat_guild,
##     sinyuas_lotus_coop, azure_dream_purchase_fund, pleasure_dome_buyer_chest, player_purse)
##   - Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/sinyuas-rilz-reed-shrine.json):
##     Defaults to generic stranger mode (flags = {}); riding all 4 berths A/B/C/D in-world grants
##     `event.sinyuas_berth_witness` (unlocks `sinyuas.sect_inner_liturgy`), and adding trusted
##     sect standing (`standing.sinyuas_sect_trusted`, faction `sinyuas_drift_sect >= 1.0`) unlocks
##     `sinyuas.shrine_helm_stewardship` (`requires_all`)!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const SimPlan := preload("res://sinyuas_shrine/sr_sim_plan.gd")
const SrWords := preload("res://sinyuas_shrine/sr_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"
const SAIL_DUR_MIN := 30.0   # 30 sim-min smooth glide between berths (< 1.2 m/min -> 0 KMover catchups!)

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 1.0 + 10.0 * 60.0   # Manḍē 10:00 (Berth A Mat-Tithe Day!)
var day: int = 1
var hour: float = 10.0
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live Moving Reed Shrine vessel navigation state!
var berth_id := "A"
var vessel_xf: Transform3D = Transform3D.IDENTITY
var vessel_sailing := false
var sail_from := "A"
var sail_to := "A"
var sail_t := 0.0
var voyages_completed: int = 0
var berths_witnessed := {}    # "A"/"B"/"C"/"D" -> true when ridden in-world!
var sect_standing := 0.0

## Cross-zone physical linkage states!
var weir_open := false        # Link #2: Qorī Rill-Mouth Timber Weir Sluice
var blind_open := false       # Link #3: Blue-Lotus Woven-Reed Channel Blind
var wave_clutch := true       # Continuous Song (true) vs Silent Drift (false)
var vigil_lit := false        # Berth D floating candle-lotus raft ring
var reed_lashed := false      # Under-deck buoyancy repair stewardship


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("sinyuas-rilz-reed-shrine")
	if apply_cli:
		quest_flags.apply_cli_args(OS.get_cmdline_user_args())

	berth_id = scheduled_berth_for(day, hour)
	vessel_xf = SrPlan.berth_transform(berth_id)
	walk_m_min = KMover.m_min("walk")
	rebuild_walk_graph(berth_id, true)

	# 2. Initialize KMoney conserved accounts (6 accounts matching blueprint §6!)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["sinyuas_sect_alms",         "treasury",  84000],
		["sinyuas_mat_guild",         "till",     112000],
		["sinyuas_lotus_coop",        "till",      96000],
		["azure_dream_purchase_fund", "treasury",  72000],
		["pleasure_dome_buyer_chest", "treasury", 320000],
		["player_purse",              "purse",    110000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "lotus"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 3. Roster of 58 Citizens matching blueprint §6 exact composition:
	#    14 Drift-Rill Keepers + 8 Azure Dream Fishermonks + 4 Pleasure-Dome Party + 32 Townsfolk/Weavers/Growers/Fishers
	var roster: Array[Dictionary] = [
		# 14 Drift-Rill Sect Keepers (vessel-native crew!)
		{"role": "head_keeper", "title": "Head Keeper of the Drift", "sex": "f", "home": "v_tea", "work": "v_sanctum", "crew": true},
	]
	var warden_works := ["v_helm", "v_helm", "v_gallery", "v_porch"]
	for wi in 4:
		roster.append({
			"role": "pole_warden", "title": "Pole-Warden & Rudder Keeper",
			"sex": "m" if wi != 2 else "f", "home": "v_tea", "work": warden_works[wi], "crew": true,
		})
	var nov_works := ["v_nave_w", "v_nave_e", "v_hold_mid", "v_loft", "v_aisle"]
	for ni in 5:
		roster.append({
			"role": "reed_novice", "title": "Reed-Rebuilder & Chanting Novice",
			"sex": "f" if ni % 2 == 0 else "m", "home": "v_tea" if ni < 3 else "v_aisle", "work": nov_works[ni], "crew": true,
		})
	var lan_works := ["punt_dock", "berth_a_mid", "v_porch", "berth_d_mid"]
	for li in 4:
		roster.append({
			"role": "lantern_boatman", "title": "Night-Lantern & Punt Boatman",
			"sex": "m" if li < 3 else "f", "home": "punt_dock" if li < 2 else "v_porch", "work": lan_works[li], "crew": li == 2,
		})

	# 8 Visiting Azure Dream Fishermonks (from Grēṭ-Āil!)
	var az_works := ["tea_hut_mid", "tea_hut_mid", "hermit_hearth", "hermit_hearth", "skiff_mid", "skiff_mid", "berth_b_mid", "hermit_walk"]
	for ai in 8:
		roster.append({
			"role": "azure_monk", "title": "Visiting Azure Dream Fishermonk",
			"sex": "m" if ai % 2 == 0 else "f", "home": "skiff_mid" if ai < 4 else "hermit_hearth", "work": az_works[ai], "crew": false,
		})

	# 4 Pleasure-Dome Purchasing Party
	roster.append({"role": "palace_steward", "title": "Pleasure-Dome Purchasing Steward", "sex": "m", "home": "scales_mid", "work": "scales_mid", "crew": false})
	roster.append({"role": "palace_clerk",   "title": "Pleasure-Dome Tally Clerk",        "sex": "f", "home": "scales_mid", "work": "scales_mid", "crew": false})
	roster.append({"role": "palace_guard",   "title": "Pleasure-Dome Askari Escort",      "sex": "m", "home": "scales_mid", "work": "berth_b_mid", "crew": false})
	roster.append({"role": "palace_guard",   "title": "Pleasure-Dome Askari Escort",      "sex": "m", "home": "scales_mid", "work": "scales_mid", "crew": false})

	# 32 Sinyuas-Rilz Townsfolk, Mat-Weavers, Lotus Growers, Fishers, Grammarians & Traders
	var weaver_works := ["loom_mid", "loom_mid", "loom_mid", "loom_w", "loom_w", "dye_mid", "dye_mid", "dye_mid", "curing_loft", "curing_loft", "west_walk_m", "berth_a_mid"]
	for mwi in 12:
		roster.append({
			"role": "mat_weaver", "title": "Reed-Mat Weaver & Lantern Dipper",
			"sex": "f" if mwi % 2 == 0 else "m", "home": "loom_mid" if mwi < 6 else "dye_mid", "work": weaver_works[mwi], "crew": false,
		})
	var lotus_works := ["lotus_dike", "lotus_dike", "lotus_dike", "lotus_dike", "berth_b_mid", "berth_b_mid", "west_walk_n", "knoll_w", "lotus_dike", "berth_b_mid"]
	for lgi in 10:
		roster.append({
			"role": "lotus_grower", "title": "Walled-Pond Blue-Lotus Grower",
			"sex": "f" if lgi % 2 == 1 else "m", "home": "lotus_dike", "work": lotus_works[lgi], "crew": false,
		})
	var fish_works := ["punt_dock", "berth_c_mid", "weir_mid", "se_bridge", "east_walk_m", "berth_d_e"]
	for fi in 6:
		roster.append({
			"role": "lake_fisher", "title": "Lake Erehwon Dugout Fisher",
			"sex": "m" if fi != 4 else "f", "home": "punt_dock" if fi < 3 else "berth_c_mid", "work": fish_works[fi], "crew": false,
		})
	roster.append({"role": "grammarian_obs", "title": "Orthodox Temple Grammarian Observer", "sex": "m", "home": "knoll_mid", "work": "berth_a_mid", "crew": false})
	roster.append({"role": "grammarian_obs", "title": "Orthodox Temple Grammarian Observer", "sex": "f", "home": "knoll_e",   "work": "v_nave_s",    "crew": false})
	roster.append({"role": "west_trader",    "title": "Western Round-Boat Factor",           "sex": "m", "home": "berth_a_e", "work": "berth_a_mid", "crew": false})
	roster.append({"role": "west_trader",    "title": "Western Round-Boat Factor",           "sex": "f", "home": "knoll_e",   "work": "weir_mid",    "crew": false})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cid := "sr_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"sinyuas_rilz", cid, "xanadu", str(spec["sex"]),
			"noble" if role in ["palace_steward", "head_keeper", "grammarian_obs"] else "common",
			{}, 7100 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var is_v := _is_vessel_node(start_node)
		var lpos := _slot_local_pos(start_node, i)
		var wpos := (vessel_xf * lpos) if is_v else lpos
		var rec := {
			"i": i,
			"id": cid,
			"sr_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", "xanadu")),
			"sex": str(spec["sex"]),
			"home": str(spec["home"]),
			"work": str(spec["work"]),
			"crew": bool(spec.get("crew", false)),
			"node": start_node,
			"on_vessel": is_v,
			"local_pos": lpos,
			"pos": wpos,
			"mv_at": wpos,
			"path": PackedVector3Array(),
			"path_i": 0,
			"moving": false,
			"yaw": 0.0,
			"seat_id": "",
			"seated": false,
		}
		KMover.warp(rec, "setup")
		var r: Dictionary = KMover.follow(rec, wpos, clock_min, walk_m_min, mover_book)
		rec["pos"] = r["pos"]
		rec["mv_at"] = r["pos"]
		citizens.append(rec)
		_by_id[cid] = rec

	jump_to(day, hour)


func get_player_inv() -> RefCounted:
	return player_inv


static func _is_vessel_node(nk: String) -> bool:
	return nk.begins_with("v_")


func _h(i: int, salt: int) -> float:
	var x := int((i * 1103515245 + salt * 12345) & 0x7fffffff)
	return float(x % 10000) / 10000.0


func _slot_local_pos(node: String, idx: int) -> Vector3:
	if _is_vessel_node(node):
		var vslots: Array = SimPlan.VESSEL_SLOTS.get(node, [])
		if not vslots.is_empty():
			return vslots[idx % vslots.size()] as Vector3
		return SimPlan.VESSEL_WAYPOINTS.get(node, Vector3(0, SrPlan.DECK_Y, 0)) as Vector3
	var sslots: Array = SimPlan.SHORE_SLOTS.get(node, [])
	if not sslots.is_empty():
		return sslots[idx % sslots.size()] as Vector3
	return SimPlan.SHORE_WAYPOINTS.get(node, Vector3.ZERO) as Vector3


func _slot_world_pos(node: String, idx: int) -> Vector3:
	var lp := _slot_local_pos(node, idx)
	return (vessel_xf * lp) if _is_vessel_node(node) else lp


func _cit(id: String) -> Dictionary:
	return _by_id.get(id, {})


## Scheduled 7-Day Moving Reed Shrine Berth Calendar (matching blueprint §6!):
##   Sanḍē (0): D->A @ 07:30, Berth A rest of day
##   Manḍē (1): Berth A (Town Ghat Mat-Tithe & Reed Re-Lashing Day)
##   Ṭyūsḍē (2): A->B @ 08:30, Berth B (Blue-Lotus Bloom Harvest & Price Dispute!)
##   Vensḍē (3): Berth B (Rhizome Blessing & Doctrinal Disputation)
##   Tarsḍē (4): B->C @ 09:00, Berth C (High-Water Wave-Wheel Choir!)
##   Firaiḍē (5): Berth C (Channel-Buoy Inspection & Round-Boat Market)
##   Sa'arḍē (6): C->D @ 16:30, Berth D (Nocturnal Floating Candle-Lotus Vigil!)
static func scheduled_berth_for(d: int, h: float) -> String:
	match posmod(d, 7):
		0: return "D" if h < 7.5 else "A"
		1: return "A"
		2: return "A" if h < 8.5 else "B"
		3: return "B"
		4: return "B" if h < 9.0 else "C"
		5: return "C"
		6: return "C" if h < 16.5 else "D"
	return "A"


## Rebuild KTownWalk graph dynamically with vessel nodes at current vessel_xf + docked gangplank bridge!
func rebuild_walk_graph(dock_berth: String, docked: bool) -> void:
	walk = KTownWalk.new()
	for nk: String in SimPlan.SHORE_WAYPOINTS:
		walk.call("add", SimPlan.SHORE_WAYPOINTS[nk] as Vector3, "ground", nk)
	for nk: String in SimPlan.VESSEL_WAYPOINTS:
		walk.call("add", vessel_xf * (SimPlan.VESSEL_WAYPOINTS[nk] as Vector3), "ground", nk)
	for e: Array in SimPlan.SHORE_EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	for e: Array in SimPlan.VESSEL_EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	if docked and SrPlan.BERTHS.has(dock_berth):
		var swp := str((SrPlan.BERTHS[dock_berth] as Dictionary)["shore_wp"])
		var a := int(walk.call("id", swp))
		var b := int(walk.call("id", "v_porch"))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")


## Role-flag-aware dialogue lookup adhering strictly to core/quest/roles/sinyuas-rilz-reed-shrine.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("sr_role", "mat_weaver"))
	var line := ""
	if quest_flags != null:
		if role == "head_keeper":
			var dk := quest_flags.resolve_dialogue_key("sinyuas.sect_inner_liturgy")
			line = SrWords.gated_talk(dk)
		elif role == "pole_warden":
			var dk := quest_flags.resolve_dialogue_key("sinyuas.shrine_helm_stewardship")
			line = SrWords.gated_talk(dk)
	if line == "":
		line = SrWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["sr_role"]) == role:
			return str(describe(c)[1])
	return SrWords.talk(role)


## Records riding the Moving Reed Shrine into a berth in-world. Completing all 4 berths (A, B, C, D)
## confers `event.sinyuas_berth_witness` in KQuestFlags -> unlocks `sinyuas.sect_inner_liturgy`!
func record_berth_witness(bid: String) -> bool:
	if not SrPlan.BERTHS.has(bid):
		return false
	berths_witnessed[bid] = true
	if berths_witnessed.size() >= 4 and quest_flags != null:
		quest_flags.grant_event("event.sinyuas_berth_witness")
		return true
	return false


## Updates standing with `sinyuas_drift_sect` (>= 1.0 satisfies `standing.sinyuas_sect_trusted`!).
func add_sect_standing(delta: float) -> void:
	sect_standing = maxf(0.0, sect_standing + delta)
	if quest_flags != null:
		quest_flags.set_standing("sinyuas_drift_sect", sect_standing)


func set_sect_standing(val: float) -> void:
	sect_standing = maxf(0.0, val)
	if quest_flags != null:
		quest_flags.set_standing("sinyuas_drift_sect", sect_standing)


## Snap vessel immediately to a specific berth (for CLI `--berth=`, batch shots, or instant ride test).
func snap_berth(bid: String, witness := false) -> void:
	if not SrPlan.BERTHS.has(bid):
		return
	vessel_sailing = false
	sail_from = bid
	sail_to = bid
	sail_t = 0.0
	berth_id = bid
	vessel_xf = SrPlan.berth_transform(bid)
	rebuild_walk_graph(bid, true)
	if witness:
		record_berth_witness(bid)
	for c: Dictionary in citizens:
		if bool(c.get("on_vessel", false)):
			var wp := vessel_xf * (c["local_pos"] as Vector3)
			KMover.warp(c, "berth_snap")
			var r: Dictionary = KMover.follow(c, wp, clock_min, walk_m_min, mover_book)
			c["pos"] = r["pos"]
			c["mv_at"] = r["pos"]


func _start_sail(to_bid: String) -> void:
	if to_bid == berth_id and not vessel_sailing:
		return
	sail_from = berth_id
	sail_to = to_bid
	sail_t = 0.0
	vessel_sailing = true
	rebuild_walk_graph(berth_id, false)
	# Freeze cross-gangplank routes cleanly during the 30-min sail so onboard passengers ride smoothly!
	var inv_xf := vessel_xf.affine_inverse()
	for c: Dictionary in citizens:
		if bool(c.get("on_vessel", false)):
			c["local_pos"] = inv_xf * (c["pos"] as Vector3)
			c["path"] = PackedVector3Array()
			c["path_i"] = 0
			c["moving"] = false
		elif _is_vessel_node(str(c.get("node", ""))):
			# Shore citizen still walking toward the vessel waits at their nearest shore waypoint!
			c["path"] = PackedVector3Array()
			c["path_i"] = 0
			c["moving"] = false


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["sr_role"])
	var idx := int(c["i"])

	# Sa'arḍē (6) Dusk & Night Floating Candle-Lotus Vigil at Berth D (18:00..23:30)!
	if d == 6 and h >= 18.0 and h <= 23.5:
		if role == "head_keeper":
			return {"node": "v_sanctum", "seat": ""}
		if role == "pole_warden":
			return {"node": "v_helm" if idx % 2 == 0 else "v_porch", "seat": ""}
		if role == "reed_novice":
			return {"node": "v_nave_w" if idx % 2 == 0 else "v_nave_e", "seat": ""}
		if role == "lantern_boatman":
			return {"node": "berth_d_mid" if idx % 2 == 0 else "berth_d_e", "seat": ""}
		if role == "azure_monk":
			return {"node": "berth_d_w" if idx % 2 == 0 else "skiff_mid", "seat": ""}
		if role in ["mat_weaver", "lotus_grower"] and idx % 3 == 0:
			return {"node": "berth_d_mid", "seat": ""}

	# Quiet night hours outside Sa'arde vigil
	if h >= 21.5 or h < 6.0:
		if role == "azure_monk":
			return {"node": "hermit_hearth" if idx % 2 == 0 else "skiff_mid", "seat": ""}
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 08:00..16:00 — Berth A: Mat-Tithe & Buoyancy Reed Re-Lashing Day!
	if d == 1 and h >= 8.0 and h < 16.0:
		if role == "mat_weaver" and idx % 3 == 0:
			return {"node": "berth_a_mid" if berth_id != "A" or vessel_sailing else "v_porch", "seat": ""}
		if role == "reed_novice" and idx % 2 == 0:
			return {"node": "v_hold_mid", "seat": ""}
		if role == "west_trader":
			return {"node": "berth_a_mid", "seat": ""}

	# Ṭyūsḍē (2) 09:30..16:30 — Berth B: Blue-Lotus Bloom Harvest & Triple-Gold Price Dispute!
	if d == 2 and h >= 9.5 and h < 16.5:
		if role in ["palace_steward", "palace_clerk", "palace_guard"]:
			return {"node": "berth_b_mid" if role == "palace_steward" else "scales_mid", "seat": ""}
		if role == "azure_monk" and idx % 2 == 0:
			return {"node": "berth_b_mid", "seat": ""}
		if role == "lotus_grower" and idx % 2 == 0:
			return {"node": "berth_b_mid", "seat": ""}

	# Vensḍē (3) 10:00..17:00 — Berth B: Sleeping-Wheel Doctrinal Disputation (4/4 seated at Debate Bench!)
	if d == 3 and h >= 10.0 and h < 17.0:
		if role == "grammarian_obs":
			return {"node": "hermit_hearth", "seat": "debate_1" if idx == 54 else "debate_4"}
		if role == "azure_monk":
			if idx == 14: return {"node": "hermit_hearth", "seat": "debate_2"}
			if idx == 15: return {"node": "hermit_hearth", "seat": "debate_3"}
			return {"node": "tea_hut_mid", "seat": "tea_1" if idx == 16 else ("tea_2" if idx == 17 else "")}

	# Tarsḍē (4) 10:00..17:00 — Berth C: High-Water Wave-Wheel Choir & Wind-Organ!
	if d == 4 and h >= 10.0 and h < 17.0:
		if role == "reed_novice" and idx <= 7:
			return {"node": "v_loft", "seat": ""}
		if role == "pole_warden":
			return {"node": "v_helm", "seat": ""}
		if role == "lake_fisher" and idx % 2 == 0:
			return {"node": "weir_mid" if idx % 4 == 0 else "berth_c_mid", "seat": ""}

	# Firaiḍē (5) 08:30..15:00 — Round-Boat Export Market & Wax-Lantern Dipping!
	if d == 5 and h >= 8.5 and h < 15.0:
		if role == "mat_weaver" and idx % 2 == 1:
			return {"node": "dye_mid", "seat": ""}
		if role == "west_trader":
			return {"node": "berth_a_mid", "seat": ""}

	# Relaxed daytime seating on Knoll Overlook, Tea Hut & Keeper's Floating Tea-Hearth!
	if h >= 9.0 and h < 18.0:
		if role == "head_keeper" and h >= 13.0 and h < 14.5:
			return {"node": "v_tea", "seat": "v_tea_1"}
		if role == "reed_novice" and idx == 9:
			return {"node": "v_tea", "seat": "v_tea_2"}
		if role == "azure_monk" and idx == 14:
			return {"node": "tea_hut_mid", "seat": "tea_1"}
		if role == "azure_monk" and idx == 15:
			return {"node": "tea_hut_mid", "seat": "tea_2"}
		if role == "lotus_grower" and idx == 45:
			return {"node": "knoll_w", "seat": "knoll_1"}
		if role == "west_trader" and idx == 56:
			return {"node": "knoll_e", "seat": "knoll_3"}

	return {"node": str(c["work"]), "seat": ""}


func _route_citizen(c: Dictionary, target_node: String, seat_id: String, instant: bool) -> void:
	var idx := int(c["i"])
	var tgt_vessel := _is_vessel_node(target_node)
	# While vessel is sailing mid-lagoon, never attempt cross-water shore<->vessel routes!
	if vessel_sailing and (tgt_vessel != bool(c.get("on_vessel", false))):
		return
	c["seat_id"] = seat_id
	var dst_local: Vector3
	var dst_yaw := float(c.get("yaw", 0.0))
	if seat_id != "" and SimPlan.SEATS.has(seat_id):
		var sd: Dictionary = SimPlan.SEATS[seat_id]
		dst_local = sd["at"] as Vector3
		dst_yaw = float(sd["yaw"])
		if bool(sd.get("vessel", false)):
			dst_yaw += vessel_xf.basis.get_euler().y
	else:
		dst_local = _slot_local_pos(target_node, idx)
	var dst_pos := (vessel_xf * dst_local) if tgt_vessel else dst_local

	if instant:
		c["node"] = target_node
		c["on_vessel"] = tgt_vessel
		c["local_pos"] = dst_local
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
		c["on_vessel"] = tgt_vessel
		c["local_pos"] = dst_local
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


func jump_to(p_day: int, p_hour: float, force_berth := "") -> void:
	day = posmod(p_day, 7)
	hour = fposmod(p_hour, 24.0)
	clock_min = float(day) * 1440.0 + hour * 60.0
	_last_plan_min = int(hour * 60.0)
	_last_econ_hour = int(hour)
	berth_id = force_berth if (force_berth != "" and SrPlan.BERTHS.has(force_berth)) else scheduled_berth_for(day, hour)
	vessel_sailing = false
	sail_from = berth_id
	sail_to = berth_id
	sail_t = 0.0
	vessel_xf = SrPlan.berth_transform(berth_id)
	vigil_lit = (day == 6 and hour >= 17.5)
	weir_open = (day == 4 and hour >= 9.5 and hour < 17.5)
	rebuild_walk_graph(berth_id, true)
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

	# 1. Scheduled Moving Reed Shrine Berth Shifts (A -> B -> C -> D -> A!)
	var want_berth := scheduled_berth_for(day, hour)
	if not vessel_sailing and want_berth != berth_id:
		_start_sail(want_berth)
	if vessel_sailing:
		sail_t = minf(1.0, sail_t + dt_min / SAIL_DUR_MIN)
		vessel_xf = SrPlan.transit_transform(sail_from, sail_to, sail_t)
		if sail_t >= 1.0:
			vessel_sailing = false
			berth_id = sail_to
			vessel_xf = SrPlan.berth_transform(berth_id)
			voyages_completed += 1
			rebuild_walk_graph(berth_id, true)

	# 2. Periodic citizen retargeting (every 10 sim minutes)
	var cur_min := int(hour * 60.0)
	if cur_min != _last_plan_min and (cur_min % 10 == 0):
		_last_plan_min = cur_min
		for c: Dictionary in citizens:
			var t := _assign_target(c, day, hour)
			_route_citizen(c, str(t["node"]), str(t["seat"]), false)

	# 3. Conserved KMoney Economic Settlements (matching blueprint §6!)
	var cur_h := int(hour)
	if cur_h != _last_econ_hour or (hour < prev_h):
		_last_econ_hour = cur_h
		if day == 1 and cur_h == 11:
			money.call("exchange", "sinyuas_mat_guild", "sinyuas_sect_alms", 2400, "Mande woven reed-mat buoyancy tithe")
		if day == 2 and cur_h == 14:
			money.call("exchange", "pleasure_dome_buyer_chest", "sinyuas_lotus_coop", 6600, "Tyusde triple-gold blue-lotus advance")
		if day == 3 and cur_h == 15:
			money.call("exchange", "azure_dream_purchase_fund", "sinyuas_lotus_coop", 2200, "Vensde Grēṭ-Āil blue-lotus temple allotment")
		if day == 5 and cur_h == 13:
			money.call("exchange", "sinyuas_lotus_coop", "sinyuas_sect_alms", 1600, "Firaide honey-milk & vigil wax offering")

	# 4. Advance citizens strictly at KGamePace / KMover walk speed (0 catchups!)
	var step_m := walk_m_min * dt_min
	for c: Dictionary in citizens:
		if vessel_sailing and bool(c.get("on_vessel", false)):
			# Ride smoothly WITH the Moving Reed Shrine vessel (< 1.2 m/min << 4.29 m/min -> 0 catchups!)
			var wpos := vessel_xf * (c["local_pos"] as Vector3)
			var r_sail: Dictionary = KMover.follow(c, wpos, clock_min, walk_m_min, mover_book)
			c["pos"] = r_sail["pos"]
			c["mv_at"] = r_sail["pos"]
			c["moving"] = false
			continue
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
		# Update vessel occupancy cleanly from live world position
		var lv := vessel_xf.affine_inverse() * (r["pos"] as Vector3)
		var in_v := absf(lv.x) <= 7.6 and lv.z >= -14.2 and lv.z <= 13.4
		c["on_vessel"] = in_v
		if in_v:
			c["local_pos"] = lv
		if not moving:
			var sid := str(c.get("seat_id", ""))
			if sid != "" and SimPlan.SEATS.has(sid):
				var sd: Dictionary = SimPlan.SEATS[sid]
				c["yaw"] = float(sd["yaw"]) + (vessel_xf.basis.get_euler().y if bool(sd.get("vessel", false)) else 0.0)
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
	var b_txt := ("Sailing %s->%s" % [sail_from, sail_to]) if vessel_sailing else ("Berth " + berth_id)
	return "%s %02d:%02d · %s" % [day_name(), hh, mm, b_txt]
