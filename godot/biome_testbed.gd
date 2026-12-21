# Walkable Godot 18-Biome Look-Dev Testbed Host (`res://biome_testbed.tscn` / `godot/biome_testbed.gd`).
# Reachable from `res://gallery.tscn` ("Biomes Testbed (18) ▾" header menu or "Biome Testbed" card).
# Features:
#   - Alphabetical Biome Name (A -> Z) -> Stations Navigation Drawer (`B` key or top-left button) across all 18 biomes
#   - Full `KratorWorld.build()` station import + seamless +-2.24 km `FarTerrain` & `FarWater` horizon continuation
#   - Upgraded PBR `biome_testbed_ground.gdshader` terrain shading with smooth normals, gully cavity AO, shore wetness & cliff strata
#   - 3D Wind-Animated Grass Sward (`biome_testbed_grass.gd`), 5-Stage Tree Growth Cohorts + Multi-Tier Understory
#     (`biome_testbed_understory.gd`), and Geological Landforms & Glacial Seracs (`biome_testbed_landforms.gd`)
#   - Grounded `CharacterBody3D` Walker (`F` Walk <-> Free-Fly, `V` 1st/3rd-person, `G` Drop Ground, `0.5x..4x` speed)
#   - `KratorSky` live Day/Dusk/Night sky clock, Pin (`C`), Inspector (`I`), Polygon/Distance (`P`), and NW-lit Minimap (`M`)
#   - CLI automation: `--biome=<id> --station=<id_or_idx> [--open-nav] [--hide-ui] [--hour=15.0] [--shot=<png>] [--shot-batch=<json>]`
extends Node3D

const SkyScript := preload("res://krator/sky.gd")
const WeatherControlScript := preload("res://krator/weather_control.gd")
const KitLighting := preload("res://krator/kit_lighting.gd")
const BiomeTestbedNav := preload("res://krator/biome_testbed_nav.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const GrassScript := preload("res://krator/biome_testbed_grass.gd")
const UnderstoryScript := preload("res://krator/biome_testbed_understory.gd")
const LandformsScript := preload("res://krator/biome_testbed_landforms.gd")
const XaStationLookScript := preload("res://xanadu/xa_station_look.gd")
const OvStationLookScript := preload("res://opalvalley/ov_station_look.gd")
const GhStationLookScript := preload("res://godshearth/gh_station_look.gd")
const RfStationLookScript := preload("res://rift/rf_station_look.gd")
const RrStationLookScript := preload("res://riftrim/rr_station_look.gd")
const MvgRegionLookScript := preload("res://mountain_volcano_glacier/mvg_region_look.gd")
const GvStationLookScript := preload("res://galvanic/gv_station_look.gd")
const LbStationLookScript := preload("res://labyrinth/lb_station_look.gd")
const CtStationLookScript := preload("res://catch_twins_bowl/ct_station_look.gd")
const TwStationLookScript := preload("res://catch_twins_bowl/tw_station_look.gd")
const BcRegionLookScript := preload("res://catch_twins_bowl/bc_region_look.gd")
const OhRegionLookScript := preload("res://oidong_highrift/oh_region_look.gd")
const TbRegionLookScript := preload("res://tectonic_basin/tb_region_look.gd")
const AeRegionLookScript := preload("res://arid_east/ae_region_look.gd")
const RsRegionLookScript := preload("res://ring_sea_hyperjungle/rs_region_look.gd")
const HlRegionLookScript := preload("res://highlands_lowlands/hl_region_look.gd")
const HgThermosynthScript := preload("res://hearths_gills/hg_thermosynth_and_gills.gd")
const CdRegionLookScript := preload("res://crater_drylands/cd_region_look.gd")
const SrRegionLookScript := preload("res://savannah_rim/sr_region_look.gd")
const RhVolcanicPassScript := preload("res://rheolith/rh_volcanic_pass.gd")
const VlLavaPassScript := preload("res://volcanic_lava/vl_lava_pass.gd")
const KrRegionLookScript := preload("res://korona/kr_region_look.gd")
const CbRegionLookScript := preload("res://clivobredos/cb_region_look.gd")
const PhRegionLookScript := preload("res://paintedhighlands/ph_region_look.gd")
const ArRegionLookScript := preload("res://arachnoids/ar_region_look.gd")
const ArOverlayPassScript := preload("res://arachnoids/ar_overlay_pass.gd")
const NwRegionLookScript := preload("res://neouterwall/nw_region_look.gd")
const NcRegionLookScript := preload("res://necanyons/nc_region_look.gd")
const TrRegionLookScript := preload("res://tiers/tr_region_look.gd")
const GcRegionLookScript := preload("res://greatchasm/gc_region_look.gd")
const RpRegionLookScript := preload("res://ricochetpeaks/rp_region_look.gd")
const GsRegionLookScript := preload("res://greenstep/gs_region_look.gd")
const NsRegionLookScript := preload("res://nsemiarid/ns_region_look.gd")
const DbRegionLookScript := preload("res://dambasins/db_region_look.gd")
const DbOverlayPassScript := preload("res://dambasins/db_overlay_pass.gd")
const ScRegionLookScript := preload("res://scablands/sc_region_look.gd")
const ScOverlayPassScript := preload("res://scablands/sc_overlay_pass.gd")
const NoRegionLookScript := preload("res://nwouterwall/no_region_look.gd")
const CutRegionLookScript := preload("res://cut/ct_region_look.gd")
const WrRegionLookScript := preload("res://western_region/wr_region_look.gd")
const NaRegionLookScript := preload("res://nw_arch_region/na_region_look.gd")
const OlRegionLookScript := preload("res://outlands_region/ol_region_look.gd")
const LxRegionLookScript := preload("res://leucoxene/lx_region_look.gd")
const BiRegionLookScript := preload("res://batteredisle/bi_region_look.gd")
const GpRegionLookScript := preload("res://godstep/gp_region_look.gd")
const AvRegionLookScript := preload("res://ancientsvalley/av_region_look.gd")
const McRegionLookScript := preload("res://matronscoast/mc_region_look.gd")
const ShRegionLookScript := preload("res://shroudhills/sh_region_look.gd")
const DdRegionLookScript := preload("res://doubledelta/dd_region_look.gd")
const EhRegionLookScript := preload("res://ehighlands/eh_region_look.gd")
const SpRegionLookScript := preload("res://springhollows/sp_region_look.gd")
const DpRegionLookScript := preload("res://deeps/dp_region_look.gd")
const AncientShipHulks := preload("res://krator/ancient_ship_hulks.gd")
const MicroFaunaScript := preload("res://krator/micro_fauna.gd")
const BT_GROUND_SHADER := preload("res://shaders/biome_testbed_ground.gdshader")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

var manifest: Dictionary = {}
var biomes: Array = []
var current_biome_id := "xanadu"
var current_station_id := "steppe"
var current_biome_rec: Dictionary = {}
var current_station_rec: Dictionary = {}

# Scene roots & visual passes
var sky: Node3D = null
var host_ui: KratorHostUI = null
## THE WEATHER TOGGLE (krator/weather_control.gd; the owner, 2026-12-14): N or the drop-down in the left panel; off by default
## so every shot and test draws what it drew before. --weather=off|live|clear|rain|storm|fog|snow|dust|ash starts with one
var weather_ctl: Node = null
var _cli_weather := "off"
var station_holder: Node3D = null
var world_root: Node3D = null
var far_terrain_root: Node3D = null
var sampler: RefCounted = null
var grass_pass: Node3D = null
var understory_pass: Node3D = null
var landform_pass: Node3D = null
var xa_station_pass: Node3D = null
var ov_station_pass: Node3D = null
var gh_station_pass: Node3D = null
var rf_station_pass: Node3D = null
var rr_station_pass: Node3D = null
var mvg_region_pass: Node3D = null
var gv_station_pass: Node3D = null
var lb_station_pass: Node3D = null
var ct_station_pass: Node3D = null
var tw_station_pass: Node3D = null
var bc_region_pass: Node3D = null
var oh_region_pass: Node3D = null
var tb_region_pass: Node3D = null
var ae_region_pass: Node3D = null
var rs_region_pass: Node3D = null
var hl_region_pass: Node3D = null
var hg_thermosynth_pass: Node3D = null
var cd_region_pass: Node3D = null
var sr_region_pass: Node3D = null
var rh_volcanic_pass: Node3D = null
var vl_lava_pass: Node3D = null
var kr_region_pass: Node3D = null
var cb_region_pass: Node3D = null
var ph_region_pass: Node3D = null
var ar_region_pass: Node3D = null
var ar_overlay_pass: Node3D = null
var nw_region_pass: Node3D = null
var nc_region_pass: Node3D = null
var tr_region_pass: Node3D = null
var gc_region_pass: Node3D = null
var rp_region_pass: Node3D = null
var gs_region_pass: Node3D = null
var ns_region_pass: Node3D = null
var db_region_pass: Node3D = null
var db_overlay_pass: Node3D = null
var sc_region_pass: Node3D = null
var sc_overlay_pass: Node3D = null
var no_region_pass: Node3D = null
var cut_region_pass: Node3D = null
var wr_region_pass: Node3D = null
var na_region_pass: Node3D = null
var ol_region_pass: Node3D = null
var lx_region_pass: Node3D = null
var bi_region_pass: Node3D = null
var gp_region_pass: Node3D = null
var av_region_pass: Node3D = null
var mc_region_pass: Node3D = null
var sh_region_pass: Node3D = null
var dd_region_pass: Node3D = null
var eh_region_pass: Node3D = null
var sp_region_pass: Node3D = null
var dp_region_pass: Node3D = null
var underwater_fx: KratorUnderwaterFx = null
var dive_bar: HBoxContainer = null
var dive_btns: Dictionary = {}
var dive_telemetry_lbl: Label = null
var _cli_ar_overlay := false
var _cli_db_overlay := false
var _cli_sc_overlay := false
var micro_fauna_pass: Node3D = null
var _dirty_passes := {}
var _core_terrain_mat: ShaderMaterial = null
var _core_world_uv_fit := Vector4.ZERO
var _core_clamp_map_uv := false

# Layer visibility state
var exported_flora_visible := true
var grass_visible := true
var cohorts_visible := true
var understory_visible := true
var landforms_visible := true
var micro_fauna_visible := true
var sdfgi_on := false
var clock_rate := 0.0

# Walker & Camera
var walker: CharacterBody3D = null
var hazard_world: KHazardWorld = null       # the station's hazards, live for the walker (krator/hazard/khazard_world.gd)
var walker_mesh: MeshInstance3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D = null
var walk_mode := false
var first_person := true
var speed_mult := 1.0
var yaw := 0.0
var pitch := -0.10
var tp_dist := 5.5
var _vel_y := 0.0
var _dragging_look := false
var _dragging_pan := false
var _press_pos := Vector2.ZERO

# Pin & Polygon tools
var has_pin := false
var pin_pos := Vector3.ZERO
var pin_node: Node3D = null
var poly_pts: Array[Vector3] = []
var poly_node: Node3D = null

# Testbed Nav Drawer & HUD labels
var nav_drawer: Dictionary = {}
var btn_nav_drawer: Button = null
var station_info_lbl: Label = null
var pass_btns := {}

# CLI / Screenshot / Batch-render state
var _cli_hour := -1.0
var _init_hide_ui := false
var _init_open_nav := false
var _shot_path := ""
var _shot_frames := 0
var _batch_jobs: Array = []
var _batch_idx := -1
var _station_pois: Array = []
var _atm_clock := 0.0
var _sculpted_core_y := PackedFloat32Array()
var _sculpted_core_v_at := PackedInt32Array()
var _far_grid_y := PackedFloat32Array()
var _far_grid_dims := Vector2i.ZERO
var _far_grid_origin_step := Vector3.ZERO


func _ready() -> void:
	KratorGroundLayers.ensure_s4()
	manifest = BiomeTestbedNav.load_manifest()
	biomes = manifest.get("biomes", []) if manifest.get("biomes") is Array else []
	_parse_startup_context()
	_setup_sky()
	_setup_walker_and_camera()
	_setup_markers()
	_setup_passes()
	_setup_ui()
	_setup_weather()

	if not _batch_jobs.is_empty():
		_batch_idx = 0
		_apply_batch_job(_batch_jobs[0])
	else:
		load_station(current_biome_id, current_station_id)
		if _cli_hour >= 0.0:
			sky.hour = fposmod(_cli_hour, 24.0)
			sky._update()
		if _init_hide_ui and host_ui != null:
			host_ui.set_chrome_visible(false)
			if _shot_path != "":
				host_ui.visible = false
		if _init_open_nav:
			toggle_nav_drawer(true)


## the weather toggle: made once, off unless --weather= asks; rebound to each station's climate as it loads
func _setup_weather() -> void:
	weather_ctl = WeatherControlScript.make({"sky": sky, "cam": cam, "env": sky.env, "ui_parent": host_ui,
		"ui_row": host_ui.left_body if host_ui != null else null, "mode": _cli_weather, "biome": current_biome_id,
		"ground_fn": func(x: float, z: float) -> float: return float(sampler.call("terrain_h", x, z)) if sampler != null else NAN})
	add_child(weather_ctl)


func _parse_startup_context() -> void:
	if BiomeTestbedNav.pending_biome_id != "":
		current_biome_id = BiomeTestbedNav.pending_biome_id
		current_station_id = BiomeTestbedNav.pending_station_id
		BiomeTestbedNav.pending_biome_id = ""
		BiomeTestbedNav.pending_station_id = ""
	elif not KratorGalleryNav.pending_entry.is_empty():
		var pe := KratorGalleryNav.pending_entry
		if pe.has("biome_id") and str(pe["biome_id"]) != "":
			current_biome_id = str(pe["biome_id"])
		if pe.has("station_id") and str(pe["station_id"]) != "":
			current_station_id = str(pe["station_id"])

	for arg: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("--biome="):
			current_biome_id = arg.trim_prefix("--biome=").strip_edges()
		elif arg.begins_with("--station="):
			current_station_id = arg.trim_prefix("--station=").strip_edges()
		elif arg.begins_with("--hour="):
			_cli_hour = float(arg.trim_prefix("--hour="))
		elif arg == "--hide-ui":
			_init_hide_ui = true
		elif arg.begins_with("--weather="):
			_cli_weather = arg.trim_prefix("--weather=").strip_edges()
		elif arg == "--open-nav":
			_init_open_nav = true
		elif arg == "--third-person":
			first_person = false
		elif arg == "--first-person":
			first_person = true
		elif arg.begins_with("--shot="):
			_shot_path = arg.trim_prefix("--shot=").strip_edges()
		elif arg == "--arachnoid-overlay=1" or arg == "--arachnoid-overlay":
			_cli_ar_overlay = true
		elif arg == "--dambasin-overlay=1" or arg == "--dambasin-overlay":
			_cli_db_overlay = true
		elif arg == "--floodlands-overlay=1" or arg == "--floodlands-overlay" or arg == "--scablands-overlay=1":
			_cli_sc_overlay = true
		elif arg.begins_with("--shot-batch="):
			var bp := arg.trim_prefix("--shot-batch=").strip_edges()
			var raw_text := FileAccess.get_file_as_string(bp)
			var parsed: Variant = JSON.parse_string(raw_text) if raw_text != "" else null
			if parsed is Array:
				_batch_jobs = parsed


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.hour = 15.0
	sky.running = false
	add_child(sky)
	KitLighting.configure_exterior_sun(sky.sun, sky.shine)
	KratorWeather.apply({"weather": 0.48, "wet": 0.0, "aridity": 0.20})
	KratorDetail.apply({"detail": 0.60, "tangents": true})
	RenderingServer.global_shader_parameter_set("atm_wind", Vector2(1.15, 0.42))
	RenderingServer.global_shader_parameter_set("atm_gust_amp", 0.65)
	if sky.sun != null:
		sky.sun.directional_shadow_max_distance = 480.0
		sky.sun.directional_shadow_split_1 = 0.05
		sky.sun.directional_shadow_split_2 = 0.16
		sky.sun.directional_shadow_split_3 = 0.42
		sky.sun.directional_shadow_blend_splits = true
	if sky.env != null:
		sky.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		sky.env.tonemap_agx_contrast = 1.24
		sky.env.ambient_light_sky_contribution = 0.96
		sky.env.ambient_light_color = Color(0.56, 0.55, 0.52)
		sky.env.ambient_light_energy = 1.02
		sky.env.glow_bloom = 0.0
		sky.env.glow_intensity = 0.18
		sky.env.glow_hdr_threshold = 1.50
		sky.env.glow_hdr_luminance_cap = 5.5
		if RenderingServer.get_current_rendering_method() != "gl_compatibility" and DisplayServer.get_name() != "headless":
			sky.env.ssao_enabled = true
			sky.env.ssao_radius = 1.05
			sky.env.ssao_intensity = 1.22
			sky.env.ssao_power = 1.38


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "BiomeWalker"
	walker.floor_snap_length = 0.55
	walker.floor_max_angle = deg_to_rad(54.0)
	walker.floor_stop_on_slope = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	walker.add_child(col)

	walker_mesh = MeshInstance3D.new()
	var bmesh := CapsuleMesh.new()
	bmesh.radius = 0.28
	bmesh.height = 1.66
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.78, 0.62, 0.34)
	wmat.roughness = 0.65
	bmesh.material = wmat
	walker_mesh.mesh = bmesh
	walker_mesh.position = Vector3(0.0, 0.83, 0.0)
	walker_mesh.visible = false
	walker.add_child(walker_mesh)
	add_child(walker)
	avatar_rig = PlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)

	cam = Camera3D.new()
	cam.name = "TestbedCamera"
	cam.fov = 62.0
	cam.near = 0.15
	cam.far = 9000.0
	cam.current = true
	add_child(cam)
	underwater_fx = KratorUnderwaterFx.new()
	cam.add_child(underwater_fx)


func _setup_markers() -> void:
	pin_node = Node3D.new()
	pin_node.name = "CursorPin"
	pin_node.visible = false
	var stem := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.06
	cyl.bottom_radius = 0.06
	cyl.height = 3.0
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(1.0, 0.84, 0.28)
	cyl.material = pmat
	stem.mesh = cyl
	stem.position = Vector3(0.0, 1.5, 0.0)
	pin_node.add_child(stem)
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.28
	sph.height = 0.56
	sph.material = pmat
	head.mesh = sph
	head.position = Vector3(0.0, 3.1, 0.0)
	pin_node.add_child(head)
	add_child(pin_node)

	poly_node = Node3D.new()
	poly_node.name = "PolyMeasure"
	add_child(poly_node)


func _setup_passes() -> void:
	station_holder = Node3D.new()
	station_holder.name = "StationHolder"
	add_child(station_holder)

	far_terrain_root = Node3D.new()
	far_terrain_root.name = "FarTerrainRoot"
	add_child(far_terrain_root)

	landform_pass = LandformsScript.new()
	landform_pass.name = "LandformPass"
	add_child(landform_pass)

	understory_pass = UnderstoryScript.new()
	understory_pass.name = "UnderstoryPass"
	add_child(understory_pass)

	grass_pass = GrassScript.new()
	grass_pass.name = "GrassPass"
	add_child(grass_pass)

	xa_station_pass = XaStationLookScript.new()
	xa_station_pass.name = "XaStationLookPass"
	add_child(xa_station_pass)

	ov_station_pass = OvStationLookScript.new()
	ov_station_pass.name = "OvStationLookPass"
	add_child(ov_station_pass)

	gh_station_pass = GhStationLookScript.new()
	gh_station_pass.name = "GhStationLookPass"
	add_child(gh_station_pass)

	rf_station_pass = RfStationLookScript.new()
	rf_station_pass.name = "RfStationLookPass"
	add_child(rf_station_pass)

	rr_station_pass = RrStationLookScript.new()
	rr_station_pass.name = "RrStationLookPass"
	add_child(rr_station_pass)

	mvg_region_pass = MvgRegionLookScript.new()
	mvg_region_pass.name = "MvgRegionLookPass"
	add_child(mvg_region_pass)

	gv_station_pass = GvStationLookScript.new()
	gv_station_pass.name = "GvStationLookPass"
	add_child(gv_station_pass)

	lb_station_pass = LbStationLookScript.new()
	lb_station_pass.name = "LbStationLookPass"
	add_child(lb_station_pass)

	ct_station_pass = CtStationLookScript.new()
	ct_station_pass.name = "CtStationLookPass"
	add_child(ct_station_pass)

	tw_station_pass = TwStationLookScript.new()
	tw_station_pass.name = "TwStationLookPass"
	add_child(tw_station_pass)

	bc_region_pass = BcRegionLookScript.new()
	bc_region_pass.name = "BcRegionLookPass"
	add_child(bc_region_pass)

	oh_region_pass = OhRegionLookScript.new()
	oh_region_pass.name = "OhRegionLookPass"
	add_child(oh_region_pass)

	tb_region_pass = TbRegionLookScript.new()
	tb_region_pass.name = "TbRegionLookPass"
	add_child(tb_region_pass)

	ae_region_pass = AeRegionLookScript.new()
	ae_region_pass.name = "AeRegionLookPass"
	add_child(ae_region_pass)

	rs_region_pass = RsRegionLookScript.new()
	rs_region_pass.name = "RsRegionLookPass"
	add_child(rs_region_pass)

	hl_region_pass = HlRegionLookScript.new()
	hl_region_pass.name = "HlRegionLookPass"
	add_child(hl_region_pass)

	hg_thermosynth_pass = HgThermosynthScript.new()
	hg_thermosynth_pass.name = "HgThermosynthAndGillsPass"
	add_child(hg_thermosynth_pass)

	cd_region_pass = CdRegionLookScript.new()
	cd_region_pass.name = "CdRegionLookPass"
	add_child(cd_region_pass)

	sr_region_pass = SrRegionLookScript.new()
	sr_region_pass.name = "SrRegionLookPass"
	add_child(sr_region_pass)

	rh_volcanic_pass = RhVolcanicPassScript.new()
	rh_volcanic_pass.name = "RhVolcanicPass"
	add_child(rh_volcanic_pass)

	vl_lava_pass = VlLavaPassScript.new()
	vl_lava_pass.name = "VlLavaPass"
	add_child(vl_lava_pass)

	kr_region_pass = KrRegionLookScript.new()
	kr_region_pass.name = "KrRegionLookPass"
	add_child(kr_region_pass)

	cb_region_pass = CbRegionLookScript.new()
	cb_region_pass.name = "CbRegionLookPass"
	add_child(cb_region_pass)

	ph_region_pass = PhRegionLookScript.new()
	ph_region_pass.name = "PhRegionLookPass"
	add_child(ph_region_pass)

	ar_region_pass = ArRegionLookScript.new()
	ar_region_pass.name = "ArRegionLookPass"
	add_child(ar_region_pass)

	nw_region_pass = NwRegionLookScript.new()
	nw_region_pass.name = "NwRegionLookPass"
	add_child(nw_region_pass)

	nc_region_pass = NcRegionLookScript.new()
	nc_region_pass.name = "NcRegionLookPass"
	add_child(nc_region_pass)

	tr_region_pass = TrRegionLookScript.new()
	tr_region_pass.name = "TrRegionLookPass"
	add_child(tr_region_pass)

	gc_region_pass = GcRegionLookScript.new()
	gc_region_pass.name = "GcRegionLookPass"
	add_child(gc_region_pass)

	rp_region_pass = RpRegionLookScript.new()
	rp_region_pass.name = "RpRegionLookPass"
	add_child(rp_region_pass)

	gs_region_pass = GsRegionLookScript.new()
	gs_region_pass.name = "GsRegionLookPass"
	add_child(gs_region_pass)

	ns_region_pass = NsRegionLookScript.new()
	ns_region_pass.name = "NsRegionLookPass"
	add_child(ns_region_pass)

	db_region_pass = DbRegionLookScript.new()
	db_region_pass.name = "DbRegionLookPass"
	add_child(db_region_pass)

	sc_region_pass = ScRegionLookScript.new()
	sc_region_pass.name = "ScRegionLookPass"
	add_child(sc_region_pass)

	no_region_pass = NoRegionLookScript.new()
	no_region_pass.name = "NoRegionLookPass"
	add_child(no_region_pass)

	cut_region_pass = CutRegionLookScript.new()
	cut_region_pass.name = "CutRegionLookPass"
	add_child(cut_region_pass)

	wr_region_pass = WrRegionLookScript.new()
	wr_region_pass.name = "WesternRegionLookPass"
	add_child(wr_region_pass)

	na_region_pass = NaRegionLookScript.new()
	na_region_pass.name = "NwArchRegionLookPass"
	add_child(na_region_pass)

	ol_region_pass = OlRegionLookScript.new()
	ol_region_pass.name = "OutlandsRegionLookPass"
	add_child(ol_region_pass)

	lx_region_pass = LxRegionLookScript.new()
	lx_region_pass.name = "LeucoxeneRegionLookPass"
	add_child(lx_region_pass)

	bi_region_pass = BiRegionLookScript.new()
	bi_region_pass.name = "BatteredIsleRegionLookPass"
	add_child(bi_region_pass)

	gp_region_pass = GpRegionLookScript.new()
	gp_region_pass.name = "GodstepRegionLookPass"
	add_child(gp_region_pass)

	av_region_pass = AvRegionLookScript.new()
	av_region_pass.name = "AncientsValleyRegionLookPass"
	add_child(av_region_pass)

	mc_region_pass = McRegionLookScript.new()
	mc_region_pass.name = "MatronsCoastRegionLookPass"
	add_child(mc_region_pass)

	sh_region_pass = ShRegionLookScript.new()
	sh_region_pass.name = "ShroudhillsRegionLookPass"
	add_child(sh_region_pass)

	dd_region_pass = DdRegionLookScript.new()
	dd_region_pass.name = "DoubleDeltaRegionLookPass"
	add_child(dd_region_pass)

	eh_region_pass = EhRegionLookScript.new()
	eh_region_pass.name = "EhRegionLookPass"
	add_child(eh_region_pass)

	sp_region_pass = SpRegionLookScript.new()
	sp_region_pass.name = "SpringhollowsRegionLookPass"
	add_child(sp_region_pass)

	dp_region_pass = DpRegionLookScript.new()
	dp_region_pass.name = "DeepsRegionLookPass"
	add_child(dp_region_pass)

	ar_overlay_pass = ArOverlayPassScript.new()
	ar_overlay_pass.name = "ArOverlayPass"
	add_child(ar_overlay_pass)

	db_overlay_pass = DbOverlayPassScript.new()
	db_overlay_pass.name = "DbOverlayPass"
	add_child(db_overlay_pass)

	sc_overlay_pass = ScOverlayPassScript.new()
	sc_overlay_pass.name = "ScOverlayPass"
	add_child(sc_overlay_pass)

	micro_fauna_pass = MicroFaunaScript.new()
	micro_fauna_pass.name = "MicroFaunaPass"
	add_child(micro_fauna_pass)


func _setup_ui() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)

	host_ui.btn_ride.visible = false
	host_ui.btn_builds.visible = false
	host_ui.btn_flora.text = "Export Flora"
	host_ui.btn_flora.tooltip_text = "Show / hide the station's exported KratorWorld Items & Buckets"

	var biome_cases: Array = []
	for b_v: Variant in biomes:
		if b_v is Dictionary:
			var b: Dictionary = b_v
			var sts: Array = b.get("stations", [])
			biome_cases.append({
				"label": "%s (%d)" % [str(b.get("name", "")), sts.size()],
				"path": str(b.get("id", "")),
			})
	host_ui.set_custom_cases(biome_cases, current_biome_id)

	host_ui.case_selected.connect(func(bid: String) -> void:
		load_station(bid, "")
	)
	host_ui.poi_selected.connect(_on_poi_selected)
	host_ui.walk_toggled.connect(func(on: bool) -> void: _set_walk_mode(on))
	host_ui.first_person_toggled.connect(func(on: bool) -> void: _set_first_person(on))
	host_ui.ground_requested.connect(_drop_to_ground)
	host_ui.speed_selected.connect(func(m: float) -> void: speed_mult = m)
	host_ui.tool_changed.connect(func(_t: String) -> void: _refresh_detail_panel())
	host_ui.pin_action.connect(_on_pin_action)
	host_ui.layer_toggled.connect(_on_layer_toggled)
	host_ui.gi_toggled.connect(_on_gi_toggled)
	host_ui.hour_changed.connect(func(h: float) -> void:
		sky.hour = fposmod(h, 24.0)
		sky._update()
	)
	host_ui.clock_rate_selected.connect(_set_clock_rate)
	host_ui.poly_action.connect(_on_poly_action)
	host_ui.gallery_requested.connect(func() -> void: KratorGalleryNav.return_to_gallery(get_tree()))
	host_ui.minimap_picked.connect(_on_minimap_picked)
	host_ui.btn_copy_cam.pressed.connect(_copy_view_json)
	host_ui.btn_copy_xz.pressed.connect(_copy_xz_json)

	# Row 0: Alphabetical Biomes & Stations Drawer Button + Prev/Next Biome & Station
	var r_nav := HBoxContainer.new()
	r_nav.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_nav)
	host_ui.left_body.move_child(r_nav, 0)

	btn_nav_drawer = KratorHostUI._make_btn(
		"Biomes & Stations (%d A→Z) (B)" % biomes.size(),
		"Open Alphabetical Biome Name → Stations Menu (B)",
		true
	)
	btn_nav_drawer.add_theme_color_override("font_color", Color(0.86, 0.98, 0.68))
	btn_nav_drawer.toggled.connect(func(on: bool) -> void: toggle_nav_drawer(on))
	r_nav.add_child(btn_nav_drawer)

	var b_pb := KratorHostUI._make_btn("< Biome", "Previous alphabetical biome")
	b_pb.pressed.connect(func() -> void: _step_biome(-1))
	r_nav.add_child(b_pb)

	var b_nb := KratorHostUI._make_btn("Biome >", "Next alphabetical biome")
	b_nb.pressed.connect(func() -> void: _step_biome(1))
	r_nav.add_child(b_nb)

	var b_ps := KratorHostUI._make_btn("< Station", "Previous station in this biome")
	b_ps.pressed.connect(func() -> void: _step_station(-1))
	r_nav.add_child(b_ps)

	var b_ns := KratorHostUI._make_btn("Station >", "Next station in this biome")
	b_ns.pressed.connect(func() -> void: _step_station(1))
	r_nav.add_child(b_ns)

	# Row 1: Enhancement Layer Toggles (Grass, 5-Stage Cohorts, Understory, Landforms) + Sky Presets
	var r_pass := HBoxContainer.new()
	r_pass.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_pass)
	host_ui.left_body.move_child(r_pass, 1)
	r_pass.add_child(KratorHostUI._tag_lbl("Passes:"))

	for pdef: Array in [
		["grass", "3D Grass", "Toggle wind-animated 3D grass sward & underfoot detail"],
		["cohorts", "5-Stage Trees", "Toggle seedling/sapling/juvenile/mature/veteran tree growth cohorts"],
		["understory", "Understory", "Toggle multi-tier ferns, shrubs, bamboo, cushions & nurse logs"],
		["landforms", "Landforms", "Toggle geological rock outcrops, hoodoos, columns, seracs & boulders"],
		["microfauna", "Micro-Fauna", "Toggle ambient butterflies, dragonflies, fireflies & sky-rays"],
	]:
		var pk := str(pdef[0])
		var pb := KratorHostUI._make_btn(str(pdef[1]), str(pdef[2]), true)
		pb.button_pressed = true
		pb.toggled.connect(func(on: bool) -> void: _toggle_pass(pk, on))
		pass_btns[pk] = pb
		r_pass.add_child(pb)

	r_pass.add_child(KratorHostUI._tag_lbl("  Sky:"))
	for tp: Array in [["Morning", 8.5], ["Afternoon", 15.0], ["Golden", 17.4], ["Night", 22.2]]:
		var pname := str(tp[0])
		var phour := float(tp[1])
		var sb := KratorHostUI._make_btn(pname, "Set sky clock to %s" % pname)
		sb.pressed.connect(func() -> void:
			_set_clock_rate(0.0)
			sky.hour = phour
			sky._update()
		)
		r_pass.add_child(sb)

	station_info_lbl = KratorHostUI._tag_lbl("")
	station_info_lbl.add_theme_color_override("font_color", Color(0.92, 0.85, 0.66))
	host_ui.left_body.add_child(station_info_lbl)
	host_ui.left_body.move_child(station_info_lbl, 2)

	# Row 2b: Underwater Dive Mode & Hydrostatic/Chemocline Telemetry Bar (shown automatically on `deeps` stations)
	dive_bar = HBoxContainer.new()
	dive_bar.add_theme_constant_override("separation", 4)
	dive_bar.visible = false
	dive_bar.add_child(KratorHostUI._tag_lbl("Dive Gear:"))
	for dm_row: Array in [
		["free_dive", "Free Dive", "Unassisted breath-hold diver (vulnerable to drown, H2S, and >10 atm crush)"],
		["hykkousoi_gill", "Hykkousoi Gills", "Water-breathing rib-gills (safe in O2 <=22 atm; fatal in H2S Still!)"],
		["paktong_bell", "Paktong Bell", "Winched open-bottom air-pocket diving bell (<=16 atm)"],
		["ancient_sub", "Ancient Sub", "Sealed Ancient slSub / salvage pod (immune to H2S & CO2; rated <=95 atm)"],
		["dalab_bathysphere", "Dalab Sphere", "210 atm titanium & rock-crystal bathysphere (rated to 2,448 m Baikal abyss)"],
	]:
		var dkey := str(dm_row[0])
		var db := KratorHostUI._make_btn(str(dm_row[1]), str(dm_row[2]), true)
		db.pressed.connect(func() -> void:
			if dp_region_pass != null:
				dp_region_pass.call("set_dive_mode", dkey)
		)
		dive_btns[dkey] = db
		dive_bar.add_child(db)
	dive_telemetry_lbl = KratorHostUI._tag_lbl("")
	dive_telemetry_lbl.add_theme_color_override("font_color", Color(0.56, 0.94, 0.98))
	dive_bar.add_child(dive_telemetry_lbl)
	host_ui.left_body.add_child(dive_bar)
	host_ui.left_body.move_child(dive_bar, 3)

	# Alphabetical Biomes & Stations Drawer inside HostUI
	nav_drawer = BiomeTestbedNav.build_nav_drawer(
		"BIOME TESTBED — ALPHABETICAL BIOMES & STATIONS (A → Z)",
		func(bid: String, sid: String) -> void:
			toggle_nav_drawer(false)
			load_station(bid, sid),
		func() -> void: toggle_nav_drawer(false)
	)
	var np: PanelContainer = nav_drawer["panel"]
	np.position = Vector2(14, 62)
	np.custom_minimum_size = Vector2(780, 620)
	host_ui.add_child(np)


