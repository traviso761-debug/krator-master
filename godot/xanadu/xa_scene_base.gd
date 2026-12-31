extends Node3D
## Shared Base Host for Native Godot R2 East Rift Settlements (`godot/xanadu/xa_scene_base.gd`).
## Provides KratorSky + AgX Environment lighting, terrain heightfield + uniform HeightMapShape3D,
## multi-directory KratorMultikitCity loading with BoxShape3D colliders, runtime GLB placement
## (sanitizing -convcolonly proxy boxes and trimesh), Catalog props, CharacterBody3D Walk/Fly camera,
## KratorHostUI integration, F2 Gallery return, and `--shot` / `--shot-batch` GPU capture.

const SkyScript := preload("res://krator/sky.gd")
const KGroundLayers := preload("res://krator/kground_layers.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorWatercraftSplineScript := preload("res://krator/watercraft_spline.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const KSeats := preload("res://krator/kseats.gd")
const KBeast := preload("res://krator/kbeast.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")

const GROUND_SHADER := preload("res://esper/es_ground.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

@export var enable_crowd := true

var sky: Node3D = null
var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var town_root: Node3D = null
var interiors_root: Node3D = null
var flora_root: Node3D = null
var people_root: Node3D = null
var static_body: StaticBody3D = null

var walker: CharacterBody3D = null
var cam: Camera3D = null
var ui: KratorHostUI = null
var crowd: KratorSimCrowd = null

var grid_n := 129
var grid_cell := 16.0
var grid_half := 1024.0
var _h_grid := PackedFloat32Array()
var _h_water := -99999.0

var _glb_cache: Dictionary = {}
var _caravan_spawner: Node3D = null
var _caravan_trains: Array = []   # [{"rigs": Array, "pts": PackedVector3Array, "len": float, "speed": float, "s": float, "spacing": float}]
var furnish_records: Array = []
var _trade_layer: CanvasLayer = null
var _trade_win: Control = null

var stats := {
	"kit_lots": 0,
	"massing_lots": 0,
	"box_colliders": 0,
	"trimesh_colliders": 0,
	"interior_halls": 0,
	"trees": 0,
	"watercraft_count": 0,
	"caravan_beasts": 0,
	"box_npcs_vis": 0,
}

var walk_mode := true
var first_person := true
var speed_mult := 1.0
var yaw := 0.0
var pitch := -0.04
var clock_rate := 0.0
var _vel_y := 0.0
var _drag_btn := 0
var _drag_moved := 0.0

var _cli_hour := -1.0
var _cli_day := -1.0
var _cli_fly := false
var _cli_hide_ui := false
var _cli_has_eye := false
var _cli_eye := Vector3.ZERO
var _cli_at := Vector3.ZERO
var _cli_walk := Vector2(INF, INF)
var _cli_yaw := INF
var _cli_post := ""
var _cli_at_name := ""
var _shot_path := ""
var _shot_frames := 0
var _batch_jobs: Array = []
var _batch_i := -1
var _batch_wait := 0


func _parse_base_cli() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'") if a.contains("=") else ""
		if a.begins_with("--hour="):
			_cli_hour = float(v)
		elif a.begins_with("--day="):
			_cli_day = float(v)
		elif a.begins_with("--eye="):
			var ep := v.split(",")
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap := v.split(",")
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
			else:
				_cli_at_name = v
		elif a.begins_with("--walk="):
			var wp := v.split(",")
			if wp.size() >= 2:
				_cli_walk = Vector2(float(wp[0]), float(wp[1]))
		elif a.begins_with("--yaw="):
			_cli_yaw = deg_to_rad(float(v))
		elif a.begins_with("--post="):
			_cli_post = v
		elif a == "--fly":
			_cli_fly = true
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--shot="):
			_shot_path = v
		elif a.begins_with("--shot-batch="):
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(v))
			if doc is Array:
				_batch_jobs = doc as Array


func _setup_sky_and_roots(px: Vector2, pressure: float, default_hour: float = 10.4, shadow_dist: float = 240.0) -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = px
	sky.pressure = pressure
	sky.cover = 0.18
	sky.hour = _cli_hour if _cli_hour >= 0.0 else default_hour
	sky.day = _cli_day if _cli_day >= 0.0 else 30.0
	sky.running = false
	add_child(sky)
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000024
	sky._constants()
	sky._update()
	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.0
		env.glow_enabled = true
		env.glow_intensity = 0.30
		env.glow_bloom = 0.04
		env.glow_hdr_luminance_cap = 5.5
	if sky.sun != null:
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sky.sun.directional_shadow_max_distance = shadow_dist
		sky.sun.shadow_bias = 0.03

	world_root = Node3D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "TownRoot", "Interiors", "FloraRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	town_root = world_root.get_node("TownRoot")
	interiors_root = world_root.get_node("Interiors")
	flora_root = world_root.get_node("FloraRoot")
	people_root = world_root.get_node("PeopleRoot")

	static_body = StaticBody3D.new()
	static_body.name = "WorldColliders"
	town_root.add_child(static_body)


func _clear_world_children() -> void:
	crowd = null
	_glb_cache.clear()
	_caravan_spawner = null
	_caravan_trains.clear()
	furnish_records.clear()
	for r: Node3D in [terrain_root, water_root, town_root, interiors_root, flora_root, people_root]:
		if r == null:
			continue
		var ch := r.get_children()
		for c: Node in ch:
			r.remove_child(c)
			c.free()
	if town_root != null:
		static_body = StaticBody3D.new()
		static_body.name = "WorldColliders"
		town_root.add_child(static_body)


## the floor under a point: here the ground's height. A building of several storeys answers with the floor one would come down on, and NAN where
## there is none (sanctum.gd)
func ground_under(p: Vector3) -> float:
	return height_at(p.x, p.z)


func height_at(x: float, z: float) -> float:
	if _h_grid.size() != grid_n * grid_n:
		return 0.0
	var fx := (x + grid_half) / grid_cell
	var fz := (z + grid_half) / grid_cell
	var i := clampi(int(floor(fx)), 0, grid_n - 2)
	var j := clampi(int(floor(fz)), 0, grid_n - 2)
	var tx := clampf(fx - float(i), 0.0, 1.0)
	var tz := clampf(fz - float(j), 0.0, 1.0)
	var a0 := _h_grid[j * grid_n + i]
	var b0 := _h_grid[j * grid_n + i + 1]
	var c0 := _h_grid[(j + 1) * grid_n + i]
	var d0 := _h_grid[(j + 1) * grid_n + i + 1]
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


func terrain_h(x: float, z: float) -> float:
	return height_at(x, z)


static var _ground_slot_cache := {}


static func load_ground_slot_textures(layer_set_name: String) -> Dictionary:
	if _ground_slot_cache.has(layer_set_name):
		return _ground_slot_cache[layer_set_name] as Dictionary
	var out := {}
	var json_path := "res://data/ground_layers/%s/layers.json" % layer_set_name
	if not FileAccess.file_exists(json_path):
		return out
	var doc: Variant = KData.read_json(json_path)
	if not (doc is Dictionary) or not ((doc as Dictionary).get("layers") is Array):
		return out
	var layers: Array = (doc as Dictionary)["layers"] as Array
	if layers.is_empty():
		return out
	var base_dir := json_path.get_base_dir()
	var n := layers.size()
	var picks := {
		"tex_base": 0,
		"tex_sand": clampi(2 if layer_set_name == "riftrim" else 1, 0, n - 1),
		"tex_scree": clampi(3, 0, n - 1),
		"tex_rock": clampi(4, 0, n - 1),
	}
	for slot: String in picks.keys():
		var rec: Dictionary = layers[int(picks[slot])] as Dictionary
		var ia: Image = KratorCook.image_file(base_dir + "/" + str(rec.get("albedo", "")), "albedo", true)
		var inr: Image = KratorCook.image_file(base_dir + "/" + str(rec.get("normal_rough", "")), "data", true)
		var entry := {"tile_m": float(rec.get("tile_m", 2.0)), "albedo": null, "nr": null}
		if ia != null:
			entry["albedo"] = ImageTexture.create_from_image(ia)
		if inr != null:
			entry["nr"] = ImageTexture.create_from_image(inr)
		out[slot] = entry
	_ground_slot_cache[layer_set_name] = out
	return out


func build_heightfield_terrain(p_grid_n: int, p_cell_m: float, h_fn: Callable, layer_set_name: String, water_lvl: float = -99999.0, cfg: Dictionary = {}) -> void:
	grid_n = p_grid_n
	grid_cell = p_cell_m
	grid_half = float(grid_n - 1) * grid_cell * 0.5
	_h_water = water_lvl

	_h_grid.resize(grid_n * grid_n)
	for j in range(grid_n):
		var z := -grid_half + float(j) * grid_cell
		for i in range(grid_n):
			var x := -grid_half + float(i) * grid_cell
			_h_grid[j * grid_n + i] = float(h_fn.call(x, z))

	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	V.resize(grid_n * grid_n)
	N.resize(grid_n * grid_n)
	C.resize(grid_n * grid_n)

	for j in range(grid_n):
		var z := -grid_half + float(j) * grid_cell
		for i in range(grid_n):
			var idx := j * grid_n + i
			var x := -grid_half + float(i) * grid_cell
			var y := _h_grid[idx]
			V[idx] = Vector3(x, y, z)
			var hl := _h_grid[j * grid_n + maxi(0, i - 1)]
			var hr := _h_grid[j * grid_n + mini(grid_n - 1, i + 1)]
			var hd := _h_grid[maxi(0, j - 1) * grid_n + i]
			var hu := _h_grid[mini(grid_n - 1, j + 1) * grid_n + i]
			N[idx] = Vector3(hl - hr, 2.0 * grid_cell, hd - hu).normalized()
			var wet := clampf(1.0 - absf(y - water_lvl) / 8.0, 0.0, 1.0) if water_lvl > -90000.0 else 0.0
			var sand := clampf(1.0 - smoothstep(0.0, 4.5, absf(y - (water_lvl + 1.0))), 0.0, 1.0) if water_lvl > -90000.0 else 0.0
			C[idx] = Color(wet, sand, 0.0, 1.0)

	for j in range(grid_n - 1):
		for i in range(grid_n - 1):
			var a := j * grid_n + i
			I.append_array([a, a + 1, a + grid_n, a + 1, a + grid_n + 1, a + grid_n])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	var mat := ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("verdure", float(cfg.get("verdure", 0.58)))
	mat.set_shader_parameter("desert_variety", float(cfg.get("desert_variety", 0.16)))
	mat.set_shader_parameter("slope_soft", float(cfg.get("slope_soft", 3.6)))
	mat.set_shader_parameter("ground_tint", cfg.get("ground_tint", Vector3(0.84, 0.90, 0.78)))
	mat.set_shader_parameter("wet_color", cfg.get("wet_color", Vector3(0.08, 0.20, 0.06)))
	mat.set_shader_parameter("wet_mix", float(cfg.get("wet_mix", 0.55)))

	var slots: Dictionary = load_ground_slot_textures(layer_set_name)
	for slot: String in ["tex_base", "tex_sand", "tex_rock", "tex_scree"]:
		if slots.has(slot):
			var ld: Dictionary = slots[slot] as Dictionary
			if ld.get("albedo") != null:
				mat.set_shader_parameter(slot + "_albedo", ld.get("albedo"))
			if ld.get("nr") != null:
				mat.set_shader_parameter(slot + "_nr", ld.get("nr"))
			mat.set_shader_parameter(slot + "_tile", float(ld.get("tile_m", 2.0)))

	if BiomeSoils.wanted():
		var osp_v: Variant = cfg.get("origin_sphere", null)
		if not (osp_v is Array):
			var ld_v: Variant = get("laid")
			if ld_v is Dictionary:
				osp_v = ((ld_v as Dictionary).get("frame", {}) as Dictionary).get("origin_sphere", null)
		var osp: Array = osp_v if (osp_v is Array and (osp_v as Array).size() >= 2) else [-238000.0, -64200.0]
		BiomeSoils.switch_on(mat, Vector2(float(osp[0]), float(osp[1])))

	var mi := MeshInstance3D.new()
	mi.name = "TerrainMesh"
	mi.mesh = mesh
	mi.material_override = mat
	terrain_root.add_child(mi)

	var body := StaticBody3D.new()
	body.name = "TerrainBody"
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = grid_n
	hm.map_depth = grid_n
	var scaled := PackedFloat32Array()
	scaled.resize(_h_grid.size())
	for k in range(_h_grid.size()):
		scaled[k] = _h_grid[k] / grid_cell
	hm.map_data = scaled
	cs.shape = hm
	cs.scale = Vector3(grid_cell, grid_cell, grid_cell)
	body.add_child(cs)
	terrain_root.add_child(body)


func add_water_plane(nm: String, pos: Vector3, sz: Vector2, col := Vector3(0.022, 0.072, 0.115), roughness := 0.05) -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = sz
	pm.subdivide_width = 16
	pm.subdivide_depth = 16
	var wmat := ShaderMaterial.new()
	wmat.shader = STILL_SHADER
	wmat.set_shader_parameter("colour", col)
	wmat.set_shader_parameter("roughness", roughness)
	# a lake's or a sea's plane on the ground: the shore (krator/water_bake.gd; --no-water-shore off); not a tank's or a pan's
	if sz.x * sz.y >= 2500.0:
		KWaterBake.shore_material(wmat)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = pm
	mi.material_override = wmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	water_root.add_child(mi)
	return mi


func add_box_collider(pos: Vector3, sz: Vector3, ry: float = 0.0, body: StaticBody3D = null) -> void:
	var b := body if body != null else static_body
	if b == null:
		return
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, ry), pos)
	b.add_child(cs)
	stats["box_colliders"] += 1


