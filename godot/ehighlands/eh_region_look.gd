extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR EAST HIGHLANDS (`ehighlands`, `7` STATIONS:
## `plateau`, `lesser`, `tiguantin`, `face`, `mixed`, `montane`, `treeline`)
## (`godot/ehighlands/eh_region_look.gd`).
##
## Orchestrates (`biomes/ehighlands/NOTES.md`, `PLAN-PLATEAU.md`, `PLAN-SCARP.md`, `PLAN-TIGUANTIN.md`):
##   1. `ehighlands_ground.gdshader` 7-mode 1K-PBR stratigraphy: frost-polygon golden-olive puna & bofedals
##      (`plateau`), barren volcanic ash/scoria + concentric yellow-orange sulfur/sinter fumarole rings (`lesser`),
##      5-bed WNW-dipping `tiguantin` column (`megabreccia` -> `carbonate-shelf` -> vivid `1.5 m` brick-red
##      `tig-paleosol` contact -> `22 m` `tig-ignimbrite` w/ obsidian fiamme -> dark `tibasalt` cap), and
##      windward listric slump-scarp cloud-forest/montane floors (`face`, `mixed`, `montane`, `treeline`).
##   2. Suppressed legacy broken exports (`tiguantin` 135k untextured white boxy `host_solid_16..18` cubes,
##      `host_solid_1..2`, `throne/*`, `ehigh/bark1..6`, `ehigh/rod` 5-sided sticks) while preserving and
##      re-materializing `ehigh/mother` (`Mother Cushion`) on `plateau` with 1K world-triplanar `surface.cushion`.
##   3. All `15` canonical species x `5` growth stages + 3-morph `eh_combed_fir` obeying the `58-61 deg` NE
##      Gas-Giant phototropism law (`mean_lean_dot_giant > 0.90`), daytime-only sun-backlit `eh_glasstower`
##      bracts (`0.0` night emission!) + `< 22 m` `eh_wormwick` rings + overhang `tower-honey` combs, and
##      `100%` `lesser_warm_at > 0.16` fumarole-oasis confinement on `lesser`.
##   4. Native 1K-PBR `GuArch` (`terraces`, `springhouse`, `canal`, `qollqa`, `cancha`, `shrine`), History Monks
##      3-tripod shear-leg lava-tube skylight winch camp (`tiguantin` & `lesser`), and `HtArch` (`nuraghe`,
##      `gatehouse`, `baserri`, `txabola`, `fold`, `stele`, `wind_bloomery`).
##   5. Full Guari High-Puna & Hill-Talei Scarp vertebrate guilds + `pallidine_root_moth` & `pallidine_cliff_bee`,
##      grounded trade cargo `.glb`s, `KScript` stelae (`0` `Label3D`s), and live `KHazardWorld` ambient
##      thin-air hypoxia + diurnal night-freeze + `pallidine` daze + fumarole gas/heat + waterfall slip hazards.

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const GuMaterials := preload("res://guari/gu_materials.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const HtMaterials := preload("res://hill_talei/ht_materials.gd")
const HtArch := preload("res://hill_talei/ht_arch.gd")
const EhFloraAndLandforms := preload("res://ehighlands/eh_flora_and_landforms.gd")
const EH_GROUND_SHADER := preload("res://shaders/ehighlands_ground.gdshader")

const STATION_MODES: Dictionary = {
	"plateau": 0,
	"lesser": 1,
	"tiguantin": 2,
	"face": 3,
	"mixed": 4,
	"montane": 5,
	"treeline": 6,
}

const STATION_PRESSURES_ATM: Dictionary = {
	"plateau": 0.46,
	"lesser": 0.38,
	"tiguantin": 0.57,
	"face": 0.82,
	"mixed": 0.75,
	"montane": 0.65,
	"treeline": 0.53,
}

const PUNA_STATIONS := ["plateau", "tiguantin", "lesser"]
const SCARP_STATIONS := ["face", "mixed", "montane", "treeline"]

const GUARI_KEYS := ["cushion-llama", "alpaca", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]
const TALEI_KEYS := ["horse", "sheep", "goat", "cliff-sheep", "ridge-ibex", "crag-eagle"]

static var _guari_loader: KratorVehiclesLoader = null
static var _talei_loader: KratorVehiclesLoader = null
static var _glb_cache: Dictionary = {}

var _root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _gu_mats: Dictionary = {}
var _ht_mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _bract_shader_mat: ShaderMaterial = null
var _day_sun_w: float = 0.0

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _static_hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null

var _active_station := ""
var _active_sampler: RefCounted = null
var _clock := 0.0
var _walkers: Array = []
var _flyers: Array = []
var _insects: Array = []
var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "ehighlands"


static func owns_dedicated_landforms() -> bool:
	return true


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"plateau": [Vector2(188.0, -516.0), 6.2, Vector2(314.0, -628.0), 4.2],
		"lesser": [Vector2(186.0, 92.0), 8.2, Vector2(262.0, 140.0), 2.2],
		"tiguantin": [Vector2(62.0, 28.0), 7.5, Vector2(-48.0, 8.0), 2.5],
		"face": [Vector2(-592.0, 36.0), 5.8, Vector2(-468.0, -42.0), 4.5],
		"mixed": [Vector2(-196.0, 1086.0), 6.0, Vector2(-78.0, 1012.0), 4.8],
		"montane": [Vector2(-388.0, -34.0), 6.5, Vector2(-268.0, -108.0), 4.5],
		"treeline": [Vector2(-782.0, -214.0), 6.2, Vector2(-636.0, -206.0), 4.2],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows_by_st: Dictionary = {
		"plateau": [
			["Mother Cushion 1K Megabolster & Far-Slope Continuation", Vector2(236.0, -564.0), 6.8, Vector2(342.0, -654.0), 4.5],
			["Guari Puna Cancha, Wayside Shrine & Glasstower Stand", Vector2(92.0, -478.0), 6.2, Vector2(132.0, -446.0), 2.6],
		],
		"lesser": [
			["Steaming Fumarole Cushions, Sulfur Cones & Warm Acid Pool", Vector2(214.0, 108.0), 7.4, Vector2(260.0, 140.0), 1.8],
			["History Monks Upper Skylight Tripod & Barren Caldera Ash", Vector2(138.0, 52.0), 6.0, Vector2(170.0, 76.0), 2.2],
		],
		"tiguantin": [
			["Guari Red-Paleosol Andenes Terraces, Springhouse & Qollqa", Vector2(12.0, 22.0), 6.8, Vector2(-48.0, 8.0), 2.8],
			["History Monks 3-Tripod Shear-Leg Lava-Tube Skylight Winch Camp", Vector2(78.0, 44.0), 5.6, Vector2(114.0, 26.0), 2.2],
		],
		"face": [
			["Hill-Talei Scarp Gatehouse, Txabola & Combed Cloud-Laurels", Vector2(-564.0, 18.0), 6.0, Vector2(-522.0, -14.0), 3.2],
		],
		"mixed": [
			["Hill-Talei Baserri House, Sheepfold & NE-Combed Nothofagus", Vector2(-176.0, 1074.0), 6.4, Vector2(-132.0, 1038.0), 3.5],
		],
		"montane": [
			["Hill-Talei Cyclopean Nuraghe Tower & Crest Wind-Bloomery", Vector2(-362.0, -46.0), 6.8, Vector2(-318.0, -78.0), 4.2],
		],
		"treeline": [
			["3-Morph Combed-Fir Krummholz Transect & Herders' Txabola", Vector2(-746.0, -224.0), 6.2, Vector2(-698.0, -196.0), 2.8],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(station_id, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := float(sampler.call("terrain_h", ep.x, ep.y)) + float(row[2])
		var ty := float(sampler.call("terrain_h", tp.x, tp.y)) + float(row[4])
		out.append({"label": "[POI] " + str(row[0]), "name": str(row[0]), "eye": Vector3(ep.x, ey, ep.y), "pos": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y), "walk": false})
	return out


func _ready() -> void:
	_root = Node3D.new()
	_root.name = "EhRegionLookRoot"
	add_child(_root)
	set_process(true)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null:
			if hz_set.has_method("remove"):
				for hid: String in _static_hazard_ids:
					hz_set.call("remove", hid)
			if hz_set.has_method("provide"):
				hz_set.call("provide", "pressure", Callable())
				hz_set.call("provide", "temperature", Callable())
	_static_hazard_ids.clear()
	_active_hazard_world = null
	_ground_mats.clear()
	_water_mats.clear()
	placed_flora.clear()
	_active_station = ""
	_active_sampler = null
	_walkers.clear()
	_flyers.clear()
	_insects.clear()
	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String = "") -> Texture2D:
	if not FileAccess.file_exists(abs_path):
		return null
	if role != "":
		return RfGeo._tex(abs_path, role, _tex_cache)
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


static func _ensure_pack_loaders() -> void:
	RsFaunaSites._ensure_vloader_only()
	if _guari_loader == null:
		var g_dir := "res://data/guari/fauna" if FileAccess.file_exists("res://data/guari/fauna/fauna.glb") else "res://data/vehicles"
		_guari_loader = KratorVehiclesLoader.new(g_dir)
		_guari_loader.bevel = false
		for k: String in GUARI_KEYS:
			_guari_loader.only_protos["fauna:" + k + "#0"] = true
		_guari_loader.ensure_collection("fauna")
	if _talei_loader == null:
		var t_dir := "res://data/hill_talei/fauna" if FileAccess.file_exists("res://data/hill_talei/fauna/fauna.glb") else "res://data/vehicles"
		_talei_loader = KratorVehiclesLoader.new(t_dir)
		_talei_loader.bevel = false
		for k2: String in TALEI_KEYS:
			_talei_loader.only_protos["fauna:" + k2 + "#0"] = true
		_talei_loader.ensure_collection("fauna")


func _make_flora_leaf_mat(alb_abs: String, tint: Color = Color.WHITE, scissor: float = 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = scissor
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = tint
	m.albedo_texture = KitPbrHydrator.load_tex_cached(alb_abs, _tex_cache)
	m.roughness = 0.85
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.backlight_enabled = true
	m.backlight = Color(0.18, 0.22, 0.14)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _ensure_materials() -> void:
	_ensure_pack_loaders()
	if _assets_ready:
		return
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")
	RsFaunaSites.ensure_shared_fauna_pbr_mats(lib_dir, tf)

	# 1. Vertebrate & Endemic Fauna PBR Materials
	_mats["fleece_cream"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.84, 0.80, 0.72), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fleece_alpaca"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.36, 0.28, 0.23), 0.86, 0.0, Vector3(1.9, 1.9, 1.9), true)
	_mats["fleece_vicuna"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.76, 0.52, 0.31), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["hide_ibex"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.45, 0.39, 0.33), 0.83, 0.0, Vector3(1.7, 1.7, 1.7), true)
	_mats["hide_pony"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.42, 0.30, 0.22), 0.82, 0.0, Vector3(1.6, 1.6, 1.6), true)
	_mats["hide_puma"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.68, 0.56, 0.40), 0.80, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fur_viscacha"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.54, 0.52, 0.46), 0.85, 0.0, Vector3(2.1, 2.1, 2.1), true)
	_mats["plumage_flamingo"] = OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tf, Color(0.88, 0.56, 0.54), 0.80, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["plumage_raptor"] = OhFauna.make_pbr(lib_dir + "organic.scale", tf, Color(0.24, 0.23, 0.22), 0.82, 0.0, Vector3(2.0, 2.0, 2.0), true)
	_mats["drystone_rock"] = OhFauna.make_pbr(lib_dir + "rock.cliff", tf, Color(0.58, 0.55, 0.50), 0.86, 0.0, Vector3(0.24, 0.24, 0.24), true)

	for ik: Array in [["moth_vcol", 0.86, 0.12], ["bee_vcol", 0.84, 0.14]]:
		var im := StandardMaterial3D.new()
		im.vertex_color_use_as_albedo = true
		im.roughness = float(ik[1])
		im.metallic = 0.0
		im.metallic_specular = float(ik[2])
		im.clearcoat_enabled = false
		im.emission_enabled = false
		im.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(ik[0])] = im

	# 2. Botanical 1K-PBR Bark, Cushion, Rock, Comb & Alpha-Scissored Leaf-Card Materials (`0` night emission!)
	for bspec: Array in [
		["cushion_pbr", "surface.cushion", Color(0.86, 0.92, 0.82), 0.88, 0.0, 0.85, true],
		["woolback_pbr", "surface.fleece", Color(0.90, 0.88, 0.84), 0.88, 0.0, 0.90, true],
		["bark_gnarled", "bark.ironbark", Color(0.86, 0.84, 0.80), 0.88, 0.0, 0.80, true],
		["bark_polylepis", "bark.ragbark", Color(0.88, 0.80, 0.76), 0.86, 0.0, 0.85, true],
		["bark_mossy", "bark.mossy", Color(0.84, 0.88, 0.82), 0.88, 0.0, 0.85, true],
		["bark_conifer", "bark.ponderosa", Color(0.84, 0.80, 0.76), 0.87, 0.0, 0.82, true],
		["bark_palm", "bark.palm", Color(0.88, 0.88, 0.86), 0.84, 0.0, 0.85, true],
		["bark_amber", "bark.amber", Color(0.90, 0.82, 0.72), 0.82, 0.0, 0.90, true],
		["rock_basalt", "rock.basalt.vesicular", Color(0.42, 0.42, 0.44), 0.86, 0.0, 0.34, false],
		["rock_breccia", "rock.megabreccia", Color(0.62, 0.58, 0.53), 0.85, 0.0, 0.30, false],
		["rock_sinter", "ground.sulfur.crust", Color(0.86, 0.76, 0.42), 0.84, 0.0, 0.48, false],
		["honey_comb", "bark.honeycomb", Color(0.88, 0.58, 0.16), 0.74, 0.0, 1.40, false],
		["winch_timber", "wood.cedar.moorish", Color(0.64, 0.48, 0.34), 0.82, 0.0, 0.80, false],
		["winch_bronze", "metal.bronze", Color(0.76, 0.60, 0.32), 0.46, 0.78, 0.90, false],
	]:
		var bm := OhFauna.make_pbr(
			lib_dir + str(bspec[1]), tf,
			bspec[2] as Color, float(bspec[3]), float(bspec[4]), Vector3.ONE * float(bspec[5]), true
		)
		bm.vertex_color_use_as_albedo = bool(bspec[6])
		bm.vertex_color_is_srgb = true
		bm.clearcoat_enabled = false
		bm.emission_enabled = false
		_mats[str(bspec[0])] = bm

	# Dedicated world-triplanar 1K `surface.cushion` override shared by `plateau`'s exported `ehigh/mother` mesh & its FarTerrain continuation!
	var mc_tri := OhFauna.make_pbr(lib_dir + "surface.cushion", tf, Color(0.36, 0.58, 0.26), 0.88, 0.0, Vector3.ONE * 0.42, true)
	mc_tri.vertex_color_use_as_albedo = false
	mc_tri.clearcoat_enabled = false
	mc_tri.emission_enabled = false
	_mats["mother_cushion_triplanar"] = mc_tri

	_mats["leaf_broad"] = _make_flora_leaf_mat(lib_dir + "card.broadleaf.cloud/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_laurel"] = _mats["leaf_broad"]
	_mats["leaf_beech"] = _make_flora_leaf_mat(lib_dir + "card.beech.southern/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_fir"] = _make_flora_leaf_mat(lib_dir + "card.bellfir/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_orchard"] = _make_flora_leaf_mat(lib_dir + "card.ragleaf/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_rheum"] = _make_flora_leaf_mat(lib_dir + "card.rheumleaf/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_strap"] = _make_flora_leaf_mat(lib_dir + "card.puya/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_anemone"] = _make_flora_leaf_mat(lib_dir + "card.cushion.anemone/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_palm"] = _make_flora_leaf_mat(lib_dir + "card.palm.fan/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_fern"] = _make_flora_leaf_mat(lib_dir + "card.treefern/albedo.png", Color.WHITE, 0.28)

	# 3. Daytime-Only Sun-Forward-Scattering `glasstower_bract` Shader (`EMISSION == 0.0` when `day_sun_w == 0.0` at night!)
	var br_sh := Shader.new()
	br_sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec3 sun_dir_world = vec3(0.45, 0.72, 0.52);
uniform float day_sun_w : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float rib = 0.88 + 0.12 * sin(UV.x * 34.0 + UV.y * 8.0);
	float rim_tint = smoothstep(0.0, 0.35, UV.y);
	vec3 br_col = mix(vec3(0.54, 0.56, 0.30), vec3(0.76, 0.67, 0.43), rim_tint) * rib;
	ALBEDO = COLOR.rgb * br_col;
	ROUGHNESS = 0.82;
	METALLIC = 0.0;
	SPECULAR = 0.12;
	BACKLIGHT = vec3(0.24, 0.19, 0.09) * day_sun_w;
	vec3 view_to_frag = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz);
	float fwd_scatter = pow(max(dot(view_to_frag, normalize(sun_dir_world)), 0.0), 2.4);
	EMISSION = COLOR.rgb * vec3(0.46, 0.35, 0.14) * (0.04 + 0.24 * fwd_scatter) * day_sun_w;
}
"""
	_bract_shader_mat = ShaderMaterial.new()
	_bract_shader_mat.shader = br_sh
	_mats["glasstower_bract"] = _bract_shader_mat

	# 4. Shaded Non-Emissive Fumarole Steam, Warm Crater Acid Pool & Waterfall Curtain
	var stm := StandardMaterial3D.new()
	stm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stm.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	stm.albedo_color = Color(0.88, 0.89, 0.90, 0.28)
	stm.roughness = 0.94
	stm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	stm.billboard_keep_scale = true
	stm.emission_enabled = false
	_mats["fumarole_steam"] = stm

	_mats["acid_pool_water"] = OrganicLoft.make_depth_feathered_water_material(
		Color(0.36, 0.72, 0.56), Color(0.10, 0.36, 0.32), 0.07, Vector2(0.02, 0.02)
	)

	var wf_sh := Shader.new()
	wf_sh.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_prepass_alpha;
void fragment() {
	float streak = 0.55 + 0.45 * sin(UV.x * 26.0 + sin(UV.y * 12.0 - TIME * 4.2) * 2.2);
	float foam = smoothstep(0.25, 0.95, streak + 0.32 * smoothstep(0.55, 1.0, fract(UV.y - TIME * 1.15)));
	ALBEDO = mix(vec3(0.46, 0.66, 0.72), vec3(0.88, 0.93, 0.96), foam);
	ROUGHNESS = 0.34;
	ALPHA = clamp(0.68 + 0.24 * foam, 0.0, 0.94);
	EMISSION = vec3(0.0);
}
"""
	var wf_sm := ShaderMaterial.new()
	wf_sm.shader = wf_sh
	_mats["waterfall_curtain"] = wf_sm

	# 5. Native `GuArch` & `HtArch` 1K-PBR Material Dictionaries + 15x5 Phototropic Flora Prototypes
	_gu_mats = GuMaterials.new().build(repo)
	for gmk: String in ["drystone", "ashlar", "flags", "lime_white", "lime_cream"]:
		var gm_sm := _gu_mats.get(gmk, null) as ShaderMaterial
		if gm_sm != null:
			var old_c: Variant = gm_sm.get_shader_parameter("colour")
			if old_c is Vector3:
				gm_sm.set_shader_parameter("colour", (old_c as Vector3) * Vector3(0.54, 0.50, 0.44))
	_ht_mats = HtMaterials.new().build(repo)
	_flora_protos = EhFloraAndLandforms.build_all_prototypes(_mats)
	_assets_ready = true


