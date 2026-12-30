extends "res://xanadu/xa_placed_city_sim.gd"
## Open-World & Standalone Darling `KTown*` Settlement Simulation (`kf-darling`, Kyrene's Fall / SE Basins)
## (`godot/kyrene_fall/kf_darling_sim.gd`), mounted at 1:1 true scale inside `res://se_basins_open.tscn`
## (`kyrene.hosts["kf-darling"]`) and `res://kyrene_fall/kf_sites.tscn -- --kf-site=kf-darling`:
##   - Gated on `res://krator/sim/registry.json` under `POLITY := "yuni"`;
##   - Irrigated End-Cap Hulk terrace farm plots (`steps 4..8`, fed by the salvaged Ancient condenser headers
##     and gravity flumes) grow `grain` & `sweet-potato` (~60-67%, up to 2/3 of Darling's daily food), milled and
##     baked in Darling's bakehouses;
##   - Breakers' Yard (`ysc_breakers_shed`, `ysc_sorting_yard`), Main Street & Ranger Post smithies/workshops
##     (`dl-post-hall` Multi-Storey Circular Scrap Ranger HQ, `dl-post-barracks-1/2`, `dl-post-smithy`,
##     `dl-post-store`), Waypost (`dl-waypost`), and Sun-Tube Market trade with Ostrukh-on-Water & Siphon-Breach
##     `bactrian-camel` (`Slot_Tack_YuniGuild`) `KBeast` caravans;
##   - Real 3D bed & `KSeats` chair coordinates read directly from `res://kyrene_fall/darling-rooms.json`
##     (`KratorHamletRooms`), with deterministic `"yuni"` ethnic kinship names (`KPerson`) and rigged 3D `"yuni"` figures.

const DlWorks := preload("res://kyrene_fall/kf_darling_works.gd")
const KfDarling := preload("res://kyrene_fall/kf_darling.gd")
const KfRooms := preload("res://kyrene_fall/kf_rooms.gd")

const TRACK := Vector2(0.5980, -0.8015)
const SIDE := Vector2(0.8015, 0.5980)
const STEP_TREAD := 27.0
const STEP_RISE := 9.5

const NO_USE := ["wall", "cistern", "gate"]
const NO_KEY := ["ysc_bounty_board", "ysc_watch_tower", "ysc_wall", "ysc_gate", "swamp_gatehouse", "ysc_cistern"]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}

const SUPPLIERS := [
	{
		"id": "ostrukh_north_road",
		"name": "Ostrukh-on-Water & Loom-Cradle Yuni Guild Camel Caravan",
		"by": "train",
		"gate_sc": Vector2(-470.0, 6.0),
		"purse": 1450.0,
		"buys": ["scrap", "iron", "tools", "pottery", "candles"],
	},
	{
		"id": "siphon_breach_west",
		"name": "Siphon-Breach & Wax-Works Yuni Camel Train",
		"by": "train",
		"gate_sc": Vector2(-365.0, -230.0),
		"purse": 1550.0,
		"buys": ["iron", "scrap", "tools", "pottery", "candles", "bread"],
	},
	{
		"id": "kyrene_trail_south",
		"name": "Slabfields & Trail-Breakers Salvage Camel Train",
		"by": "train",
		"gate_sc": Vector2(-285.0, 360.0),
		"purse": 1350.0,
		"buys": ["tools", "bread", "sweet-potato", "pottery", "candles", "iron"],
	},
]

var _hulk_base_y := 0.0
var _room_seat_recs: Array = []


static func _xz_default(s: float, c: float) -> Vector2:
	return TRACK * s + SIDE * c