func place_runtime_glb(parent: Node3D, glb_path: String, nm: String, pos: Vector3, ry: float, scale_f: float, box_sz: Vector3, body: StaticBody3D = null) -> Node3D:
	if not FileAccess.file_exists(glb_path):
		return null
	var proto: Node3D = null
	if _glb_cache.has(glb_path) and is_instance_valid(_glb_cache[glb_path]):
		proto = _glb_cache[glb_path] as Node3D
	else:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(glb_path, st) != OK:
			return null
		preload("res://krator/glb_tex_share.gd").share_file(st, glb_path)
		var node: Node = doc.generate_scene(st)
		if node == null or not (node is Node3D):
			if node != null:
				node.free()
			return null
		XaInteriorBuilder.sanitize_runtime_gltf(node)
		proto = node as Node3D
		proto.visible = false
		proto.name = "_GlbTmpl_%d" % _glb_cache.size()
		town_root.add_child(proto)
		_glb_cache[glb_path] = proto

	var n3 := proto.duplicate() as Node3D
	n3.visible = true
	n3.name = nm
	n3.position = pos
	n3.rotation.y = ry
	n3.scale = Vector3.ONE * scale_f
	parent.add_child(n3)
	if box_sz.length_squared() > 0.01:
		add_box_collider(pos + Vector3(0.0, box_sz.y * 0.5, 0.0), box_sz, ry, body)
	return n3


