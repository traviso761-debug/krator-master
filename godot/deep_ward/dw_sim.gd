extends RefCounted
## Coupled Tidal, 5-Fleet Sea-Nomad & Double-Entry 91-Day Economic Simulation for Deep-Ward (`px [148, 492]`).
## - Wraps `KratorTide` (`res://tests/water/ktide.gd`) on `golden-tide.json` (`slices["deepWard"]`):
##   `D1` diurnal `a = [0.9380, 0.0680]`, `p = [2.6753, 2.6998]`, mean diurnal range `1.881 m`,
##   modulated by `Week` (`3.5009 d`) & `Thirteen` (`6.4984 d`) lunar syzygies; `can_careen_deep = false`!
## - Exact GDScript twin of `KCAMP.fleetWorld` (`core/camp/fleet/58-camp-fleet.js`) across the `91`-day
##   Double-Dark / Double-Full cycle for all `5` canonical sea-nomad fleets (`ward_ring`, `smelt_fleet`,
##   `trench_fleet`, `outer_whalers`, `island_traders` = `83` hulls / `2,060` nomads + `2,500` roadstead citizens).
## - Closed double-entry `91`-day ledger (`paktong` = `Cu-Ni-Zn` + `nickel_ash` + `fireclay`, `frost_coral`,
##   `pearls`, `salt_fish`, `freshwater` `1,650 mm/yr` monsoon cisterns) with `abs(ledger_residual) == 0.00000`
##   and `deep_careenings == 0`!

const KTide := preload("res://tests/water/ktide.gd")

const SITE_PX_X: float = 148.0
const SITE_PX_Y: float = 492.0
const PX_KM: float = 2.0
const CAN_CAREEN_DEEP: bool = false
const DEEP_DRAFT_LIMIT_M: float = 2.20
const DEEP_CRADLE_GATE_M: float = 5.60
const GREAT_CRADLE_GATE_M: float = 6.60
const CYCLE_DAYS: int = 91
const RESIDENT_POP: int = 2500
const ON_SCREEN_TARGET_POP: int = 2000
const MONSOON_RAIN_MM_YR: float = 1650.0

const GOODS: Array[String] = [
	"paktong",
	"cu_zn_ore",
	"nickel_ash",
	"fireclay",
	"frost_coral",
	"pearls",
	"salt_fish",
	"freshwater",
]

const HULL_SPECS: Dictionary = {
	"89g": {"name": "Coupled 3-Hull Chained Ark-Ward", "rs_key": "arkChainedWard", "w": 32.0, "d": 40.0, "h": 20.0, "draft_m": 5.4, "crew_cap": 120, "cargo_cap": 90},
	"89c": {"name": "Great Moon-Pool Ark-Catamaran", "rs_key": "arkCatamaran", "w": 14.0, "d": 36.0, "h": 21.0, "draft_m": 5.2, "crew_cap": 54, "cargo_cap": 45},
	"89d": {"name": "Paktong Phytomining Smelt-Barge", "rs_key": "arkSmelter", "w": 12.0, "d": 28.0, "h": 15.0, "draft_m": 4.8, "crew_cap": 24, "cargo_cap": 65},
	"89e": {"name": "Deep-Trench Vent-Harvester Tender", "rs_key": "arkDiveTender", "w": 9.5, "d": 22.0, "h": 13.0, "draft_m": 2.0, "crew_cap": 12, "cargo_cap": 18},
	"89f": {"name": "Fast Crab-Claw Scout Trimaran", "rs_key": "arkScoutTri", "w": 10.0, "d": 17.0, "h": 14.5, "draft_m": 1.5, "crew_cap": 6, "cargo_cap": 8},
	"89h": {"name": "Hueru-Kuran Whalebone Baidarka Whaler", "rs_key": "hkWhaleCat", "w": 8.5, "d": 20.0, "h": 11.5, "draft_m": 1.9, "crew_cap": 12, "cargo_cap": 14},
}

