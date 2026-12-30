extends "res://xanadu/xa_placed_city_sim.gd"
## Embodied Upper Lake (Lake Erehwon) Towns, Islands & Ring Settlements `KTown*` Simulation
## (`godot/xanadu/xa_upper_lake_sim.gd`), strictly gated on `res://krator/sim/registry.json` (`UlWorks`):
##   - **Phēr** (`spher0north1`, pop. 6,000, North-Shore seat, Fair Ground, Bonded Customs Harbour & Smuggler Boathouse);
##   - **All 20 Upper Lake Shore Towns** (`godot/data/xanadu-lake/towns.json`, `xs_lake_towns_mount.gd`):
##     role-specialized production lines (`alph-head`, `hot-bath`, `tea-terraces`, `pottery`, `saffron`, `weaver`,
##     `boatyard`, `garden`, `quarry`, `orchard`, `lotus`, `fish-market`, `stack`, `hive`, `mulberry`, `net`,
##     `cocoa`, `mouth`, `old-thalaba`, `dyer`);
##   - **All 7 Lake Erehwon Island Settlements**: `Grēt-Āil` (`sgretail0001`, Order of the Azure Dream Head Monastery),
##     `West-Ēn` (`great_isle_west`), `Nōr-Shōr` (`great_isle_north`), `Īst-Ēn` (`great_isle_east`),
##     `Bē-Āil` (`bay_isle`), `Wesṭ-Āil` (`west_isle`), `Lāiṭ-Hāus` (`east_isle`) — 100% Lake Erehwon barge trade;
##   - **Caves of Ice Sanctuary** (`er.caves`) and **Phēr's 6 Farming Ring Hamlets** (`pher_farm_1..6`).

const UlWorks := preload("res://xanadu/xa_upper_lake_works.gd")
const XaPherTown := preload("res://xanadu/xa_pher_town.gd")
const XaSouthSitesTown := preload("res://xanadu/xa_south_sites_town.gd")
const XaCavesOfIceTown := preload("res://xanadu/xa_caves_of_ice_town.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")

const LAKE_Y := -520.0

const NO_PLACE := [
	"xa_garden_gate", "xa_gate", "xa_palace_gate", "qb_gate_temple", "qb_wall", "qb_wall_corner",
	"xa_stepped_tank", "xa_lily_pond", "qb_ad_lotus_pond", "xa_screen_wall", "xa_stupa", "qb_chorten",
	"xa_wheel_house", "qb_wheel_house", "qb_great_wheel", "xa_bridge", "xa_river_span", "qb_ad_mole",
	"xa_ghat", "qb_ghats", "xa_barge", "xa_fishing_boat", "xa_planters", "xa_rill", "xa_garden_walk",
	"xa_star_court",
]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24], "posts": 3}

const LAKE_TOWN_POPS := {
	"alph-head": 4000, "hot-bath": 1800, "tea-terraces": 2000, "pottery": 1500, "saffron": 1800,
	"weaver": 2500, "boatyard": 2000, "garden": 1800, "quarry": 1500, "orchard": 1600,
	"lotus": 1500, "fish-market": 4000, "stack": 900, "hive": 1200, "mulberry": 2200,
	"net": 1400, "cocoa": 1800, "mouth": 1500, "old-thalaba": 600, "dyer": 1400,
}

const SPECIALTY_LINES := {
	"alph-head": "boatyard_sawpit",
	"hot-bath": "bath_apothecary",
	"tea-terraces": "tea_estate",
	"pottery": "kiln_pottery",
	"saffron": "saffron_incense",
	"weaver": "brocade_weaver",
	"boatyard": "boatyard_sawpit",
	"garden": "orchard_garden",
	"quarry": "stone_quarry",
	"orchard": "orchard_garden",
	"lotus": "lotus_reed_mats",
	"fish-market": "lake_fishery",
	"stack": "lake_fishery",
	"hive": "apiary_chandlery",
	"mulberry": "silk_reeling",
	"net": "net_ropewalk",
	"cocoa": "cacao_house",
	"mouth": "lake_fishery",
	"old-thalaba": "lake_fishery",
	"dyer": "dye_house",
	"pher": "brocade_weaver",
	"pher_ring": "pher_ring_farm",
	"gret_ail": "apiary_chandlery",
	"bay_isle": "lake_fishery",
	"west_isle": "lake_fishery",
	"east_isle": "lake_fishery",
	"caves_of_ice": "bath_apothecary",
	"fishery": "lake_fishery",
	"herding": "pher_ring_farm",
}

