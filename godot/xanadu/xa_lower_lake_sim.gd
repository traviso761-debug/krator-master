extends "res://xanadu/xa_placed_city_sim.gd"
## Embodied Lower Lake (Lake Qiblai) Shoreline Towns & Villages `KTown*` Simulation (`godot/xanadu/xa_lower_lake_sim.gd`).
## Powers all 10 settlements streamed by `XaLowerVillagesMount` (`res://xanadu/xa_lower_villages_mount.gd`) on
## `res://xanadu_open.tscn --drawn`, including the three flagship Lower Lake towns/pueblos from `30e76a0b`:
##   - **Shel-Hīru** (`shel-hirw`, `ll.shel-hirw`, pop. 700, Kimr-descended glyptodont-herding village with
##     3-tier whitewashed `XaKimrPueblo` apartments & glyptodont-shell kiva, Kimr-Xanadu kinship naming, and
##     `pack-glyptodont` `KBeast` trains + Lake Qiblai barges);
##   - **Shāh-Isṭabal** (`shahi-istabal`, `ll.shahi-istabal`, pop. 2,000, mixed Xanadu Crown / East Bowl Dasri
##     `ds_jabal_*` / West Free Dasri `ds_vil_*` royal horse & herds town, mixed `"xanadu"` & `"dasri"` citizens,
##     fodder & dairy works, farrier/saddlery, and royal `horse` `KBeast` strings + Lake Qiblai barges);
##   - **Krimsan-Grōbh** (`timbar`, `ll.timbar`, pop. 2,200, Lower Lake lacquer center with 16-panel
##     `XaLacquerPark`, polychrome `xa_temple_palopo`, West Lacquerers' Yard `xa_lacquer_works` & turning shops,
##     East Guild Wharf warehouses, `pack-glyptodont` caravans + Lake Qiblai timber/lacquerware barges);
##   - Plus sibling shoreline villages (`sekrid`, `phishari`, `kako-bagh`, `rid`, `rais-teras`, `kattal`, `jal`).

const LlWorks := preload("res://xanadu/xa_lower_lake_works.gd")
const XaFurnishRef := preload("res://xanadu/xa_furnish.gd")

const LAID_PATH := "res://data/lower-lake-survey/lower-villages-laid.json"
const CUT_BIN_PATH := "res://data/lower-lake-survey/lower-villages-cut-ground.bin"

const NO_PLACE := [
	"xa_garden_gate", "ds_jabal_bazaar_gate", "xa_gate", "xa_palace_gate",
	"xa_stepped_tank", "xa_lily_pond", "xa_screen_wall", "xa_stupa", "xa_wheel_house",
]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const PUEBLO_APT := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}

var village_key := "timbar"
var trade_kind := "lacquer"
var draw_containers_in_scene := true
var draw_hero_seats := false
var _hero_seat_recs: Array = []


static func height_fn_from_cut(v_doc: Dictionary, raw_cuts: PackedByteArray, default_datum: float = -780.48) -> Callable:
	var fr: Dictionary = v_doc.get("frame", {})
	var gn := int(fr.get("nx", 131))
	var gcell := float(fr.get("step", 4.0))
	var ghalf := float(fr.get("half", 260.0))
	var coff := int(fr.get("cut_offset", 0))
	var dm := float(fr.get("datum_m", default_datum))
	if coff + gn * gn * 2 > raw_cuts.size():
		return func(_x: float, _z: float) -> float: return dm + 2.5
	return func(x: float, z: float) -> float:
		var fx := clampf((x + ghalf) / gcell, 0.0, float(gn - 1) - 0.001)
		var fz := clampf((z + ghalf) / gcell, 0.0, float(gn - 1) - 0.001)
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		var tx := fx - float(ix)
		var tz := fz - float(iz)
		var a := float(raw_cuts.decode_s16(coff + (iz * gn + ix) * 2)) * 0.1
		var b := float(raw_cuts.decode_s16(coff + (iz * gn + ix + 1) * 2)) * 0.1
		var c := float(raw_cuts.decode_s16(coff + ((iz + 1) * gn + ix) * 2)) * 0.1
		var d := float(raw_cuts.decode_s16(coff + ((iz + 1) * gn + ix + 1) * 2)) * 0.1
		return dm + lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


