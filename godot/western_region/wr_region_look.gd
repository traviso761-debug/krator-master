extends Node3D
## Unified Godot-Native 1K-PBR Regional Look Pass for the Interconnected Western Geocultural
## Region (`godot/western_region/wr_region_look.gd`):
##   1. `wouterwall` (`tablelands`, `slumps`, `sturzstrom`, `edge`) — 4-season `furlarch` & loess/megabreccia stratigraphy
##   2. `farside` (`farport`, `front`, `strand`, `cloud`) — 40 m downwind-combed `landkelp`, emergent `spraycoral`, +100 m stelae
##   3. `crook` (`shore`, `wash`, `head`) — +65 m trimline & interactive `set_tsunami_drawdown`, 16 monotone rimstone pools, Great Hush
##   4. `veiledmountains` (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`) — cathedral nurse-log colonnades, 95 m Kanopi Weeping Oculus,
##      omnipresent mist (`set_veil_mode`), and negative-paired nocturnal-only celadon `veilcomb` spore-glimmer (`0` fog glow!).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")
const WrLandformsAndCulture := preload("res://western_region/wr_landforms_and_culture.gd")
const WrFauna := preload("res://western_region/wr_fauna.gd")
const WR_GROUND_SHADER := preload("res://shaders/western_region_ground.gdshader")

const BIOME_MODES: Dictionary = {
	"wouterwall": 0,
	"farside": 1,
	"crook": 2,
	"veiledmountains": 3,
}

const STATION_MODES: Dictionary = {
	"wouterwall/tablelands": 0, "wouterwall/slumps": 1, "wouterwall/sturzstrom": 2, "wouterwall/edge": 3,
	"farside/farport": 0, "farside/front": 1, "farside/strand": 2, "farside/cloud": 3,
	"crook/shore": 0, "crook/wash": 1, "crook/head": 2,
	"veiledmountains/hall": 0, "veiledmountains/gorge": 1, "veiledmountains/kanopi": 2,
	"veiledmountains/veilpass": 3, "veiledmountains/southvale": 4,
}

const SEASON_MODES: Dictionary = {
	"autumn": 0,
	"winter": 1,
	"spring": 2,
	"summer": 3,
}

const SEASON_TINTS: Dictionary = {
	"autumn": Color(0.95, 0.66, 0.18),
	"winter": Color(0.84, 0.89, 0.94),
	"spring": Color(0.46, 0.78, 0.30),
	"summer": Color(0.32, 0.62, 0.28),
}

const STATION_KITS: Dictionary = {
	"wouterwall/tablelands": ["hayrant"],
	"wouterwall/slumps": ["hayrant"],
	"wouterwall/sturzstrom": ["hayrant"],
	"wouterwall/edge": ["dalab"],
	"farside/farport": ["eternian"],
	"farside/front": ["eternian"],
	"farside/strand": ["eternian"],
	"farside/cloud": ["eternian"],
	"crook/shore": ["hueru-kuran"],
	"crook/wash": ["dzagh-vardzi"],
	"crook/head": ["hush-kin"],
	"veiledmountains/hall": ["timpar-kuran"],
	"veiledmountains/gorge": ["timpar-kuran"],
	"veiledmountains/kanopi": ["timpar-kuran"],
	"veiledmountains/veilpass": ["timpar-kuran"],
	"veiledmountains/southvale": ["timpar-kuran"],
}

var _wr_root: Node3D = null
var _assets_ready: bool = false
var _loaded_biome_kits_id: String = ""
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _flora_mats: Dictionary = {}
var _larch_season_mat: StandardMaterial3D = null
var _veilcomb_mat: StandardMaterial3D = null
var _kit_mat_cache: Dictionary = {}
var _active_kits: Dictionary = {}
var _flora_protos_by_biome: Dictionary = {}
var _clast_mesh: Mesh = null
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _pool_water_mat: ShaderMaterial = null
var _sea_water_nodes: Array[MeshInstance3D] = []
var _drawdown_float_rod: Node3D = null
var _veilcomb_lights: Array[OmniLight3D] = []
var _seedchimney_mmis: Array = []

var _active_biome: String = ""
var _active_station: String = ""
var _active_season: String = "autumn"
var _active_veil_mode: String = "veil"
var _drawdown_m: float = 0.0
var _sway_clock: float = 0.0
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "WesternRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return BIOME_MODES.has(biome_id)