func _load_slot_tex(ldir: String, stem: String) -> Texture2D:
	for ext: String in [".jpg", ".png", ".webp"]:
		var p := ldir + "/" + stem + ext
		if FileAccess.file_exists(p):
			return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	return null


func _make_ground_shader_mat(st_mode: int, use_vc: bool, prev: ShaderMaterial) -> ShaderMaterial:
	var repo := _repo_root()
	var slots: Array = [
		["s0", "ground.puna", "ground.sparse_grass"],
		["s1", "ground.sphagnum", "ground.moss002"],
		["s2", "ground.scoria", "rock.basalt.vesicular"],
		["s3", "rock.megabreccia", "rock.cliff"],
		["s4", "rock.limestone.karst", "ground.travertine.white"],
	]
	var sm := ShaderMaterial.new()
	sm.shader = EH_GROUND_SHADER
	sm.set_shader_parameter("station_mode", st_mode)
	sm.set_shader_parameter("use_vc", use_vc)
	if prev != null:
		for pnm: String in ["has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims", "has_far_col_tex", "far_col_tex", "far_col_box"]:
			var pv: Variant = prev.get_shader_parameter(pnm)
			if pv != null:
				sm.set_shader_parameter(pnm, pv)
	for sl: Array in slots:
		var spref := str(sl[0])
		var ldir := repo + "/core/materials/library/" + str(sl[1])
		var fb_dir := repo + "/core/materials/library/" + str(sl[2])
		var ta := _load_slot_tex(ldir, "albedo")
		if ta == null:
			ta = _load_slot_tex(fb_dir, "albedo")
		var tn := _load_slot_tex(ldir, "normal")
		if tn == null:
			tn = _load_slot_tex(fb_dir, "normal")
		var tr := _load_slot_tex(ldir, "roughness")
		if tr == null:
			tr = _load_slot_tex(fb_dir, "roughness")
		if ta != null:
			sm.set_shader_parameter(spref + "_alb", ta)
		if tn != null:
			sm.set_shader_parameter(spref + "_nrm", tn)
		if tr != null:
			sm.set_shader_parameter(spref + "_rgh", tr)
	return sm


