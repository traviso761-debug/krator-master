extends RefCounted
## Erehwon's caldera works, lush flora, hero props, and coastal watercraft moorings (R1).
## Builds outside-the-kit Xanadu hero props (`theodiga_great_prayer_wheel.glb`,
## `gihon_fifth_bullion_scale.glb`, `gihon_qud_coin_press.glb`, `xanadu_oidong_trailside_kit.glb`,
## `xanadu_palanquin.glb`, `beacon_shutter_searchlight.glb`) with strictly volumetric BoxShape3D
## colliders (0 trimesh, 0 English Label3D), plus MultiMesh cypresses & shoreline trees.

const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

var stats := {"trees": 0, "reeds": 0, "hero_props": 0, "colliders": 0, "trimesh_colliders": 0}


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func build(town: RefCounted, ground: RefCounted, works_root: Node3D, flora_root: Node3D) -> void:
	var t0 := Time.get_ticks_msec()
	_build_flora(town, ground, flora_root)
	_build_hero_props(ground, works_root)
	_place_guild_stations(ground, works_root)
	stats["ms"] = Time.get_ticks_msec() - t0


func _strip_trimesh(node: Node) -> void:
	XaInteriorBuilder.sanitize_runtime_gltf(node)


func _add_box(body: StaticBody3D, pos: Vector3, size: Vector3, ry: float = 0.0) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, ry), pos)
	body.add_child(cs)
	stats["colliders"] += 1


