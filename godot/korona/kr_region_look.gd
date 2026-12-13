extends Node3D
## Godot-Native 1K-PBR Regional Look, Tepui Geology, 5-Stage Flora, 4-Tier Carnivorous Stationary-Fauna
## Spectrum, Cultural Architecture, Carnivore-Milking Setpieces & `KHazardWorld` Pass for Korona
## (`godot/korona/kr_region_look.gd`).
##
## Covers all 9 Korona stations:
##   1. `summit`    — +1,960 m Black-Quartzite Labyrinth, Crystal Pools & Tannin Cataract Lip (Tier 1)
##   2. `sima`      — +1,860 -> +1,728 m Collapse Sinkhole Shaft, Dew-Curtains & Refugium Bog (Tier 2-3)
##   3. `hollow`    — -668 m Acid Black-Peat Moor, 7 Sucking Bladder-Pools & Safe-Cairn Path (Tier 2-4)
##   4. `planthell` — -1,490 m Obsidian-Dome Apron, Sub-Canopy Carnivore Death-Garden & Milking Pen (Tier 4)
##   5. `basin`     — +379 m Fertile Tiers' Lake, Rainbow-Fan Shore, Toad-Men Stage & SW Bog (Contrast)
##   6. `gorge`     — -380 m Rain-Shadow Dragon-Tree Wadi & Lethal Single-Spring Oasis Ring (Tier 0 -> 4)
##   7. `trench`    — +1,620 m Orographic Ring-Ridge Knife-Crest & -2,100 m Salt-Lake Overlook (Split)
##   8. `hoar`      — +3,760 m Cold Hoar-Table, Seep Icefalls & Frost-Tank Cryo-Carnivore Tarns (Cryo)
##   9. `silkhead`  — +3,620 m Silkhead Gorge Rim, Golden-Cable Spider-Silk Spans & Ham Alcove (Vertical)

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KrFlora := preload("res://korona/kr_flora.gd")
const KrCarnivoreFauna := preload("res://korona/kr_carnivore_fauna.gd")
const KrNativeFauna := preload("res://korona/kr_native_fauna.gd")
const KrGroundPass := preload("res://korona/kr_ground_pass.gd")
const KrLandformsAndProps := preload("res://korona/kr_landforms_and_props.gd")
const WATER_FALL_SHADER := preload("res://shaders/water_fall.gdshader")

var _kr_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _pbr_mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _subcanopy_protos: Dictionary = {}
var _flora_mats: Dictionary = {}
var _kit_protos: Dictionary = {}
var _prop_protos: Dictionary = {}

var _carnivores: RefCounted = null
var _fauna: RefCounted = null
var _ground_pass: RefCounted = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_hazard_world: Variant = null
var _env_hazard_ids: Array[String] = []

var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "korona"


func _ready() -> void:
	_kr_root = Node3D.new()
	_kr_root.name = "KoronaRegionPassRoot"
	add_child(_kr_root)
	set_process(true)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null:
			if hz_set.has_method("remove"):
				for hid: String in _env_hazard_ids:
					hz_set.call("remove", hid)
			if hz_set.has_method("provide"):
				hz_set.call("provide", "pressure", Callable())
				hz_set.call("provide", "temperature", Callable())
	_env_hazard_ids.clear()
	if _carnivores != null:
		_carnivores.clear_all()
	if _fauna != null:
		_fauna.clear_all()
	if _kr_root != null:
		for ch: Node in _kr_root.get_children():
			_kr_root.remove_child(ch)
			ch.free()
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	_active_hazard_world = null


