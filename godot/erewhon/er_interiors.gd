extends RefCounted
## Erehwon's Citadel, Pleasure Dome, Bay Islet, and Caravanserai interiors (R1).
## Builds walkable gap-free world-PBR colonnaded pavilions via `XaInteriorBuilder` &
## `XaPbrMaterials` (0 untextured architectural surfaces) and places Xanadu court &
## trade furniture from `res://data/vehicles/catalog-props.glb`.
## Strictly BoxShape3D volumetric colliders (0 trimesh, 0 Label3D).

const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const ErGoods := preload("res://erewhon/er_goods.gd")
const ErSim := preload("res://erewhon/er_sim_layer.gd")
const XaStreetTimes := preload("res://xanadu/xa_street_times.gd")
const COL := "catalog-props"
## the market square's middle and the Great Caravan Halt (er_sim_layer's er.square and er.halt), and points there the street furniture
## keeps clear of. People stand at er_sim_layer's SPOTS, laid round what these points placed: move one and the furniture moves onto them
const SQUARE := Vector2(0.0, 42.0)
const HALT := Vector2(-320.0, 145.0)
const SIM_SPOTS := [Vector2(-10, 38), Vector2(10, 38), Vector2(-12, 48), Vector2(12, 48), Vector2(0, 52), Vector2(0, 34),
	Vector2(-325, 142), Vector2(-315, 148), Vector2(-322, 152), Vector2(-312, 140)]

const PROP_KEYS := [
	"xanadu_court_peacock_throne",
	"xanadu_court_bath_pool",
	"xanadu_court_council_table",
	"xanadu_court_state_bed",
	"xanadu_court_great_wheel",
	"dasri_qishr_brazier_hearth",
	"generic_trade_display",
	"generic_trade_barrel",
	"generic_trade_bin",
	"generic_trade_bunk",
]

var loader: KratorVehiclesLoader = null
var ways: Array = []          # the laid plan's ways (the dressed street's: XaFurnish.STREET_WAYS)
var sim: Node = null          # the town's sim: the stalls' goods and the shops' hours (XaStreetTimes)
var street_times: Node = null
var stats := {"halls": 0, "pieces": 0, "box_colliders": 0, "trimesh_colliders": 0, "missing": []}


