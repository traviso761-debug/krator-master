extends Node3D
## SEVEN-DAY LIVING SIMULATION OF MĀITI-PHĀUNTAN HERO BATHHOUSE & ARISTOCRATIC RETREAT (2026-12-30).
## Adheres strictly to Krator's shared sim & opt-in role-flag stack:
##   - 68 citizens moving strictly via KMover + KTownWalk at KGamePace speed (0 catchups!)
##   - Deterministic KSimNames ethnic names (xanadu culture)
##   - KMoney double-entry conserved accounts (maiti_bathhouse_treasury, maiti_retreat_till,
##     white_lily_cure_fund, alph_bridge_toll_chest, sulfur_contraband_purse, player_purse)
##   - KQuestFlags opt-in role registry (`core/quest/roles/maiti-phauntan-bathhouse.json`):
##     defaults to generic stranger mode (`flags = {}`), unlocking `maiti.aristocratic_retreat_pass`
##     and `maiti.heir_incognito_parley` ONLY when their registered flags are granted!
##   - 7-Day Traveling Aristocrats & Bathhouse Schedule (`Sanḍē`..`Sa'arḍē`):
##       * Manḍē (1):  Sulfur Pipe Descaling & Flashing Eye Pilgrim Dawn Bath (06:30-12:00)
##       * Ṭyūsḍē (2): Goldsmiths' Guild Launch Arrival (10:00) -> Copper-Tub Suite & Nard Loggia!
##       * Vensḍē (3): Order of the White Lily Formal Petition in Fountain Forecourt (13:00-16:00)
##       * Tarsḍē (4): Heir's Incognito Night Launch (20:30-23:30) -> Veiled Envoy in Lattice Suite!
##       * Firaiḍē (5): Pleasure-Dome & Divan Vizier's Grand Weekend Retreat Arrival (11:00-19:00)
##       * Sa'arḍē (6): Grand Aristocratic Evening Salon (18:00-22:00) + Contraband Boat (22:45)
##       * Sanḍē (0):  Departure Launches (09:30) & Quiet Steam Afternoon

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://maiti_bathhouse/mb_sim_plan.gd")
const MbWords := preload("res://maiti_bathhouse/mb_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const POLITY := "xanadu"
const CURRENCY := "qud"
const QUEST_SITE := "maiti-phauntan-bathhouse"

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var quest_flags: KQuestFlags = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 5.0 * 1440.0 + 16.5 * 60.0
var day: int = 5
var hour: float = 16.5
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var _bell_until_h := -1.0

var stocks := {
	"sulfur_cake_kg": 185.0,
	"contraband_sulfur_kg": 24.0,
	"mineral_salts_kg": 62.0,
	"lake_fish_kg": 140.0,
	"ginger_tea_cups": 120.0,
}
var sulfur_harvested_kg: float = 0.0
var route_failures: int = 0


func init_sim(parse_cli_flags := true) -> void:
	# 1. Opt-in Role-Flag Registry (defaults to generic stranger: flags = {})
	quest_flags = KQuestFlags.new()
	quest_flags.load_site(QUEST_SITE)
	if parse_cli_flags:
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

	# 3. Initialize KMoney conserved accounts (100 subunits = 1 qud)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["maiti_bathhouse_treasury", "treasury", 240000],
		["maiti_retreat_till",       "till",      85000],
		["white_lily_cure_fund",     "treasury",  52000],
		["alph_bridge_toll_chest",   "treasury",  38000],
		["sulfur_contraband_purse",  "purse",     64000],
		["player_purse",             "purse",    150000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "hot-bath"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Roster of 68 Citizens (18 staff + 10 White Lily + 16 traveling aristocrats + 24 locals/pilgrims/smugglers)
	var roster: Array[Dictionary] = [
		# --- 18 Bathhouse & Retreat Staff ---
		{"role": "bath_master", "title": "Hereditary Bath-Master of Māiti-Phāuntan", "sex": "m", "home": "tally_mid",     "work": "fountain_s",     "group": "staff"},
		{"role": "steward",     "title": "Retreat Jade-Tally Steward",               "sex": "f", "home": "tally_mid",     "work": "tally_mid",      "group": "staff"},
		{"role": "steward",     "title": "Gatehouse Registry Clerk",                 "sex": "m", "home": "gatehouse_mid", "work": "gatehouse_mid",  "group": "staff"},
	]
	var att_works := ["hammam_w", "hammam_e", "hammam_n", "vestibule_mid", "caldarium_mid", "tepidarium_w"]
	for ai in 6:
		roster.append({
			"role": "attendant", "title": "Hammam Scrubber & Towel-Bearer" if ai < 4 else "Samovar Tea-Server",
			"sex": "f" if ai % 2 == 1 else "m", "home": att_works[ai], "work": "samovar_mid" if ai >= 4 else att_works[ai], "group": "staff",
		})
	var wtr_works := ["wardrobe_mid", "dulcimer_mid", "emerald_mid", "copper_mid"]
	for wi in 4:
		roster.append({
			"role": "waiter", "title": "Retreat Sorbet & Linen Attendant",
			"sex": "f" if wi % 2 == 0 else "m", "home": wtr_works[wi], "work": wtr_works[wi], "group": "staff",
		})
	for mi in 2:
		roster.append({
			"role": "musician", "title": "Hammered Dulcimer Master" if mi == 0 else "Lake-Reed Flute Player",
			"sex": "f" if mi == 0 else "m", "home": "dulcimer_dais", "work": "dulcimer_dais", "group": "staff",
		})
	var plm_works := ["valve_mid", "cistern_mid", "sluice_mid"]
	for pi in 3:
		roster.append({
			"role": "plumber", "title": "Hypocaust Sinter-Plumber" if pi < 2 else "Spring-Head Stoker",
			"sex": "m", "home": plm_works[pi], "work": plm_works[pi], "group": "staff",
		})

	# --- 10 Order of the White Lily ---
	roster.append({"role": "lily_prior", "title": "White Lily Prior Petitioner", "sex": "f", "home": "cloister_mid", "work": "cure_w", "group": "lily"})
	for li in 4:
		roster.append({
			"role": "lily_monk", "title": "White Lily Healer-Monk",
			"sex": "m" if li % 2 == 0 else "f",
			"home": "cloister_mid", "work": "cure_e" if li < 2 else ("dispensary_mid" if li == 2 else "petition_mid"),
			"group": "lily",
		})
	for pti in 5:
		roster.append({
			"role": "patient", "title": "Qiblai & Erehwon Convalescent Patient",
			"sex": "f" if pti % 2 == 0 else "m",
			"home": "cloister_mid", "work": "cure_w" if pti < 3 else "cloister_mid",
			"group": "lily",
		})

	# --- 16 Traveling Aristocratic Guests (3 Scheduled Delegations!) ---
	# Delegation A (5): Goldsmiths' Guild Syndic & Retinue (Tue-Wed)
	roster.append({"role": "guild_syndic", "title": "Erehwon Goldsmiths' Guild Syndic", "sex": "m", "home": "copper_mid", "work": "dulcimer_mid", "group": "deleg_a"})
	for gi in 2:
		roster.append({"role": "noble_guest", "title": "Goldsmiths' Guild Kin", "sex": "f" if gi == 0 else "m", "home": "copper_mid", "work": "copper_mid", "group": "deleg_a"})
	for ai2 in 2:
		roster.append({"role": "askari", "title": "Syndic's Askari Escort", "sex": "m", "home": "gatehouse_mid", "work": "quay_palanquin" if ai2 == 0 else "gatehouse_mid", "group": "deleg_a"})

	# Delegation B (8): Divan Vizier's Deputy & Pleasure-Dome Courtier Party (Fri-Sun)
	roster.append({"role": "vizier",      "title": "Grand Divan Vizier's Deputy",   "sex": "m", "home": "emerald_mid", "work": "dulcimer_mid", "group": "deleg_b"})
	roster.append({"role": "courtier",    "title": "Pleasure-Dome Court Poet",      "sex": "f", "home": "emerald_mid", "work": "dulcimer_mid", "group": "deleg_b"})
	roster.append({"role": "courtier",    "title": "Pleasure-Dome Court Singer",    "sex": "f", "home": "emerald_mid", "work": "parley_mid",   "group": "deleg_b"})
	roster.append({"role": "magnate",     "title": "Erehwon Silk & Sulfur Magnate", "sex": "m", "home": "emerald_mid", "work": "dulcimer_mid", "group": "deleg_b"})
	roster.append({"role": "chamberlain", "title": "Sultan's Court Chamberlain",    "sex": "m", "home": "tally_mid",   "work": "emerald_mid",  "group": "deleg_b"})
	roster.append({"role": "chamberlain", "title": "Retreat Steward-Scribe",        "sex": "f", "home": "wardrobe_mid","work": "parley_mid",   "group": "deleg_b"})
	for ai3 in 2:
		roster.append({"role": "askari", "title": "Divan Vizier's Askari Guard", "sex": "m", "home": "gatehouse_mid", "work": "quay_bell" if ai3 == 0 else "guard_bot", "group": "deleg_b"})

	# Delegation C (3): Veiled Envoy from the Heir's Seat (Gihon/Pher) — Incognito Thu Night-Sat Dawn!
	roster.append({"role": "veiled_envoy", "title": "Veiled Envoy of the Heir's Seat", "sex": "f", "home": "lattice_inner", "work": "lattice_inner", "group": "deleg_c"})
	roster.append({"role": "envoy_aide",   "title": "Discreet Gihon Household Aide",   "sex": "m", "home": "lattice_outer", "work": "lattice_outer", "group": "deleg_c"})
	roster.append({"role": "envoy_aide",   "title": "Veiled Envoy's Retainer",         "sex": "f", "home": "lattice_outer", "work": "lattice_inner", "group": "deleg_c"})

	# --- 24 Local Bathers, Boatmen, Pilgrims, Scrapers, Tollmen & Night Smugglers ---
	var loc_works := ["quay_pier", "quay_bell", "ghat_steps", "sinter_mid", "fountain_s", "hammam_w", "hammam_e", "samovar_mid"]
	for bi in 8:
		roster.append({
			"role": "boatman", "title": "Lake Erehwon Launch Boatman" if bi < 4 else "Māiti-Phāuntan Townsman Bather",
			"sex": "m" if bi % 3 != 2 else "f", "home": loc_works[bi], "work": loc_works[bi], "group": "local",
		})
	for pgi in 6:
		roster.append({
			"role": "pilgrim", "title": "Flashing Eye Lustral Pilgrim",
			"sex": "f" if pgi % 2 == 1 else "m",
			"home": "ghat_steps", "work": "ghat_steps" if pgi < 3 else "fountain_s", "group": "pilgrim",
		})
	for sci in 6:
		roster.append({
			"role": "scraper", "title": "Opaline Sinter & Sulfur Scraper",
			"sex": "m" if sci % 3 != 1 else "f",
			"home": "shore_rocks", "work": "sinter_mid" if sci < 3 else "plunge_mid", "group": "local",
		})
	for ti in 2:
		roster.append({
			"role": "tollman", "title": "Ālph Bridgehead Toll-Clerk",
			"sex": "m" if ti == 0 else "f", "home": "toll_booth", "work": "toll_booth", "group": "local",
		})
	for smi in 2:
		roster.append({
			"role": "smuggler", "title": "Dark-Cloaked Night Sulfur Buyer",
			"sex": "m", "home": "shore_rocks", "work": "shore_rocks", "group": "smuggler",
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "mb_%02d_%s" % [i, str(spec["role"])]
		var status := "noble" if str(spec["role"]) in ["vizier", "magnate", "courtier", "guild_syndic", "veiled_envoy", "noble_guest", "bath_master"] else "common"
		var nrec: Dictionary = KSimNames.draw_person(
			"maiti_bathhouse", cid, "xanadu", str(spec["sex"]), status, {}, 6200 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"mb_role": str(spec["role"]),
			"group": str(spec["group"]),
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


## Strict opt-in role-flag resolution: defaults to generic stranger dialogue when flags = {}!
func resolve_steward_dialogue() -> Dictionary:
	var key := quest_flags.resolve_dialogue_key("maiti.aristocratic_retreat_pass") if quest_flags != null else "steward_generic_bather"
	var unlocked := quest_flags.can_trigger("maiti.aristocratic_retreat_pass") if quest_flags != null else false
	return {"key": key, "unlocked": unlocked, "text": MbWords.dialogue(key)}


func resolve_envoy_dialogue() -> Dictionary:
	var key := quest_flags.resolve_dialogue_key("maiti.heir_incognito_parley") if quest_flags != null else "envoy_generic_dismissal"
	var unlocked := quest_flags.can_trigger("maiti.heir_incognito_parley") if quest_flags != null else false
	return {"key": key, "unlocked": unlocked, "text": MbWords.dialogue(key)}


func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Bather"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("mb_role", "attendant"))
	if role == "steward":
		var sd := resolve_steward_dialogue()
		return ["%s — %s" % [nm, ttl], str(sd["text"])]
	if role == "veiled_envoy":
		var ed := resolve_envoy_dialogue()
		return ["%s — %s" % [nm, ttl], str(ed["text"])]
	return ["%s — %s" % [nm, ttl], MbWords.talk(role)]


## Cross-Zone Link #2 helper: Mooring Bell calls Retreat Steward & musicians to welcome launch arrivals!
func summon_launch_welcome() -> String:
	_bell_until_h = hour + 1.5
	var who := ""
	for c: Dictionary in citizens:
		if str(c["mb_role"]) == "steward" and who == "":
			who = str(c["person_name"])
			_route_citizen(c, "gatehouse_mid", "", false)
		elif str(c["mb_role"]) == "musician":
			_route_citizen(c, "dulcimer_dais", "mus_1" if int(c["i"]) % 2 == 0 else "mus_2", false)
	return who


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["mb_role"])
	var grp := str(c["group"])
	var idx := int(c["i"])

	# Cross-Zone Link #2: Launch bell response
	if h <= _bell_until_h:
		if role == "musician":
			return {"node": "dulcimer_dais", "seat": "mus_1" if idx % 2 == 0 else "mus_2"}
		if role == "steward" and idx == 1:
			return {"node": "gatehouse_mid", "seat": ""}

	# --- Scheduled 7-Day Bathhouse & Traveling Aristocrat Spectacles ---

	# 1. Manḍē (1) 06:30-12:00: Sulfur Pipe Descaling & Flashing Eye Pilgrim Dawn Bath!
	if d == 1 and h >= 6.5 and h < 12.0:
		if role == "plumber":
			return {"node": "valve_mid" if idx % 2 == 0 else "cistern_mid", "seat": ""}
		if role == "pilgrim":
			return {"node": "ghat_steps" if idx % 2 == 0 else "sinter_mid", "seat": ""}

	# 2. Ṭyūsḍē (2) 10:00-18:00: Goldsmiths' Guild Launch Arrival -> Copper-Tub Suite & Nard Loggia!
	if d == 2 and h >= 10.0 and h < 18.0 and grp == "deleg_a":
		if h < 11.5:
			return {"node": "quay_pier" if role == "guild_syndic" else "quay_palanquin", "seat": ""}
		if role == "guild_syndic":
			return {"node": "dulcimer_mid", "seat": "nard_1"}
		if role == "noble_guest":
			return {"node": "copper_mid", "seat": "cop_1" if idx % 2 == 0 else "cop_2"}
		return {"node": "gatehouse_mid", "seat": ""}

	# 3. Vensḍē (3) 13:00-16:00: White Lily Formal Petition Confrontation in Fountain Forecourt!
	if d == 3 and h >= 13.0 and h < 16.0:
		if role in ["lily_prior", "lily_monk", "bath_master"]:
			return {"node": "fountain_s" if role in ["lily_prior", "bath_master"] else "fountain_e", "seat": ""}

	# 4. Tarsḍē (4) 20:30-23:45: Heir's Incognito Night Launch -> Veiled Envoy in Harem Lattice Suite!
	if d == 4 and h >= 20.5:
		if grp == "deleg_c":
			if h < 21.25:
				return {"node": "quay_pier" if role == "veiled_envoy" else "ramp_top", "seat": ""}
			if role == "veiled_envoy":
				return {"node": "lattice_inner", "seat": "lat_1"}
			return {"node": "lattice_outer" if idx % 2 == 0 else "lattice_inner", "seat": "lat_2" if idx % 2 == 1 else ""}

	# 5. Firaiḍē (5) 11:00-20:00: Pleasure-Dome & Vizier's Grand Weekend Retreat Salon + Dusk Observatory!
	if d == 5 and h >= 11.0 and h < 20.0:
		if grp == "deleg_b":
			if h >= 18.5 and role == "courtier" and idx % 2 == 0:
				return {"node": "stargazing_mid", "seat": ""}
			if h >= 18.5 and role == "chamberlain" and idx % 2 == 1:
				return {"node": "stargazing_mid", "seat": ""}
			if role == "vizier":
				return {"node": "dulcimer_mid", "seat": "nard_1"}
			if role == "magnate":
				return {"node": "dulcimer_mid", "seat": "nard_2"}
			if role == "courtier":
				return {"node": "dulcimer_mid", "seat": "nard_3" if idx % 2 == 0 else "nard_4"}
			if role == "chamberlain":
				return {"node": "parley_mid", "seat": "parley_1" if idx % 2 == 0 else "parley_2"}
			return {"node": "gatehouse_mid", "seat": ""}
		if role == "musician":
			return {"node": "dulcimer_dais", "seat": "mus_1" if idx % 2 == 0 else "mus_2"}

	# 6. Sa'arḍē (6) 18:00-23:30: Grand Aristocratic Evening Salon + 22:45 Contraband Sulfur Boat!
	if d == 6 and h >= 18.0:
		if role == "smuggler" and h >= 22.0:
			return {"node": "cave_ledge" if idx % 2 == 0 else "sluice_mid", "seat": ""}
		if grp == "deleg_b" and h < 22.5:
			if role == "vizier":
				return {"node": "dulcimer_mid", "seat": "nard_1"}
			if role == "magnate":
				return {"node": "dulcimer_mid", "seat": "nard_2"}
			if role == "courtier":
				return {"node": "parley_mid", "seat": "parley_1" if idx % 2 == 0 else "parley_2"}
		if role == "musician" and h < 22.5:
			return {"node": "dulcimer_dais", "seat": "mus_1" if idx % 2 == 0 else "mus_2"}

	# 7. Sanḍē (0) 09:00-11:00: Aristocratic Departure Launches at Noble Quay!
	if d == 0 and h >= 9.0 and h < 11.0 and grp in ["deleg_a", "deleg_b"]:
		return {"node": "quay_pier" if idx % 2 == 0 else "quay_bell", "seat": ""}

	# Nighttime resting / quiet hours (22:00 - 06:00)
	if h >= 22.0 or h < 6.0:
		if role == "veiled_envoy":
			return {"node": "lattice_inner", "seat": "lat_1"}
		if role == "vizier":
			return {"node": "emerald_mid", "seat": "em_1"}
		if role == "guild_syndic":
			return {"node": "copper_mid", "seat": "cop_1"}
		return {"node": str(c["home"]), "seat": ""}

	# Ordinary daytime bathhouse life: seated musicians, hammam bathers, tea drinkers, White Lily cloister!
	if role == "musician":
		return {"node": "dulcimer_dais", "seat": "mus_1" if idx % 2 == 0 else "mus_2"}
	if role == "patient":
		var pi_s := idx % 3
		return {"node": "cloister_mid", "seat": "lily_%d" % (pi_s + 1)}
	if role == "boatman" and idx >= 48 and idx <= 51:
		return {"node": "samovar_mid", "seat": "tea_%d" % (idx - 47)}
	if role == "pilgrim" and idx >= 55 and idx <= 58:
		return {"node": "hammam_w" if idx < 57 else "hammam_e", "seat": "ham_%d" % (idx - 54)}
	if role == "veiled_envoy":
		return {"node": "lattice_inner", "seat": "lat_1"}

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
			"quay_pier":     dst_yaw = 0.0
			"fountain_s":    dst_yaw = PI
			"hammam_w":      dst_yaw = PI * 0.5
			"hammam_e":      dst_yaw = -PI * 0.5
			"valve_mid":     dst_yaw = PI
			"cave_ledge":    dst_yaw = 0.0
			"tally_mid":     dst_yaw = 0.0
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
		if cur_h in [8, 14, 20]:
			stocks["sulfur_cake_kg"] = float(stocks["sulfur_cake_kg"]) + 1.8
			sulfur_harvested_kg += 1.8
		if day == 2 and cur_h == 11:
			money.call("exchange", "maiti_retreat_till", "maiti_bathhouse_treasury", 18000, "Tyusde Goldsmiths' Guild suite tariff")
		if day == 5 and cur_h == 14:
			money.call("exchange", "maiti_retreat_till", "maiti_bathhouse_treasury", 32000, "Firaide Vizier & Pleasure-Dome weekend suite tariff")
		if day == 6 and cur_h == 23:
			money.call("exchange", "sulfur_contraband_purse", "maiti_bathhouse_treasury", 4500, "Sa'arde off-ledger sea-cave sulfur payout")
			stocks["contraband_sulfur_kg"] = maxf(0.0, float(stocks["contraband_sulfur_kg"]) - 4.0)

	# Advance every citizen strictly at KMover pace (0 catchups!)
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
