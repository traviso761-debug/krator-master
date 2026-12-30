extends Node3D
## Godot-Native Mav's Refuge (`Maabin Erepyuj`, `res://mavs_refuge.tscn`).
## Seat of the Beast Rider Confederacy & Quetzal High Council (`px = 1049, py = 841`, `-1,462.7 m` ASL, `1.921 atm`):
## - 3.2 × 3.2 km hyperjungle valley (`±1,600 m` detailed stage + `±3,400 m` far canopy rim)
## - `Béesh Baatar` stepped cataract gorge, walkable fallen Ironbark log-bridge & moving rope-ferry
## - 35 near + 140 far hypertrees (`Ironbark`, `Ghostwood`, desaturated iridescent `Prism gum`, hollow `Gate baobab`)
## - 79 canopy platforms, 82 catenary rope bridges, 4 helical spirals & 3 working multi-stop Baobab Trunk Lifts
## - Council Spire & Throne Amphitheatre, limb-pierced Crown Rain Canopy & 109 Market Stalls, Silk Loft Dye/Web Vaults
## - 8 forest-floor precincts, 4 seasonal `KCAMP` clan grounds & fenced Yuni Geomancer oil enclave (`yuni.oil.mavs`)
## - 48 roost-to-soar flyers, 14 trunk-climbing spiders, 26 ground beasts & 9 interactive `[E]` `KratorHeroStationRig`s
## - Embodied `4,000`-resident `KParams` economy (`0.00000` conservation residual), High Council politics & `F9` Game Mode.

const KBeast := preload("res://krator/kbeast.gd")
const SkyScript := preload("res://krator/sky.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KratorInteractPrompt := preload("res://krator/interact_prompt.gd")
const KratorNpcTalk := preload("res://krator/npc_talk.gd")
const MicroFaunaScript := preload("res://krator/micro_fauna.gd")
const KratorLore := preload("res://krator/lore.gd")
const KGameScript := preload("res://krator/kgame.gd")
const CoterieVillageScript := preload("res://mavs_refuge/mr_coterie_village.gd")

const LOAD_STEPS := [
	["layout", "Hydrology, hypertree boughs and the 3D navigation graph", 1.2],
	["sky", "The hyperjungle sky, gas-giant eclipse and valley clock", 1.5],
	["materials", "PBR bark, tribal liveries and carved Tł'aai plaques", 1.8],
	["terrain", "Béesh Baatar cataracts, log-bridge, rope-ferry and 175 hypertrees", 5.5],
	["canopy", "79 canopy platforms, 82 rope bridges, 3 trunk lifts and outskirts", 14.0],
	["fauna", "Rigged flyers, climbing spiders, ground beasts and 9 hero stations", 6.5],
	["sim", "4,000 Confederacy residents, workshops, convoys and vertical cargo", 8.5],
	["politics_party", "Quetzal High Council governance, word-of-mouth news and party mounts", 4.5],
	["walker_ui", "Grounded walker, weather, host toolbar and initial look", 1.5],
]

var repo_root: String = ""
var loading: bool = false
signal loaded()

# Core subsystem instances
var layout: MavsRefugeLayout = null
var mat_lib: MavsRefugeMaterials = null
var interiors: MavsRefugeInteriors = null
var terrain_trees: MavsRefugeTerrainTrees = null
var arch_builder: MavsRefugeArchBuilder = null
var coterie_village: Node3D = null
var fauna_stations: MavsRefugeFaunaStations = null
var micro_fauna: Node3D = null
var sim_layer: MavsRefugeSimLayer = null
var party_mode: MavsRefugePartyMode = null
var nomad_camp: MavsRefugeNomadCamp = null

# Scene roots
var sky: Node3D = null
var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var trees_root: Node3D = null
var flora_root: Node3D = null
var canopy_root: Node3D = null
var outskirts_root: Node3D = null
var interiors_root: Node3D = null
var fauna_root: Node3D = null
var stations_root: Node3D = null
var sim_root: Node3D = null
var party_root: Node3D = null

# Walker, Camera, Weather & UI
var walker: CharacterBody3D = null
var walker_mesh: MeshInstance3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D = null
var rain_particles: GPUParticles3D = null
var spore_particles: GPUParticles3D = null
var _spore_mat: StandardMaterial3D = null

var host_ui: KratorHostUI = null
var polity_hud: KSimPolityHud = null
var _interact_hud: CanvasLayer = null
var _npc_talk: CanvasLayer = null
var game_mode: KGameMode = null

# Runtime exploration state
var walk_mode: bool = false
var first_person: bool = true
var speed_mult: float = 1.0
var clock_rate: float = 1.0
var lighting_mode: String = "auto" # "auto", "off"
var weather_mode: String = "clear" # "clear", "rain", "mist", "storm"
var flora_visible: bool = true
var buildings_visible: bool = true
var sdfgi_on: bool = false
var godrays_on: bool = true

var yaw: float = -0.58
var pitch: float = -0.22
var tp_dist: float = 5.6
var _vel_y: float = 0.0
var _mounted_beast: Dictionary = {}
var _mount_flying: bool = false
var _mount_bank: float = 0.0
var _rmb_down: bool = false
var _lmb_down: bool = false
var _lmb_dragged: bool = false
var _lmb_press_pos: Vector2 = Vector2.ZERO
var _mmb_down: bool = false
var _mouse_captured_for_drag: bool = false
var _drag_saved_mouse_pos: Vector2 = Vector2.ZERO
var _atm_clock: float = 0.0
var _slow_tick_acc: float = 99.0
var _eclipse_factor: float = 0.0
var _last_sky_update_h: float = -999.0
var _last_sky_update_d: float = -9999.0
var has_pin: bool = false
var pin_pos: Vector3 = Vector3.ZERO
var _poly_pts: Array[Vector3] = []

var poi_list: Array[Dictionary] = []

# CLI / Batch Screenshot / Perf state
var _cli_poi: String = ""
var _cli_has_eye: bool = false
var _cli_eye: Vector3 = Vector3.ZERO
var _cli_at: Vector3 = Vector3.ZERO
var _cli_hour: float = -1.0
var _cli_day: float = -9999.0
var _cli_weather: String = ""
var _cli_lighting: String = ""
var _cli_mode: String = ""
var _cli_hide_ui: bool = false
var _cli_third_person: bool = false
var _shot_path: String = ""
var _batch_jobs: Array = []
var _batch_idx: int = -1
var _shot_frames: int = 0
var _cli_perf_s: float = 0.0
var _perf_running: bool = false


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))
	loaded.emit()
	if _cli_perf_s > 0.0:
		_run_perf_benchmark()


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty() or _cli_perf_s > 0.0:
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_staged() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "Mav's Refuge — Maabin Erepyuj"
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	for i: int in range(LOAD_STEPS.size()):
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0: int = Time.get_ticks_msec()
		_load_step(str((LOAD_STEPS[i] as Array)[0]))
		ls.done(i, Time.get_ticks_msec() - t0)
	await get_tree().process_frame
	var _wu: Node = preload("res://krator/kwarmup.gd").warm(self, self)
	await _wu.finished
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()


func _load_step(id: String) -> void:
	match id:
		"layout":
			layout = MavsRefugeLayout.new()
			layout.build_all()
			_setup_world_roots()
		"sky":
			_setup_sky()
		"materials":
			mat_lib = MavsRefugeMaterials.new()
			mat_lib.build_all(repo_root)
			interiors = MavsRefugeInteriors.new()
			interiors.load_catalog(repo_root)
		"terrain":
			terrain_trees = MavsRefugeTerrainTrees.new()
			terrain_trees.build_all(layout, mat_lib, terrain_root, water_root, trees_root, flora_root)
		"canopy":
			coterie_village = CoterieVillageScript.new()
			coterie_village.name = "MavsCoterieVillage"
			outskirts_root.add_child(coterie_village)
			coterie_village.call("build_all", layout, mat_lib, interiors, interiors_root)
			arch_builder = MavsRefugeArchBuilder.new()
			arch_builder.build_all(layout, mat_lib, interiors, canopy_root, outskirts_root, interiors_root)
		"fauna":
			fauna_stations = MavsRefugeFaunaStations.new()
			fauna_stations.build_all(layout, fauna_root, stations_root)
			micro_fauna = MicroFaunaScript.new()
			micro_fauna.name = "HyperjungleMicroFauna"
			fauna_root.add_child(micro_fauna)
			micro_fauna.call("setup_hyperjungle_valley", layout)
		"sim":
			sim_layer = MavsRefugeSimLayer.new()
			sim_layer.name = "MavsRefugeSimLayer"
			sim_root.add_child(sim_layer)
			var immediate_spawns: bool = (not _batch_jobs.is_empty()) or (_shot_path != "") or (_cli_perf_s > 0.0) or _wants_load_screen()
			sim_layer.ground_at = height_at
			sim_layer.setup_simulation(layout, arch_builder, interiors, fauna_stations, mat_lib, sky.day, sky.hour, immediate_spawns, coterie_village)
		"politics_party":
			party_mode = MavsRefugePartyMode.new()
			party_mode.name = "MavsRefugePartyMode"
			party_Mode_bind_terrain()
			party_mode.arch_builder = arch_builder
			party_root.add_child(party_mode)
			party_mode.setup_all(layout, sim_layer, fauna_stations)
			nomad_camp = MavsRefugeNomadCamp.new()
			nomad_camp.name = "NomadicMootCampground"
			outskirts_root.add_child(nomad_camp)
			nomad_camp.setup_all(layout, mat_lib, interiors, fauna_stations, sim_layer, party_mode, _cli_hide_ui, arch_builder)
		"walker_ui":
			_setup_walker_and_camera()
			_setup_weather()
			_register_pois()
			_setup_ui_and_game_mode()
			_apply_initial_view_and_cli()


func party_Mode_bind_terrain() -> void:
	if party_mode != null:
		party_mode.terrain_trees = terrain_trees


func _setup_world_roots() -> void:
	world_root = Node3D.new()
	world_root.name = "MavsRefugeWorld"
	add_child(world_root)

	terrain_root = Node3D.new(); terrain_root.name = "TerrainRoot"; world_root.add_child(terrain_root)
	water_root = Node3D.new(); water_root.name = "WaterRoot"; world_root.add_child(water_root)
	trees_root = Node3D.new(); trees_root.name = "HypertreesRoot"; world_root.add_child(trees_root)
	flora_root = Node3D.new(); flora_root.name = "FloraRoot"; world_root.add_child(flora_root)
	canopy_root = Node3D.new(); canopy_root.name = "CanopyRoot"; world_root.add_child(canopy_root)
	outskirts_root = Node3D.new(); outskirts_root.name = "OutskirtsRoot"; world_root.add_child(outskirts_root)
	interiors_root = Node3D.new(); interiors_root.name = "InteriorsRoot"; world_root.add_child(interiors_root)
	fauna_root = Node3D.new(); fauna_root.name = "FaunaRoot"; world_root.add_child(fauna_root)
	stations_root = Node3D.new(); stations_root.name = "HeroStationsRoot"; world_root.add_child(stations_root)
	sim_root = Node3D.new(); sim_root.name = "SimRoot"; world_root.add_child(sim_root)
	party_root = Node3D.new(); party_root.name = "PartyRoot"; world_root.add_child(party_root)


# ---------------------------------------------------------------------------
# Sky, Scale Model 5.1 `1.921 atm` Haze & Day-0 `08:00–09:30` Gas-Giant Eclipse
# ---------------------------------------------------------------------------
func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = MavsRefugeLayout.SITE_PX
	sky.pressure = MavsRefugeLayout.SITE_PRESSURE_ATM
	sky.cover = 0.34
	sky.cloud_quality = "layers"
	sky.hour = 16.55
	sky.day = 2.0
	sky.day_seconds = KGamePace.DAY_REAL_MIN * 60.0 # Canonical 48 real-minute day (`0.5` sim-min/s -> 1x One-Pace!)
	sky.running = false
	add_child(sky)
	sky.set_process(false)

	if sky.preset is Dictionary:
		if (sky.preset as Dictionary).get("air") is Dictionary:
			# Crisp foreground/midground (`< 900 m`) with warm humid hyperjungle mist across the 1.8–3.4 km horizon
			(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000062
			(sky.preset["air"] as Dictionary)["haze"] = 0.24
		if (sky.preset as Dictionary).get("clouds") is Dictionary:
			var cl_d: Dictionary = sky.preset["clouds"] as Dictionary
			cl_d["cumulus"] = 0.95
			cl_d["cirrus"] = 0.58
			cl_d["bank"] = 0.24
		if (sky.preset as Dictionary).get("night") is Dictionary:
			(sky.preset["night"] as Dictionary)["stars"] = 1.25
			(sky.preset["night"] as Dictionary)["galaxy"] = 1.18
	sky._constants()
	sky._update()

	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.5
		env.ssao_enabled = true
		env.ssao_radius = 2.2
		env.ssao_intensity = 1.55
		env.ssao_light_affect = 0.26
		env.ssr_enabled = true
		env.ssr_max_steps = 24
		env.ssr_fade_in = 0.15
		env.ssr_fade_out = 2.0
		env.glow_enabled = true
		env.glow_intensity = 0.30
		env.glow_bloom = 0.04
		# Crepuscular Volumetric Sun-Shafts (`God-Rays`) slicing through emergent hypertree boughs & Crown clerestory slots!
		# Keep `volumetric_fog_length <= directional_shadow_max_distance` so 100% of froxels are occluded by tree shadows (zero unshadowed glare wall!).
		env.volumetric_fog_enabled = godrays_on
		env.volumetric_fog_density = 0.00065
		env.volumetric_fog_albedo = Color(0.84, 0.88, 0.78)
		env.volumetric_fog_anisotropy = 0.38
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_detail_spread = 1.45
		env.volumetric_fog_ambient_inject = 0.0
		env.volumetric_fog_sky_affect = 0.0
		env.volumetric_fog_temporal_reprojection_enabled = true
		env.volumetric_fog_temporal_reprojection_amount = 0.88
	if sky.sun != null:
		sky.sun.light_cull_mask = 1 # Isolate `layers = 2` indoor props from sunlight roof-leak!
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sky.sun.directional_shadow_split_1 = 0.06
		sky.sun.directional_shadow_split_2 = 0.18
		sky.sun.directional_shadow_split_3 = 0.44
		sky.sun.directional_shadow_blend_splits = true
		sky.sun.directional_shadow_max_distance = 320.0
		sky.sun.shadow_bias = 0.032
		sky.sun.light_volumetric_fog_energy = 0.32
	if sky.shine != null:
		sky.shine.light_cull_mask = 3
		sky.shine.light_volumetric_fog_energy = 0.0 # Never scatter unshadowed gas-giant shine into froxels!

	_sync_sky_and_eclipse()


static func compute_gas_giant_eclipse(day_f: float, hour_f: float, model_eclipse: float = 0.0) -> float:
	# Canonical Mav's Refuge Gas-Giant Total Solar Occultation (Day-0 morning check + Day-2 high-sun mid-afternoon totality!)
	var synodic_d: float = fposmod(day_f, 7.0)
	var d_eclipse: float = 0.0
	if synodic_d < 0.5 or synodic_d > 6.5:
		if hour_f >= 7.85 and hour_f <= 9.55:
			d_eclipse = maxf(d_eclipse, clampf(1.0 - smoothstep(0.18, 0.78, absf(hour_f - 8.65)), 0.0, 1.0))
	if absf(synodic_d - 2.0) < 0.45:
		if hour_f >= 13.85 and hour_f <= 15.35:
			d_eclipse = maxf(d_eclipse, clampf(1.0 - smoothstep(0.16, 0.72, absf(hour_f - 14.60)), 0.0, 1.0))
	return maxf(model_eclipse, d_eclipse)


func _current_sun_alt_rad() -> float:
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).has("sunAlt"):
		return deg_to_rad(float((sky.state as Dictionary)["sunAlt"]))
	return 0.45