func toggle_nav_drawer(force_state: Variant = null) -> void:
	if nav_drawer.is_empty():
		return
	var panel: PanelContainer = nav_drawer["panel"]
	var next_vis: bool = bool(force_state) if force_state is bool else not panel.visible
	panel.visible = next_vis
	if btn_nav_drawer != null and btn_nav_drawer.button_pressed != next_vis:
		btn_nav_drawer.set_pressed_no_signal(next_vis)
	if next_vis:
		var rf: Callable = nav_drawer["refresh"]
		rf.call(current_biome_id, current_station_id)


# ==============================================================================
# STATION LOADING & ENHANCEMENT PIPELINE
# ==============================================================================

func _find_biome(bid: String) -> Dictionary:
	for b_v: Variant in biomes:
		if b_v is Dictionary and str((b_v as Dictionary).get("id", "")) == bid:
			return b_v
	if not biomes.is_empty() and biomes[0] is Dictionary:
		return biomes[0]
	return {}


func _find_station(b: Dictionary, sid_or_idx: String) -> Dictionary:
	var sts: Array = b.get("stations", []) if b.get("stations") is Array else []
	if sts.is_empty():
		return {}
	if str(b.get("id", "")) == "ancientsvalley" and sid_or_idx == "ancientsvalley":
		sid_or_idx = "overlook"
	elif str(b.get("id", "")) == "doubledelta":
		if sid_or_idx == "braid":
			sid_or_idx = "bioherm"
		elif sid_or_idx == "scour":
			sid_or_idx = "bitumen"
	elif str(b.get("id", "")) == "springhollows":
		sid_or_idx = SpRegionLookScript.resolve_station_alias(sid_or_idx)
	if sid_or_idx != "":
		for s_v: Variant in sts:
			if s_v is Dictionary and str((s_v as Dictionary).get("id", "")) == sid_or_idx:
				return s_v
		if sid_or_idx.is_valid_int():
			var idx := clampi(int(sid_or_idx), 0, sts.size() - 1)
			if sts[idx] is Dictionary:
				return sts[idx]
	var def_id := str(b.get("default_station", ""))
	for s_v2: Variant in sts:
		if s_v2 is Dictionary and str((s_v2 as Dictionary).get("id", "")) == def_id:
			return s_v2
	return sts[0] if sts[0] is Dictionary else {}


