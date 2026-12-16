extends Node3D
## Parameterized Xanadu Lake Town Host (`res://xanadu_lake_town.tscn`, R1).
## Supports all 20 Erehwon Lake Towns + Grēt-Āil (`great-isle` / Order of the Azure Dream)
## from `res://data/xanadu-lake/towns.json`, selectable via CLI `--town=<key>` or live in-HUD switcher.

const SkyScript := preload("res://krator/sky.gd")
const KGroundLayers := preload("res://krator/kground_layers.gd")
const KratorWatercraftSplineScript := preload("res://krator/watercraft_spline.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const XsLakeFlora := preload("res://xsphere/xs_lake_flora.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")
const XaSceneBase := preload("res://xanadu/xa_scene_base.gd")
const XaLakeHarbour := preload("res://xanadu/xa_lake_harbour.gd")
const XaLakeDecals := preload("res://xanadu/xa_lake_decals.gd")
const KRand := preload("res://tests/rand/krand.gd")
const GROUND_SHADER := preload("res://esper/es_ground.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

const TOWNS_JSON := "res://data/xanadu-lake/towns.json"
const KIT_DIR := "res://data/erewhon/kits"
const EsTown := preload("res://esper/es_town.gd")
const LAKE_KIT_DIR := "res://data/xanadu-lake/kits"
const GRID_CELL := 10.0
const GRID_HALF := 2000.0
const GRID_N := 401
const LAKE_LVL := -520.0

var catalog: Dictionary = {}
var towns_by_key := {}
var town_keys: Array = []
var current_key := "mouth"
var current_town: Dictionary = {}

var sky: Node3D = null
var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var town_root: Node3D = null
var flora_root: Node3D = null
var people_root: Node3D = null

var walker: CharacterBody3D = null
var cam: Camera3D = null
var ui: KratorHostUI = null
var crowd: Node3D = null
var flora: Node3D = null              # xsphere/xs_lake_flora.gd (kept across towns)
var manifest_kits := {}
## the town's KratorMultikitCity (its protos: the lake towns test checks each lot's exact entry, not the #0 fallback)
var town_city: KratorMultikitCity = null
var town_lots: Array = []
var _city_paged := false

var _h_grid := PackedFloat32Array()
var stats := {
	"towns_in_catalog": 0, "lots_placed": 0, "kit_lots": 0, "massing_lots": 0,
	"box_colliders": 0, "trimesh_colliders": 0, "watercraft_count": 0,
	"trees": 0, "azure_cots": 0, "box_npcs_vis": 0,
}

var walk_mode := true
var yaw := 0.0
var pitch := -0.05
var _vel_y := 0.0
var _drag_btn := 0
var _drag_moved := 0.0
var _lmb_down := Vector2(-1, -1)
var clock_rate := 0.0
var enable_crowd := true
var decals_on := false             # --decals: the city decals' trial on the houses (xanadu/xa_lake_decals.gd)
var _decal_root: Node3D = null
var _harbour_recs: Array = []

var _cli_town := ""
var _cli_hour := -1.0
var _cli_eye := Vector3.ZERO
var _cli_at := Vector3.ZERO
var _cli_has_eye := false
var _cli_walk := Vector2(INF, INF)
var _cli_yaw := INF
var _cli_fly := false
var _cli_hide_ui := false
var _shot_path := ""
var _shot_frames := 0
var _batch_jobs: Array = []
var _batch_i := -1
var _batch_wait := 0


func _ready() -> void:
	_parse_cli()
	_load_catalog()
	_setup_sky()
	_setup_roots()
	_setup_walker_and_camera()
	var start_key := _cli_town if (_cli_town != "" and towns_by_key.has(_cli_town)) else ("mouth" if towns_by_key.has("mouth") else (str(town_keys[0]) if not town_keys.is_empty() else ""))
	if start_key != "":
		load_town(start_key)
	_setup_hud()
	_apply_initial_view()


func _parse_cli() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'") if a.contains("=") else ""
		if a.begins_with("--town="):
			_cli_town = v
		elif a.begins_with("--hour="):
			_cli_hour = float(v)
		elif a.begins_with("--eye="):
			var ep := v.split(",")
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap := v.split(",")
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a.begins_with("--walk="):
			var wp := v.split(",")
			if wp.size() >= 2:
				_cli_walk = Vector2(float(wp[0]), float(wp[1]))
		elif a.begins_with("--yaw="):
			_cli_yaw = deg_to_rad(float(v))
		elif a == "--fly":
			_cli_fly = true
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a == "--decals":
			decals_on = true
		elif a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--shot="):
			_shot_path = v
		elif a.begins_with("--shot-batch="):
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(v))
			if doc is Array:
				_batch_jobs = doc as Array


func _load_catalog() -> void:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(TOWNS_JSON))
	if doc is Dictionary:
		catalog = doc as Dictionary
		for t_v: Variant in (catalog.get("towns", []) as Array):
			var t: Dictionary = t_v
			var k := str(t["key"])
			towns_by_key[k] = t
			town_keys.append(k)
	stats["towns_in_catalog"] = town_keys.size()
	var mdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/kits-manifest.json"))
	if mdoc is Dictionary:
		manifest_kits = (mdoc as Dictionary).get("kits", {})


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = Vector2(852.0, 1494.0)
	sky.pressure = 1.48
	sky.cover = 0.20
	sky.hour = _cli_hour if _cli_hour >= 0.0 else 10.2
	sky.day = 30.0
	sky.running = false
	add_child(sky)
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000028
	sky._constants()
	sky._update()
	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.0
		env.glow_enabled = true
		env.glow_intensity = 0.32
		env.glow_bloom = 0.05
		env.glow_hdr_luminance_cap = 5.5
	if sky.sun != null:
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sky.sun.directional_shadow_max_distance = 180.0
		sky.sun.shadow_bias = 0.03


func _setup_roots() -> void:
	world_root = Node3D.new()
	world_root.name = "LakeTownWorld"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "FloraRoot", "TownRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	flora_root = world_root.get_node("FloraRoot")
	town_root = world_root.get_node("TownRoot")
	people_root = world_root.get_node("PeopleRoot")


func _clear_world() -> void:
	crowd = null
	for r: Node3D in [terrain_root, water_root, flora_root, town_root, people_root]:
		if r == null:
			continue
		var ch := r.get_children()
		for c: Node in ch:
			r.remove_child(c)
			c.free()