static func load_village_from_disk(vkey: String) -> Array:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	var raw_cuts := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
	var dm := float(doc.get("datum_m", -780.48))
	for v_v: Variant in (doc.get("villages", []) as Array):
		var v: Dictionary = v_v
		if str(v.get("key", "")) == vkey or str(v.get("id", "")) == vkey:
			return adapt_village_doc(v, height_fn_from_cut(v, raw_cuts, dm), dm)
	push_error("xa_lower_lake_sim: village '%s' not found in %s" % [vkey, LAID_PATH])
	return []


static func adapt_village_doc(v_doc: Dictionary, height_fn: Callable, datum_m: float = -780.48) -> Array:
	var vkey := str(v_doc.get("key", "timbar"))
	var vtrade := str(v_doc.get("trade", "lacquer"))
	var ways: Array = []
	for w_v: Variant in (v_doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "ll.way")), "w": float(w.get("w", 5.0)), "pts": w["pts"]})

	var lots: Array = []
	var auto_i := 0
	for rl_v: Variant in (v_doc.get("lots", []) as Array):
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		if not L.has("id") or str(L.get("id", "")) == "":
			L["id"] = "ll.%s.lot.%d" % [vkey, auto_i]
		auto_i += 1
		var lx := float(L["x"])
		var lz := float(L["z"])
		if bool(L.get("water", false)):
			L["y"] = datum_m + float(L.get("y", 1.4))
		else:
			L["y"] = float(height_fn.call(lx, lz)) + float(L.get("y", 0.0))
		if not L.has("people"):
			if bk in ["ds_jabal_mansion_stepped", "ds_jabal_rock_palace", "ds_vil_oasis_qasr", "xa_rich_a", "xa_rich_d"]:
				L["people"] = 7
			elif bk.begins_with("ds_") or bk.begins_with("xa_andean") or bk.begins_with("xa_mid") or bk.begins_with("xa_poor") or bk.begins_with("xa_house"):
				L["people"] = 6
		lots.append(L)

	var hero_seats: Array = []
	var focal: Array = []
	if v_doc.has("hero_pueblo"):
		var hp: Dictionary = v_doc["hero_pueblo"]
		var px := float(hp.get("x", 0.0))
		var pz := float(hp.get("z", 98.0))
		var py := float(height_fn.call(px, pz))
		# 8 multi-tier residential apartments around the circular whitewashed Kimr-Xanadu pueblo ring (`r = 19.2 m`)
		for ai in range(8):
			var ang := -PI * 0.5 + (float(ai) + 0.5) * TAU / 8.0
			if absf(wrapf(ang + PI * 0.5, -PI, PI)) < 0.28:
				ang += 0.34
			var ax := px + cos(ang) * 19.2
			var az := pz + sin(ang) * 19.2
			var ary := atan2(px - ax, pz - az)
			lots.append({
				"id": "ll.%s.pueblo_apt.%d" % [vkey, ai],
				"key": "kimr_pueblo_apt",
				"kit": "xanadu", "v": 0,
				"people": 8,
				"x": ax, "y": py + 0.06, "z": az, "ry": ary,
				"w": 8.4, "d": 6.8, "h": 3.4,
			})
		# Central Glyptodont-Shell Kiva & Hero Council Court inside the pueblo courtyard
		var kiva_id := "ll.%s.pueblo_kiva" % vkey
		lots.append({
			"id": kiva_id,
			"key": "kimr_pueblo_kiva",
			"kit": "xanadu", "v": 0,
			"people": 0,
			"x": px, "y": py + 0.43, "z": pz, "ry": 0.0,
			"w": 9.0, "d": 9.0, "h": 3.8,
		})
		hero_seats.append({"place": kiva_id, "room": kiva_id, "key": "xanadu_court_low_table", "x": px, "y": py + 0.43, "z": pz + 2.05, "ry": 0.0})
		hero_seats.append({"place": kiva_id, "room": kiva_id, "key": "xanadu_court_divan", "x": px - 3.05, "y": py + 0.43, "z": pz + 1.15, "ry": 1.18})
		hero_seats.append({"place": kiva_id, "room": kiva_id, "key": "xanadu_court_divan", "x": px + 3.05, "y": py + 0.43, "z": pz + 1.15, "ry": -1.18})
		for bi in range(4):
			var ba := float(bi) * PI * 0.5 + PI * 0.25
			var bx := px + cos(ba) * 10.6
			var bz := pz + sin(ba) * 10.6
			var bry := atan2(px - bx, pz - bz)
			hero_seats.append({"place": kiva_id, "room": kiva_id, "key": "xanadu_common_low_table", "x": bx, "y": py + 0.06, "z": bz, "ry": bry})
			hero_seats.append({"place": kiva_id, "room": kiva_id, "key": "xanadu_common_bench", "x": bx - sin(bry) * 0.9, "y": py + 0.06, "z": bz - cos(bry) * 0.9, "ry": bry})
		focal.append({"id": "pueblo_courtyard", "name": "Great Round Pueblo Courtyard & Glyptodont Kiva", "cx": px, "cz": pz, "r": 13.5})

	if v_doc.has("hero_park"):
		var pk: Dictionary = v_doc["hero_park"]
		var kx := float(pk.get("x", 0.0))
		var kz := float(pk.get("z", 96.0))
		var ky := float(height_fn.call(kx, kz))
		var pav_id := "ll.%s.lacquer_park_pavilion" % vkey
		lots.append({
			"id": pav_id,
			"key": "lacquer_park_pavilion",
			"kit": "xanadu", "v": 0,
			"people": 0,
			"x": kx, "y": ky + 0.75, "z": kz, "ry": 0.0,
			"w": 8.8, "d": 8.8, "h": 4.2,
		})
		hero_seats.append({"place": pav_id, "room": pav_id, "key": "xanadu_court_low_table", "x": kx, "y": ky + 0.77, "z": kz, "ry": 0.0})
		for sgn_x: float in [-1.0, 1.0]:
			for sgn_z: float in [-1.0, 1.0]:
				hero_seats.append({
					"place": pav_id, "room": pav_id, "key": "xanadu_common_bench",
					"x": kx + sgn_x * 16.5, "y": ky + 0.13, "z": kz + sgn_z * 13.0,
					"ry": 0.0 if sgn_z < 0.0 else PI,
				})
		# Add 6 artisan guild dormitories above the West Lacquerers' & East Wharf yards so 2,200-pop Krimsan-Grōbh has ample resident hands
		for di in range(6):
			var dx := -136.0 if di < 3 else 136.0
			var dz := 64.0 + float(di % 3) * 34.0
			lots.append({
				"id": "ll.%s.guild_loft.%d" % [vkey, di],
				"key": "lacquer_guild_loft",
				"kit": "xanadu", "v": 0,
				"people": 8,
				"x": dx, "y": float(height_fn.call(dx, dz)), "z": dz,
				"ry": PI * 0.5 if dx < 0.0 else -PI * 0.5,
				"w": 9.0, "d": 8.0, "h": 3.5,
			})
		focal.append({"id": "lacquer_park", "name": "Public Lacquer-Panel Park & Viewing Pavilion", "cx": kx, "cz": kz, "r": 22.0})

	if focal.is_empty():
		var ctr: Array = (v_doc.get("frame", {}) as Dictionary).get("centre", [0.0, 68.0])
		focal.append({"id": "shore_green", "name": str(v_doc.get("name", "Shore")) + " Harbour Green", "cx": float(ctr[0]), "cz": float(ctr[1]), "r": 18.0})

	var px_map := {
		"shel-hirw": [938.0, 1593.0],
		"shahi-istabal": [944.0, 1608.0],
		"timbar": [938.0, 1606.0],
		"sekrid": [986.0, 1588.0],
		"phishari": [975.0, 1587.0],
		"kako-bagh": [963.0, 1586.0],
		"rid": [948.0, 1589.0],
		"rais-teras": [967.0, 1606.0],
		"kattal": [979.0, 1605.0],
		"jal": [990.0, 1595.0],
	}
	var T := Town.new()
	T.laid = {
		"key": vkey,
		"name": str(v_doc.get("name", vkey.capitalize())),
		"trade": vtrade,
		"census": {"people": int(v_doc.get("pop", 700))},
		"datum_m": datum_m,
		"hero_pueblo": v_doc.get("hero_pueblo", {}),
		"hero_park": v_doc.get("hero_park", {}),
		"hero_seats": hero_seats,
		"lots": lots,
		"ways": ways,
		"focal_squares": focal,
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum_m}, "px": px_map.get(vkey, [944.0, 1606.0])}
	return [T, G]