func _process(delta: float) -> void:
	if _kr_root == null or not _kr_root.visible or _active_station == "":
		return
	var dt := clampf(delta, 0.0, 0.1)
	var viewer_pos: Variant = null
	var host_p := get_parent()
	if host_p != null:
		var walk_on := bool(host_p.get("walk_mode"))
		var walker_n := host_p.get("walker") as Node3D
		if walk_on and walker_n != null:
			viewer_pos = walker_n.global_position
		elif _active_cam != null:
			viewer_pos = _active_cam.global_position
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_kr_env((sky_v as Object).get("env") as Environment, _active_station, night_k)
	if _carnivores != null:
		_carnivores.step(dt, _active_sampler, viewer_pos)
	if _fauna != null:
		_fauna.step(dt, _active_sampler)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")
	if not _assets_ready:
		_assets_ready = true
		_flora_mats = KrFlora.build_all_prototypes(_flora_protos, repo, tf)
		_subcanopy_protos = KrFlora.build_subcanopy_strata_prototypes(_flora_mats)

		# Geological & architectural 1K-PBR materials (100% hydrated sets in `core/materials/library/`, matte-organic stone & silk!)
		_pbr_mats["quartzite_black"] = OhSereneFauna.make_pbr(lib + "rock.quartzite.tepui", tf, Color(0.28, 0.27, 0.29), 0.86, 0.0, Vector3(0.24, 0.24, 0.24), true)
		_pbr_mats["quartzite_rust"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.64, 0.39, 0.25), 0.86, 0.0, Vector3(0.24, 0.24, 0.24), true)
		_pbr_mats["moss_cap"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tf, Color(0.26, 0.44, 0.17), 0.92, 0.0, Vector3(0.45, 0.45, 0.45), true)
		_pbr_mats["obsidian_flow"] = OhSereneFauna.make_pbr(lib + "rock.basalt.flowbanded", tf, Color(0.16, 0.16, 0.19), 0.46, 0.04, Vector3(0.26, 0.26, 0.26), true)
		_pbr_mats["perlite_froth"] = OhSereneFauna.make_pbr(lib + "rock.hyaloclastite", tf, Color(0.68, 0.66, 0.62), 0.84, 0.0, Vector3(0.28, 0.28, 0.28), true)
		_pbr_mats["halite_crust"] = OhSereneFauna.make_pbr(lib + "rock.halite.cut", tf, Color(0.90, 0.88, 0.84), 0.72, 0.0, Vector3(0.28, 0.28, 0.28), true)

		var q_cryst := OhSereneFauna.make_pbr(lib + "rock.quartz.vein", tf, Color(0.84, 0.88, 0.94), 0.22, 0.04, Vector3(0.45, 0.45, 0.45), true)
		q_cryst.vertex_color_use_as_albedo = true
		q_cryst.metallic_specular = 0.42
		_pbr_mats["quartz_crystal"] = q_cryst

		var ice_mat := OhSereneFauna.make_pbr(lib + "rock.quartz.vein", tf, Color(0.62, 0.82, 0.95), 0.28, 0.02, Vector3(0.26, 0.26, 0.26), true)
		ice_mat.metallic_specular = 0.36
		_pbr_mats["seep_ice"] = ice_mat

		_pbr_mats["golden_silk"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tf, Color(0.88, 0.68, 0.20), 0.58, 0.0, Vector3(2.2, 2.2, 2.2), false)
		_pbr_mats["rattan_weave"] = OhSereneFauna.make_pbr(lib + "bark.cord.braided", tf, Color(0.58, 0.44, 0.24), 0.84, 0.0, Vector3(2.0, 2.0, 2.0), false)
		_pbr_mats["timber_dark"] = OhSereneFauna.make_pbr(lib + "bark.strangler", tf, Color(0.28, 0.22, 0.16), 0.86, 0.0, Vector3(1.4, 2.2, 1.4), false)
		_pbr_mats["bone_ivory"] = OhSereneFauna.make_pbr(lib + "bone.horn", tf, Color(0.88, 0.83, 0.72), 0.70, 0.0, Vector3(2.2, 2.2, 2.2), false)
		_pbr_mats["crimson_bale"] = OhSereneFauna.make_pbr(lib + "bark.frill.ribbed", tf, Color(0.72, 0.18, 0.20), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
		for mk_matte: String in ["quartzite_black", "quartzite_rust", "moss_cap", "perlite_froth", "halite_crust", "golden_silk", "rattan_weave", "timber_dark", "bone_ivory", "crimson_bale"]:
			if _pbr_mats.get(mk_matte) is StandardMaterial3D:
				(_pbr_mats[mk_matte] as StandardMaterial3D).metallic_specular = 0.14

		var tannin_fall := ShaderMaterial.new()
		tannin_fall.shader = WATER_FALL_SHADER
		tannin_fall.set_shader_parameter("colour", Vector3(0.38, 0.23, 0.09))
		tannin_fall.set_shader_parameter("opacity", 0.94)
		tannin_fall.set_shader_parameter("lip_k", 0.88)
		tannin_fall.set_shader_parameter("foot_k", 0.86)
		_pbr_mats["tannin_waterfall"] = tannin_fall

		var steam_m := StandardMaterial3D.new()
		steam_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		steam_m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		steam_m.billboard_keep_scale = true
		steam_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		steam_m.albedo_texture = KrCarnivoreFauna.get_soft_puff_texture()
		steam_m.albedo_color = Color(0.86, 0.90, 0.92, 0.30)
		steam_m.roughness = 0.96
		_pbr_mats["steam_puff"] = steam_m

		_load_hydrated_korona_kit_and_props()

	if _carnivores == null:
		_carnivores = KrCarnivoreFauna.new()
	_carnivores.ensure_materials(repo, tf)
	if _fauna == null:
		_fauna = KrNativeFauna.new()
	_fauna.ensure_materials(repo, tf)
	if _ground_pass == null:
		_ground_pass = KrGroundPass.new()
	_ground_pass.ensure_resources(repo, tf)


func _load_hydrated_korona_kit_and_props() -> void:
	# 1. Load hydrated `res://data/kits/korona.glb` (20 architectural prototypes) via GLTFDocument!
	var kit_abs := ProjectSettings.globalize_path("res://data/kits/korona.glb")
	if FileAccess.file_exists(kit_abs) and FileAccess.get_file_as_bytes(kit_abs).size() > 1024:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(kit_abs, st) == OK:
			var sc_root := doc.generate_scene(st) as Node3D
			if sc_root != null:
				_strip_accidental_emissives(sc_root)
				for ch: Node in sc_root.get_children():
					if ch is Node3D:
						sc_root.remove_child(ch)
						_kit_protos[String(ch.name)] = ch
				sc_root.free()

	# 2. Load hydrated `res://data/characters/pieces/props/kor_*.glb` milking/hunting tools!
	for p_id: String in [
		"kor_carnivore_milking_tongs",
		"kor_pitcher_chitin_shield",
		"kor_numbthorn_blowpipe",
		"kor_lacefan_glow_globe",
	]:
		var p_abs := ProjectSettings.globalize_path("res://data/characters/pieces/props/" + p_id + ".glb")
		if FileAccess.file_exists(p_abs) and FileAccess.get_file_as_bytes(p_abs).size() > 1024:
			var doc2 := GLTFDocument.new()
			var st2 := GLTFState.new()
			if doc2.append_from_file(p_abs, st2) == OK:
				var pr_node := doc2.generate_scene(st2) as Node3D
				if pr_node != null:
					if p_id != "kor_lacefan_glow_globe":
						_strip_accidental_emissives(pr_node)
					_prop_protos[p_id] = pr_node


static func _strip_accidental_emissives(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm := mi.mesh.surface_get_material(si)
				if sm is StandardMaterial3D and not String(mi.name).to_lower().contains("lantern") and not String(mi.name).to_lower().contains("lacefan"):
					(sm as StandardMaterial3D).emission_enabled = false
	for ch: Node in n.get_children():
		_strip_accidental_emissives(ch)


func _exit_tree() -> void:
	_free_unparented_protos()


func _free_unparented_protos() -> void:
	for k: Variant in _kit_protos.keys():
		var n := _kit_protos[k] as Node
		if n != null and is_instance_valid(n) and n.get_parent() == null:
			n.free()
	_kit_protos.clear()
	for k2: Variant in _prop_protos.keys():
		var n2 := _prop_protos[k2] as Node
		if n2 != null and is_instance_valid(n2) and n2.get_parent() == null:
			n2.free()
	_prop_protos.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_unparented_protos()


# ==============================================================================
# 1. CURATED HERO CAMERAS & `[Carnivore]` / `[Hazard]` POIs ACROSS ALL 9 STATIONS
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var spec := [0.0, 0.0, 5.5, 0.0, -30.0, 2.0]
	match station_id:
		"summit":
			spec = [-26.0, 88.0, 5.4, 8.0, 122.0, -2.2]
		"sima":
			spec = [-16.0, -104.0, 5.2, 6.0, -10.0, -36.0]
		"hollow":
			spec = [-48.0, 38.0, 3.8, -14.0, -10.0, 0.8]
		"planthell":
			spec = [-16.0, 24.0, 3.4, -36.0, 2.0, 1.4]
		"basin":
			spec = [-52.0, 4.0, 3.6, -20.0, -24.0, 1.6]
		"gorge":
			spec = [-34.0, 22.0, 4.2, 10.0, -12.0, 1.2]
		"trench":
			spec = [-8.0, -58.0, 4.2, -10.0, 24.0, -3.5]
		"hoar":
			spec = [-30.0, 26.0, 4.0, 18.0, -14.0, 0.9]
		"silkhead":
			spec = [-125.0, 6.0, 5.8, 112.0, 4.0, -4.5]
	var ex := float(spec[0])
	var ez := float(spec[1])
	var tx := float(spec[3])
	var tz := float(spec[4])
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {
		"eye": Vector3(ex, eg + float(spec[2]), ez),
		"target": Vector3(tx, tg + float(spec[5]), tz),
	}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var out: Array = []
	match station_id:
		"summit":
			var y_rf := float(sampler.call("terrain_h", -68.0, -12.0))
			out.append({
				"label": "[Flora] Crimson Rainbow-Fan Silt Garden & Coin-Trees",
				"eye": Vector3(-75.5, y_rf + 2.1, -5.5),
				"target": Vector3(-68.0, y_rf + 0.65, -12.0),
			})
			var y_lp := float(sampler.call("terrain_h", -52.0, 48.0))
			out.append({
				"label": "[Carnivore Tier 1] Summit Bog Lace-Pitchers & Sun-Pitchers",
				"eye": Vector3(-57.2, y_lp + 1.45, 52.8),
				"target": Vector3(-52.0, y_lp + 0.55, 48.0),
			})
		"sima":
			var y_fl := maxf(float(sampler.call("terrain_h", 6.0, -8.0)), float(sampler.call("water_h", 6.0, -8.0)))
			out.append({
				"label": "[Carnivore Tier 2-3] Sima Floor Great Sundews, Dew-Curtains & Spore-Cannons",
				"eye": Vector3(-8.5, y_fl + 2.4, 4.5),
				"target": Vector3(4.5, y_fl + 1.1, -7.5),
			})
		"hollow":
			var y_tp := maxf(float(sampler.call("terrain_h", -36.0, -32.0)), float(sampler.call("water_h", -36.0, -32.0)))
			out.append({
				"label": "[Carnivore Tier 3-4] Victoria Trap-Pads, Punji-Pits & Safe-Cairn Causeway",
				"eye": Vector3(-23.5, y_tp + 2.5, -17.5),
				"target": Vector3(-36.0, y_tp + 0.35, -31.5),
			})
		"planthell":
			var y_ph := float(sampler.call("terrain_h", -28.0, 8.0))
			out.append({
				"label": "[Plant Hell Tier 4] Man-Eaters, Coil-Tendrils, Numbthorns & Punji-Pits",
				"eye": Vector3(-19.5, y_ph + 2.15, 16.5),
				"target": Vector3(-28.5, y_ph + 1.05, 7.5),
			})
			var y_mk := float(sampler.call("terrain_h", -56.0, 62.0))
			out.append({
				"label": "[Milking Compound] Staked Carnivore-Milking Pen, Chitin Tongs & Reagent Bales",
				"eye": Vector3(-56.0, y_mk + 2.45, 71.5),
				"target": Vector3(-56.0, y_mk + 1.05, 60.5),
			})
			out.append({
				"label": "[Sub-Canopy Vault] Multi-Tier Rainforest Ceiling, Banyan Prop-Roots & Liana Spans",
				"eye": Vector3(-48.0, y_mk + 2.15, 78.5),
				"target": Vector3(-56.0, y_mk + 11.5, 48.0),
			})
		"gorge":
			var y_sp := maxf(float(sampler.call("terrain_h", 10.0, -12.0)), float(sampler.call("water_h", 10.0, -12.0)))
			out.append({
				"label": "[Carnivore Oasis] Lethal Spring Ring — Bear-Traps, Numbthorns & Bone Stakes",
				"eye": Vector3(-26.0, y_sp + 3.6, 22.0),
				"target": Vector3(8.0, y_sp + 0.9, -10.0),
			})
		"basin":
			var y_bs := float(sampler.call("terrain_h", -23.5, -21.0))
			out.append({
				"label": "[Fauna] Saddled Tepui Riding-Toads & Rainbow-Fan Shore",
				"eye": Vector3(-27.8, y_bs + 1.55, -16.8),
				"target": Vector3(-23.2, y_bs + 0.65, -21.4),
			})
		"trench":
			var ex_tr := 15.2
			var ez_tr := -38.8
			var y_eye_tr := float(sampler.call("terrain_h", ex_tr, ez_tr))
			var y_tr := float(sampler.call("terrain_h", 11.8, -33.2))
			out.append({
				"label": "[Fauna] Scarp Pronghorns & Orographic Crest Divide",
				"eye": Vector3(ex_tr, maxf(y_eye_tr, y_tr) + 1.45, ez_tr),
				"target": Vector3(11.8, y_tr + 0.85, -33.2),
			})
		"hoar":
			var y_hr := float(sampler.call("terrain_h", -19.5, -16.0))
			out.append({
				"label": "[Cryo-Carnivores] Frost-Tank Freeze-Crust Urns & Greasy Butterworts",
				"eye": Vector3(-25.5, y_hr + 1.65, -20.5),
				"target": Vector3(-17.5, y_hr + 0.45, -15.5),
			})
		"silkhead":
			var y_sh := float(sampler.call("terrain_h", -112.0, 2.0))
			out.append({
				"label": "[Silkhead] Colonial Silk-Spiders, Golden-Cable Bridge & Ham Carvings",
				"eye": Vector3(-118.2, y_sh + 1.85, 4.2),
				"target": Vector3(-111.5, y_sh + 0.65, 1.5),
			})
	return out


# ==============================================================================
# 2. MAIN STATION ORCHESTRATOR (`apply_station`)
# ==============================================================================

func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "korona" or world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_kr_root.visible = true
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam
	_active_hazard_world = hazard_world
	_carnivores.bind_hazard_world(hazard_world)

	var stats := {
		"station": station_id,
		"landforms_placed": 0,
		"trees_placed": 0,
		"subcanopy_midstory_placed": 0,
		"canopy_liana_spans": 0,
		"canopy_epiphytes_placed": 0,
		"far_canopy_trees_placed": 0,
		"understory_placed": 0,
		"tier1_carnivores_placed": 0,
		"active_traps_placed": 0,
		"active_traps_by_species": {},
		"ambient_prey_placed": 0,
		"fauna_total": 0,
		"fauna_by_species": {},
		"buildings_and_setpieces": 0,
		"trade_cargo_placed": 0,
		"hazards_added": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
	}

	_bind_ambient_climate_fields(station_id, hazard_world)
	var far_tr: Node3D = get_parent().get("far_terrain_root") as Node3D if (get_parent() != null and get_parent().get("far_terrain_root") is Node3D) else null
	var gst: Dictionary = _ground_pass.apply_ground_shader(station_id, world_root, far_tr, sampler)
	stats["ground_surfaces_upgraded"] = int(gst.get("ground_surfaces_upgraded", 0))
	var hov_g := curated_hero_override(station_id, sampler)
	var cam_g := Vector2((hov_g.get("eye", Vector3.ZERO) as Vector3).x, (hov_g.get("eye", Vector3.ZERO) as Vector3).z)
	stats["ground_micro_relief_placed"] = _ground_pass.scatter_ground_micro_relief(_kr_root, station_id, sampler, cam_g)
	_stage_geology_and_culture(station_id, sampler, hazard_world, stats)
	_populate_5stage_flora_and_tier1_bogs(station_id, sampler, stats)
	_populate_stationary_carnivore_traps_and_fauna(station_id, sampler, hazard_world, stats)

	_carnivores.step(0.15, sampler, null)
	_fauna.step(0.15, sampler)

	stats["active_traps_by_species"] = _carnivores.species_counts.duplicate()
	var at_tot := 0
	for tk: String in _carnivores.species_counts.keys():
		at_tot += int(_carnivores.species_counts[tk])
	stats["active_traps_placed"] = at_tot

	stats["fauna_by_species"] = _fauna.species_counts.duplicate()
	var fn_tot := 0
	for fk: String in _fauna.species_counts.keys():
		fn_tot += int(_fauna.species_counts[fk])
	stats["fauna_total"] = fn_tot
	stats["hazards_added"] = _env_hazard_ids.size() + _carnivores._added_hazard_ids.size()

	last_stats = stats
	return stats


func _add_env_hazard(hazard_world: Variant, hz_id: String, pos: Vector3, spec: Dictionary) -> void:
	if hazard_world == null:
		return
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return
	var d := spec.duplicate(true)
	d["look"] = false
	hz_set.call("add", KHazard.record(hz_id, pos, d))
	_env_hazard_ids.append(hz_id)


func _bind_ambient_climate_fields(station_id: String, hazard_world: Variant) -> void:
	if hazard_world == null:
		return
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("provide"):
		return
	# Scale-model 5.1 barometric law P(h) = 1.60 * exp(-h / 8000) atm + station thermal regimes!
	var temp_c := 22.0
	match station_id:
		"planthell":
			temp_c = 38.5 # Abyssal 1.93 atm muggy heat
		"hollow":
			temp_c = 31.0
		"gorge":
			temp_c = 28.0
		"basin":
			temp_c = 27.0
		"hoar":
			temp_c = -9.5 # +3,760 m 0.80 atm freezing table!
		"silkhead":
			temp_c = 3.5
		"summit", "sima", "trench":
			temp_c = 17.5
	hz_set.call("provide", "pressure", func(p: Vector3, _t: float) -> float: return 1.60 * exp(-p.y / 8000.0))
	hz_set.call("provide", "temperature", func(_p: Vector3, _t: float) -> float: return temp_c)


# ==============================================================================
# 3. TEPUI GEOLOGY, WATERFALLS, SILK SPANS, HAM CARVINGS & MILKING SETPIECES
# ==============================================================================

func _stage_geology_and_culture(station_id: String, sampler: RefCounted, hazard_world: Variant, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(0x4B4F5230 + station_id.hash())
	var hero_ov := curated_hero_override(station_id, sampler)
	var cam_2d := Vector2((hero_ov.get("eye", Vector3.ZERO) as Vector3).x, (hero_ov.get("eye", Vector3.ZERO) as Vector3).z)
	var tgt_2d := Vector2((hero_ov.get("target", Vector3.ZERO) as Vector3).x, (hero_ov.get("target", Vector3.ZERO) as Vector3).z)

	match station_id:
		"summit":
			# Pedestal orthoquartzite rock mushrooms, quartz crystal pockets, tannin cataract veil, Hum shrine & lip fall hazard!
			for mi: int in range(18):
				var mx := lerpf(-210.0, 210.0, rng.next())
				var mz := lerpf(-190.0, 118.0, rng.next())
				if Vector2(mx + 46.0, mz - 88.0).length() < 18.0 or Vector2(mx + 68.0, mz + 12.0).length() < 16.0:
					continue
				if Vector2(mx, mz).distance_to(cam_2d) < 20.0 or _in_sight_cone(Vector2(mx, mz), cam_2d, tgt_2d, 14.0):
					continue
				_place_quartzite_mushroom(sampler, mx, mz, 2.2 + rng.next() * 3.4, 3.4 + rng.next() * 4.5, rng.next() * TAU)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			for cp: Vector2 in [Vector2(-20.5, 95.5), Vector2(-32.0, 96.0), Vector2(28.0, 108.0), Vector2(-58.0, -24.0)]:
				_place_quartz_crystal_pocket(sampler, cp.x, cp.y, 1.25, rng)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			_place_quartzite_mushroom(sampler, -28.0, 116.0, 3.6, 5.8, 0.4)
			_place_quartzite_mushroom(sampler, 29.0, 120.0, 4.1, 6.4, 1.9)
			_place_jointed_outcrop(sampler, -19.0, 102.0, 2.8, 1.8, 0.65)
			_place_jointed_outcrop(sampler, 18.5, 98.0, 3.2, 2.1, -0.45)
			_place_jointed_outcrop(sampler, -44.0, 66.0, 3.8, 2.4, 1.15)
			stats["landforms_placed"] = int(stats["landforms_placed"]) + 5
			_build_tannin_waterfall(Vector3(12.0, 1958.8, 134.0), 14.0, 240.0, 28.0)
			_place_kit_building("kor_hum_shrine", sampler, -82.0, 62.0, 0.45, stats)
			_build_ham_contour_panel(sampler, -76.0, 66.0, 0.35, stats)
			_add_env_hazard(hazard_world, "kor_summit_lip_fall", Vector3(0.0, 1958.0, 144.0), {
				"kind": "fall", "danger": 1.0, "shape": {"type": "box", "w": 420.0, "d": 18.0, "h": 180.0, "y0": -160.0}
			})

		"sima":
			# Twin plunging blackwater rim waterfalls, Sima shaft quartz druzes, summit pedestal rocks & circular rim fall hazard!
			_build_tannin_waterfall(Vector3(8.0, 1858.8, -86.0), 9.5, 131.0, 14.0)
			_build_tannin_waterfall(Vector3(-14.0, 1858.6, -82.0), 6.5, 131.0, 12.0)
			for si: int in range(12):
				var sa := float(si) / 12.0 * TAU
				var sr := 108.0 + rng.next() * 55.0
				_place_quartzite_mushroom(sampler, 6.0 + cos(sa) * sr, -8.0 + sin(sa) * sr, 2.4 + rng.next() * 2.8, 3.6 + rng.next() * 3.5, sa)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			for ci: int in range(4):
				var ca := float(ci) / 4.0 * TAU + 0.4
				_place_quartz_crystal_pocket(sampler, 6.0 + cos(ca) * 28.0, -8.0 + sin(ca) * 28.0, 1.25, rng)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			_add_env_hazard(hazard_world, "kor_sima_shaft_fall", Vector3(6.0, 1858.0, -8.0), {
				"kind": "fall", "danger": 0.95, "shape": {"type": "cyl", "r": 92.0, "y0": -125.0, "h": 128.0}
			})

		"hollow":
			# Toad-Men Ham-cairn safe causeway stones every 13 m + Toad stilt hut & reed landing + 7 bladderpool sucking hazards!
			for xi: int in range(-10, 11):
				var px := float(xi) * 13.5
				var pz := -0.72 * px + 16.0 * sin(px * 0.022)
				_place_safe_path_cairn(sampler, px + 2.4, pz + 2.0, rng, stats)
			for fg_c: Vector2 in [Vector2(-25.5, -20.5), Vector2(-22.0, -23.5), Vector2(-18.5, -26.5)]:
				_place_safe_path_cairn(sampler, fg_c.x, fg_c.y, rng, stats)
			_place_kit_building("kor_toad_stilt_hut", sampler, -112.0, 84.0, -0.65, stats)
			_place_kit_building("kor_guide_canoe_stage", sampler, -98.0, 72.0, -0.55, stats)
			_place_trade_bale(sampler, -104.0, 78.0, 0.35, true, stats)

			var bpools := [
				Vector3(-38.0, -668.2, -34.0), Vector3(46.0, -668.2, 28.0), Vector3(-78.0, -668.2, 22.0),
				Vector3(76.0, -668.2, -32.0), Vector3(-12.0, -668.2, 76.0), Vector3(14.0, -668.2, -82.0),
				Vector3(-92.0, -668.2, -74.0),
			]
			var brads := [22.0, 23.0, 19.0, 20.0, 21.0, 18.0, 17.0]
			for bi: int in range(bpools.size()):
				_add_env_hazard(hazard_world, "kor_bladderpool_%d" % bi, bpools[bi], {
					"kind": "drown",
					"effects": [{"effect": "hold", "dose": 0.85, "danger": 0.45}, {"effect": "drown", "dose": 0.55, "danger": 0.40}],
					"shape": {"type": "cyl", "r": brads[bi], "y0": -2.6, "h": 4.2},
					"move": {"speed": 0.36, "sink": 0.45, "pull": 1.6},
				})
			# Sticky blood-bulb styptic moor slow/bleed patches off the safe path
			for sm_pt: Vector2 in [Vector2(8.0, 38.0), Vector2(-56.0, -6.0), Vector2(44.0, -56.0)]:
				var sy := float(sampler.call("terrain_h", sm_pt.x, sm_pt.y))
				_add_env_hazard(hazard_world, "kor_bloodbulb_moor_%d" % int(absf(sm_pt.x)), Vector3(sm_pt.x, sy, sm_pt.y), {
					"kind": "thorn",
					"effects": [{"effect": "bleed", "dose": 0.95, "danger": 0.25}],
					"shape": {"type": "cyl", "r": 16.0, "y0": -0.3, "h": 1.8},
					"move": {"speed": 0.68},
				})

		"planthell":
			# Flow-banded obsidian & frothy perlite dome ribs strictly along the lower basal apron toe (`r = 224..248 m`, never perched sideways up on the steep dome wall!) + fumarole steam vents + staked KT7 Carnivore-Milking Compound!
			for oi: int in range(14):
				var ang_o := lerpf(0.05, PI * 0.46, float(oi) / 13.0)
				var rad_o := 224.0 + float(oi % 3) * 11.0
				var ox := clampf(-255.0 + cos(ang_o) * rad_o, -234.0, 234.0)
				var oz := clampf(-245.0 + sin(ang_o) * rad_o, -234.0, 234.0)
				var sl_o := float(sampler.call("slope_deg", ox, oz)) if sampler.has_method("slope_deg") else 0.0
				if sl_o > 24.0:
					continue
				_place_obsidian_rib(sampler, ox, oz, 2.8 + rng.next() * 3.4, oi % 3 == 0, rng.next() * TAU)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			for vp: Vector2 in [Vector2(-108.0, -96.0), Vector2(-132.0, -68.0), Vector2(-82.0, -124.0)]:
				_place_steam_vent(sampler, vp.x, vp.y)
				var vy := float(sampler.call("terrain_h", vp.x, vp.y))
				_add_env_hazard(hazard_world, "kor_dome_vent_%d" % int(absf(vp.x)), Vector3(vp.x, vy, vp.y), {
					"kind": "heat",
					"effects": [{"effect": "burn", "dose": 1.8, "danger": 0.80}, {"effect": "suffocate", "dose": 1.1, "danger": 0.65}],
					"shape": {"type": "cyl", "r": 8.5, "y0": -0.5, "h": 6.0},
				})
			# Razor volcanic-glass talus apron hazard at the toe of Obsidian Pancake Dome #1
			_add_env_hazard(hazard_world, "kor_obsidian_talus_thorn", Vector3(-96.0, -1488.0, -88.0), {
				"kind": "thorn",
				"effects": [{"effect": "bleed", "dose": 2.2, "danger": 0.55}],
				"shape": {"type": "cyl", "r": 34.0, "y0": -4.0, "h": 12.0},
				"move": {"speed": 0.62},
			})
			_build_carnivore_milking_compound(sampler, -56.0, 62.0, stats)
			for bw_pt: Vector2 in [Vector2(-38.0, 38.0), Vector2(-34.0, 18.0), Vector2(-14.0, 10.0)]:
				_place_bone_warning_stake(sampler, bw_pt.x, bw_pt.y, rng.next() * TAU, stats)

		"basin":
			# Toad-Men stilt hall, canoe stage, reagent dryer & pressed rainbow-fan reagent bales!
			_place_kit_building("kor_toad_stilt_hut", sampler, -30.0, -24.0, 0.35, stats)
			_place_kit_building("kor_guide_canoe_stage", sampler, -18.0, -32.0, 0.15, stats)
			_place_kit_building("kor_reagent_dryer", sampler, 28.0, 16.0, -0.45, stats)
			_place_trade_bale(sampler, 24.0, 14.0, 0.25, true, stats)
			_place_trade_bale(sampler, 25.2, 14.4, 0.65, true, stats)

		"gorge":
			# Bone warning stakes ringing the lethal oasis spring + red quartzite hoodoo columns!
			for gi: int in range(6):
				var ga := float(gi) / 6.0 * TAU + 0.2
				_place_bone_warning_stake(sampler, 10.0 + cos(ga) * 38.0, -12.0 + sin(ga) * 38.0, ga + PI, stats)
			for hi: int in range(10):
				var hx := lerpf(-165.0, 165.0, rng.next())
				var hz := lerpf(-180.0, 180.0, rng.next())
				if Vector2(hx - 10.0, hz + 12.0).length() < 52.0:
					continue
				_place_quartzite_mushroom(sampler, hx, hz, 2.0 + rng.next() * 2.5, 4.5 + rng.next() * 5.5, rng.next() * TAU, true)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1

		"trench":
			# Crest prow orthoquartzite fins + Ham wind-shrine + white halite slabs on the dry east flank!
			for fi: int in range(8):
				var fz := -110.0 + float(fi) * 28.0
				var fx := 16.0 * sin(fz * 0.011)
				if Vector2(fx, fz).distance_to(cam_2d) < 22.0 or _in_sight_cone(Vector2(fx, fz), cam_2d, tgt_2d, 11.0):
					continue
				_place_quartzite_mushroom(sampler, fx, fz, 1.8 + rng.next() * 1.6, 5.2 + rng.next() * 4.0, 0.2)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			_place_kit_building("kor_hum_shrine", sampler, -13.5, -48.0, 0.25, stats)
			_build_ham_contour_panel(sampler, -4.5, -50.0, -0.35, stats)

		"hoar":
			# Frozen blue seep-line icefalls, stepped frost-shattered quartzite outcrops, Hoar-clan lodge & peat smokehouse, and Frost-Tank freeze-crust tarn hazards!
			_build_seep_icefall(Vector3(22.0, 3758.5, 178.0), 15.0, 165.0)
			_build_seep_icefall(Vector3(-58.0, 3758.5, 176.0), 11.0, 150.0)
			for ho_pt: Array in [[-38.0, -4.0, 3.4, 2.1, 0.4], [54.0, -28.0, 4.0, 2.6, 1.2], [-14.0, 42.0, 3.0, 1.9, -0.7]]:
				_place_jointed_outcrop(sampler, float(ho_pt[0]), float(ho_pt[1]), float(ho_pt[2]), float(ho_pt[3]), float(ho_pt[4]), false)
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			_place_kit_building("kor_hoar_lodge", sampler, -64.0, -18.0, 0.55, stats)
			_place_kit_building("kor_peat_smokehouse", sampler, -78.0, -8.0, 0.35, stats)
			_place_trade_bale(sampler, -60.0, -14.0, 0.15, true, stats)
			for ft_pt: Vector2 in [Vector2(-16.0, -14.0), Vector2(-58.0, 18.0), Vector2(76.0, 28.0)]:
				var fy := float(sampler.call("terrain_h", ft_pt.x, ft_pt.y))
				_add_env_hazard(hazard_world, "kor_frosttank_rim_%d" % int(absf(ft_pt.x * 10.0)), Vector3(ft_pt.x, fy, ft_pt.y), {
					"kind": "cold",
					"effects": [{"effect": "freeze", "dose": 1.35, "danger": 0.45}],
					"shape": {"type": "cyl", "r": 9.5, "y0": -0.5, "h": 2.2},
					"move": {"speed": 0.52},
				})

		"silkhead":
			# Twin Golden-Cable wild-silk suspension bridges spanning the +3,620 m rim lips (-106 -> +110 m), stepped rim outcrops, gorge winch, silk loft, smudge arbor & Ham carvings!
			_build_golden_cable_silk_span(sampler, -106.0, -8.0, 110.0, -8.0, 6.2, stats)
			_build_golden_cable_silk_span(sampler, -106.0, 26.0, 110.0, 22.0, 6.8, stats)
			for sk_pt: Array in [[-119.0, 32.0, 3.4, 2.2, 0.3], [-122.0, -28.0, 3.8, 2.5, 1.1], [118.0, 8.0, 4.2, 2.8, -0.5]]:
				_place_jointed_outcrop(sampler, float(sk_pt[0]), float(sk_pt[1]), float(sk_pt[2]), float(sk_pt[3]), float(sk_pt[4]))
				stats["landforms_placed"] = int(stats["landforms_placed"]) + 1
			_build_cantilever_gorge_winch(sampler, -105.0, 9.0, stats)
			_place_kit_building("sh_silk_loft", sampler, -132.0, 14.0, 1.55, stats)
			_place_kit_building("sh_spider_smudge_arbor", sampler, -116.0, -18.0, 1.25, stats)
			_build_ham_contour_panel(sampler, -111.0, -1.5, 1.57, stats)
			_place_trade_bale(sampler, -115.0, 6.5, 0.25, false, stats)
			_place_trade_bale(sampler, -113.8, 7.1, 0.75, true, stats)
			_add_env_hazard(hazard_world, "kor_silkhead_chasm_fall", Vector3(0.0, 3618.0, 0.0), {
				"kind": "fall", "danger": 1.0, "shape": {"type": "box", "w": 152.0, "d": 480.0, "h": 520.0, "y0": -515.0}
			})


func _place_quartzite_mushroom(sampler: RefCounted, wx: float, wz: float, r_cap: float, h_tot: float, yaw: float, rust: bool = false) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	if not is_finite(gy):
		return
	var mat: Material = _pbr_mats["quartzite_rust" if rust else "quartzite_black"]
	var seed_i: int = absi(int(wx * 31.0 + wz * 17.0)) + 103
	var grp := KrLandformsAndProps.build_tepui_pedestal_tor(r_cap, h_tot, mat, _pbr_mats["moss_cap"], seed_i, rust)
	grp.position = Vector3(wx, gy - 0.18, wz)
	grp.rotation.y = yaw
	_kr_root.add_child(grp)


func _place_jointed_outcrop(sampler: RefCounted, wx: float, wz: float, w_m: float, h_m: float, yaw: float, with_moss: bool = true) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	if not is_finite(gy):
		return
	var seed_i: int = absi(int(wx * 19.0 - wz * 23.0)) + 311
	var grp := KrLandformsAndProps.build_jointed_block_outcrop(w_m, h_m, _pbr_mats["quartzite_black"], _pbr_mats["moss_cap"] if with_moss else null, seed_i)
	grp.position = Vector3(wx, gy - 0.12, wz)
	grp.rotation.y = yaw
	_kr_root.add_child(grp)


func _place_obsidian_rib(sampler: RefCounted, wx: float, wz: float, h_rib: float, perlite: bool, yaw: float) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	if not is_finite(gy):
		return
	var seed_i: int = absi(int(wx * 13.0 + wz * 29.0)) + 509
	var grp := KrLandformsAndProps.build_obsidian_coulee_rib(h_rib, perlite, _pbr_mats["obsidian_flow"], _pbr_mats["perlite_froth"], seed_i)
	grp.position = Vector3(wx, gy - 0.25, wz)
	grp.rotation.y = yaw
	_kr_root.add_child(grp)


func _place_quartz_crystal_pocket(sampler: RefCounted, wx: float, wz: float, sc: float, rng: RefCounted) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	if not is_finite(gy):
		return
	var grp := KrLandformsAndProps.build_quartz_druze_pocket(sc, _pbr_mats["quartz_crystal"], _pbr_mats["quartzite_black"], rng)
	grp.position = Vector3(wx, gy - 0.08, wz)
	_kr_root.add_child(grp)


func _build_tannin_waterfall(lip_pos: Vector3, width: float, drop_h: float, out_run: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 14
	var cols := 6
	var grid: Array[Array] = []
	for r: int in range(rows + 1):
		var v := float(r) / float(rows)
		var row_a: Array = []
		for c: int in range(cols + 1):
			var u := float(c) / float(cols)
			var lx := (u - 0.5) * width * (1.0 + 0.35 * v)
			var ly := -drop_h * (v * v * 0.85 + v * 0.15)
			var lz := out_run * sin(v * PI * 0.5)
			row_a.append([lip_pos + Vector3(lx, ly, lz), Vector3(0.0, 0.2, 1.0).normalized(), Vector2(u, v), Color.WHITE])
		grid.append(row_a)
	for r: int in range(rows):
		for c: int in range(cols):
			KrFlora._tri(st, grid[r][c], grid[r + 1][c], grid[r][c + 1])
			KrFlora._tri(st, grid[r][c + 1], grid[r + 1][c], grid[r + 1][c + 1])
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "KoronaTanninWaterfall"
	mi.mesh = st.commit()
	mi.material_override = _pbr_mats["tannin_waterfall"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kr_root.add_child(mi)
	var mist := CPUParticles3D.new()
	mist.position = lip_pos + Vector3(0.0, -drop_h + 1.5, out_run)
	mist.amount = 24
	mist.lifetime = 3.2
	var mq := QuadMesh.new()
	mq.size = Vector2(width * 0.95, width * 0.95)
	mq.material = _pbr_mats["steam_puff"]
	mist.mesh = mq
	mist.direction = Vector3(0.0, 1.0, 0.35)
	mist.spread = 42.0
	mist.initial_velocity_min = 1.4
	mist.initial_velocity_max = 3.2
	mist.gravity = Vector3(0.0, 0.22, 0.0)
	_kr_root.add_child(mist)


func _build_seep_icefall(lip_pos: Vector3, width: float, drop_h: float) -> void:
	var mi := KrLandformsAndProps.build_sculpted_seep_icefall(width, drop_h, _pbr_mats["seep_ice"])
	mi.position = lip_pos
	_kr_root.add_child(mi)


func _place_steam_vent(sampler: RefCounted, wx: float, wz: float) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var cp := CPUParticles3D.new()
	cp.position = Vector3(wx, gy + 0.3, wz)
	cp.amount = 18
	cp.lifetime = 3.4
	var qm := QuadMesh.new()
	qm.size = Vector2(2.2, 2.2)
	qm.material = _pbr_mats["steam_puff"]
	cp.mesh = qm
	cp.direction = Vector3(0.08, 1.0, 0.04)
	cp.spread = 16.0
	cp.initial_velocity_min = 0.8
	cp.initial_velocity_max = 1.6
	cp.gravity = Vector3(0.0, 0.18, 0.0)
	_kr_root.add_child(cp)


func _place_kit_building(proto_id: String, sampler: RefCounted, wx: float, wz: float, yaw: float, stats: Dictionary) -> Node3D:
	var gy := float(sampler.call("terrain_h", wx, wz))
	if not is_finite(gy):
		return null
	var inst: Node3D = null
	if _kit_protos.has(proto_id):
		inst = (_kit_protos[proto_id] as Node3D).duplicate() as Node3D
	else:
		# Clean 1K-PBR zero-metal rattan-and-quartzite procedural fallback hut
		inst = Node3D.new()
		inst.name = proto_id
		OhSereneFauna._add_taper(inst, 2.4, 2.2, 2.4, Vector3(0.0, 1.2, 0.0), _pbr_mats["rattan_weave"], Vector3.ZERO, 8)
		OhSereneFauna._add_taper(inst, 2.9, 0.2, 1.8, Vector3(0.0, 3.1, 0.0), _pbr_mats["timber_dark"], Vector3.ZERO, 8)
	inst.position = Vector3(wx, gy - 0.08, wz)
	inst.rotation.y = yaw
	inst.set_meta("krator", {"id": proto_id, "kit": "korona", "name": proto_id, "biome": "korona"})
	_kr_root.add_child(inst)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1
	return inst


func _build_ham_contour_panel(sampler: RefCounted, wx: float, wz: float, yaw: float, stats: Dictionary) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var stele := KrLandformsAndProps.build_ham_carved_monolith(_pbr_mats["quartzite_black"], _pbr_mats["quartzite_rust"], _pbr_mats["moss_cap"], absi(int(wx * 17.0 + wz * 13.0)) + 811)
	stele.position = Vector3(wx, gy - 0.06, wz)
	stele.rotation.y = yaw
	_kr_root.add_child(stele)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1


func _place_safe_path_cairn(sampler: RefCounted, wx: float, wz: float, _rng: RefCounted, stats: Dictionary) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var crn := KrLandformsAndProps.build_safe_slab_cairn(_pbr_mats["quartzite_black"], _pbr_mats["moss_cap"], absi(int(wx * 23.0 + wz * 31.0)) + 401)
	crn.position = Vector3(wx, gy - 0.04, wz)
	_kr_root.add_child(crn)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1


func _place_bone_warning_stake(sampler: RefCounted, wx: float, wz: float, yaw: float, stats: Dictionary) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var stk := Node3D.new()
	stk.name = "KoronaManEaterBoneWarningStake"
	stk.position = Vector3(wx, gy - 0.06, wz)
	stk.rotation.y = yaw
	KrLandformsAndProps._add_beam(stk, Vector3(0.0, -0.10, 0.0), Vector3(0.06, 1.72, 0.04), 0.052, _pbr_mats["timber_dark"])
	KrLandformsAndProps._add_beam(stk, Vector3(-0.34, 1.32, 0.02), Vector3(0.38, 1.38, 0.02), 0.034, _pbr_mats["timber_dark"])
	KrLandformsAndProps._add_torus(stk, Vector3(0.04, 1.35, 0.03), 0.075, 0.028, Vector3.ZERO, _pbr_mats["rattan_weave"])
	# Sculpted lofted cranium + horn tines atop stake
	var c_bn := Color(0.92, 0.88, 0.78)
	var sk_st := [
		[Vector3(0.06, 1.68, 0.22), 0.035, 0.030, 0.025, c_bn, c_bn],
		[Vector3(0.06, 1.73, 0.12), 0.085, 0.075, 0.060, c_bn, c_bn],
		[Vector3(0.06, 1.76, 0.00), 0.125, 0.105, 0.085, c_bn, c_bn],
		[Vector3(0.06, 1.74, -0.10), 0.055, 0.055, 0.045, c_bn, c_bn],
	]
	stk.add_child(KrNativeFauna._loft_organic_body(sk_st, _pbr_mats["bone_ivory"], 18, 2))
	for sgn_b: float in [-1.0, 1.0]:
		KrNativeFauna._build_continuous_limb(stk, [
			Vector3(0.06 + sgn_b * 0.08, 1.78, 0.02),
			Vector3(0.06 + sgn_b * 0.18, 1.94, -0.02),
			Vector3(0.06 + sgn_b * 0.14, 2.04, -0.08),
		], [0.028, 0.018, 0.005], [c_bn, c_bn, c_bn], _pbr_mats["bone_ivory"], 12, 2)
	stk.set_meta("krator", {"id": "kor_bone_warning_stake", "kit": "korona", "name": "Carnivore-Mire Bone Warning Stake"})
	_kr_root.add_child(stk)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1


func _place_trade_bale(sampler: RefCounted, wx: float, wz: float, yaw: float, is_reagent_bale: bool, stats: Dictionary) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var bale := KrLandformsAndProps.build_trade_cargo(is_reagent_bale, _pbr_mats["timber_dark"], _pbr_mats["rattan_weave"], _pbr_mats["golden_silk"], _pbr_mats["crimson_bale"])
	bale.position = Vector3(wx, gy, wz)
	bale.rotation.y = yaw
	_kr_root.add_child(bale)
	stats["trade_cargo_placed"] = int(stats["trade_cargo_placed"]) + 1


func _build_carnivore_milking_compound(sampler: RefCounted, cx: float, cz: float, stats: Dictionary) -> void:
	# Staked KT7 Zero-Metal Carnivore-Milking Compound in `planthell`:
	# Reagent dryer, obsidian knapping shelter, lacefan lantern post, staked milking ring around captive
	# `maneater` & `numbthorn`, hydrated `kor_carnivore_milking_tongs` / `kor_pitcher_chitin_shield` / `kor_numbthorn_blowpipe`, and reagent bales!
	_place_kit_building("kor_reagent_dryer", sampler, cx - 15.0, cz - 8.5, 0.45, stats)
	_place_kit_building("kor_obsidian_knapping_shelter", sampler, cx + 15.5, cz - 7.5, -0.55, stats)
	_place_kit_building("kor_lacefan_lantern_post", sampler, cx - 5.8, cz + 4.8, 0.2, stats)

	var gy := float(sampler.call("terrain_h", cx, cz))
	var pen := Node3D.new()
	pen.name = "KT7_CarnivoreMilkingPen"
	pen.position = Vector3(cx, gy, cz)
	for pi: int in range(10):
		var pa := float(pi) / 10.0 * TAU
		if absf(pa - PI * 0.5) < 0.42:
			continue # walk-in south gate gap (`+Z`) facing `[Milking Compound]` POI!
		var post_p := Vector3(cos(pa) * 3.8, 0.0, sin(pa) * 3.8)
		OhSereneFauna._add_taper(pen, 0.07, 0.045, 1.35, post_p + Vector3(0.0, 0.65, 0.0), _pbr_mats["timber_dark"], Vector3.ZERO, 7)
		var na := float((pi + 1) % 10) / 10.0 * TAU
		var nxt_p := Vector3(cos(na) * 3.8, 0.0, sin(na) * 3.8)
		var mid := (post_p + nxt_p) * 0.5 + Vector3(0.0, 0.95, 0.0)
		var chord := post_p.distance_to(nxt_p)
		OhSereneFauna._add_taper(pen, 0.025, 0.025, chord, mid, _pbr_mats["golden_silk"], Vector3(90.0, rad_to_deg(atan2(nxt_p.x - post_p.x, nxt_p.z - post_p.z)), 0.0), 6)

	# Work trestle bench displaying hydrated `kor_carnivore_milking_tongs`, `kor_pitcher_chitin_shield`, `kor_numbthorn_blowpipe`, `kor_lacefan_glow_globe`!
	var bench := Node3D.new()
	bench.position = Vector3(-2.6, 0.0, 2.4)
	pen.add_child(bench)
	OhSereneFauna._add_ellipsoid(bench, Vector3(0.95, 0.06, 0.42), Vector3(0.0, 0.78, 0.0), _pbr_mats["rattan_weave"], Vector3.ZERO, 10)
	for lx: float in [-0.72, 0.72]:
		OhSereneFauna._add_taper(bench, 0.05, 0.04, 0.78, Vector3(lx, 0.39, 0.0), _pbr_mats["timber_dark"], Vector3.ZERO, 6)
	var prop_slots := [
		["kor_carnivore_milking_tongs", Vector3(-0.48, 0.86, 0.0), Vector3(90.0, 25.0, 0.0)],
		["kor_numbthorn_blowpipe", Vector3(0.05, 0.86, 0.12), Vector3(90.0, 82.0, 0.0)],
		["kor_lacefan_glow_globe", Vector3(0.58, 0.92, -0.05), Vector3.ZERO],
		["kor_pitcher_chitin_shield", Vector3(0.88, 0.48, 0.26), Vector3(-16.0, 22.0, 0.0)],
	]
	for ps: Array in prop_slots:
		var pk := str(ps[0])
		if _prop_protos.has(pk):
			var p_inst := (_prop_protos[pk] as Node3D).duplicate() as Node3D
			p_inst.position = ps[1] as Vector3
			p_inst.rotation_degrees = ps[2] as Vector3
			p_inst.set_meta("krator", {"id": pk, "kit": "korona", "name": pk})
			bench.add_child(p_inst)
	_kr_root.add_child(pen)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 2

	# Captive staked Man-Eater & Numb-Thorn inside the milking ring + stacked 24 kg reagent bales beside the trestle!
	_carnivores.spawn_trap(_kr_root, sampler, "maneater", cx - 0.9, cz - 0.6, 0.65, 0.96)
	_carnivores.spawn_trap(_kr_root, sampler, "numbthorn", cx + 1.4, cz - 0.4, -0.35, 0.94)
	_place_trade_bale(sampler, cx + 2.5, cz + 2.2, 0.3, true, stats)
	_place_trade_bale(sampler, cx + 3.1, cz + 2.4, 0.8, true, stats)
	_place_trade_bale(sampler, cx + 2.8, cz + 1.7, -0.2, true, stats)


func _build_golden_cable_silk_span(sampler: RefCounted, x0: float, z0: float, x1: float, z1: float, sag: float, stats: Dictionary) -> void:
	var y0 := float(sampler.call("terrain_h", x0, z0)) + 0.35
	var y1 := float(sampler.call("terrain_h", x1, z1)) + 0.35
	_place_kit_building("kor_silk_span_anchor", sampler, x0 - 3.0, z0, 0.0, stats)
	_place_kit_building("kor_silk_span_anchor", sampler, x1 + 3.0, z1, PI, stats)

	var span_grp := Node3D.new()
	span_grp.name = "SilkheadGoldenCableSpan"
	var p0 := Vector3(x0, y0, z0)
	var p1 := Vector3(x1, y1, z1)
	var yaw := atan2(p1.x - p0.x, p1.z - p0.z)
	var perp := Vector3(cos(yaw), 0.0, -sin(yaw))
	var steps := 44
	var st_silk := SurfaceTool.new()
	st_silk.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sgn: float in [-1.05, 1.05]:
		var rail_pts: Array[Vector3] = []
		var rail_rads: Array[float] = []
		var rail_cols: Array[Color] = []
		var sub_pts: Array[Vector3] = []
		var sub_rads: Array[float] = []
		for i: int in range(steps + 1):
			var u := float(i) / float(steps)
			var pc := p0.lerp(p1, u) - Vector3(0.0, 4.0 * sag * u * (1.0 - u), 0.0)
			rail_pts.append(pc + perp * sgn + Vector3(0.0, 1.08, 0.0))
			rail_rads.append(0.055)
			rail_cols.append(Color.WHITE)
			sub_pts.append(pc + perp * (sgn * 0.92) - Vector3(0.0, 0.06, 0.0))
			sub_rads.append(0.042)
		KrFlora._add_tube(st_silk, rail_pts, rail_rads, rail_cols, 7, false)
		KrFlora._add_tube(st_silk, sub_pts, sub_rads, rail_cols, 6, false)
	st_silk.generate_tangents()
	var cable_mi := MeshInstance3D.new()
	cable_mi.mesh = st_silk.commit()
	cable_mi.material_override = _pbr_mats["golden_silk"]
	span_grp.add_child(cable_mi)

	var plank_mesh := KrLandformsAndProps._build_chamfered_bar_mesh(Vector3(2.20, 0.10, 2.32), _pbr_mats["rattan_weave"])
	for i: int in range(steps):
		var u0 := float(i) / float(steps)
		var u1 := float(i + 1) / float(steps)
		var um := 0.5 * (u0 + u1)
		var pa_s := p0.lerp(p1, u0) - Vector3(0.0, 4.0 * sag * u0 * (1.0 - u0), 0.0)
		var pb_s := p0.lerp(p1, u1) - Vector3(0.0, 4.0 * sag * u1 * (1.0 - u1), 0.0)
		var pm := p0.lerp(p1, um) - Vector3(0.0, 4.0 * sag * um * (1.0 - um), 0.0)
		var pitch_deg := -rad_to_deg(atan2(pb_s.y - pa_s.y, Vector2(pb_s.x - pa_s.x, pb_s.z - pa_s.z).length()))
		var p_mi := MeshInstance3D.new()
		p_mi.mesh = plank_mesh
		p_mi.position = pm
		p_mi.rotation_degrees = Vector3(pitch_deg, rad_to_deg(yaw), 0.0)
		span_grp.add_child(p_mi)
		if i % 2 == 0:
			for sgn2: float in [-1.05, 1.05]:
				OhSereneFauna._add_taper(span_grp, 0.022, 0.022, 1.10, pm + perp * sgn2 + Vector3(0.0, 0.54, 0.0), _pbr_mats["golden_silk"], Vector3.ZERO, 10)
	span_grp.set_meta("krator", {"id": "kor_golden_cable_span", "kit": "korona", "name": "Silkhead 1.3 GPa Golden-Cable Suspension Bridge"})
	_kr_root.add_child(span_grp)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1


func _build_cantilever_gorge_winch(sampler: RefCounted, wx: float, wz: float, stats: Dictionary) -> void:
	var gy := float(sampler.call("terrain_h", wx, wz))
	var rig := KrLandformsAndProps.build_cantilever_gorge_winch(_pbr_mats["timber_dark"], _pbr_mats["quartzite_black"], _pbr_mats["rattan_weave"], _pbr_mats["golden_silk"])
	rig.position = Vector3(wx, gy, wz)
	_kr_root.add_child(rig)
	stats["buildings_and_setpieces"] = int(stats["buildings_and_setpieces"]) + 1


# ==============================================================================
# 4. 5-STAGE (`seedling`..`veteran`) FLORA & TIER-1 BOG CARNIVORES
# ==============================================================================

func _populate_5stage_flora_and_tier1_bogs(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(0x4B4F5246 + station_id.hash())
	var hero := curated_hero_override(station_id, sampler)
	var cam_2d := Vector2((hero.get("eye", Vector3.ZERO) as Vector3).x, (hero.get("eye", Vector3.ZERO) as Vector3).z)
	var tgt_2d := Vector2((hero.get("target", Vector3.ZERO) as Vector3).x, (hero.get("target", Vector3.ZERO) as Vector3).z)
	var placements: Dictionary = {}

	var woody_pool: Array = []
	var under_pool: Array = []
	var tier1_pool: Array = []
	var tree_goal := 48
	var under_goal := 95
	var tier1_goal := 75
	var center := Vector2.ZERO
	var span := 175.0

	match station_id:
		"summit":
			center = Vector2(-12.0, 24.0); span = 165.0
			woody_pool = ["cointree", "cointree", "tepui_bonnet"]
			under_pool = ["stormpod", "yellowtube", "wallfern"]
			tier1_pool = ["lacepitcher", "lacepitcher", "sunpitcher", "sunpitcher", "butterwort"]
			tree_goal = 54; under_goal = 95; tier1_goal = 90
			# Dedicated rich silt Rainbow-Fan reagent gardens at (-68, -12) and (74, 44), plus Tier-1 summit bog pitcher shelf at (-28, 46)!
			for rf_c: Vector2 in [Vector2(-68.0, -12.0), Vector2(74.0, 44.0)]:
				for ri: int in range(28):
					var ra := rng.next() * TAU
					var rr := sqrt(rng.next()) * 16.0
					var r_sp: String = ["rainbowfan_crimson", "rainbowfan_crimson", "rainbowfan_teal", "rainbowfan_gold"][ri % 4]
					_queue_plant(placements, r_sp, KrFlora.STAGES[ri % 5], rf_c.x + cos(ra) * rr, rf_c.y + sin(ra) * rr, sampler, rng, stats, false, false)
			for pi_s: int in range(22):
				var pa_s := float(pi_s) / 22.0 * TAU + rng.next() * 0.25
				var pr_s := 0.5 + sqrt(rng.next()) * 4.2
				var p_sp: String = ["lacepitcher", "sunpitcher", "bloodtrumpet", "cobralily", "butterwort"][pi_s % 5]
				_queue_plant(placements, p_sp, KrFlora.STAGES[2 + (pi_s % 3)], -52.0 + cos(pa_s) * pr_s, 48.0 + sin(pa_s) * pr_s, sampler, rng, stats, false, true)
			_queue_plant(placements, "cointree", "veteran", -46.5, 58.0, sampler, rng, stats, true, false)
			_queue_plant(placements, "tepui_bonnet", "mature", -56.0, 56.0, sampler, rng, stats, true, false)

		"sima":
			center = Vector2(6.0, -8.0); span = 155.0
			woody_pool = ["cointree", "tepui_bonnet", "lacefan"]
			under_pool = ["wallfern", "yellowtube", "rainbowfan_teal"]
			tier1_pool = ["cobralily", "bloodtrumpet", "sunpitcher", "lacepitcher"]
			tree_goal = 58; under_goal = 95; tier1_goal = 84
			# Hanging `carnmoss_curtain` & night-blue `monkeycup_vine` ringing the Sima collapse walls (`r = 76..88 m`)!
			for wi: int in range(36):
				var wa := float(wi) / 36.0 * TAU + rng.next() * 0.08
				var wx := 6.0 + cos(wa) * 81.0
				var wz := -8.0 + sin(wa) * 81.0
				var wy := float(sampler.call("terrain_h", wx, wz)) - 2.0
				var wsp := "monkeycup_vine" if (wi % 2 == 0) else "carnmoss_curtain"
				_queue_exact_hang(placements, wsp, KrFlora.STAGES[wi % 5], Vector3(wx, wy, wz), wa + PI, stats)

		"hollow":
			center = Vector2(0.0, 0.0); span = 185.0
			woody_pool = ["lacefan", "lacefan", "abyssal_buttress_tree"] # kept strictly to outer rim (`r > 170 m`) so central moor stays open!
			under_pool = ["yellowtube", "wallfern"]
			tier1_pool = ["bloodbulb", "bloodbulb", "bloodbulb", "cobralily", "cobralily", "bloodtrumpet"]
			tree_goal = 44; under_goal = 65; tier1_goal = 135

		"planthell":
			center = Vector2(0.0, 0.0); span = 310.0
			woody_pool = ["abyssal_buttress_tree", "abyssal_buttress_tree", "abyssal_buttress_tree", "abyssal_buttress_tree", "lacefan"]
			under_pool = ["wallfern", "rainbowfan_crimson", "yellowtube"]
			tier1_pool = ["bloodtrumpet", "bloodbulb", "cobralily", "monkeycup_vine"]
			tree_goal = 270; under_goal = 155; tier1_goal = 128

		"basin":
			center = Vector2(0.0, 20.0); span = 265.0
			woody_pool = ["abyssal_buttress_tree", "abyssal_buttress_tree", "cointree", "lacefan"]
			under_pool = ["rainbowfan_crimson", "rainbowfan_teal", "rainbowfan_gold", "stormpod"]
			tier1_pool = ["lacepitcher", "bloodtrumpet", "cobralily"] # confined to SW bog corner!
			tree_goal = 96; under_goal = 135; tier1_goal = 48
			for bi_f: int in range(24):
				var ba_f := rng.next() * TAU
				var br_f := sqrt(rng.next()) * 14.0
				var b_sp: String = ["rainbowfan_crimson", "rainbowfan_teal", "rainbowfan_gold"][bi_f % 3]
				_queue_plant(placements, b_sp, KrFlora.STAGES[2 + (bi_f % 3)], -38.0 + cos(ba_f) * br_f, -10.0 + sin(ba_f) * br_f, sampler, rng, stats, false, false)

		"gorge":
			center = Vector2(10.0, -12.0); span = 175.0
			woody_pool = ["dragon_blood_tree", "dragon_blood_tree", "bottle_tree"]
			under_pool = ["yellowtube", "stormpod"]
			tier1_pool = ["bloodtrumpet", "cobralily"] # strictly inside `r < 44 m` spring oasis collar!
			tree_goal = 46; under_goal = 65; tier1_goal = 32

		"trench":
			center = Vector2(-25.0, 0.0); span = 175.0
			woody_pool = ["cointree", "lacefan", "dragon_blood_tree", "bottle_tree"]
			under_pool = ["stormpod", "yellowtube", "wallfern"]
			tier1_pool = ["bloodbulb", "lacepitcher", "cobralily"] # strictly on wet west windward side (`x < -28 m`)!
			tree_goal = 48; under_goal = 75; tier1_goal = 60
			# Frame the wet west cloud-seep shoulder (`x < -24`) vs dry east desert shoulder (`x > +10`) along the knife-crest!
			for ti_w: int in range(10):
				var wz_t := -44.0 + float(ti_w) * 11.5
				_queue_plant(placements, "lacefan" if ti_w % 2 == 0 else "cointree", KrFlora.STAGES[2 + (ti_w % 3)], -26.0 - float(ti_w % 3) * 6.5, wz_t, sampler, rng, stats, false, false)
				_queue_plant(placements, "lacepitcher" if ti_w % 2 == 0 else "bloodbulb", KrFlora.STAGES[2 + (ti_w % 3)], -29.0 - float(ti_w % 2) * 5.0, wz_t + 3.0, sampler, rng, stats, false, true)
			for ti_e: int in range(8):
				var ez_t := -40.0 + float(ti_e) * 13.0
				_queue_plant(placements, "dragon_blood_tree" if ti_e % 2 == 0 else "bottle_tree", KrFlora.STAGES[2 + (ti_e % 3)], 13.0 + float(ti_e % 3) * 6.5, ez_t, sampler, rng, stats, false, false)
				_queue_plant(placements, "yellowtube", KrFlora.STAGES[2 + (ti_e % 3)], 16.0 + float(ti_e % 2) * 5.0, ez_t + 3.5, sampler, rng, stats, false, false)

		"hoar":
			center = Vector2(8.0, -10.0); span = 165.0
			woody_pool = []
			under_pool = ["hoar_cushion", "hoar_cushion"]
			tier1_pool = ["frosttank", "frosttank", "butterwort", "butterwort"]
			tree_goal = 0; under_goal = 115; tier1_goal = 95
			for hi_f: int in range(18):
				var ha_f := lerpf(2.85, 3.55, float(hi_f) / 17.0) + (rng.next() - 0.5) * 0.08
				var hr_f := 40.5 + rng.next() * 4.2
				var h_sp: String = "frosttank" if (hi_f % 3 != 2) else "butterwort"
				_queue_plant(placements, h_sp, KrFlora.STAGES[2 + (hi_f % 3)], 22.0 + cos(ha_f) * hr_f, -16.0 + sin(ha_f) * hr_f, sampler, rng, stats, false, true)
			for hc_i: int in range(8):
				_queue_plant(placements, "hoar_cushion", KrFlora.STAGES[2 + (hc_i % 3)], -22.0 + float(hc_i) * 1.4, -18.0 + sin(float(hc_i)) * 2.5, sampler, rng, stats, false, false)

		"silkhead":
			center = Vector2(0.0, 4.0); span = 185.0
			woody_pool = ["cointree", "tepui_bonnet"]
			under_pool = ["hoar_cushion", "stormpod", "wallfern"]
			tier1_pool = ["frosttank", "butterwort", "lacepitcher"]
			tree_goal = 34; under_goal = 85; tier1_goal = 48

	var overstory_crowns: Array[Vector4] = []

	# 0. Curated Overarching Rainforest Canopy Collars framing the KT7 Milking Compound `(-56, 62)`
	# and the Hero Tier-4 Carnivore Death-Garden `(-28, 8)` on `planthell` so overarching 28..36 m
	# 2-tier crowns interlock directly overhead without blocking eye-level hut or trap sightlines!
	if station_id == "planthell":
		var curated_giants := [
			# Overarching canopy vault framing the KT7 Carnivore-Milking Compound `(-56, 62)`
			["abyssal_buttress_tree", "veteran", -82.0, 43.0],
			["abyssal_buttress_tree", "veteran", -64.5, 38.5],
			["abyssal_buttress_tree", "mature", -47.5, 38.0],
			["abyssal_buttress_tree", "veteran", -29.5, 42.0],
			["abyssal_buttress_tree", "mature", -74.5, 29.5],
			["abyssal_buttress_tree", "veteran", -55.0, 26.5],
			["lacefan", "veteran", -38.5, 27.5],
			["abyssal_buttress_tree", "mature", -20.5, 33.5],
			["abyssal_buttress_tree", "veteran", -83.5, 58.0],
			["abyssal_buttress_tree", "mature", -78.5, 68.5],
			["abyssal_buttress_tree", "veteran", -29.0, 58.5],
			["abyssal_buttress_tree", "veteran", -33.0, 72.5],
			["abyssal_buttress_tree", "veteran", -46.5, 93.5],
			["abyssal_buttress_tree", "veteran", -73.5, 94.5],
			["lacefan", "veteran", -88.5, 73.0],
			["lacefan", "veteran", -23.5, 66.0],
			# Overarching canopy vault enclosing the Hero Tier-4 Sub-Canopy Death-Garden `(-28, 8)`
			["abyssal_buttress_tree", "veteran", -7.0, 16.5],
			["abyssal_buttress_tree", "veteran", -25.5, 31.5],
			["abyssal_buttress_tree", "veteran", -15.5, 1.0],
			["abyssal_buttress_tree", "veteran", -39.5, 20.0],
			["abyssal_buttress_tree", "mature", -11.5, -10.0],
			["abyssal_buttress_tree", "veteran", -47.0, 7.5],
			["abyssal_buttress_tree", "veteran", -44.5, -8.0],
			["abyssal_buttress_tree", "veteran", -31.0, -15.0],
			["lacefan", "veteran", -53.5, -2.0],
			["lacefan", "veteran", -21.5, -16.5],
		]
		for cg: Array in curated_giants:
			_queue_plant(placements, str(cg[0]), str(cg[1]), float(cg[2]), float(cg[3]), sampler, rng, stats, true, false, overstory_crowns)

	# 1. Woody 5-stage cohorts (keeping hero & structure sightlines clear!)
	var tries := 0
	var dense_canopy_station := station_id in ["planthell", "basin"]
	while int(stats["trees_placed"]) < tree_goal and tries < tree_goal * 16 and not woody_pool.is_empty():
		tries += 1
		var ang := rng.next() * TAU
		var rad := 0.0
		if station_id == "hollow":
			rad = 172.0 + rng.next() * 75.0
		elif station_id == "planthell":
			rad = 8.0 + sqrt(rng.next()) * span
		else:
			rad = 14.0 + sqrt(rng.next()) * span
		var px := clampf(center.x + cos(ang) * rad, -296.0, 296.0)
		var pz := clampf(center.y + sin(ang) * rad, -296.0, 296.0)
		if _conflicts_with_station_clearances(station_id, px, pz, cam_2d, tgt_2d):
			continue
		var sp := str(woody_pool[int(rng.next() * float(woody_pool.size())) % woody_pool.size()])
		if station_id == "trench":
			sp = ("lacefan" if rng.next() < 0.55 else "cointree") if px < -25.0 else ("dragon_blood_tree" if rng.next() < 0.6 else "bottle_tree")
		var placed_n := int(stats["trees_placed"])
		var st_name := KrFlora.STAGES[placed_n % 5]
		if dense_canopy_station and placed_n >= 40:
			# Guarantee all 5 stages exist in the stand while weighting canopy forest heavily toward tall interlocking juvenile/mature/veteran crowns!
			var rw := rng.next()
			if rw < 0.05:
				st_name = "seedling" if (placed_n % 2 == 0) else "sapling"
			elif rw < 0.22:
				st_name = "juvenile"
			elif rw < 0.64:
				st_name = "mature"
			else:
				st_name = "veteran"
		_queue_plant(placements, sp, st_name, px, pz, sampler, rng, stats, true, false, overstory_crowns)

	# 2. Non-carnivorous understory 5-stage cohorts
	var utries := 0
	while int(stats["understory_placed"]) < under_goal and utries < under_goal * 10 and not under_pool.is_empty():
		utries += 1
		var ang2 := rng.next() * TAU
		var rad2 := 6.0 + sqrt(rng.next()) * span
		var ux := clampf(center.x + cos(ang2) * rad2, -295.0, 295.0)
		var uz := clampf(center.y + sin(ang2) * rad2, -295.0, 295.0)
		if station_id == "planthell" and Vector2(ux + 255.0, uz + 245.0).length() < 224.0:
			continue
		var usp := str(under_pool[int(rng.next() * float(under_pool.size())) % under_pool.size()])
		_queue_plant(placements, usp, KrFlora.STAGES[int(stats["understory_placed"]) % 5], ux, uz, sampler, rng, stats, false, false)

	# 3. Tier-1 5-stage bog & cryo-tarn carnivores (respecting Korona's soil-poverty & moisture laws!)
	var ctries := 0
	while int(stats["tier1_carnivores_placed"]) < tier1_goal and ctries < tier1_goal * 14 and not tier1_pool.is_empty():
		ctries += 1
		var cx := 0.0
		var cz := 0.0
		if station_id == "basin":
			# Confined to leached SW sphagnum bog corner `(-96, +78, r <= 48 m)`!
			var ba := rng.next() * TAU
			var br := sqrt(rng.next()) * 44.0
			cx = -96.0 + cos(ba) * br; cz = 78.0 + sin(ba) * br
		elif station_id == "gorge":
			# Strictly on the wet leached collar (`r = 24..42 m`) around the single oasis spring `(10, -12)`!
			var ga := rng.next() * TAU
			var gr := 24.5 + rng.next() * 17.5
			cx = 10.0 + cos(ga) * gr; cz = -12.0 + sin(ga) * gr
		elif station_id == "trench":
			# Strictly on wet west windward gullies (`x < -44 m`)!
			cx = -48.0 - rng.next() * 145.0
			cz = lerpf(-160.0, 160.0, rng.next())
		elif station_id == "hoar":
			# Ringing the 5 meltwater tarns!
			var t_ctrs := [Vector3(22.0, -16.0, 42.0), Vector3(-58.0, 34.0, 18.0), Vector3(76.0, 44.0, 17.0), Vector3(-44.0, -72.0, 19.0), Vector3(82.0, -66.0, 16.0)]
			var tc: Vector3 = t_ctrs[ctries % t_ctrs.size()]
			var ha := rng.next() * TAU
			var hr_r := tc.z * (0.92 + rng.next() * 0.34)
			cx = tc.x + cos(ha) * hr_r; cz = tc.y + sin(ha) * hr_r
		else:
			var ca2 := rng.next() * TAU
			var cr2 := 5.0 + sqrt(rng.next()) * (68.0 if station_id == "sima" else span * 0.88)
			cx = clampf(center.x + cos(ca2) * cr2, -290.0, 290.0)
			cz = clampf(center.y + sin(ca2) * cr2, -290.0, 290.0)
			if station_id == "planthell" and Vector2(cx + 255.0, cz + 245.0).length() < 225.0:
				continue
		var csp := str(tier1_pool[int(rng.next() * float(tier1_pool.size())) % tier1_pool.size()])
		if csp == "monkeycup_vine":
			csp = "bloodtrumpet"
		_queue_plant(placements, csp, KrFlora.STAGES[int(stats["tier1_carnivores_placed"]) % 5], cx, cz, sampler, rng, stats, false, true)

	# 4. Dedicated `6..17 m` Sub-Canopy Mid-Story Stratum, Crown-to-Crown Liana Catenary Vault,
	#    Suspended Epiphyte Festoons & Continuous `FarTerrain` Rainforest Canopy Sea!
	_populate_subcanopy_vault_and_far_forest(station_id, placements, overstory_crowns, sampler, rng, cam_2d, tgt_2d, stats)

	var fgrp := Node3D.new()
	fgrp.name = "Korona5Stage3DFlora"
	_kr_root.add_child(fgrp)
	for key_v: Variant in placements.keys():
		var key := String(key_v)
		var xfs: Array = placements[key]
		if xfs.is_empty() or not _flora_protos.has(key):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _flora_protos[key] as Mesh
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_" + key).validate_node_name()
		mmi.multimesh = mm
		var sp_prefix := key.get_slice(":", 0)
		var smeta: Dictionary = KrFlora.SPECIES_META.get(sp_prefix, {})
		mmi.set_meta("krator", {
			"id": "kor_flora_" + sp_prefix,
			"kit": "korona",
			"class": "flora",
			"kind": sp_prefix,
			"name": str(smeta.get("name", sp_prefix)),
			"carnivore": bool(smeta.get("carnivore", false)),
			"tier": int(smeta.get("tier", 0)),
		})
		fgrp.add_child(mmi)


static func _in_sight_cone(p: Vector2, eye: Vector2, tgt: Vector2, half_w: float) -> bool:
	var seg := tgt - eye
	var l2 := seg.length_squared()
	if l2 < 1.0:
		return false
	var u := clampf((p - eye).dot(seg) / l2, 0.0, 1.0)
	return u < 0.78 and p.distance_to(eye + seg * u) < half_w


static func _conflicts_with_station_clearances(station_id: String, px: float, pz: float, cam_2d: Vector2, tgt_2d: Vector2) -> bool:
	var p := Vector2(px, pz)
	if station_id == "planthell":
		# Steep Obsidian Pancake Dome #1 face (`(-255, -245)`, `r < 226 m`)
		if Vector2(px + 255.0, pz + 245.0).length() < 226.0:
			return true
		# Building & pen footprints at the KT7 Carnivore-Milking Compound `(-56, 62)` (trunks kept off roofs while boughs arch over!)
		if Vector2(px + 56.0, pz - 62.0).length() < 9.2:
			return true
		if Vector2(px + 71.0, pz - 53.5).length() < 7.4 or Vector2(px + 40.5, pz - 54.5).length() < 7.8:
			return true
		if Vector2(px + 61.8, pz - 66.8).length() < 3.6:
			return true
		# Central Death-Garden trap focus `(-26.5, 8.0)` & narrow camera sightlines
		if p.distance_to(Vector2(-26.5, 8.0)) < 6.5:
			return true
		if _in_sight_cone(p, cam_2d, tgt_2d, 6.2):
			return true
		if _in_sight_cone(p, Vector2(-24.0, 26.0), Vector2(-46.0, -4.0), 5.2):
			return true
		if _in_sight_cone(p, Vector2(-56.0, 72.5), Vector2(-56.0, 60.5), 5.2):
			return true
		if _in_sight_cone(p, Vector2(-86.0, 82.0), Vector2(-56.0, 62.0), 5.2):
			return true
		if _in_sight_cone(p, Vector2(-60.0, 98.0), Vector2(-56.0, 62.0), 5.8):
			return true
		return false
	elif station_id == "basin":
		if Vector2(px + 30.0, pz + 24.0).length() < 7.8 or Vector2(px + 18.0, pz + 32.0).length() < 7.2 or Vector2(px - 28.0, pz - 16.0).length() < 7.2:
			return true
		if _in_sight_cone(p, cam_2d, tgt_2d, 6.8):
			return true
		return false
	elif station_id == "hollow":
		if p.length() < 168.0:
			return true
		if Vector2(px + 112.0, pz - 84.0).length() < 8.5 or Vector2(px + 98.0, pz - 72.0).length() < 7.5:
			return true
		return false
	elif station_id == "sima":
		if _in_sight_cone(p, Vector2(-8.5, 4.5), Vector2(4.5, -7.5), 4.8) or p.distance_to(Vector2(5.0, -8.0)) < 5.2:
			return true
	return _in_sight_cone(p, cam_2d, tgt_2d, 11.5)


func _queue_plant(
	placements: Dictionary,
	species: String,
	stage: String,
	px: float,
	pz: float,
	sampler: RefCounted,
	rng: RefCounted,
	stats: Dictionary,
	is_woody: bool,
	is_tier1_carn: bool,
	overstory_out: Variant = null
) -> bool:
	var th := float(sampler.call("terrain_h", px, pz))
	var wh := float(sampler.call("water_h", px, pz))
	if not is_finite(th) or (is_finite(wh) and wh > th - 0.04):
		return false
	var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
	if sl > (22.0 if is_woody else 32.0):
		return false
	var key := species + ":" + stage
	if not _flora_protos.has(key):
		return false
	if not placements.has(key):
		placements[key] = []
	var sc := 0.90 + float(rng.call("next")) * 0.24
	if is_woody and stage in ["mature", "veteran"] and species == "abyssal_buttress_tree":
		sc = 0.96 + float(rng.call("next")) * 0.30
	(placements[key] as Array).append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, th - 0.03, pz)))
	if is_woody and overstory_out is Array and stage in ["juvenile", "mature", "veteran"]:
		var st_sc := 0.72 if stage == "juvenile" else (1.00 if stage == "mature" else 1.28)
		var base_anchor := 15.2 if species == "abyssal_buttress_tree" else 7.4
		(overstory_out as Array).append(Vector4(px, th, pz, base_anchor * st_sc * sc))
	var st_d := stats["stages"] as Dictionary
	st_d[stage] = int(st_d.get(stage, 0)) + 1
	if is_woody:
		stats["trees_placed"] = int(stats["trees_placed"]) + 1
	elif is_tier1_carn:
		stats["tier1_carnivores_placed"] = int(stats["tier1_carnivores_placed"]) + 1
	else:
		stats["understory_placed"] = int(stats["understory_placed"]) + 1
	return true


func _queue_exact_hang(placements: Dictionary, species: String, stage: String, pos: Vector3, yaw: float, stats: Dictionary) -> void:
	var key := species + ":" + stage
	if not _flora_protos.has(key):
		return
	if not placements.has(key):
		placements[key] = []
	(placements[key] as Array).append(Transform3D(Basis(Vector3.UP, yaw), pos))
	var st_d := stats["stages"] as Dictionary
	st_d[stage] = int(st_d.get(stage, 0)) + 1
	stats["tier1_carnivores_placed"] = int(stats["tier1_carnivores_placed"]) + 1


func _populate_subcanopy_vault_and_far_forest(
	station_id: String,
	flora_placements: Dictionary,
	overstory_crowns: Array[Vector4],
	sampler: RefCounted,
	rng: KRand.Stream,
	cam_2d: Vector2,
	tgt_2d: Vector2,
	stats: Dictionary
) -> void:
	if not (station_id in ["planthell", "basin", "hollow", "sima"]):
		return

	var sub_grp := Node3D.new()
	sub_grp.name = "KoronaSubCanopyStrata"
	_kr_root.add_child(sub_grp)

	var mid_buckets: Dictionary = {
		"subcanopy_treefern": [],
		"subcanopy_fanpalm": [],
		"subcanopy_banyan": [],
	}

	# A. Mid-story `6..17 m` sub-canopy stratum (`subcanopy_banyan`, `subcanopy_fanpalm`, `subcanopy_treefern`)
	var mid_goal := 0
	var mid_span := 285.0
	var mid_center := Vector2.ZERO
	if station_id == "planthell":
		mid_goal = 245
		mid_span = 305.0
		var curated_mid := [
			# Mid-story canopy framing around KT7 Carnivore-Milking Compound `(-56, 62)`
			["subcanopy_banyan", -62.5, 45.5, 1.08],
			["subcanopy_banyan", -48.5, 45.5, 1.05],
			["subcanopy_fanpalm", -79.5, 48.0, 1.06],
			["subcanopy_fanpalm", -31.5, 48.5, 1.04],
			["subcanopy_treefern", -67.0, 42.0, 1.10],
			["subcanopy_treefern", -43.0, 42.5, 1.08],
			["subcanopy_banyan", -43.0, 76.5, 1.04],
			["subcanopy_banyan", -70.5, 81.5, 1.06],
			["subcanopy_fanpalm", -79.5, 63.5, 1.05],
			["subcanopy_fanpalm", -31.0, 65.5, 1.08],
			["subcanopy_treefern", -40.5, 84.5, 1.05],
			["subcanopy_treefern", -73.0, 89.5, 1.06],
			# Mid-story canopy framing around Hero Death-Garden `(-28, 8)`
			["subcanopy_banyan", -10.0, 9.0, 1.06],
			["subcanopy_banyan", -34.0, 24.5, 1.04],
			["subcanopy_fanpalm", -42.5, 13.5, 1.08],
			["subcanopy_fanpalm", -18.5, -7.0, 1.05],
			["subcanopy_treefern", -38.0, -4.5, 1.10],
			["subcanopy_treefern", -49.0, 2.5, 1.06],
		]
		for cm: Array in curated_mid:
			_queue_subcanopy_mid(mid_buckets, str(cm[0]), float(cm[1]), float(cm[2]), float(cm[3]), sampler, rng, stats)
	elif station_id == "basin":
		mid_goal = 88
		mid_span = 255.0
		mid_center = Vector2(0.0, 20.0)
	elif station_id == "sima":
		mid_goal = 40
		mid_span = 66.0
		mid_center = Vector2(6.0, -8.0)

	var mtries := 0
	var mid_pool := ["subcanopy_banyan", "subcanopy_fanpalm", "subcanopy_treefern"] if station_id != "sima" else ["subcanopy_treefern", "subcanopy_treefern", "subcanopy_fanpalm"]
	while int(stats["subcanopy_midstory_placed"]) < mid_goal and mtries < mid_goal * 16:
		mtries += 1
		var ma := rng.next() * TAU
		var mr := 6.0 + sqrt(rng.next()) * mid_span
		var mx := clampf(mid_center.x + cos(ma) * mr, -295.0, 295.0)
		var mz := clampf(mid_center.y + sin(ma) * mr, -295.0, 295.0)
		if station_id == "sima":
			# Keep refugium palms/tree-ferns strictly on the sheltered `+1,728 m` sinkhole floor (`terrain_h < 1765 m`)!
			var th_s := float(sampler.call("terrain_h", mx, mz))
			if th_s > 1765.0:
				continue
		if _conflicts_with_station_clearances(station_id, mx, mz, cam_2d, tgt_2d):
			continue
		var msp := str(mid_pool[int(rng.next() * float(mid_pool.size())) % mid_pool.size()])
		var msc := 0.86 + rng.next() * 0.34
		_queue_subcanopy_mid(mid_buckets, msp, mx, mz, msc, sampler, rng, stats)

	for mk: String in ["subcanopy_treefern", "subcanopy_fanpalm", "subcanopy_banyan"]:
		var mxfs: Array = mid_buckets[mk]
		if mxfs.is_empty() or not _subcanopy_protos.has(mk):
			continue
		var mmm := MultiMesh.new()
		mmm.transform_format = MultiMesh.TRANSFORM_3D
		mmm.mesh = _subcanopy_protos[mk] as Mesh
		mmm.instance_count = mxfs.size()
		for i: int in range(mxfs.size()):
			mmm.set_instance_transform(i, mxfs[i] as Transform3D)
		var mm_i := MultiMeshInstance3D.new()
		mm_i.name = "MM_" + mk
		mm_i.multimesh = mmm
		mm_i.set_meta("krator", {"id": "kor_" + mk, "kit": "korona", "class": "flora", "kind": mk, "name": mk})
		sub_grp.add_child(mm_i)

	# B. Crown-to-Crown Woody Catenary Liana Spans (`13..35 m` spans anchored strictly inside real trunk/bough hubs!)
	#    + High-Bough Suspended `monkeycup_vine` & `carnmoss_curtain` Epiphyte Festoons!
	var liana_goal := 58 if station_id == "planthell" else (20 if station_id == "basin" else (12 if station_id == "sima" else 0))
	if liana_goal > 0 and overstory_crowns.size() >= 4:
		var st_liana := SurfaceTool.new()
		st_liana.begin(Mesh.PRIMITIVE_TRIANGLES)
		var used_pairs: Dictionary = {}
		var spans_built := 0
		for i_c: int in range(overstory_crowns.size()):
			if spans_built >= liana_goal:
				break
			var c0: Vector4 = overstory_crowns[i_c]
			var p0_2d := Vector2(c0.x, c0.z)
			var best_j := -1
			var best_d := 999.0
			for j_c: int in range(overstory_crowns.size()):
				if i_c == j_c:
					continue
				var pk := "%d_%d" % [mini(i_c, j_c), maxi(i_c, j_c)]
				if used_pairs.has(pk):
					continue
				var c1_cand: Vector4 = overstory_crowns[j_c]
				var d2 := p0_2d.distance_to(Vector2(c1_cand.x, c1_cand.z))
				if d2 >= 12.5 and d2 <= 34.0 and absf(c0.y - c1_cand.y) <= 12.0 and d2 < best_d:
					best_d = d2
					best_j = j_c
			if best_j < 0:
				continue
			used_pairs["%d_%d" % [mini(i_c, best_j), maxi(i_c, best_j)]] = true
			var c1: Vector4 = overstory_crowns[best_j]
			var a0 := Vector3(c0.x, c0.y + c0.w * (0.86 + rng.next() * 0.16), c0.z)
			var a1 := Vector3(c1.x, c1.y + c1.w * (0.86 + rng.next() * 0.16), c1.z)
			var sag := clampf(best_d * (0.11 + rng.next() * 0.06), 1.6, 4.4)
			var l_pts: Array[Vector3] = []
			var l_rads: Array[float] = []
			var l_cols: Array[Color] = []
			var seg_steps := 10
			var min_clear_ok := true
			for s_i: int in range(seg_steps + 1):
				var u := float(s_i) / float(seg_steps)
				var pt := a0.lerp(a1, u) - Vector3(0.0, 4.0 * sag * u * (1.0 - u), 0.0)
				var g_under := float(sampler.call("terrain_h", pt.x, pt.z))
				if pt.y < g_under + 6.2:
					min_clear_ok = false
					break
				l_pts.append(pt)
				l_rads.append(lerpf(0.095, 0.068, sin(u * PI)))
				l_cols.append(Color.WHITE)
			if not min_clear_ok:
				continue
			KrFlora._add_tube(st_liana, l_pts, l_rads, l_cols, 6, false)
			spans_built += 1

			# Hang an overhead `monkeycup_vine` or `carnmoss_curtain` epiphyte directly from the catenary belly!
			if spans_built <= 36 and (spans_built % 2 == 1 or station_id == "planthell"):
				var mid_pt: Vector3 = l_pts[seg_steps / 2]
				var g_mid := float(sampler.call("terrain_h", mid_pt.x, mid_pt.z))
				if mid_pt.y - 4.2 > g_mid + 4.8:
					var ep_sp := "monkeycup_vine" if (spans_built % 2 == 1) else "carnmoss_curtain"
					var ep_st := "veteran" if (spans_built % 3 != 0) else "mature"
					_queue_exact_hang(flora_placements, ep_sp, ep_st, mid_pt + Vector3(0.0, 0.04, 0.0), rng.next() * TAU, stats)
					stats["canopy_epiphytes_placed"] = int(stats["canopy_epiphytes_placed"]) + 1

		if spans_built > 0:
			st_liana.generate_tangents()
			var liana_mi := MeshInstance3D.new()
			liana_mi.name = "KoronaCanopyLianaVault"
			liana_mi.mesh = st_liana.commit()
			liana_mi.material_override = _flora_mats["bark_mossy"]
			liana_mi.set_meta("krator", {"id": "kor_canopy_liana_vault", "kit": "korona", "class": "flora", "name": "Sub-Canopy Woody Liana & Gallows-Vine Vault"})
			sub_grp.add_child(liana_mi)
			stats["canopy_liana_spans"] = spans_built

	# C. Continuous `FarTerrain` Rainforest Canopy Sea & Obsidian Dome-Toe Talus Jungle Skirt (`+-1,480 m`)!
	if station_id in ["planthell", "basin", "hollow"] and _subcanopy_protos.has("far_abyssal_emergent"):
		var far_xfs: Array[Transform3D] = []
		if station_id == "planthell":
			# 1) Dedicated dense dome-toe talus jungle skirt (`r = 228..355 m` around Obsidian Pancake Dome #1 at `(-255, -245)`)
			var dtries := 0
			while far_xfs.size() < 110 and dtries < 1400:
				dtries += 1
				var da := rng.next() * TAU
				var dr := 228.0 + rng.next() * 128.0
				var dx := -255.0 + cos(da) * dr
				var dz := -245.0 + sin(da) * dr
				if absf(dx) < 288.0 and absf(dz) < 288.0:
					continue
				if absf(dx) > 1480.0 or absf(dz) > 1480.0:
					continue
				_try_append_far_tree(far_xfs, dx, dz, sampler, rng, 0.90, 1.30)

		var far_goal := 760 if station_id == "planthell" else (300 if station_id == "basin" else 320)
		var ftries := 0
		while far_xfs.size() < far_goal and ftries < far_goal * 16:
			ftries += 1
			var fa := rng.next() * TAU
			var fr := 265.0 + pow(rng.next(), 0.72) * 1180.0
			var fx := cos(fa) * fr
			var fz := sin(fa) * fr
			if absf(fx) < 288.0 and absf(fz) < 288.0:
				continue
			if station_id == "planthell" and Vector2(fx + 255.0, fz + 245.0).length() < 228.0:
				continue
			_try_append_far_tree(far_xfs, fx, fz, sampler, rng, 0.88, 1.36)

		if not far_xfs.is_empty():
			var fmm := MultiMesh.new()
			fmm.transform_format = MultiMesh.TRANSFORM_3D
			fmm.mesh = _subcanopy_protos["far_abyssal_emergent"] as Mesh
			fmm.instance_count = far_xfs.size()
			for i: int in range(far_xfs.size()):
				fmm.set_instance_transform(i, far_xfs[i])
			var fmmi := MultiMeshInstance3D.new()
			fmmi.name = "MM_far_abyssal_emergent"
			fmmi.multimesh = fmm
			fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fmmi.set_meta("krator", {"id": "kor_far_abyssal_emergent", "kit": "korona", "class": "flora", "name": "Far-Terrain Abyssal Rainforest Canopy"})
			sub_grp.add_child(fmmi)
			stats["far_canopy_trees_placed"] = far_xfs.size()
			stats["far_trees_placed"] = far_xfs.size()


func _queue_subcanopy_mid(
	mid_buckets: Dictionary,
	species: String,
	px: float,
	pz: float,
	sc: float,
	sampler: RefCounted,
	rng: RefCounted,
	stats: Dictionary
) -> bool:
	if not mid_buckets.has(species):
		return false
	var th := float(sampler.call("terrain_h", px, pz))
	var wh := float(sampler.call("water_h", px, pz))
	if not is_finite(th) or (is_finite(wh) and wh > th - 0.04):
		return false
	var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
	if sl > 23.0:
		return false
	(mid_buckets[species] as Array).append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, th - 0.04, pz)))
	stats["subcanopy_midstory_placed"] = int(stats["subcanopy_midstory_placed"]) + 1
	return true


