# THE CATCH-BOWL REGION, GODOT-NATIVE HOST (`godot/krator/catch_bowl.gd`)
#
#   godot --path godot catch_bowl.tscn
#   godot --path godot catch_bowl.tscn -- --at=jabal --weather=dust --step=2
#
# Scale-model regional host (1,284 x 1,058 km, 642 x 529 samples at 2 km/px, heights -2,595..15,527 m) upgraded with:
#   - Full KratorHostUI matching Oidong's Host (categorized Biome / Landform / Settlement / Structure POIs, Walk & Free-Fly,
#     1st/3rd person, Ride Route autopilot, 3D Cursor Pin, Hover/Click Inspector, 3D Polygon/Distance Measure, Layer toggles,
#     7 regional Weather modes, live KratorSky Day/Night clock, Coordinates/Hazard Telemetry, and interactive Minimap);
#   - Smooth B-spline terrain normal & climate/water rasters (zero 2 km / 130 m square or linear artifacts);
#   - Contoured & depth-faded Great Bowl Salt Lake & Highland Cirque Tarns (zero z-fighting);
#   - Mantis's Socotran monsoon forest & golden savanna woodland along the wet southern Bowl shore.
extends Node3D

const DATA := "res://data/catch-bowl/"
const VSCALE := 1.0
const WALK_H := 1.8

const KratorSky := preload("res://krator/sky.gd")
const KratorCatchBowlCoast := preload("res://krator/catch_bowl_coast.gd")
const KratorCatchBowlGrass := preload("res://krator/catch_bowl_grass.gd")
const WATER_SHADER := preload("res://shaders/catch_bowl_water.gdshader")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const BandsScript := preload("res://krator/catch_bowl_bands.gd")   # the Dasri bands on the move (openworld/catch-bowl/PLAN-BANDS.md)
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")

const LOAD_STEPS := [
	["maps", "Reading Catch, Bowl and Stalker Range elevation & climate maps", 1.2],
	["terrain", "Raising the regional terrain, salt lake and cirque tarns", 2.0],
	["routes", "Laying the atmosphere, caravan highways and tube network", 0.8],
	["world", "Placing flora, landforms, arcologies and Dasri bands", 2.8],
	["ui", "Opening the host controls and first view", 0.6],
	["warm", "Warming the shaders", 0.8],
]

var meta := {}
var sky_node: Node3D
var fx: KratorAtmosFx
var grit: KratorGritFx
var shimmer: KratorShimmerFx
var coast: RefCounted
var rocks: KratorCatchBowlRocks
var flora: KratorCatchBowlFlora
var grass: Node3D
var landforms: KratorCatchBowlLandforms
var arcologies: KratorCatchBowlArcologies
var bands: Node3D = null
var network: KratorCatchBowlNetwork
var cam: Camera3D
var env: WorldEnvironment
var sun: DirectionalLight3D
var terrain: MeshInstance3D
var terrain_mat: ShaderMaterial
var water: MeshInstance3D
var water_mat: ShaderMaterial
var layer_albedo_arr: Texture2DArray
var layer_nr_arr: Texture2DArray
var cb_norm_tex: ImageTexture
var cb_climate_tex: ImageTexture
var cb_height_tex: ImageTexture
var cb_coast_tex: ImageTexture
var cb_biome_tex: ImageTexture

var _heights := PackedFloat32Array()
var _wlevels := PackedFloat32Array()
var _wmask_smooth := PackedFloat32Array()
var _rain_mm := PackedFloat32Array()
var _temp_c := PackedFloat32Array()
var _geol_idx := PackedByteArray()
var _nx := 0
var _nz := 0
var _m := 2000.0
var _lo := 0.0
var _hi := 1.0

var ui: KratorHostUI
var _pins: Node3D
var _weather_btns := {}
var _btn_routes: Button
var _btn_bores: Button
var _btn_outlaws: Button
var _btn_shimmer: Button

# Host navigation, walk/fly, tools & clock state
var walk_mode := false
var first_person := false
var walker_pos := Vector3.ZERO
var hazard_world: KHazardWorld = null     # the bowl's hazards, live for the walker (krator/hazard/khazard_world.gd)
var _walker_holder: Node3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var chase_dist := 9.0
var speed_mul := 1.0
var driving := false
var _ride_pts: Array[Vector3] = []
var _ride_i := 0
var minute := 15.6 * 60.0
var clock_rate := 0.0
var _saved_rate := 1.0              # (the clock's 1x; it was 60: a 24-minute day)
var _gi_on := false
var _flora_vis := true
var _builds_vis := true

# 3D Overlays: Cursor Pin + Polygon/Distance tool
var _overlays: Node3D
var _pin_node: Node3D
var _has_pin := false
var _pin_pos := Vector3.ZERO
var _poly_mi: MeshInstance3D
var _poly_imm: ImmediateMesh
var _poly_pts: Array[Vector3] = []
var _inspect_locked := false
var _last_mouse := Vector2(-1.0, -1.0)
var _drag_btn := 0
var _drag_moved := 0.0
var _map_tt := 0.0

var _shot := ""
var _shot_frames := 0
var _shot_batch: Array[Dictionary] = []
var _shot_batch_idx := 0
var loading := false
signal loaded()


func _ready() -> void:
	var f := FileAccess.open(DATA + "meta.json", FileAccess.READ)
	if f == null:
		push_error("catch_bowl: no " + DATA + "meta.json -- run python3 openworld/catch-bowl/tools/export_godot.py")
		return
	meta = JSON.parse_string(f.get_as_text())
	f.close()
	_m = float(meta.get("m_per_sample", 2000.0))
	_lo = float(meta["height"]["lo"])
	_hi = float(meta["height"]["hi"])
	minute = float(_arg("hour", "15.6")) * 60.0
	_shot = _arg("shot", "")
	var batch_cli := _arg("shot_batch", "")
	if batch_cli != "":
		_parse_shot_batch(batch_cli)
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot != "" or not _shot_batch.is_empty():
		return false
	if OS.get_cmdline_user_args().has("--no-load-screen"):
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_step(id: String) -> void:
	match id:
		"maps":
			_load_heights_and_maps()
			_build_sky()
		"terrain":
			_build_terrain()
			_build_water()
			_build_pins()
		"routes":
			fx = KratorAtmosFx.new()
			fx.name = "AtmosFx"
			fx.region_id = "catchbowl"
			add_child(fx)
			if _arg("nofog", "") != "":
				fx.fog_scale = 0.0
			fx.bind(env, sun, sky_node, self)
			_place_camera(_arg("at", "jabal"))
			_build_overlays()
			_walker_holder = Node3D.new()
			_walker_holder.name = "CatchBowlWalker"
			add_child(_walker_holder)
			avatar_rig = PlayerAvatar.attach_to_walker(_walker_holder, 0.0, null)
			shimmer = KratorShimmerFx.new()
			add_child(shimmer)
			shimmer.bind(cam, fx, sun, self)
			if cb_climate_tex != null:
				shimmer.set_climate_mask(cb_climate_tex, Vector4(0.0, 0.0, float(_nx - 1) * _m, float(_nz - 1) * _m), Vector2(float(_nx), float(_nz)))
			if _arg("noshimmer", "") != "":
				shimmer.enabled = false
			network = KratorCatchBowlNetwork.new()
			network.name = "Network"
			add_child(network)
			network.bind(self, cam, fx)
			grit = KratorGritFx.new()
			grit.name = "Grit"
			add_child(grit)
			grit.bind(cam, fx, self)
		"world":
			if _arg("plain", "") == "":
				rocks = KratorCatchBowlRocks.new()
				rocks.name = "Rocks"
				add_child(rocks)
				rocks.bind(self, cam)
				if layer_albedo_arr != null and layer_nr_arr != null:
					rocks.bind_layers(layer_albedo_arr, layer_nr_arr)
				flora = KratorCatchBowlFlora.new()
				flora.name = "Flora"
				add_child(flora)
				flora.bind(self, cam)
				grass = KratorCatchBowlGrass.new()
				grass.name = "Grass"
				add_child(grass)
				grass.call("bind", self, cam, coast, flora._springs, flora._thermal_sites)
				landforms = KratorCatchBowlLandforms.new()
				landforms.name = "Landforms"
				add_child(landforms)
				landforms.bind(self, cam)
				if layer_albedo_arr != null and layer_nr_arr != null:
					landforms.bind_layers(layer_albedo_arr, layer_nr_arr)
				landforms._rebuild(cam.global_position)
				landforms._rebuild_gills_pipes(cam.global_position)
				rocks._rebuild(cam.global_position)
				arcologies = KratorCatchBowlArcologies.new()
				arcologies.name = "Arcologies"
				add_child(arcologies)
				arcologies.bind(self, cam)
				if _arg("nobands", "") == "":
					bands = BandsScript.new()
					bands.name = "Bands"
					add_child(bands)
					bands.call("bind", self, cam)
		"ui":
			var w := _arg("weather", "")
			if w != "":
				fx.set_kind(w)
			if not _shot_batch.is_empty():
				_shot_batch_idx = 0
				_apply_batch_item(_shot_batch[0])
			_build_ui()
			_apply_pending_gallery_bookmark()
			_update_sky_clock(0.0)
			print("catch-bowl: %d x %d samples at %.0f m (%s km), heights %.0f..%.0f m, %d sites, %d weather kinds, %d routes"
				% [_nx, _nz, _m, str(meta.get("km", [])), _lo, _hi, (meta.get("sites", []) as Array).size(),
				   (meta.get("weather", []) as Array).size(), (meta.get("routes", []) as Array).size()])


func _load_staged() -> void:
	loading = true
	var t_all := Time.get_ticks_msec()
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "The Catch, the Bowl & Stalker Range"
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	var warm_on := not OS.get_cmdline_user_args().has("--no-warmup")
	for i in LOAD_STEPS.size():
		var sid := str((LOAD_STEPS[i] as Array)[0])
		if sid == "warm" and not warm_on:
			ls.begin(i)
			ls.done(i, 0)
			continue
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0 := Time.get_ticks_msec()
		if sid == "warm":
			var wu: Node = KWarmup.warm(self, self, {"screen": ls, "step": i})
			await wu.finished
		else:
			_load_step(sid)
		ls.done(i, Time.get_ticks_msec() - t0)
	print("[catch_bowl load] %d ms" % (Time.get_ticks_msec() - t_all))
	await get_tree().process_frame
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	var load_shot := _arg("load-shot", "")
	if load_shot != "" or OS.get_cmdline_user_args().has("--quit-after-load"):
		if load_shot != "":
			for q in 16:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(load_shot + ".first.png")
		get_tree().quit(0)


func _apply_pending_gallery_bookmark() -> void:
	var pend: Dictionary = KratorGalleryNav.pending_entry
	if pend.is_empty():
		return
	var want_site_id := String(pend.get("site_id", "")).strip_edges()
	var want_site_nm := String(pend.get("site_name", "")).strip_edges()
	if want_site_id == "" and want_site_nm == "":
		return
	var off: Array = meta.get("origin_offset_m", [0, 0])
	for s_v in (meta.get("sites", []) as Array):
		if not (s_v is Dictionary) or bool((s_v as Dictionary).get("ancient_ruin", false)):
			continue
		var s: Dictionary = s_v
		if (want_site_id != "" and String(s.get("id", "")) == want_site_id) or (want_site_nm != "" and String(s.get("name", "")) == want_site_nm):
			var wx := float(s["x"]) - float(off[0])
			var wz := float(s["z"]) - float(off[1])
			var wy := height_at(wx, wz)
			var tgt := Vector3(wx, wy + 15.0, wz)
			var eye := _clear_sight_eye(Vector3(wx + 2200.0, wy + 1650.0, wz + 4200.0), tgt, 120.0)
			if bool(pend.get("walk", false)):
				_set_walk_mode(true, Vector2(wx, wz))
			else:
				_go_to_poi({"eye": eye, "target": tgt, "walk": false})
			if ui != null and ui.poi_opt != null:
				var sname := String(s.get("name", ""))
				for pi in range(ui.pois.size()):
					var plbl := String((ui.pois[pi] as Dictionary).get("label", ""))
					if plbl.begins_with("[Settlement] " + sname):
						ui.poi_opt.select(pi)
						break
			return