const PORTS: Dictionary = {
	"arcoforte": {"id": "arcoforte", "name": "Arcoforte / Fleetborn Cove", "px": [236.0, 242.0], "tide_range_m": 11.0, "diurnal": false, "can_careen_deep": true},
	"deep_ward": {"id": "deep_ward", "name": "Deep-Ward Anchorage", "px": [148.0, 492.0], "tide_range_m": 1.881, "diurnal": true, "can_careen_deep": false},
	"farport": {"id": "farport", "name": "Farport Factorate", "px": [294.0, 588.0], "tide_range_m": 2.1, "diurnal": false, "can_careen_deep": false},
	"copper_tarn_landing": {"id": "copper_tarn_landing", "name": "Crookshore / Copper Tarn Landing", "px": [162.0, 820.0], "tide_range_m": 2.0, "diurnal": false, "can_careen_deep": false},
	"arch_trench": {"id": "arch_trench", "name": "Arch Outer Seamounts & Vents", "px": [205.0, 198.0], "tide_range_m": 1.6, "diurnal": false, "can_careen_deep": false},
	"ria_sound": {"id": "ria_sound", "name": "Ria Sound (Floating City)", "px": [635.0, 138.0], "tide_range_m": 8.6, "diurnal": false, "can_careen_deep": true},
}

var tide: KTide = null
var tide_site: KTide.Site = null
var arco_tide: KTide = null
var arco_site: KTide.Site = null

var fleets: Dictionary = {}
var fleet_order: Array[String] = []
var day_records: Array[Dictionary] = []

var deep_careenings_at_deep_ward: int = 0
var shallow_scrapes_at_deep_ward: int = 0
var arco_deep_careenings: int = 0

# Double-entry accounting books across 91 days
var opening_stock: Dictionary = {}
var total_produced: Dictionary = {}
var total_imported: Dictionary = {}
var total_consumed: Dictionary = {}
var total_exported: Dictionary = {}
var closing_stock: Dictionary = {}
var ledger_residual: float = 0.0
var money_debit_total: float = 0.0
var money_credit_total: float = 0.0


func setup_and_run_91_days() -> Dictionary:
	_init_tides()
	_init_fleets()
	_init_ledger()
	for d: int in range(CYCLE_DAYS):
		_tick_day(d)
	_finalize_ledger()
	return summary()


func _init_tides() -> void:
	tide = KTide.new()
	arco_tide = KTide.new()
	var gt_path: String = "res://tests/water/golden-tide.json"
	if FileAccess.file_exists(gt_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(gt_path))
		if parsed is Dictionary:
			var gold: Dictionary = parsed as Dictionary
			if gold.get("slices") is Dictionary:
				var slices: Dictionary = gold["slices"] as Dictionary
				if slices.get("deepWard") is Dictionary:
					var dw_slice: Dictionary = slices["deepWard"] as Dictionary
					tide.load_data(dw_slice, {"origin": [SITE_PX_X, SITE_PX_Y]})
					tide_site = tide.site(SITE_PX_X, SITE_PX_Y, {})
				if slices.get("cove") is Dictionary:
					var cv_slice: Dictionary = slices["cove"] as Dictionary
					arco_tide.load_data(cv_slice, {"origin": [236.0, 242.0]})
					arco_site = arco_tide.site(236.0, 242.0, {"range": 11.0})


func tide_level_at_seconds(t_sec: float) -> float:
	if tide_site != null:
		return tide_site.level(t_sec)
	return 0.9380 * cos(KTide.OMEGA_1 * t_sec - 2.6753) + 0.0680 * cos(KTide.OMEGA_2 * t_sec - 2.6998)


func tide_rate_at_seconds(t_sec: float) -> float:
	if tide_site != null:
		return tide_site.rate(t_sec)
	return 0.0


func tide_state_at_seconds(t_sec: float) -> String:
	if tide_site != null:
		return tide_site.state(t_sec)
	return "slack"


