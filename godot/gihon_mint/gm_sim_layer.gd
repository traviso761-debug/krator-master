extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE (2026-12-30).
## Adheres strictly to Krator's shared sim & opt-in role-flag contracts:
##   - 76 citizens moving strictly via KMover + KTownWalk at KGamePace speed (0 catchups!)
##   - Deterministic KSimNames ethnic names (xanadu / highland-north musketeers)
##   - KMoney double-entry sovereign Mint accounting ("qud" = 4.00 g gold, 250 quds/kg, 20 quds = 1 Talent)
##     with conserved mint bullion -> struck qud ledger (`gihon_imperial_treasury`, `gihon_heirs_privy_purse`,
##     `gihon_mint_operating`, `gihon_musketeer_payroll`, `player_purse`)
##   - KQuestFlags (`core/quest/roles/gihon-forbidden-mint.json`): defaults to generic stranger (`flags = {}`),
##     strictly gating `gihon.heir_private_audience`, `gihon.mint_bullion_audit`, `gihon.askari_garrison_dispatch`,
##     enforcing `forbids: ["event.gihon_mint_fugitive"]`, and granting `event.gihon_mint_seal_verified` in-world!
##   - 7-Day Xanadui Calendar (Sanḍē..Sa'arḍē) + Live Cross-Zone Vault Alarm Garrison Muster!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const SimPlan := preload("res://gihon_mint/gm_sim_plan.gd")
const GmWords := preload("res://gihon_mint/gm_words.gd")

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
var clock_min := 2.0 * 1440.0 + 10.5 * 60.0
var day: int = 2
var hour: float = 10.5
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var _alarm_until_h: float = -1.0
var alarm_muster_count: int = 0
var route_failures: int = 0

## Conserved physical bullion, Lightwall opal & struck qud minting stocks (4 g/qud = 250 quds/kg!)
var stocks := {
	"strongwall_gold_kg": 48.0,      # uncoined clean-smelt Strongwall bullion
	"struck_qud_coins": 2400,        # struck 4.00 g sovereign gold qud coins
	"fifth_gold_kg": 9.6,            # Sultan's 20% Fifth reserve
	"lightwall_opal_kg": 64.0,       # assessed Lightwall fire-opals
	"oil_licence_barrels": 42.0,     # 8% oil-licence fuel feeding Mint dynamo
	"vault_chute_drops": 0,          # fresh coin bags dropped from Screw-Press to Bullion Vault
}
var mint_batches_done: int = 0