static func acoustic_hum_at(biome_id: String, station_id: String, x: float) -> float:
	if biome_id == "crook" and station_id == "head":
		return 1.0 - smoothstep(89.0, WrSharedFlora.HUSH_LINE_X, x)
	return 1.0


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"wouterwall/tablelands": [Vector2(-64.0, 16.0), 11.5, Vector2(6.0, -26.0), 4.0],
		"wouterwall/slumps": [Vector2(18.0, -48.0), 9.0, Vector2(54.0, 6.0), 5.0],
		"wouterwall/sturzstrom": [Vector2(56.0, -48.0), 9.5, Vector2(-12.0, 18.0), 4.5],
		"wouterwall/edge": [Vector2(36.0, -14.0), 26.0, Vector2(-52.0, 0.0), 22.0],
		"farside/farport": [Vector2(44.0, 58.0), 10.5, Vector2(-26.0, -30.0), 2.0],
		"farside/front": [Vector2(-12.0, 68.0), 8.5, Vector2(4.0, -24.0), 5.5],
		"farside/strand": [Vector2(24.0, -58.0), 5.2, Vector2(-24.0, -24.0), 2.4],
		"farside/cloud": [Vector2(-54.0, -12.0), 8.5, Vector2(12.0, 20.0), 5.5],
		"crook/shore": [Vector2(0.0, 51.0), 4.2, Vector2(0.0, -90.0), -2.0],
		"crook/wash": [Vector2(-62.0, 26.0), 9.5, Vector2(-34.0, -32.0), 3.5],
		"crook/head": [Vector2(18.0, -18.0), 6.2, Vector2(102.0, 0.0), 3.5],
		"veiledmountains/hall": [Vector2(-54.0, 32.0), 4.6, Vector2(-4.0, 4.0), 6.5],
		"veiledmountains/gorge": [Vector2(44.0, -20.0), 8.5, Vector2(-18.0, 0.0), 8.0],
		"veiledmountains/kanopi": [Vector2(78.0, 22.0), 15.0, Vector2(-52.0, 0.0), 46.0],
		"veiledmountains/veilpass": [Vector2(-78.0, -18.0), 9.5, Vector2(28.0, 6.0), 14.0],
		"veiledmountains/southvale": [Vector2(-52.0, 26.0), 5.8, Vector2(12.0, -14.0), 3.5],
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
	_sea_water_nodes.clear()
	_drawdown_float_rod = null
	_veilcomb_lights.clear()
	_seedchimney_mmis.clear()
	_drawdown_m = 0.0
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _wr_root != null and is_instance_valid(_wr_root):
		if _wr_root.get_parent() != null:
			_wr_root.get_parent().remove_child(_wr_root)
		_wr_root.free()
	_wr_root = Node3D.new()
	_wr_root.name = "WesternRegionActiveRoot"
	add_child(_wr_root)


func _free_loaded_kits() -> void:
	for kname: Variant in _active_kits.keys():
		if _active_kits[kname] is Dictionary:
			KitPbrHydrator.free_kit_dict(_active_kits[kname] as Dictionary)
	_active_kits.clear()
	_loaded_biome_kits_id = ""