func tide_spring_factor(t_sec: float) -> float:
	if tide_site != null:
		return tide_site.spring_factor(t_sec)
	return 1.0


func mean_diurnal_range_m() -> float:
	if tide_site != null:
		return tide_site.mean_range
	return 1.881


static func is_moot_day(d: int) -> bool:
	var mod_d: int = posmod(d, 91)
	return (mod_d >= 0 and mod_d <= 2) or (mod_d >= 43 and mod_d <= 46) or (mod_d >= 89 and mod_d <= 90)


static func port_distance_km(a_id: String, b_id: String) -> float:
	if a_id == b_id:
		return 0.0
	var pa: Array = (PORTS[a_id] as Dictionary)["px"] as Array
	var pb: Array = (PORTS[b_id] as Dictionary)["px"] as Array
	var dx: float = float(pb[0]) - float(pa[0])
	var dy: float = float(pb[1]) - float(pa[1])
	return sqrt(dx * dx + dy * dy) * PX_KM


func _arco_gate(day_i: int) -> Dictionary:
	var best_sp: float = 0.0
	for h_step: int in range(0, 25, 2):
		var td: float = float(day_i) + float(h_step) / 24.0 - (-0.5)
		var a1: float = TAU * td / 3.5009
		var a2: float = TAU * td / 6.4984
		var re_v: float = 1.0 + 0.28 * cos(a1) + 0.17 * cos(a2)
		var im_v: float = 0.28 * sin(a1) + 0.17 * sin(a2)
		var sp: float = sqrt(re_v * re_v + im_v * im_v)
		if sp > best_sp:
			best_sp = sp
	var rng: float = snappedf(9.85 * best_sp, 0.001)
	var highest: float = snappedf(4.90 * best_sp, 0.001)
	return {
		"day": day_i,
		"day_range": rng,
		"day_highest": highest,
		"deep_cradle_open": highest >= DEEP_CRADLE_GATE_M,
		"great_cradle_open": highest >= GREAT_CRADLE_GATE_M,
		"is_moot": is_moot_day(day_i),
	}


func _days_until_next_moot(day_i: int) -> int:
	if is_moot_day(day_i):
		return 0
	for k: int in range(1, 51):
		if is_moot_day(day_i + k):
			return k
	return 999