func _bind_ground_and_water(world_root: Node3D, station_id: String) -> void:
	var st_mode := int(STATION_MODES.get(station_id, 0))
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if world_root.has_meta("ground") else world_root.get_node_or_null("Ground") as Node3D
	var core_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	var host := get_parent()
	var far_root: Node3D = host.get("far_terrain_root") as Node3D if host != null else null

	var targets: Array = []
	if core_mi != null:
		targets.append([core_mi, true])
	if far_root != null:
		for ch: Node in far_root.get_children():
			if ch is MeshInstance3D and not ch.name.to_lower().contains("water"):
				targets.append([ch, false])

	for pair: Array in targets:
		var mi: MeshInstance3D = pair[0]
		var is_core: bool = pair[1]
		var prev := mi.material_override as ShaderMaterial
		var use_vc := true
		if not is_core and prev != null and prev.get_shader_parameter("has_far_col_tex") == true:
			use_vc = false
		var sm := _make_ground_shader_mat(st_mode, use_vc, prev)
		mi.material_override = sm
		_ground_mats.append(sm)

	var w_mat := OrganicLoft.make_depth_feathered_water_material(
		Color(0.22, 0.56, 0.62), Color(0.06, 0.24, 0.36), 0.07, Vector2(0.08, 0.04)
	)
	_water_mats.append(w_mat)
	for root_scan: Variant in [world_root, far_root]:
		if root_scan == null:
			continue
		for w_ch: Node in (root_scan as Node).find_children("*Water*", "MeshInstance3D", true, false):
			var wmi := w_ch as MeshInstance3D
			if wmi != null:
				wmi.material_override = w_mat


func _hide_and_upgrade_legacy_exports(world_root: Node3D, station_id: String) -> Dictionary:
	var hidden_buckets := 0
	var hidden_items := 0
	var mother_upgraded := false

	var bnode := world_root.get_node_or_null("Buckets")
	if bnode != null:
		for bch: Node in bnode.get_children():
			if not (bch is Node3D):
				continue
			var bmeta: Dictionary = bch.get_meta("krator", {}) if bch.has_meta("krator") else {}
			var bid_s := (str(bmeta.get("id", "")) + " " + str(bmeta.get("name", "")) + " " + str(bmeta.get("label", "")) + " " + bch.name).to_lower()
			if station_id == "plateau" and bid_s.contains("mother"):
				(bch as Node3D).visible = true
				if bch is MeshInstance3D:
					(bch as MeshInstance3D).material_override = _mats["mother_cushion_triplanar"]
					mother_upgraded = true
			else:
				(bch as Node3D).visible = false
				hidden_buckets += 1

	var inode := world_root.get_node_or_null("Items")
	if inode != null:
		for ich: Node in inode.get_children():
			if ich is Node3D:
				(ich as Node3D).visible = false
				hidden_items += 1

	return {
		"hidden_buckets": hidden_buckets,
		"hidden_items": hidden_items,
		"mother_upgraded": mother_upgraded,
	}