const SPECIALTY_EXPORTS := {
	"alph-head": ["ship-timber", "timber", "tools", "salted-fish", "bread"],
	"hot-bath": ["medicine", "herbs", "tea", "bread", "fruit"],
	"tea-terraces": ["tea", "tea-leaf", "salted-fish", "bread"],
	"pottery": ["pottery", "salted-fish", "bread"],
	"saffron": ["saffron", "incense", "dried-fruit", "bread"],
	"weaver": ["brocade", "silk-cloth", "dyed-cloth", "bread"],
	"boatyard": ["ship-timber", "timber", "cordage", "tools", "salted-fish"],
	"garden": ["fruit", "dried-fruit", "herbs", "bread"],
	"quarry": ["marble", "tools", "salted-fish", "bread"],
	"orchard": ["fruit", "dried-fruit", "honey", "bread"],
	"lotus": ["mats", "salted-fish", "fish", "bread"],
	"fish-market": ["salted-fish", "fish", "cordage", "bread"],
	"stack": ["salted-fish", "fish", "bread"],
	"hive": ["honey", "candles", "beeswax", "fruit", "bread"],
	"mulberry": ["silk", "cocoons", "salted-fish", "bread"],
	"net": ["cordage", "salted-fish", "fish", "bread"],
	"cocoa": ["cacaocake", "cacao", "fruit", "bread"],
	"mouth": ["salted-fish", "fish", "ship-timber", "bread"],
	"old-thalaba": ["salted-fish", "fish", "grain", "bread"],
	"dyer": ["dyed-cloth", "salted-fish", "bread"],
	"pher": ["sake", "arrack", "brocade", "dyed-cloth", "salted-fish", "tools", "bread"],
	"pher_ring": ["grain", "fodder", "fruit", "bread", "tools"],
	"gret_ail": ["honey", "candles", "cordage", "salted-fish", "dried-fruit", "bread"],
	"bay_isle": ["fish", "salted-fish", "fruit", "bread"],
	"west_isle": ["salted-fish", "fish", "mats", "cordage", "bread"],
	"east_isle": ["salted-fish", "fish", "bread"],
	"caves_of_ice": ["medicine", "herbs", "bread"],
	"fishery": ["salted-fish", "fish", "cordage", "bread"],
	"herding": ["grain", "fodder", "fruit", "salted-fish", "bread"],
}

var site_key := "pher"
var trade_kind := "pher"
var is_island := false
var draw_containers_in_scene := true


static func _bounds_and_gates(lots: Array, ways: Array, water_dir_z: float) -> Dictionary:
	var min_x := INF; var max_x := -INF
	var min_z := INF; var max_z := -INF
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var x := float(L.get("x", 0.0))
		var z := float(L.get("z", 0.0))
		min_x = minf(min_x, x); max_x = maxf(max_x, x)
		min_z = minf(min_z, z); max_z = maxf(max_z, z)
	if not is_finite(min_x):
		min_x = -80.0; max_x = 80.0; min_z = -80.0; max_z = 80.0
	var water_z := (max_z + 110.0) if water_dir_z > 0.0 else (min_z - 110.0)
	var land_z := (min_z - 24.0) if water_dir_z > 0.0 else (max_z + 24.0)
	var gate_a := Vector2(min_x, land_z)
	var gate_b := Vector2(max_x, land_z)
	var best_a := -INF
	var best_b := -INF
	for w_v: Variant in ways:
		var pts: Array = (w_v as Dictionary).get("pts", [])
		for end_i: int in [0, pts.size() - 1]:
			if end_i < 0 or end_i >= pts.size():
				continue
			var p := Vector2(float((pts[end_i] as Array)[0]), float((pts[end_i] as Array)[1]))
			var inland_score := (-p.y if water_dir_z > 0.0 else p.y)
			if p.x <= 0.5 * (min_x + max_x) and inland_score - p.x * 0.25 > best_a:
				best_a = inland_score - p.x * 0.25
				gate_a = p
			if p.x >= 0.5 * (min_x + max_x) and inland_score + p.x * 0.25 > best_b:
				best_b = inland_score + p.x * 0.25
				gate_b = p
	return {"water_z": water_z, "gate_a": gate_a, "gate_b": gate_b, "cx": 0.5 * (min_x + max_x), "cz": 0.5 * (min_z + max_z)}


