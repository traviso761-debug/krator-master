extends "res://xanadu/xa_placed_city_sim.gd"
## Embodied Open-World & Standalone Guari `KTown*` Capital Simulation (`godot/guari/gu_sim.gd`).
## Powers **Guari** (`guari`, Capital of the Principality of Tiguantin on the Eastern Highlands Puna, +3,503.4 m,
## pop. 8,516 across the Four Benches `Hatun Puna`, `Chaki Punku`, `Hanan Tiguantin`, `Qollana Guari`) mounted
## directly on the streamed 1:1 Eastern Highlands open world (`res://ehighlands.tscn`, `godot/ehighlands_open.gd`)
## and standalone `res://guari.tscn` (`godot/guari.gd`):
##   - Gated on `res://krator/sim/registry.json` under `POLITY := "guari"` (`jewellery: 3`, `metal: 2`, `textiles: 2`);
##   - Runs puna potato & quinoa cancha plots, stone-quern bakehouses, backstrap weaving & yungas dye compounds,
##     royal silver parting & silversmithing (`silverwork`), blowpipe copper/bronze smelting & tool smithing,
##     kaolin pottery, stone `qollqa` storehouse depots, the Four Benches' great halls, the Huaca of Qori Apu,
##     and the Izani south-road Tollhouse (`gu.tollhouse`);
##   - Authentic Quechua/Guari (`"tiguantin"`) kinship names via `KPerson` (and `"izani"` names at the Izani Tollhouse),
##     Guari lineage benches (`guari_court_lineage_bench`, `guari_court_bench_throne`) via `KSeats`, `KMoney`
##     (`khipu_tribute`) accounts, `KTrade`, and `llama` (`Slot_Tack_GuariPack`, `Slot_Tack_DoubleDarkOffering`)
##     `KBeast` highland caravans along the four puna highways.

const GuWorks := preload("res://guari/gu_works.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const XaFurnishRef := preload("res://xanadu/xa_furnish.gd")

const CANCHA_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const LORD_CANCHA := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}

const SUPPLIERS := [
	{
		"id": "qoripata_south_road",
		"name": "Qoripata Silver-Adit & Izani Pass Llama Train",
		"by": "train",
		"gate": Vector2(-34.0, 395.0),
		"z": [140.0, INF],
		"purse": 1750.0,
		"buys": ["silverwork", "clothes", "dyed-cloth", "tools", "pottery", "bread", "snowpotato"],
	},
	{
		"id": "tiguantin_viejo_west",
		"name": "Tiguantin Viejo Yungas Cloud-Forest & Chakipunku Llama Train",
		"by": "train",
		"gate": Vector2(-395.0, -25.0),
		"x": [-INF, -90.0],
		"z": [-180.0, 140.0],
		"purse": 1650.0,
		"buys": ["silverwork", "bronze", "tools", "clothes", "pottery", "snowpotato", "medicine"],
	},
	{
		"id": "kallpamarca_east_puna",
		"name": "Kallpamarca & Umapampa Bofedal Herders' Llama Train",
		"by": "train",
		"gate": Vector2(390.0, 20.0),
		"x": [90.0, INF],
		"z": [-180.0, 140.0],
		"purse": 1600.0,
		"buys": ["tools", "dyed-cloth", "clothes", "pottery", "bread", "silverwork", "medicine"],
	},
	{
		"id": "airuna_north_blocks",
		"name": "Airuna & Hill-Talei North-Blocks Salt & Tin Llama Train",
		"by": "train",
		"gate": Vector2(18.0, -395.0),
		"z": [-INF, -180.0],
		"purse": 1550.0,
		"buys": ["silverwork", "dyed-cloth", "clothes", "bronze", "tools", "snowpotato", "bread"],
	},
]

var draw_containers_in_scene := true
var band := {}
var raid := {}
var _bench_recs: Array = []


static func _front_door_of(x: float, z: float, yaw: float, front_d: float) -> Vector2:
	return Vector2(x + sin(yaw) * front_d, z + cos(yaw) * front_d)


