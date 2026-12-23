extends "res://xanadu/xa_scene_base.gd"
## Walkable Krator Arcology Menagerie (`res://arcology_menagerie.tscn`).
## Showcase host for all exported `kits/ancients` targets & standalone settlement arcologies
## in `res://data/arcologies/menagerie_manifest.json`:
##   - Direct launch via `--arcology=<id>`, `Engine.get_meta("krator_arcology_id")`,
##     `KratorGalleryNav.pending_entry` (`arcology:<id>`), or `initial_arcology_id`,
##   - Live in-scene switching with `[` / `]` (prev/next), HUD dropdown, or `[Tab]` filterable browser,
##   - Biome-matched procedural terrain heightfield + `HeightMapShape3D` + water shaders (`water_still.gdshader`)
##     + `KBuild.box_bevel` battered ferrocrete/ashlar foundation plinths tailored to 7 `seating_mode`s,
##   - `KratorGltf.build(glb_path, 0.095)` (`9.5 cm` `UV2` metric-Jacobian arris beveling + `packFormat: 2` `oct8` specular AA),
##   - Volumetric `BoxShape3D` / `CylinderShape3D` colliders (`0` `ConcavePolygonShape3D` trimesh, `0` `Label3D`s!),
##   - `[F]` Walk/Fly `CharacterBody3D`, `[1..5]` curated camera presets, and `[T]` Day/Dusk/Night sky-coupled
##     atmosphere (`volumetric_fog_emission_energy == 0.0` + warm dusk/night interior window emission).

const KBuild := preload("res://krator/kbuild.gd")
const SwMaterials := preload("res://skywatch/sw_materials.gd")

const MANIFEST_PATH := "res://data/arcologies/menagerie_manifest.json"
const DATA_ROOT := "res://data/arcologies/"
const TOD_HOURS: Array[float] = [10.4, 18.35, 22.4]
const TOD_NAMES: Array[String] = ["Day", "Dusk", "Night"]

@export var initial_arcology_id: String = "sanctum"

var manifest_doc: Dictionary = {}
var arcology_entries: Array[Dictionary] = []
var arcologies_by_id: Dictionary = {}
var aliases_map: Dictionary = {}
var arcology_order: Array[String] = []

var current_id: String = ""
var current_meta: Dictionary = {}
var current_holder: Node3D = null
var current_plinth: Node3D = null
var current_cameras: Array[Dictionary] = []

var _cli_arcology: String = ""
var _tod_index: int = 0
var _window_shader_mats: Array[ShaderMaterial] = []
var _window_std_mats: Array[BaseMaterial3D] = []
var _window_base_emit: Array[Color] = []
var _arch_beveled_mats: int = 0
var _loaded_mesh_count: int = 0
var _cyl_collider_count: int = 0

# Terrain shaping parameters cached for `_arcology_terrain_h(x, z)`
var _t_mode: String = "mesa_plain"
var _t_ground_y: float = 0.0
var _t_rim_y: float = 40.0
var _t_water_y: float = -20.0
var _t_aabb_min: Vector3 = Vector3(-100.0, 0.0, -100.0)
var _t_aabb_max: Vector3 = Vector3(100.0, 80.0, 100.0)
var _t_span_x: float = 200.0
var _t_span_z: float = 200.0
var _t_span_m: float = 200.0
var _t_height_m: float = 80.0
var _t_flow_axis: String = "z"
var _t_seed_phase: float = 0.0

# Compact HUD overlay & [Tab] browser (CanvasLayer — zero 3D Label3D nodes!)
var hud_layer: CanvasLayer = null
var banner_panel: PanelContainer = null
var banner_title_lbl: Label = null
var banner_sub_lbl: Label = null
var browser_panel: PanelContainer = null
var browser_search: LineEdit = null
var browser_list: ItemList = null
var _browser_filtered_ids: Array[String] = []
var _plinth_mats: Dictionary = {}


func _ready() -> void:
	enable_crowd = false
	_parse_base_cli()
	_parse_menagerie_cli()
	_load_manifest()

	_setup_sky_and_roots(Vector2(760.0, 1480.0), 1.42, 10.4, 2200.0)
	_enforce_zero_night_glow()
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 48000.0

	_build_plinth_materials()
	_build_menagerie_hud()

	var start_id: String = _resolve_requested_arcology()
	if start_id != "":
		load_arcology(start_id)

	var case_items: Array = _build_case_dropdown_items()
	var poi_items: Array = _build_poi_items()
	_setup_standard_hud(poi_items, case_items, current_id)
	if ui != null:
		ui.case_selected.connect(func(picked_id: String) -> void:
			load_arcology(picked_id)
		)
		ui.hour_changed.connect(func(_h: float) -> void:
			_apply_atmosphere_and_night_windows()
		)

	var ws: Vector3 = _current_walk_spawn()
	_apply_cli_view_or_batch(Vector2(ws.x, ws.z), 0.0)
	if not _cli_has_eye and _batch_jobs.is_empty():
		if _cli_fly:
			apply_camera_preset(0)
		elif current_cameras.size() > 0:
			# Default to Hero Overview camera so the megastructure fills the viewport on launch; [F] drops onto walk_spawn
			apply_camera_preset(0)


func _parse_menagerie_cli() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		if a.begins_with("--arcology="):
			var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
			_cli_arcology = v


