extends Node3D
## UNIFIED GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR OUTLANDS (`7` STATIONS) & OUTLAND GATE (`4` STATIONS)
## (`godot/outlands_region/ol_region_look.gd`)
##
## Orchestrates:
##   1. `outlands_ground.gdshader` + baked `256x256` Power-Voronoi colonial territory & `2-8 m` dark `#2a2026`
##      zone-line `seam` texture (`OlColonyVoronoi`) across `CoreTerrain` & `FarTerrain`.
##   2. Calibrated depth-feathered water shaders (jade mountain/lake water, rose-pink halophilic `brinefilm`
##      brine on `outlands/plains`, dark iron-tannin bog flarks on `outlands/mires`).
##   3. Geological landforms, `ATMOS.fogBelt` cloud veil, Aware `house` Arcoindian II circuit colony &
##      10 outward-canted turned-away Shun Stones, Arachnoid Singing Organ-Buttress, hydrated `coyote`,
##      `spider-lake`, and `ancients` kits, trade cargo & `KScript` plaques (`OlLandformsAndCulture`).
##   4. 40-species x 5-stage Power-Voronoi colonial & ecotone flora (`OlFlora`) + `FarTerrain` continuation.
##   5. 15-species animated `OrganicLoft` fauna (`~66.7%` 6-limbed hexapods in Outlands, sacred `goldbird`
##      taboo metadata, `gate_silk_spider` on `outland-gate/threshold`) (`OlFauna`).
##   6. Sky-coupled night bioluminescence (`lantern`, `glowbell`, `glowtubes`, `house` circuits ONLY) with
##      local `OmniLight3D` ground illumination and `volumetric_fog_emission_energy == 0.0` at all hours!

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const OlColonyVoronoi := preload("res://outlands_region/ol_colony_voronoi.gd")
const OlFlora := preload("res://outlands_region/ol_flora.gd")
const OlFauna := preload("res://outlands_region/ol_fauna.gd")
const OlLandformsAndCulture := preload("res://outlands_region/ol_landforms_and_culture.gd")
const OL_GROUND_SHADER := preload("res://shaders/outlands_ground.gdshader")

const BIOME_MODES: Dictionary = {
	"outlands": 0,
	"outland-gate": 1,
}

const STATION_MODES: Dictionary = {
	"outlands/fog-wall": 0,
	"outlands/river": 1,
	"outlands/gems": 2,
	"outlands/plains": 3,
	"outlands/nursery": 4,
	"outlands/house": 5,
	"outlands/mires": 6,
	"outland-gate/narrows": 0,
	"outland-gate/west-bench": 1,
	"outland-gate/tarn": 2,
	"outland-gate/threshold": 3,
}

const STATION_KITS: Dictionary = {
	"outlands/fog-wall": ["coyote"],
	"outlands/river": ["coyote"],
	"outlands/gems": ["coyote"],
	"outlands/plains": ["coyote"],
	"outlands/nursery": ["coyote"],
	"outlands/house": ["coyote", "ancients"],
	"outlands/mires": ["coyote"],
	"outland-gate/narrows": ["coyote"],
	"outland-gate/west-bench": ["coyote", "spider-lake"],
	"outland-gate/tarn": ["coyote"],
	"outland-gate/threshold": ["coyote", "spider-lake"],
}

var _ol_root: Node3D = null
var _assets_ready: bool = false
var _loaded_kits_sig: String = ""
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _flora_mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _active_kits: Dictionary = {}
var _flora_protos: Dictionary = {}
var _clast_mesh: Mesh = null
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _pool_water_mat: ShaderMaterial = null
var _fog_emitters: Array = []
var _night_lights: Array[OmniLight3D] = []

var _active_biome: String = ""
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var _clock: float = 0.0

