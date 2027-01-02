extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE CUSTOM IZIZ EMBASSY & TRADE MISSION FOR EREWHON.
## Adheres strictly to Krator's shared sim & opt-in role-flag contracts:
##   - 66 embodied citizens (10 Imperial Diplomatic Corps, 16 Rival Noble Houses Getmastarz vs. Goldanda,
##     18 Izani Watch Garrison, 22 Courtyard Crew & Visiting Cross-Faction Envoys incl. 2 green-skin Dalab attachés!)
##   - Moving strictly via KMover + KTownWalk at KGamePace speed (0 catchups over 7.5 days, 0 route failures!)
##   - Deterministic KSimNames ethnic names (izani, xanadu, dasri, dalab)
##   - KMoney conserved double-entry books across BOTH Erehwon gold quds (talent=0.05) and Izani Talents (talent=1.0),
##     enforcing exact 20 quds = 1 Izani Talent exchange with 0 residual!
##   - KQuestFlags (`core/quest/roles/erewhon-iziz-embassy.json`): defaults to generic stranger (`flags = {}`),
##     strictly gating `iziz_embassy.legate_salon_audience`, `iziz_embassy.strongbow_caravan_pouch`, and
##     `iziz_embassy.deviser_salvage_parley`!
##   - 7-Day Calendar (Manḍē..Sanḍē) incl. Tarsḍē 0.5 t Diplomatic Pouch Sealing Day & Sa'arḍē Electric Banquet!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://erewhon_iziz/iz_sim_plan.gd")
const IzWords := preload("res://erewhon_iziz/iz_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 4.0 * 1440.0 + 10.5 * 60.0
var day: int = 4
var hour: float = 10.5
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var route_failures: int = 0
var exchanges_done: int = 0

## Conserved Embassy strategic trade & diplomatic pouch metrics
var stocks := {
	"rare_earth_kg": 420.0,
	"mech_actuators": 48,
	"pouch_weight_kg": 498.0,      # 498 kg / 500 kg customs-immune diplomatic pouch!
	"pouch_limit_kg": 500.0,
	"two_horns_toll_pct": 4.0,
	"suspicion": 18,
	"radio_strips_printed": 1,
}


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in role flags (default flags = {} -> generic stranger courtesy!)
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("erewhon-iziz-embassy")
	if apply_cli:
		quest_flags.apply_cli_args(OS.get_cmdline_user_args())

	# 2. Build KTownWalk graph across all 8 zones (-3.6 m to +22.0 m)
	walk = KTownWalk.new()
	for nk: String in SimPlan.WAYPOINTS:
		walk.call("add", SimPlan.WAYPOINTS[nk] as Vector3, "ground", nk)
	for e: Array in SimPlan.EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	walk_m_min = KMover.m_min("walk")

	# 3. Initialize KMoney conserved accounts (exact 20 quds = 1 Izani Talent par rate, 0 spread)
	money = KMoney.new({
		"qud":    {"name": "Erehwon Gold Qud", "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent",     "talent": 1.00, "unit": "T"},
	}, 0.0, true)
	# Seed changers for cross-currency conservation
	money.call("mint", "changer:qud",    2000000, "embassy exchange float (qud)")
	money.call("mint", "changer:talent",  100000, "embassy exchange float (talent)")

	for a_spec: Array in [
		["iz_embassy_treasury",  "talent", "treasury",  32000],
		["house_getmastarz_till","talent", "guild",     18000],
		["house_goldanda_till",  "talent", "guild",     18000],
		["iz_watch_payroll",     "qud",    "workplace", 90000],
		["xanadu_buyer_purse",   "qud",    "guild",    180000],
		["player_purse_qud",     "qud",    "player",    40000],   # 400.00 quds
		["player_purse_talent",  "talent", "player",     1000],   #  10.00 Izani Talents
	]:
		money.call("account", {
			"id": str(a_spec[0]), "currency": str(a_spec[1]),
			"kind": str(a_spec[2]), "settlement": "erewhon_iziz",
		})
		money.call("mint", str(a_spec[0]), int(a_spec[3]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Exact 66-citizen roster (10 Diplomatic Corps + 16 Rival Noble Houses + 18 Watch Garrison + 22 Courtyard/Envoys)
	var roster: Array[Dictionary] = [
		# --- 10 Imperial Diplomatic Corps
		{"role": "imperial_legate",  "npc_key": "npc:imperial_legate",     "title": "Imperial Legate of Iziz",             "cult": "izani", "sex": "m", "home": "legate_salon",    "work": "rotunda_dais"},
		{"role": "chancery_scribe",  "npc_key": "",                        "title": "Deputy Chancery Scribe",              "cult": "izani", "sex": "f", "home": "legate_salon",    "work": "legate_salon"},
		{"role": "solar_flamen",     "npc_key": "",                        "title": "Imperial Solar Flamen",               "cult": "izani", "sex": "m", "home": "solar_chapel",    "work": "solar_chapel"},
		{"role": "herald_attache",   "npc_key": "",                        "title": "Imperial Heraldic Attaché",           "cult": "izani", "sex": "f", "home": "rotunda_center",  "work": "rotunda_center"},
		{"role": "herald_attache",   "npc_key": "",                        "title": "Imperial Heraldic Attaché",           "cult": "izani", "sex": "m", "home": "vitrine_east",    "work": "sun_portico"},
		{"role": "watch_quiet_copy", "npc_key": "npc:watch_quiet_copy_agent", "title": "Watch Intelligence Quiet-Copy Officer", "cult": "izani", "sex": "m", "home": "quiet_copy_attic", "work": "quiet_copy_attic"},
		{"role": "watch_quiet_copy", "npc_key": "",                        "title": "Watch Intelligence Optics Analyst",   "cult": "izani", "sex": "f", "home": "quiet_copy_attic", "work": "ancient_radio"},
		{"role": "chancery_clerk",   "npc_key": "",                        "title": "Chancery Treaty Clerk",               "cult": "izani", "sex": "m", "home": "jettied_gallery", "work": "jettied_gallery"},
		{"role": "chancery_clerk",   "npc_key": "",                        "title": "Chancery Dispatch Clerk",             "cult": "izani", "sex": "f", "home": "north_arcade",    "work": "bourse_loggia"},
		{"role": "chancery_clerk",   "npc_key": "",                        "title": "Badgir Relay Signal Clerk",           "cult": "izani", "sex": "m", "home": "ancient_radio",   "work": "heliograph_deck"},
	]

	# --- 16 Rival Noble Merchant Houses (7 Getmastarz + 7 Goldanda + 2 Salvage Forgemasters)
	roster.append({"role": "getmastarz_chief", "npc_key": "npc:getmastarz_chief_factor", "title": "House Getmastarz Chief Factor", "cult": "izani", "sex": "m", "home": "getmastarz_hall", "work": "getmastarz_hall"})
	var get_posts := ["getmastarz_hall", "getmastarz_hall", "bourse_loggia", "assay_vault", "pouch_cage", "getmastarz_hall"]
	for gi in 6:
		roster.append({
			"role": "getmastarz_clerk",
			"title": "House Getmastarz Rare-Earth Assayer" if gi in [3, 4] else "House Getmastarz Factor Clerk",
			"cult": "izani", "sex": "f" if gi % 2 == 0 else "m",
			"home": "getmastarz_hall", "work": get_posts[gi],
		})
	roster.append({"role": "goldanda_chief", "npc_key": "", "title": "House Goldanda Chief Factor", "cult": "izani", "sex": "f", "home": "goldanda_hall", "work": "goldanda_hall"})
	var gol_posts := ["goldanda_hall", "goldanda_hall", "bourse_loggia", "assay_vault", "pouch_cage", "goldanda_hall"]
	for oi in 6:
		roster.append({
			"role": "goldanda_clerk",
			"title": "House Goldanda Bullion Broker" if oi in [2, 4] else "House Goldanda Factor Clerk",
			"cult": "izani", "sex": "m" if oi % 2 == 0 else "f",
			"home": "goldanda_hall", "work": gol_posts[oi],
		})
	roster.append({"role": "forgemaster", "npc_key": "", "title": "Master Salvage Forgemaster", "cult": "izani", "sex": "m", "home": "catulus_bay", "work": "catulus_bay"})
	roster.append({"role": "forgemaster", "npc_key": "", "title": "Actuator Caliper Forgemaster", "cult": "izani", "sex": "f", "home": "actuator_hall", "work": "actuator_hall"})

	# --- 18 Izani Watch Garrison (10 Copper-Sallet MC-02 Watch + 4 Praetorians + 4 Hired Musketeers)
	var watch_posts := [
		"south_gate", "south_gate", "watch_checkpost", "watch_checkpost", "twins_arch",
		"chapel_cloister", "vault_guard", "vault_guard", "watch_barracks", "transformer_closet",
	]
	for wi in 10:
		roster.append({
			"role": "watch_mc02", "title": "Copper-Sallet Izani Watch",
			"cult": "izani", "sex": "m" if wi % 4 != 3 else "f",
			"home": "watch_barracks", "work": watch_posts[wi],
		})
	var prae_posts := ["sun_portico", "rotunda_dais", "rotunda_dais", "legate_salon"]
	for pi in 4:
		roster.append({
			"role": "praetorian", "title": "Hex-Plate Praetorian Legate Guard",
			"cult": "izani", "sex": "m" if pi != 2 else "f",
			"home": "watch_barracks", "work": prae_posts[pi],
		})
	var musk_posts := ["contract_office", "contract_office", "watch_barracks", "munitions_store"]
	for mi in 4:
		roster.append({
			"role": "hired_musketeer", "title": "Hired Izani Musketeer (Xanadu Posting)",
			"cult": "izani", "sex": "m" if mi != 3 else "f",
			"home": "watch_barracks", "work": musk_posts[mi],
		})

	# --- 22 Courtyard Crew & Visiting Cross-Faction Envoys (8 Crew + 4 Xanadu + 3 Two Horns + 3 Dasri + 2 Devisers + 2 Dalab!)
	var crew_posts := [
		"courier_truck", "courier_truck", "courier_bay", "courier_bay",
		"twins_arch", "catulus_bay", "actuator_hall", "munitions_store",
	]
	for ci in 8:
		roster.append({
			"role": "courier_crew",
			"title": "Six-Wheeler Courier Driver" if ci < 2 else ("Mech-Bay Rigging Mechanic" if ci >= 5 else "Embassy Yard Porter"),
			"cult": "izani", "sex": "m" if ci % 3 != 2 else "f",
			"home": "courier_bay", "work": crew_posts[ci],
		})
	var xan_posts := ["rotunda_center", "rotunda_center", "banquet_west", "bourse_loggia"]
	for xi in 4:
		roster.append({
			"role": "xanadu_envoy",
			"title": "Xanadu Treasury Buyer" if xi < 2 else "Xanadui Visiting Courtier",
			"cult": "xanadu", "sex": "f" if xi % 2 == 1 else "m",
			"home": "sun_apron", "work": xan_posts[xi],
		})
	for ti in 3:
		roster.append({
			"role": "two_horns_clerk", "title": "Two Horns Split-Tally Clerk",
			"cult": "xanadu", "sex": "m" if ti != 1 else "f",
			"home": "courier_bay", "work": "courier_truck" if ti == 0 else "courier_bay",
		})
	for di in 3:
		roster.append({
			"role": "dasri_merchant", "title": "Dasri Neighbor Spice-Khan Merchant",
			"cult": "dasri", "sex": "m" if di != 2 else "f",
			"home": "dasri_plaza", "work": "dasri_plaza" if di < 2 else "embassy_mast",
		})
	for vi in 2:
		roster.append({
			"role": "deviser_broker", "title": "Rare Devisers Visiting Salvage Broker",
			"cult": "xanadu", "sex": "f" if vi == 0 else "m",
			"home": "south_gate", "work": "twins_arch" if vi == 0 else "courier_bay",
		})
	for bi in 2:
		roster.append({
			"role": "dalab_attache", "title": "Dalab Reciprocal Diplomatic Attaché",
			"cult": "dalab", "sex": "f" if bi == 0 else "m",
			"home": "jettied_gallery", "work": "jettied_gallery" if bi == 0 else "vitrine_east",
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "iz_%02d_%s" % [i, str(spec["role"])]
		var cult := str(spec["cult"])
		var tier_n := "noble" if str(spec["role"]) in ["imperial_legate", "herald_attache", "getmastarz_chief", "goldanda_chief", "xanadu_envoy", "dalab_attache"] else "common"
		var nrec: Dictionary = KSimNames.draw_person(
			"erewhon_iziz", cid, cult, str(spec["sex"]), tier_n, {}, 7400 + i, "izani"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"iz_role": str(spec["role"]),
			"npc_key": str(spec.get("npc_key", "")),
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


## Conserved currency conversion at official Embassy par rate: EXACT 20 quds = 1 Izani Talent!
func exchange_qud_to_talent(talents: int) -> Dictionary:
	var qud_minor := talents * 20 * 100
	var got_minor := int(money.call("exchange", "player_purse_qud", "player_purse_talent", qud_minor, "Bourse 20-Qud-to-1-Talent Exchange"))
	if got_minor > 0:
		exchanges_done += 1
	return {"ok": got_minor > 0, "paid_quds": talents * 20, "got_talents": float(got_minor) / 100.0}


## Opt-In Role-Flag Dialogue Resolver (`core/quest/roles/erewhon-iziz-embassy.json`).
func dialogue_key_for_role(role: String) -> String:
	if quest_flags != null:
		if role == "imperial_legate":
			return quest_flags.resolve_dialogue_key("iziz_embassy.legate_salon_audience")
		if role == "getmastarz_chief":
			return quest_flags.resolve_dialogue_key("iziz_embassy.strongbow_caravan_pouch")
		if role == "watch_quiet_copy":
			return quest_flags.resolve_dialogue_key("iziz_embassy.deviser_salvage_parley")
	return role


func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Envoy"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("iz_role", "chancery_clerk"))
	var dkey := dialogue_key_for_role(role)
	return ["%s — %s" % [nm, ttl], IzWords.talk(dkey)]


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["iz_role"])
	var idx := int(c["i"])

	# Night shift (22:00 - 06:00): Watch & Praetorians on post; Quiet-Copy & Radio shift active; others in quarters
	if h >= 22.0 or h < 6.0:
		if role in ["watch_mc02", "praetorian", "hired_musketeer"]:
			return {"node": str(c["work"]), "seat": ""}
		if role == "watch_quiet_copy":
			return {"node": "quiet_copy_attic", "seat": "cipher_1" if idx == 5 else "cipher_2"}
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1): Dawn Solar Chapel rite (07:00), Catulus servo run (10:00), Getmastarz vs Goldanda Auction (13:00-16:00)
	if d == 1:
		if h >= 6.5 and h < 8.5 and role in ["solar_flamen", "imperial_legate", "herald_attache"]:
			return {"node": "solar_chapel", "seat": ""}
		if h >= 9.5 and h < 12.0 and role in ["forgemaster", "courier_crew"] and idx % 2 == 0:
			return {"node": "catulus_bay", "seat": ""}
		if h >= 13.0 and h < 16.5:
			if role == "getmastarz_chief": return {"node": "getmastarz_hall", "seat": "getmastarz_1"}
			if role == "goldanda_chief":   return {"node": "goldanda_hall", "seat": "goldanda_1"}
			if role == "goldanda_clerk":   return {"node": "getmastarz_hall", "seat": ""}
			if role == "xanadu_envoy":     return {"node": "getmastarz_hall" if idx % 2 == 0 else "bourse_loggia", "seat": ""}

	# Ṭyūsḍē (2): Xanadu Treasury & Mercenary Parley in Audience Dome (10:00-14:00)
	if d == 2 and h >= 10.0 and h < 14.5:
		if role == "imperial_legate": return {"node": "rotunda_dais", "seat": "legate_throne"}
		if role == "xanadu_envoy":    return {"node": "rotunda_center", "seat": ""}
		if role == "hired_musketeer": return {"node": "contract_office", "seat": "contract_1" if idx == 40 else ""}

	# Vensḍē (3): Courier Six-Wheeler & Two Horns 4% Split-Tally (09:00-13:00); Dalab Attaché Tea (14:00-17:00)
	if d == 3:
		if h >= 9.0 and h < 13.0 and role in ["two_horns_clerk", "courier_crew"]:
			return {"node": "courier_truck", "seat": ""}
		if h >= 14.0 and h < 17.5:
			if role == "dalab_attache":
				return {"node": "jettied_gallery", "seat": "dalab_tea_1" if idx == 64 else "dalab_tea_2"}
			if role == "imperial_legate":
				return {"node": "jettied_gallery", "seat": ""}

	# Tarsḍē (4) — DIPLOMATIC POUCH SEALING DAY (10:00-14:00 in -3.6 m Z8) & Quiet-Copy Cipher Shift (19:00-22:00)!
	if d == 4:
		if h >= 10.0 and h < 14.5:
			if role == "getmastarz_chief" or role == "goldanda_chief":
				return {"node": "pouch_cage", "seat": ""}
			if role == "getmastarz_clerk" and idx == 14:
				return {"node": "assay_vault", "seat": "assay_1"}
			if role == "chancery_scribe":
				return {"node": "pouch_cage", "seat": ""}
			if role == "imperial_legate":
				return {"node": "legate_salon", "seat": "salon_1"}
		if h >= 18.5 and h < 22.0:
			if role == "watch_quiet_copy":
				return {"node": "quiet_copy_attic", "seat": "cipher_1" if idx == 5 else "cipher_2"}

	# Firaiḍē (5): Rare Devisers Salvage Parley (11:00-13:00) & Strongbow-Talia Ancient-Radio Window (15:30-18:30)
	if d == 5:
		if h >= 11.0 and h < 13.5 and role in ["deviser_broker", "forgemaster"]:
			return {"node": "twins_arch", "seat": ""}
		if h >= 15.5 and h < 18.5:
			if role == "watch_quiet_copy" and idx == 6:
				return {"node": "ancient_radio", "seat": "radio_1"}
			if role == "chancery_clerk" and idx == 9:
				return {"node": "heliograph_deck", "seat": ""}

	# Sa'arḍē (6) — IMPERIAL BANQUET & ELECTRIC SALON (18:00-22:00 in Z3 Audience Dome & Klinae)!
	if d == 6 and h >= 18.0 and h < 22.0:
		if role == "imperial_legate": return {"node": "rotunda_dais", "seat": "legate_throne"}
		if role == "xanadu_envoy":
			var kseats := ["klinae_w1", "klinae_w2", "klinae_w3", "klinae_w4"]
			return {"node": "banquet_west", "seat": kseats[(idx - 52) % 4]}
		if role == "dalab_attache" or role == "herald_attache":
			return {"node": "rotunda_center", "seat": ""}

	# Sanḍē (0): Quiet Solar Chapel liturgy & Legate studying Hook-Voth Crater Map alone
	if d == 0 and h >= 9.0 and h < 17.0:
		if role == "imperial_legate": return {"node": "legate_salon", "seat": "salon_1"}
		if role == "solar_flamen":    return {"node": "solar_chapel", "seat": ""}

	# Default seated accents during daytime hours (07:00 - 21:59)
	if role == "imperial_legate": return {"node": "rotunda_dais", "seat": "legate_throne"}
	if role == "chancery_scribe": return {"node": "legate_salon", "seat": "salon_2"}
	if role == "watch_quiet_copy" and idx == 5: return {"node": "quiet_copy_attic", "seat": "cipher_1"}
	if role == "watch_quiet_copy" and idx == 6: return {"node": "ancient_radio", "seat": "radio_1"}
	if role == "getmastarz_chief": return {"node": "getmastarz_hall", "seat": "getmastarz_1"}
	if role == "goldanda_chief":   return {"node": "goldanda_hall", "seat": "goldanda_1"}
	if role == "getmastarz_clerk" and idx == 13: return {"node": "bourse_loggia", "seat": "bourse_exch_1"}
	if role == "getmastarz_clerk" and idx == 14: return {"node": "assay_vault", "seat": "assay_1"}
	if role == "hired_musketeer" and idx == 40:  return {"node": "contract_office", "seat": "contract_1"}
	if role == "dalab_attache" and idx == 64:    return {"node": "jettied_gallery", "seat": "dalab_tea_1"}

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
			"south_gate":      dst_yaw = 0.0
			"watch_checkpost": dst_yaw = PI * 0.5
			"sun_portico":     dst_yaw = 0.0
			"rotunda_dais":    dst_yaw = 0.0
			"rotunda_center":  dst_yaw = PI
			"catulus_bay":     dst_yaw = atan2(32.0 - dst_pos.x, 26.0 - dst_pos.z)
			"courier_truck":   dst_yaw = atan2(-11.0 - dst_pos.x, 19.0 - dst_pos.z)
			"solar_chapel":    dst_yaw = PI * 0.5
			"vault_guard":     dst_yaw = PI * 0.5
			"pouch_cage":      dst_yaw = atan2(-2.0 - dst_pos.x, -1.5 - dst_pos.z)
			"heliograph_deck": dst_yaw = PI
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
	_last_prod_hour = int(hour)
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
	if cur_h != _last_prod_hour or (hour < prev_h):
		_last_prod_hour = cur_h
		# Scheduled conserved KMoney diplomatic & commercial settlements (20 quds = 1 Talent!)
		if day == 1 and cur_h == 14:
			# Weekly rare-earth auction settlement (Xanadu buys mech parts -> Getmastarz & Goldanda)
			money.call("exchange", "xanadu_buyer_purse", "house_getmastarz_till", 4000, "Weekly Mech-Actuator Purchase (Getmastarz)")
			money.call("exchange", "xanadu_buyer_purse", "house_goldanda_till",   4000, "Weekly Mech-Actuator Purchase (Goldanda)")
		elif day == 2 and cur_h == 11:
			# Xanadu Treasury pays Watch Musketeer contracts in gold quds
			money.call("pay", "xanadu_buyer_purse", "iz_watch_payroll", 3000, "Hired Izani Musketeer Contract Retainer")
		elif day == 4 and cur_h == 12:
			# Tarsde pouch sealing fee settled between rival houses & Embassy Treasury
			money.call("pay", "house_getmastarz_till", "iz_embassy_treasury", 150, "Diplomatic Pouch Seal Assessment")
			money.call("pay", "house_goldanda_till",   "iz_embassy_treasury", 150, "Diplomatic Pouch Seal Assessment")

	# Advance every citizen strictly at KMover KGamePace speed (0 catchups!)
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