static func _build_darling_plan(xz_fn: Callable, height_fn: Callable, base_y: float, rooms_ref: RefCounted = null) -> Array:
	var plan: Dictionary = KfDarling.plan()
	var rdoc: Dictionary = KfRooms.doc()
	var ways: Array = []
	var wid := 0
	for st_v: Variant in (plan.get("streets", []) as Array):
		var st_d: Dictionary = st_v
		var pts: Array = []
		for q_v: Variant in (st_d.get("line", []) as Array):
			var q: Array = q_v
			var w := xz_fn.call(float(q[0]), float(q[1])) as Vector2
			pts.append([w.x, w.y])
		if pts.size() >= 2:
			ways.append({"id": "dl.street.%d" % wid, "w": float(st_d.get("w", 7.0)), "pts": pts})
			wid += 1
	for ln_v: Variant in (plan.get("lanes", []) as Array):
		var pts2: Array = []
		for q2_v: Variant in (ln_v as Array):
			var q2: Array = q2_v
			var w2 := xz_fn.call(float(q2[0]), float(q2[1])) as Vector2
			pts2.append([w2.x, w2.y])
		if pts2.size() >= 2:
			ways.append({"id": "dl.lane.%d" % wid, "w": 4.2, "pts": pts2})
			wid += 1
	# Great Stair spine, two side stairs (q = +-70 m), foot collector, & step gangways connecting foot town to step-homes (0..3) and irrigated crop terraces (4..10)
	for q_stair: Array in [["dl.great_stair", 0.0, 6.0], ["dl.side_stair.w", -70.0, 3.8], ["dl.side_stair.e", 70.0, 3.8]]:
		var stair_pts: Array = []
		for k_s in range(-1, 11):
			var sc_p := KfDarling.cap_at(float(q_stair[1]), float(k_s) * STEP_TREAD + 3.0)
			var wp := xz_fn.call(sc_p.x, sc_p.y) as Vector2
			stair_pts.append([wp.x, wp.y])
		ways.append({"id": str(q_stair[0]), "w": float(q_stair[2]), "pts": stair_pts})
	for k_g in range(-1, 11):
		var g_pts: Array = []
		for q_g: float in [-140.0, -70.0, -28.0, 0.0, 28.0, 70.0, 140.0]:
			var gp_sc := KfDarling.cap_at(q_g, float(k_g) * STEP_TREAD + (3.0 if k_g < 0 else 5.0))
			var gp_w := xz_fn.call(gp_sc.x, gp_sc.y) as Vector2
			g_pts.append([gp_w.x, gp_w.y])
		ways.append({"id": "dl.step_way.%d" % (k_g + 1), "w": 4.2 if k_g < 0 else 3.5, "pts": g_pts})

	var lots: Array = []
	var seat_recs: Array = []
	for p_v: Variant in (plan.get("pieces", []) as Array):
		var p: Dictionary = p_v
		var use := str(p.get("use", ""))
		var key := str(p.get("key", ""))
		if NO_USE.has(use) or NO_KEY.has(key):
			continue
		var pid := str(p["id"])
		var w_pos := xz_fn.call(float(p["s"]), float(p["c"])) as Vector2
		var f_dir := xz_fn.call(float(p["fs"]), float(p["fc"])) as Vector2
		var ry := atan2(f_dir.x, f_dir.y)
		var py := float(height_fn.call(w_pos.x, w_pos.y))
		if p.has("step"):
			py = base_y + 1.5 + float(p["step"]) * STEP_RISE - 0.1
		if rooms_ref != null and (rooms_ref.get("at") as Dictionary).has(pid):
			var rl_at: Dictionary = (rooms_ref.get("at") as Dictionary)[pid]
			w_pos = Vector2(float(rl_at["x"]), float(rl_at["z"]))
			py = float(rl_at["y"])
			ry = float(rl_at["ry"])
		var rkey := KfRooms.key_of(p)
		var dbeds: Array = []
		var door_override: Variant = null
		if rkey != "" and (rdoc.get("rooms", {}) as Dictionary).has(rkey):
			var rdef: Dictionary = (rdoc["rooms"] as Dictionary)[rkey]
			var l_rec := {"id": pid, "key": rkey, "x": w_pos.x, "y": py, "z": w_pos.y, "ry": ry}
			var d_rec: Dictionary = rdef.get("door", {})
			if d_rec.has("stair"):
				var st_a: Array = d_rec["stair"]
				var dw := KfRooms.world(l_rec, float(st_a[0]), 0.0, float(st_a[1]))
				door_override = Vector2(dw.x, dw.z)
			var lay: Dictionary = KratorHamletRooms.layout_for(rkey, pid)
			for rt_v: Variant in (lay.get("routes", []) as Array):
				var rt: Dictionary = rt_v
				if str(rt.get("act", "")) == "sleep":
					var at_a: Array = rt["at"]
					var bw := KfRooms.world(l_rec, float(at_a[0]), float(rdef.get("floor", 0.12)), float(at_a[2]))
					var wide := float(at_a[4])
					var deep := float(at_a[6])
					var bry := ry + float(at_a[3]) + (PI * 0.5 if wide > deep else 0.0)
					var b_span := minf(wide, deep)
					dbeds.append(Vector2(bw.x, bw.z))
					if int(p.get("live", 1)) >= 2 and b_span >= 1.1:
						var side_off := Vector2(cos(bry), -sin(bry)) * 0.36
						dbeds.append(Vector2(bw.x, bw.z) + side_off)
			for fp_v: Variant in (lay.get("pieces", []) as Array):
				var fp: Dictionary = fp_v
				var fkey := str(fp.get("key", ""))
				if KSeats.kind_of(fkey) != "":
					var fw := KfRooms.world(l_rec, float(fp["x"]), float(fp["y"]), float(fp["z"]))
					seat_recs.append({
						"place": pid, "room": pid, "key": fkey,
						"x": fw.x, "y": fw.y, "z": fw.z, "ry": ry + float(fp.get("ry", 0.0)),
					})
		var L := {
			"id": pid, "key": key, "kit": "abyss-salvage", "v": int(p.get("v", 0)),
			"use": use, "people": maxi(1, int(p.get("live", 0))),
			"x": w_pos.x, "y": py, "z": w_pos.y, "ry": ry,
			"w": float(p.get("w", 10.0)), "d": float(p.get("d", 10.0)), "h": 6.0,
		}
		if p.has("step"):
			L["step"] = int(p["step"])
		if rkey != "" and (rdoc.get("rooms", {}) as Dictionary).has(rkey):
			L["darling_floor"] = float(((rdoc["rooms"] as Dictionary)[rkey] as Dictionary).get("floor", 0.0))
		if not dbeds.is_empty():
			L["darling_beds"] = dbeds
		if door_override is Vector2:
			L["darling_door"] = door_override
		lots.append(L)

	# 14 Irrigated End-Cap Hulk Terrace Farm Plots (`steps 4..10`, east & west of the Great Stair, watered by the Ancient condenser flumes)
	for k_f in range(4, 11):
		for side_i in [-1, 1]:
			var q_f := float(side_i) * 34.0
			var sc_f := KfDarling.cap_at(q_f, float(k_f) * STEP_TREAD + 11.5)
			var wf := xz_fn.call(sc_f.x, sc_f.y) as Vector2
			var fy := base_y + 1.5 + float(k_f) * STEP_RISE
			lots.append({
				"id": "dl.field.step_%d_%s" % [k_f, "w" if side_i < 0 else "e"],
				"key": "hulk_terrace_field", "kit": "abyss-salvage", "v": 0,
				"use": "hulk_field", "step": k_f, "people": 0,
				"x": wf.x, "y": fy, "z": wf.y, "ry": 0.0,
				"w": 18.0, "d": 14.0, "h": 1.2,
			})

	var mkt: Dictionary = plan.get("market", {"s": -198.0, "c": 4.0, "r": 26.0})
	var mw := xz_fn.call(float(mkt.get("s", -198.0)), float(mkt.get("c", 4.0))) as Vector2
	var sups: Array = []
	for S_v: Variant in SUPPLIERS:
		var S: Dictionary = (S_v as Dictionary).duplicate(true)
		var g_sc: Vector2 = S["gate_sc"]
		S["gate"] = xz_fn.call(g_sc.x, g_sc.y)
		sups.append(S)

	var T := Town.new()
	T.laid = {
		"census": {"people": 2000},
		"base_y": base_y,
		"lots": lots,
		"ways": ways,
		"seat_recs": seat_recs,
		"suppliers": sups,
		"focal_squares": [
			{"id": "scrap_market", "name": "Darling Scrap Market Ring", "cx": mw.x, "cz": mw.y, "r": float(mkt.get("r", 24.0))},
		],
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"px": [1560.0, 1400.0]}
	return [T, G]