func build(parent: Node3D, ground: RefCounted, lots: Array = []) -> void:
	var t0 := Time.get_ticks_msec()
	var root := Node3D.new()
	root.name = "Interiors"
	parent.add_child(root)

	var body := StaticBody3D.new()
	body.name = "InteriorColliders"
	root.add_child(body)

	var mats: Dictionary = XaPbrMaterials.get_palette()

	# 1. Citadel Peacock Throne Hall Pavilion (-14, 306) on the open -482 m Citadel forecourt
	var cy_throne := float(ground.call("height_at", -14.0, 306.0)) + 0.42
	var r1: Dictionary = XaInteriorBuilder.build_hall(root, body, {
		"name": "CitadelThroneHall",
		"origin": Vector3(-14.0, cy_throne, 306.0),
		"w": 16.0, "d": 14.0, "h": 6.2, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 4,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"wall_mat": "ganch_plaster", "mural_mat": "temple_mural", "beam_mat": "carved_wood",
		"soffit_mat": "temple_coffer", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "yeseria_trim", "carpet_mat": "crimson_carpet",
		"pillar_wrap": "patterns/xanadu/column-diaper",
	}, mats)
	stats["box_colliders"] += int(r1["box_colliders"])
	stats["halls"] += 1

	# 2. Pleasure Dome Court Pavilion (+14, 306) on the open -482 m Citadel forecourt
	var cy_pleasure := float(ground.call("height_at", 14.0, 306.0)) + 0.42
	var r2: Dictionary = XaInteriorBuilder.build_hall(root, body, {
		"name": "PleasureDomeCourt",
		"origin": Vector3(14.0, cy_pleasure, 306.0),
		"w": 15.0, "d": 13.0, "h": 5.8, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 4,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"wall_mat": "yeseria_trim", "mural_mat": "dream_mural", "beam_mat": "timber_beam",
		"soffit_mat": "mandala_ceiling", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "wave_mosaic",
	}, mats)
	stats["box_colliders"] += int(r2["box_colliders"])
	stats["halls"] += 1
	_build_bath_water(root, Vector3(14.0, cy_pleasure + 0.24, 305.5), Vector2(4.6, 3.0))

	# 3. Pleasure Dome of the Bay Islet Pavilion (32, -612) on the -513 m eastern lawn
	var cy_isle := float(ground.call("height_at", 32.0, -612.0)) + 0.42
	var r3: Dictionary = XaInteriorBuilder.build_hall(root, body, {
		"name": "BayIsletPavilion",
		"origin": Vector3(32.0, cy_isle, -612.0),
		"w": 14.0, "d": 12.0, "h": 5.6, "plinth_depth": 5.6,
		"cols_x": 4, "cols_z": 4,
		"back_wall": "south", "step_sides": ["north"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"wall_mat": "ganch_plaster", "mural_mat": "dream_mural", "beam_mat": "timber_beam",
		"soffit_mat": "star_ceiling", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "wave_mosaic",
	}, mats)
	stats["box_colliders"] += int(r3["box_colliders"])
	stats["halls"] += 1
	_build_bath_water(root, Vector3(32.0, cy_isle + 0.24, -612.0), Vector2(4.6, 3.0))

	# 4. Caravanserai Goods Hall & Bunkhouse (-308, 128)
	var cy_halt := float(ground.call("height_at", -308.0, 128.0)) + 0.42
	var r4: Dictionary = XaInteriorBuilder.build_hall(root, body, {
		"name": "CaravanseraiHall",
		"origin": Vector3(-308.0, cy_halt, 128.0),
		"w": 14.0, "d": 10.0, "h": 4.8, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "west", "step_sides": ["east"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "timber_floor", "plinth_mat": "sandstone_ashlar", "pillar_mat": "raw_beam",
		"wall_mat": "white_stucco", "mural_mat": "yeseria_trim", "beam_mat": "raw_beam",
		"soffit_mat": "timber_beam", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "sandstone_ashlar",
	}, mats)
	stats["box_colliders"] += int(r4["box_colliders"])
	stats["halls"] += 1

	# Place genuine catalog props flush on finished floor surface (origin.y + 0.03)
	var records: Array = [
		# Citadel Peacock Throne Hall
		{"key": "xanadu_court_peacock_throne", "x": -14.0, "y": cy_throne + 0.03, "z": 301.8, "ry": 0.0},
		{"key": "xanadu_court_council_table", "x": -14.0, "y": cy_throne + 0.03, "z": 307.6, "ry": 0.0},
		{"key": "xanadu_court_great_wheel", "x": -19.2, "y": cy_throne + 0.03, "z": 304.0, "ry": 0.4},
		{"key": "dasri_qishr_brazier_hearth", "x": -9.5, "y": cy_throne + 0.03, "z": 303.5, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": -18.5, "y": cy_throne + 0.03, "z": 310.0, "ry": 0.0},
		# Pleasure Dome Court Pavilion
		{"key": "xanadu_court_bath_pool", "x": 14.0, "y": cy_pleasure - 0.06, "z": 305.5, "ry": 0.0},
		{"key": "xanadu_court_state_bed", "x": 18.4, "y": cy_pleasure + 0.03, "z": 308.6, "ry": -1.57},
		{"key": "dasri_qishr_brazier_hearth", "x": 9.8, "y": cy_pleasure + 0.03, "z": 303.5, "ry": 0.0},
		# Pleasure Dome of the Bay Islet Pavilion
		{"key": "xanadu_court_bath_pool", "x": 32.0, "y": cy_isle - 0.06, "z": -612.0, "ry": 0.0},
		{"key": "xanadu_court_state_bed", "x": 35.8, "y": cy_isle + 0.03, "z": -614.6, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": 27.8, "y": cy_isle + 0.03, "z": -609.5, "ry": 0.0},
		# Caravanserai Goods Hall & Bunkhouse
		{"key": "generic_trade_bunk", "x": -312.0, "y": cy_halt + 0.03, "z": 125.5, "ry": 1.57},
		{"key": "generic_trade_bunk", "x": -312.0, "y": cy_halt + 0.03, "z": 128.0, "ry": 1.57},
		{"key": "generic_trade_bunk", "x": -312.0, "y": cy_halt + 0.03, "z": 130.5, "ry": 1.57},
		{"key": "generic_trade_display", "x": -304.2, "y": cy_halt + 0.03, "z": 126.2, "ry": -1.57},
		{"key": "generic_trade_barrel", "x": -303.6, "y": cy_halt + 0.03, "z": 129.0, "ry": 0.4},
		{"key": "generic_trade_bin", "x": -304.0, "y": cy_halt + 0.03, "z": 131.0, "ry": 0.0},
	]

	loader = KratorVehiclesLoader.new("res://data/vehicles")
	for k: String in PROP_KEYS:
		loader.only_protos["%s:%s#0" % [COL, k]] = true
	if not loader.ensure_collection(COL):
		stats["error"] = "catalog-props not loaded"
		return

	var by_key := {}
	for r_v: Variant in records:
		var r: Dictionary = r_v
		var k := str(r["key"])
		if not by_key.has(k):
			by_key[k] = []
		(by_key[k] as Array).append(Transform3D(Basis(Vector3.UP, float(r["ry"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"]))))

	for k: String in by_key.keys():
		var P: Dictionary = loader.get_proto(COL, k, 0)
		if P.is_empty():
			(stats["missing"] as Array).append(k)
			continue
		var xfs: Array = by_key[k]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [k, si]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi.visibility_range_end = 140.0
			root.add_child(mmi)
			si += 1
		var m: Dictionary = P["meta"]
		var sz := Vector3(maxf(0.3, float(m.get("w", 1.2))), maxf(0.3, float(m.get("h", 1.0))), maxf(0.3, float(m.get("d", 1.2))))
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			_box_collider(body, xf.basis, xf.origin + Vector3(0.0, sz.y * 0.5, 0.0), sz)
		stats["pieces"] += xfs.size()

	stats["ms"] = Time.get_ticks_msec() - t0

	# Wire in rich regional trade props (`godot/data/props/trade/*.glb`) inside Citadel & Caravanserai
	var trade_placements := [
		{"path": "res://data/props/trade/container_treasury_coffer.glb", "name": "CitadelTreasuryCoffer", "x": -18.5, "y": cy_throne + 0.03, "z": 301.2, "ry": 0.4, "box": Vector3(1.1, 0.8, 0.8)},
		{"path": "res://data/props/trade/placer_gold_pouch.glb", "name": "CitadelGoldTribute", "x": -10.2, "y": cy_throne + 0.03, "z": 301.4, "ry": -0.3, "box": Vector3(0.6, 0.5, 0.6)},
		{"path": "res://data/props/trade/flour_sack.glb", "name": "CaravanseraiFlourSacks", "x": -305.5, "y": cy_halt + 0.03, "z": 124.2, "ry": 0.2, "box": Vector3(0.9, 0.9, 0.9)},
		{"path": "res://data/props/trade/spiced_arrack_keg.glb", "name": "CaravanseraiArrackKeg", "x": -306.8, "y": cy_halt + 0.03, "z": 124.4, "ry": -0.4, "box": Vector3(0.8, 0.9, 0.8)},
		{"path": "res://data/props/trade/tea_chest.glb", "name": "CaravanseraiTeaChest", "x": -308.0, "y": cy_halt + 0.03, "z": 124.3, "ry": 0.1, "box": Vector3(0.9, 0.8, 0.8)},
	]
	for tp: Dictionary in trade_placements:
		var gpath := str(tp["path"])
		if not FileAccess.file_exists(gpath):
			continue
		var gdoc := GLTFDocument.new()
		var gst := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(gst)
		if gdoc.append_from_file(gpath, gst) != OK:
			continue
		preload("res://krator/glb_tex_share.gd").share_file(gst, gpath)
		var gnode: Node = gdoc.generate_scene(gst)
		if gnode == null or not (gnode is Node3D):
			if gnode != null:
				gnode.free()
			continue
		XaInteriorBuilder.sanitize_runtime_gltf(gnode)
		var g3 := gnode as Node3D
		g3.name = str(tp["name"])
		g3.position = Vector3(float(tp["x"]), float(tp["y"]), float(tp["z"]))
		g3.rotation.y = float(tp["ry"])
		root.add_child(g3)
		var bsz: Vector3 = tp["box"]
		_box_collider(body, Basis(Vector3.UP, float(tp["ry"])), g3.position + Vector3(0.0, bsz.y * 0.5, 0.0), bsz)
		stats["pieces"] += 1

	_furnish(root, ground, lots, records, trade_placements, {
		"throne": {"name": "CitadelThroneHall", "origin": Vector3(-14.0, cy_throne, 306.0), "w": 16.0, "d": 14.0, "h": 6.2, "back_wall": "north"},
		"pleasure": {"name": "PleasureDomeCourt", "origin": Vector3(14.0, cy_pleasure, 306.0), "w": 15.0, "d": 13.0, "h": 5.8, "back_wall": "north"},
		"bay": {"name": "BayIsletPavilion", "origin": Vector3(32.0, cy_isle, -612.0), "w": 14.0, "d": 12.0, "h": 5.6, "back_wall": "south"},
		"serai": {"name": "CaravanseraiHall", "origin": Vector3(-308.0, cy_halt, 128.0), "w": 14.0, "d": 10.0, "h": 4.8, "back_wall": "west"},
	})
	stats["ms"] = Time.get_ticks_msec() - t0


## the Xanadu furnishing pass (XaFurnish): every kit building's ground floor, the halls' programs round the hand-laid
## pieces, and the square's, the halt's and the wayside shrines' street furniture
func _furnish(root: Node3D, ground: RefCounted, lots: Array, hand: Array, trade: Array, halls: Dictionary) -> void:
	var D: Dictionary = XaFurnish.dims()
	var recs: Array = []
	var dropped := 0
	var rooms := 0
	var laid_n := 0
	var lamps: Array = []
	var lamp_rooms: Array = []
	for L_v: Variant in lots:
		# the store pieces the sim counts its stores' room on (er_goods.gd), laid along the keeping places' free walls
		var role: Dictionary = ErSim.ROLE.get(str((L_v as Dictionary).get("key", "")), {})
		var keeps: bool = ErSim.role_keeps(role)
		if keeps:
			for c_v: Variant in ErGoods.containers(L_v, str(role.get("kind", "")), bool(role.get("outdoor", false)), ground):
				var cr: Dictionary = c_v
				if bool(cr["laid"]):
					recs.append({"key": str(cr["key"]), "x": float(cr["x"]), "z": float(cr["z"]), "y": float(cr["y"]), "ry": float(cr["ry"])})
					laid_n += 1
		var fp: Dictionary = XaFurnish.plan_lot(L_v)
		if (fp["records"] as Array).is_empty():
			continue
		rooms += 1
		recs.append_array(fp["records"])
		dropped += (fp["dropped"] as Array).size()
		if fp.has("lamps"):
			lamps.append_array(fp["lamps"])
			lamp_rooms.append(_lamp_room(L_v, fp["room"]))
	# the street (XaFurnish.plan_streets: the square, the halt, the shrines' yards and the dressed avenue): its posts'
	# lanterns join the rooms' lamps in the one pool
	var st: Dictionary = XaFurnish.plan_streets(lots, ground, SQUARE, HALT, SIM_SPOTS, ways, XaFurnish.STREET_WAYS)
	lamps.append_array(st["lamps"])
	_light_rooms(root, lamps, lamp_rooms)
	# the halls: their programs kept off the hand-laid pieces, the pools and the trade goods
	var taken: Array = []
	for r_v: Variant in hand:
		var r: Dictionary = r_v
		var dm: Vector2 = D.get(str(r["key"]), Vector2(1.2, 1.2))
		var sw := absf(sin(float(r["ry"]))) > 0.7
		taken.append([float(r["x"]), float(r["z"]), (dm.y if sw else dm.x) * 0.5 + 0.1, (dm.x if sw else dm.y) * 0.5 + 0.1])
	for tp_v: Variant in trade:
		var tp: Dictionary = tp_v
		var bx: Vector3 = tp["box"]
		taken.append([float(tp["x"]), float(tp["z"]), bx.x * 0.5 + 0.1, bx.z * 0.5 + 0.1])
	for h: String in halls.keys():
		var hp: Dictionary = XaFurnish.plan_hall(h, halls[h], taken)
		for r_v: Variant in hp["records"]:
			var r2: Dictionary = r_v
			r2["y"] = float((halls[h]["origin"] as Vector3).y) + 0.03
			recs.append(r2)
		dropped += (hp["dropped"] as Array).size()
	var fz := XaFurnish.new()
	fz.draw(root, recs, "XaFurniture", false, 60.0)
	# a group a node (its `when`), shown or hidden whole by XaStreetTimes (M1); the stalls' goods from the sim
	var by_when := {}
	for r_v: Variant in (st["records"] as Array):
		var w := str((r_v as Dictionary).get("when", ""))
		if not by_when.has(w):
			by_when[w] = []
		(by_when[w] as Array).append(r_v)
	street_times = XaStreetTimes.new()
	street_times.name = "XaStreetTimes"
	street_times.set("sim", sim)
	var n: Node = root
	while n != null and street_times.get("sky") == null:
		var sk: Variant = n.get("sky")
		if sk is Node:
			street_times.set("sky", sk)
		n = n.get_parent()
	root.add_child(street_times)
	var wk: Array = by_when.keys()
	wk.sort()
	for w: String in wk:
		var gn: Node3D = fz.draw(root, by_when[w], "XaStreetProps" if w == "" else "XaStreet_" + w.validate_node_name(), true, 160.0)
		if gn != null and w != "":
			street_times.call("add_group", w, gn)
	street_times.call("setup_goods", root, st["goods"])
	street_times.call("refresh")
	stats["street_groups"] = (street_times.get("stats") as Dictionary)["groups"]
	stats["street_goods"] = street_times.get("stats")
	stats["street_fronts"] = st["fronts"]
	stats["street_lamps"] = (st["lamps"] as Array).size()
	stats["furnished_rooms"] = rooms
	stats["store_pieces"] = laid_n
	stats["furniture"] = recs.size()
	stats["furniture_dropped"] = dropped
	stats["street_props"] = (st["records"] as Array).size()
	stats["street_skipped"] = (st["skipped"] as Array).size()
	stats["furnish_missing"] = fz.stats["missing"]
	stats["furnish_pack"] = fz.stats.get("pack", "")
	stats["box_colliders"] += int(fz.stats["colliders"])
	stats["pieces"] += int(fz.stats["pieces"])
	stats["records"] = recs
	stats["street_records"] = st["records"]


## a composed room as the lamp pool's room record: its box in the lot's frame (a poly with the lot's inverse transform),
## its door on the lot's front
static func _lamp_room(L: Dictionary, R: Dictionary) -> Dictionary:
	var ib: Array = R["box"]
	var xf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L.get("y", 0.0)), float(L["z"])))
	var door := xf * Vector3(0.0, float(ib[1]) + 1.0, float(L.get("d", 16.0)) * 0.5)
	return {"id": str(R["id"]), "poly": [[ib[0], ib[2]], [ib[3], ib[2]], [ib[3], ib[5]], [ib[0], ib[5]]],
		"y0": float(ib[1]) - 0.3, "y1": float(R.get("ceil", float(ib[1]) + 3.0)) + 0.6, "inv_xf": xf.affine_inverse(),
		"center": xf * Vector3((float(ib[0]) + float(ib[3])) * 0.5, float(ib[1]) + 1.5, (float(ib[2]) + float(ib[5])) * 0.5),
		"doors": [[door.x, door.y, door.z]], "portals": []}


## the composed rooms' lamps (XaFurnish.LAMPS) lit by the shared pool (krator/lamp_pool.gd: 48 lights moved to the lit
## lamps nearest the eye, a room's lamps only seen from in it or by its door); the pool reads the scene's sky clock.
## XA_ROOM_LAMPS=0 leaves them unlit (the frame-cost comparison)
func _light_rooms(root: Node3D, lamps: Array, lamp_rooms: Array) -> void:
	stats["room_lamps"] = lamps.size()
	if lamps.is_empty() or OS.get_environment("XA_ROOM_LAMPS") == "0":
		return
	var pool := KratorLampPool.new()
	pool.name = "RoomLampPool"
	pool.lamps = lamps
	pool.rooms = lamp_rooms
	var n: Node = root
	while n != null and pool.hour_node == null:
		var sk: Variant = n.get("sky")
		if sk is Node:
			pool.hour_node = sk
		n = n.get_parent()
	root.add_child(pool)


func _box_collider(body: StaticBody3D, basis: Basis, center: Vector3, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(basis, center)
	body.add_child(cs)
	stats["box_colliders"] += 1


func _build_bath_water(root: Node3D, pos: Vector3, sz: Vector2) -> void:
	var pm := PlaneMesh.new()
	pm.size = sz
	var mat := ShaderMaterial.new()
	mat.shader = STILL_SHADER
	mat.set_shader_parameter("colour", Vector3(0.025, 0.12, 0.15))
	mat.set_shader_parameter("roughness", 0.04)
	var mi := MeshInstance3D.new()
	mi.name = "CourtBathWater"
	mi.mesh = pm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	root.add_child(mi)