func _try_append_far_tree(
	far_xfs: Array[Transform3D],
	fx: float,
	fz: float,
	sampler: RefCounted,
	rng: RefCounted,
	sc_min: float,
	sc_max: float
) -> bool:
	var th := float(sampler.call("terrain_h", fx, fz))
	var wh := float(sampler.call("water_h", fx, fz))
	if not is_finite(th) or (is_finite(wh) and wh > th - 0.08):
		return false
	var sl := float(sampler.call("slope_deg", fx, fz)) if sampler.has_method("slope_deg") else 0.0
	if sl > 21.0:
		return false
	var sc := lerpf(sc_min, sc_max, float(rng.call("next")))
	far_xfs.append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(fx, th - 0.12, fz)))
	return true


# ==============================================================================
# 5. TIER 2-4 STATIONARY-FAUNA PREDATORY CARNIVORES, PREY & ENDEMIC FAUNA
# ==============================================================================

func _populate_stationary_carnivore_traps_and_fauna(
	station_id: String,
	sampler: RefCounted,
	_hazard_world: Variant,
	stats: Dictionary
) -> void:
	var tgrp := Node3D.new()
	tgrp.name = "KoronaStationaryCarnivoreFauna"
	_kr_root.add_child(tgrp)

	var fgrp := Node3D.new()
	fgrp.name = "KoronaEndemicFauna"
	_kr_root.add_child(fgrp)

	match station_id:
		"summit":
			# Tier 1 summit has 0 man-eating apex traps, only a pair of seep-margin Great Sundews + summit pebble-toads & cataract swiftlets!
			_carnivores.spawn_trap(tgrp, sampler, "greatsundew", -50.5, 49.5, 0.4, 0.92)
			_carnivores.spawn_trap(tgrp, sampler, "greatsundew", 26.0, 82.0, -0.8, 0.88)
			for pt: Array in [[-21.0, 53.0], [-23.5, 55.2], [10.0, 122.0], [-44.0, -28.0]]:
				var py := float(sampler.call("terrain_h", float(pt[0]), float(pt[1])))
				_fauna.spawn_at(fgrp, "tepui_pebble_toad", Vector3(float(pt[0]), py, float(pt[1])), 0.6, 0.0, 1.15)
			for sw: int in range(4):
				_fauna.spawn_at(fgrp, "chasm_swiftlet", Vector3(12.0, 1972.0 + float(sw) * 2.5, 136.0), float(sw) * 1.4, 22.0 + float(sw) * 4.0, 1.05)

		"sima":
			# Tier 2-3 vertical sinkhole refugium bog: Great Sundews, Snare-Flowers, Ground-Stars & Mycotoxin Spore-Cannons!
			for tr: Array in [
				["greatsundew", 4.5, -7.5, 0.35, 1.08],
				["greatsundew", -2.5, -14.0, 1.25, 0.98],
				["greatsundew", 14.0, -2.0, -0.75, 1.04],
				["snareflower", 1.5, -4.0, 0.65, 1.05],
				["snareflower", 10.5, -12.5, -0.55, 0.96],
				["sporecannon", 7.8, -11.2, 0.25, 1.06],
				["sporecannon", -5.0, -6.5, 1.45, 0.94],
				["groundstar", 12.0, -9.0, 0.45, 1.00],
				["gallows_vine", -1.0, -10.5, 0.85, 1.02],
			]:
				_carnivores.spawn_trap(tgrp, sampler, str(tr[0]), float(tr[1]), float(tr[2]), float(tr[3]), float(tr[4]))
			for pr_pt: Vector2 in [Vector2(5.2, -6.8), Vector2(9.2, -10.4), Vector2(-1.8, -12.2)]:
				_carnivores.spawn_ambient_prey(tgrp, sampler, "tepui_treefrog", pr_pt.x, pr_pt.y)
				stats["ambient_prey_placed"] = int(stats["ambient_prey_placed"]) + 1
			for sw2: int in range(3):
				_fauna.spawn_at(fgrp, "chasm_swiftlet", Vector3(6.0, 1785.0 + float(sw2) * 8.0, -8.0), float(sw2) * 2.0, 28.0, 1.05)

		"hollow":
			# Tier 2-4 Quaking Bog: Giant folding Victoria Trap-Pads floating on the 7 bladder-pools + Bear-Traps, Ground-Stars & Punji-Pits OFF the safe causeway!
			for pad: Array in [
				[-36.0, -32.0, 0.45, 1.05], [-41.0, -37.0, 1.85, 0.92],
				[45.0, 27.0, -0.65, 1.08], [49.0, 31.0, 0.95, 0.90],
				[-77.0, 22.0, 0.25, 0.98], [75.0, -31.0, -1.05, 1.00],
				[-12.0, 75.0, 0.75, 1.02], [14.0, -81.0, -0.35, 0.95],
			]:
				_carnivores.spawn_trap(tgrp, sampler, "trappad", float(pad[0]), float(pad[1]), float(pad[2]), float(pad[3]), true)
			for bog_tr: Array in [
				["punjipit", -26.0, -24.0, 0.35, 1.04],
				["punjipit", 24.0, 14.0, 1.15, 1.00],
				["punjipit", -52.0, 8.0, -0.65, 0.98],
				["punjipit", 34.0, -44.0, 0.85, 1.06],
				["beartrap", -29.5, -20.5, 0.55, 1.06],
				["beartrap", 18.0, 22.0, -0.75, 1.02],
				["beartrap", -44.0, 52.0, 1.25, 0.96],
				["groundstar", -16.0, -34.0, 0.25, 1.04],
				["groundstar", 30.0, 6.0, -0.95, 0.98],
				["snareflower", -62.0, 40.0, 0.45, 1.02],
				["maneater", 62.0, 52.0, -0.85, 1.05],
			]:
				_carnivores.spawn_trap(tgrp, sampler, str(bog_tr[0]), float(bog_tr[1]), float(bog_tr[2]), float(bog_tr[3]), float(bog_tr[4]))
			for pr_h: Vector2 in [Vector2(-28.5, -21.0), Vector2(23.5, 14.5), Vector2(44.5, 26.8), Vector2(17.5, 21.5)]:
				_carnivores.spawn_ambient_prey(tgrp, sampler, "bog_toadlet", pr_h.x, pr_h.y)
				stats["ambient_prey_placed"] = int(stats["ambient_prey_placed"]) + 1
			var ty_t := float(sampler.call("terrain_h", -94.0, 68.0))
			_fauna.spawn_at(fgrp, "tepui_riding_toad", Vector3(-94.0, ty_t, 68.0), -0.65, 0.0, 1.05, true)

		"planthell":
			# MAXIMUM TIER-4 "PLANT HELL": Dense overlapping sub-canopy gauntlet of every lethal trap!
			var hell_roster := [
				["maneater", -29.0, 6.5, 0.55, 1.12],
				["maneater", -23.5, 1.5, -0.65, 1.04],
				["maneater", -40.0, -10.0, 1.15, 1.18],
				["maneater", -10.0, -18.0, -1.05, 1.06],
				["maneater", 14.0, -6.0, 0.35, 1.10],
				["maneater", -52.0, -28.0, 0.85, 1.15],
				["coiltendril", -26.5, 10.5, 0.35, 1.05],
				["coiltendril", -35.0, -4.0, 1.65, 1.10],
				["coiltendril", -8.0, -6.0, -0.75, 1.00],
				["coiltendril", 8.0, 18.0, 0.95, 1.06],
				["numbthorn", -22.0, 9.5, -0.85, 1.06],
				["numbthorn", -33.5, 13.0, 0.45, 1.02],
				["numbthorn", -14.0, -11.0, 1.35, 1.08],
				["numbthorn", 4.0, 6.0, -1.15, 1.00],
				["punjipit", -25.0, 13.5, 0.25, 1.04],
				["punjipit", -31.5, 2.5, 0.95, 1.02],
				["punjipit", -17.0, -3.5, -0.55, 1.06],
				["punjipit", -45.0, 16.0, 1.45, 1.00],
				["punjipit", 2.0, -16.0, -0.85, 1.04],
				["beartrap", -20.5, 13.0, 0.65, 1.08],
				["beartrap", -30.5, 16.0, -0.45, 1.00],
				["beartrap", -12.0, 3.0, 1.15, 1.04],
				["groundstar", -27.5, 4.0, 0.15, 1.06],
				["groundstar", -38.0, 8.0, -0.95, 1.02],
				["sporecannon", -32.0, -12.0, 0.45, 1.08],
				["sporecannon", -16.0, 20.0, 1.35, 1.00],
				["sporecannon", -64.0, -18.0, -0.65, 1.05],
				["gallows_vine", -24.0, 5.5, 0.35, 1.05],
				["gallows_vine", -36.0, 0.0, -0.75, 1.02],
				["gallows_vine", -12.0, -14.0, 1.05, 1.04],
				["greatsundew", -44.0, 26.0, 0.55, 1.04],
				["snareflower", -18.0, 26.0, -0.55, 1.02],
			]
			for hr: Array in hell_roster:
				_carnivores.spawn_trap(tgrp, sampler, str(hr[0]), float(hr[1]), float(hr[2]), float(hr[3]), float(hr[4]))
			for pr_ph: Vector2 in [
				Vector2(-26.0, 11.0), Vector2(-20.8, 12.8), Vector2(-28.5, 6.8),
				Vector2(-33.0, 12.8), Vector2(-17.2, -3.2), Vector2(-31.8, -11.8),
			]:
				_carnivores.spawn_ambient_prey(tgrp, sampler, "bog_toadlet", pr_ph.x, pr_ph.y)
				stats["ambient_prey_placed"] = int(stats["ambient_prey_placed"]) + 1
			var ty_ph := float(sampler.call("terrain_h", -63.0, 66.0))
			_fauna.spawn_at(fgrp, "tepui_riding_toad", Vector3(-63.0, ty_ph, 66.0), 0.75, 0.0, 1.04, true)

		"basin":
			# Toad-Men riding toads on the peninsula + mid-tier traps strictly in the SW leached bog corner `(-96, +78)`!
			for td: Array in [[-23.0, -22.0, 0.45, true], [-26.5, -18.5, 0.85, false], [-33.0, -28.0, -0.35, true]]:
				var ty_b := float(sampler.call("terrain_h", float(td[0]), float(td[1])))
				_fauna.spawn_at(fgrp, "tepui_riding_toad", Vector3(float(td[0]), ty_b, float(td[1])), float(td[2]), 0.0, 1.02, bool(td[3]))
			_carnivores.spawn_trap(tgrp, sampler, "trappad", -96.0, 78.0, 0.35, 0.96, true)
			for bg: Array in [
				["greatsundew", -52.0, 78.0, 0.35, 1.02],
				["beartrap", -96.0, 123.0, -0.65, 1.00],
				["snareflower", -140.0, 78.0, 0.85, 0.98],
				["groundstar", -96.0, 34.0, -0.35, 0.96],
			]:
				_carnivores.spawn_trap(tgrp, sampler, str(bg[0]), float(bg[1]), float(bg[2]), float(bg[3]), float(bg[4]))
			_carnivores.spawn_ambient_prey(tgrp, sampler, "bog_toadlet", -95.5, 122.5)
			stats["ambient_prey_placed"] = int(stats["ambient_prey_placed"]) + 1

		"gorge":
			# 0 traps in the dry desert sand; EVERY lethal trap packed tightly inside `r = 25..38 m` around the single oasis spring `(10, -12)`!
			var oasis_traps := [
				["numbthorn", -14.0, 4.0, -0.75],
				["beartrap", -10.5, 8.5, -0.55],
				["maneater", -4.0, 14.5, -0.35],
				["coiltendril", 12.0, 16.0, 0.25],
				["numbthorn", 28.0, 10.0, 0.85],
				["groundstar", 36.0, -6.0, 1.35],
				["beartrap", 32.0, -24.0, 1.95],
				["maneater", 14.0, -38.0, 2.75],
				["punjipit", -8.0, -34.0, -2.35],
				["snareflower", -18.0, -16.0, -1.45],
			]
			for ot: Array in oasis_traps:
				_carnivores.spawn_trap(tgrp, sampler, str(ot[0]), float(ot[1]), float(ot[2]), float(ot[3]), 1.02)
			_carnivores.spawn_ambient_prey(tgrp, sampler, "mire_skink", -10.2, 8.2)
			stats["ambient_prey_placed"] = int(stats["ambient_prey_placed"]) + 1
			for pg: Array in [[-68.0, 56.0, 0.65], [-74.0, 62.0, 0.45], [82.0, -64.0, -1.25]]:
				var py_g := float(sampler.call("terrain_h", float(pg[0]), float(pg[1])))
				_fauna.spawn_at(fgrp, "scarp_pronghorn", Vector3(float(pg[0]), py_g, float(pg[1])), float(pg[2]), 5.5, 1.02)

		"trench":
			# Wet west windward bench & upper gully (`x < -28 m`) carries Great Sundews & Snare-Flowers; dry east lee carries Scarp Pronghorns (`0` traps east!)
			for wt: Array in [
				["greatsundew", -30.0, -34.0, 0.45, 1.06],
				["snareflower", -32.0, -18.0, 0.75, 1.04],
				["greatsundew", -128.0, 14.0, 0.45, 1.04],
				["greatsundew", -78.0, 14.0, -0.65, 0.98],
				["snareflower", -104.0, -10.0, 0.85, 1.00],
				["beartrap", -104.0, 42.0, -0.45, 0.96],
				["groundstar", -134.0, -4.0, 0.35, 1.00],
			]:
				_carnivores.spawn_trap(tgrp, sampler, str(wt[0]), float(wt[1]), float(wt[2]), float(wt[3]), float(wt[4]))
			for pe: Array in [[11.5, -34.0, -0.55], [14.5, -28.0, -0.85], [24.0, -18.0, 2.15], [78.0, -24.0, 1.15]]:
				var py_e := float(sampler.call("terrain_h", float(pe[0]), float(pe[1])))
				_fauna.spawn_at(fgrp, "scarp_pronghorn", Vector3(float(pe[0]), py_e, float(pe[1])), float(pe[2]), 0.0, 1.06)

		"hoar":
			# Canonical Cold Rule: 0 tropical active man-eater traps on the +3,760 m Hoar Table (only 5-stage Frost-Tanks & Butterworts + mist swiftlets)!
			for sw3: int in range(3):
				_fauna.spawn_at(fgrp, "chasm_swiftlet", Vector3(12.0, 3774.0 + float(sw3) * 3.0, 145.0), float(sw3) * 1.8, 26.0, 1.04)

		"silkhead":
			# Colonial Golden-Cable Silk Spiders on the west bridge anchors, gorge winch apron, smudge arbor, and silk cable spans!
			for sp_pt: Array in [
				[-112.5, 1.8, 1.15, 1.12],
				[-110.2, 4.2, 0.75, 1.02],
				[-114.5, -20.5, 1.35, 0.96],
				[-106.5, -5.0, 1.57, 1.12],
				[109.5, -8.0, -1.57, 1.06],
			]:
				var sy_s := float(sampler.call("terrain_h", float(sp_pt[0]), float(sp_pt[1])))
				_fauna.spawn_at(fgrp, "colonial_silk_spider", Vector3(float(sp_pt[0]), sy_s, float(sp_pt[1])), float(sp_pt[2]), 0.0, float(sp_pt[3]))
			for sw4: int in range(4):
				_fauna.spawn_at(fgrp, "chasm_swiftlet", Vector3(0.0, 3628.0 + float(sw4) * 3.5, 6.0), float(sw4) * 1.5, 32.0, 1.05)