## `gone_min`: the minutes the sky has gone on by itself since the town was last stepped; step_frame takes the town through them. If the
## sky is anywhere else, somebody has set the hour (the slider, a shot, a test): the town's clock is put there at once, and its people
func _sync_sky_and_eclipse(gone_min: float = 0.0) -> void:
	if sky == null:
		return
	sky._update()
	var model_ecl: float = 0.0
	if sky.state is Dictionary:
		model_ecl = float((sky.state as Dictionary).get("eclipse", 0.0))
	_eclipse_factor = compute_gas_giant_eclipse(sky.day, sky.hour, model_ecl)

	if _eclipse_factor > 0.01:
		if sky.mat != null:
			sky.mat.set_shader_parameter("uEclipse", _eclipse_factor)
			var cur_sun_i: float = float(sky.look_now.get("sunI", 1.0)) if sky.look_now is Dictionary else 1.0
			sky.mat.set_shader_parameter("uSunI", cur_sun_i * lerpf(1.0, 0.035, _eclipse_factor))
			sky.mat.set_shader_parameter("uNight", maxf(float(sky.look_now.get("night", 0.0)), _eclipse_factor * 0.82))
		if sky.sun != null:
			sky.sun.light_energy *= lerpf(1.0, 0.03, _eclipse_factor)
		if sky.shine != null:
			sky.shine.light_energy = maxf(sky.shine.light_energy, 0.24 * _eclipse_factor)
		if sky.env != null:
			sky.env.fog_light_color = sky.env.fog_light_color.lerp(Color(0.06, 0.11, 0.16), _eclipse_factor * 0.78)

	var sa: float = _current_sun_alt_rad()
	var night_k: float = clampf((0.10 - sa) / 0.22, 0.0, 1.0)
	var day_shaft_k: float = smoothstep(0.01, 0.14, sa) * lerpf(1.0, 0.15, _eclipse_factor)
	var crep_k: float = clampf(1.0 - smoothstep(0.10, 0.56, maxf(0.0, sa)), 0.0, 1.0)
	var sdir_w := Vector3(0.45, 0.78, 0.43)
	if sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		sdir_w = (sky.state as Dictionary)["sunDir"] as Vector3
	if sky.sun != null:
		sky.sun.shadow_enabled = sa > -0.02 and sky.sun.light_energy > 0.008
		sky.sun.visible = sky.sun.light_energy > 0.001
		sky.sun.light_volumetric_fog_energy = lerpf(0.24, 0.56, crep_k) * day_shaft_k
	if sky.shine != null:
		sky.shine.light_volumetric_fog_energy = 0.0
		if night_k > 0.01:
			# Steady planetary ring-shine & bioluminescent canopy bounce floor so crescent gas-giant nights stay readable!
			var min_night_shine: float = 0.52 * night_k
			if sky.shine.light_energy < min_night_shine:
				var lift_t: float = clampf((min_night_shine - sky.shine.light_energy) / maxf(min_night_shine, 0.01), 0.0, 1.0)
				sky.shine.light_color = sky.shine.light_color.lerp(Color(0.56, 0.70, 0.92), lift_t * 0.80)
				sky.shine.light_energy = min_night_shine
	if sky.env != null:
		if _eclipse_factor <= 0.01:
			sky.env.fog_density = minf(sky.env.fog_density, 0.00020) * lerpf(1.0, 0.32, night_k)
		# Keep forward sun-scatter halo subtle and darken night depth-fog so distant trees never glow grey against the dark night sky!
		sky.env.fog_sun_scatter = minf(sky.env.fog_sun_scatter, 0.07) * (1.0 - night_k)
		sky.env.fog_light_energy = lerpf(1.0, 0.06, night_k)
		if night_k > 0.01:
			sky.env.fog_light_color = sky.env.fog_light_color.lerp(Color(0.006, 0.011, 0.020), night_k * 0.92)
		# Gentle cool-indigo hemisphere fill at night + softened SSAO so sheltered canopy decks aren't crushed to pitch black
		sky.env.ambient_light_source = Environment.AMBIENT_SOURCE_BG
		sky.env.ambient_light_sky_contribution = lerpf(0.88, 0.18, night_k)
		sky.env.ambient_light_color = Color(0.20, 0.27, 0.40)
		sky.env.ambient_light_energy = lerpf(0.22, 0.82, night_k)
		sky.env.ssao_intensity = lerpf(1.50, 0.65, night_k)
		# Disable volumetric fog froxels completely below sunrise/sunset (`day_shaft_k == 0`) so night trees NEVER render as glowing froxel cutouts!
		var v_dens: float = 0.00065
		match weather_mode:
			"clear": v_dens = 0.00045
			"rain":  v_dens = 0.00095
			"storm": v_dens = 0.00120
			"mist", "fog": v_dens = 0.00135
			_: v_dens = 0.00065
		var eff_vdens: float = v_dens * day_shaft_k
		sky.env.volumetric_fog_enabled = godrays_on and (eff_vdens > 0.00004)
		sky.env.volumetric_fog_density = eff_vdens
		sky.env.volumetric_fog_ambient_inject = 0.0
		sky.env.volumetric_fog_sky_affect = 0.0
		var base_va := Color(0.82, 0.87, 0.76).lerp(Color(1.0, 0.80, 0.52), crep_k * 0.62)
		sky.env.volumetric_fog_albedo = base_va.lerp(Color(0.16, 0.36, 0.42), _eclipse_factor * 0.80)
	if mat_lib != null:
		mat_lib.update_time_of_day(sa, _eclipse_factor, lighting_mode == "off", sdir_w)
	if sim_layer != null and sky != null:
		var sky_min: float = sky.day * 1440.0 + sky.hour * 60.0
		if absf(sky_min - gone_min - sim_layer.clock_min) > 1e-4:
			sim_layer.clock_min = sky_min
			sim_layer._update_citizen_poses_for_hour(fposmod(sky.hour, 24.0), 0.0)
		sim_layer.sync_room_occupancy_lights(lighting_mode == "off", true, 1.0)
	if micro_fauna != null:
		var r_k: float = 0.85 if weather_mode == "rain" else (1.0 if weather_mode == "storm" else 0.0)
		micro_fauna.call("update_time_of_day", sa, _eclipse_factor, r_k)
	if _spore_mat != null:
		var night_sp: float = maxf(clampf((0.18 - sa) / 0.30, 0.0, 1.0), _eclipse_factor)
		var day_c := Color(1.0, 0.88, 0.56, 0.36)
		var bio_c := Color(0.22, 0.96, 0.82, 0.68)
		_spore_mat.albedo_color = day_c.lerp(bio_c, night_sp)
		_spore_mat.emission_enabled = true
		_spore_mat.emission = Color(0.95, 0.78, 0.38).lerp(Color(0.18, 0.92, 0.78), night_sp)
		_spore_mat.emission_energy_multiplier = lerpf(0.55, 2.35, night_sp)


# ---------------------------------------------------------------------------
# Grounded Kinematic Walker, 3rd-Person Avatar Rig & Weather
# ---------------------------------------------------------------------------
func height_at(x: float, z: float) -> float:
	if terrain_trees != null and layout != null:
		return terrain_trees.height_at(layout, x, z)
	if layout != null:
		return layout.terrain_h(x, z)
	return 0.0


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "MavsWalker"
	walker.floor_snap_length = 0.45
	walker.floor_max_angle = deg_to_rad(52.0)
	walker.floor_stop_on_slope = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.80
	col.shape = cap
	walker.add_child(col)

	walker_mesh = MeshInstance3D.new()
	walker_mesh.name = "WalkerFallbackMesh"
	walker_mesh.visible = false
	walker.add_child(walker_mesh)

	var cr: Dictionary = layout.crown_plat
	var start_pos := Vector3(float(cr["x"]) + float(cr["rt"]) + 10.0, float(cr["y"]) + 1.05, float(cr["z"]) + 8.0)
	walker.position = start_pos
	add_child(walker)

	avatar_rig = PlayerAvatar.attach_to_walker(walker, -0.90, walker_mesh)
	avatar_rig.visible = false

	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 62.0
	cam.near = 0.12
	cam.far = 7500.0
	cam.cull_mask = 3
	add_child(cam)
	cam.make_current()


func _setup_weather() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "HyperjungleRainParticles"
	rain_particles.amount = 5200
	rain_particles.lifetime = 1.4
	rain_particles.preprocess = 1.4
	rain_particles.local_coords = false
	rain_particles.visibility_aabb = AABB(Vector3(-90.0, -60.0, -90.0), Vector3(180.0, 120.0, 180.0))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(58.0, 28.0, 58.0)
	pm.direction = Vector3(0.08, -1.0, 0.04).normalized()
	pm.spread = 2.2
	pm.initial_velocity_min = 44.0
	pm.initial_velocity_max = 56.0
	pm.gravity = Vector3.ZERO
	pm.particle_flag_align_y = true
	pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	rain_particles.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.055, 2.6)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_color = Color(0.80, 0.88, 0.94, 0.46)
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	qm.billboard_keep_scale = true
	q.material = qm
	rain_particles.draw_pass_1 = q
	rain_particles.emitting = false
	add_child(rain_particles)

	# Sub-canopy floating sunlit pollen motes (day) <-> bioluminescent cyan-emerald forest spores (dusk/night/eclipse)!
	spore_particles = GPUParticles3D.new()
	spore_particles.name = "HyperjungleSporeMotes"
	spore_particles.amount = 140
	spore_particles.lifetime = 5.5
	spore_particles.preprocess = 3.0
	spore_particles.visibility_aabb = AABB(Vector3(-34.0, -16.0, -34.0), Vector3(68.0, 32.0, 68.0))
	var sp_pm := ParticleProcessMaterial.new()
	sp_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	sp_pm.emission_box_extents = Vector3(26.0, 11.0, 26.0)
	sp_pm.direction = Vector3(0.25, 1.0, 0.15)
	sp_pm.spread = 180.0
	sp_pm.initial_velocity_min = 0.18
	sp_pm.initial_velocity_max = 0.65
	sp_pm.gravity = Vector3(0.0, 0.04, 0.0)
	sp_pm.turbulence_enabled = true
	sp_pm.turbulence_noise_strength = 0.45
	sp_pm.scale_min = 0.05
	sp_pm.scale_max = 0.13
	spore_particles.process_material = sp_pm
	var sp_q := QuadMesh.new()
	sp_q.size = Vector2(0.12, 0.12)
	_spore_mat = StandardMaterial3D.new()
	_spore_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spore_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spore_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_spore_mat.billboard_keep_scale = true
	_spore_mat.albedo_color = Color(1.0, 0.88, 0.56, 0.36)
	sp_q.material = _spore_mat
	spore_particles.draw_pass_1 = sp_q
	spore_particles.emitting = true
	add_child(spore_particles)

	set_weather_mode("humid")


func set_weather_mode(mode_s: String) -> void:
	weather_mode = mode_s.to_lower()
	var rain_k: float = 0.0
	match weather_mode:
		"rain":
			sky.weather = {"cover": 0.78, "grey": 0.52, "fog": 1.35, "wet": 0.85}
			rain_k = 0.80
			if rain_particles != null:
				rain_particles.emitting = true
				rain_particles.amount_ratio = 0.75
			KratorWeather.apply({"wet": 0.85})
		"storm":
			sky.weather = {"cover": 0.94, "grey": 0.85, "fog": 1.95, "wet": 1.0}
			rain_k = 1.0
			if rain_particles != null:
				rain_particles.emitting = true
				rain_particles.amount_ratio = 1.0
			KratorWeather.apply({"wet": 1.0})
		"mist", "fog":
			sky.weather = {"cover": 0.52, "grey": 0.22, "fog": 1.85, "wet": 0.40}
			if rain_particles != null:
				rain_particles.emitting = false
			KratorWeather.apply({"wet": 0.40})
		"clear":
			sky.weather = {"cover": 0.20, "grey": 0.02, "fog": 0.82, "wet": 0.10}
			if rain_particles != null:
				rain_particles.emitting = false
			KratorWeather.apply({"wet": 0.10})
		_:
			weather_mode = "humid"
			# Sculpted hyperjungle cumulus & cirrus with clear sky windows revealing the Ringed Gas Giant!
			sky.weather = {"cover": 0.34, "grey": 0.04, "fog": 0.95, "wet": 0.22}
			if rain_particles != null:
				rain_particles.emitting = false
			KratorWeather.apply({"wet": 0.22})
	if mat_lib != null:
		mat_lib.set_rain_intensity(rain_k)
	if terrain_trees != null:
		terrain_trees.set_rain_intensity(rain_k)
	_sync_sky_and_eclipse()