func load_town(key: String) -> bool:
	if not towns_by_key.has(key):
		return false
	current_key = key
	current_town = towns_by_key[key]
	stats["lots_placed"] = 0
	stats["kit_lots"] = 0
	stats["massing_lots"] = 0
	stats["box_colliders"] = 0
	stats["trimesh_colliders"] = 0
	stats["watercraft_count"] = 0
	stats["trees"] = 0
	stats["azure_cots"] = 0
	stats["box_npcs_vis"] = 0
	stats["street_strips"] = 0

	_clear_world()
	var px_a: Array = current_town.get("px", [852.0, 1494.0])
	if sky != null:
		sky.site_px = Vector2(float(px_a[0]), float(px_a[1]))
		sky._update()

	_build_terrain()
	_build_water()
	_build_town_architecture()
	_build_page_ways()
	_build_harbour()
	_build_flora()
	if bool(current_town.get("is_monastery", false)):
		_build_azure_dream_monastery()
	_build_watercraft()
	_build_crowd()
	if decals_on:
		_decorate.call_deferred(key)
	if walker != null:
		_place_walker(0.0, 14.0)
	if flora != null and cam != null:
		flora.call("_request", Vector2(cam.global_position.x, cam.global_position.z))
	_refresh_ui_pois()
	return true