var active_voronoi: RefCounted = null
var placed_flora_records: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "OutlandsRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return BIOME_MODES.has(biome_id)


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"outland-gate/narrows": [Vector2(-24.0, 32.0), 11.5, Vector2(-18.0, -18.0), 5.5],
		"outland-gate/west-bench": [Vector2(24.0, 44.0), 11.0, Vector2(-8.0, -12.0), 3.8],
		"outland-gate/tarn": [Vector2(32.0, -46.0), 11.5, Vector2(-14.0, 26.0), 4.2],
		"outland-gate/threshold": [Vector2(-14.0, 58.0), 11.5, Vector2(-38.0, 12.0), 3.8],
		"outlands/fog-wall": [Vector2(-18.0, 22.0), 13.5, Vector2(-24.0, -82.0), 9.0],
		"outlands/river": [Vector2(34.0, -34.0), 14.0, Vector2(-42.0, 16.0), 4.5],
		"outlands/gems": [Vector2(-54.0, -56.0), 16.5, Vector2(6.0, -4.0), 3.2],
		"outlands/plains": [Vector2(-62.0, -42.0), 12.5, Vector2(26.0, 34.0), 2.4],
		"outlands/nursery": [Vector2(44.0, -34.0), 11.0, Vector2(-12.0, 26.0), 3.0],
		"outlands/house": [Vector2(26.0, 44.0), 10.5, Vector2(0.0, -30.0), 6.5],
		"outlands/mires": [Vector2(-10.0, 38.0), 10.5, Vector2(8.0, -18.0), 2.0],
	}
	var key := biome_id + "/" + station_id
	if not specs.has(key):
		return {}
	var rec: Array = specs[key]
	var ep: Vector2 = rec[0]
	var tp: Vector2 = rec[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(rec[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(rec[3])
	return {
		"eye": Vector3(ep.x, ey, ep.y),
		"target": Vector3(tp.x, ty, tp.y),
	}


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var table: Dictionary = {
		"outlands/fog-wall": [
			["Veil Fog-Belt & Lantern Stalks", Vector2(-36.0, -64.0), 9.5, Vector2(-58.0, -112.0), 6.0],
			["Copper Pit & Seam Comb-Masts", Vector2(-38.0, 36.0), 11.0, Vector2(-72.0, 82.0), 3.0],
		],
		"outlands/plains": [
			["Scarlet Ember Seam & Salt Pan", Vector2(18.0, 24.0), 9.5, Vector2(82.0, 84.0), 1.8],
			["Sunrise Tipis & Ostrich Pen", Vector2(-6.0, -54.0), 9.5, Vector2(-34.0, -10.0), 3.2],
		],
		"outlands/house": [
			["Aware Circuit Conduits & Alcove", Vector2(18.0, 8.0), 8.5, Vector2(0.0, -32.0), 4.5],
			["Turned-Away Shun-Stone Ring", Vector2(54.0, 12.0), 7.5, Vector2(28.0, -12.0), 2.5],
		],
		"outland-gate/narrows": [
			["Derbent Toll Gate & Seed-Law Pit", Vector2(-42.0, 28.0), 7.5, Vector2(-36.0, -16.0), 4.2],
			["West Shoulder Citadel Overlook", Vector2(-98.0, 18.0), 14.0, Vector2(-140.0, -24.0), 8.0],
		],
	}
	var out: Array[Dictionary] = []
	var rows: Array = table.get(biome_id + "/" + station_id, [])
	for r: Array in rows:
		var ep: Vector2 = r[1]
		var tp: Vector2 = r[3]
		var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(r[2])
		var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(r[4])
		out.append({
			"label": str(r[0]),
			"eye": Vector3(ep.x, ey, ep.y),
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
	_water_mat = null
	_pool_water_mat = null
	_fog_emitters.clear()
	_night_lights.clear()
	_active_station = ""
	_active_sampler = null
	active_voronoi = null
	placed_flora_records.clear()
	if _fauna != null:
		_fauna.clear_state()
	if _ol_root != null and is_instance_valid(_ol_root):
		if _ol_root.get_parent() != null:
			_ol_root.get_parent().remove_child(_ol_root)
		_ol_root.free()
	_ol_root = Node3D.new()
	_ol_root.name = "OutlandsRegionActiveRoot"
	add_child(_ol_root)


func _free_loaded_kits() -> void:
	for kname: Variant in _active_kits.keys():
		if _active_kits[kname] is Dictionary:
			KitPbrHydrator.free_kit_dict(_active_kits[kname] as Dictionary)
	_active_kits.clear()
	_loaded_kits_sig = ""


func _exit_tree() -> void:
	_free_loaded_kits()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_loaded_kits()


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func _make_pbr_flora_mat(lib_dir: String, rough_val: float = 0.86) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color.WHITE
	var ta := _tex(lib_dir + "/albedo.jpg")
	if ta != null:
		m.albedo_texture = ta
	var tn := _tex(lib_dir + "/normal.jpg", "normal")
	if tn != null:
		m.normal_enabled = true
		m.normal_texture = tn
		m.normal_scale = 0.90
	var tr := _tex(lib_dir + "/roughness.png", "rough")
	if tr != null:
		m.roughness_texture = tr
	m.roughness = maxf(rough_val, 0.82)
	m.metallic = 0.0
	m.metallic_specular = 0.11
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _make_card_mat(alb_abs: String, scissor: float = 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = scissor
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color.WHITE
	m.albedo_texture = _tex(alb_abs)
	m.roughness = 0.86
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.backlight_enabled = true
	m.backlight = Color(0.18, 0.20, 0.16)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _make_night_glow_mat(lib_dir: String, emit_col: Color) -> StandardMaterial3D:
	var m := _make_pbr_flora_mat(lib_dir, 0.84)
	m.set_meta("night_emit_color", emit_col)
	m.emission = emit_col
	m.emission_energy_multiplier = 0.0
	m.emission_enabled = false
	return m


func _ensure_assets(biome_id: String, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	if not _assets_ready:
		_assets_ready = true
		# 1. 5 Full `1024x1024` 1K-PBR Ground Shader Texture Slots (`s0..s4`)
		for slot_pair: Array in [
			["s0", "ground.biocrust.fog"],
			["s1", "ground.wadi.cobble"],
			["s2", "ground.gravelly_sand"],
			["s3", "rock.malachite"],
			["s4", "ground.efflorescence"],
		]:
			var d_path := lib + str(slot_pair[1])
			_tex_sets[str(slot_pair[0])] = {
				"alb": _tex(d_path + "/albedo.jpg"),
				"nrm": _tex(d_path + "/normal.jpg", "normal"),
				"rgh": _tex(d_path + "/roughness.png", "rough"),
			}

		# 2. 1K-PBR Fungoid & Ecotone Botanical Materials (`roughness >= 0.82`, `0` daytime emission!)
		_flora_mats["flesh"] = _make_pbr_flora_mat(lib + "organic.flesh.cells", 0.86)
		_flora_mats["cap_violet"] = _make_pbr_flora_mat(lib + "organic.cap.violet", 0.85)
		_flora_mats["cap_orange"] = _make_pbr_flora_mat(lib + "organic.cap.orange", 0.85)
		_flora_mats["pleat_skin"] = _make_pbr_flora_mat(lib + "organic.pleat.skin", 0.85)
		_flora_mats["pod_honeycomb"] = _make_pbr_flora_mat(lib + "organic.pod.honeycomb", 0.86)
		_flora_mats["lace_copper"] = _make_pbr_flora_mat(lib + "organic.lace.copper", 0.84)
		_flora_mats["fungus_bracket"] = _make_pbr_flora_mat(lib + "organic.fungus.bracket", 0.86)
		_flora_mats["lichen_plates"] = _make_pbr_flora_mat(lib + "organic.lichen.plates", 0.86)
		_flora_mats["lichen_crust"] = _make_pbr_flora_mat(lib + "ground.lichen.crust", 0.88)
		_flora_mats["mossball"] = _make_pbr_flora_mat(lib + "organic.mossball", 0.90)
		_flora_mats["efflorescence"] = _make_pbr_flora_mat(lib + "ground.efflorescence", 0.84)
		_flora_mats["bark_palm"] = _make_pbr_flora_mat(lib + "bark.palm", 0.87)
		_flora_mats["bark_willow"] = _make_pbr_flora_mat(lib + "bark.bark_willow_02", 0.87)
		_flora_mats["bark_larch"] = _make_pbr_flora_mat(lib + "bark.larch", 0.88)

		_flora_mats["card_fogcomber"] = _make_card_mat(lib + "card.fogcomber/albedo.png", 0.28)
		_flora_mats["card_palm"] = _make_card_mat(lib + "card.palm/albedo.png", 0.28)
		_flora_mats["card_willow"] = _make_card_mat(lib + "card.willow.woolly/albedo.png", 0.28)
		_flora_mats["card_larch"] = _make_card_mat(lib + "card.larch/albedo.png", 0.28)
		_flora_mats["card_wadi"] = _make_card_mat(lib + "card.outlands.wadi/albedo.png", 0.28)

		# STRICT NIGHT BIOLUMINESCENCE MATERIALS (ONLY `lantern`, `glowbell`, `glowtubes`, and `house` circuit!)
		_flora_mats["glow_gold"] = _make_night_glow_mat(lib + "organic.pod.honeycomb", Color(1.0, 0.72, 0.22))
		_flora_mats["glow_cyan"] = _make_night_glow_mat(lib + "organic.flesh.cells", Color(0.18, 0.88, 0.82))
		_flora_mats["glow_orange"] = _make_night_glow_mat(lib + "organic.cap.porous", Color(1.0, 0.44, 0.12))

		# 3. Geological Landform, Trade Cargo & Aware House Circuit Materials
		_mats["red_basalt"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.58, 0.30, 0.22), 0.86, 0.0, Vector3(0.36, 0.36, 0.36), true)
		_mats["malachite_rock"] = OhSereneFauna.make_pbr(lib + "rock.malachite", tf, Color(0.34, 0.78, 0.66), 0.82, 0.0, Vector3(0.42, 0.42, 0.42), true)
		_mats["travertine"] = OhSereneFauna.make_pbr(lib + "ground.efflorescence", tf, Color(0.88, 0.82, 0.70), 0.84, 0.0, Vector3(0.40, 0.40, 0.40), true)
		_mats["columnar_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.pillow", tf, Color(0.28, 0.29, 0.33), 0.85, 0.0, Vector3(0.38, 0.38, 0.38), true)
		_mats["peat_dark"] = OhSereneFauna.make_pbr(lib + "ground.biocrust.fog", tf, Color(0.24, 0.18, 0.14), 0.90, 0.0, Vector3(0.45, 0.45, 0.45), true)
		_mats["ice_core"] = OhSereneFauna.make_pbr(lib + "ground.efflorescence", tf, Color(0.84, 0.90, 0.95), 0.80, 0.0, Vector3(0.50, 0.50, 0.50), true)
		_mats["golden_silk"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tf, Color(0.96, 0.82, 0.38), 0.82, 0.0, Vector3(1.2, 1.2, 1.2), false)
		(_mats["golden_silk"] as StandardMaterial3D).vertex_color_use_as_albedo = true
		_mats["amber_gum"] = OhSereneFauna.make_pbr(lib + "organic.pod.honeycomb", tf, Color(0.88, 0.58, 0.20), 0.80, 0.0, Vector3(0.65, 0.65, 0.65), true)
		_mats["scarlet_dye"] = OhSereneFauna.make_pbr(lib + "organic.cap.orange", tf, Color(0.84, 0.20, 0.15), 0.84, 0.0, Vector3(0.65, 0.65, 0.65), true)
		_mats["glow_house_circuit"] = _make_night_glow_mat(lib + "organic.lace.copper", Color(0.22, 0.92, 0.84))

		_clast_mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 0.34, 0.62), 0.11, _mats["red_basalt"] as Material, 9411, 10, 6)
		_flora_protos = OlFlora.build_all_prototypes(_flora_mats)
		_fauna = OlFauna.new()
		_fauna.ensure_materials(repo, tf)

	var want_kits: Array = STATION_KITS.get(biome_id + "/" + station_id, [])
	var want_sig := ",".join(want_kits)
	if _loaded_kits_sig != want_sig:
		_free_loaded_kits()
		for kn: String in want_kits:
			_active_kits[kn] = KitPbrHydrator.load_hydrated_kit(kn, repo, tf, _kit_mat_cache)
		_loaded_kits_sig = want_sig


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	_ensure_assets(biome_id, station_id)
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	var bmode := int(BIOME_MODES.get(biome_id, 0))
	var smode := int(STATION_MODES.get(biome_id + "/" + station_id, 0))

	# 1. Build deterministic Power-Voronoi colonial mycelium territories & `2-8 m` seams for `outlands`!
	var col_tex: ImageTexture = null
	var col_box := Vector4(-280.0, -280.0, 280.0, 280.0)
	if biome_id == "outlands":
		active_voronoi = OlColonyVoronoi.build_for_station(station_id, col_box, sampler, 5100)
		col_tex = active_voronoi.call("bake_colony_seam_texture", col_box, sampler, 256)

	var far_root := get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var bind_info := _bind_ground_and_water(biome_id, station_id, bmode, smode, world_root, far_root, sampler, col_tex, col_box)

	var avoid_2d: Array = []
	var lf_stats := OlLandformsAndCulture.build_station_landforms_and_culture(
		_ol_root, biome_id, station_id, sampler, active_voronoi, _mats, _pool_water_mat, _active_kits, avoid_2d
	)
	_fog_emitters = lf_stats.get("fog_emitters", []) as Array

	# Clear `15.0 m` around the hero camera eye AFTER hero landforms so no random trunk occludes the shot!
	var hero_cam := curated_hero_override(biome_id, station_id, sampler)
	if hero_cam.has("eye"):
		var heye: Vector3 = hero_cam["eye"]
		avoid_2d.append(Vector3(heye.x, heye.z, 15.0))

	var micro_clasts := _scatter_micro_clasts(biome_id, station_id, sampler, avoid_2d)
	var fl_stats := OlFlora.populate_station_flora(
		_ol_root, biome_id, station_id, sampler, active_voronoi, _flora_protos, avoid_2d, _flora_mats["flesh"] as Material
	)
	placed_flora_records = fl_stats["placed_records"] as Array[Dictionary]

	_spawn_bioluminescent_ground_lights(biome_id, station_id, sampler)

	var fn_stats: Dictionary = _fauna.populate_station_fauna(
		_ol_root, biome_id, station_id, sampler, KitPbrHydrator.repo_root(), Callable(self, "_tex")
	)
	var hz_added := _register_hazards(biome_id, station_id, sampler, hazard_world)

	_enforce_zero_fog_glow()
	_sync_clock()

	var col_seeded := (active_voronoi.get("colonies") as Array).size() if active_voronoi != null else 0
	var sh: Array = fl_stats["stage_histogram"]
	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"ground_upgraded": int(bind_info["upgraded"]),
		"max_water_y": float(bind_info["max_water_y"]),
		"colonies_seeded": col_seeded,
		"micro_clasts": micro_clasts,
		"landforms_placed": micro_clasts + int(lf_stats["boundary_stones"]) + int(lf_stats["shun_stones"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"vessels_placed": int(lf_stats["vessels_placed"]),
		"boundary_stones": int(lf_stats["boundary_stones"]),
		"shun_stones": int(lf_stats["shun_stones"]),
		"circuit_traces": int(lf_stats["circuit_traces"]),
		"fog_emitters_count": _fog_emitters.size(),
		"trade_goods_placed": int(lf_stats["trade_goods_placed"]),
		"total_flora": int(fl_stats["total_instances"]),
		"species_present": int(fl_stats["species_count"]),
		"species_counts": fl_stats["species_counts"],
		"stages_present": int(fl_stats["stages_present"]),
		"stage_histogram": sh,
		"stages": {
			"seedling": int(sh[0]),
			"sapling": int(sh[1]),
			"juvenile": int(sh[2]),
			"mature": int(sh[3]),
			"veteran": int(sh[4]),
		},
		"far_canopy_count": int(fl_stats["far_canopy_count"]),
		"far_trees_placed": int(fl_stats["far_canopy_count"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hexapod_ratio": float(fn_stats["hexapod_ratio"]),
		"sacred_goldbird_count": int(fn_stats["sacred_goldbird_count"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
		"night_lights": _night_lights.size(),
	}
	print("ol_region_look (%s/%s): %d colonies, %d flora (%d sp, %d stages), %d bldgs, %d seam_stones, %d shun_stones, %d fauna (%d hex), %d trade, %d hazards" % [
		biome_id, station_id, col_seeded, int(last_stats["total_flora"]),
		int(last_stats["species_present"]), int(last_stats["stages_present"]),
		int(last_stats["buildings_placed"]), int(last_stats["boundary_stones"]),
		int(last_stats["shun_stones"]), int(last_stats["fauna_total"]),
		int(last_stats["hexapod_count"]), int(last_stats["trade_goods_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(
	biome_id: String,
	station_id: String,
	bmode: int,
	smode: int,
	world_root: Node3D,
	far_root: Node3D,
	sampler: RefCounted,
	col_tex: ImageTexture,
	col_box: Vector4
) -> Dictionary:
	var upgraded := 0
	var max_water_y := -1e9
	var is_pink_brine := (biome_id == "outlands" and station_id == "plains")
	var is_peat_mire := (biome_id == "outlands" and station_id == "mires")

	var shal_c := OrganicLoft.srgb(0.68, 0.42, 0.48) if is_pink_brine else (OrganicLoft.srgb(0.20, 0.18, 0.12) if is_peat_mire else OrganicLoft.srgb(0.14, 0.44, 0.44))
	var deep_c := OrganicLoft.srgb(0.46, 0.24, 0.30) if is_pink_brine else (OrganicLoft.srgb(0.08, 0.07, 0.05) if is_peat_mire else OrganicLoft.srgb(0.04, 0.18, 0.22))
	_water_mat = OrganicLoft.make_depth_feathered_water_material(shal_c, deep_c, 0.055, Vector2(0.04, 0.03))
	_pool_water_mat = OrganicLoft.make_depth_feathered_water_material(OrganicLoft.srgb(0.26, 0.64, 0.64), OrganicLoft.srgb(0.10, 0.34, 0.38), 0.03, Vector2(0.02, 0.02))

	for rt: Node in [world_root, far_root]:
		if rt == null or not is_instance_valid(rt):
			continue
		var stack: Array[Node] = [rt]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			for ch: Node in n.get_children():
				stack.push_back(ch)
			if not (n is MeshInstance3D):
				continue
			var mi := n as MeshInstance3D
			var nm := mi.name.to_lower()
			if "water" in nm:
				if biome_id == "outland-gate" and station_id == "west-bench":
					mi.visible = false
					continue
				mi.material_override = _water_mat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, _water_mat)
					var wbb := mi.global_transform * mi.mesh.get_aabb()
					max_water_y = maxf(max_water_y, wbb.position.y + wbb.size.y)
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = OL_GROUND_SHADER
			sm.set_shader_parameter("biome_mode", bmode)
			sm.set_shader_parameter("station_mode", smode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["s0", "s1", "s2", "s3", "s4"]:
				var ts: Dictionary = _tex_sets[sk]
				sm.set_shader_parameter(sk + "_alb", ts["alb"])
				sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
				sm.set_shader_parameter(sk + "_rgh", ts["rgh"])
			if col_tex != null and not is_far:
				sm.set_shader_parameter("has_colony_tex", true)
				sm.set_shader_parameter("colony_seam_tex", col_tex)
				sm.set_shader_parameter("colony_box", Vector4(col_box.x, col_box.y, col_box.z - col_box.x, col_box.w - col_box.y))
			if not is_far and sampler != null and sampler.get("normal_cav_tex") != null:
				sm.set_shader_parameter("has_nc_tex", true)
				sm.set_shader_parameter("normal_cav_tex", sampler.get("normal_cav_tex"))
				sm.set_shader_parameter("nc_box", Vector4(float(sampler.get("x0")), float(sampler.get("z0")), 1.0 / maxf(float(sampler.get("step_m")), 0.01), 0.0))
				sm.set_shader_parameter("nc_dims", Vector2(float(sampler.get("nx")), float(sampler.get("nz"))))
			var old_m: Material = mi.material_override
			if old_m == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
				old_m = mi.get_surface_override_material(0)
				if old_m == null:
					old_m = mi.mesh.surface_get_material(0)
			if is_far and old_m is ShaderMaterial:
				var fct: Variant = (old_m as ShaderMaterial).get_shader_parameter("far_col_tex")
				var fcb: Variant = (old_m as ShaderMaterial).get_shader_parameter("far_col_box")
				if fct != null:
					sm.set_shader_parameter("has_far_col_tex", true)
					sm.set_shader_parameter("far_col_tex", fct)
					if fcb is Vector4:
						sm.set_shader_parameter("far_col_box", fcb)
			mi.material_override = sm
			if mi.mesh != null:
				for si2: int in range(mi.mesh.get_surface_count()):
					mi.set_surface_override_material(si2, sm)
			_ground_mats.append(sm)
			upgraded += 1
	return {"upgraded": upgraded, "max_water_y": max_water_y}


func _scatter_micro_clasts(biome_id: String, station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4F4C434C + (biome_id + "/" + station_id).hash())
	var target := 175
	var xforms: Array[Transform3D] = []
	for _i: int in range(target * 4):
		if xforms.size() >= target:
			break
		var px := (float(rng.next()) * 2.0 - 1.0) * 224.0
		var pz := (float(rng.next()) * 2.0 - 1.0) * 224.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.16:
			continue
		if OlFlora._hits_avoid(px, pz, avoid_2d, 0.72):
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
		var sc := 0.50 + 0.85 * float(rng.next())
		xforms.append(OlFlora.grounded_xform(px, py - 0.14 * sc, pz, nrm, float(rng.next()) * TAU, sc, 0.75))
	if xforms.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _clast_mesh
	mm.instance_count = xforms.size()
	for idx: int in range(xforms.size()):
		mm.set_instance_transform(idx, xforms[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "OlBevelledGroundClasts"
	mmi.multimesh = mm
	_ol_root.add_child(mmi)
	return xforms.size()


func _spawn_bioluminescent_ground_lights(biome_id: String, station_id: String, sampler: RefCounted) -> void:
	## Places localized `OmniLight3D` pools (`light_volumetric_fog_energy = 0.0`) ONLY on authentic
	## night-bioluminescent clusters (`lantern` gold pods, `glowbell` cyan bells, `glowtubes` orange tips,
	## and Trickster's House aware circuit conduits) so glowing flora illuminates its immediate ground at night!
	if biome_id != "outlands":
		return
	var candidates: Array[Dictionary] = []
	if station_id == "house":
		for cp: Vector2 in [Vector2(0.0, -32.0), Vector2(-14.0, -24.0), Vector2(14.0, -24.0), Vector2(0.0, -14.0)]:
			candidates.append({"x": cp.x, "z": cp.y, "y": float(sampler.call("terrain_h", cp.x, cp.y)) + 2.2, "col": Color(0.24, 0.94, 0.86), "rng": 16.0})
	for r: Dictionary in placed_flora_records:
		if candidates.size() >= 14:
			break
		var sp := str(r["key"])
		if not sp in ["lantern", "glowbell", "glowtubes"]:
			continue
		var rx := float(r["x"])
		var rz := float(r["z"])
		if Vector2(rx, rz).length() > 145.0:
			continue
		var too_close := false
		for ex: Dictionary in candidates:
			if Vector2(rx - float(ex["x"]), rz - float(ex["z"])).length() < 18.0:
				too_close = true
				break
		if too_close:
			continue
		var lcol := Color(1.0, 0.74, 0.26) if sp == "lantern" else (Color(0.22, 0.90, 0.84) if sp == "glowbell" else Color(1.0, 0.46, 0.14))
		var ly := float(r["y"]) + (2.6 if sp == "lantern" else 0.95)
		candidates.append({"x": rx, "z": rz, "y": ly, "col": lcol, "rng": 13.5 if sp == "lantern" else 10.5})

	for idx_l: int in range(candidates.size()):
		var cd := candidates[idx_l]
		var ol := OmniLight3D.new()
		ol.name = "OlNightBioPool_%d" % idx_l
		ol.position = Vector3(float(cd["x"]), float(cd["y"]), float(cd["z"]))
		ol.light_color = cd["col"] as Color
		ol.omni_range = float(cd["rng"])
		ol.omni_attenuation = 1.4
		ol.light_volumetric_fog_energy = 0.0
		ol.light_energy = 0.0
		ol.visible = false
		_ol_root.add_child(ol)
		_night_lights.append(ol)


func _register_hazards(biome_id: String, station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var specs: Array = []
	match biome_id + "/" + station_id:
		"outlands/house":
			specs = [
				["ol_house_trickster_misfortune", 0.0, -28.0, "luck", 45.0, 0.65],
				["ol_house_alcove_rockfall", 0.0, -46.0, "crush", 24.0, 0.42],
			]
		"outlands/mires":
			specs = [
				["ol_mires_quaking_flark_sink", 0.0, 0.0, "sink", 52.0, 0.58],
				["ol_mires_freezing_palsa_bog", 12.0, -14.0, "cold", 58.0, 0.48],
			]
		"outlands/fog-wall":
			specs = [
				["ol_fogwall_cloud_rim_cold", -12.0, -110.0, "cold", 48.0, 0.44],
				["ol_fogwall_wet_scarp_slip", 0.0, -58.0, "slip", 34.0, 0.38],
			]
		"outlands/gems":
			specs = [
				["ol_gems_quarry_bench_crush", 4.0, -8.0, "crush", 42.0, 0.48],
				["ol_gems_spoil_scree_slip", -58.0, 36.0, "slip", 24.0, 0.36],
			]
		"outlands/plains":
			specs = [
				["ol_plains_caustic_brine_pan", 86.0, 88.0, "poison", 54.0, 0.34],
				["ol_plains_stalker_ambush", 18.0, 12.0, "hunter", 28.0, 0.40],
			]
		"outlands/nursery":
			specs = [
				["ol_nursery_brood_defense", 0.0, 10.0, "hunter", 44.0, 0.52],
				["ol_nursery_north_scarp_fall", 0.0, -82.0, "slip", 46.0, 0.56],
			]
		"outlands/river":
			specs = [
				["ol_river_valley_current", 8.0, 0.0, "drown", 26.0, 0.42],
			]
		"outland-gate/narrows":
			specs = [
				["og_narrows_braided_torrent", 10.0, 4.0, "drown", 28.0, 0.50],
				["og_narrows_seedlaw_fodder_fire", -48.0, 12.0, "heat", 7.5, 0.52],
			]
		"outland-gate/west-bench":
			specs = [
				["og_bench_wet_travertine_slip", -10.0, 6.0, "slip", 28.0, 0.38],
				["og_bench_organ_dike_rockfall", -12.0, -52.0, "crush", 24.0, 0.42],
			]
		"outland-gate/tarn":
			specs = [
				["og_tarn_glacial_lake_cold", -48.0, -24.0, "cold", 44.0, 0.46],
				["og_tarn_outburst_boulder_slip", 52.0, 18.0, "slip", 34.0, 0.36],
			]
		"outland-gate/threshold":
			specs = [
				["og_threshold_estuary_drown", 0.0, -18.0, "drown", 46.0, 0.44],
			]
	var added := 0
	for sp_h: Array in specs:
		var hid := str(sp_h[0])
		var hx := float(sp_h[1])
		var hz := float(sp_h[2])
		var hy := float(sampler.call("terrain_h", hx, hz))
		hz_set.call("add", KHazard.record(hid, [hx, hy, hz], {
			"kind": str(sp_h[3]),
			"dose": float(sp_h[5]),
			"shape": {"type": "sphere", "r": float(sp_h[4])},
		}))
		_hazard_ids.append(hid)
		added += 1
	return added


func _enforce_zero_fog_glow() -> void:
	var host := get_parent()
	if host == null:
		return
	var sky_n: Variant = host.get("sky")
	if sky_n != null and (sky_n.get("env") is Environment):
		var env := sky_n.get("env") as Environment
		env.volumetric_fog_enabled = false
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0


func _sync_clock() -> void:
	var host := get_parent()
	var hr := 14.5
	if host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null and sky_n.get("hour") != null:
			hr = float(sky_n.get("hour"))
		elif host.get("current_hour") != null:
			hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.14) / 0.28, 0.0, 1.0)

	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("night_k", night_k)

	# STRICT NIGHT BIOLUMINESCENCE (`lantern`, `glowbell`, `glowtubes`, and Trickster's House `glow_house_circuit` ONLY!)
	var pulse := 0.92 + 0.08 * sin(_clock * 2.1)
	for g_pair: Array in [
		[_flora_mats.get("glow_gold"), 2.15],
		[_flora_mats.get("glow_cyan"), 2.05],
		[_flora_mats.get("glow_orange"), 1.95],
		[_mats.get("glow_house_circuit"), 0.88 * pulse],
	]:
		var gm := g_pair[0] as StandardMaterial3D
		if gm == null:
			continue
		if night_k > 0.02:
			gm.emission_enabled = true
			gm.emission_energy_multiplier = night_k * float(g_pair[1])
		else:
			gm.emission_energy_multiplier = 0.0
			gm.emission_enabled = false

	for idx_l: int in range(_night_lights.size()):
		var ol := _night_lights[idx_l]
		if ol == null or not is_instance_valid(ol):
			continue
		ol.light_volumetric_fog_energy = 0.0
		if night_k > 0.04:
			ol.visible = true
			ol.light_energy = night_k * 1.48 * (0.94 + 0.06 * sin(_clock * 1.9 + float(idx_l)))
		else:
			ol.light_energy = 0.0
			ol.visible = false

	# Dim `ATMOS.fogBelt` cloud drift particles cleanly at night so cloud bands NEVER glow brighter than the night sky!
	for fe_v: Variant in _fog_emitters:
		var fe := fe_v as CPUParticles3D
		if fe != null and is_instance_valid(fe) and fe.mesh != null:
			var pm := (fe.mesh as QuadMesh).material as StandardMaterial3D
			if pm != null:
				var lum := lerpf(0.88, 0.16, night_k)
				pm.albedo_color = Color(lum * 0.96, lum * 0.98, lum, lerpf(0.34, 0.20, night_k))

	_enforce_zero_fog_glow()


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	if _fauna != null:
		_fauna.tick_fauna(dt, _active_sampler)
	_sync_clock()
