extends Node3D
## SEVEN-DAY LIVING SIMULATION OF THE DALAB TRADE MISSION & BIO-HUB IN THALABA (2026-12-30).
## Adheres strictly to Krator's shared sim stack:
##   - 60 citizens moving strictly via KMover + KTownWalk at KGamePace speed (0 catchups!)
##   - Deterministic KSimNames ethnic names (dalab for Dalabites/Giants, xanadu for Thalaba locals)
##   - 6 towering 3.8 m Dalab Giants (4x 2A patrol + 2x 4A temple, body: mpfb_giant, scale: 2.0)
##     routed strictly across Giant-order zones (bench_court, biogel_vat, giant_hall)
##   - KMoney double-entry economy ("qud" accounts: dalab_mission_treasury, dalab_clinic_till,
##     dalab_token_till, thalaba_tithe_chest, player_purse) + sulfur/grain -> inferior-biogel ledger
##   - Live KMods Flesh-Shaper clinic integration (all 14 bio mods in krator/sim/mods.json!)
##   - 7-Day Schedule (Sande..Sa'arde):
##       * Mande (1):  Sulfur & Barley Intake (08:30-13:00)
##       * Tyusde (2): Highland Sun-Basking & Public Clinic Day (10:00-16:00)
##       * Vensde (3): Giant Hormone-Ration Distribution (07:30-09:00 & 19:00-20:00)
##       * Tarsde (4): Sultan's Tithe Tally & Botanical Assay (13:00-16:30, 4/4 seated!)
##       * Firaide (5): Grōv-Kāmp Gorge Expedition Muster (09:00-13:00)
##       * Sa'arde (6): Relic Prompt Communion (16:00-18:00)
##       * Sande (0):  Quiet maintenance + 22:00 Skinchanger covert descent into Specimen Wing!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KMods := preload("res://krator/kmods.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const TdWorks := preload("res://thalaba_dalab/td_works.gd")
const SimPlan := preload("res://thalaba_dalab/td_sim_plan.gd")
const TdWords := preload("res://thalaba_dalab/td_words.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const POLITY := TdWorks.POLITY_DALAB
const SUBFACTION := "dalab_mission"
const CURRENCY := "qud"

var walk: RefCounted = null
var money: RefCounted = null
var player_inv: RefCounted = null
var player_progress_host: Node = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 + 11.2 * 60.0
var day: int = 1
var hour: float = 11.2
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var _summoned_giant_id := ""
var _summon_until_h := -1.0

var stocks := {
	"grain": 420.0,
	"salt": 45.0,
	"sulfur": 120.0,
	"inferior_biogel": 84.0,
	"hearthseed": 40.0,
	"hearth_wax": 8000.0,
	"herbs": 36.0,
	"beeswax": 18.0,
	"medicine": 24.0,
	"hemp_flower": 48.0,
	"hashish": 12.0,
}
var _reg: RefCounted = null
var _vat_store: Dictionary = {}
var _healers_store: Dictionary = {}
var _garden_store: Dictionary = {}
var biogel_batches_done: int = 0
var installed_bio_mods: Array[String] = []
var route_failures: int = 0


func init_sim() -> void:
	# 1. Build KTownWalk graph from SimPlan
	walk = KTownWalk.new()
	for nk: String in SimPlan.WAYPOINTS:
		walk.call("add", SimPlan.WAYPOINTS[nk] as Vector3, "ground", nk)
	for e: Array in SimPlan.EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	walk_m_min = KMover.m_min("walk")

	# 2. Initialize KMoney conserved accounts (qud = 0.05 Talent; 100 subunits = 1 unit)
	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": 0.05, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.00, "unit": "T"},
	})
	for a_spec: Array in [
		["dalab_mission_treasury", "treasury", 180000],
		["dalab_clinic_till",      "till",      42000],
		["dalab_token_till",       "till",      36000],
		["thalaba_tithe_chest",    "treasury",  50000],
		["player_purse",           "purse",    500000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": CURRENCY, "kind": str(a_spec[1]), "settlement": "thalaba"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")

	# Lightweight Node carrying KProgress record for live KMods bio-graft installation
	player_inv = KInventory.new(18.0)
	player_progress_host = Node.new()
	player_progress_host.name = "AssessorProgress"
	add_child(player_progress_host)

	# 2b. Gate Dalab Bio-Hub works on shared `krator/sim/registry.json` via `KTownLines` (`POLITY := "dalab"`)
	_reg = KTownRegistry.shared()
	var at_dalab := {"region": POLITY, "techs": _reg.call("techs", POLITY)}
	var vat_got: Dictionary = KTownLines.place(_reg, at_dalab, [["biogel", 4, "biomod_vat", "hand"]], {"inferior-biogel": "inferior_biogel"})
	var heal_got: Dictionary = KTownLines.place(_reg, at_dalab, TdWorks.LINES["dalab_healers"])
	var gdn_got: Dictionary = KTownLines.place(_reg, at_dalab, TdWorks.LINES["dalab_gene_garden"], {"hemp-flower": "hemp_flower"})
	_vat_store = {
		"stock": {"grain": float(stocks["grain"]), "salt": float(stocks["salt"]), "sulfur": float(stocks["sulfur"]), "inferior_biogel": float(stocks["inferior_biogel"])},
		"hold": [], "lines": vat_got["lines"], "cap_kg": 4000.0, "cap_m3": 12.0,
	}
	_healers_store = {
		"stock": {"herbs": float(stocks["herbs"]), "beeswax": float(stocks["beeswax"]), "medicine": float(stocks["medicine"])},
		"hold": [], "lines": heal_got["lines"], "cap_kg": 1200.0, "cap_m3": 4.0,
	}
	_garden_store = {
		"stock": {"herbs": 0.0, "hemp_flower": float(stocks["hemp_flower"]), "hashish": float(stocks["hashish"])},
		"hold": [], "lines": gdn_got["lines"], "cap_kg": 1200.0, "cap_m3": 5.0,
	}

	# 3. Roster of 60 Citizens: 24 Dalab human staff + 6 Dalab Giants + 30 Thalaba locals/visitors
	var roster: Array[Dictionary] = [
		{"role": "arch_biologist", "title": "Arch-Biologist Mission Head", "cult": "dalab", "sex": "f", "home": "rotunda_couch", "work": "rotunda_couch"},
		{"role": "high_priest",    "title": "Solar-Eye High Priest",       "cult": "dalab", "sex": "m", "home": "dispensary_in", "work": "dispensary_in"},
		{"role": "genepriest",     "title": "Caldera Botanist Genepriest", "cult": "dalab", "sex": "f", "home": "botanist_mid",  "work": "garden_south"},
		{"role": "genepriest",     "title": "Vat-Fermenter Genepriest",    "cult": "dalab", "sex": "m", "home": "vat_center",    "work": "vat_valve"},
		{"role": "genepriest",     "title": "Seed-Archivist Genepriest",   "cult": "dalab", "sex": "f", "home": "amphora_mid",   "work": "amphora_mid"},
		{"role": "genepriest",     "title": "Alpine Apothecary Priest",    "cult": "dalab", "sex": "m", "home": "healers_mid",   "work": "healers_mid"},
		{"role": "trade_factor",   "title": "Dalab Counting-House Factor", "cult": "dalab", "sex": "m", "home": "count_mid",     "work": "count_scales"},
		{"role": "trade_factor",   "title": "Dagod's Token Post Steward",  "cult": "dalab", "sex": "f", "home": "court_token",   "work": "court_token"},
		{"role": "skinchanger",    "title": "Mission Quiet Clerk",         "cult": "dalab", "sex": "m", "home": "tea_closet",    "work": "healers_mid"},
	]
	var srv_works := [
		"vat_center", "vat_center", "coldchain_mid", "coldchain_mid", "furnace_mid",
		"garden_south", "drying_mid", "drying_mid", "botanist_mid",
		"healers_mid", "herb_mid", "recovery_mid", "reagent_mid",
		"gate_lizards", "court_benches",
	]
	for si in 15:
		roster.append({
			"role": "servant",
			"title": "Vat-Tender" if si < 5 else ("Garden Botanist" if si < 9 else ("Clinic Attendant" if si < 13 else "Lizard Drover")),
			"cult": "dalab",
			"sex": "f" if si % 2 == 1 else "m",
			"home": srv_works[si],
			"work": srv_works[si],
		})
	for gi in 4:
		roster.append({
			"role": "giant_patrol",
			"title": "Two-Armed Dalab Patrol Giant",
			"cult": "dalab",
			"sex": "m",
			"giant": true,
			"home": "giant_center",
			"work": "giant_center" if gi < 2 else ("vat_center" if gi == 2 else "gate_weigh"),
		})
	for g4 in 2:
		roster.append({
			"role": "giant_temple",
			"title": "Four-Armed Temple Guard Giant",
			"cult": "dalab",
			"sex": "m",
			"giant": true,
			"home": "giant_north",
			"work": "giant_north" if g4 == 0 else "giant_hatch",
		})
	for sup in 10:
		roster.append({
			"role": "supplier",
			"title": "Salphar Sulfur Carter" if sup < 5 else "Thalaba Barley Supplier",
			"cult": "xanadu",
			"sex": "m" if sup % 3 != 2 else "f",
			"home": "gate_west",
			"work": "gate_weigh" if sup < 5 else "vat_door",
		})
	for pat in 8:
		roster.append({
			"role": "patient",
			"title": "Thalaba Clinic Patient" if pat < 5 else "Highland Herb Buyer",
			"cult": "xanadu",
			"sex": "f" if pat % 2 == 0 else "m",
			"home": "court_center",
			"work": "healers_mid" if pat < 5 else "court_token",
		})
	for ex in 6:
		roster.append({
			"role": "expedition",
			"title": "Grōv-Kāmp Hired Expedition Porter",
			"cult": "xanadu",
			"sex": "m" if ex % 3 != 1 else "f",
			"home": "gate_lizards",
			"work": "drying_mid" if ex < 3 else "gate_lizards",
		})
	for dv in 2:
		roster.append({
			"role": "deviser_scout",
			"title": "Rare Devisers' Technical Scout",
			"cult": "xanadu",
			"sex": "m" if dv == 0 else "f",
			"home": "court_center",
			"work": "causeway_vat" if dv == 0 else "court_token",
		})
	for hr in 2:
		roster.append({
			"role": "horns_factor",
			"title": "Two Horns Great Caravan Factor",
			"cult": "xanadu",
			"sex": "f" if hr == 0 else "m",
			"home": "count_mid",
			"work": "count_mid",
		})
	for wd in 2:
		roster.append({
			"role": "warden",
			"title": "Thalaba Road-Warden Tally-Clerk",
			"cult": "xanadu",
			"sex": "m" if wd == 0 else "f",
			"home": "gate_west",
			"work": "court_center" if wd == 0 else "count_scales",
		})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "td_%02d_%s" % [i, str(spec["role"])]
		var nrec: Dictionary = KSimNames.draw_person(
			"thalaba_dalab", cid, str(spec["cult"]), str(spec["sex"]),
			"noble" if str(spec["role"]) in ["arch_biologist", "high_priest"] else "common",
			{}, 4100 + i, "xanadu"
		)
		var is_giant := bool(spec.get("giant", false))
		var start_node := str(spec["work"])
		var start_pos := _slot_pos(start_node, i)
		var rec := {
			"i": i,
			"id": cid,
			"td_role": str(spec["role"]),
			"title": str(spec["title"]),
			"person_name": str(nrec.get("typed", cid)),
			"name_culture": str(nrec.get("culture", spec["cult"])),
			"sex": str(spec["sex"]),
			"is_giant": is_giant,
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


func describe(c: Dictionary) -> Array:
	var nm := str(c.get("person_name", "Resident"))
	var ttl := str(c.get("title", ""))
	var role := str(c.get("td_role", "patient"))
	return ["%s — %s" % [nm, ttl], TdWords.talk(role)]


func summon_giant_to_hatch() -> String:
	for c: Dictionary in citizens:
		if str(c["td_role"]) == "giant_patrol" or str(c["td_role"]) == "giant_temple":
			_summoned_giant_id = str(c["id"])
			_summon_until_h = hour + 1.25
			_route_citizen(c, "giant_hatch", "", false)
			return str(c["person_name"])
	return ""


func install_bio_mod(mod_id: String) -> Dictionary:
	var fitter := {"at": "flesh_shaper", "skill": 75.0}
	var purse := {"money": money, "account": "player_purse", "to": "dalab_clinic_till"}
	var res: Dictionary = KMods.install(player_progress_host, mod_id, fitter, purse)
	if bool(res.get("ok", false)) and not installed_bio_mods.has(mod_id):
		installed_bio_mods.append(mod_id)
	return res


func available_bio_mods() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cat: Dictionary = KMods.catalogue()
	for id: String in cat:
		var md: Dictionary = cat[id]
		if str(md.get("kind", "")) == "bio":
			out.append(md)
	return out


func _ferment_biogel_batch(_surge_h: float = 1.0) -> void:
	_step_registry_works(clock_min / 60.0)


func _step_registry_works(now_h: float) -> void:
	if _reg == null or _vat_store.is_empty():
		return
	var dens := TdWorks.KG_M3.duplicate()
	dens["inferior_biogel"] = float(TdWorks.KG_M3["inferior-biogel"])
	dens["hemp_flower"] = float(TdWorks.KG_M3["hemp-flower"])
	var tbl: Dictionary = _reg.call("table")
	var sp := {"indoor": true, "windows": 2, "light": true, "night": (hour < 6.0 or hour >= 19.5)}
	KTownLines.come_due(_vat_store, now_h)
	KTownLines.come_due(_healers_store, now_h)
	KTownLines.come_due(_garden_store, now_h)
	var vat_hands := 0
	var heal_hands := 0
	var gdn_hands := 0
	for c: Dictionary in citizens:
		if bool(c.get("moving", false)):
			continue
		var nd := str(c.get("node", ""))
		if nd in ["vat_center", "vat_valve", "furnace_mid", "coldchain_mid"]:
			vat_hands += 1
		elif nd in ["healers_mid", "herb_mid"]:
			heal_hands += 1
		elif nd in ["garden_south", "drying_mid", "botanist_mid"]:
			gdn_hands += 1
	if hour >= 7.0 and hour < 19.0:
		var b_map := {}
		KTownLines.run(_vat_store, maxi(2, mini(4, vat_hands)), {"now_h": now_h, "dt_h": 1.0, "table": tbl, "dens": dens, "space": sp, "batches": b_map})
		if float(b_map.get("biogel", 0.0)) > 0.01:
			biogel_batches_done += maxi(1, int(round(float(b_map["biogel"]))))
		if heal_hands > 0:
			KTownLines.run(_healers_store, mini(3, heal_hands), {"now_h": now_h, "dt_h": 1.0, "table": tbl, "dens": dens, "space": sp})
		if gdn_hands > 0:
			var g_run: Dictionary = KTownLines.run(_garden_store, mini(4, gdn_hands), {"now_h": now_h, "dt_h": 1.0, "table": tbl, "dens": dens, "space": {"indoor": false, "light": true, "night": false}})
			var made_herbs := float((g_run.get("made", {}) as Dictionary).get("herbs", 0.0))
			if made_herbs > 0.0:
				(_garden_store["stock"] as Dictionary)["herbs"] = maxf(0.0, float((_garden_store["stock"] as Dictionary).get("herbs", 0.0)) - made_herbs)
				(_healers_store["stock"] as Dictionary)["herbs"] = float((_healers_store["stock"] as Dictionary).get("herbs", 0.0)) + made_herbs
	var vst: Dictionary = _vat_store["stock"]
	var hst: Dictionary = _healers_store["stock"]
	var gst: Dictionary = _garden_store["stock"]
	stocks["grain"] = float(vst.get("grain", 0.0))
	stocks["salt"] = float(vst.get("salt", 0.0))
	stocks["sulfur"] = float(vst.get("sulfur", 0.0))
	stocks["inferior_biogel"] = float(vst.get("inferior_biogel", 0.0))
	stocks["herbs"] = float(hst.get("herbs", 0.0)) + float(gst.get("herbs", 0.0))
	stocks["beeswax"] = float(hst.get("beeswax", 0.0))
	stocks["medicine"] = float(hst.get("medicine", 0.0))
	stocks["hemp_flower"] = float(gst.get("hemp_flower", 0.0))
	stocks["hashish"] = float(gst.get("hashish", 0.0))


func _assign_target(c: Dictionary, d: int, h: float) -> Dictionary:
	var role := str(c["td_role"])
	var idx := int(c["i"])
	var cid := str(c["id"])

	if cid == _summoned_giant_id and h <= _summon_until_h:
		return {"node": "giant_hatch", "seat": ""}

	if h >= 21.0 or h < 6.0:
		if d == 0 and h >= 21.5:
			if role == "skinchanger":
				return {"node": "specimen_mid", "seat": ""}
			if role == "servant" and idx == 15:
				return {"node": "tea_closet", "seat": ""}
			if role == "giant_patrol" and idx == 24:
				return {"node": "giant_north", "seat": ""}
		if bool(c["is_giant"]):
			return {"node": "giant_center" if idx % 2 == 0 else "giant_north", "seat": ""}
		return {"node": str(c["home"]), "seat": ""}

	# Manḍē (1) 08:30-13:00: Sulfur & Barley Intake
	if d == 1 and h >= 8.5 and h < 13.0:
		if role == "supplier":
			return {"node": "gate_weigh" if idx % 2 == 0 else "vat_door", "seat": ""}
		if role == "giant_patrol":
			return {"node": "vat_center" if idx % 2 == 0 else "gate_weigh", "seat": ""}
		if role == "trade_factor":
			return {"node": "gate_weigh" if idx == 6 else "court_token", "seat": ""}

	# Ṭyūsḍē (2) 10:00-16:00: Highland Sun-Basking & Public Clinic Day
	if d == 2 and h >= 10.0 and h < 16.0:
		if role == "servant" and idx >= 9 and idx <= 14:
			return {"node": "court_benches", "seat": "sun_%d" % (idx - 8)}
		if role == "patient":
			var p_i := idx - 40
			if p_i >= 0 and p_i < 3:
				return {"node": "healers_mid", "seat": "heal_%d" % (p_i + 1)}
			if p_i == 3:
				return {"node": "recovery_mid", "seat": "rec_1"}
			if p_i == 4:
				return {"node": "recovery_mid", "seat": "rec_2"}
			return {"node": "rotunda_couch", "seat": ""}

	# Vensḍē (3) 07:30-09:30 & 19:00-20:30: Giant Hormone-Ration Distribution!
	if d == 3 and ((h >= 7.5 and h < 9.5) or (h >= 19.0 and h < 20.5)):
		if role == "high_priest":
			return {"node": "dispensary_in", "seat": ""}
		if bool(c["is_giant"]):
			return {"node": "giant_hatch", "seat": ""}

	# Tarsḍē (4) 13:00-16:30: Sultan's Tithe Tally & Botanical Assay (4/4 seated around scales!)
	if d == 4 and h >= 13.0 and h < 16.5:
		if role == "arch_biologist":
			return {"node": "count_scales", "seat": "tithe_1"}
		if role == "trade_factor" and idx == 6:
			return {"node": "count_scales", "seat": "tithe_2"}
		if role == "horns_factor" and idx == 56:
			return {"node": "count_scales", "seat": "tithe_3"}
		if role == "warden" and idx == 58:
			return {"node": "count_scales", "seat": "tithe_4"}
		if role == "genepriest":
			return {"node": "garden_south" if idx % 2 == 0 else "botanist_mid", "seat": ""}

	# Firaiḍē (5) 09:00-13:00: Grōv-Kāmp Gorge Expedition Muster by Toll Trilithon!
	if d == 5 and h >= 9.0 and h < 13.0:
		if role == "genepriest":
			return {"node": "gate_lizards" if idx % 2 == 0 else "gate_weigh", "seat": ""}
		if role == "expedition":
			return {"node": "gate_lizards" if idx % 2 == 0 else "gate_west", "seat": ""}
		if role == "giant_patrol" and idx == 24:
			return {"node": "gate_weigh", "seat": ""}

	# Sa'arḍē (6) 16:00-18:30: Relic Prompt Communion in Sunken White Shrine!
	if d == 6 and h >= 16.0 and h < 18.5:
		if role == "arch_biologist" or role == "high_priest":
			return {"node": "shrine_mid", "seat": ""}
		if role == "genepriest" and idx == 4:
			return {"node": "amphora_mid", "seat": ""}
		if role == "patient" or role == "deviser_scout":
			return {"node": "court_token", "seat": ""}

	# Midday sun-basking for 3 off-shift Dalab servants (other than Tyusde when 6 already bask!)
	if d != 2 and h >= 11.0 and h < 13.5 and role == "servant" and idx >= 21 and idx <= 23:
		return {"node": "court_benches", "seat": "sun_%d" % (idx - 20)}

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
			"giant_hatch":   dst_yaw = PI
			"dispensary_in": dst_yaw = 0.0
			"shrine_mid":    dst_yaw = PI * 0.5
			"rotunda_couch": dst_yaw = atan2(-20.0 - dst_pos.x, 28.0 - dst_pos.z)
			"tea_closet":    dst_yaw = -PI * 0.5
			"specimen_mid":  dst_yaw = atan2(-25.0 - dst_pos.x, 25.0 - dst_pos.z)
			"coldchain_mid": dst_yaw = PI * 0.5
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
		_step_registry_works(clock_min / 60.0)
		if day == 1 and cur_h == 10:
			if not _vat_store.is_empty():
				var vst_in: Dictionary = _vat_store["stock"]
				vst_in["grain"] = float(vst_in.get("grain", 0.0)) + 160.0
				vst_in["salt"] = float(vst_in.get("salt", 0.0)) + 16.0
				stocks["grain"] = float(vst_in["grain"])
				stocks["salt"] = float(vst_in["salt"])
			money.call("exchange", "dalab_mission_treasury", "thalaba_tithe_chest", 3500, "Mande sulfur and barley intake")
		if day == 4 and cur_h == 14:
			money.call("exchange", "dalab_mission_treasury", "thalaba_tithe_chest", 6000, "Tarsde hearth-wax & hearthseed tithe")

	# Advance every citizen along their KTownWalk polyline via KMover.follow() (strictly 0 catchups!)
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