static func adapt(laid_doc: Dictionary, height_fn: Callable) -> Array:
	var T := Town.new()
	var ways: Array = []
	for w_v: Variant in (laid_doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "gu.way")), "w": float(w.get("w", 6.0)), "pts": w["pts"]})
	var pz: Dictionary = laid_doc.get("plaza", {"x": 0.0, "z": 0.0, "hx": 60.0, "hz": 45.0})
	var c_arr: Array = laid_doc.get("centre", [0.0, 0.0]) as Array
	var px0 := float(pz.get("x", float(c_arr[0])))
	var pz0 := float(pz.get("z", float(c_arr[1])))
	var hx := float(pz.get("hx", 60.0))
	var hz := float(pz.get("hz", 45.0))
	for i in range(-3, 4):
		var zz := pz0 + float(i) * 12.0
		ways.append({"id": "gu.plaza.h.%d" % (i + 3), "w": 12.0, "pts": [[px0 - hx, zz], [px0 + hx, zz]]})
	ways.append({"id": "gu.plaza.v.0", "w": 12.0, "pts": [[px0 - 34.0, pz0 - hz], [px0 - 34.0, pz0 + hz]]})
	ways.append({"id": "gu.plaza.v.1", "w": 12.0, "pts": [[px0 + 34.0, pz0 - hz], [px0 + 34.0, pz0 + hz]]})
	for r_v: Variant in (laid_doc.get("roads_out", []) as Array):
		var r: Dictionary = r_v
		var pts: Array = []
		for p_v: Variant in (r.get("pts", []) as Array):
			var p: Array = p_v
			if Vector2(float(p[0]), float(p[1])).length() > 520.0:
				break
			pts.append([float(p[0]), float(p[1])])
		if pts.size() >= 2:
			ways.append({"id": str(r.get("id", "gu.road")), "w": float(r.get("w", 7.0)), "pts": pts})

	var lots: Array = []
	# 1. Fixed civic monuments around the plaza: Huaca of Qori Apu & the Four Benches' Council Halls
	for f_v: Variant in (laid_doc.get("fixed", []) as Array):
		var f: Dictionary = f_v
		var fkind := str(f.get("kind", "hall"))
		var fx := float(f["x"])
		var fz := float(f["z"])
		var fyaw := float(f.get("yaw", 0.0))
		var fw := float(f.get("hx", 10.0)) * 2.0
		var fd := float(f.get("hz", 8.0)) * 2.0
		var span := GuArch.ground_span(height_fn, fx, fz, fyaw, fw * 0.5, fd * 0.5)
		var fy := span.y + (0.20 if fkind == "platform" else 0.25)
		lots.append({
			"id": str(f["id"]),
			"key": "gu_huaca" if fkind == "platform" else "gu_bench_hall",
			"kit": "xanadu", "v": 0,
			"x": fx, "y": fy, "z": fz, "ry": fyaw,
			"w": fw, "d": fd, "h": 4.2,
			"gu_door": _front_door_of(fx, fz, fyaw, fd * 0.5 + (16.0 if fkind == "platform" else 4.2)),
		})

	# 2. Izani South-Road Tollhouse (`gu.tollhouse`)
	for e_v: Variant in (laid_doc.get("extras", []) as Array):
		var e: Dictionary = e_v
		var ex := float(e["x"])
		var ez := float(e["z"])
		var eyaw := float(e.get("yaw", 0.0))
		var span_e := GuArch.ground_span(height_fn, ex, ez, eyaw, 7.0, 5.0)
		lots.append({
			"id": str(e["id"]),
			"key": "gu_izani_tollhouse",
			"kit": "xanadu", "v": 0,
			"x": ex, "y": span_e.y + 0.20, "z": ez, "ry": eyaw,
			"w": 12.0, "d": 7.0, "h": 3.6,
			"gu_door": _front_door_of(ex, ez, eyaw, 4.4),
		})

	# 3. 16 Stone Qollqa Storehouses distributed around the Four Benches' rim (`stores` sampled evenly across all 72)
	var raw_stores: Array = laid_doc.get("stores", [])
	var q_step := maxi(1, raw_stores.size() / 16)
	var qi := 0
	while qi < raw_stores.size():
		var st_d: Dictionary = raw_stores[qi]
		var sx := float(st_d["x"])
		var sz := float(st_d["z"])
		var syaw := float(st_d.get("yaw", 0.0))
		var span_s := GuArch.ground_span(height_fn, sx, sz, syaw, 3.2, 3.2)
		lots.append({
			"id": str(st_d["id"]),
			"key": "gu_qollqa",
			"kit": "xanadu", "v": 0,
			"x": sx, "y": span_s.y + 0.20, "z": sz, "ry": syaw,
			"w": 9.0, "d": 9.0, "h": 3.4,
			"gu_door": _front_door_of(sx, sz, syaw, 3.4),
		})
		qi += q_step

	# 4. All 784 Cancha Compounds (`gu_cancha_lord`, `gu_cancha_mid`, `gu_cancha_small`)
	for L_v: Variant in (laid_doc.get("lots", []) as Array):
		var L0: Dictionary = L_v
		var cv := str(L0.get("v", "small"))
		var lx := float(L0["x"])
		var lz := float(L0["z"])
		var lry := float(L0.get("ry", 0.0))
		var lw := float(L0.get("w", 14.0))
		var ld := float(L0.get("d", 12.0))
		var span_c := GuArch.ground_span(height_fn, lx, lz, lry, lw * 0.5, ld * 0.5)
		lots.append({
			"id": str(L0["id"]),
			"key": str(L0.get("key", "gu_cancha_" + cv)),
			"cancha_v": cv,
			"kit": "xanadu", "v": 0,
			"people": int(L0.get("people", 9)),
			"x": lx, "y": span_c.y + 0.15, "z": lz, "ry": lry,
			"w": lw, "d": ld, "h": 3.2,
			"gu_door": _front_door_of(lx, lz, lry, ld * 0.5 + 0.8),
		})

	T.laid = {
		"census": {"people": int((laid_doc.get("census", {}) as Dictionary).get("people", 8516))},
		"lots": lots,
		"ways": ways,
		"focal_squares": [
			{"id": "great_plaza", "name": "Great Plaza of the Four Benches & Qori Apu Huaca", "cx": px0, "cz": pz0, "r": 36.0},
		],
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"px": [1095.0, 911.0]}
	return [T, G]


