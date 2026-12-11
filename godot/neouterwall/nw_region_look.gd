extends Node3D
## Godot-Native 1K-PBR Regional Look, Banded Marble-Epidote & Red Grossular Garnet Skarn Strata,
## Stepped Silica Sinter Terraces, Colored Mineral Springs, Polished Pseudotachylite Fault-Mirrors,
## Subterranean Marble Hall Giant-Selenite Vault (`cave`), 20-Species 5-Stage Flora, 9 Terrestrial +
## 6-Limbed Hexapod Fauna, Hydrated `coyote.glb` + `korona.glb` Architecture, 5 Trade Goods &
## `KHazardWorld` Pass for NE Outer Wall (`godot/neouterwall/nw_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const NwFloraAndCave := preload("res://neouterwall/nw_flora_and_cave.gd")
const NwFauna := preload("res://neouterwall/nw_fauna.gd")
const HgCrystalCaves := preload("res://hearths_gills/hg_crystal_caves.gd")
const NEOW_GROUND_SHADER := preload("res://shaders/neouterwall_ground.gdshader")
const CAVERN_ROCK_SHADER := preload("res://shaders/cavern_gypsum_rock.gdshader")
const THERMAL_WATER_SHADER := preload("res://shaders/sulphur_thermal_water.gdshader")

const STATION_MODES: Dictionary = {
	"vitreous": 0,
	"garnet": 1,
	"badlands": 2,
	"shoulder": 3,
	"steam": 4,
	"portal": 5,
	"cave": 6,
}

var _nw_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _coyote_kit: Dictionary = {}
var _korona_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _cave_headlamp: SpotLight3D = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "neouterwall"


static func extra_station_pois(station_id: String, sampler: RefCounted = null) -> Array:
	if station_id != "cave":
		return []
	var base_y := 5749.0
	if sampler != null:
		base_y = float(sampler.call("terrain_h", -20.0, 10.0))
	return [
		{
			"label": "[Marble Hall] Giant Selenite Megabeams & Carved Pilgrim Braziers",
			"eye": Vector3(-68.0, base_y + 4.5, 26.0),
			"target": Vector3(16.0, base_y + 2.3, -8.0),
		},
		{
			"label": "[Marble Hall] Steaming -79 m Hypogene Feeder Well & Thermal Water",
			"eye": Vector3(31.5, base_y + 3.6, 2.5),
			"target": Vector3(44.5, base_y - 75.0, -8.5),
		},
		{
			"label": "[Marble Hall] Central Dissolution Cupola & Hypogene Gypsum Chandeliers",
			"eye": Vector3(-22.0, base_y + 3.4, -18.0),
			"target": Vector3(2.0, base_y + 38.0, 2.0),
		},
		{
			"label": "[Marble Hall] Coyote Pilgrim Cairns & Epidote-Skarn Trade Stores",
			"eye": Vector3(-56.0, base_y + 3.0, 28.5),
			"target": Vector3(-41.0, base_y + 1.1, 14.5),
		},
	]


