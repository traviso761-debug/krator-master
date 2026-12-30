extends "res://xanadu/xa_scene_base.gd"
## THE PLEASURE DOME OF THE BAY — LAKE EREHWON, XANADU (Pass 1)
## Standalone-first Godot 4.7.2 grand architectural monument on Lake Erehwon's Bay Islet
## in Erehwon City's exact relative coordinate frame ((-20, -564), lake surface Y = 0.0 / -520.0 m).
## Built to Citadel/Sanctum masonry standards: white-over-black veined marble (2:1),
## razor-thin spun gold, glazed turquoise 32-gore & crystal skylight dome, outer peristyle,
## receding checkered portal, sweeping stairs, upper feast gallery, twin lakeside pavilions,
## submerged lake-cooled banquet grotto & stacked-slat sea-gate, Sultan's oil-dynamo electric room,
## royal feast servery & servants' spiral stair, and sky-coupled electrified night brilliance!

const Plan := preload("res://bay_dome/bd_plan.gd")
const BdMats := preload("res://bay_dome/bd_mats.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")
const ZIslet := preload("res://bay_dome/bd_z_islet.gd")
const ZGhat := preload("res://bay_dome/bd_z_ghat.gd")
const ZPavilions := preload("res://bay_dome/bd_z_pavilions.gd")
const ZDome := preload("res://bay_dome/bd_z_dome.gd")
const ZUndercroft := preload("res://bay_dome/bd_z_undercroft.gd")
const BdLights := preload("res://bay_dome/bd_lights.gd")

var mats: BdMats = null
var lights: BdLights = null
var build_stats := {}

var _barge: Node3D = null
var _barge_base_y := 0.06
var _flywheels: Array = []
var _door_l: Node3D = null
var _door_r: Node3D = null
var _doors_open := true
var _door_angle := 72.0
var _time_acc := 0.0
var _last_night_w := -1.0


func _ready() -> void:
	enable_crowd = false
	_parse_base_cli()
	_setup_sky_and_roots(Plan.SITE_PX, Plan.PRESSURE, 15.5, 280.0)
	_tune_atmosphere()

	# 1. Preload all genuine library PBR materials & Bay Dome custom shaders on worker threads
	mats = BdMats.new()
	mats.prepare_all()

	# 2. Build sculpted Bay Islet + Lake Erehwon caldera basin physics heightfield + adaptive high-res triplanar PBR terrain mesh!
	build_heightfield_terrain(193, 8.0, Callable(Plan, "islet_height"), "xanadu", Plan.Y_LAKE, {})
	_upgrade_terrain_mesh_and_shader()

	# 3. Build expansive reflective Lake Erehwon water plane with Sierra SSR + shore foam + clear shallows
	var lake_mi := add_water_plane("LakeErehwon", Vector3(0.0, Plan.Y_LAKE, 0.0), Vector2(1800.0, 1800.0), Vector3(0.012, 0.058, 0.088), 0.042)
	var wmat := lake_mi.material_override as ShaderMaterial
	if wmat != null:
		KWaterBake.shore_material(wmat)
		KWaterBake.sierra_material(wmat)
		KWaterBake.clear_material(wmat, 4.2)
		KWaterBake.vary_material(wmat, 0.75)

	# 4. Build all 5 architectural zones on Bd masonry kits -> meshes + volumetric colliders (ZERO trimesh!)
	var k_islet := Bd.new()
	var k_ghat := Bd.new()
	var k_pav := Bd.new()
	var k_dome := Bd.new()
	var k_under := Bd.new()

	var backdrop_root := Node3D.new()
	backdrop_root.name = "DistantErehwonBackdrop"
	world_root.add_child(backdrop_root)

	var anim_root := Node3D.new()
	anim_root.name = "AnimatedProps"
	town_root.add_child(anim_root)

	var islet_info := ZIslet.build(k_islet, backdrop_root, mats)
	_barge = ZGhat.build(k_ghat, anim_root, mats)
	if _barge != null:
		_barge_base_y = _barge.position.y
	ZPavilions.build(k_pav)
	var door_info := ZDome.build(k_dome, anim_root, mats)
	_door_l = door_info.get("door_l") as Node3D
	_door_r = door_info.get("door_r") as Node3D
	var under_info := ZUndercroft.build(k_under, anim_root, mats)
	_flywheels = under_info.get("flywheels", []) as Array

	var total_tris := 0
	var total_meshes := 0
	var total_parts := 0
	var total_cols := 0
	for rec: Array in [["Zone_Islet", k_islet], ["Zone_Ghat", k_ghat], ["Zone_Pavilions", k_pav], ["Zone_Dome", k_dome], ["Zone_Undercroft", k_under]]:
		var zn := Node3D.new()
		zn.name = str(rec[0])
		town_root.add_child(zn)
		var st: Dictionary = (rec[1] as Bd).build(zn, mats, static_body)
		total_tris += int(st.get("tris", 0))
		total_meshes += int(st.get("meshes", 0))
		total_parts += int(st.get("parts", 0))
		total_cols += int(st.get("cols", 0))

	# 5. Sky-coupled Electrified Night Lighting Rig + ReflectionProbes
	lights = BdLights.new()
	var light_info := lights.build(world_root)

	build_stats = {
		"tris": total_tris,
		"meshes": total_meshes,
		"parts": total_parts,
		"cols": total_cols,
		"trees": int(islet_info.get("trees", 0)),
		"boulders": int(islet_info.get("boulders", 0)),
		"total_lights": int(light_info.get("total_lights", 0)),
		"shadow_lights": int(light_info.get("shadow_lights", 0)),
		"missing_textures": mats.missing.size(),
	}

	# 6. Player Walker, Camera, HUD, and Initial Sky-Coupled Night Sync
	_setup_player_and_camera()
	_setup_standard_hud(Plan.hud_pois())
	if ui != null and ui.show_pill != null and (_cli_hide_ui or not _batch_jobs.is_empty() or _shot_path != ""):
		ui.show_pill.visible = false
	_sync_electrification(true)
	_apply_cli_view_or_batch(Vector2(0.0, 69.0), 0.0)
	if walk_mode and _cli_walk.x == INF:
		_place_walker(0.0, 69.0, Plan.Y_GHAT + 0.12)