# ---------------------------------------------------------------------------
# Built-In Landmarks / POIs & Shared UI (`KratorHostUI` + `KSimPolityHud` + `KGameMode`)
# ---------------------------------------------------------------------------
func _register_pois() -> void:
	poi_list.clear()
	var cr: Dictionary = layout.crown_plat
	var cr_c := Vector3(float(cr["x"]), float(cr["y"]), float(cr["z"]))
	var cc: Dictionary = layout.council_plat
	var cc_c := Vector3(float(cc["x"]), float(cc["y"]), float(cc["z"]))
	var cc_hall: Dictionary = cc["hall"]
	var cc_r_mid: float = lerpf(float(cc_hall["r0"]), float(cc_hall["r1"]), 0.52)
	var cc_throne_ang: float = float((cc_hall["doors"] as Array)[0]) + PI * 0.25
	var cc_eye_ang: float = cc_throne_ang - 0.52
	var cc_int_eye := Vector3(cc_c.x + cos(cc_eye_ang) * cc_r_mid, cc_c.y + 2.75, cc_c.z + sin(cc_eye_ang) * cc_r_mid)
	var cc_int_at := Vector3(cc_c.x + cos(cc_throne_ang) * cc_r_mid, cc_c.y + 1.65, cc_c.z + sin(cc_throne_ang) * cc_r_mid)

	var sl: Dictionary = layout.plat_by_name.get("The Silk Loft", cr)
	var sl_c := Vector3(float(sl["x"]), float(sl["y"]), float(sl["z"]))
	var rk: Dictionary = layout.plat_by_name.get("The Rookery", cr)
	var rk_c := Vector3(float(rk["x"]), float(rk["y"]), float(rk["z"]))

	var lf0: Dictionary = layout.lifts[0]
	var lf0_y: float = height_at(float(lf0["x"]), float(lf0["z"]))
	var lf0_fwd := Vector3(cos(float(lf0["a"])), 0.0, sin(float(lf0["a"])))
	var lf0_tan := Vector3(-sin(float(lf0["a"])), 0.0, cos(float(lf0["a"])))

	var cat_e: Dictionary = layout.cataracts[0]
	var cat_y: float = layout.river_level(float(cat_e["s"]) + float(cat_e["run"]) * 0.5)
	var cat_c := Vector3(float(cat_e["x"]), cat_y + 3.5, float(cat_e["z"]))

	var lb: Dictionary = layout.log_bridge
	var lb_mid: Vector3 = lb["center"] as Vector3
	var lb_n2: Vector2 = lb["north"] as Vector2

	var geo: Dictionary = layout.geomancer_enclave
	var geo_c: Vector3 = geo["pos"] as Vector3

	var mount_y: float = height_at(65.0, 442.0)

	poi_list = [
		{
			"id": "Overview",
			"label": "Valley & Canopy City Overview",
			"kind": "overlook",
			"eye": Vector3(-590.0, 110.0, 102.0),
			"target": Vector3(-40.0, 150.0, -250.0),
			"walk": false,
		},
		{
			"id": "MavsCrownMarket",
			"label": "Mav's Crown — Leaf-Thatch Rain Canopy & 109 Market Stalls",
			"kind": "place",
			"eye": cr_c + Vector3(float(cr["rt"]) + 24.0, 9.6, 24.0),
			"target": cr_c + Vector3(float(cr["rt"]) + 10.0, 6.4, -8.0),
			"walk": false,
			"walk_pos": cr_c + Vector3(float(cr["rt"]) + 10.0, 1.05, 10.0),
		},
		{
			"id": "MavsCrownWalk",
			"label": "[Walk] Mav's Crown Market Deck",
			"kind": "place_walk",
			"eye": cr_c + Vector3(float(cr["rt"]) + 10.0, 2.65, 10.0),
			"target": cr_c + Vector3(float(cr["rt"]) + 4.0, 1.8, -4.0),
			"walk": true,
			"walk_pos": cr_c + Vector3(float(cr["rt"]) + 10.0, 1.05, 10.0),
		},
		{
			"id": "CouncilChamberExt",
			"label": "Queen Mav's Spire — Royal & Diplomatic Quarters (+269 m)",
			"kind": "place",
			"eye": cc_c + Vector3(52.0, 24.0, 54.0),
			"target": cc_c + Vector3(0.0, 9.5, 0.0),
			"walk": false,
		},
		{
			"id": "CouncilChamberInt",
			"label": "Queen Mav's Royal & Diplomatic Suites (Interior)",
			"kind": "place",
			"eye": cc_int_eye,
			"target": cc_int_at,
			"walk": false,
			"walk_pos": Vector3(cc_int_eye.x, cc_c.y + 1.05, cc_int_eye.z),
		},
		{
			"id": "PublicCouncilAuditorium",
			"label": "Public Confederacy Council Auditorium (+205 m)",
			"kind": "place",
			"eye": (layout.public_council_auditorium["pos"] as Vector3) + Vector3(-16.0, 6.2, -16.0) if not layout.public_council_auditorium.is_empty() else (cr_c + Vector3(32.0, 6.0, 72.0)),
			"target": (layout.public_council_auditorium["rostrum_pos"] as Vector3) + Vector3(0.0, 1.8, 0.0) if not layout.public_council_auditorium.is_empty() else (cr_c + Vector3(40.0, 2.0, 88.0)),
			"walk": false,
			"walk_pos": (layout.public_council_auditorium["pos"] as Vector3) + Vector3(-6.0, 1.05, -6.0) if not layout.public_council_auditorium.is_empty() else (cr_c + Vector3(34.0, 1.05, 76.0)),
		},
		{
			"id": "SilkLoftWebs",
			"label": "The Silk Loft — Giant Spider Webs, Dye Vats & Reels",
			"kind": "place",
			"eye": sl_c + Vector3(float(sl["rt"]) + 24.5, 9.2, 23.5),
			"target": sl_c + Vector3(float(sl["rt"]) * 0.58, 7.4, 4.5),
			"walk": false,
			"walk_pos": sl_c + Vector3(float(sl["rt"]) + 8.5, 1.05, 8.0),
		},
		{
			"id": "RookeryFlyers",
			"label": "The Rookery — Flyer Roosts, Launch Scaffold & Ring",
			"kind": "place",
			"eye": rk_c + Vector3(float(rk["R"]) + 28.0, 3.8, 23.0),
			"target": rk_c + Vector3(2.0, -4.2, 0.0),
			"walk": false,
		},
		{
			"id": "BaobabLiftYard",
			"label": "Hollow Gate Baobab — Portal, Trunk Lift & Capstan",
			"kind": "place",
			"eye": Vector3(float(lf0["x"]), lf0_y, float(lf0["z"])) + lf0_fwd * 17.5 + lf0_tan * 9.5 + Vector3(0.0, 4.4, 0.0),
			"target": Vector3(float(lf0["x"]), lf0_y + 3.8, float(lf0["z"])) + lf0_fwd * 3.0,
			"walk": false,
			"walk_pos": Vector3(float(lf0["x"]), lf0_y + 1.05, float(lf0["z"])) + lf0_fwd * 15.0,
		},
		{
			"id": "BeeshBaatarCataract",
			"label": "Béesh Baatar — East Stepped Cataract Gorge",
			"kind": "overlook",
			"eye": cat_c + Vector3(68.0, 26.0, 58.0),
			"target": cat_c + Vector3(-12.0, 2.0, -4.0),
			"walk": false,
		},
		{
			"id": "LogBridge",
			"label": "Fallen Ironbark Log-Bridge Crossing",
			"kind": "place",
			"eye": lb_mid + Vector3(44.0, 16.0, 38.0),
			"target": lb_mid + Vector3(0.0, 1.5, 0.0),
			"walk": false,
			"walk_pos": Vector3(lb_n2.x, lb_mid.y + 1.1, lb_n2.y),
		},
		{
			"id": "GeomancerOilEnclave",
			"label": "Yuni Geomancer Licensed Oil Enclave (Lease IV)",
			"kind": "place",
			"eye": geo_c + Vector3(72.0, 28.0, 74.0),
			"target": geo_c + Vector3(0.0, 5.5, 0.0),
			"walk": false,
		},
		{
			"id": "SouthRootMountYard",
			"label": "South-Root Caravan & Beast Mount Yard",
			"kind": "camp",
			"eye": Vector3(78.0, mount_y + 7.5, 456.0),
			"target": Vector3(64.0, mount_y + 1.6, 441.0),
			"walk": false,
			"walk_pos": Vector3(70.0, mount_y + 1.05, 448.0),
		},
		{
			"id": "NomadMootCampground",
			"label": "Nomadic Clan-Moot, Caravan Trade & Diplomacy Campground",
			"kind": "camp",
			"eye": (layout.nomad_campground["pos"] as Vector3) + Vector3(-34.0, 15.5, 36.0) if not layout.nomad_campground.is_empty() else Vector3(205.0, 18.0, 360.0),
			"target": (layout.nomad_campground["pos"] as Vector3) + Vector3(2.0, 2.2, -2.0) if not layout.nomad_campground.is_empty() else Vector3(235.0, 2.5, 325.0),
			"walk": false,
			"walk_pos": (layout.nomad_campground["pos"] as Vector3) + Vector3(-8.5, 1.05, -7.5) if not layout.nomad_campground.is_empty() else Vector3(228.0, 3.0, 318.0),
		},
		{
			"id": "NomadMootWalk",
			"label": "[Walk] Nomadic Clan-Moot & Envoy Pavilion",
			"kind": "place_walk",
			"eye": (layout.nomad_campground["pos"] as Vector3) + Vector3(-9.5, 2.65, -8.5) if not layout.nomad_campground.is_empty() else Vector3(228.0, 4.6, 318.0),
			"target": (layout.nomad_campground["pos"] as Vector3) + Vector3(0.0, 1.8, 0.0) if not layout.nomad_campground.is_empty() else Vector3(235.0, 2.0, 325.0),
			"walk": true,
			"walk_pos": (layout.nomad_campground["pos"] as Vector3) + Vector3(-8.5, 1.05, -7.5) if not layout.nomad_campground.is_empty() else Vector3(228.0, 3.0, 318.0),
		},
		{
			"id": "NomadMootElevator",
			"label": "Nomad Moot Envoy Lift (Canopy <-> Moot Campground)",
			"kind": "place",
			"eye": Vector3(float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["x"]) + 15.5, float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["y0"]) + 5.4, float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["z"]) - 14.5),
			"target": Vector3(float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["x"]), float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["y0"]) + 4.2, float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["z"])),
			"walk": false,
			"walk_pos": Vector3(float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["x"]), float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["y0"]) + 1.15, float((layout.lifts[layout.lifts.size() - 1] as Dictionary)["z"])),
		},
		{
			"id": "CoterieVillageQuay",
			"label": "Mav's Coterie — Quetzal-Izani Palisaded Village, Orchards & Canoe Quay",
			"kind": "place",
			"eye": (layout.izani_village["quay_pos"] as Vector3) + Vector3(68.0, 34.0, 56.0) if not layout.izani_village.is_empty() else Vector3(-805.0, 42.0, -5.0),
			"target": (layout.izani_village["pos"] as Vector3) + Vector3(0.0, 4.0, 14.0) if not layout.izani_village.is_empty() else Vector3(-875.0, 12.0, -78.0),
			"walk": false,
			"walk_pos": (layout.izani_village["quay_pos"] as Vector3) + Vector3(2.0, 1.55, 2.0) if not layout.izani_village.is_empty() else Vector3(-873.0, 12.0, -52.0),
		},
		{
			"id": "CanopyFlyerCamp",
			"label": "Canopy Accessory-Platform Flyer-Band Camp & Hangar Bay [U War-Muster]",
			"kind": "camp",
			"eye": (layout.flyer_camp_berths[0]["pos"] as Vector3) + Vector3(-16.5, 11.5, 17.5) if not layout.flyer_camp_berths.is_empty() else Vector3(-180.0, 198.0, -210.0),
			"target": (layout.flyer_camp_berths[0]["pos"] as Vector3) + Vector3(0.0, 1.6, 0.0) if not layout.flyer_camp_berths.is_empty() else Vector3(-165.0, 188.0, -225.0),
			"walk": false,
			"walk_pos": (layout.flyer_camp_berths[0]["pos"] as Vector3) + Vector3(0.0, 1.05, 3.2) if not layout.flyer_camp_berths.is_empty() else Vector3(-165.0, 189.0, -222.0),
		},
	]