static func adapt_from_host(host: Node3D, rooms_ref: RefCounted = null) -> Array:
	var base_y := float(host.get("_base"))
	return _build_darling_plan(Callable(host, "_xz"), Callable(host, "height"), base_y, rooms_ref)


static func adapt_standalone(base_y: float = 420.0) -> Array:
	return _build_darling_plan(Callable(KfDarling, "cap_at").bind() if false else func(s: float, c: float) -> Vector2: return _xz_default(s, c),
		func(_x: float, _z: float) -> float: return base_y, base_y, null)


func _init() -> void:
	census = 2000
	max_embodied_people = 620
	opening_treasury = 32000.0


func get_settlement_slug() -> String:
	return "darling"

func get_city_title() -> String:
	return "Darling"

func get_default_polity() -> String:
	return DlWorks.POLITY

func get_names_map() -> Dictionary:
	return DlWorks.NAMES

func get_goods() -> Array:
	return DlWorks.GOODS

func get_food() -> Array:
	return DlWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.24, "sweet-potato": 0.18, "grain": 0.10, "salted-fish": 0.10, "fruit": 0.08}

func get_meal_kg() -> float:
	return DlWorks.MEAL

func get_price() -> Dictionary:
	return DlWorks.PRICE

func get_kg_m3() -> Dictionary:
	return DlWorks.KG_M3