## Replace coarse 8 m visual heightfield with an adaptive-warped 169x169 mesh (~1.4 m crisp resolution on Bay Islet,
## stretching smoothly to +-960 m across the craggy Lake Erehwon caldera!) shaded by our multi-layer triplanar PBR shader.
func _upgrade_terrain_mesh_and_shader() -> void:
	var tm := terrain_root.get_node_or_null("TerrainMesh") as MeshInstance3D
	if tm == null:
		return
	var n := 169
	var coords := PackedFloat32Array()
	coords.resize(n)
	for i in n:
		var u := lerpf(-1.0, 1.0, float(i) / float(n - 1))
		# Cubic warp packs ~1.4 m vertices densely across Bay Islet (|x| < 75 m) while covering +-960 m caldera!
		coords[i] = 95.0 * u + 865.0 * u * u * u

	var hs := PackedFloat32Array()
	hs.resize(n * n)
	for j in n:
		var z := coords[j]
		for i in n:
			hs[j * n + i] = Plan.islet_height(coords[i], z)

	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var I := PackedInt32Array()
	V.resize(n * n)
	N.resize(n * n)
	for j in n:
		var z := coords[j]
		var jm := maxi(0, j - 1)
		var jp := mini(n - 1, j + 1)
		var dz := maxf(0.25, coords[jp] - coords[jm])
		for i in n:
			var idx := j * n + i
			var x := coords[i]
			var im := maxi(0, i - 1)
			var ip := mini(n - 1, i + 1)
			var dx := maxf(0.25, coords[ip] - coords[im])
			V[idx] = Vector3(x, hs[idx], z)
			var dhx := (hs[j * n + ip] - hs[j * n + im]) / dx
			var dhz := (hs[jp * n + i] - hs[jm * n + i]) / dz
			N[idx] = Vector3(-dhx, 1.0, -dhz).normalized()

	for j in n - 1:
		for i in n - 1:
			var a := j * n + i
			I.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	tm.mesh = am
	tm.material_override = mats.mat("terrain.islet")


func _tune_atmosphere() -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 6.2
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.05
	env.glow_hdr_luminance_cap = 6.5
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.ssao_enabled = true
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.25
	# Strictly zero volumetric_fog_emission_energy (zero washed-out night horizon!)
	env.volumetric_fog_enabled = false
	env.volumetric_fog_emission_energy = 0.0
	if sky.sun != null:
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sky.sun.directional_shadow_max_distance = 280.0
		sky.sun.shadow_bias = 0.03


## Compute sky-coupled night factor in [0..1] directly from KratorSky (0 in bright day, 1 at night).
func get_night_weight() -> float:
	if sky == null:
		return 0.0
	if sky.env != null and sky.env.sky != null and sky.env.sky.sky_material is ShaderMaterial:
		var u_night: Variant = (sky.env.sky.sky_material as ShaderMaterial).get_shader_parameter("uNight")
		if u_night != null:
			return clampf(float(u_night), 0.0, 1.0)
	var h := fposmod(float(sky.hour), 24.0)
	if h >= 20.0 or h <= 4.5:
		return 1.0
	if h > 17.5 and h < 20.0:
		return smoothstep(17.5, 20.0, h)
	if h > 4.5 and h < 7.0:
		return 1.0 - smoothstep(4.5, 7.0, h)
	return 0.0


