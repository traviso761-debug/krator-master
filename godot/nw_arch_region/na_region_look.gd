extends Node3D
## Unified Godot-Native 1K-PBR Regional Look Pass for the Coherent NW Ultramafic-Serpentinite-
## Surtseyan-Foredeep Biogeological Region (`godot/nw_arch_region/na_region_look.gd`):
##   1. `arch` (`confluence`, `dome`, `barrens`, `sound`, `cove`, `lakes`) — Nernst proton-gradient
##      curtain, serpentinite mullions, garnierite lavakas, Lost-City stacks, +76 m Arcoforte & 14.3 m macrotide
##   2. `steaming-seamounts` (`coast`, `caldera`, `laze-shoal`) — black-sand pillow-lava tide pools,
##      +70 m palagonite tuff-ring refuge, warm `ash_brooder` sand, Krakatoan sulphur caldera, HCl laze plumes
##   3. `drownlands` (`shoal`, `bar`, `drowned`, `skerry`) — 4:1 serpentinite skerries, -84 m Ark-Ward
##      trench, -9.5 m ghost-tsunami drawdown, +48.0 m trimline, coal-measure snaggrove/visoroyster lagoon
##   4. `arcflow` (`klint`, `koski`, `seep`, `neva`, `auger`) — 55 m kukersite Klint falls, zebra-cumulate
##      koski & amber potholes, Jumala-Tuli H2/CH4 cold-flames, raha-maak Carnelian islands & rotating
##      28 m 3-legged Ancient `ecof_soil_auger` Terra-Doser Rig.
## Strictly `0` ecological bioluminescence day or night (`0` fog emission energy at all hours!).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")
const NaLandformsAndCulture := preload("res://nw_arch_region/na_landforms_and_culture.gd")
const NaFauna := preload("res://nw_arch_region/na_fauna.gd")
const NA_GROUND_SHADER := preload("res://shaders/nw_arch_region_ground.gdshader")

const BIOME_MODES: Dictionary = {
	"arch": 0,
	"steaming-seamounts": 1,
	"drownlands": 2,
	"arcflow": 3,
}

const STATION_MODES: Dictionary = {
	"arch/confluence": 0, "arch/dome": 1, "arch/barrens": 2, "arch/sound": 3, "arch/cove": 4, "arch/lakes": 5,
	"steaming-seamounts/coast": 0, "steaming-seamounts/caldera": 1, "steaming-seamounts/laze-shoal": 2,
	"drownlands/shoal": 0, "drownlands/bar": 1, "drownlands/drowned": 2, "drownlands/skerry": 3,
	"arcflow/klint": 0, "arcflow/koski": 1, "arcflow/seep": 2, "arcflow/neva": 3, "arcflow/auger": 4,
}

const STATION_KITS: Dictionary = {
	"arch/confluence": ["shore-kin"],
	"arch/dome": ["shore-kin"],
	"arch/barrens": ["shore-kin"],
	"arch/sound": ["shore-kin"],
	"arch/cove": ["arcoforte", "shore-kin"],
	"arch/lakes": ["shore-kin"],
	"steaming-seamounts/coast": ["shore-kin"],
	"steaming-seamounts/caldera": ["eternian"],
	"steaming-seamounts/laze-shoal": [],
	"drownlands/shoal": [],
	"drownlands/bar": ["hueru-kuran"],
	"drownlands/drowned": [],
	"drownlands/skerry": [],
	"arcflow/klint": ["kulanewa"],
	"arcflow/koski": ["kulanewa"],
	"arcflow/seep": ["kulanewa"],
	"arcflow/neva": ["kulanewa"],
	"arcflow/auger": ["kulanewa"],
}

var _na_root: Node3D = null
var _assets_ready: bool = false
var _loaded_kits_sig: String = ""
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _flora_mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _active_kits: Dictionary = {}
var _embedded_packs: Dictionary = {}
var _flora_protos_by_biome: Dictionary = {}
var _clast_mesh: Mesh = null
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _pool_water_mat: ShaderMaterial = null
var _sea_water_nodes: Array[MeshInstance3D] = []
var _abiotic_flames: Array = []
var _floating_vessels: Array = []
var _auger_bit: Node3D = null