# ---------------------------------------------------------------------------------------------------------- Terrain
func _hash01(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _profile_y(d: float) -> float:
	var prof: Dictionary = current_town.get("prof", {})
	var ds: Array = prof.get("d", [-600.0, -100.0, 0.0, 40.0, 200.0, 600.0])
	var ys: Array = prof.get("y", [-35.0, -10.0, 0.0, 3.5, 22.0, 85.0])
	if d <= float(ds[0]):
		return LAKE_LVL + float(ys[0])
	for i in range(ds.size() - 1):
		if d <= float(ds[i + 1]):
			var t := clampf((d - float(ds[i])) / maxf(float(ds[i + 1]) - float(ds[i]), 0.01), 0.0, 1.0)
			return LAKE_LVL + lerpf(float(ys[i]), float(ys[i + 1]), t)
	return LAKE_LVL + float(ys[-1])


func _stream_x(z: float) -> float:
	var st: Variant = (current_town.get("layout", {}) as Dictionary).get("stream", null)
	if not (st is Dictionary):
		return 1e9
	var sd: Dictionary = st
	return float(sd.get("x", 320.0)) + float(sd.get("drift", 0.0)) * maxf(0.0, z)


func _compute_height(x: float, z: float) -> float:
	# -Z is Lake Erehwon, 0 is shoreline, +Z is inland terrace slope
	var shore_curve := -0.00012 * minf(x * x, 400.0 * 400.0)
	var d := z - shore_curve
	var h := _profile_y(d)
	if d < -2.0:
		h = minf(h, LAKE_LVL - 2.5 * smoothstep(0.0, -14.0, d) - 18.0 * smoothstep(-14.0, -280.0, d))
	elif d < 22.0:
		# Level lakeside quay / promenade bench
		h = maxf(h, LAKE_LVL + 2.2)

	# Flanks frame a natural amphitheater
	var wing := smoothstep(260.0, 620.0, absf(x)) * smoothstep(20.0, 320.0, d)
	h += wing * 18.0

	# Flanks curve gracefully underwater on flanks beyond 520 m so no sharp square corner sticks into the lake
	var bay_curve := -0.00028 * maxf(0.0, absf(x) - 240.0) * maxf(0.0, absf(x) - 240.0)
	d += bay_curve * 0.3
	if absf(x) > 540.0 and z < 160.0:
		h -= smoothstep(540.0, 980.0, absf(x)) * 24.0

	# For Great Isle monastery, stamp a clean level terrace shelf around (0, 148) for the Hall of Dreaming
	if bool(current_town.get("is_monastery", false)):
		var hall_d := Vector2(x / 24.0, (z - 148.0) / 18.0).length()
		var hall_w := 1.0 - smoothstep(0.75, 1.45, hall_d)
		var hall_y := _profile_y(148.0)
		h = lerpf(h, hall_y, hall_w)

	# Gentle organic undulation outside flat market/road
	var n := (sin(x * 0.019 + float(current_key.length())) * cos(z * 0.023)) * 0.65
	var flat_street := (1.0 - smoothstep(10.0, 35.0, absf(z - 26.0))) * (1.0 - smoothstep(220.0, 380.0, absf(x)))
	return h + n * (1.0 - 0.85 * flat_street)


func height_at(x: float, z: float) -> float:
	if _h_grid.size() != GRID_N * GRID_N:
		return _compute_height(x, z)
	var fx := (x + GRID_HALF) / GRID_CELL
	var fz := (z + GRID_HALF) / GRID_CELL
	var i := clampi(int(floor(fx)), 0, GRID_N - 2)
	var j := clampi(int(floor(fz)), 0, GRID_N - 2)
	var tx := clampf(fx - i, 0.0, 1.0)
	var tz := clampf(fz - j, 0.0, 1.0)
	var a0 := _h_grid[j * GRID_N + i]
	var b0 := _h_grid[j * GRID_N + i + 1]
	var c0 := _h_grid[(j + 1) * GRID_N + i]
	var d0 := _h_grid[(j + 1) * GRID_N + i + 1]
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


## The page's ground (MC3): export_godot_lake_towns.js samples the page's closed-form ground (xlH) on this scene's own grid
## (GRID_N x GRID_N at GRID_CELL m, metres over the lake), so the laid lots stand where the page stands them. False when the
## town has none (Grēt-Āil), and the stand-in profile draws.
func _load_page_ground() -> bool:
	var g: Variant = current_town.get("ground", null)
	if not (g is Dictionary):
		return false
	var gd: Dictionary = g
	if int(gd.get("n", 0)) != GRID_N or absf(float(gd.get("cell", 0.0)) - GRID_CELL) > 0.001 or absf(float(gd.get("half", 0.0)) - GRID_HALF) > 0.001:
		push_warning("xanadu_lake_town: %s's ground grid is not this scene's (%s)" % [current_key, str(gd)])
		return false
	var f := FileAccess.open(str(gd.get("file", "")), FileAccess.READ)
	if f == null:
		return false
	var bytes := f.get_buffer(GRID_N * GRID_N * 4)
	if bytes.size() != GRID_N * GRID_N * 4:
		return false
	var hs := bytes.to_float32_array()
	_h_grid.resize(GRID_N * GRID_N)
	for k in range(hs.size()):
		_h_grid[k] = LAKE_LVL + hs[k]
	stats["page_ground"] = true
	return true


func _build_terrain() -> void:
	stats["page_ground"] = false
	if not _load_page_ground():
		_h_grid.resize(GRID_N * GRID_N)
		for j in range(GRID_N):
			var z := -GRID_HALF + float(j) * GRID_CELL
			for i in range(GRID_N):
				var x := -GRID_HALF + float(i) * GRID_CELL
				_h_grid[j * GRID_N + i] = _compute_height(x, z)

	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	V.resize(GRID_N * GRID_N)
	N.resize(GRID_N * GRID_N)
	C.resize(GRID_N * GRID_N)

	for j in range(GRID_N):
		var z := -GRID_HALF + float(j) * GRID_CELL
		for i in range(GRID_N):
			var idx := j * GRID_N + i
			var x := -GRID_HALF + float(i) * GRID_CELL
			var y := _h_grid[idx]
			V[idx] = Vector3(x, y, z)
			var hl := _h_grid[j * GRID_N + maxi(0, i - 1)]
			var hr := _h_grid[j * GRID_N + mini(GRID_N - 1, i + 1)]
			var hd := _h_grid[maxi(0, j - 1) * GRID_N + i]
			var hu := _h_grid[mini(GRID_N - 1, j + 1) * GRID_N + i]
			N[idx] = Vector3(hl - hr, 2.0 * GRID_CELL, hd - hu).normalized()
			var wet := clampf(1.0 - absf(y - LAKE_LVL) / 7.5, 0.0, 1.0)
			var sand := clampf(1.0 - smoothstep(0.0, 4.0, absf(y - (LAKE_LVL + 1.0))), 0.0, 1.0)
			C[idx] = Color(wet, sand, 0.0, 1.0)

	for j in range(GRID_N - 1):
		for i in range(GRID_N - 1):
			var a := j * GRID_N + i
			I.append_array([a, a + 1, a + GRID_N, a + 1, a + GRID_N + 1, a + GRID_N])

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
	mat.set_shader_parameter("verdure", 0.78)
	mat.set_shader_parameter("desert_variety", 0.10)
	mat.set_shader_parameter("slope_soft", 3.6)
	mat.set_shader_parameter("ground_tint", Vector3(0.84, 0.94, 0.78))
	mat.set_shader_parameter("wet_color", Vector3(0.08, 0.22, 0.06))
	mat.set_shader_parameter("wet_mix", 0.65)
	var xslots: Dictionary = XaSceneBase.load_ground_slot_textures("xanadu")
	for slot: String in ["tex_base", "tex_sand", "tex_rock", "tex_scree"]:
		if xslots.has(slot):
			var ld: Dictionary = xslots[slot] as Dictionary
			if ld.get("albedo") != null:
				mat.set_shader_parameter(slot + "_albedo", ld.get("albedo"))
			if ld.get("nr") != null:
				mat.set_shader_parameter(slot + "_nr", ld.get("nr"))
			mat.set_shader_parameter(slot + "_tile", float(ld.get("tile_m", 2.0)))

	var mi := MeshInstance3D.new()
	mi.name = "LakeTownTerrain"
	mi.mesh = mesh
	mi.material_override = mat
	terrain_root.add_child(mi)

	# Uniform-scaled HeightMapShape3D collider
	var body := StaticBody3D.new()
	body.name = "TerrainBody"
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = GRID_N
	hm.map_depth = GRID_N
	var scaled := PackedFloat32Array()
	scaled.resize(_h_grid.size())
	for k in range(_h_grid.size()):
		scaled[k] = _h_grid[k] / GRID_CELL
	hm.map_data = scaled
	cs.shape = hm
	cs.scale = Vector3(GRID_CELL, GRID_CELL, GRID_CELL)
	body.add_child(cs)
	terrain_root.add_child(body)


func _build_water() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(18000.0, 16000.0)
	pm.subdivide_width = 24
	pm.subdivide_depth = 24
	var wmat := ShaderMaterial.new()
	wmat.shader = STILL_SHADER
	wmat.set_shader_parameter("colour", Vector3(0.022, 0.072, 0.115))
	wmat.set_shader_parameter("roughness", 0.05)
	KWaterBake.shore_material(wmat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	var mi := MeshInstance3D.new()
	mi.name = "LakeErehwon"
	mi.mesh = pm
	mi.material_override = wmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, LAKE_LVL, -7800.0)
	water_root.add_child(mi)


# ---------------------------------------------------------------------------------------------------------- Architecture
func _dims_for(kit: String, key: String) -> Vector3:
	var K: Dictionary = manifest_kits.get(kit, {})
	var p: Dictionary = (K.get("pieces", {}) as Dictionary).get(key, {})
	return Vector3(float(p.get("w", 14.0)), float(p.get("h", 9.0)), float(p.get("d", 14.0)))


func _foot_y(x: float, z: float, ry: float, w: float, d: float) -> float:
	var c := cos(ry)
	var s := sin(ry)
	var lo := height_at(x, z)
	for uv: Vector2 in [Vector2(-0.45, -0.45), Vector2(0.45, -0.45), Vector2(0.45, 0.45), Vector2(-0.45, 0.45)]:
		var u := uv.x * w
		var v := uv.y * d
		lo = minf(lo, height_at(x + u * c + v * s, z - u * s + v * c))
	return lo - 0.05


## The page's lots (MC3): each town's plan as the page lays it (export_godot_lake_towns.js): key (a modular house's menu
## entry <key>~<tag>, kits/xanadu/mod-menu.json) and v, its kit, its turn and its floor over the lake. Empty when the town has
## none (Grēt-Āil keeps the procedural layout below).
func _page_lots() -> Array:
	var out: Array = XsLakeTownBuild.page_lots(current_town)
	stats["page_lots"] = out.size()
	return out


func _plan_town_lots() -> Array:
	var page := _page_lots()
	if not page.is_empty():
		return page
	var lots: Array = []
	var occ: Array = []
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, force := false) -> bool:
		var dm := _dims_for(kit, key)
		var c := absf(cos(ry))
		var s := absf(sin(ry))
		var hw := (dm.x * c + dm.z * s) * 0.5
		var hd := (dm.x * s + dm.z * c) * 0.5
		if not force:
			for o: Array in occ:
				if absf(x - float(o[0])) < hw + float(o[2]) + 2.5 and absf(z - float(o[1])) < hd + float(o[3]) + 2.5:
					return false
		var y := _foot_y(x, z, ry, dm.x, dm.z)
		if key in ["xa_harbour_quay", "xa_quay", "xa_ghat"]:
			y = maxf(height_at(x, z + 4.0) - 0.1, LAKE_LVL + 2.2)
		if not force and y < LAKE_LVL + 0.5:
			return false
		lots.append({
			"id": "%s.lot.%d" % [current_key, lots.size()],
			"kit": kit, "key": key, "v": 0, "x": x, "z": z, "ry": ry, "y": y,
			"w": dm.x, "d": dm.z, "h": dm.y,
		})
		occ.append([x, z, hw, hd])
		return true

	# 1. Landmarks (waterfront quays, ghat, governor, temple, market shops)
	var sx := -90.0
	for l_v: Variant in (current_town.get("landmarks", []) as Array):
		var ld: Dictionary = l_v
		var k := str(ld["key"])
		if k == "xa_timber_yard":
			continue
		var at := str(ld.get("at", "shore"))
		var lx := 0.0
		var lz := 6.0
		var lry := PI
		if k == "xa_harbour_quay" or k == "xa_quay":
			lx = 0.0 if k == "xa_harbour_quay" else -52.0
			lz = -4.0
		elif k == "xa_ghat":
			lx = 48.0
			lz = -4.0
		elif k == "xa_monastery":
			lx = 0.0
			lz = 195.0
			lry = 0.0
		elif k == "xa_bridge":
			var bsx := _stream_x(55.0)
			if bsx > 1e8:
				continue
			lx = bsx
			lz = 55.0
			lry = 0.0
		elif at == "shore":
			lx = sx
			lz = 44.0
			sx += 60.0
			if absf(lx) < 18.0:
				lx = 60.0
		else:
			lx = 75.0 if k == "xa_temple" else -75.0
			lz = 92.0
		var kit := "xanadu-citadel" if k == "xa_timber_yard" else "xanadu"
		add_lot.call(kit, k, lx, lz, lry, k in ["xa_harbour_quay", "xa_quay", "xa_ghat"])

	# 2. Craft works from towns.json
	var wx := -150.0
	for w_v: Variant in (current_town.get("works", []) as Array):
		var wd: Dictionary = w_v
		var wk := str(wd["key"])
		var kit := "xanadu-citadel" if wk == "xa_timber_yard" else "xanadu"
		var cnt := mini(3, maxi(1, int(wd.get("n", 1))))
		var wat := str(wd.get("at", "shore"))
		for _c in range(cnt):
			var wz := 22.0 if wat == "shore" else (115.0 if wat == "slope" else 225.0)
			if not add_lot.call(kit, wk, wx, wz, 0.0, false):
				add_lot.call(kit, wk, -wx, wz + 28.0, 0.0, false)
			wx += 42.0
			if wx > 170.0:
				wx = -165.0

	# 3. Terraced housing scaled to town population
	var pop := int(current_town.get("pop", 1500))
	var house_target := clampi(int(pop / 75), 16, 46)
	var wealth: Array = current_town.get("wealth", [0.6, 0.3, 0.1])
	var w_poor := float(wealth[0])
	var w_mid := w_poor + float(wealth[1])
	var is_ruined := current_town.get("ruins") != null

	var rows: Array = (current_town.get("layout", {}) as Dictionary).get("rows", [26, 92, 158, 224])
	var placed_houses := 0
	for ri in range(rows.size()):
		if placed_houses >= house_target:
			break
		var rz := float(rows[ri])
		if rz < 34.0:
			rz = 48.0
		var rx := -170.0
		while rx <= 170.0 and placed_houses < house_target:
			var roll := _hash01(ri * 31 + placed_houses, int(rx))
			var hk := "xa_mid_a"
			if is_ruined and ri >= 2 and roll < 0.5:
				hk = "xa_ruin_s" if roll < 0.25 else "xa_ruin_m"
			elif roll < w_poor:
				hk = ["xa_poor_a", "xa_poor_b", "xa_poor_c"][placed_houses % 3]
			elif roll < w_mid:
				hk = ["xa_mid_a", "xa_mid_b", "xa_mid_c", "xa_house_turk_a"][placed_houses % 4]
			else:
				hk = ["xa_rich_a", "xa_rich_b", "xa_rich_c"][placed_houses % 3]
			if add_lot.call("xanadu", hk, rx, rz, (placed_houses % 4) * PI * 0.5, false):
				placed_houses += 1
			rx += 34.0
	return lots