func _uphill_yaw(sampler: RefCounted, x: float, z: float) -> float:
	## Computes `yaw` such that local `-Z = (-sin(yaw), -cos(yaw))` points directly UPHILL (`GuArch.terraces`)
	## and local `+Z = (+sin(yaw), +cos(yaw))` faces directly DOWNHILL (`GuArch.springhouse`).
	var hx_p := float(sampler.call("terrain_h", x + 8.0, z))
	var hx_m := float(sampler.call("terrain_h", x - 8.0, z))
	var hz_p := float(sampler.call("terrain_h", x, z + 8.0))
	var hz_m := float(sampler.call("terrain_h", x, z - 8.0))
	var grad := Vector2(hx_p - hx_m, hz_p - hz_m)
	if grad.length_squared() < 1e-4:
		return 0.0
	var up_d := grad.normalized()
	return atan2(-up_d.x, -up_d.y)


func _build_history_monks_winch_camp(parent: Node3D, sampler: RefCounted, cx: float, cz: float, n_tripods: int, keep_outs: Array) -> Node3D:
	## History Monks Shear-Leg Lava-Tube Skylight Winch Camp (`PLAN-TIGUANTIN.md` & `PLAN-PLATEAU.md`):
	## 1 or 3 lashed cedar shear-leg tripods straddling basalt tube-skylight apertures with bronze drum winches,
	## taut plumb cables, numbered Ancient relic salvage crates, and `KScript` tally slate (`0` Label3Ds!).
	var camp := Node3D.new()
	camp.name = "EhHistoryMonksSkylightWinchCamp"
	var cy := float(sampler.call("terrain_h", cx, cz))
	camp.position = Vector3(cx, cy, cz)
	parent.add_child(camp)

	var offsets: Array = [Vector2.ZERO]
	if n_tripods >= 3:
		offsets = [Vector2(0.0, 0.0), Vector2(-11.5, 7.5), Vector2(10.5, -8.5)]

	for ti: int in range(offsets.size()):
		var off: Vector2 = offsets[ti]
		var wx := cx + off.x
		var wz := cz + off.y
		var wy := float(sampler.call("terrain_h", wx, wz)) - cy
		var rig := Node3D.new()
		rig.name = "SkylightShearLegTripod_" + str(ti)
		rig.position = Vector3(off.x, wy, off.y)
		camp.add_child(rig)

		# Dark basalt skylight throat kerb + void aperture disc
		var kerb := MeshInstance3D.new()
		kerb.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.8, 0.95, 2.6), 0.14, _mats["rock_basalt"], 7701 + ti * 13)
		kerb.position = Vector3(0.0, -0.25, 0.0)
		rig.add_child(kerb)

		var void_cyl := CylinderMesh.new()
		void_cyl.top_radius = 1.15
		void_cyl.bottom_radius = 1.05
		void_cyl.height = 0.24
		var void_m := StandardMaterial3D.new()
		void_m.albedo_color = Color(0.02, 0.02, 0.03)
		void_m.roughness = 0.96
		void_cyl.material = void_m
		var void_mi := MeshInstance3D.new()
		void_mi.mesh = void_cyl
		void_mi.position = Vector3(0.0, 0.18, 0.0)
		rig.add_child(void_mi)

		# 3-pole shear-leg tripod + bronze winch drum + vertical plumb cable
		var st_t := SurfaceTool.new()
		st_t.begin(Mesh.PRIMITIVE_TRIANGLES)
		var apex := Vector3(0.0, 4.35, 0.0)
		for li: int in range(3):
			var la := float(li) * TAU / 3.0 + float(ti) * 0.4
			var foot := Vector3(cos(la) * 2.25, -0.55, sin(la) * 2.25)
			OrganicLoft.append_tube_to_st(
				st_t, [foot, foot.lerp(apex, 0.5), apex + Vector3(cos(la) * 0.14, 0.22, sin(la) * 0.14)],
				[0.11, 0.095, 0.075], [Color.WHITE, Color.WHITE, Color.WHITE], 7, 1
			)
		st_t.generate_tangents()
		var legs_mi := MeshInstance3D.new()
		legs_mi.mesh = st_t.commit()
		legs_mi.material_override = _mats["winch_timber"]
		rig.add_child(legs_mi)

		var drum_m := CylinderMesh.new()
		drum_m.top_radius = 0.24
		drum_m.bottom_radius = 0.24
		drum_m.height = 0.95
		var drum_mi := MeshInstance3D.new()
		drum_mi.mesh = drum_m
		drum_mi.material_override = _mats["winch_bronze"]
		drum_mi.position = Vector3(0.0, 1.35, -1.10)
		drum_mi.rotation.z = PI * 0.5
		rig.add_child(drum_mi)

		var rope_m := CylinderMesh.new()
		rope_m.top_radius = 0.024
		rope_m.bottom_radius = 0.024
		rope_m.height = 4.25
		var rope_mi := MeshInstance3D.new()
		rope_mi.mesh = rope_m
		rope_mi.material_override = _mats["winch_bronze"]
		rope_mi.position = Vector3(0.0, 2.22, 0.0)
		rig.add_child(rope_mi)

	# Numbered Ancient salvage crates & KScript monk tally stele (`0` English Label3Ds!)
	for ci: int in range(2):
		var cpath := "res://data/props/trade/ancient_relic_numbered_crate.glb" if ci == 0 else "res://data/props/trade/ancient_salvage_crate.glb"
		var tpl := _load_glb_template(cpath)
		if tpl != null:
			var cinst := tpl.duplicate() as Node3D
			var cx_l := 2.8 + float(ci) * 1.45
			var cz_l := 1.6 - float(ci) * 0.9
			var gy_l := float(sampler.call("terrain_h", cx + cx_l, cz + cz_l)) - cy
			cinst.position = Vector3(cx_l, gy_l - 0.02, cz_l)
			cinst.rotation.y = 0.45 + float(ci) * 0.7
			camp.add_child(cinst)

	keep_outs.append([cx, cz, 16.0 if n_tripods >= 3 else 6.5, 14.0 if n_tripods >= 3 else 6.5, 0.0])
	return camp