func get_spoil() -> Dictionary:
	return DlWorks.SPOIL

func get_govern() -> Dictionary:
	return DlWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return DlWorks.GOVERN_POLICY

func get_currency() -> String:
	return "yuni_scrip"

func get_currency_label() -> String:
	return "Yuni Guild Scrip"

func get_tiers() -> Array:
	return [
		"peasant", "trade", "trooper", "geomancer", "sentinel",
		"breacher", "yuni_comms_ranger", "yuni_outback_scout", "yuni_field_medic",
	]

func get_pool_cultures() -> Array:
	return ["yuni"]

func _people_culture_for_place(_p: Dictionary, _i: int) -> String:
	return "yuni"

func get_pack_fauna() -> String:
	return "bactrian-camel"

func get_pack_tack(_beast_idx: int) -> Array:
	return ["Slot_Tack_YuniGuild"]

func get_pack_kg() -> float:
	return 240.0

func get_caravan_buys() -> Array:
	return ["scrap", "iron", "tools", "pottery", "candles", "bread", "sweet-potato"]

func get_suppliers() -> Array:
	return laid.get("suppliers", []) as Array

func get_harbour_depot_keys() -> Array:
	return []

func get_depot_keys() -> Array:
	return ["ysc_vault_hall", "swamp_storehouse", "ysc_granary", "ysc_arcade_shop", "swamp_ribbed_rotunda"]

func get_store_seed() -> Dictionary:
	return {"grain": 160.0, "sweet-potato": 140.0, "salt": 28.0, "tea": 16.0, "charcoal": 75.0, "fuelwood": 95.0}

func get_raw_seed() -> Dictionary:
	return {
		"scrap": 85.0, "iron": 60.0, "timber": 35.0, "clay": 65.0,
		"beeswax": 32.0, "cordage": 16.0, "flour": 70.0,
	}


func _build_extra_nav() -> void:
	_hulk_base_y = float(laid.get("base_y", 0.0))
	_room_seat_recs = laid.get("seat_recs", []) as Array
	# Explicitly link crossing streets, lanes, Sun-Tube market ways, and End-Cap Hulk stair junctions
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 12.5):
			if j > i:
				walk.link(i, j)


func _extra_furnish_records() -> Array:
	return _room_seat_recs