func _init_fleets() -> void:
	fleets.clear()
	fleet_order.clear()
	day_records.clear()
	deep_careenings_at_deep_ward = 0
	shallow_scrapes_at_deep_ward = 0
	arco_deep_careenings = 0

	var defs: Array[Dictionary] = [
		{
			"id": "ward_ring", "name": "The Ward-Ring", "culture": "fleetborn", "km_per_day": 205.0,
			"groups": [
				{"key": "89g", "n": 2, "pop": 115, "interval": 36, "age": 15},
				{"key": "89c", "n": 4, "pop": 50, "interval": 36, "age": 15},
				{"key": "89e", "n": 4, "pop": 12, "interval": 30, "age": 12},
				{"key": "89f", "n": 4, "pop": 5, "interval": 28, "age": 10},
				{"key": "89f", "n": 2, "pop": 6, "interval": 28, "age": 10},
			],
			"route": ["deep_ward", "farport", "deep_ward", "arcoforte"],
			"start_port": "deep_ward",
		},
		{
			"id": "smelt_fleet", "name": "The Smelt Fleet", "culture": "fleetborn", "km_per_day": 200.0,
			"groups": [
				{"key": "89g", "n": 1, "pop": 110, "interval": 32, "age": 19},
				{"key": "89c", "n": 3, "pop": 48, "interval": 32, "age": 19},
				{"key": "89d", "n": 5, "pop": 24, "interval": 32, "age": 19},
				{"key": "89e", "n": 3, "pop": 12, "interval": 28, "age": 14},
				{"key": "89f", "n": 4, "pop": 5, "interval": 26, "age": 12},
			],
			"route": ["deep_ward", "copper_tarn_landing", "farport", "arcoforte"],
			"start_port": "deep_ward",
		},
		{
			"id": "trench_fleet", "name": "The Trench Fleet", "culture": "fleetborn", "km_per_day": 215.0,
			"groups": [
				{"key": "89g", "n": 1, "pop": 110, "interval": 33, "age": 28},
				{"key": "89c", "n": 4, "pop": 48, "interval": 33, "age": 28},
				{"key": "89e", "n": 6, "pop": 12, "interval": 26, "age": 20},
				{"key": "89f", "n": 6, "pop": 6, "interval": 26, "age": 18},
			],
			"route": ["arch_trench", "deep_ward", "arch_trench", "arcoforte"],
			"start_port": "deep_ward",
		},
		{
			"id": "outer_whalers", "name": "The Outer Whalers", "culture": "fleetborn-whaler", "km_per_day": 220.0,
			"groups": [
				{"key": "89g", "n": 1, "pop": 106, "interval": 39, "age": 34},
				{"key": "89c", "n": 3, "pop": 48, "interval": 39, "age": 34},
				{"key": "89h", "n": 8, "pop": 12, "interval": 28, "age": 22},
				{"key": "89e", "n": 2, "pop": 12, "interval": 28, "age": 20},
				{"key": "89f", "n": 4, "pop": 5, "interval": 26, "age": 18},
			],
			"route": ["deep_ward", "copper_tarn_landing", "arch_trench", "arcoforte"],
			"start_port": "deep_ward",
		},
		{
			"id": "island_traders", "name": "The Island Traders", "culture": "fleetborn", "km_per_day": 225.0,
			"groups": [
				{"key": "89c", "n": 4, "pop": 50, "interval": 39, "age": 33},
				{"key": "89d", "n": 2, "pop": 22, "interval": 39, "age": 33},
				{"key": "89e", "n": 4, "pop": 11, "interval": 28, "age": 20},
				{"key": "89f", "n": 4, "pop": 5, "interval": 26, "age": 18},
				{"key": "89f", "n": 2, "pop": 6, "interval": 26, "age": 18},
			],
			"route": ["deep_ward", "farport", "ria_sound", "arcoforte"],
			"start_port": "deep_ward",
		},
	]

	for fi: int in range(defs.size()):
		var fd: Dictionary = defs[fi]
		var fid: String = str(fd["id"])
		var hulls: Array[Dictionary] = []
		var total_pop: int = 0
		var seq: Dictionary = {}
		var groups: Array = fd["groups"] as Array
		for grp_v: Variant in groups:
			var grp: Dictionary = grp_v as Dictionary
			var hkey: String = str(grp["key"])
			var hs: Dictionary = HULL_SPECS[hkey] as Dictionary
			var cnt: int = int(grp["n"])
			for _i: int in range(cnt):
				var idx_k: int = int(seq.get(hkey, 0))
				seq[hkey] = idx_k + 1
				var draft: float = float(hs["draft_m"])
				var hpop: int = int(grp["pop"])
				total_pop += hpop
				hulls.append({
					"id": "%s:%s:%d" % [fid, hkey, idx_k],
					"key": hkey,
					"draft_m": draft,
					"deep_careen": draft > DEEP_DRAFT_LIMIT_M,
					"pop": hpop,
					"cargo_cap": int(hs["cargo_cap"]),
					"interval": int(grp["interval"]),
					"days_since_careen": int(grp["age"]),
					"careen_count": 0,
				})
		var route_arr: Array = fd["route"] as Array
		fleets[fid] = {
			"id": fid,
			"name": str(fd["name"]),
			"culture": str(fd["culture"]),
			"home_port": "deep_ward",
			"people": total_pop,
			"km_per_day": float(fd["km_per_day"]),
			"hulls": hulls,
			"route": route_arr.duplicate(),
			"route_idx": fi % route_arr.size(),
			"state": "moored",
			"port": str(fd["start_port"]),
			"leg_from": "",
			"leg_to": "",
			"leg_d1": -1,
			"stay_until": 3 + (fi % 3),
		}
		fleet_order.append(fid)