func _sync_electrification(force := false) -> void:
	var nw := get_night_weight()
	if not force and absf(nw - _last_night_w) < 0.002:
		return
	var big_jump := _last_night_w < 0.0 or absf(nw - _last_night_w) > 0.25
	_last_night_w = nw
	if mats != null:
		mats.set_night(nw)
	if lights != null:
		lights.update_night(nw)
		if big_jump:
			lights.rebake_probes()
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_emission_energy = 0.0
		# Crisp cool sunlit ivory by day; dazzling electrified jewel against dark sapphire Lake Erehwon at night!
		sky.env.glow_intensity = lerpf(0.20, 0.34, nw)
		sky.env.glow_bloom = lerpf(0.02, 0.055, nw)


## Override xa_scene_base._next_batch_job to hide the "UI (H)" pill cleanly (matching esper.gd!)
## and immediately sync electrification + trigger ReflectionProbe refresh on frame 0 of each batch shot!
func _next_batch_job() -> void:
	super()
	if _batch_i >= 0 and _batch_i < _batch_jobs.size():
		var j: Dictionary = _batch_jobs[_batch_i]
		if ui != null and ui.show_pill != null:
			ui.show_pill.visible = not bool(j.get("hide_ui", true))
		_sync_electrification(true)
		if lights != null:
			lights.rebake_probes()


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("doors_open"):
		_doors_open = bool(job["doors_open"])
		_door_angle = 72.0 if _doors_open else 0.0
		_apply_doors()


func _apply_doors() -> void:
	if _door_l != null:
		_door_l.rotation.y = deg_to_rad(-_door_angle)
	if _door_r != null:
		_door_r.rotation.y = deg_to_rad(_door_angle)


func ground_under(p: Vector3) -> float:
	if get_world_3d() != null and get_world_3d().direct_space_state != null:
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0.0, 1.4, 0.0), p - Vector3(0.0, 60.0, 0.0))
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			return (hit["position"] as Vector3).y
	return height_at(p.x, p.z)


func _unhandled_input(ev: InputEvent) -> void:
	super(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_E:
			_doors_open = not _doors_open
		elif k == KEY_N and sky != null:
			sky.hour = 22.4 if get_night_weight() < 0.5 else 15.5
			sky._update()
			_sync_electrification(true)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	# Override base walker water-safety floor so player can walk inside the +1.05 m undercroft without snapping up!
	if walk_mode and walker.global_position.y < -3.0:
		_place_walker(0.0, 69.0, Plan.Y_GHAT + 0.12)


func _process(dt: float) -> void:
	_time_acc += dt
	_sync_electrification(false)
	if lights != null:
		lights.tick_probes()
	# Keep "UI (H)" pill strictly hidden during batch captures when hide_ui is active
	if _batch_i >= 0 and _batch_i < _batch_jobs.size() and ui != null and ui.show_pill != null:
		if bool((_batch_jobs[_batch_i] as Dictionary).get("hide_ui", true)):
			ui.show_pill.visible = false

	# Gentle Lake Erehwon swell bobbing on Sultan's Royal Barge
	if _barge != null:
		_barge.position.y = _barge_base_y + sin(_time_acc * 1.15) * 0.08
		_barge.rotation.z = sin(_time_acc * 0.85) * 0.012
		_barge.rotation.x = cos(_time_acc * 0.72) * 0.008

	# Smooth spinning of the Sultan's Oil-Dynamo brass flywheels (faster at night under full load!)
	var spin_spd := lerpf(1.4, 3.6, maxf(0.0, _last_night_w))
	for fw: Node3D in _flywheels:
		if is_instance_valid(fw):
			fw.rotation.x += dt * spin_spd

	# Smooth swing of Checkered Portal grille doors
	var target_ang := 72.0 if _doors_open else 0.0
	if absf(_door_angle - target_ang) > 0.05:
		_door_angle = move_toward(_door_angle, target_ang, dt * 95.0)
		_apply_doors()

	var hud_extra := "Bay Islet · Tris: %d · Lights: %d (%d shadow) · E: Doors · N: Day/Night" % [
		int(build_stats.get("tris", 0)),
		int(build_stats.get("total_lights", 0)),
		int(build_stats.get("shadow_lights", 0)),
	]
	_tick_shots_and_cam(dt, "THE PLEASURE DOME OF THE BAY · Lake Erehwon", hud_extra)