static func adapt_pher_doc(raw_doc: Dictionary, height_fn: Callable) -> Array:
	var doc := raw_doc.duplicate(true)
	XaPherTown.add_venues(doc)
	var page_lots := XsLakeTownBuild.page_lots(doc)
	var lots: Array = []
	var idx := 0
	for rl_v: Variant in page_lots:
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk) or bool(L.get("garden", false)):
			continue
		if str(L.get("id", "")) == "":
			L["id"] = "pher.lot.%d" % idx
		idx += 1
		if not L.has("people") and (bk.begins_with("xa_atl_") or bk.begins_with("xa_andean_") or bk.begins_with("xa_mid") or bk.begins_with("xa_poor") or bk.begins_with("xa_rich") or bk.begins_with("xa_house")):
			L["people"] = 6
		lots.append(L)
	var ways: Array = []
	for w_v: Variant in (doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "pher.way")), "w": float(w.get("w", 5.5)), "pts": w["pts"]})
	var focal: Array = []
	var sqs: Dictionary = doc.get("squares", {})
	if sqs.has("lower"):
		var sl: Dictionary = sqs["lower"]
		focal.append({"id": "lower_fair", "name": "Lower Main Square & Fair Ground", "cx": float(sl["cx"]), "cz": float(sl["cz"]), "r": 26.0})
	if sqs.has("upper"):
		var su: Dictionary = sqs["upper"]
		focal.append({"id": "upper_citadel", "name": "Upper Citadel Square", "cx": float(su["cx"]), "cz": float(su["cz"]), "r": 22.0})
	# In Phēr's frame, +z is SSW out into Lake Erehwon, -z is NNE inland
	var bg := _bounds_and_gates(lots, ways, 1.0)
	var T := Town.new()
	T.laid = {
		"key": "pher", "name": "Pher", "trade": "pher", "is_island": false,
		"census": {"people": 6000}, "datum_m": LAKE_Y,
		"lots": lots, "ways": ways, "focal_squares": focal, "bounds": bg,
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": LAKE_Y}, "px": [844.0, 1490.0]}
	return [T, G]


static func load_pher_from_disk() -> Array:
	var P := XaPherTown.new()
	if not P.load_data():
		return []
	var res := adapt_pher_doc(P.laid, func(x: float, z: float) -> float: return P.height_at(x, z))
	if res.size() >= 2 and res[1] != null:
		(res[1] as Ground).keep = P
	return res


static func adapt_lake_town_doc(t_doc: Dictionary, height_fn: Callable, title_override: String = "") -> Array:
	var tkey := str(t_doc.get("key", "tea-terraces"))
	var page_lots := XsLakeTownBuild.page_lots(t_doc)
	var lots: Array = []
	var idx := 0
	for rl_v: Variant in page_lots:
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk) or bool(L.get("garden", false)):
			continue
		if str(L.get("id", "")) == "":
			L["id"] = "lt.%s.lot.%d" % [tkey, idx]
		idx += 1
		if not L.has("people") and (bk.begins_with("xa_atl_") or bk.begins_with("xa_andean_") or bk.begins_with("xa_mid") or bk.begins_with("xa_poor") or bk.begins_with("xa_rich") or bk.begins_with("xa_house")):
			L["people"] = 6
		lots.append(L)
	var ways: Array = []
	for w_v: Variant in (t_doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "lt.way")), "w": float(w.get("w", 5.0)), "pts": w["pts"]})
	# In xanadu-lake towns.json, -z faces Lake Erehwon water, +z climbs inland
	var bg := _bounds_and_gates(lots, ways, -1.0)
	var pop := int(LAKE_TOWN_POPS.get(tkey, maxi(600, lots.size() * 4)))
	var nm := title_override if title_override != "" else str(t_doc.get("name", tkey.capitalize()))
	var T := Town.new()
	T.laid = {
		"key": tkey, "name": nm, "trade": tkey, "is_island": false,
		"census": {"people": pop}, "datum_m": LAKE_Y,
		"lots": lots, "ways": ways,
		"focal_squares": [{"id": "harbour_square", "name": nm + " Harbour Square", "cx": float(bg["cx"]), "cz": float(bg["cz"]), "r": 18.0}],
		"bounds": bg,
	}
	var G := Ground.new()
	G.fn = height_fn
	var fr: Dictionary = t_doc.get("frame", {})
	G.meta = {"lake": {"level_m": LAKE_Y}, "px": fr.get("px", [845.0, 1505.0])}
	return [T, G]


static func load_lake_town_from_disk(tkey: String) -> Array:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-lake/towns.json"))
	if not (doc is Dictionary):
		return []
	for t_v: Variant in ((doc as Dictionary).get("towns", []) as Array):
		var t: Dictionary = t_v
		if str(t.get("key", "")) == tkey:
			var h_fn := func(x: float, z: float) -> float:
				return LAKE_Y + maxf(1.2, z * 0.04)
			# Sample exact page heights from the lots' own heights if running standalone without region
			var pts: Array = []
			for l_v: Variant in (t.get("lots", []) as Array):
				var l: Dictionary = l_v
				pts.append(Vector3(float(l.get("x", 0.0)), LAKE_Y + float(l.get("y", 2.0)), float(l.get("z", 0.0))))
			if not pts.is_empty():
				h_fn = func(x: float, z: float) -> float:
					var bd := INF
					var by := LAKE_Y + 2.5
					for p3: Vector3 in pts:
						var dd := (x - p3.x) * (x - p3.x) + (z - p3.z) * (z - p3.z)
						if dd < bd:
							bd = dd
							by = p3.y
					return by
			return adapt_lake_town_doc(t, h_fn)
	return []