func init_sim(apply_cli := true) -> void:
	# 1. Opt-in role flags (default flags = {} -> generic stranger mode!)
	quest_flags = KQuestFlags.new()
	quest_flags.load_site("gihon-forbidden-mint")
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

	# 3. Initialize KMoney conserved accounts (100 subunits = 1 qud; 20 qud = 1 Izani Talent)
	money = KMoney.new({
		"qud":    {"name": "Gihon Gold Qud (4 g)", "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent",         "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["gihon_imperial_treasury", "treasury", 600000],
		["gihon_heirs_privy_purse", "treasury", 240000],
		["gihon_mint_operating",    "till",     160000],
		["gihon_musketeer_payroll", "till",      90000],
		["player_purse",            "purse",    120000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "gihon"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	player_inv = KInventory.new(18.0)

	# 4. Roster of 76 Citizens (16 Heir's Court + 18 Mint/Assessors + 24 Garrison + 18 Golden Tears/Envoys)
	var roster: Array[Dictionary] = [
		# --- 16 Heir's Household, Court & Monastic Envoys
		{"role": "heir",             "npc_key": "npc:sultan_heir",      "title": "Sultan's Heir of Xanadu",         "cult": "xanadu", "sex": "m", "home": "privy_study",   "work": "throne_dais"},
		{"role": "heir_chamberlain", "npc_key": "npc:heir_chamberlain", "title": "Heir's Palace Chamberlain",       "cult": "xanadu", "sex": "m", "home": "screen_loggia", "work": "screen_loggia"},
	]
	var court_works := ["throne_mid", "throne_mid", "privy_study", "upper_gallery", "screen_loggia", "garden_fountain"]
	for ci in 5:
		roster.append({
			"role": "courtier", "title": "Imperial Courtier" if ci < 3 else "Privy Palace Scribe",
			"cult": "xanadu", "sex": "f" if ci % 2 == 0 else "m",
			"home": court_works[ci], "work": court_works[ci],
		})
	for si in 4:
		roster.append({
			"role": "palace_servant", "title": "Palace Water-Court Attendant",
			"cult": "xanadu", "sex": "f" if si % 2 == 1 else "m",
			"home": "garden_fountain" if si < 2 else "throne_mid",
			"work": "garden_fountain" if si < 2 else "screen_loggia",
		})
	for mw in 3:
		roster.append({
			"role": "monk_white", "title": "White Lily Monastery Envoy",
			"cult": "xanadu", "sex": "f" if mw == 1 else "m",
			"home": "envoys_tea", "work": "envoys_tea",
		})
	for mv in 2:
		roster.append({
			"role": "monk_violet", "title": "Violet Storm Monastery Envoy",
			"cult": "xanadu", "sex": "m" if mv == 0 else "f",
			"home": "envoys_tea", "work": "envoys_tea",
		})

	# --- 18 Royal Mint & Fifth Assessors
	roster.append({"role": "master_assayer", "npc_key": "npc:master_assayer", "title": "Master Assayer of the Fifth", "cult": "xanadu", "sex": "m", "home": "assay_scales", "work": "assay_scales"})
	for ai in 3:
		roster.append({
			"role": "assessor", "title": "Mint Magistrate" if ai == 0 else "Fifth Bullion Assessor",
			"cult": "xanadu", "sex": "f" if ai == 2 else "m",
			"home": "tribunal_mid" if ai == 0 else ("assay_cloister" if ai == 1 else "assay_scales"),
			"work": "tribunal_mid" if ai == 0 else ("assay_cloister" if ai == 1 else "assay_scales"),
		})
	var mint_posts := [
		"mint_rollers", "mint_rollers", "mint_cutter", "mint_cutter",
		"mint_furnace", "mint_furnace", "mint_furnace", "mint_vats",
		"mint_vats", "mint_press", "mint_press", "vault_gold",
	]
	var mint_titles := [
		"Strip Roller", "Strip Roller", "Blank Cutter", "Blank Cutter",
		"Crucible Smelter", "Annealing Smith", "Charcoal Bellowsman", "Blanching Vatman",
		"Blanching Vatman", "Screw-Press Striker", "Coin Countermarker", "Vault Bullion Tallyman",
	]
	for mi in 12:
		roster.append({
			"role": "mint_smith", "title": mint_titles[mi],
			"cult": "xanadu", "sex": "f" if mi in [2, 8, 11] else "m",
			"home": mint_posts[mi], "work": mint_posts[mi],
		})
	for ei in 2:
		roster.append({
			"role": "engineer", "title": "8% Oil-Licence Dynamo Engineer",
			"cult": "xanadu", "sex": "m" if ei == 0 else "f",
			"home": "dynamo_mid", "work": "dynamo_mid",
		})

	# --- 24 Fortress Garrison (1 Captain + 13 Askari + 10 Hired Northern Musketeers)
	roster.append({"role": "garrison_captain", "npc_key": "npc:garrison_captain", "title": "Askari Gate & Garrison Captain", "cult": "xanadu", "sex": "m", "home": "north_gate", "work": "north_gate"})
	var ask_posts := [
		"north_bridge", "north_bridge", "north_gate", "parade_n", "parade_center",
		"parade_w", "parade_s", "south_gate", "mint_vest", "vault_stair_top",
		"vault_gold", "vault_opals", "commandant_mid",
	]
	for ki in 13:
		roster.append({
			"role": "askari", "title": "Gihon Citadel Askari",
			"cult": "xanadu", "sex": "m" if ki % 4 != 3 else "f",
			"home": "barracks_w" if ki < 7 else "commandant_mid",
			"work": ask_posts[ki],
		})
	var musk_posts := [
		"rampart_s", "rampart_s", "rampart_s", "rampart_s", "rampart_se",
		"rampart_e", "rampart_e", "rampart_w", "barracks_w", "screen_loggia",
	]
	for ui in 10:
		roster.append({
			"role": "musketeer", "title": "Hired Northern Musketeer",
			"cult": "xanadu", "sex": "m" if ui % 5 != 4 else "f",
			"home": "barracks_w", "work": musk_posts[ui],
		})

	# --- 18 Golden Tears HQ & Visiting Bullion Envoys
	var tears_posts := ["tears_cipher", "tears_cipher", "tears_cipher", "tears_cipher", "tears_vest", "dovecote_mid", "dovecote_mid", "commandant_mid"]
	for ti in 8:
		roster.append({
			"role": "tears_clerk", "title": "Golden Tears Cipher Clerk" if ti < 5 else "Golden Tears Pigeon Handler",
			"cult": "xanadu", "sex": "f" if ti % 2 == 0 else "m",
			"home": tears_posts[ti], "work": tears_posts[ti],
		})
	for wi in 6:
		roster.append({
			"role": "wagoner", "title": "Strongwall Gold Wagoner" if wi < 3 else "Lightwall Opal Carrier",
			"cult": "xanadu", "sex": "m" if wi % 3 != 2 else "f",
			"home": "parade_n", "work": "parade_n" if wi < 3 else "parade_s",
		})
	for pi in 4:
		roster.append({
			"role": "petitioner", "title": "Coin-Exchange Factor" if pi < 2 else "Assay Court Petitioner",
			"cult": "xanadu", "sex": "f" if pi % 2 == 1 else "m",
			"home": "assay_cloister", "work": "assay_cloister" if pi < 2 else "tribunal_mid",
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "gm_%02d_%s" % [i, str(spec["role"])]
		var nrec: Dictionary = KSimNames.draw_person(
			"gihon_mint", cid, str(spec["cult"]), str(spec["sex"]),
			"noble" if str(spec["role"]) in ["heir", "heir_chamberlain", "courtier", "master_assayer"] else "common",
			{}, 5200 + i, "xanadu"
		)
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"gm_role": str(spec["role"]),
			"npc_key": str(spec.get("npc_key", "")),
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", spec["cult"])),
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


## Opt-In Role-Flag Dialogue Resolver (core/quest/roles/gihon-forbidden-mint.json).
## Returns exact role-gated dialogue key when KQuestFlags.can_trigger(gate) is true,
## and ALWAYS falls back to generic stranger dialogue when flags = {} or fugitive flag is active!
func dialogue_key_for_role(role: String) -> String:
	if quest_flags != null:
		if role == "heir_chamberlain":
			return quest_flags.resolve_dialogue_key("gihon.heir_private_audience")
		if role == "master_assayer":
			return quest_flags.resolve_dialogue_key("gihon.mint_bullion_audit")
		if role == "garrison_captain":
			return quest_flags.resolve_dialogue_key("gihon.askari_garrison_dispatch")
	return role


func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Citizen"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("gm_role", "petitioner"))
	var dkey := dialogue_key_for_role(role)
	var line := GmWords.talk(dkey)
	if quest_flags != null and quest_flags.has_flag("event.gihon_mint_fugitive") and role in ["heir_chamberlain", "master_assayer", "garrison_captain"]:
		line = GmWords.talk("fugitive_warning")
	return ["%s — %s" % [nm, ttl], line]


## Conserved Mint Bullion -> Struck 4.00 g Gold Qud Accounting (250 quds/kg, 20% Sultan's Fifth!)
## Every kg of gold minted cleanly transfers 250 qud (25,000 subunits) inside KMoney without leaking value.
func mint_qud_batch(gold_kg := 0.20, to_vault := true) -> Dictionary:
	if float(stocks["strongwall_gold_kg"]) < gold_kg or float(stocks["oil_licence_barrels"]) < 0.05:
		return {"ok": false, "quds": 0}
	var gross_quds := int(round(gold_kg * 250.0))       # 0.20 kg * 250 = 50 quds (4 g each)
	var fifth_quds := int(round(float(gross_quds) * 0.20))
	var net_quds := gross_quds - fifth_quds
	stocks["strongwall_gold_kg"] = float(stocks["strongwall_gold_kg"]) - gold_kg
	stocks["fifth_gold_kg"] = float(stocks["fifth_gold_kg"]) + gold_kg * 0.20
	stocks["oil_licence_barrels"] = float(stocks["oil_licence_barrels"]) - 0.05
	stocks["struck_qud_coins"] = int(stocks["struck_qud_coins"]) + gross_quds
	if to_vault:
		stocks["vault_chute_drops"] = int(stocks["vault_chute_drops"]) + 1
	# Conserved KMoney movement: mint operating disburses Fifth to Privy Purse & net coin to Imperial Treasury
	if int(money.call("balance", "gihon_mint_operating")) >= gross_quds * 100:
		money.call("exchange", "gihon_mint_operating", "gihon_heirs_privy_purse", fifth_quds * 100, "Sultan Fifth (20%) Mint Cut")
		money.call("exchange", "gihon_mint_operating", "gihon_imperial_treasury", net_quds * 100, "Struck 4g Gold Qud Batch to Vault")
	mint_batches_done += 1
	return {"ok": true, "quds": gross_quds, "fifth": fifth_quds, "vault_drops": int(stocks["vault_chute_drops"])}


## Cross-Zone Link #3: Vault Alarm Bell -> Dispatches live Askari & Musketeers to Vault Stairwell!
func trigger_vault_alarm() -> int:
	_alarm_until_h = hour + 1.5
	var n := 0
	for c: Dictionary in citizens:
		var role := str(c["gm_role"])
		if role == "askari" or (role == "musketeer" and int(c["i"]) % 2 == 0):
			var tgt := "vault_stair_top" if n < 6 else "parade_w"
			_route_citizen(c, tgt, "", false)
			n += 1
	alarm_muster_count = n
	return n


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["gm_role"])
	var idx := int(c["i"])

	# Active Vault Alarm override (Cross-Zone Link #3)
	if _alarm_until_h > 0.0 and h <= _alarm_until_h and (role == "askari" or (role == "musketeer" and idx % 2 == 0)):
		return {"node": "vault_stair_top" if idx % 3 != 0 else "parade_w", "seat": ""}

	# Night watch (21:30 - 06:00)
	if h >= 21.5 or h < 6.0:
		if role == "askari" or role == "musketeer":
			return {"node": str(c["work"]), "seat": ""}
		if role == "tears_clerk" and idx % 2 == 0:
			return {"node": "tears_cipher", "seat": "cipher_1" if idx % 4 == 0 else "cipher_2"}
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 08:00-13:00: Strongwall Gold & Lightwall Opal Intake!
	if d == 1 and h >= 8.0 and h < 13.0:
		if role == "wagoner":
			return {"node": "parade_n" if idx % 2 == 0 else "assay_cloister", "seat": ""}
		if role == "master_assayer":
			return {"node": "assay_scales", "seat": "assay_1"}
		if role == "assessor" and idx == 19:
			return {"node": "assay_scales", "seat": "assay_2"}

	# Ṭyūsḍē (2) 07:30-17:00: Full 5-Stage Qud Coining Shift + Heir Watching from Mint Overlook!
	if d == 2 and h >= 7.5 and h < 17.0:
		if role == "heir":
			return {"node": "mint_overlook", "seat": ""}
		if role == "courtier" and idx == 2:
			return {"node": "mint_overlook", "seat": ""}
		if role == "monk_white":
			return {"node": "envoys_tea", "seat": "tea_1" if idx == 11 else ("tea_2" if idx == 12 else "")}
		if role == "monk_violet":
			return {"node": "envoys_tea", "seat": "tea_3" if idx == 14 else "tea_4"}
		if role == "tears_clerk" and idx == 58:
			return {"node": "tears_cipher", "seat": "cipher_1"}
		if role == "tears_clerk" and idx == 59:
			return {"node": "tears_cipher", "seat": "cipher_2"}
		if role == "assessor" and idx == 17:
			return {"node": "tribunal_mid", "seat": "mag_1"}

	# Vensḍē (3) 10:00-15:00: Sultan's Heir's Public Audience & Monastic Council in Throne Hall!
	if d == 3 and h >= 10.0 and h < 15.0:
		if role == "heir":
			return {"node": "throne_dais", "seat": "heir_throne"}
		if role == "courtier" and idx >= 2 and idx <= 5:
			var seats_c := ["divan_n1", "divan_n2", "divan_s1", "divan_s2"]
			return {"node": "throne_mid", "seat": seats_c[idx - 2]}
		if role == "monk_white" or role == "monk_violet":
			return {"node": "throne_mid", "seat": ""}

	# Tarsḍē (4) 13:00-16:30: Trial of the Pyx, Active Public Coin-Exchange Counter & Mint Magistrate Tribunal!
	if d == 4 and h >= 13.0 and h < 16.5:
		if role == "master_assayer":
			return {"node": "assay_scales", "seat": "assay_1"}
		if role == "assessor" and idx == 17:
			return {"node": "tribunal_mid", "seat": "mag_1"}
		if role == "assessor" and idx == 18:
			return {"node": "assay_cloister", "seat": ""} # Moneychanger clerk behind counter (slot 0)!
		if role == "assessor" and idx == 19:
			return {"node": "assay_scales", "seat": "assay_2"}
		if role == "petitioner":
			return {"node": "assay_cloister" if idx % 2 == 0 else "tribunal_mid", "seat": ""}

	# Firaiḍē (5) 07:30-11:30: Armed Coin-Convoy Dispatch; 12:00-18:00: Commandant's South Rampart Inspection!
	if d == 5 and h >= 7.5 and h < 11.5:
		if role == "wagoner":
			return {"node": "north_gate" if idx % 2 == 0 else "parade_n", "seat": ""}
		if role == "musketeer" and idx % 2 == 0:
			return {"node": "north_bridge", "seat": ""}
	if d == 5 and h >= 12.0 and h < 18.0:
		if role == "garrison_captain":
			return {"node": "rampart_s", "seat": ""}

	# Sa'arḍē (6) 18:00-22:00: Evening Chahar-Bagh Reception & Night Cipher Shift!
	if d == 6 and h >= 18.0 and h < 22.0:
		if role == "heir" or role == "courtier":
			return {"node": "garden_fountain", "seat": ""}
		if role == "monk_white":
			return {"node": "envoys_tea", "seat": "tea_1" if idx == 11 else ("tea_2" if idx == 12 else "")}
		if role == "monk_violet":
			return {"node": "envoys_tea", "seat": "tea_3" if idx == 14 else "tea_4"}
		if role == "tears_clerk":
			return {"node": "tears_cipher", "seat": "cipher_1" if idx == 58 else ("cipher_2" if idx == 59 else "")}

	# Sanḍē (0): Quiet Dual-Desk Study for the Heir!
	if d == 0 and h >= 9.0 and h < 17.0:
		if role == "heir":
			return {"node": "privy_study", "seat": "study_2"}
		if role == "courtier" and idx == 2:
			return {"node": "privy_study", "seat": "study_1"}

	# Default seated accents on ordinary weekdays
	if role == "heir" and h >= 9.0 and h < 18.0:
		return {"node": "throne_dais", "seat": "heir_throne"}
	if role == "monk_white" and idx == 11:
		return {"node": "envoys_tea", "seat": "tea_1"}
	if role == "monk_violet" and idx == 14:
		return {"node": "envoys_tea", "seat": "tea_3"}
	if role == "tears_clerk" and idx == 58:
		return {"node": "tears_cipher", "seat": "cipher_1"}
	if role == "assessor" and idx == 17:
		return {"node": "tribunal_mid", "seat": "mag_1"}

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
		if target_node == "assay_cloister":
			var a_slots: Array = SimPlan.STATION_SLOTS["assay_cloister"]
			dst_pos = a_slots[0] as Vector3 if str(c["gm_role"]) == "assessor" else a_slots[1 + (idx % 2)] as Vector3
			dst_yaw = 0.0 if str(c["gm_role"]) == "assessor" else PI
		elif target_node == "north_bridge":
			var b_slots: Array = SimPlan.STATION_SLOTS["north_bridge"]
			dst_pos = b_slots[idx % 2] as Vector3
			dst_yaw = PI
		elif target_node == "screen_loggia":
			var s_role := str(c["gm_role"])
			if s_role == "heir_chamberlain":
				dst_pos = Vector3(21.4, 2.4, -3.5)
				dst_yaw = -PI * 0.5
			elif s_role == "musketeer":
				dst_pos = Vector3(21.6, 2.4, 3.6)
				dst_yaw = -PI * 0.5
			else:
				dst_pos = Vector3(20.4, 2.4, 6.2)
				dst_yaw = -PI * 0.5
		else:
			dst_pos = _slot_pos(target_node, idx)
			match target_node:
				"north_gate":    dst_yaw = PI
				"north_bridge":  dst_yaw = PI
				"screen_loggia": dst_yaw = -PI * 0.5
				"mint_overlook": dst_yaw = -PI * 0.5
				"mint_press":    dst_yaw = atan2(-30.5 - dst_pos.x, 0.0 - dst_pos.z)
				"assay_scales":  dst_yaw = atan2(-34.0 - dst_pos.x, -27.0 - dst_pos.z)
				"tribunal_mid":  dst_yaw = -PI * 0.5
				"vault_gold":    dst_yaw = -PI * 0.5
				"vault_opals":   dst_yaw = -PI * 0.5
				"rampart_s":     dst_yaw = 0.0 if (idx % 2 == 0) else PI
				"rampart_se":    dst_yaw = PI * 0.5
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
	_alarm_until_h = -1.0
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
		if day != 0 and cur_h in [9, 11, 14, 16]:
			mint_qud_batch(0.16, true)
		if day == 1 and cur_h == 10:
			# Strongwall convoy bullion intake replenishes mint operating & gold reserves
			stocks["strongwall_gold_kg"] = float(stocks["strongwall_gold_kg"]) + 6.5
			stocks["lightwall_opal_kg"] = float(stocks["lightwall_opal_kg"]) + 9.0
			if int(money.call("balance", "gihon_imperial_treasury")) >= 20000:
				money.call("exchange", "gihon_imperial_treasury", "gihon_mint_operating", 20000, "Weekly Mint Coinage Working Float")
		if day == 5 and cur_h == 9:
			# Firaiḍē payroll disbursement to 60 hired northern musketeers
			if int(money.call("balance", "gihon_heirs_privy_purse")) >= 8000:
				money.call("exchange", "gihon_heirs_privy_purse", "gihon_musketeer_payroll", 8000, "Northern Musketeer Garrison Payroll")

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