func _arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _load_heights_and_maps() -> void:
	var img := Image.new()
	if img.load(DATA + "height.png") != OK:
		push_error("catch_bowl: height.png will not load")
		return
	_nx = img.get_width()
	_nz = img.get_height()
	var n_tot := _nx * _nz
	_heights.resize(n_tot)
	_wlevels.resize(n_tot)
	_wmask_smooth.resize(n_tot)
	_rain_mm.resize(n_tot)
	_temp_c.resize(n_tot)
	_geol_idx.resize(n_tot)

	var wimg := Image.new()
	var has_w := wimg.load(DATA + "water.png") == OK and wimg.get_width() == _nx and wimg.get_height() == _nz
	var limg := Image.new()
	var has_l := limg.load(DATA + "wlevel.png") == OK and limg.get_width() == _nx and limg.get_height() == _nz
	var rimg := Image.new()
	var has_r := rimg.load(DATA + "rain.png") == OK and rimg.get_width() == _nx and rimg.get_height() == _nz
	var timg := Image.new()
	var has_t := timg.load(DATA + "temp.png") == OK and timg.get_width() == _nx and timg.get_height() == _nz
	var gimg := Image.new()
	var has_g := gimg.load(DATA + "geology.png") == OK and gimg.get_width() == _nx and gimg.get_height() == _nz
	var pimg := Image.new()
	var has_p := pimg.load(DATA + "polygons.png") == OK and pimg.get_width() == _nx and pimg.get_height() == _nz
	var poly_bytes := PackedByteArray()
	poly_bytes.resize(n_tot)

	var raw_w := PackedFloat32Array()
	raw_w.resize(n_tot)
	for z: int in _nz:
		for x: int in _nx:
			var idx := z * _nx + x
			var h := _lo + img.get_pixel(x, z).r * (_hi - _lo)
			_heights[idx] = h
			var wm := (1.0 if wimg.get_pixel(x, z).r > 0.5 else 0.0) if has_w else 0.0
			raw_w[idx] = wm
			_wlevels[idx] = (_lo + limg.get_pixel(x, z).r * (_hi - _lo)) if (has_l and wm > 0.5) else h
			_rain_mm[idx] = (rimg.get_pixel(x, z).r * 4000.0) if has_r else 35.0
			_temp_c[idx] = (timg.get_pixel(x, z).r * 255.0 - 90.0) if has_t else 22.0
			_geol_idx[idx] = int(roundf(gimg.get_pixel(x, z).r * 255.0)) if has_g else 0
			poly_bytes[idx] = int(roundf(pimg.get_pixel(x, z).r * 255.0)) if has_p else 0

	# Build genuine KCOAST (`core/coast`) signed-distance contour field, float32 heightmap, smooth float16 climate & biome maps
	coast = KratorCatchBowlCoast.new()
	coast.call("build", _heights, raw_w, _wlevels, _rain_mm, _temp_c, _geol_idx, poly_bytes, _nx, _nz, _m, meta)
	cb_height_tex = coast.cb_height_tex
	cb_climate_tex = coast.cb_climate_tex
	cb_coast_tex = coast.cb_coast_tex
	cb_biome_tex = coast.cb_biome_tex

	for z: int in _nz:
		for x: int in _nx:
			var idx := z * _nx + x
			var c_here: float = coast.c0_grid[(z * 2) * coast.cnx + (x * 2)]
			_wmask_smooth[idx] = clampf(0.5 - c_here / 9000.0, 0.0, 1.0)
			_wlevels[idx] = coast.wlev_grid[idx]

	# Keep fallback cb_norm_tex bound for compatibility
	var n_bytes := PackedByteArray()
	n_bytes.resize(n_tot * 4)
	for z: int in _nz:
		var zm := maxi(z - 1, 0)
		var zp := mini(z + 1, _nz - 1)
		var dz_m := float(zp - zm) * _m
		for x: int in _nx:
			var xm := maxi(x - 1, 0)
			var xp := mini(x + 1, _nx - 1)
			var dx_m := float(xp - xm) * _m
			var idx := z * _nx + x
			var hc := _heights[idx]
			var hl := _heights[z * _nx + xm]
			var hr := _heights[z * _nx + xp]
			var hd := _heights[zm * _nx + x]
			var hu := _heights[zp * _nx + x]
			var dhx := (hr - hl) / maxf(dx_m, 1.0)
			var dhz := (hu - hd) / maxf(dz_m, 1.0)
			var nrm := Vector3(-dhx, 1.0, -dhz).normalized()
			var lap := hc - 0.25 * (hl + hr + hd + hu)
			var conv := clampf(0.5 + lap / 180.0, 0.0, 1.0)
			var b4 := idx * 4
			n_bytes[b4] = clampi(int(roundf((nrm.x * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 1] = clampi(int(roundf((nrm.y * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 2] = clampi(int(roundf((nrm.z * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 3] = clampi(int(roundf(conv * 255.0)), 0, 255)
	var n_im := Image.create_from_data(_nx, _nz, false, Image.FORMAT_RGBA8, n_bytes)
	n_im.generate_mipmaps()
	cb_norm_tex = ImageTexture.create_from_image(n_im)


func height_at(x: float, z: float) -> float:
	if _nx == 0:
		return 0.0
	if coast != null:
		return float(coast.call("shaped_height_at", x, z)) * VSCALE
	var fx0 := clampf(x / _m, 0.0, float(_nx - 1))
	var fz0 := clampf(z / _m, 0.0, float(_nz - 1))
	var ix := int(fx0)
	var iz := int(fz0)
	var tx := fx0 - ix
	var tz := fz0 - iz
	var jx: int = mini(ix + 1, _nx - 1)
	var jz: int = mini(iz + 1, _nz - 1)
	var h00 := _heights[iz * _nx + ix]
	var h10 := _heights[iz * _nx + jx]
	var h01 := _heights[jz * _nx + ix]
	var h11 := _heights[jz * _nx + jx]
	var h_tri := (h00 + tx * (h10 - h00) + tz * (h01 - h00)) if (tx + tz <= 1.0) else (h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11))
	return h_tri * VSCALE


func coast_c_at(x: float, z: float) -> float:
	return float(coast.call("coast_c_at", x, z)) if coast != null else 18000.0


# Bilinear annual rainfall in mm/yr at mesh world (x, z), matching export_godot.py's 4,000 mm scale
func rain_mm_at(x: float, z: float) -> float:
	if _nx < 2 or _nz < 2 or _rain_mm.size() < _nx * _nz:
		return 0.0
	var fx0 := clampf(x / _m, 0.0, float(_nx - 1))
	var fz0 := clampf(z / _m, 0.0, float(_nz - 1))
	var ix := mini(_nx - 2, int(fx0))
	var iz := mini(_nz - 2, int(fz0))
	var tx := fx0 - float(ix)
	var tz := fz0 - float(iz)
	var r00 := _rain_mm[iz * _nx + ix]
	var r10 := _rain_mm[iz * _nx + ix + 1]
	var r01 := _rain_mm[(iz + 1) * _nx + ix]
	var r11 := _rain_mm[(iz + 1) * _nx + ix + 1]
	return (r00 * (1.0 - tx) + r10 * tx) * (1.0 - tz) + (r01 * (1.0 - tx) + r11 * tx) * tz


func biome_weights_at(x: float, z: float) -> Vector4:
	return coast.call("biome_weights_at", x, z) if coast != null else Vector4.ZERO


func _sample_wmask_at(x: float, z: float) -> float:
	if _nx < 2:
		return 0.0
	var fx0 := clampf(x / _m, 0.0, float(_nx - 1))
	var fz0 := clampf(z / _m, 0.0, float(_nz - 1))
	var ix := mini(int(fx0), _nx - 2)
	var iz := mini(int(fz0), _nz - 2)
	var tx := fx0 - float(ix)
	var tz := fz0 - float(iz)
	var i00 := iz * _nx + ix
	var a := lerpf(_wmask_smooth[i00], _wmask_smooth[i00 + 1], tx)
	var b := lerpf(_wmask_smooth[i00 + _nx], _wmask_smooth[i00 + _nx + 1], tx)
	return lerpf(a, b, tz)


func _build_sky() -> void:
	sky_node = KratorSky.new()
	sky_node.name = "KratorSky"
	sky_node.site_px = Vector2(1150.0, 1280.0)
	sky_node.pressure = 1.23
	sky_node.cover = 0.08
	sky_node.hour = fposmod(minute / 60.0, 24.0)
	sky_node.day = 75.0
	add_child(sky_node)
	sky_node.set_process(false)
	for ch in sky_node.get_children():
		if ch is WorldEnvironment:
			env = ch
			break
	var e: Environment = sky_node.env
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_agx_contrast = 1.25
	e.tonemap_agx_white = 16.29
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_color = Color(0.22, 0.16, 0.11)
	e.ambient_light_sky_contribution = 0.54
	e.ambient_light_energy = 0.72
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ssao_enabled = _arg("nossao", "") == ""
	e.ssao_radius = 1.6
	e.ssao_intensity = 0.55
	e.glow_enabled = true
	e.glow_intensity = 0.22
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.45
	e.glow_hdr_luminance_cap = 5.5
	if get_viewport() != null:
		get_viewport().use_debanding = true
	sun = sky_node.sun
	sun.shadow_enabled = _arg("noshadow", "") == ""
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = float(_arg("shadow_km", "2.8")) * 1000.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.18
	sun.directional_shadow_split_3 = 0.45
	sun.directional_shadow_fade_start = 0.85
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.8
	sun.shadow_opacity = 0.92


func _build_terrain() -> void:
	var step := maxi(1, int(_arg("step", "1")))
	var t_mesh: ArrayMesh = null
	if coast != null:
		t_mesh = coast.call("build_coastal_terrain_mesh", step, Callable(self, "_tint"), Callable(self, "_slope"))
	else:
		var nx := int((_nx - 1) / step) + 1
		var nz := int((_nz - 1) / step) + 1
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for z: int in nz:
			for x: int in nx:
				var wx := float(x * step) * _m
				var wz := float(z * step) * _m
				var h := height_at(wx, wz)
				st.set_uv(Vector2(float(x) / maxf(1.0, nx - 1), float(z) / maxf(1.0, nz - 1)))
				st.set_color(_tint(h).darkened(clampf(_slope(wx, wz) * 1.4, 0.0, 0.48)))
				st.add_vertex(Vector3(wx, h, wz))
		for z: int in nz - 1:
			for x: int in nx - 1:
				var a := z * nx + x
				var b := a + 1
				var c := a + nx
				var d := c + 1
				st.add_index(a); st.add_index(b); st.add_index(c)
				st.add_index(b); st.add_index(d); st.add_index(c)
		st.generate_normals()
		t_mesh = st.commit()

	terrain = MeshInstance3D.new()
	terrain.name = "Terrain"
	terrain.mesh = t_mesh
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _arg("plain", "") != "":
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.95
		terrain.material_override = mat
	else:
		var sh := ShaderMaterial.new()
		sh.shader = load("res://shaders/catch_bowl_ground.gdshader")
		sh.set_shader_parameter("wind_dir", Vector2(0.80, -0.60))
		sh.set_shader_parameter("dune_spacing", float(_arg("dunes", "260")))
		sh.set_shader_parameter("dune_height", 7.0)
		sh.set_shader_parameter("sand_top", 2600.0)
		var span_v := Vector2(float(_nx - 1) * _m, float(_nz - 1) * _m)
		var dims_v := Vector2(float(_nx), float(_nz))
		sh.set_shader_parameter("cb_world_span", span_v)
		sh.set_shader_parameter("cb_grid_dims", dims_v)
		if cb_norm_tex != null and cb_climate_tex != null:
			sh.set_shader_parameter("cb_norm_tex", cb_norm_tex)
			sh.set_shader_parameter("cb_climate_tex", cb_climate_tex)
			sh.set_shader_parameter("has_cb_maps", true)
		if cb_height_tex != null:
			sh.set_shader_parameter("cb_height_tex", cb_height_tex)
			sh.set_shader_parameter("has_height_tex", true)
		if cb_coast_tex != null and coast != null:
			sh.set_shader_parameter("cb_coast_tex", cb_coast_tex)
			sh.set_shader_parameter("cb_coast_dims", Vector2(float(coast.cnx), float(coast.cnz)))
			sh.set_shader_parameter("has_coast_tex", true)
		if cb_biome_tex != null:
			sh.set_shader_parameter("cb_biome_tex", cb_biome_tex)
			sh.set_shader_parameter("has_biome_tex", true)
		_bind_thermal_sites(sh)
		_bind_layers(sh)
		if coast != null and coast.relief != null:
			coast.relief.call("bind_shader", sh)
		terrain_mat = sh
		terrain.material_override = sh
	add_child(terrain)
	var aabb := terrain.get_aabb()
	var fmt: int = terrain.mesh.surface_get_format(0)
	var arrs: Array = terrain.mesh.surface_get_arrays(0)
	var cols: PackedColorArray = arrs[Mesh.ARRAY_COLOR] if arrs.size() > Mesh.ARRAY_COLOR and arrs[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	print("  terrain: %d surfaces, aabb %s size %s, format %d, colours %d (has COLOR %s), first %s last %s"
		% [terrain.mesh.get_surface_count(), str(aabb.position), str(aabb.size), fmt, cols.size(),
		   str((fmt & Mesh.ARRAY_FORMAT_COLOR) != 0), str(cols[0]) if cols.size() else "-", str(cols[cols.size() - 1]) if cols.size() else "-"])


func _bind_thermal_sites(sh: ShaderMaterial) -> void:
	var off: Array = meta.get("origin_offset_m", [0.0, 0.0])
	var ox := float(off[0])
	var oz := float(off[1])
	var ts_arr: Array[Vector4] = []
	for sp_any in meta.get("stops", []):
		if sp_any is Dictionary:
			var sp_d: Dictionary = sp_any
			var sid := String(sp_d.get("id", ""))
			if sid in ["twins.sinter", "twins.kettle", "twins.brazier", "twins.tarn", "twins.lookout"]:
				var rad := 780.0 if sid == "twins.brazier" else 560.0
				ts_arr.append(Vector4(float(sp_d["x"]) - ox, float(sp_d["z"]) - oz, rad, 1.0))
	for s_any in meta.get("sites", []):
		if s_any is Dictionary and String((s_any as Dictionary).get("id", "")) == "sz85a8i5js":
			var sd: Dictionary = s_any
			ts_arr.append(Vector4(float(sd["x"]) - ox, float(sd["z"]) - oz, 1100.0, 0.82))
	var padded: Array[Vector4] = []
	for i: int in 8:
		padded.append(ts_arr[i] if i < ts_arr.size() else Vector4.ZERO)
	sh.set_shader_parameter("cb_thermal_count", mini(ts_arr.size(), 8))
	sh.set_shader_parameter("cb_thermal_sites", padded)


func _slope(x: float, z: float) -> float:
	var d := _m
	var hx := (height_at(x + d, z) - height_at(x - d, z)) / (2.0 * d)
	var hz := (height_at(x, z + d) - height_at(x, z - d)) / (2.0 * d)
	return clampf(sqrt(hx * hx + hz * hz), 0.0, 1.0)


func _tint(h: float) -> Color:
	var c := Color(0.84, 0.80, 0.72)
	c = c.lerp(Color(0.73, 0.57, 0.37), smoothstep(-1080.0, -560.0, h))
	c = c.lerp(Color(0.56, 0.43, 0.31), smoothstep(320.0, 980.0, h))
	c = c.lerp(Color(0.40, 0.33, 0.29), smoothstep(2150.0, 3050.0, h))
	c = c.lerp(Color(0.50, 0.49, 0.51), smoothstep(4200.0, 5100.0, h))
	c = c.lerp(Color(0.88, 0.90, 0.94), smoothstep(6400.0, 7500.0, h))
	return c


func surface_tint_at(x: float, z: float) -> Color:
	var h := height_at(x, z)
	if _nx >= 2:
		var ix := clampi(int(roundf(x / _m)), 0, _nx - 1)
		var iz := clampi(int(roundf(z / _m)), 0, _nz - 1)
		var idx := iz * _nx + ix
		var rmm := _rain_mm[idx]
		var tc := _temp_c[idx]
		if rmm >= 780.0 and tc >= 14.0:
			var sav := smoothstep(780.0, 1050.0, rmm)
			var mon := smoothstep(1050.0, 1400.0, rmm)
			var bio := Color(0.42, 0.45, 0.22).lerp(Color(0.20, 0.34, 0.14), mon)
			return _tint(h).lerp(bio, sav).darkened(clampf(_slope(x, z) * 1.1, 0.0, 0.38))
	return _tint(h).darkened(clampf(_slope(x, z) * 1.4, 0.0, 0.48))


func _build_pins() -> void:
	_pins = Node3D.new()
	_pins.name = "Sites"
	add_child(_pins)
	var off: Array = meta.get("origin_offset_m", [0, 0])
	for s in meta.get("sites", []):
		var wx := float(s["x"]) - float(off[0])
		var wz := float(s["z"]) - float(off[1])
		var is_ruin := bool(s.get("ancient_ruin", false))
		var m := MeshInstance3D.new()
		if is_ruin:
			var bx := BoxMesh.new()
			bx.size = Vector3(420.0, 2200.0, 420.0)
			m.mesh = bx
			var rmt := StandardMaterial3D.new()
			rmt.albedo_color = Color(0.14, 0.14, 0.16)
			rmt.roughness = 0.85
			m.material_override = rmt
			m.position = Vector3(wx, height_at(wx, wz) + 1100.0, wz)
			m.name = String(s["id"])
			_pins.add_child(m)
			continue
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.0
		cyl.bottom_radius = 350.0
		cyl.height = 4500.0
		m.mesh = cyl
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(0.86, 0.62, 0.22)
		mt.emission_enabled = true
		mt.emission = Color(0.86, 0.62, 0.22)
		mt.emission_energy_multiplier = 0.35
		m.material_override = mt
		m.position = Vector3(wx, height_at(wx, wz) + 2250.0, wz)
		m.name = String(s["id"])
		_pins.add_child(m)
		var lb := Label3D.new()
		lb.text = String(s["name"]).split(",")[0]
		lb.font_size = 64
		lb.fixed_size = true
		lb.pixel_size = 0.0006
		lb.outline_size = 16
		lb.position = Vector3(wx, height_at(wx, wz) + 5200.0, wz)
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = false
		_pins.add_child(lb)


func site(nameish: String) -> Dictionary:
	var want := nameish.to_lower()
	for s in meta.get("sites", []):
		if String(s["id"]).to_lower() == want or String(s["name"]).to_lower().begins_with(want):
			return s
	return {}


# Named vantages (--at=<key>); kept in exact single-line Vector3 format so catch_bowl_test.gd's _views() parser validates every one!
const VIEWS := {
	"godsgate": {"eye": Vector3(1027.0, 1246.0, 0.0), "at": Vector3(1016.0, 1070.0, 0.0), "up": 9000.0,
		"note": "up the Godsgate from Bab al-Hawa toward the wall the God-Bore falls down"},
	"gateway": {"eye": Vector3(1016.0, 1046.0, 0.0), "at": Vector3(1020.0, 1068.0, 0.0), "up": 7000.0,
		"note": "south from inside the crater over the gap all four trunks cross"},
	"bowl": {"eye": Vector3(1160.0, 1210.0, 0.0), "at": Vector3(1225.0, 1149.0, 0.0), "up": 11000.0,
		"note": "across the Bowl's salt toward Jabal, from the south-west rim"},
	"salt_lake": {"eye": Vector3(1089.0, 1136.0, 0.0), "at": Vector3(1091.0, 1122.0, 0.0), "up": 2350.0,
		"note": "over the Bowl's Great Salt Lake (-1,158 m) looking north across the hypersaline brine"},
	"mantis": {"eye": Vector3(1119.0, 1166.0, 0.0), "at": Vector3(1112.0, 1162.0, 0.0), "up": 420.0,
		"note": "into Mantis's Socotran monsoon forest & dragon's-blood canopy on the wet southern Bowl shore"},
	"mantis_savanna": {"eye": Vector3(1140.0, 1166.0, 0.0), "at": Vector3(1113.0, 1164.0, 0.0), "up": 2200.0,
		"note": "west across Mantis's golden savanna woodland belt toward Mantis and the monsoon shore"},
	"godsgate_tarn": {"eye": Vector3(1066.0, 1274.0, 0.0), "at": Vector3(1058.5, 1270.0, 0.0), "up": 2840.0,
		"note": "over the East Godsgate Cirque Tarn (4,188 m) nestled in the SE Outer Wall"},
	"mesas": {"eye": Vector3(1133.0, 1053.0, 0.0), "at": Vector3(1127.0, 1045.0, 0.0), "up": 420.0,
		"note": "the sandstone benches north of the Bowl: mesas, buttes and their talus skirts"},
	"hoodoos": {"eye": Vector3(1497.5, 1170.0, 0.0), "at": Vector3(1494.0, 1166.0, 0.0), "up": 90.0,
		"note": "a tuff field east of the Bowl: hoodoos, banded hard and soft under a caprock"},
	"pedestals": {"eye": Vector3(1401.0, 1134.0, 0.0), "at": Vector3(1398.0, 1130.0, 0.0), "up": 70.0,
		"note": "ironstone caps over soft rock: pedestal rocks on their sheltered stems"},
	"karst": {"eye": Vector3(921.5, 1506.5, 0.0), "at": Vector3(918.0, 1502.0, 0.0), "up": 240.0,
		"note": "limestone in the Catch's south-west: towers undercut where the water stood"},
	"kolli": {"eye": Vector3(1058.6, 1368.6, 0.0), "at": Vector3(1058.0, 1367.0, 0.0), "up": 60.0,
		"note": "south over Kolli's seep: the tugai on the flat below the fan, which is the only green in the Catch"},
	"salt": {"eye": Vector3(1206.0, 1163.0, 0.0), "at": Vector3(1240.0, 1142.0, 0.0), "up": 220.0,
		"note": "down on the Bowl's salt itself, below sea level, looking along the dunes toward Jabal"},
	"catch": {"eye": Vector3(1040.0, 1500.0, 0.0), "at": Vector3(1080.0, 1400.0, 0.0), "up": 9000.0,
		"note": "north up the Catch from the Twins"},
	"twins": {"eye": Vector3(1002.0, 1498.0, 0.0), "at": Vector3(1056.0, 1462.0, 0.0), "up": 4500.0,
		"note": "along Route B (the Steaming-Stone Dash) over the Brazier toward Catch-Lookout"},
	"twins_range": {"eye": Vector3(1030.0, 1520.0, 0.0), "at": Vector3(988.0, 1458.0, 0.0), "up": 700.0,
		"note": "low over the Twins' range toward the NW Twin: black basalt ridges, the col's valleys, snow on the cone"},
	"twins_cones": {"eye": Vector3(1070.0, 1474.0, 0.0), "at": Vector3(1016.0, 1478.0, 0.0), "up": 2400.0,
		"note": "from over the Catch side: both Twins standing as stratocones over the range, Route B's col between"},
	"twins_oasis": {"eye": Vector3(1016.15, 1479.35, 0.0), "at": Vector3(1014.95, 1478.15, 0.0), "up": 3.2,
		"note": "Montane Twins geothermal oasis at The Brazier: sinter aprons, agate-pine krummholz & pocket-hearths"},
	"white_gills": {"eye": Vector3(1015.4, 1430.5, 0.0), "at": Vector3(1013.2, 1429.8, 0.0), "up": 24.0,
		"note": "White Gills pipe field, lime collars & dry-throat candles near White Gills Hermitage"},
	"stalkergate": {"eye": Vector3(1415.0, 1252.0, 0.0), "at": Vector3(1493.0, 1225.0, 0.0), "up": 5500.0,
		"note": "east from Ranger HQ on Lake Vapora up the shared east graben trunk toward the fork"},
	"stalker_vapora": {"eye": Vector3(1420.6, 1242.5, 0.0), "at": Vector3(1418.2, 1238.5, 0.0), "up": 12.0,
		"note": "Stalker Gate graben floor & Lake Vapora hydrothermal sinter shore beside Ranger HQ"},
	"stalker_range": {"eye": Vector3(1386.0, 1264.0, 0.0), "at": Vector3(1376.0, 1274.0, 0.0), "up": 8.0,
		"note": "high hypobaric basalt horsts, frost-shattered talus & rime crests of the Stalker Range"},
	"mantis_walk": {"eye": Vector3(1113.1, 1164.1, 0.0), "at": Vector3(1115.5, 1162.0, 0.0), "up": 2.0,
		"note": "ground-level walk in Mantis's Socotran monsoon forest (Ficus vasta, dragon's-blood & frankincense)"},
	"parabola": {"eye": Vector3(970.9, 1187.1, 0.0), "at": Vector3(970.0, 1186.0, 0.0), "up": 420.0,
		"note": "the Bowl's 1,800 m parabolic solar-furnace arcology on its mountainside bench"},
	"arcbeam": {"eye": Vector3(1016.24, 1058.42, 0.0), "at": Vector3(1015.64, 1057.37, 0.0), "up": 85.0,
		"note": "the refurbished Iziz plateau arcology (Arckibuz) on the north road"},
	"stair": {"eye": Vector3(1107.2, 1443.3, 0.0), "at": Vector3(1106.0, 1442.0, 0.0), "up": 460.0,
		"note": "the ruined 3,760 m terraced Hill Arcology rising above Stair's oasis"},
	"monolith": {"eye": Vector3(1344.9, 1410.1, 0.0), "at": Vector3(1344.0, 1409.0, 0.0), "up": 380.0,
		"note": "the unlabelled 1,100 m ruined Slab Monolith in the high eastern valley"},
}


func _place_camera(at: String) -> void:
	cam = Camera3D.new()
	cam.set_script(load("res://krator/fly_camera.gd"))
	cam.near = 120.0
	cam.far = 900000.0
	cam.fov = 60.0
	var cam_cli := _arg("cam", "")
	if cam_cli != "":
		var parts := cam_cli.split(",")
		if parts.size() >= 5:
			var cx := float(parts[0])
			var cy := float(parts[1])
			var cz := float(parts[2])
			var yaw_deg := float(parts[3])
			var pitch_deg := float(parts[4])
			if _arg("agl", "") != "":
				cy = height_at(cx, cz) + float(_arg("agl", "1.8"))
			var yr := deg_to_rad(yaw_deg)
			var pr := deg_to_rad(pitch_deg)
			var fwd := Vector3(cos(pr) * sin(yr), sin(pr), -cos(pr) * cos(yr)).normalized()
			var eye_c := Vector3(cx, cy, cz)
			add_child(cam)
			cam.call("look_from", eye_c, eye_c + fwd * 1000.0)
			cam.current = true
			cam.speed = _auto_fly_speed(eye_c)
			walker_pos = Vector3(cx, height_at(cx, cz), cz)
			print("  cam cli: eye %s yaw %.1f pitch %.1f" % [str(eye_c), yaw_deg, pitch_deg])
			return
	var off: Array = meta.get("origin_offset_m", [0, 0])
	var wx := float(_nx) * _m * 0.5
	var wz := float(_nz) * _m * 0.5
	if VIEWS.has(at.to_lower()):
		var v: Dictionary = VIEWS[at.to_lower()]
		var e: Vector3 = v["eye"]
		var t: Vector3 = v["at"]
		var ex := _px_x(e.x)
		var ez := _px_z(e.y)
		var tx := _px_x(t.x)
		var tz := _px_z(t.y)
		var vup := float(_arg("up", str(v["up"])))
		if _arg("up", "") == "":
			vup = minf(vup, _vis_limit())
		var eye_p := Vector3(ex, height_at(ex, ez) + vup, ez)
		var tgt_p := Vector3(tx, height_at(tx, tz), tz)
		add_child(cam)
		cam.call("look_from", eye_p, tgt_p)
		cam.current = true
		cam.speed = _auto_fly_speed(eye_p)
		walker_pos = Vector3(tx, tgt_p.y, tz)
		print("  view %s: %s" % [at, v["note"]])
		return
	var s := site(at)
	if not s.is_empty():
		wx = float(s["x"]) - float(off[0])
		wz = float(s["z"]) - float(off[1])
	var g := height_at(wx, wz)
	var up := float(_arg("up", "16000"))
	var back := float(_arg("back", "48000"))
	var lim := _vis_limit()
	if _arg("up", "") == "":
		up = minf(up, lim)
	if _arg("back", "") == "":
		back = minf(back, lim * 3.0)
	var eye0 := Vector3(wx, g + up, wz + back)
	var tgt0 := Vector3(wx, g, wz)
	add_child(cam)
	cam.call("look_from", eye0, tgt0)
	cam.current = true
	cam.speed = _auto_fly_speed(eye0)
	walker_pos = tgt0


func _auto_fly_speed(eye: Vector3) -> float:
	var agl := maxf(eye.y - height_at(eye.x, eye.z), 8.0)
	return clampf(agl * 1.15, 22.0, 24000.0) * speed_mul


func _vis_limit() -> float:
	var w := _arg("weather", "")
	if w == "" or not KratorAtmosFx.KINDS.has(w):
		return 1.0e9
	return maxf(600.0, float(KratorAtmosFx.KINDS[w]["visibility_km"]) * 1000.0 * 0.5)


const LAYERS_JSON := "res://data/ground_layers/catch-bowl/layers.json"


func _bind_layers(sh: ShaderMaterial) -> void:
	var f := FileAccess.open(LAYERS_JSON, FileAccess.READ)
	if f == null:
		print("  ground layers: none (run python3 godot/tools/pack_ground_layers.py --set catch-bowl)")
		return
	var doc: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var rows: Array = doc.get("layers", [])
	if rows.is_empty():
		return
	var alb: Array[Image] = []
	var nr: Array[Image] = []
	var tiles := PackedFloat32Array()
	var base := LAYERS_JSON.get_base_dir() + "/"
	for r in rows:
		var ia := Image.load_from_file(base + String(r["albedo"]))
		var inr := Image.load_from_file(base + String(r["normal_rough"]))
		if ia == null or inr == null:
			print("  ground layers: %s will not load" % str(r.get("name")))
			return
		ia.convert(Image.FORMAT_RGB8)
		ia.generate_mipmaps()
		inr.convert(Image.FORMAT_RGBA8)
		inr.generate_mipmaps()
		alb.append(ia)
		nr.append(inr)
		tiles.append(float(r.get("tile_m", 2.0)))
	var ta := Texture2DArray.new()
	var tn := Texture2DArray.new()
	if ta.create_from_images(alb) != OK or tn.create_from_images(nr) != OK:
		print("  ground layers: the arrays will not build")
		return
	layer_albedo_arr = ta
	layer_nr_arr = tn
	sh.set_shader_parameter("gl_albedo", ta)
	sh.set_shader_parameter("gl_nr", tn)
	sh.set_shader_parameter("tile_m", tiles)
	sh.set_shader_parameter("has_layers", true)
	print("  ground layers: %d from %s, tiles %s m" % [rows.size(), doc.get("set", "?"), str(tiles)])


func _px_x(px: float) -> float:
	return (px - float(meta.get("box_px", [0, 0, 0, 0])[0])) * _m


func _px_z(py: float) -> float:
	return (py - float(meta.get("box_px", [0, 0, 0, 0])[1])) * _m


# Contoured `250 m` shared-vertex water surface mesh paired with KCOAST & catch_bowl_water.gdshader
func _build_water() -> void:
	if _nx == 0 or coast == null:
		return
	var w_res: Dictionary = coast.call("build_water_mesh")
	var w_mesh: ArrayMesh = w_res.get("mesh")
	if w_mesh == null:
		print("  water: no water in the box")
		return
	water = MeshInstance3D.new()
	water.name = "Water"
	water.mesh = w_mesh
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_mat = ShaderMaterial.new()
	water_mat.shader = WATER_SHADER
	var span_v := Vector2(float(_nx - 1) * _m, float(_nz - 1) * _m)
	water_mat.set_shader_parameter("cb_world_span", span_v)
	water_mat.set_shader_parameter("cb_grid_dims", Vector2(float(_nx), float(_nz)))
	if cb_climate_tex != null:
		water_mat.set_shader_parameter("cb_climate_tex", cb_climate_tex)
		water_mat.set_shader_parameter("has_cb_maps", true)
	if cb_coast_tex != null:
		water_mat.set_shader_parameter("cb_coast_tex", cb_coast_tex)
		water_mat.set_shader_parameter("cb_coast_dims", Vector2(float(coast.cnx), float(coast.cnz)))
		water_mat.set_shader_parameter("has_coast_tex", true)
	water.material_override = water_mat
	add_child(water)
	print("  water: %d wet/shore cells contoured (%d KCOAST 250m sub-quads)" % [int(w_res["wet_cells"]), int(w_res["quads"])])


func _build_overlays() -> void:
	_overlays = Node3D.new()
	_overlays.name = "HostOverlays"
	add_child(_overlays)

	_pin_node = Node3D.new()
	_pin_node.name = "CursorPin"
	_pin_node.visible = false
	_overlays.add_child(_pin_node)

	var pin_mat := StandardMaterial3D.new()
	pin_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pin_mat.albedo_color = Color(1.0, 0.82, 0.24)
	pin_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 12.0
	cyl.bottom_radius = 4.0
	cyl.height = 420.0
	pole.mesh = cyl
	pole.position = Vector3(0.0, 210.0, 0.0)
	pole.material_override = pin_mat
	pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pin_node.add_child(pole)

	var head_mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 42.0
	sph.height = 84.0
	head_mi.mesh = sph
	head_mi.position = Vector3(0.0, 445.0, 0.0)
	head_mi.material_override = pin_mat
	head_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pin_node.add_child(head_mi)

	_poly_mi = MeshInstance3D.new()
	_poly_mi.name = "PolyOverlay"
	_poly_imm = ImmediateMesh.new()
	_poly_mi.mesh = _poly_imm
	var poly_mat := StandardMaterial3D.new()
	poly_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	poly_mat.vertex_color_use_as_albedo = true
	poly_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_poly_mi.material_override = poly_mat
	_poly_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_overlays.add_child(_poly_mi)


func _build_ui() -> void:
	ui = KratorHostUI.new()
	ui.name = "HostUI"
	add_child(ui)

	ui.case_opt.visible = false
	ui.btn_builds.text = "Structures"
	ui.btn_builds.tooltip_text = "Show / hide settlement pins, wayhouses, stops & landforms"
	ui.btn_ride.text = "Ride Route (R)"
	ui.btn_ride.tooltip_text = "Autopilot along nearest Catch-Bowl highway or graben trail"
	# the scene's own keys (it handles them itself: handle_key false), clickable in the Shortcuts menu too
	ui.register_shortcut("cb_interact", "Settlement & Simulation", "Interact with the nearest node", "E", KEY_E, _interact_nearest, false, false)
	ui.register_shortcut("cb_traffic_pause", "Settlement & Simulation", "Stop / start the traffic", "Space", KEY_SPACE, _toggle_traffic_pause, false, false)

	# Add Catch-Bowl specific layer pills onto Row 4 (Routes, Bores, Outlaws, Shimmer)
	var r_lay := ui.btn_map.get_parent() as HBoxContainer
	if r_lay != null:
		_btn_routes = KratorHostUI._make_btn("Routes", "Show / hide surface highways & caravan trails", true)
		_btn_routes.button_pressed = true
		_btn_routes.toggled.connect(func(on: bool):
			if network != null and network.surface_routes_node != null:
				network.surface_routes_node.visible = on
		)
		r_lay.add_child(_btn_routes)

		_btn_bores = KratorHostUI._make_btn("Bores (U)", "Show / hide underground Ancient bores & lava tubes (U)", true)
		_btn_bores.button_pressed = false
		_btn_bores.toggled.connect(func(on: bool):
			if network != null and network.under_routes_node != null:
				network.under_routes_node.visible = on
		)
		r_lay.add_child(_btn_bores)

		_btn_outlaws = KratorHostUI._make_btn("Outlaws (O)", "Show / hide BF-05 / BF-06 / BF-07 outlaw HQs & sub-camps (O)", true)
		_btn_outlaws.button_pressed = true
		_btn_outlaws.toggled.connect(func(on: bool):
			if network != null and network.outlaws_node != null:
				network.outlaws_node.visible = on
		)
		r_lay.add_child(_btn_outlaws)

		_btn_shimmer = KratorHostUI._make_btn("Shimmer", "Enable / disable desert thermal boil & inferior mirage", true)
		_btn_shimmer.button_pressed = shimmer == null or shimmer.enabled
		_btn_shimmer.toggled.connect(func(on: bool):
			if shimmer != null:
				shimmer.enabled = on
		)
		r_lay.add_child(_btn_shimmer)

	# Insert Weather strip (keys 1..7) right into HostPanel above the sun clock row
	var r_wx := HBoxContainer.new()
	r_wx.add_theme_constant_override("separation", 4)
	r_wx.add_child(KratorHostUI._tag_lbl("Weather:"))
	var wi := 1
	for k in KratorAtmosFx.order():
		var row: Dictionary = KratorAtmosFx.KINDS[k]
		var wb := KratorHostUI._make_btn("%d %s" % [wi, String(row["name"])], _note(k), true)
		var wid := String(k)
		wb.pressed.connect(func(): _select_weather(wid))
		_weather_btns[wid] = wb
		r_wx.add_child(wb)
		wi += 1
	ui.left_body.add_child(r_wx)
	ui.left_body.move_child(r_wx, maxi(0, ui.left_body.get_child_count() - 3))

	# Wire KratorHostUI signals
	ui.gallery_requested.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	ui.minimap_picked.connect(_on_map_clicked)
	ui.poi_selected.connect(_go_to_poi)
	ui.walk_toggled.connect(_set_walk_mode)
	ui.first_person_toggled.connect(func(on: bool):
		first_person = on
		if walk_mode:
			_sync_walk_camera(true)
	)
	ui.ground_requested.connect(func():
		var p := cam.global_position
		_set_walk_mode(true, Vector2(p.x, p.z))
	)
	ui.ride_toggled.connect(_toggle_ride_route)
	ui.speed_selected.connect(func(mult: float):
		speed_mul = mult
		if cam != null and not walk_mode:
			cam.speed = _auto_fly_speed(cam.global_position)
	)
	ui.tool_changed.connect(_on_tool_changed)
	ui.pin_action.connect(_on_pin_action)
	ui.layer_toggled.connect(func(ln: String, on: bool):
		if ln == "flora":
			_flora_vis = on
			if flora != null:
				flora.visible = on
			if grass != null:
				grass.visible = on
		elif ln == "buildings":
			_builds_vis = on
			if _pins != null:
				_pins.visible = on
			if network != null and network.stops_node != null:
				network.stops_node.visible = on
			if network != null and network.compounds_node != null:
				network.compounds_node.visible = on
			if landforms != null:
				landforms.visible = on
			if rocks != null:
				rocks.visible = on
	)
	ui.gi_toggled.connect(func(on: bool):
		_gi_on = on
		if sky_node != null and sky_node.env != null:
			sky_node.env.sdfgi_enabled = on
	)
	ui.hour_changed.connect(func(hr: float):
		var day_i := int(minute / 1440.0)
		minute = float(day_i) * 1440.0 + clampf(hr, 0.0, 23.999) * 60.0
		_update_sky_clock(0.0)
	)
	ui.clock_rate_selected.connect(func(rv: float):
		clock_rate = rv
		if rv > 0.0:
			_saved_rate = rv
	)
	ui.poly_action.connect(_on_poly_action)
	ui.btn_copy_cam.pressed.connect(_copy_camera_view)
	ui.btn_copy_xz.pressed.connect(_copy_xz)

	ui.minimap.populate_from_catch_bowl(self, meta)
	ui.minimap_title.text = "MAP — THE CATCH & THE BOWL"
	_refresh_pois()
	_sync_weather_btns()
	if _shot != "":
		ui.set_chrome_visible(false)


func _select_weather(wid: String) -> void:
	if fx != null:
		fx.set_kind(wid)
	_sync_weather_btns()


func _sync_weather_btns() -> void:
	var cur := String(fx._kind) if (fx != null and "_kind" in fx) else "clear"
	for k in _weather_btns:
		(_weather_btns[k] as Button).button_pressed = (k == cur)


func _clear_sight_eye(eye: Vector3, tgt: Vector3, min_agl := 45.0) -> Vector3:
	var out := eye
	out.y = maxf(out.y, height_at(out.x, out.z) + min_agl)
	var need_y := out.y
	for s in range(1, 16):
		var t := float(s) / 16.0
		if t > 0.88:
			break
		var sx := lerpf(out.x, tgt.x, t)
		var sz := lerpf(out.z, tgt.z, t)
		var sh := height_at(sx, sz)
		var clear_y := (sh + 35.0 - tgt.y * t) / maxf(1.0 - t, 0.12)
		need_y = maxf(need_y, clear_y)
	out.y = minf(need_y, eye.y + 4500.0)
	return out


func _vantage_poi(label: String, vkey: String) -> Dictionary:
	var v: Dictionary = VIEWS[vkey]
	var e: Vector3 = v["eye"]
	var t: Vector3 = v["at"]
	var ex := _px_x(e.x); var ez := _px_z(e.y)
	var tx := _px_x(t.x); var tz := _px_z(t.y)
	var eye := Vector3(ex, height_at(ex, ez) + float(v["up"]), ez)
	var tgt := Vector3(tx, height_at(tx, tz), tz)
	return {"label": label, "kind": "biome", "eye": eye, "target": tgt, "walk": false, "note": String(v.get("note", ""))}


func _refresh_pois() -> void:
	if ui == null:
		return
	var list: Array = []
	# 1. Key Biome Regions & Landforms
	var biome_rows := [
		["[Biome] Bowl — Great Salt Lake (-1,158 m)", "salt_lake"],
		["[Biome] Mantis — Socotran Monsoon Forest", "mantis"],
		["[Biome] Mantis — Golden Savanna & Monsoon Belt", "mantis_savanna"],
		["[Biome] Bowl — Halite Salt Playa & Dunes", "salt"],
		["[Biome] Bowl — Basin Panorama toward Jabal", "bowl"],
		["[Biome] Catch — Barchanoid Erg Floor", "catch"],
		["[Biome] Catch — Kolli Groundwater Tugai Oasis", "kolli"],
		["[Biome] SE Outer Wall — Godsgate Carved Pass", "godsgate"],
		["[Biome] SE Outer Wall — East Godsgate Cirque Tarn", "godsgate_tarn"],
		["[Biome] SE Outer Wall — Crater Rim Gateway", "gateway"],
		["[Biome] Stalker Gate — East Graben & Lake Vapora", "stalkergate"],
		["[Biome] Stalker Gate — Lake Vapora Shore & Krummholz", "stalker_vapora"],
		["[Biome] Stalker Range — Hypobaric Basalt Horsts", "stalker_range"],
		["[Biome] Twins — Steaming-Stone Dash & Lava Field", "twins"],
		["[Landform] Twins — the range toward the NW Twin", "twins_range"],
		["[Landform] Twins — both cones over the col", "twins_cones"],
		["[Biome] Twins — The Brazier Geothermal Oasis", "twins_oasis"],
		["[Biome] White Gills — Breath-Pipe Field & Candles", "white_gills"],
		["[Landform] Sandstone Mesas & Buttes (North Bowl)", "mesas"],
		["[Landform] Banded Tuff Hoodoos (East Bowl)", "hoodoos"],
		["[Landform] Ironstone Pedestal Rocks", "pedestals"],
		["[Landform] Undercut Limestone Karst Towers (SW Catch)", "karst"],
	]
	for br in biome_rows:
		if VIEWS.has(br[1]):
			list.append(_vantage_poi(br[0], br[1]))

	# 2. All 15 Named Settlements, Arcologies, Towns & Oases (strictly skipping unlabelled ancient_ruin Hub 01!)
	var off: Array = meta.get("origin_offset_m", [0, 0])
	var sorted_sites: Array = (meta.get("sites", []) as Array).duplicate()
	sorted_sites.sort_custom(func(a, b): return String(a.get("name", "")) < String(b.get("name", "")))
	for s in sorted_sites:
		if not (s is Dictionary) or bool(s.get("ancient_ruin", false)):
			continue
		var wx := float(s["x"]) - float(off[0])
		var wz := float(s["z"]) - float(off[1])
		var wy := height_at(wx, wz)
		var stype := String(s.get("type", "site")).capitalize()
		var sname := String(s.get("name", s.get("id", "Site")))
		var tgt := Vector3(wx, wy + 15.0, wz)
		var eye := _clear_sight_eye(Vector3(wx + 2200.0, wy + 1650.0, wz + 4200.0), tgt, 120.0)
		list.append({
			"label": "[Settlement] %s (%s, %.0f m)" % [sname, stype, wy],
			"kind": "settlement",
			"eye": eye,
			"target": tgt,
			"walk": false,
		})
		list.append({
			"label": "[Walk] %s — Ground Level" % sname,
			"kind": "walk",
			"eye": Vector3(wx, wy + WALK_H, wz + 18.0),
			"target": Vector3(wx, wy, wz),
			"walk": true,
		})

	# 3. Key Structures, Setpieces, Wayhouses, Highland Tarns & Outlaw Strongholds
	for sp in meta.get("stops", []):
		if not (sp is Dictionary):
			continue
		var sx := _px_x(float(sp["px"]))
		var sz := _px_z(float(sp["py"]))
		var sy := height_at(sx, sz)
		var skind := String(sp.get("kind", "waystation"))
		var sname2 := String(sp.get("name", sp.get("id", "Stop")))
		var tag := "Tarn" if skind == "tarn" else ("Wayhouse" if bool(sp.get("kept", false)) else "Structure")
		var up_h := 2200.0 if skind == "tarn" else 950.0
		var back_d := 4800.0 if skind == "tarn" else 2400.0
		var tgt2 := Vector3(sx, sy + 10.0, sz)
		var eye2 := _clear_sight_eye(Vector3(sx + back_d * 0.45, sy + up_h, sz + back_d), tgt2, 90.0)
		list.append({
			"label": "[%s] %s" % [tag, sname2],
			"kind": skind,
			"eye": eye2,
			"target": tgt2,
			"walk": false,
		})

	for ol in meta.get("outlaws", []):
		if not (ol is Dictionary) or not (ol.get("hq_px") is Array):
			continue
		var hpx: Array = ol["hq_px"]
		var ox := _px_x(float(hpx[0]))
		var oz := _px_z(float(hpx[1]))
		var oy := height_at(ox, oz)
		var otgt := Vector3(ox, oy + 20.0, oz)
		var oeye := _clear_sight_eye(Vector3(ox + 1600.0, oy + 1100.0, oz + 2800.0), otgt, 90.0)
		list.append({
			"label": "[Outlaw HQ] %s — %s" % [String(ol.get("id", "")), String(ol.get("name", ""))],
			"kind": "outlaw",
			"eye": oeye,
			"target": otgt,
			"walk": false,
		})

	if _has_pin:
		list.append({
			"label": "[Pin] Cursor Pin (%.0f, %.0f)" % [_pin_pos.x, _pin_pos.z],
			"kind": "pin",
			"eye": _clear_sight_eye(_pin_pos + Vector3(0.0, 650.0, 1400.0), _pin_pos, 40.0),
			"target": _pin_pos,
			"walk": false,
		})

	ui.set_custom_pois(list)


func _go_to_poi(poi: Dictionary) -> void:
	if cam == null or poi.is_empty():
		return
	driving = false
	var eye: Vector3 = poi["eye"]
	var tgt: Vector3 = poi["target"]
	if bool(poi.get("walk", false)):
		_set_walk_mode(true, Vector2(tgt.x, tgt.z))
	else:
		walk_mode = false
		cam.set_process(true)
		cam.call("look_from", eye, tgt)
		cam.speed = _auto_fly_speed(eye)
		walker_pos = tgt
	if flora != null:
		flora.rebuild_now(cam.global_position)
	if grass != null:
		grass.call("rebuild_now", cam.global_position)


func _go_vantage(k: String) -> void:
	if VIEWS.has(k):
		_go_to_poi(_vantage_poi(k, k))


func _set_walk_mode(on: bool, at_xz = null) -> void:
	driving = false
	walk_mode = on
	if on:
		cam.set_process(false)
		var xz: Vector2 = at_xz if at_xz is Vector2 else Vector2(cam.global_position.x, cam.global_position.z)
		walker_pos = Vector3(xz.x, height_at(xz.x, xz.y), xz.y)
		if _walker_holder != null:
			_walker_holder.global_position = walker_pos
		if avatar_rig != null:
			var yaw_w: float = float(cam._yaw) if (cam != null and "_yaw" in cam) else 0.0
			avatar_rig.snap_yaw(yaw_w)
			avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw_w, false)
		_sync_walk_camera(true)
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, 0.0, false)
		cam.set_process(true)
		if cam.global_position.y - height_at(cam.global_position.x, cam.global_position.z) < 12.0:
			cam.global_position.y = height_at(cam.global_position.x, cam.global_position.z) + 180.0
		cam.speed = _auto_fly_speed(cam.global_position)


func _sync_walk_camera(snap: bool) -> void:
	if cam == null:
		return
	walker_pos.y = height_at(walker_pos.x, walker_pos.z)
	if _walker_holder != null:
		_walker_holder.global_position = walker_pos
	var yaw: float = float(cam._yaw) if "_yaw" in cam else 0.0
	var pitch: float = float(cam._pitch) if "_pitch" in cam else -0.18
	if snap and avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, yaw, false)
	if first_person:
		cam.global_position = walker_pos + Vector3(0.0, WALK_H, 0.0)
		cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
		var pivot := walker_pos + Vector3(0.0, 1.4, 0.0)
		var arm_p := clampf(pitch, -1.25, 0.35)
		var back := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, arm_p) * Vector3(0.0, 0.0, chase_dist)
		var want := pivot + back
		want.y = maxf(want.y, height_at(want.x, want.z) + 0.8)
		cam.global_position = want if snap else cam.global_position.lerp(want, 0.28)
		if cam.global_position.distance_squared_to(pivot) > 1e-3:
			cam.look_at(pivot, Vector3.UP)


func _toggle_ride_route() -> void:
	if driving:
		driving = false
		return
	var focus := Vector2(walker_pos.x, walker_pos.z) if walk_mode else Vector2(cam.global_position.x, cam.global_position.z)
	var best_pts: Array = []
	var best_idx := 0
	var best_d := INF
	for r in meta.get("routes", []):
		if not (r is Dictionary) or bool(r.get("underground", false)):
			continue
		var pts: Array = r.get("px", [])
		for i in pts.size():
			var p: Array = pts[i]
			var wx := _px_x(float(p[0]))
			var wz := _px_z(float(p[1]))
			var d := focus.distance_to(Vector2(wx, wz))
			if d < best_d:
				best_d = d
				best_pts = pts
				best_idx = i
	if best_pts.size() < 2:
		return
	_ride_pts.clear()
	for i in range(best_idx, best_pts.size()):
		var p: Array = best_pts[i]
		var wx := _px_x(float(p[0]))
		var wz := _px_z(float(p[1]))
		_ride_pts.append(Vector3(wx, height_at(wx, wz), wz))
	if _ride_pts.size() < 2:
		_ride_pts.clear()
		for i in range(best_idx, -1, -1):
			var p2: Array = best_pts[i]
			var wx2 := _px_x(float(p2[0]))
			var wz2 := _px_z(float(p2[1]))
			_ride_pts.append(Vector3(wx2, height_at(wx2, wz2), wz2))
	if _ride_pts.size() >= 2:
		_set_walk_mode(true, Vector2(_ride_pts[0].x, _ride_pts[0].z))
		_ride_i = 1
		driving = true


func _raycast_terrain(screen_pos: Vector2) -> Dictionary:
	if cam == null or not cam.is_inside_tree():
		return {}
	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var prev_t := 2.0
	var prev_above := ro.y - height_at(ro.x, ro.z)
	var max_d := clampf((absf(ro.y) + 6000.0) * 18.0, 25000.0, 480000.0)
	for s in range(1, 96):
		var t := 2.0 + pow(float(s) / 95.0, 2.15) * max_d
		var pt := ro + rd * t
		if pt.x < 0.0 or pt.z < 0.0 or pt.x > float(_nx - 1) * _m or pt.z > float(_nz - 1) * _m:
			prev_t = t
			continue
		var gh := height_at(pt.x, pt.z)
		var above := pt.y - gh
		if above <= 0.0 and prev_above > 0.0:
			var lo := prev_t
			var hi := t
			for _b in 10:
				var mid := 0.5 * (lo + hi)
				var mp := ro + rd * mid
				if mp.y <= height_at(mp.x, mp.z):
					hi = mid
				else:
					lo = mid
			var hp := ro + rd * hi
			hp.y = height_at(hp.x, hp.z)
			return {"pos": hp, "dist": hi}
		prev_above = above
		prev_t = t
	return {}


func _place_pin(pos: Vector3) -> void:
	_has_pin = true
	_pin_pos = pos
	_pin_node.position = pos
	_pin_node.visible = true
	_refresh_pois()


func _on_pin_action(act: String) -> void:
	if not _has_pin:
		return
	if act == "fly":
		var eye := _clear_sight_eye(_pin_pos + Vector3(0.0, 650.0, 1400.0), _pin_pos, 40.0)
		walk_mode = false
		cam.set_process(true)
		cam.call("look_from", eye, _pin_pos)
		cam.speed = _auto_fly_speed(eye)
	elif act == "walk":
		_set_walk_mode(true, Vector2(_pin_pos.x, _pin_pos.z))
	elif act == "clear":
		_has_pin = false
		_pin_node.visible = false
		_refresh_pois()


func _on_tool_changed(t: String) -> void:
	_inspect_locked = false
	if t == "inspect":
		ui.set_detail_text("REGIONAL & BIOME INSPECTOR (hover or click)", "Move cursor over the Catch, Bowl, lakes, settlements or routes to inspect.")
	elif t == "poly":
		_update_poly_ui()


func _inspect_at(screen_pos: Vector2) -> String:
	var obj_roots: Array = [flora, rocks, landforms, _pins]
	if network != null and network.stops_node != null:
		obj_roots.append(network.stops_node)
	if network != null and network.compounds_node != null:
		obj_roots.append(network.compounds_node)
	var obj_pick := KratorObjectInspector.pick(get_viewport(), cam, screen_pos, obj_roots, {"max_dist": 2500.0})
	var obj_prefix := ""
	if bool(obj_pick.get("hit", false)) and not bool(obj_pick.get("is_ground", false)):
		obj_prefix = "Object:   %s\nTags:     %s\nStatus:   %s\n" % [
			str(obj_pick.get("name", "")), str(obj_pick.get("tags", "")), str(obj_pick.get("status", ""))
		]
	var hit := _raycast_terrain(screen_pos)
	if hit.is_empty():
		return obj_prefix if obj_prefix != "" else "Sky / Horizon (no terrain under cursor)"
	var p: Vector3 = hit["pos"]
	var dist := float(hit["dist"])
	var bpx: Array = meta.get("box_px", [0, 0, 0, 0])
	var px := p.x / _m + float(bpx[0])
	var pz := p.z / _m + float(bpx[1])
	var ix := clampi(int(roundf(p.x / _m)), 0, _nx - 1)
	var iz := clampi(int(roundf(p.z / _m)), 0, _nz - 1)
	var idx := iz * _nx + ix
	var rmm := _rain_mm[idx]
	var wm := _wmask_smooth[idx]
	var wlv := _wlevels[idx]
	var lforms: Array = meta.get("landforms", ["none"])
	var g_id := int(_geol_idx[idx]) if idx < _geol_idx.size() else 0
	var lfam := String(lforms[g_id]) if g_id < lforms.size() else "none"
	var wid := String(fx._kind) if (fx != null and "_kind" in fx) else "clear"
	var hr := fposmod(minute / 60.0, 24.0)
	var tc := network.temp_at_px(px, pz, p.y, wid, hr, minute / 1440.0) if network != null else _temp_c[idx]
	var hz := KratorCatchBowlNetwork.evaluate_hazards(meta, px, pz, p.y, tc, wid, float(fx._now().get("wind", 1.0)) if fx != null else 1.0)

	var biome := "Hyper-arid Desert Basin"
	if wm > 0.50:
		biome = "Great Bowl Hypersaline Salt Lake (WL %.0f m)" % wlv if wlv < -350.0 else "Highland Cirque Tarn / Graben Lake (WL %.0f m)" % wlv
	elif rmm >= 1050.0 and _temp_c[idx] >= 15.0:
		biome = "Mantis Socotran Monsoon Forest"
	elif rmm >= 780.0 and _temp_c[idx] >= 14.0:
		biome = "Mantis Golden-Olive Savanna Woodland"
	elif p.y < -850.0:
		biome = "Bowl Halite Salt Playa & Sabkha"
	elif p.y > 5500.0:
		biome = "High Wind-Scoured Outer Wall / Neve"
	elif p.y > 2400.0:
		biome = "Bedrock Scarp & Canyon Bench"

	# Nearest named settlement or stop (never naming ancient_ruin Hub 01!)
	var near_str := ""
	var best_km := 35.0
	var off: Array = meta.get("origin_offset_m", [0, 0])
	for s in meta.get("sites", []):
		if not (s is Dictionary) or bool(s.get("ancient_ruin", false)):
			continue
		var d_km := Vector2(p.x - (float(s["x"]) - float(off[0])), p.z - (float(s["z"]) - float(off[1]))).length() / 1000.0
		if d_km < best_km:
			best_km = d_km
			near_str = "Settlement: %s (%s, %.1f km away)" % [String(s.get("name", "")), String(s.get("type", "site")), d_km]
	for sp in meta.get("stops", []):
		if sp is Dictionary:
			var d_km2 := Vector2(p.x - _px_x(float(sp["px"])), p.z - _px_z(float(sp["py"]))).length() / 1000.0
			if d_km2 < best_km:
				best_km = d_km2
				near_str = "Stop: %s (%s, %.1f km away)" % [String(sp.get("name", "")), String(sp.get("kind", "stop")), d_km2]

	var doses: Dictionary = hz["doses"]
	var haz_parts := PackedStringArray()
	for dk in doses.keys():
		haz_parts.append("%s %.0f%%" % [String(dk), float(doses[dk]) * 100.0])
	var lines := PackedStringArray()
	lines.append("Biome:    %s   (geology: %s)" % [biome, lfam])
	lines.append("Coords:   x %.0f   y %.0f   z %.0f m   (px %.1f, %.1f | %.1f km away)" % [p.x, p.y, p.z, px, pz, dist / 1000.0])
	lines.append("Climate:  rain %.0f mm/yr   air %+.1f °C   %.2f atm   hazards: %s" % [
		rmm, float(hz["temp_c"]), float(hz["atm"]), (", ".join(haz_parts) if not haz_parts.is_empty() else "none")])
	if near_str != "":
		lines.append("Nearest:  %s" % near_str)
	return obj_prefix + "\n".join(lines)


func _redraw_poly() -> void:
	_poly_imm.clear_surfaces()
	if _poly_pts.size() < 2:
		return
	_poly_imm.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for pt in _poly_pts:
		_poly_imm.surface_set_color(Color(0.38, 0.92, 1.0))
		_poly_imm.surface_add_vertex(pt + Vector3(0.0, 35.0, 0.0))
	if _poly_pts.size() >= 3:
		_poly_imm.surface_set_color(Color(0.38, 0.92, 1.0, 0.65))
		_poly_imm.surface_add_vertex(_poly_pts[0] + Vector3(0.0, 35.0, 0.0))
	_poly_imm.surface_end()


func _update_poly_ui() -> void:
	_redraw_poly()
	if _poly_pts.is_empty():
		ui.set_detail_text("POLYGON & DISTANCE MEASURE (P)", "Left-click terrain points to measure distance (km / m) & area.", true)
		return
	var perim := 0.0
	for i in range(1, _poly_pts.size()):
		perim += _poly_pts[i - 1].distance_to(_poly_pts[i])
	var area_m2 := 0.0
	if _poly_pts.size() >= 3:
		for i in _poly_pts.size():
			var a := _poly_pts[i]
			var b := _poly_pts[(i + 1) % _poly_pts.size()]
			area_m2 += a.x * b.z - b.x * a.z
		area_m2 = absf(area_m2) * 0.5
	var txt := "Vertices: %d   |   Path length: %.2f km (%.0f m)" % [_poly_pts.size(), perim / 1000.0, perim]
	if _poly_pts.size() >= 3:
		txt += "\nClosed footprint area: %.2f km²" % (area_m2 / 1000000.0)
	ui.set_detail_text("POLYGON & DISTANCE MEASURE (P)", txt, true)


func _on_poly_action(act: String) -> void:
	if act == "undo" and not _poly_pts.is_empty():
		_poly_pts.pop_back()
		_update_poly_ui()
	elif act == "clear":
		_poly_pts.clear()
		_update_poly_ui()
	elif act == "copy" and not _poly_pts.is_empty():
		var arr := []
		for p in _poly_pts:
			arr.append([snappedf(p.x, 1.0), snappedf(p.z, 1.0)])
		DisplayServer.clipboard_set(JSON.stringify(arr))
		ui.flash_copied("Copied Poly!")


func _copy_camera_view() -> void:
	if cam == null:
		return
	var p := cam.global_position
	var f := -cam.global_transform.basis.z
	var bpx: Array = meta.get("box_px", [0, 0, 0, 0])
	var doc := {
		"eye": [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)],
		"px": [snappedf(p.x / _m + float(bpx[0]), 0.1), snappedf(p.z / _m + float(bpx[1]), 0.1)],
		"look": [snappedf(p.x + f.x * 2000.0, 0.1), snappedf(p.y + f.y * 2000.0, 0.1), snappedf(p.z + f.z * 2000.0, 0.1)],
		"weather": String(fx._kind) if (fx != null and "_kind" in fx) else "clear",
		"hour": snappedf(fposmod(minute / 60.0, 24.0), 0.05),
	}
	DisplayServer.clipboard_set(JSON.stringify(doc))
	ui.flash_copied("Copied View!")


func _copy_xz() -> void:
	var p := _pin_pos if _has_pin else cam.global_position
	DisplayServer.clipboard_set("%.1f, %.1f" % [p.x, p.z])
	ui.flash_copied("Copied XZ!")


func _on_map_clicked(xz: Vector2, shift: bool, _rec: Dictionary) -> void:
	if cam == null:
		return
	if shift:
		_set_walk_mode(true, xz)
		return
	walk_mode = false
	cam.set_process(true)
	var p := cam.global_position
	var agl := clampf(p.y - height_at(p.x, p.z), 450.0, 14000.0)
	var f := -cam.global_transform.basis.z
	var flat := Vector2(f.x, f.z)
	if flat.length() < 0.01:
		flat = Vector2(0, -1)
	flat = flat.normalized()
	var g := height_at(xz.x, xz.y)
	var eye := _clear_sight_eye(Vector3(xz.x - flat.x * agl * 2.0, g + agl, xz.y - flat.y * agl * 2.0), Vector3(xz.x, g, xz.y), 90.0)
	cam.call("look_from", eye, Vector3(xz.x, g, xz.y))
	cam.speed = _auto_fly_speed(eye)


func _update_minimap(dt: float) -> void:
	if ui == null or ui.minimap == null or not ui.minimap_panel.visible or cam == null:
		return
	var p := cam.global_position
	var f := -cam.global_transform.basis.z
	ui.minimap.set_viewer(Vector2(p.x, p.z), Vector2(f.x, f.z))
	_map_tt += dt
	if _map_tt >= 0.25 and network != null:
		_map_tt = 0.0
		var dots: Array = []
		for tr in network._trains:
			var mi = tr.get("node")
			if mi is Node3D and is_instance_valid(mi):
				var q: Vector3 = (mi as Node3D).global_position
				var rangers := str(tr.get("round_id", "")).to_lower().contains("ranger")
				dots.append({"x": q.x, "z": q.z, "col": Color(0.55, 0.85, 1.0) if rangers else Color(1.0, 0.78, 0.30), "r": 3.0})
		ui.minimap.dynamic_dots = dots


func _note(k: String) -> String:
	for w in meta.get("weather", []):
		if String(w.get("id", "")) == k:
			return String(w.get("note", ""))
	return ""


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and mb.double_click:
				var dhit := _raycast_terrain(mb.position)
				if not dhit.is_empty():
					if mb.shift_pressed:
						var dp: Vector3 = dhit["pos"]
						_set_walk_mode(true, Vector2(dp.x, dp.z))
					else:
						_place_pin(dhit["pos"])
					get_viewport().set_input_as_handled()
					return
			if mb.pressed:
				_drag_btn = 1
				_drag_moved = 0.0
			else:
				if _drag_btn == 1 and _drag_moved < 6.0 and ui != null:
					if ui.active_tool != "":
						var thit := _raycast_terrain(mb.position)
						if ui.active_tool == "pin" and not thit.is_empty():
							_place_pin(thit["pos"])
						elif ui.active_tool == "inspect":
							_inspect_locked = not _inspect_locked
							ui.set_detail_text("REGIONAL INSPECTOR %s" % ("[LOCKED — click to unlock]" if _inspect_locked else "(hover or click)"), _inspect_at(mb.position))
							if ui.status_window != null:
								ui.status_window.show_status(KratorWorldInspector.inspect_click(self, cam, mb.position, true), ui.chrome_visible)
						elif ui.active_tool == "poly" and not thit.is_empty():
							_poly_pts.append(thit["pos"])
							_update_poly_ui()
					elif ui.status_window != null:
						var cb_card := KratorWorldInspector.inspect_click(self, cam, mb.position, true)
						if cb_card.is_empty():
							ui.status_window.clear_selection()
						else:
							ui.status_window.show_status(cb_card, ui.chrome_visible)
				_drag_btn = 0
		elif walk_mode and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var z_in := mb.button_index == MOUSE_BUTTON_WHEEL_UP
			if first_person and not z_in:
				first_person = false
				chase_dist = 3.5
			else:
				chase_dist = clampf(chase_dist + (-1.5 if z_in else 1.5), 1.6, 45.0)
				if z_in and chase_dist <= 1.7:
					first_person = true
			_sync_walk_camera(false)
			get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		_last_mouse = mm.position
		if _drag_btn != 0:
			_drag_moved += mm.relative.length()
		if ui != null and ((ui.active_tool == "inspect" and not _inspect_locked) or Input.is_key_pressed(KEY_ALT)):
			var itxt := _inspect_at(mm.position)
			if ui.active_tool == "inspect" and not _inspect_locked:
				ui.set_detail_text("REGIONAL & OBJECT INSPECTOR (click to lock)", itxt)
			if not itxt.begins_with("Sky /"):
				var tlines := itxt.split("\n", false)
				var tip_arr := PackedStringArray()
				for ti: int in mini(3, tlines.size()):
					tip_arr.append(tlines[ti].strip_edges())
				ui.set_tooltip("\n".join(tip_arr), mm.position)
			else:
				ui.hide_tooltip()
		elif ui != null and ui.active_tool != "inspect":
			ui.hide_tooltip()
	elif e is InputEventKey and e.pressed and not e.echo:
		var ke := e as InputEventKey
		var kc := ke.keycode
		var ks := KratorAtmosFx.order()
		var n := kc - KEY_1
		if n >= 0 and n < ks.size():
			_select_weather(ks[n])
		elif kc == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif kc == KEY_H or kc == KEY_F1:
			if ui != null:
				ui.set_chrome_visible(not ui.chrome_visible)
		elif kc == KEY_M and ui != null:
			ui.toggle_minimap()
		elif kc == KEY_F:
			if ke.shift_pressed and _has_pin:
				_on_pin_action("walk")
			else:
				_set_walk_mode(not walk_mode)
		elif kc == KEY_V and walk_mode:
			first_person = not first_person
			_sync_walk_camera(true)
		elif kc == KEY_G:
			if _has_pin:
				_on_pin_action("fly")
			else:
				_set_walk_mode(true, Vector2(cam.global_position.x, cam.global_position.z))
		elif kc == KEY_C and ui != null:
			ui._set_tool_ui("" if ui.active_tool == "pin" else "pin")
		elif kc == KEY_I and ui != null:
			ui._set_tool_ui("" if ui.active_tool == "inspect" else "inspect")
		elif kc == KEY_P and ui != null:
			ui._set_tool_ui("" if ui.active_tool == "poly" else "poly")
		elif kc == KEY_Z and ui != null and ui.active_tool == "poly":
			_on_poly_action("undo")
		elif kc == KEY_R:
			_toggle_ride_route()
		elif kc == KEY_E and network != null:
			_interact_nearest()
		elif kc == KEY_U and network != null and network.under_routes_node != null:
			network.under_routes_node.visible = not network.under_routes_node.visible
			if _btn_bores != null:
				_btn_bores.button_pressed = network.under_routes_node.visible
		elif kc == KEY_O and network != null and network.outlaws_node != null:
			network.outlaws_node.visible = not network.outlaws_node.visible
			if _btn_outlaws != null:
				_btn_outlaws.button_pressed = network.outlaws_node.visible
		elif kc == KEY_SPACE and network != null:
			_toggle_traffic_pause()
		elif kc == KEY_BRACKETLEFT:
			minute = fposmod(minute - 30.0, 1440.0 * 365.0)
			_update_sky_clock(0.0)
		elif kc == KEY_BRACKETRIGHT:
			minute = fposmod(minute + 30.0, 1440.0 * 365.0)
			_update_sky_clock(0.0)


## E (and the Shortcuts menu): the nearest network node ahead is dealt with
func _interact_nearest() -> void:
	if network == null:
		return
	var v_pos := walker_pos if walk_mode else cam.global_position
	var f_vec := -cam.global_transform.basis.z
	var f_xz := Vector2(f_vec.x, f_vec.z).normalized() if Vector2(f_vec.x, f_vec.z).length_squared() > 1e-4 else Vector2.ZERO
	network.interact_nearest(v_pos, f_xz, ui)


## Space (and the Shortcuts menu): the traffic network's simulation stopped or started
func _toggle_traffic_pause() -> void:
	if network != null:
		network.paused = not network.paused


func _update_sky_clock(dt: float) -> void:
	if clock_rate > 0.0 and dt > 0.0:
		minute += dt * clock_rate * KGamePace.game_min_per_s()    # (one game day for every scene, clock.day_real_min real minutes at 1x (the Sim master's ruling, 2026-12-04; KGamePace reads it); clock_rate the step)
	if sky_node != null:
		var hr := fposmod(minute, 1440.0) / 60.0
		var day_off := floorf(minute / 1440.0)
		sky_node.hour = hr
		sky_node.day = 75.0 + day_off
		if cam != null:
			var bpx: Array = meta.get("box_px", [0, 0, 0, 0])
			sky_node.site_px = Vector2(cam.global_position.x / _m + float(bpx[0]), cam.global_position.z / _m + float(bpx[1]))
		sky_node._t += dt
		sky_node._update()
		var atm_node := get_node_or_null("/root/Atmos")
		if atm_node != null:
			atm_node.hour = hr
			if sun != null:
				atm_node.sun_dir = sun.global_transform.basis.z.normalized()
			if fx != null:
				atm_node.wind_scale = float(fx._now().get("wind", 1.0))


func _step_walk(dt: float) -> void:
	if not walk_mode or cam == null:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, 0.0, false)
		return
	var dir := Vector3.ZERO
	if driving and _ride_i < _ride_pts.size():
		while _ride_i < _ride_pts.size():
			var wp := _ride_pts[_ride_i]
			var d2 := Vector2(wp.x - walker_pos.x, wp.z - walker_pos.z)
			if d2.length() > maxf(30.0, 85.0 * speed_mul * dt * 2.0):
				dir = Vector3(d2.x, 0.0, d2.y).normalized()
				cam._yaw = atan2(-dir.x, -dir.z)
				break
			_ride_i += 1
		if _ride_i >= _ride_pts.size():
			driving = false
	else:
		var iv := Vector2.ZERO
		if Input.is_key_pressed(KEY_A): iv.x -= 1.0
		if Input.is_key_pressed(KEY_D): iv.x += 1.0
		if Input.is_key_pressed(KEY_W): iv.y -= 1.0
		if Input.is_key_pressed(KEY_S): iv.y += 1.0
		var yaw: float = float(cam._yaw) if "_yaw" in cam else 0.0
		if iv.length_squared() > 0.0:
			dir = (Basis(Vector3.UP, yaw) * Vector3(iv.x, 0.0, iv.y)).normalized()
	var sprinting := Input.is_key_pressed(KEY_SHIFT) or driving
	var road_bonus := 1.0 if driving else _catch_bowl_road_speed_at(walker_pos.x, walker_pos.z)
	var spd := (85.0 if driving else 12.0 * road_bonus) * speed_mul * (5.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	if hazard_world == null:
		hazard_world = KHazardWorld.attach(self, self)
	if not driving:
		var hzd := hazard_world.step(dt, walker_pos)
		spd *= float(hzd["speed"])
		walker_pos += (hzd["pull"] as Vector3) * dt
	walker_pos += dir * (spd * dt)
	walker_pos.x = clampf(walker_pos.x, 0.0, float(_nx - 1) * _m)
	walker_pos.z = clampf(walker_pos.z, 0.0, float(_nz - 1) * _m)
	_sync_walk_camera(false)
	if avatar_rig != null:
		var cur_yaw: float = float(cam._yaw) if "_yaw" in cam else 0.0
		avatar_rig.sync_walker(dt, true, first_person, dir * spd, cur_yaw, sprinting)


func _parse_shot_batch(spec: String) -> void:
	_shot_batch.clear()
	for raw_item: String in spec.split(";"):
		var item := raw_item.strip_edges()
		if item == "" or not item.contains(">"):
			continue
		var kv := item.split(">")
		var lhs := kv[0].strip_edges()
		var out_path := kv[1].strip_edges()
		if lhs.begins_with("view="):
			_shot_batch.append({"mode": "view", "view": lhs.substr(5), "out": out_path})
		else:
			var cp := lhs.split(",")
			if cp.size() >= 5:
				var d := {
					"mode": "cam",
					"x": float(cp[0]),
					"y": float(cp[1]),
					"z": float(cp[2]),
					"yaw": float(cp[3]),
					"pitch": float(cp[4]),
					"agl": float(cp[5]) if cp.size() >= 6 else -99999.0,
					"out": out_path,
				}
				_shot_batch.append(d)


func _apply_batch_item(d: Dictionary) -> void:
	if cam == null:
		return
	var eye_p := cam.global_position
	if String(d.get("mode", "")) == "view":
		var vkey := String(d.get("view", "")).to_lower()
		if VIEWS.has(vkey):
			var v: Dictionary = VIEWS[vkey]
			var e: Vector3 = v["eye"]
			var t: Vector3 = v["at"]
			var ex := _px_x(e.x)
			var ez := _px_z(e.y)
			var tx := _px_x(t.x)
			var tz := _px_z(t.y)
			var vup := float(v["up"])
			eye_p = Vector3(ex, height_at(ex, ez) + vup, ez)
			var tgt_p := Vector3(tx, height_at(tx, tz), tz)
			cam.call("look_from", eye_p, tgt_p)
			walker_pos = Vector3(tx, tgt_p.y, tz)
	else:
		var cx := float(d["x"])
		var cy := float(d["y"])
		var cz := float(d["z"])
		var agl_v := float(d["agl"])
		if agl_v > -9000.0:
			cy = height_at(cx, cz) + agl_v
		var yr := deg_to_rad(float(d["yaw"]))
		var pr := deg_to_rad(float(d["pitch"]))
		var fwd := Vector3(cos(pr) * sin(yr), sin(pr), -cos(pr) * cos(yr)).normalized()
		eye_p = Vector3(cx, cy, cz)
		cam.call("look_from", eye_p, eye_p + fwd * 1000.0)
		walker_pos = Vector3(cx, height_at(cx, cz), cz)
	cam.speed = _auto_fly_speed(eye_p)
	_fit_clip()
	_update_sky_clock(0.0)
	if flora != null:
		flora.rebuild_now(eye_p)
	if grass != null:
		grass.call("rebuild_now", eye_p)
	if rocks != null:
		rocks._rebuild(eye_p)
	if landforms != null:
		landforms._rebuild(eye_p)
		landforms._rebuild_gills_pipes(eye_p)
	if network != null:
		network._process(0.0)
	_cull_pins()
	_shot_frames = 0


func _shot_tick() -> void:
	if not _shot_batch.is_empty():
		_shot_frames += 1
		var fb := flora != null and flora.is_busy()
		var gb := grass != null and bool(grass.call("is_busy"))
		if _shot_frames >= 36 and (not fb and not gb or _shot_frames >= 110):
			var cur_out := String(_shot_batch[_shot_batch_idx]["out"])
			var img_b := get_viewport().get_texture().get_image()
			# an absolute path (a drive letter or a leading /) is saved as given; a relative one under the project, as before
			var dest := cur_out if cur_out.is_absolute_path() else "res://" + cur_out
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest.get_base_dir()))
			img_b.save_png(dest)
			print("saved batch [%d/%d] %s" % [_shot_batch_idx + 1, _shot_batch.size(), cur_out])
			_shot_batch_idx += 1
			if _shot_batch_idx >= _shot_batch.size():
				get_tree().quit()
			else:
				_apply_batch_item(_shot_batch[_shot_batch_idx])
		return
	if _shot == "":
		return
	_shot_frames += 1
	var flora_busy := flora != null and flora.is_busy()
	var grass_busy := grass != null and bool(grass.call("is_busy"))
	if _shot_frames >= 55 and (not flora_busy and not grass_busy or _shot_frames >= 140):
		var img := get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _shot.get_base_dir()))
		img.save_png("res://" + _shot)
		print("saved ", _shot)
		get_tree().quit()