func _init() -> void:
	census = 2000
	max_embodied_people = 360
	opening_treasury = 28000.0


func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> Array:
	var ld: Dictionary = p_town.get("laid")
	village_key = str(ld.get("key", village_key))
	trade_kind = str(ld.get("trade", trade_kind))
	var pop_n := int((ld.get("census", {}) as Dictionary).get("people", 700))
	if pop_n <= 250:
		max_embodied_people = 96
	elif pop_n <= 900:
		max_embodied_people = 240
	else:
		max_embodied_people = 360
	return super.setup_steps(p_town, p_ground, day, hour, p_crowd, p_water_root)


func get_settlement_slug() -> String:
	var k := str(laid.get("key", village_key))
	if k == "timbar":
		return "krimsan_grobh"
	if k == "shel-hirw":
		return "shel_hiru"
	if k == "shahi-istabal":
		return "shah_istabal"
	return k.replace("-", "_")

func get_city_title() -> String:
	return str(laid.get("name", village_key.capitalize()))

func get_default_polity() -> String:
	return LlWorks.POLITY

func get_names_map() -> Dictionary:
	return LlWorks.NAMES

func get_goods() -> Array:
	return LlWorks.GOODS

func get_food() -> Array:
	return LlWorks.FOOD

func get_diet() -> Dictionary:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud" or tr == "cattle":
		return {"bread": 0.24, "cheese": 0.14, "fish": 0.14, "salted-fish": 0.08, "fruit": 0.08, "grain": 0.06}
	return {"bread": 0.24, "fish": 0.18, "salted-fish": 0.10, "fruit": 0.08, "cheese": 0.04, "grain": 0.08}