func _exit_tree() -> void:
	_free_loaded_kits()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_loaded_kits()


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func _make_flora_bark_mat(alb_abs: String, nrm_abs: String, rgh_abs: String = "", rough_val: float = 0.88) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color.WHITE
	if alb_abs != "":
		m.albedo_texture = _tex(alb_abs)
	if nrm_abs != "":
		var nt := _tex(nrm_abs, "normal")
		if nt != null:
			m.normal_enabled = true
			m.normal_texture = nt
			m.normal_scale = 0.92
	if rgh_abs != "":
		var rt := _tex(rgh_abs, "rough")
		if rt != null:
			m.roughness_texture = rt
	m.roughness = maxf(rough_val, 0.82)
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _make_flora_leaf_mat(alb_abs: String, tint_col: Color = Color.WHITE, scissor: float = 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = scissor
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = tint_col
	if alb_abs != "":
		m.albedo_texture = _tex(alb_abs)
	m.roughness = 0.86
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.backlight_enabled = true
	m.backlight = Color(0.20, 0.24, 0.16)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _make_webp_triplanar_pbr(base_prefix: String, tint: Color, rough_val: float, metal_val: float, uv_sc: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var ta := _tex(base_prefix + ".albedo.webp")
	if ta != null:
		m.albedo_texture = ta
	var tn := _tex(base_prefix + ".normal.webp", "normal")
	if tn != null:
		m.normal_enabled = true
		m.normal_texture = tn
		m.normal_scale = 0.95
	var tr := _tex(base_prefix + ".rough.webp", "rough")
	if tr != null:
		m.roughness_texture = tr
	m.roughness = maxf(rough_val, 0.80)
	m.metallic = metal_val
	m.metallic_specular = 0.12 if metal_val < 0.1 else 0.30
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(uv_sc, uv_sc, uv_sc)
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _ensure_assets(biome_id: String, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var btex := repo + "/biomes/"
	var cbtex := repo + "/godot/data/catch-bowl/tex/"
	var tf := Callable(self, "_tex")

	if not _assets_ready:
		_assets_ready = true
		for pair: Array in [
			["s0", "rock.loess"],
			["s1", "rock.megabreccia"],
			["s2", "bark.mossy"],
			["s3", "rock.marble012"],
			["s4", "rock.gypsum.bedded"],
		]:
			var sk := str(pair[0])
			var dir := lib + str(pair[1])
			_tex_sets[sk] = {
				"alb": _tex(dir + "/albedo.jpg"),
				"nrm": _tex(dir + "/normal.jpg"),
				"rgh": _tex(dir + "/roughness.png"),
			}

		# 1. Bespoke 1K-PBR Bark, Stipe, Sponge & Cushion Materials (`Surface 0`)
		var nrm_whorl := lib + "bark.whorled/normal.jpg"
		var rgh_whorl := lib + "bark.whorled/roughness.png"
		var nrm_moss := lib + "bark.mossy/normal.jpg"
		var rgh_moss := lib + "bark.mossy/roughness.png"
		_flora_mats["bark_cedar"] = _make_flora_bark_mat(btex + "veiledmountains/tex/bark.cedar.albedo.webp", nrm_whorl, rgh_whorl, 0.88)
		_flora_mats["bark_spruce"] = _make_flora_bark_mat(btex + "veiledmountains/tex/bark.spruce.albedo.webp", nrm_whorl, rgh_whorl, 0.88)
		_flora_mats["bark_rust"] = _make_flora_bark_mat(btex + "crook/tex/bark.rust.albedo.webp", btex + "crook/tex/bark.rust.normal.webp", btex + "crook/tex/bark.rust.rough.webp", 0.85)
		_flora_mats["bark_mossy"] = _make_flora_bark_mat(btex + "veiledmountains/tex/bark.mossy.albedo.webp", nrm_moss, rgh_moss, 0.90)
		_flora_mats["bark_alder"] = _make_flora_bark_mat(btex + "veiledmountains/tex/bark.alder.albedo.webp", nrm_whorl, rgh_whorl, 0.87)
		_flora_mats["bark_treefern"] = _make_flora_bark_mat(btex + "veiledmountains/tex/bark.treefern.albedo.webp", nrm_whorl, rgh_whorl, 0.90)
		_flora_mats["bark_bamboo"] = _make_flora_bark_mat(btex + "crook/tex/bark.bamboo.albedo.webp", nrm_whorl, rgh_whorl, 0.84)
		_flora_mats["bark_kelp"] = _make_flora_bark_mat(btex + "farside/tex/stipe.albedo.webp", nrm_whorl, rgh_whorl, 0.85)
		_flora_mats["bark_bone"] = _make_flora_bark_mat(btex + "crook/tex/bark.bone.albedo.webp", nrm_whorl, rgh_whorl, 0.86)
		_flora_mats["sponge_chimney"] = _make_flora_bark_mat(btex + "crook/tex/sponge.chimney.albedo.webp", btex + "crook/tex/sponge.chimney.normal.webp", btex + "crook/tex/sponge.chimney.rough.webp", 0.88)
		_flora_mats["sponge_cup"] = _make_flora_bark_mat(btex + "crook/tex/sponge.cup.albedo.webp", btex + "crook/tex/sponge.cup.normal.webp", btex + "crook/tex/sponge.cup.rough.webp", 0.88)
		_flora_mats["sponge_cushion"] = _make_flora_bark_mat(btex + "crook/tex/sponge.cushion.albedo.webp", btex + "crook/tex/sponge.cushion.normal.webp", btex + "crook/tex/sponge.cushion.rough.webp", 0.89)
		_flora_mats["pillow_surface"] = _make_flora_bark_mat(btex + "veiledmountains/tex/surface.cushion.albedo.webp", btex + "veiledmountains/tex/surface.cushion.normal.webp", btex + "veiledmountains/tex/surface.cushion.rough.webp", 0.91)
		_flora_mats["coral_branch"] = _make_flora_bark_mat(btex + "farside/tex/coralstem.albedo.webp", lib + "rock.marble012/normal.jpg", lib + "rock.marble012/roughness.png", 0.85)

		# 2. Bespoke Alpha-Cutout Botanical Foliage Atlases (`Surface 1`)
		_flora_mats["leaf_spruce"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/spruce.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_cedar"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cedar.albedo.webp", Color.WHITE, 0.26)
		_larch_season_mat = _make_flora_leaf_mat(btex + "veiledmountains/tex/larch.albedo.webp", SEASON_TINTS["autumn"] as Color, 0.24)
		_flora_mats["leaf_larch"] = _larch_season_mat
		_flora_mats["leaf_maple"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/maple.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_cloudoak"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cloudoak.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_skarnfern"] = _make_flora_leaf_mat(btex + "crook/tex/skarnfern.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_swordfern"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/swordfern.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_palmate"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/palmate.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_palm"] = _make_flora_leaf_mat(cbtex + "leaf_palm.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_bamboo"] = _make_flora_leaf_mat(btex + "crook/tex/bamboo.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_puya_atlas"] = _make_flora_leaf_mat(btex + "wouterwall/tex/puya.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_kelp"] = _make_flora_leaf_mat(btex + "farside/tex/blade0.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_emerald"] = _make_flora_leaf_mat(btex + "farside/tex/lettuce.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_wineweed"] = _make_flora_leaf_mat(btex + "farside/tex/wine0.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_drape"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/drape.albedo.webp", Color.WHITE, 0.22)
		_flora_mats["leaf_tankstrap"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/tankstrap.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_sporespike"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/sporespike.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_coral"] = _make_flora_leaf_mat(btex + "farside/tex/coral0.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_eelgrass"] = _make_flora_leaf_mat(btex + "farside/tex/eelgrass.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_horsetail"] = _make_flora_leaf_mat(btex + "crook/tex/horsetail.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_rosette"] = _make_flora_leaf_mat(btex + "crook/tex/rosette.albedo.webp", Color.WHITE, 0.26)

		_veilcomb_mat = _make_flora_bark_mat(
			btex + "veiledmountains/tex/organic.veilcomb.albedo.webp",
			btex + "veiledmountains/tex/organic.veilcomb.normal.webp",
			btex + "veiledmountains/tex/organic.veilcomb.rough.webp",
			0.84
		)
		_veilcomb_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_veilcomb_mat.emission_enabled = false
		_veilcomb_mat.emission = Color(0.32, 0.78, 0.68)
		_veilcomb_mat.emission_energy_multiplier = 0.0
		_flora_mats["veilcomb_pbr"] = _veilcomb_mat

		# 3. Geological & Ruin Landform 1K-PBR Materials
		_mats["flora_vcol"] = _flora_mats["bark_mossy"]
		_mats["loess_earth"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.76, 0.66, 0.48), 0.88, 0.0, Vector3(0.32, 0.32, 0.32), true)
		_mats["megabreccia"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.52, 0.50, 0.48), 0.86, 0.0, Vector3(0.26, 0.26, 0.26), true)
		_mats["hex_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.polygonal", tf, Color(0.32, 0.34, 0.37), 0.84, 0.0, Vector3(0.34, 0.34, 0.34), true)
		_mats["moss_turf"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tf, Color(0.34, 0.50, 0.26), 0.90, 0.0, Vector3(0.38, 0.38, 0.38), true)
		_mats["cedar_bark"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.48, 0.33, 0.22), 0.86, 0.0, Vector3(0.50, 0.50, 0.50), true)
		_mats["charred_bark"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.20, 0.18, 0.16), 0.90, 0.0, Vector3(0.52, 0.52, 0.52), true)
		_mats["spray_coral"] = OhSereneFauna.make_pbr(lib + "rock.marble.white", tf, Color(0.88, 0.80, 0.82), 0.84, 0.0, Vector3(0.48, 0.48, 0.48), true)
		_mats["nephrite_jade"] = _make_webp_triplanar_pbr(btex + "crook/tex/rock.nephrite", Color(0.36, 0.68, 0.54), 0.82, 0.0, 0.42)
		_mats["travertine"] = _make_webp_triplanar_pbr(btex + "crook/tex/rimstone.lip", Color(0.86, 0.72, 0.58), 0.85, 0.0, 0.40)
		_mats["snow_collar"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.84, 0.89, 0.92), 0.84, 0.0, Vector3(0.42, 0.42, 0.42), true)
		_mats["kanopi_concrete"] = _make_webp_triplanar_pbr(btex + "veiledmountains/tex/ancient.concrete", Color(0.84, 0.85, 0.82), 0.84, 0.0, 0.22)
		_mats["verdigris_bronze"] = _make_webp_triplanar_pbr(btex + "veiledmountains/tex/ancient.bronze", Color(0.42, 0.72, 0.60), 0.80, 0.22, 0.42)

		for mk: String in _mats.keys():
			if _mats[mk] is StandardMaterial3D:
				var sm := _mats[mk] as StandardMaterial3D
				sm.roughness = maxf(sm.roughness, 0.78)
				sm.emission_enabled = false
				sm.clearcoat_enabled = false
				if sm.metallic < 0.1:
					sm.metallic_specular = 0.12

		_clast_mesh = OrganicLoft.build_bevelled_rock_mesh(
			Vector3(0.82, 0.36, 0.66), 0.11, _mats["megabreccia"] as Material, 9211, 12, 8
		)
		_fauna = WrFauna.new()
		_fauna.ensure_materials(repo, tf)

	if not _flora_protos_by_biome.has(biome_id):
		_flora_protos_by_biome[biome_id] = WrSharedFlora.build_biome_prototypes(biome_id, _flora_mats)

	var want_kits: Array = STATION_KITS.get(biome_id + "/" + station_id, [])
	var want_sig := ",".join(want_kits)
	if _loaded_biome_kits_id != want_sig:
		_free_loaded_kits()
		for kn: String in want_kits:
			_active_kits[kn] = KitPbrHydrator.load_hydrated_kit(kn, repo, tf, _kit_mat_cache)
		_loaded_biome_kits_id = want_sig