func _setup_ui_and_game_mode() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)
	host_ui.set_custom_pois(poi_list)
	if host_ui.case_opt != null:
		host_ui.case_opt.visible = false
	if host_ui.btn_ride != null:
		host_ui.btn_ride.visible = false

	host_ui.poi_selected.connect(func(p: Dictionary) -> void:
		jump_to_poi_dict(p)
		_release_ui_focus_for_3d()
	)
	host_ui.walk_toggled.connect(func(on: bool) -> void:
		_set_walk_mode(on, true)
		_release_ui_focus_for_3d()
	)
	host_ui.ground_requested.connect(func() -> void:
		_set_walk_mode(true, true)
		_release_ui_focus_for_3d()
	)
	host_ui.first_person_toggled.connect(func(on: bool) -> void:
		_set_first_person(on)
		_release_ui_focus_for_3d()
	)
	host_ui.speed_selected.connect(func(m: float) -> void: speed_mult = m)
	host_ui.tool_changed.connect(func(t: String) -> void:
		if t == "poly":
			_refresh_poly_detail()
	)
	host_ui.pin_action.connect(func(act: String) -> void:
		if act == "fly" and has_pin:
			_pose_camera_look(pin_pos + Vector3(-24.0, 22.0, 28.0), pin_pos + Vector3(0.0, 1.4, 0.0))
		elif act == "walk" and has_pin and walker != null:
			walker.global_position = pin_pos + Vector3(0.0, 1.05, 0.0)
			_set_walk_mode(true, false)
		elif act == "clear":
			has_pin = false
			host_ui._last_pin_pos = null
	)
	host_ui.poly_action.connect(func(act: String) -> void:
		if act == "undo" and not _poly_pts.is_empty():
			_poly_pts.pop_back()
			_refresh_poly_detail()
		elif act == "clear":
			_poly_pts.clear()
			_refresh_poly_detail()
		elif act == "copy" and not _poly_pts.is_empty():
			var pts_a: Array = []
			for pt: Vector3 in _poly_pts:
				pts_a.append([snappedf(pt.x, 0.1), snappedf(pt.z, 0.1)])
			DisplayServer.clipboard_set(JSON.stringify(pts_a))
			host_ui.flash_copied("Copied Poly!")
	)
	host_ui.hour_changed.connect(func(hv: float) -> void:
		sky.hour = fposmod(hv, 24.0)
		_sync_sky_and_eclipse()
	)
	host_ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv)
	host_ui.layer_toggled.connect(func(lname: String, on: bool) -> void:
		if lname == "flora":
			flora_visible = on
			flora_root.visible = on
		elif lname == "buildings":
			buildings_visible = on
			canopy_root.visible = on
			outskirts_root.visible = on
			interiors_root.visible = on
	)
	host_ui.gi_toggled.connect(func(on: bool) -> void:
		sdfgi_on = on
		if sky != null and sky.env != null:
			sky.env.sdfgi_enabled = on
	)
	host_ui.gallery_requested.connect(func() -> void:
		KratorGalleryNav.return_to_gallery(get_tree())
	)
	host_ui.minimap_picked.connect(func(xz: Vector2, shift_p: bool, _rec: Dictionary) -> void:
		var gy_m: float = height_at(xz.x, xz.y)
		if shift_p and walker != null:
			walker.global_position = _find_walkable_surface_under(Vector3(xz.x, gy_m + 220.0, xz.y))
			_set_walk_mode(true, false)
		else:
			_pose_camera_look(Vector3(xz.x - 42.0, gy_m + 38.0, xz.y + 48.0), Vector3(xz.x, gy_m + 2.0, xz.y))
	)
	_populate_minimap()
	if host_ui.minimap_title != null:
		KratorLore.attach(host_ui.minimap_title, "Mav's Refuge")
	if host_ui.status_window != null and sim_layer != null:
		var sel_win: KratorSelectionStatus = host_ui.status_window as KratorSelectionStatus
		sel_win.citizen_selected.connect(func(cidx: int) -> void:
			host_ui.show_selection_status(sim_layer.build_citizen_selection_data(cidx))
		)
	if _cli_hide_ui:
		host_ui.set_chrome_visible(false)

	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	add_child(polity_hud)
	polity_hud.setup(party_mode.polities, "mavs_refuge", not _cli_hide_ui)

	host_ui.register_shortcut("mr_interact", "Settlement & Simulation", "Interact / Mount Beast / Ride Lift / Barter", "E", KEY_E, func() -> void:
		if walk_mode:
			_trigger_context_interact()
		else:
			var mb_f: Dictionary = _find_nearest_mountable_beast(cam.global_position, 6.2)
			if not mb_f.is_empty():
				mount_host_beast(mb_f)
	)
	host_ui.register_shortcut("mr_nomad_hud", "Settlement & Simulation", "Nomad Bands, Flyer Roosts & Diplomacy", "N", KEY_N, func() -> void:
		if nomad_camp != null:
			nomad_camp.toggle_diplomacy_panel()
	)
	host_ui.register_shortcut("mr_war_muster", "Settlement & Simulation", "Confederacy War-Muster (20 Bands)", "U", KEY_U, func() -> void:
		if nomad_camp != null and nomad_camp.has_method("toggle_war_muster"):
			var wm_on: bool = bool(nomad_camp.call("toggle_war_muster"))
			if _interact_hud != null:
				_interact_hud.show_toast("Confederacy War-Muster", "War-Horn sounded! All 20 rooted & flyer bands converging on Mav's Refuge!" if wm_on else "War-Muster stood down: migratory & flyer bands resuming normal circuits.", 4.5)
	)
	host_ui.register_shortcut("mr_war_muster_key", "Settlement & Simulation", "Sound / Stand Down War-Muster (Alt Key)", "Shift+W", KEY_W, func() -> void:
		if nomad_camp != null and nomad_camp.has_method("toggle_war_muster"):
			var wm_on: bool = bool(nomad_camp.call("toggle_war_muster"))
			if _interact_hud != null:
				_interact_hud.show_toast("Confederacy War-Muster", "War-Horn sounded! All 20 rooted & flyer bands converging on Mav's Refuge!" if wm_on else "War-Muster stood down: migratory & flyer bands resuming normal circuits.", 4.5)
	, true, true)
	host_ui.register_shortcut("mr_polities", "Settlement & Simulation", "Governance, Trade & Factions", "P", KEY_P, func() -> void:
		if polity_hud != null:
			polity_hud.toggle_panel()
	)
	host_ui.register_shortcut("mr_pilfer", "Settlement & Simulation", "Pilfer Nearest Hold Stock", "T", KEY_T, func() -> void:
		if walk_mode and walker != null and sim_layer != null:
			var st_res: Dictionary = sim_layer.player_steal_from_nearest_hold(walker.global_position, 4.5)
			if bool(st_res.get("ok", false)) and _interact_hud != null:
				_interact_hud.show_toast("Pilfered Hold Stock", "Took 2.0 kg %s (Confederacy KCrime check triggered)." % str(st_res["good"]).replace("_", " "), 4.0)
	)
	host_ui.register_shortcut("mr_save", "Settlement & Simulation", "Quick-Save Wayfarer", "F5", KEY_F5, func() -> void:
		if not KGameScript.current.is_empty():
			var rec_s: Dictionary = KGameScript.current
			rec_s["world_s"] = sky.day * 86400.0 + sky.hour * 3600.0
			KGameScript.write(rec_s)
			if _interact_hud != null:
				_interact_hud.show_toast("Game Saved", "Saved %s at Maabin Erepyuj." % str(rec_s.get("name", "Wayfarer")), 3.0)
	)
	host_ui.register_shortcut("mr_weather", "World, Layers & UI", "Cycle Weather (Clear / Rain / Mist)", "B", KEY_B, func() -> void:
		var next_w: String = "rain" if weather_mode == "clear" else ("mist" if weather_mode == "rain" else "clear")
		set_weather_mode(next_w)
	)
	host_ui.register_shortcut("mr_lighting", "World, Layers & UI", "Toggle Occupancy Lamps (Auto / Off)", "L", KEY_L, func() -> void:
		lighting_mode = "off" if lighting_mode == "auto" else "auto"
		_sync_sky_and_eclipse()
	)
	host_ui.register_shortcut("mr_godrays", "World, Layers & UI", "Toggle Volumetric Canopy God-Rays", "J", KEY_J, func() -> void:
		godrays_on = not godrays_on
		_sync_sky_and_eclipse()
	)

	_interact_hud = KratorInteractPrompt.new()
	_interact_hud.suppressed = _cli_hide_ui
	add_child(_interact_hud)

	if sim_layer != null and sim_layer.crowd != null:
		_npc_talk = KratorNpcTalk.new()
		_npc_talk.suppressed = _cli_hide_ui
		_npc_talk.sim_layer = sim_layer
		add_child(_npc_talk)
		_npc_talk.setup(sim_layer.crowd, cam, walker_mesh)

	var start_mode: String = _cli_mode if _cli_mode in ["dev", "game"] else "dev"
	game_mode = KGameMode.attach(self, {
		"dev": [host_ui, polity_hud, _interact_hud],
		"game": [party_mode.hud, party_root],
		"dev_camera": cam,
		"game_camera": party_mode.party_cam,
		"start": start_mode,
		"clock": {},
		"on_change": func(is_g: bool) -> void:
			if avatar_rig != null:
				avatar_rig.visible = (not is_g) and walk_mode and (not first_person)
			if is_g and party_mode != null:
				party_mode.update_game_camera(1.0),
	})
	if game_mode.clock != null:
		game_mode.clock.level_changed.connect(func(_lvl: int, sc: float) -> void: clock_rate = sc)


## the site's map at full size on M (krator/region_map.gd finds this): the camera's in dev mode, the party's in game mode
func region_map_source() -> RefCounted:
	var s: RefCounted = (load("res://krator/region_map_source.gd") as GDScript).call("from_ui", host_ui)
	if s != null and game_mode != null and party_mode != null:
		s.set("game_fn", Callable(game_mode, "is_game"))
		s.set("go_fn", Callable(party_mode, "map_go"))
		s.set("viewer_fn", func() -> Array:
			if game_mode.is_game():
				return party_mode.call("map_viewer")
			return [host_ui.minimap.viewer_xz, host_ui.minimap.viewer_dir])
	return s


func _refresh_poly_detail() -> void:
	if host_ui == null:
		return
	if _poly_pts.is_empty():
		host_ui.set_detail_text("POLYGON & DISTANCE MEASURE (Shift+P)", "Click 3D surfaces to add vertices and measure span & area.", true)
		return
	var perim: float = 0.0
	for i: int in range(1, _poly_pts.size()):
		perim += _poly_pts[i - 1].distance_to(_poly_pts[i])
	var area: float = 0.0
	if _poly_pts.size() >= 3:
		for i: int in range(_poly_pts.size()):
			var a: Vector3 = _poly_pts[i]
			var b: Vector3 = _poly_pts[(i + 1) % _poly_pts.size()]
			area += a.x * b.z - b.x * a.z
		area = absf(area) * 0.5
	host_ui.set_detail_text(
		"POLYGON & DISTANCE MEASURE (%d pts)" % _poly_pts.size(),
		"Chain length: %.1f m   |   Footprint area: %.1f m²" % [perim, area],
		true
	)


func _find_walkable_surface_under(probe: Vector3) -> Vector3:
	if get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		var excl := [walker.get_rid()] if walker != null else []
		var q := PhysicsRayQueryParameters3D.create(probe + Vector3(0.0, 4.0, 0.0), Vector3(probe.x, -450.0, probe.z))
		q.exclude = excl
		var hit := sp.intersect_ray(q)
		if not hit.is_empty():
			return (hit["position"] as Vector3) + Vector3(0.0, 1.02, 0.0)
	return Vector3(probe.x, height_at(probe.x, probe.z) + 1.02, probe.z)


func _set_walk_mode(on: bool, snap_under_camera: bool = false) -> void:
	if not on and not _mounted_beast.is_empty():
		dismount_host_beast()
	walk_mode = on
	if walk_mode and walker != null and cam != null:
		if snap_under_camera:
			walker.global_position = _find_walkable_surface_under(cam.global_position)
		walker.velocity = Vector3.ZERO
		_vel_y = 0.0
	if avatar_rig != null:
		avatar_rig.visible = (game_mode == null or game_mode.is_dev()) and walk_mode and (not first_person)


func _set_first_person(on: bool) -> void:
	first_person = on
	if avatar_rig != null:
		avatar_rig.visible = (game_mode == null or game_mode.is_dev()) and walk_mode and (not first_person)


func _pose_camera_look(eye_p: Vector3, target_p: Vector3) -> void:
	if not _mounted_beast.is_empty():
		dismount_host_beast()
	walk_mode = false
	if avatar_rig != null:
		avatar_rig.visible = false
	cam.global_position = eye_p
	cam.look_at(target_p, Vector3.UP)
	var rot: Vector3 = cam.rotation
	pitch = rot.x
	yaw = rot.y


func jump_to_poi_dict(poi: Dictionary) -> void:
	if poi.has("eye") and poi.has("target"):
		_pose_camera_look(poi["eye"] as Vector3, poi["target"] as Vector3)
	if poi.has("walk_pos") and walker != null:
		walker.global_position = poi["walk_pos"] as Vector3
		walker.velocity = Vector3.ZERO
	if bool(poi.get("walk", false)) and _batch_idx < 0 and _shot_path == "":
		_set_walk_mode(true, not poi.has("walk_pos"))


func jump_to_poi_by_name(q: String) -> bool:
	var ql: String = q.to_lower().strip_edges()
	for p: Dictionary in poi_list:
		if str(p.get("id", "")).to_lower() == ql or str(p.get("label", "")).to_lower().contains(ql):
			jump_to_poi_dict(p)
			return true
	return false