func _build_hero_props(ground: RefCounted, root: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "HeroPropColliders"
	root.add_child(body)

	var placements := [
		{"path": "res://data/xanadu/theodiga_great_prayer_wheel.glb", "name": "GrandTemplePrayerWheel", "x": 86.0, "z": 86.0, "ry": 0.3, "scale": 1.0, "box": Vector3(2.8, 3.8, 2.8)},
		{"path": "res://data/xanadu/gihon_fifth_bullion_scale.glb", "name": "CitadelBullionScale", "x": 38.0, "z": 286.0, "ry": 0.0, "scale": 1.0, "box": Vector3(2.2, 2.2, 1.8)},
		{"path": "res://data/xanadu/gihon_qud_coin_press.glb", "name": "CitadelQudCoinPress", "x": 46.0, "z": 288.0, "ry": -0.4, "scale": 1.0, "box": Vector3(2.0, 2.2, 2.0)},
		{"path": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "name": "CaravanRoadShrine", "x": -286.0, "z": 144.0, "ry": 1.2, "scale": 1.0, "box": Vector3(3.2, 3.0, 3.2)},
		{"path": "res://data/vehicles/xanadu_palanquin.glb", "name": "GoldenWayPalanquin", "x": 14.0, "z": 182.0, "ry": 0.15, "scale": 1.0, "box": Vector3(2.4, 2.2, 3.4)},
		{"path": "res://data/xanadu/beacon_shutter_searchlight.glb", "name": "LighthouseBeacon", "x": 276.0, "z": -102.0, "ry": 0.0, "scale": 1.0, "box": Vector3(2.4, 3.0, 2.4)},
	]

	for p: Dictionary in placements:
		var glb_path := str(p["path"])
		if not FileAccess.file_exists(glb_path):
			continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(glb_path, st) != OK:
			continue
		preload("res://krator/glb_tex_share.gd").share_file(st, glb_path)
		var inst: Node = doc.generate_scene(st)
		if inst == null or not (inst is Node3D):
			if inst != null:
				inst.free()
			continue
		_strip_trimesh(inst)
		var n3 := inst as Node3D
		n3.name = str(p["name"])
		var px: float = float(p["x"])
		var pz: float = float(p["z"])
		var py: float = float(ground.call("height_at", px, pz))
		n3.position = Vector3(px, py, pz)
		n3.rotation.y = float(p["ry"])
		n3.scale = Vector3.ONE * float(p.get("scale", 1.0))
		root.add_child(n3)
		var bx: Vector3 = p["box"]
		_add_box(body, Vector3(px, py + bx.y * 0.5, pz), bx, float(p["ry"]))
		stats["hero_props"] += 1


## the guild and craft stations (settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md sections 4 and 8), each beside its trade's lot,
## clear of every laid lot and way and of the caravan trees (sites searched over erewhon-laid.json, 2026-12-07):
## [station, x, z, yaw (local +z, the operator's side, faces away from the lot), half-extent]. Each is set on the lowest
## ground under its footprint, so no corner floats.
const GUILD_STATIONS := [
	["xg_goldsmith_bench_rig", 102.0, 5.0, PI, 1.7],           # south of the shops' row (er.lot.48), the goldsmiths' bench
	["xau_goldbeaters_block", 97.0, 4.8, PI, 1.1],             # the goldbeaters beside the goldsmiths (GOLD-PROPS-SCOPE.md 7.1)
	["xau_wire_draw_bench", 107.0, 4.8, PI, 1.5],              # and the gold-thread drawers on the other side
	["xg_drawloom_rig", 154.0, 22.0, -PI * 0.5, 1.8],          # west of the loom house (er.lot.54)
	["xg_dye_vat_rig", 222.0, -19.0, PI, 1.9],                 # south of the dye works (er.lot.53)
	["xg_cacao_press_rig", -220.0, 32.0, PI * 0.5, 1.3],       # east of the fermentary (er.lot.58), the cacao house's press
	["viridian_tea_brick_screw_press", 273.0, 112.0, PI * 0.5, 1.3],   # east of the tea factory (er.lot.56)
]


func _place_guild_stations(ground: RefCounted, root: Node3D) -> void:
	for st_v: Variant in GUILD_STATIONS:
		var st: Array = st_v
		var x: float = float(st[1])
		var z: float = float(st[2])
		var e: float = float(st[4])
		var y: float = float(ground.call("height_at", x, z))
		for o: Vector2 in [Vector2(-e, -e), Vector2(e, -e), Vector2(e, e), Vector2(-e, e)]:
			y = minf(y, float(ground.call("height_at", x + o.x, z + o.y)))
		var rig: Node3D = KratorHeroStationRig.make(str(st[0]), Transform3D(Basis(Vector3.UP, float(st[3])), Vector3(x, y - 0.02, z)))
		if rig != null:
			root.add_child(rig)
			stats["hero_props"] += 1


func _build_flora(town: RefCounted, ground: RefCounted, flora_root: Node3D) -> void:
	# Exclusion rectangles around lots and main avenues so trees frame plazas and slopes cleanly
	var boxes: Array = []
	if town != null and town.get("laid") is Dictionary:
		for L_v: Variant in ((town.get("laid") as Dictionary).get("lots", []) as Array):
			var L: Dictionary = L_v
			var pad := 4.5
			boxes.append([float(L["x"]), float(L["z"]), float(L.get("w", 14.0)) * 0.5 + pad, float(L.get("d", 14.0)) * 0.5 + pad])

	# out of the rill, its walks and its verges (er_rill.gd), and off the golden way's terrace and the piers beside it
	var rill: RefCounted = town.get("rill") if town != null else null
	var wet := func(x: float, z: float, m: float) -> bool:
		return rill != null and x > 165.0 and not bool(rill.call("clear_of", x, z, m))

	var blocked := func(x: float, z: float) -> bool:
		if absf(x) < 12.0 and z > -110.0 and z < 320.0:
			return true
		if absf(x) < 56.0 and z > 226.0 and z < 255.0:
			return true
		if wet.call(x, z, 1.8):
			return true
		if absf(z + 78.0) < 10.0 and absf(x) < 310.0:
			return true
		for b: Array in boxes:
			if absf(x - float(b[0])) < float(b[2]) and absf(z - float(b[1])) < float(b[3]):
				return true
		return false

	var cy_xfs: Array = []
	var br_xfs: Array = []
	var reed_xfs: Array = []

	# Amphitheater slopes, garden terraces, Citadel bluff park, and Bay Islet crown
	for j in range(-28, 30):
		for i in range(-32, 33):
			var fx: float = float(i) * 18.0 + (_h(i, j) - 0.5) * 11.0
			var fz: float = float(j) * 18.0 + (_h(j + 41, i) - 0.5) * 11.0
			var h: float = float(ground.call("height_at", fx, fz))
			if h < -519.2:
				continue
			if h < -517.8 and _h(i + 9, j + 7) < 0.45:
				if wet.call(fx, fz, 0.6):
					continue
				var sc := 0.8 + _h(i, j + 3) * 0.6
				reed_xfs.append(Transform3D(Basis(Vector3.UP, _h(i + 2, j) * TAU).scaled(Vector3(sc, sc, sc)), Vector3(fx, h - 0.08, fz)))
				continue
			if blocked.call(fx, fz):
				continue
			var sel := _h(i + 101, j + 37)
			if sel < 0.24:
				var s := 0.85 + _h(i + 5, j + 11) * 0.55
				if int(abs(i + j)) % 3 == 0:
					cy_xfs.append(Transform3D(Basis(Vector3.UP, _h(i, j + 19) * TAU).scaled(Vector3(s, s * 1.15, s)), Vector3(fx, h - 0.1, fz)))
				else:
					br_xfs.append(Transform3D(Basis(Vector3.UP, _h(i, j + 23) * TAU).scaled(Vector3(s, s, s)), Vector3(fx, h - 0.1, fz)))

	# Frame Pleasure Dome of the Bay Islet gardens around (-20, -613)
	for k in range(28):
		var a := TAU * float(k) / 28.0
		var ix: float = -20.0 + cos(a) * 58.0
		var iz: float = -613.0 + sin(a) * 42.0
		var iy: float = float(ground.call("height_at", ix, iz))
		if iy > -518.5 and not blocked.call(ix, iz):
			cy_xfs.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(0.95, 1.1, 0.95)), Vector3(ix, iy - 0.1, iz)))

	_emit_tree_mm(flora_root, "CalderaCypress", cy_xfs, true)
	_emit_tree_mm(flora_root, "CalderaBroadleaf", br_xfs, false)
	_emit_reeds_mm(flora_root, reed_xfs)
	stats["trees"] = cy_xfs.size() + br_xfs.size()
	stats["reeds"] = reed_xfs.size()