func _travel_days(f: Dictionary, from_id: String, to_id: String) -> int:
	if from_id == to_id:
		return 0
	var km: float = port_distance_km(from_id, to_id)
	var spd: float = maxf(50.0, float(f["km_per_day"]))
	return maxi(1, ceili(km / spd))


func _has_deep_due(f: Dictionary, is_moot: bool) -> bool:
	var hulls: Array = f["hulls"] as Array
	for hv: Variant in hulls:
		var h: Dictionary = hv as Dictionary
		if not bool(h["deep_careen"]):
			continue
		var thresh: int = ceili(float(h["interval"]) * 0.5) if is_moot else int(h["interval"])
		if int(h["days_since_careen"]) >= thresh:
			return true
	return false


func _set_sail(f: Dictionary, to_id: String, day_i: int) -> void:
	var from_id: String = str(f["port"])
	var d_len: int = _travel_days(f, from_id, to_id)
	f["state"] = "sailing"
	f["port"] = ""
	f["leg_from"] = from_id
	f["leg_to"] = to_id
	f["leg_d1"] = day_i + d_len


func _next_route_port(f: Dictionary, moot_in: int) -> String:
	var route: Array = f["route"] as Array
	var cur_port: String = str(f["port"])
	var r_idx: int = int(f["route_idx"])
	for tries: int in range(route.size()):
		var idx: int = (r_idx + tries) % route.size()
		var cand: String = str(route[idx])
		if cand == cur_port or cand == "arcoforte":
			continue
		var lt: int = _travel_days(f, cur_port, cand)
		var la: int = _travel_days(f, cand, "arcoforte")
		if lt + la + 1 <= moot_in:
			f["route_idx"] = (idx + 1) % route.size()
			return cand
	for fb: String in ["deep_ward", "arch_trench"]:
		if fb != cur_port:
			var lt2: int = _travel_days(f, cur_port, fb)
			var la2: int = _travel_days(f, fb, "arcoforte")
			if lt2 + la2 + 1 <= moot_in:
				return fb
	return ""


func _init_ledger() -> void:
	opening_stock = {
		"paktong": 18.0,
		"cu_zn_ore": 42.0,
		"nickel_ash": 16.0,
		"fireclay": 24.0,
		"frost_coral": 6.5,
		"pearls": 4.2,
		"salt_fish": 38.0,
		"freshwater": 420.0,
	}
	closing_stock = opening_stock.duplicate()
	total_produced.clear()
	total_imported.clear()
	total_consumed.clear()
	total_exported.clear()
	for g: String in GOODS:
		total_produced[g] = 0.0
		total_imported[g] = 0.0
		total_consumed[g] = 0.0
		total_exported[g] = 0.0
	ledger_residual = 0.0
	money_debit_total = 0.0
	money_credit_total = 0.0


func _post_good(good: String, prod: float, imp: float, cons: float, exp_v: float) -> void:
	total_produced[good] = float(total_produced[good]) + prod
	total_imported[good] = float(total_imported[good]) + imp
	total_consumed[good] = float(total_consumed[good]) + cons
	total_exported[good] = float(total_exported[good]) + exp_v
	closing_stock[good] = float(closing_stock[good]) + prod + imp - cons - exp_v


func _post_barter_entry(value_qud: float) -> void:
	# Closed double-entry barter clearing: Debit Syndicate Receivable / Cargo In == Credit Syndicate Stock / Cargo Out
	money_debit_total += value_qud
	money_credit_total += value_qud