# ---------------------------------------------------------------------------
# Per-Frame Physics, Simulation, Fauna, Eclipse & Interaction Loop
# ---------------------------------------------------------------------------
func _physics_process(dt: float) -> void:
	if loading:
		return
	if game_mode != null and game_mode.is_game():
		if avatar_rig != null:
			avatar_rig.visible = false
		return
	if not walk_mode or walker == null:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, yaw, false)
		return

	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()

	var running_now: bool = Input.is_key_pressed(KEY_SHIFT)
	if not _mounted_beast.is_empty():
		var climb_k: float = 0.0
		if Input.is_key_pressed(KEY_SPACE):
			climb_k += 1.0
		if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_CTRL):
			climb_k -= 1.0
		_step_mounted_beast(dt, in_vec, climb_k, running_now)
		return

	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish: Vector3 = fwd * in_vec.y + rgt * in_vec.x
	var base_mps: float = float(KGamePace.RUN.get("base", 4.4)) if running_now else KGamePace.WALK_MPS
	var spd: float = base_mps * speed_mult

	if walker.is_on_floor():
		_vel_y = -0.6
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.8
	else:
		_vel_y = maxf(_vel_y - 19.6 * dt, -42.0)

	var horiz_move: Vector3 = wish * spd * dt
	if walker.is_on_floor() and horiz_move.length_squared() > 1e-6:
		var kcol: KinematicCollision3D = walker.move_and_collide(horiz_move, true)
		if kcol != null and kcol.get_normal().y < 0.58:
			var up_xf: Transform3D = walker.global_transform.translated(Vector3(0.0, 0.62, 0.0))
			if not walker.test_move(up_xf, horiz_move):
				walker.global_position.y += 0.42

	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	if avatar_rig != null:
		avatar_rig.sync_walker(dt, true, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, running_now)


func _find_nearest_mountable_beast(pos: Vector3, max_d: float = 5.4) -> Dictionary:
	if fauna_stations == null:
		return {}
	var best: Dictionary = {}
	var best_d: float = max_d
	for mb: Dictionary in fauna_stations.mountable_beasts:
		if bool(mb.get("ridden", false)):
			continue
		var broot: Node3D = mb.get("root") as Node3D
		if broot == null or not is_instance_valid(broot) or not broot.visible:
			continue
		var d: float = broot.global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = mb
	return best


func mount_host_beast(mb: Dictionary) -> bool:
	if mb.is_empty() or not _mounted_beast.is_empty() or walker == null:
		return false
	var broot: Node3D = mb.get("root") as Node3D
	if broot == null or not is_instance_valid(broot):
		return false
	mb["ridden"] = true
	_mounted_beast = mb
	_mount_flying = false
	_mount_bank = 0.0
	walk_mode = true
	first_person = false
	var sp_k: String = str(mb.get("species", "br_ridge_raptor"))
	var mspec: Dictionary = KMount.SPECIES.get(sp_k, {})
	var is_flyer: bool = bool(mb.get("flying", mspec.get("flying", false)))
	tp_dist = maxf(tp_dist, 8.8 if is_flyer else 6.2)
	walker.global_position = broot.global_position + Vector3(0.0, 0.92, 0.0)
	walker.velocity = Vector3.ZERO
	yaw = wrapf(broot.rotation.y - PI, -PI, PI)
	_step_mounted_beast(0.016, Vector2.ZERO, 0.0, false)
	if _interact_hud != null:
		var sp_lbl: String = str(mspec.get("name", sp_k.replace("br_", "").replace("_", " "))).capitalize()
		_interact_hud.show_toast("Mounted %s" % sp_lbl, "Hold [Space] to take wing & climb · [Q/Ctrl] descend · [E] dismount." if is_flyer else "Use [WASD + Shift] to ride · [Space] leap · [E] dismount.", 4.2)
	return true


func dismount_host_beast() -> bool:
	if _mounted_beast.is_empty():
		return false
	var mb: Dictionary = _mounted_beast
	_mounted_beast = {}
	_mount_flying = false
	_mount_bank = 0.0
	mb["ridden"] = false
	var broot: Node3D = mb.get("root") as Node3D
	if broot != null and is_instance_valid(broot) and walker != null:
		var land_p: Vector3 = _find_walkable_surface_under(walker.global_position + Vector3(0.0, 1.8, 0.0))
		broot.global_position = land_p - Vector3(0.0, 1.02, 0.0)
		broot.rotation = Vector3(0.0, wrapf(yaw + PI, -PI, PI), 0.0)
		mb["home_pos"] = broot.position
		mb["home_yaw"] = broot.rotation.y
		mb["fixed_deck"] = absf(broot.position.y - height_at(broot.position.x, broot.position.z)) > 1.2
		walker.global_position = land_p + Vector3(cos(yaw) * 1.85, 0.0, -sin(yaw) * 1.85)
		walker.velocity = Vector3.ZERO
	if avatar_rig != null and avatar_rig.fig != null:
		avatar_rig.current_clip = ""
		avatar_rig.fig.seat_legs("")
	return true


func step_host_flight(dt: float, forward_in: float = 1.0, climb_in: float = 0.0, turn_in: float = 0.0) -> void:
	if _mounted_beast.is_empty():
		return
	_step_mounted_beast(dt, Vector2(turn_in, forward_in), climb_in, true)


func _step_mounted_beast(dt: float, in_vec: Vector2, climb_cmd: float, running_now: bool) -> void:
	var broot: Node3D = _mounted_beast.get("root") as Node3D
	if broot == null or not is_instance_valid(broot) or walker == null:
		_mounted_beast = {}
		return
	var sp_k: String = str(_mounted_beast.get("species", "br_ridge_raptor"))
	var mspec: Dictionary = KMount.SPECIES.get(sp_k, {})
	var saddle_y: float = float(mspec.get("saddle_y", 1.55))
	var saddle_z: float = float(mspec.get("saddle_z", 0.0))
	var is_flyer: bool = bool(_mounted_beast.get("flying", mspec.get("flying", false)))

	if absf(in_vec.x) > 0.05:
		yaw -= in_vec.x * 1.55 * dt
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish: Vector3 = fwd * in_vec.y + rgt * (in_vec.x * 0.35)
	var fly_pitch: float = 0.0

	if is_flyer:
		if not _mount_flying and climb_cmd > 0.1:
			_mount_flying = true
			walker.global_position.y += 0.75
			_vel_y = 9.5 * speed_mult
		if _mount_flying:
			var air_spd: float = (26.0 if running_now else 16.5) * speed_mult
			var look_fwd := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()
			var thrust_f: float = in_vec.y if absf(in_vec.y) > 0.05 else 0.45
			var v3: Vector3 = look_fwd * (thrust_f * air_spd) + rgt * (in_vec.x * air_spd * 0.35)
			v3.y += climb_cmd * 11.5 * speed_mult
			_vel_y = v3.y
			walker.velocity = v3
			walker.move_and_slide()
			if walker.is_on_floor() and climb_cmd <= 0.0 and v3.y <= 0.5:
				_mount_flying = false
				_vel_y = -0.5
			_mount_bank = lerpf(_mount_bank, clampf(-in_vec.x * 0.38, -0.40, 0.40), clampf(dt * 6.0, 0.0, 1.0))
			fly_pitch = clampf(-v3.y * 0.018, -0.28, 0.24)
		else:
			var deck_spd: float = (5.0 if running_now else 2.8) * speed_mult
			_vel_y = -0.6 if walker.is_on_floor() else maxf(_vel_y - 14.0 * dt, -28.0)
			walker.velocity = Vector3(wish.x * deck_spd, _vel_y, wish.z * deck_spd)
			walker.move_and_slide()
			_mount_bank = lerpf(_mount_bank, 0.0, clampf(dt * 8.0, 0.0, 1.0))
	else:
		var g_d: Dictionary = KMount.gait(sp_k)
		# (the registry's pace for the beast; one it has none for walks at its own stride and runs at twice that)
		var own_ms: float = float((_mounted_beast.get("rec", {}) as Dictionary).get("stride_mps", 1.4))
		var g_spd: float = float(g_d.get("run_ms" if running_now else "walk_ms", own_ms * (2.0 if running_now else 1.0))) * speed_mult
		if walker.is_on_floor():
			_vel_y = -0.6
			if climb_cmd > 0.1:
				_vel_y = 8.4
		else:
			_vel_y = maxf(_vel_y - 19.6 * dt, -42.0)
		walker.velocity = Vector3(wish.x * g_spd, _vel_y, wish.z * g_spd)
		walker.move_and_slide()
		_mount_bank = 0.0

	var beast_yaw: float = wrapf(yaw + PI, -PI, PI)
	var rig_fwd := Vector3(sin(beast_yaw), 0.0, cos(beast_yaw))
	broot.global_position = walker.global_position - Vector3(0.0, 0.90, 0.0) - rig_fwd * saddle_z
	broot.rotation = Vector3(fly_pitch, beast_yaw, _mount_bank)

	var frec: Dictionary = _mounted_beast.get("rec", {})
	var ap: AnimationPlayer = frec.get("anim_player") as AnimationPlayer
	if ap != null:
		var h_spd: float = Vector2(walker.velocity.x, walker.velocity.z).length()
		var want_c: String = str(frec.get("idle_clip", "idle"))
		if is_flyer and _mount_flying:
			want_c = "fly_flap" if (climb_cmd > 0.1 or running_now) and ap.has_animation("fly_flap") else ("fly_soar" if ap.has_animation("fly_soar") else "fly_flap")
		elif h_spd > 0.35:
			want_c = ("fly_flap" if ap.has_animation("fly_flap") else str(frec.get("move_clip", "walk"))) if is_flyer else ("run" if running_now and ap.has_animation("run") else str(frec.get("move_clip", "walk")))
		if ap.has_animation(want_c) and ap.current_animation != want_c:
			ap.play(want_c, 0.2)
		ap.speed_scale = 1.25 if (is_flyer and _mount_flying and want_c == "fly_flap") else 1.0
		if not is_flyer and h_spd > 0.35:
			# (its feet go at the pace of the ground)
			var clip_ms: float = KBeast.walk_clip_ms(sp_k, float(frec.get("stride_mps", 1.4)))
			if want_c == "run" and KBeast.run_clip_ms(sp_k) > 0.0:
				clip_ms = KBeast.run_clip_ms(sp_k)
			ap.speed_scale = clampf(h_spd / clip_ms, 0.3, 2.0)
		ap.advance(clampf(dt, 0.0, 0.05))

	if avatar_rig != null:
		avatar_rig.sync_mounted(dt, first_person, beast_yaw, saddle_y, fly_pitch, _mount_bank)


func _process(dt: float) -> void:
	if loading:
		return

	var sim_dt: float = clampf(dt, 0.0, 0.05)
	_atm_clock += sim_dt * clampf(clock_rate, 0.25, 4.0)

	# 1. Advance World Clock & Gas-Giant Eclipse (identical in both Dev & Game Mode!)
	if sky != null and clock_rate > 0.0 and _batch_idx < 0 and _shot_path == "":
		var dh: float = (24.0 * sim_dt * clock_rate) / maxf(60.0, sky.day_seconds)
		sky.hour += dh
		while sky.hour >= 24.0:
			sky.hour -= 24.0
			sky.day += 1.0
		sky._t = _atm_clock
		if absf(sky.hour - _last_sky_update_h) > 0.0005 or absf(sky.day - _last_sky_update_d) > 0.0001:
			_last_sky_update_h = sky.hour
			_last_sky_update_d = sky.day
			_sync_sky_and_eclipse(dh * 60.0)

	var active_cam: Camera3D = (party_mode.party_cam if (game_mode != null and game_mode.is_game() and party_mode != null) else cam)
	var viewer_pos: Vector3 = active_cam.global_position if active_cam != null else Vector3.ZERO
	if rain_particles != null and active_cam != null and rain_particles.emitting:
		rain_particles.global_position = active_cam.global_position + Vector3(0.0, 14.0, 0.0)
	if spore_particles != null and active_cam != null:
		spore_particles.global_position = active_cam.global_position + Vector3(0.0, 1.5, 0.0)
	if (game_mode == null or game_mode.is_dev()) and walk_mode and walker != null:
		viewer_pos = walker.global_position

	var sun_alt: float = _current_sun_alt_rad()

	# 2. Step Ferry, Working Trunk Lifts, Doors, Lighting, Fauna & Hero Stations
	if terrain_trees != null:
		terrain_trees.step_ferry(sim_dt)
	if arch_builder != null:
		arch_builder.step_architecture(sim_dt, viewer_pos, sun_alt, _atm_clock, lighting_mode == "off")
	if coterie_village != null:
		coterie_village.call("step_village", sim_dt, viewer_pos, sun_alt, lighting_mode == "off")
	if fauna_stations != null:
		fauna_stations.step_all(sim_dt, viewer_pos, sun_alt, _eclipse_factor)
		var work_hrs: bool = sky.hour >= 6.5 and sky.hour < 20.5
		for stn: Node3D in fauna_stations.stations:
			if stn != null and is_instance_valid(stn) and stn.global_position.distance_to(viewer_pos) < 135.0:
				stn.set("occupied", work_hrs)
				stn.call("step_station", sim_dt)

	# 3. Step `4,000`-Resident Sim Layer & High Council / Party Layer (mode-invariant!)
	var cur_sim_min: float = (sky.day * 1440.0 + sky.hour * 60.0) if sky != null else 600.0
	var prev_sim_min: float = sim_layer.clock_min if sim_layer != null else cur_sim_min
	if sim_layer != null:
		sim_layer.step_frame(sim_dt, cur_sim_min, viewer_pos)
	if nomad_camp != null:
		var camp_dt_m: float = clampf(cur_sim_min - prev_sim_min, 0.0, 30.0)
		nomad_camp.step_camp_sim(camp_dt_m)
		nomad_camp.step_camp_visual(sim_dt, viewer_pos)
	if party_mode != null:
		if game_mode != null and game_mode.is_game():
			party_mode.step(sim_dt, cur_sim_min)
		else:
			party_mode.step_politics(cur_sim_min)

	# 4. Mode-specific Camera & HUD Updates
	if game_mode != null and game_mode.is_game():
		if party_mode != null:
			party_mode.update_game_camera(sim_dt)
	else:
		_update_dev_camera(sim_dt)
		_slow_tick_acc += sim_dt
		if _slow_tick_acc >= 0.12:
			_slow_tick_acc = 0.0
			_update_dev_hud_and_prompts(viewer_pos)

	# 5. Batch / Single Screenshot Capture
	if _shot_path != "" or _batch_idx >= 0:
		_shot_frames += 1
		var wait_n: int = int((_batch_jobs[_batch_idx] as Dictionary).get("wait", 14)) if (_batch_idx >= 0 and _batch_idx < _batch_jobs.size()) else 14
		if _shot_frames >= wait_n:
			_capture_current_shot()