func get_meal_kg() -> float:
	return LlWorks.MEAL

func get_price() -> Dictionary:
	return LlWorks.PRICE

func get_kg_m3() -> Dictionary:
	return LlWorks.KG_M3

func get_spoil() -> Dictionary:
	return LlWorks.SPOIL

func get_govern() -> Dictionary:
	return LlWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return LlWorks.GOVERN_POLICY

func get_currency() -> String:
	return "qud"

func get_currency_label() -> String:
	return "Xanadu Qud"

func get_tiers() -> Array:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud":
		return ["town", "guild", "rich", "askari", "lake_boatman", "priest", "dune_raider"]
	if tr == "temple":
		return ["town", "guild", "rich", "lake_boatman", "monk_crimson", "priest", "askari"]
	return ["town", "guild", "rich", "lake_boatman", "priest", "askari"]

func get_pool_cultures() -> Array:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud":
		return ["xanadu", "dasri"]
	return ["xanadu"]

func _people_culture_for_place(p: Dictionary, i: int) -> String:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud":
		var k := str(p.get("key", ""))
		if k.begins_with("ds_"):
			return "dasri"
		var lot: Dictionary = p.get("lot", {})
		if float(lot.get("x", 0.0)) > 48.0 or (float(lot.get("x", 0.0)) < -48.0 and i % 2 == 0):
			return "dasri"
	return "xanadu"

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
	var tr := str(laid.get("trade", trade_kind))
	var name_cult := str(c.get("people", "xanadu"))
	if tr == "glyptodont" and ci % 2 == 0:
		name_cult = "kimr"
	return KPerson.of(get_settlement_slug(), c, parents, name_cult)