func _load_manifest() -> void:
	arcology_entries.clear()
	arcologies_by_id.clear()
	aliases_map.clear()
	arcology_order.clear()
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_warning("ArcologyMenagerie: manifest missing at " + MANIFEST_PATH)
		return
	var doc_v: Variant = KData.read_json(MANIFEST_PATH)
	if not (doc_v is Dictionary):
		return
	manifest_doc = doc_v as Dictionary
	var al_v: Variant = manifest_doc.get("aliases", {})
	if al_v is Dictionary:
		var al_d: Dictionary = al_v as Dictionary
		for k_v: Variant in al_d.keys():
			aliases_map[str(k_v)] = str(al_d[k_v])

	var arr_v: Variant = manifest_doc.get("arcologies", [])
	if arr_v is Array:
		var arr: Array = arr_v as Array
		for item_v: Variant in arr:
			if not (item_v is Dictionary):
				continue
			var item: Dictionary = item_v as Dictionary
			var aid: String = str(item.get("id", ""))
			if aid == "":
				continue
			arcology_entries.append(item)
			arcologies_by_id[aid] = item
			arcology_order.append(aid)


func resolve_arcology_id(raw_id: String) -> String:
	var cleaned: String = raw_id.strip_edges()
	if cleaned.begins_with("arcology:"):
		cleaned = cleaned.trim_prefix("arcology:")
	if arcologies_by_id.has(cleaned):
		return cleaned
	if aliases_map.has(cleaned):
		var target: String = str(aliases_map[cleaned])
		if arcologies_by_id.has(target):
			return target
	return ""


func _resolve_requested_arcology() -> String:
	if _cli_arcology != "":
		var r_cli: String = resolve_arcology_id(_cli_arcology)
		if r_cli != "":
			return r_cli
	if Engine.has_meta("krator_arcology_id"):
		var m_v: Variant = Engine.get_meta("krator_arcology_id")
		var r_meta: String = resolve_arcology_id(str(m_v))
		if r_meta != "":
			return r_meta
	var pend: Dictionary = KratorGalleryNav.pending_entry
	if not pend.is_empty():
		var pid: String = str(pend.get("arcology_id", pend.get("id", "")))
		var r_pend: String = resolve_arcology_id(pid)
		if r_pend != "":
			return r_pend
	var r_init: String = resolve_arcology_id(initial_arcology_id)
	if r_init != "":
		return r_init
	if not arcology_order.is_empty():
		return arcology_order[0]
	return ""


func _build_plinth_materials() -> void:
	var pal: Dictionary = XaPbrMaterials.get_palette()
	_plinth_mats["plinth_stone"] = pal.get("ashlar_plinth", StandardMaterial3D.new())
	_plinth_mats["plinth_ferro"] = pal.get("ancient_white", StandardMaterial3D.new())
	_plinth_mats["plinth_trim"] = pal.get("bronze_trim", StandardMaterial3D.new())
	_plinth_mats["plinth_slate"] = pal.get("slate_wall", StandardMaterial3D.new())


func _build_case_dropdown_items() -> Array:
	var out: Array = []
	for e: Dictionary in arcology_entries:
		var aid: String = str(e.get("id", ""))
		var title: String = str(e.get("title", aid))
		var seat: String = str(e.get("seating_mode", "mesa_plain"))
		out.append({
			"label": "%s  [%s]" % [title, seat],
			"path": aid,
		})
	return out


func _build_poi_items() -> Array:
	var out: Array = []
	for i: int in range(current_cameras.size()):
		var c: Dictionary = current_cameras[i]
		out.append({
			"label": "[%d] %s" % [i + 1, str(c.get("label", "View"))],
			"eye": c["eye"],
			"target": c["target"],
			"walk": false,
		})
	var ws: Vector3 = _current_walk_spawn()
	out.append({
		"label": "[Walk] Walkable Arcology Deck / Plaza",
		"walk": true,
		"walk_pos": ws,
		"yaw_deg": 0.0,
	})
	return out


func _current_walk_spawn() -> Vector3:
	var ws_v: Variant = current_meta.get("walk_spawn", [0.0, 2.0, 40.0])
	if ws_v is Array and (ws_v as Array).size() >= 3:
		var wsa: Array = ws_v as Array
		return Vector3(float(wsa[0]), float(wsa[1]), float(wsa[2]))
	return Vector3(0.0, _t_ground_y + 2.0, 40.0)


func _vec3_from_arr(v: Variant, fallback: Vector3) -> Vector3:
	if v is Array and (v as Array).size() >= 3:
		var a: Array = v as Array
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return fallback