func _build_town_architecture() -> void:
	var lots := _plan_town_lots()
	# the lake towns' own pack (the fixed pieces they use, the modular menu with its option entries, the Orders' temples:
	# tools/kit_pack.py --export-glb ... --out godot/data/xanadu-lake/kits, git-ignored) when it is there, else Erewhon's
	var kdir := XsLakeTownBuild.kit_dir()
	stats["kit_dir"] = kdir
	# one city for every page-laid town (the lake pack is 0.5 GB: parsed once, not once a town), its protos every town's lots';
	# a procedural town (Grēt-Āil) takes a city of its own
	var paged := bool(stats.get("page_lots", 0))
	var city: KratorMultikitCity = town_city if (paged and town_city != null and town_city.kit_dir == kdir and _city_paged) else null
	if city == null:
		_city_paged = paged
		var every: Array = lots
		if paged:
			every = []
			for t_v: Variant in towns_by_key.values():
				every.append_array((t_v as Dictionary).get("lots", []) as Array)
		city = XsLakeTownBuild.new_city(kdir, every)
	town_city = city
	town_lots = lots
	# the buildings, their colliders and plinths: the lake towns' one builder (xsphere/xs_lake_town_build.gd), as the open world's
	var st: Dictionary = XsLakeTownBuild.build_buildings(town_root, lots, city, Callable(self, "height_at"))
	for k: String in st.keys():
		stats[k] = st[k]



## the page's ways (settlements/xanadu-lake: the shore road, the side roads up the slope, the lanes along each bench), draped
## on the page's ground in packed earth (xsphere/xs_lake_town_build.gd: EsTown.build_streets on this scene's height_at)
func _build_page_ways() -> void:
	stats["street_strips"] = XsLakeTownBuild.build_ways(town_root, current_town.get("ways", []) as Array, Callable(self, "height_at"))