var _active_biome: String = ""
var _active_station: String = ""
var _sea_offset_m: float = 0.0
var _cove_tide_m: float = 0.0
var _tsunami_phase: String = "calm"
var _drown_surge_state: String = "mean"
var _dusk_mode: bool = false
var _clock: float = 0.0
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "NwArchRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return BIOME_MODES.has(biome_id)


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"arch/confluence": [Vector2(62.0, -28.0), 9.5, Vector2(12.0, 4.0), 1.5],
		"arch/dome": [Vector2(38.0, 46.0), 10.0, Vector2(-12.0, 6.0), 2.0],
		"arch/barrens": [Vector2(-14.0, -4.0), 11.5, Vector2(-56.0, -42.0), 4.5],
		"arch/sound": [Vector2(-46.0, 24.0), 9.5, Vector2(4.0, -28.0), 3.5],
		"arch/cove": [Vector2(-52.0, 44.0), 12.5, Vector2(26.0, -20.0), 17.5],
		"arch/lakes": [Vector2(48.0, -36.0), 11.0, Vector2(-4.0, 2.0), 2.5],
		"steaming-seamounts/coast": [Vector2(-44.0, 14.0), 7.5, Vector2(14.0, -14.0), 2.0],
		"steaming-seamounts/caldera": [Vector2(-48.0, -56.0), 18.5, Vector2(4.0, 26.0), 5.0],
		"steaming-seamounts/laze-shoal": [Vector2(44.0, 26.0), 11.5, Vector2(-10.0, -16.0), 2.5],
		"drownlands/shoal": [Vector2(-52.0, -22.0), 10.5, Vector2(8.0, 2.0), 1.5],
		"drownlands/bar": [Vector2(34.0, 44.0), 14.5, Vector2(-8.0, -2.0), 6.5],
		"drownlands/drowned": [Vector2(-38.0, -34.0), 7.2, Vector2(10.0, 6.0), 3.0],
		"drownlands/skerry": [Vector2(-154.0, 78.0), 52.0, Vector2(-68.0, 28.0), 18.0],
		"arcflow/klint": [Vector2(20.0, 48.0), 8.2, Vector2(-2.0, -22.0), 18.5],
		"arcflow/koski": [Vector2(54.0, 22.0), 9.0, Vector2(-12.0, -6.0), 3.5],
		"arcflow/seep": [Vector2(-32.0, 44.0), 9.0, Vector2(0.0, -6.0), 6.0],
		"arcflow/neva": [Vector2(-26.0, -52.0), 8.5, Vector2(12.0, 4.0), 3.5],
		"arcflow/auger": [Vector2(18.0, -64.0), 11.5, Vector2(58.0, -22.0), 9.5],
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
	_abiotic_flames.clear()
	_floating_vessels.clear()
	_auger_bit = null
	_sea_offset_m = 0.0
	_cove_tide_m = 0.0
	_tsunami_phase = "calm"
	_drown_surge_state = "mean"
	_dusk_mode = false
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _na_root != null and is_instance_valid(_na_root):
		if _na_root.get_parent() != null:
			_na_root.get_parent().remove_child(_na_root)
		_na_root.free()
	_na_root = Node3D.new()
	_na_root.name = "NwArchRegionActiveRoot"
	add_child(_na_root)


func _free_loaded_kits() -> void:
	for kname: Variant in _active_kits.keys():
		if _active_kits[kname] is Dictionary:
			KitPbrHydrator.free_kit_dict(_active_kits[kname] as Dictionary)
	_active_kits.clear()
	_loaded_kits_sig = ""


func _free_embedded_packs() -> void:
	for pname: Variant in _embedded_packs.keys():
		if _embedded_packs[pname] is Dictionary:
			KitPbrHydrator.free_kit_dict(_embedded_packs[pname] as Dictionary)
	_embedded_packs.clear()