func _emit_tree_mm(parent: Node3D, prefix: String, xfs: Array, cypress: bool) -> void:
	if xfs.is_empty():
		return
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.14, 0.09, 0.06)
	bark.roughness = 0.92
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.045, 0.14, 0.045) if cypress else Color(0.08, 0.21, 0.06)
	leaf.roughness = 0.78

	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16 if cypress else 0.24
	trunk.bottom_radius = 0.28 if cypress else 0.38
	trunk.height = 3.2
	trunk.radial_segments = 6
	trunk.material = bark
	_add_mm(parent, prefix + "_Trunks", trunk, xfs, Vector3(0.0, 1.6, 0.0), false)

	var canopy: Mesh
	var cy_off: Vector3
	if cypress:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.25
		cone.bottom_radius = 1.65
		cone.height = 9.5
		cone.radial_segments = 8
		cone.material = leaf
		canopy = cone
		cy_off = Vector3(0.0, 6.2, 0.0)
	else:
		var sph := SphereMesh.new()
		sph.radius = 2.6
		sph.height = 3.6
		sph.radial_segments = 10
		sph.rings = 6
		sph.material = leaf
		canopy = sph
		cy_off = Vector3(0.0, 4.4, 0.0)
	_add_mm(parent, prefix + "_Canopies", canopy, xfs, cy_off, true)


func _emit_reeds_mm(parent: Node3D, xfs: Array) -> void:
	if xfs.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.24, 0.07)
	mat.roughness = 0.75
	var m := CylinderMesh.new()
	m.top_radius = 0.05
	m.bottom_radius = 0.28
	m.height = 1.6
	m.radial_segments = 5
	m.material = mat
	_add_mm(parent, "ShoreReeds", m, xfs, Vector3(0.0, 0.8, 0.0), false)


func _add_mm(parent: Node3D, nm: String, mesh: Mesh, xfs: Array, off: Vector3, shadow: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in range(xfs.size()):
		var xf: Transform3D = xfs[i]
		mm.set_instance_transform(i, Transform3D(xf.basis, xf.origin + xf.basis * off))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 480.0
	mmi.visibility_range_end_margin = 40.0
	parent.add_child(mmi)