func place_runtime_glb_node(parent: Node3D, glb_path: String, node_name: String, inst_name: String, pos: Vector3, ry: float, scale_f: float, box_sz: Vector3, body: StaticBody3D = null) -> Node3D:
	if not FileAccess.file_exists(glb_path):
		return null
	var bundle_root: Node3D = null
	if _glb_cache.has(glb_path) and is_instance_valid(_glb_cache[glb_path]):
		bundle_root = _glb_cache[glb_path] as Node3D
	else:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(glb_path, st) != OK:
			return null
		preload("res://krator/glb_tex_share.gd").share_file(st, glb_path)
		var gen: Node = doc.generate_scene(st)
		if gen == null or not (gen is Node3D):
			if gen != null:
				gen.free()
			return null
		XaInteriorBuilder.sanitize_runtime_gltf(gen)
		bundle_root = gen as Node3D
		bundle_root.visible = false
		bundle_root.name = "_GlbBundle_%d" % _glb_cache.size()
		town_root.add_child(bundle_root)
		_glb_cache[glb_path] = bundle_root

	var src := KratorGltfNames.find_named(bundle_root, node_name)
	if src == null or not (src is Node3D):
		return null
	var n3 := (src as Node3D).duplicate() as Node3D
	n3.visible = true
	n3.name = inst_name
	n3.position = pos
	n3.rotation.y = ry
	n3.scale = Vector3.ONE * scale_f
	parent.add_child(n3)
	if box_sz.length_squared() > 0.01:
		add_box_collider(pos + Vector3(0.0, box_sz.y * 0.5, 0.0), box_sz, ry, body)
	return n3