func _cull_pins() -> void:
	if _pins == null or cam == null or fx == null or not _builds_vis:
		return
	var reach: float = float(fx.row().get("visibility_km", 200.0)) * 1000.0 * 1.6
	var eye := cam.global_position
	for c in _pins.get_children():
		var n := c as Node3D
		if n:
			var d := eye.distance_to(n.global_position)
			var min_pin_d := 1800.0 if (n is Label3D) else 4200.0
			n.visible = d <= reach and d > min_pin_d


func _catch_bowl_road_speed_at(wx: float, wz: float) -> float:
	var best_mul := 1.0
	var off: Array = meta.get("origin_offset_m", [0, 0])
	var ox := float(off[0]) if off.size() >= 1 else 0.0
	var oz := float(off[1]) if off.size() >= 2 else 0.0
	var q := Vector2(wx, wz)
	for r_v: Variant in (meta.get("routes", []) as Array):
		if not (r_v is Dictionary):
			continue
		var rd: Dictionary = r_v
		if bool(rd.get("underground", false)) or str(rd.get("mode", "")).contains("under"):
			continue
		var cls := str(rd.get("class", rd.get("kind", "trail"))).to_lower()
		var mul := 1.22 if (cls.contains("highway") or cls.contains("ancient")) else (1.15 if (cls.contains("road") or cls.contains("caravan")) else 1.08)
		if mul <= best_mul:
			continue
		var reach := 180.0 if mul >= 1.20 else (130.0 if mul >= 1.14 else 90.0)
		var pts: Array = rd.get("pts", [])
		for i in range(1, pts.size()):
			var a := Vector2(float((pts[i - 1] as Array)[0]) - ox, float((pts[i - 1] as Array)[1]) - oz)
			var b := Vector2(float((pts[i] as Array)[0]) - ox, float((pts[i] as Array)[1]) - oz)
			var ab := b - a
			var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
			if q.distance_to(a + ab * t) <= reach:
				best_mul = mul
				break
	return best_mul