func _init() -> void:
	census = 8516
	max_embodied_people = 840
	opening_treasury = 44000.0


func get_settlement_slug() -> String:
	return "guari"

func get_city_title() -> String:
	return "Guari"

func get_default_polity() -> String:
	return GuWorks.POLITY

func get_names_map() -> Dictionary:
	return GuWorks.NAMES

func get_goods() -> Array:
	return GuWorks.GOODS

func get_food() -> Array:
	return GuWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.24, "snowpotato": 0.22, "grain": 0.14, "fruit": 0.08, "salted-fish": 0.04}

func get_meal_kg() -> float:
	return GuWorks.MEAL

func get_price() -> Dictionary:
	return GuWorks.PRICE

func get_kg_m3() -> Dictionary:
	return GuWorks.KG_M3

func get_spoil() -> Dictionary:
	return GuWorks.SPOIL

func get_govern() -> Dictionary:
	return GuWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return GuWorks.GOVERN_POLICY

func get_currency() -> String:
	return "khipu_tribute"

func get_currency_label() -> String:
	return "Khipu Tribute Tally"

func get_tiers() -> Array:
	return [
		"yaodong_terrace_farmer", "kuran_horu_burgher", "kuran_legation_elder",
		"censorate_pass_picket", "yeti_watch_soldier",
		"puna_excavator", "tal_toll_baron", "tal_pass_guard",
	]

func get_pool_cultures() -> Array:
	return ["hayrant", "hayrant", "hayrant", "historians", "izani"]

func _people_culture_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k == "gu_izani_tollhouse":
		return "izani"
	if k == "gu_huaca" and i % 3 == 0:
		return "historians"
	return "hayrant"

func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var hh := _hh(c)
	var parents: Array = []
	if c["age"] == "child":
		for id_v: Variant in (hh["members"] as Array).slice(0, 2):
			var id := str(id_v)
			var pidx := int(id.get_slice(".", 2))
			if pidx != ci:
				parents.append(person(pidx))
	# Authentic Quechua/Guari (`"tiguantin"`) kinship naming for all Guari citizens, and `"izani"` at the Izani Tollhouse
	var name_cult := "izani" if (str(c.get("home", "")) == "gu.tollhouse" or str(c.get("work", "")) == "gu.tollhouse") else "tiguantin"
	return KPerson.of(get_settlement_slug(), c, parents, name_cult)