func _exit_tree() -> void:
	_free_loaded_kits()
	_free_embedded_packs()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_loaded_kits()
		_free_embedded_packs()


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func _make_flora_bark_mat(alb_abs: String, nrm_abs: String, rgh_abs: String = "", rough_val: float = 0.87) -> StandardMaterial3D:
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
	m.roughness = maxf(rough_val, 0.84)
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
	m.backlight = Color(0.18, 0.22, 0.16)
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
	m.roughness = maxf(rough_val, 0.78)
	m.metallic = metal_val
	m.metallic_specular = 0.12 if metal_val < 0.1 else 0.28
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
	var tf := Callable(self, "_tex")

	if not _assets_ready:
		_assets_ready = true
		# 1. 5 Unified Regional Ground Shader 1K-PBR Slots (`s0..s4`)
		_tex_sets["s0"] = {
			"alb": _tex(btex + "drownlands/tex/serpRock.albedo.webp"),
			"nrm": _tex(btex + "drownlands/tex/serpRock.normal.webp"),
			"rgh": _tex(btex + "drownlands/tex/serpRock.rough.webp"),
		}
		_tex_sets["s1"] = {
			"alb": _tex(btex + "drownlands/tex/brucite.albedo.webp"),
			"nrm": _tex(btex + "drownlands/tex/brucite.normal.webp"),
			"rgh": _tex(btex + "drownlands/tex/brucite.rough.webp"),
		}
		_tex_sets["s2"] = {
			"alb": _tex(lib + "rock.laterite/albedo.jpg"),
			"nrm": _tex(lib + "rock.laterite/normal.jpg"),
			"rgh": _tex(lib + "rock.laterite/roughness.png"),
		}
		_tex_sets["s3"] = {
			"alb": _tex(btex + "drownlands/tex/coalRock.albedo.webp"),
			"nrm": _tex(btex + "drownlands/tex/coalRock.normal.webp"),
			"rgh": _tex(btex + "drownlands/tex/coalRock.rough.webp"),
		}
		_tex_sets["s4"] = {
			"alb": _tex(lib + "bark.mossy/albedo.jpg"),
			"nrm": _tex(lib + "bark.mossy/normal.jpg"),
			"rgh": _tex(lib + "bark.mossy/roughness.png"),
		}

		# 2. Bespoke 1K-PBR Botanical Bark, Tealsap, Brucite, Sponge & Carnelian Chitin Materials (`0` emission!)
		var nrm_ara := lib + "bark.araucaria/normal.jpg"
		var rgh_ara := lib + "bark.araucaria/roughness.png"
		var nrm_man := lib + "bark.mangrove/normal.jpg"
		var rgh_man := lib + "bark.mangrove/roughness.png"
		_flora_mats["bark_araucaria"] = _make_flora_bark_mat(btex + "arch/tex/araucariaBark.albedo.webp", nrm_ara, rgh_ara, 0.87)
		_flora_mats["bark_mangrove"] = _make_flora_bark_mat(btex + "arch/tex/mangroveBark.albedo.webp", nrm_man, rgh_man, 0.87)
		_flora_mats["bark_paperbark"] = _make_flora_bark_mat(btex + "arch/tex/paperbark.albedo.webp", lib + "bark.paperbark/normal.jpg", lib + "bark.paperbark/roughness.png", 0.88)
		_flora_mats["bark_tealsap"] = _make_flora_bark_mat(lib + "bark.mangrove.tealsap/albedo.jpg", lib + "bark.mangrove.tealsap/normal.jpg", lib + "bark.mangrove.tealsap/roughness.png", 0.85)
		_flora_mats["bark_tealsap"].backlight_enabled = true
		_flora_mats["bark_tealsap"].backlight = Color(0.08, 0.24, 0.22)
		_flora_mats["bark_brucite"] = _make_flora_bark_mat(btex + "drownlands/tex/brucite.albedo.webp", btex + "drownlands/tex/brucite.normal.webp", btex + "drownlands/tex/brucite.rough.webp", 0.86)
		_flora_mats["bark_sponge"] = _make_flora_bark_mat(btex + "drownlands/tex/sponge.albedo.webp", btex + "drownlands/tex/sponge.normal.webp", btex + "drownlands/tex/sponge.rough.webp", 0.89)
		_flora_mats["bark_kelp"] = _make_flora_bark_mat(lib + "bark.kelp.stipe/albedo.jpg", lib + "bark.kelp.stipe/normal.jpg", lib + "bark.kelp.stipe/roughness.png", 0.85)
		_flora_mats["bark_birch"] = _make_flora_bark_mat(lib + "bark.birch/albedo.jpg", lib + "bark.birch/normal.jpg", lib + "bark.birch/roughness.png", 0.86)
		_flora_mats["bark_alder"] = _make_flora_bark_mat(lib + "bark.alder.lichen/albedo.jpg", lib + "bark.alder.lichen/normal.jpg", lib + "bark.alder.lichen/roughness.png", 0.88)
		_flora_mats["bark_spruce"] = _make_flora_bark_mat(lib + "bark.spruce/albedo.jpg", lib + "bark.spruce/normal.jpg", lib + "bark.spruce/roughness.png", 0.88)
		_flora_mats["bark_carnelian_chitin"] = _make_flora_bark_mat(btex + "arcflow/tex/carnelian.chitin.albedo.webp", btex + "arcflow/tex/carnelian.chitin.normal.webp", btex + "arcflow/tex/carnelian.chitin.rough.webp", 0.85)
		_flora_mats["bark_carnelian_ruby"] = _make_flora_bark_mat(btex + "arcflow/tex/carnelian.ruby.albedo.webp", btex + "arcflow/tex/carnelian.ruby.normal.webp", btex + "arcflow/tex/carnelian.ruby.rough.webp", 0.84)
		_flora_mats["bark_carnelian_ruby"].backlight_enabled = true
		_flora_mats["bark_carnelian_ruby"].backlight = Color(0.26, 0.05, 0.08)
		_flora_mats["bark_carnelian_chalcedony"] = _make_flora_bark_mat(btex + "arcflow/tex/carnelian.chalcedony.albedo.webp", btex + "arcflow/tex/carnelian.chalcedony.normal.webp", btex + "arcflow/tex/carnelian.chalcedony.rough.webp", 0.84)

		# 3. Bespoke Alpha-Cutout Botanical Foliage Atlases (`(cols_n, rows_n)` verified visually!)
		_flora_mats["leaf_pandan"] = _make_flora_leaf_mat(btex + "arch/tex/pandanStrap.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_mangrove"] = _make_flora_leaf_mat(btex + "drownlands/tex/mangroveLeaf.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_coppice"] = _make_flora_leaf_mat(btex + "drownlands/tex/coppiceLeaf.albedo.webp", Color.WHITE, 0.28)
		_flora_mats["leaf_fan"] = _make_flora_leaf_mat(btex + "drownlands/tex/fanCard.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_carnelian_fan"] = _make_flora_leaf_mat(btex + "drownlands/tex/fanCard.albedo.webp", Color(1.0, 0.88, 0.90), 0.26)
		_flora_mats["leaf_carnelian_fan"].backlight = Color(0.28, 0.06, 0.08)
		_flora_mats["leaf_kelp"] = _make_flora_leaf_mat(btex + "drownlands/tex/kelpBlade.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_seagrass"] = _make_flora_leaf_mat(btex + "drownlands/tex/seagrassBlade.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_wrack"] = _make_flora_leaf_mat(btex + "drownlands/tex/wrackCard.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_monkeycup"] = _make_flora_leaf_mat(lib + "card.carnivore.monkeycup/albedo.png", Color.WHITE, 0.28)
		_flora_mats["leaf_spruce"] = _make_flora_leaf_mat(btex + "arcflow/tex/spruce.albedo.webp", Color.WHITE, 0.22)
		_flora_mats["leaf_birch"] = _make_flora_leaf_mat(btex + "arcflow/tex/birch.albedo.webp", Color.WHITE, 0.14)
		_flora_mats["leaf_alder"] = _make_flora_leaf_mat(btex + "arcflow/tex/alder.albedo.webp", Color.WHITE, 0.18)
		_flora_mats["leaf_linden"] = _make_flora_leaf_mat(btex + "arcflow/tex/linden.albedo.webp", Color.WHITE, 0.18)
		_flora_mats["leaf_willow"] = _make_flora_leaf_mat(btex + "arcflow/tex/willow.albedo.webp", Color.WHITE, 0.18)
		_flora_mats["leaf_juniper"] = _make_flora_leaf_mat(btex + "arcflow/tex/juniper.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_fern"] = _make_flora_leaf_mat(btex + "arcflow/tex/fern.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_spleenwort"] = _make_flora_leaf_mat(btex + "arcflow/tex/spleenwort.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_sweetgale"] = _make_flora_leaf_mat(btex + "arcflow/tex/sweetgale.albedo.webp", Color.WHITE, 0.26)
		_flora_mats["leaf_sundew"] = _make_flora_leaf_mat(btex + "arcflow/tex/sundew.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_hepatica"] = _make_flora_leaf_mat(btex + "arcflow/tex/hepatica.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_woad"] = _make_flora_leaf_mat(btex + "arcflow/tex/woad.albedo.webp", Color.WHITE, 0.24)
		_flora_mats["leaf_reed"] = _make_flora_leaf_mat(btex + "arcflow/tex/reed.albedo.webp", Color.WHITE, 0.24)

		# 4. Geological Landforms, Trade Goods & Ancient Auger Rig 1K-PBR Materials
		_mats["serpentinite"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/serpRock", Color(0.54, 0.78, 0.66), 0.82, 0.0, 0.36)
		_mats["brucite"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/brucite", Color(0.92, 0.94, 0.95), 0.80, 0.0, 0.42)
		_mats["coal_rock"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/coalRock", Color(0.56, 0.56, 0.58), 0.84, 0.0, 0.38)
		_mats["nephrite"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/jadeRock", Color(0.42, 0.76, 0.60), 0.78, 0.0, 0.46)
		_mats["oyster"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/oyster", Color(0.88, 0.88, 0.86), 0.80, 0.0, 0.58)
		_mats["snag"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/snag", Color(0.90, 0.90, 0.88), 0.85, 0.0, 0.48)
		_mats["tealsap_bark"] = _make_webp_triplanar_pbr(btex + "drownlands/tex/tealsap", Color(0.68, 0.94, 0.90), 0.84, 0.0, 0.55)
		_mats["cumulate"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/rock.cumulate", Color(0.76, 0.74, 0.72), 0.82, 0.0, 0.34)
		_mats["tufa"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/stone.tufa", Color(0.90, 0.92, 0.92), 0.82, 0.0, 0.40)
		_mats["amber_gold"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/mineral.amber", Color(0.92, 0.64, 0.18), 0.76, 0.04, 0.75)
		_mats["bogore"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/mineral.bogore", Color(0.58, 0.36, 0.20), 0.82, 0.16, 0.55)
		_mats["ancient_ceramic"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/ancient.ceramic", Color(0.90, 0.90, 0.88), 0.80, 0.0, 0.34)
		_mats["ancient_bronze"] = _make_webp_triplanar_pbr(btex + "arcflow/tex/works.bronze", Color(0.56, 0.68, 0.56), 0.78, 0.28, 0.46)
		_mats["laterite"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.74, 0.30, 0.20), 0.86, 0.0, Vector3(0.35, 0.35, 0.35), true)
		_mats["garnierite"] = OhSereneFauna.make_pbr(lib + "rock.malachite", tf, Color(0.36, 0.82, 0.52), 0.80, 0.0, Vector3(0.42, 0.42, 0.42), true)
		_mats["basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.pillow", tf, Color(0.30, 0.31, 0.34), 0.85, 0.0, Vector3(0.38, 0.38, 0.38), true)
		_mats["palagonite"] = OhSereneFauna.make_pbr(lib + "rock.palagonite", tf, Color(0.76, 0.58, 0.30), 0.85, 0.0, Vector3(0.36, 0.36, 0.36), true)
		_mats["sulphur"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.88, 0.80, 0.24), 0.86, 0.0, Vector3(0.45, 0.45, 0.45), true)
		_mats["paktong_metal"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.72, 0.75, 0.73), 0.76, 0.36, Vector3(0.58, 0.58, 0.58), true)
		_mats["nernst_curtain"] = _make_flora_bark_mat(btex + "drownlands/tex/tealsap.albedo.webp", btex + "drownlands/tex/tealsap.normal.webp", btex + "drownlands/tex/tealsap.rough.webp", 0.84)
		(_mats["nernst_curtain"] as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		(_mats["nernst_curtain"] as StandardMaterial3D).backlight_enabled = true
		(_mats["nernst_curtain"] as StandardMaterial3D).backlight = Color(0.18, 0.18, 0.16)
		_mats["acid_water"] = OrganicLoft.make_depth_feathered_water_material(OrganicLoft.srgb(0.76, 0.34, 0.12), OrganicLoft.srgb(0.46, 0.16, 0.06), 0.04, Vector2(0.06, 0.02))
		_mats["far_canopy"] = _make_flora_bark_mat(lib + "bark.mossy/albedo.jpg", lib + "bark.mossy/normal.jpg", lib + "bark.mossy/roughness.png", 0.90)

		for mk: String in _mats.keys():
			if _mats[mk] is StandardMaterial3D:
				var sm := _mats[mk] as StandardMaterial3D
				sm.roughness = maxf(sm.roughness, 0.76)
				sm.emission_enabled = false
				sm.clearcoat_enabled = false

		_clast_mesh = OrganicLoft.build_bevelled_rock_mesh(
			Vector3(0.80, 0.36, 0.64), 0.11, _mats["serpentinite"] as Material, 9611, 10, 6
		)
		_fauna = NaFauna.new()
		_fauna.ensure_materials(repo, tf)

		# 5. Embedded-1K-PBR Maritime Vessel, Trailside & Station Rig Packs
		_embedded_packs["fb_vessels"] = KitPbrHydrator.load_embedded_pbr_glb("res://data/vehicles/fleetborn_deep_ward_vessels.glb", repo, tf, _kit_mat_cache)
		_embedded_packs["kl_vessels"] = KitPbrHydrator.load_embedded_pbr_glb("res://data/vehicles/kulanewa_watercraft.glb", repo, tf, _kit_mat_cache)
		_embedded_packs["dw_props"] = KitPbrHydrator.load_embedded_pbr_glb("res://data/props/fleetborn_drownlands_trailside_kit.glb", repo, tf, _kit_mat_cache)
		_embedded_packs["dw_retort"] = KitPbrHydrator.load_embedded_pbr_glb("res://data/stations/fleet_born/dw_sacrificial_nickel_ash_retort_rig.glb", repo, tf, _kit_mat_cache)
		_embedded_packs["fb_gong"] = KitPbrHydrator.load_embedded_pbr_glb("res://data/stations/fleet_born/fb_trench_hydrophone_tsunami_gong_rig.glb", repo, tf, _kit_mat_cache)

	if not _flora_protos_by_biome.has(biome_id):
		_flora_protos_by_biome[biome_id] = NaSharedFlora.build_all_species_prototypes(biome_id, _flora_mats)

	var want_kits: Array = STATION_KITS.get(biome_id + "/" + station_id, [])
	var want_sig := ",".join(want_kits)
	if _loaded_kits_sig != want_sig:
		_free_loaded_kits()
		for kn: String in want_kits:
			_active_kits[kn] = KitPbrHydrator.load_hydrated_kit(kn, repo, tf, _kit_mat_cache)
		_loaded_kits_sig = want_sig


func _apply_sea_level_offset(offset_m: float) -> void:
	_sea_offset_m = offset_m
	for mi: MeshInstance3D in _sea_water_nodes:
		if mi != null and is_instance_valid(mi):
			var ry := float(mi.get_meta("rest_water_y", 0.0))
			mi.position.y = ry + _sea_offset_m
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("tide_level_m", _sea_offset_m)
	for fv: Dictionary in _floating_vessels:
		var vn := fv["node"] as Node3D
		if vn == null or not is_instance_valid(vn):
			continue
		var target_wy := float(fv["base_water_y"]) + _sea_offset_m
		var eff_wy := maxf(target_wy, float(fv["bed_y"]) + 0.12)
		vn.position.y = eff_wy + float(fv["keel_off"]) - float(fv["draft_sink"])
	if not last_stats.is_empty():
		last_stats["sea_level_offset_m"] = _sea_offset_m


func set_cove_tide_m(tide_m: float) -> void:
	## Interactive 14.3 m macrotidal sweep on `arch/cove` (`-7.2 m` Great Ebb to `+7.1 m` Great Flood)!
	_cove_tide_m = clampf(tide_m, -7.2, 7.1)
	_apply_sea_level_offset(_cove_tide_m)
	if not last_stats.is_empty():
		last_stats["cove_tide_m"] = _cove_tide_m


func set_tsunami_phase(phase_str: String) -> void:
	## Interactive Surtseyan tsunami wave-train on `steaming-seamounts/coast`:
	## `"calm"` (`0.0 m`), `"drawdown"` (`-5.8 m`, exposing offshore Lost-City vents while perched pillow-lava
	## tide pools stay full!), `"crest"` (`+8.5 m` bore surging against the `+70 m` palagonite tuff-ring base!).
	var p := phase_str.strip_edges().to_lower()
	if not p in ["calm", "drawdown", "crest"]:
		p = "calm"
	_tsunami_phase = p
	var off := 0.0
	if p == "drawdown":
		off = -7.6
	elif p == "crest":
		off = 8.5
	_apply_sea_level_offset(off)
	if not last_stats.is_empty():
		last_stats["tsunami_phase"] = _tsunami_phase


func set_drown_surge_state(state_str: String) -> void:
	## Interactive Ghost-Tsunami / Bore sweep on `drownlands`:
	## `"mean"` (`0.0 m`), `"drawdown"` (`-9.5 m`, exposing subtidal `shoalkelp` & brucite pedestals while
	## Fleet-Born arks stay afloat in the `-84 m` Ark-Ward trench!), `"runup"` (`+11.0 m` storm/tsunami surge!).
	var s := state_str.strip_edges().to_lower()
	if not s in ["mean", "drawdown", "runup"]:
		s = "mean"
	_drown_surge_state = s
	var off := 0.0
	if s == "drawdown":
		off = -9.5
	elif s == "runup":
		off = 11.0
	_apply_sea_level_offset(off)
	if not last_stats.is_empty():
		last_stats["drown_surge_state"] = _drown_surge_state


func set_arcflow_dusk_mode(enabled: bool) -> void:
	## Switches `arcflow/seep` (or `arch` flame stations) between daylight (`14.5 h`) and deep blue twilight
	## (`18.45 h`) so the abiotic *Jumala-Tuli* / Chimaera `H2/CH4` cold-flames shine as navigable beacons
	## with strictly `0` ecological bioluminescence and `0` night-sky fog glow!
	_dusk_mode = enabled
	var host := get_parent()
	if host != null and host.has_method("set_hour"):
		host.call("set_hour", 18.45 if enabled else 14.5)
	elif host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null and sky_n.has_method("set_time_of_day"):
			sky_n.call("set_time_of_day", 18.45 if enabled else 14.5)
	_sync_clock()
	if not last_stats.is_empty():
		last_stats["dusk_mode"] = _dusk_mode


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
	var lf_stats := NaLandformsAndCulture.build_station_landforms_and_culture(
		_na_root, biome_id, station_id, sampler, _mats, _pool_water_mat, _active_kits, _embedded_packs, avoid_2d
	)
	_abiotic_flames = lf_stats.get("abiotic_flames", []) as Array
	_floating_vessels = lf_stats.get("floating_vessels", []) as Array
	_auger_bit = lf_stats.get("auger_bit") as Node3D

	# Clear `16.0 m` around the hero camera eye AFTER hero landforms so no random trunk blocks the view!
	var hero_cam := curated_hero_override(biome_id, station_id, sampler)
	if hero_cam.has("eye"):
		var heye: Vector3 = hero_cam["eye"]
		avoid_2d.append(Vector3(heye.x, heye.z, 16.0))

	var micro_clasts := _scatter_micro_clasts(biome_id, station_id, sampler, avoid_2d)
	var fl_stats := NaSharedFlora.populate_station_flora(
		_na_root, biome_id, station_id, sampler, protos_b, avoid_2d, _mats.get("far_canopy") as Material
	)
	var fn_stats: Dictionary = _fauna.populate_station_fauna(
		_na_root, biome_id, station_id, sampler, KitPbrHydrator.repo_root(), Callable(self, "_tex")
	)
	var hz_added := _register_hazards(biome_id, station_id, sampler, hazard_world)

	_enforce_zero_fog_glow()
	_sync_clock()

	var shared_present := 0
	var sp_counts: Dictionary = fl_stats["species_counts"]
	for sp_k: Variant in sp_counts.keys():
		if NaSharedFlora.SHARED_REGIONAL_SPECIES.has(str(sp_k)):
			shared_present += 1

	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"ground_upgraded": int(bind_info["upgraded"]),
		"max_water_y": float(bind_info["max_water_y"]),
		"sea_level_offset_m": _sea_offset_m,
		"cove_tide_m": _cove_tide_m,
		"tsunami_phase": _tsunami_phase,
		"drown_surge_state": _drown_surge_state,
		"dusk_mode": _dusk_mode,
		"micro_clasts": micro_clasts,
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"vessels_placed": int(lf_stats["vessels_placed"]),
		"brucite_stacks": int(lf_stats["brucite_stacks"]),
		"waterfalls_built": int(lf_stats["waterfalls_built"]),
		"sinter_pools_built": int(lf_stats["sinter_pools_built"]),
		"sinter_pool_min_y": float(lf_stats["sinter_pool_min_y"]),
		"snaggrove_trunks": int(lf_stats["snaggrove_trunks"]),
		"oyster_max_y": float(lf_stats["oyster_max_y"]),
		"perched_tide_pools": int(lf_stats["perched_tide_pools"]),
		"trade_goods_placed": int(lf_stats["trade_goods_placed"]),
		"abiotic_flames_count": _abiotic_flames.size(),
		"has_auger_rig": (_auger_bit != null),
		"total_flora": int(fl_stats["total_instances"]),
		"species_present": int(fl_stats["species_count"]),
		"shared_species_present": shared_present,
		"species_counts": sp_counts,
		"stages_present": int(fl_stats["stages_present"]),
		"stage_histogram": fl_stats["stage_histogram"],
		"far_canopy_count": int(fl_stats["far_canopy_count"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"native_clade_count": int(fn_stats["native_clade_count"]),
		"hexapod_ratio": float(fn_stats["hexapod_ratio"]),
		"native_clade_ratio": float(fn_stats["native_clade_ratio"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
	}
	print("na_region_look (%s/%s): %d flora (%d sp, %d shared, %d stages), %d stacks, %d falls, %d flames, %d bldgs, %d vessels, %d fauna (%d hex), %d trade, %d hazards" % [
		biome_id, station_id, int(last_stats["total_flora"]), int(last_stats["species_present"]),
		shared_present, int(last_stats["stages_present"]), int(last_stats["brucite_stacks"]),
		int(last_stats["waterfalls_built"]), int(last_stats["abiotic_flames_count"]),
		int(last_stats["buildings_placed"]), int(last_stats["vessels_placed"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]),
		int(last_stats["trade_goods_placed"]), hz_added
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
	var is_alkaline_turq := (biome_id == "arch" and station_id in ["confluence", "dome", "lakes"]) or (biome_id == "steaming-seamounts" and station_id == "caldera") or (biome_id == "arcflow" and station_id == "seep")
	var is_humic_bog := (biome_id == "arcflow" and station_id == "neva") or (biome_id == "drownlands" and station_id == "drowned")
	var shal_c := OrganicLoft.srgb(0.24, 0.64, 0.66) if is_alkaline_turq else (OrganicLoft.srgb(0.22, 0.28, 0.18) if is_humic_bog else OrganicLoft.srgb(0.14, 0.42, 0.44))
	var deep_c := OrganicLoft.srgb(0.08, 0.34, 0.38) if is_alkaline_turq else (OrganicLoft.srgb(0.08, 0.11, 0.08) if is_humic_bog else OrganicLoft.srgb(0.04, 0.17, 0.23))
	_water_mat = OrganicLoft.make_depth_feathered_water_material(shal_c, deep_c, 0.075, Vector2(0.05, 0.04))
	_pool_water_mat = OrganicLoft.make_depth_feathered_water_material(OrganicLoft.srgb(0.28, 0.68, 0.70), OrganicLoft.srgb(0.10, 0.38, 0.42), 0.032, Vector2(0.02, 0.02))

	var is_tidal_station := (
		(biome_id == "arch" and station_id in ["sound", "cove"])
		or biome_id in ["steaming-seamounts", "drownlands"]
	)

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
				if biome_id == "arcflow" and station_id == "seep":
					mi.visible = false
				mi.material_override = _water_mat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, _water_mat)
					var wbb := mi.global_transform * mi.mesh.get_aabb()
					max_water_y = maxf(max_water_y, wbb.position.y + wbb.size.y)
				if not mi.has_meta("rest_water_y"):
					mi.set_meta("rest_water_y", mi.position.y)
				if is_tidal_station:
					_sea_water_nodes.append(mi)
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = NA_GROUND_SHADER
			sm.set_shader_parameter("biome_mode", bmode)
			sm.set_shader_parameter("station_mode", smode)
			sm.set_shader_parameter("tide_level_m", _sea_offset_m)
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
	var rng := KRand.Stream.new(0x4E41434C + (biome_id + "/" + station_id).hash())
	var target := 190
	var xforms: Array[Transform3D] = []
	for _i: int in range(target * 4):
		if xforms.size() >= target:
			break
		var px := (float(rng.next()) * 2.0 - 1.0) * 226.0
		var pz := (float(rng.next()) * 2.0 - 1.0) * 226.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.18:
			continue
		var hit_av := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.72:
				hit_av = true
				break
		if hit_av:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
		var sc := 0.55 + 0.85 * float(rng.next())
		xforms.append(NaSharedFlora.grounded_xform(px, py - 0.14 * sc, pz, nrm, float(rng.next()) * TAU, sc, 0.72))

	if xforms.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _clast_mesh
	mm.instance_count = xforms.size()
	for idx: int in range(xforms.size()):
		mm.set_instance_transform(idx, xforms[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "NaBevelledGroundClasts"
	mmi.multimesh = mm
	_na_root.add_child(mmi)
	return xforms.size()


func _register_hazards(biome_id: String, station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var specs: Array = []
	match biome_id + "/" + station_id:
		"arch/confluence":
			specs = [
				["arch_conf_acid_mudpots", -42.0, 46.0, "heat", 18.0, 0.62],
				["arch_conf_chimaera_flame", -8.0, -24.0, "heat", 8.0, 0.45],
			]
		"arch/dome":
			specs = [
				["arch_dome_chimaera_trench", -18.0, -5.0, "heat", 16.0, 0.48],
				["arch_dome_alkaline_caustic", -8.0, 14.0, "poison", 18.0, 0.36],
			]
		"arch/barrens":
			specs = [
				["arch_barrens_lavaka_collapse", -58.0, -42.0, "slip", 28.0, 0.44],
				["arch_barrens_ni_dust", 12.0, -52.0, "poison", 34.0, 0.32],
			]
		"arch/sound":
			specs = [
				["arch_sound_co2_mofette", 56.0, 38.0, "gas", 16.0, 0.68],
				["arch_sound_gjar_undertow", 4.0, -22.0, "drown", 26.0, 0.46],
			]
		"arch/cove":
			specs = [
				["arch_cove_macrotidal_bore", 0.0, 28.0, "drown", 46.0, 0.52],
				["arch_cove_cliff_chimaera", 4.0, -54.0, "heat", 10.0, 0.42],
			]
		"arch/lakes":
			specs = [
				["arch_lakes_alkaline_gours", 0.0, 0.0, "slip", 28.0, 0.36],
				["arch_lakes_chimaera_seep", -16.0, -28.0, "heat", 9.0, 0.40],
			]
		"steaming-seamounts/coast":
			specs = [
				["ss_coast_surtseyan_tsunami", 0.0, -28.0, "drown", 52.0, 0.64],
				["ss_coast_geothermal_sand", -46.0, 28.0, "heat", 20.0, 0.38],
			]
		"steaming-seamounts/caldera":
			specs = [
				["ss_caldera_sulphur_fumaroles", 0.0, -8.0, "gas", 24.0, 0.66],
				["ss_caldera_acid_throat", 0.0, 24.0, "heat", 42.0, 0.58],
			]
		"steaming-seamounts/laze-shoal":
			specs = [
				["ss_laze_hcl_glass_plume", -8.0, -14.0, "gas", 48.0, 0.74],
				["ss_laze_boiling_quench", -24.0, -18.0, "heat", 36.0, 0.68],
			]
		"drownlands/shoal":
			specs = [
				["dw_shoal_trench_tsunami_bore", 0.0, 0.0, "drown", 54.0, 0.56],
				["dw_shoal_alkaline_vent", -28.0, -18.0, "poison", 14.0, 0.34],
			]
		"drownlands/bar":
			specs = [
				["dw_bar_breaker_overwash", -28.0, -4.0, "drown", 38.0, 0.58],
				["dw_bar_ni_ash_retort_fume", 10.0, 10.0, "gas", 12.0, 0.42],
			]
		"drownlands/drowned":
			specs = [
				["dw_drowned_firedamp_seep", 24.0, -14.0, "gas", 22.0, 0.40],
				["dw_drowned_visoroyster_razor", 4.0, 6.0, "slip", 36.0, 0.38],
			]
		"drownlands/skerry":
			specs = [
				["dw_skerry_sub48_tsunami_scour", -56.0, 24.0, "drown", 42.0, 0.54],
				["dw_skerry_horst_cliff_slip", 0.0, -28.0, "slip", 30.0, 0.42],
			]
		"arcflow/klint":
			specs = [
				["af_klint_55m_cataract_undercut", 0.0, -28.0, "drown", 32.0, 0.60],
				["af_klint_glauconite_clay_slip", 14.0, -22.0, "slip", 24.0, 0.44],
			]
		"arcflow/koski":
			specs = [
				["af_koski_whitewater_hydraulic", -8.0, 0.0, "drown", 30.0, 0.54],
				["af_koski_wet_cumulate_slip", 18.0, -16.0, "slip", 22.0, 0.38],
			]
		"arcflow/seep":
			specs = [
				["af_seep_jumala_tuli_flame", -20.0, -14.0, "heat", 12.0, 0.46],
				["af_seep_ph115_caustic_pool", 2.0, 4.0, "poison", 18.0, 0.36],
			]
		"arcflow/neva":
			specs = [
				["af_neva_quaking_mire_pool", -22.0, -4.0, "drown", 24.0, 0.44],
				["af_neva_carnelian_silica_spine", -56.0, -26.0, "slip", 18.0, 0.34],
			]
		"arcflow/auger":
			specs = [
				["af_auger_rotating_drill_bore", 64.0, -28.0, "slip", 9.5, 0.62],
				["af_auger_bleach_glass_shards", -6.0, -6.0, "slip", 28.0, 0.36],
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
	var hr := 18.45 if _dusk_mode else 14.5
	if not _dusk_mode and host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null and sky_n.get("hour") != null:
			hr = float(sky_n.get("hour"))
		elif host.get("current_hour") != null:
			hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.14) / 0.28, 0.0, 1.0)
	if _dusk_mode:
		night_k = maxf(night_k, 0.85)

	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("night_k", night_k)

	# Abiotic H2/CH4 Chimaera & *Jumala-Tuli* gas-flames (`0` fog glow, `0` biological emission!):
	# faint daytime blue-violet flicker (`0.55` energy), bright twilight/night beacon (`3.4` energy)!
	for idx_f: int in range(_abiotic_flames.size()):
		var fd: Dictionary = _abiotic_flames[idx_f]
		var ol := fd.get("light") as OmniLight3D
		var pl := fd.get("plume") as Node3D
		var fm := fd.get("mat") as StandardMaterial3D
		var flick := 1.0 + 0.16 * sin(_clock * 9.5 + float(idx_f) * 2.1)
		if ol != null and is_instance_valid(ol):
			ol.light_volumetric_fog_energy = 0.0
			ol.light_energy = lerpf(0.55, 3.45, night_k) * flick
		if pl != null and is_instance_valid(pl):
			var sc_f := lerpf(0.78, 1.24, night_k) * (0.94 + 0.10 * sin(_clock * 11.0 + float(idx_f)))
			pl.scale = Vector3(sc_f, sc_f * lerpf(0.85, 1.18, night_k), sc_f)
		if fm != null:
			var base_c := Color(0.36, 0.74, 1.0) if bool(fd.get("cold_blue", false)) else Color(0.48, 0.78, 1.0)
			fm.albedo_color = Color(base_c.r, base_c.g, base_c.b, lerpf(0.46, 0.94, night_k))

	_enforce_zero_fog_glow()


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	# Continuous rotation of the 28 m 3-legged Ancient `ecof_soil_auger` helical lime-injection drill!
	if _auger_bit != null and is_instance_valid(_auger_bit):
		_auger_bit.rotation.y = fmod(_auger_bit.rotation.y + dt * 1.15, TAU)
	# Gentle wave bob on moored Fleet-Born & Kulaneva vessels when afloat (`eff_wy > bed_y + 0.25`)
	for i_v: int in range(_floating_vessels.size()):
		var fv: Dictionary = _floating_vessels[i_v]
		var vn := fv["node"] as Node3D
		if vn == null or not is_instance_valid(vn):
			continue
		var target_wy := float(fv["base_water_y"]) + _sea_offset_m
		var grounded := (target_wy <= float(fv["bed_y"]) + 0.16)
		var bob := 0.0 if grounded else (0.08 * sin(_clock * 1.7 + float(i_v) * 1.3))
		var eff_wy := maxf(target_wy, float(fv["bed_y"]) + 0.12)
		vn.position.y = eff_wy + float(fv["keel_off"]) - float(fv["draft_sink"]) + bob
		vn.rotation.z = 0.035 if grounded else (0.024 * sin(_clock * 1.35 + float(i_v)))
	if _fauna != null:
		_fauna.tick_fauna(dt, _sea_offset_m)
	_sync_clock()