func load_arcology(raw_id: String) -> bool:
	var aid: String = resolve_arcology_id(raw_id)
	if aid == "":
		push_warning("ArcologyMenagerie: unknown arcology id '%s'" % raw_id)
		return false

	var entry: Dictionary = arcologies_by_id[aid] as Dictionary
	var meta_path: String = DATA_ROOT + str(entry.get("meta", ""))
	if not FileAccess.file_exists(meta_path):
		push_warning("ArcologyMenagerie: missing meta file " + meta_path)
		return false
	var m_v: Variant = KData.read_json(meta_path)
	if not (m_v is Dictionary):
		return false

	current_id = aid
	current_meta = m_v as Dictionary
	_clear_world_children()
	current_holder = null
	current_plinth = null
	_window_shader_mats.clear()
	_window_std_mats.clear()
	_window_base_emit.clear()
	_arch_beveled_mats = 0
	_loaded_mesh_count = 0
	_cyl_collider_count = 0
	stats["box_colliders"] = 0
	stats["trimesh_colliders"] = 0
	stats["trees"] = 0

	# Cache geometric & seating parameters for procedural terrain heightfield
	_t_mode = str(current_meta.get("seating_mode", "mesa_plain"))
	_t_aabb_min = _vec3_from_arr(current_meta.get("aabb_min"), Vector3(-120.0, 0.0, -120.0))
	_t_aabb_max = _vec3_from_arr(current_meta.get("aabb_max"), Vector3(120.0, 90.0, 120.0))
	_t_span_x = maxf(20.0, float(current_meta.get("span_x", _t_aabb_max.x - _t_aabb_min.x)))
	_t_span_z = maxf(20.0, float(current_meta.get("span_z", _t_aabb_max.z - _t_aabb_min.z)))
	_t_span_m = maxf(20.0, float(current_meta.get("span_m", maxf(_t_span_x, _t_span_z))))
	_t_height_m = maxf(10.0, float(current_meta.get("height_m", _t_aabb_max.y - _t_aabb_min.y)))
	_t_ground_y = float(current_meta.get("ground_y", 0.0))
	_t_rim_y = float(current_meta.get("rim_y", _t_ground_y + _t_height_m * 0.65))
	_t_water_y = float(current_meta.get("water_y", _t_ground_y - 12.0))
	_t_flow_axis = str(current_meta.get("gorge_flow_axis", "z"))
	_t_seed_phase = float(aid.hash() & 0x7FFF) * 0.0137

	# 1. Build biome-matched procedural terrain + HeightMapShape3D + water shaders
	_build_seating_landscape()

	# 2. Build battered beveled ferrocrete/stone seating plinth (`KBuild.box_bevel`, `0` trimesh)
	_build_seating_plinth()

	# 3. Load arcology GLB via `KratorGltf.build(glb_path, 0.095)` (`9.5 cm` UV2 arris beveling + packFormat 2 oct8)
	var glb_path: String = DATA_ROOT + str(current_meta.get("glb", entry.get("glb", "")))
	current_holder = Node3D.new()
	current_holder.name = "Arcology_" + aid
	var built: Node3D = KratorGltf.build(glb_path, 0.095)
	built.name = "Model"
	current_holder.add_child(built)
	town_root.add_child(current_holder)
	_inspect_and_prepare_materials(built)

	# 4. Build volumetric BoxShape3D & CylinderShape3D colliders from `<id>.meta.json` (`0` ConcavePolygonShape3D!)
	_build_volumetric_colliders()

	# 5. Parse curated camera presets
	current_cameras.clear()
	var cams_v: Variant = current_meta.get("cameras", [])
	if cams_v is Array:
		for cv: Variant in (cams_v as Array):
			if cv is Dictionary:
				var cd: Dictionary = cv as Dictionary
				current_cameras.append({
					"label": str(cd.get("label", "View")),
					"eye": _vec3_from_arr(cd.get("eye"), Vector3(220.0, 140.0, 240.0)),
					"target": _vec3_from_arr(cd.get("target"), Vector3(0.0, 30.0, 0.0)),
				})
	if current_cameras.is_empty():
		current_cameras.append({
			"label": "Overview",
			"eye": Vector3(_t_span_m * 0.85, _t_ground_y + _t_height_m * 0.8, _t_span_m * 0.95),
			"target": Vector3(0.0, _t_ground_y + _t_height_m * 0.35, 0.0),
		})

	# Place walker onto the walkable arcology terrace/deck spawn
	var ws: Vector3 = _current_walk_spawn()
	_place_walker(ws.x, ws.z, ws.y)
	if current_cameras.size() > 0 and not walk_mode:
		apply_camera_preset(0)

	_apply_atmosphere_and_night_windows()
	_refresh_hud_after_switch()
	return true