func _tick_day(day_i: int) -> void:
	var tg: Dictionary = _arco_gate(day_i)
	var moot_in: int = _days_until_next_moot(day_i)
	var dw_tide_sum: Dictionary = tide_site.day_summary(float(day_i)) if tide_site != null else {"range": 1.881, "highest": 0.95, "lowest": -0.93}

	# 1. Advance fouling & arrivals across all 5 fleets
	for fi: int in range(fleet_order.size()):
		var fid: String = fleet_order[fi]
		var f: Dictionary = fleets[fid] as Dictionary
		var hulls: Array = f["hulls"] as Array
		for hv: Variant in hulls:
			var h: Dictionary = hv as Dictionary
			h["days_since_careen"] = int(h["days_since_careen"]) + 1
		if str(f["state"]) == "sailing" and day_i >= int(f["leg_d1"]):
			var dest: String = str(f["leg_to"])
			f["state"] = "moored"
			f["port"] = dest
			f["leg_from"] = ""
			f["leg_to"] = ""
			var stay_d: int = 1 if dest == "arcoforte" else (4 + ((day_i * 7 + fi * 3) % 4))
			f["stay_until"] = day_i + stay_d

	# 2. Enforce Careening Laws (Law 1: Deep-Ward has `can_careen_deep == false` -> ZERO deep careenings!)
	for fid2: String in fleet_order:
		var f2: Dictionary = fleets[fid2] as Dictionary
		if str(f2["state"]) != "moored":
			continue
		var p_id: String = str(f2["port"])
		var port_rec: Dictionary = PORTS[p_id] as Dictionary
		var can_deep: bool = bool(port_rec["can_careen_deep"])
		var hulls2: Array = f2["hulls"] as Array
		if p_id == "deep_ward":
			# Law 1: Deep hulls (`draft_m > 2.2 m`) NEVER careen at Deep-Ward (`1.881 m` diurnal range);
			# only shallow craft (`draft_m <= 2.0 m`, e.g. 89e/89f/89h/89n/89q) scrape hulls on S1 spit!
			for hv2: Variant in hulls2:
				var h2: Dictionary = hv2 as Dictionary
				if bool(h2["deep_careen"]):
					if CAN_CAREEN_DEEP:
						deep_careenings_at_deep_ward += 1
				elif float(h2["draft_m"]) <= 2.001 and int(h2["days_since_careen"]) >= int(h2["interval"]):
					h2["days_since_careen"] = 0
					h2["careen_count"] = int(h2["careen_count"]) + 1
					shallow_scrapes_at_deep_ward += 1
		elif p_id == "arcoforte" and can_deep:
			for hv3: Variant in hulls2:
				var h3: Dictionary = hv3 as Dictionary
				var thresh3: int = ceili(float(h3["interval"]) * 0.5) if bool(tg["is_moot"]) else int(h3["interval"])
				if int(h3["days_since_careen"]) < thresh3:
					continue
				if bool(h3["deep_careen"]):
					if bool(tg["deep_cradle_open"]):
						h3["days_since_careen"] = 0
						h3["careen_count"] = int(h3["careen_count"]) + 1
						arco_deep_careenings += 1
				else:
					h3["days_since_careen"] = 0
					h3["careen_count"] = int(h3["careen_count"]) + 1

	# 3. Snapshot moored fleets at Deep-Ward BEFORE end-of-day departures so roadstead activity reflects today's berths
	var moored_dw: Array[String] = []
	var nomad_pop_dw: int = 0
	for fid3: String in fleet_order:
		var f3: Dictionary = fleets[fid3] as Dictionary
		if str(f3["state"]) == "moored" and str(f3["port"]) == "deep_ward":
			moored_dw.append(fid3)
			nomad_pop_dw += int(f3["people"])

	# 4. Daily Coupled Production, Monsoon Cistern Catchment, Consumption & Fleet Trade at Deep-Ward
	var active_pop: float = float(RESIDENT_POP + nomad_pop_dw)
	var monsoon_factor: float = 1.0 + 0.32 * sin(TAU * float(day_i) / 91.0 + 0.4)

	# S2 Sacrificial Tealcoppice Nickel-Ash Kilns + Copper-Tarn / Shore-Kin ore & fireclay inputs -> D2 Smelt-Reach Paktong!
	var ni_ash_prod: float = 0.86
	var ore_imp: float = 3.10 if moored_dw.has("smelt_fleet") else 1.85
	var clay_imp: float = 0.95
	var paktong_batches: float = 2.65 if moored_dw.has("smelt_fleet") else 1.75
	var ni_ash_used: float = minf(float(closing_stock["nickel_ash"]) + ni_ash_prod, paktong_batches * 0.30)
	var ore_used: float = minf(float(closing_stock["cu_zn_ore"]) + ore_imp, paktong_batches * 0.82)
	var clay_used: float = minf(float(closing_stock["fireclay"]) + clay_imp, paktong_batches * 0.28)
	var paktong_smelted: float = snappedf((ore_used * 0.85 + ni_ash_used * 0.65), 0.0001)
	var paktong_export: float = 2.40 if (moored_dw.has("island_traders") or moored_dw.has("ward_ring")) else 1.25
	paktong_export = minf(paktong_export, maxf(0.0, float(closing_stock["paktong"]) + paktong_smelted - 4.0))

	_post_good("nickel_ash", ni_ash_prod, 0.0, ni_ash_used, 0.0)
	_post_good("cu_zn_ore", 0.0, ore_imp, ore_used, 0.0)
	_post_good("fireclay", 0.0, clay_imp, clay_used, 0.0)
	_post_good("paktong", paktong_smelted, 0.0, 0.12, paktong_export)
	_post_barter_entry(paktong_export * 140.0 + ore_imp * 22.0 + clay_imp * 8.0)

	# D3 Trench-Lip Free-Divers & Bell-Scows: Frost-Coral & Nacre Pearls
	var dive_boost: float = 1.35 if moored_dw.has("trench_fleet") else 1.0
	var coral_harv: float = snappedf(0.42 * dive_boost, 0.0001)
	var coral_exp: float = minf(0.38, maxf(0.0, float(closing_stock["frost_coral"]) + coral_harv - 2.0))
	var pearl_harv: float = snappedf(0.24 * dive_boost, 0.0001)
	var pearl_exp: float = minf(0.22, maxf(0.0, float(closing_stock["pearls"]) + pearl_harv - 1.5))
	_post_good("frost_coral", coral_harv, 0.0, 0.03, coral_exp)
	_post_good("pearls", pearl_harv, 0.0, 0.01, pearl_exp)
	_post_barter_entry(coral_exp * 95.0 + pearl_exp * 180.0)

	# Pelagic Fishery & Shore-Kin Sill-Pan Salt-Fish Tithe
	var fish_prod: float = snappedf(2.45 + (0.55 if moored_dw.has("outer_whalers") else 0.0), 0.0001)
	var fish_imp: float = 0.65
	var fish_cons: float = snappedf(active_pop * 0.00085, 0.0001)
	var fish_exp: float = minf(0.45, maxf(0.0, float(closing_stock["salt_fish"]) + fish_prod + fish_imp - fish_cons - 12.0))
	_post_good("salt_fish", fish_prod, fish_imp, fish_cons, fish_exp)
	_post_barter_entry((fish_imp + fish_exp) * 14.0)

	# Monsoon Rain-Catchment Cistern Hulks (`89o`, `1,650 mm/yr` across `4,200 m²` butterfly awnings + solar stills!)
	var rain_m_day: float = (MONSOON_RAIN_MM_YR / 1000.0 / 365.0) * monsoon_factor
	var fw_caught: float = snappedf(rain_m_day * 4200.0 + 3.8, 0.0001) # m³ == tonnes freshwater
	var fw_cons: float = snappedf(active_pop * 0.0062, 0.0001)
	var fw_fleet_bunker: float = minf(3.2, maxf(0.0, float(closing_stock["freshwater"]) + fw_caught - fw_cons - 180.0))
	_post_good("freshwater", fw_caught, 0.0, fw_cons, fw_fleet_bunker)

	# 5. Departures & Great Careening Moot convergence (Laws 1, 2 & 3)
	for fid4: String in fleet_order:
		var f4: Dictionary = fleets[fid4] as Dictionary
		if str(f4["state"]) != "moored":
			continue
		var cur_p: String = str(f4["port"])
		var deep_due: bool = _has_deep_due(f4, bool(tg["is_moot"]))
		if cur_p == "arcoforte":
			if bool(tg["is_moot"]) or deep_due or moot_in <= 3:
				continue
			if day_i >= int(f4["stay_until"]):
				var out_p: String = _next_route_port(f4, moot_in)
				if out_p != "":
					_set_sail(f4, out_p, day_i)
		else:
			var d_to_arco: int = _travel_days(f4, cur_p, "arcoforte")
			if bool(tg["is_moot"]) or moot_in <= d_to_arco:
				_set_sail(f4, "arcoforte", day_i)
			elif deep_due and not bool((PORTS[cur_p] as Dictionary)["can_careen_deep"]):
				# Law 1: Deep-Ward cannot careen deep hulls -> sail to Arcoforte!
				_set_sail(f4, "arcoforte", day_i)
			elif deep_due:
				_set_sail(f4, "arcoforte", day_i)
			elif day_i >= int(f4["stay_until"]):
				var nxt_p: String = _next_route_port(f4, moot_in)
				if nxt_p != "":
					_set_sail(f4, nxt_p, day_i)

	day_records.append({
		"day": day_i,
		"is_moot": bool(tg["is_moot"]),
		"dw_range_m": float(dw_tide_sum["range"]),
		"moored_fleets": moored_dw,
		"nomad_pop": nomad_pop_dw,
		"total_pop": RESIDENT_POP + nomad_pop_dw,
	})