func _fit_clip() -> void:
	if cam == null:
		return
	var p := cam.global_position
	var g := height_at(p.x, p.z)
	if not walk_mode and p.y < g + 0.85:
		cam.global_position.y = g + 0.85
		p = cam.global_position
	var up: float = maxf(0.85, p.y - g)
	var n: float = 0.22 if (walk_mode or up < 14.0) else clampf(up * 0.02, 0.35, 120.0)
	cam.near = n
	# Forward+ / Mobile use Reversed-Z float32 depth: keep the full 900 km far plane even at AGL 2 m so basin rims never cut off!
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		cam.far = clampf(n * 90000.0, 260000.0, 900000.0)
	else:
		cam.far = 900000.0


func _sync_ui_telemetry() -> void:
	if ui == null or cam == null or fx == null:
		return
	ui._syncing = true
	var hr := fposmod(minute, 1440.0) / 60.0
	ui.title_lbl.text = "KRATOR HOST — CATCH & THE BOWL"
	ui.btn_walk.button_pressed = walk_mode
	ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
	ui.btn_fp.disabled = not walk_mode
	ui.btn_fp.button_pressed = first_person
	ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
	ui.btn_ride.button_pressed = driving
	ui.btn_gi.button_pressed = _gi_on
	ui.btn_fly_pin.disabled = not _has_pin
	ui.btn_walk_pin.disabled = not _has_pin
	ui.btn_clr_pin.disabled = not _has_pin
	if not ui.hour_slider.has_focus():
		ui.hour_slider.value = hr
	ui.clock_lbl.text = "D%d %02d:%02d" % [int(minute / 1440.0) + 1, int(hr), int(fmod(minute, 60.0))]
	ui._select_rate_btn(clock_rate)
	ui._syncing = false
	_sync_weather_btns()

	var p := cam.global_position
	var g := height_at(p.x, p.z)
	var f := -cam.global_transform.basis.z
	var yaw_deg := fposmod(rad_to_deg(atan2(f.x, -f.z)), 360.0)
	var pitch_deg := rad_to_deg(asin(clampf(f.y, -1.0, 1.0)))
	var bpx: Array = meta.get("box_px", [0, 0, 0, 0])
	var px := int(round(p.x / _m)) + int(bpx[0])
	var pz := int(round(p.z / _m)) + int(bpx[1])
	var ix := clampi(int(roundf(p.x / _m)), 0, _nx - 1)
	var iz := clampi(int(roundf(p.z / _m)), 0, _nz - 1)
	var rmm := _rain_mm[iz * _nx + ix] if _rain_mm.size() == _nx * _nz else 35.0
	var n := fx._now()
	var wid := String(fx._kind) if "_kind" in fx else "clear"
	var tc := network.temp_at_px(float(px), float(pz), g, wid, hr, minute / 1440.0) if network != null else 22.0
	var hz := KratorCatchBowlNetwork.evaluate_hazards(meta, float(px), float(pz), g, tc, wid, float(n["wind"]))
	var doses: Dictionary = hz["doses"]
	var dparts := PackedStringArray()
	for dk in doses.keys():
		dparts.append("%s %.0f%%" % [String(dk), float(doses[dk]) * 100.0])
	var haz_txt := ", ".join(dparts) if not dparts.is_empty() else "none"
	var stalker_note := "  [hides a Stalker]" if bool(n["hides"]) else ""
	var mode_str := ("ROUTE AUTOPILOT" if driving else ("WALK 1st" if first_person else "WALK 3rd")) if walk_mode else ("FREE FLY (%.0f m/s)" % cam.speed)

	var lines := PackedStringArray()
	lines.append("Mode:    %s   |   %s (vis %.0f km)%s" % [mode_str, String(n["name"]), float(n["visibility_km"]), stalker_note])
	lines.append("Cam:     x %8.0f   y %6.0f   z %8.0f  (AGL %.0f m | px %d,%d)" % [p.x, p.y, p.z, p.y - g, px, pz])
	lines.append("Look:    yaw %5.1f°   pitch %+5.1f°   |   Ground %.0f m   rain %.0f mm" % [yaw_deg, pitch_deg, g, rmm])
	lines.append("Air:     %.2f atm  %+.0f °C   wind x%.2f   hazards: %s" % [float(hz["atm"]), float(hz["temp_c"]), float(n["wind"]), haz_txt])
	if _has_pin:
		lines.append("Pin:     x %8.0f   y %6.0f   z %8.0f  (%.1f km away)" % [_pin_pos.x, _pin_pos.y, _pin_pos.z, p.distance_to(_pin_pos) / 1000.0])
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var sim_str := " | day %.1f (%d trains)" % [network.sim_day, network._trains.size()] if network != null else ""
	lines.append("Perf:    %d FPS | %d draws | %.2fM tris%s" % [Engine.get_frames_per_second(), draws, float(prims) / 1000000.0, sim_str])
	ui.coords_lbl.text = "\n".join(lines)


func _process(dt: float) -> void:
	_update_sky_clock(dt)
	_step_walk(dt)
	_fit_clip()
	_cull_pins()
	if sun != null:
		var sdir := sun.global_transform.basis.z.normalized()
		if terrain_mat != null:
			terrain_mat.set_shader_parameter("sun_dir", sdir)
		if water_mat != null:
			water_mat.set_shader_parameter("sun_dir", sdir)
	_shot_tick()
	_update_minimap(dt)
	_sync_ui_telemetry()