func _register_lot(L: Dictionary) -> void:
	super._register_lot(L)
	var id := str(L["id"])
	if not places.has(id):
		return
	var p: Dictionary = places[id]
	if L.has("darling_door"):
		p["door"] = L["darling_door"]
	if L.has("darling_beds"):
		var dbeds: Array = L["darling_beds"]
		if not dbeds.is_empty():
			p["beds"] = dbeds.duplicate()
			p["drawn_beds"] = true


func _lay_place(id: String) -> void:
	super._lay_place(id)
	var p: Dictionary = places.get(id, {})
	var lot: Dictionary = p.get("lot", {})
	if lot.is_empty() or not p.has("containers"):
		return
	if lot.has("step"):
		var sy := float(lot.get("y", 0.0))
		for cr_v: Variant in (p["containers"] as Array):
			(cr_v as Dictionary)["y"] = sy
	elif lot.has("darling_floor"):
		var fy := float(lot.get("y", 0.0)) + float(lot["darling_floor"])
		for cr2_v: Variant in (p["containers"] as Array):
			if bool((cr2_v as Dictionary).get("laid", false)):
				(cr2_v as Dictionary)["y"] = fy


func _stand_y(p: Vector2, gy: float) -> float:
	# Exact analytical elevation across Darling's End-Cap Hulk terraces (`steps 0..10` + central Great Stair)
	# and basin ground (`Main Street`, `Sun-Tube Market`, `Ranger Post`, `Breakers' Yard`), so downward
	# raycasts never catch the hollow Sun-Tube's overhead arch roof or streamed `kf_collide` building boxes.
	var s := p.dot(TRACK)
	var c := p.dot(SIDE)
	var cap: Dictionary = KfDarling.plan().get("cap", {})
	if not cap.is_empty():
		var ds := s - float(cap.get("s", -92.0))
		var dc := c - float(cap.get("c", -10.0))
		var a := deg_to_rad(float(cap.get("ang", 25.0)))
		var arc := float(cap.get("arc", 1300.0))
		var half := float(cap.get("half", 330.0))
		var m := ds * cos(a) + dc * sin(a)
		var n := -ds * sin(a) + dc * cos(a)
		var up := Vector2(m + arc, n).length() - arc
		var q := arc * atan2(n, m + arc)
		if up >= 0.0 and up < 11.0 * STEP_TREAD and absf(q) <= half:
			if absf(q) < 4.5:
				return _hulk_base_y + 1.5 + (up / STEP_TREAD) * STEP_RISE
			var k_st := clampi(int(floorf(up / STEP_TREAD)), 0, 10)
			return _hulk_base_y + 1.5 + float(k_st) * STEP_RISE
	return gy


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var use := str(L.get("use", ""))
	var k := base_key(str(L.get("key", "")))
	if use == "hulk_field" or k == "hulk_terrace_field":
		return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
			"shop": ["grain", "sweet-potato"], "keep": {"tools": 2.0}, "lines": DlWorks.LINES["hulk_irrigated_terrace"]}
	if use == "ranger post":
		match k:
			"ysc_rangers_hall":
				return {"kind": "court", "acts": ["WORK", "SOCIALIZE", "RELAX"], "hours": [0, 24], "posts": 5}
			"ysc_barracks":
				return {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 4}
			"swamp_workshop":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"shop": ["tools"], "lines": DlWorks.LINES["scrap_smithy"]}
			"swamp_storehouse":
				return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [6, 20], "posts": 3, "store": true,
					"shop": ["bread", "sweet-potato", "grain", "salted-fish", "tools", "candles"],
					"keep": {"grain": 110.0, "sweet-potato": 80.0, "iron": 35.0}}
	match use:
		"breaking", "sorting":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": k == "ysc_sorting_yard",
				"shop": ["scrap", "iron"], "lines": DlWorks.LINES["breakers_salvage"]}
		"works":
			var h := absi(id.hash()) % 3
			if h == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["bread", "flour"], "lines": DlWorks.LINES["hulk_bakehouse"]}
			elif h == 1:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"shop": ["tools"], "lines": DlWorks.LINES["scrap_smithy"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["pottery", "candles"], "lines": DlWorks.LINES["town_craft"]}
		"granary":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "store": true,
				"shop": ["bread", "flour", "grain", "sweet-potato"], "lines": DlWorks.LINES["hulk_bakehouse"]}
		"store":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [6, 20], "posts": 4, "store": true,
				"shop": ["grain", "sweet-potato", "bread", "scrap", "iron", "tools"],
				"keep": {"grain": 140.0, "sweet-potato": 110.0, "scrap": 50.0, "iron": 40.0}}
		"shop":
			if absi(id.hash()) % 5 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["bread", "flour"], "lines": DlWorks.LINES["hulk_bakehouse"]}
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2,
				"shop": ["bread", "sweet-potato", "grain", "salted-fish", "fruit", "tea", "tools", "pottery", "candles"]}
		"tube market":
			var ht := absi(id.hash())
			if ht % 13 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
					"shop": ["bread", "flour"], "lines": DlWorks.LINES["hulk_bakehouse"]}
			elif ht % 4 == 1:
				return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2, "outdoor": true,
					"shop": ["bread", "sweet-potato", "grain", "salted-fish", "fruit", "tea", "tools", "pottery", "candles"]}
			return {"kind": "shade", "acts": ["SOCIALIZE", "RELAX"], "hours": [6, 21], "posts": 0, "outdoor": true}
		"home":
			if L.has("step") and int(L["step"]) == 2 and absi(id.hash()) % 3 == 0:
				return {"kind": "store", "acts": ["EAT", "DRINK", "BUY", "WORK"], "hours": [5, 21], "posts": 3, "store": true,
					"shop": ["grain", "sweet-potato", "bread", "salted-fish", "fruit", "tools"],
					"keep": {"grain": 130.0, "sweet-potato": 130.0, "bread": 85.0}}
			return HOUSE
		"caravan hall":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 5,
				"store": true, "shop": ["bread", "sweet-potato", "grain", "salted-fish", "tea", "tools", "candles"]}
		"tavern":
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 23], "posts": 3,
				"shop": ["tea", "bread", "sweet-potato", "fruit"]}
		"waypost", "town hall":
			return {"kind": "court", "acts": ["WORK", "SOCIALIZE", "RELAX"], "hours": [6, 21], "posts": 4}
		"breakers' lodge":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24], "posts": 3}
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var lot: Dictionary = p.get("lot", {})
	var use := str(lot.get("use", ""))
	var k := str(p.get("key", ""))
	if use == "ranger post":
		var rtiers := ["yuni_comms_ranger", "yuni_outback_scout", "sentinel", "trooper", "yuni_field_medic"]
		return rtiers[i % rtiers.size()]
	if use in ["waypost", "town hall"] or k == "ysc_waypost":
		return "geomancer"
	if use in ["breaking", "sorting"]:
		return "breacher" if i % 2 == 0 else "peasant"
	if use in ["shop", "tube market", "caravan hall"]:
		return "trade"
	var pool := ["peasant", "peasant", "trade", "breacher", "trooper", "yuni_outback_scout", "geomancer"]
	return pool[i % pool.size()]


func food_self_sufficiency_report() -> Dictionary:
	var grown := 0.0
	for g_f: String in ["grain", "sweet-potato", "bread"]:
		if ledger.has(g_f):
			if g_f in ["grain", "sweet-potato"]:
				grown += float((ledger[g_f] as Dictionary).get("made", 0.0))
			elif g_f == "bread":
				# Count the 0.4 kg milling/baking weight gain above flour so grain->flour->bread isn't double-counted
				grown += float((ledger["bread"] as Dictionary).get("made", 0.0)) * (0.4 / 1.4)
	# Actual human food eaten by embodied citizens (metrics["meals"] * get_meal_kg()), without double-counting grain milled into flour
	var eaten := float(metrics.get("meals", 0)) * get_meal_kg()
	if eaten <= 1e-6:
		for g_e: String in get_food():
			if ledger.has(g_e):
				eaten += float((ledger[g_e] as Dictionary).get("consumed", 0.0))
	return {
		"local_food_grown_kg": grown,
		"total_food_consumed_kg": eaten,
		"local_share": clampf(grown / maxf(eaten, 1e-6), 0.0, 1.0),
	}