func get_pack_fauna() -> String:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud":
		return "horse"
	return "pack-glyptodont"

func get_pack_tack(beast_idx: int) -> Array:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "stud":
		return ["Slot_Tack_XanaduCataphract"] if beast_idx % 3 == 0 else ["Slot_Tack_XanaduRiding"]
	if tr == "glyptodont":
		return ["Slot_Tack_XanaduHeavyVault"] if beast_idx % 3 == 0 else ["Slot_Tack_QiblaiTithe"]
	return ["Slot_Tack_QiblaiTithe"]

func get_pack_kg() -> float:
	return 180.0 if str(laid.get("trade", trade_kind)) == "stud" else 380.0

func get_caravan_buys() -> Array:
	var tr := str(laid.get("trade", trade_kind))
	if tr == "lacquer":
		return ["lacquerware", "lacquer", "ship-timber", "timber", "tools", "pottery", "salted-fish", "bread"]
	if tr == "stud":
		return ["fodder", "cheese", "butter", "tack", "tools", "salted-fish", "bread"]
	if tr == "glyptodont":
		return ["fodder", "tack", "leather", "salted-fish", "pottery", "bread"]
	if tr == "cacao":
		return ["cacaocake", "cacao", "fruit", "salted-fish", "bread"]
	if tr == "reeds":
		return ["mats", "salted-fish", "bread"]
	return ["salted-fish", "fish", "grain", "bread", "cheese", "pottery"]

func get_suppliers() -> Array:
	var tr := str(laid.get("trade", trade_kind))
	var wHalf := 156.0 if (tr == "stud" or tr == "lacquer") else (74.0 if tr == "hamlet" else 132.0)
	var backZ := 192.0 if (tr == "stud" or tr == "lacquer") else (96.0 if tr == "hamlet" else 154.0)
	var buys := get_caravan_buys()
	return [
		{
			"id": "kirstabal_round_barge",
			"name": "Kirstabal & Erehwon Lower-Lake Market Barge",
			"by": "barge",
			"water_z": -38.0,
			"purse": 1650.0,
			"buys": buys,
		},
		{
			"id": "west_shore_road",
			"name": "The Landing & Qiblai Portage Trunk Caravan",
			"by": "train",
			"gate": Vector2(-wHalf, backZ),
			"x": [-INF, 0.0],
			"purse": 1500.0,
			"buys": buys,
		},
		{
			"id": "east_shore_road",
			"name": "Gihon & Strongbow Scarp Road Caravan",
			"by": "train",
			"gate": Vector2(wHalf, backZ),
			"x": [0.0, INF],
			"purse": 1500.0,
			"buys": buys,
		},
	]

func get_harbour_depot_keys() -> Array:
	return ["xa_quay"]

func get_depot_keys() -> Array:
	return ["xa_warehouse", "xa_granary", "ds_jabal_spice_khan", "ds_jabal_caravanserai", "xa_shops_palopo", "xa_governor", "xa_teahouse", "xa_shops"]

func get_store_seed() -> Dictionary:
	return {
		"grain": 220.0, "fruit": 75.0, "cheese": 38.0, "salted-fish": 65.0,
		"salt": 60.0, "tea": 24.0, "charcoal": 80.0, "fuelwood": 110.0,
		"lacquerware": 18.0, "tack": 16.0, "tools": 18.0, "pottery": 24.0,
	}

func get_raw_seed() -> Dictionary:
	return {
		"fodder": 140.0, "milk": 65.0, "hides": 36.0, "tanbark": 28.0, "leather": 26.0, "cordage": 22.0,
		"timber": 120.0, "ship-timber": 65.0, "lacquersap": 48.0, "lacquer": 22.0,
		"iron": 42.0, "clay": 55.0, "coir": 36.0, "cacao-pods": 45.0, "cacao": 18.0,
		"flour": 85.0, "fish": 55.0,
	}