func add_caravan_train(fauna_key: String, count: int, spacing: float, pts3: PackedVector3Array, speed_mps: float = 1.25, tack: Array = []) -> void:
	if pts3.size() < 2 or count <= 0:
		return
	if _caravan_spawner == null or not is_instance_valid(_caravan_spawner):
		_caravan_spawner = KratorCaravanSpawnerScript.make()
		_caravan_spawner.name = "RegionCaravans"
		people_root.add_child(_caravan_spawner)
	var L := 0.0
	for i in range(pts3.size() - 1):
		L += pts3[i].distance_to(pts3[i + 1])
	var rigs: Array = []
	for bi in range(count):
		var spec := {"fauna": fauna_key, "tack": tack, "trailer": "", "trailer_slots": []}
		var rig: Variant = _caravan_spawner.call("spawn_hitched_rig", spec)
		if rig is Dictionary and not (rig as Dictionary).is_empty():
			rigs.append(rig as Dictionary)
			stats["caravan_beasts"] += 1
	if rigs.is_empty():
		return
	var tr := {
		"fauna": fauna_key,
		"rigs": rigs,
		"beasts": [],
		"pts": pts3,
		"len": L,
		"speed": speed_mps,
		"s": maxf(float(count) * spacing, L * 0.35),
		"spacing": spacing,
		"dir": 1.0,
	}
	for bi2 in range(rigs.size()):
		(tr["beasts"] as Array).append({})
	_caravan_trains.append(tr)
	step_caravan_trains(0.0)


static func _polyline_sample_xz(pts: PackedVector3Array, dist_m: float) -> Dictionary:
	var n := pts.size()
	if n == 0:
		return {"pos": Vector2.ZERO, "dir": Vector2(0.0, 1.0)}
	if n == 1:
		return {"pos": Vector2(pts[0].x, pts[0].z), "dir": Vector2(0.0, 1.0)}
	var rem := maxf(0.0, dist_m)
	for i in range(n - 1):
		var a := Vector2(pts[i].x, pts[i].z)
		var b := Vector2(pts[i + 1].x, pts[i + 1].z)
		var seg := a.distance_to(b)
		if rem <= seg or i == n - 2:
			var t := clampf(rem / maxf(seg, 1e-5), 0.0, 1.0)
			var d := (b - a).normalized() if seg > 1e-5 else Vector2(0.0, 1.0)
			return {"pos": a.lerp(b, t), "dir": d}
		rem -= seg
	var p_end := Vector2(pts[n - 1].x, pts[n - 1].z)
	var p_prev := Vector2(pts[n - 2].x, pts[n - 2].z)
	return {"pos": p_end, "dir": (p_end - p_prev).normalized()}


func step_caravan_trains(dt: float) -> void:
	if _caravan_spawner == null or not is_instance_valid(_caravan_spawner):
		return
	for tr_v: Variant in _caravan_trains:
		var tr: Dictionary = tr_v
		var L := float(tr["len"])
		if L < 1.0:
			continue
		var d_s := float(tr["speed"]) * dt * float(tr["dir"])
		var s := float(tr["s"]) + d_s
		var min_s := float((tr["rigs"] as Array).size()) * float(tr["spacing"])
		if s >= L:
			s = L
			tr["dir"] = -1.0
		elif s <= min_s:
			s = min_s
			tr["dir"] = 1.0
		tr["s"] = s
		var rigs: Array = tr["rigs"] as Array
		var beasts: Array = tr.get("beasts", []) as Array
		while beasts.size() < rigs.size():
			beasts.append({})
		var pts: PackedVector3Array = tr["pts"]
		var spacing := float(tr["spacing"])
		var fauna := str(tr.get("fauna", "mule"))
		var blen := KBeast.length_of(fauna)
		var pace := maxf(0.35, float(tr["speed"]))
		var dir_sign := float(tr["dir"])
		for bi in range(rigs.size()):
			var b_s := clampf(s - float(bi) * spacing * dir_sign, 0.0, L)
			var smp := _polyline_sample_xz(pts, b_s)
			var ahd := _polyline_sample_xz(pts, clampf(b_s + KBeast.AHEAD_M * dir_sign, 0.0, L))
			var road_dir: Vector2 = (smp["dir"] as Vector2) * dir_sign
			if road_dir.length_squared() < 1e-6:
				road_dir = Vector2(0.0, 1.0)
			var st: Dictionary = KBeast.on_road(beasts[bi] as Dictionary, smp["pos"], ahd["pos"], road_dir, dt > 0.0, maxf(dt, 0.0), pace,
				{"len": blen, "seed": bi + 1, "keep_right": float(tr.get("keep_right", KBeast.KEEP_RIGHT_M)), "drift": float(tr.get("drift", KBeast.DRIFT_M))})
			var p2: Vector2 = st["pos"]
			var yaw_b := float(st["yaw"])
			var rig: Dictionary = rigs[bi]
			var br: Node3D = rig.get("beast_root") as Node3D
			if br != null and is_instance_valid(br):
				var lie_rot := KBeast.lie(self, p2, yaw_b, blen)
				br.position = Vector3(p2.x, height_at(p2.x, p2.y), p2.y)
				br.rotation = lie_rot
			KBeast.legs(rig, float(st["v"]), dt)