func _build_azure_dream_monastery() -> void:
	# Grēt-Āil Hall of Dreaming overlooking the south cove: world-PBR plinth + azure colonnade + 16 sleeping cots
	var hx := 0.0
	var hz := 148.0
	var hy := height_at(hx, hz) + 0.42

	var hroot := Node3D.new()
	hroot.name = "AzureDreamHall"
	town_root.add_child(hroot)

	var body := StaticBody3D.new()
	body.name = "HallColliders"
	hroot.add_child(body)

	var mats: Dictionary = XaPbrMaterials.get_palette()
	var w := 26.0
	var d := 18.0
	var h := 5.4
	var res: Dictionary = XaInteriorBuilder.build_hall(hroot, body, {
		"name": "AzureDreamHall",
		"origin": Vector3(hx, hy, hz),
		"w": w, "d": d, "h": h, "plinth_depth": 6.4,
		"cols_x": 6, "cols_z": 4,
		"back_wall": "south", "step_sides": ["north"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"wall_mat": "ganch_plaster", "mural_mat": "dream_mural", "beam_mat": "timber_beam",
		"soffit_mat": "ganch_plaster", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "teal_tile", "carpet_mat": "azure_cloth",
	}, mats)
	stats["box_colliders"] += int(res["box_colliders"])

	# Carved longitudinal cloister spandrel headers bridging ceiling soffit down onto the 2 shutter-cot rows
	var spandrel_top := hy + h + 0.04
	var spandrel_bot := hy + 2.85
	var spandrel_h := spandrel_top - spandrel_bot
	var spandrel_cy := (spandrel_top + spandrel_bot) * 0.5
	for row_idx in range(2):
		var cz_beam := hz - 4.2 + float(row_idx) * 8.4
		var bm := BoxMesh.new()
		bm.size = Vector3(w - 2.4, spandrel_h, 0.52)
		var smi := MeshInstance3D.new()
		smi.name = "CloisterSpandrel_%d" % row_idx
		smi.mesh = bm
		smi.material_override = mats["teal_tile"] as Material
		smi.position = Vector3(hx, spandrel_cy, cz_beam)
		hroot.add_child(smi)

		var fm := BoxMesh.new()
		fm.size = Vector3(w - 2.2, 0.24, 0.64)
		var fmi := MeshInstance3D.new()
		fmi.name = "CloisterSoffitTrim_%d" % row_idx
		fmi.mesh = fm
		fmi.material_override = mats["timber_beam"] as Material
		fmi.position = Vector3(hx, spandrel_bot + 0.10, cz_beam)
		hroot.add_child(fmi)

	# Instance actual azure_dream_shutter_and_cot.glb rows (men's & women's turnings) flush on floor (hy + 0.03)
	var cot_path := "res://data/xanadu/azure_dream_shutter_and_cot.glb"
	if FileAccess.file_exists(cot_path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(cot_path, st) == OK:
			var proto := doc.generate_scene(st)
			if proto != null:
				_strip_trimesh(proto)
				for row in range(2):
					for col in range(8):
						var inst := proto.duplicate() as Node3D
						var cx := hx - 8.4 + float(col) * 2.4
						var cz := hz - 4.2 + float(row) * 8.4
						inst.position = Vector3(cx, hy + 0.03, cz)
						inst.rotation.y = 0.0 if row == 0 else PI
						hroot.add_child(inst)
						_hall_box(body, Vector3(cx, hy + 0.55, cz), Vector3(1.1, 1.0, 2.0))
						stats["azure_cots"] += 1
				proto.free()

	# the dreamers' gear round the cots (XaFurnish's hall program): censer, turning screen, keeper's lamp, tablets,
	# the waking booth; the cots' two rows kept clear
	var xa_furnish: GDScript = load("res://xanadu/xa_furnish.gd")
	var taken: Array = []
	for row in range(2):
		taken.append([hx, hz - 4.2 + float(row) * 8.4, 9.2, 1.1])
	var dp: Dictionary = xa_furnish.call("plan_hall", "dream", {"name": "AzureDreamHall", "origin": Vector3(hx, hy, hz),
		"w": w, "d": d, "h": h, "back_wall": "south"}, taken)
	for r_v: Variant in (dp["records"] as Array):
		(r_v as Dictionary)["y"] = hy + 0.03
	var dfz: RefCounted = xa_furnish.new()
	dfz.call("draw", hroot, dp["records"], "DreamGear", false, 60.0)
	stats["dream_gear"] = int((dfz.get("stats") as Dictionary)["pieces"])

	# Relay Lamp Prayer Wheel on a solid world-PBR stone plinth beside the Dream Road approach
	var pw_x := hx + 16.5
	var pw_z := hz - 12.0
	var pw_y := height_at(pw_x, pw_z) + 0.30
	var ped_m := BoxMesh.new()
	ped_m.size = Vector3(3.2, 2.4, 3.2)
	var ped_mi := MeshInstance3D.new()
	ped_mi.name = "PrayerWheelPlinth"
	ped_mi.mesh = ped_m
	ped_mi.material_override = mats["ashlar_plinth"] as Material
	ped_mi.position = Vector3(pw_x, pw_y - 1.20, pw_z)
	hroot.add_child(ped_mi)
	_hall_box(body, Vector3(pw_x, pw_y - 1.20, pw_z), Vector3(3.2, 2.4, 3.2))

	var pw_path := "res://data/xanadu/theodiga_great_prayer_wheel.glb"
	if FileAccess.file_exists(pw_path):
		var d2 := GLTFDocument.new()
		var s2 := GLTFState.new()
		if d2.append_from_file(pw_path, s2) == OK:
			var pw := d2.generate_scene(s2) as Node3D
			if pw != null:
				_strip_trimesh(pw)
				pw.position = Vector3(pw_x, pw_y, pw_z)
				hroot.add_child(pw)
				_hall_box(body, pw.position + Vector3(0, 1.8, 0), Vector3(2.6, 3.6, 2.6))


func _hall_box(body: StaticBody3D, pos: Vector3, sz: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)
	stats["box_colliders"] += 1


func _strip_trimesh(node: Node) -> void:
	XaInteriorBuilder.sanitize_runtime_gltf(node)


## the Xanadu flora library's plants round the town (xsphere/xs_lake_flora.gd: the Vale's placer and the kit's zones; the
## owner, 2026-12-08: no stand-in plants). One node for the scene (the library read once, on a worker), kept outside FloraRoot
## so a town change does not free it: each town hands it its keep-outs and the lattice is laid again round the eye
func _build_flora() -> void:
	if flora == null:
		flora = XsLakeFlora.new()
		flora.name = "LakeTownFlora"
		world_root.add_child(flora)
		var g: RefCounted = XsLakeFlora.LakeGround.new()
		g.set("host", self)
		g.set("level", LAKE_LVL)
		if not bool(flora.call("setup", self, g, cam)):
			push_warning("xanadu_lake_town: no flora library (godot/data/xanadu-flora)")
	flora.call("settle")
	flora.call("set_town", current_town)


## the plants stand round the eye: the lattice applied and centred within the placer's move of it
func flora_ready() -> bool:
	if flora == null:
		return true
	if int(flora.get("_task")) != -1 or not bool(flora.get("ready_once")):
		return false
	var c: Vector2 = flora.get("_centre")
	return c.distance_to(Vector2(cam.global_position.x, cam.global_position.z)) <= float(XsLakeFlora.MOVE)

## the decals' trial: two physics frames after a town is built (its colliders in the space), rays find its walls
func _decorate(key: String) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if key != current_key or town_root == null:
		return
	_decal_root = Node3D.new()
	_decal_root.name = "Decals"
	town_root.add_child(_decal_root)
	stats["decals"] = XaLakeDecals.decorate(_decal_root, town_lots, get_world_3d().direct_space_state, Callable(self, "height_at"),
		KRand.child(20261215, "decals." + key))
	print("xanadu_lake_town: decals ", stats["decals"])


## the lake vessels' loop (the piers keep clear of it: xanadu/xa_lake_harbour.gd)
func _boat_route() -> Array:
	return [Vector3(-90.0, LAKE_LVL, -38.0), Vector3(0.0, LAKE_LVL, -28.0), Vector3(110.0, LAKE_LVL, -42.0),
		Vector3(160.0, LAKE_LVL, -145.0), Vector3(-140.0, LAKE_LVL, -145.0)]


## the piers (xanadu/xa_lake_harbour.gd, the Egypt City harbour kit in the licensed packs): one out from each waterfront
## quay's lot, onto the lakebed, clear of the vessels' loop; none without the licensed packs
func _build_harbour() -> void:
	var anchors: Array = []
	for L: Dictionary in town_lots:
		if String(L.get("key", "")) in ["xa_harbour_quay", "xa_quay"]:
			anchors.append(L)
	# the quay as drawn: its model's own box (the kit's origin need not be its middle), so the jetty starts at its real face
	var hlots: Array = town_lots.duplicate()
	for qi in anchors.size():
		var Q: Dictionary = anchors[qi]
		var box := _proto_box(Q)
		if box.size == Vector3.ZERO:
			print("xanadu_lake_town: harbour no prototype box for ", Q.get("key"))
			continue
		var Q2 := Q.duplicate()
		var off := Basis(Vector3.UP, float(Q.get("ry", 0.0))) * Vector3(box.get_center().x, 0.0, box.get_center().z)
		Q2["x"] = float(Q["x"]) + off.x
		Q2["z"] = float(Q["z"]) + off.z
		Q2["w"] = box.size.x
		Q2["d"] = box.size.z
		hlots[hlots.find(Q)] = Q2
		anchors[qi] = Q2
		print("xanadu_lake_town: harbour quay drawn at (%.1f, %.1f) %.1f x %.1f (lot (%.1f, %.1f) %.0f x %.0f)" % [Q2["x"], Q2["z"], Q2["w"], Q2["d"],
			Q["x"], Q["z"], Q["w"], Q["d"]])
	var recs := XaLakeHarbour.plan(anchors, hlots, Callable(self, "height_at"), LAKE_LVL, _boat_route())
	var hroot := Node3D.new()
	hroot.name = "Harbour"
	town_root.add_child(hroot)
	_harbour_recs = recs
	for line: String in XaLakeHarbour.why:
		print("xanadu_lake_town: harbour ", line)
	stats["harbour_pieces"] = XaLakeHarbour.build(hroot, recs)
	stats["harbour_anchors"] = anchors.size()
	stats["harbour_audit"] = XaLakeHarbour.audit(recs, Callable(self, "height_at"), LAKE_LVL, _boat_route())
	var xs := {}
	for R: Dictionary in recs:
		xs[snappedf(float(R["x"]), 0.1)] = true
	print("xanadu_lake_town: harbour ", current_key, " pieces ", stats["harbour_pieces"], " piers at x ", xs.keys(), " ", stats["harbour_audit"])


func _build_watercraft() -> void:
	var sp := KratorWatercraftSplineScript.new()
	sp.name = "LakeTownVessels"
	water_root.add_child(sp)
	sp.setup({
		"closed": true,
		"water_y": LAKE_LVL,
		"waypoints": _boat_route(),
		"vessels": [
			{"id": "lt_barge", "hull_id": "jj_trough_lateen_barge_25t", "speed_mps": 3.5, "start_t": 0.1},
			{"id": "lt_launch", "hull_id": "dalab_ledge_sail_barge", "speed_mps": 3.9, "start_t": 0.45},
			{"id": "lt_punt", "hull_id": "jj_kulam_lotus_punt", "speed_mps": 2.6, "start_t": 0.78},
		],
	})
	stats["watercraft_count"] = 3


func _build_crowd() -> void:
	if not enable_crowd or not KratorSimCrowdScript.has_character_pieces():
		return
	crowd = KratorSimCrowdScript.new()
	crowd.name = "LakeTownCrowd"
	crowd.mode = "esper"
	crowd.ground_fn = Callable(self, "height_at")
	crowd.set("cloth_hero_dist", 0.0)
	var is_mon := bool(current_town.get("is_monastery", false))
	var specs: Array[Dictionary] = []
	for i in range(18):
		var tier: String = ("monk_azure" if i < 12 else "lake_boatman") if is_mon else str(["town", "lake_boatman", "guild", "rich"][i % 4])
		# each walks a stretch of one of the town's ways (towns.json, the scene's frame): the shore road, the rows, the stairs
		var ab := _crowd_leg(i)
		var a0: Vector2 = ab[0]
		var a1: Vector2 = ab[1]
		var x0 := a0.x
		var z_base := a0.y
		var y0 := height_at(x0, z_base)
		var y1 := height_at(a1.x, a1.y)
		specs.append({
			"id": "LT_%s_%02d" % [current_key, i],
			"people": "xanadu",
			"tier": tier,
			"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": 5000 + i * 41,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(Vector3(x0, y0, z_base), 4.0),
					KratorSimCrowdScript._wp(Vector3(a1.x, y1, a1.y), 4.0),
				],
			},
		})
	crowd.set("spawn_specs", specs)
	crowd.set("spawn_batch_per_frame", 2)
	people_root.add_child(crowd)