func _update_dev_camera(dt: float) -> void:
	if cam == null:
		return
	if walk_mode and walker != null:
		var ride_lift_y: float = 0.0
		if not _mounted_beast.is_empty():
			var msp_c: Dictionary = KMount.SPECIES.get(str(_mounted_beast.get("species", "")), {})
			ride_lift_y = maxf(0.0, float(msp_c.get("saddle_y", 1.55)) - 0.55)
		var head_p: Vector3 = walker.global_position + Vector3(0.0, 1.62 + ride_lift_y, 0.0)
		if first_person:
			cam.global_position = head_p
			cam.rotation = Vector3(pitch, yaw, 0.0)
		else:
			var back_d := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
			cam.global_position = head_p + back_d * tp_dist
			cam.rotation = Vector3(pitch, yaw, 0.0)
	elif _batch_idx < 0 and _shot_path == "" and not _perf_running:
		var focus_o: Control = get_viewport().gui_get_focus_owner() if get_viewport() != null else null
		if focus_o is LineEdit or focus_o is TextEdit:
			return
		# Arrow-key yaw/pitch look so trackpads or keyboard-only navigation rotate the camera smoothly
		var turn_s: float = 1.65 * dt
		if Input.is_key_pressed(KEY_LEFT):
			yaw += turn_s
		if Input.is_key_pressed(KEY_RIGHT):
			yaw -= turn_s
		if Input.is_key_pressed(KEY_UP):
			pitch = clampf(pitch + turn_s * 0.78, -1.45, 1.45)
		if Input.is_key_pressed(KEY_DOWN):
			pitch = clampf(pitch - turn_s * 0.78, -1.45, 1.45)

		var fly := Vector3.ZERO
		var cb: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
		if Input.is_key_pressed(KEY_W):
			fly += -cb.z
		if Input.is_key_pressed(KEY_S):
			fly += cb.z
		if Input.is_key_pressed(KEY_A):
			fly += -cb.x
		if Input.is_key_pressed(KEY_D):
			fly += cb.x
		if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE):
			fly += Vector3.UP
		if Input.is_key_pressed(KEY_Q):
			fly += Vector3.DOWN
		if fly.length_squared() > 0.001:
			var boost: float = 3.2 if Input.is_key_pressed(KEY_SHIFT) else (0.30 if Input.is_key_pressed(KEY_CTRL) else 1.0)
			cam.global_position += fly.normalized() * (48.0 * speed_mult * boost * dt)
		cam.rotation = Vector3(pitch, yaw, 0.0)


func _update_dev_hud_and_prompts(viewer_pos: Vector3) -> void:
	if host_ui != null and not _cli_hide_ui:
		host_ui.sync_standalone_state("MAV'S REFUGE (-1,463 m · 1.92 atm)", sky.hour, clock_rate, sdfgi_on, has_pin)
		host_ui._syncing = true
		if host_ui.btn_walk != null:
			host_ui.btn_walk.button_pressed = walk_mode
			host_ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
		if host_ui.btn_fp != null:
			host_ui.btn_fp.disabled = not walk_mode
			host_ui.btn_fp.button_pressed = first_person
			host_ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
		host_ui._syncing = false
		var gy: float = height_at(cam.global_position.x, cam.global_position.z)
		var cam_asl: float = MavsRefugeLayout.SITE_ELEV_ASL + cam.global_position.y
		var ecl_txt: String = " | ECLIPSE %.0f%%" % (_eclipse_factor * 100.0) if _eclipse_factor > 0.05 else ""
		var extra_s: String = "ASL: %.1f m (flr %+.1f m)%s | Pop: %d" % [
			cam_asl, gy, ecl_txt, int(sim_layer.metrics.get("population", 4000)) if sim_layer != null else 0
		]
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, gy, pin_pos if has_pin else null, extra_s)
		if host_ui.minimap_open and host_ui.minimap != null:
			var cf: Vector3 = -cam.global_transform.basis.z
			host_ui.minimap.set_viewer(Vector2(cam.global_position.x, cam.global_position.z), Vector2(cf.x, cf.z))
			host_ui.minimap.set_pin(has_pin, Vector2(pin_pos.x, pin_pos.z))

	if _interact_hud == null or _cli_hide_ui or not walk_mode:
		if _interact_hud != null:
			_interact_hud.set_prompt("")
		return

	if not _mounted_beast.is_empty():
		var m_sp: String = str(_mounted_beast.get("species", "br_ridge_raptor"))
		var m_nm: String = str((KMount.SPECIES.get(m_sp, {}) as Dictionary).get("name", m_sp.replace("br_", "").replace("_", " "))).capitalize()
		if bool(_mounted_beast.get("flying", false)):
			_interact_hud.set_prompt("Space: Fly Up · Q/Ctrl: Descend · WASD+Shift: Soar · [E] Dismount", "Riding %s" % m_nm)
		else:
			_interact_hud.set_prompt("WASD+Shift: Gallop · Space: Leap · [E] Dismount", "Riding %s" % m_nm)
		return

	var near_mount: Dictionary = _find_nearest_mountable_beast(viewer_pos, 5.4)
	if not near_mount.is_empty():
		var nm_sp: String = str(near_mount.get("species", "br_ridge_raptor"))
		var nm_lbl: String = str((KMount.SPECIES.get(nm_sp, {}) as Dictionary).get("name", nm_sp.replace("br_", "").replace("_", " "))).capitalize()
		var fly_hint: String = " & Take Wing (Space)" if bool(near_mount.get("flying", false)) else ""
		_interact_hud.set_prompt("Mount %s%s [E]" % [nm_lbl, fly_hint], "Saddled Beast Rider Steed")
		return

	# Check Working Elevators FIRST (`9.5 m` radius) so the Nomad Moot Envoy Lift is 100% operable right inside the Moot gateway!
	var near_lift: int = _find_nearest_lift_stop(viewer_pos, 9.5)
	if near_lift >= 0 and arch_builder != null:
		var lr_p: Dictionary = arch_builder.lifts_runtime[near_lift]
		var cage_dy_p: float = absf(float(lr_p["cur_y"]) - viewer_pos.y)
		if cage_dy_p <= 2.8:
			var stops_p: Array = lr_p["stops"]
			var go_up_p: bool = viewer_pos.y < float(lr_p["y0"]) + 8.0
			var dest_lbl: String = str((stops_p[stops_p.size() - 1 if go_up_p else 0] as Dictionary)["label"])
			_interact_hud.set_prompt("Board & Ride %s to %s [E]" % [("Up" if go_up_p else "Down"), dest_lbl], str(lr_p["name"]))
		else:
			_interact_hud.set_prompt("Summon Elevator Cage [E]", str(lr_p["name"]))
		return

	if nomad_camp != null and nomad_camp.is_viewer_in_campground(viewer_pos, 48.0):
		_interact_hud.set_prompt("Open Caravan Trade & Nomad Diplomacy [E / N]", "Maab-Nda Khaan-Kamp Moot Grounds")
		return

	var fwd_xz := Vector2(-sin(yaw), -cos(yaw)).normalized()
	if fauna_stations != null:
		var rig: Node3D = KratorHeroStationRig.find_nearest_interactable(fauna_stations.stations, viewer_pos, 4.8, fwd_xz)
		if rig != null:
			_interact_hud.set_prompt(str(rig.get("prompt")), str(rig.get("title")))
			return

	var near_stall: Dictionary = _find_nearest_market_stall(viewer_pos, 3.6)
	if not near_stall.is_empty():
		var g_nm: String = str(near_stall.get("good", "silk_cloth")).replace("_", " ")
		_interact_hud.set_prompt("Barter 2 kg %s" % g_nm, "Mav's Crown Confederacy Market")
		return

	_interact_hud.set_prompt("")


func _find_nearest_lift_stop(pos: Vector3, max_d: float) -> int:
	if arch_builder == null:
		return -1
	var best_i: int = -1
	var best_d: float = max_d
	for li: int in range(arch_builder.lifts_runtime.size()):
		var lr: Dictionary = arch_builder.lifts_runtime[li]
		var d_xz: float = Vector2(pos.x - float(lr["x"]), pos.z - float(lr["z"])).length()
		if d_xz < best_d:
			best_d = d_xz
			best_i = li
	return best_i


func _find_nearest_market_stall(pos: Vector3, max_d: float) -> Dictionary:
	if interiors == null:
		return {}
	var best: Dictionary = {}
	var best_d: float = max_d
	for ms: Dictionary in interiors.market_stalls:
		if float(ms.get("stock_kg", 0.0)) < 2.0:
			continue
		var d: float = (ms["pos"] as Vector3).distance_to(pos)
		if d < best_d:
			best_d = d
			best = ms
	return best


func _trigger_context_interact() -> void:
	if not _mounted_beast.is_empty():
		dismount_host_beast()
		return
	var viewer_pos: Vector3 = walker.global_position if (walk_mode and walker != null) else cam.global_position
	var near_mb: Dictionary = _find_nearest_mountable_beast(viewer_pos, 5.4)
	if not near_mb.is_empty():
		mount_host_beast(near_mb)
		return
	var fwd_xz := Vector2(-sin(yaw), -cos(yaw)).normalized()

	# 0. Summon OR Board & Ride nearest Working Canopy / Nomad Moot Elevator (`9.5 m` reach)!
	var li: int = _find_nearest_lift_stop(viewer_pos, 9.5)
	if li >= 0 and arch_builder != null:
		var lr: Dictionary = arch_builder.lifts_runtime[li]
		var stops: Array = lr["stops"]
		var cage_dy: float = absf(float(lr["cur_y"]) - viewer_pos.y)
		if cage_dy <= 2.8:
			# Cage is at viewer's level -> step onto the AnimatableBody3D cage if on the dock & ride to the opposite stop!
			var go_up: bool = viewer_pos.y < float(lr["y0"]) + 8.0
			var dest_si: int = (stops.size() - 1) if go_up else 0
			var d_xz_c: float = Vector2(viewer_pos.x - float(lr["x"]), viewer_pos.z - float(lr["z"])).length()
			if walk_mode and walker != null and d_xz_c > 1.9:
				walker.global_position = Vector3(float(lr["x"]), float(lr["cur_y"]) + 1.05, float(lr["z"]))
				walker.velocity = Vector3.ZERO
			lr["target_idx"] = dest_si
			lr["state"] = "moving"
			lr["dwell_t"] = 0.0
			lr["player_dispatch"] = true
			if _interact_hud != null:
				var dest_d: Dictionary = stops[dest_si]
				_interact_hud.show_toast(str(lr["name"]), "Riding %s to %s (%+.0f m)." % [("up" if go_up else "down"), str(dest_d["label"]), float(dest_d["y"])], 4.5)
		else:
			var best_si: int = 0
			var best_dy: float = 1e9
			for si: int in range(stops.size()):
				var sy: float = float((stops[si] as Dictionary)["y"])
				var dy: float = absf(sy - viewer_pos.y)
				if dy < best_dy:
					best_dy = dy
					best_si = si
			lr["target_idx"] = best_si
			lr["state"] = "moving"
			lr["dwell_t"] = 0.0
			lr["player_dispatch"] = true
			if _interact_hud != null:
				_interact_hud.show_toast(str(lr["name"]), "Summoning elevator cage to %s (%+.0f m)." % [str((stops[best_si] as Dictionary)["label"]), float((stops[best_si] as Dictionary)["y"])], 4.0)
		return

	# 1. Nomadic Clan-Moot Campground Caravan Broker & Diplomacy Panel!
	if nomad_camp != null and nomad_camp.is_viewer_in_campground(viewer_pos, 48.0):
		nomad_camp.toggle_diplomacy_panel(true)
		return

	# 2. Interactive Hero Mechanical Station (`9` animated rigs)
	if fauna_stations != null:
		var res_st: Dictionary = fauna_stations.try_interact_station(viewer_pos, fwd_xz, _interact_hud)
		if not res_st.is_empty():
			return

	# 3. Toggle nearest Swinging Door (Canopy, Ground Precincts, Geomancer Enclave & Coterie Village!)
	if arch_builder != null:
		if not KratorKitDoors.toggle_nearest(arch_builder.canopy_door_rig, viewer_pos, 4.2).is_empty():
			return
		if arch_builder.ground_br_city != null and arch_builder.ground_br_city.has_meta("door_rig"):
			if not KratorKitDoors.toggle_nearest(arch_builder.ground_br_city.get_meta("door_rig") as Dictionary, viewer_pos, 4.2).is_empty():
				return
		if arch_builder.geomancer_oil_city != null and arch_builder.geomancer_oil_city.has_meta("door_rig"):
			if not KratorKitDoors.toggle_nearest(arch_builder.geomancer_oil_city.get_meta("door_rig") as Dictionary, viewer_pos, 4.2).is_empty():
				return
	if coterie_village != null and coterie_village.get("iziz_city_node") != null and (coterie_village.get("iziz_city_node") as Node3D).has_meta("door_rig"):
		if not KratorKitDoors.toggle_nearest((coterie_village.get("iziz_city_node") as Node3D).get_meta("door_rig") as Dictionary, viewer_pos, 4.2).is_empty():
			return

	# 4. Market Stall Barter (`0.00000` conservation residual!)
	var ms: Dictionary = _find_nearest_market_stall(viewer_pos, 3.8)
	if not ms.is_empty() and sim_layer != null:
		var buy_res: Dictionary = sim_layer.player_buy_from_market(str(ms["good"]), 2.0)
		if bool(buy_res.get("ok", false)) and _interact_hud != null:
			_interact_hud.show_toast(
				"Confederacy Market Barter",
				"Purchased 2.0 kg %s for %.2f Talents." % [str(ms["good"]).replace("_", " "), float(buy_res["cost_talents"])],
				4.5
			)
		return