func place_catalog_props(parent: Node3D, records: Array, prop_keys: Array, body: StaticBody3D = null) -> int:
	var loader := KratorVehiclesLoader.new("res://data/vehicles")
	for k_v: Variant in prop_keys:
		loader.only_protos["catalog-props:%s#0" % str(k_v)] = true
	if not loader.ensure_collection("catalog-props"):
		return 0
	var by_key := {}
	for r_v: Variant in records:
		var r: Dictionary = r_v
		if r.has("room"):
			furnish_records.append(r)
		var k := str(r["key"])
		if not by_key.has(k):
			by_key[k] = []
		(by_key[k] as Array).append(Transform3D(Basis(Vector3.UP, float(r.get("ry", 0.0))), Vector3(float(r["x"]), float(r["y"]), float(r["z"]))))
	var placed := 0
	for k: String in by_key.keys():
		var P: Dictionary = loader.get_proto("catalog-props", k, 0)
		if P.is_empty():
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
			mmi.visibility_range_end = 150.0
			parent.add_child(mmi)
			si += 1
		var m: Dictionary = P["meta"]
		var sz := Vector3(maxf(0.3, float(m.get("w", 1.2))), maxf(0.3, float(m.get("h", 1.0))), maxf(0.3, float(m.get("d", 1.2))))
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			add_box_collider(xf.origin + Vector3(0.0, sz.y * 0.5, 0.0), sz, 0.0, body)
		placed += xfs.size()
	return placed


func place_multidir_kit_lots(kit_dirs_by_kit: Dictionary, lots: Array, batch_name: String = "Buildings") -> void:
	# Groups lots by kit_dir so each kitpack directory loads via KratorMultikitCity without copying GLBs
	var by_dir := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var kid := str(L.get("kit", "xanadu"))
		var kdir := str(kit_dirs_by_kit.get(kid, "res://data/erewhon/kits"))
		if not by_dir.has(kdir):
			by_dir[kdir] = []
		(by_dir[kdir] as Array).append(L)

	var idx := 0
	for kdir: String in by_dir.keys():
		var sub_lots: Array = by_dir[kdir]
		var first_kit := str((sub_lots[0] as Dictionary).get("kit", "xanadu"))
		var city := KratorMultikitCity.new(kdir, first_kit)
		var kits_needed := {}
		for L_v: Variant in sub_lots:
			var L: Dictionary = L_v
			var k := str(L["kit"])
			city.only_protos["%s:%s#%d" % [k, str(L["key"]), int(L.get("v", 0))]] = true
			kits_needed[k] = true
		for k: String in kits_needed.keys():
			city.ensure_kit(k)
		var root := city.build_plan({"lots": sub_lots}, {})
		root.name = "%s_%d" % [batch_name, idx]
		town_root.add_child(root)
		idx += 1
		var rep: Dictionary = root.get_meta("report", {})
		var standing := int(rep.get("standing_lots", 0))
		var massing := int(rep.get("massing_lots", 0))
		stats["massing_lots"] += massing
		stats["kit_lots"] += (standing - massing)

	for L_v: Variant in lots:
		var L2: Dictionary = L_v
		if XaShore.is_quay(L2):
			XaShore.add_quay_colliders(L2, static_body)
			continue
		# a hollow kit building (godot/xanadu/xa_rooms.gd: its pack drawn round its interior set item's rooms): its walls,
		# floors and stairs instead of the one footprint box
		var nr := XaRooms.add_colliders(L2, static_body)
		if nr > 0:
			stats["room_colliders"] = int(stats.get("room_colliders", 0)) + nr
			stats["hollow_lots"] = int(stats.get("hollow_lots", 0)) + 1
			continue
		var lw := maxf(1.2, float(L2.get("w", 10.0)) * 0.88)
		var lh := maxf(2.0, float(L2.get("h", 6.0)))
		var ld := maxf(1.2, float(L2.get("d", 10.0)) * 0.88)
		var pos := Vector3(float(L2["x"]), float(L2["y"]) + lh * 0.5, float(L2["z"]))
		add_box_collider(pos, Vector3(lw, lh, ld), float(L2.get("ry", 0.0)))
	furnish_hollow_lots(lots, batch_name)


## the lots' rooms furnished (godot/xanadu/xa_furnish.gd: hollow rooms by kind, non-hollow lots by ROOMS/EXACT),
## drawn from the Xanadu subset pack with their colliders; the plan is the same one a town's sim reads (XaFurnish.plan_lot)
func furnish_hollow_lots(lots: Array, batch_name: String = "Buildings") -> Node3D:
	var recs: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("bridge", false)) or bool(L.get("gate", false)) or bool(L.get("garden", false)):
			continue
		recs.append_array(XaFurnish.plan_lot(L)["records"])
	if recs.is_empty():
		return null
	furnish_records.append_array(recs)
	var fz := XaFurnish.new()
	var root := fz.draw(interiors_root if interiors_root != null else town_root, recs, batch_name + "Furniture")
	stats["room_pieces"] = int(stats.get("room_pieces", 0)) + int(fz.stats.get("pieces", 0))
	return root