func _build_extra_nav() -> void:
	_hero_seat_recs = (laid.get("hero_seats", []) as Array).duplicate(true)
	var hp: Dictionary = laid.get("hero_pueblo", {})
	if not hp.is_empty():
		var px := float(hp.get("x", 0.0))
		var pz := float(hp.get("z", 98.0))
		# Connect lakeside gate (z=68) -> pueblo courtyard ring (r=10.5 m) -> kiva (0,98) -> south gate (z=137)
		_add_nav_polyline([Vector2(px, 66.0), Vector2(px, pz - 10.5), Vector2(px, pz), Vector2(px, pz + 10.5), Vector2(px, 138.0)], 8.0)
		var c_ring: Array = []
		for ci in range(13):
			var a := TAU * float(ci % 12) / 12.0
			c_ring.append(Vector2(px + cos(a) * 10.5, pz + sin(a) * 10.5))
		_add_nav_polyline(c_ring, 7.0)
	var pk: Dictionary = laid.get("hero_park", {})
	if not pk.is_empty():
		var kx := float(pk.get("x", 0.0))
		var kz := float(pk.get("z", 96.0))
		# Connect all 4 dressed-stone portals & twin bridges of XaLacquerPark across the central viewing pavilion
		_add_nav_polyline([Vector2(kx, 70.0), Vector2(kx, kz), Vector2(kx, 120.0)], 8.0)
		_add_nav_polyline([Vector2(kx - 30.0, kz), Vector2(kx, kz), Vector2(kx + 30.0, kz)], 8.0)
	# Cross-link all street, quay, spine, ring, and plaza intersections
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 13.0):
			if j > i:
				walk.link(i, j)


func _stand_y(p: Vector2, gy: float) -> float:
	var hp: Dictionary = laid.get("hero_pueblo", {})
	if not hp.is_empty():
		var pc := Vector2(float(hp.get("x", 0.0)), float(hp.get("z", 98.0)))
		var dp := p.distance_to(pc)
		if dp <= 24.5:
			var py := _gh(pc.x, pc.y)
			return py + (0.43 if dp <= 4.6 else 0.06)
	var pk: Dictionary = laid.get("hero_park", {})
	if not pk.is_empty():
		var kc := Vector2(float(pk.get("x", 0.0)), float(pk.get("z", 96.0)))
		if absf(p.x - kc.x) <= 26.5 and absf(p.y - kc.y) <= 21.5:
			var ky := _gh(kc.x, kc.y)
			return ky + (0.77 if p.distance_to(kc) <= 4.6 else 0.14)
	return super._stand_y(p, gy)


func _extra_furnish_records() -> Array:
	return _hero_seat_recs