static func adapt_south_site_doc(skey: String, raw_laid: Dictionary, height_fn: Callable, p_is_island: bool = true) -> Array:
	var S := XaSouthSitesTown.new()
	S.site_id = skey
	S.laid = raw_laid.duplicate(true)
	var fr: Dictionary = raw_laid.get("frame", {})
	S._datum_m = float(fr.get("datum_m", LAKE_Y))
	var sp := S.split_and_resolve_lots(height_fn)
	var lots: Array = []
	var idx := 0
	var house_n := 0
	for rl_v: Variant in (sp["buildings"] as Array):
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk) or bool(L.get("gate", false)):
			continue
		if str(L.get("id", "")) == "":
			L["id"] = "ss.%s.lot.%d" % [skey, idx]
		idx += 1
		if bk in ["qb_row_mid", "qb_row_poor", "qb_hostel", "xa_mid_a", "xa_poor_a", "xa_poor_b", "xa_poor_c", "xa_andean_poor"] or bk.begins_with("xa_atl_"):
			L["people"] = int(L.get("people", 8 if bk == "qb_hostel" else 6))
			house_n += 1
		lots.append(L)
	# Compact islet/outpost sites (e.g. east_isle with 5 lots) get resident keeper quarters so workers sleep on real beds & eat 2 meals/day
	if house_n < 3:
		for L2_v: Variant in lots:
			var L2: Dictionary = L2_v
			var bk2 := base_key(str(L2.get("key", "")))
			if bk2 in ["xa_customs_house", "xa_lighthouse", "xa_teahouse", "xa_vault_pavilion"]:
				L2["people"] = 6
				L2["keeper_quarters"] = true
	var ways: Array = []
	for w_v: Variant in (raw_laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "ss.way")), "w": float(w.get("w", 4.5)), "pts": w["pts"]})
	for st_v: Variant in (raw_laid.get("stairs", []) as Array):
		var F: Dictionary = st_v
		if F.has("a") and F.has("b"):
			ways.append({"id": "ss.stair.%d" % ways.size(), "w": float(F.get("w", 4.0)), "pts": [F["a"], F["b"]]})
	var water_dir := 1.0
	var boats: Array = raw_laid.get("boats", [])
	if not boats.is_empty():
		var bz := 0.0
		for b_v: Variant in boats:
			bz += float((b_v as Dictionary).get("z", 0.0))
		bz /= float(boats.size())
		water_dir = 1.0 if bz >= 0.0 else -1.0
	var bg := _bounds_and_gates(lots, ways, water_dir)
	var pop_map := {"gret_ail": 304, "bay_isle": 300, "west_isle": 400, "east_isle": 200}
	var nm := str(fr.get("name", skey.capitalize()))
	var T := Town.new()
	T.laid = {
		"key": skey, "name": nm, "trade": skey, "is_island": p_is_island,
		"census": {"people": int(pop_map.get(skey, maxi(120, lots.size() * 6)))},
		"datum_m": float(fr.get("datum_m", LAKE_Y)),
		"lots": lots, "ways": ways,
		"focal_squares": [{"id": "island_court", "name": nm + " Court", "cx": float(bg["cx"]), "cz": float(bg["cz"]), "r": 16.0}],
		"bounds": bg,
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": LAKE_Y}, "px": [845.0, 1502.5]}
	return [T, G]


static func load_south_site_from_disk(skey: String, p_is_island: bool = true) -> Array:
	var S := XaSouthSitesTown.new()
	if not S.load_site(skey):
		return []
	var res := adapt_south_site_doc(skey, S.laid, func(x: float, z: float) -> float: return S.height_at(x, z), p_is_island)
	if res.size() >= 2 and res[1] != null:
		(res[1] as Ground).keep = S
	return res


static func adapt_caves_doc(raw_laid: Dictionary, height_fn: Callable, datum_y: float = -315.0) -> Array:
	var C := XaCavesOfIceTown.new()
	C.laid = raw_laid.duplicate(true)
	C.datum_m = datum_y
	var plots := C.resolved_lots(height_fn)
	var lots: Array = []
	for L_v: Variant in plots:
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		if str(L.get("id", "")) == "":
			L["id"] = "caves.lot.%d" % lots.size()
		if bk in ["xa_lhakhang", "xa_kiosk"]:
			L["people"] = 6
			L["keeper_quarters"] = true
		lots.append(L)
	var ways: Array = []
	for w_v: Variant in (raw_laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "caves.way")), "w": float(w.get("w", 4.5)), "pts": w["pts"]})
	var bg := _bounds_and_gates(lots, ways, -1.0)
	var T := Town.new()
	T.laid = {
		"key": "caves_of_ice", "name": "The Caves of Ice Sanctuary", "trade": "caves_of_ice", "is_island": false,
		"census": {"people": 48}, "datum_m": datum_y,
		"lots": lots, "ways": ways,
		"focal_squares": [{"id": "forecourt", "name": "Sanctuary Forecourt", "cx": 0.0, "cz": -6.0, "r": 12.0}],
		"bounds": bg,
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum_y - 40.0}, "px": [838.0, 1515.0]}
	return [T, G]