func get_pack_fauna() -> String:
	return "llama"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_DoubleDarkOffering"] if beast_idx % 4 == 0 else ["Slot_Tack_GuariPack"]

func get_pack_kg() -> float:
	return 160.0

func get_caravan_buys() -> Array:
	return ["silverwork", "dyed-cloth", "clothes", "bronze", "tools", "pottery", "snowpotato", "bread", "medicine"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_harbour_depot_keys() -> Array:
	return []

func get_depot_keys() -> Array:
	return ["gu_qollqa", "gu_izani_tollhouse", "gu_bench_hall", "gu_cancha_lord"]

func get_store_seed() -> Dictionary:
	return {
		"snowpotato": 240.0, "grain": 240.0, "salt": 42.0, "tea": 24.0,
		"charcoal": 95.0, "fuelwood": 120.0,
	}

func get_raw_seed() -> Dictionary:
	return {
		"wool": 85.0, "yarn": 36.0, "cloth": 42.0, "dye-tropical": 12.0,
		"silver-ore": 160.0, "silver": 14.0,
		"copper-ore": 110.0, "copper": 38.0, "tin": 24.0, "bronze": 40.0,
		"timber": 48.0, "clay": 75.0, "herbs": 32.0, "beeswax": 20.0, "flour": 90.0,
	}


func _build_extra_nav() -> void:
	# Radial spokes & concentric connectors across the Great Plaza connecting the Huaca, Four Benches' Halls, Cancha streets, and Qollqa rim
	for ang_deg: float in [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]:
		var d := Vector2.from_angle(deg_to_rad(ang_deg))
		_add_nav_polyline([Vector2.ZERO, d * 95.0, d * 240.0, d * 415.0], 12.0)
	for rr: float in [165.0, 310.0]:
		var ring_pts: Array = []
		for si in range(17):
			var a := TAU * float(si % 16) / 16.0
			ring_pts.append(Vector2(cos(a), sin(a)) * rr)
		_add_nav_polyline(ring_pts, 14.0)
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 13.0):
			if j > i:
				walk.link(i, j)


func _register_lot(L: Dictionary) -> void:
	super._register_lot(L)
	var id := str(L["id"])
	if not places.has(id):
		return
	var p: Dictionary = places[id]
	if L.has("gu_door"):
		p["door"] = L["gu_door"]


func _extra_furnish_records() -> Array:
	_bench_recs.clear()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var k := str(p.get("key", ""))
		if not (k in ["gu_bench_hall", "gu_izani_tollhouse", "gu_cancha_lord"]):
			continue
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var ry := float(L.get("ry", 0.0))
		var ly := float(L.get("y", _gh(float(L["x"]), float(L["z"])))) + 0.02
		var bkey := "guari_court_bench_throne" if k == "gu_bench_hall" else "guari_court_lineage_bench"
		for sgn: float in [-1.0, 1.0]:
			var pt := _lot_local(L, sgn * 2.4, -0.6)
			_bench_recs.append({
				"place": id, "room": id, "key": bkey,
				"x": pt.x, "y": ly, "z": pt.y, "ry": ry + (PI * 0.5 if sgn < 0.0 else -PI * 0.5),
			})
	return _bench_recs


func _stand_y(_p: Vector2, gy: float) -> float:
	# All Guari streets, plaza strips, compound doorways, and puna roads sit directly on the terrain
	# (`town_root` buildings are non-walkable KBuild boxes); returning `gy` prevents snapping onto
	# streamed puna boulders, apacheta cairns, or crowd colliders while saving 60 raycasts/frame.
	return gy