func _draw_laid_containers() -> void:
	if not draw_containers_in_scene:
		return
	super._draw_laid_containers()
	if draw_hero_seats and crowd != null and not _hero_seat_recs.is_empty():
		var br := XaFurnishRef.new().draw(self, _hero_seat_recs, "LowerLakeHeroSeats", false, 80.0)
		if br != null:
			for b: Node in br.find_children("*", "CollisionObject3D", true, false):
				not_floor[(b as CollisionObject3D).get_rid()] = true


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	var tr := str(laid.get("trade", trade_kind))
	match k:
		"xa_quay":
			return {"kind": "harbour", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 21], "posts": 4, "outdoor": true,
				"store": true, "shop": ["fish", "salted-fish", "bread", "grain", "fruit", "cheese", "fodder", "lacquerware", "tack"]}
		"xa_boatshed", "xa_fish_racks":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": k == "xa_fish_racks",
				"shop": ["fish", "salted-fish"], "lines": LlWorks.LINES["lake_fishery"]}
		"xa_lacquer_works":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["lacquerware", "lacquer"], "lines": LlWorks.LINES["lacquer_yard"]}
		"xa_workshop":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["ship-timber", "timber", "pottery"], "lines": LlWorks.LINES["saw_and_turnery"]}
		"xa_smithy":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["tools", "tack"], "lines": LlWorks.LINES["royal_farrier"]}
		"xa_beast_stable", "xa_dairy", "xa_farmhouse":
			if tr == "glyptodont":
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["fodder", "tack", "leather"], "lines": LlWorks.LINES["glyptodont_stud"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
				"shop": ["fodder", "cheese", "butter"], "lines": LlWorks.LINES["royal_horse_stud"]}
		"xa_corral", "ds_vil_saqiya_well":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["grain", "fodder"], "lines": LlWorks.LINES["shore_farm"]}
		"xa_farm", "xa_watermill":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": k == "xa_farm",
				"shop": ["bread", "flour", "grain"], "lines": LlWorks.LINES["shore_bakehouse"]}
		"xa_orchard_plot":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["cacaocake", "cacao", "fruit"], "lines": LlWorks.LINES["cacao_garden"]}
		"xa_mat_shed":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["mats"], "lines": LlWorks.LINES["reed_mat_shed"]}
		"ds_jabal_bakery":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
				"shop": ["bread", "flour", "grain"], "lines": LlWorks.LINES["shore_bakehouse"]}
		"xa_warehouse", "xa_granary", "ds_jabal_spice_khan":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 21], "posts": 3, "store": true,
				"shop": ["bread", "fish", "salted-fish", "grain", "fruit", "cheese", "fodder", "lacquerware", "tack", "tools", "pottery"],
				"keep": {"grain": 120.0, "salted-fish": 40.0, "fodder": 60.0}}
		"ds_jabal_caravanserai":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 4,
				"store": true, "shop": ["bread", "cheese", "salted-fish", "fruit", "fodder", "tack", "tools", "tea"]}
		"xa_shops_palopo", "ds_jabal_souq_row", "xa_shop_turk_a":
			return {"kind": "shop", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 2,
				"store": true, "shop": ["bread", "fish", "salted-fish", "fruit", "cheese", "tea", "lacquerware", "tack", "pottery", "tools"]}
		"xa_shops":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
					"shop": ["bread", "flour", "grain"], "lines": LlWorks.LINES["shore_bakehouse"]}
			return {"kind": "shop", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 2,
				"store": true, "shop": ["bread", "fish", "salted-fish", "fruit", "cheese", "grain", "tea", "pottery"]}
		"xa_teahouse":
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 23], "posts": 3,
				"store": true, "shop": ["tea", "bread", "fish", "fruit", "cheese"]}
		"xa_governor":
			return {"kind": "court", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "RELAX", "WORK"], "hours": [6, 22], "posts": 4,
				"store": true, "shop": ["bread", "cheese", "salted-fish", "fodder", "tack", "tools"]}
		"xa_temple_palopo", "xa_temple", "xa_lhakhang", "xa_wayside_shrine", "kimr_pueblo_kiva":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 2}
		"xa_baradari", "ds_vil_shade_loggia", "lacquer_park_pavilion":
			return {"kind": "shade", "acts": ["SOCIALIZE", "RELAX"], "hours": [5, 23], "posts": 0, "outdoor": k != "lacquer_park_pavilion"}
		"ds_jabal_corner_tower":
			return {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 2}
		"kimr_pueblo_apt", "lacquer_guild_loft":
			return PUEBLO_APT
	# Ensure every village (even small hamlets without xa_shops) has at least 2 shore bakehouses
	if absi(id.hash()) % 9 == 0:
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
			"shop": ["bread", "flour", "grain"], "lines": LlWorks.LINES["shore_bakehouse"]}
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	var tr := str(laid.get("trade", trade_kind))
	if k in ["xa_temple_palopo", "xa_temple", "xa_lhakhang", "xa_wayside_shrine", "kimr_pueblo_kiva"]:
		return "monk_crimson" if tr == "temple" else "priest"
	if k in ["xa_quay", "xa_boatshed", "xa_fish_racks"]:
		return "lake_boatman"
	if k in ["xa_governor", "ds_jabal_corner_tower"]:
		return "askari"
	if k in ["xa_lacquer_works", "xa_workshop", "xa_smithy", "xa_shops_palopo", "ds_jabal_souq_row", "ds_jabal_spice_khan"]:
		return "guild"
	if tr == "stud" and str(p.get("key", "")).begins_with("ds_") and i % 3 == 0:
		return "dune_raider"
	var pool := ["town", "guild", "rich", "lake_boatman", "askari"]
	return pool[i % pool.size()]