func _build_cultural_structures(station_id: String, sampler: RefCounted, keep_outs: Array) -> int:
	var b_acc := {"n": 0}
	var ground_fn := func(x: float, z: float) -> float:
		return float(sampler.call("terrain_h", x, z))

	var record_node := func(nd: Node3D) -> void:
		if nd == null:
			return
		b_acc["n"] = int(b_acc["n"]) + 1
		if nd.has_meta("keep_out"):
			keep_outs.append(nd.get_meta("keep_out"))

	match station_id:
		"tiguantin":
			# 1. Native 1K-PBR Guari `andenes` drystone terraces on the exhumed SW carbonate-shelf flank
			#    (replacing the hidden 135,664 untextured white boxy `host_solid_16..18` cubes!)
			var t_pts: Array = [Vector2(-32.0, -6.0), Vector2(-52.0, -34.0)]
			for ti_f: int in range(t_pts.size()):
				var t_raw: Vector2 = t_pts[ti_f]
				var t_sp := _find_ground_spot(sampler, t_raw.x, t_raw.y, 24.0, false, 0.72, 690 + ti_f * 7)
				var tyaw := _uphill_yaw(sampler, t_sp.x, t_sp.z)
				var t_nd := GuArch.build("terraces", {
					"x": t_sp.x, "z": t_sp.z, "yaw": tyaw, "w": 22.0, "steps": 4, "rise": 0.85, "tread": 3.8,
				}, _gu_mats, _root, ground_fn)
				if t_nd != null:
					t_nd.name = "GuariTerraces_" + str(ti_f)
				record_node.call(t_nd)

			# 2. Guari `springhouse` & stone `canal` perched along the gentle valley bench + `qollqa` storehouse on a flat tread (`0` tall hillside wedges!)
			var sp_pt := _find_ground_spot(sampler, -2.0, 14.0, 36.0, false, 0.62, 701)
			var syaw := _uphill_yaw(sampler, sp_pt.x, sp_pt.z)
			record_node.call(GuArch.springhouse({"x": sp_pt.x, "z": sp_pt.z, "yaw": syaw}, _gu_mats, _root, ground_fn))

			var cn_pt := _find_ground_spot(sampler, 12.0, 18.0, 34.0, false, 0.58, 703)
			record_node.call(GuArch.build("canal", {"x": cn_pt.x, "z": cn_pt.z, "yaw": syaw + PI * 0.5, "len": 18.0, "w": 1.0, "bridge": true}, _gu_mats, _root, ground_fn))

			var ql_pt := _find_ground_spot(sampler, 42.0, -24.0, 32.0, false, 0.58, 707)
			record_node.call(GuArch.build("qollqa", {"x": ql_pt.x, "z": ql_pt.z, "yaw": 0.65}, _gu_mats, _root, ground_fn))

			# 3. History Monks 3-Tripod Shear-Leg Lava-Tube Skylight Winch Camp on the `tibasalt` cap!
			var camp_pt := _find_ground_spot(sampler, 114.0, 26.0, 28.0, false, 1.3, 711)
			_build_history_monks_winch_camp(_root, sampler, camp_pt.x, camp_pt.z, 3, keep_outs)
			b_acc["n"] = int(b_acc["n"]) + 1

		"plateau":
			var ca_pt := _find_ground_spot(sampler, 132.0, -446.0, 28.0, false, 1.1, 801)
			record_node.call(GuArch.build("cancha", {"x": ca_pt.x, "z": ca_pt.z, "yaw": 0.48, "kind": "small"}, _gu_mats, _root, ground_fn))
			var sh_pt := _find_ground_spot(sampler, 156.0, -468.0, 22.0, false, 1.1, 803)
			record_node.call(GuArch.shrine({"x": sh_pt.x, "z": sh_pt.z, "yaw": -0.62}, _gu_mats, _root, ground_fn))

		"lesser":
			var ls_pt := _find_ground_spot(sampler, 170.0, 76.0, 24.0, false, 1.4, 811)
			_build_history_monks_winch_camp(_root, sampler, ls_pt.x, ls_pt.z, 1, keep_outs)
			b_acc["n"] = int(b_acc["n"]) + 1

		"face":
			var gh_pt := _find_ground_spot(sampler, -522.0, -14.0, 28.0, false, 1.5, 821)
			record_node.call(HtArch.build("gatehouse", {"x": gh_pt.x, "z": gh_pt.z, "yaw": 0.52, "id": "uintara"}, _ht_mats, _root, ground_fn))
			var tx_pt := _find_ground_spot(sampler, -548.0, 22.0, 24.0, false, 1.4, 823)
			record_node.call(HtArch.build("txabola", {"x": tx_pt.x, "z": tx_pt.z, "yaw": -0.40, "id": "plakuta"}, _ht_mats, _root, ground_fn))
			var st_pt := _find_ground_spot(sampler, -504.0, 8.0, 18.0, false, 1.4, 825)
			record_node.call(HtArch.build("stele", {"x": st_pt.x, "z": st_pt.z, "yaw": 0.25, "id": "uintara"}, _ht_mats, _root, ground_fn))

		"mixed":
			var bs_pt := _find_ground_spot(sampler, -132.0, 1038.0, 28.0, false, 1.3, 831)
			record_node.call(HtArch.build("baserri", {"x": bs_pt.x, "z": bs_pt.z, "yaw": 0.62, "id": "kultesprina"}, _ht_mats, _root, ground_fn))
			var fd_pt := _find_ground_spot(sampler, -162.0, 1062.0, 24.0, false, 1.3, 833)
			record_node.call(HtArch.build("fold", {"x": fd_pt.x, "z": fd_pt.z, "yaw": -0.35, "id": "kultesprina"}, _ht_mats, _root, ground_fn))
			var st2_pt := _find_ground_spot(sampler, -112.0, 1056.0, 18.0, false, 1.3, 835)
			record_node.call(HtArch.build("stele", {"x": st2_pt.x, "z": st2_pt.z, "yaw": 0.15, "id": "kultesprina"}, _ht_mats, _root, ground_fn))

		"montane":
			var nr_pt := _find_ground_spot(sampler, -318.0, -78.0, 28.0, false, 1.4, 841)
			record_node.call(HtArch.build("nuraghe", {"x": nr_pt.x, "z": nr_pt.z, "yaw": 0.44, "id": "aipastyara"}, _ht_mats, _root, ground_fn))
			var wb_pt := _find_ground_spot(sampler, -346.0, -52.0, 24.0, false, 1.4, 843)
			record_node.call(HtArch.build("wind_bloomery", {"x": wb_pt.x, "z": wb_pt.z, "yaw": EhFloraAndLandforms.GIANT_YAW_RAD, "id": "aipastyara"}, _ht_mats, _root, ground_fn))

		"treeline":
			var tl_pt := _find_ground_spot(sampler, -698.0, -196.0, 28.0, false, 1.4, 851)
			record_node.call(HtArch.build("txabola", {"x": tl_pt.x, "z": tl_pt.z, "yaw": 0.55, "id": "lunerritxa"}, _ht_mats, _root, ground_fn))
			var st3_pt := _find_ground_spot(sampler, -718.0, -212.0, 20.0, false, 1.4, 853)
			record_node.call(HtArch.build("stele", {"x": st3_pt.x, "z": st3_pt.z, "yaw": -0.25, "id": "lunerritxa"}, _ht_mats, _root, ground_fn))

	return int(b_acc["n"])


func _register_hazards(
	station_id: String,
	hazard_world: Variant,
	glasstowers: Array,
	honey_combs: Array,
	has_wf: bool,
	wf_foot: Vector3,
	sampler: RefCounted
) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	_active_hazard_world = hazard_world

	# 1. Ambient `pressure` (`thin-air` hypoxia `< 0.60 atm` on `plateau`, `lesser`, `tiguantin`, `treeline`)
	#    & diurnal `temperature` (`cold` freeze `< 0.0 degC` at night on high puna/caldera/treeline)!
	var p_atm := float(STATION_PRESSURES_ATM.get(station_id, 0.72))
	if hz_set.has_method("provide"):
		hz_set.call("provide", "pressure", func(_p: Vector3, _t: float) -> float:
			return p_atm
		)
		hz_set.call("provide", "temperature", func(p: Vector3, _t: float) -> float:
			var is_night := (_day_sun_w <= 0.05)
			if station_id == "lesser" and EhFloraAndLandforms.lesser_warm_at(p.x, p.z) > 0.35:
				return 18.0 if not is_night else 6.0
			if station_id in ["plateau", "lesser", "tiguantin", "treeline"]:
				return -18.0 if is_night else 9.0
			return -3.0 if (is_night and station_id == "montane") else 14.0
		)

	var add_rec := func(hid: String, pos: Vector3, kind: String, rad: float, h_m: float, dose: float, danger: float) -> void:
		var spec := {
			"kind": kind,
			"dose": dose,
			"danger": danger,
			"shape": {"type": "cyl", "r": rad, "h": h_m, "y0": -1.0, "y1": h_m - 1.0},
		}
		var rec := KHazard.record(hid, pos, spec)
		rec["look"] = false
		hz_set.call("add", rec)
		_static_hazard_ids.append(hid)

	# 2. `pallidine` alkaloid blossom & cliff stone-honey daze (`poison`) around mature `glasstower` stands & tor combs!
	for gi: int in range(mini(6, glasstowers.size())):
		var gp: Vector3 = glasstowers[gi]
		add_rec.call("ehighlands:pallidine_tower_" + str(gi), gp, "poison", 5.5, 4.5, 0.28, 0.45)
	for hi: int in range(mini(4, honey_combs.size())):
		var hp: Vector3 = honey_combs[hi]
		add_rec.call("ehighlands:pallidine_comb_" + str(hi), hp, "poison", 4.5, 4.0, 0.34, 0.52)

	# 3. `lesser` active hydrothermal fumarole throats (`gas` + `heat`)!
	if station_id == "lesser":
		var vents := EhFloraAndLandforms.lesser_vents()
		for vi: int in range(vents.size()):
			var v := vents[vi]
			var vy := float(sampler.call("terrain_h", v.x, v.y))
			add_rec.call("ehighlands:lesser_fumarole_gas_" + str(vi), Vector3(v.x, vy, v.y), "gas", 6.5 * v.z + 2.5, 5.0, 0.55, 0.80)
			add_rec.call("ehighlands:lesser_fumarole_heat_" + str(vi), Vector3(v.x, vy, v.y), "heat", 4.5 * v.z + 1.8, 4.0, 1.15, 0.65)

	# 4. Wet slump-scarp waterfall plunge spray (`slip`)!
	if has_wf:
		add_rec.call("ehighlands:scarp_waterfall_slip", wf_foot, "slip", 8.5, 5.0, 0.0, 0.28)

	return _static_hazard_ids.size()


func get_glasstower_day_sun_w() -> float:
	return _day_sun_w