func set_season(season_str: String) -> void:
	var s := season_str.strip_edges().to_lower()
	if not SEASON_MODES.has(s):
		s = "autumn"
	_active_season = s
	if _larch_season_mat != null:
		_larch_season_mat.albedo_color = SEASON_TINTS[s] as Color
	var smode := int(SEASON_MODES[s])
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("season_mode", smode)
	if not last_stats.is_empty():
		last_stats["season"] = _active_season
		last_stats["season_mode"] = smode


func set_tsunami_drawdown(drawdown_m: float) -> void:
	_drawdown_m = clampf(drawdown_m, 0.0, 22.0)
	for mi: MeshInstance3D in _sea_water_nodes:
		if mi != null and is_instance_valid(mi):
			var ry := float(mi.get_meta("rest_water_y", 0.0))
			mi.position.y = ry - _drawdown_m
	if _drawdown_float_rod != null and is_instance_valid(_drawdown_float_rod):
		var rod_ry := float(_drawdown_float_rod.get_meta("rest_y", _drawdown_float_rod.position.y))
		_drawdown_float_rod.position.y = rod_ry - minf(_drawdown_m * 0.16, 2.10)
	if not last_stats.is_empty():
		last_stats["drawdown_m"] = _drawdown_m
		last_stats["sea_level_offset_m"] = -_drawdown_m
		if _drawdown_float_rod != null and is_instance_valid(_drawdown_float_rod):
			last_stats["float_rod_y"] = _drawdown_float_rod.position.y