## a figure's two waypoints: 24 m along a way of the town from a point chosen by the figure's index (never off the town's ways)
func _crowd_leg(i: int) -> Array:
	var ways: Array = current_town.get("ways", [])
	if ways.is_empty():
		return [Vector2(-20.0 + 6.0 * float(i % 7), 14.0), Vector2(-2.0 + 6.0 * float(i % 7), 22.0)]
	var w: Dictionary = ways[(i * 7) % ways.size()]
	var pts: Array = w["pts"]
	var k := (i * 13) % maxi(1, pts.size() - 1)
	var a := Vector2(float(pts[k][0]), float(pts[k][1]))
	var b := Vector2(float(pts[mini(k + 1, pts.size() - 1)][0]), float(pts[mini(k + 1, pts.size() - 1)][1]))
	var dir := (b - a).normalized() if a.distance_to(b) > 0.5 else Vector2(1.0, 0.0)
	var p := a.lerp(b, 0.3)
	return [p, p + dir * 24.0]

# ---------------------------------------------------------------------------------------------------------- Walker, Camera & HUD
func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_max_angle = deg_to_rad(54.0)
	walker.floor_snap_length = 0.55
	walker.floor_constant_speed = true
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


func _place_walker(x: float, z: float) -> void:
	walker.global_position = Vector3(x, height_at(x, z) + 0.6, z)
	walker.velocity = Vector3.ZERO
	_vel_y = 0.0