func _sync_diurnal_optics() -> void:
	var sun_dir := Vector3(0.45, 0.72, 0.52).normalized()
	var host := get_parent()
	if host != null:
		var sky_node: Variant = host.get("sky")
		if sky_node != null:
			var sun_l := sky_node.get("sun") as DirectionalLight3D
			if sun_l == null:
				sun_l = sky_node.get("sun_light") as DirectionalLight3D
			var hr_v: Variant = sky_node.get("hour")
			if hr_v != null:
				var h := fposmod(float(hr_v), 24.0)
				var elev := sin((h - 6.0) / 12.0 * PI)
				sun_dir = Vector3(0.48, elev, 0.36).normalized()
			elif sun_l != null:
				sun_dir = sun_l.global_transform.basis.z.normalized()
			var s_env := sky_node.get("env") as Environment
			if s_env != null:
				s_env.volumetric_fog_emission_energy = 0.0
				s_env.volumetric_fog_albedo = Color(0.86, 0.88, 0.90)
		var wenv := host.get("world_env") as WorldEnvironment
		if wenv != null and wenv.environment != null:
			wenv.environment.volumetric_fog_emission_energy = 0.0
			wenv.environment.volumetric_fog_albedo = Color(0.86, 0.88, 0.90)

	_day_sun_w = clampf((sun_dir.y - 0.03) / 0.22, 0.0, 1.0)
	if _bract_shader_mat != null:
		_bract_shader_mat.set_shader_parameter("sun_dir_world", sun_dir)
		_bract_shader_mat.set_shader_parameter("day_sun_w", _day_sun_w)


func _mat_for_species(species_key: String) -> Material:
	match species_key:
		"cushion-llama", "sheep":
			return _mats["fleece_cream"]
		"alpaca":
			return _mats["fleece_alpaca"]
		"vicuna":
			return _mats["fleece_vicuna"]
		"goat", "cliff-sheep", "ridge-ibex":
			return _mats["hide_ibex"]
		"horse":
			return _mats["hide_pony"]
		"thin-air-puma":
			return _mats["hide_puma"]
		"plateau-viscacha":
			return _mats["fur_viscacha"]
		"flamingo":
			return _mats["plumage_flamingo"]
		"mountain-condor", "crag-eagle":
			return _mats["plumage_raptor"]
	return _mats["hide_ibex"]


func _instantiate_pack_animal(species_key: String, use_guari: bool) -> Node3D:
	var proto_key := "cushion-llama" if species_key == "vicuna" else species_key
	var ldr: KratorVehiclesLoader = _guari_loader if use_guari else _talei_loader
	var rec := ldr.get_proto("fauna", proto_key, 0) if ldr != null else {}
	if rec.is_empty():
		rec = RsFaunaSites._vloader.get_proto("fauna", proto_key, 0) if RsFaunaSites._vloader != null else {}
	if rec.is_empty():
		return null

	var root := Node3D.new()
	root.name = ("EhFauna_" + species_key).validate_node_name()
	var am := ArrayMesh.new()
	var has_eye := false
	var fallback_mat := _mat_for_species(species_key)
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var fam := str(sd.get("fam", "")).to_lower()
		var mat: Material = fallback_mat
		if fam.contains("eye") or fam.contains("cornea") or fam.contains("pupil"):
			mat = RsFaunaSites._glossy_eye_mat
			has_eye = true
		am.surface_set_material(si, mat)

	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	mi.mesh = am
	root.add_child(mi)

	if not has_eye:
		RsFaunaSites.attach_head_glossy_eyes(root, am, RsFaunaSites._glossy_eye_mat)

	if species_key == "vicuna":
		root.scale = Vector3(0.84, 0.90, 0.88)
	elif species_key == "horse":
		root.scale = Vector3(0.82, 0.80, 0.82)
	root.set_meta("species", species_key)
	root.set_meta("krator", {"id": species_key, "class": "fauna", "biome": "ehighlands"})
	return root


func _build_pallidine_endemic(species_key: String, seed_i: int) -> Dictionary:
	var is_moth := (species_key == "pallidine_root_moth")
	var root := Node3D.new()
	root.name = ("EhEndemic_" + species_key + "_" + str(seed_i % 997)).validate_node_name()
	var mat: Material = _mats["moth_vcol"] if is_moth else _mats["bee_vcol"]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_len := 0.34 if is_moth else 0.22
	var c_head := OrganicLoft.srgb(0.32, 0.24, 0.18) if is_moth else OrganicLoft.srgb(0.10, 0.09, 0.09)
	var c_thor := OrganicLoft.srgb(0.58, 0.44, 0.28) if is_moth else OrganicLoft.srgb(0.76, 0.46, 0.14)
	var c_abd1 := OrganicLoft.srgb(0.46, 0.38, 0.30) if is_moth else OrganicLoft.srgb(0.11, 0.10, 0.10)
	var c_abd2 := OrganicLoft.srgb(0.64, 0.54, 0.38) if is_moth else OrganicLoft.srgb(0.82, 0.58, 0.18)

	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.02, body_len * 0.48),
		Vector3(0.0, 0.03, body_len * 0.24),
		Vector3(0.0, 0.035, 0.02),
		Vector3(0.0, 0.025, -body_len * 0.26),
		Vector3(0.0, 0.015, -body_len * 0.52),
	], [
		0.034 if is_moth else 0.028,
		0.062 if is_moth else 0.054,
		0.058 if is_moth else 0.056,
		0.052 if is_moth else 0.050,
		0.014,
	], [c_head, c_thor, c_abd1, c_abd2, c_abd1], 10, 2)

	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st, [
			Vector3(sgn * 0.018, 0.035, body_len * 0.42),
			Vector3(sgn * 0.055, 0.075, body_len * 0.58),
			Vector3(sgn * 0.095, 0.095, body_len * 0.70),
		], [0.008, 0.006, 0.003], [c_head, c_thor, c_abd2], 6, 1)
		for li: int in range(3):
			var lz := body_len * (0.24 - float(li) * 0.16)
			OrganicLoft.append_tube_to_st(st, [
				Vector3(sgn * 0.034, 0.02, lz),
				Vector3(sgn * 0.088, -0.015, lz + (0.03 - float(li) * 0.03)),
				Vector3(sgn * 0.115, -0.068, lz + (0.04 - float(li) * 0.04)),
			], [0.010, 0.007, 0.004], [c_thor, c_abd1, c_head], 6, 1)

	st.generate_tangents()
	var body_am := st.commit()
	body_am.surface_set_material(0, mat)
	var body_mi := MeshInstance3D.new()
	body_mi.name = "BodyAndLegs"
	body_mi.mesh = body_am
	root.add_child(body_mi)

	var eye_sph := SphereMesh.new()
	var er := 0.016 if is_moth else 0.013
	eye_sph.radius = er
	eye_sph.height = er * 2.0
	eye_sph.radial_segments = 8
	eye_sph.rings = 5
	eye_sph.material = RsFaunaSites._compound_eye_mat
	for sgn_e: float in [-1.0, 1.0]:
		var emi := MeshInstance3D.new()
		emi.name = "CompoundEye_%s" % ("L" if sgn_e < 0.0 else "R")
		emi.mesh = eye_sph
		emi.position = Vector3(sgn_e * 0.028, 0.034, body_len * 0.43)
		root.add_child(emi)

	var wings: Array[Node3D] = []
	var w_span := 0.30 if is_moth else 0.15
	var w_chord := 0.18 if is_moth else 0.075
	var c_w_in := OrganicLoft.srgb(0.68, 0.54, 0.34) if is_moth else OrganicLoft.srgb(0.76, 0.74, 0.68)
	var c_w_out := OrganicLoft.srgb(0.38, 0.32, 0.27) if is_moth else OrganicLoft.srgb(0.58, 0.56, 0.52)
	for sgn_w: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.name = "WingPivot_%s" % ("L" if sgn_w < 0.0 else "R")
		wp.position = Vector3(sgn_w * 0.038, 0.045, body_len * 0.16)
		var wst := SurfaceTool.new()
		wst.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_tube_to_st(wst, [
			Vector3.ZERO,
			Vector3(sgn_w * w_span * 0.52, 0.012, 0.02),
			Vector3(sgn_w * w_span, 0.004, -0.03),
		], [w_chord * 0.42, w_chord * 0.55, w_chord * 0.16], [c_w_in, c_w_out, c_w_in], 6, 1)
		wst.generate_tangents()
		var wam := wst.commit()
		wam.surface_set_material(0, mat)
		var wmi := MeshInstance3D.new()
		wmi.mesh = wam
		wmi.scale = Vector3(1.0, 0.14, 1.0)
		wp.add_child(wmi)
		root.add_child(wp)
		wings.append(wp)

	root.set_meta("species", species_key)
	root.set_meta("krator", {"id": species_key, "class": "fauna", "biome": "ehighlands"})
	return {"root": root, "wings": wings}