func _draw_laid_containers() -> void:
	if not draw_containers_in_scene:
		return
	super._draw_laid_containers()
	if crowd != null and not _bench_recs.is_empty():
		var br := XaFurnishRef.new().draw(self, _bench_recs, "GuariLineageBenches", false, 90.0)
		if br != null:
			for b: Node in br.find_children("*", "CollisionObject3D", true, false):
				not_floor[(b as CollisionObject3D).get_rid()] = true


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	match k:
		"gu_huaca":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true}
		"gu_bench_hall":
			return {"kind": "court", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "RELAX", "WORK"], "hours": [6, 22],
				"posts": 5, "store": true,
				"shop": ["bread", "snowpotato", "grain", "fruit", "tea", "silverwork", "dyed-cloth", "clothes", "pottery"]}
		"gu_izani_tollhouse":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24],
				"posts": 5, "store": true,
				"shop": ["bread", "snowpotato", "grain", "salted-fish", "salt", "tea", "tools", "clothes", "silverwork"]}
		"gu_qollqa":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 21], "posts": 3, "store": true,
				"shop": ["snowpotato", "grain", "bread", "wool", "cloth", "dyed-cloth", "tools", "pottery"],
				"keep": {"snowpotato": 160.0, "grain": 160.0, "wool": 35.0, "bronze": 24.0}}
		"gu_cancha_lord":
			var hl := absi(id.hash()) % 6
			if hl == 0:
				return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24],
					"store": true, "shop": ["silverwork", "silver", "dyed-cloth", "clothes"],
					"lines": GuWorks.LINES["silver_assay"]}
			elif hl == 1:
				return {"kind": "shop", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24],
					"posts": 3, "store": true,
					"shop": ["bread", "snowpotato", "grain", "fruit", "tea", "clothes", "dyed-cloth", "silverwork", "pottery", "tools"]}
			return LORD_CANCHA
		"gu_cancha_mid":
			var hm := absi(id.hash()) % 20
			if hm == 0:
				return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24],
					"shop": ["bread", "flour", "grain"], "lines": GuWorks.LINES["cancha_bakehouse"]}
			elif hm == 1:
				return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24],
					"shop": ["clothes", "dyed-cloth", "cloth"], "lines": GuWorks.LINES["backstrap_weavers"]}
			elif hm == 2:
				return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24],
					"shop": ["tools", "bronze", "copper"], "lines": GuWorks.LINES["blowpipe_foundry"]}
			elif hm == 3:
				return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24],
					"shop": ["pottery", "medicine"], "lines": GuWorks.LINES["kaolin_potters"]}
			elif hm == 4:
				return {"kind": "tavern", "acts": ["SLEEP", "EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 2,
					"shop": ["tea", "bread", "snowpotato", "fruit"]}
			return CANCHA_HOUSE
		"gu_cancha_small":
			if absi(id.hash()) % 36 == 0:
				return {"kind": "store", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24], "outdoor": true,
					"shop": ["snowpotato", "grain"], "keep": {"tools": 2.0}, "lines": GuWorks.LINES["puna_terraces"]}
			return CANCHA_HOUSE
	return CANCHA_HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k == "gu_izani_tollhouse":
		return "tal_toll_baron" if i % 3 == 0 else "tal_pass_guard"
	if k == "gu_huaca":
		return "puna_excavator" if i % 3 == 0 else "kuran_legation_elder"
	if k in ["gu_bench_hall", "gu_cancha_lord"]:
		return "kuran_legation_elder" if i % 2 == 0 else "kuran_horu_burgher"
	if k == "gu_qollqa":
		return "censorate_pass_picket" if i % 2 == 0 else "yeti_watch_soldier"
	var pool := [
		"yaodong_terrace_farmer", "yaodong_terrace_farmer",
		"kuran_horu_burgher", "censorate_pass_picket",
		"yeti_watch_soldier", "kuran_legation_elder",
	]
	return pool[i % pool.size()]


func raider_actors() -> Array:
	return []


func heat_summary() -> Dictionary:
	var day_f := clock_min / 1440.0
	var hr := _hour_of(clock_min)
	var air_c := float(climate.felt_c(day_f, hr, "shade")) if climate != null else 7.0
	var sun_c := float(climate.felt_c(day_f, hr, "sun")) if climate != null else (12.0 if hr >= 7.0 and hr <= 17.5 else 3.0)
	return {
		"air_c": air_c,
		"sun_c": sun_c,
		"year_day": int(day_f) % 365,
		"hot": 0,
		"cold": 0,
		"seeking": 0,
		"struck": 0,
	}


func heat_row(h_val: float, felt_c: float, where_lbl: String) -> Dictionary:
	var hs := heat_summary()
	var lbl := "Cold" if h_val < -0.35 else ("Warm" if h_val > 0.35 else "Comfortable")
	return {
		"value": h_val,
		"label": lbl,
		"air_c": float(hs["air_c"]),
		"felt_c": felt_c,
		"where": where_lbl,
	}