func _build_seating_landscape() -> void:
	var half_extent: float = clampf(_t_span_m * 1.65, 1100.0, 4400.0)
	var g_n: int = 161
	var cell_m: float = (half_extent * 2.0) / float(g_n - 1)

	var layer_set: String = "ehighlands"
	var cfg := {
		"verdure": 0.30,
		"desert_variety": 0.28,
		"slope_soft": 3.4,
		"ground_tint": Vector3(0.76, 0.72, 0.64),
		"wet_color": Vector3(0.08, 0.16, 0.12),
		"wet_mix": 0.50,
	}
	var has_water: bool = false
	var water_lvl: float = -99999.0

	if _t_mode == "canyon_span":
		layer_set = "oidong"
		has_water = true
		water_lvl = _t_water_y
		cfg["verdure"] = 0.36
		cfg["desert_variety"] = 0.24
		cfg["ground_tint"] = Vector3(0.70, 0.63, 0.55)
	elif _t_mode == "cliff_ledge":
		layer_set = "riftrim"
		has_water = (current_id == "ledge")
		water_lvl = _t_water_y if has_water else -99999.0
		cfg["verdure"] = 0.24
		cfg["desert_variety"] = 0.32
		cfg["ground_tint"] = Vector3(0.72, 0.65, 0.56)
	elif _t_mode == "ocean_float":
		layer_set = "batteredisle"
		has_water = true
		water_lvl = _t_water_y
		cfg["verdure"] = 0.52
		cfg["desert_variety"] = 0.14
		cfg["ground_tint"] = Vector3(0.76, 0.80, 0.68)
	elif _t_mode == "crater_wreck":
		layer_set = "catch-bowl"
		has_water = true
		water_lvl = _t_water_y
		cfg["verdure"] = 0.14
		cfg["desert_variety"] = 0.42
		cfg["ground_tint"] = Vector3(0.82, 0.72, 0.56)
	elif _t_mode == "sunken_pit":
		layer_set = "rift-floor"
		cfg["verdure"] = 0.38
		cfg["desert_variety"] = 0.26
		cfg["ground_tint"] = Vector3(0.68, 0.67, 0.56)
	elif _t_mode == "forest_basin":
		layer_set = "xanadu"
		cfg["verdure"] = 0.78
		cfg["desert_variety"] = 0.08
		cfg["ground_tint"] = Vector3(0.78, 0.88, 0.72)

	build_heightfield_terrain(g_n, cell_m, Callable(self, "_arcology_terrain_h"), layer_set, water_lvl, cfg)

	var world_w: float = half_extent * 2.0
	if _t_mode == "canyon_span":
		var river_sz: Vector2 = Vector2(_t_span_x * 0.92, world_w) if _t_flow_axis == "z" else Vector2(world_w, _t_span_z * 0.92)
		add_water_plane("CanyonGorgeRiver", Vector3(0.0, _t_water_y, 0.0), river_sz, Vector3(0.024, 0.095, 0.125), 0.045)
	elif _t_mode == "ocean_float":
		add_water_plane("PelagicSeaWater", Vector3(0.0, _t_water_y, 0.0), Vector2(world_w, world_w), Vector3(0.018, 0.074, 0.118), 0.04)
	elif _t_mode == "crater_wreck":
		add_water_plane("CraterTidalWater", Vector3(0.0, _t_water_y, half_extent * 0.35), Vector2(world_w * 0.85, world_w * 0.65), Vector3(0.025, 0.088, 0.115), 0.05)
	elif _t_mode == "cliff_ledge" and current_id == "ledge":
		add_water_plane("RiftEscarpmentLake", Vector3(0.0, _t_water_y, half_extent * 0.52), Vector2(world_w, world_w * 0.55), Vector3(0.020, 0.076, 0.112), 0.045)

	if _t_mode == "forest_basin":
		var tree_pts: Array = []
		var ring_r0: float = _t_span_m * 0.58
		var ring_r1: float = minf(half_extent * 0.82, _t_span_m * 1.18)
		for i: int in range(110):
			var u0: float = fmod(float(i * 37 + 11) * 0.173, 1.0)
			var u1: float = fmod(float(i * 61 + 23) * 0.291, 1.0)
			var ang: float = u0 * TAU
			var rad: float = lerpf(ring_r0, maxf(ring_r0 + 40.0, ring_r1), u1)
			var tx: float = cos(ang) * rad
			var tz: float = sin(ang) * rad
			tree_pts.append({
				"pos": Vector3(tx, height_at(tx, tz), tz),
				"scale": 1.05 + float(i % 4) * 0.28,
				"ry": ang * 1.7,
			})
		build_simple_trees(tree_pts)

	if sky != null and sky.sun != null:
		sky.sun.directional_shadow_max_distance = clampf(_t_span_m * 1.6, 800.0, 4200.0)


func _noise_ridge(x: float, z: float, freq: float) -> float:
	var p1: float = sin(x * freq + _t_seed_phase) * cos(z * freq * 0.93 - _t_seed_phase * 0.7)
	var p2: float = 0.5 * sin((x * 0.7 + z * 0.7) * freq * 2.13 + _t_seed_phase * 1.3)
	var p3: float = 0.25 * cos((x * 0.85 - z * 0.52) * freq * 4.17)
	return p1 + p2 + p3