func _load_glb_template(res_path: String) -> Node3D:
	if _glb_cache.has(res_path):
		return _glb_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_glb_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	if doc.append_from_file(abs_p, st) != OK:
		_glb_cache[res_path] = null
		return null
	var root := doc.generate_scene(st) as Node3D
	if root != null:
		RsFaunaSites._upgrade_glossy_eyes_recursive(root)
	_glb_cache[res_path] = root
	return root


func _find_ground_spot(
	sampler: RefCounted,
	cx: float,
	cz: float,
	search_r: float,
	want_shallow_water: bool,
	max_slope_drop: float,
	seed_i: int
) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for step_i: int in range(32):
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 29) * 0.27
			var rr := search_r * sqrt(float(step_i) / 32.0)
			wx = clampf(cx + cos(a) * rr, bx.x + 20.0, bx.z - 20.0)
			wz = clampf(cz + sin(a) * rr, bx.y + 20.0, bx.w - 20.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if not is_finite(gh):
			continue
		if want_shallow_water:
			if wh > -8500.0 and gh <= wh + 0.15 and gh >= wh - 0.55:
				return Vector3(wx, maxf(gh, wh - 0.14), wz)
			continue
		if wh > -8500.0 and gh < wh + 0.45:
			continue
		var h_e := float(sampler.call("terrain_h", clampf(wx + 3.0, bx.x + 4.0, bx.z - 4.0), wz))
		var h_n := float(sampler.call("terrain_h", wx, clampf(wz + 3.0, bx.y + 4.0, bx.w - 4.0)))
		if maxf(absf(h_e - gh), absf(h_n - gh)) > max_slope_drop:
			continue
		return Vector3(wx, gh, wz)
	var fbx := clampf(cx, bx.x + 22.0, bx.z - 22.0)
	var fbz := clampf(cz, bx.y + 22.0, bx.w - 22.0)
	return Vector3(fbx, float(sampler.call("terrain_h", fbx, fbz)), fbz)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "ehighlands" or world_root == null or sampler == null:
		return {}
	_ensure_materials()
	_root.visible = true
	_active_station = station_id
	_active_sampler = sampler

	# 1. Bind 7-mode 1K-PBR stratigraphy shader + water & sanitize legacy broken exports
	_bind_ground_and_water(world_root, station_id)
	var leg_stats := _hide_and_upgrade_legacy_exports(world_root, station_id)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var hero := curated_hero_override(station_id, sampler)
	var eye: Vector3 = hero.get("eye", Vector3(cx, float(sampler.call("terrain_h", cx, cz)) + 4.0, cz + 36.0))
	var tgt: Vector3 = hero.get("target", Vector3(cx, eye.y - 2.0, cz))
	if cam != null:
		eye = cam.global_position
		var cf := -cam.global_transform.basis.z
		tgt = eye + cf * 42.0
	var fwd2 := Vector2(tgt.x - eye.x, tgt.z - eye.z)
	var fwd := fwd2.normalized() if fwd2.length_squared() > 0.01 else Vector2(0.0, -1.0)
	var right := Vector2(-fwd.y, fwd.x)
	var focus := Vector2(
		clampf(eye.x + fwd.x * 42.0, bx.x + 36.0, bx.z - 36.0),
		clampf(eye.z + fwd.y * 42.0, bx.y + 36.0, bx.w - 36.0)
	)
	var seed_b := absi(("ehighlands:" + station_id).hash()) % 10000 + 409

	# 2. Build Native 1K-PBR `GuArch` / `HtArch` / History Monks Winch Camp FIRST so `keep_outs` protect footprints!
	var keep_outs: Array = []
	var cairn_spot := _find_ground_spot(sampler, focus.x + right.x * 16.0, focus.y + right.y * 16.0, 34.0, false, 0.85, seed_b + 7)
	keep_outs.append([cairn_spot.x, cairn_spot.z, 3.8, 3.2, 0.0])
	var structures_built := _build_cultural_structures(station_id, sampler, keep_outs)

	# 3. Scatter 15-Species x 5-Stage NE Gas-Giant-Phototropic Botanical Pass & Build Landforms!
	var fl_stats := EhFloraAndLandforms.scatter_station_flora(_root, station_id, sampler, _flora_protos, keep_outs, eye, placed_flora)
	var lf_stats := EhFloraAndLandforms.build_station_landforms(_root, station_id, sampler, _mats, keep_outs)

	# 4. Fractured-Stone Apacheta Boundary Cairn, KScript Plaque (`0` Label3Ds!) & Grounded Trade Cargo `.glb`s
	var is_puna := station_id in PUNA_STATIONS
	var cairn_grp := Node3D.new()
	cairn_grp.name = "EhTradeAndApachetaCairn"
	cairn_grp.position = cairn_spot - Vector3(0.0, 0.04, 0.0)
	_root.add_child(cairn_grp)

	var plinth := MeshInstance3D.new()
	plinth.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.2, 1.80, 2.5), 0.12, _mats["drystone_rock"], seed_b + 11)
	plinth.position = Vector3(0.0, -0.83, 0.0)
	cairn_grp.add_child(plinth)

	# Multi-tier stacked fractured-stone `apacheta` cairn beside the `KScript` stele (`0` smooth spheres!)
	for ai: int in range(3):
		var ap_r := MeshInstance3D.new()
		var asc := 1.0 - float(ai) * 0.24
		ap_r.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.62 * asc, 0.34 * asc, 0.56 * asc), 0.16, _mats["drystone_rock"], seed_b + 41 + ai * 7)
		ap_r.position = Vector3(1.22, 0.18 + float(ai) * 0.28, 0.42)
		ap_r.rotation.y = float(ai) * 0.85
		cairn_grp.add_child(ap_r)

	var stele := MeshInstance3D.new()
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 1.48, 0.34), 0.08, _mats["drystone_rock"], seed_b + 13)
	stele.position = Vector3(0.95, 0.56, -0.35)
	cairn_grp.add_child(stele)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.46, 0.24)
	qm.material = KScript.qori_plaque_mat("puna " + station_id)
	var plq := MeshInstance3D.new()
	plq.name = "KScriptBoundaryPlaque"
	plq.mesh = qm
	plq.position = Vector3(0.0, 0.32, 0.18)
	stele.add_child(plq)

	var cargo_paths: Array = [
		"res://data/props/trade/tiguantin_cushion_wool_bale.glb",
		"res://data/props/trade/wormwick_fungus_lacquer_caddy.glb",
		"res://data/props/trade/qiviut_fleece_bale.glb",
	] if is_puna else [
		"res://data/props/trade/stone_honey_jar_crate.glb",
		"res://data/props/trade/highland_wool_fleece_bale.glb",
		"res://data/props/trade/wormwick_fungus_lacquer_caddy.glb",
	]
	var trade_placed := 0
	for ti: int in cargo_paths.size():
		var tpl := _load_glb_template(str(cargo_paths[ti]))
		if tpl == null:
			continue
		var inst := tpl.duplicate() as Node3D
		inst.position = Vector3(-0.85 + float(ti) * 0.72, 0.06, 0.22 - float(ti % 2) * 0.42)
		inst.rotation.y = float(ti) * 0.58 + 0.25
		cairn_grp.add_child(inst)
		trade_placed += 1

	# 5. Regional Vertebrate Guild (Guari High-Puna vs Hill-Talei Scarp/Montane) + Endemic Invertebrates
	var sp_counts: Dictionary = {}
	var roster: Array = [
		["cushion-llama", 5, false, false],
		["alpaca", 4, false, false],
		["vicuna", 4, false, false],
		["plateau-viscacha", 4, false, false],
		["flamingo", 3, false, true],
		["thin-air-puma", 1, false, false],
		["mountain-condor", 2, true, false],
	] if is_puna else [
		["sheep", 5, false, false],
		["goat", 4, false, false],
		["horse", 3, false, false],
		["ridge-ibex", 3, false, false],
		["cliff-sheep", 3, false, false],
		["crag-eagle", 2, true, false],
	]

	var fauna_focus := Vector2(236.0, 126.0) if station_id == "lesser" else focus
	for ri: int in roster.size():
		var rec_r: Array = roster[ri]
		var sp_key := str(rec_r[0])
		var cnt := int(rec_r[1])
		var is_fly := bool(rec_r[2])
		var want_wet := bool(rec_r[3])
		var grp_c := fauna_focus + right * ((float(ri) - 2.6) * 14.0) + fwd * (float(ri % 3) * 15.0 - 7.0)
		for ci: int in range(cnt):
			var anim_n := _instantiate_pack_animal(sp_key, is_puna)
			if anim_n == null:
				continue
			var s_i := seed_b + ri * 53 + ci * 19
			var spot := _find_ground_spot(
				sampler,
				grp_c.x + cos(float(ci) * 2.1) * 7.5,
				grp_c.y + sin(float(ci) * 2.1) * 7.5,
				38.0,
				want_wet,
				3.4 if sp_key in ["ridge-ibex", "cliff-sheep", "plateau-viscacha", "thin-air-puma"] else 1.8,
				s_i
			)
			if want_wet and float(sampler.call("water_h", spot.x, spot.z)) <= -8500.0:
				spot = _find_ground_spot(sampler, grp_c.x, grp_c.y, 40.0, false, 1.5, s_i + 3)
			_root.add_child(anim_n)
			if is_fly:
				var fly_c := Vector3(spot.x, spot.y + 15.5 + float(ci) * 3.5, spot.z)
				anim_n.position = fly_c
				_flyers.append({
					"node": anim_n,
					"center": fly_c,
					"rad": 18.0 + float(ci) * 5.5,
					"ang": float(ci) * 2.4 + float(ri),
					"omega": 0.22 + 0.04 * float(ci % 2),
				})
			else:
				anim_n.position = spot - Vector3(0.0, 0.03, 0.0)
				anim_n.rotation.y = float(absi(s_i) % 628) * 0.01
				var sc_j := 0.94 + 0.12 * float(ci % 3) * 0.5
				anim_n.scale *= sc_j
				_walkers.append({
					"node": anim_n,
					"anchor": spot,
					"rad": 2.4 + float(ci % 3) * 1.4,
					"phase": float(ci) * 1.9 + float(ri) * 0.7,
					"speed": 0.28 if sp_key != "plateau-viscacha" else 0.52,
					"wet": want_wet,
				})
			sp_counts[sp_key] = int(sp_counts.get(sp_key, 0)) + 1

	var n_moth := 4 if is_puna else 3
	var n_bee := 4 if is_puna else 5
	for mi_i: int in range(n_moth + n_bee):
		var sp_end := "pallidine_root_moth" if mi_i < n_moth else "pallidine_cliff_bee"
		var built_ins := _build_pallidine_endemic(sp_end, seed_b + mi_i * 37)
		var end_n := built_ins["root"] as Node3D
		var hover_spot := _find_ground_spot(
			sampler,
			fauna_focus.x + cos(float(mi_i) * 1.75) * 18.0,
			fauna_focus.y + sin(float(mi_i) * 1.75) * 18.0,
			28.0,
			false,
			2.4,
			seed_b + 300 + mi_i
		)
		var base_pos := hover_spot + Vector3(0.0, 0.85 + 0.35 * float(mi_i % 3), 0.0)
		end_n.position = base_pos
		_root.add_child(end_n)
		_insects.append({
			"node": end_n,
			"wings": built_ins["wings"],
			"anchor": base_pos,
			"rad": 1.35 + 0.45 * float(mi_i % 3),
			"phase": float(mi_i) * 1.37,
			"flap_hz": 9.5 if sp_end == "pallidine_root_moth" else 18.0,
		})
		sp_counts[sp_end] = int(sp_counts.get(sp_end, 0)) + 1

	var total_fauna := 0
	for v_cnt: Variant in sp_counts.values():
		total_fauna += int(v_cnt)

	# 6. Sync Daytime-Only `glasstower` Bract Translucency BEFORE Registering Hazards (so ambient temperature sees `_day_sun_w`)!
	_sync_diurnal_optics()
	var hz_count := _register_hazards(
		station_id,
		hazard_world,
		fl_stats.get("mature_glasstowers", []),
		lf_stats.get("honey_combs", []),
		bool(lf_stats.get("has_waterfall", false)),
		lf_stats.get("waterfall_foot", Vector3.ZERO) as Vector3,
		sampler
	)

	last_stats = {
		"biome": "ehighlands",
		"station": station_id,
		"guild": "guari_puna" if is_puna else "hill_talei_scarp",
		"flora_species_counts": fl_stats.get("species_counts", {}),
		"stage_counts": fl_stats.get("stage_counts", [0, 0, 0, 0, 0]),
		"trees": int(fl_stats.get("trees", 0)),
		"trees_placed": int(fl_stats.get("trees", 0)),
		"understory": int(fl_stats.get("understory", 0)),
		"understory_placed": int(fl_stats.get("understory", 0)),
		"mean_lean_dot_giant": float(fl_stats.get("mean_lean_dot_giant", 0.0)),
		"landforms": int(lf_stats.get("landforms", 0)),
		"landforms_placed": int(lf_stats.get("landforms", 0)),
		"honey_combs": (lf_stats.get("honey_combs", []) as Array).size(),
		"structures": structures_built,
		"fauna_total": total_fauna,
		"fauna_species": sp_counts.size(),
		"species_counts": sp_counts,
		"trade_cargo_placed": trade_placed,
		"hazards": hz_count,
		"hidden_buckets": int(leg_stats.get("hidden_buckets", 0)),
		"hidden_items": int(leg_stats.get("hidden_items", 0)),
		"mother_upgraded": bool(leg_stats.get("mother_upgraded", false)),
		"terrestrial_fauna_ratio": 1.0,
	}
	return last_stats