func _ready() -> void:
	_nw_root = Node3D.new()
	_nw_root.name = "NeOuterWallRegionPassRoot"
	add_child(_nw_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_coyote_kit)
		KitPbrHydrator.free_kit_dict(_korona_kit)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null:
			if hz_set.has_method("remove"):
				for hid: String in _hazard_ids:
					hz_set.call("remove", hid)
			if hz_set.has_method("provide"):
				hz_set.call("provide", "temperature", Callable())
				hz_set.call("provide", "pressure", Callable())
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mats.clear()
	if _fauna != null:
		_fauna.clear_all()
	if _nw_root != null:
		for ch: Node in _nw_root.get_children():
			_nw_root.remove_child(ch)
			ch.free()
	if _active_station == "cave" and get_parent() != null and get_parent().get("far_terrain_root") is Node3D:
		(get_parent().get("far_terrain_root") as Node3D).visible = true
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	_cave_headlamp = null
	_active_hazard_world = null


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var cave_tex := repo + "/biomes/neouterwall/stations/cave/tex/"
	var tf := Callable(self, "_tex")

	for pair: Array in [
		["skarn", "rock.skarn.banded"],
		["marble", "rock.marble.white"],
		["breccia", "rock.megabreccia"],
		["basalt", "rock.basalt.polygonal"],
		["sinter", "rock.tuff"],
		["gypsum", "rock.gypsum.bedded"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["basalt_dike"] = OhSereneFauna.make_pbr(lib + "rock.basalt.polygonal", tf, Color(0.24, 0.25, 0.28), 0.84, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["magnetite_ore"] = OhSereneFauna.make_pbr(lib + "rock.basalt.oxidised", tf, Color(0.22, 0.16, 0.14), 0.74, 0.14, Vector3(0.45, 0.45, 0.45), true)
	_mats["pseudotachylite"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia.polished", tf, Color(0.11, 0.12, 0.14), 0.48, 0.06, Vector3(0.42, 0.42, 0.42), true)
	_mats["megabreccia"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.56, 0.50, 0.42), 0.86, 0.0, Vector3(0.34, 0.34, 0.34), true)
	_mats["marble_skarn"] = OhSereneFauna.make_pbr(lib + "rock.skarn.banded", tf, Color(0.58, 0.64, 0.54), 0.84, 0.0, Vector3(0.34, 0.34, 0.34), true)
	_mats["sinter_rim"] = OhSereneFauna.make_pbr(lib + "rock.tuff", tf, Color(0.84, 0.81, 0.75), 0.80, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["firn_ice_rock"] = OhSereneFauna.make_pbr(lib + "rock.marble.white", tf, Color(0.76, 0.82, 0.88), 0.76, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["copper_ingot"] = OhSereneFauna.make_pbr(lib + "rock.skarn.banded", tf, Color(0.72, 0.42, 0.24), 0.58, 0.32, Vector3(1.2, 1.2, 1.2), true)
	_mats["garnet_cask"] = OhSereneFauna.make_pbr(lib + "rock.skarn.banded", tf, Color(0.56, 0.18, 0.16), 0.70, 0.04, Vector3(1.1, 1.1, 1.1), true)
	_mats["sulfur_sack"] = OhSereneFauna.make_pbr(lib + "rock.tuff", tf, Color(0.82, 0.74, 0.26), 0.84, 0.0, Vector3(1.1, 1.1, 1.1), true)

	# Subterranean Marble Hall 3-layer skarn-marble + epidote + replacement-gypsum shader & internal-refraction selenite crystal shaders!
	var marble_alb := _tex(cave_tex + "rock.marble.albedo.webp")
	if marble_alb == null:
		marble_alb = _tex_sets["marble"]["alb"] as Texture2D
	var skarn_alb := _tex(cave_tex + "rock.skarn.albedo.webp")
	if skarn_alb == null:
		skarn_alb = _tex_sets["skarn"]["alb"] as Texture2D
	var gyp_ground_alb := _tex(cave_tex + "ground.gypsum.albedo.webp")
	if gyp_ground_alb == null:
		gyp_ground_alb = _tex_sets["gypsum"]["alb"] as Texture2D

	var vault_sm := ShaderMaterial.new()
	vault_sm.shader = CAVERN_ROCK_SHADER
	if marble_alb != null:
		vault_sm.set_shader_parameter("base_rock_alb", marble_alb)
	if _tex_sets["marble"]["nrm"] != null:
		vault_sm.set_shader_parameter("base_rock_nrm", _tex_sets["marble"]["nrm"] as Texture2D)
	if skarn_alb != null:
		vault_sm.set_shader_parameter("stain_rock_alb", skarn_alb)
	if gyp_ground_alb != null:
		vault_sm.set_shader_parameter("gypsum_crust_alb", gyp_ground_alb)
	vault_sm.set_shader_parameter("tri_scale", 0.088)
	vault_sm.set_shader_parameter("upper_storey_y", 5748.8)
	vault_sm.set_shader_parameter("lower_storey_y", 5668.5)
	vault_sm.set_shader_parameter("water_table_y", 5671.2)
	vault_sm.set_shader_parameter("marble_skarn_mode", true)
	_mats["cave_marble_vault"] = vault_sm

	var gyp_cryst_alb := _tex(cave_tex + "crystal.gypsum.albedo.webp")
	if gyp_cryst_alb == null:
		gyp_cryst_alb = _tex(lib + "mineral.selenite/albedo.jpg")
	var gyp_cryst_nrm := _tex(lib + "mineral.selenite/normal.jpg")
	if gyp_cryst_nrm == null:
		gyp_cryst_nrm = _tex_sets["gypsum"]["nrm"] as Texture2D

	_mats["selenite_crystal"] = HgCrystalCaves.make_selenite_shader_material(
		gyp_cryst_alb, gyp_cryst_nrm,
		Color(0.84, 0.90, 0.89, 0.88),
		Color(0.76, 0.92, 0.86),
		Color(1.00, 0.72, 0.40),
		0.14, 0.035, 1.05, 18.0
	)
	_mats["selenite_chandelier"] = HgCrystalCaves.make_selenite_shader_material(
		gyp_cryst_alb, gyp_cryst_nrm,
		Color(0.88, 0.91, 0.87, 0.92),
		Color(0.82, 0.93, 0.88),
		Color(1.00, 0.76, 0.46),
		0.18, 0.024, 0.92, 14.0
	)

	var cave_water_sm := ShaderMaterial.new()
	cave_water_sm.shader = THERMAL_WATER_SHADER
	cave_water_sm.set_shader_parameter("feeder_well_0", Vector3(44.0, 5671.2, -8.0))
	cave_water_sm.set_shader_parameter("feeder_well_1", Vector3(44.0, 5671.2, -8.0))
	_mats["cave_feeder_water"] = cave_water_sm

	var ember_unlit := StandardMaterial3D.new()
	ember_unlit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ember_unlit.albedo_color = Color(1.0, 0.58, 0.18)
	ember_unlit.emission_enabled = false
	_mats["pilgrim_ember_unlit"] = ember_unlit

	var throat_dark := StandardMaterial3D.new()
	throat_dark.albedo_color = Color(0.02, 0.022, 0.025)
	throat_dark.roughness = 0.96
	throat_dark.metallic_specular = 0.02
	throat_dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	throat_dark.emission_enabled = false
	_mats["cave_throat_dark"] = throat_dark

	# Shaded `billboard_keep_scale = true` hydrothermal steam puff material (`0` night pearl-necklace glow!)
	var stm := StandardMaterial3D.new()
	stm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	stm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	stm.vertex_color_use_as_albedo = true
	stm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	stm.billboard_keep_scale = true
	stm.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	stm.albedo_color = Color(0.88, 0.90, 0.92, 0.44)
	stm.roughness = 0.96
	stm.emission_enabled = false
	_mats["steam_puff"] = stm

	# Matte-organic vertex-colored flora material (`0` emission, `0` clearcoat)
	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.roughness = 0.86
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.10
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.emission_enabled = false
	fl_m.clearcoat_enabled = false
	_mats["flora_vcol"] = fl_m

	_flora_protos = NwFloraAndCave.build_all_species_prototypes(fl_m)
	_detail_meshes["skarn_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.65, 0.34, 0.52), 0.18, _mats["marble_skarn"] as Material, 1011, 10, 6)
	_detail_meshes["dike_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.58, 0.38, 0.48), 0.16, _mats["basalt_dike"] as Material, 1023, 10, 6)

	_coyote_kit = KitPbrHydrator.load_hydrated_kit("coyote", repo, tf, _kit_mat_cache)
	_korona_kit = KitPbrHydrator.load_hydrated_kit("korona", repo, tf, _kit_mat_cache)

	_fauna = NwFauna.new()
	_fauna.ensure_materials(repo, tf)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "neouterwall":
		return {}
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam
	_active_hazard_world = hazard_world

	if station_id == "cave":
		_cave_headlamp = SpotLight3D.new()
		_cave_headlamp.name = "MarbleHallSpelunkerHeadlamp"
		_cave_headlamp.light_color = Color(1.0, 0.95, 0.88)
		_cave_headlamp.light_energy = 2.95
		_cave_headlamp.spot_range = 88.0
		_cave_headlamp.spot_angle = 44.0
		_cave_headlamp.spot_attenuation = 1.05
		_cave_headlamp.shadow_enabled = false
		_cave_headlamp.light_volumetric_fog_energy = 0.0
		if cam != null:
			_cave_headlamp.global_transform = cam.global_transform
		_nw_root.add_child(_cave_headlamp)

	var mode := int(STATION_MODES.get(station_id, 0))
	var far_root: Node3D = get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var g_upgraded := _bind_ground_and_water(station_id, mode, world_root, far_root)

	var lf_stats := NwFloraAndCave.build_landforms_springs_cave_and_kits(
		_nw_root, station_id, sampler, _mats, _coyote_kit, _korona_kit
	)
	var avoid_2d: Array = lf_stats["avoid_2d"]
	var hot_vents_2d: Array = lf_stats["hot_vents_2d"]

	var fl_stats := NwFloraAndCave.scatter_station_flora(
		_nw_root, station_id, sampler, _flora_protos, avoid_2d, hot_vents_2d
	)
	var micro_clasts := _scatter_micro_clasts(station_id, sampler, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_nw_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"springs_built": int(lf_stats["springs_built"]),
		"sinter_treads": int(lf_stats["sinter_treads"]),
		"dikes_or_spires": int(lf_stats["dikes_or_spires"]),
		"selenite_crystals": int(lf_stats["selenite_crystals"]),
		"cupolas_built": int(lf_stats["cupolas_built"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"scald_violations": int(fl_stats["scald_violations"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
		"coyote_protos_loaded": _coyote_kit.size(),
	}
	return last_stats


func _process(delta: float) -> void:
	if _nw_root == null or not _nw_root.visible or _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.step(clampf(delta, 0.0, 0.1), _active_sampler)


func _sync_clock() -> void:
	var hr := 13.2
	var env: Environment = null
	var sun_light: DirectionalLight3D = null
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			if (sky_v as Object).get("hour") != null:
				hr = float((sky_v as Object).get("hour"))
			if (sky_v as Object).get("env") is Environment:
				env = (sky_v as Object).get("env") as Environment
			if (sky_v as Object).get("sun") is DirectionalLight3D:
				sun_light = (sky_v as Object).get("sun") as DirectionalLight3D

	var h_mod := fposmod(hr, 24.0)
	# Morning Giant eclipse on NE Outer Wall (`09:00-10:59`) dims direct sun without emitting fog glow
	var night_k := maxf(smoothstep(17.5, 20.5, h_mod), 1.0 - smoothstep(4.5, 7.2, h_mod))
	if _active_station == "cave":
		night_k = 0.82
		if sun_light != null:
			sun_light.light_energy = 0.0  # Enclosed subterranean Marble Hall is lit solely by pilgrim braziers, feeder-well glow & headlamp!
		if is_instance_valid(_cave_headlamp) and _active_cam != null:
			_cave_headlamp.global_transform = _active_cam.global_transform.translated_local(Vector3(0.12, 0.18, 0.0))
		if env != null:
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color(0.05, 0.052, 0.048)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.24, 0.25, 0.23)
			env.ambient_light_energy = 0.68
			env.fog_enabled = true
			env.fog_light_color = Color(0.14, 0.145, 0.13)
			env.fog_light_energy = 0.50
			env.fog_sun_scatter = 0.0
			env.fog_density = 0.0028
			env.fog_aerial_perspective = 0.0
			env.fog_sky_affect = 0.0
			env.glow_intensity = 0.18
	for wm: ShaderMaterial in _water_mats:
		if wm != null:
			wm.set_shader_parameter("night_k", night_k)
	if env != null:
		env.volumetric_fog_enabled = false
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0
		env.glow_bloom = 0.0


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D) -> int:
	var upgraded := 0
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	if t_mi != null:
		if station_id == "cave":
			var cave_gm := (_mats["cave_marble_vault"] as ShaderMaterial)
			t_mi.material_override = cave_gm
			upgraded += 1
		else:
			var prev_m := t_mi.material_override as ShaderMaterial
			if prev_m == null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
				prev_m = t_mi.mesh.surface_get_material(0) as ShaderMaterial
			var gm := _make_ground_mat(mode, prev_m)
			t_mi.material_override = gm
			_ground_mats.append(gm)
			upgraded += 1

	if far_root != null:
		far_root.visible = (station_id != "cave")
		var f_mi := far_root.get_node_or_null("FarTerrain") as MeshInstance3D
		if f_mi != null:
			var prev_f := f_mi.material_override as ShaderMaterial
			if prev_f == null and f_mi.mesh != null and f_mi.mesh.get_surface_count() > 0:
				prev_f = f_mi.mesh.surface_get_material(0) as ShaderMaterial
			var gmf := _make_ground_mat(mode, prev_f)
			f_mi.material_override = gmf
			_ground_mats.append(gmf)
			upgraded += 1

	# Build distinct colored mineral-spring & cauldron-tarn depth-feathered water shaders (`0` night glow!)
	var tarn_col_s := Color(0.07, 0.22, 0.24) if station_id != "garnet" else Color(0.14, 0.19, 0.20)
	var tarn_col_d := Color(0.03, 0.10, 0.14) if station_id != "garnet" else Color(0.06, 0.09, 0.12)
	var tarn_wm := OrganicLoft.make_depth_feathered_water_material(tarn_col_s, tarn_col_d, 0.06, Vector2(0.03, 0.04))
	_water_mats.append(tarn_wm)

	for sp_rec: Array in [
		["spring_vitreous", Color(0.10, 0.34, 0.42), Color(0.04, 0.18, 0.28)],
		["spring_garnet", Color(0.28, 0.16, 0.18), Color(0.14, 0.07, 0.10)],
		["spring_copper", Color(0.08, 0.38, 0.30), Color(0.04, 0.20, 0.16)],
		["spring_rust", Color(0.36, 0.20, 0.08), Color(0.20, 0.10, 0.04)],
		["spring_sinter", Color(0.18, 0.36, 0.36), Color(0.08, 0.20, 0.22)],
		["spring_sulfur", Color(0.34, 0.36, 0.14), Color(0.18, 0.22, 0.08)],
		["spring_warm", Color(0.10, 0.26, 0.22), Color(0.05, 0.14, 0.13)],
	]:
		var swm := OrganicLoft.make_depth_feathered_water_material(sp_rec[1] as Color, sp_rec[2] as Color, 0.04, Vector2(0.02, 0.03))
		_mats[str(sp_rec[0])] = swm
		_water_mats.append(swm)

	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = tarn_wm
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = tarn_wm
	return upgraded


func _make_ground_mat(mode: int, prev_mat: ShaderMaterial) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = NEOW_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)
	for sk: String in ["skarn", "marble", "breccia", "basalt", "sinter", "gypsum"]:
		var ts: Dictionary = _tex_sets[sk]
		sm.set_shader_parameter(sk + "_alb", ts["alb"])
		sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
		sm.set_shader_parameter(sk + "_rgh", ts["rgh"])
	if prev_mat != null:
		for pname: String in ["has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims", "has_far_col_tex", "far_col_tex", "far_col_box"]:
			var pv: Variant = prev_mat.get_shader_parameter(pname)
			if pv != null:
				sm.set_shader_parameter(pname, pv)
	return sm


func _scatter_micro_clasts(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4E574D43 + station_id.hash())
	var bufs := {"skarn_clast": [], "dike_clast": []}
	var half_b := 115.0 if station_id == "cave" else 280.0
	for _i: int in range(380):
		var px := (rng.next() * 2.0 - 1.0) * half_b
		var pz := (rng.next() * 2.0 - 1.0) * (74.0 if station_id == "cave" else half_b)
		if station_id == "cave" and ((px * px) / (114.0 * 114.0) + (pz * pz) / (72.0 * 72.0) > 1.0):
			continue
		var skip := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				skip = true
				break
		if skip:
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.1:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.5)
		if nrm.y < 0.62:
			continue
		var key := "dike_clast" if rng.next() < 0.35 else "skarn_clast"
		var sc := 0.55 + 0.85 * rng.next()
		(bufs[key] as Array).append(NwFloraAndCave._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, sc, 0.70))

	var total := 0
	for k: String in bufs.keys():
		var arr: Array = bufs[k]
		if arr.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _detail_meshes[k] as Mesh
		mm.instance_count = arr.size()
		for ii: int in range(arr.size()):
			mm.set_instance_transform(ii, arr[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "NwMicroRelief_" + k
		mmi.multimesh = mm
		_nw_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0

	var amb_temp := 9.0
	var amb_atm := 1.11
	if station_id == "portal":
		amb_temp = -8.5
		amb_atm = 0.77
	elif station_id == "cave":
		amb_temp = 16.0
		amb_atm = 0.78
	elif station_id == "badlands":
		amb_temp = 3.5
		amb_atm = 0.88
	elif station_id == "shoulder":
		amb_temp = 18.0
		amb_atm = 1.12

	if hz_set.has_method("provide"):
		hz_set.call("provide", "temperature", func(_pos: Vector3) -> float: return amb_temp)
		hz_set.call("provide", "pressure", func(_pos: Vector3) -> float: return amb_atm)

	var y0 := float(sampler.call("terrain_h", 0.0, 0.0))
	var recs: Array[Dictionary] = []
	if station_id in ["vitreous", "garnet"]:
		var sy := float(sampler.call("terrain_h", 26.0, 50.0))
		recs.append({"id": "neow:boiling_spring_scald", "kind": "heat", "danger": 0.86, "dose": 0.48, "at": [26.0, sy, 50.0], "r": 12.0, "h": 5.0})
		recs.append({"id": "neow:brittle_sinter_crust", "kind": "sink", "effect": "hold", "danger": 0.56, "dose": 0.30, "at": [6.0, sy - 4.0, 18.0], "r": 22.0, "h": 6.0})
		recs.append({"id": "neow:cauldron_co2_hollow", "kind": "gas", "danger": 0.48, "dose": 0.24, "at": [-26.0, sy - 2.0, 56.0], "r": 16.0, "h": 4.0})
		recs.append({"id": "neow:tarn_drown", "kind": "drown", "danger": 0.78, "dose": 0.42, "at": [-34.0, y0, -64.0], "r": 95.0, "h": 24.0})
	elif station_id == "badlands":
		recs.append({"id": "neow:badland_gully_fall", "kind": "fall", "danger": 0.76, "dose": 0.44, "at": [0.0, y0, -16.0], "r": 46.0, "h": 42.0})
		recs.append({"id": "neow:skarn_scree_crush", "kind": "crush", "danger": 0.58, "dose": 0.30, "at": [42.0, y0, 12.0], "r": 28.0, "h": 20.0})
	elif station_id == "shoulder":
		recs.append({"id": "neow:pseudotachylite_mirror_slip", "kind": "slip", "effect": "fall", "danger": 0.72, "dose": 0.38, "at": [8.0, y0, 0.0], "r": 32.0, "h": 34.0})
		recs.append({"id": "neow:slump_scarp_fall", "kind": "fall", "danger": 0.82, "dose": 0.48, "at": [108.0, y0 - 20.0, 0.0], "r": 40.0, "h": 48.0})
	elif station_id == "steam":
		var sy2 := float(sampler.call("terrain_h", 0.0, -56.0))
		recs.append({"id": "neow:hypogene_sulfur_gas", "kind": "gas", "danger": 0.74, "dose": 0.40, "at": [0.0, sy2, -72.0], "r": 24.0, "h": 12.0})
		recs.append({"id": "neow:sulfur_outlet_scald", "kind": "heat", "danger": 0.84, "dose": 0.46, "at": [0.0, sy2, -56.0], "r": 12.0, "h": 5.0})
		recs.append({"id": "neow:steam_tarn_drown", "kind": "drown", "danger": 0.76, "dose": 0.40, "at": [10.0, y0, 56.0], "r": 92.0, "h": 24.0})
	elif station_id == "portal":
		recs.append({"id": "neow:portal_firn_slip", "kind": "slip", "danger": 0.64, "dose": 0.32, "at": [0.0, y0, -24.0], "r": 44.0, "h": 14.0})
		recs.append({"id": "neow:headwall_icefall", "kind": "crush", "danger": 0.74, "dose": 0.40, "at": [0.0, y0 + 12.0, -64.0], "r": 36.0, "h": 30.0})
	elif station_id == "cave":
		var wy_f := float(sampler.call("terrain_h", 18.0, -8.0))
		recs.append({"id": "neow:cave_feeder_well_pit", "kind": "pit", "effect": "fall", "danger": 0.94, "dose": 0.75, "at": [44.0, wy_f - 35.0, -8.0], "r": 18.0, "h": 82.0})
		recs.append({"id": "neow:cave_h2s_co2_sump", "kind": "gas", "danger": 0.88, "dose": 0.52, "at": [44.0, wy_f - 20.0, -8.0], "r": 24.0, "h": 46.0})
		recs.append({"id": "neow:cave_snottite_acid_drip", "kind": "acid", "danger": 0.62, "dose": 0.34, "at": [6.0, wy_f + 4.0, 16.0], "r": 16.0, "h": 18.0})

	for r: Dictionary in recs:
		var hid := str(r["id"])
		hz_set.call("add", r)
		_hazard_ids.append(hid)
	return recs.size()