func build_seats_for_places(place_map: Dictionary) -> RefCounted:
	if furnish_records.is_empty():
		return null
	var ld: KratorVehiclesLoader = XaFurnish._shared_loader
	if ld == null:
		ld = KratorVehiclesLoader.new("res://data/vehicles")
		for r0_v: Variant in furnish_records:
			ld.only_protos["%s:%s#0" % [XaFurnish.COL, str((r0_v as Dictionary).get("key", ""))]] = true
		if not ld.ensure_collection(XaFurnish.COL):
			return null
	var S := KSeats.new()
	var heights := {}
	var room_place := {}
	for r_v: Variant in furnish_records:
		var r: Dictionary = r_v
		var key := str(r.get("key", ""))
		if KSeats.kind_of(key) == "" or not r.has("room"):
			continue
		var room := str(r["room"])
		if not room_place.has(room):
			var pl := room
			while pl != "" and not place_map.has(pl) and pl.contains("."):
				pl = pl.substr(0, pl.rfind("."))
			room_place[room] = pl if place_map.has(pl) else room
		var target_room := str(room_place[room])
		if not place_map.has(target_room):
			continue
		var P: Dictionary = ld.get_proto(XaFurnish.COL, key, 0)
		if P.is_empty():
			continue
		var m: Dictionary = P["meta"]
		if not heights.has(key):
			var arrs: Array = []
			for s_v: Variant in (P["surfaces"] as Array):
				arrs.append((s_v as Dictionary)["arrays"])
			heights[key] = KSeats.seat_height(arrs) if KSeats.kind_of(key) == "seat" else NAN
		S.add_piece(key, Vector3(float(r["x"]), float(r["y"]), float(r["z"])), float(r.get("ry", 0.0)),
			Vector3(float(m.get("w", 1.0)), float(m.get("h", 1.0)), float(m.get("d", 1.0))), target_room, float(heights[key]))
	S.link()
	return S


func open_town_trade() -> void:
	var s_node: Variant = get("sim")
	if not (s_node is Node) or not (s_node as Node).has_method("shop_record"):
		return
	var sim_n := s_node as Node
	var shop: Dictionary = sim_n.call("shop_record")
	if shop.is_empty():
		return
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			if sim_n != null and is_instance_valid(sim_n):
				sim_n.call("book_player_trade", kind, good, n))
	_trade_win.call("bind", sim_n.get("kmoney"), shop, sim_n.call("get_player_inv"), "player")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))


func build_simple_trees(pts: Array, mat_bark: Material = null, mat_leaf: Material = null) -> void:
	if pts.is_empty():
		return
	var mb: Material = mat_bark
	var ml: Material = mat_leaf
	if mb == null or ml == null:
		var pal := XaPbrMaterials.get_palette()
		if mb == null:
			mb = pal["raw_beam"] as Material
		if ml == null:
			ml = pal["celadon_roof"] as Material

	var trunk := CylinderMesh.new()
	trunk.bottom_radius = 0.24
	trunk.top_radius = 0.14
	trunk.height = 3.6
	trunk.radial_segments = 7
	var crown := SphereMesh.new()
	crown.radius = 2.0
	crown.height = 3.2
	crown.radial_segments = 10
	crown.rings = 6

	var mm_t := MultiMesh.new()
	mm_t.transform_format = MultiMesh.TRANSFORM_3D
	mm_t.mesh = trunk
	mm_t.instance_count = pts.size()
	var mm_c := MultiMesh.new()
	mm_c.transform_format = MultiMesh.TRANSFORM_3D
	mm_c.mesh = crown
	mm_c.instance_count = pts.size()

	for i in range(pts.size()):
		var p: Dictionary = pts[i]
		var pos: Vector3 = p["pos"]
		var sc := float(p.get("scale", 1.0))
		var b := Basis(Vector3.UP, float(p.get("ry", 0.0))).scaled(Vector3(sc, sc, sc))
		mm_t.set_instance_transform(i, Transform3D(b, pos + Vector3(0.0, 1.8 * sc, 0.0)))
		mm_c.set_instance_transform(i, Transform3D(b, pos + Vector3(0.0, 4.1 * sc, 0.0)))

	var mmi_t := MultiMeshInstance3D.new()
	mmi_t.name = "TreeTrunks"
	mmi_t.multimesh = mm_t
	mmi_t.material_override = mb
	flora_root.add_child(mmi_t)
	var mmi_c := MultiMeshInstance3D.new()
	mmi_c.name = "TreeCrowns"
	mmi_c.multimesh = mm_c
	mmi_c.material_override = ml
	flora_root.add_child(mmi_c)
	stats["trees"] = pts.size()


func spawn_xanadu_crowd(items: Array, name_prefix: String = "XA") -> KratorSimCrowd:
	if not enable_crowd or not KratorSimCrowdScript.has_character_pieces():
		return null
	var c := KratorSimCrowdScript.new()
	c.name = name_prefix + "SimCrowd"
	c.mode = "esper"
	c.ground_fn = Callable(self, "height_at")
	c.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	for i in range(items.size()):
		var it: Dictionary = items[i]
		var p0: Vector3 = it.get("home", Vector3.ZERO)
		var p1: Vector3 = it.get("work", p0 + Vector3(14.0, 0.0, 6.0))
		specs.append({
			"id": "%s_%02d" % [name_prefix, i],
			"people": "xanadu",
			"tier": str(it.get("tier", "town")),
			"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": 6200 + i * 37,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(p0, 3.5),
					KratorSimCrowdScript._wp(p1, 3.5),
				],
			},
		})
	c.set("spawn_specs", specs)
	c.set("spawn_batch_per_frame", 4)
	people_root.add_child(c)
	crowd = c
	return c