func _arcology_terrain_h(x: float, z: float) -> float:
	var cx: float = 0.5 * (_t_aabb_min.x + _t_aabb_max.x)
	var cz: float = 0.5 * (_t_aabb_min.z + _t_aabb_max.z)
	var dx: float = x - cx
	var dz: float = z - cz
	var rad: float = sqrt(dx * dx + dz * dz)
	var macro_n: float = _noise_ridge(x, z, 0.0018)

	if _t_mode == "canyon_span":
		var u: float = dx if _t_flow_axis == "z" else dz
		var v: float = dz if _t_flow_axis == "z" else dx
		var span_across: float = _t_span_x if _t_flow_axis == "z" else _t_span_z
		var span_along: float = _t_span_z if _t_flow_axis == "z" else _t_span_x
		var gorge_hw: float = maxf(48.0, span_across * 0.36)
		var meander: float = sin(v * 0.0021 + _t_seed_phase) * gorge_hw * 0.32 * smoothstep(span_along * 0.45, span_along * 1.15, absf(v))
		var du: float = absf(u - meander)
		var bed_y: float = _t_water_y - 9.0
		var t_wall: float = smoothstep(gorge_hw * 0.34, gorge_hw * 0.96, du)
		# Stratified gorge benches
		var strata: float = t_wall + 0.045 * sin(t_wall * PI * 5.0) * (1.0 - absf(2.0 * t_wall - 1.0))
		var h_gorge: float = lerpf(bed_y, _t_rim_y, clampf(strata, 0.0, 1.0))
		var rim_hills: float = (18.0 * macro_n + 26.0 * smoothstep(gorge_hw * 1.3, gorge_hw * 3.0, du)) * smoothstep(gorge_hw * 1.05, gorge_hw * 1.65, du)
		return h_gorge + rim_hills

	if _t_mode == "cliff_ledge":
		var cliff_top: float = maxf(_t_ground_y + _t_height_m * 0.88, _t_aabb_max.y - 14.0)
		var back_z: float = _t_aabb_min.z + _t_span_z * 0.22 + sin(x * 0.0032 + _t_seed_phase) * 28.0 * smoothstep(_t_span_x * 0.48, _t_span_x * 0.95, absf(dx))
		var front_z: float = _t_aabb_max.z + 24.0
		if z <= back_z:
			var plateau_und: float = 14.0 * macro_n * smoothstep(0.0, 220.0, back_z - z)
			return cliff_top + plateau_und
		if z <= front_z:
			var tc: float = clampf((z - back_z) / maxf(24.0, front_z - back_z), 0.0, 1.0)
			var bench_step: float = pow(1.0 - tc, 1.65)
			return lerpf(_t_ground_y - 0.8, cliff_top, bench_step) + 3.5 * macro_n * tc
		var fore_d: float = z - front_z
		if current_id == "ledge":
			return lerpf(_t_ground_y - 0.8, _t_water_y - 14.0, smoothstep(10.0, 160.0, fore_d))
		return _t_ground_y - 0.8 - smoothstep(0.0, 480.0, fore_d) * 24.0 + 7.5 * macro_n * smoothstep(40.0, 260.0, fore_d)

	if _t_mode == "ocean_float":
		var bed: float = _t_water_y - 24.0 + 3.5 * macro_n
		# Sculpted coastal headland beyond NW horizon so open sea has true land framing
		var head_z: float = -maxf(420.0, _t_span_z * 0.72) + sin(x * 0.0024 + _t_seed_phase) * 85.0
		if z < head_z:
			var hd: float = head_z - z
			return lerpf(bed, _t_water_y + maxf(54.0, _t_height_m * 0.34), smoothstep(0.0, 340.0, hd)) + 11.0 * macro_n * smoothstep(60.0, 300.0, hd)
		return bed

	if _t_mode == "crater_wreck":
		var r_inner: float = _t_span_m * 0.54
		var r_rim: float = _t_span_m * 0.92
		var rim_h: float = 24.0 + 6.5 * macro_n
		# Sea breach opening toward +Z
		var breach: float = smoothstep(0.15, 0.85, dz / maxf(1.0, rad)) if rad > 20.0 else 0.0
		if rad < r_inner:
			return lerpf(_t_ground_y - 1.4, _t_ground_y + 1.5, smoothstep(r_inner * 0.55, r_inner, rad))
		var rim_bell: float = sin(clampf((rad - r_inner) / maxf(30.0, r_rim - r_inner), 0.0, 1.0) * PI)
		var base_dune: float = lerpf(_t_ground_y + 1.0, _t_water_y - 6.5, breach * smoothstep(r_inner, r_rim * 1.4, rad))
		return base_dune + rim_h * rim_bell * (1.0 - 0.82 * breach)

	if _t_mode == "sunken_pit":
		var pit_r: float = _t_span_m * 0.50
		var rim_r: float = _t_span_m * 0.86
		var pit_depth: float = clampf(_t_height_m * 0.22, 22.0, 88.0)
		if rad <= pit_r:
			return _t_ground_y - 0.6
		if rad <= rim_r:
			var tp: float = clampf((rad - pit_r) / maxf(20.0, rim_r - pit_r), 0.0, 1.0)
			# 4 stepped excavation terraces
			var terraced: float = (floor(tp * 4.0) + smoothstep(0.62, 0.98, fmod(tp * 4.0, 1.0))) / 4.0
			return _t_ground_y - 0.6 + pit_depth * terraced
		var out_d: float = rad - rim_r
		return _t_ground_y - 0.6 + pit_depth + 11.0 * macro_n * smoothstep(0.0, 260.0, out_d)

	# Default: `"mesa_plain"` and `"forest_basin"`
	var pad_rx: float = _t_span_x * 0.53 + 18.0
	var pad_rz: float = _t_span_z * 0.53 + 18.0
	var box_d: float = maxf(absf(dx) - pad_rx, absf(dz) - pad_rz)
	if box_d <= 0.0:
		return _t_ground_y - 1.2
	var grade_t: float = smoothstep(0.0, maxf(180.0, _t_span_m * 0.42), box_d)
	var basin_rise: float = (34.0 if _t_mode == "forest_basin" else 18.0) * smoothstep(maxf(140.0, _t_span_m * 0.30), maxf(520.0, _t_span_m * 1.15), box_d)
	var relief: float = (14.0 * macro_n + basin_rise) * grade_t
	return _t_ground_y - 1.2 + relief