func _populate_minimap() -> void:
	if host_ui == null or host_ui.minimap == null or layout == null:
		return
	var mm: KratorMinimap = host_ui.minimap
	mm.set_frame(-1180.0, 1180.0, -980.0, 980.0)
	var mid_wl: float = layout.river_level(layout.river_len * 0.5)
	mm.build_relief_from_callable(func(x: float, z: float) -> float: return layout.terrain_h(x, z), mid_wl, 96, true)
	for i: int in range(0, layout.river_pts.size() - 2, 2):
		mm.add_strip(layout.river_pts[i], layout.river_pts[i + 2], 32.0, {"tag": "water", "name": "Béesh Baatar River", "y": 0.2})
	for tr_g: Dictionary in layout.ground_trails:
		var pts_g: Array = tr_g["pts"]
		for k_t: int in range(pts_g.size() - 1):
			mm.add_strip(pts_g[k_t] as Vector2, pts_g[k_t + 1] as Vector2, 8.0, {"tag": "road", "name": str(tr_g["name"]), "y": 0.5})
	for br: Dictionary in layout.bridges:
		var ha: Dictionary = br["a"]; var hb: Dictionary = br["b"]
		mm.add_strip(Vector2(float(ha["x"]), float(ha["z"])), Vector2(float(hb["x"]), float(hb["z"])), 4.5, {"tag": "road", "name": "Canopy Rope Bridge", "y": 4.0})
	for pl: Dictionary in layout.plats:
		var is_m: bool = bool(pl.get("main", false)) or str(pl.get("kind", "")) == "council"
		mm.add_disc(float(pl["x"]), float(pl["z"]), float(pl["R"]), {"tag": "site" if is_m else "building", "name": str(pl["name"]), "y": 6.0 if is_m else 3.0})
	if not layout.nomad_campground.is_empty():
		var ncp: Vector3 = layout.nomad_campground["pos"]
		mm.add_disc(ncp.x, ncp.z, 42.0, {"tag": "site", "name": "Nomadic Clan-Moot Campground", "y": 5.5})
		mm.add_label(ncp.x, ncp.z, "Nomad Moot")
	if not layout.geomancer_enclave.is_empty():
		var gep: Vector3 = layout.geomancer_enclave["pos"]
		mm.add_disc(gep.x, gep.z, 54.0, {"tag": "site", "name": "Yuni Oil Lease IV", "y": 5.0})
		mm.add_label(gep.x, gep.z, "Oil Enclave")
	if not layout.izani_village.is_empty():
		var ivp: Vector3 = layout.izani_village["pos"]
		var iop: Vector3 = layout.izani_village["orchard_pos"]
		var iqp: Vector3 = layout.izani_village["quay_pos"]
		mm.add_disc(ivp.x, ivp.z, 52.0, {"tag": "site", "name": "Mav's Coterie (Quetzal-Izani Village)", "y": 5.2})
		mm.add_disc(iop.x, iop.z, 36.0, {"tag": "building", "name": "Coterie Orchards & Farms", "y": 4.2})
		mm.add_disc(iqp.x, iqp.z, 18.0, {"tag": "site", "name": "Coterie Canoe Quay", "y": 4.8})
		mm.add_label(ivp.x, ivp.z, "Mav's Coterie")
	for lf_mm: Dictionary in layout.lifts:
		if bool(lf_mm.get("is_nomad_lift", false)):
			mm.add_disc(float(lf_mm["x"]), float(lf_mm["z"]), 12.0, {"tag": "site", "name": "Nomad Moot Envoy Lift", "y": 6.5})
			mm.add_label(float(lf_mm["x"]), float(lf_mm["z"]), "Moot Lift")
	mm.add_label(float(layout.crown_plat["x"]), float(layout.crown_plat["z"]), "Mav's Crown")
	if host_ui.minimap_title != null:
		host_ui.minimap_title.text = "MAP — MAV'S REFUGE"


func _release_ui_focus_for_3d() -> void:
	if get_viewport() == null:
		return
	var fo: Control = get_viewport().gui_get_focus_owner()
	if fo != null and not (fo is LineEdit or fo is TextEdit):
		fo.release_focus()


func _set_drag_mouse_capture(active: bool) -> void:
	if active:
		if not _mouse_captured_for_drag and DisplayServer.get_name() != "headless":
			_drag_saved_mouse_pos = get_viewport().get_mouse_position()
			_mouse_captured_for_drag = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		if _mouse_captured_for_drag:
			_mouse_captured_for_drag = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if DisplayServer.get_name() != "headless" and get_viewport() != null:
				get_viewport().warp_mouse(_drag_saved_mouse_pos)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_rmb_down = false
		_lmb_down = false
		_lmb_dragged = false
		_mmb_down = false
		_set_drag_mouse_capture(false)


func _is_gui_capturing_pointer() -> bool:
	if get_viewport() == null:
		return false
	var hov: Control = get_viewport().gui_get_hovered_control()
	if hov == null:
		return false
	var cur: Node = hov
	while cur != null:
		if cur is Control and not (cur as Control).visible:
			return false
		if cur is BaseButton or cur is Range or cur is LineEdit or cur is TextEdit or cur is ItemList or cur is ScrollBar or cur is OptionButton or cur is KratorMinimap:
			return true
		if cur is PanelContainer and (cur as Control).visible and (cur as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return true
		cur = cur.get_parent()
	return false


func _dolly_wheel_at(screen_pos: Vector2, zoom_in: bool, fast: bool) -> void:
	if walk_mode:
		var step_tp: float = (2.4 if fast else 1.1) * (-1.0 if zoom_in else 1.0)
		if first_person and not zoom_in:
			_set_first_person(false)
			tp_dist = 3.2
		elif not first_person:
			tp_dist = clampf(tp_dist + step_tp, 1.6, 20.0)
			if zoom_in and tp_dist <= 1.7:
				_set_first_person(true)
		return
	if cam == null:
		return
	if get_world_3d() != null and cam.is_inside_tree():
		var ro: Vector3 = cam.project_ray_origin(screen_pos)
		var rd: Vector3 = cam.project_ray_normal(screen_pos)
		var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * 2400.0)
		if walker != null:
			q.exclude = [walker.get_rid()]
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var delta: Vector3 = (hit["position"] as Vector3) - cam.global_position
			var dlen: float = delta.length()
			var k: float = 0.32 if fast else 0.17
			if zoom_in:
				if dlen > 1.8:
					cam.global_position += delta * k
			else:
				cam.global_position -= delta * k
			return
	var step_d: float = (36.0 if fast else 14.0) * speed_mult * (1.0 if zoom_in else -1.0)
	cam.global_position += (-cam.global_transform.basis.z) * step_d


func _input(ev: InputEvent) -> void:
	if loading:
		return
	if game_mode != null and game_mode.is_game():
		if _mouse_captured_for_drag:
			_rmb_down = false
			_lmb_down = false
			_lmb_dragged = false
			_mmb_down = false
			_set_drag_mouse_capture(false)
		return

	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if not mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT and _rmb_down:
				_rmb_down = false
				if not _mmb_down and not (_lmb_down and _lmb_dragged):
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_MIDDLE and _mmb_down:
				_mmb_down = false
				if not _rmb_down and not (_lmb_down and _lmb_dragged):
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_LEFT and _lmb_down:
				var was_lmb_drag: bool = _lmb_dragged
				_lmb_down = false
				_lmb_dragged = false
				if not _rmb_down and not _mmb_down:
					_set_drag_mouse_capture(false)
				# Single-click Cursor Tool (`pin`, `poly`, `inspect`) & `KratorSelectionStatus` inspection!
				if not was_lmb_drag and not mb.double_click and host_ui != null and cam != null and cam.is_inside_tree() and get_world_3d() != null:
					var ro_s: Vector3 = cam.project_ray_origin(mb.position)
					var rd_s: Vector3 = cam.project_ray_normal(mb.position)
					var q_s := PhysicsRayQueryParameters3D.create(ro_s, ro_s + rd_s * 1200.0)
					if walker != null:
						q_s.exclude = [walker.get_rid()]
					var h_s: Dictionary = get_world_3d().direct_space_state.intersect_ray(q_s)
					if not h_s.is_empty():
						var hp_s: Vector3 = h_s["position"] as Vector3
						if host_ui.active_tool == "pin":
							pin_pos = hp_s
							has_pin = true
							host_ui._last_pin_pos = pin_pos
						elif host_ui.active_tool == "poly":
							_poly_pts.append(hp_s)
							_refresh_poly_detail()
						elif sim_layer != null:
							var sdata: Dictionary = sim_layer.build_selection_status_at(hp_s)
							if not sdata.is_empty():
								host_ui.show_selection_status(sdata)
			return

		if _is_gui_capturing_pointer():
			return

		_release_ui_focus_for_3d()
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_rmb_down = true
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_mmb_down = true
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.double_click and cam != null and cam.is_inside_tree() and get_world_3d() != null:
				var ro_d: Vector3 = cam.project_ray_origin(mb.position)
				var rd_d: Vector3 = cam.project_ray_normal(mb.position)
				var q_d := PhysicsRayQueryParameters3D.create(ro_d, ro_d + rd_d * 2400.0)
				if walker != null:
					q_d.exclude = [walker.get_rid()]
				var h_d: Dictionary = get_world_3d().direct_space_state.intersect_ray(q_d)
				if not h_d.is_empty():
					pin_pos = h_d["position"] as Vector3
					has_pin = true
					if mb.shift_pressed and walker != null:
						walker.global_position = pin_pos + Vector3(0.0, 1.05, 0.0)
						_set_walk_mode(true, false)
				_lmb_down = false
				_lmb_dragged = false
			else:
				_lmb_down = true
				_lmb_press_pos = mb.position
				_lmb_dragged = false
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_dolly_wheel_at(mb.position, mb.button_index == MOUSE_BUTTON_WHEEL_UP, mb.shift_pressed)
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _lmb_down and not _lmb_dragged and mm.position.distance_to(_lmb_press_pos) > 4.0:
			_lmb_dragged = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		if (_mmb_down or (_rmb_down and mm.shift_pressed)) and not walk_mode and cam != null:
			var cb: Basis = cam.global_transform.basis
			var agl_est: float = maxf(cam.global_position.y - height_at(cam.global_position.x, cam.global_position.z), 8.0)
			var pan_s: float = clampf(agl_est * 0.0026, 0.04, 0.85) * speed_mult
			cam.global_position += (-cb.x * mm.relative.x + cb.y * mm.relative.y) * pan_s
			get_viewport().set_input_as_handled()
		elif _rmb_down or (_lmb_down and _lmb_dragged):
			yaw -= mm.relative.x * 0.0036
			pitch = clampf(pitch - mm.relative.y * 0.0036, -1.45, 1.45)
			if cam != null and not walk_mode:
				cam.rotation = Vector3(pitch, yaw, 0.0)
			get_viewport().set_input_as_handled()


func _unhandled_input(ev: InputEvent) -> void:
	if loading:
		return
	if game_mode != null and game_mode.is_game():
		if party_mode != null and party_mode.handle_game_input(ev):
			get_viewport().set_input_as_handled()
		return

	if ev is InputEventKey:
		var ke := ev as InputEventKey
		if not ke.pressed or ke.echo:
			return
		if get_viewport().gui_get_focus_owner() is LineEdit:
			return
		match ke.keycode:
			KEY_F:
				_set_walk_mode(not walk_mode, true)
			KEY_V:
				_set_first_person(not first_person)
			KEY_E:
				if walk_mode:
					_trigger_context_interact()
				else:
					var mb_k: Dictionary = _find_nearest_mountable_beast(cam.global_position, 6.2)
					if not mb_k.is_empty():
						mount_host_beast(mb_k)
			KEY_T:
				if walk_mode and walker != null and sim_layer != null:
					var st_res: Dictionary = sim_layer.player_steal_from_nearest_hold(walker.global_position, 4.5)
					if bool(st_res.get("ok", false)) and _interact_hud != null:
						_interact_hud.show_toast("Pilfered Hold Stock", "Took 2.0 kg %s (Confederacy KCrime check triggered)." % str(st_res["good"]).replace("_", " "), 4.0)
			KEY_F5:
				if not KGameScript.current.is_empty():
					var rec_s: Dictionary = KGameScript.current
					rec_s["world_s"] = sky.day * 86400.0 + sky.hour * 3600.0
					KGameScript.write(rec_s)
					if _interact_hud != null:
						_interact_hud.show_toast("Game Saved", "Saved %s at Maabin Erepyuj." % str(rec_s.get("name", "Wayfarer")), 3.0)
			KEY_N:
				if nomad_camp != null:
					nomad_camp.toggle_diplomacy_panel()
			KEY_M:
				if host_ui != null:
					host_ui.toggle_minimap()
			KEY_U:
				if nomad_camp != null and nomad_camp.has_method("toggle_war_muster"):
					var wm_u: bool = bool(nomad_camp.call("toggle_war_muster"))
					if _interact_hud != null:
						_interact_hud.show_toast("Confederacy War-Muster", "War-Horn sounded! All 20 rooted & flyer bands converging!" if wm_u else "War-Muster stood down.", 4.5)
			KEY_P:
				if polity_hud != null:
					polity_hud.toggle_panel()
			KEY_L:
				lighting_mode = "off" if lighting_mode == "auto" else "auto"
				_sync_sky_and_eclipse()
			KEY_J:
				godrays_on = not godrays_on
				_sync_sky_and_eclipse()
			KEY_B:
				var next_w: String = "rain" if weather_mode == "clear" else ("mist" if weather_mode == "rain" else "clear")
				set_weather_mode(next_w)
			KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())


