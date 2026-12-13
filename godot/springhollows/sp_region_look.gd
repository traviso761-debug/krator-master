extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR SPRINGHOLLOWS (*Sikwingi-Khaloyi*, `5` STATIONS:
## `spring`, `shutin`, `fenestre`, `glade` [alias `labyrinth`], `porphyryrelict`)
## (`godot/springhollows/sp_region_look.gd`).
##
## Orchestrates (`biomes/springhollows/PLAN.md`):
##   1. `springhollows_ground.gdshader` 1K-PBR cherty-dolomite (`carbonate-shelf`), purple-red St. Francois
##      rhyolite porphyry dikes, dry-stone saffron/whorl-olive terrace loam, emerald artesian spring moss,
##      and `glade`'s geometric 412-year caliche Ancient defoliant Bleach-Scar hardpan (`0.0` ground emission!).
##   2. All `25` canonical flora species x `5` growth stages (`125` 1K alpha-scissored botanical leaf-card &
##      PBR prototypes), walk-in karst resurgence arch (`spring`), `22` spheroidal red-porphyry tors & whitewater
##      chute (`shutin`), walkable `18 m` sinkhole skylight roof cap + `12` `11-14.3 m` `selenite_crystal.gdshader`
##      sky-blue celestine megabeams + `23.5 m` fluted banded cave-onyx columns (`fenestre`), `15.5 m` arched
##      chert-breccia natural bridge (`glade`), and `+2,570 m` Carnelian *Erythrophyll* sky-island + inert
##      `ecof_mist_pylon` (`porphyryrelict`).
##   3. Interactive `set_cave_glow_mode("auto" | "day" | "dusk")` gating `495 nm` cyan-jade `tufabryum`
##      strictly to dusk/night cave arches & skylight throats (`0.0` in daylight; `0` on `shutin` / `porphyryrelict`!).
##   4. All `6` `OrganicLoft` fauna, hydrated `ria.glb` (`ra_east_*`) & `ancients.glb` buildings, Calamine-Brass
##      `KScript` spring-gauge stelae (`0` `Label3D`s), `11` trade cargo `.glb`s, and `4` `KHazard` kinds
##      (`crush`, `drown`, `fall`, `slip`).

const HollowPhys := preload("res://krator/biome/hollow_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const SpFloraAndKarst := preload("res://springhollows/sp_flora_and_karst.gd")
const SpFaunaAndWorks := preload("res://springhollows/sp_fauna_and_works.gd")
const SP_GROUND_SHADER := preload("res://shaders/springhollows_ground.gdshader")
const SELENITE_SHADER := preload("res://shaders/selenite_crystal.gdshader")

const STATION_MODES: Dictionary = {
	"spring": 0,
	"shutin": 1,
	"fenestre": 2,
	"glade": 3,
	"porphyryrelict": 4,
}

var _sp_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _ria_protos: Dictionary = {}
var _ancient_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _celestine_mats: Array[ShaderMaterial] = []
var _sunbeam_mi: MeshInstance3D = null
var _skylight_light: OmniLight3D = null

var _static_hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _cave_glow_mode: String = "auto" # "auto" | "day" | "dusk"
var _dusk_glow_k: float = 0.0
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "SpringhollowsRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "springhollows"


static func resolve_station_alias(station_id: String) -> String:
	return HollowPhys.resolve_station_id(station_id)


static func owns_dedicated_landforms() -> bool:
	return true


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var sid := HollowPhys.resolve_station_id(station_id)
	var specs: Dictionary = {
		"spring": [Vector2(28.0, -34.0), 7.2, Vector2(-68.0, 0.0), 4.2],
		"shutin": [Vector2(-52.0, -42.0), 9.5, Vector2(12.0, 2.0), 1.8],
		"fenestre": [Vector2(-24.0, -22.0), 6.2, Vector2(12.0, 10.0), -18.5],
		"glade": [Vector2(-16.0, -54.0), 6.4, Vector2(-38.0, -32.0), 1.2],
		"porphyryrelict": [Vector2(-48.0, -36.0), 8.2, Vector2(12.0, 8.0), 14.5],
	}
	if not specs.has(sid):
		return {}
	var r: Array = specs[sid]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey_base := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y)))
	if sid == "fenestre" and Vector2(ep.x, ep.y).length() > 10.0:
		ey_base = SpFloraAndKarst._eval_fenestre_roof_y(ep.x, ep.y, HollowPhys.site_for(sid))
	elif sid == "glade" and Vector2(ep.x + 38.0, ep.y + 12.0).length() < 36.0:
		ey_base = SpFloraAndKarst._eval_glade_roof_y(ep.x, ep.y, HollowPhys.site_for(sid))
	var ty_base := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y)))
	if sid == "fenestre":
		ty_base = 0.0
	return {"eye": Vector3(ep.x, ey_base + float(r[1]), ep.y), "target": Vector3(tp.x, ty_base + float(r[3]), tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var sid := HollowPhys.resolve_station_id(station_id)
	var rows_by_st: Dictionary = {
		"spring": [
			["High-Ria Spring Castellum, Karst Thermae & Skiff Landing", Vector2(46.0, -44.0), 7.5, Vector2(88.0, -78.0), 3.0],
			["Walk-In Resurgence Cave Arch & 495 nm Tufabryum Brow", Vector2(-58.0, -18.0), 4.8, Vector2(-96.0, 0.0), 5.5],
		],
		"shutin": [
			["High-Ria Counterweight Boat-Lift Hall & Wharf", Vector2(-24.0, -64.0), 8.0, Vector2(8.0, -104.0), 3.5],
			["Supercritical Red-Porphyry Whitewater Chute & Spheroidal Tors", Vector2(44.0, -34.0), 7.5, Vector2(-8.0, 0.0), 2.0],
		],
		"fenestre": [
			["Inside -26 m Cathedral — 14 m Sky-Blue Celestine Megabeams & Sapphire Sump", Vector2(-4.0, -4.0), 3.4, Vector2(24.0, 18.0), 4.5],
			["High-Ria Calamine-Zinc Foundry & Celestine Lapidary Post", Vector2(-84.0, -64.0), 7.0, Vector2(-120.0, -98.0), 3.0],
		],
		"glade": [
			["412-Year Caliche Bleach-Scar & Stranglervine Pioneer Front", Vector2(-88.0, 62.0), 7.5, Vector2(-148.0, 112.0), 1.5],
			["High-Ria Dry-Stone Saffron Press & Whorl-Olive Terraces", Vector2(-12.0, 62.0), 6.5, Vector2(24.0, 94.0), 2.5],
		],
		"porphyryrelict": [
			["Inert Zero-Glow Ancient Mist-Pylon & Contact Spring Tarn", Vector2(-34.0, -10.0), 6.2, Vector2(-68.0, 14.0), 2.5],
			["High-Ria Imperial Porphyry Stone Atelier & Quarry", Vector2(-90.0, -72.0), 6.8, Vector2(-126.0, -98.0), 2.8],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(sid, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := float(sampler.call("terrain_h", ep.x, ep.y)) + float(row[2])
		var ty := float(sampler.call("terrain_h", tp.x, tp.y)) + float(row[4])
		out.append({"label": "[POI] " + str(row[0]), "name": str(row[0]), "eye": Vector3(ep.x, ey, ep.y), "pos": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y), "walk": false})
	return out


func clear_pass() -> void:
	if _active_hazard_world != null and not _static_hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _static_hazard_ids:
				hz_set.call("remove", hid)
	_static_hazard_ids.clear()
	_ground_mats.clear()
	_water_mats.clear()
	_celestine_mats.clear()
	_sunbeam_mi = null
	_skylight_light = null
	placed_flora.clear()
	_cave_glow_mode = "auto"
	_dusk_glow_k = 0.0
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _sp_root != null and is_instance_valid(_sp_root):
		if _sp_root.get_parent() != null:
			_sp_root.get_parent().remove_child(_sp_root)
		_sp_root.free()
	_sp_root = Node3D.new()
	_sp_root.name = "SpringhollowsActiveRoot"
	add_child(_sp_root)


func _free_trade_cache() -> void:
	for v_t: Variant in _trade_cache.values():
		if is_instance_valid(v_t) and v_t is Node and (v_t as Node).get_parent() == null:
			(v_t as Node).free()
	_trade_cache.clear()


func _exit_tree() -> void:
	KitPbrHydrator.free_kit_dict(_ria_protos)
	KitPbrHydrator.free_kit_dict(_ancient_protos)
	_free_trade_cache()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_ria_protos)
		KitPbrHydrator.free_kit_dict(_ancient_protos)
		_free_trade_cache()


func _make_flora_leaf_mat(alb_abs: String, tint: Color = Color.WHITE, scissor: float = 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = scissor
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = tint
	m.albedo_texture = KitPbrHydrator.load_tex_cached(alb_abs, _tex_cache)
	m.roughness = 0.86
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.backlight_enabled = true
	m.backlight = Color(0.20, 0.24, 0.16)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var btex := repo + "/biomes/"
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["bark_cypress", "bark.juniper", Color(0.84, 0.80, 0.76), 0.88, 0.0, 0.82, true],
		["bark_oak", "bark.ironbark", Color(0.86, 0.84, 0.80), 0.88, 0.0, 0.82, true],
		["bark_pine", "bark.ponderosa", Color(0.84, 0.78, 0.74), 0.87, 0.0, 0.82, true],
		["bark_redbud", "bark.madrone", Color(0.84, 0.78, 0.80), 0.85, 0.0, 0.86, true],
		["bark_amber", "bark.amber", Color(0.88, 0.82, 0.74), 0.84, 0.0, 0.86, true],
		["bark_mossy", "bark.mossy", Color(0.84, 0.88, 0.82), 0.88, 0.0, 0.88, true],
		["bark_plane", "bark.plane", Color(0.86, 0.84, 0.80), 0.86, 0.0, 0.82, true],
		["wood_cypress", "wood.cedar.moorish", Color(0.82, 0.72, 0.58), 0.80, 0.0, 0.72, false],
		["rock_dolomite", "rock.limestone.karst", Color(0.84, 0.80, 0.71), 0.83, 0.0, 0.36, true],
		["rock_porphyry", "rock.megabreccia.polished", Color(0.52, 0.24, 0.29), 0.78, 0.0, 0.40, false],
		["stone_onyx", "stone.onyx", Color(0.90, 0.82, 0.68), 0.72, 0.0, 0.44, true],
		["stone_ashlar", "stone.marble.ashlar", Color(0.88, 0.85, 0.79), 0.80, 0.0, 0.52, false],
		["crystal_calcite", "stone.geode.druze", Color(0.94, 0.80, 0.52), 0.38, 0.04, 0.62, false],
		["rock_galena", "rock.galena", Color(0.46, 0.50, 0.56), 0.42, 0.74, 0.70, false],
		["organic_sponge", "ground.moss002", Color(0.24, 0.74, 0.64), 0.84, 0.0, 0.90, true],
		["organic_strangler", "ground.mycelium.crimson", Color(0.68, 0.28, 0.48), 0.84, 0.0, 0.86, true],
		["works_brass", "metal.bronze", Color(0.84, 0.68, 0.36), 0.44, 0.82, 0.75, false],
		["fauna_hide", "leather.shagreen.rayskin", Color(0.88, 0.88, 0.86), 0.80, 0.0, 0.90, true],
	]:
		var m := OhSereneFauna.make_pbr(
			lib + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.vertex_color_is_srgb = true
		m.emission_enabled = false
		m.clearcoat_enabled = false
		_mats[str(spec[0])] = m

	# Carnelian *Erythrophyll* 1K-PBR chitin, ruby & chalcedony materials (`0` emission!)
	for c_spec: Array in [
		["bark_carnelian_chitin", "arcflow/tex/carnelian.chitin", 0.85],
		["bark_carnelian_ruby", "arcflow/tex/carnelian.ruby", 0.84],
		["bark_carnelian_chalcedony", "arcflow/tex/carnelian.chalcedony", 0.84],
	]:
		var cm := StandardMaterial3D.new()
		cm.vertex_color_use_as_albedo = true
		cm.vertex_color_is_srgb = true
		cm.albedo_texture = tex_fn.call(btex + str(c_spec[1]) + ".albedo.webp") as Texture2D
		var cn: Texture2D = tex_fn.call(btex + str(c_spec[1]) + ".normal.webp") as Texture2D
		if cn != null:
			cm.normal_enabled = true
			cm.normal_texture = cn
		var cr: Texture2D = tex_fn.call(btex + str(c_spec[1]) + ".rough.webp") as Texture2D
		if cr != null:
			cm.roughness_texture = cr
		cm.roughness = float(c_spec[2])
		cm.metallic_specular = 0.14
		cm.clearcoat_enabled = false
		cm.emission_enabled = false
		_mats[str(c_spec[0])] = cm
	_mats["leaf_carnelian_fan"] = _make_flora_leaf_mat(btex + "drownlands/tex/fanCard.albedo.webp", Color(1.0, 0.88, 0.90), 0.26)
	(_mats["leaf_carnelian_fan"] as StandardMaterial3D).backlight = Color(0.28, 0.06, 0.08)

	# 1K Alpha-Scissored Botanical Leaf-Card Atlases from `core/materials/library/card.*` & regional `.webp` packs
	_mats["leaf_cypress"] = _make_flora_leaf_mat(lib + "card.pine/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_pine"] = _make_flora_leaf_mat(lib + "card.pine.b/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_oak"] = _make_flora_leaf_mat(lib + "card.lobed/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_orchard"] = _make_flora_leaf_mat(lib + "card.orchard.broad/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_tea"] = _make_flora_leaf_mat(lib + "card.crop.tea/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_saffron"] = _make_flora_leaf_mat(lib + "card.crop.saffron/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_watercress"] = _make_flora_leaf_mat(lib + "card.wingreed/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_maidenhair"] = _make_flora_leaf_mat(lib + "card.fan.lace/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_calaminefern"] = _make_flora_leaf_mat(lib + "card.fern/albedo.png", Color.WHITE, 0.28)
	_mats["leaf_zincviolet"] = _make_flora_leaf_mat(lib + "card.cushion.anemone/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_fireweed"] = _make_flora_leaf_mat(lib + "card.fireweed/albedo.png", Color.WHITE, 0.26)
	_mats["leaf_broad"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cloudoak.albedo.webp", Color.WHITE, 0.28)
	_mats["leaf_maple"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/maple.albedo.webp", Color.WHITE, 0.28)

	# 1. Dusk-Gated 495 nm Cyan-Jade `tufabryum` Curtain Material (`emission_energy_multiplier = 0.0` in day!)
	var tufa_m := OhSereneFauna.make_pbr(lib + "stone.travertine.tufa", tex_fn, Color(0.32, 0.72, 0.62), 0.78, 0.0, Vector3.ONE * 0.65, true)
	tufa_m.vertex_color_use_as_albedo = true
	tufa_m.vertex_color_is_srgb = true
	tufa_m.emission_enabled = true
	tufa_m.emission = Color(0.06, 0.60, 0.56) # 495 nm cyan-jade (#10988e)
	tufa_m.emission_energy_multiplier = 0.0 # Strictly 0.0 in daylight!
	tufa_m.clearcoat_enabled = false
	_mats["tufabryum_glow"] = tufa_m

	# 2. Subterranean Dark-Zone (`sky_openness_01 < 0.03`) `fenestreglowmush` Cold Phosphor Cap Material
	var gm_m := StandardMaterial3D.new()
	gm_m.vertex_color_use_as_albedo = true
	gm_m.vertex_color_is_srgb = true
	gm_m.albedo_color = Color(0.36, 0.90, 0.80)
	gm_m.roughness = 0.62
	gm_m.emission_enabled = true
	gm_m.emission = Color(0.13, 0.85, 0.73) # 495 nm (#22d8ba)
	gm_m.emission_energy_multiplier = 0.88
	gm_m.clearcoat_enabled = false
	_mats["glowmush_cap"] = gm_m

	# 3. 11-14.3 m Sky-Blue Celestine Megacrystal Shader (`res://shaders/selenite_crystal.gdshader`)
	var cel_sm := ShaderMaterial.new()
	cel_sm.shader = SELENITE_SHADER
	cel_sm.set_shader_parameter("selenite_alb", tex_fn.call(lib + "mineral.selenite/albedo.jpg"))
	cel_sm.set_shader_parameter("selenite_nrm", tex_fn.call(lib + "mineral.selenite/normal.jpg"))
	cel_sm.set_shader_parameter("body_tint", Color(0.54, 0.80, 0.97, 0.90))
	cel_sm.set_shader_parameter("scatter_cool", Color(0.50, 0.82, 0.98))
	cel_sm.set_shader_parameter("scatter_warm", Color(0.72, 0.88, 1.0))
	cel_sm.set_shader_parameter("base_roughness", 0.14)
	cel_sm.set_shader_parameter("refraction_strength", 0.030)
	cel_sm.set_shader_parameter("lamp_enabled", 0.45)
	cel_sm.set_shader_parameter("vent_daylight", 0.85)
	cel_sm.set_shader_parameter("well_glow_strength", 0.0)
	cel_sm.set_shader_parameter("scatter_gain", 0.55)
	_mats["celestine_shader"] = cel_sm

	# 4. Translucent Eyeless Alabaster-Craw Chitin & Sighted Glossy Cornea Eye + Mist/Sunbeam
	var alab := StandardMaterial3D.new()
	alab.vertex_color_use_as_albedo = true
	alab.vertex_color_is_srgb = true
	alab.albedo_color = Color(0.92, 0.90, 0.88)
	alab.roughness = 0.72
	alab.backlight_enabled = true
	alab.backlight = Color(0.22, 0.24, 0.26)
	alab.emission_enabled = false
	_mats["alabaster_chitin"] = alab

	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(0.03, 0.03, 0.04)
	eye_m.roughness = 0.03
	eye_m.emission_enabled = false
	_mats["cornea_eye"] = eye_m

	var mist_m := StandardMaterial3D.new()
	mist_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_m.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	mist_m.albedo_color = Color(0.88, 0.92, 0.94, 0.26)
	mist_m.roughness = 0.92
	mist_m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mist_m.billboard_keep_scale = true
	mist_m.emission_enabled = false
	_mats["whitewater_mist"] = mist_m

	var beam_m := StandardMaterial3D.new()
	beam_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	beam_m.albedo_color = Color(0.92, 0.96, 1.0, 0.045)
	_mats["sunbeam_cone"] = beam_m

	_flora_protos = SpFloraAndKarst.build_all_prototypes(_mats)
	_ria_protos = KitPbrHydrator.load_hydrated_kit("ria", repo, tex_fn, _kit_mat_cache)
	_ancient_protos = KitPbrHydrator.load_hydrated_kit("ancients", repo, tex_fn, _kit_mat_cache)
	_fauna = SpFaunaAndWorks.new()
	_assets_ready = true


func _make_ground_shader_mat(st_mode: int, use_vc: bool, prev: ShaderMaterial) -> ShaderMaterial:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String) -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "rock.limestone.karst"],
		["s1", "rock.megabreccia.polished"],
		["s2", "ground.gravel042"],
		["s3", "ground.sphagnum"],
		["s4", "ground.travertine.white"],
	]
	var sm := ShaderMaterial.new()
	sm.shader = SP_GROUND_SHADER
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
		var ta: Texture2D = tex_fn.call(ldir + "/albedo.jpg") as Texture2D
		var tn: Texture2D = tex_fn.call(ldir + "/normal.jpg") as Texture2D
		var tr: Texture2D = tex_fn.call(ldir + "/roughness.png") as Texture2D
		if ta != null:
			sm.set_shader_parameter(spref + "_alb", ta)
		if tn != null:
			sm.set_shader_parameter(spref + "_nrm", tn)
		if tr != null:
			sm.set_shader_parameter(spref + "_rgh", tr)
	return sm


func _bind_ground_and_water(world_root: Node3D, station_id: String) -> ShaderMaterial:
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

	# Roof-cap ground material (`use_vc = false` without `has_far_col_tex` so 3D normals drive cliff vs plateau turf!)
	var roof_mat := _make_ground_shader_mat(st_mode, false, null)
	roof_mat.set_shader_parameter("has_nc_tex", false)
	roof_mat.set_shader_parameter("has_far_col_tex", false)
	_ground_mats.append(roof_mat)

	# Cobalt-Sapphire Artesian Karst Water vs Foaming Turquoise Shut-In Whitewater!
	var w_shallow := Color(0.18, 0.64, 0.58)
	var w_deep := Color(0.04, 0.22, 0.54) # First-magnitude cobalt-sapphire depth attenuation!
	var w_rough := 0.06
	var w_flow := Vector2(0.09, 0.01)
	if station_id == "shutin":
		w_shallow = Color(0.42, 0.80, 0.78)
		w_deep = Color(0.08, 0.30, 0.38)
		w_rough = 0.12
		w_flow = Vector2(0.28, 0.02)
	elif station_id in ["fenestre", "glade"]:
		w_shallow = Color(0.16, 0.68, 0.66)
		w_deep = Color(0.03, 0.20, 0.56)
		w_rough = 0.05
		w_flow = Vector2(0.02, 0.01)

	var w_mat := OrganicLoft.make_depth_feathered_water_material(w_shallow, w_deep, w_rough, w_flow)
	_water_mats.append(w_mat)
	for root_scan: Variant in [world_root, far_root]:
		if root_scan == null:
			continue
		for w_ch: Node in (root_scan as Node).find_children("*Water*", "MeshInstance3D", true, false):
			var wmi := w_ch as MeshInstance3D
			if wmi != null:
				wmi.material_override = w_mat
	return roof_mat


func _register_hazards(station_id: String, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	_active_hazard_world = hazard_world

	var add_hz := func(hid: String, pos: Vector3, rad: float, h_m: float, spec_key: String) -> void:
		var spec := HollowPhys.hazard_spec(spec_key).duplicate(true)
		if spec.is_empty():
			return
		spec["shape"] = {"type": "cyl", "r": rad, "h": h_m, "y0": -h_m * 0.5, "y1": h_m * 0.5}
		var rec := KHazard.record(hid, pos, spec)
		rec["look"] = false
		hz_set.call("add", rec)
		_static_hazard_ids.append(hid)

	match station_id:
		"spring":
			add_hz.call("springhollows:sump", Vector3(-62.0, -5.8, 0.0), 22.0, 8.0, "sump")
			add_hz.call("springhollows:arch_slip", Vector3(-92.0, 0.4, 0.0), 14.0, 6.0, "crystal")
		"shutin":
			add_hz.call("springhollows:shutin", Vector3(0.0, 2.5, 0.0), 46.0, 12.0, "shutin")
			add_hz.call("springhollows:porphyry_slip", Vector3(0.0, 6.0, 16.0), 28.0, 10.0, "crystal")
		"fenestre":
			add_hz.call("springhollows:fenestre", Vector3(0.0, 2.2, 0.0), 14.0, 32.0, "fenestre")
			add_hz.call("springhollows:sump", Vector3(30.0, -24.85, 22.0), 20.0, 6.0, "sump")
			add_hz.call("springhollows:crystal", Vector3(18.0, -25.4, 16.0), 34.0, 16.0, "crystal")
		"glade":
			add_hz.call("springhollows:fenestre", Vector3(-38.0, 3.2, -36.0), 13.0, 20.0, "fenestre")
			add_hz.call("springhollows:sump", Vector3(-38.0, -13.85, -6.0), 14.0, 5.0, "sump")
		"porphyryrelict":
			add_hz.call("springhollows:crystal", Vector3(12.0, 22.0, 8.0), 44.0, 18.0, "crystal")
	return _static_hazard_ids.size()


func set_cave_glow_mode(mode: String) -> void:
	var m := mode.strip_edges().to_lower()
	if m in ["day", "dusk", "night", "auto"]:
		_cave_glow_mode = "dusk" if m == "night" else m
	_sync_diurnal_optics()


func get_cave_glow_mode() -> String:
	return _cave_glow_mode


func get_dusk_glow_k() -> float:
	return _dusk_glow_k


func _is_currently_dusk_or_night() -> bool:
	if _cave_glow_mode == "day":
		return false
	if _cave_glow_mode == "dusk":
		return true
	var host := get_parent()
	if host != null:
		var sky_node: Variant = host.get("sky")
		if sky_node != null:
			var hr: Variant = sky_node.get("hour")
			if hr != null:
				var h := fposmod(float(hr), 24.0)
				return h < 6.4 or h > 17.8
	return false


func _sync_diurnal_optics() -> void:
	var is_night := _is_currently_dusk_or_night()
	var has_cavern := _active_station in ["spring", "fenestre", "glade"]
	var glow_eval := HollowPhys.cave_mouth_glow_at(0.19, 0.88, is_night and has_cavern)
	_dusk_glow_k = float(glow_eval["biolum_radiance_01"]) if has_cavern else 0.0

	if _mats.has("tufabryum_glow"):
		var tm := _mats["tufabryum_glow"] as StandardMaterial3D
		tm.emission_energy_multiplier = (1.18 * _dusk_glow_k) if (_dusk_glow_k > 0.001) else 0.0

	if _sunbeam_mi != null and is_instance_valid(_sunbeam_mi):
		_sunbeam_mi.visible = not is_night

	var cur_hr := 14.5
	var host := get_parent()
	if host != null:
		var sky_h: Variant = host.get("sky")
		if sky_h != null and sky_h.get("hour") != null:
			cur_hr = fposmod(float(sky_h.get("hour")), 24.0)
	var sky_bounce_w := 0.0
	if not is_night:
		sky_bounce_w = 0.86
	elif cur_hr >= 17.5 and cur_hr <= 19.6:
		# Twilight sky bounce through the 18 m sinkhole skylight at dusk (`0.0` in deep night `h < 5.8` or `h > 19.6`!)
		sky_bounce_w = 0.44 * (1.0 - clampf((cur_hr - 18.4) / 1.2, 0.0, 1.0))

	if _skylight_light != null and is_instance_valid(_skylight_light):
		_skylight_light.visible = sky_bounce_w > 0.005
		_skylight_light.light_energy = sky_bounce_w

	for csm: ShaderMaterial in _celestine_mats:
		if csm != null:
			var cel_w := 1.0 if (not is_night) else (0.55 if sky_bounce_w > 0.01 else 0.0)
			csm.set_shader_parameter("vent_daylight", 0.88 * cel_w)
			csm.set_shader_parameter("lamp_enabled", 0.45 * cel_w)
			csm.set_shader_parameter("scatter_gain", 0.55 * cel_w)

	# Enforce zero-night-glow sky-coupled fog invariant (`volumetric_fog_emission_energy == 0.0`)!
	if host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null:
			var s_env := sky_n.get("env") as Environment
			if s_env != null:
				s_env.volumetric_fog_emission_energy = 0.0
				s_env.volumetric_fog_albedo = Color(0.84, 0.88, 0.88)
		var wenv := host.get("world_env") as WorldEnvironment
		if wenv != null and wenv.environment != null:
			wenv.environment.volumetric_fog_emission_energy = 0.0
			wenv.environment.volumetric_fog_albedo = Color(0.84, 0.88, 0.88)


func apply_station(world_root: Node3D, station_id: String, sampler: RefCounted, hazard_world: Variant = null) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_assets()
	var sid := HollowPhys.resolve_station_id(station_id)
	_active_station = sid
	_active_sampler = sampler

	var roof_mat := _bind_ground_and_water(world_root, sid)
	var fl_stats := SpFloraAndKarst.scatter_station_flora(_sp_root, sid, sampler, _flora_protos, placed_flora)
	var lf_stats := SpFloraAndKarst.build_station_karst_and_landforms(_sp_root, sid, sampler, _mats, roof_mat)
	_sunbeam_mi = lf_stats.get("sunbeam", null) as MeshInstance3D
	_skylight_light = lf_stats.get("skylight_light", null) as OmniLight3D
	_celestine_mats.clear()
	for cm_v: Variant in lf_stats.get("celestine_mats", []):
		if cm_v is ShaderMaterial:
			_celestine_mats.append(cm_v as ShaderMaterial)

	var fw_stats: Dictionary = _fauna.populate_fauna_and_works(_sp_root, sid, sampler, _ria_protos, _ancient_protos, _mats, _trade_cache)
	var hz_n := _register_hazards(sid, hazard_world)
	_sync_diurnal_optics()

	last_stats = {
		"biome": "springhollows",
		"station": sid,
		"species_counts": fl_stats.get("species_counts", {}),
		"stage_counts": fl_stats.get("stage_counts", [0, 0, 0, 0, 0]),
		"trees": int(fl_stats.get("trees", 0)),
		"trees_placed": int(fl_stats.get("trees", 0)),
		"understory": int(fl_stats.get("understory", 0)),
		"understory_placed": int(fl_stats.get("understory", 0)),
		"landforms": int(lf_stats.get("landforms", 0)),
		"landforms_placed": int(lf_stats.get("landforms", 0)),
		"fauna": int(fw_stats.get("fauna_count", 0)),
		"structures": int(fw_stats.get("structures", 0)),
		"trade_goods": int(fw_stats.get("trade_goods", 0)),
		"hazards": hz_n,
	}
	return last_stats


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_clock += delta
	_sync_diurnal_optics()
	if _fauna != null:
		_fauna.tick_fauna(delta, _clock, _is_currently_dusk_or_night())