func _build_seating_plinth() -> void:
	if _t_mode == "ocean_float":
		return
	var B := KBuild.new()
	var cx: float = 0.5 * (_t_aabb_min.x + _t_aabb_max.x)
	var cz: float = 0.5 * (_t_aabb_min.z + _t_aabb_max.z)

	if _t_mode == "canyon_span":
		# Two beveled canyon-wall abutment piers locking both ends of the bridge/dam into bedrock
		var span_across: float = _t_span_x if _t_flow_axis == "z" else _t_span_z
		var span_along: float = _t_span_z if _t_flow_axis == "z" else _t_span_x
		var ab_h: float = maxf(16.0, _t_rim_y - _t_water_y + 12.0)
		var ab_y: float = _t_water_y - 4.0 + ab_h * 0.5
		var ab_w: float = maxf(24.0, span_across * 0.14)
		var ab_d: float = maxf(28.0, span_along * 0.58)
		for side_i: int in [-1, 1]:
			var s_f: float = float(side_i)
			var off: float = span_across * 0.47 * s_f
			if _t_flow_axis == "z":
				B.box_bevel("plinth_stone", Vector3(cx + off, ab_y, cz), Vector3(ab_w, ab_h, ab_d), 0.35, 0.0, true, true)
			else:
				B.box_bevel("plinth_stone", Vector3(cx, ab_y, cz + off), Vector3(ab_d, ab_h, ab_w), 0.35, 0.0, true, true)
	elif _t_mode == "cliff_ledge":
		var pw: float = maxf(36.0, _t_span_x * 0.86)
		var pd: float = maxf(28.0, _t_span_z * 0.72)
		B.box_bevel("plinth_slate", Vector3(cx, _t_ground_y - 4.0, cz), Vector3(pw + 12.0, 8.0, pd + 12.0), 0.28, 0.0, true, true)
	else:
		# Stepped 3-tier battered beveled ferrocrete & ashlar foundation podium eliminating any perimeter seam
		var w0: float = maxf(32.0, _t_span_x * 0.94)
		var d0: float = maxf(32.0, _t_span_z * 0.94)
		B.box_bevel("plinth_stone", Vector3(cx, _t_ground_y - 6.2, cz), Vector3(w0 + 22.0, 5.6, d0 + 22.0), 0.32, 0.0, true, true)
		B.box_bevel("plinth_ferro", Vector3(cx, _t_ground_y - 2.4, cz), Vector3(w0 + 10.0, 2.4, d0 + 10.0), 0.22, 0.0, true, true)
		B.box_bevel("plinth_trim", Vector3(cx, _t_ground_y - 0.65, cz), Vector3(w0 + 3.0, 1.25, d0 + 3.0), 0.14, 0.0, true, true)

	current_plinth = B.commit(town_root, _plinth_mats, "SeatingPlinth_" + current_id, true, 0.095)
	stats["box_colliders"] = int(stats["box_colliders"]) + int(B.stats.get("shapes", 0))