# ---------------------------------------------------------------------------
# Deterministic State Digest for `KGameMode.digest(game_state())` (`Xanadu 06`)
# ---------------------------------------------------------------------------
func game_state() -> Dictionary:
	var lrep: Dictionary = sim_layer.get_ledger_report() if sim_layer != null else {}
	return {
		"clock_min": snappedf(sim_layer.clock_min if sim_layer != null else 0.0, 0.001),
		"sky_day": snappedf(sky.day if sky != null else 0.0, 0.0001),
		"sky_hour": snappedf(sky.hour if sky != null else 0.0, 0.0001),
		"treasury": snappedf(float(lrep.get("treasury", 0.0)), 0.0001),
		"residual": snappedf(float(lrep.get("max_residual", 0.0)), 0.00001),
		"produced_kg": snappedf(float(sim_layer.metrics.get("produced_kg", 0.0)) if sim_layer != null else 0.0, 0.001),
		"party_state": party_mode.get_state_snapshot() if party_mode != null else {},
	}


func game_towns() -> Array[Dictionary]:
	if layout == null:
		return []
	var cr: Dictionary = layout.crown_plat
	var iv: Dictionary = layout.izani_village
	var nc: Dictionary = layout.nomad_campground
	return [
		{"id": "mavs_crown", "name": "Mav's Crown", "pos": Vector3(float(cr["x"]), float(cr["y"]), float(cr["z"]))},
		{"id": "mavs_coterie", "name": "Mav's Coterie", "pos": iv.get("pos", Vector3(-875.0, 12.0, -92.0))},
		{"id": "nomad_moot", "name": "Nomad Moot", "pos": nc.get("pos", Vector3(303.0, 10.0, 400.0))},
	]


func game_highways() -> Array[Dictionary]:
	if layout == null:
		return []
	var out: Array[Dictionary] = []
	for tr_d: Dictionary in layout.ground_trails:
		var way: Array = layout.beasts_way(tr_d)
		if way.size() > 1:
			out.append({"name": str(tr_d["name"]), "pts": way})
	return out


# ---------------------------------------------------------------------------
# CLI Parsing, `--shot-batch` Capture & Real GPU `--perf-after-load` Check
# ---------------------------------------------------------------------------
func _parse_cli_args() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)

	for a: String in all_args:
		if a.begins_with("--poi="):
			_cli_poi = a.substr(6).strip_edges()
		elif a.begins_with("--eye="):
			var ep: PackedStringArray = a.substr(6).split(",")
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap: PackedStringArray = a.substr(5).split(",")
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a.begins_with("--hour="):
			_cli_hour = float(a.substr(7))
		elif a.begins_with("--day="):
			_cli_day = float(a.substr(6))
		elif a.begins_with("--weather="):
			_cli_weather = a.substr(10).strip_edges().to_lower()
		elif a.begins_with("--lighting="):
			_cli_lighting = a.substr(11).strip_edges().to_lower()
		elif a.begins_with("--mode="):
			_cli_mode = a.substr(7).strip_edges().to_lower()
		elif a.begins_with("--godrays="):
			godrays_on = a.substr(10).strip_edges().to_lower() in ["1", "true", "on", "yes"]
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a == "--third-person":
			_cli_third_person = true
		elif a.begins_with("--shot="):
			_shot_path = a.substr(7).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		elif a.begins_with("--shot-batch="):
			var bp: String = a.substr(13).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
			var bdoc: Variant = KData.read_json(bp)
			if bdoc is Array:
				_batch_jobs = bdoc as Array
		elif a.begins_with("--perf-after-load="):
			_cli_perf_s = float(a.substr(18))


func _apply_initial_view_and_cli() -> void:
	if not poi_list.is_empty():
		jump_to_poi_dict(poi_list[0])
	if _cli_poi != "":
		jump_to_poi_by_name(_cli_poi)
	if _cli_has_eye:
		_pose_camera_look(_cli_eye, _cli_at)
	if _cli_day > -9000.0:
		sky.day = _cli_day
	if _cli_hour >= 0.0:
		sky.hour = fposmod(_cli_hour, 24.0)
	if _cli_lighting != "":
		lighting_mode = _cli_lighting
	if _cli_weather != "":
		set_weather_mode(_cli_weather)
	else:
		_sync_sky_and_eclipse()
	if _cli_third_person:
		_set_walk_mode(true)
		_set_first_person(false)

	if not _batch_jobs.is_empty():
		_batch_idx = 0
		_apply_batch_job(_batch_jobs[0] as Dictionary)


func _apply_batch_job(job: Dictionary) -> void:
	_shot_frames = 0
	var want_hide: bool = bool(job.get("hide_ui", true))
	_cli_hide_ui = want_hide
	if host_ui != null:
		host_ui.set_chrome_visible(not want_hide)
		host_ui.visible = not want_hide
	if _interact_hud != null:
		_interact_hud.suppressed = want_hide
	if _npc_talk != null:
		_npc_talk.suppressed = want_hide
	if polity_hud != null:
		polity_hud.visible = not want_hide

	var mode_j: String = str(job.get("mode", "dev"))
	if game_mode != null:
		game_mode.set_game(mode_j == "game")
	if mode_j == "game" and party_mode != null:
		if bool(job.get("mount_party", false)):
			# Mount party leader & companion onto their Beast Rider steeds for visual inspection!
			var members: Array = party_mode.party.get("members") as Array
			for mi: int in range(mini(members.size(), party_mode.mounts.size())):
				var m_node: Node3D = members[mi]
				var km: KMount = party_mode.mounts[mi]
				if m_node.get("mount") == null and not km.is_ridden():
					km.keeper = m_node
					km.ride(m_node)
		if party_mode.hud != null:
			party_mode.hud.visible = not bool(job.get("hide_party_hud", false))
		party_mode._cam_yaw = float(job.get("party_cam_yaw", 0.52))
		party_mode._cam_pitch = float(job.get("party_cam_pitch", -0.34))
		party_mode._cam_dist = float(job.get("party_cam_dist", 9.2))
		party_mode.update_game_camera(1.0)

	if job.has("poi"):
		jump_to_poi_by_name(str(job["poi"]))
	if job.has("cam"):
		var cp: PackedStringArray = str(job["cam"]).split(",")
		if cp.size() >= 5:
			walk_mode = false
			cam.global_position = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
			var hdg_r: float = deg_to_rad(float(cp[3]))
			var pit_r: float = deg_to_rad(float(cp[4]))
			yaw = -hdg_r
			pitch = pit_r
			cam.rotation = Vector3(pitch, yaw, 0.0)
	if job.has("eye") and job.has("at") and job["eye"] is Array and job["at"] is Array:
		var ea: Array = job["eye"] as Array
		var aa: Array = job["at"] as Array
		if ea.size() >= 3 and aa.size() >= 3:
			_pose_camera_look(Vector3(float(ea[0]), float(ea[1]), float(ea[2])), Vector3(float(aa[0]), float(aa[1]), float(aa[2])))

	if job.has("day"):
		sky.day = float(job["day"])
	if job.has("hour"):
		sky.hour = fposmod(float(job["hour"]), 24.0)
	if job.has("lighting"):
		lighting_mode = str(job["lighting"])
	if job.has("weather"):
		set_weather_mode(str(job["weather"]))
	else:
		set_weather_mode("humid")

	var active_c: Camera3D = (party_mode.party_cam if mode_j == "game" else cam)
	var vpos: Vector3 = active_c.global_position if active_c != null else Vector3.ZERO
	if rain_particles != null and rain_particles.emitting:
		rain_particles.global_position = vpos + Vector3(0.0, 14.0, 0.0)
		rain_particles.restart()
	if spore_particles != null:
		spore_particles.global_position = vpos + Vector3(0.0, 1.5, 0.0)
		spore_particles.restart()
	if nomad_camp != null and nomad_camp.has_method("set_war_muster"):
		nomad_camp.call("set_war_muster", bool(job.get("war_muster", false)))
	if nomad_camp != null:
		nomad_camp.step_camp_visual(0.05, vpos)
	if sim_layer != null:
		if job.has("sim_minutes"):
			sim_layer.step_minutes(float(job["sim_minutes"]))
		sim_layer.step_frame(0.05, sky.day * 1440.0 + sky.hour * 60.0, vpos)
		if sim_layer.crowd != null and sim_layer.crowd.has_method("flush_spawns"):
			sim_layer.crowd.flush_spawns()
			sim_layer._update_crowd_embodiment(0.02, vpos, true)
	if arch_builder != null:
		arch_builder.step_architecture(0.05, vpos, _current_sun_alt_rad(), _atm_clock, lighting_mode == "off")
	if host_ui != null and not want_hide and bool(job.get("open_shortcuts", false)):
		host_ui.open_shortcuts_menu()
	if fauna_stations != null:
		var f_steps: int = int(job.get("fauna_steps", 1))
		for _fsi: int in range(f_steps):
			fauna_stations.step_all(0.45, vpos, _current_sun_alt_rad(), _eclipse_factor)


func _capture_current_shot() -> void:
	var target_path: String = _shot_path
	if _batch_idx >= 0 and _batch_idx < _batch_jobs.size():
		target_path = str((_batch_jobs[_batch_idx] as Dictionary).get("out", ""))

	if target_path != "":
		var abs_out: String = target_path
		if target_path.begins_with("res://") or target_path.begins_with("user://"):
			abs_out = ProjectSettings.globalize_path(target_path)
		DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(abs_out)
			print("[mavs_refuge shot] saved: ", abs_out)

	if _batch_idx >= 0:
		_batch_idx += 1
		if _batch_idx < _batch_jobs.size():
			_apply_batch_job(_batch_jobs[_batch_idx] as Dictionary)
			return
	if host_ui != null and host_ui.btn_shortcuts != null:
		host_ui.btn_shortcuts.get_popup().hide()
	get_tree().quit(0)


func _run_perf_benchmark() -> void:
	_perf_running = true
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var wsz: Vector2i = DisplayServer.window_get_size()
		if wsz.x < 1600 or wsz.y < 900:
			DisplayServer.window_set_size(Vector2i(1600, 900))
	if host_ui != null:
		host_ui.set_chrome_visible(false)

	var bench_pois: Array[String] = [
		"Overview",
		"MavsCrownMarket",
		"SilkLoftWebs",
		"BaobabLiftYard",
		"BeeshBaatarCataract",
	]
	var per_pose_sec: float = maxf(2.0, _cli_perf_s / float(bench_pois.size()))
	var all_frame_ms: Array[float] = []
	var summary_rows: Array[Dictionary] = []

	# Shader & pipeline warmup (1.2 s)
	await get_tree().create_timer(1.2).timeout

	for p_id: String in bench_pois:
		jump_to_poi_by_name(p_id)
		if sim_layer != null:
			sim_layer._update_crowd_embodiment(0.02, cam.global_position, true)
		# Settle camera & LODs for 20 frames
		for _wi: int in range(20):
			await get_tree().process_frame

		var pose_ms: Array[float] = []
		var t0_ms: int = Time.get_ticks_msec()
		var last_us: int = Time.get_ticks_usec()
		while float(Time.get_ticks_msec() - t0_ms) / 1000.0 < per_pose_sec:
			await get_tree().process_frame
			var now_us: int = Time.get_ticks_usec()
			var dt_ms: float = float(now_us - last_us) / 1000.0
			last_us = now_us
			if dt_ms > 0.1 and dt_ms < 250.0:
				pose_ms.append(dt_ms)
				all_frame_ms.append(dt_ms)

		pose_ms.sort()
		var sum_m: float = 0.0
		for v: float in pose_ms:
			sum_m += v
		var mean_ms: float = sum_m / float(maxi(1, pose_ms.size()))
		var p95_ms: float = pose_ms[clampi(int(floorf(float(pose_ms.size()) * 0.95)), 0, maxi(0, pose_ms.size() - 1))] if not pose_ms.is_empty() else 0.0
		var fps_avg: float = 1000.0 / maxf(0.01, mean_ms)
		var draws: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var objs: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		var prims_m: float = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6
		var proc_ms: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		var phys_ms: float = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		var vram_mb: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / (1024.0 * 1024.0)
		var nodes_n: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))

		var row := {
			"pose": p_id,
			"fps": snappedf(fps_avg, 0.1),
			"mean_ms": snappedf(mean_ms, 0.01),
			"p95_ms": snappedf(p95_ms, 0.01),
			"proc_ms": snappedf(proc_ms, 0.01),
			"phys_ms": snappedf(phys_ms, 0.01),
			"draws": draws,
			"objects": objs,
			"prims_m": snappedf(prims_m, 0.01),
			"vram_mb": snappedf(vram_mb, 1.0),
			"nodes": nodes_n,
		}
		summary_rows.append(row)
		print("[mavs_refuge perf] %-20s | %5.1f FPS | mean %5.2f ms | p95 %5.2f ms | proc %4.2f ms | draws %4d | objs %4d | prims %.2fM | VRAM %.0f MB | nodes %d" % [
			p_id, fps_avg, mean_ms, p95_ms, proc_ms, draws, objs, prims_m, vram_mb, nodes_n
		])

	all_frame_ms.sort()
	var total_sum: float = 0.0
	for v2: float in all_frame_ms:
		total_sum += v2
	var overall_mean: float = total_sum / float(maxi(1, all_frame_ms.size()))
	var overall_p95: float = all_frame_ms[clampi(int(floorf(float(all_frame_ms.size()) * 0.95)), 0, maxi(0, all_frame_ms.size() - 1))] if not all_frame_ms.is_empty() else 0.0
	print("[mavs_refuge perf OVERALL] %.1f FPS | mean %.2f ms | p95 %.2f ms | samples %d" % [
		1000.0 / maxf(0.01, overall_mean), overall_mean, overall_p95, all_frame_ms.size()
	])
	print("[mavs_refuge perf JSON] ", JSON.stringify({"overall_mean_ms": overall_mean, "overall_p95_ms": overall_p95, "poses": summary_rows}))
	get_tree().quit(0)