func set_veil_mode(mode_str: String) -> void:
	var m := mode_str.strip_edges().to_lower()
	if not m in ["veil", "sunbreak", "deep_hush"]:
		m = "veil"
	_active_veil_mode = m
	_apply_veil_fog_policy()
	if not last_stats.is_empty():
		last_stats["veil_mode"] = _active_veil_mode


func _apply_veil_fog_policy() -> void:
	var host := get_parent()
	if host == null:
		return
	var sky_n: Variant = host.get("sky")
	if sky_n == null or not (sky_n.get("env") is Environment):
		return
	var env := sky_n.get("env") as Environment
	env.volumetric_fog_enabled = false
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	if _active_biome == "veiledmountains":
		# Omnipresent mist mandate (`PLAN.md` §1): even `"sunbreak"` retains `>= 0.00028` valley mist!
		var fd := 0.00048
		if _active_veil_mode == "sunbreak":
			fd = 0.00028
		elif _active_veil_mode == "deep_hush":
			fd = 0.00055
		env.fog_density = fd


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
	var far_root := get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var bind_info := _bind_ground_and_water(biome_id, station_id, bmode, smode, world_root, far_root, sampler)

	var protos_b: Dictionary = _flora_protos_by_biome[biome_id] as Dictionary
	var avoid_2d: Array = []
	var lf_stats := WrLandformsAndCulture.build_station_landforms_and_culture(
		_wr_root, biome_id, station_id, sampler, _mats, protos_b, _pool_water_mat, _active_kits, avoid_2d
	)
	_drawdown_float_rod = lf_stats.get("drawdown_float_rod") as Node3D

	var hero_cam := curated_hero_override(biome_id, station_id, sampler)
	if hero_cam.has("eye"):
		var heye: Vector3 = hero_cam["eye"]
		avoid_2d.append(Vector3(heye.x, heye.z, 15.0))

	var micro_clasts := _scatter_micro_clasts(biome_id, station_id, sampler, avoid_2d)
	var fl_stats := WrSharedFlora.scatter_regional_flora(
		_wr_root, biome_id, station_id, sampler, protos_b, avoid_2d
	)
	var vc_positions: Array = []
	for hp: Variant in (lf_stats.get("hero_veilcomb_positions", []) as Array):
		vc_positions.append(hp)
	for fp: Variant in (fl_stats.get("veilcomb_positions", []) as Array):
		vc_positions.append(fp)
	_index_seedchimney_sway_and_veilcomb_lights(biome_id, vc_positions)

	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_wr_root, biome_id, station_id, sampler)
	var hz_added := _register_hazards(biome_id, station_id, sampler, hazard_world)

	var max_water_y := float(bind_info["max_water_y"])
	for ch_w: Node in _wr_root.find_children("*", "MeshInstance3D", true, false):
		var mi_w := ch_w as MeshInstance3D
		if mi_w != null and bool(mi_w.get_meta("is_waterfall", false)):
			max_water_y = maxf(max_water_y, float(mi_w.get_meta("lip_y", -1e9)))

	set_season(_active_season)
	if biome_id == "veiledmountains":
		_apply_veil_fog_policy()
	_sync_clock()

	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"season": _active_season,
		"season_mode": int(SEASON_MODES[_active_season]),
		"veil_mode": _active_veil_mode,
		"drawdown_m": _drawdown_m,
		"sea_level_offset_m": -_drawdown_m,
		"float_rod_y": _drawdown_float_rod.position.y if _drawdown_float_rod != null else 0.0,
		"ground_upgraded": int(bind_info["upgraded"]),
		"max_water_y": max_water_y,
		"micro_clasts": micro_clasts,
		"hero_landforms": int(lf_stats["hero_landforms"]),
		"waterfalls_built": int(lf_stats["waterfalls_built"]),
		"warning_stelae": int(lf_stats["warning_stelae"]),
		"spraycoral_heads": int(lf_stats["spraycoral_heads"]),
		"rimstone_pool_ys": lf_stats["rimstone_pool_ys"],
		"hearthring_wells": int(lf_stats["hearthring_wells"]),
		"nurse_logs": int(lf_stats["nurse_logs"]),
		"chasm_spans": int(lf_stats["chasm_spans"]),
		"oculus_built": int(lf_stats["oculus_built"]),
		"oculus_diameter_m": float(lf_stats["oculus_diameter_m"]),
		"min_building_y": float(lf_stats["min_building_y"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"shared_species_present": int(fl_stats["shared_species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"trimline_tree_violations": int(fl_stats["trimline_tree_violations"]),
		"trimline_sponge_violations": int(fl_stats["trimline_sponge_violations"]),
		"aspect_larch_ratio": float(fl_stats["aspect_larch_ratio"]),
		"gale_align_ratio": float(fl_stats["gale_align_ratio"]),
		"seedchimney_west": int(fl_stats["seedchimney_west"]),
		"seedchimney_east": int(fl_stats["seedchimney_east"]),
		"seedchimney_sway_ratio": float(fl_stats["seedchimney_sway_ratio"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"chordmoth_east_violations": int(fn_stats["chordmoth_east_violations"]),
		"veilcomb_lights": _veilcomb_lights.size(),
		"hazards_added": hz_added,
	}
	print("wr_region_look (%s/%s): %d landforms, %d falls, %d flora (%d sp, %d shared), %d fauna (%d hex), %d bldgs, %d trade, %d hazards" % [
		biome_id, station_id, int(last_stats["hero_landforms"]), int(last_stats["waterfalls_built"]),
		int(last_stats["total_flora"]), int(last_stats["species_present"]), int(last_stats["shared_species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]),
		int(last_stats["buildings_placed"]), int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(
	biome_id: String,
	station_id: String,
	bmode: int,
	smode: int,
	world_root: Node3D,
	far_root: Node3D,
	sampler: RefCounted
) -> Dictionary:
	var upgraded := 0
	var max_water_y := -1e9
	var is_surf_coast := (biome_id == "farside" and station_id in ["farport", "strand"]) or (biome_id == "crook" and station_id == "shore")
	var shal_c := OrganicLoft.srgb(0.18, 0.44, 0.46) if biome_id in ["crook", "veiledmountains"] else OrganicLoft.srgb(0.16, 0.38, 0.42)
	var deep_c := OrganicLoft.srgb(0.05, 0.19, 0.26) if is_surf_coast else (OrganicLoft.srgb(0.07, 0.25, 0.24) if biome_id in ["crook", "veiledmountains"] else OrganicLoft.srgb(0.06, 0.20, 0.24))
	_water_mat = OrganicLoft.make_depth_feathered_water_material(shal_c, deep_c, 0.085 if is_surf_coast else 0.05, Vector2(0.05, 0.04))
	_pool_water_mat = OrganicLoft.make_depth_feathered_water_material(OrganicLoft.srgb(0.22, 0.54, 0.48), OrganicLoft.srgb(0.08, 0.32, 0.30), 0.035, Vector2(0.02, 0.03))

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
				mi.material_override = _water_mat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, _water_mat)
					var wbb := mi.global_transform * mi.mesh.get_aabb()
					max_water_y = maxf(max_water_y, wbb.position.y + wbb.size.y)
				if not mi.has_meta("rest_water_y"):
					mi.set_meta("rest_water_y", mi.position.y)
				if biome_id == "crook" and station_id == "shore":
					_sea_water_nodes.append(mi)
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = WR_GROUND_SHADER
			sm.set_shader_parameter("biome_mode", bmode)
			sm.set_shader_parameter("station_mode", smode)
			sm.set_shader_parameter("season_mode", int(SEASON_MODES.get(_active_season, 0)))
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["s0", "s1", "s2", "s3", "s4"]:
				var ts: Dictionary = _tex_sets[sk]
				sm.set_shader_parameter(sk + "_alb", ts["alb"])
				sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
				sm.set_shader_parameter(sk + "_rgh", ts["rgh"])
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
	var rng := KRand.Stream.new(0x5752434C + (biome_id + "/" + station_id).hash())
	var target := 210 if biome_id in ["wouterwall", "crook"] else 160
	var xforms: Array[Transform3D] = []
	for _i: int in range(target * 4):
		if xforms.size() >= target:
			break
		var px := (rng.next() * 2.0 - 1.0) * 238.0
		var pz := (rng.next() * 2.0 - 1.0) * 238.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.16:
			continue
		var hit_av := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.72:
				hit_av = true
				break
		if hit_av:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		var sc := 0.55 + 0.90 * rng.next()
		xforms.append(WrSharedFlora.grounded_xform(px, py - 0.11 * sc, pz, nrm, rng.next() * TAU, sc, 0.78))

	if xforms.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _clast_mesh
	mm.instance_count = xforms.size()
	for idx: int in range(xforms.size()):
		mm.set_instance_transform(idx, xforms[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "WrBevelledGroundClasts"
	mmi.multimesh = mm
	_wr_root.add_child(mmi)
	return xforms.size()


func _index_seedchimney_sway_and_veilcomb_lights(biome_id: String, veilcomb_positions: Array) -> void:
	for ch: Node in _wr_root.find_children("WrFlora_seedchimney_*", "MultiMeshInstance3D", true, false):
		var mmi := ch as MultiMeshInstance3D
		if mmi != null and mmi.multimesh != null and mmi.has_meta("rest_xforms"):
			var rest_xforms: Array = mmi.get_meta("rest_xforms")
			var live_xforms: Array = mmi.get_meta("live_xforms")
			_seedchimney_mmis.append({"mmi": mmi, "rest": rest_xforms, "live": live_xforms})

	if biome_id == "veiledmountains":
		var n_lt := mini(6, veilcomb_positions.size())
		for li: int in range(n_lt):
			var lp: Vector3 = veilcomb_positions[li]
			var ol := OmniLight3D.new()
			ol.name = "WrVeilcombNocturnalGlimmer_%d" % li
			ol.position = lp
			ol.light_color = Color(0.36, 0.86, 0.74)
			ol.omni_range = 10.5
			ol.omni_attenuation = 1.25
			ol.light_energy = 0.0
			ol.visible = false
			_wr_root.add_child(ol)
			_veilcomb_lights.append(ol)


func _register_hazards(biome_id: String, station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var specs: Array = []
	match biome_id:
		"wouterwall":
			specs = [
				["wow_%s_scarp_fall" % station_id, 0.0, -28.0, "slip", 42.0, 0.42],
				["wow_%s_high_wind_chill" % station_id, 18.0, 24.0, "cold", 85.0, 0.38],
			]
		"farside":
			specs = [
				["fs_%s_tsunami_surge_bench" % station_id, 0.0, -54.0, "drown", 48.0, 0.52],
				["fs_%s_kelp_kiln_fumes" % station_id, -24.0, 32.0, "gas", 22.0, 0.34],
			]
		"crook":
			specs = [
				["ck_%s_trimline_surf_wash" % station_id, -18.0, -36.0, "slip", 44.0, 0.44],
				["ck_%s_skarn_or_hush_chill" % station_id, 42.0, 12.0, "cold", 64.0, 0.36],
			]
		"veiledmountains":
			specs = [
				["vm_%s_sporespike_flash" % station_id, -18.0, -22.0, "poison", 28.0, 0.46],
				["vm_%s_cataract_spray_slip" % station_id, -12.0, 0.0, "slip", 36.0, 0.42],
			]
	var added := 0
	for sp_h: Array in specs:
		var hid := str(sp_h[0])
		var hx := float(sp_h[1])
		var hz := float(sp_h[2])
		var hy := float(sampler.call("terrain_h", hx, hz))
		hz_set.call("add", KHazard.record(hid, [hx, hy, hz], {"kind": str(sp_h[3]), "radius": float(sp_h[4]), "dose": float(sp_h[5])}))
		_hazard_ids.append(hid)
		added += 1
	return added


func _sync_clock() -> void:
	var host := get_parent()
	var hr := 14.4
	if host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null and sky_n.get("hour") != null:
			hr = float(sky_n.get("hour"))
		elif host.get("current_hour") != null:
			hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.06) / 0.20, 0.0, 1.0)
	var deep_night_k := clampf((-sun_alt - 0.06) / 0.18, 0.0, 1.0)

	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("night_k", night_k)

	# Negative-paired nocturnal-only `veilcomb` spore-glimmer ONLY on `veiledmountains` (`0.0` by day; `0.0` on other 3 biomes!)
	var vc_on := (_active_biome == "veiledmountains") and (deep_night_k > 0.04)
	if _veilcomb_mat != null:
		_veilcomb_mat.emission_enabled = vc_on
		_veilcomb_mat.emission_energy_multiplier = 0.92 * deep_night_k if vc_on else 0.0
	for ol: OmniLight3D in _veilcomb_lights:
		if ol != null and is_instance_valid(ol):
			ol.visible = vc_on
			ol.light_energy = 0.72 * deep_night_k if vc_on else 0.0

	if _active_biome == "veiledmountains":
		_apply_veil_fog_policy()


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_sway_clock += dt
	# Physical wind sway across 100% of `seedchimney` stalks both west & east of Great Hush (`x = +95 m`)!
	for rec: Dictionary in _seedchimney_mmis:
		var mmi := rec["mmi"] as MultiMeshInstance3D
		if mmi == null or not is_instance_valid(mmi) or mmi.multimesh == null:
			continue
		var rest_arr: Array = rec["rest"]
		var live_arr: Array = rec["live"]
		var mm := mmi.multimesh
		for i: int in range(rest_arr.size()):
			var rxf: Transform3D = rest_arr[i]
			var ph := rxf.origin.x * 0.13 + rxf.origin.z * 0.09
			var ang := 0.065 * sin(_sway_clock * 2.1 + ph)
			var xf_new := Transform3D(Basis(Vector3.FORWARD, ang) * rxf.basis, rxf.origin)
			mm.set_instance_transform(i, xf_new)
			live_arr[i] = xf_new
	if _fauna != null:
		var hv: int = int(_fauna.step_fauna(dt))
		if not last_stats.is_empty():
			last_stats["chordmoth_east_violations"] = maxi(int(last_stats.get("chordmoth_east_violations", 0)), hv)
	_sync_clock()