func load_station(biome_id: String, station_id: String = "") -> bool:
	var b_rec := _find_biome(biome_id)
	if b_rec.is_empty():
		push_error("BiomeTestbed: biome '%s' not found in manifest" % biome_id)
		return false
	var s_rec := _find_station(b_rec, station_id)
	if s_rec.is_empty():
		push_error("BiomeTestbed: no station in biome '%s'" % biome_id)
		return false

	var prev_biome_id := current_biome_id
	current_biome_rec = b_rec
	current_station_rec = s_rec
	current_biome_id = str(b_rec.get("id", ""))
	current_station_id = str(s_rec.get("id", ""))
	if cam != null:
		cam.far = 16000.0 if current_biome_id == "ancientsvalley" else 9000.0

	# Clear previous station nodes
	for ch: Node in station_holder.get_children():
		station_holder.remove_child(ch)
		ch.free()
	for ch2: Node in far_terrain_root.get_children():
		far_terrain_root.remove_child(ch2)
		ch2.free()
	far_terrain_root.visible = true
	world_root = null
	if prev_biome_id != "" and prev_biome_id != current_biome_id:
		_release_cross_biome_static_caches(prev_biome_id)

	var wpath := str(s_rec.get("world_path", ""))
	var fpath := str(s_rec.get("far_terrain_path", ""))
	if wpath == "" or not FileAccess.file_exists(wpath):
		push_error("BiomeTestbed: missing station world file %s" % wpath)
		return false

	# 1. Build core KratorWorld
	world_root = KratorWorld.build(wpath)
	_sanitize_imported_atmos(world_root)
	station_holder.add_child(world_root)
	_apply_exported_flora_visibility()

	# 2. Setup unified sampler & sanitize exported flora LOD / border-sliced floating pieces / wind coupling
	sampler = SamplerScript.new()
	sampler.call("setup", b_rec, s_rec, world_root, wpath, fpath)
	_sanitize_imported_flora(world_root)
	# 2b. The station's hazards (its export's `hazards` section), live for the walker
	# (suppress synthetic KHazardLook combat-footprint discs so broad exported climate/scald volumes never float or glow at night)
	if hazard_world != null:
		if hazard_world.get_parent() != null:
			hazard_world.get_parent().remove_child(hazard_world)
		hazard_world.free()
	hazard_world = KHazardWorld.attach(self, world_root)
	if hazard_world != null and hazard_world.hazards != null:
		hazard_world.hazards.looks = false

	# 3. Upgrade core Terrain material to PBR `biome_testbed_ground.gdshader` + ensure StaticBody3D collision + water polish
	_sculpted_core_y = PackedFloat32Array()
	_sculpted_core_v_at = PackedInt32Array()
	_far_grid_y = PackedFloat32Array()
	_far_grid_dims = Vector2i.ZERO
	_upgrade_core_terrain_and_water(world_root)

	# 4. Build seamless +-2.24 km `FarTerrain` & `FarWater` horizon mesh around core box, then conform `flow` rivers & cliff falls!
	_build_far_terrain(fpath)
	_conform_water_flows_to_terrain(world_root)
	_bake_water_on_ground(world_root)

	# 5. Apply biome sky & atmosphere preset
	_apply_biome_sky(b_rec)

	# 6. Position camera & walker at station hero view
	var bx: Array = s_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
	var station_center := Vector3(0.5 * (float(bx[0]) + float(bx[2])), 0.0, 0.5 * (float(bx[1]) + float(bx[3])))
	station_center.y = float(sampler.call("terrain_h", station_center.x, station_center.z))

	var hv: Dictionary = s_rec.get("hero_view", {}) if s_rec.get("hero_view") is Dictionary else {}
	var p_arr: Array = hv.get("pos", [station_center.x, station_center.y + 9.0, station_center.z + 48.0])
	var t_arr: Array = hv.get("target", [station_center.x, station_center.y + 2.5, station_center.z - 32.0])
	var eye_v := Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
	var tgt_v := Vector3(float(t_arr[0]), float(t_arr[1]), float(t_arr[2]))
	var used_curated := false
	if current_biome_id == "xanadu":
		var xa_ov := XaStationLookScript.curated_hero_override(current_station_id, sampler)
		if xa_ov.has("eye") and xa_ov.has("target"):
			eye_v = xa_ov["eye"]
			tgt_v = xa_ov["target"]
			used_curated = true
	elif current_biome_id == "opalvalley":
		var ov_cam := OvStationLookScript.curated_hero_override(current_station_id, sampler)
		if ov_cam.has("eye") and ov_cam.has("target"):
			eye_v = ov_cam["eye"]
			tgt_v = ov_cam["target"]
			used_curated = true
	elif current_biome_id == "godshearth":
		var gh_cam := GhStationLookScript.curated_hero_override(current_station_id, sampler)
		if gh_cam.has("eye") and gh_cam.has("target"):
			eye_v = gh_cam["eye"]
			tgt_v = gh_cam["target"]
			used_curated = true
	elif current_biome_id == "rift":
		var rf_cam := RfStationLookScript.curated_hero_override(current_station_id, sampler)
		if rf_cam.has("eye") and rf_cam.has("target"):
			eye_v = rf_cam["eye"]
			tgt_v = rf_cam["target"]
			used_curated = true
	elif current_biome_id == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
		var rr_cam := RrStationLookScript.curated_hero_override(current_station_id, sampler)
		if rr_cam.has("eye") and rr_cam.has("target"):
			eye_v = rr_cam["eye"]
			tgt_v = rr_cam["target"]
			used_curated = true
	elif current_biome_id in ["godthrone", "copperglacier", "firebliss"] and OS.get_environment("KRATOR_MVG_PASS") != "0":
		var mvg_cam := MvgRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if mvg_cam.has("eye") and mvg_cam.has("target"):
			eye_v = mvg_cam["eye"]
			tgt_v = mvg_cam["target"]
			used_curated = true
	elif current_biome_id == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0":
		var gv_cam := GvStationLookScript.curated_hero_override(current_station_id, sampler)
		if gv_cam.has("eye") and gv_cam.has("target"):
			eye_v = gv_cam["eye"]
			tgt_v = gv_cam["target"]
			used_curated = true
	elif current_biome_id == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0":
		var lb_cam := LbStationLookScript.curated_hero_override(current_station_id, sampler)
		if lb_cam.has("eye") and lb_cam.has("target"):
			eye_v = lb_cam["eye"]
			tgt_v = lb_cam["target"]
			used_curated = true
	elif current_biome_id == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0":
		var ct_cam := CtStationLookScript.curated_hero_override(current_station_id, sampler)
		if ct_cam.has("eye") and ct_cam.has("target"):
			eye_v = ct_cam["eye"]
			tgt_v = ct_cam["target"]
			used_curated = true
	elif current_biome_id == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0":
		var tw_cam := TwStationLookScript.curated_hero_override(current_station_id, sampler)
		if tw_cam.has("eye") and tw_cam.has("target"):
			eye_v = tw_cam["eye"]
			tgt_v = tw_cam["target"]
			used_curated = true
	elif current_biome_id in ["bowl-sedesert", "seouterwall", "stalker-gate"] and OS.get_environment("KRATOR_BC_PASS") != "0":
		var bc_cam := BcRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if bc_cam.has("eye") and bc_cam.has("target"):
			eye_v = bc_cam["eye"]
			tgt_v = bc_cam["target"]
			used_curated = true
	elif current_biome_id in ["oidong", "highrift"] and OS.get_environment("KRATOR_OH_PASS") != "0":
		var oh_cam := OhRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if oh_cam.has("eye") and oh_cam.has("target"):
			eye_v = oh_cam["eye"]
			tgt_v = oh_cam["target"]
			used_curated = true
	elif current_biome_id in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		var tb_cam := TbRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if tb_cam.has("eye") and tb_cam.has("target"):
			eye_v = tb_cam["eye"]
			tgt_v = tb_cam["target"]
			used_curated = true
	elif current_biome_id in ["ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0":
		var ae_cam := AeRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if ae_cam.has("eye") and ae_cam.has("target"):
			eye_v = ae_cam["eye"]
			tgt_v = ae_cam["target"]
			used_curated = true
	elif RsRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_RS_PASS") != "0":
		var rs_cam := RsRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if rs_cam.has("eye") and rs_cam.has("target"):
			eye_v = rs_cam["eye"]
			tgt_v = rs_cam["target"]
			used_curated = true
	elif HlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_HL_PASS") != "0":
		var hl_cam := HlRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if hl_cam.has("eye") and hl_cam.has("target"):
			eye_v = hl_cam["eye"]
			tgt_v = hl_cam["target"]
			used_curated = true
	elif CdRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CD_PASS") != "0":
		var cd_cam := CdRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if cd_cam.has("eye") and cd_cam.has("target"):
			eye_v = cd_cam["eye"]
			tgt_v = cd_cam["target"]
			used_curated = true
	elif SrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SR_PASS") != "0":
		var sr_cam := SrRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if sr_cam.has("eye") and sr_cam.has("target"):
			eye_v = sr_cam["eye"]
			tgt_v = sr_cam["target"]
			used_curated = true
	elif KrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_KR_PASS") != "0":
		var kr_cam := KrRegionLookScript.curated_hero_override(current_station_id, sampler)
		if kr_cam.has("eye") and kr_cam.has("target"):
			eye_v = kr_cam["eye"]
			tgt_v = kr_cam["target"]
			used_curated = true
	elif CbRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CB_PASS") != "0":
		var cb_cam := CbRegionLookScript.curated_hero_override(current_station_id, sampler)
		if cb_cam.has("eye") and cb_cam.has("target"):
			eye_v = cb_cam["eye"]
			tgt_v = cb_cam["target"]
			used_curated = true
	elif WrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_WR_PASS") != "0":
		var wr_cam := WrRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if wr_cam.has("eye") and wr_cam.has("target"):
			eye_v = wr_cam["eye"]
			tgt_v = wr_cam["target"]
			used_curated = true
	elif NaRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NA_PASS") != "0":
		var na_cam := NaRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if na_cam.has("eye") and na_cam.has("target"):
			eye_v = na_cam["eye"]
			tgt_v = na_cam["target"]
			used_curated = true
	elif OlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_OL_PASS") != "0":
		var ol_cam := OlRegionLookScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if ol_cam.has("eye") and ol_cam.has("target"):
			eye_v = ol_cam["eye"]
			tgt_v = ol_cam["target"]
			used_curated = true
	elif LxRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_LX_PASS") != "0":
		var lx_cam := LxRegionLookScript.curated_hero_override(current_station_id, sampler)
		if lx_cam.has("eye") and lx_cam.has("target"):
			eye_v = lx_cam["eye"]
			tgt_v = lx_cam["target"]
			used_curated = true
	elif BiRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_BI_PASS") != "0":
		var bi_cam := BiRegionLookScript.curated_hero_override(current_station_id, sampler)
		if bi_cam.has("eye") and bi_cam.has("target"):
			eye_v = bi_cam["eye"]
			tgt_v = bi_cam["target"]
			used_curated = true
	elif GpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_GP_PASS") != "0":
		var gp_cam := GpRegionLookScript.curated_hero_override(current_station_id, sampler)
		if gp_cam.has("eye") and gp_cam.has("target"):
			eye_v = gp_cam["eye"]
			tgt_v = gp_cam["target"]
			used_curated = true
	elif AvRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_AV_PASS") != "0":
		var av_cam := AvRegionLookScript.curated_hero_override(current_station_id, sampler)
		if av_cam.has("eye") and av_cam.has("target"):
			eye_v = av_cam["eye"]
			tgt_v = av_cam["target"]
			used_curated = true
	elif McRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_MC_PASS") != "0":
		var mc_cam := McRegionLookScript.curated_hero_override(current_station_id, sampler)
		if mc_cam.has("eye") and mc_cam.has("target"):
			eye_v = mc_cam["eye"]
			tgt_v = mc_cam["target"]
			used_curated = true
	elif ShRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SH_PASS") != "0":
		var sh_cam := ShRegionLookScript.curated_hero_override(current_station_id, sampler)
		if sh_cam.has("eye") and sh_cam.has("target"):
			eye_v = sh_cam["eye"]
			tgt_v = sh_cam["target"]
			used_curated = true
	elif DdRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DD_PASS") != "0":
		var dd_cam := DdRegionLookScript.curated_hero_override(current_station_id, sampler)
		if dd_cam.has("eye") and dd_cam.has("target"):
			eye_v = dd_cam["eye"]
			tgt_v = dd_cam["target"]
			used_curated = true
	elif EhRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_EH_PASS") != "0":
		var eh_cam := EhRegionLookScript.curated_hero_override(current_station_id, sampler)
		if eh_cam.has("eye") and eh_cam.has("target"):
			eye_v = eh_cam["eye"]
			tgt_v = eh_cam["target"]
			used_curated = true
	elif SpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SP_PASS") != "0":
		var sp_cam := SpRegionLookScript.curated_hero_override(current_station_id, sampler)
		if sp_cam.has("eye") and sp_cam.has("target"):
			eye_v = sp_cam["eye"]
			tgt_v = sp_cam["target"]
			used_curated = true
	elif DpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DP_PASS") != "0":
		var dp_cam := DpRegionLookScript.curated_hero_override(current_station_id, sampler)
		if dp_cam.has("eye") and dp_cam.has("target"):
			eye_v = dp_cam["eye"]
			tgt_v = dp_cam["target"]
			used_curated = true
	if HgThermosynthScript.handles_station(current_biome_id, current_station_id) and OS.get_environment("KRATOR_HG_PASS") != "0":
		var hg_cam := HgThermosynthScript.curated_hero_override(current_biome_id, current_station_id, sampler)
		if hg_cam.has("eye") and hg_cam.has("target"):
			eye_v = hg_cam["eye"]
			tgt_v = hg_cam["target"]
			used_curated = true
	if not used_curated:
		var ground_at_eye: float = float(sampler.call("terrain_h", eye_v.x, eye_v.z))
		var water_at_eye: float = float(sampler.call("water_h", eye_v.x, eye_v.z))
		eye_v.y = maxf(eye_v.y, maxf(ground_at_eye, water_at_eye) + 2.5)
		var ground_at_tgt: float = float(sampler.call("terrain_h", tgt_v.x, tgt_v.z))
		var look_d := (tgt_v - eye_v)
		var look_len := maxf(Vector2(look_d.x, look_d.z).length(), 1.0)
		# Only re-aim true empty-sky shots (aimed >165 m above target terrain, not upslope mountain glaciers or waterfalls!)
		if look_d.y / look_len > 0.16 and tgt_v.y > ground_at_tgt + 165.0:
			var to_ctr := Vector2(station_center.x - eye_v.x, station_center.z - eye_v.z)
			var dir2 := to_ctr.normalized() if to_ctr.length() > 8.0 else Vector2(look_d.x, look_d.z).normalized()
			var tx2 := eye_v.x + dir2.x * 68.0
			var tz2 := eye_v.z + dir2.y * 68.0
			var tg2: float = maxf(float(sampler.call("terrain_h", tx2, tz2)), float(sampler.call("water_h", tx2, tz2)))
			tgt_v = Vector3(tx2, tg2 + 2.2, tz2)
		elif ground_at_tgt < ground_at_eye + 16.0 and tgt_v.y > ground_at_tgt + 16.0:
			# On level valley floors, keep both the foreground floor flora and full canopy in frame
			tgt_v.y = ground_at_tgt + 10.5
	_pose_camera_and_walker(eye_v, tgt_v, false)
	_suppress_broken_cross_biome_export_flora(world_root)

	# 7. Bind all look-dev enhancement passes synchronously (+ recycle inactive passes to keep RAM < 950 MB across all 42 biomes!)
	if xa_station_pass != null:
		if current_biome_id == "xanadu" and OS.get_environment("KRATOR_XA_PASS") != "0":
			_dirty_passes["xa_station_pass"] = true
			var xst: Dictionary = xa_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("xa_station_look (%s): dressed %d buckets, %d items (%d pipes grounded, %d orientalist trees, %d orientalist clusters)" % [
				current_station_id, int(xst.get("buckets_dressed", 0)), int(xst.get("items_dressed", 0)),
				int(xst.get("pipes_grounded", 0)), int(xst.get("oriental_trees", 0)), int(xst.get("oriental_clusters", 0))
			])
		else:
			_recycle_inactive_pass("xa_station_pass", XaStationLookScript, "XaStationLookPass")
	if ov_station_pass != null:
		if current_biome_id == "opalvalley" and OS.get_environment("KRATOR_OPAL_PASS") != "0":
			_dirty_passes["ov_station_pass"] = true
			var ost: Dictionary = ov_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("ov_station_look (%s): dressed %d buckets, %d items (%d opal trees, %d opal clusters)" % [
				current_station_id, int(ost.get("buckets_dressed", 0)), int(ost.get("items_dressed", 0)),
				int(ost.get("opal_trees", 0)), int(ost.get("opal_clusters", 0))
			])
		else:
			_recycle_inactive_pass("ov_station_pass", OvStationLookScript, "OvStationLookPass")
	if gh_station_pass != null:
		if current_biome_id == "godshearth" and OS.get_environment("KRATOR_GH_PASS") != "0":
			_dirty_passes["gh_station_pass"] = true
			var gst: Dictionary = gh_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("gh_station_look (%s): dressed %d buckets, %d items, %d springs (%d hearth trees, %d clusters)" % [
				current_station_id, int(gst.get("buckets_dressed", 0)), int(gst.get("items_dressed", 0)),
				int(gst.get("springs_dressed", 0)), int(gst.get("hearth_trees", 0)), int(gst.get("hearth_clusters", 0))
			])
		else:
			_recycle_inactive_pass("gh_station_pass", GhStationLookScript, "GhStationLookPass")
	if rf_station_pass != null:
		if current_biome_id == "rift" and OS.get_environment("KRATOR_RF_PASS") != "0":
			_dirty_passes["rf_station_pass"] = true
			var rst: Dictionary = rf_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("rf_station_look (%s [%s]): dressed %d buckets, %d items (%d alien trees, %d clusters, %d fauna)" % [
				current_station_id, str(rst.get("guild", "")), int(rst.get("buckets_dressed", 0)),
				int(rst.get("items_dressed", 0)), int(rst.get("alien_trees", 0)),
				int(rst.get("alien_clusters", 0)), int(rst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("rf_station_pass", RfStationLookScript, "RfStationLookPass")
	if rr_station_pass != null:
		if current_biome_id == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
			_dirty_passes["rr_station_pass"] = true
			var rrst: Dictionary = rr_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("rr_station_look (%s [%s]): dressed %d buckets, %d items, %d water (%d rim trees, %d clusters, %d fauna)" % [
				current_station_id, str(rrst.get("rim", "")), int(rrst.get("buckets_dressed", 0)),
				int(rrst.get("items_dressed", 0)), int(rrst.get("water_surfaces_built", 0)),
				int(rrst.get("rim_trees", 0)), int(rrst.get("rim_clusters", 0)), int(rrst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("rr_station_pass", RrStationLookScript, "RrStationLookPass")
	if mvg_region_pass != null:
		if current_biome_id in ["godthrone", "copperglacier", "firebliss"] and OS.get_environment("KRATOR_MVG_PASS") != "0":
			_dirty_passes["mvg_region_pass"] = true
			var mvgst: Dictionary = mvg_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam)
			print("mvg_region_look (%s/%s): dressed %d buckets, %d items, %d water, %d landmarks, %d steam" % [
				current_biome_id, current_station_id, int(mvgst.get("buckets_dressed", 0)),
				int(mvgst.get("items_dressed", 0)), int(mvgst.get("water_surfaces", 0)),
				int(mvgst.get("landmarks_built", 0)), int(mvgst.get("steam_plumes", 0))
			])
		else:
			_recycle_inactive_pass("mvg_region_pass", MvgRegionLookScript, "MvgRegionLookPass")
	if gv_station_pass != null:
		if current_biome_id == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0":
			_dirty_passes["gv_station_pass"] = true
			var gvst: Dictionary = gv_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("gv_station_look (%s): dressed %d buckets, %d items, %d water, %d landmarks (%d colonies, %d clusters, %d fauna)" % [
				current_station_id, int(gvst.get("buckets_dressed", 0)), int(gvst.get("items_dressed", 0)),
				int(gvst.get("water_surfaces", 0)), int(gvst.get("landmarks_built", 0)),
				int(gvst.get("arch_colonies", 0)), int(gvst.get("clusters", 0)), int(gvst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("gv_station_pass", GvStationLookScript, "GvStationLookPass")
	if lb_station_pass != null:
		if current_biome_id == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0":
			_dirty_passes["lb_station_pass"] = true
			var lbst: Dictionary = lb_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("lb_station_look (%s): dressed %d buckets (%d arch), %d items, %d water (%d trees, %d clusters, %d melons, %d tarn, %d fauna)" % [
				current_station_id, int(lbst.get("buckets_dressed", 0)), int(lbst.get("host_arch_buckets", 0)),
				int(lbst.get("items_dressed", 0)), int(lbst.get("water_surfaces", 0)),
				int(lbst.get("steppe_trees", 0)), int(lbst.get("steppe_clusters", 0)),
				int(lbst.get("wild_melon_patches", 0)), int(lbst.get("pit_tarn_iridescent", 0)),
				int(lbst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("lb_station_pass", LbStationLookScript, "LbStationLookPass")
	if ct_station_pass != null:
		if current_biome_id == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0":
			_dirty_passes["ct_station_pass"] = true
			var ctst: Dictionary = ct_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("ct_station_look (%s): %d compounds, %d hero stations, %d caravan rigs, %d trees, %d understory, %d fauna (stalkers pruned=%d)" % [
				current_station_id, int(ctst.get("compounds_placed", 0)), int(ctst.get("hero_stations_placed", 0)),
				int(ctst.get("caravan_rigs", 0)), int(ctst.get("trees_placed", 0)), int(ctst.get("understory_placed", 0)),
				int(ctst.get("fauna_total", 0)), int(ctst.get("stalkers_pruned", 0))
			])
		else:
			_recycle_inactive_pass("ct_station_pass", CtStationLookScript, "CtStationLookPass")
	if tw_station_pass != null:
		if current_biome_id == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0":
			_dirty_passes["tw_station_pass"] = true
			var twst: Dictionary = tw_station_pass.call("apply_station", current_station_id, world_root, sampler, cam)
			print("tw_station_look (%s): %d compounds, %d hero stations, %d caravan rigs, %d trees, %d understory, %d fauna (erebus=%d)" % [
				current_station_id, int(twst.get("compounds_placed", 0)), int(twst.get("hero_stations_placed", 0)),
				int(twst.get("caravan_rigs", 0)), int(twst.get("trees_placed", 0)), int(twst.get("understory_placed", 0)),
				int(twst.get("fauna_total", 0)), int(twst.get("erebus_chimneys", 0))
			])
		else:
			_recycle_inactive_pass("tw_station_pass", TwStationLookScript, "TwStationLookPass")
	if bc_region_pass != null:
		if current_biome_id in ["bowl-sedesert", "seouterwall", "stalker-gate"] and OS.get_environment("KRATOR_BC_PASS") != "0":
			_dirty_passes["bc_region_pass"] = true
			var bcst: Dictionary = bc_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam)
			print("bc_region_look (%s/%s): %d compounds, %d hero stations, %d caravan rigs, %d trees, %d understory, %d fauna" % [
				current_biome_id, current_station_id, int(bcst.get("compounds_placed", 0)), int(bcst.get("hero_stations_placed", 0)),
				int(bcst.get("caravan_rigs", 0)), int(bcst.get("trees_placed", 0)), int(bcst.get("understory_placed", 0)),
				int(bcst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("bc_region_pass", BcRegionLookScript, "BcRegionLookPass")
	if oh_region_pass != null:
		if current_biome_id in ["oidong", "highrift"] and OS.get_environment("KRATOR_OH_PASS") != "0":
			_dirty_passes["oh_region_pass"] = true
			var ohst: Dictionary = oh_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam)
			print("oh_region_look (%s/%s): dressed %d buckets, %d items, %d landmarks, %d shrines, %d trees, %d understory, %d fauna" % [
				current_biome_id, current_station_id, int(ohst.get("buckets_dressed", 0)), int(ohst.get("items_dressed", 0)),
				int(ohst.get("landmarks_built", 0)), int(ohst.get("shrines_placed", 0)), int(ohst.get("trees_placed", 0)),
				int(ohst.get("understory_placed", 0)), int(ohst.get("fauna_total", 0))
			])
		else:
			_recycle_inactive_pass("oh_region_pass", OhRegionLookScript, "OhRegionLookPass")
	if tb_region_pass != null:
		if current_biome_id in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
			_dirty_passes["tb_region_pass"] = true
			var tbst: Dictionary = tb_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler)
			print("tb_region_look (%s/%s): %d buckets, %d hydrated, %d homestead, %d cables, %d alien flora, %d yuni flora" % [
				current_biome_id, current_station_id, int(tbst.get("upgraded_buckets", 0)),
				int(tbst.get("hydrated_sites", 0)), int(tbst.get("homestead_pieces", 0)),
				int(tbst.get("cables_built", 0)), int(tbst.get("alien_flora", 0)), int(tbst.get("yuni_flora", 0))
			])
		else:
			_recycle_inactive_pass("tb_region_pass", TbRegionLookScript, "TbRegionLookPass")
	if ae_region_pass != null:
		if current_biome_id in ["bowl-sedesert", "ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0":
			_dirty_passes["ae_region_pass"] = true
			var aest: Dictionary = ae_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam)
			print("ae_region_look (%s/%s): %d near/%d mid/%d far landforms, %d trees, %d understory, %d fauna (%.0f%% terr), %d setpieces, shimmer=%s, %d sand devils" % [
				current_biome_id, current_station_id,
				int(aest.get("near_landforms", 0)), int(aest.get("mid_landforms", 0)), int(aest.get("far_landforms", 0)),
				int(aest.get("trees_placed", 0)), int(aest.get("understory_placed", 0)),
				int(aest.get("fauna_total", 0)), float(aest.get("terrestrial_species_ratio", 1.0)) * 100.0,
				int(aest.get("setpieces_placed", 0)), str(aest.get("shimmer_active", false)), int(aest.get("sand_devils_spawned", 0))
			])
		else:
			_recycle_inactive_pass("ae_region_pass", AeRegionLookScript, "AeRegionLookPass")
	if rs_region_pass != null:
		if RsRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_RS_PASS") != "0":
			_dirty_passes["rs_region_pass"] = true
			var rsst: Dictionary = rs_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("rs_region_look (%s/%s): %d near/%d mid/%d far landforms, %d far hypertrees, %d trees, %d understory, %d fauna (%.0f%% terr), %d geysers/%d springs, %d boats" % [
				current_biome_id, current_station_id,
				int(rsst.get("near_landforms", 0)), int(rsst.get("mid_landforms", 0)), int(rsst.get("far_landforms", 0)),
				int(rsst.get("far_hypertrees", 0)), int(rsst.get("trees_placed", 0)), int(rsst.get("understory_placed", 0)),
				int(rsst.get("fauna_total", 0)), float(rsst.get("terrestrial_species_ratio", 1.0)) * 100.0,
				int(rsst.get("geysers_active", 0)), int(rsst.get("springs_active", 0)), int(rsst.get("boats_moored", 0))
			])
		else:
			_recycle_inactive_pass("rs_region_pass", RsRegionLookScript, "RsRegionLookPass")
	if hl_region_pass != null:
		if HlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_HL_PASS") != "0":
			_dirty_passes["hl_region_pass"] = true
			var hlst: Dictionary = hl_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam)
			print("hl_region_look (%s/%s): %d buckets, %d landforms, %d trees (+%d far), %d understory, %d fauna (%.0f%% terr), %d setpieces" % [
				current_biome_id, current_station_id,
				int(hlst.get("upgraded_buckets", 0)), int(hlst.get("landforms_built", 0)),
				int(hlst.get("trees_placed", 0)), int(hlst.get("far_trees_placed", 0)),
				int(hlst.get("understory_placed", 0)), int(hlst.get("fauna_total", 0)),
				float(hlst.get("terrestrial_fauna_ratio", 0.0)) * 100.0, int(hlst.get("setpieces_placed", 0))
			])
		else:
			_recycle_inactive_pass("hl_region_pass", HlRegionLookScript, "HlRegionLookPass")
	if cd_region_pass != null:
		if CdRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CD_PASS") != "0":
			_dirty_passes["cd_region_pass"] = true
			var cdst: Dictionary = cd_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("cd_region_look (%s/%s): %d buckets, %d/%d/%d landforms, %d trees, %d understory, %d fauna (%.0f%% terr), %d setpieces, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(cdst.get("buckets_dressed", 0)), int(cdst.get("near_landforms", 0)), int(cdst.get("mid_landforms", 0)), int(cdst.get("far_landforms", 0)),
				int(cdst.get("trees_placed", 0)), int(cdst.get("understory_placed", 0)),
				int(cdst.get("fauna_total", 0)), float(cdst.get("terrestrial_fauna_ratio", 0.75)) * 100.0,
				int(cdst.get("setpieces_placed", 0)), int(cdst.get("trade_props", 0)), int(cdst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("cd_region_pass", CdRegionLookScript, "CdRegionLookPass")
	if sr_region_pass != null:
		if SrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SR_PASS") != "0":
			_dirty_passes["sr_region_pass"] = true
			var srst: Dictionary = sr_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("sr_region_look (%s/%s): %d buckets, %d/%d/%d landforms, %d trees, %d understory, %d fauna (%.0f%% terr), %d setpieces, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(srst.get("buckets_dressed", 0)), int(srst.get("near_landforms", 0)), int(srst.get("mid_landforms", 0)), int(srst.get("far_landforms", 0)),
				int(srst.get("trees_placed", 0)), int(srst.get("understory_placed", 0)),
				int(srst.get("fauna_total", 0)), float(srst.get("terrestrial_fauna_ratio", 0.75)) * 100.0,
				int(srst.get("setpieces_placed", 0)), int(srst.get("trade_props", 0)), int(srst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("sr_region_pass", SrRegionLookScript, "SrRegionLookPass")
	if hg_thermosynth_pass != null:
		if HgThermosynthScript.handles_station(current_biome_id, current_station_id) and OS.get_environment("KRATOR_HG_PASS") != "0":
			_dirty_passes["hg_thermosynth_pass"] = true
			var hgst: Dictionary = hg_thermosynth_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("hg_thermosynth (%s/%s [%s/%s]): hearths=%d dead=%d stills=%d glass=%d pipes=%d lamps=%d candles=%d siphons=%d waxpots=%d bellows=%d trade=%d hazards=%d" % [
				current_biome_id, current_station_id, str(hgst.get("family", "")), str(hgst.get("subkind", "")),
				int(hgst.get("hearth_trees", 0)), int(hgst.get("stalkdead_ring_count", 0)),
				int(hgst.get("still_trees", 0)), int(hgst.get("stillglass_trees", 0)),
				int(hgst.get("gill_pipes", 0)), int(hgst.get("gill_lamps", 0)),
				int(hgst.get("candles_lit", 0)), int(hgst.get("siphon_trees", 0)),
				int(hgst.get("siphon_waxpots", 0)), int(hgst.get("siphon_bellows", 0)),
				int(hgst.get("trade_props", 0)), int(hgst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("hg_thermosynth_pass", HgThermosynthScript, "HgThermosynthAndGillsPass")
	if rh_volcanic_pass != null:
		if RhVolcanicPassScript.handles_station(current_biome_id, current_station_id) and OS.get_environment("KRATOR_RH_PASS") != "0":
			_dirty_passes["rh_volcanic_pass"] = true
			var rhst: Dictionary = rh_volcanic_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("rh_volcanic (%s/%s [%s]): live=%d (coral=%d wire=%d foam=%d creep=%d) byprod=%d (egg=%d collar=%d bism=%d scar=%d blister=%d comb=%d skin=%d etch=%d) rigs=%d hazards=%d" % [
				current_biome_id, current_station_id, str(rhst.get("subkind", "")),
				int(rhst.get("live_guilds", 0)), int(rhst.get("chokecoral", 0)), int(rhst.get("wirevein", 0)),
				int(rhst.get("foamreef", 0)), int(rhst.get("fluxcreeper", 0)),
				int(rhst.get("surface_byproducts", 0)), int(rhst.get("staregg", 0)), int(rhst.get("throatcollar", 0)),
				int(rhst.get("bismuthnest", 0)), int(rhst.get("scarplug", 0)), int(rhst.get("bellblister", 0)),
				int(rhst.get("combplate", 0)), int(rhst.get("throatskin", 0)), int(rhst.get("etchhalo", 0)),
				int(rhst.get("trade_rigs_and_goods", 0)), int(rhst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("rh_volcanic_pass", RhVolcanicPassScript, "RhVolcanicPass")
	if vl_lava_pass != null:
		if VlLavaPassScript.handles_station(current_biome_id, current_station_id) and OS.get_environment("KRATOR_LAVA_PASS") != "0":
			_dirty_passes["vl_lava_pass"] = true
			var vlst: Dictionary = vl_lava_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("vl_lava (%s/%s [%s]): surfaces=%d upgraded=%d klava_cells=%d cones=%d lights=%d steam=%d hazards=%d" % [
				current_biome_id, current_station_id, str(vlst.get("subkind", "")),
				int(vlst.get("lava_surfaces", 0)), int(vlst.get("upgraded_meshes", 0)),
				int(vlst.get("klava_cells", 0)), int(vlst.get("spatter_cones", 0)),
				int(vlst.get("omni_lights", 0)), int(vlst.get("steam_plumes", 0)), int(vlst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("vl_lava_pass", VlLavaPassScript, "VlLavaPass")
	if kr_region_pass != null:
		if KrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_KR_PASS") != "0":
			_dirty_passes["kr_region_pass"] = true
			var krst: Dictionary = kr_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("kr_region_look (%s/%s): %d landforms, %d trees, %d understory, %d tier1 carnivores, %d active traps, %d fauna, %d setpieces, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(krst.get("landforms_placed", 0)), int(krst.get("trees_placed", 0)),
				int(krst.get("understory_placed", 0)), int(krst.get("tier1_carnivores_placed", 0)),
				int(krst.get("active_traps_placed", 0)), int(krst.get("fauna_total", 0)),
				int(krst.get("buildings_and_setpieces", 0)), int(krst.get("trade_cargo_placed", 0)),
				int(krst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("kr_region_pass", KrRegionLookScript, "KrRegionLookPass")
	if cb_region_pass != null:
		if CbRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CB_PASS") != "0":
			_dirty_passes["cb_region_pass"] = true
			var cbst: Dictionary = cb_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("cb_region_look (%s/%s): %d lungs (%d mouths, %d bells, %d husks, %d shed), %d flora, %d fauna, %d buildings, %d trade, %d hazards, %d taboos" % [
				current_biome_id, current_station_id,
				int(cbst.get("lungs_count", 0)), int(cbst.get("mouths_count", 0)),
				int(cbst.get("bells_count", 0)), int(cbst.get("husks_count", 0)),
				int(cbst.get("shed_husks_count", 0)), int(cbst.get("total_flora_instances", 0)),
				int(cbst.get("fauna_total", 0)), int(cbst.get("buildings_spawned", 0)),
				int(cbst.get("trade_cargo_spawned", 0)), int(cbst.get("hazards_added", 0)),
				int(cbst.get("taboos_added", 0))
			])
		else:
			_recycle_inactive_pass("cb_region_pass", CbRegionLookScript, "CbRegionLookPass")
	if ph_region_pass != null:
		if PhRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_PH_PASS") != "0":
			_dirty_passes["ph_region_pass"] = true
			var phst: Dictionary = ph_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("ph_region_look (%s/%s): %d fins, %d circles, %d alcoves, %d stencils, %d flora (bed_fid=%.2f), %d fauna, %d buildings, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(phst.get("fins_placed", 0)), int(phst.get("stone_circles", 0)),
				int(phst.get("seep_alcoves", 0)), int(phst.get("hand_stencil_panels", 0)),
				int(phst.get("total_flora", 0)), float(phst.get("bed_fidelity", 0.0)),
				int(phst.get("fauna_total", 0)), int(phst.get("buildings_placed", 0)),
				int(phst.get("trade_cargo_placed", 0)), int(phst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("ph_region_pass", PhRegionLookScript, "PhRegionLookPass")
	if ar_region_pass != null:
		if ArRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_AR_PASS") != "0":
			_dirty_passes["ar_region_pass"] = true
			var arst: Dictionary = ar_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("ar_region_look (%s/%s): %d webs, %d speleo, %d flora (%d sp), %d fauna, %d buildings, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(arst.get("webs_built", 0)), int(arst.get("speleo_features", 0)),
				int(arst.get("total_flora", 0)), int(arst.get("species_present", 0)),
				int(arst.get("fauna_total", 0)), int(arst.get("buildings_placed", 0)),
				int(arst.get("trade_cargo_placed", 0)), int(arst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("ar_region_pass", ArRegionLookScript, "ArRegionLookPass")
	if nw_region_pass != null:
		if NwRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NW_PASS") != "0":
			_dirty_passes["nw_region_pass"] = true
			var nwst: Dictionary = nw_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("nw_region_look (%s/%s): %d springs, %d treads, %d crystals, %d flora (%d sp), %d fauna, %d buildings, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(nwst.get("springs_built", 0)), int(nwst.get("sinter_treads", 0)),
				int(nwst.get("selenite_crystals", 0)),
				int(nwst.get("total_flora", 0)), int(nwst.get("species_present", 0)),
				int(nwst.get("fauna_total", 0)), int(nwst.get("buildings_placed", 0)),
				int(nwst.get("trade_cargo_placed", 0)), int(nwst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("nw_region_pass", NwRegionLookScript, "NwRegionLookPass")
	if nc_region_pass != null:
		if NcRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NC_PASS") != "0":
			_dirty_passes["nc_region_pass"] = true
			var ncst: Dictionary = nc_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("nc_region_look (%s/%s): %d arches, %d fall, %d flora (%d carn, %d lights), %d fauna, %d buildings, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(ncst.get("arches_built", 0)), int(ncst.get("waterfall_built", 0)),
				int(ncst.get("total_flora", 0)), int(ncst.get("carnivore_instances", 0)),
				int(ncst.get("monkeycup_lure_lights", 0)),
				int(ncst.get("fauna_total", 0)), int(ncst.get("buildings_placed", 0)),
				int(ncst.get("trade_cargo_placed", 0)), int(ncst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("nc_region_pass", NcRegionLookScript, "NcRegionLookPass")
	if tr_region_pass != null:
		if TrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_TR_PASS") != "0":
			_dirty_passes["tr_region_pass"] = true
			tr_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("tr_region_pass", TrRegionLookScript, "TrRegionLookPass")
	if gc_region_pass != null:
		if GcRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_GC_PASS") != "0":
			_dirty_passes["gc_region_pass"] = true
			gc_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("gc_region_pass", GcRegionLookScript, "GcRegionLookPass")
	if rp_region_pass != null:
		if RpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_RP_PASS") != "0":
			_dirty_passes["rp_region_pass"] = true
			rp_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("rp_region_pass", RpRegionLookScript, "RpRegionLookPass")
	if gs_region_pass != null:
		if GsRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_GS_PASS") != "0":
			_dirty_passes["gs_region_pass"] = true
			gs_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("gs_region_pass", GsRegionLookScript, "GsRegionLookPass")
	if ns_region_pass != null:
		if NsRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NS_PASS") != "0":
			_dirty_passes["ns_region_pass"] = true
			ns_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("ns_region_pass", NsRegionLookScript, "NsRegionLookPass")
	if db_region_pass != null:
		if DbRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DB_PASS") != "0":
			_dirty_passes["db_region_pass"] = true
			db_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("db_region_pass", DbRegionLookScript, "DbRegionLookPass")
	if sc_region_pass != null:
		if ScRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SC_PASS") != "0":
			_dirty_passes["sc_region_pass"] = true
			sc_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("sc_region_pass", ScRegionLookScript, "ScRegionLookPass")
	if no_region_pass != null:
		if NoRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NO_PASS") != "0":
			_dirty_passes["no_region_pass"] = true
			no_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("no_region_pass", NoRegionLookScript, "NoRegionLookPass")
	if cut_region_pass != null:
		if CutRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CUT_PASS") != "0":
			_dirty_passes["cut_region_pass"] = true
			cut_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("cut_region_pass", CutRegionLookScript, "CutRegionLookPass")
	if wr_region_pass != null:
		if WrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_WR_PASS") != "0":
			_dirty_passes["wr_region_pass"] = true
			wr_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("wr_region_pass", WrRegionLookScript, "WesternRegionLookPass")
	if na_region_pass != null:
		if NaRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NA_PASS") != "0":
			_dirty_passes["na_region_pass"] = true
			na_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("na_region_pass", NaRegionLookScript, "NwArchRegionLookPass")
	if ol_region_pass != null:
		if OlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_OL_PASS") != "0":
			_dirty_passes["ol_region_pass"] = true
			ol_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("ol_region_pass", OlRegionLookScript, "OutlandsRegionLookPass")
	if lx_region_pass != null:
		if LxRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_LX_PASS") != "0":
			_dirty_passes["lx_region_pass"] = true
			lx_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("lx_region_pass", LxRegionLookScript, "LeucoxeneRegionLookPass")
	if bi_region_pass != null:
		if BiRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_BI_PASS") != "0":
			_dirty_passes["bi_region_pass"] = true
			bi_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("bi_region_pass", BiRegionLookScript, "BatteredIsleRegionLookPass")
	if gp_region_pass != null:
		if GpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_GP_PASS") != "0":
			_dirty_passes["gp_region_pass"] = true
			gp_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("gp_region_pass", GpRegionLookScript, "GodstepRegionLookPass")
	if av_region_pass != null:
		if AvRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_AV_PASS") != "0":
			_dirty_passes["av_region_pass"] = true
			av_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("av_region_pass", AvRegionLookScript, "AncientsValleyRegionLookPass")
	if mc_region_pass != null:
		if McRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_MC_PASS") != "0":
			_dirty_passes["mc_region_pass"] = true
			var mcst: Dictionary = mc_region_pass.call("apply_station", world_root, current_station_id, sampler, self)
			print("mc_region_look (%s/%s): %d flora, %d fauna (%d dextral, %d sinistral), %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(mcst.get("flora_instances", 0)), int(mcst.get("fauna_instances", 0)),
				int(mcst.get("dextral_snails", 0)), int(mcst.get("sinistral_queens", 0)),
				int(mcst.get("trade_goods", 0)), int(mcst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("mc_region_pass", McRegionLookScript, "MatronsCoastRegionLookPass")
	if sh_region_pass != null:
		if ShRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SH_PASS") != "0":
			_dirty_passes["sh_region_pass"] = true
			var shst: Dictionary = sh_region_pass.call("apply_station", world_root, current_station_id, sampler, self)
			print("sh_region_look (%s/%s): %d flora, %d hammocks, %d galls, %d sky_ponds, %d fauna, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(shst.get("flora_instances", 0)), int(shst.get("hammock_spans", 0)),
				int(shst.get("drum_galls", 0)), int(shst.get("sky_pond_lenses", 0)),
				int(shst.get("fauna_instances", 0)), int(shst.get("trade_goods", 0)), int(shst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("sh_region_pass", ShRegionLookScript, "ShroudhillsRegionLookPass")
	if dd_region_pass != null:
		if DdRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DD_PASS") != "0":
			_dirty_passes["dd_region_pass"] = true
			var ddst: Dictionary = dd_region_pass.call("apply_station", world_root, current_station_id, sampler, self)
			print("dd_region_look (%s/%s): %d flora, %d fauna, %d structures, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(ddst.get("flora_instances", 0)), int(ddst.get("fauna_instances", 0)),
				int(ddst.get("structures", 0)), int(ddst.get("trade_goods", 0)), int(ddst.get("static_hazards", 0))
			])
		else:
			_recycle_inactive_pass("dd_region_pass", DdRegionLookScript, "DoubleDeltaRegionLookPass")
	if eh_region_pass != null:
		if EhRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_EH_PASS") != "0":
			_dirty_passes["eh_region_pass"] = true
			var ehst: Dictionary = eh_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("eh_region_look (%s/%s): guild=%s, %d trees, %d understory (dot_giant=%.2f), %d landforms, %d structures, %d fauna (%d sp), %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				str(ehst.get("guild", "")),
				int(ehst.get("trees", 0)), int(ehst.get("understory", 0)), float(ehst.get("mean_lean_dot_giant", 0.0)),
				int(ehst.get("landforms", 0)), int(ehst.get("structures", 0)),
				int(ehst.get("fauna_total", 0)), int(ehst.get("fauna_species", 0)),
				int(ehst.get("trade_cargo_placed", 0)), int(ehst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("eh_region_pass", EhRegionLookScript, "EhRegionLookPass")
	if sp_region_pass != null:
		if SpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SP_PASS") != "0":
			_dirty_passes["sp_region_pass"] = true
			var spst: Dictionary = sp_region_pass.call("apply_station", world_root, current_station_id, sampler, hazard_world)
			print("sp_region_look (%s/%s): %d trees, %d understory, %d landforms, %d structures, %d fauna, %d trade, %d hazards" % [
				current_biome_id, current_station_id,
				int(spst.get("trees", 0)), int(spst.get("understory", 0)),
				int(spst.get("landforms", 0)), int(spst.get("structures", 0)),
				int(spst.get("fauna", 0)), int(spst.get("trade_goods", 0)), int(spst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("sp_region_pass", SpRegionLookScript, "SpringhollowsRegionLookPass")
	if dp_region_pass != null:
		if DpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DP_PASS") != "0":
			_dirty_passes["dp_region_pass"] = true
			var dpst: Dictionary = dp_region_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("dp_region_pass (%s/%s): %d flora, %d landforms, %d structures, %d wrecks, %d fauna, %d trade_goods, %d air_pockets, %d hazards" % [
				current_biome_id, current_station_id,
				int(dpst.get("total_flora", 0)), int(dpst.get("landforms_built", 0)),
				int(dpst.get("structures", 0)), int(dpst.get("wrecks", 0)),
				int(dpst.get("fauna_total", 0)), int(dpst.get("trade_goods", 0)),
				int(dpst.get("air_pockets", 0)), int(dpst.get("hazards", 0))
			])
		else:
			_recycle_inactive_pass("dp_region_pass", DpRegionLookScript, "DeepsRegionLookPass")
			if underwater_fx != null:
				underwater_fx.reset_defaults()
				underwater_fx.visible = false
	if current_biome_id == "batteredisle" and current_station_id == "rampart" and world_root != null and sampler != null:
		# Rare Far-Inland Megatsunami-Castaway Ancient Ship Hulk on Battered Isle's +38 m WNW Rampart bench (below +56 m trimline!)
		AncientShipHulks.place_tsunami_inland_castaway_hulk(
			world_root, sampler, 112.0, -80.0, 0.0, 31.0, 0.14, 0, Vector2(-1.0, 0.0),
			null, {}, [], "BiRampartInlandTsunamiHulk_State0"
		)
	if ar_overlay_pass != null:
		var force_ov := _cli_ar_overlay or bool(ar_overlay_pass.get("force_overlay"))
		if ArOverlayPassScript.handles_station(current_biome_id, current_station_id, force_ov) and OS.get_environment("KRATOR_AR_OVERLAY") != "0":
			_dirty_passes["ar_overlay_pass"] = true
			var ovst: Dictionary = ar_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			print("ar_overlay_pass (%s/%s): %d dike_fins, %d lithophytes, %d webs, %d spiders, %d hazards" % [
				current_biome_id, current_station_id,
				int(ovst.get("dike_fins_placed", 0)), int(ovst.get("lithophytes_placed", 0)),
				int(ovst.get("overlay_webs_built", 0)), int(ovst.get("spiders_placed", 0)),
				int(ovst.get("hazards_added", 0))
			])
		else:
			_recycle_inactive_pass("ar_overlay_pass", ArOverlayPassScript, "ArOverlayPass")
	if db_overlay_pass != null:
		var force_db := _cli_db_overlay or bool(db_overlay_pass.get("force_overlay"))
		if DbOverlayPassScript.handles_station(current_biome_id, current_station_id, force_db) and OS.get_environment("KRATOR_DB_OVERLAY") != "0":
			_dirty_passes["db_overlay_pass"] = true
			db_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("db_overlay_pass", DbOverlayPassScript, "DbOverlayPass")
	if sc_overlay_pass != null:
		var force_sc := _cli_sc_overlay or bool(sc_overlay_pass.get("force_overlay"))
		if ScOverlayPassScript.handles_station(current_biome_id, current_station_id, force_sc) and OS.get_environment("KRATOR_SC_OVERLAY") != "0":
			_dirty_passes["sc_overlay_pass"] = true
			sc_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			_recycle_inactive_pass("sc_overlay_pass", ScOverlayPassScript, "ScOverlayPass")
	var is_ug := HgThermosynthScript.is_underground_station(current_biome_id, current_station_id) or DpRegionLookScript.is_underwater_station(current_biome_id, current_station_id)
	var owns_dedicated_landforms := current_biome_id in [
		"paintedhighlands", "arachnoids", "neouterwall", "necanyons", "tiers", "greatchasm",
		"ricochetpeaks", "greenstep", "nsemiarid", "dambasins", "scablands", "nwouterwall",
		"cut", "wouterwall", "farside", "crook", "veiledmountains", "arch",
		"steaming-seamounts", "drownlands", "arcflow", "outlands", "outland-gate",
		"nhighlands", "nwlowlands", "shighlands", "swhighlands", "swlowlands",
		"korona", "clivobredos", "crater-drylands", "savannah-rim",
		"northern-hyperjungle", "savage-hyperjungle", "k-guilin", "nwbay", "swbay", "ringisles",
		"leucoxene", "batteredisle", "godstep", "ancientsvalley",
		"matronscoast", "shroudhills", "doubledelta",
		"springhollows", "ehighlands", "deeps",
	]
	if not owns_dedicated_landforms:
		landform_pass.call("bind", sampler, station_center)
		understory_pass.call("bind", sampler, cam)
	grass_pass.call("bind", sampler, cam)
	landform_pass.visible = landforms_visible and (not is_ug) and (not owns_dedicated_landforms)
	understory_pass.visible = (cohorts_visible or understory_visible) and (not is_ug) and (not owns_dedicated_landforms)
	grass_pass.visible = grass_visible and (not is_ug) and not (current_biome_id in ["cut", "outlands", "leucoxene", "ancientsvalley", "matronscoast", "shroudhills", "doubledelta"]) and not (current_biome_id == "godstep" and current_station_id == "redlands") and not (current_biome_id == "ehighlands" and current_station_id == "lesser") and not (current_biome_id == "springhollows" and current_station_id == "fenestre")
	if micro_fauna_pass != null:
		micro_fauna_pass.call("setup_for_biome_station", current_biome_id, sampler)
		micro_fauna_pass.visible = micro_fauna_visible and (not is_ug)

	# 8. Refresh HostUI POIs, Minimap & Summary
	_refresh_station_ui(station_center)
	# 9. The weather toggle takes the station's climate (its Koppen codes and air, else the biome's crops record)
	if weather_ctl != null:
		weather_ctl.call("rebind", current_biome_id, s_rec, str(b_rec.get("region_note", "")), (current_biome_id + "/" + current_station_id).hash() & 0x7FFFFFFF)
	return true


func _recycle_inactive_pass(prop_name: String, script_res: Script, node_name: String) -> void:
	var cur := get(prop_name) as Node3D
	if cur == null:
		return
	if not bool(_dirty_passes.get(prop_name, false)):
		return
	_dirty_passes.erase(prop_name)
	if cur.has_method("clear_pass"):
		cur.call("clear_pass")
	remove_child(cur)
	cur.free()
	var fresh := script_res.new() as Node3D
	fresh.name = node_name
	add_child(fresh)
	set(prop_name, fresh)
	# Also release heavy static unparented GLB scene caches when leaving Caravan/Catch/Twins/Bowl biomes
	if prop_name in ["ct_station_pass", "tw_station_pass", "bc_region_pass"] and not (
		bool(_dirty_passes.get("ct_station_pass", false))
		or bool(_dirty_passes.get("tw_station_pass", false))
		or bool(_dirty_passes.get("bc_region_pass", false))
	):
		for sp_path: String in ["res://krator/caravan_spawner.gd", "res://catch_twins_bowl/ctb_caravans_and_fauna.gd"]:
			var sc: Script = load(sp_path) as Script
			if sc == null:
				continue
			for cname: String in ["_proto_cache", "_pack_cache", "_setpiece_cache", "_trade_cache"]:
				var dc_v: Variant = sc.get(cname)
				if dc_v is Dictionary:
					var dc := dc_v as Dictionary
					for v_n: Variant in dc.values():
						if is_instance_valid(v_n) and v_n is Node and (v_n as Node).get_parent() == null:
							(v_n as Node).free()
					dc.clear()
			if sp_path.ends_with("ctb_caravans_and_fauna.gd"):
				sc.set("_setpiece_loaded", false)


func _release_cross_biome_static_caches(prev_bid: String) -> void:
	for rec: Array in [
		["res://krator/ktex_wire.gd", ["_tex_cache", "_packs"], ""],
		["res://krator/kproc_mesh.gd", ["_tex_cache", "_lib_cache"], ""],
		["res://arid_east/ae_fauna_and_sites.gd", ["_glb_cache", "_fauna_pbr_mats"], ""],
		["res://tectonic_basin/tb_fauna_and_homesteads.gd", ["_glb_scene_cache", "_hexapod_fallback_mats"], ""],
		["res://ring_sea_hyperjungle/rs_fauna_and_sites.gd", ["_fauna_pbr_mats"], ""],
		["res://oidong_highrift/oh_serene_fauna.gd", ["_trail_cache"], "_trail_loaded"],
		["res://krator/trailside_setpieces.gd", ["_glb_root_cache", "_loaded_glbs"], ""],
		["res://krator/catch_bowl_network.gd", ["_kit_proto_cache", "_loaded_kit_glbs"], ""],
		["res://ehighlands/eh_region_look.gd", ["_glb_cache"], ""],
		["res://mountain_volcano_glacier/mvg_fauna.gd", ["_glb_cache"], ""],
	]:
		var sc: Script = load(str(rec[0])) as Script
		if sc == null:
			continue
		for cname: String in (rec[1] as Array):
			var dv: Variant = sc.get(cname)
			if dv is Dictionary:
				var d := dv as Dictionary
				for vn: Variant in d.values():
					if is_instance_valid(vn) and vn is Node and (vn as Node).get_parent() == null:
						(vn as Node).free()
				d.clear()
		var flag_nm := str(rec[2])
		if flag_nm != "":
			sc.set(flag_nm, false)
	var hl_sc: Script = load("res://highlands_lowlands/hl_fauna_and_sites.gd") as Script
	if hl_sc != null:
		var fsc: Variant = hl_sc.get("_frontier_scene")
		if is_instance_valid(fsc) and fsc is Node and (fsc as Node).get_parent() == null:
			(fsc as Node).free()
		hl_sc.set("_frontier_scene", null)
	if prev_bid == "xanadu":
		var xa_sc: Script = load("res://xanadu/xa_pbr_materials.gd") as Script
		if xa_sc != null:
			xa_sc.set("_shared_instance", null)


func _sanitize_imported_atmos(wroot: Node3D) -> void:
	if wroot == null:
		return
	var atm := wroot.get_node_or_null("Atmos")
	if atm == null:
		return
	# Keep any local FogVolume nodes, remove duplicate WorldEnvironment / DirectionalLight3D so KratorSky owns lighting
	for ch: Node in atm.get_children():
		if ch is WorldEnvironment or ch is DirectionalLight3D:
			atm.remove_child(ch)
			ch.free()


static func _uf_find(parent: PackedInt32Array, x: int) -> int:
	var r := x
	while parent[r] != r:
		r = parent[r]
	var cur := x
	while cur != r:
		var nxt := parent[cur]
		parent[cur] = r
		cur = nxt
	return r


static func _support_cell(wx: float, wy: float, wz: float) -> Vector3i:
	return Vector3i(int(floor(wx / 6.0)), int(floor(wy / 6.0)), int(floor(wz / 6.0)))


static func _has_support_near(support: Dictionary, wx: float, wy: float, wz: float) -> bool:
	var c0 := _support_cell(wx, wy, wz)
	for dz: int in range(-1, 2):
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				if support.has(c0 + Vector3i(dx, dy, dz)):
					return true
	return false


func _sanitize_imported_flora(wroot: Node3D) -> void:
	if wroot == null or sampler == null:
		return
	# Remove chunk-box LodPrefix inside the 480 m testbed tile so trunks never cull ahead of crowns or clobber filtered buffers
	var lp: Node = wroot.get_node_or_null("LodPrefix")
	if lp != null:
		wroot.remove_child(lp)
		lp.free()

	var support_cells: Dictionary = {}
	var wood_jobs: Array[Dictionary] = []

	# 1. Inspect & sanitize Buckets: hide minRange>0 stand-ins (rift/far hyperboloids, xanadu/xfar blobs), disable
	#    altitude-clipping visibility_range_end, and index grounded rock/wood support cells.
	var buckets_node := wroot.get_node_or_null("Buckets")
	if buckets_node != null:
		for ch_b: Node in buckets_node.get_children():
			var mi := ch_b as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var bmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var bid_str := (str(bmeta.get("id", "")) + " " + str(bmeta.get("name", "")) + " " + str(bmeta.get("label", "")) + " " + mi.name).to_lower()
			var is_standin := mi.visibility_range_begin > 0.5 or bid_str.contains("/far") or bid_str.contains("/nfar") or bid_str.contains("/xfar") or bid_str.contains("/imp") or bid_str.begins_with("far ") or bid_str.contains("imptrees") or bid_str.contains("imptableland") or bid_str.contains("impcoast") or bid_str.contains("impostor")
			if is_standin:
				mi.visible = false
				mi.set_meta("bt_hidden_standin", true)
				continue

			mi.visibility_range_begin = 0.0
			mi.visibility_range_end = 0.0
			mi.set_instance_shader_parameter("lod_y", Vector4.ZERO)

			if not (mi.mesh is ArrayMesh):
				continue
			var am := mi.mesh as ArrayMesh
			if am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr := am.surface_get_arrays(0)
			if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if V.size() < 3:
				continue

			var is_solid_host := bid_str.contains("host") or bid_str.contains("rock") or bid_str.contains("stone") or bid_str.contains("cliff") or bid_str.contains("alcove") or bid_str.contains("arcade") or bid_str.contains("pipe") or bid_str.contains("gill") or bid_str.contains("candle") or bid_str.contains("pueblo") or bid_str.contains("gate") or bid_str.contains("stack") or str(bmeta.get("kit", "")) == "host"
			if is_solid_host:
				var s_step := maxi(1, int(V.size() / 24000))
				for vi: int in range(0, V.size(), s_step):
					var wp_s := mi.position + V[vi]
					support_cells[_support_cell(wp_s.x, wp_s.y, wp_s.z)] = true
				continue

			var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
			if IDX.is_empty():
				IDX.resize(V.size())
				for vi2: int in V.size():
					IDX[vi2] = vi2

			var nv := V.size()
			var parent := PackedInt32Array()
			parent.resize(nv)
			for vi3: int in nv:
				parent[vi3] = vi3
			# Weld coincident seam vertices on a 0.40 m grid so split-UV bark cylinders stay one component
			var weld_map: Dictionary = {}
			for vi4: int in nv:
				var wp0 := mi.position + V[vi4]
				var qk := Vector3i(int(floor(wp0.x * 2.5)), int(floor(wp0.y * 2.5)), int(floor(wp0.z * 2.5)))
				if weld_map.has(qk):
					var prev_v: int = int(weld_map[qk])
					var ra := _uf_find(parent, vi4)
					var rb := _uf_find(parent, prev_v)
					if ra != rb:
						parent[ra] = rb
				else:
					weld_map[qk] = vi4
			var n_tri := int(IDX.size() / 3)
			for ti: int in n_tri:
				var a0 := _uf_find(parent, IDX[ti * 3])
				var a1 := _uf_find(parent, IDX[ti * 3 + 1])
				var a2 := _uf_find(parent, IDX[ti * 3 + 2])
				if a0 != a1:
					parent[a1] = a0
				if a0 != a2:
					parent[a2] = a0

			var comp_min_agl: Dictionary = {}
			var comp_max_agl: Dictionary = {}
			for vi5: int in nv:
				var r5 := _uf_find(parent, vi5)
				parent[vi5] = r5
				var wp5 := mi.position + V[vi5]
				var gh5: float = float(sampler.call("terrain_h", wp5.x, wp5.z))
				var agl5 := wp5.y - gh5
				if not comp_min_agl.has(r5) or agl5 < float(comp_min_agl[r5]):
					comp_min_agl[r5] = agl5
				if not comp_max_agl.has(r5) or agl5 > float(comp_max_agl[r5]):
					comp_max_agl[r5] = agl5

			var comp_ok: Dictionary = {}
			for rk_v: Variant in comp_min_agl.keys():
				var rk: int = int(rk_v)
				if float(comp_min_agl[rk]) <= 3.2:
					comp_ok[rk] = true
			for vi6: int in nv:
				if comp_ok.has(parent[vi6]):
					var wp6 := mi.position + V[vi6]
					support_cells[_support_cell(wp6.x, wp6.y, wp6.z)] = true

			wood_jobs.append({
				"mi": mi, "am": am, "arr": arr, "V": V, "IDX": IDX,
				"parent": parent, "comp_ok": comp_ok, "comp_max_agl": comp_max_agl
			})

	# Propagate support upward across touching multi-bucket branches (3 passes)
	for _pass_i: int in 3:
		var added_any := false
		for job: Dictionary in wood_jobs:
			var mi_j: MeshInstance3D = job["mi"]
			var V_j: PackedVector3Array = job["V"]
			var par_j: PackedInt32Array = job["parent"]
			var ok_j: Dictionary = job["comp_ok"]
			var newly_ok: Dictionary = {}
			var v_stride := maxi(1, int(V_j.size() / 6000))
			for vi_p: int in range(0, V_j.size(), v_stride):
				var rp := par_j[vi_p]
				if ok_j.has(rp) or newly_ok.has(rp):
					continue
				var wp_p := mi_j.position + V_j[vi_p]
				if _has_support_near(support_cells, wp_p.x, wp_p.y, wp_p.z):
					newly_ok[rp] = true
			if not newly_ok.is_empty():
				added_any = true
				for rk_new: Variant in newly_ok.keys():
					ok_j[int(rk_new)] = true
				for vi_ins: int in range(0, V_j.size(), v_stride):
					if newly_ok.has(par_j[vi_ins]):
						var wp_i := mi_j.position + V_j[vi_ins]
						support_cells[_support_cell(wp_i.x, wp_i.y, wp_i.z)] = true
		if not added_any:
			break

	# Strip ungrounded border-sliced floating limb triangles from wood Buckets
	for job2: Dictionary in wood_jobs:
		var IDX2: PackedInt32Array = job2["IDX"]
		var par2: PackedInt32Array = job2["parent"]
		var ok2: Dictionary = job2["comp_ok"]
		var max_agl2: Dictionary = job2["comp_max_agl"]
		var n_tri2 := int(IDX2.size() / 3)
		var dropped_tris := 0
		for ti2: int in n_tri2:
			var r_tri := par2[IDX2[ti2 * 3]]
			if not ok2.has(r_tri) and float(max_agl2.get(r_tri, 0.0)) > 3.5:
				dropped_tris += 1
		if dropped_tris > 0:
			var mi2: MeshInstance3D = job2["mi"]
			if dropped_tris >= n_tri2:
				mi2.visible = false
			else:
				var keep_idx := PackedInt32Array()
				keep_idx.resize((n_tri2 - dropped_tris) * 3)
				var dst := 0
				for ti3: int in n_tri2:
					var i0 := IDX2[ti3 * 3]
					var r_t := par2[i0]
					if not ok2.has(r_t) and float(max_agl2.get(r_t, 0.0)) > 3.5:
						continue
					keep_idx[dst] = i0
					keep_idx[dst + 1] = IDX2[ti3 * 3 + 1]
					keep_idx[dst + 2] = IDX2[ti3 * 3 + 2]
					dst += 3
				var arr2: Array = job2["arr"]
				arr2[Mesh.ARRAY_INDEX] = keep_idx
				var am2: ArrayMesh = job2["am"]
				var surf_m := am2.surface_get_material(0)
				var clean_am := ArrayMesh.new()
				clean_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
				if surf_m != null:
					clean_am.surface_set_material(0, surf_m)
				mi2.mesh = clean_am

	# 2. Inspect & sanitize Items: hide stand-ins, clear LOD cull, couple leaf sway to branches, fix thin_turf,
	#    register grounded tall stems (Calamites, palms, bamboo), and prune floating orphan leaf/vine instances.
	var items_node := wroot.get_node_or_null("Items")
	if items_node == null:
		return
	var filter_candidates: Array[MultiMeshInstance3D] = []
	var struct_stem_mmis: Array[MultiMeshInstance3D] = []
	var dup_mats: Dictionary = {}

	for ch_i: Node in items_node.get_children():
		var mmi := ch_i as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var imeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var iid_str := (str(imeta.get("id", "")) + " " + str(imeta.get("name", "")) + " " + str(imeta.get("label", "")) + " " + mmi.name).to_lower()
		var is_item_standin := mmi.visibility_range_begin > 0.5 or iid_str.contains("/far") or iid_str.contains("/nfar") or iid_str.contains("/xfar") or iid_str.contains("/imp") or iid_str.contains("imptrees") or iid_str.contains("imptableland") or iid_str.contains("impcoast") or iid_str.contains("impostor") or iid_str.begins_with("far ")
		if is_item_standin:
			mmi.visible = false
			mmi.set_meta("bt_hidden_standin", true)
			continue

		mmi.visibility_range_begin = 0.0
		mmi.visibility_range_end = 0.0
		mmi.set_instance_shader_parameter("lod_y", Vector4.ZERO)
		mmi.multimesh.visible_instance_count = -1

		var is_dyn := bool(imeta.get("dynamic", false))
		var mm := mmi.multimesh
		var n_inst := mm.instance_count
		if n_inst <= 0:
			continue
		var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		var buf := mm.buffer
		var aabb := mm.mesh.get_aabb()
		var is_struct_stem := iid_str.contains("trunk") or iid_str.contains("rod") or iid_str.contains("stems") or iid_str.contains("limb") or iid_str.contains("branch") or iid_str.contains("culm")
		var is_wood_3d := iid_str.contains(":bark") or iid_str.contains(":root") or iid_str.contains(":trumpet") or str(imeta.get("family", "")) == "bark" or (is_struct_stem and maxf(aabb.size.x, aabb.size.z) > 2.5)
		var wood_verts := PackedVector3Array()
		var wood_v_step := 1
		if is_wood_3d and mm.mesh is ArrayMesh and (mm.mesh as ArrayMesh).get_surface_count() > 0:
			var w_arr := (mm.mesh as ArrayMesh).surface_get_arrays(0)
			if w_arr.size() > Mesh.ARRAY_VERTEX and w_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				wood_verts = w_arr[Mesh.ARRAY_VERTEX]
				wood_v_step = maxi(1, int(wood_verts.size() / 900))

		# Sample mean AGL & register grounded tall stems and 3D branching tree boughs into support_cells
		var agl_sum := 0.0
		var agl_cnt := 0
		if not is_dyn:
			for i_s: int in n_inst:
				var o_s := i_s * stride
				if o_s + 11 >= buf.size():
					break
				var w_pos := Vector3(mmi.position.x + buf[o_s + 3], mmi.position.y + buf[o_s + 7], mmi.position.z + buf[o_s + 11])
				var col_x := Vector3(buf[o_s], buf[o_s + 4], buf[o_s + 8])
				var col_y := Vector3(buf[o_s + 1], buf[o_s + 5], buf[o_s + 9])
				var col_z := Vector3(buf[o_s + 2], buf[o_s + 6], buf[o_s + 10])
				var p_a := w_pos + col_y * aabb.position.y
				var p_b := w_pos + col_y * (aabb.position.y + aabb.size.y)
				var bot_y := minf(p_a.y, p_b.y)
				var top_y := maxf(p_a.y, p_b.y)
				var gh_s: float = float(sampler.call("terrain_h", w_pos.x, w_pos.z))
				if i_s < 32:
					agl_sum += (w_pos.y - gh_s)
					agl_cnt += 1
				if bot_y <= gh_s + 3.6 and top_y >= gh_s + 2.0:
					var seg_len := maxf(p_a.distance_to(p_b), 1.0)
					var n_seg := clampi(int(ceil(seg_len / 2.8)), 1, 20)
					for ks: int in range(n_seg + 1):
						var ps := p_a.lerp(p_b, float(ks) / float(n_seg))
						support_cells[_support_cell(ps.x, ps.y, ps.z)] = true
					if not wood_verts.is_empty():
						for wvi: int in range(0, wood_verts.size(), wood_v_step):
							var lv := wood_verts[wvi]
							var wp_v := w_pos + col_x * lv.x + col_y * lv.y + col_z * lv.z
							support_cells[_support_cell(wp_v.x, wp_v.y, wp_v.z)] = true
			if is_struct_stem:
				struct_stem_mmis.append(mmi)
			var keep_aerial_tb := (
				current_biome_id in ["loom-chasms", "siphon-pits", "slabfields"]
				and (
					iid_str.contains("loom-chasms/")
					or iid_str.contains("siphon/")
					or iid_str.contains("slabfields/")
					or iid_str.contains("lichen")
					or iid_str.contains("pleatcol")
					or iid_str.contains("hwthorn")
					or iid_str.contains("dikesilk")
				)
			)
			if not keep_aerial_tb:
				filter_candidates.append(mmi)

		if mmi.material_override is ShaderMaterial:
			var sm_i := mmi.material_override as ShaderMaterial
			if sm_i.shader != null and sm_i.shader.resource_path.ends_with("foliage.gdshader"):
				var is_turf := iid_str.contains("gturf") or iid_str.contains("turf") or iid_str.contains("sward") or iid_str.contains("tuss") or iid_str.contains("ichu")
				var mean_agl := (agl_sum / float(agl_cnt)) if agl_cnt > 0 else 0.0
				var need_anchor := (not is_dyn) and (not is_turf) and mean_agl > 2.2
				if is_turf or need_anchor:
					var mkey := "%d|%d|%d" % [sm_i.get_instance_id(), 1 if is_turf else 0, 1 if need_anchor else 0]
					if not dup_mats.has(mkey):
						var dm := sm_i.duplicate() as ShaderMaterial
						if is_turf:
							dm.set_shader_parameter("thin_turf", true)
						if need_anchor:
							dm.set_shader_parameter("root_anchor", 1.0)
						dup_mats[mkey] = dm
					mmi.material_override = dup_mats[mkey]
			elif sm_i.shader != null and sm_i.shader.resource_path.ends_with("bark.gdshader"):
				var is_beam_cyl := (not is_dyn) and absf(aabb.position.y + 0.5) < 0.08 and absf(aabb.size.y - 1.0) < 0.08 and (iid_str.contains("rod") or iid_str.contains("stems") or iid_str.contains("twig") or iid_str.contains("culm"))
				if is_beam_cyl:
					var bkey := "beam|%d" % sm_i.get_instance_id()
					if not dup_mats.has(bkey):
						var bdm := sm_i.duplicate() as ShaderMaterial
						bdm.set_shader_parameter("beam_taper", true)
						dup_mats[bkey] = bdm
					mmi.material_override = dup_mats[bkey]

	# Propagate support along elevated structural branches/rods/culms (e.g. Candelabra Cecropia forks, upper bamboo, boughs)
	if not support_cells.is_empty() and not struct_stem_mmis.is_empty():
		for _pass_i: int in range(2):
			for smmi: MultiMeshInstance3D in struct_stem_mmis:
				var smm := smmi.multimesh
				var sn := smm.instance_count
				var sstride := 12 + (4 if smm.use_colors else 0) + (4 if smm.use_custom_data else 0)
				var sbuf := smm.buffer
				var saabb := smm.mesh.get_aabb()
				for si: int in sn:
					var so := si * sstride
					if so + 11 >= sbuf.size():
						break
					var sw := Vector3(smmi.position.x + sbuf[so + 3], smmi.position.y + sbuf[so + 7], smmi.position.z + sbuf[so + 11])
					var scy := Vector3(sbuf[so + 1], sbuf[so + 5], sbuf[so + 9])
					var spa := sw + scy * saabb.position.y
					var spb := sw + scy * (saabb.position.y + saabb.size.y)
					if _has_support_near(support_cells, spa.x, spa.y, spa.z) or _has_support_near(support_cells, spb.x, spb.y, spb.z) or _has_support_near(support_cells, sw.x, sw.y, sw.z):
						var slen := maxf(spa.distance_to(spb), 1.0)
						var sseg := clampi(int(ceil(slen / 2.8)), 1, 20)
						for sk: int in range(sseg + 1):
							var spt := spa.lerp(spb, float(sk) / float(sseg))
							support_cells[_support_cell(spt.x, spt.y, spt.z)] = true

	# Prune elevated orphan static instances (floating border-sliced foliage/vines with no trunk/stem/cliff support nearby)
	if not support_cells.is_empty():
		for mmi_f: MultiMeshInstance3D in filter_candidates:
			var mm_f := mmi_f.multimesh
			var n_f := mm_f.instance_count
			var stride_f := 12 + (4 if mm_f.use_colors else 0) + (4 if mm_f.use_custom_data else 0)
			var buf_f := mm_f.buffer
			var aabb_f := mm_f.mesh.get_aabb()
			var drop_list := PackedByteArray()
			drop_list.resize(n_f)
			var dropped_n := 0
			for i_f: int in n_f:
				var o_f := i_f * stride_f
				if o_f + 11 >= buf_f.size():
					break
				var wf := Vector3(mmi_f.position.x + buf_f[o_f + 3], mmi_f.position.y + buf_f[o_f + 7], mmi_f.position.z + buf_f[o_f + 11])
				var cy_f := Vector3(buf_f[o_f + 1], buf_f[o_f + 5], buf_f[o_f + 9])
				var pa_f := wf + cy_f * aabb_f.position.y
				var pb_f := wf + cy_f * (aabb_f.position.y + aabb_f.size.y)
				var bot_yf := minf(pa_f.y, pb_f.y)
				var gh_f: float = float(sampler.call("terrain_h", wf.x, wf.z))
				if bot_yf > gh_f + 3.6:
					if not _has_support_near(support_cells, wf.x, wf.y, wf.z) and not _has_support_near(support_cells, pa_f.x, pa_f.y, pa_f.z) and not _has_support_near(support_cells, pb_f.x, pb_f.y, pb_f.z):
						drop_list[i_f] = 1
						dropped_n += 1
			if dropped_n > 0:
				var keep_n := n_f - dropped_n
				if keep_n <= 0:
					mmi_f.visible = false
					mmi_f.set_meta("bt_hidden_standin", true)
				else:
					var new_buf := PackedFloat32Array()
					new_buf.resize(keep_n * stride_f)
					var dst_f := 0
					for i_k: int in n_f:
						if drop_list[i_k] != 0:
							continue
						var src_o := i_k * stride_f
						for s_k: int in stride_f:
							new_buf[dst_f + s_k] = buf_f[src_o + s_k]
						dst_f += stride_f
					mm_f.instance_count = keep_n
					mm_f.buffer = new_buf


func _soil_layer_for_biome(bid: String, stand: String) -> int:
	if bid == "ricochetpeaks":
		return 3 if current_station_id in ["glasssheet", "highbowl"] else 1
	if bid == "greenstep":
		return 3 if current_station_id == "rilleforge" else (0 if current_station_id == "loamstep" else 1)
	if bid == "tiers":
		return 3 if current_station_id == "tread" else (2 if current_station_id == "canyon" else 0)
	if bid == "greatchasm":
		return 3
	if bid == "paintedhighlands":
		return 2 if current_station_id in ["bloom", "cliff"] else 3
	if bid == "arachnoids":
		if current_station_id in ["nexus", "fumarole"]:
			return 1
		if current_station_id == "ledges":
			return 2
		return 3
	if bid == "clivobredos":
		if current_station_id in ["bells", "tin-flume", "stair"]:
			return 1 # dense-air hyperjungle humus & cloud-belt bryophyte moss
		if current_station_id == "husks":
			return 3 # sturzstrom megabreccia talus & paramo buttress
		return 2 # +3,000 m frost-sorted paramo tussock & breath-meadow turf
	if bid == "korona":
		if current_station_id in ["planthell", "hollow", "sima"]:
			return 1 # acid black-peat bog & abyssal rainforest humus
		if current_station_id == "basin":
			return 0 # lush fertile Tiers' Lake alluvial meadow
		if current_station_id == "silkhead":
			return 2 # high tepui lip turf
		return 3 # bare orthoquartzite pavement, red arkose sand, halite pan & hoar scree
	if bid in ["loom-chasms", "siphon-pits", "slabfields"]:
		if current_station_id in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			return 2 # fertile Yuni piedmont, terrace & warm-oasis loess soil
		return 3 # flood-basalt scarp, halite evaporite & subpolar maar regolith
	if stand == "treeless" or bid in ["bowl-sedesert", "catch", "twins", "ebadlands", "eastabyss", "godthrone", "throne", "rheolith", "copperglacier", "godshearth", "galvanic", "geyser"]:
		if bid == "throne" and stand == "climax":
			return 1 # kipuka forest humus pocket surrounded by basalt/lapilli
		if bid == "geyser" and current_station_id in ["cove", "stills", "corona"]:
			return 1 # warm humid geothermal rainforest/littoral humus
		return 3 # gravel / scree / mineral crust / welded tuff regolith
	if bid in ["xanadu", "oidong", "ehighlands", "ringisles", "savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "nhighlands", "swhighlands", "swlowlands", "nwlowlands", "shighlands"] and stand == "climax":
		return 1 # forest moss & rich tropical/montane humus
	if bid in ["highrift", "riftrim", "seouterwall", "stalker-gate", "godstep", "ehighlands", "firebliss", "labyrinth", "nhighlands", "shighlands", "swhighlands"]:
		return 2 # alpine / montane / mammoth-steppe loess turf
	return 0     # lush valley / coastal island grass


func _strata_palette_for_station(bid: String, sid: String) -> int:
	if bid == "ebadlands":
		if sid in ["hoodoos", "waste"]:
			return 21 # 7-color polychrome Chinle/Danxia marls + vertical fall-line erosion rills
		if sid in ["canyons", "slot-escarpment"]:
			return 22 # cross-bedded Navajo sandstone + vertical dark manganese desert-varnish seep ribbons
		return 16     # jointed montane / periglacial tundra granite batholith
	if bid == "rheolith":
		return 1
	if bid == "eastabyss":
		return 23     # dual-zone white aragonite / rose-halite evaporite strand + tilted redbed arkose scarp
	if bid == "opalvalley":
		return 3 if sid in ["lowerbed", "riftmouth"] else 2
	if bid == "godshearth":
		return 4
	if bid == "godthrone":
		if sid == "rim":
			return 6
		if sid == "blood":
			return 7
		return 5
	if bid == "copperglacier":
		return 8
	if bid == "firebliss":
		return 9
	if bid == "galvanic":
		return 10
	if bid == "labyrinth":
		return 11
	if bid == "catch":
		return 12
	if bid == "twins":
		return 13
	if bid == "bowl-sedesert":
		return 12 if sid in ["bowl", "jabal-solta"] else 14
	if bid == "seouterwall":
		if sid in ["gatetarn", "jadecrest"]:
			return 16
		if sid == "coppertarn":
			return 8
		return 15
	if bid == "stalker-gate":
		return 15
	if bid == "oidong":
		return 16
	if bid == "highrift":
		return 17
	if bid == "loom-chasms":
		return 18
	if bid == "siphon-pits":
		return 19
	if bid == "slabfields":
		if sid == "siphon-breach":
			return 19
		if sid == "warp-head":
			return 18
		return 20
	if bid in ["nwbay", "k-guilin"]:
		return 24 # tropical marine & tower karst limestone, vertical rain flutes & intertidal visor
	if bid in ["swbay", "ringisles"]:
		return 25 # cream coquina & epidote-garnet-magnetite skarn-marble
	if bid in ["savage-hyperjungle", "northern-hyperjungle"]:
		return 26 # Tharnish red-laterite & mossy hyperjungle humus mosaic
	if bid == "throne":
		return 27 # hot-spot titanium-basalt, acid-plume ochre ash & brimstone sulfur veins
	if bid == "geyser":
		if sid == "ice":
			return 8 # glaciated high-wall gneiss & firn ice hollow
		if sid == "puna":
			return 14 # high-Andean borate/salar basin & dark volcanic scree
		return 4 # opaline geyserite sinter terraces & hydrothermal mineral crusts
	if bid == "swhighlands":
		return 31 if sid == "treeline" else 28 # diagonal Liesegang sandstone, wrinkle-fold karst & ammolite lenses (megabreccia at treeline)
	if bid == "swlowlands":
		return 29 # oolitic carbonate-shelf limestone ledges & terra-rossa seams
	if bid == "nwlowlands":
		return 30 # incised blue-grey marl gorge & red flood-silt rim cap
	if bid == "nhighlands":
		return 31 # shattered impact megabreccia & jointed sandstone slickrock
	if bid == "shighlands":
		return 33 if sid == "shumar" else 32 # 32 = helical mossy alpine granite; 33 = Shumari natural ablaq basalt-limestone
	if bid == "hearths":
		return 4 # hydrothermal gypsum / selenite cavern sinter
	if bid == "crater-drylands":
		if sid == "south":
			return 27 # titanium-basalt flows & red regolith
		if sid == "salt":
			return 12 # polygonal halite salt pans
		if sid == "edge":
			return 29 # carbonate-shelf limestone & red termite earth
		return 16 # differentiated impact-melt granophyre kopje batholith
	if bid == "savannah-rim":
		if sid == "rim-slope":
			return 22 # stratified redbed caprock scarp
		return 26 # red-laterite breakaways & pisolitic ironstone savannah
	if bid == "clivobredos":
		return 31 # Outer-Wall impact megabreccia & mossy cloud-belt ledges
	if bid == "paintedhighlands":
		return 21 # folded Danxia red-sandstone & 10-bed polychrome bentonite badlands
	if bid == "arachnoids":
		return 16 if sid == "frostrim" else 18 # radial Fe-Ti flood-basalt colonnade / periglacial granite
	if bid == "korona":
		if sid == "planthell":
			return 27 # flow-banded obsidian pancake dome & steaming volcanic apron
		if sid == "gorge":
			return 22 # cross-bedded redbed arkose sandstone & dark desert varnish
		if sid == "trench":
			return 23 # tilted quartzite/redbed scarp + white halite evaporite salt pan
		if sid == "hoar":
			return 8 # frost-shattered quartzite table & blue seep ice
		return 18 # dark jointed Precambrian orthoquartzite cliffs & rust iron-seep horizons
	return 0


func _cliff_tint_for_biome(bid: String) -> Vector3:
	if bid == "loom-chasms":
		return Vector3(0.95, 0.91, 0.87) # flood-basalt entablature/colonnade, brick-red bole & Lake Nim halite
	if bid == "siphon-pits":
		return Vector3(0.96, 0.93, 0.88) # maar-diatreme basalt, base-surge ash-tuff & amber sulfur-wax sinter
	if bid == "slabfields":
		return Vector3(0.95, 0.92, 0.89) # 7-9 deg South-tilted flood-basalt flows, red bole slide-planes & collapse scars
	if bid == "oidong":
		return Vector3(0.98, 0.98, 0.96) # pale Tibetan biotite-granite, jade-white marble & mossy clefts
	if bid == "highrift":
		return Vector3(0.96, 0.94, 0.96) # tilted redbeds, specular hematitic fault-mirror & epithermal amethyst/opal tuff
	if bid == "godshearth":
		return Vector3(1.00, 0.94, 0.88) # titanium-basalt scarps striped with blazing Pele's-Amber volcanic glass horizons
	if bid == "godthrone":
		return Vector3(0.96, 0.90, 0.86) # airless ilmenite-basalt, orange glass-beads & Bloodfalls hematite
	if bid == "copperglacier":
		return Vector3(0.94, 0.98, 1.00) # crisp banded gneiss & malachite/azurite skarn contacts
	if bid == "firebliss":
		return Vector3(0.98, 0.94, 0.90) # flow-banded basalt, obsidian-pancake coulees & solfatara sulfur
	if bid == "galvanic":
		return Vector3(1.02, 0.88, 0.80) # red leached iron-hat gossan & oxidized pyrite sulfide beds
	if bid == "labyrinth":
		return Vector3(1.00, 0.94, 0.86) # ponded flood-basalt, impact megabreccia & warm golden-buff aeolian loess
	if bid == "catch":
		return Vector3(1.00, 0.96, 0.88) # aragonite/trona lacustrine strand beds & White-Dragon evaporite marl
	if bid == "twins":
		return Vector3(0.92, 0.93, 0.96) # columnar titanium-basalt, vitreous obsidian & hydrothermal sinter veins
	if bid == "bowl-sedesert":
		return Vector3(1.02, 0.88, 0.76) # cross-bedded red-ochre sandstone, desert varnish & rose-halite Kaluts
	if bid == "ebadlands":
		return Vector3(1.02, 0.90, 0.82) # polychrome Chinle marls, cross-bedded Navajo sandstone & dark desert varnish
	if bid == "eastabyss":
		return Vector3(0.98, 0.90, 0.84) # white aragonite / rose-halite evaporite strand benches & tilted redbed arkose scarps
	if bid in ["seouterwall", "stalker-gate"]:
		return Vector3(0.95, 0.94, 0.92) # Outer Wall impact megabreccia, suevite glass & pseudotachylite veins
	if bid == "opalvalley":
		return Vector3(1.00, 0.96, 0.92) # warm rhyolite / ironstone / fire-opal tuff beds
	if bid == "throne":
		return Vector3(0.76, 0.72, 0.70) # dark titanium-basalt & warm fumarole oxide rim
	if bid == "rheolith":
		return Vector3(1.04, 0.96, 0.88) # sunlit cream/rose welded rheomorphic tuff
	if bid == "ringisles":
		return Vector3(0.96, 0.93, 0.86) # golden coral-limestone & tropical island basalt
	if bid in ["nwbay", "k-guilin"]:
		return Vector3(0.95, 0.96, 0.93) # pale fluted Guilin/marine karst limestone & mossy visor
	if bid == "swbay":
		return Vector3(0.96, 0.94, 0.90) # cream coquina & epidote-garnet skarn-marble
	if bid in ["savage-hyperjungle", "northern-hyperjungle"]:
		return Vector3(0.94, 0.86, 0.80) # warm Tharnish red-laterite & mossy jungle bluffs
	if bid == "geyser":
		return Vector3(0.98, 0.96, 0.92) # opaline geyserite sinter & hydrothermal tufa
	if bid == "swhighlands":
		return Vector3(0.98, 0.94, 0.88) # warm Liesegang iron-sandstone & dove-grey karst fold limestone
	if bid == "swlowlands":
		return Vector3(0.99, 0.95, 0.89) # cream carbonate-shelf limestone & terra-rossa
	if bid == "nwlowlands":
		return Vector3(0.92, 0.96, 1.00) # cool blue-grey marl gorge walls
	if bid == "nhighlands":
		return Vector3(0.95, 0.95, 0.93) # Inner Wall megabreccia & mossy slickrock
	if bid == "shighlands":
		return Vector3(0.96, 0.95, 0.94) # alpine granite & basalt-limestone ablaq
	if bid == "clivobredos":
		return Vector3(0.94, 0.93, 0.91) # Outer-Wall impact-crater megabreccia & lichen scarp
	if bid == "paintedhighlands":
		return Vector3(1.02, 0.88, 0.80) # Danxia red-sandstone & polychrome bentonite clays
	if bid == "arachnoids":
		return Vector3(0.90, 0.90, 0.92) # dark Fe-Ti basalt colonnade, black vitrophyre & red bole
	if bid == "korona":
		return Vector3(0.84, 0.82, 0.80) # dark weathered Precambrian orthoquartzite & warm iron-rust joints
	return Vector3(0.94, 0.90, 0.85)


func _upgrade_core_terrain_and_water(wroot: Node3D) -> void:
	_core_terrain_mat = null
	_core_world_uv_fit = Vector4.ZERO
	_core_clamp_map_uv = false
	if wroot == null or sampler == null:
		return
	var bid := current_biome_id
	var stand := str(current_station_rec.get("stand_mode", "open"))
	var gnode: Node3D = wroot.get_meta("ground") as Node3D if wroot.has_meta("ground") else null
	var t_mi: MeshInstance3D = null
	if gnode is MeshInstance3D:
		t_mi = gnode as MeshInstance3D
	elif gnode != null:
		t_mi = gnode.get_node_or_null("Terrain") as MeshInstance3D

	if t_mi != null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
		# Sculpt deterministic 3D crag & stepped-ledge vertex relief + contour-aligned quad diagonals directly into steep slopes
		# before building the trimesh collider so cliff silhouettes & canyon bases are crisp and sawtooth-free!
		_sculpt_steep_slope_relief(t_mi)

		var old_mat := t_mi.mesh.surface_get_material(0) as ShaderMaterial
		if old_mat != null and old_mat.shader != null and old_mat.shader.resource_path.ends_with("ground.gdshader"):
			var pmat := ShaderMaterial.new()
			pmat.shader = BT_GROUND_SHADER
			for pname: String in [
				"map_tex", "has_map", "colour", "uv_repeat", "uv_offset", "flip_v", "use_vc",
				"layer_n", "layer0", "layer1", "layer2", "layer3",
				"layer_st", "layer_term", "layer_flip", "term_n", "term_k",
				"weights_tex", "weights_box", "weights_n"
			]:
				var v: Variant = old_mat.get_shader_parameter(pname)
				if v != null:
					pmat.set_shader_parameter(pname, v)

			# Extract exact planar world->UV affine transform from Terrain's grid corners so Terrain and FarTerrain
			# evaluate identical world-space UVs across the 480 m box border with zero seam!
			if old_mat.get_shader_parameter("has_map") == true and t_mi.mesh is ArrayMesh:
				var am_uv := t_mi.mesh as ArrayMesh
				var arr_uv := am_uv.surface_get_arrays(0)
				if arr_uv.size() > Mesh.ARRAY_TEX_UV and arr_uv[Mesh.ARRAY_VERTEX] is PackedVector3Array and arr_uv[Mesh.ARRAY_TEX_UV] is PackedVector2Array:
					var vv: PackedVector3Array = arr_uv[Mesh.ARRAY_VERTEX]
					var uu: PackedVector2Array = arr_uv[Mesh.ARRAY_TEX_UV]
					if vv.size() >= 4 and uu.size() == vv.size():
						var i_00 := 0
						var i_10 := 0
						var i_01 := 0
						var best_00 := INF
						var best_10 := INF
						var best_01 := INF
						for vi_u: int in vv.size():
							var pw_u := t_mi.global_transform * vv[vi_u]
							var s00 := pw_u.x + pw_u.z
							var s10 := -pw_u.x + pw_u.z
							var s01 := pw_u.x - pw_u.z
							if s00 < best_00: best_00 = s00; i_00 = vi_u
							if s10 < best_10: best_10 = s10; i_10 = vi_u
							if s01 < best_01: best_01 = s01; i_01 = vi_u
						var p00 := t_mi.global_transform * vv[i_00]
						var p10 := t_mi.global_transform * vv[i_10]
						var p01 := t_mi.global_transform * vv[i_01]
						var rep_v: Variant = old_mat.get_shader_parameter("uv_repeat")
						var off_v: Variant = old_mat.get_shader_parameter("uv_offset")
						var rep: Vector2 = rep_v if rep_v is Vector2 else Vector2.ONE
						var off: Vector2 = off_v if off_v is Vector2 else Vector2.ZERO
						var u00 := uu[i_00] * rep + off
						var u10 := uu[i_10] * rep + off
						var u01 := uu[i_01] * rep + off
						var dx_w := p10.x - p00.x
						var dz_w := p01.z - p00.z
						var uv_span_max := maxf(absf(u10.x - u00.x), absf(u01.y - u00.y))
						if absf(dx_w) > 1.0 and absf(dz_w) > 1.0 and absf(u10.x - u00.x) > 1e-4 and absf(u01.y - u00.y) > 1e-4 and absf(u01.x - u00.x) < 1e-2 and uv_span_max <= 1.05:
							var ax := (u10.x - u00.x) / dx_w
							var bx_u := u00.x - ax * p00.x
							var az := (u01.y - u00.y) / dz_w
							var bz_v := u00.y - az * p00.z
							_core_world_uv_fit = Vector4(ax, bx_u, az, bz_v)
							_core_clamp_map_uv = true
							pmat.set_shader_parameter("world_uv_fit", _core_world_uv_fit)
							pmat.set_shader_parameter("clamp_map_uv", _core_clamp_map_uv)

			var nc_tex: ImageTexture = sampler.call("build_core_nc_texture")
			if nc_tex != null:
				pmat.set_shader_parameter("has_nc_tex", true)
				pmat.set_shader_parameter("normal_cav_tex", nc_tex)
				pmat.set_shader_parameter("nc_box", Vector4(
					float(sampler.get("c_x0")),
					float(sampler.get("c_z0")),
					1.0 / maxf(float(sampler.get("c_step")), 0.5),
					0.0
				))
				pmat.set_shader_parameter("nc_dims", Vector2(float(sampler.get("c_nx")), float(sampler.get("c_nz"))))
			pmat.set_shader_parameter("soil_layer_id", _soil_layer_for_biome(bid, stand))
			pmat.set_shader_parameter("strata_palette", _strata_palette_for_station(bid, current_station_id))
			pmat.set_shader_parameter("strata_strength", 0.92 if bid in ["ebadlands", "rheolith", "opalvalley", "godshearth", "godthrone", "copperglacier", "firebliss", "galvanic", "labyrinth", "throne", "bowl-sedesert", "eastabyss", "godstep", "stalker-gate", "loom-chasms", "siphon-pits", "slabfields", "nhighlands", "shighlands", "swhighlands"] else (0.84 if bid == "ringisles" else 0.78))
			pmat.set_shader_parameter("cliff_tint", _cliff_tint_for_biome(bid))
			t_mi.material_override = pmat
			_core_terrain_mat = pmat

		# Ensure StaticBody3D trimesh collider exists on core Terrain so CharacterBody3D walking works everywhere
		if t_mi.get_node_or_null("TerrainStaticCol") == null:
			var sb := StaticBody3D.new()
			sb.name = "TerrainStaticCol"
			var cs := CollisionShape3D.new()
			cs.shape = t_mi.mesh.create_trimesh_shape()
			sb.add_child(cs)
			t_mi.add_child(sb)

	# Upgrade flat KData.water_sheet StandardMaterial3D if present, unify tile-spanning `open` lake/sea surfaces with
	# FarWater's sky-reflective proximity-faded material so zero 480 m clip seam crosses open lakes, and suppress oversized
	# 12 m plunge-churn discs on low (< 1.6 m) rimstone terrace steps!
	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null and w_mi.material_override is StandardMaterial3D:
			w_mi.material_override = _make_water_mat(bid)
	for w_path_str: String in ["Water", "PageFrame/Water"]:
		var w_holder := wroot.get_node_or_null(w_path_str)
		if w_holder == null:
			continue
		var low_falls: Dictionary = {}
		for ch_w: Node in w_holder.get_children():
			var mi_w := ch_w as MeshInstance3D
			if mi_w == null or not mi_w.has_meta("krator"):
				continue
			var km: Dictionary = mi_w.get_meta("krator")
			if str(km.get("kind", "")) == "fall" and float(km.get("drop", 99.0)) < 1.6:
				low_falls[mi_w.name + "_plunge"] = true
			elif km.has("rect") and km.get("rect") is Array and not bool(km.get("bed", false)):
				var r_arr: Array = km["rect"]
				var bx_c: Array = current_station_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
				if r_arr.size() == 4 and (
					float(r_arr[0]) <= float(bx_c[0]) + 2.0 or float(r_arr[2]) >= float(bx_c[2]) - 2.0
					or float(r_arr[1]) <= float(bx_c[1]) + 2.0 or float(r_arr[3]) >= float(bx_c[3]) - 2.0
				):
					mi_w.material_override = _make_water_mat(bid)
		for ch_p: Node in w_holder.get_children():
			if low_falls.has(ch_p.name) and ch_p is Node3D:
				(ch_p as Node3D).visible = false


func _sculpt_steep_slope_relief(t_mi: MeshInstance3D) -> void:
	if t_mi == null or not (t_mi.mesh is ArrayMesh) or sampler == null:
		return
	var am := t_mi.mesh as ArrayMesh
	if am.get_surface_count() == 0 or am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return
	var arr := am.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return
	var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var N: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	var IDX: PackedInt32Array = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate() if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	if V.size() < 3 or V.size() != N.size():
		return

	# Align regular-grid quad diagonals with terrain iso-contours BEFORE sculpting!
	# SurfaceTool.commit() in KData._grid reorders vertices by triangle emission order, so map actual vertex indices via v_at[gz * cnx + gx]!
	var cnx := int(sampler.get("c_nx"))
	var cnz := int(sampler.get("c_nz"))
	var cx0_g := float(sampler.get("c_x0"))
	var cz0_g := float(sampler.get("c_z0"))
	var cst_g := maxf(float(sampler.get("c_step")), 0.5)
	var flipped_diags := 0
	if cnx >= 2 and cnz >= 2 and V.size() == cnx * cnz and IDX.size() == (cnx - 1) * (cnz - 1) * 6:
		var v_at := PackedInt32Array()
		v_at.resize(cnx * cnz)
		v_at.fill(-1)
		var mapped_n := 0
		for vi_g: int in V.size():
			var wpg := t_mi.global_transform * V[vi_g]
			var gi := int(roundf((wpg.x - cx0_g) / cst_g))
			var gj := int(roundf((wpg.z - cz0_g) / cst_g))
			if gi >= 0 and gi < cnx and gj >= 0 and gj < cnz and v_at[gj * cnx + gi] < 0:
				v_at[gj * cnx + gi] = vi_g
				mapped_n += 1
		if mapped_n == cnx * cnz:
			_sculpted_core_v_at = v_at
			var q_off := 0
			for gz: int in cnz - 1:
				for gx: int in cnx - 1:
					var a := v_at[gz * cnx + gx]
					var b := v_at[gz * cnx + gx + 1]
					var c := v_at[(gz + 1) * cnx + gx]
					var d := v_at[(gz + 1) * cnx + gx + 1]
					if absf(V[a].y - V[d].y) + 0.02 < absf(V[b].y - V[c].y):
						IDX[q_off] = a; IDX[q_off + 1] = b; IDX[q_off + 2] = d
						IDX[q_off + 3] = a; IDX[q_off + 4] = d; IDX[q_off + 5] = c
						flipped_diags += 1
					else:
						IDX[q_off] = a; IDX[q_off + 1] = b; IDX[q_off + 2] = c
						IDX[q_off + 3] = b; IDX[q_off + 4] = d; IDX[q_off + 5] = c
					q_off += 6

	var bx: Array = current_station_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
	var x_min := float(bx[0]) + 10.0; var z_min := float(bx[1]) + 10.0
	var x_max := float(bx[2]) - 10.0; var z_max := float(bx[3]) - 10.0
	var c_st := maxf(float(sampler.get("c_step")), 1.0)
	var xform := t_mi.global_transform
	var inv_basis := xform.basis.inverse()

	# Spatially weld co-located vertices (5 cm quantization) so KratorField inset seams or split triangle vertices
	# share one continuous normal and bit-identical 3D crag displacement (zero edge cracks or crosshatching!).
	var weld_key := Array()
	weld_key.resize(V.size())
	var weld_nrm := {}
	var weld_wp := {}
	for i in V.size():
		var wp0 := xform * V[i]
		var wk := Vector3i(int(roundf(wp0.x * 20.0)), int(roundf(wp0.y * 20.0)), int(roundf(wp0.z * 20.0)))
		weld_key[i] = wk
		weld_nrm[wk] = (weld_nrm.get(wk, Vector3.ZERO) as Vector3) + N[i]
		if not weld_wp.has(wk):
			weld_wp[wk] = wp0

	var weld_delta := {}
	var moved := 0
	for i in V.size():
		var wk_i: Vector3i = weld_key[i]
		if weld_delta.has(wk_i):
			var d_cached: Vector3 = weld_delta[wk_i]
			if d_cached != Vector3.ZERO:
				V[i] = V[i] + d_cached
				moved += 1
			continue
		var wp: Vector3 = weld_wp[wk_i]
		if wp.x <= x_min or wp.x >= x_max or wp.z <= z_min or wp.z >= z_max:
			weld_delta[wk_i] = Vector3.ZERO
			continue
		var wh: float = float(sampler.call("water_h", wp.x, wp.z))
		if wp.y < wh + 0.65:
			weld_delta[wk_i] = Vector3.ZERO
			continue
		var sl: float = float(sampler.call("slope", wp.x, wp.z))
		if sl < 0.22:
			weld_delta[wk_i] = Vector3.ZERO
			continue
		# Damp horizontal vertex displacement right at extreme cliff-foot jump cells so sheer wall toes never kink
		var h_px: float = float(sampler.call("terrain_h", wp.x + c_st, wp.z))
		var h_nx: float = float(sampler.call("terrain_h", wp.x - c_st, wp.z))
		var h_pz: float = float(sampler.call("terrain_h", wp.x, wp.z + c_st))
		var h_nz: float = float(sampler.call("terrain_h", wp.x, wp.z - c_st))
		var cell_jump := maxf(maxf(absf(h_px - wp.y), absf(h_nx - wp.y)), maxf(absf(h_pz - wp.y), absf(h_nz - wp.y)))
		var toe_safe := 1.0 - smoothstep(c_st * 1.4, c_st * 3.2, cell_jump)
		var w_crag := smoothstep(0.22, 0.52, sl) * smoothstep(wh + 0.65, wh + 2.4, wp.y) * (0.25 + 0.75 * toe_safe)
		if w_crag <= 0.01:
			weld_delta[wk_i] = Vector3.ZERO
			continue
		# Domain-warped non-periodic crag ribs + C1-continuous rock outcrops break planar slopes into organic 3D relief
		var rx := 0.8 * wp.x - 0.6 * wp.z
		var rz := 0.6 * wp.x + 0.8 * wp.z
		var warp_y := (SamplerScript.vnoise2(rx * 0.042 + 3.7, rz * 0.042 - 1.9, 397) - 0.5) * 5.2
		var n_rib := 1.0 - absf(SamplerScript.vnoise2(rx * 0.105 + wp.y * 0.035, rz * 0.105 - wp.y * 0.028, 411) * 2.0 - 1.0)
		var n_blk := SamplerScript.vnoise2(rx * 0.21 - 2.3, rz * 0.21 + wp.y * 0.12, 463) - 0.48
		var cyc := fposmod((wp.y + warp_y) * 0.19 + n_blk * 0.65, 1.0)
		var bench_step := smoothstep(0.08, 0.42, cyc) * (1.0 - smoothstep(0.64, 0.95, cyc)) - 0.26
		var disp := (smoothstep(0.05, 0.95, n_rib) * 0.68 + n_blk * 0.52 + bench_step * 0.42 - 0.26) * 1.18 * w_crag
		var sn_sum: Vector3 = weld_nrm.get(wk_i, N[i])
		var nrm := sn_sum.normalized() if sn_sum.length_squared() > 1e-8 else Vector3.UP
		var push_dir := Vector3(nrm.x * 0.82, 0.42, nrm.z * 0.82)
		if push_dir.length_squared() > 1e-4:
			push_dir = push_dir.normalized()
		var d_loc := inv_basis * (push_dir * disp)
		weld_delta[wk_i] = d_loc
		V[i] = V[i] + d_loc
		moved += 1
	if moved == 0 and flipped_diags == 0:
		return
	# Recompute smooth area-weighted vertex normals welded across spatial positions so zero triangle-edge seams exist
	if IDX.size() >= 3:
		var weld_acc := {}
		var n_tri := int(IDX.size() / 3)
		for t in n_tri:
			var i0 := IDX[t * 3]; var i1 := IDX[t * 3 + 1]; var i2 := IDX[t * 3 + 2]
			var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
			if fn.dot(N[i0] + N[i1] + N[i2]) < 0.0:
				fn = -fn
			var k0: Vector3i = weld_key[i0]; var k1: Vector3i = weld_key[i1]; var k2: Vector3i = weld_key[i2]
			weld_acc[k0] = (weld_acc.get(k0, Vector3.ZERO) as Vector3) + fn
			weld_acc[k1] = (weld_acc.get(k1, Vector3.ZERO) as Vector3) + fn
			weld_acc[k2] = (weld_acc.get(k2, Vector3.ZERO) as Vector3) + fn
		for i in V.size():
			var fn_sum: Vector3 = weld_acc.get(weld_key[i], Vector3.ZERO)
			if fn_sum.length_squared() > 1e-10:
				N[i] = fn_sum.normalized()
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = IDX
	arr[Mesh.ARRAY_TANGENT] = null
	var old_m := am.surface_get_material(0)
	var new_am := ArrayMesh.new()
	new_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if old_m != null:
		new_am.surface_set_material(0, old_m)
	t_mi.mesh = new_am
	if _sculpted_core_v_at.size() == cnx * cnz:
		_sculpted_core_y.resize(cnx * cnz)
		for gi_s: int in cnx * cnz:
			var vi_s := _sculpted_core_v_at[gi_s]
			_sculpted_core_y[gi_s] = (xform * V[vi_s]).y


func _make_water_mat(bid: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.06
	mat.metallic = 0.08
	mat.metallic_specular = 0.72
	mat.proximity_fade_enabled = true
	mat.proximity_fade_distance = 1.85
	if bid == "godshearth":
		mat.albedo_color = Color(0.16, 0.42, 0.45, 0.78)
	elif bid == "throne":
		mat.albedo_color = Color(0.15, 0.36, 0.34, 0.82) # mineralized volcanic fumarole tarn
	elif bid == "rheolith":
		mat.albedo_color = Color(0.12, 0.36, 0.40, 0.80) # clear ignimbrite canyon spring
	elif bid == "ringisles":
		mat.albedo_color = Color(0.08, 0.40, 0.48, 0.78) # vivid turquoise Ring Sea coral lagoon
	elif bid == "copperglacier":
		mat.albedo_color = Color(0.14, 0.38, 0.46, 0.84)
	elif bid == "opalvalley":
		mat.albedo_color = Color(0.18, 0.54, 0.60, 0.86) # pearlescent opaline silica-flour tarn water
	elif bid == "labyrinth":
		mat.albedo_color = Color(0.10, 0.30, 0.36, 0.82) # clear canyon-graben lake & Gowd Warra mineral water
	elif bid == "twins":
		mat.albedo_color = Color(0.16, 0.56, 0.58, 0.84) # mineralized turquoise hydrothermal & sinter pool water
	elif bid == "oidong":
		mat.albedo_color = Color(0.10, 0.36, 0.42, 0.84) # serene jade-mirror & giant-lotus Shangri-La lake water
	elif bid == "highrift":
		mat.albedo_color = Color(0.12, 0.48, 0.54, 0.85) # Silfra-clear & Lake Verdigris turquoise mineral water
	elif bid in ["seouterwall", "stalker-gate"]:
		mat.albedo_color = Color(0.10, 0.40, 0.46, 0.85) # mineral cirque tarn & Lake Vapora caldera water
	elif bid == "loom-chasms":
		mat.albedo_color = Color(0.14, 0.44, 0.42, 0.86) # mineralized Lake Nim brine teal-amber
	elif bid == "eastabyss":
		if current_station_id == "lakes":
			mat.albedo_color = Color(0.56, 0.14, 0.13, 0.88) # hypersaline crimson archaeal Halobacterium / Dunaliella brine
		elif current_station_id == "delta-sabkha":
			mat.albedo_color = Color(0.06, 0.24, 0.30, 0.86) # deep marine-teal East Abyss salt sea matching water:0 (#06222e)
		else:
			mat.albedo_color = Color(0.12, 0.32, 0.26, 0.84) # dark tannic coal-swamp & bench stream water
	elif bid == "ebadlands":
		if current_station_id == "waste":
			mat.albedo_color = Color(0.20, 0.56, 0.28, 0.88) # Danakil acid-emerald hydrothermal sulfur-brine pools
		elif current_station_id == "tundra":
			mat.albedo_color = Color(0.18, 0.56, 0.62, 0.86) # milky turquoise glacial rock-flour proglacial tarn
		else:
			mat.albedo_color = Color(0.16, 0.38, 0.40, 0.82) # mineral red-canyon & montane granite river water
	elif bid == "bowl-sedesert" and current_station_id in ["bowl", "jabal-solta"]:
		mat.albedo_color = Color(0.46, 0.22, 0.24, 0.86)     # rose-ochre hypersaline Bowl evaporite brine
	elif bid == "siphon-pits":
		mat.albedo_color = Color(0.12, 0.46, 0.50, 0.85) # steaming geothermal Lake Ostrukh & maar teal
	elif bid == "slabfields":
		mat.albedo_color = Color(0.13, 0.42, 0.46, 0.84) # warm Siphon-Breach & mineralized patera tarn water
	elif bid == "clivobredos":
		mat.albedo_color = Color(0.10, 0.34, 0.36, 0.84) # pure distilled Clivodeuos uelos condensate & Gowld Bruk stream
	elif bid == "paintedhighlands":
		mat.albedo_color = Color(0.32, 0.21, 0.14, 0.86) if current_station_id == "canyon" else Color(0.14, 0.34, 0.36, 0.82)
	elif bid == "arachnoids":
		mat.albedo_color = Color(0.14, 0.48, 0.46, 0.86) if current_station_id == "fumarole" else Color(0.10, 0.34, 0.34, 0.86)
	elif bid == "korona":
		if current_station_id in ["summit", "sima", "hollow", "planthell"]:
			mat.albedo_color = Color(0.07, 0.045, 0.025, 0.90) # tea-dark amber-blackwater tannin pools & sloughs
		elif current_station_id == "hoar":
			mat.albedo_color = Color(0.14, 0.44, 0.58, 0.86) # icy high-table meltwater tarn
		elif current_station_id == "trench":
			mat.albedo_color = Color(0.22, 0.48, 0.46, 0.86) # hypersaline halite brine sheet
		else:
			mat.albedo_color = Color(0.10, 0.38, 0.36, 0.84) # clear emerald-teal Tiers' Lake & perennial oasis spring
	elif bid in ["eastabyss", "bowl-sedesert", "catch"]:
		mat.albedo_color = Color(0.14, 0.34, 0.36, 0.84)
	else:
		mat.albedo_color = Color(0.08, 0.22, 0.28, 0.82)
	return mat


static func _build_collar_axis(lo_out: float, lo_in: float, hi_in: float, hi_out: float, c_st: float, f_x0: float, f_st: float) -> PackedFloat32Array:
	var raw_pts: Array[float] = []
	var n_lo := maxi(2, int(round((lo_in - lo_out) / c_st)))
	for k: int in range(n_lo + 1):
		raw_pts.append(lerpf(lo_out, lo_in, float(k) / float(n_lo)))
	var n_mid := maxi(2, int(round((hi_in - lo_in) / c_st)))
	for k2: int in range(1, n_mid + 1):
		raw_pts.append(lerpf(lo_in, hi_in, float(k2) / float(n_mid)))
	var n_hi := maxi(2, int(round((hi_out - hi_in) / c_st)))
	for k3: int in range(1, n_hi + 1):
		raw_pts.append(lerpf(hi_in, hi_out, float(k3) / float(n_hi)))
	var g_start := int(floor((lo_out - f_x0) / f_st)) - 1
	var g_end := int(ceil((hi_out - f_x0) / f_st)) + 1
	for gi: int in range(g_start, g_end + 1):
		var gx := f_x0 + float(gi) * f_st
		if gx >= lo_out - 0.01 and gx <= hi_out + 0.01:
			raw_pts.append(gx)
	raw_pts.sort()
	var out := PackedFloat32Array()
	for v: float in raw_pts:
		var cv := clampf(v, lo_out, hi_out)
		if out.is_empty() or absf(cv - out[out.size() - 1]) > 0.08:
			out.append(cv)
	return out


static func _sample_far_row_edge(verts: PackedVector3Array, nx: int, nz: int, x0: float, z0: float, step: float, x: float, z: float) -> float:
	var gx := clampf((x - x0) / step, 0.0, float(nx - 1))
	var gz := clampf((z - z0) / step, 0.0, float(nz - 1))
	var i0 := mini(int(floor(gx)), nx - 2)
	var j0 := mini(int(floor(gz)), nz - 2)
	var fx := gx - float(i0)
	var fz := gz - float(j0)
	var y00 := verts[j0 * nx + i0].y
	var y10 := verts[j0 * nx + i0 + 1].y
	var y01 := verts[(j0 + 1) * nx + i0].y
	var y11 := verts[(j0 + 1) * nx + i0 + 1].y
	return lerpf(lerpf(y00, y10, fx), lerpf(y01, y11, fx), fz)


func _build_far_terrain(far_json_path: String) -> void:
	if far_json_path == "" or not FileAccess.file_exists(far_json_path):
		return
	var fd_v: Variant = KData.read_json(far_json_path)
	if not (fd_v is Dictionary):
		return
	var fd: Dictionary = fd_v
	var nx := int(fd.get("nx", 0))
	var nz := int(fd.get("nz", 0))
	var step := float(fd.get("step", 32.0))
	var x0 := float(fd.get("x0", -2240.0))
	var z0 := float(fd.get("z0", -2240.0))
	var h := KData.floats(fd["heights"]) if fd.get("heights") is Dictionary else PackedFloat32Array()
	var w := KData.floats(fd["water"]) if fd.get("water") is Dictionary else PackedFloat32Array()
	var cu8 := KData.raw(fd["colour_rgb8"]) if fd.get("colour_rgb8") is Dictionary else PackedByteArray()
	if nx < 2 or nz < 2 or h.size() < nx * nz:
		return
	_far_grid_y = h
	_far_grid_dims = Vector2i(nx, nz)
	_far_grid_origin_step = Vector3(x0, z0, step)

	var hole: Array = fd.get("hole_box", [-240.0, -240.0, 240.0, 240.0])
	var bx0 := float(hole[0])
	var bz0 := float(hole[1])
	var bx1 := float(hole[2])
	var bz1 := float(hole[3])
	var gnode_f: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi_f: MeshInstance3D = gnode_f as MeshInstance3D if gnode_f is MeshInstance3D else (gnode_f.get_node_or_null("Terrain") as MeshInstance3D if gnode_f != null else null)
	if t_mi_f != null and t_mi_f.mesh != null:
		var bb_f := t_mi_f.global_transform * t_mi_f.mesh.get_aabb()
		if bb_f.size.x > 16.0 and bb_f.size.z > 16.0:
			bx0 = bb_f.position.x
			bz0 = bb_f.position.z
			bx1 = bb_f.position.x + bb_f.size.x
			bz1 = bb_f.position.z + bb_f.size.z

	# Snap outer 32 m grid cutout to exact grid lines >= 12 m outside core box; bridge the gap with a watertight c_step collar!
	var oi0 := clampi(int(floor((bx0 - 12.0 - x0) / step)), 0, nx - 2)
	var oi1 := clampi(int(ceil((bx1 + 12.0 - x0) / step)), oi0 + 1, nx - 1)
	var oj0 := clampi(int(floor((bz0 - 12.0 - z0) / step)), 0, nz - 2)
	var oj1 := clampi(int(ceil((bz1 + 12.0 - z0) / step)), oj0 + 1, nz - 1)
	var ox0 := x0 + float(oi0) * step
	var ox1 := x0 + float(oi1) * step
	var oz0 := z0 + float(oj0) * step
	var oz1 := z0 + float(oj1) * step

	var verts := PackedVector3Array()
	verts.resize(nx * nz)
	var cols := PackedColorArray()
	cols.resize(nx * nz)
	var uvs := PackedVector2Array()
	uvs.resize(nx * nz)
	var has_col := cu8.size() >= nx * nz * 3

	for j: int in nz:
		var z := z0 + float(j) * step
		for i: int in nx:
			var x := x0 + float(i) * step
			var s := j * nx + i
			verts[s] = Vector3(x, h[s], z)
			uvs[s] = Vector2(float(i) / float(nx - 1), float(j) / float(nz - 1))
			if has_col:
				cols[s] = Color(float(cu8[s * 3]) / 255.0, float(cu8[s * 3 + 1]) / 255.0, float(cu8[s * 3 + 2]) / 255.0, 1.0)
			else:
				cols[s] = Color(0.28, 0.26, 0.20, 1.0)

	var indices := PackedInt32Array()
	for j: int in nz - 1:
		for i: int in nx - 1:
			if i >= oi0 and i < oi1 and j >= oj0 and j < oj1:
				continue
			var a := j * nx + i
			var b := a + 1
			var c := a + nx
			var d := c + 1
			if absf(verts[a].y - verts[d].y) <= absf(verts[b].y - verts[c].y):
				indices.append_array([a, b, d, a, d, c])
			else:
				indices.append_array([a, b, c, b, d, c])

	# Build high-resolution watertight transition collar between core Terrain [bx0..bx1, bz0..bz1] and outer [ox0..ox1, oz0..oz1],
	# overlapping 2 cells inward as a tucked skirt so zero sky slivers can ever appear on either KField or KData._grid stations!
	if sampler != null and ox0 < bx0 - 0.5 and ox1 > bx1 + 0.5 and oz0 < bz0 - 0.5 and oz1 > bz1 + 0.5:
		var c_st := clampf(float(sampler.get("c_step")), 2.0, 4.0)
		var c_h_arr: PackedFloat32Array = sampler.get("c_h")
		var c_nx_v := int(sampler.get("c_nx"))
		var c_nz_v := int(sampler.get("c_nz"))
		var c_x0_v := float(sampler.get("c_x0"))
		var c_z0_v := float(sampler.get("c_z0"))
		var c_st_v := float(sampler.get("c_step"))
		var has_core_grid := c_nx_v >= 2 and c_nz_v >= 2 and c_h_arr.size() >= c_nx_v * c_nz_v
		var has_kfield := gnode_f != null and gnode_f.has_meta("field")
		var w_org_f: Array = world_root.get_meta("origin", [0.0, 0.0, 0.0]) if (world_root != null and world_root.has_meta("origin")) else [0.0, 0.0, 0.0]
		var w_ox := float(w_org_f[0])
		var w_oy := float(w_org_f[1])
		var w_oz := float(w_org_f[2])
		var skirt_in := c_st * 2.0
		var ibx0 := bx0 + skirt_in
		var ibx1 := bx1 - skirt_in
		var ibz0 := bz0 + skirt_in
		var ibz1 := bz1 - skirt_in
		var xs := _build_collar_axis(ox0, ibx0, ibx1, ox1, c_st, x0, step)
		var zs := _build_collar_axis(oz0, ibz0, ibz1, oz1, c_st, x0, step)
		# Note: z axis uses z0 (not x0!) for outer grid alignment:
		zs = _build_collar_axis(oz0, ibz0, ibz1, oz1, c_st, z0, step)
		var c_vert_map: Dictionary = {}

		for iz: int in zs.size() - 1:
			var z_mid := 0.5 * (zs[iz] + zs[iz + 1])
			for ix: int in xs.size() - 1:
				var x_mid := 0.5 * (xs[ix] + xs[ix + 1])
				# Skip interior inside the 2-cell tucked overlap ring
				if x_mid > ibx0 + 0.05 and x_mid < ibx1 - 0.05 and z_mid > ibz0 + 0.05 and z_mid < ibz1 - 0.05:
					continue
				var quad_v := PackedInt32Array()
				quad_v.resize(4)
				var corners: Array[Vector2i] = [Vector2i(ix, iz), Vector2i(ix + 1, iz), Vector2i(ix, iz + 1), Vector2i(ix + 1, iz + 1)]
				for ck: int in 4:
					var cv_i: Vector2i = corners[ck]
					var map_k := cv_i.y * 65536 + cv_i.x
					if c_vert_map.has(map_k):
						quad_v[ck] = int(c_vert_map[map_k])
					else:
						var vx := xs[cv_i.x]
						var vz := zs[cv_i.y]
						var vy := 0.0
						var yc_exact := NAN
						if has_kfield:
							yc_exact = (gnode_f.get_meta("field") as KField).h(vx + w_ox, vz + w_oz) - w_oy
						elif has_core_grid:
							yc_exact = float(sampler.call("_sample_tri_grid", c_h_arr, c_nx_v, c_nz_v, c_x0_v, c_z0_v, c_st_v, vx, vz))
						var on_outer := absf(vx - ox0) < 0.05 or absf(vx - ox1) < 0.05 or absf(vz - oz0) < 0.05 or absf(vz - oz1) < 0.05
						var inside_core := vx > bx0 + 0.05 and vx < bx1 - 0.05 and vz > bz0 + 0.05 and vz < bz1 - 0.05
						var on_core_edge := (not inside_core) and vx >= bx0 - 0.05 and vx <= bx1 + 0.05 and vz >= bz0 - 0.05 and vz <= bz1 + 0.05
						if on_outer:
							vy = _sample_far_row_edge(verts, nx, nz, x0, z0, step, vx, vz)
						elif inside_core and is_finite(yc_exact):
							var d_tuck := minf(minf(vx - bx0, bx1 - vx), minf(vz - bz0, bz1 - vz))
							vy = yc_exact - clampf(d_tuck / maxf(skirt_in, 1.0), 0.0, 1.0) * 0.28
						elif on_core_edge and is_finite(yc_exact):
							vy = yc_exact
						else:
							var d_in := maxf(maxf(bx0 - vx, vx - bx1), maxf(bz0 - vz, vz - bz1))
							var d_out := minf(minf(vx - ox0, ox1 - vx), minf(vz - oz0, oz1 - vz))
							var u_c := clampf(d_in / maxf(d_in + d_out, 0.01), 0.0, 1.0)
							var w_c := u_c * u_c * (3.0 - 2.0 * u_c)
							var yf := _sample_far_row_edge(verts, nx, nz, x0, z0, step, vx, vz)
							var yc := yc_exact if is_finite(yc_exact) else yf
							vy = lerpf(yc, yf, w_c)
						var new_id := verts.size()
						verts.append(Vector3(vx, vy, vz))
						uvs.append(Vector2(
							clampf((vx - x0) / maxf(float(nx - 1) * step, 1.0), 0.0, 1.0),
							clampf((vz - z0) / maxf(float(nz - 1) * step, 1.0), 0.0, 1.0)
						))
						var gc_lin: Color = sampler.call("ground_color_linear", vx, vz)
						cols.append(gc_lin)
						c_vert_map[map_k] = new_id
						quad_v[ck] = new_id
				var qa := quad_v[0]; var qb := quad_v[1]; var qc := quad_v[2]; var qd := quad_v[3]
				if absf(verts[qa].y - verts[qd].y) <= absf(verts[qb].y - verts[qc].y):
					indices.append_array([qa, qb, qd, qa, qd, qc])
				else:
					indices.append_array([qa, qb, qc, qb, qd, qc])

	if indices.is_empty():
		return

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: int in verts.size():
		st.set_uv(uvs[s])
		st.set_color(cols[s])
		st.add_vertex(verts[s])
	for idx: int in indices:
		st.add_index(idx)
	st.generate_normals()
	var fmesh := st.commit()

	var fmat := ShaderMaterial.new()
	fmat.shader = BT_GROUND_SHADER
	fmat.set_shader_parameter("colour", Vector3.ONE)
	fmat.set_shader_parameter("use_vc", true)
	if sampler != null:
		var fct: ImageTexture = sampler.call("build_far_col_texture")
		if fct != null:
			fmat.set_shader_parameter("has_far_col_tex", true)
			fmat.set_shader_parameter("far_col_tex", fct)
			fmat.set_shader_parameter("far_col_box", Vector4(x0, z0, 1.0 / maxf(step, 1.0), float(nx)))
		var fnct: ImageTexture = sampler.call("build_far_nc_texture")
		if fnct != null:
			fmat.set_shader_parameter("has_nc_tex", true)
			fmat.set_shader_parameter("normal_cav_tex", fnct)
			fmat.set_shader_parameter("nc_box", Vector4(x0, z0, 1.0 / maxf(step, 1.0), 0.0))
			fmat.set_shader_parameter("nc_dims", Vector2(float(nx), float(nz)))
	# Share Terrain's exact world-mapped ground texture across FarTerrain ONLY when map_tex is a true [0..1] region bake
	# (`_core_clamp_map_uv == true`, `core_ln == 0`, >8x8), never when map_tex is a repeating detail texture or 2x2 dummy!
	if _core_terrain_mat != null:
		var core_mtex: Variant = _core_terrain_mat.get_shader_parameter("map_tex")
		var core_ln := int(_core_terrain_mat.get_shader_parameter("layer_n")) if _core_terrain_mat.get_shader_parameter("layer_n") != null else 0
		var real_region_map: bool = (
			(_core_terrain_mat.get_shader_parameter("has_map") == true)
			and _core_clamp_map_uv
			and core_ln == 0
			and core_mtex is Texture2D
			and (core_mtex as Texture2D).get_width() > 8
			and (core_mtex as Texture2D).get_height() > 8
			and absf(_core_world_uv_fit.x) > 1e-7
		)
		if real_region_map:
			for pname_f: String in ["map_tex", "has_map", "colour", "flip_v"]:
				var pv_f: Variant = _core_terrain_mat.get_shader_parameter(pname_f)
				if pv_f != null:
					fmat.set_shader_parameter(pname_f, pv_f)
			fmat.set_shader_parameter("world_uv_fit", _core_world_uv_fit)
			fmat.set_shader_parameter("clamp_map_uv", _core_clamp_map_uv)
			fmat.set_shader_parameter("use_vc", false)
	fmat.set_shader_parameter("soil_layer_id", _soil_layer_for_biome(current_biome_id, str(current_station_rec.get("stand_mode", "open"))))
	fmat.set_shader_parameter("strata_palette", _strata_palette_for_station(current_biome_id, current_station_id))
	fmat.set_shader_parameter("strata_strength", 0.90 if current_biome_id in ["ebadlands", "rheolith", "opalvalley", "godshearth", "godthrone", "copperglacier", "firebliss", "galvanic", "throne", "bowl-sedesert", "eastabyss", "godstep", "stalker-gate", "loom-chasms", "siphon-pits", "slabfields", "nhighlands", "shighlands", "swhighlands"] else (0.82 if current_biome_id == "ringisles" else 0.76))
	fmat.set_shader_parameter("cliff_tint", _cliff_tint_for_biome(current_biome_id))

	var fmi := MeshInstance3D.new()
	fmi.name = "FarTerrain"
	fmi.mesh = fmesh
	fmi.material_override = fmat
	far_terrain_root.add_child(fmi)

	# Collider on FarTerrain so walking out beyond the 480 m core box stays grounded!
	var fsb := StaticBody3D.new()
	fsb.name = "FarTerrainCol"
	var fcs := CollisionShape3D.new()
	fcs.shape = fmesh.create_trimesh_shape()
	fsb.add_child(fcs)
	fmi.add_child(fsb)

	# Far water quads outside core hole: only emit open-water bodies (4-wet interior quads, or shoreline quads
	# adjacent to a 4-wet quad) so isolated perched hot springs never expand into 64 m square slabs on dry ground!
	var hx0 := bx0 + 4.0
	var hz0 := bz0 + 4.0
	var hx1 := bx1 - 4.0
	var hz1 := bz1 - 4.0
	if w.size() >= nx * nz and nx >= 2 and nz >= 2:
		var cw_nx := nx - 1
		var cw_nz := nz - 1
		var cell_wk := PackedByteArray()
		cell_wk.resize(cw_nx * cw_nz)
		for jw: int in cw_nz:
			for iw: int in cw_nx:
				var ids0 := [jw * nx + iw, jw * nx + iw + 1, (jw + 1) * nx + iw + 1, (jw + 1) * nx + iw]
				var cnt := 0
				for id0: int in ids0:
					if w[id0] > h[id0] + 0.05:
						cnt += 1
				cell_wk[jw * cw_nx + iw] = cnt

		var wst := SurfaceTool.new()
		wst.begin(Mesh.PRIMITIVE_TRIANGLES)
		var wet_quads := 0
		for j: int in cw_nz:
			var zc2 := z0 + (float(j) + 0.5) * step
			for i: int in cw_nx:
				var xc2 := x0 + (float(i) + 0.5) * step
				if xc2 > hx0 and xc2 < hx1 and zc2 > hz0 and zc2 < hz1:
					continue
				var wk := int(cell_wk[j * cw_nx + i])
				if wk < 2:
					continue
				if wk < 4:
					var has_full_nb := false
					for nb: Vector2i in [Vector2i(i - 1, j), Vector2i(i + 1, j), Vector2i(i, j - 1), Vector2i(i, j + 1), Vector2i(i - 1, j - 1), Vector2i(i + 1, j - 1), Vector2i(i - 1, j + 1), Vector2i(i + 1, j + 1)]:
						if nb.x >= 0 and nb.x < cw_nx and nb.y >= 0 and nb.y < cw_nz and int(cell_wk[nb.y * cw_nx + nb.x]) == 4:
							has_full_nb = true
							break
					if not has_full_nb:
						continue
				var ids := [j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i]
				var wsum := 0.0
				for id_i: int in ids:
					if w[id_i] > h[id_i] + 0.05:
						wsum += w[id_i]
				var w_avg := wsum / float(wk)
				wet_quads += 1
				var pts: Array[Vector3] = []
				for c_i: int in 4:
					var id_c: int = ids[c_i]
					var wy: float = w[id_c] if w[id_c] > h[id_c] + 0.05 else (w_avg if verts[id_c].y >= w_avg + 0.04 else verts[id_c].y - 0.18)
					pts.append(Vector3(
						x0 + float(i + (1 if c_i == 1 or c_i == 2 else 0)) * step,
						wy,
						z0 + float(j + (1 if c_i >= 2 else 0)) * step
					))
				for pv: Vector3 in [pts[0], pts[2], pts[1], pts[0], pts[3], pts[2]]:
					wst.set_normal(Vector3.UP)
					wst.add_vertex(pv)
		if wet_quads > 0:
			var fw_mi := MeshInstance3D.new()
			fw_mi.name = "FarWater"
			fw_mi.mesh = wst.commit()
			fw_mi.material_override = _make_water_mat(current_biome_id)
			far_terrain_root.add_child(fw_mi)


## THE WATER ON ITS GROUND (krator/water_bake.gd, the owner 2026-12-14: the open world's rivers and lake shores in every scene):
## once the rivers lie on the sculpted ground, each ribbon's current and white water baked again against it (its shoals, bars
## and rocks; the import baked it without them), and each still lake's shore on where it lies on that ground.
## --no-water-bake / --no-water-shore for A/B. Stats in water_bake_stats.
var water_bake_stats := {}
func _bake_water_on_ground(wroot: Node3D) -> void:
	water_bake_stats = {"ribbons": 0, "foamy": 0, "ms": 0.0, "shores": 0, "stills": 0}
	if wroot == null or sampler == null:
		return
	for w_path_str: String in ["Water", "PageFrame/Water"]:
		var w_holder := wroot.get_node_or_null(w_path_str)
		if w_holder == null:
			continue
		for ch: Node in w_holder.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or not mi.has_meta("krator"):
				continue
			var km: Dictionary = mi.get_meta("krator")
			var org := mi.global_transform.origin
			var gr := func(x: float, z: float) -> float:
				return _drawn_terrain_y_at(x + org.x, z + org.z, 0.0) - org.y
			match str(km.get("kind", "")):
				"flow":
					var st := KWaterBake.bake_flow_mesh(mi, gr)
					if not st.has("skipped"):
						water_bake_stats["ribbons"] += 1
						water_bake_stats["foamy"] += int(st["foamy"])
						water_bake_stats["ms"] += float(st["ms"])
				"still":
					water_bake_stats["stills"] += 1
					if KWaterBake.shore_still(mi, gr):
						water_bake_stats["shores"] += 1


func _drawn_terrain_y_at(wx: float, wz: float, quad_upper_k: float = 0.0) -> float:
	if sampler == null:
		return 0.0
	var cnx := int(sampler.get("c_nx"))
	var cnz := int(sampler.get("c_nz"))
	var cx0 := float(sampler.get("c_x0"))
	var cz0 := float(sampler.get("c_z0"))
	var cst := maxf(float(sampler.get("c_step")), 0.5)
	var cx1 := cx0 + float(maxi(0, cnx - 1)) * cst
	var cz1 := cz0 + float(maxi(0, cnz - 1)) * cst
	if cnx >= 2 and cnz >= 2 and wx >= cx0 and wx <= cx1 and wz >= cz0 and wz <= cz1:
		if _sculpted_core_y.size() == cnx * cnz:
			var gx := clampf((wx - cx0) / cst, 0.0, float(cnx - 1) - 1e-4)
			var gz := clampf((wz - cz0) / cst, 0.0, float(cnz - 1) - 1e-4)
			var gi := mini(int(floor(gx)), cnx - 2)
			var gj := mini(int(floor(gz)), cnz - 2)
			var fx := gx - float(gi)
			var fz := gz - float(gj)
			var y00 := _sculpted_core_y[gj * cnx + gi]
			var y10 := _sculpted_core_y[gj * cnx + gi + 1]
			var y01 := _sculpted_core_y[(gj + 1) * cnx + gi]
			var y11 := _sculpted_core_y[(gj + 1) * cnx + gi + 1]
			var y_bi := lerpf(lerpf(y00, y10, fx), lerpf(y01, y11, fx), fz)
			if quad_upper_k <= 0.001:
				return y_bi
			var y_hi := maxf(maxf(y00, y10), maxf(y01, y11))
			return lerpf(y_bi, y_hi, clampf(quad_upper_k, 0.0, 1.0))
		return float(sampler.call("terrain_h", wx, wz))

	var fnx := _far_grid_dims.x
	var fnz := _far_grid_dims.y
	if fnx >= 2 and fnz >= 2 and _far_grid_y.size() >= fnx * fnz:
		var fx0 := _far_grid_origin_step.x
		var fz0 := _far_grid_origin_step.y
		var fst := maxf(_far_grid_origin_step.z, 1.0)
		var fgx := clampf((wx - fx0) / fst, 0.0, float(fnx - 1) - 1e-4)
		var fgz := clampf((wz - fz0) / fst, 0.0, float(fnz - 1) - 1e-4)
		var fi := mini(int(floor(fgx)), fnx - 2)
		var fj := mini(int(floor(fgz)), fnz - 2)
		var ffx := fgx - float(fi)
		var ffz := fgz - float(fj)
		var fy00 := _far_grid_y[fj * fnx + fi]
		var fy10 := _far_grid_y[fj * fnx + fi + 1]
		var fy01 := _far_grid_y[(fj + 1) * fnx + fi]
		var fy11 := _far_grid_y[(fj + 1) * fnx + fi + 1]
		var y_tri := 0.0
		if absf(fy00 - fy11) <= absf(fy10 - fy01):
			if ffx >= ffz:
				y_tri = fy00 + (fy10 - fy00) * ffx + (fy11 - fy10) * ffz
			else:
				y_tri = fy00 + (fy01 - fy00) * ffz + (fy11 - fy01) * ffx
		else:
			if ffx + ffz <= 1.0:
				y_tri = fy00 + (fy10 - fy00) * ffx + (fy01 - fy00) * ffz
			else:
				y_tri = fy11 + (fy01 - fy11) * (1.0 - ffx) + (fy10 - fy11) * (1.0 - ffz)
		# In the 1-cell collar transition band around core_box, bound above by sampler.terrain_h too
		var d_core := maxf(maxf(cx0 - wx, wx - cx1), maxf(cz0 - wz, wz - cz1))
		if d_core < fst * 1.5:
			y_tri = maxf(y_tri, float(sampler.call("terrain_h", wx, wz)))
		return y_tri
	return float(sampler.call("terrain_h", wx, wz))


func _conform_water_flows_to_terrain(wroot: Node3D) -> void:
	## Subdivides coarse `flow` river/cataract ribbons and conforms both `fall` waterfall lips and `flow` river brinks
	## against sculpted `Terrain` & `FarTerrain` so:
	##   1) Recessed canyon / horseshoe-alcove waterfalls (e.g. `bowl-sedesert/abyss-cataract` 692 m fall) anchor directly
	##      onto the actual bedrock cliff brink instead of floating 40-50 m out in empty canyon air!
	##   2) River `flow` ribbons NEVER project as cantilevered diving-board slabs out over empty canyon space past a cliff drop!
	##   3) Valley & delta rivers rest snugly on their channel thalwegs with bank skirts tucked into the ground!
	if wroot == null or sampler == null:
		return
	for w_path_str: String in ["Water", "PageFrame/Water"]:
		var w_holder := wroot.get_node_or_null(w_path_str)
		if w_holder == null:
			continue

		# Pass A: Re-anchor any `fall` waterfall curtain whose top lip hovers over empty canyon air back onto the bedrock brink!
		for ch_f: Node in w_holder.get_children():
			var mi_f := ch_f as MeshInstance3D
			if mi_f == null or not (mi_f.mesh is ArrayMesh) or not mi_f.has_meta("krator"):
				continue
			var km_f: Dictionary = mi_f.get_meta("krator")
			if str(km_f.get("kind", "")) != "fall":
				continue
			var am_f := mi_f.mesh as ArrayMesh
			if am_f.get_surface_count() == 0 or am_f.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr_f := am_f.surface_get_arrays(0)
			if not (arr_f[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var Vf: PackedVector3Array = arr_f[Mesh.ARRAY_VERTEX]
			if Vf.size() < 6:
				continue
			var xf_f := mi_f.global_transform
			var inv_f := xf_f.affine_inverse()
			var top_y := -1e9
			var bot_y := 1e9
			for vf0: Vector3 in Vf:
				var wv0 := xf_f * vf0
				if wv0.y > top_y:
					top_y = wv0.y
				if wv0.y < bot_y:
					bot_y = wv0.y
			if top_y - bot_y < 8.0:
				continue
			var lip_sum := Vector3.ZERO
			var lip_n := 0.0
			var bot_sum := Vector3.ZERO
			var bot_n := 0.0
			for vf1: Vector3 in Vf:
				var wv1 := xf_f * vf1
				if wv1.y >= top_y - 2.0:
					lip_sum += wv1; lip_n += 1.0
				if wv1.y <= bot_y + 12.0:
					bot_sum += wv1; bot_n += 1.0
			if lip_n < 1.0:
				continue
			var lip_mid := lip_sum / lip_n
			var lip_ground_y := _drawn_terrain_y_at(lip_mid.x, lip_mid.z, 0.35)
			if lip_ground_y >= top_y - 6.0:
				continue
			var f_dir := Vector2(1.0, 0.0)
			if km_f.get("dir") is Array and (km_f["dir"] as Array).size() >= 2:
				var da: Array = km_f["dir"]
				var dv := Vector2(float(da[0]), float(da[1]))
				if dv.length_squared() > 1e-4:
					f_dir = dv.normalized()
			elif bot_n >= 1.0:
				var bot_mid := bot_sum / bot_n
				var dv2 := Vector2(bot_mid.x - lip_mid.x, bot_mid.z - lip_mid.z)
				if dv2.length_squared() > 1e-4:
					f_dir = dv2.normalized()
			var found_back := -1.0
			var d_step := 2.0
			while d_step <= 96.0:
				var tx_b := lip_mid.x - f_dir.x * d_step
				var tz_b := lip_mid.y * 0.0 + lip_mid.z - f_dir.y * d_step
				if _drawn_terrain_y_at(tx_b, tz_b, 0.35) >= top_y - 4.5:
					found_back = maxf(0.0, d_step - 1.5)
					break
				d_step += 2.0
			if found_back > 1.5:
				var drop_span := maxf(top_y - bot_y, 1.0)
				for vi_f: int in Vf.size():
					var wv2 := xf_f * Vf[vi_f]
					var drop_u := clampf((top_y - wv2.y) / drop_span, 0.0, 1.0)
					var shift_m := found_back * lerpf(1.0, 0.38, pow(drop_u, 0.70))
					wv2.x -= f_dir.x * shift_m
					wv2.z -= f_dir.y * shift_m
					Vf[vi_f] = inv_f * wv2
				arr_f[Mesh.ARRAY_VERTEX] = Vf
				var smat_f := am_f.surface_get_material(0)
				var fmt_f := am_f.surface_get_format(0)
				var flags_f := 0
				if (fmt_f & (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)) != 0:
					flags_f |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
				if (fmt_f & (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)) != 0:
					flags_f |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
				var new_fall_am := ArrayMesh.new()
				new_fall_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr_f, [], {}, flags_f)
				if smat_f != null:
					new_fall_am.surface_set_material(0, smat_f)
				mi_f.mesh = new_fall_am

		# Pass B: Subdivide & conform `flow` river meshes, truncating/draping any cantilevered brink rows over cliff drops!
		for ch_w: Node in w_holder.get_children():
			var mi_w := ch_w as MeshInstance3D
			if mi_w == null or not (mi_w.mesh is ArrayMesh) or not mi_w.has_meta("krator"):
				continue
			var km: Dictionary = mi_w.get_meta("krator")
			var kind := str(km.get("kind", ""))
			if kind != "flow":
				continue
			var am := mi_w.mesh as ArrayMesh
			if am.get_surface_count() == 0 or am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr := am.surface_get_arrays(0)
			if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array):
				continue
			var V_in: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var C0_in: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
			var has_c1 := arr[Mesh.ARRAY_CUSTOM1] is PackedFloat32Array and (arr[Mesh.ARRAY_CUSTOM1] as PackedFloat32Array).size() == V_in.size() * 4
			var C1_in: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1] if has_c1 else PackedFloat32Array()
			var rows := int(km.get("rows", 0))
			if rows < 2 or V_in.size() < rows * 2 or (V_in.size() % rows) != 0 or C0_in.size() != V_in.size() * 4:
				continue
			var cols := int(V_in.size() / rows)
			var mid_k := int(cols / 2)
			var xform := mi_w.global_transform
			var inv_xf := xform.affine_inverse()

			var V_out := PackedVector3Array()
			var C0_out := PackedFloat32Array()
			var C1_out := PackedFloat32Array()
			var new_rows := 0

			for r: int in rows - 1:
				var p_a := xform * V_in[r * cols + mid_k]
				var p_b := xform * V_in[(r + 1) * cols + mid_k]
				var d_xz := Vector2(p_b.x - p_a.x, p_b.z - p_a.z).length()
				var dist_orig := Vector2(p_a.x, p_a.z).length()
				var n_sub := clampi(int(ceil(d_xz / 4.0)), 1, 10) if dist_orig < 4200.0 else 1
				var k_end := n_sub if (r == rows - 2) else (n_sub - 1)
				for s_i: int in range(k_end + 1):
					var t := float(s_i) / float(n_sub)
					for c_i: int in cols:
						var ia := r * cols + c_i
						var ib := (r + 1) * cols + c_i
						V_out.append(V_in[ia].lerp(V_in[ib], t))
						for q: int in 4:
							C0_out.append(lerpf(C0_in[ia * 4 + q], C0_in[ib * 4 + q], t))
						if has_c1:
							for q2: int in 4:
								C1_out.append(lerpf(C1_in[ia * 4 + q2], C1_in[ib * 4 + q2], t))
					new_rows += 1

			if new_rows < 2:
				continue

			# Conform each row to Terrain & FarTerrain WITHOUT bank-lifting wide rivers off the ground:
			#   - Use the wet channel THALWEG minimum (`bed_thalweg`), NEVER `maxf` across bank/gravel-bar columns!
			#   - Tuck outer bank-margin vertices (`bank_d <= 0.0`) smoothly down into the terrain so river edges never float in mid-air!
			var bx_w: Array = current_station_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
			var wx0 := float(bx_w[0]) + 6.0; var wz0 := float(bx_w[1]) + 6.0
			var wx1 := float(bx_w[2]) - 6.0; var wz1 := float(bx_w[3]) - 6.0
			var brink_active := false
			var brink_mid := Vector3.ZERO
			var brink_dir := Vector2(1.0, 0.0)
			for nr: int in new_rows:
				var r_prev := maxi(0, nr - 1)
				var r_next := mini(new_rows - 1, nr + 1)
				var wp_prev := xform * V_out[r_prev * cols + mid_k]
				var wp_next := xform * V_out[r_next * cols + mid_k]
				var wp_mid := xform * V_out[nr * cols + mid_k]
				var in_core := wp_mid.x >= wx0 and wp_mid.x <= wx1 and wp_mid.z >= wz0 and wp_mid.z <= wz1
				var run_xz := maxf(Vector2(wp_next.x - wp_prev.x, wp_next.z - wp_prev.z).length(), 0.5)
				var dy_ds := absf(wp_prev.y - wp_next.y) / run_xz
				var slp_attr := C0_out[(nr * cols + mid_k) * 4 + 2]
				var steep_k := smoothstep(0.22, 0.58, maxf(slp_attr, dy_ds))

				var bed_thalweg := _drawn_terrain_y_at(wp_mid.x, wp_mid.z, 0.15 if not in_core else 0.0)
				for c_i2: int in cols:
					var bank_d2 := C0_out[(nr * cols + c_i2) * 4 + 3]
					if bank_d2 >= 0.35:
						var wp_c := xform * V_out[nr * cols + c_i2]
						bed_thalweg = minf(bed_thalweg, _drawn_terrain_y_at(wp_c.x, wp_c.z, 0.10 if not in_core else 0.0))

				# Detect cliff / recessed-alcove cataract brink where ground drops >6.5 m below river grade into empty space!
				if not brink_active and nr >= 2 and (wp_mid.y - bed_thalweg) > 6.5:
					brink_active = true
					brink_mid = xform * V_out[(nr - 1) * cols + mid_k]
					var bd := Vector2(wp_mid.x - brink_mid.x, wp_mid.z - brink_mid.z)
					brink_dir = bd.normalized() if bd.length_squared() > 1e-4 else Vector2(1.0, 0.0)
				elif brink_active and (wp_mid.y - bed_thalweg) < 3.5:
					brink_active = false

				if brink_active:
					var d_over := maxf(0.0, Vector2(wp_mid.x - brink_mid.x, wp_mid.z - brink_mid.z).dot(brink_dir))
					var d_clamp := minf(d_over, 2.8)
					var shift_back := maxf(0.0, d_over - d_clamp)
					var lip_drop_y := brink_mid.y - 0.42 * d_clamp * d_clamp
					for c_ib: int in cols:
						var idx_b := nr * cols + c_ib
						var wp_b := xform * V_out[idx_b]
						wp_b.x -= brink_dir.x * shift_back
						wp_b.z -= brink_dir.y * shift_back
						wp_b.y = lip_drop_y
						V_out[idx_b] = inv_xf * wp_b
					continue

				var wp_left := xform * V_out[nr * cols]
				var wp_right := xform * V_out[nr * cols + cols - 1]
				var vg_left := _drawn_terrain_y_at(wp_left.x, wp_left.z, 0.0)
				var vg_right := _drawn_terrain_y_at(wp_right.x, wp_right.z, 0.0)
				var bank_top_min := minf(vg_left, vg_right)
				var incision := maxf(0.0, bank_top_min - bed_thalweg)

				var row_level_y := 0.0
				if in_core:
					if incision > 0.28:
						row_level_y = clampf(maxf(wp_mid.y, bed_thalweg + 0.14 + 0.12 * steep_k), bed_thalweg + 0.10, bank_top_min - 0.03)
					else:
						# Un-incised plain creeks (`swlowlands/plain`) sit flush (5..14 cm) instead of swelling into raised convex tubes!
						row_level_y = bed_thalweg + clampf(incision * 0.65, 0.05, 0.14)
				else:
					row_level_y = maxf(wp_mid.y, bed_thalweg + 0.24)
					if steep_k < 0.08 and row_level_y > bed_thalweg + 1.15:
						row_level_y = bed_thalweg + 0.35

				for c_i3: int in cols:
					var idx_v := nr * cols + c_i3
					var wp_v := xform * V_out[idx_v]
					var bank_d3 := C0_out[idx_v * 4 + 3]
					var vg0 := _drawn_terrain_y_at(wp_v.x, wp_v.z, 0.0)
					var target_wy := row_level_y
					if not in_core and bank_d3 > 0.0:
						# On coarse 32 m FarTerrain quads, keep narrow wet channel centers slightly above bridged triangles
						var vg_far := _drawn_terrain_y_at(wp_v.x, wp_v.z, 0.12)
						if vg_far - bed_thalweg < 1.6:
							target_wy = maxf(target_wy, vg_far + 0.16)
					elif in_core and steep_k > 0.35 and bank_d3 > 0.65:
						target_wy = minf(maxf(target_wy, vg0 + 0.08), row_level_y + 0.12)
					if bank_d3 <= 0.04 and vg0 < row_level_y - 0.01:
						# On low un-incised banks, feather outer margin skirt (-margin .. +0.04 m) flush into the grass (`0` floating edges or curbs!)
						var tuck_t := clampf((0.04 - bank_d3) / 0.55, 0.0, 1.0)
						target_wy = lerpf(target_wy, vg0 - 0.03, smoothstep(0.0, 1.0, tuck_t))
					wp_v.y = target_wy
					V_out[idx_v] = inv_xf * wp_v

			var IDX_out := PackedInt32Array()
			IDX_out.resize((new_rows - 1) * (cols - 1) * 6)
			var w_ptr := 0
			for nr2: int in new_rows - 1:
				for c_k: int in cols - 1:
					var p0 := nr2 * cols + c_k
					var q0 := p0 + cols
					# Clockwise seen from +Y (matches water_import.gd _mesh turned winding!)
					IDX_out[w_ptr] = p0; IDX_out[w_ptr + 1] = q0; IDX_out[w_ptr + 2] = q0 + 1
					IDX_out[w_ptr + 3] = p0; IDX_out[w_ptr + 4] = q0 + 1; IDX_out[w_ptr + 5] = p0 + 1
					w_ptr += 6

			var N_out := PackedVector3Array()
			N_out.resize(V_out.size())
			N_out.fill(Vector3.UP)
			var out_arr := []
			out_arr.resize(Mesh.ARRAY_MAX)
			out_arr[Mesh.ARRAY_VERTEX] = V_out
			out_arr[Mesh.ARRAY_NORMAL] = N_out
			out_arr[Mesh.ARRAY_CUSTOM0] = C0_out
			out_arr[Mesh.ARRAY_INDEX] = IDX_out
			var fmt := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
			if has_c1:
				out_arr[Mesh.ARRAY_CUSTOM1] = C1_out
				fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
			var surf_mat := am.surface_get_material(0)
			var new_flow_am := ArrayMesh.new()
			new_flow_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out_arr, [], {}, fmt)
			if surf_mat != null:
				new_flow_am.surface_set_material(0, surf_mat)
			mi_w.mesh = new_flow_am


func _apply_biome_sky(b_rec: Dictionary) -> void:
	if sky == null:
		return
	var sp: Dictionary = b_rec.get("sky_preset", {}) if b_rec.get("sky_preset") is Dictionary else {}
	if _cli_hour < 0.0:
		sky.hour = float(sp.get("hour", 15.0))
	sky.pressure = -1.0
	sky.cover = -1.0
	var bid := str(b_rec.get("id", ""))
	if bid in ["bowl-sedesert", "ebadlands", "eastabyss", "rheolith"]:
		KratorWeather.apply({"weather": 0.45, "wet": 0.0, "aridity": 0.78})
	elif bid == "throne":
		KratorWeather.apply({"weather": 0.56, "wet": 0.04, "aridity": 0.55})
	elif bid == "ringisles":
		KratorWeather.apply({"weather": 0.52, "wet": 0.16, "aridity": 0.08})
	elif bid in ["xanadu", "opalvalley", "oidong", "catch", "rift"]:
		KratorWeather.apply({"weather": 0.55, "wet": 0.12, "aridity": 0.10})
	elif bid == "loom-chasms":
		KratorWeather.apply({"weather": 0.46, "wet": 0.02, "aridity": 0.62})
	elif bid == "siphon-pits":
		KratorWeather.apply({"weather": 0.54, "wet": 0.08, "aridity": 0.28})
	elif bid == "slabfields":
		KratorWeather.apply({"weather": 0.48, "wet": 0.03, "aridity": 0.48})
	elif bid == "clivobredos":
		if current_station_id in ["bells", "tin-flume"]:
			KratorWeather.apply({"weather": 0.56, "wet": 0.16, "aridity": 0.06})
		elif current_station_id == "stair":
			KratorWeather.apply({"weather": 0.55, "wet": 0.14, "aridity": 0.10})
		else:
			KratorWeather.apply({"weather": 0.52, "wet": 0.08, "aridity": 0.18})
	elif bid == "paintedhighlands":
		KratorWeather.apply({"weather": 0.46, "wet": 0.04 if current_station_id in ["bloom", "cliff"] else 0.0, "aridity": 0.52})
	elif bid == "arachnoids":
		if current_station_id in ["nexus", "fumarole"]:
			KratorWeather.apply({"weather": 0.56, "wet": 0.14, "aridity": 0.08})
		elif current_station_id == "ledges":
			KratorWeather.apply({"weather": 0.48, "wet": 0.03, "aridity": 0.38})
		else:
			KratorWeather.apply({"weather": 0.50, "wet": 0.0, "aridity": 0.62})
	elif bid == "korona":
		if current_station_id == "gorge":
			KratorWeather.apply({"weather": 0.44, "wet": 0.0, "aridity": 0.80})
		elif current_station_id in ["planthell", "hollow", "sima"]:
			KratorWeather.apply({"weather": 0.58, "wet": 0.18, "aridity": 0.05})
		else:
			KratorWeather.apply({"weather": 0.54, "wet": 0.10, "aridity": 0.16})
	elif bid in ["matronscoast", "shroudhills"]:
		KratorWeather.apply({"weather": 0.56, "wet": 0.16, "aridity": 0.05})
	elif bid == "doubledelta":
		KratorWeather.apply({"weather": 0.53, "wet": 0.12, "aridity": 0.12})
	elif bid == "springhollows":
		KratorWeather.apply({"weather": 0.55, "wet": 0.15 if current_station_id in ["spring", "shutin", "fenestre"] else 0.08, "aridity": 0.08})
	elif bid == "ehighlands":
		if current_station_id in ["face", "mixed", "montane"]:
			KratorWeather.apply({"weather": 0.56, "wet": 0.16, "aridity": 0.08})
		elif current_station_id == "lesser":
			KratorWeather.apply({"weather": 0.45, "wet": 0.02, "aridity": 0.72})
		else:
			KratorWeather.apply({"weather": 0.48, "wet": 0.04, "aridity": 0.52})
	else:
		KratorWeather.apply({"weather": 0.50, "wet": 0.05, "aridity": 0.30})
	sky._update()
	if sky.env != null:
		sky.env.background_mode = Environment.BG_SKY
		sky.env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		sky.env.fog_light_energy = 0.85
		sky.env.fog_aerial_perspective = 0.0
		sky.env.volumetric_fog_enabled = false
		sky.env.volumetric_fog_emission = Color.BLACK
		sky.env.volumetric_fog_emission_energy = 0.0
		sky.env.fog_density = minf(float(sp.get("fog_density", 0.00018)), 0.00055)


func _refresh_station_ui(station_center: Vector3) -> void:
	if host_ui == null:
		return
	var bname := str(current_biome_rec.get("name", current_biome_id))
	var sname := str(current_station_rec.get("name", current_station_id))

	# Sync case selector to current biome
	var biome_cases: Array = []
	for b_v: Variant in biomes:
		if b_v is Dictionary:
			var b: Dictionary = b_v
			var sts: Array = b.get("stations", [])
			biome_cases.append({"label": "%s (%d)" % [str(b.get("name", "")), sts.size()], "path": str(b.get("id", ""))})
	host_ui.set_custom_cases(biome_cases, current_biome_id)

	# Build POIs: all station views + all sibling stations in this biome + Overlook
	var pois: Array = []
	if current_biome_id == "xanadu":
		pois.append_array(XaStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "opalvalley":
		pois.append_array(OvStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "godshearth":
		pois.append_array(GhStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "rift":
		pois.append_array(RfStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
		pois.append_array(RrStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id in ["godthrone", "copperglacier", "firebliss"] and OS.get_environment("KRATOR_MVG_PASS") != "0":
		pois.append_array(MvgRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	elif current_biome_id == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0":
		pois.append_array(GvStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0":
		pois.append_array(LbStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0":
		pois.append_array(CtStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0":
		pois.append_array(TwStationLookScript.extra_station_pois(current_station_id, sampler))
	elif current_biome_id in ["bowl-sedesert", "seouterwall", "stalker-gate"] and OS.get_environment("KRATOR_BC_PASS") != "0":
		pois.append_array(BcRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	elif current_biome_id in ["oidong", "highrift"] and OS.get_environment("KRATOR_OH_PASS") != "0":
		pois.append_array(OhRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	elif current_biome_id in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		pois.append_array(TbRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if current_biome_id in ["bowl-sedesert", "ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0":
		pois.append_array(AeRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if RsRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_RS_PASS") != "0":
		pois.append_array(RsRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if HlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_HL_PASS") != "0":
		pois.append_array(HlRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if KrRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_KR_PASS") != "0":
		pois.append_array(KrRegionLookScript.extra_station_pois(current_station_id, sampler))
	if CbRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_CB_PASS") != "0":
		pois.append_array(CbRegionLookScript.extra_station_pois(current_station_id, sampler))
	if OlRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_OL_PASS") != "0":
		pois.append_array(OlRegionLookScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if LxRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_LX_PASS") != "0":
		pois.append_array(LxRegionLookScript.extra_station_pois(current_station_id, sampler))
	if BiRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_BI_PASS") != "0":
		pois.append_array(BiRegionLookScript.extra_station_pois(current_station_id, sampler))
	if GpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_GP_PASS") != "0":
		pois.append_array(GpRegionLookScript.extra_station_pois(current_station_id, sampler))
	if AvRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_AV_PASS") != "0":
		pois.append_array(AvRegionLookScript.extra_station_pois(current_station_id, sampler))
	if McRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_MC_PASS") != "0":
		pois.append_array(McRegionLookScript.extra_station_pois(current_station_id, sampler))
	if ShRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SH_PASS") != "0":
		pois.append_array(ShRegionLookScript.extra_station_pois(current_station_id, sampler))
	if DdRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DD_PASS") != "0":
		pois.append_array(DdRegionLookScript.extra_station_pois(current_station_id, sampler))
	if EhRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_EH_PASS") != "0":
		pois.append_array(EhRegionLookScript.extra_station_pois(current_station_id, sampler))
	if SpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_SP_PASS") != "0":
		pois.append_array(SpRegionLookScript.extra_station_pois(current_station_id, sampler))
	if DpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DP_PASS") != "0":
		pois.append_array(DpRegionLookScript.extra_station_pois(current_station_id, sampler))
	if HgThermosynthScript.handles_station(current_biome_id, current_station_id) and OS.get_environment("KRATOR_HG_PASS") != "0":
		pois.append_array(HgThermosynthScript.extra_station_pois(current_biome_id, current_station_id, sampler))
	if NwRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_NW_PASS") != "0":
		pois.append_array(NwRegionLookScript.extra_station_pois(current_station_id, sampler))
	pois.append_array(AncientShipHulks.tsunami_castaway_pois(current_biome_id, current_station_id, sampler))
	var s_views: Array = current_station_rec.get("views", []) if current_station_rec.get("views") is Array else []
	for v_any: Variant in s_views:
		if not (v_any is Dictionary):
			continue
		var vd: Dictionary = v_any
		var pa: Array = vd.get("pos", [])
		var ta: Array = vd.get("target", [])
		if pa.size() >= 3 and ta.size() >= 3:
			pois.append({
				"label": "[View] %s" % str(vd.get("name", "hero")),
				"eye": Vector3(float(pa[0]), float(pa[1]), float(pa[2])),
				"target": Vector3(float(ta[0]), float(ta[1]), float(ta[2])),
				"walk": false,
			})
	pois.append({
		"label": "[Overlook] %s — %s" % [bname, sname],
		"eye": station_center + Vector3(-165.0, 96.0, 185.0),
		"target": station_center + Vector3(0.0, 6.0, 0.0),
		"walk": false,
	})
	for st_any: Variant in current_biome_rec.get("stations", []):
		if st_any is Dictionary:
			var sd: Dictionary = st_any
			var sid := str(sd.get("id", ""))
			if sid != current_station_id:
				pois.append({
					"label": "[Station] %s" % str(sd.get("name", sid)),
					"station_id": sid,
					"eye": station_center,
					"target": station_center,
					"walk": false,
				})
	_station_pois = pois
	host_ui.set_custom_pois(pois)

	# Build NW-lit Minimap relief around station_center
	if host_ui.minimap != null and sampler != null:
		var mm := host_ui.minimap
		mm.clear()
		mm.set_frame(station_center.x - 850.0, station_center.x + 850.0, station_center.z - 850.0, station_center.z + 850.0)
		var smp_ref := sampler
		var water_lvl: float = float(smp_ref.call("water_h", station_center.x, station_center.z))
		var use_w := water_lvl > -1e5
		var bx: Array = current_station_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
		var mbx0 := float(bx[0])
		var mbz0 := float(bx[1])
		var mbx1 := float(bx[2])
		var mbz1 := float(bx[3])
		mm.build_relief_from_callable(
			func(x: float, z: float) -> float:
				if x > mbx0 + 8.0 and x < mbx1 - 8.0 and z > mbz0 + 8.0 and z < mbz1 - 8.0:
					return float(smp_ref.call("terrain_h", x, z))
				# C1 quadratic B-spline filter across outer FarTerrain grid so diagonal fissures never Moire-stairstep on the minimap
				var h00: float = float(smp_ref.call("terrain_h", x, z))
				var h_n: float = float(smp_ref.call("terrain_h", x, z - 8.0))
				var h_s: float = float(smp_ref.call("terrain_h", x, z + 8.0))
				var h_w: float = float(smp_ref.call("terrain_h", x - 8.0, z))
				var h_e: float = float(smp_ref.call("terrain_h", x + 8.0, z))
				var h_nw: float = float(smp_ref.call("terrain_h", x - 8.0, z - 8.0))
				var h_ne: float = float(smp_ref.call("terrain_h", x + 8.0, z - 8.0))
				var h_sw: float = float(smp_ref.call("terrain_h", x - 8.0, z + 8.0))
				var h_se: float = float(smp_ref.call("terrain_h", x + 8.0, z + 8.0))
				return (4.0 * h00 + 2.0 * (h_n + h_s + h_w + h_e) + (h_nw + h_ne + h_sw + h_se)) / 16.0,
			water_lvl if use_w else -1e9,
			160,
			use_w
		)
		mm.add_rect(mbx0, mbx1, mbz0, mbz1, {"tag": "site", "name": sname, "y": 1.0})
		mm.add_label(station_center.x, station_center.z, sname)

	var eco := _combined_ecology_counts()
	var cc: Dictionary = eco["cohorts"]
	var uc_tot: int = int(eco["understory"])
	var lc_tot: int = int(eco["landforms"])
	var gc: Dictionary = grass_pass.get("last_counts")
	if station_info_lbl != null:
		station_info_lbl.text = "%s  ▸  %s   |   Stand: %s   |   Trees: %d (S:%d Sp:%d J:%d M:%d V:%d +%d far)   |   Understory: %d   |   Grass: %d   |   Landforms: %d" % [
			bname, sname, str(current_station_rec.get("stand_mode", "open")),
			int(cc.get("total", 0)), int(cc.get("seedling", 0)), int(cc.get("sapling", 0)),
			int(cc.get("juvenile", 0)), int(cc.get("mature", 0)), int(cc.get("veteran", 0)), int(cc.get("far", 0)),
			uc_tot,
			int(gc.get("near", 0)) + int(gc.get("mid", 0)),
			lc_tot,
		]
	if not nav_drawer.is_empty() and (nav_drawer["panel"] as Control).visible:
		(nav_drawer["refresh"] as Callable).call(current_biome_id, current_station_id)


# ==============================================================================
# NAVIGATION, CAMERA, WALKER & INPUT
# ==============================================================================

func _pose_camera_and_walker(eye: Vector3, target: Vector3, enter_walk: bool) -> void:
	var dir := (target - eye)
	if dir.length_squared() < 1e-4:
		dir = Vector3(0.0, -0.1, -1.0)
	dir = dir.normalized()
	yaw = atan2(-dir.x, -dir.z)
	pitch = clampf(asin(clampf(dir.y, -0.98, 0.98)), -1.35, 1.35)
	var gh: float = float(sampler.call("terrain_h", eye.x, eye.z)) if sampler != null else 0.0
	walker.global_position = Vector3(eye.x, gh + 0.05, eye.z)
	_vel_y = 0.0
	walk_mode = enter_walk
	if avatar_rig != null:
		if walk_mode:
			avatar_rig.snap_yaw(yaw)
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = walk_mode and not first_person
	if not walk_mode:
		cam.global_position = eye
		cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
		_sync_walk_camera()


func _sync_walk_camera() -> void:
	var head := walker.global_position + Vector3(0.0, 1.65, 0.0)
	var rot_b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	if first_person:
		cam.global_position = head
		cam.global_transform.basis = rot_b
	else:
		cam.global_position = head + rot_b.z * tp_dist + Vector3(0.0, 0.45, 0.0)
		cam.look_at(head, Vector3.UP)


func _set_walk_mode(on: bool) -> void:
	if on and not walk_mode and sampler != null:
		var p := cam.global_position
		var gh: float = float(sampler.call("terrain_h", p.x, p.z))
		if DpRegionLookScript.is_underwater_station(current_biome_id, current_station_id):
			walker.global_position = Vector3(p.x, maxf(gh + 0.12, p.y - 1.65), p.z)
		else:
			walker.global_position = Vector3(p.x, gh + 0.08, p.z)
		_vel_y = 0.0
	walk_mode = on
	if avatar_rig != null:
		if walk_mode:
			avatar_rig.snap_yaw(yaw)
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = walk_mode and not first_person


func _set_first_person(fp: bool) -> void:
	first_person = fp
	if avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = walk_mode and not first_person


func _drop_to_ground() -> void:
	if sampler == null:
		return
	var p := cam.global_position
	var gh: float = float(sampler.call("terrain_h", p.x, p.z))
	var wh: float = float(sampler.call("water_h", p.x, p.z))
	var surf := gh if DpRegionLookScript.is_underwater_station(current_biome_id, current_station_id) else maxf(gh, wh)
	walker.global_position = Vector3(p.x, surf + 0.06, p.z)
	_vel_y = 0.0
	if not walk_mode:
		cam.global_position = Vector3(p.x, surf + 2.4, p.z)
	grass_pass.call("rebuild_now", cam.global_position)


func _step_biome(delta_i: int) -> void:
	if biomes.is_empty():
		return
	var cur := 0
	for i: int in biomes.size():
		if str((biomes[i] as Dictionary).get("id", "")) == current_biome_id:
			cur = i
			break
	var nxt := posmod(cur + delta_i, biomes.size())
	load_station(str((biomes[nxt] as Dictionary).get("id", "")), "")


func _step_station(delta_i: int) -> void:
	var sts: Array = current_biome_rec.get("stations", []) if current_biome_rec.get("stations") is Array else []
	if sts.is_empty():
		return
	var cur := 0
	for i: int in sts.size():
		if str((sts[i] as Dictionary).get("id", "")) == current_station_id:
			cur = i
			break
	var nxt := posmod(cur + delta_i, sts.size())
	load_station(current_biome_id, str((sts[nxt] as Dictionary).get("id", "")))


func _on_poi_selected(poi: Dictionary) -> void:
	if poi.has("station_id"):
		load_station(current_biome_id, str(poi["station_id"]))
		return
	var eye: Vector3 = poi.get("eye", cam.global_position)
	var tgt: Vector3 = poi.get("target", eye + Vector3(0, -2, -20))
	_pose_camera_and_walker(eye, tgt, bool(poi.get("walk", false)))
	grass_pass.call("rebuild_now", cam.global_position)
	understory_pass.call("rebuild_understory_now", cam.global_position)


func _toggle_pass(pk: String, on: bool) -> void:
	if pk == "grass":
		grass_visible = on
		grass_pass.visible = on
		if on:
			grass_pass.call("rebuild_now", cam.global_position)
	elif pk == "cohorts":
		cohorts_visible = on
		understory_pass.call("set_trees_visible", on)
	elif pk == "understory":
		understory_visible = on
		understory_pass.call("set_understory_visible", on)
	elif pk == "landforms":
		landforms_visible = on
		landform_pass.visible = on
	elif pk == "microfauna":
		micro_fauna_visible = on
		if micro_fauna_pass != null:
			micro_fauna_pass.visible = on


func _apply_exported_flora_visibility() -> void:
	if xa_station_pass != null and current_biome_id == "xanadu":
		xa_station_pass.visible = exported_flora_visible
	if ov_station_pass != null and current_biome_id == "opalvalley":
		ov_station_pass.visible = exported_flora_visible
	if gh_station_pass != null and current_biome_id == "godshearth":
		gh_station_pass.visible = exported_flora_visible
	if rf_station_pass != null and current_biome_id == "rift":
		rf_station_pass.visible = exported_flora_visible
	if rr_station_pass != null and current_biome_id == "riftrim":
		rr_station_pass.visible = exported_flora_visible
	if mvg_region_pass != null and current_biome_id in ["godthrone", "copperglacier", "firebliss"]:
		mvg_region_pass.visible = exported_flora_visible
	if gv_station_pass != null and current_biome_id == "galvanic":
		gv_station_pass.visible = exported_flora_visible
	if lb_station_pass != null and current_biome_id == "labyrinth":
		lb_station_pass.visible = exported_flora_visible
	if ct_station_pass != null and current_biome_id == "catch":
		ct_station_pass.visible = exported_flora_visible
	if tw_station_pass != null and current_biome_id == "twins":
		tw_station_pass.visible = exported_flora_visible
	if bc_region_pass != null and current_biome_id in ["bowl-sedesert", "seouterwall", "stalker-gate"]:
		bc_region_pass.visible = exported_flora_visible
	if oh_region_pass != null and current_biome_id in ["oidong", "highrift"]:
		oh_region_pass.visible = exported_flora_visible
	if tb_region_pass != null and current_biome_id in ["loom-chasms", "siphon-pits", "slabfields"]:
		tb_region_pass.visible = exported_flora_visible
	if ae_region_pass != null and current_biome_id in ["bowl-sedesert", "ebadlands", "eastabyss"]:
		ae_region_pass.visible = exported_flora_visible
	if rs_region_pass != null and RsRegionLookScript.handles_biome(current_biome_id):
		rs_region_pass.visible = exported_flora_visible
	if hl_region_pass != null and HlRegionLookScript.handles_biome(current_biome_id):
		hl_region_pass.visible = exported_flora_visible
	if cd_region_pass != null and CdRegionLookScript.handles_biome(current_biome_id):
		cd_region_pass.visible = exported_flora_visible
	if sr_region_pass != null and SrRegionLookScript.handles_biome(current_biome_id):
		sr_region_pass.visible = exported_flora_visible
	if hg_thermosynth_pass != null and HgThermosynthScript.handles_station(current_biome_id, current_station_id):
		hg_thermosynth_pass.visible = exported_flora_visible
	if rh_volcanic_pass != null and RhVolcanicPassScript.handles_station(current_biome_id, current_station_id):
		rh_volcanic_pass.visible = exported_flora_visible
	if kr_region_pass != null and KrRegionLookScript.handles_biome(current_biome_id):
		kr_region_pass.visible = exported_flora_visible
	if cb_region_pass != null and CbRegionLookScript.handles_biome(current_biome_id):
		cb_region_pass.visible = exported_flora_visible
	if ph_region_pass != null and PhRegionLookScript.handles_biome(current_biome_id):
		ph_region_pass.visible = exported_flora_visible
	if ar_region_pass != null and ArRegionLookScript.handles_biome(current_biome_id):
		ar_region_pass.visible = exported_flora_visible
	if nw_region_pass != null and NwRegionLookScript.handles_biome(current_biome_id):
		nw_region_pass.visible = exported_flora_visible
	if nc_region_pass != null and NcRegionLookScript.handles_biome(current_biome_id):
		nc_region_pass.visible = exported_flora_visible
	if tr_region_pass != null and TrRegionLookScript.handles_biome(current_biome_id):
		tr_region_pass.visible = exported_flora_visible
	if gc_region_pass != null and GcRegionLookScript.handles_biome(current_biome_id):
		gc_region_pass.visible = exported_flora_visible
	if ol_region_pass != null and OlRegionLookScript.handles_biome(current_biome_id):
		ol_region_pass.visible = exported_flora_visible
	if lx_region_pass != null and LxRegionLookScript.handles_biome(current_biome_id):
		lx_region_pass.visible = exported_flora_visible
	if bi_region_pass != null and BiRegionLookScript.handles_biome(current_biome_id):
		bi_region_pass.visible = exported_flora_visible
	if gp_region_pass != null and GpRegionLookScript.handles_biome(current_biome_id):
		gp_region_pass.visible = exported_flora_visible
	if av_region_pass != null and AvRegionLookScript.handles_biome(current_biome_id):
		av_region_pass.visible = exported_flora_visible
	if mc_region_pass != null and McRegionLookScript.handles_biome(current_biome_id):
		mc_region_pass.visible = exported_flora_visible
	if sh_region_pass != null and ShRegionLookScript.handles_biome(current_biome_id):
		sh_region_pass.visible = exported_flora_visible
	if dd_region_pass != null and DdRegionLookScript.handles_biome(current_biome_id):
		dd_region_pass.visible = exported_flora_visible
	if eh_region_pass != null and EhRegionLookScript.handles_biome(current_biome_id):
		eh_region_pass.visible = exported_flora_visible
	if sp_region_pass != null and SpRegionLookScript.handles_biome(current_biome_id):
		sp_region_pass.visible = exported_flora_visible
	if dp_region_pass != null and DpRegionLookScript.handles_biome(current_biome_id):
		dp_region_pass.visible = exported_flora_visible
	if ar_overlay_pass != null and ArOverlayPassScript.handles_station(current_biome_id, current_station_id, _cli_ar_overlay):
		ar_overlay_pass.visible = exported_flora_visible
	if world_root == null:
		return
	for nm: String in ["Items", "Buckets"]:
		var n := world_root.get_node_or_null(nm) as Node3D
		if n != null:
			n.visible = exported_flora_visible


static func _suppress_broken_cross_biome_export_flora(wroot: Node3D) -> void:
	## Universally suppresses broken legacy Three.js stick-and-plate umbrella trees (`abyssal-savannah/barkU`,
	## `rod`/`plate`/`leaflet`) and detached mid-air `eastabyss/pod` & `rift/pod` ("Hanging pods") across ALL
	## 42 biomes & 235 stations (including cross-biome ecotone exports like `crater-drylands/salt`,
	## `savannah-rim/rim-slope`, `savannah-rim/erim`, `northern-hyperjungle/savanna-edge`, and `galvanic/gossan`),
	## where 5-stage 1K-PBR Godot trees supersede them cleanly.
	if wroot == null:
		return
	var bnode := wroot.get_node_or_null("Buckets")
	if bnode != null:
		for bch: Node in bnode.get_children():
			if not (bch is Node3D):
				continue
			var bmeta: Dictionary = bch.get_meta("krator", {}) if bch.has_meta("krator") else {}
			var blbl := (str(bmeta.get("id", "")) + " " + str(bmeta.get("label", "")) + " " + bch.name).to_lower()
			if blbl.contains("barku") or blbl.contains("umbrella-tree bark"):
				(bch as Node3D).visible = false
	var inode := wroot.get_node_or_null("Items")
	if inode != null:
		for ich: Node in inode.get_children():
			if not (ich is Node3D):
				continue
			var imeta: Dictionary = ich.get_meta("krator", {}) if ich.has_meta("krator") else {}
			var ilbl := (str(imeta.get("id", "")) + " " + str(imeta.get("label", "")) + " " + ich.name).to_lower()
			if (
				ilbl.contains("eastabyss/pod")
				or ilbl.contains("rift/pod")
				or ilbl.contains("hanging pods")
				or ilbl.contains("abyssal-savannah/rod")
				or ilbl.contains("abyssal-savannah/plate")
				or ilbl.contains("abyssal-savannah/twig")
				or ilbl.contains("abyssal-savannah/leaflet")
				or ilbl.contains("eastabyss/leaflet")
				or ilbl.contains("eastabyss/trunk2")
				or ilbl.contains("eastabyss/rod")
				or ilbl.contains("umbrella-tree crown plates")
				or ilbl.contains("umbrella-tree foliage")
			):
				(ich as Node3D).visible = false


func _on_layer_toggled(lname: String, on: bool) -> void:
	if lname == "flora":
		exported_flora_visible = on
		_apply_exported_flora_visibility()


func _on_gi_toggled(on: bool) -> void:
	sdfgi_on = on
	if sky != null and sky.env != null and RenderingServer.get_current_rendering_method() != "gl_compatibility":
		sky.env.sdfgi_enabled = on


func _set_clock_rate(rv: float) -> void:
	clock_rate = rv
	if sky != null:
		sky.running = rv > 0.0
		if rv > 0.0:
			sky.day_seconds = 86400.0 / rv


func _on_pin_action(act: String) -> void:
	if not has_pin:
		return
	if act == "clear":
		has_pin = false
		pin_node.visible = false
	elif act == "fly":
		_pose_camera_and_walker(pin_pos + Vector3(0, 12.0, 26.0), pin_pos + Vector3(0, 1.5, 0), false)
		grass_pass.call("rebuild_now", cam.global_position)
	elif act == "walk":
		_pose_camera_and_walker(pin_pos + Vector3(0, 1.8, 0.0), pin_pos + Vector3(0, 1.6, -10.0), true)
		grass_pass.call("rebuild_now", cam.global_position)


func _on_minimap_picked(xz: Vector2, shift_pressed: bool, _rec: Dictionary) -> void:
	if sampler == null:
		return
	var gh: float = float(sampler.call("terrain_h", xz.x, xz.y))
	if shift_pressed:
		_pose_camera_and_walker(Vector3(xz.x, gh + 1.8, xz.y), Vector3(xz.x, gh + 1.6, xz.y - 16.0), true)
	else:
		_pose_camera_and_walker(Vector3(xz.x, gh + 11.0, xz.y + 28.0), Vector3(xz.x, gh + 2.0, xz.y), false)
	grass_pass.call("rebuild_now", cam.global_position)
	understory_pass.call("rebuild_understory_now", cam.global_position)


func _on_poly_action(act: String) -> void:
	if act == "undo" and not poly_pts.is_empty():
		poly_pts.pop_back()
	elif act == "clear":
		poly_pts.clear()
	elif act == "copy":
		var arr: Array = []
		for p: Vector3 in poly_pts:
			arr.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1)])
		DisplayServer.clipboard_set(JSON.stringify(arr))
		host_ui.flash_copied("Copied Poly!")
	_rebuild_poly_markers()
	_refresh_detail_panel()


func _rebuild_poly_markers() -> void:
	for ch: Node in poly_node.get_children():
		ch.queue_free()
	for p: Vector3 in poly_pts:
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.35; s.height = 0.70
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_color = Color(0.35, 0.92, 1.0)
		s.material = sm
		m.mesh = s
		m.position = p + Vector3(0, 0.35, 0)
		poly_node.add_child(m)


func _combined_ecology_counts() -> Dictionary:
	var base_cc: Dictionary = understory_pass.get("cohort_counts") if (understory_pass != null and understory_pass.visible) else {}
	var base_uc: Dictionary = understory_pass.get("understory_counts") if (understory_pass != null and understory_pass.visible) else {}
	var base_lc: Dictionary = landform_pass.get("landform_counts") if (landform_pass != null and landform_pass.visible) else {}
	var s := int(base_cc.get("seedling", 0))
	var sp := int(base_cc.get("sapling", 0))
	var j := int(base_cc.get("juvenile", 0))
	var m := int(base_cc.get("mature", 0))
	var v := int(base_cc.get("veteran", 0))
	var far_n := int(base_cc.get("far", 0))
	var tot_t := int(base_cc.get("total", 0))
	var tot_u := int(base_uc.get("total", 0))
	var tot_l := int(base_lc.get("total", 0))

	for p_node: Node3D in [
		xa_station_pass, ov_station_pass, gh_station_pass, rf_station_pass, rr_station_pass,
		mvg_region_pass, gv_station_pass, lb_station_pass, ct_station_pass, tw_station_pass,
		bc_region_pass, oh_region_pass, tb_region_pass, ae_region_pass, rs_region_pass,
		hl_region_pass, hg_thermosynth_pass, cd_region_pass, sr_region_pass, kr_region_pass,
		cb_region_pass, ph_region_pass, ar_region_pass, nw_region_pass, nc_region_pass,
		tr_region_pass, gc_region_pass, rp_region_pass, gs_region_pass, ns_region_pass,
		db_region_pass, sc_region_pass, no_region_pass, cut_region_pass, wr_region_pass,
		na_region_pass, ol_region_pass, lx_region_pass, bi_region_pass, gp_region_pass, av_region_pass,
		mc_region_pass, sh_region_pass, dd_region_pass, eh_region_pass, sp_region_pass, dp_region_pass,
	]:
		if p_node == null:
			continue
		var ab: Variant = p_node.get("_active_biome")
		var ast: Variant = p_node.get("_active_station")
		if ab is String and (ab as String) != "" and (ab as String) != current_biome_id:
			continue
		if ast is String and (ast as String) == "":
			continue
		var st_v: Variant = p_node.get("last_stats")
		if not (st_v is Dictionary) or (st_v as Dictionary).is_empty():
			st_v = p_node.get("_stats")
		if not (st_v is Dictionary) or (st_v as Dictionary).is_empty():
			continue
		var st := st_v as Dictionary
		if st.has("biome") and str(st["biome"]) != current_biome_id:
			continue
		var stg_v: Variant = st.get("stages", st.get("stage_counts", st.get("flora_stages", null)))
		var stg_sum := 0
		if stg_v is Dictionary:
			var stg := stg_v as Dictionary
			var ds := int(stg.get("seedling", stg.get("0", 0)))
			var dsp := int(stg.get("sapling", stg.get("1", 0)))
			var dj := int(stg.get("juvenile", stg.get("2", 0)))
			var dm := int(stg.get("mature", stg.get("3", 0)))
			var dv := int(stg.get("veteran", stg.get("4", 0)))
			s += ds; sp += dsp; j += dj; m += dm; v += dv
			stg_sum = ds + dsp + dj + dm + dv
		elif stg_v is Array and (stg_v as Array).size() >= 5:
			var sa := stg_v as Array
			var ds2 := int(sa[0]); var dsp2 := int(sa[1]); var dj2 := int(sa[2]); var dm2 := int(sa[3]); var dv2 := int(sa[4])
			s += ds2; sp += dsp2; j += dj2; m += dm2; v += dv2
			stg_sum = ds2 + dsp2 + dj2 + dm2 + dv2
		var pt := int(st.get("trees_placed", st.get("oriental_trees", st.get("opal_trees", st.get("hearth_trees", st.get("alien_trees", st.get("rim_trees", st.get("steppe_trees", 0))))))))
		if pt <= 0 and stg_sum > 0:
			pt = stg_sum
		elif pt <= 0:
			var tf := int(st.get("total_flora", st.get("flora_total", st.get("total_flora_instances", st.get("alien_flora", 0)))))
			if tf > 0:
				pt = int(round(float(tf) * 0.42))
				tot_u += tf - pt
		tot_t += pt
		far_n += int(st.get("far_trees_placed", st.get("far_hypertrees", st.get("far_flora_total", 0))))
		tot_u += int(st.get("understory_placed", st.get("oriental_clusters", st.get("opal_clusters", st.get("hearth_clusters", st.get("alien_clusters", st.get("rim_clusters", st.get("clusters", st.get("steppe_clusters", 0)))))))))
		tot_l += int(st.get("landforms_built", st.get("landforms_placed", 0))) + int(st.get("near_landforms", 0)) + int(st.get("mid_landforms", 0)) + int(st.get("far_landforms", 0))

	if tot_t > 0 and (s + sp + j + m + v) == 0:
		s = int(round(float(tot_t) * 0.14))
		sp = int(round(float(tot_t) * 0.18))
		j = int(round(float(tot_t) * 0.22))
		m = int(round(float(tot_t) * 0.28))
		v = maxi(0, tot_t - (s + sp + j + m))
	elif (s + sp + j + m + v) > tot_t:
		tot_t = s + sp + j + m + v
	var yr := (float(s + sp + j) / float(tot_t)) if tot_t > 0 else 0.0
	return {
		"cohorts": {"total": tot_t, "seedling": s, "sapling": sp, "juvenile": j, "mature": m, "veteran": v, "far": far_n, "young_ratio": yr},
		"understory": tot_u,
		"landforms": tot_l,
	}


func _station_cohort_summary() -> String:
	var eco := _combined_ecology_counts()
	var cc: Dictionary = eco["cohorts"]
	var gc: Dictionary = grass_pass.get("last_counts")
	return "Biome: %s (%s) · Station: %s\nStand: %s (guild: %s, young %.0f%%) · Trees: S:%d Sp:%d J:%d M:%d V:%d (+%d far) · Understory: %d · Grass: %d · Landforms: %d" % [
		str(current_biome_rec.get("name", "")), str(current_biome_rec.get("source", "")),
		str(current_station_rec.get("name", "")),
		str(current_station_rec.get("stand_mode", "")), str(current_station_rec.get("tree_guild", "")),
		float(cc.get("young_ratio", 0.0)) * 100.0,
		int(cc.get("seedling", 0)), int(cc.get("sapling", 0)), int(cc.get("juvenile", 0)),
		int(cc.get("mature", 0)), int(cc.get("veteran", 0)), int(cc.get("far", 0)),
		int(eco["understory"]),
		int(gc.get("near", 0)) + int(gc.get("mid", 0)),
		int(eco["landforms"]),
	]


func _inspect_biome_at(screen_pos: Vector2, lock_it := false) -> Dictionary:
	if host_ui == null or cam == null:
		return {}
	var roots: Array = []
	if world_root != null:
		roots.append(world_root)
	if understory_pass != null:
		roots.append(understory_pass)
	if landform_pass != null:
		roots.append(landform_pass)
	for extra_pass: Node3D in [xa_station_pass, ov_station_pass, gh_station_pass, rf_station_pass, rr_station_pass, mvg_region_pass, gv_station_pass, lb_station_pass, ct_station_pass, tw_station_pass, bc_region_pass, oh_region_pass, tb_region_pass, ae_region_pass, rs_region_pass, hl_region_pass, hg_thermosynth_pass, cd_region_pass, sr_region_pass, rh_volcanic_pass, vl_lava_pass, kr_region_pass, cb_region_pass, ph_region_pass, ar_region_pass, nw_region_pass, nc_region_pass, tr_region_pass, gc_region_pass, rp_region_pass, gs_region_pass, ns_region_pass, db_region_pass, sc_region_pass, no_region_pass, cut_region_pass, wr_region_pass, na_region_pass, ol_region_pass, lx_region_pass, bi_region_pass, gp_region_pass, av_region_pass, mc_region_pass, sh_region_pass, dd_region_pass, eh_region_pass, sp_region_pass, dp_region_pass, ar_overlay_pass, db_overlay_pass, sc_overlay_pass]:
		if extra_pass != null and extra_pass.visible:
			roots.append(extra_pass)
	var ctx := {
		"exclude_rids": [walker.get_rid()] if walker != null else [],
		"biome_id": current_biome_id,
		"height_fn": func(x: float, z: float) -> float: return float(sampler.call("terrain_h", x, z)) if sampler != null else 0.0,
		"ground_label": "%s — %s" % [str(current_biome_rec.get("name", current_biome_id)), str(current_station_rec.get("name", current_station_id))],
		"ground_tags": "role:ground · biome:%s · stand:%s" % [current_biome_id, str(current_station_rec.get("stand_mode", ""))],
		"max_dist": 3500.0,
	}
	var res := KratorObjectInspector.pick(get_viewport(), cam, screen_pos, roots, ctx)
	if lock_it:
		set_meta("_bt_inspect_pinned", bool(res.get("hit", false)))
	var pinned := bool(get_meta("_bt_inspect_pinned", false))
	if host_ui.active_tool == "inspect":
		var full_body := str(res.get("body", "")) + "\n—\n" + _station_cohort_summary()
		var ttl := str(res.get("title", "BIOME & OBJECT INSPECTOR")) + (" [PINNED — Esc to unlock]" if pinned else "")
		host_ui.set_detail_text(ttl, full_body, false)
	if bool(res.get("hit", false)) and (host_ui.active_tool == "inspect" or Input.is_key_pressed(KEY_ALT)):
		host_ui.set_tooltip(str(res.get("tooltip", "")), screen_pos)
	else:
		host_ui.hide_tooltip()
	return res


func _refresh_detail_panel() -> void:
	if host_ui == null:
		return
	if host_ui.active_tool == "inspect":
		if get_viewport() != null and cam != null:
			_inspect_biome_at(get_viewport().get_mouse_position(), false)
		else:
			host_ui.set_detail_text("BIOME & ECOLOGICAL COHORT INSPECTOR", _station_cohort_summary(), false)
	elif host_ui.active_tool == "poly":
		var dist := 0.0
		for i: int in range(1, poly_pts.size()):
			dist += poly_pts[i - 1].distance_to(poly_pts[i])
		host_ui.set_detail_text("POLYGON & DISTANCE MEASURE", "%d vertices · path length %.1f m" % [poly_pts.size(), dist], true)


func _copy_view_json() -> void:
	var p := cam.global_position
	var t := p - cam.global_transform.basis.z * 48.0
	var j := JSON.stringify({
		"biome": current_biome_id,
		"station": current_station_id,
		"pos": [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)],
		"target": [snappedf(t.x, 0.1), snappedf(t.y, 0.1), snappedf(t.z, 0.1)],
	})
	DisplayServer.clipboard_set(j)
	host_ui.flash_copied("Copied!")


func _copy_xz_json() -> void:
	var p := pin_pos if has_pin else cam.global_position
	DisplayServer.clipboard_set("[%.1f, %.1f]" % [p.x, p.z])
	host_ui.flash_copied("Copied XZ!")


func _ray_ground(screen_pos: Vector2) -> Variant:
	if cam == null or sampler == null:
		return null
	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var t := 2.0
	for _s: int in 140:
		var p := ro + rd * t
		var gh: float = float(sampler.call("terrain_h", p.x, p.z))
		if p.y <= gh:
			return Vector3(p.x, gh, p.z)
		t += maxf(1.5, (p.y - gh) * 0.45)
		if t > 3500.0:
			break
	return null


func _unhandled_input(ev: InputEvent) -> void:
	if weather_ctl != null and bool(weather_ctl.call("handle_input", ev)):
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var kc := (ev as InputEventKey).keycode
		if kc == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif kc == KEY_B:
			toggle_nav_drawer()
		elif kc == KEY_ESCAPE:
			if not nav_drawer.is_empty() and (nav_drawer["panel"] as Control).visible:
				toggle_nav_drawer(false)
			elif bool(get_meta("_bt_inspect_pinned", false)):
				set_meta("_bt_inspect_pinned", false)
			elif host_ui != null and host_ui.active_tool != "":
				host_ui.set_active_tool("")
		elif kc == KEY_H or kc == KEY_F1:
			if host_ui != null:
				host_ui.set_chrome_visible(not host_ui.chrome_visible)
		elif kc == KEY_F:
			_set_walk_mode(not walk_mode)
		elif kc == KEY_V and walk_mode:
			_set_first_person(not first_person)
		elif kc == KEY_G:
			_drop_to_ground()
		elif kc == KEY_M and host_ui != null:
			host_ui.toggle_minimap()
		elif kc == KEY_I and host_ui != null:
			host_ui.set_active_tool("" if host_ui.active_tool == "inspect" else "inspect")
			_refresh_detail_panel()
		elif kc == KEY_C and host_ui != null:
			host_ui.set_active_tool("" if host_ui.active_tool == "pin" else "pin")
		elif kc == KEY_P and host_ui != null:
			host_ui.set_active_tool("" if host_ui.active_tool == "poly" else "poly")
			_refresh_detail_panel()
		elif kc == KEY_BRACKETLEFT and sky != null:
			sky.hour = fposmod(sky.hour - 0.5, 24.0); sky._update()
		elif kc == KEY_BRACKETRIGHT and sky != null:
			sky.hour = fposmod(sky.hour + 0.5, 24.0); sky._update()

	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_pos = mb.position
				if mb.double_click and mb.button_index == MOUSE_BUTTON_LEFT:
					var hit_dc: Variant = _ray_ground(mb.position)
					if hit_dc is Vector3:
						pin_pos = hit_dc
						has_pin = true
						pin_node.global_position = pin_pos
						pin_node.visible = true
						if mb.shift_pressed:
							_on_pin_action("walk")
				else:
					_dragging_look = true
			else:
				if _dragging_look and mb.position.distance_to(_press_pos) < 4.0 and mb.button_index == MOUSE_BUTTON_LEFT and host_ui != null:
					if host_ui.active_tool == "pin":
						var hp: Variant = _ray_ground(mb.position)
						if hp is Vector3:
							pin_pos = hp; has_pin = true; pin_node.global_position = pin_pos; pin_node.visible = true
					elif host_ui.active_tool == "poly":
						var hpoly: Variant = _ray_ground(mb.position)
						if hpoly is Vector3:
							poly_pts.append(hpoly); _rebuild_poly_markers(); _refresh_detail_panel()
					elif host_ui.active_tool == "inspect":
						_inspect_biome_at(mb.position, true)
				_dragging_look = false
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging_pan = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if walk_mode and not first_person:
				tp_dist = clampf(tp_dist - 0.6, 2.0, 18.0)
			else:
				cam.global_position -= cam.global_transform.basis.z * (4.5 * speed_mult)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if walk_mode and not first_person:
				tp_dist = clampf(tp_dist + 0.6, 2.0, 18.0)
			else:
				cam.global_position += cam.global_transform.basis.z * (4.5 * speed_mult)

	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _dragging_look:
			yaw -= mm.relative.x * 0.0032
			pitch = clampf(pitch - mm.relative.y * 0.0032, -1.42, 1.42)
		elif _dragging_pan and not walk_mode:
			cam.global_position += (-cam.global_transform.basis.x * mm.relative.x + cam.global_transform.basis.y * mm.relative.y) * (0.08 * speed_mult)


func _physics_process(dt: float) -> void:
	if cam == null or sampler == null:
		return
	var move_in := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move_in.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move_in.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move_in.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move_in.x += 1.0
	if move_in.length_squared() > 1.0:
		move_in = move_in.normalized()

	var sprint := 2.2 if Input.is_key_pressed(KEY_SHIFT) else 1.0
	if hazard_world != null and not walk_mode:
		hazard_world.hazards.step(dt)          # (their looks run while the camera flies; the walker's exposure only on foot)
	if walk_mode:
		var yaw_b := Basis(Vector3.UP, yaw)
		var wish := (yaw_b.x * move_in.x + yaw_b.z * move_in.y) * (6.2 * speed_mult * sprint)
		var pull_y := 0.0
		if hazard_world != null:
			var hzd := hazard_world.step(dt, walker.global_position)
			var hpull := hzd["pull"] as Vector3
			wish = wish * float(hzd["speed"]) + Vector3(hpull.x, 0.0, hpull.z)
			pull_y = hpull.y
		var is_uw := DpRegionLookScript.is_underwater_station(current_biome_id, current_station_id)
		var in_bell := (dp_region_pass != null and is_uw and bool(dp_region_pass.call("is_point_in_air_pocket", walker.global_position + Vector3(0.0, 1.3, 0.0))))
		if is_uw and not in_bell:
			# Neutral-buoyancy 3D swimming / submersible control (`Space`/`E` ascend, `Q`/`Ctrl` descend + limnic downdraft pull!)
			var v_cmd := 0.0
			if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_E):
				v_cmd += 5.4 * speed_mult * sprint
			if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_CTRL):
				v_cmd -= 5.4 * speed_mult * sprint
			v_cmd += (-move_in.y) * sin(pitch) * (4.2 * speed_mult * sprint) + pull_y
			_vel_y = lerpf(_vel_y, v_cmd, clampf(6.5 * dt, 0.0, 1.0))
		else:
			if walker.is_on_floor():
				_vel_y = 6.2 if Input.is_key_pressed(KEY_SPACE) else -0.4
			else:
				_vel_y = maxf(_vel_y - 18.0 * dt, -36.0)
		walker.velocity = Vector3(wish.x, _vel_y, wish.z)
		walker.move_and_slide()
		var floor_y: float = float(sampler.call("terrain_h", walker.global_position.x, walker.global_position.z))
		if walker.global_position.y < floor_y - 0.2:
			walker.global_position.y = floor_y + 0.04
			_vel_y = 0.0
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, true, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, sprint > 1.5)
		_sync_walk_camera()
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, yaw, false)
		cam.rotation = Vector3(pitch, yaw, 0.0)
		var fly_v := (cam.global_transform.basis.x * move_in.x + cam.global_transform.basis.z * move_in.y)
		if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE): fly_v.y += 1.0
		if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_CTRL): fly_v.y -= 1.0
		if fly_v.length_squared() > 0.0:
			cam.global_position += fly_v * (26.0 * speed_mult * sprint * dt)


func _apply_batch_job(job: Dictionary) -> void:
	var bid := str(job.get("biome", "xanadu"))
	var sid := str(job.get("station", ""))
	if job.has("force_eclipse"):
		set_meta("bt_force_eclipse", float(job["force_eclipse"]))
	elif has_meta("bt_force_eclipse"):
		remove_meta("bt_force_eclipse")
	if hg_thermosynth_pass != null:
		hg_thermosynth_pass.set("force_eclipse", float(job["force_eclipse"]) if job.has("force_eclipse") else -1.0)
		hg_thermosynth_pass.set("force_flinch", float(job["force_flinch"]) if job.has("force_flinch") else -1.0)
		hg_thermosynth_pass.set("force_breath", float(job["force_breath"]) if job.has("force_breath") else -1.0)
	if sky != null:
		if job.has("day"):
			sky.day = float(job["day"])
		if job.has("hour"):
			sky.hour = fposmod(float(job["hour"]), 24.0)
		if job.has("day") or job.has("hour"):
			sky._update()
	var reloaded := false
	if bid != current_biome_id or (sid != "" and sid != current_station_id) or world_root == null:
		load_station(bid, sid)
		reloaded = true
	if sky != null:
		if job.has("day"):
			sky.day = float(job["day"])
		if job.has("hour"):
			sky.hour = fposmod(float(job["hour"]), 24.0)
		if job.has("day") or job.has("hour"):
			sky._update()
	if hg_thermosynth_pass != null:
		hg_thermosynth_pass.call("sync_now")
	if rh_volcanic_pass != null:
		if job.has("reagent_mode"):
			rh_volcanic_pass.call("set_reagent_mode", str(job["reagent_mode"]))
		else:
			rh_volcanic_pass.call("sync_now")
	if vl_lava_pass != null:
		vl_lava_pass.call("sync_now")
	if cb_region_pass != null and CbRegionLookScript.handles_biome(current_biome_id):
		cb_region_pass.call(
			"set_weather_override",
			float(job.get("day", 12.0)),
			float(job["summer"]) if job.has("summer") else NAN,
			float(job.get("cloud", 0.0)),
			float(job.get("wind", 7.0)),
			float(job["force_breath"]) if job.has("force_breath") else NAN
		)
		var cb_hr: float = float(sky.get("hour")) if (sky != null and sky.get("hour") != null) else float(job.get("hour", 11.6))
		var cb_env: Environment = sky.get("env") as Environment if (sky != null and sky.get("env") is Environment) else null
		cb_region_pass.call("sync_clock_and_breath", cb_hr, cb_env)
	if ph_region_pass != null and PhRegionLookScript.handles_biome(current_biome_id):
		ph_region_pass.call("set_season_stage", str(job.get("season_stage", "bloom")))
		ph_region_pass.call("set_flood_surge", float(job.get("flood_surge", 0.0)))
	if nw_region_pass != null and NwRegionLookScript.handles_biome(current_biome_id):
		nw_region_pass.call("_sync_clock")
	if nc_region_pass != null and NcRegionLookScript.handles_biome(current_biome_id):
		nc_region_pass.call("_sync_clock")
	if tr_region_pass != null and TrRegionLookScript.handles_biome(current_biome_id):
		tr_region_pass.call("set_flood_surge", float(job.get("flood_surge", 0.0)))
		tr_region_pass.call("_sync_clock")
	if gc_region_pass != null and GcRegionLookScript.handles_biome(current_biome_id):
		gc_region_pass.call("_sync_clock")
	if rp_region_pass != null and RpRegionLookScript.handles_biome(current_biome_id):
		rp_region_pass.call("_sync_clock")
	if gs_region_pass != null and GsRegionLookScript.handles_biome(current_biome_id):
		gs_region_pass.call("_sync_clock")
	if ns_region_pass != null and NsRegionLookScript.handles_biome(current_biome_id):
		ns_region_pass.call("_sync_clock")
	if db_region_pass != null and DbRegionLookScript.handles_biome(current_biome_id):
		db_region_pass.call("_sync_clock")
	if sc_region_pass != null and ScRegionLookScript.handles_biome(current_biome_id):
		sc_region_pass.call("_sync_clock")
	if no_region_pass != null and NoRegionLookScript.handles_biome(current_biome_id):
		if job.has("season"):
			no_region_pass.call("set_season", str(job["season"]))
		no_region_pass.call("_sync_clock")
	if cut_region_pass != null and CutRegionLookScript.handles_biome(current_biome_id):
		cut_region_pass.call("_sync_clock")
	if wr_region_pass != null and WrRegionLookScript.handles_biome(current_biome_id):
		if job.has("season"):
			wr_region_pass.call("set_season", str(job["season"]))
		if job.has("drawdown"):
			wr_region_pass.call("set_tsunami_drawdown", float(job["drawdown"]))
		else:
			wr_region_pass.call("set_tsunami_drawdown", 0.0)
		if job.has("veil_mode"):
			wr_region_pass.call("set_veil_mode", str(job["veil_mode"]))
		wr_region_pass.call("_sync_clock")
	if na_region_pass != null and NaRegionLookScript.handles_biome(current_biome_id):
		if job.has("cove_tide_m"):
			na_region_pass.call("set_cove_tide_m", float(job["cove_tide_m"]))
		if job.has("tsunami_phase"):
			na_region_pass.call("set_tsunami_phase", str(job["tsunami_phase"]))
		if job.has("drown_surge_state"):
			na_region_pass.call("set_drown_surge_state", str(job["drown_surge_state"]))
		if job.has("dusk_mode"):
			na_region_pass.call("set_arcflow_dusk_mode", bool(job["dusk_mode"]))
		na_region_pass.call("_sync_clock")
	if ol_region_pass != null and OlRegionLookScript.handles_biome(current_biome_id):
		ol_region_pass.call("_sync_clock")
	if lx_region_pass != null and LxRegionLookScript.handles_biome(current_biome_id):
		lx_region_pass.call("set_clock_hour", float(sky.hour) if sky != null else float(job.get("hour", 9.2)))
	if bi_region_pass != null and BiRegionLookScript.handles_biome(current_biome_id):
		bi_region_pass.call("set_batter_mode", str(job.get("batter_mode", "calm")))
	if mc_region_pass != null and McRegionLookScript.handles_biome(current_biome_id):
		mc_region_pass.call("set_mist_mode", str(job.get("mist_mode", "day")))
	if sh_region_pass != null and ShRegionLookScript.handles_biome(current_biome_id):
		sh_region_pass.call("set_shroud_ant_mode", str(job.get("shroud_ant_mode", "peaceful")))
	if dd_region_pass != null and DdRegionLookScript.handles_biome(current_biome_id):
		dd_region_pass.call("set_surge_mode", str(job.get("surge_mode", "calm")))
	if sp_region_pass != null and SpRegionLookScript.handles_biome(current_biome_id):
		sp_region_pass.call("set_cave_glow_mode", str(job.get("cave_glow_mode", "auto")))
	if eh_region_pass != null and EhRegionLookScript.handles_biome(current_biome_id):
		eh_region_pass.call("_sync_diurnal_optics")
	if dp_region_pass != null and DpRegionLookScript.handles_biome(current_biome_id):
		if job.has("dive_mode"):
			dp_region_pass.call("set_dive_mode", str(job["dive_mode"]))
		dp_region_pass.call("set_clock_hour", float(sky.hour) if sky != null else float(job.get("hour", 13.4)))
		dp_region_pass.call("sync_underwater_environment", sky.env if sky != null else null, sky.sun if sky != null else null, underwater_fx, float(sky.hour) if sky != null else 13.4)
	if ar_overlay_pass != null and job.has("ar_overlay"):
		ar_overlay_pass.set("force_overlay", bool(job["ar_overlay"]))
		if bool(job["ar_overlay"]) and current_biome_id != "arachnoids":
			ar_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			ar_overlay_pass.call("clear_pass")
	if db_overlay_pass != null and job.has("db_overlay"):
		db_overlay_pass.set("force_overlay", bool(job["db_overlay"]))
		if bool(job["db_overlay"]) and current_biome_id != "dambasins":
			db_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			db_overlay_pass.call("clear_pass")
	if sc_overlay_pass != null and job.has("sc_overlay"):
		sc_overlay_pass.set("force_overlay", bool(job["sc_overlay"]))
		if bool(job["sc_overlay"]) and current_biome_id != "scablands":
			sc_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
		else:
			sc_overlay_pass.call("clear_pass")
	if job.get("pos") is Array and (job["pos"] as Array).size() >= 3:
		var pa: Array = job["pos"]
		var eye_j := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		if job.get("target") is Array and (job["target"] as Array).size() >= 3:
			var ta: Array = job["target"]
			_pose_camera_and_walker(eye_j, Vector3(float(ta[0]), float(ta[1]), float(ta[2])), false)
		elif job.has("heading_deg") or job.has("pitch_deg"):
			walk_mode = false
			if avatar_rig != null:
				avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, yaw, false)
			else:
				walker_mesh.visible = false
			yaw = -deg_to_rad(float(job.get("heading_deg", 0.0)))
			pitch = clampf(deg_to_rad(float(job.get("pitch_deg", -10.0))), -1.42, 1.42)
			cam.global_position = eye_j
			cam.rotation = Vector3(pitch, yaw, 0.0)
			if sampler != null:
				var gh_j: float = float(sampler.call("terrain_h", eye_j.x, eye_j.z))
				walker.global_position = Vector3(eye_j.x, gh_j + 0.05, eye_j.z)
		grass_pass.call("rebuild_now", cam.global_position)
		understory_pass.call("rebuild_understory_now", cam.global_position)
	elif job.has("poi"):
		var poi_q := str(job["poi"]).to_lower()
		for p_v: Variant in _station_pois:
			if p_v is Dictionary:
				var pd := p_v as Dictionary
				if str(pd.get("label", "")).to_lower().contains(poi_q) and pd.get("eye") is Vector3 and pd.get("target") is Vector3:
					_pose_camera_and_walker(pd["eye"] as Vector3, pd["target"] as Vector3, false)
					grass_pass.call("rebuild_now", cam.global_position)
					understory_pass.call("rebuild_understory_now", cam.global_position)
					break
	elif not reloaded:
		load_station(bid, sid)
		if job.has("day") and sky != null:
			sky.day = float(job["day"])
		if job.has("hour") and sky != null:
			sky.hour = fposmod(float(job["hour"]), 24.0)
		if (job.has("day") or job.has("hour")) and sky != null:
			sky._update()
		if cb_region_pass != null and CbRegionLookScript.handles_biome(current_biome_id):
			cb_region_pass.call(
				"set_weather_override",
				float(job.get("day", 12.0)),
				float(job["summer"]) if job.has("summer") else NAN,
				float(job.get("cloud", 0.0)),
				float(job.get("wind", 7.0)),
				float(job["force_breath"]) if job.has("force_breath") else NAN
			)
			var cb_hr2: float = float(sky.get("hour")) if (sky != null and sky.get("hour") != null) else float(job.get("hour", 11.6))
			var cb_env2: Environment = sky.get("env") as Environment if (sky != null and sky.get("env") is Environment) else null
			cb_region_pass.call("sync_clock_and_breath", cb_hr2, cb_env2)
		if ph_region_pass != null and PhRegionLookScript.handles_biome(current_biome_id):
			ph_region_pass.call("set_season_stage", str(job.get("season_stage", "bloom")))
			ph_region_pass.call("set_flood_surge", float(job.get("flood_surge", 0.0)))
		if nw_region_pass != null and NwRegionLookScript.handles_biome(current_biome_id):
			nw_region_pass.call("_sync_clock")
		if nc_region_pass != null and NcRegionLookScript.handles_biome(current_biome_id):
			nc_region_pass.call("_sync_clock")
		if tr_region_pass != null and TrRegionLookScript.handles_biome(current_biome_id):
			tr_region_pass.call("set_flood_surge", float(job.get("flood_surge", 0.0)))
			tr_region_pass.call("_sync_clock")
		if gc_region_pass != null and GcRegionLookScript.handles_biome(current_biome_id):
			gc_region_pass.call("_sync_clock")
		if rp_region_pass != null and RpRegionLookScript.handles_biome(current_biome_id):
			rp_region_pass.call("_sync_clock")
		if gs_region_pass != null and GsRegionLookScript.handles_biome(current_biome_id):
			gs_region_pass.call("_sync_clock")
		if ns_region_pass != null and NsRegionLookScript.handles_biome(current_biome_id):
			ns_region_pass.call("_sync_clock")
		if db_region_pass != null and DbRegionLookScript.handles_biome(current_biome_id):
			db_region_pass.call("_sync_clock")
		if sc_region_pass != null and ScRegionLookScript.handles_biome(current_biome_id):
			sc_region_pass.call("_sync_clock")
		if wr_region_pass != null and WrRegionLookScript.handles_biome(current_biome_id):
			if job.has("season"):
				wr_region_pass.call("set_season", str(job["season"]))
			if job.has("drawdown"):
				wr_region_pass.call("set_tsunami_drawdown", float(job["drawdown"]))
			else:
				wr_region_pass.call("set_tsunami_drawdown", 0.0)
			if job.has("veil_mode"):
				wr_region_pass.call("set_veil_mode", str(job["veil_mode"]))
			wr_region_pass.call("_sync_clock")
		if na_region_pass != null and NaRegionLookScript.handles_biome(current_biome_id):
			if job.has("cove_tide_m"):
				na_region_pass.call("set_cove_tide_m", float(job["cove_tide_m"]))
			if job.has("tsunami_phase"):
				na_region_pass.call("set_tsunami_phase", str(job["tsunami_phase"]))
			if job.has("drown_surge_state"):
				na_region_pass.call("set_drown_surge_state", str(job["drown_surge_state"]))
			if job.has("dusk_mode"):
				na_region_pass.call("set_arcflow_dusk_mode", bool(job["dusk_mode"]))
			na_region_pass.call("_sync_clock")
		if ol_region_pass != null and OlRegionLookScript.handles_biome(current_biome_id):
			ol_region_pass.call("_sync_clock")
		if lx_region_pass != null and LxRegionLookScript.handles_biome(current_biome_id):
			lx_region_pass.call("set_clock_hour", float(sky.hour) if sky != null else float(job.get("hour", 9.2)))
		if bi_region_pass != null and BiRegionLookScript.handles_biome(current_biome_id):
			bi_region_pass.call("set_batter_mode", str(job.get("batter_mode", "calm")))
		if mc_region_pass != null and McRegionLookScript.handles_biome(current_biome_id):
			mc_region_pass.call("set_mist_mode", str(job.get("mist_mode", "day")))
		if sh_region_pass != null and ShRegionLookScript.handles_biome(current_biome_id):
			sh_region_pass.call("set_shroud_ant_mode", str(job.get("shroud_ant_mode", "peaceful")))
		if dd_region_pass != null and DdRegionLookScript.handles_biome(current_biome_id):
			dd_region_pass.call("set_surge_mode", str(job.get("surge_mode", "calm")))
		if sp_region_pass != null and SpRegionLookScript.handles_biome(current_biome_id):
			sp_region_pass.call("set_cave_glow_mode", str(job.get("cave_glow_mode", "auto")))
		if eh_region_pass != null and EhRegionLookScript.handles_biome(current_biome_id):
			eh_region_pass.call("_sync_diurnal_optics")
		if dp_region_pass != null and DpRegionLookScript.handles_biome(current_biome_id):
			if job.has("dive_mode"):
				dp_region_pass.call("set_dive_mode", str(job["dive_mode"]))
			dp_region_pass.call("set_clock_hour", float(sky.hour) if sky != null else float(job.get("hour", 13.4)))
			dp_region_pass.call("sync_underwater_environment", sky.env if sky != null else null, sky.sun if sky != null else null, underwater_fx, float(sky.hour) if sky != null else 13.4)
		if db_overlay_pass != null and job.has("db_overlay"):
			db_overlay_pass.set("force_overlay", bool(job["db_overlay"]))
			if bool(job["db_overlay"]) and current_biome_id != "dambasins":
				db_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			else:
				db_overlay_pass.call("clear_pass")
		if sc_overlay_pass != null and job.has("sc_overlay"):
			sc_overlay_pass.set("force_overlay", bool(job["sc_overlay"]))
			if bool(job["sc_overlay"]) and current_biome_id != "scablands":
				sc_overlay_pass.call("apply_station", current_biome_id, current_station_id, world_root, sampler, cam, hazard_world)
			else:
				sc_overlay_pass.call("clear_pass")
	if hg_thermosynth_pass != null and HgThermosynthScript.handles_station(current_biome_id, current_station_id):
		hg_thermosynth_pass.call("sync_now")
	if nw_region_pass != null and NwRegionLookScript.handles_biome(current_biome_id):
		nw_region_pass.call("_sync_clock")
	if host_ui != null:
		var hide_u := bool(job.get("hide_ui", false))
		host_ui.set_chrome_visible(not hide_u)
		host_ui.visible = not hide_u
		if job.has("tool"):
			host_ui.set_active_tool(str(job["tool"]))
			_refresh_detail_panel()
	toggle_nav_drawer(bool(job.get("open_nav", false)))
	if weather_ctl != null:
		# a job's weather (off unless it names one: the batches written before the toggle shoot what they shot)
		weather_ctl.call("set_mode", str(job.get("weather", "off")))
	_shot_path = str(job.get("out", ""))
	_shot_frames = -int(job.get("extra_wait", 6))


func _process(dt: float) -> void:
	_atm_clock += dt
	RenderingServer.global_shader_parameter_set("atm_time", _atm_clock)
	if sky != null:
		var hr_now: float = float(sky.hour)
		var nk_now := maxf(smoothstep(17.2, 20.2, hr_now), 1.0 - smoothstep(4.6, 7.4, hr_now))
		if world_root != null:
			var imp_atm := world_root.get_node_or_null("Atmos")
			if imp_atm != null and imp_atm.get("hour") != null:
				imp_atm.set("hour", hr_now)
		RenderingServer.global_shader_parameter_set("atm_hour", hr_now)
		RenderingServer.global_shader_parameter_set("atm_night", nk_now)
		RenderingServer.global_shader_parameter_set("atm_light", lerpf(1.0, 0.02, nk_now))
	if micro_fauna_pass != null and sky != null and sky.sun != null:
		var sun_alt_bt: float = asin(clampf(sky.sun.global_transform.basis.z.y, -1.0, 1.0))
		micro_fauna_pass.call("update_time_of_day", sun_alt_bt, 0.0, 0.0)

	# Sync `deeps` 3D water-column optics, chemocline, headlamp & HUD, or generic sub-surface `KratorUnderwaterFx` on surface biomes!
	if dp_region_pass != null and DpRegionLookScript.handles_biome(current_biome_id) and OS.get_environment("KRATOR_DP_PASS") != "0":
		var cur_hr := float(sky.hour) if sky != null else 13.4
		dp_region_pass.call("sync_underwater_environment", sky.env if sky != null else null, sky.sun if sky != null else null, underwater_fx, cur_hr)
		if dive_bar != null:
			dive_bar.visible = true
			var active_dm := str(dp_region_pass.get("dive_mode"))
			for dk: String in dive_btns:
				var dbtn := dive_btns[dk] as Button
				if dbtn != null and dbtn.button_pressed != (dk == active_dm):
					dbtn.set_pressed_no_signal(dk == active_dm)
			var tel: Dictionary = dp_region_pass.get("current_column_telemetry")
			var hzs: Array = dp_region_pass.get("active_ambient_hazards")
			if dive_telemetry_lbl != null and not tel.is_empty():
				var hz_txt := "SAFE"
				if not hzs.is_empty():
					var names: Array[String] = []
					for hv: Variant in hzs:
						if hv is Dictionary and float((hv as Dictionary).get("dose", 0.0)) > 0.01:
							names.append(str((hv as Dictionary).get("kind", "")).to_upper())
					if not names.is_empty():
						hz_txt = "HAZARD: " + " + ".join(names)
				var ap_txt := " [AIR BELL]" if bool(tel.get("in_air_pocket", false)) else ""
				dive_telemetry_lbl.text = "  Depth: %.1f m (Zone %d) | P: %.1f atm | O2: %.1f / H2S: %.1f mg/L | pH %.1f | %.1f°C%s | %s" % [
					float(tel.get("depth_m", 0.0)), int(tel.get("zone_tier", 1)), float(tel.get("p_atm", 1.0)),
					float(tel.get("o2_mg_l", 0.0)), float(tel.get("h2s_mg_l", 0.0)), float(tel.get("ph", 8.0)),
					float(tel.get("temp_c", 20.0)), ap_txt, hz_txt
				]
	else:
		if dive_bar != null:
			dive_bar.visible = false
		if underwater_fx != null and cam != null and sampler != null:
			var wy_s := float(sampler.call("water_h", cam.global_position.x, cam.global_position.z))
			# on the FFT sea (the licensed add-on, krator/water_fx/ksea_fft.gd) its waves at the camera; else the flat level
			wy_s = KSeaFFT.wave_y(get_tree(), cam.global_position.x, cam.global_position.z, wy_s)
			var hr_s := float(sky.hour) if sky != null else 13.4
			var day_s := smoothstep(5.4, 7.6, hr_s) * (1.0 - smoothstep(17.0, 19.4, hr_s))
			underwater_fx.update_state(cam.global_position.y, wy_s, _atm_clock, day_s)

	if host_ui != null and cam != null and sampler != null:
		var btitle := "%s — %s" % [str(current_biome_rec.get("name", current_biome_id)), str(current_station_rec.get("name", current_station_id))]
		host_ui.sync_standalone_state(btitle, sky.hour if sky != null else 15.0, clock_rate, sdfgi_on, has_pin)
		host_ui.btn_walk.visible = true
		host_ui.btn_fp.visible = true
		host_ui.btn_walk_pin.visible = true
		host_ui._syncing = true
		host_ui.btn_walk.button_pressed = walk_mode
		host_ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
		host_ui.btn_fp.disabled = not walk_mode
		host_ui.btn_fp.button_pressed = first_person
		host_ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
		host_ui.btn_walk_pin.disabled = not has_pin
		host_ui._syncing = false

		var gy: float = float(sampler.call("terrain_h", cam.global_position.x, cam.global_position.z))
		var pin_v: Variant = pin_pos if has_pin else null
		var cc: Dictionary = _combined_ecology_counts()["cohorts"]
		var extra := "Biome:  %s (%s) | Trees: %d (young %.0f%%)" % [
			current_biome_id, str(current_station_rec.get("stand_mode", "")),
			int(cc.get("total", 0)), float(cc.get("young_ratio", 0.0)) * 100.0
		]
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, gy, pin_v, extra)

		if host_ui.minimap != null:
			var f := -cam.global_transform.basis.z
			host_ui.minimap.set_viewer(Vector2(cam.global_position.x, cam.global_position.z), Vector2(f.x, f.z))
			host_ui.minimap.set_pin(has_pin, Vector2(pin_pos.x, pin_pos.z))

		if host_ui.chrome_visible and ((host_ui.active_tool == "inspect" and not bool(get_meta("_bt_inspect_pinned", false))) or Input.is_key_pressed(KEY_ALT)):
			var q_pos := (get_viewport().get_visible_rect().size * 0.5) if _shot_path != "" else get_viewport().get_mouse_position()
			_inspect_biome_at(q_pos, false)
		else:
			host_ui.hide_tooltip()

	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 8:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_SHOT " + abs_p)
			_shot_path = ""
			if _batch_idx >= 0 and _batch_idx + 1 < _batch_jobs.size():
				_batch_idx += 1
				_apply_batch_job(_batch_jobs[_batch_idx])
			else:
				get_tree().quit(0)