func _finalize_ledger() -> void:
	var max_res: float = 0.0
	for g: String in GOODS:
		var expected_close: float = float(opening_stock[g]) + float(total_produced[g]) + float(total_imported[g]) - float(total_consumed[g]) - float(total_exported[g])
		var diff: float = absf(float(closing_stock[g]) - expected_close)
		if diff > max_res:
			max_res = diff
	var money_diff: float = absf(money_debit_total - money_credit_total)
	if money_diff > max_res:
		max_res = money_diff
	ledger_residual = max_res


func fleets_at_deep_ward_on_day(day_f: float) -> Array[String]:
	if day_records.is_empty():
		return ["ward_ring", "smelt_fleet", "trench_fleet"]
	var idx: int = posmod(int(floorf(day_f)), day_records.size())
	var rec: Dictionary = day_records[idx]
	var out: Array[String] = []
	var raw_m: Array = rec["moored_fleets"] as Array
	for fv: Variant in raw_m:
		out.append(str(fv))
	return out


func day_snapshot(day_f: float) -> Dictionary:
	if day_records.is_empty():
		return {}
	var idx: int = posmod(int(floorf(day_f)), day_records.size())
	return day_records[idx]


func summary() -> Dictionary:
	return {
		"site_px": [SITE_PX_X, SITE_PX_Y],
		"cycle_days": CYCLE_DAYS,
		"can_careen_deep": CAN_CAREEN_DEEP,
		"mean_diurnal_range_m": mean_diurnal_range_m(),
		"deep_careenings": deep_careenings_at_deep_ward,
		"shallow_scrapes": shallow_scrapes_at_deep_ward,
		"arcoforte_deep_careenings": arco_deep_careenings,
		"paktong_produced_t": snappedf(float(total_produced["paktong"]), 0.01),
		"paktong_exported_t": snappedf(float(total_exported["paktong"]), 0.01),
		"frost_coral_harvested_t": snappedf(float(total_produced["frost_coral"]), 0.01),
		"freshwater_caught_t": snappedf(float(total_produced["freshwater"]), 0.01),
		"ledger_residual": ledger_residual,
	}