func _look_from(eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	var d := at - eye
	if d.length() < 1e-3:
		d = Vector3(0, 0, -1)
	yaw = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _setup_hud() -> void:
	ui = KratorHostUI.new()
	ui.name = "LakeTownUI"
	add_child(ui)
	ui.btn_ride.visible = false
	var cases: Array = []
	for k: String in town_keys:
		var t: Dictionary = towns_by_key[k]
		cases.append({"label": "%s (%d)" % [str(t["name"]).split(" (")[0], int(t.get("pop", 0))], "path": k})
	ui.set_custom_cases(cases, current_key)
	ui.case_selected.connect(func(new_key: String) -> void: load_town(new_key))
	ui.poi_selected.connect(_on_poi)
	ui.walk_toggled.connect(func(on: bool) -> void:
		walk_mode = on
		if on:
			_place_walker(cam.global_position.x, cam.global_position.z)
	)
	ui.hour_changed.connect(func(h: float) -> void:
		sky.hour = fposmod(h, 24.0)
		sky._update()
	)
	ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv)
	ui.set_chrome_visible(not _cli_hide_ui)
	_refresh_ui_pois()


func _refresh_ui_pois() -> void:
	if ui == null:
		return
	var is_mon := bool(current_town.get("is_monastery", false))
	var pois := [
		{"label": "Waterfront Quay & Harbour (walk)", "walk": true, "walk_pos": Vector3(0.0, 0.0, 12.0), "yaw_deg": 0.0},
		{"label": ("Hall of Dreaming (walk)" if is_mon else "Upper Terrace & Market (walk)"), "walk": true, "walk_pos": Vector3(0.0, 0.0, 128.0 if is_mon else 62.0), "yaw_deg": 180.0},
		{"label": "Town & Lake Overview", "eye": Vector3(135.0, LAKE_LVL + 72.0, -165.0), "target": Vector3(0.0, height_at(0.0, 65.0), 65.0)},
	]
	ui.set_custom_pois(pois)


func _on_poi(pd: Dictionary) -> void:
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd["walk_pos"]
		walk_mode = true
		_place_walker(wp.x, wp.z)
		yaw = deg_to_rad(float(pd.get("yaw_deg", 0.0)))
		pitch = -0.04
	else:
		walk_mode = false
		_look_from(pd["eye"], pd["target"])


func _apply_initial_view() -> void:
	var wp := _cli_walk if _cli_walk.x != INF else Vector2(0.0, 14.0)
	_place_walker(wp.x, wp.y)
	if _cli_yaw != INF:
		yaw = _cli_yaw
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
			_lmb_down = mb.position
	elif ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F:
			walk_mode = not walk_mode
		elif k == KEY_H and ui != null:
			ui.set_chrome_visible(not ui.chrome_visible)
		elif k == KEY_E and walk_mode:
			toggle_nearest_door(4.8)


func toggle_nearest_door(max_dist: float = 4.8) -> Dictionary:
	if town_root == null or not is_instance_valid(town_root):
		return {}
	var b := town_root.get_node_or_null("Buildings") as Node3D
	if b == null or not b.has_meta("door_rig"):
		return {}
	var viewer_pos := (walker.global_position + Vector3(0.0, 1.0, 0.0)) if (walk_mode and walker != null) else cam.global_position
	var ro := cam.global_position if cam != null else viewer_pos
	var rd := (-cam.global_transform.basis.z) if cam != null else Vector3.FORWARD
	var rig: Dictionary = b.get_meta("door_rig")
	var ent := KratorKitDoors.find_nearest(rig, viewer_pos, max_dist, ro, rd)
	if not ent.is_empty():
		ent["pass_open"] = true
		KratorKitDoors.toggle_entry(ent, viewer_pos)
	return ent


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


func _physics_process(dt: float) -> void:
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
		var fly_spd := 36.0 * run
		var up := (1.0 if Input.is_key_pressed(KEY_E) else 0.0) - (1.0 if Input.is_key_pressed(KEY_Q) else 0.0)
		var look := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		cam.global_position += (look * in_vec.y + rgt * in_vec.x + Vector3.UP * up) * fly_spd * dt
		cam.global_position.y = maxf(cam.global_position.y, height_at(cam.global_position.x, cam.global_position.z) + 0.8)
		return

	var spd := 6.0 * run
	if walker.is_on_floor():
		_vel_y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.2
	else:
		_vel_y = maxf(_vel_y - 20.0 * dt, -42.0)
	var horiz := wish * spd * dt
	if walker.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc := walker.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf := walker.global_transform.translated(Vector3(0.0, 0.65, 0.0))
			if not walker.test_move(up_xf, horiz):
				walker.global_position.y += 0.42
	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	if not walker.is_on_floor() and walker.global_position.y < height_at(walker.global_position.x, walker.global_position.z) - 8.5:
		_place_walker(walker.global_position.x, walker.global_position.z)
	cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)