func step_crowd_safe(dt: float) -> void:
	if crowd != null and is_instance_valid(crowd):
		var h24 := float(sky.hour) if sky != null else 10.5
		crowd.call("step_crowd", dt, h24, 0.0, cam.global_position if cam != null else Vector3.ZERO)


func _setup_player_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_max_angle = deg_to_rad(52.0)
	walker.floor_snap_length = 0.55
	walker.floor_block_on_wall = false
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	walker.add_child(col)
	add_child(walker)

	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 66.0
	cam.near = 0.15
	cam.far = 45000.0
	cam.current = true
	add_child(cam)


func _place_walker(x: float, z: float, y_override: float = INF) -> void:
	var wy := y_override if y_override < 999999.0 else (height_at(x, z) + 0.35)
	walker.global_position = Vector3(x, wy, z)
	walker.velocity = Vector3.ZERO
	_vel_y = 0.0


func _look_from(eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	var d := at - eye
	if d.length() < 1e-3:
		d = Vector3(0.0, 0.0, -1.0)
	yaw = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _setup_standard_hud(pois: Array, cases: Array = [], active_case: String = "") -> void:
	ui = KratorHostUI.new()
	ui.name = "SceneUI"
	add_child(ui)
	ui.btn_ride.visible = false
	if not cases.is_empty():
		ui.set_custom_cases(cases, active_case)
	if not pois.is_empty():
		ui.set_custom_pois(pois)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("walk", false)):
			var wp: Vector3 = pd["walk_pos"]
			walk_mode = true
			var y_ov := wp.y if absf(wp.y) > 0.001 else INF
			_place_walker(wp.x, wp.z, y_ov)
			yaw = deg_to_rad(float(pd.get("yaw_deg", 0.0)))
			pitch = deg_to_rad(float(pd.get("pitch_deg", -3.0)))
		else:
			walk_mode = false
			_look_from(pd["eye"], pd["target"])
	)
	ui.walk_toggled.connect(func(on: bool) -> void:
		walk_mode = on
		if on:
			_drop_walker()
	)
	ui.first_person_toggled.connect(func(on: bool) -> void: first_person = on)
	ui.ground_requested.connect(func() -> void:
		walk_mode = true
		_drop_walker()
	)
	ui.speed_selected.connect(func(m: float) -> void: speed_mult = m)
	ui.layer_toggled.connect(func(lname: String, on: bool) -> void:
		if lname == "flora" and flora_root != null:
			flora_root.visible = on
		elif lname == "buildings":
			if town_root != null:
				town_root.visible = on
			if interiors_root != null:
				interiors_root.visible = on
	)
	ui.gi_toggled.connect(func(on: bool) -> void:
		if sky != null and sky.env != null:
			sky.env.sdfgi_enabled = on
	)
	ui.hour_changed.connect(func(h: float) -> void:
		if sky != null:
			sky.hour = fposmod(h, 24.0)
			sky._update()
	)
	ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv)
	ui.minimap_picked.connect(func(xz: Vector2, shift_p: bool, _rec: Dictionary) -> void: _map_picked(xz, shift_p))
	if ui.minimap != null and _h_grid.size() == grid_n * grid_n and grid_half > 10.0:
		var mm := ui.minimap
		mm.set_frame(-grid_half, grid_half, -grid_half, grid_half)
		mm.build_relief_from_callable(func(x: float, z: float) -> float: return height_at(x, z), _h_water, 84, _h_water > -90000.0)
	ui.set_chrome_visible(not _cli_hide_ui)


## out of the air and on to one's feet, under the camera
func _drop_walker() -> void:
	_place_walker(cam.global_position.x, cam.global_position.z)


## a click on the map in the corner: the camera goes there, with Shift the walker
func _map_picked(xz: Vector2, shift: bool) -> void:
	var gy_m := height_at(xz.x, xz.y)
	if shift:
		walk_mode = true
		_place_walker(xz.x, xz.y)
	else:
		walk_mode = false
		_look_from(Vector3(xz.x - 38.0, gy_m + 34.0, xz.y + 42.0), Vector3(xz.x, gy_m + 2.0, xz.y))


func _apply_cli_view_or_batch(default_walk: Vector2, default_yaw_deg: float = 0.0) -> void:
	var wp := _cli_walk if _cli_walk.x != INF else default_walk
	_place_walker(wp.x, wp.y)
	yaw = _cli_yaw if _cli_yaw != INF else deg_to_rad(default_yaw_deg)
	walk_mode = not (_cli_fly or _cli_has_eye)
	if _cli_has_eye:
		_look_from(_cli_eye, _cli_at)
	if not _batch_jobs.is_empty():
		_batch_i = -1
		_next_batch_job()


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and _drag_btn == 0:
			_drag_btn = mb.button_index
			_drag_moved = 0.0
	elif ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F:
			walk_mode = not walk_mode
		elif k == KEY_H and ui != null:
			ui.set_chrome_visible(not ui.chrome_visible)
		elif k == KEY_T:
			open_town_trade()
		elif k == KEY_BRACKETRIGHT:
			var one_x := KGamePace.game_min_per_s() * 60.0
			clock_rate = one_x if clock_rate <= 0.0 else minf(clock_rate * 4.0, 3840.0)
		elif k == KEY_BRACKETLEFT:
			var one_x2 := KGamePace.game_min_per_s() * 60.0
			clock_rate = 0.0 if clock_rate <= one_x2 + 0.01 else maxf(one_x2, clock_rate / 4.0)