func _inspect_and_prepare_materials(root_node: Node) -> void:
	var seen_mats := {}
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var mesh: Mesh = null
		if n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
		if mesh != null:
			_loaded_mesh_count += 1
			var cache_uv2 := {}
			var bmesh: Mesh = KratorKmat.bake_crease_uv2_mesh(mesh, cache_uv2)
			if bmesh != mesh:
				if n is MeshInstance3D:
					(n as MeshInstance3D).mesh = bmesh
				elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
					(n as MultiMeshInstance3D).multimesh.mesh = bmesh
				mesh = bmesh
			for s: int in range(mesh.get_surface_count()):
				var m: Material = mesh.surface_get_material(s)
				if m == null:
					continue
				if m is ShaderMaterial:
					var sm: ShaderMaterial = m as ShaderMaterial
					var eb_v: Variant = sm.get_shader_parameter("edge_bevel")
					if (eb_v is float or eb_v is int) and float(eb_v) > 0.001:
						_arch_beveled_mats += 1
					elif (int(mesh.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0 and sm.shader != KratorKmat.LIB_CUTOUT:
						var bev_sm: Material = KratorKmat.beveled(sm, 0.095)
						mesh.surface_set_material(s, bev_sm)
						sm = bev_sm as ShaderMaterial
						_arch_beveled_mats += 1
					if not seen_mats.has(sm):
						seen_mats[sm] = true
						var nm_low: String = (sm.resource_name + " " + mesh.surface_get_name(s)).to_lower()
						if nm_low.contains("glass") or nm_low.contains("win") or nm_low.contains("glow") or nm_low.contains("light") or nm_low.contains("atrium"):
							_window_shader_mats.append(sm)
				elif m is BaseMaterial3D:
					var bm: BaseMaterial3D = m as BaseMaterial3D
					if not seen_mats.has(bm):
						seen_mats[bm] = true
						var bnm: String = (bm.resource_name + " " + mesh.surface_get_name(s)).to_lower()
						var col: Color = bm.albedo_color
						var is_win: bool = bm.emission_enabled or bnm.contains("glass") or bnm.contains("win") or bnm.contains("glow") or bnm.contains("amber") or bnm.contains("cyan") or (bm.roughness < 0.32 and bm.metallic < 0.65)
						if is_win:
							_window_std_mats.append(bm)
							var base_e: Color = bm.emission if (bm.emission_enabled and bm.emission.get_luminance() > 0.02) else Color(0.98, 0.76, 0.42).lerp(col, 0.25)
							_window_base_emit.append(base_e)
		for ch: Node in n.get_children():
			stack.append(ch)


func _build_volumetric_colliders() -> void:
	var cols_v: Variant = current_meta.get("colliders", [])
	if not (cols_v is Array):
		return
	var cols: Array = cols_v as Array
	for cv: Variant in cols:
		if not (cv is Dictionary):
			continue
		var c: Dictionary = cv as Dictionary
		var kind: String = str(c.get("kind", "box"))
		var pos: Vector3 = _vec3_from_arr(c.get("pos"), Vector3.ZERO)
		if kind == "cyl":
			var r: float = maxf(0.5, float(c.get("r", 2.0)))
			var h: float = maxf(0.4, float(c.get("h", 4.0)))
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = r
			cyl.height = h
			cs.shape = cyl
			cs.position = pos
			static_body.add_child(cs)
			_cyl_collider_count += 1
			stats["box_colliders"] = int(stats["box_colliders"]) + 1
		else:
			var sz: Vector3 = _vec3_from_arr(c.get("size"), Vector3(4.0, 2.0, 4.0))
			var ry: float = float(c.get("ry", 0.0))
			add_box_collider(pos, Vector3(maxf(0.5, sz.x), maxf(0.4, sz.y), maxf(0.5, sz.z)), ry)


func _enforce_zero_night_glow() -> void:
	if sky != null and sky.env != null:
		var env: Environment = sky.env
		env.volumetric_fog_emission_energy = 0.0
		env.volumetric_fog_emission = Color(0.0, 0.0, 0.0)


func _apply_atmosphere_and_night_windows() -> void:
	_enforce_zero_night_glow()
	var h24: float = float(sky.hour) if sky != null else 10.4
	var dusk_on: float = smoothstep(16.8, 19.2, h24)
	var dawn_off: float = 1.0 - smoothstep(5.2, 7.3, h24)
	var night_k: float = clampf(maxf(dusk_on, dawn_off if h24 < 9.0 else 0.0), 0.0, 1.0)
	var warm_win := Color(1.0, 0.75, 0.38)

	for i: int in range(_window_std_mats.size()):
		var bm: BaseMaterial3D = _window_std_mats[i]
		if bm == null:
			continue
		var base_c: Color = _window_base_emit[i]
		if night_k > 0.02:
			bm.emission_enabled = true
			bm.emission = base_c.lerp(warm_win, 0.45)
			bm.emission_energy_multiplier = lerpf(0.12, 1.85, night_k)
		else:
			bm.emission_energy_multiplier = 0.0
			bm.emission_enabled = false

	for sm: ShaderMaterial in _window_shader_mats:
		if sm == null:
			continue
		var e_vec: Vector3 = Vector3(warm_win.r, warm_win.g, warm_win.b) * (1.45 * night_k)
		sm.set_shader_parameter("emission", e_vec)


func cycle_arcology(delta: int) -> void:
	if arcology_order.is_empty():
		return
	var idx: int = arcology_order.find(current_id)
	if idx < 0:
		idx = 0
	var next_idx: int = posmod(idx + delta, arcology_order.size())
	load_arcology(arcology_order[next_idx])
	if not walk_mode and current_cameras.size() > 0:
		apply_camera_preset(0)


func apply_camera_preset(preset_idx: int) -> void:
	if current_cameras.is_empty():
		return
	var idx: int = clampi(preset_idx, 0, current_cameras.size() - 1)
	var preset: Dictionary = current_cameras[idx]
	walk_mode = false
	var eye_v: Vector3 = preset["eye"]
	var tgt_v: Vector3 = preset["target"]
	_look_from(eye_v, tgt_v)


func cycle_time_of_day() -> void:
	_tod_index = (_tod_index + 1) % TOD_HOURS.size()
	if sky != null:
		sky.hour = TOD_HOURS[_tod_index]
		sky._update()
	_apply_atmosphere_and_night_windows()


func _build_menagerie_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "MenagerieHUD"
	hud_layer.layer = 11
	add_child(hud_layer)

	banner_panel = PanelContainer.new()
	banner_panel.name = "ArcologyBanner"
	banner_panel.anchor_left = 0.5
	banner_panel.anchor_right = 0.5
	banner_panel.offset_left = -330.0
	banner_panel.offset_right = 330.0
	banner_panel.offset_top = 10.0
	banner_panel.offset_bottom = 68.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.10, 0.08, 0.06, 0.88)
	st.border_color = Color(0.68, 0.52, 0.24, 0.90)
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	banner_panel.add_theme_stylebox_override("panel", st)
	hud_layer.add_child(banner_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	banner_panel.add_child(vb)

	banner_title_lbl = Label.new()
	banner_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_title_lbl.add_theme_font_size_override("font_size", 15)
	banner_title_lbl.add_theme_color_override("font_color", Color(0.97, 0.91, 0.76))
	vb.add_child(banner_title_lbl)

	banner_sub_lbl = Label.new()
	banner_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub_lbl.add_theme_font_size_override("font_size", 11)
	banner_sub_lbl.add_theme_color_override("font_color", Color(0.80, 0.75, 0.64))
	vb.add_child(banner_sub_lbl)

	# Compact [Tab] filterable arcology browser modal
	browser_panel = PanelContainer.new()
	browser_panel.name = "ArcologyBrowserModal"
	browser_panel.visible = false
	browser_panel.anchor_left = 0.5
	browser_panel.anchor_right = 0.5
	browser_panel.anchor_top = 0.5
	browser_panel.anchor_bottom = 0.5
	browser_panel.offset_left = -290.0
	browser_panel.offset_right = 290.0
	browser_panel.offset_top = -230.0
	browser_panel.offset_bottom = 230.0
	banner_panel.visible = not _cli_hide_ui
	browser_panel.add_theme_stylebox_override("panel", st)
	hud_layer.add_child(browser_panel)

	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 6)
	browser_panel.add_child(bvb)

	var hdr := Label.new()
	hdr.text = "ARCOLOGY MENAGERIE SELECTOR  ([Tab] Close · [[] / []] Cycle)"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color(0.96, 0.88, 0.68))
	bvb.add_child(hdr)

	browser_search = LineEdit.new()
	browser_search.placeholder_text = "Filter arcologies by name or seating mode..."
	browser_search.text_changed.connect(func(q: String) -> void:
		_populate_browser_list(q)
	)
	bvb.add_child(browser_search)

	browser_list = ItemList.new()
	browser_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	browser_list.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _browser_filtered_ids.size():
			load_arcology(_browser_filtered_ids[idx])
			if not walk_mode and current_cameras.size() > 0:
				apply_camera_preset(0)
	)
	browser_list.item_activated.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _browser_filtered_ids.size():
			load_arcology(_browser_filtered_ids[idx])
			browser_panel.visible = false
	)
	bvb.add_child(browser_list)
	_populate_browser_list("")