func _process(dt: float) -> void:
	cam.rotation = Vector3(pitch, yaw, 0.0)
	if town_root != null and is_instance_valid(town_root):
		var b_doors := town_root.get_node_or_null("Buildings") as Node3D
		if b_doors != null:
			KratorMultikitCity.update_doors(b_doors, dt)
	if clock_rate > 0.0 and sky != null:
		sky.hour = fposmod(sky.hour + dt * clock_rate / 3600.0, 24.0)
		sky._update()
	if flora != null:
		stats["trees"] = int((flora.get("counts") as Dictionary).get("trees", 0))
	if ui != null:
		var tname := str(current_town.get("name", current_key)).split(" (")[0]
		ui.sync_standalone_state("%s (-520 m, Lake Erehwon)" % tname, float(sky.hour), clock_rate, false, false)
		var p := cam.global_position
		var extra := "%s · pop %d · %d kit buildings\n%d watercraft · %d trees" % [
			tname, int(current_town.get("pop", 0)), int(stats["kit_lots"]),
			int(stats["watercraft_count"]), int(stats["trees"])]
		ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, height_at(p.x, p.z), null, extra)
	if _batch_i >= 0 and _batch_i < _batch_jobs.size():
		# a shot waits for the plants round its eye (the lattice is laid on a worker)
		if _batch_wait > 1 or flora_ready():
			_batch_wait -= 1
		if _batch_wait <= 0:
			_capture(str((_batch_jobs[_batch_i] as Dictionary).get("out", "user://lake_shot.png")))
			_next_batch_job()
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames == 20:
			_capture(_shot_path)
			get_tree().quit()


func _next_batch_job() -> void:
	_batch_i += 1
	if _batch_i >= _batch_jobs.size():
		get_tree().quit()
		return
	var j: Dictionary = _batch_jobs[_batch_i]
	if j.has("town"):
		load_town(str(j["town"]))
	if j.has("hour"):
		sky.hour = float(j["hour"])
		sky._update()
	if ui != null:
		ui.set_chrome_visible(not bool(j.get("hide_ui", true)))
	if j.has("eye"):
		var e: Array = j["eye"]
		var t: Array = j.get("at", [0.0, LAKE_LVL + 6.0, 40.0])
		walk_mode = false
		_look_from(Vector3(float(e[0]), float(e[1]), float(e[2])), Vector3(float(t[0]), float(t[1]), float(t[2])))
	elif j.has("walk_pos"):
		var wp: Array = j["walk_pos"]
		walk_mode = true
		_place_walker(float(wp[0]), float(wp[1]))
		yaw = deg_to_rad(float(j.get("yaw_deg", 0.0)))
		pitch = deg_to_rad(float(j.get("pitch_deg", -4.0)))
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	# "frame_pier": n, the camera on the town's n-th pier ("off": [across, up, along] the pier from its middle, at the deck);
	# "frame_house": n, on the n-th house from the town's middle, from its door side ("dist" m off)
	if j.has("frame_pier"):
		var c := _pier_centre(int(j["frame_pier"]))
		if c != Vector3.INF:
			var off: Array = j.get("off", [12.0, 5.0, -16.0])
			walk_mode = false
			var pd := _pier_dir(int(j["frame_pier"]))
			var pt := Vector3(-pd.z, 0.0, pd.x)
			_look_from(c + pt * float(off[0]) + Vector3.UP * float(off[1]) + pd * float(off[2]), c + Vector3(0.0, 1.0, 0.0))
	# "frame_decal": n, on the n-th wall decal the decals trial placed ("dist" m out from the wall)
	if j.has("frame_decal") and int(j["frame_decal"]) < XaLakeDecals.placed.size():
		var D: Dictionary = XaLakeDecals.placed[int(j["frame_decal"])]
		var dn: Vector3 = D["n"]
		var da: Vector3 = D["at"]
		var de := da + dn * float(j.get("dist", 4.5)) + dn.cross(Vector3.UP) * 1.2
		de.y = maxf(da.y + 0.4, height_at(de.x, de.z) + 1.6)
		walk_mode = false
		_look_from(de, da)
		print("frame_decal ", int(j["frame_decal"]), " ", D["name"], " at ", da)
	if j.has("frame_house"):
		var hs: Array = town_lots.filter(func(L: Dictionary) -> bool: return String(L.get("key", "")).begins_with("xa_atl"))
		hs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return Vector2(float(a["x"]), float(a["z"])).length() < Vector2(float(b["x"]), float(b["z"])).length())
		var k := int(j["frame_house"])
		if k < hs.size():
			var L: Dictionary = hs[k]
			var ry := float(L.get("ry", 0.0)) + PI
			var out := Vector3(sin(ry), 0.0, cos(ry))
			var lc := Vector3(float(L["x"]), 0.0, float(L["z"]))
			var e := lc + out * (maxf(float(L["w"]), float(L["d"])) * 0.5 + float(j.get("dist", 9.0)))
			e.y = height_at(e.x, e.z) + 1.8
			walk_mode = false
			_look_from(e, Vector3(lc.x, height_at(lc.x, lc.z) + 2.4, lc.z))
	_batch_wait = int(j.get("wait", 18))


## a lot's kit model's own box, in the lot's frame (ZERO when the town's city has no such prototype)
func _proto_box(L: Dictionary) -> AABB:
	if town_city == null:
		return AABB()
	var parsed := KratorKits.parse_key(String(L.get("key", "")), String(L.get("kit", "xanadu")))
	var P: Dictionary = town_city.protos.get(str(parsed["qkey"]) + "#" + str(int(L.get("v", 0))), town_city.protos.get(str(parsed["qkey"]) + "#0", {}))
	var box := AABB()
	var first := true
	for s: Dictionary in P.get("surfaces", []):
		var sb := AABB()
		var m: Mesh = s.get("mesh")
		if m != null:
			sb = m.get_aabb()
		elif s.get("arrays") is Array and (s["arrays"] as Array)[Mesh.ARRAY_VERTEX] is PackedVector3Array:
			var vs: PackedVector3Array = (s["arrays"] as Array)[Mesh.ARRAY_VERTEX]
			if vs.is_empty():
				continue
			sb = AABB(vs[0], Vector3.ZERO)
			for v: Vector3 in vs:
				sb = sb.expand(v)
		else:
			continue
		box = sb if first else box.merge(sb)
		first = false
	return box


func _pier_dir(n: int) -> Vector3:
	for R: Dictionary in _harbour_recs:
		if int(R["pier"]) == n:
			return Vector3(float(R["dx"]), 0.0, float(R["dz"]))
	return Vector3(0, 0, -1)


func _pier_centre(n: int) -> Vector3:
	var s := Vector3.ZERO
	var c := 0
	for R: Dictionary in _harbour_recs:
		if int(R["pier"]) == n and String(R["role"]) == "course":
			s += Vector3(float(R["x"]), LAKE_LVL + XaLakeHarbour.DECK, float(R["z"]))
			c += 1
	return s / float(c) if c > 0 else Vector3.INF


func _capture(out: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var p := ProjectSettings.globalize_path(out) if (out.begins_with("res://") or out.begins_with("user://")) else out
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	img.save_png(p)
	print("Saved LakeTown GPU screenshot: ", p)