func _input(ev: InputEvent) -> void:
	if _drag_btn == 0:
		return
	if ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		_drag_moved += mm.relative.length()
		yaw -= mm.relative.x * 0.004
		pitch = clampf(pitch - mm.relative.y * 0.004, -1.45, 1.45)
	elif ev is InputEventMouseButton and not (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == _drag_btn:
		_drag_btn = 0


func _physics_step_walker(dt: float) -> void:
	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish := fwd * in_vec.y + rgt * in_vec.x
	var run := 1.85 if Input.is_key_pressed(KEY_SHIFT) else 1.0

	if not walk_mode:
		var fly_spd := 48.0 * speed_mult * run
		var up := (1.0 if Input.is_key_pressed(KEY_E) else 0.0) - (1.0 if Input.is_key_pressed(KEY_Q) else 0.0)
		var look := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		cam.global_position += (look * in_vec.y + rgt * in_vec.x + Vector3.UP * up) * fly_spd * dt
		cam.global_position.y = maxf(cam.global_position.y, height_at(cam.global_position.x, cam.global_position.z) + 0.8)
		return

	var spd := 6.5 * speed_mult * run
	if walker.is_on_floor():
		_vel_y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.2
	else:
		_vel_y = maxf(_vel_y - 20.0 * dt, -42.0)
	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	if walker.global_position.y < height_at(walker.global_position.x, walker.global_position.z) - 6.0:
		_place_walker(walker.global_position.x, walker.global_position.z)
	var head_p := walker.global_position + Vector3(0.0, 1.62, 0.0)
	if first_person:
		cam.global_position = head_p
	else:
		var back_d := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
		cam.global_position = head_p + back_d * 3.8


func _on_batch_hook(_job: Dictionary) -> void:
	pass


func _tick_shots_and_cam(dt: float, title_str: String, extra_hud: String) -> void:
	cam.rotation = Vector3(pitch, yaw, 0.0)
	if clock_rate > 0.0 and sky != null:
		var nh := float(sky.hour) + dt * clock_rate / 3600.0
		if nh >= 24.0:
			sky.day = float(sky.day) + floorf(nh / 24.0)
		sky.hour = fposmod(nh, 24.0)
		sky._update()
	if ui != null and sky != null:
		var gi_now: bool = sky.env.sdfgi_enabled if sky.env != null else false
		ui.sync_standalone_state(title_str, float(sky.hour), clock_rate, gi_now, false)
		ui._syncing = true
		if ui.btn_walk != null:
			ui.btn_walk.button_pressed = walk_mode
			ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
		if ui.btn_fp != null:
			ui.btn_fp.disabled = not walk_mode
			ui.btn_fp.button_pressed = first_person
			ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
		ui._syncing = false
		var p := cam.global_position
		ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, ground_under(p), null, extra_hud)
		if ui.minimap_open and ui.minimap != null:
			var cf := -cam.global_transform.basis.z
			ui.minimap.set_viewer(Vector2(p.x, p.z), Vector2(cf.x, cf.z))
	if _batch_i >= 0 and _batch_i < _batch_jobs.size():
		_batch_wait -= 1
		if _batch_wait <= 0:
			_capture(str((_batch_jobs[_batch_i] as Dictionary).get("out", "user://shot.png")))
			_next_batch_job()
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames == 22:
			_capture(_shot_path)
			get_tree().quit()


func _next_batch_job() -> void:
	_batch_i += 1
	if _batch_i >= _batch_jobs.size():
		get_tree().quit()
		return
	var j: Dictionary = _batch_jobs[_batch_i]
	_on_batch_hook(j)
	if j.has("day") and sky != null:
		sky.day = float(j["day"])
	if j.has("clock_rate"):
		clock_rate = float(j["clock_rate"])
	if j.has("hour") and sky != null:
		sky.hour = float(j["hour"])
		sky._update()
	if ui != null:
		ui.set_chrome_visible(not bool(j.get("hide_ui", true)))
	if j.has("eye"):
		var e: Array = j["eye"]
		var t: Array = j.get("at", [0.0, height_at(0.0, 0.0) + 10.0, 0.0])
		walk_mode = false
		_look_from(Vector3(float(e[0]), float(e[1]), float(e[2])), Vector3(float(t[0]), float(t[1]), float(t[2])))
	elif j.has("walk_pos"):
		var wp: Array = j["walk_pos"]
		walk_mode = true
		var y_ov := float(wp[2]) if wp.size() >= 3 else INF
		_place_walker(float(wp[0]), float(wp[1]), y_ov)
		yaw = deg_to_rad(float(j.get("yaw_deg", 0.0)))
		pitch = deg_to_rad(float(j.get("pitch_deg", -4.0)))
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	_batch_wait = int(j.get("wait", 22))


func _capture(out: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var p := ProjectSettings.globalize_path(out) if (out.begins_with("res://") or out.begins_with("user://")) else out
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	img.save_png(p)
	print("Saved GPU screenshot: ", p)