func _populate_browser_list(query: String) -> void:
	if browser_list == null:
		return
	browser_list.clear()
	_browser_filtered_ids.clear()
	var q: String = query.strip_edges().to_lower()
	var sel_idx: int = -1
	for e: Dictionary in arcology_entries:
		var aid: String = str(e.get("id", ""))
		var title: String = str(e.get("title", aid))
		var seat: String = str(e.get("seating_mode", "mesa_plain"))
		var sp: float = float(e.get("span_m", 0.0))
		var hm: float = float(e.get("height_m", 0.0))
		var hay: String = ("%s %s %s" % [aid, title, seat]).to_lower()
		if q != "" and not hay.contains(q):
			continue
		var row_idx: int = _browser_filtered_ids.size()
		_browser_filtered_ids.append(aid)
		browser_list.add_item("%s  ·  %.0f x %.0f m  [%s]" % [title, sp, hm, seat])
		if aid == current_id:
			sel_idx = row_idx
	if sel_idx >= 0:
		browser_list.select(sel_idx)


func _refresh_hud_after_switch() -> void:
	if banner_title_lbl != null:
		var idx: int = arcology_order.find(current_id) + 1
		var total: int = maxi(1, arcology_order.size())
		var title: String = str(current_meta.get("title", current_id))
		banner_title_lbl.text = "[%d/%d]  %s" % [idx, total, title]
	if banner_sub_lbl != null:
		banner_sub_lbl.text = "Span %.0f m · Height %.0f m · Mode: %s · Colliders: %d  |  [ / ] Prev/Next · [Tab] List · [1-5] Views · [F] Walk/Fly · [T] Day/Dusk/Night" % [
			_t_span_m,
			_t_height_m,
			_t_mode,
			int(stats.get("box_colliders", 0)),
		]
	if ui != null:
		ui.set_custom_cases(_build_case_dropdown_items(), current_id)
		ui.set_custom_pois(_build_poi_items())
		if ui.minimap != null and _h_grid.size() == grid_n * grid_n and grid_half > 10.0:
			var mm: KratorMinimap = ui.minimap
			mm.set_frame(-grid_half, grid_half, -grid_half, grid_half)
			mm.build_relief_from_callable(func(x: float, z: float) -> float: return height_at(x, z), _h_water, 84, _h_water > -90000.0)
	if browser_search != null:
		_populate_browser_list(browser_search.text)


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("arcology"):
		load_arcology(str(job["arcology"]))
	if job.has("preset"):
		apply_camera_preset(int(job["preset"]))


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k: Key = (ev as InputEventKey).keycode
		if k == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif k == KEY_BRACKETLEFT:
			cycle_arcology(-1)
		elif k == KEY_BRACKETRIGHT:
			cycle_arcology(1)
		elif k == KEY_TAB:
			if browser_panel != null:
				browser_panel.visible = not browser_panel.visible
				if browser_panel.visible and browser_search != null:
					browser_search.grab_focus()
		elif k == KEY_T:
			cycle_time_of_day()
		elif k == KEY_1:
			apply_camera_preset(0)
		elif k == KEY_2:
			apply_camera_preset(1)
		elif k == KEY_3:
			apply_camera_preset(2)
		elif k == KEY_4:
			apply_camera_preset(3)
		elif k == KEY_5:
			apply_camera_preset(4)
		elif k == KEY_H and banner_panel != null and ui != null:
			banner_panel.visible = ui.chrome_visible


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	if clock_rate > 0.0:
		_apply_atmosphere_and_night_windows()
	var title_s: String = str(current_meta.get("title", "Arcology Menagerie"))
	var extra_s: String = "Arcology: %s (%s) · %.0f m span x %.0f m high · %d volumetric colliders (0 trimesh)" % [
		current_id,
		_t_mode,
		_t_span_m,
		_t_height_m,
		int(stats.get("box_colliders", 0)),
	]
	_tick_shots_and_cam(dt, "ARCOLOGY MENAGERIE · " + title_s, extra_s)