func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_station == "":
		return
	_clock += delta
	_sync_diurnal_optics()

	for w_v: Variant in _walkers:
		var w: Dictionary = w_v
		var nd := w["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var anc: Vector3 = w["anchor"]
		var r := float(w["rad"])
		var ph := _clock * float(w["speed"]) * 0.35 + float(w["phase"])
		var nx := anc.x + cos(ph) * r
		var nz := anc.z + sin(ph * 0.84) * r
		var ny := anc.y
		if _active_sampler != null:
			var gh := float(_active_sampler.call("terrain_h", nx, nz))
			var wh := float(_active_sampler.call("water_h", nx, nz))
			if bool(w["wet"]) and wh > -8500.0:
				ny = maxf(gh, wh - 0.14)
			elif wh <= -8500.0 or gh >= wh + 0.35:
				ny = gh - 0.03
		nd.position = Vector3(nx, ny, nz)
		var dx := -sin(ph) * r
		var dz := cos(ph * 0.84) * 0.84 * r
		if absf(dx) + absf(dz) > 0.001:
			nd.rotation.y = atan2(dx, dz)

	for f_v: Variant in _flyers:
		var f: Dictionary = f_v
		var fn := f["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var ang := float(f["ang"]) + float(f["omega"]) * delta
		f["ang"] = ang
		var c: Vector3 = f["center"]
		var r2 := float(f["rad"])
		fn.position = Vector3(c.x + cos(ang) * r2, c.y + sin(ang * 2.0) * 1.4, c.z + sin(ang) * r2)
		fn.rotation.y = atan2(-sin(ang), cos(ang))
		fn.rotation.z = -0.16

	for ins_v: Variant in _insects:
		var ins: Dictionary = ins_v
		var in_n := ins["node"] as Node3D
		if in_n == null or not is_instance_valid(in_n):
			continue
		var anc_i: Vector3 = ins["anchor"]
		var ph_i := _clock * 0.85 + float(ins["phase"])
		var ri_i := float(ins["rad"])
		in_n.position = Vector3(
			anc_i.x + cos(ph_i) * ri_i,
			anc_i.y + sin(ph_i * 2.3) * 0.18,
			anc_i.z + sin(ph_i * 1.15) * ri_i
		)
		in_n.rotation.y = atan2(-sin(ph_i), cos(ph_i * 1.15))
		var flap := sin(_clock * float(ins["flap_hz"]) + float(ins["phase"])) * 0.52
		var w_arr: Array = ins["wings"]
		for wi: int in w_arr.size():
			var wp := w_arr[wi] as Node3D
			if wp != null:
				wp.rotation.z = flap if wi == 0 else -flap