# ==============================================================================
# 6. SKY-COUPLED KORONA ATMOSPHERE (STRICTLY ZERO NIGHT GLOW)
# ==============================================================================

func _sync_kr_env(env: Environment, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var haze_col := Color(0.74, 0.82, 0.86)
	var dens := 0.00042
	var v_dens := 0.00085
	match station_id:
		"planthell":
			# Dense 1.93 atm steaming sub-canopy rainforest humidity (darkens cleanly to black at night!)
			haze_col = Color(0.62, 0.72, 0.60)
			dens = 0.00068
			v_dens = 0.00145
		"hollow", "sima":
			haze_col = Color(0.68, 0.76, 0.72)
			dens = 0.00054
			v_dens = 0.00110
		"gorge":
			haze_col = Color(0.84, 0.76, 0.66)
			dens = 0.00026
			v_dens = 0.00045
		"hoar", "silkhead":
			haze_col = Color(0.76, 0.84, 0.92)
			dens = 0.00024
			v_dens = 0.00042

	env.glow_bloom = 0.0
	env.glow_intensity = 0.20
	env.glow_hdr_threshold = 1.45
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.025, 0.035, 0.05), night_k)
	env.fog_light_energy = lerpf(0.62, 0.035, night_k)
	env.fog_sun_scatter = lerpf(0.05, 0.0, night_k)
	env.fog_density = lerpf(dens * 0.76, dens * 0.30, night_k)
	env.fog_aerial_perspective = lerpf(0.12, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.08, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(v_dens, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.03, 0.04, 0.05), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