static func adapt_upper_village_doc(v_doc: Dictionary, height_fn: Callable) -> Array:
	var vkey := str(v_doc.get("key", "great_isle_west"))
	var vtrade := str(v_doc.get("trade", "fishery"))
	var vis_isle := bool(v_doc.get("is_island", false))
	var lots: Array = []
	var idx := 0
	for rl_v: Variant in (v_doc.get("lots", []) as Array):
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		if str(L.get("id", "")) == "":
			L["id"] = "uv.%s.lot.%d" % [vkey, idx]
		idx += 1
		var lx := float(L["x"])
		var lz := float(L["z"])
		if bool(L.get("water_quay", false)):
			L["y"] = maxf(LAKE_Y + 1.65, float(height_fn.call(lx, lz)) + 0.15)
		else:
			L["y"] = float(height_fn.call(lx, lz)) + float(L.get("y", 0.06))
		if not L.has("people") and (bk.begins_with("xa_atl_") or bk.begins_with("xa_andean_") or bk.begins_with("xa_mid") or bk.begins_with("xa_poor")):
			L["people"] = 6
		lots.append(L)
	var ways: Array = []
	for w_v: Variant in (v_doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "uv.way")), "w": float(w.get("w", 4.8)), "pts": w["pts"]})
	var bg := _bounds_and_gates(lots, ways, -1.0)
	var ctr: Array = v_doc.get("centre", [0.0, 0.0])
	var T := Town.new()
	T.laid = {
		"key": vkey, "name": str(v_doc.get("name", vkey)), "trade": vtrade, "is_island": vis_isle,
		"census": {"people": int(v_doc.get("pop", 240))}, "datum_m": LAKE_Y,
		"lots": lots, "ways": ways,
		"focal_squares": [{"id": "green", "name": str(v_doc.get("name", vkey)) + " Green", "cx": float(ctr[0]), "cz": float(ctr[1]), "r": 16.0}],
		"bounds": bg,
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": LAKE_Y}, "px": v_doc.get("px", [844.0, 1495.0])}
	return [T, G]


static func load_upper_village_from_disk(vkey: String) -> Array:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-lake-shore/upper-villages-laid.json"))
	if not (doc is Dictionary):
		return []
	for v_v: Variant in ((doc as Dictionary).get("villages", []) as Array):
		var v: Dictionary = v_v
		if str(v.get("key", "")) == vkey or str(v.get("id", "")) == vkey:
			var is_isle := bool(v.get("is_island", false))
			var h_fn := func(_x: float, z: float) -> float:
				return (LAKE_Y + maxf(0.4, z * 0.06)) if is_isle else -440.0
			return adapt_upper_village_doc(v, h_fn)
	return []


func _init() -> void:
	census = 1800
	max_embodied_people = 320
	opening_treasury = 32000.0


func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> Array:
	var ld: Dictionary = p_town.get("laid")
	site_key = str(ld.get("key", site_key))
	trade_kind = str(ld.get("trade", trade_kind))
	is_island = bool(ld.get("is_island", false))
	var pop_n := int((ld.get("census", {}) as Dictionary).get("people", 600))
	if pop_n >= 4500:
		max_embodied_people = 760
		opening_treasury = 48000.0
	elif pop_n >= 1400:
		max_embodied_people = 280
		opening_treasury = 28000.0
	elif pop_n >= 300:
		max_embodied_people = 140
		opening_treasury = 18000.0
	else:
		max_embodied_people = 72
		opening_treasury = 14000.0
	return super.setup_steps(p_town, p_ground, day, hour, p_crowd, p_water_root)


func get_settlement_slug() -> String:
	return str(laid.get("key", site_key)).replace("-", "_")

func get_city_title() -> String:
	return str(laid.get("name", site_key.capitalize()))

func get_default_polity() -> String:
	return UlWorks.POLITY

func get_names_map() -> Dictionary:
	return UlWorks.NAMES

func get_goods() -> Array:
	return UlWorks.GOODS

func get_food() -> Array:
	return UlWorks.FOOD

func get_meal_kg() -> float:
	return UlWorks.MEAL

func get_diet() -> Dictionary:
	return {"bread": 0.24, "fish": 0.16, "salted-fish": 0.10, "fruit": 0.10, "dried-fruit": 0.04, "honey": 0.02, "grain": 0.06}

func get_price() -> Dictionary:
	return UlWorks.PRICE

func get_kg_m3() -> Dictionary:
	return UlWorks.KG_M3

func get_spoil() -> Dictionary:
	return UlWorks.SPOIL

func get_govern() -> Dictionary:
	return UlWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return UlWorks.GOVERN_POLICY

func get_tiers() -> Array:
	if site_key == "gret_ail" or site_key == "caves_of_ice":
		return ["priest", "monk_azure", "town", "guild", "lake_boatman", "askari"]
	if site_key == "pher":
		return ["vizier", "askari", "guild", "rich", "town", "lake_boatman", "priest"]
	return ["town", "guild", "rich", "lake_boatman", "priest", "askari"]

func get_pack_fauna() -> String:
	return "pack-glyptodont"

func get_pack_kg() -> float:
	return 420.0

func get_caravan_buys() -> Array:
	var tr := str(laid.get("trade", trade_kind))
	return (SPECIALTY_EXPORTS.get(tr, ["salted-fish", "fish", "fruit", "grain", "bread", "tools"]) as Array).duplicate()

func get_suppliers() -> Array:
	var bg: Dictionary = laid.get("bounds", {})
	var wz := float(bg.get("water_z", -120.0))
	var ga: Vector2 = bg.get("gate_a", Vector2(-120.0, 140.0))
	var gb: Vector2 = bg.get("gate_b", Vector2(120.0, 140.0))
	var cx := float(bg.get("cx", 0.0))
	var buys := get_caravan_buys()
	var out: Array = [
		{
			"id": "erehwon_round_barge",
			"name": "Lake Erehwon Round Market Barge",
			"by": "barge",
			"water_z": wz,
			"purse": 1800.0,
			"buys": buys,
		}
	]
	if not is_island:
		out.append({
			"id": "west_shore_train",
			"name": "Upper-Lake West Shore Glyptodont Train",
			"by": "train",
			"gate": ga,
			"x": [-INF, cx],
			"purse": 1600.0,
			"buys": buys,
		})
		out.append({
			"id": "east_shore_train",
			"name": "Upper-Lake East Shore Glyptodont Train",
			"by": "train",
			"gate": gb,
			"x": [cx, INF],
			"purse": 1600.0,
			"buys": buys,
		})
	return out

func get_harbour_depot_keys() -> Array:
	var base := ["xa_quay", "xa_harbour_quay", "qb_ad_jetty"]
	if is_island:
		var all := base.duplicate()
		for k: String in get_depot_keys():
			if not all.has(k):
				all.append(k)
		return all
	return base

func get_depot_keys() -> Array:
	return [
		"xa_warehouse", "xa_harbour_warehouse", "xa_granary", "qb_granary",
		"xa_shops", "xa_shop_turk_a", "xa_shop_turk_b", "xa_caravanserai",
		"qb_hostel", "xa_teahouse", "xa_customs_house", "xa_net_loft",
		"qb_workshop", "qb_monastery", "xa_lhakhang", "xa_governor", "xa_vizier",
	]

func get_store_seed() -> Dictionary:
	return {
		"grain": 240.0, "rice": 80.0, "flour": 95.0, "bread": 90.0,
		"fish": 55.0, "salted-fish": 75.0, "fruit": 80.0, "dried-fruit": 32.0,
		"honey": 24.0, "salt": 65.0, "tea": 24.0, "charcoal": 80.0, "fuelwood": 130.0,
		"tools": 18.0, "pottery": 20.0, "cordage": 20.0,
	}

func get_raw_seed() -> Dictionary:
	return {
		"fodder": 120.0, "tea-leaf": 85.0, "cacao-pods": 90.0, "cacao": 24.0,
		"herbs": 30.0, "beeswax": 24.0, "mulberry-leaf": 140.0, "cocoons": 45.0,
		"silk": 18.0, "silk-cloth": 14.0, "cloth": 45.0, "dye-tropical": 12.0,
		"hemp": 55.0, "coir": 45.0, "hides": 30.0, "tanbark": 24.0, "leather": 24.0,
		"timber": 110.0, "ship-timber": 55.0, "clay": 65.0, "marble": 75.0,
		"iron": 36.0, "gold": 0.4,
	}


func _setup_caravans() -> void:
	if is_island:
		return
	super._setup_caravans()


func _draw_laid_containers() -> void:
	if not draw_containers_in_scene:
		return
	super._draw_laid_containers()


func _build_extra_nav() -> void:
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 16.0):
			if j > i:
				walk.link(i, j)


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	var tr := str(laid.get("trade", trade_kind))
	var spec_line: String = str(SPECIALTY_LINES.get(tr, "lake_fishery"))
	var spec_out: Array = SPECIALTY_EXPORTS.get(tr, ["salted-fish", "fish", "bread"])
	if str(L.get("venue", "")) == "smuggler_cellar":
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 22],
			"shop": ["sake", "arrack", "salted-fish"], "lines": UlWorks.LINES["smuggler_fermentary"]}
	if str(L.get("venue", "")) == "bonded_warehouse":
		return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [6, 21], "posts": 5, "store": true,
			"shop": ["bread", "salted-fish", "tea", "sake", "brocade", "dyed-cloth", "cacaocake", "tools"],
			"keep": {"grain": 180.0, "salted-fish": 60.0, "tea": 24.0}}
	if bool(L.get("keeper_quarters", false)):
		if k in ["xa_customs_house", "xa_lhakhang"]:
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24],
				"store": true, "shop": ["bread", "fish", "salted-fish", "fruit", "tea", "medicine"],
				"lines": UlWorks.LINES["shore_bakehouse"]}
		return {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24],
			"shop": ["fish", "salted-fish", "herbs", "medicine"], "lines": UlWorks.LINES[spec_line]}

	match k:
		"xa_quay", "xa_harbour_quay", "qb_ad_jetty":
			return {"kind": "harbour", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 21], "posts": 4, "outdoor": true,
				"store": true, "shop": ["fish", "salted-fish", "bread", "grain", "fruit", "tea"]}
		"xa_boatshed", "xa_fish_racks", "xa_slip", "xa_slipway", "qb_ad_boathouse", "qb_ad_fishermonks", "qb_ad_smokehouse", "qb_ad_racks":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
				"outdoor": k in ["xa_fish_racks", "qb_ad_racks", "xa_slip", "xa_slipway"],
				"shop": ["fish", "salted-fish"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["lake_fishery"]}
		"xa_tea_factory":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["tea", "tea-leaf"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["tea_estate"]}
		"xa_fermentary":
			if tr == "pher":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 20],
					"shop": ["sake", "arrack"], "lines": UlWorks.LINES["smuggler_fermentary"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["cacaocake", "cacao"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["cacao_house"]}
		"xa_saffron_house":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["saffron", "incense"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["saffron_incense"]}
		"xa_kiln_yard":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": true,
				"shop": ["pottery"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["kiln_pottery"]}
		"xa_reeling_house":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["silk", "cocoons"], "lines": UlWorks.LINES["silk_reeling"]}
		"xa_loom_house":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["brocade", "silk-cloth"], "lines": UlWorks.LINES["brocade_weaver"]}
		"xa_dye_works":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["dyed-cloth"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["dye_house"]}
		"xa_drydock", "xa_timber_yard":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": k == "xa_timber_yard",
				"shop": ["ship-timber", "timber"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["boatyard_sawpit"]}
		"xa_quarry_yard":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": true,
				"shop": ["marble", "tools"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["stone_quarry"]}
		"xa_orchard_plot", "xa_rill_garden", "qb_ad_orchard", "xa_garden":
			if tr == "cocoa":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
					"shop": ["cacaocake", "cacao"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["cacao_house"]}
			if tr == "tea-terraces":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
					"shop": ["tea"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["tea_estate"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["fruit", "dried-fruit"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["orchard_garden"]}
		"xa_mat_shed":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["mats"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["lotus_reed_mats"]}
		"xa_apiary", "qb_ad_hives":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["honey", "candles"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["apiary_chandlery"]}
		"xa_net_loft", "qb_ad_ropewalk":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["cordage", "salted-fish"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["net_ropewalk"]}
		"xa_bath", "qb_bath":
			if tr == "hot-bath":
				return {"kind": "works", "acts": ["RELAX", "DRINK", "BUY", "WORK"], "hours": [6, 22],
					"shop": ["medicine", "herbs", "tea"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["bath_apothecary"]}
			return {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 3}
		"xa_ice_cave":
			return {"kind": "works", "acts": ["SOCIALIZE", "RELAX", "BUY", "WORK"], "hours": [6, 20],
				"shop": ["medicine", "herbs"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["bath_apothecary"]}
		"xa_smithy":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["tools", "tack"], "lines": UlWorks.LINES["harbour_smithy"]}
		"xa_farm", "xa_guild_farm", "xa_corral", "xa_pens":
			if tr == "pher_ring" or tr == "herding":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
					"shop": ["grain", "fodder", "fruit"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["pher_ring_farm"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["bread", "flour", "grain"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["shore_bakehouse"]}
		"xa_watermill", "xa_windmill":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
				"shop": ["bread", "flour", "grain"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["shore_bakehouse"]}
		"xa_workshop", "qb_workshop":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
					"shop": ["bread", "flour", "grain"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["shore_bakehouse"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": spec_out, "keep": {"tools": 2.0}, "lines": UlWorks.LINES[spec_line]}
		"xa_warehouse", "xa_harbour_warehouse", "xa_granary", "qb_granary":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 21], "posts": 4, "store": true,
				"shop": ["bread", "fish", "salted-fish", "fruit", "dried-fruit", "honey", "grain", "tea", "tools"],
				"keep": {"grain": 160.0, "salted-fish": 48.0, "fruit": 40.0}}
		"xa_caravanserai", "qb_hostel":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 3,
				"store": true, "shop": ["bread", "salted-fish", "fruit", "dried-fruit", "honey", "tea", "tools"]}
		"xa_stall":
			return {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 20], "posts": 1, "outdoor": true,
				"shop": ["bread", "fish", "salted-fish", "fruit", "dried-fruit", "honey", "tea"]}
		"xa_shops", "xa_shop_turk_a", "xa_shop_turk_b":
			if absi(id.hash()) % 3 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 20],
					"shop": ["bread", "flour", "grain", "fruit"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["shore_bakehouse"]}
			return {"kind": "shop", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 2,
				"store": true, "shop": ["bread", "fish", "salted-fish", "fruit", "dried-fruit", "honey", "grain", "tea", "pottery", "tools"]}
		"xa_teahouse":
			if site_key in ["bay_isle", "west_isle"]:
				return {"kind": "works", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [5, 22],
					"store": true, "shop": ["bread", "fish", "salted-fish", "fruit", "tea"], "keep": {"tools": 2.0},
					"lines": UlWorks.LINES["shore_bakehouse"]}
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 23], "posts": 2,
				"store": true, "shop": ["tea", "bread", "fish", "fruit", "honey"]}
		"xa_governor", "xa_vizier", "xa_customs_house", "qb_court_house":
			return {"kind": "court", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 3, "store": true,
				"shop": ["bread", "salted-fish", "fruit", "tea", "tools"]}
		"xa_barracks", "xa_watch", "qb_ad_station_watch", "xa_lighthouse", "qb_ad_relay_lamp", "xa_generator", "xa_sulfur_works":
			return {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 2}
		"xa_temple", "xa_temple_ortakoy", "xa_temple_town", "xa_temple_chapel", "xa_wayside_shrine", "xa_lhakhang", \
		"qb_monastery", "qb_college", "qb_ad_dream_hall", "qb_ad_cup_house", "qb_ad_waking", "xa_vault_pavilion", "xa_kiosk":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 2}
	if k.begins_with("xa_rich") or k.begins_with("xa_atl_rich") or k.begins_with("xa_andean_rich"):
		return GREAT_HOUSE
	if absi(id.hash()) % 17 == 0:
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
			"shop": ["bread", "flour", "grain"], "keep": {"tools": 2.0}, "lines": UlWorks.LINES["shore_bakehouse"]}
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k.begins_with("qb_ad_") or k in ["qb_monastery", "qb_college"]:
		return "monk_azure" if i % 2 == 0 else "priest"
	if k in ["xa_temple", "xa_temple_ortakoy", "xa_temple_town", "xa_temple_chapel", "xa_wayside_shrine", "xa_lhakhang"]:
		return "priest"
	if k in ["xa_quay", "xa_harbour_quay", "xa_boatshed", "xa_fish_racks", "xa_drydock"]:
		return "lake_boatman"
	if k in ["xa_governor", "xa_vizier", "xa_barracks", "xa_watch", "xa_customs_house"]:
		return "askari"
	if k in ["xa_tea_factory", "xa_saffron_house", "xa_kiln_yard", "xa_loom_house", "xa_dye_works", "xa_reeling_house", "xa_fermentary", "xa_smithy", "xa_workshop"]:
		return "guild"
	var pool := get_tiers()
	return str(pool[i % pool.size()])
