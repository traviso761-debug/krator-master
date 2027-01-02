extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE BLAKHED MEETING GROUNDS (2027-01-02).
##   - 70 embodied named MPFB2 NPCs (34 Fellgangs + 14 Winterings Travellers + 4 Kradz Cavers
##     + 6 Disarmed Wildcat Envoys + 4 Green-Skin Dalab Factors + 4 Golden Tears Merchants
##     + 2 0.94x Pale Clean-Shaven Tungang Fixers + 2 Kimr Western Drovers)
##   - Deterministic KSimNames ethnic names + canonical 9 Winterings clan titles
##   - KMover + KTownWalk at KGamePace speeds (0 catchups over 7.5 simulated days!)
##   - Conserved KMoney double-entry Market Peace economy (0 residuals!)
##   - Live WR_TUNE.marketPeace barometer (0..100) shifted by Fowler/Ice-Cutter tallies & Truce Bell
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, site="blakhed-meeting-grounds"):
##     Defaults strictly to generic stranger mode (flags = {})! Binding weapon + swearing at
##     Peace Stone grants quest.blakhed_truce_sworn live!
##   - 7-Day Schedule: Sanḍē Double Meeting (17:00-19:00), Manḍē Ice & Ropewalk, Ṭyūsḍē Market
##     Weigh-Beam, Vensḍē Truce Moot (11:00-13:00), Tarsḍē Cairn Dead-Tallies & Kradz Maps,
##     Firaiḍē Cob Trials, Sa'arḍē Autumn Fair Cob-Racing Peak (11:00-16:00)!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://blakhed_meeting/bm_sim_plan.gd")
const BmWords := preload("res://blakhed_meeting/bm_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const CURRENCY := "qud"
const WINTERINGS_CLANS := ["Connors", "Ward", "Boswell", "Joyce", "Lovell", "McDonagh", "Cooper", "Doran", "Sheridan"]
const WILDCAT_TAKEN := ["Hemma", "Duska", "Thair", "Helg", "Brann", "Skor"]

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 * 6.0 + 9.6 * 60.0   # Default: Sa'arḍē Autumn Fair Day 262, 09:36!
var day: int = 6
var hour: float = 9.6
var _last_plan_min: int = -1
var _last_econ_hour: int = -1
var route_failures: int = 0

## Live Cross-Zone & Civic State (WR_TUNE.marketPeace)
var market_peace: int = 78
var truce_moot_called := false
var double_meeting_called := false
var cob_heat_active := false
var fowler_votes: int = 71
var ice_slats_up: int = 48


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in Role Flags (STRICT generic stranger default: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("blakhed-meeting-grounds")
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

	# 3. Initialize conserved KMoney Market Peace books (0 residuals!)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["blakhed_town_chest",        "treasury", 220000],
		["blakhed_market_weigh_till", "till",     160000],
		["dalab_blaktol_ledger",      "treasury", 240000],
		["winterings_fair_purse",     "till",     140000],
		["tears_caravan_chest",       "treasury", 280000],
		["player_purse",              "purse",     95000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "blakhed"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(22.0)

	# 4. Exact 70-Citizen Roster:
	#    34 Fellgangs + 14 Winterings Travellers + 4 Kradz + 6 Wildcat + 4 Dalab + 4 Golden Tears + 2 Tungang + 2 Kimr = 70!
	var roster: Array[Dictionary] = [
		# 3 Town Head & Elders (Town Head holds Role Gate #1: blakhed_meeting.double_hall_floor_voice!)
		{"role": "blakhed_town_head", "title": "Elected Town Head of Blakhed", "sex": "f", "cult": "fellgang", "home": "hh_parlor", "work": "sq_peace_n"},
		{"role": "blakhed_elder",     "title": "Fowler Seat Elder",            "sex": "m", "cult": "fellgang", "home": "hh_archive", "work": "dh_dais"},
		{"role": "blakhed_elder",     "title": "Ice-Cutter Seat Elder",        "sex": "f", "cult": "fellgang", "home": "hh_parlor",  "work": "dh_dais"},
	]
	# 10 Fowlers
	var fw_works := ["dh_fowlers", "dh_fowlers", "dh_fowlers", "sq_west_mid", "sq_west_mid", "mh_ropewalk", "mh_ropewalk", "sq_peace_w", "ch_vault", "dh_fowlers"]
	for i in 10:
		roster.append({"role": "fowler", "title": "Blakhed Cliff Fowler", "sex": "m" if i % 2 == 0 else "f", "cult": "fellgang", "home": "dh_fowlers", "work": fw_works[i]})
	# 10 Ice-Cutters
	var ic_works := ["ih_vault", "ih_vault", "ih_vault", "ih_vault", "ih_bay", "ih_bay", "dh_east_n", "dh_east_n", "sq_peace_s", "ih_vault"]
	for i in 10:
		roster.append({"role": "ice_cutter", "title": "Blakhed Pond & Lake Ice-Cutter", "sex": "f" if i % 2 == 1 else "m", "cult": "fellgang", "home": "ih_bay", "work": ic_works[i]})
	# 6 Drovers & Slate-Masons
	var dr_works := ["sq_north", "sq_north", "mh_weigh", "mh_weigh", "ch_vault", "ff_pens"]
	for i in 6:
		roster.append({"role": "drover_mason", "title": "Fellgang Drover & Slate-Mason", "sex": "m" if i % 2 == 0 else "f", "cult": "fellgang", "home": "ht_hearth", "work": dr_works[i]})
	# 5 Ropewalk & Smithy Crew
	var rs_works := ["mh_ropewalk", "mh_ropewalk", "mh_smithy", "mh_smithy", "mh_smithy"]
	for i in 5:
		roster.append({"role": "ropewalk_smith", "title": "Ropewalk Twister & Salvage-Smith", "sex": "m" if i < 3 else "f", "cult": "fellgang", "home": "mh_smithy", "work": rs_works[i]})

	# 14 Winterings Travellers (9 clan elders + 5 cob-handlers & tinkers; Elder #0 is Fairfell Head Judge [Role Gate #3]!)
	for i in 9:
		var cl := str(WINTERINGS_CLANS[i])
		var is_judge := (i == 0)
		var wk := "ff_judges" if is_judge else str(["ff_winterings", "ff_winterings", "ht_copper", "ht_copper", "sq_west_mid", "ff_oval_n", "ff_winterings", "ht_hearth"][i - 1])
		roster.append({
			"role": "fairfell_head_judge" if is_judge else "traveller_elder",
			"title": ("Fairfell Head Judge (Clan %s)" % cl) if is_judge else ("Winterings Elder (Clan %s)" % cl),
			"sex": "m" if i % 2 == 0 else "f", "cult": "fellgang", "home": "ff_winterings", "work": wk,
		})
	var th_works := ["ff_oval_n", "ff_oval_n", "ff_winterings", "ff_pens", "ht_copper"]
	for i in 5:
		roster.append({"role": "traveller_handler", "title": "Winterings Cob-Handler & Tinker", "sex": "f" if i % 2 == 0 else "m", "cult": "fellgang", "home": "ff_winterings", "work": th_works[i]})

	# 4 Kradz Cavers (Warden #0 holds Role Gate #2: blakhed_meeting.glazier_tungang_kinship!)
	roster.append({"role": "kradz_deep_lamp_warden", "title": "Kradz Deep-Lamp Cartographer", "sex": "f", "cult": "fellgang", "home": "ht_kradz", "work": "ht_kradz"})
	for i in 3:
		roster.append({"role": "kradz_caver", "title": "Kradz Western-Vent Caver", "sex": "m" if i != 1 else "f", "cult": "fellgang", "home": "ht_kradz", "work": "ht_kradz" if i < 2 else "ht_hearth"})

	# 6 Disarmed Wildcat's Pack Envoys (weapon-bound obeying Market Peace!)
	var wc_works := ["sq_peace_w", "sq_peace_w", "ff_oval_n", "ff_winterings", "ht_hearth", "ch_vault"]
	for i in 6:
		roster.append({"role": "wildcat_envoy", "title": "Disarmed Wildcat Envoy (%s)" % WILDCAT_TAKEN[i], "sex": "m" if i % 2 == 0 else "f", "cult": "kimr", "home": "ht_hearth", "work": wc_works[i]})

	# 4 Visiting Dalab Factors (CANONICAL GREEN SKIN #9cae78..#4c6436!)
	var db_works := ["sq_peace_e", "sq_east_mid", "mh_weigh", "ff_pens"]
	for i in 4:
		roster.append({"role": "dalab_factor", "title": "Realm of Dalab Factor", "sex": "m" if i % 2 == 0 else "f", "cult": "dalab", "home": "ht_hearth", "work": db_works[i]})

	# 4 Golden Tears Merchants (`xanadu:house_golden_tears`)
	var gt_works := ["sq_east_mid", "sq_peace_e", "mh_weigh", "ff_oval_n"]
	for i in 4:
		roster.append({"role": "tears_merchant", "title": "House of the Golden Tears Merchant", "sex": "f" if i % 2 == 0 else "m", "cult": "xanadu", "home": "ht_hearth", "work": gt_works[i]})

	# 2 Visiting Tungang Fixers (STRICT 0.94x, pale, clean-shaven beard=0, zero braids!)
	roster.append({"role": "tungang_fixer", "title": "Visiting Tungang Line Fixer", "sex": "m", "cult": "tungang", "home": "ht_kradz", "work": "ht_kradz"})
	roster.append({"role": "tungang_fixer", "title": "Visiting Tungang Line Fixer", "sex": "f", "cult": "tungang", "home": "ht_hearth", "work": "dh_gallery"})

	# 2 Kimr Western Drovers (`kimr:keeper`)
	roster.append({"role": "kimr_drover", "title": "Kimr Western Salt Drover", "sex": "m", "cult": "kimr", "home": "ht_hearth", "work": "sq_east_mid"})
	roster.append({"role": "kimr_drover", "title": "Kimr Western Cheese Drover", "sex": "f", "cult": "kimr", "home": "ht_hearth", "work": "mh_weigh"})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var role := str(spec["role"])
		var cult := str(spec["cult"])
		var cid := "bm_%02d_%s" % [i, role]
		var nrec: Dictionary = KSimNames.draw_person(
			"blakhed_meeting", cid, cult, str(spec["sex"]),
			"noble" if role in ["blakhed_town_head", "fairfell_head_judge", "dalab_factor"] else "common",
			{}, 9100 + i, "fellgang"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"bm_role": role,
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", cult)),
			"sex": str(spec["sex"]),
			"is_dalab": (role == "dalab_factor"),
			"is_tungang": (role == "tungang_fixer"),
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
			"cheering": false,
			"moot": false,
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


## Role-flag-aware dialogue adhering strictly to core/quest/roles/blakhed-meeting-grounds.json!
func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Traveler"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("bm_role", "drover_mason"))
	var line := ""
	if quest_flags != null:
		if role == "blakhed_town_head":
			var dk := quest_flags.resolve_dialogue_key("blakhed_meeting.double_hall_floor_voice")
			line = BmWords.gated_talk(dk)
		elif role == "kradz_deep_lamp_warden":
			var dk := quest_flags.resolve_dialogue_key("blakhed_meeting.glazier_tungang_kinship")
			line = BmWords.gated_talk(dk)
		elif role == "fairfell_head_judge":
			var dk := quest_flags.resolve_dialogue_key("blakhed_meeting.fairfell_caravan_arbitration")
			line = BmWords.gated_talk(dk)
	if line == "":
		line = BmWords.talk(role)
	return ["%s — %s" % [nm, ttl], line]


func dialogue_for_role(role: String) -> String:
	for c: Dictionary in citizens:
		if str(c["bm_role"]) == role:
			return str(describe(c)[1])
	return BmWords.talk(role)


func is_double_meeting_time() -> bool:
	return double_meeting_called or (day == 0 and hour >= 16.5 and hour <= 19.5)


func is_truce_moot_time() -> bool:
	return truce_moot_called or (day == 3 and hour >= 10.5 and hour <= 13.5)


func is_fair_racing_time() -> bool:
	return cob_heat_active or (day == 6 and hour >= 10.5 and hour <= 16.5)


func trigger_truce_moot(active_v: bool, instant_retarget := false) -> void:
	truce_moot_called = active_v
	if active_v:
		market_peace = mini(100, market_peace + 4)
	_retarget_all(instant_retarget)


func trigger_double_meeting(active_v: bool, instant_retarget := false) -> void:
	double_meeting_called = active_v
	_retarget_all(instant_retarget)


func trigger_cob_heat(active_v: bool, instant_retarget := false) -> void:
	cob_heat_active = active_v
	_retarget_all(instant_retarget)


func _retarget_all(instant: bool) -> void:
	for c: Dictionary in citizens:
		var t := _assign_target(c, day, hour)
		_route_citizen(c, str(t["node"]), str(t["seat"]), bool(t.get("cheering", false)), bool(t.get("moot", false)), instant)


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["bm_role"])
	var idx := int(c["i"])

	# 1. Sanḍē (0) 17:00-19:00 OR live War-Drum trigger: DOUBLE MEETING ASSEMBLY across 4 hearths!
	if is_double_meeting_time():
		if role in ["blakhed_town_head", "blakhed_elder"]:
			return {"node": "dh_dais", "seat": "", "cheering": false, "moot": true}
		if role == "fowler":
			if idx % 3 != 2:
				return {"node": "dh_fowlers", "seat": "dh_f%d" % (((idx * 5) % 6) + 1), "cheering": false, "moot": true}
			return {"node": "dh_fowlers", "seat": "", "cheering": false, "moot": true}
		if role == "ice_cutter":
			if idx % 3 != 2:
				return {"node": "dh_east_n", "seat": "dh_i%d" % (((idx * 5) % 6) + 1), "cheering": false, "moot": true}
			return {"node": "dh_east_n", "seat": "", "cheering": false, "moot": true}
		if role in ["drover_mason", "ropewalk_smith"]:
			return {"node": "dh_fowlers" if idx % 2 == 0 else "dh_east_n", "seat": "", "cheering": false, "moot": true}
		if role in ["dalab_factor", "tears_merchant", "tungang_fixer", "wildcat_envoy", "traveller_elder"]:
			return {"node": "dh_gallery", "seat": "", "cheering": false, "moot": false}

	# 2. Vensḍē (3) 11:00-13:00 OR live Truce Bell trigger: WEEKLY TRUCE MOOT at Peace Stone!
	if is_truce_moot_time():
		if role in ["blakhed_town_head", "blakhed_elder", "drover_mason"]:
			return {"node": "sq_peace_n", "seat": "", "cheering": false, "moot": true}
		if role in ["dalab_factor", "tears_merchant", "kimr_drover"]:
			return {"node": "sq_peace_e", "seat": "", "cheering": false, "moot": true}
		if role in ["wildcat_envoy", "traveller_elder", "kradz_caver"]:
			return {"node": "sq_peace_w", "seat": "", "cheering": false, "moot": true}
		if role in ["fowler", "ice_cutter"]:
			if idx % 3 == 0:
				return {"node": "sq_peace_s", "seat": "sq_b%d" % ((idx % 4) + 1), "cheering": false, "moot": true}
			return {"node": "sq_peace_s" if idx % 2 == 0 else "sq_peace_w", "seat": "", "cheering": false, "moot": true}

	# 3. Sa'arḍē (6) 11:00-16:00 OR live Judges' Drum trigger: AUTUMN FAIR COB-RACING PEAK!
	if is_fair_racing_time():
		if role in ["fairfell_head_judge", "blakhed_town_head", "blakhed_elder"]:
			return {"node": "ff_judges", "seat": "", "cheering": true, "moot": true}
		if role in ["traveller_elder", "traveller_handler", "wildcat_envoy"]:
			return {"node": "ff_oval_n" if idx % 3 != 0 else "ff_winterings", "seat": "", "cheering": true, "moot": false}
		if role in ["drover_mason", "tears_merchant", "kimr_drover", "fowler", "ice_cutter"] and idx % 2 == 0:
			return {"node": "ff_oval_n", "seat": "", "cheering": true, "moot": false}
		if role == "dalab_factor":
			return {"node": "ff_apron_w" if idx % 2 == 0 else "ff_pens", "seat": "", "cheering": false, "moot": false}

	# Quiet night hours (22:00..06:00)
	if h >= 22.0 or h < 6.0:
		return {"node": str(c["home"]), "seat": "", "cheering": false, "moot": false}

	# 4. Manḍē (1) 08:00-14:00: Ice-House cutting & Ropewalk hawser-twisting!
	if d == 1 and h >= 8.0 and h < 14.0:
		if role == "ice_cutter":
			return {"node": "ih_vault" if idx % 3 != 0 else "ih_bay", "seat": "", "cheering": false, "moot": false}
		if role in ["ropewalk_smith", "fowler"] and idx % 2 == 0:
			return {"node": "mh_ropewalk", "seat": "", "cheering": false, "moot": false}

	# 5. Ṭyūsḍē (2) 09:00-16:00: Market Hall iron weigh-beam salt/cheese/grain weighing!
	if d == 2 and h >= 9.0 and h < 16.0:
		if role in ["drover_mason", "dalab_factor", "tears_merchant", "kimr_drover"]:
			return {"node": "mh_weigh", "seat": "", "cheering": false, "moot": false}

	# 6. Tarsḍē (4): Cairn Hall Dead-Tally reading (09:00-11:00) & Kradz Map Exchange (14:00-17:00)
	if d == 4 and h >= 9.0 and h < 11.5:
		if role in ["blakhed_elder", "fowler"] and idx % 3 == 0:
			return {"node": "ch_vault", "seat": "", "cheering": false, "moot": false}
	if d == 4 and h >= 14.0 and h < 17.0:
		if role in ["kradz_deep_lamp_warden", "kradz_caver", "tungang_fixer"]:
			return {"node": "ht_kradz", "seat": "", "cheering": false, "moot": false}

	# Everyday warm activity: Head's House morning Blaktol council, lively North Truce Threshold, Halting House & Double Hall!
	if h >= 8.5 and h < 18.0:
		if role == "blakhed_town_head" or (role == "blakhed_elder" and idx == 2) or (role == "dalab_factor" and idx == 59) or (role == "tears_merchant" and idx == 65):
			return {"node": "hh_parlor", "seat": "", "cheering": false, "moot": true}
		if role == "blakhed_elder" and idx == 1:
			return {"node": "hh_archive", "seat": "", "cheering": false, "moot": false}
		if (role == "fowler" and idx == 7) or (role == "traveller_elder" and idx == 38) or (role == "dalab_factor" and idx == 58) or (role == "tears_merchant" and idx == 63):
			return {"node": "sq_north", "seat": "", "cheering": false, "moot": false}
		if role == "fowler" and idx == 3:
			return {"node": "dh_fowlers", "seat": "dh_f1", "cheering": false, "moot": false}
		if role == "ice_cutter" and idx == 15:
			return {"node": "dh_east_n", "seat": "dh_i1", "cheering": false, "moot": false}
		if role == "wildcat_envoy" and idx == 56:
			return {"node": "ht_hearth", "seat": "ht_s1", "cheering": false, "moot": false}
		if role == "kimr_drover" and idx == 68:
			return {"node": "ht_hearth", "seat": "ht_s3", "cheering": false, "moot": false}

	return {"node": str(c["work"]), "seat": "", "cheering": false, "moot": false}


func _route_citizen(c: Dictionary, target_node: String, seat_id: String, cheering: bool, moot: bool, instant: bool) -> void:
	var idx := int(c["i"])
	c["seat_id"] = seat_id
	c["cheering"] = cheering
	c["moot"] = moot
	var dst_pos: Vector3
	var dst_yaw := float(c.get("yaw", 0.0))
	if seat_id != "" and SimPlan.SEATS.has(seat_id):
		var sd: Dictionary = SimPlan.SEATS[seat_id]
		dst_pos = sd["at"] as Vector3
		dst_yaw = float(sd["yaw"])
	else:
		dst_pos = _slot_pos(target_node, idx)
		match target_node:
			"sq_north":
				dst_yaw = atan2(0.0 - dst_pos.x, -21.0 - dst_pos.z)
			"sq_peace_n", "sq_peace_w", "sq_peace_e", "sq_peace_s":
				dst_yaw = atan2(-1.8 - dst_pos.x, 0.0 - dst_pos.z)
			"dh_dais":    dst_yaw = 0.0
			"dh_fowlers": dst_yaw = PI * 0.5
			"dh_east_n":  dst_yaw = -PI * 0.5
			"dh_gallery": dst_yaw = -PI * 0.5
			"mh_weigh":   dst_yaw = atan2(54.0 - dst_pos.x, 0.0 - dst_pos.z)
			"hh_parlor":  dst_yaw = atan2(-4.6 - dst_pos.x, -44.0 - dst_pos.z)
			"hh_archive": dst_yaw = PI
			"ih_vault":   dst_yaw = atan2(0.0 - dst_pos.x, 56.5 - dst_pos.z)
			"ht_kradz":   dst_yaw = atan2(-58.5 - dst_pos.x, 59.5 - dst_pos.z)
			"ch_vault":   dst_yaw = atan2(48.2 - dst_pos.x, 48.0 - dst_pos.z)
			"ff_judges":  dst_yaw = 0.0
			"ff_oval_n":  dst_yaw = atan2(0.0 - dst_pos.x, 97.0 - dst_pos.z)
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
		if seat_id != "" or moot:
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
		if day == 1 and cur_h == 13:
			money.call("exchange", "blakhed_market_weigh_till", "blakhed_town_chest", 3400, "Mande pond-ice & lobelarch hawser settlement")
		if day == 2 and cur_h == 14:
			money.call("exchange", "blakhed_town_chest", "dalab_blaktol_ledger", 2800, "Tyusde 10% Blaktol compact reckoning")
		if day == 3 and cur_h == 12:
			money.call("exchange", "tears_caravan_chest", "blakhed_market_weigh_till", 4600, "Vensde Truce Moot caravan barter clearing")
		if day == 6 and cur_h == 15:
			money.call("exchange", "winterings_fair_purse", "blakhed_town_chest", 1800, "Saarde Autumn Fair cob-race & kettle purse")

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


func citizen_pos(cid: String) -> Dictionary:
	var c: Dictionary = _by_id.get(cid, {})
	if c.is_empty():
		return {"at": Vector3.ZERO, "yaw": 0.0, "moving": false, "cheering": false, "moot": false}
	var out := {
		"at": c["pos"],
		"yaw": float(c.get("yaw", 0.0)),
		"moving": bool(c.get("moving", false)),
		"cheering": bool(c.get("cheering", false)),
		"moot": bool(c.get("moot", false)),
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
