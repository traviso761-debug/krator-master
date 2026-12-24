extends Node3D
## PLANETARY 18-STATION `DEEPS` UNDERWATER REGIONAL LOOK, OPTICS, ECOLOGY & DIVE-MODE ORCHESTRATOR
## (`godot/deeps/dp_region_look.gd`).
##
## Unifies all 7 Scale-Model-5.1 Hydro-Provinces and all 6 Bathymetric Depth Tiers (`0 m` to `2,448 m` / `184.3 atm`):
##   01 `ys_shelf`           | 02 `still_edge`        | 03 `black_tide`         | 04 `hook_fleet`
##   05 `ring_smokers`       | 06 `farside_kelp`      | 07 `arch_lostcity`      | 08 `tsunami_hadal`
##   09 `dorado_sunken`      | 10 `shim_fjord_deep`   | 11 `silkhead_brine`     | 12 `baikal_glass_abyss`
##   13 `cthonos_limnic`     | 14 `spider_airbells`   | 15 `sunless_alph`       | 16 `phreatic_karst`
##   17 `galvanic_maar`      | 18 `outlands_subglacial`

const KRand := preload("res://tests/rand/krand.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const DpPhys := preload("res://deeps/dp_phys.gd")
const DpFloraFauna := preload("res://deeps/dp_flora_and_fauna.gd")
const DpSetpieces := preload("res://deeps/dp_setpieces_and_wrecks.gd")
const DEEPS_GROUND_SHADER := preload("res://shaders/deeps_ground.gdshader")

const STATION_FLORA_GUILDS := {
	"ys_shelf": [["nacre_oyster_bed", 0.50], ["glass_chimney_bioherm", 0.30], ["spider_travertine_chara", 0.20]],
	"still_edge": [["nacre_oyster_bed", 0.34], ["deepcup", 0.26], ["veilmat", 0.40]],
	"black_tide": [["nacre_oyster_bed", 0.36], ["glass_chimney_bioherm", 0.30], ["veilmat", 0.34]],
	"hook_fleet": [["blackweed", 0.48], ["hullgarden", 0.36], ["smokerreef", 0.16]],
	"ring_smokers": [["smokerreef", 0.48], ["veilmat", 0.28], ["blackweed", 0.24]],
	"farside_kelp": [["giant_proto_landkelp", 0.46], ["glass_chimney_bioherm", 0.38], ["deepcup", 0.16]],
	"arch_lostcity": [["brucite_alkali_frill", 0.48], ["glass_chimney_bioherm", 0.32], ["deepcup", 0.20]],
	"tsunami_hadal": [["deepcup", 0.52], ["glass_chimney_bioherm", 0.28], ["brucite_alkali_frill", 0.20]],
	"dorado_sunken": [["hullgarden", 0.44], ["spider_travertine_chara", 0.32], ["deepcup", 0.24]],
	"shim_fjord_deep": [["glass_chimney_bioherm", 0.46], ["deepcup", 0.34], ["spider_travertine_chara", 0.20]],
	"silkhead_brine": [["halite_trona_coral", 0.58], ["hullgarden", 0.26], ["veilmat", 0.16]],
	"baikal_glass_abyss": [["glass_chimney_bioherm", 0.52], ["deepcup", 0.48]],
	"cthonos_limnic": [["rift_clathrate_plume_fan", 0.56], ["deepcup", 0.26], ["smokerreef", 0.18]],
	"spider_airbells": [["spider_travertine_chara", 0.62], ["brucite_alkali_frill", 0.22], ["glass_chimney_bioherm", 0.16]],
	"sunless_alph": [["deepcup", 0.58], ["nacre_oyster_bed", 0.24], ["veilmat", 0.18]],
	"phreatic_karst": [["deepcup", 0.56], ["brucite_alkali_frill", 0.44]],
	"galvanic_maar": [["copper_cathode_dendrite", 0.68], ["hullgarden", 0.32]],
	"outlands_subglacial": [["subglacial_cryomat", 0.66], ["deepcup", 0.34]],
}

const STATION_FAUNA_ROSTERS := {
	"ys_shelf": [["v", "manta-ray", 4], ["v", "ring-dolphin", 4], ["v", "banner-reef-fish", 6], ["v", "giant-sea-turtle", 3], ["v", "reef-octopus", 3]],
	"still_edge": [["v", "ring-whale", 2], ["p", "veilrider", 4], ["v", "ring-squid", 3], ["v", "manta-ray", 3], ["v", "glass-jelly", 4]],
	"black_tide": [["p", "veilrider", 5], ["v", "ring-shark", 3], ["v", "banner-reef-fish", 5], ["v", "blue-marlin", 3]],
	"hook_fleet": [["p", "mudwalker", 10], ["p", "veilrider", 3]],
	"ring_smokers": [["p", "mudwalker", 9], ["p", "veilrider", 3]],
	"farside_kelp": [["v", "giant-sea-lion", 4], ["v", "manta-ray", 3], ["v", "blue-marlin", 3], ["v", "reef-octopus", 3], ["v", "ring-shark", 2], ["v", "banner-reef-fish", 5]],
	"arch_lostcity": [["p", "hadal_vampire_octopod", 4], ["v", "ring-squid", 3], ["v", "glass-jelly", 5], ["p", "whalefall_osteochiton", 4]],
	"tsunami_hadal": [["p", "hadal_vampire_octopod", 6], ["p", "whalefall_osteochiton", 7], ["v", "ring-squid", 2]],
	"dorado_sunken": [["v", "giant-catfish", 5], ["v", "lake-sturgeon", 4], ["v", "giant-pike", 4], ["v", "lake-plesiosaur", 2]],
	"shim_fjord_deep": [["v", "lake-plesiosaur", 3], ["v", "lake-sturgeon", 4], ["v", "ice-lake-char", 6], ["p", "baikal_glass_amphipod", 4]],
	"silkhead_brine": [["p", "halocline_skimmer", 8], ["p", "mudwalker", 4]],
	"baikal_glass_abyss": [["p", "baikal_glass_amphipod", 10], ["v", "ice-lake-char", 4]],
	"cthonos_limnic": [["p", "rift_abyssal_gapemaw", 4], ["p", "mudwalker", 6]],
	"spider_airbells": [["p", "bell_silk_weaver", 10], ["v", "hot-spring-axolotl", 5], ["v", "giant-pike", 3]],
	"sunless_alph": [["v", "giant-hellbender", 5], ["v", "hot-spring-axolotl", 5], ["p", "baikal_glass_amphipod", 5]],
	"phreatic_karst": [["v", "hot-spring-axolotl", 6], ["p", "baikal_glass_amphipod", 6]],
	"galvanic_maar": [["p", "halocline_skimmer", 6], ["p", "mudwalker", 5]],
	"outlands_subglacial": [["p", "brinicle_worm_hexapod", 9], ["p", "baikal_glass_amphipod", 5]],
}

var _dp_root: Node3D = null
var _assets_ready := false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _flora_meshes: Dictionary = {} # "species:stage" -> ArrayMesh

var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var _ground_mats: Array[ShaderMaterial] = []
var _chemocline_mats: Array[ShaderMaterial] = []
var _swimmers: Array[Dictionary] = []
var _crawlers: Array[Dictionary] = []
var _headlamp: SpotLight3D = null

var dive_mode := "hykkousoi_gill"
var headlamp_enabled := true
var seiche_surge_k := 0.55
var _clock_sec := 0.0
var _hour := 13.4

# Exposed telemetry & diagnostic records for UI HUD and headless negative-paired test assertions
var air_pockets: Array = [] # Array[Vector4] (x, y, z, radius)
var placed_flora_records: Array[Dictionary] = []
var placed_fauna_records: Array[Dictionary] = []
var current_column_telemetry: Dictionary = {}
var active_ambient_hazards: Array = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "DeepsRegionLookPass"
	set_process(true)


func _exit_tree() -> void:
	if _dp_root != null and is_instance_valid(_dp_root) and _dp_root.get_parent() == null:
		_dp_root.free()
		_dp_root = null


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "deeps"


static func is_underwater_station(biome_id: String, _station_id: String = "") -> bool:
	return biome_id == "deeps"


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	# [eye_xz, eye_above_bed, target_xz, tgt_above_bed]
	var specs := {
		"ys_shelf": [Vector2(-18.0, -54.0), 7.8, Vector2(6.0, 14.0), 4.5],
		"still_edge": [Vector2(-26.0, -36.0), 9.5, Vector2(4.0, 18.0), -2.0],
		"black_tide": [Vector2(-34.0, -30.0), 7.2, Vector2(20.0, 14.0), 3.5],
		"hook_fleet": [Vector2(-52.0, -68.0), 17.5, Vector2(10.0, 22.0), 12.0],
		"ring_smokers": [Vector2(-28.0, -44.0), 11.5, Vector2(4.0, 14.0), 15.0],
		"farside_kelp": [Vector2(-32.0, -38.0), 8.5, Vector2(12.0, 12.0), 11.0],
		"arch_lostcity": [Vector2(-26.0, -48.0), 17.0, Vector2(4.0, 16.0), 22.0],
		"tsunami_hadal": [Vector2(-22.0, -34.0), 8.8, Vector2(2.0, 10.0), 3.2],
		"dorado_sunken": [Vector2(4.0, -42.0), 14.5, Vector2(6.0, 6.0), 13.5],
		"shim_fjord_deep": [Vector2(-30.0, -50.0), 12.0, Vector2(6.0, 12.0), 5.0],
		"silkhead_brine": [Vector2(-30.0, -38.0), 11.5, Vector2(6.0, 22.0), 2.0],
		"baikal_glass_abyss": [Vector2(-28.0, 36.0), 12.5, Vector2(-2.0, -20.0), 22.0],
		"cthonos_limnic": [Vector2(-28.0, -40.0), 11.0, Vector2(2.0, 10.0), 9.0],
		"spider_airbells": [Vector2(-32.0, -30.0), 7.2, Vector2(4.0, 6.0), 5.5],
		"sunless_alph": [Vector2(-24.0, 30.0), 8.5, Vector2(2.0, -24.0), 11.5],
		"phreatic_karst": [Vector2(-12.0, -38.0), 6.5, Vector2(2.0, 16.0), 8.2],
		"galvanic_maar": [Vector2(-28.0, -32.0), 8.5, Vector2(4.0, 8.0), 5.5],
		"outlands_subglacial": [Vector2(-26.0, -36.0), 7.5, Vector2(2.0, 12.0), 14.5],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var p := DpPhys.preset_for(station_id)
	var surf_y := float(p["surface_y"])
	var ey := minf(float(sampler.call("terrain_h", ep.x, ep.y)) + float(r[1]), surf_y - 2.4)
	var ty := minf(float(sampler.call("terrain_h", tp.x, tp.y)) + float(r[3]), surf_y - 1.2)
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows := {
		"ys_shelf": [
			["Looking Up Into Snell's Window & Pearl-Boat Keels", Vector2(-8.0, -22.0), 3.5, Vector2(-12.0, -26.0), 18.0],
			["Flooded Fenglin Karst Cenote Sump (-74 m)", Vector2(16.0, 36.0), 7.0, Vector2(36.0, 62.0), -4.0],
		],
		"still_edge": [
			["Beneath The Still (215 m) — Looking Up Through the Pink H2S Cloud", Vector2(14.0, 38.0), 9.0, Vector2(2.0, -14.0), 16.0],
		],
		"hook_fleet": [
			["Ancient Carrier Ski-Jump Bow & Blackweed Deck", Vector2(36.0, -18.0), 12.0, Vector2(12.0, 24.0), 14.0],
			["Intact Teardrop Submarine slSub#0 & Salvage Crates", Vector2(-46.0, -34.0), 7.5, Vector2(-24.0, -16.0), 5.0],
		],
		"farside_kelp": [
			["Glass-Sponge & Golden-Byssus Drop-Off Cliff (-78 m)", Vector2(48.0, -24.0), 12.0, Vector2(20.0, 12.0), 18.0],
		],
		"dorado_sunken": [
			["Flooded Glass Transit Skybridge (-22 m)", Vector2(-8.0, -36.0), 15.0, Vector2(6.0, -10.0), 16.0],
			["Breached Arcology Reactor Throat (-152 m)", Vector2(10.0, -18.0), 7.5, Vector2(18.0, 24.0), -25.0],
		],
		"silkhead_brine": [
			["Shoreline of the 420 m Underwater Hypersaline Brine Lake", Vector2(-18.0, 8.0), 5.5, Vector2(8.0, 28.0), 2.5],
		],
		"baikal_glass_abyss": [
			["58-Deg Corrugated Fault Mirror & Siliceous Sponge Wall", Vector2(18.0, 26.0), 14.0, Vector2(8.0, -36.0), 38.0],
		],
		"spider_airbells": [
			["Inside Breathable Spider-Silk Air-Bell Dome #1", Vector2(6.0, 8.0), 4.1, Vector2(-18.0, -12.0), 4.5],
		],
		"phreatic_karst": [
			["Active 55 C Flooded Naica Hall of 14 m Selenite Beams", Vector2(-18.0, 4.0), 6.5, Vector2(4.0, 28.0), 6.5],
		],
	}
	var p := DpPhys.preset_for(station_id)
	var surf_y := float(p["surface_y"])
	var out: Array[Dictionary] = []
	for row: Array in rows.get(station_id, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := minf(float(sampler.call("terrain_h", ep.x, ep.y)) + float(row[2]), surf_y - 1.8)
		var ty := minf(float(sampler.call("terrain_h", tp.x, tp.y)) + float(row[4]), surf_y - 0.5)
		out.append({
			"label": "[POI] " + str(row[0]),
			"name": str(row[0]),
			"eye": Vector3(ep.x, ey, ep.y),
			"pos": Vector3(ep.x, ey, ep.y),
			"target": Vector3(tp.x, ty, tp.y),
			"walk": false,
		})
	return out


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_chemocline_mats.clear()
	_swimmers.clear()
	_crawlers.clear()
	air_pockets.clear()
	placed_flora_records.clear()
	placed_fauna_records.clear()
	current_column_telemetry.clear()
	active_ambient_hazards.clear()
	if _headlamp != null and is_instance_valid(_headlamp):
		if _headlamp.get_parent() != null:
			_headlamp.get_parent().remove_child(_headlamp)
		_headlamp.free()
	_headlamp = null
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	if _dp_root != null and is_instance_valid(_dp_root):
		if _dp_root.get_parent() != null:
			_dp_root.get_parent().remove_child(_dp_root)
		_dp_root.free()
	_dp_root = Node3D.new()
	_dp_root.name = "DeepsActiveRoot"


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_mats = DpFloraFauna.ensure_flora_materials(_tex_cache)
	for sp: String in DpFloraFauna.FLORA_SPECIES:
		for stg: int in range(5):
			_flora_meshes["%s:%d" % [sp, stg]] = DpFloraFauna.build_flora_stage_mesh(sp, stg, _mats)
	DpSetpieces.ensure_loaders()
	_assets_ready = true


func set_dive_mode(mode: String) -> void:
	if mode in DpPhys.DIVE_MODES:
		dive_mode = mode
		_update_live_telemetry()


func set_clock_hour(h: float) -> void:
	_hour = fposmod(h, 24.0)
	_update_live_telemetry()


func is_point_in_air_pocket(world_p: Vector3) -> bool:
	for ap_v: Variant in air_pockets:
		if ap_v is Vector4:
			var ap: Vector4 = ap_v
			if world_p.distance_to(Vector3(ap.x, ap.y, ap.z)) < ap.w:
				return true
	return false


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant
) -> Dictionary:
	clear_pass()
	if biome_id != "deeps" or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam
	_active_hazard_world = hazard_world
	world_root.add_child(_dp_root)

	var preset := DpPhys.preset_for(station_id)
	dive_mode = str(preset.get("default_dive_mode", "hykkousoi_gill"))

	# 1. Dress CoreTerrain & FarTerrain with 1K-PBR `deeps_ground.gdshader`
	_dress_seafloor_ground(station_id, preset, world_root)

	# 2. Build Hero Geological, Architectural, Wreck, Air-Bell, Cavern-Vault & Subglacial Setpieces
	var sp_counts := DpSetpieces.build_station_setpieces(
		station_id, _dp_root, sampler, _mats, _tex_cache, hazard_world, _hazard_ids, air_pockets, _chemocline_mats
	)

	# 3. Populate 5-Stage Underwater Flora & Sessile Bioherms (`excl_bins` spatial keep-out + strict chemocline zonation!)
	var fl_counts := _populate_5stage_benthic_flora(station_id, preset, sampler)

	# 4. Populate 3D Swimming & Benthic-Crawling Fauna (Biospheres I, III, IV + strict zero-glow law!)
	var fn_counts := _populate_underwater_fauna(station_id, preset, sampler)

	# 5. Attach dive spotlight headlamp to camera for deep / cavern / subglacial exploration (`volumetric_fog_energy = 0.0`)
	if cam != null:
		_headlamp = SpotLight3D.new()
		_headlamp.name = "CameraDiveHeadlamp"
		_headlamp.light_color = Color(0.92, 0.97, 1.0)
		_headlamp.spot_range = 145.0
		_headlamp.spot_angle = 48.0
		_headlamp.spot_attenuation = 1.05
		_headlamp.shadow_enabled = false
		_headlamp.light_volumetric_fog_energy = 0.0
		cam.add_child(_headlamp)

	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"province": str(preset["province"]),
		"dive_mode": dive_mode,
		"stages": fl_counts["stages"],
		"trees_placed": int(fl_counts["trees"]),
		"understory_placed": int(fl_counts["understory"]),
		"total_flora": int(fl_counts["total"]),
		"landforms_built": int(sp_counts["landforms"]),
		"structures": int(sp_counts["structures"]),
		"wrecks": int(sp_counts["wrecks"]),
		"trade_goods": int(sp_counts["trade_goods"]),
		"hazards": int(sp_counts["hazards"]),
		"air_pockets": air_pockets.size(),
		"fauna_total": int(fn_counts["total"]),
		"emissive_fauna_nodes": int(fn_counts["emissive_nodes"]),
	}
	_update_live_telemetry()
	return last_stats


func _dress_seafloor_ground(station_id: String, preset: Dictionary, world_root: Node3D) -> void:
	var mode := 0
	var libs := ["ground.sand", "rock.limestone.karst", "ground.lakebed.shells"]
	var t_bed := Vector3(0.68, 0.72, 0.68)
	var t_wall := Vector3(0.54, 0.56, 0.58)
	var t_acc := Vector3(0.84, 0.82, 0.76)

	match station_id:
		"still_edge", "hook_fleet", "ring_smokers":
			mode = 1
			libs = ["ground.mud", "rock.basalt", "ground.sinter"]
			t_bed = Vector3(0.28, 0.28, 0.30)
			t_wall = Vector3(0.36, 0.34, 0.36)
			t_acc = Vector3(0.64, 0.42, 0.22)
		"farside_kelp", "arch_lostcity", "tsunami_hadal":
			mode = 2
			libs = ["ground.sand", "rock.serpentinite", "rock.marble.white"]
			t_bed = Vector3(0.42, 0.48, 0.44)
			t_wall = Vector3(0.28, 0.38, 0.34)
			t_acc = Vector3(0.82, 0.88, 0.86)
		"dorado_sunken", "shim_fjord_deep":
			mode = 3
			libs = ["ground.mud", "rock.granite", "ground.sand"]
			t_bed = Vector3(0.46, 0.52, 0.50)
			t_wall = Vector3(0.48, 0.50, 0.52)
			t_acc = Vector3(0.62, 0.66, 0.62)
		"silkhead_brine":
			mode = 4
			libs = ["ground.salt", "rock.limestone.karst", "ground.salt"]
			t_bed = Vector3(0.66, 0.64, 0.58)
			t_wall = Vector3(0.56, 0.52, 0.46)
			t_acc = Vector3(0.92, 0.92, 0.88)
		"baikal_glass_abyss", "cthonos_limnic":
			mode = 5
			libs = ["ground.sand", "rock.basalt", "ground.sinter"]
			t_bed = Vector3(0.34, 0.38, 0.44)
			t_wall = Vector3(0.40, 0.44, 0.52)
			t_acc = Vector3(0.62, 0.72, 0.78)
		"sunless_alph", "phreatic_karst":
			mode = 6
			libs = ["rock.marble.white", "rock.limestone.karst", "ground.sinter"]
			t_bed = Vector3(0.62, 0.68, 0.66)
			t_wall = Vector3(0.58, 0.62, 0.64)
			t_acc = Vector3(0.86, 0.88, 0.90)
		"galvanic_maar", "outlands_subglacial":
			mode = 7
			libs = ["ground.mud", "rock.laterite", "ground.sinter"]
			if station_id == "galvanic_maar":
				t_bed = Vector3(0.56, 0.28, 0.16)
				t_wall = Vector3(0.46, 0.24, 0.16)
				t_acc = Vector3(0.32, 0.64, 0.52)
			else:
				t_bed = Vector3(0.42, 0.48, 0.54)
				t_wall = Vector3(0.38, 0.46, 0.54)
				t_acc = Vector3(0.48, 0.68, 0.66)

	var sm := ShaderMaterial.new()
	sm.shader = DEEPS_GROUND_SHADER
	var repo := DpFloraFauna.KitPbrHydrator.repo_root() + "/core/materials/library/"
	for idx: int in range(3):
		var folder := repo + str(libs[idx])
		var alb := DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/albedo.jpg", _tex_cache)
		if alb == null:
			alb = DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/albedo.webp", _tex_cache)
		if alb == null:
			alb = DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/albedo.png", _tex_cache)
		var nrm := DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/normal.jpg", _tex_cache)
		if nrm == null:
			nrm = DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/normal.webp", _tex_cache)
		if nrm == null:
			nrm = DpFloraFauna.KitPbrHydrator.load_tex_cached(folder + "/normal.png", _tex_cache)
		if alb != null:
			sm.set_shader_parameter("s%d_alb" % idx, alb)
		if nrm != null:
			sm.set_shader_parameter("s%d_nrm" % idx, nrm)

	var surf_y := float(preset["surface_y"])
	var chem_y := surf_y - float(preset["chemocline_depth_m"])
	sm.set_shader_parameter("tint_bed", t_bed)
	sm.set_shader_parameter("tint_wall", t_wall)
	sm.set_shader_parameter("tint_accent", t_acc)
	sm.set_shader_parameter("water_y", surf_y)
	sm.set_shader_parameter("chemocline_y", chem_y)
	sm.set_shader_parameter("caustic_strength", 1.0 if str(preset["roofed"]) == "open" else 0.0)
	sm.set_shader_parameter("substrate_mode", mode)
	_ground_mats.append(sm)

	var stk: Array[Node] = [world_root]
	var bt_parent := get_parent()
	if bt_parent != null:
		var ft := bt_parent.get_node_or_null("FarTerrainRoot")
		if ft != null:
			stk.append(ft)
	while not stk.is_empty():
		var n: Node = stk.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var nm := mi.name.to_lower()
			if nm.contains("ground") or nm.contains("terrain"):
				if not nm.contains("water"):
					mi.material_override = sm
		for ch: Node in n.get_children():
			stk.append(ch)


static func _u01(a: int, b: int, c: int) -> float:
	return KRand.h3(float(a), float(b), float(c))


func _populate_5stage_benthic_flora(station_id: String, preset: Dictionary, sampler: RefCounted) -> Dictionary:
	var guild: Array = STATION_FLORA_GUILDS.get(station_id, [["deepcup", 1.0]])
	var surf_y := float(preset["surface_y"])
	var chem_y := surf_y - float(preset["chemocline_depth_m"])

	var xforms_by_key: Dictionary = {}
	var stage_totals := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}
	var excl_bins: Dictionary = {}
	var trees_n := 0
	var under_n := 0

	var target_n := 190
	var attempts := 0
	var idx_seed := station_id.hash() & 0x7FFFF
	while (trees_n + under_n) < target_n and attempts < 1400:
		attempts += 1
		var rx: float = (_u01(idx_seed + attempts, 17, 91) - 0.5) * 360.0
		var rz: float = (_u01(idx_seed + attempts, 53, 137) - 0.5) * 360.0
		var bx := int(floorf(rx / 5.5))
		var bz := int(floorf(rz / 5.5))
		var bkey := "%d:%d" % [bx, bz]
		if excl_bins.has(bkey):
			continue
		var gy := float(sampler.call("terrain_h", rx, rz))
		if gy > surf_y - 1.4:
			continue

		# Pick species from station guild with bathymetric / chemocline zonation rules!
		var roll: float = _u01(attempts, 211, idx_seed)
		var acc := 0.0
		var chosen := str((guild[0] as Array)[0])
		for g_row: Array in guild:
			acc += float(g_row[1])
			if roll <= acc:
				chosen = str(g_row[0])
				break

		# Enforce strict physical zonation:
		if station_id in ["still_edge", "black_tide"]:
			var loc_chem_y := surf_y - DpPhys.chemocline_depth_at(station_id, rx, rz, 0.0, seiche_surge_k)
			if chosen in ["nacre_oyster_bed", "glass_chimney_bioherm"] and gy < loc_chem_y + 1.2:
				chosen = "veilmat"
			elif chosen == "veilmat" and gy > loc_chem_y + 7.5:
				chosen = "nacre_oyster_bed"
		elif station_id == "farside_kelp":
			# Giant kelp holds the sunlit -14..-38 m bench; glass-sponge bioherm blankets the -38..-88 m drop-off wall!
			if chosen == "giant_proto_landkelp" and gy < -40.0:
				chosen = "glass_chimney_bioherm"
			elif chosen == "glass_chimney_bioherm" and gy > -28.0 and roll < 0.7:
				chosen = "giant_proto_landkelp"
		elif station_id == "silkhead_brine":
			# Living trona-stromatolite bioherms stay above or at the `y = +5.0 m` (`420 m` depth) pickled brine shoreline!
			if gy < chem_y - 3.5:
				continue

		# 5-stage succession distribution (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
		var sr: float = _u01(attempts, 389, idx_seed)
		var stg := 3
		if sr < 0.13:
			stg = 0
		elif sr < 0.29:
			stg = 1
		elif sr < 0.50:
			stg = 2
		elif sr < 0.80:
			stg = 3
		else:
			stg = 4

		excl_bins[bkey] = true
		var yaw: float = _u01(attempts, 509, idx_seed) * TAU
		var sc_j: float = 0.88 + 0.26 * _u01(attempts, 613, idx_seed)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc_j), Vector3(rx, gy - 0.06, rz))
		var mkey := "%s:%d" % [chosen, stg]
		if not xforms_by_key.has(mkey):
			xforms_by_key[mkey] = []
		(xforms_by_key[mkey] as Array).append(xf)

		var sname := str(DpFloraFauna.STAGE_NAMES[stg])
		stage_totals[sname] = int(stage_totals[sname]) + 1
		if chosen in ["giant_proto_landkelp", "smokerreef", "glass_chimney_bioherm", "brucite_alkali_frill", "halite_trona_coral", "copper_cathode_dendrite", "rift_clathrate_plume_fan"]:
			trees_n += 1
		else:
			under_n += 1
		placed_flora_records.append({"species": chosen, "stage": stg, "pos": Vector3(rx, gy, rz)})

	var flora_holder := Node3D.new()
	flora_holder.name = "DeepsFiveStageFlora"
	_dp_root.add_child(flora_holder)
	for mkey2: String in xforms_by_key:
		var arr: Array = xforms_by_key[mkey2]
		var mesh: ArrayMesh = _flora_meshes.get(mkey2, null)
		if mesh == null or arr.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = arr.size()
		for i: int in range(arr.size()):
			mm.set_instance_transform(i, arr[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_" + mkey2.replace(":", "_stage")).validate_node_name()
		mmi.multimesh = mm
		flora_holder.add_child(mmi)

	return {"stages": stage_totals, "trees": trees_n, "understory": under_n, "total": trees_n + under_n}


func _populate_underwater_fauna(station_id: String, preset: Dictionary, sampler: RefCounted) -> Dictionary:
	var roster: Array = STATION_FAUNA_ROSTERS.get(station_id, [])
	var biolum_ok := bool(preset["biolum_allowed"])
	var surf_y := float(preset["surface_y"])
	var chem_y := surf_y - float(preset["chemocline_depth_m"])

	var fauna_holder := Node3D.new()
	fauna_holder.name = "DeepsUnderwaterFauna"
	_dp_root.add_child(fauna_holder)

	var tot := 0
	var em_tot := 0
	var seed_base := (station_id.hash() & 0x3FFFF) + 701
	for r_idx: int in range(roster.size()):
		var row: Array = roster[r_idx]
		var kind := str(row[0]) # "v" = fauna.glb vehicle loader, "p" = OrganicLoft procedural rig
		var sp_key := str(row[1])
		var cnt := int(row[2])
		var is_crawler := sp_key in ["mudwalker", "whalefall_osteochiton", "brinicle_worm_hexapod", "giant-hellbender", "reef-octopus"]

		for ci: int in range(cnt):
			var salt := seed_base + r_idx * 97 + ci * 31
			var ang: float = _u01(salt, 19, 73) * TAU
			var rad: float = 14.0 + _u01(salt, 43, 109) * 78.0
			var cx := cos(ang) * rad
			var cz := sin(ang) * rad
			var gy := float(sampler.call("terrain_h", cx, cz))

			var node: Node3D = null
			var fins: Array[Node3D] = []
			var tail: Node3D = null
			if kind == "v":
				node = DpSetpieces.instantiate_vehicle_proto("fauna", sp_key, 0, _mats["fauna_flesh"])
			else:
				var built := DpFloraFauna.build_procedural_underwater_fauna(sp_key, _mats, biolum_ok, 0.92 + 0.22 * _u01(salt, 83, 149))
				node = built["root"]
				fins = built["fins"]
				tail = built["tail"]
				em_tot += int(built["emissive_nodes"])
			if node == null:
				continue

			fauna_holder.add_child(node)
			tot += 1

			if is_crawler:
				node.position = Vector3(cx, gy + 0.04, cz)
				node.rotation.y = ang + PI * 0.5
				_crawlers.append({
					"node": node, "fins": fins, "cx": cx, "cz": cz,
					"r": 4.5 + 3.5 * float(ci % 3), "spd": 0.25 + 0.12 * float(ci % 3),
					"phase": float(ci) * 1.3, "species": sp_key,
				})
				placed_fauna_records.append({"species": sp_key, "pos": node.position, "crawler": true})
			else:
				var swim_y: float = gy + 5.5 + _u01(salt, 127, 193) * 18.0
				# Keep oxygenated swimmers above The Still (except breath-holding `ring-whale`!) and `veilrider`s at/below The Still by day!
				if station_id == "still_edge":
					if sp_key == "veilrider":
						swim_y = minf(swim_y, chem_y - 1.5)
					elif sp_key != "ring-whale":
						swim_y = maxf(swim_y, chem_y + 4.5)
				swim_y = clampf(swim_y, gy + 2.2, surf_y - 2.2)
				node.position = Vector3(cx, swim_y, cz)
				_swimmers.append({
					"node": node, "fins": fins, "tail": tail,
					"cx": cx * 0.45, "cz": cz * 0.45,
					"rx": 16.0 + 18.0 * _u01(salt, 163, 211),
					"rz": 14.0 + 16.0 * _u01(salt, 181, 229),
					"base_y": swim_y,
					"bob_amp": 1.4 if sp_key != "ring-whale" else 7.5,
					"spd": 0.16 + 0.14 * _u01(salt, 199, 251),
					"phase": _u01(salt, 223, 277) * TAU,
					"species": sp_key,
				})
				placed_fauna_records.append({"species": sp_key, "pos": node.position, "crawler": false})

	return {"total": tot, "emissive_nodes": em_tot}


func _update_live_telemetry() -> void:
	if _active_station == "":
		return
	var p_sample := Vector3.ZERO
	if _active_cam != null and is_instance_valid(_active_cam):
		p_sample = _active_cam.global_position
	var in_ap := is_point_in_air_pocket(p_sample)
	current_column_telemetry = DpPhys.column_at(_active_station, p_sample.x, p_sample.z, p_sample.y, _clock_sec, _hour, seiche_surge_k, in_ap)
	current_column_telemetry["in_air_pocket"] = in_ap
	current_column_telemetry["dive_mode"] = dive_mode
	var guards := DpPhys.guards_for_dive_mode(dive_mode, float(current_column_telemetry["p_atm"]), in_ap)
	active_ambient_hazards = KHazard.ambient(current_column_telemetry["ambient_vals"] as Dictionary, guards)


## Synchronizes `WorldEnvironment`, directional sun attenuation, `KratorUnderwaterFx`, and camera headlamp every frame!
func sync_underwater_environment(env: Environment, sun: DirectionalLight3D, uw_fx: Node3D, hour: float) -> void:
	if _active_station == "":
		return
	_hour = fposmod(hour, 24.0)
	_update_live_telemetry()
	var col := current_column_telemetry
	if col.is_empty():
		return

	var h_mod := _hour
	var day_k := smoothstep(5.4, 7.6, h_mod) * (1.0 - smoothstep(17.0, 19.4, h_mod))
	var surf_y := float(col["surface_y"])
	var depth_m := float(col["depth_m"])
	var roof_mode := str(col["roofed"])
	var sun_trans: Vector3 = col["sun_trans_rgb"]
	var lum_trans := clampf(maxf(sun_trans.x, maxf(sun_trans.y, sun_trans.z)), 0.0, 1.0)

	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("sun_day", day_k)
	for cm: ShaderMaterial in _chemocline_mats:
		if cm != null:
			cm.set_shader_parameter("day_sky_k", day_k)

	# 1. Directional sun & WorldEnvironment (`volumetric_fog_emission_energy == 0.0` strictly enforced at ALL depths & hours!)
	if env != null:
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0
		if roof_mode == "open":
			# Zone I-II Photic Shelf: keep true Krator sky dome overhead so Snell's Window refracts sun, clouds & Giant!
			env.background_mode = Environment.BG_SKY
			env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
			env.ambient_light_energy = lerpf(0.22, 0.85, day_k)
			if sun != null:
				sun.light_energy = lerpf(0.08, 2.25, day_k) * clampf(0.35 + 0.65 * lum_trans, 0.25, 1.0)
			# Shadow-bounded underwater volumetric sun god-rays in daytime photic water (`0.0` emission!)
			env.volumetric_fog_enabled = (day_k > 0.08)
			env.volumetric_fog_density = 0.011 * day_k
			env.volumetric_fog_albedo = Color(0.28, 0.72, 0.82) if _active_station != "galvanic_maar" else Color(0.78, 0.38, 0.16)
			env.volumetric_fog_length = 180.0
		else:
			# Deep Mesopelagic / Bathyal / Hadal / 2,448 m Baikal / Cavern / Subglacial:
			# Enclose background to water-column scatter colour (`0.0` night glow!)
			var sc_d: Vector3 = col["scatter_deep"]
			var bg_scale := day_k if roof_mode != "cavern_vault" else 0.0
			var bg_c := Color(sc_d.x * bg_scale * 0.9, sc_d.y * bg_scale * 0.9, sc_d.z * bg_scale * 0.9)
			env.background_mode = Environment.BG_COLOR
			env.background_color = bg_c
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			# Subtle low-intensity ambient fill so large carrier hulls / fault mirrors read cleanly alongside spotlight cones
			var base_amb := Color(0.055, 0.085, 0.115)
			if roof_mode == "ice_ceiling":
				base_amb = Color(0.08, 0.20, 0.30) * (0.25 + 0.75 * day_k)
			elif _active_station in ["hook_fleet", "ring_smokers"]:
				base_amb = Color(0.055, 0.062, 0.072)
			elif _active_station == "silkhead_brine":
				base_amb = Color(0.07, 0.085, 0.08)
			env.ambient_light_color = base_amb
			env.ambient_light_energy = 0.55 + 0.55 * lum_trans
			env.fog_enabled = true
			env.fog_light_color = bg_c.lerp(base_amb * 0.55, 0.5)
			env.fog_light_energy = 0.45
			env.fog_sun_scatter = 0.0
			env.fog_density = clampf(0.11 / maxf(12.0, float(col["secchi_m"])), 0.0014, 0.0075)
			env.fog_sky_affect = 0.0
			env.volumetric_fog_enabled = false
			if sun != null:
				sun.light_energy = 1.15 * lum_trans if roof_mode in ["open_deep", "ice_ceiling"] else 0.0

	# 2. Camera Dive Headlamp (`0.0` volumetric fog energy)
	if _headlamp != null and is_instance_valid(_headlamp):
		var need_lamp := headlamp_enabled and (depth_m > 65.0 or roof_mode != "open" or day_k < 0.25)
		_headlamp.visible = need_lamp
		_headlamp.light_energy = 14.5 if depth_m > 250.0 or roof_mode == "cavern_vault" else 7.5

	# 3. Full-screen `KratorUnderwaterFx` post-process quad (`air_pockets` cutout spheres included!)
	if uw_fx != null and _active_cam != null:
		if uw_fx.has_method("configure_column"):
			uw_fx.call("configure_column", col, air_pockets)
		var eff_sun := day_k if roof_mode == "open" else (lum_trans * 0.85)
		uw_fx.call("update_state", _active_cam.global_position.y, surf_y, _clock_sec, eff_sun)


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock_sec += dt
	for sw: Dictionary in _swimmers:
		var n := sw["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var ph := float(sw["phase"]) + _clock_sec * float(sw["spd"])
		var nx := float(sw["cx"]) + cos(ph) * float(sw["rx"])
		var nz := float(sw["cz"]) + sin(ph) * float(sw["rz"])
		var ny := float(sw["base_y"]) + sin(ph * 1.7) * float(sw["bob_amp"])
		if _active_sampler != null:
			var floor_y := float(_active_sampler.call("terrain_h", nx, nz))
			ny = maxf(ny, floor_y + 1.8)
		var dx := -sin(ph) * float(sw["rx"])
		var dz := cos(ph) * float(sw["rz"])
		n.position = Vector3(nx, ny, nz)
		if dx * dx + dz * dz > 1e-4:
			n.rotation.y = atan2(dx, dz)
		var tail := sw["tail"] as Node3D
		if tail != null and is_instance_valid(tail):
			tail.rotation.y = sin(_clock_sec * 3.4 + float(sw["phase"])) * 0.28
		var fins: Array = sw["fins"]
		for fi: int in range(fins.size()):
			var fp := fins[fi] as Node3D
			if fp != null and is_instance_valid(fp):
				fp.rotation.z = sin(_clock_sec * 2.8 + float(fi) * 0.7) * 0.22

	for cr: Dictionary in _crawlers:
		var cn := cr["node"] as Node3D
		if cn == null or not is_instance_valid(cn):
			continue
		var cph := float(cr["phase"]) + _clock_sec * float(cr["spd"])
		var x2 := float(cr["cx"]) + cos(cph) * float(cr["r"])
		var z2 := float(cr["cz"]) + sin(cph) * float(cr["r"])
		var y2 := float(_active_sampler.call("terrain_h", x2, z2)) if _active_sampler != null else cn.position.y
		cn.position = Vector3(x2, y2 + 0.04, z2)
		cn.rotation.y = atan2(-sin(cph), cos(cph))
		var cfins: Array = cr["fins"]
		for li: int in range(cfins.size()):
			var lp := cfins[li] as Node3D
			if lp != null and is_instance_valid(lp):
				lp.rotation.x = sin(_clock_sec * 4.2 + float(li) * 1.1) * 0.24
