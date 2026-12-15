extends Node3D
## Godot-Native 1K-PBR Regional Look, 3 km Pressure-Banded Colonial Cliff Lungs, 25-Form 5-Stage
## Breath-Coupled Alien Flora, 6-Limbed Endemic Hexapods, Talovolci Cloud-Giant Architecture,
## Walkable `Bredoladra` Lung-Stair & `Huscos` Bridge, and Live `"LUNG.breath"` `KHazardWorld` Pass
## for Clivobredos (`godot/clivobredos/cb_region_look.gd`).
##
## Covers all 6 Clivobredos stations:
##   1. `mouths`      — +3,001 m Paramo Lip, Steaming Uxomouthos Mouths, Uelos Wells, Gunglomagos Lawns & +1,250 m Cloud Sea
##   2. `bells`       — +529 m Dense-Air Hyperjungle Scarp Foot, Andemouthos Intake Bells & Violet Strainer Fringes
##   3. `stair`       — +2,023 m Cloud-Belt Ravines, Walkable Bredoladra Lung-Stair, Fallen 8 m Huscos Bridge & Spiral Forest
##   4. `husks`       — +2,380 m Sturzstrom Husk-Landslide Chute, Young Pioneer Lungs & Taboo Left-Handed Levtobredos Mirror Lung
##   5. `mariobredos` — +3,120 m Mariobreduuelos Talovolci Crest-Well Hamlet, Ropewalk, Comb-Press & Rinolinos Crop Terraces
##   6. `tin-flume`   — +740 m Gowld Bruk Cassiterite Placer Sluice, Ancient Viaduct Ashlar Pier & Lower Intake Bells

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")
const CbGroundPass := preload("res://clivobredos/cb_ground_pass.gd")
const CbLungFlora := preload("res://clivobredos/cb_lung_flora.gd")
const CbFauna := preload("res://clivobredos/cb_fauna.gd")
const CbLandformsAndCulture := preload("res://clivobredos/cb_landforms_and_culture.gd")

var _cb_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _pbr_mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _struct_meshes: Dictionary = {}
var _flora_mats: Dictionary = {}
var _anim_mats: Array[ShaderMaterial] = []
var _kit_protos: Dictionary = {}
var _prop_protos: Dictionary = {}
var _soft_puff_tex: ImageTexture = null

var _ground_pass: RefCounted = null
var _fauna: RefCounted = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_hazard_world: Variant = null
var _active_layout: Dictionary = {}
var _env_hazard_ids: Array[String] = []
var _added_taboo_ids: Array[String] = []

var _mouth_steam_emitters: Array[CPUParticles3D] = []
var _cap_cloud_emitters: Array[CPUParticles3D] = []
var _spore_puff_emitters: Array[CPUParticles3D] = []
var _bell_cold_emitters: Array[CPUParticles3D] = []

# Weather / season / test clock parameters (`day_offset = 12.0` avoids game-day-0 morning giant eclipse;
# `summer_override = NAN` uses `KSeason`, or set `-1.0` for midwinter night cold-breath reversal `-0.20`!)
var day_offset: float = 12.0
var summer_override: float = NAN
var cloud_cover: float = 0.0
var wind_mps: float = 7.0
var force_breath_override: float = NAN

var last_stats: Dictionary = {}
var last_engines: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "clivobredos"


func _ready() -> void:
	_cb_root = Node3D.new()
	_cb_root.name = "ClivobredosRegionPassRoot"
	add_child(_cb_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_unparented_protos()


func _free_unparented_protos() -> void:
	for k: Variant in _kit_protos.keys():
		var v1: Variant = _kit_protos[k]
		if v1 != null and is_instance_valid(v1) and (v1 is Node):
			var n := v1 as Node
			if n.get_parent() == null:
				n.free()
	_kit_protos.clear()
	for k2: Variant in _prop_protos.keys():
		var v2: Variant = _prop_protos[k2]
		if v2 != null and is_instance_valid(v2) and (v2 is Node):
			var n2 := v2 as Node
			if n2.get_parent() == null:
				n2.free()
	_prop_protos.clear()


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
			var tab_v: Variant = hz_set.get("taboos")
			if tab_v is Array:
				var tab_arr: Array = tab_v
				for i_t: int in range(tab_arr.size() - 1, -1, -1):
					if tab_arr[i_t] is Dictionary and _added_taboo_ids.has(str((tab_arr[i_t] as Dictionary).get("id", ""))):
						tab_arr.remove_at(i_t)
	_env_hazard_ids.clear()
	_added_taboo_ids.clear()
	_mouth_steam_emitters.clear()
	_cap_cloud_emitters.clear()
	_spore_puff_emitters.clear()
	_bell_cold_emitters.clear()
	if _fauna != null:
		_fauna.clear_all()
	if _cb_root != null:
		for ch: Node in _cb_root.get_children():
			_cb_root.remove_child(ch)
			ch.free()
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	_active_hazard_world = null
	_active_layout = {}


func set_weather_override(p_day: float = 12.0, p_summer: float = NAN, p_cloud: float = 0.0, p_wind: float = 7.0, p_force_breath: float = NAN) -> void:
	day_offset = p_day
	summer_override = p_summer
	cloud_cover = clampf(p_cloud, 0.0, 1.0)
	wind_mps = maxf(0.0, p_wind)
	force_breath_override = p_force_breath


func _process(delta: float) -> void:
	if _cb_root == null or not _cb_root.visible or _active_station == "":
		return
	var dt := clampf(delta, 0.0, 0.1)
	var hr := 11.6
	var env: Environment = null
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			if (sky_v as Object).get("hour") != null:
				hr = float((sky_v as Object).get("hour"))
			if (sky_v as Object).get("env") is Environment:
				env = (sky_v as Object).get("env") as Environment
	sync_clock_and_breath(hr, env)
	if _fauna != null:
		_fauna.step(dt, _active_sampler)


func sync_clock_and_breath(hour: float, env: Environment = null) -> Dictionary:
	var h_mod := fposmod(hour, 24.0)
	var t_days := floorf(day_offset) + h_mod / 24.0
	var w_dict := {"wet": 0.90, "cloud": cloud_cover, "wind": wind_mps}
	if not is_nan(summer_override):
		w_dict["summer"] = clampf(summer_override, -1.0, 1.0)
	BreathStates.lung_now = [t_days, w_dict]

	var eng := BreathStates.lung_engines(t_days, w_dict)
	var b := float(eng["b"])
	if not is_nan(force_breath_override):
		b = clampf(force_breath_override, -1.0, 1.0)
		eng["b"] = b
	last_engines = eng

	var latent := float(eng["latent"])
	var u_draw := clampf(b, 0.0, 1.0)
	var u_cold := clampf(-b / 0.20, 0.0, 1.0)
	var u_slack := 1.0 - smoothstep(0.05, 0.25, absf(b))
	var u_latent_s := clampf((latent / 0.30) * 0.42 + u_draw * 0.72, 0.0, 1.15)

	for sm: ShaderMaterial in _anim_mats:
		if sm == null:
			continue
		sm.set_shader_parameter("u_breath", b)
		sm.set_shader_parameter("u_latent_s", u_latent_s)
		sm.set_shader_parameter("u_draw", u_draw)
		sm.set_shader_parameter("u_cold", u_cold)
		sm.set_shader_parameter("u_slack", u_slack)

	if _fauna != null:
		_fauna.set_breath_state(b)

	var night_k := maxf(smoothstep(17.4, 20.4, h_mod), 1.0 - smoothstep(4.6, 7.2, h_mod))
	if _ground_pass != null:
		_ground_pass.update_night_and_deck(h_mod, night_k)
	if env != null:
		_sync_cb_env(env, _active_station, night_k)

	# Couple particle FX strictly to live breath state (0 emissive, vertex-lit!)
	var steam_on := b > 0.03
	var cap_on := b > 0.48
	var spore_on := b > 0.58
	var cold_on := b < -0.02

	for p_st: CPUParticles3D in _mouth_steam_emitters:
		if is_instance_valid(p_st):
			p_st.emitting = steam_on
			p_st.visible = steam_on
			p_st.initial_velocity_min = 1.8 + 4.8 * u_draw
			p_st.initial_velocity_max = 3.2 + 7.2 * u_draw
	for p_cc: CPUParticles3D in _cap_cloud_emitters:
		if is_instance_valid(p_cc):
			p_cc.emitting = cap_on
			p_cc.visible = cap_on
	for p_sp: CPUParticles3D in _spore_puff_emitters:
		if is_instance_valid(p_sp):
			p_sp.emitting = spore_on
			p_sp.visible = spore_on
	for p_cd: CPUParticles3D in _bell_cold_emitters:
		if is_instance_valid(p_cd):
			p_cd.emitting = cold_on
			p_cd.visible = cold_on
			p_cd.initial_velocity_min = 1.4 + 2.8 * u_cold
			p_cd.initial_velocity_max = 2.6 + 4.2 * u_cold

	return eng


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


static func get_soft_puff_texture(cache_ref: Variant = null) -> ImageTexture:
	# Smooth 64x64 radial Gaussian-wisp alpha texture so CPUParticles3D never render blocky squares!
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y: int in range(64):
		var fy := (float(y) + 0.5) / 32.0 - 1.0
		for x: int in range(64):
			var fx := (float(x) + 0.5) / 32.0 - 1.0
			var r2 := fx * fx + fy * fy
			var ang := atan2(fy, fx)
			var wisp := 1.0 + 0.14 * sin(ang * 3.0) + 0.08 * cos(ang * 5.0 + r2 * 4.0)
			var d := clampf(sqrt(r2) * wisp, 0.0, 1.0)
			var a := pow(1.0 - d, 2.2)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")
	if not _assets_ready:
		_assets_ready = true
		_soft_puff_tex = get_soft_puff_texture()
		_flora_mats = CbLungFlora.build_all_prototypes(_flora_protos, _struct_meshes, repo, tf)
		_anim_mats = CbLungFlora.get_animated_shader_materials(_flora_mats)

		# Matte-organic 1K-PBR geological, architectural & trade-cargo materials (`0` emissive!)
		_pbr_mats["breccia_stone"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.54, 0.52, 0.48), 0.88, 0.0, Vector3(0.28, 0.28, 0.28), true)
		_pbr_mats["ancient_ashlar"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia.polished", tf, Color(0.62, 0.60, 0.56), 0.78, 0.0, Vector3(0.32, 0.32, 0.32), true)
		_pbr_mats["moss_cap"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tf, Color(0.26, 0.46, 0.18), 0.92, 0.0, Vector3(0.50, 0.50, 0.50), true)
		_pbr_mats["rinolinos_gutter"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tf, Color(0.38, 0.50, 0.42), 0.62, 0.0, Vector3(1.4, 1.4, 1.4), false)
		_pbr_mats["timber_oak"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.42, 0.32, 0.22), 0.86, 0.0, Vector3(1.4, 1.8, 1.4), false)
		_pbr_mats["scinropos_cord"] = OhSereneFauna.make_pbr(lib + "bark.cord.braided", tf, Color(0.70, 0.34, 0.24), 0.82, 0.0, Vector3(2.4, 2.4, 2.4), false)
		_pbr_mats["breacan_plaid"] = OhSereneFauna.make_pbr(lib + "surface.fleece", tf, Color(0.64, 0.24, 0.22), 0.88, 0.0, Vector3(2.4, 2.4, 2.4), false)
		_pbr_mats["horn_ivory"] = OhSereneFauna.make_pbr(lib + "bone.horn", tf, Color(0.84, 0.79, 0.68), 0.70, 0.0, Vector3(2.0, 2.0, 2.0), false)
		_pbr_mats["bronze_carved"] = OhSereneFauna.make_pbr(lib + "rock.granite.tor", tf, Color(0.56, 0.43, 0.24), 0.58, 0.24, Vector3(1.6, 1.6, 1.6), false)
		_pbr_mats["tin_ingot"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia.polished", tf, Color(0.68, 0.70, 0.73), 0.48, 0.35, Vector3(1.8, 1.8, 1.8), false)

		for mk: String in _pbr_mats.keys():
			if _pbr_mats[mk] is StandardMaterial3D:
				var sm_p := _pbr_mats[mk] as StandardMaterial3D
				sm_p.emission_enabled = false
				sm_p.clearcoat_enabled = false
				if sm_p.metallic < 0.1:
					sm_p.metallic_specular = 0.14

		_pbr_mats["steam_puff"] = _make_soft_particle_mat(Color(0.90, 0.93, 0.96, 0.42))
		_pbr_mats["cap_cloud"] = _make_soft_particle_mat(Color(0.94, 0.96, 0.98, 0.56))
		_pbr_mats["spore_puff"] = _make_soft_particle_mat(Color(0.82, 0.66, 0.40, 0.42))
		_pbr_mats["cold_mist"] = _make_soft_particle_mat(Color(0.84, 0.91, 0.98, 0.46))

		_load_hydrated_talovolci_kit_and_props()

	if _ground_pass == null:
		_ground_pass = CbGroundPass.new()
	_ground_pass.ensure_resources(repo, tf)
	if _fauna == null:
		_fauna = CbFauna.new()
	_fauna.ensure_materials(repo, tf)


func _make_soft_particle_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _soft_puff_tex
	m.albedo_color = col
	m.roughness = 0.96
	m.metallic = 0.0
	m.metallic_specular = 0.04
	m.emission_enabled = false
	return m


func _build_talovolci_kit_fam_materials() -> Dictionary:
	var lib := _repo_root() + "/core/materials/library/"
	var tf := Callable(self, "_tex")
	var specs := {
		"rubble": ["rock.old_stone_wall", Color(0.68, 0.64, 0.59), 0.88, 0.0, 0.38],
		"granite": ["rock.granite.tor", Color(0.72, 0.70, 0.66), 0.84, 0.0, 0.36],
		"basalt": ["rock.basalt.polygonal", Color(0.42, 0.43, 0.46), 0.84, 0.0, 0.42],
		"ashlar": ["rock.sandstone_blocks_04", Color(0.75, 0.70, 0.61), 0.82, 0.0, 0.38],
		"paving": ["rock.large_sandstone_blocks", Color(0.62, 0.59, 0.54), 0.86, 0.0, 0.40],
		"cobble": ["rock.rock_wall_11", Color(0.56, 0.54, 0.50), 0.88, 0.0, 0.48],
		"chiselled": ["rock.hewn.drillmarked", Color(0.72, 0.69, 0.63), 0.80, 0.0, 0.46],
		"marble": ["rock.marble.white", Color(0.84, 0.82, 0.78), 0.74, 0.0, 0.42],
		"mosaic": ["rock.marble012", Color(0.76, 0.68, 0.56), 0.76, 0.0, 0.56],
		"brickBand": ["rock.laterite", Color(0.68, 0.36, 0.25), 0.86, 0.0, 0.52],
		"pantile": ["rock.sandstone.bedded.red", Color(0.66, 0.35, 0.22), 0.82, 0.0, 0.58],
		"slate": ["bark.wavy.slate", Color(0.33, 0.36, 0.41), 0.78, 0.0, 0.56],
		"daub": ["rock.loess", Color(0.82, 0.75, 0.62), 0.90, 0.0, 0.46],
		"plain": ["rock.loess", Color(0.76, 0.70, 0.61), 0.90, 0.0, 0.46],
		"earth": ["rock.ground111", Color(0.46, 0.38, 0.28), 0.92, 0.0, 0.45],
		"oak": ["bark.whorled", Color(0.48, 0.35, 0.23), 0.86, 0.0, 0.62],
		"carvedWood": ["bark.carved", Color(0.54, 0.38, 0.24), 0.84, 0.0, 0.72],
		"endgrain": ["bark.cedar.red", Color(0.52, 0.38, 0.25), 0.86, 0.0, 0.70],
		"tarred": ["bark.char", Color(0.24, 0.21, 0.19), 0.86, 0.0, 0.65],
		"thatch": ["bark.coir", Color(0.72, 0.60, 0.35), 0.92, 0.0, 0.64],
		"turf": ["bark.mossy", Color(0.30, 0.48, 0.20), 0.92, 0.0, 0.52],
		"wicker": ["bark.cord.braided", Color(0.66, 0.52, 0.34), 0.88, 0.0, 0.85],
		"bone": ["bone.horn", Color(0.84, 0.79, 0.68), 0.74, 0.0, 0.80],
		"tartan": ["surface.fleece", Color(0.64, 0.23, 0.21), 0.90, 0.0, 0.95],
		"ogham": ["bark.carved.b", Color(0.36, 0.44, 0.55), 0.82, 0.0, 0.85],
		"triskele": ["bark.carved", Color(0.70, 0.53, 0.26), 0.70, 0.28, 0.80],
		"bronze": ["rock.basalt.oxidised", Color(0.58, 0.44, 0.25), 0.62, 0.32, 0.55],
		"gold": ["rock.cut.polished", Color(0.78, 0.62, 0.26), 0.56, 0.40, 0.65],
		"iron": ["rock.ironstone.banded", Color(0.32, 0.33, 0.36), 0.66, 0.34, 0.60],
		"glow": ["bark.char", Color(0.34, 0.28, 0.23), 0.88, 0.0, 0.65],
	}
	var fam_mats: Dictionary = {}
	for fk: String in specs.keys():
		var row: Array = specs[fk]
		var sm := OhSereneFauna.make_pbr(
			lib + str(row[0]), tf, row[1] as Color, float(row[2]), float(row[3]),
			Vector3.ONE * float(row[4]), true
		)
		sm.emission_enabled = false
		sm.clearcoat_enabled = false
		if sm.metallic < 0.1:
			sm.metallic_specular = 0.14
		fam_mats[fk] = sm

	# Non-glowing dark slate-tinted window glass for `paneClear` and `paneLit`
	var glass_m := StandardMaterial3D.new()
	glass_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_m.albedo_color = Color(0.20, 0.26, 0.30, 0.62)
	glass_m.roughness = 0.34
	glass_m.metallic = 0.10
	glass_m.metallic_specular = 0.24
	glass_m.emission_enabled = false
	glass_m.clearcoat_enabled = false
	fam_mats["paneClear"] = glass_m
	fam_mats["paneLit"] = glass_m
	return fam_mats


func _load_hydrated_talovolci_kit_and_props() -> void:
	# 1. Load hydrated `res://data/kits/talovolci.glb` (69.12 MB, 66 prototypes) via GLTFDocument
	#    and bind verified hydrated 1K-PBR materials onto all 42 GLTF surface materials!
	var fam_mats := _build_talovolci_kit_fam_materials()
	var meta_protos: Dictionary = {}
	if FileAccess.file_exists("res://data/kits/talovolci.glb.json"):
		var md = KData.read_json("res://data/kits/talovolci.glb.json")
		if md is Dictionary and md.get("prototypes") is Dictionary:
			meta_protos = md["prototypes"]

	var kit_abs := ProjectSettings.globalize_path("res://data/kits/talovolci.glb")
	if FileAccess.file_exists(kit_abs) and FileAccess.get_file_as_bytes(kit_abs).size() > 1024:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(kit_abs, st) == OK:
			var swap: Dictionary = {}
			var gmats: Array = st.json.get("materials", [])
			var imported: Array = st.get_materials()
			for i_m: int in range(mini(gmats.size(), imported.size())):
				var imp = imported[i_m]
				if imp == null:
					continue
				var gmat: Dictionary = gmats[i_m]
				var ex: Dictionary = gmat.get("extras", {})
				var fam := str(ex.get("fam", ""))
				if fam == "" and str(gmat.get("name", "")).begins_with("talovolci."):
					fam = str(gmat["name"]).trim_prefix("talovolci.")
				if fam_mats.has(fam):
					swap[imp] = fam_mats[fam]

			var sc_root := doc.generate_scene(st) as Node3D
			if sc_root != null:
				var holder: Node = sc_root
				if sc_root.get_child_count() == 1 and sc_root.get_child(0).get_child_count() > 1:
					holder = sc_root.get_child(0)
				for ch: Node in holder.get_children():
					if ch is Node3D:
						holder.remove_child(ch)
						var nm := String(ch.name)
						var pkey := nm.replace("__v", "#")
						var surf_list: Array = (meta_protos.get(pkey, {}) as Dictionary).get("surfaces", [])
						_bind_kit_proto_materials(ch as Node3D, swap, fam_mats, surf_list)
						_strip_all_emissives(ch)
						_kit_protos[nm] = ch
						if nm.contains("__v"):
							var parts := nm.split("__v")
							var base := parts[0]
							_kit_protos[base] = ch
							_kit_protos[base + "#" + parts[1]] = ch
				sc_root.free()

	# 2. Load hydrated `res://data/characters/pieces/props/msh_talovolci_*.glb` weapons & shields!
	for pid: String in [
		"msh_talovolci_gallic_spear",
		"msh_talovolci_long_oval_shield",
		"msh_talovolci_hexagonal_shield",
		"msh_talovolci_la_tene_long_sword",
		"msh_talovolci_round_shield",
	]:
		var p_abs := ProjectSettings.globalize_path("res://data/characters/pieces/props/" + pid + ".glb")
		if FileAccess.file_exists(p_abs) and FileAccess.get_file_as_bytes(p_abs).size() > 1024:
			var doc2 := GLTFDocument.new()
			var st2 := GLTFState.new()
			if doc2.append_from_file(p_abs, st2) == OK:
				var pr_node := doc2.generate_scene(st2) as Node3D
				if pr_node != null:
					_strip_all_emissives(pr_node)
					_prop_protos[pid] = pr_node


static func _bind_kit_proto_materials(proto: Node3D, swap: Dictionary, fam_mats: Dictionary, surf_list: Array) -> void:
	var s_idx := 0
	var fallback_mat: Material = fam_mats.get("rubble", null) as Material
	var stack: Array[Node] = []
	for ch0: Node in proto.get_children():
		stack.append(ch0)
	while not stack.is_empty():
		var cur: Node = stack.pop_front()
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			var mi := cur as MeshInstance3D
			var msh := mi.mesh
			for si: int in range(msh.get_surface_count()):
				var orig := msh.surface_get_material(si)
				var chosen: Material = null
				if orig != null and swap.has(orig):
					chosen = swap[orig] as Material
				elif s_idx < surf_list.size():
					var s_fam := str((surf_list[s_idx] as Dictionary).get("fam", ""))
					if fam_mats.has(s_fam):
						chosen = fam_mats[s_fam] as Material
				if chosen == null and orig is BaseMaterial3D and (orig as BaseMaterial3D).albedo_texture == null:
					chosen = fallback_mat
				if chosen != null:
					msh.surface_set_material(si, chosen)
					mi.set_surface_override_material(si, chosen)
				s_idx += 1
		for ch: Node in cur.get_children():
			stack.append(ch)


static func _strip_all_emissives(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override is StandardMaterial3D:
			var mo := (mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			mo.emission_enabled = false
			mi.material_override = mo
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm := mi.get_surface_override_material(si)
				if sm == null:
					sm = mi.mesh.surface_get_material(si)
				if sm is StandardMaterial3D and (sm as StandardMaterial3D).emission_enabled:
					var dup := (sm as StandardMaterial3D).duplicate() as StandardMaterial3D
					dup.emission_enabled = false
					mi.set_surface_override_material(si, dup)
	for ch: Node in n.get_children():
		_strip_all_emissives(ch)


# ==============================================================================
# CURATED HERO CAMERAS & `[Lung]` / `[Flora]` / `[Fauna]` / `[Culture]` POIs
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	# [ex, ez, eye_agl, tx, tz, tgt_agl] — eye & target ground heights sampled independently!
	var spec := [-34.0, -14.0, 5.2, -4.0, -42.0, 3.2]
	match station_id:
		"mouths":
			spec = [-34.0, -14.0, 5.2, -4.0, -42.0, 3.2]
		"bells":
			spec = [-34.0, -24.0, 4.4, -12.0, 26.0, 5.5]
		"stair":
			spec = [-38.0, -32.0, 5.2, -16.0, 24.0, 4.5]
		"husks":
			spec = [-44.0, 48.0, 5.8, -8.0, -18.0, 2.2]
		"mariobredos":
			spec = [-44.0, -44.0, 5.2, -11.0, -72.0, 3.2]
		"tin-flume":
			spec = [-44.0, -40.0, 4.8, 16.0, 24.0, 4.8]
	return _cam_pair(sampler, float(spec[0]), float(spec[1]), float(spec[2]), float(spec[3]), float(spec[4]), float(spec[5]))


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var out: Array = []
	match station_id:
		"mouths":
			var p_lawn := _cam_pair(sampler, 16.0, -8.0, 3.4, 42.0, 28.0, 1.1)
			out.append({"label": "[Breath Meadow] Gunglomagos Fall-Out Lawn, Plume-Chalices, Dew-Coils & Argali", "eye": p_lawn["eye"], "target": p_lawn["target"]})
			var p_maw := _cam_pair(sampler, -6.2, -19.2, 1.85, 0.8, -24.8, 0.55)
			out.append({"label": "[Fauna] Six-Limbed Mouth-Maw (Moudomauos) Ambushing Beside Uelos Condensate Well", "eye": p_maw["eye"], "target": p_maw["target"]})
		"bells":
			var p_eb := _cam_pair(sampler, 66.0, -16.0, 3.4, 86.0, 24.0, 4.8)
			out.append({"label": "[Intake Bell] East Andemouthos Bell, Violet Strainer Fringes & Cold-Cups", "eye": p_eb["eye"], "target": p_eb["target"]})
		"stair":
			var p_br := _cam_pair(sampler, 18.0, 16.0, 4.6, 48.0, -8.0, 1.6)
			out.append({"label": "[Husk Bridge] Fallen 8 m Huscos Dead-Lung Ravine Bridge & Husk-Velvet", "eye": p_br["eye"], "target": p_br["target"]})
			var p_rc := _cam_pair(sampler, -22.5, 13.5, 3.4, -14.2, 20.5, 2.7)
			out.append({"label": "[Fauna & Stair] Bredoladra Lung-Stair Rungs, Scinropos Hawsers & Six-Limbed Ring-Crawlers", "eye": p_rc["eye"], "target": p_rc["target"]})
		"husks":
			var p_mir := _cam_pair(sampler, 40.0, 126.0, 4.8, 66.0, 104.0, 2.8)
			out.append({"label": "[Taboo Mirror Lung] Left-Handed Levtobredos Mirror Lung, Levtonemetos Shrine & Mouth-Maw", "eye": p_mir["eye"], "target": p_mir["target"]})
		"mariobredos":
			var p_tr := _cam_pair(sampler, 24.0, -34.0, 4.8, -26.0, -10.0, 3.4)
			out.append({"label": "[Talovolci Hamlet] Fog-Irrigated Rinolinos Terraces, Ropewalk & Pack Goats", "eye": p_tr["eye"], "target": p_tr["target"]})
		"tin-flume":
			var p_lb := _cam_pair(sampler, 10.0, 2.0, 3.8, 34.0, 42.0, 5.0)
			out.append({"label": "[Gowld Bruk] 1.46 atm Violet-Teal Intake Bell, Ancient Viaduct Pier & Tin Pigs", "eye": p_lb["eye"], "target": p_lb["target"]})
	return out


static func _cam_pair(sampler: RefCounted, ex: float, ez: float, e_agl: float, tx: float, tz: float, t_agl: float) -> Dictionary:
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {
		"eye": Vector3(ex, eg + e_agl, ez),
		"target": Vector3(tx, tg + t_agl, tz),
	}


# ==============================================================================
# MAIN STATION ORCHESTRATOR (`apply_station`)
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
	if biome_id != "clivobredos" or world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_cb_root.visible = true
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam
	_active_hazard_world = hazard_world

	var avoid_2d: Array = []

	# 1. Ground 1K-PBR Shader, Night-Dimmed `Uelos` Water, Smooth Stream Ribbon & `+1,250 m` Diurnal Cloud-Sea Deck
	var far_tr: Node3D = get_parent().get("far_terrain_root") as Node3D if (get_parent() != null and get_parent().get("far_terrain_root") is Node3D) else null
	var gst: Dictionary = _ground_pass.apply_ground_shader(station_id, world_root, far_tr, sampler)
	_ground_pass.build_smooth_stream_sheet(_cb_root, station_id, sampler)
	_ground_pass.build_cloud_sea_deck(_cb_root, station_id, 11.6, 0.0)
	_pbr_mats["uelos_water"] = _ground_pass._active_water_mat

	# 2. Colonial Cliff-Lung Layout & 3D Pressure-Banded Flues (`lring`, `lbore`, `ljoint`, `lmouth`, `lbell`, `lhusk`, `lyoungtip`)
	_active_layout = CbLungFlora.layout_station_lungs(station_id, sampler)
	for mv: Variant in _active_layout["mouths"]:
		var Md: Dictionary = mv
		avoid_2d.append(Vector3(float(Md["x"]), float(Md["z"]), float(Md["collar"]) * 1.15))
	for bv: Variant in _active_layout["bells"]:
		var Bd: Dictionary = bv
		avoid_2d.append(Vector3(float(Bd["x"]), float(Bd["z"]), float(Bd["r"]) * 1.05))
	var lung_st := CbLungFlora.spawn_station_lungs(_cb_root, _active_layout, _struct_meshes, sampler)

	# 3. Talovolci Architecture, Walkable `Bredoladra` Lung-Stair, Walkable `Huscos` Bridge & 1K-PBR Trade Cargo
	var cult_st := CbLandformsAndCulture.spawn_station_culture_and_landforms(
		_cb_root, station_id, _active_layout, _kit_protos, _prop_protos, _pbr_mats, _struct_meshes, sampler, avoid_2d
	)

	# 4. All 19 Individual 5-Stage (`seedling`..`veteran`) Breath-Coupled Alien & Forest Species
	var flora_st := CbLungFlora.scatter_station_flora(_cb_root, station_id, _active_layout, _flora_protos, sampler, avoid_2d)

	# 5. 3D Ground Micro-Relief MultiMeshes (clearing lungs, wells & buildings)
	var hov := curated_hero_override(station_id, sampler)
	var cam_2d := Vector2((hov.get("eye", Vector3.ZERO) as Vector3).x, (hov.get("eye", Vector3.ZERO) as Vector3).z)
	var gr_cnt: int = _ground_pass.scatter_ground_micro_relief(_cb_root, station_id, sampler, cam_2d, avoid_2d)

	# 6. High-Poly Six-Limbed Native Hexapods (`fluerider`, `ringcrawler`, `mouthmaw`, `fang_glider`) & Highland Fauna
	var fauna_st: Dictionary = _fauna.spawn_station_fauna(_cb_root, station_id, _active_layout, sampler)

	# 7. Zero-Emissive Breath Particle FX (Mouth Steam, Noon `Moudoclodos` Cap-Clouds, `Sporerim` Puffs & Winter Bell Cold-Mist)
	_spawn_breath_particle_emitters(_cb_root, _active_layout)

	# 8. Live `"LUNG.breath"` `KHazardWorld` Volumes (`:draw`, `:cold`, `:film`, `:sphincter`, `fall`, `hunter` + `Levtonemetos` Taboo)
	_bind_ambient_climate_fields(station_id, hazard_world)
	_register_lung_hazards(_active_layout, hazard_world)

	# Initial clock & breath sync
	var init_hr := 11.6
	var init_env: Environment = null
	if get_parent() != null and get_parent().get("sky") is Object:
		var sk := get_parent().get("sky") as Object
		if sk.get("hour") != null:
			init_hr = float(sk.get("hour"))
		if sk.get("env") is Environment:
			init_env = sk.get("env") as Environment
	sync_clock_and_breath(init_hr, init_env)
	_fauna.step(0.15, sampler)

	var st_arr: Array = flora_st.get("stage_counts", [0, 0, 0, 0, 0])
	last_stats = {
		"station": station_id,
		"ground_surfaces_upgraded": int(gst.get("ground_surfaces_upgraded", 0)),
		"ground_micro_relief_placed": gr_cnt,
		"lungs_count": int(lung_st["lungs_count"]),
		"mouths_count": int(lung_st["mouths_count"]),
		"bells_count": int(lung_st["bells_count"]),
		"husks_count": int(lung_st["husks_count"]),
		"shed_husks_count": int(lung_st["shed_husks_count"]),
		"structural_instances": int(lung_st["structural_instances"]),
		"walk_bore_strips": int(lung_st["walk_bore_strips"]),
		"total_flora_instances": int(flora_st["total_flora_instances"]),
		"flora_species_counts": flora_st["species_counts"],
		"stages": {
			"seedling": int(st_arr[0]),
			"juvenile": int(st_arr[1]),
			"establishing": int(st_arr[2]),
			"mature": int(st_arr[3]),
			"veteran": int(st_arr[4]),
		},
		"fauna_total": int(fauna_st["total_fauna"]),
		"fauna_by_species": fauna_st["species_counts"],
		"buildings_spawned": int(cult_st["buildings_spawned"]),
		"trade_cargo_spawned": int(cult_st["trade_cargo_spawned"]),
		"menhirs_spawned": int(cult_st["menhirs_spawned"]),
		"outcrops_spawned": int(cult_st["outcrops_spawned"]),
		"stair_rungs": int(cult_st["stair_rungs"]),
		"stair_platforms": int(cult_st["stair_platforms"]),
		"husk_bridge_built": bool(cult_st["husk_bridge_built"]),
		"viaduct_pier_built": bool(cult_st["viaduct_pier_built"]),
		"hazards_added": _env_hazard_ids.size(),
		"taboos_added": _added_taboo_ids.size(),
	}
	return last_stats


func _spawn_breath_particle_emitters(parent: Node3D, layout: Dictionary) -> void:
	var fx_grp := Node3D.new()
	fx_grp.name = "ClivobredosBreathParticles"
	parent.add_child(fx_grp)

	# 1. Live Mouth Exhale Steam, Standing Noon `Moudoclodos` Cap-Clouds & `Sporerim` Spore Puffs
	for mv: Variant in layout["mouths"]:
		var M: Dictionary = mv
		if not bool(M["live"]):
			continue
		var mx := float(M["x"])
		var my := float(M["y"])
		var mz := float(M["z"])
		var mr := float(M["r"])
		var lean: Vector2 = M["lean"]

		var p_steam := _make_puff_emitter(
			"MouthSteam_" + str(M["id"]),
			_pbr_mats["steam_puff"] as Material,
			28, 3.2, mr * 0.85,
			Vector3(lean.x * 0.45, 1.0, lean.y * 0.45).normalized(),
			22.0, 2.2, 4.8, Vector3(0.0, 0.35, 0.0)
		)
		p_steam.position = Vector3(mx, my + mr * 0.95, mz)
		fx_grp.add_child(p_steam)
		_mouth_steam_emitters.append(p_steam)

		# Standing Noon `Moudoclodos` Cap-Cloud condensing 10.5 m above each steaming live mouth at solar-chimney peak!
		var p_cap := _make_puff_emitter(
			"MoudoclodosCapCloud_" + str(M["id"]),
			_pbr_mats["cap_cloud"] as Material,
			36, 4.8, mr * 2.8,
			Vector3(lean.x * 0.85, 0.14, lean.y * 0.85).normalized(),
			35.0, 0.5, 1.3, Vector3(0.0, 0.02, 0.0)
		)
		var q_cap := QuadMesh.new()
		q_cap.size = Vector2(11.8, 6.6)
		p_cap.mesh = q_cap
		p_cap.position = Vector3(mx + lean.x * 3.5, my + 10.5, mz + lean.y * 3.5)
		fx_grp.add_child(p_cap)
		_cap_cloud_emitters.append(p_cap)

		# Noon `Sporerim` (*Anatlocoros*) ballistic spore-puff ring
		var p_sp := _make_puff_emitter(
			"SporerimNoonPuff_" + str(M["id"]),
			_pbr_mats["spore_puff"] as Material,
			16, 2.4, mr * 1.45,
			Vector3(lean.x * 0.35, 1.0, lean.y * 0.35).normalized(),
			18.0, 2.5, 4.5, Vector3(0.0, 0.4, 0.0)
		)
		var q_sp := QuadMesh.new()
		q_sp.size = Vector2(1.4, 1.4)
		p_sp.mesh = q_sp
		p_sp.position = Vector3(mx, my + 0.55, mz)
		fx_grp.add_child(p_sp)
		_spore_puff_emitters.append(p_sp)

	# Young regenerating pioneer lung growing-tip meristem steam wisps (`husks`, `bells`)
	for lv: Variant in layout["lungs"]:
		var l: Dictionary = lv
		if bool(l["young"]) and not bool(l["dead"]):
			var F: Array[Vector3] = l["F"]
			var tip_p := F[F.size() - 1]
			var p_yt := _make_puff_emitter(
				"YoungTipSteam_" + str(l["id"]),
				_pbr_mats["steam_puff"] as Material,
				14, 2.4, float(l["r"]) * 0.55,
				Vector3(0.25, 1.0, 0.30).normalized(),
				18.0, 1.2, 2.4, Vector3(0.0, 0.25, 0.0)
			)
			var q_yt := QuadMesh.new()
			q_yt.size = Vector2(2.2, 2.2)
			p_yt.mesh = q_yt
			p_yt.position = tip_p
			fx_grp.add_child(p_yt)
			_mouth_steam_emitters.append(p_yt)

	# 2. Winter Cold-Breath Outward Mist pouring out of live intake bells (`b < -0.02`)!
	for bv: Variant in layout["bells"]:
		var B: Dictionary = bv
		if not bool(B["live"]):
			continue
		var face: Vector2 = B["face"]
		var br := float(B["r"])
		var p_cold := _make_puff_emitter(
			"BellColdBreathMist_" + str(B["id"]),
			_pbr_mats["cold_mist"] as Material,
			26, 3.6, br * 0.75,
			Vector3(face.x, -0.15, face.y).normalized(),
			28.0, 2.2, 4.0, Vector3(0.0, -0.25, 0.0)
		)
		var q_cd := QuadMesh.new()
		q_cd.size = Vector2(5.2, 4.2)
		p_cold.mesh = q_cd
		p_cold.position = Vector3(float(B["x"]) + face.x * br * 0.6, float(B["y"]) + br * 0.35, float(B["z"]) + face.y * br * 0.6)
		fx_grp.add_child(p_cold)
		_bell_cold_emitters.append(p_cold)


static func _make_puff_emitter(
	nm: String,
	mat: Material,
	amt: int,
	life: float,
	sph_r: float,
	dir: Vector3,
	spread_deg: float,
	vmin: float,
	vmax: float,
	grav: Vector3
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = nm.validate_node_name()
	p.amount = amt
	p.lifetime = life
	p.preprocess = 1.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = sph_r
	p.direction = dir
	p.spread = spread_deg
	p.gravity = grav
	p.initial_velocity_min = vmin
	p.initial_velocity_max = vmax
	p.scale_amount_min = 0.75
	p.scale_amount_max = 1.55
	var qm := QuadMesh.new()
	qm.size = Vector2(3.8, 3.8)
	p.mesh = qm
	p.material_override = mat
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


func _bind_ambient_climate_fields(station_id: String, hazard_world: Variant) -> void:
	if hazard_world == null:
		return
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("provide"):
		return
	var temp_c := 9.0
	match station_id:
		"mouths":
			temp_c = 7.0
		"mariobredos":
			temp_c = 6.2
		"husks":
			temp_c = 11.5
		"stair":
			temp_c = 15.0
		"tin-flume":
			temp_c = 23.5
		"bells":
			temp_c = 25.5
	hz_set.call("provide", "pressure", func(p: Vector3, _t: float) -> float: return BreathStates.lung_atm_at(p.y))
	hz_set.call("provide", "temperature", func(_p: Vector3, _t: float) -> float: return temp_c)


func _register_lung_hazards(layout: Dictionary, hazard_world: Variant) -> void:
	# Exact GDScript twin of `LUNG.hazards` (`biomes/clivobredos/src/41-biome-lung-data.js:144-154`) + `Levtonemetos` taboo!
	if hazard_world == null:
		return
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return

	# 1. Live Intake Bells (`:draw` inward grab at noon; `:cold` freezing back-draught on clear winter nights)
	for bv: Variant in layout["bells"]:
		var B: Dictionary = bv
		if not bool(B["live"]):
			continue # Paired negative: dead `huscos` bells neither draw nor pour cold breath!
		var bid := str(B["id"])
		var br := float(B["r"])
		var bpos := Vector3(float(B["x"]), float(B["y"]) - br, float(B["z"]))
		_add_hz(hz_set, bid + "_draw", bpos, {
			"kind": "grab",
			"danger": 0.5,
			"falloff": "linear",
			"shape": {"type": "cyl", "r": br * 1.3, "h": br * 2.4},
			"move": {"speed": 0.6, "pull": 1.8, "to": [0.0, br, 0.0]},
			"stateFn": "LUNG.breath",
			"seed": bid + ":draw",
			"tell": {"sign": "leaves and spores streaming into the violet fringe"},
		})
		_add_hz(hz_set, bid + "_cold", bpos, {
			"kind": "cold",
			"effect": "freeze",
			"danger": 0.3,
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": br * 2.0, "h": br * 2.0},
			"move": {"speed": 0.7},
			"stateFn": "LUNG.breath",
			"seed": bid + ":cold",
			"tell": {"sign": "cold paramo mist pouring out of the bell before winter dawn"},
		})

	# 2. Exhale Mouths (`:film` wet condensate slip + `hunter` mouth-maw on live mouths; `fall` on all 3 km lips; `Levtonemetos` taboo on mirror mouths!)
	for mv: Variant in layout["mouths"]:
		var M: Dictionary = mv
		var mid := str(M["id"])
		var mr := float(M["r"])
		var mcol := float(M["collar"])
		var mx := float(M["x"])
		var my := float(M["y"])
		var mz := float(M["z"])
		if bool(M["live"]):
			_add_hz(hz_set, mid + "_film", Vector3(mx, my - mr * 1.5, mz), {
				"kind": "slip",
				"danger": 0.2,
				"falloff": "linear",
				"shape": {"type": "cyl", "r": mcol + 2.0, "h": mr * 2.0},
				"stateFn": "LUNG.breath",
				"seed": mid + ":film",
				"tell": {"sign": "the black collar wet and shining with distilled condensate"},
			})
			var wp: Vector3 = M["well"]
			_add_hz(hz_set, mid + "_maw", Vector3(wp.x, my - mr, wp.z), {
				"kind": "hunter",
				"danger": 0.75,
				"shape": {"type": "cyl", "r": mr * 1.6, "h": mr * 2.0},
				"tell": {"sign": "a still six-limbed dark shape in the collar's shadow"},
			})
		_add_hz(hz_set, mid + "_fall", Vector3(mx, my - mr * 2.0, mz), {
			"kind": "fall",
			"danger": 1.0,
			"falloff": "none",
			"shape": {"type": "cyl", "r": mr * 2.2, "h": mr * 3.0},
			"tell": {"sign": "the mouth stands on the three-kilometre scarp lip"},
		})

		if bool(M.get("mirror", false)):
			var tab_v: Variant = hz_set.get("taboos")
			if tab_v is Array:
				var tid := "levtonemetos_" + mid
				(tab_v as Array).append({
					"id": tid,
					"at": [mx, my, mz],
					"ry": 0.0,
					"taboo": {
						"of": "talovolci",
						"why": "Levtobredos left-handed mirror lung (Levtonemetos): never climbed, its uelos never drunk",
					},
					"shape": {"type": "cyl", "r": 26.0, "h": 18.0},
				})
				_added_taboo_ids.append(tid)

	# 3. Constricting Sphincter Joints (`:sphincter` closes on slack breath `|b| < 0.15`!)
	for pv: Variant in layout["sphincters"]:
		var P: Dictionary = pv
		var pid := str(P["id"])
		var pr := float(P["r"])
		_add_hz(hz_set, pid, Vector3(float(P["x"]), float(P["y"]) - pr, float(P["z"])), {
			"kind": "pit",
			"effect": "hold",
			"danger": 0.7,
			"falloff": "none",
			"shape": {"type": "cyl", "r": pr, "h": pr * 2.0},
			"trigger": {"by": "weight", "mass": 40.0, "reset": 600.0},
			"stateFn": "LUNG.breath",
			"seed": pid + ":sphincter",
			"tell": {"sign": "the ring's lip narrowing as the draught slackens"},
		})


func _add_hz(hz_set: Variant, hz_id: String, pos: Vector3, spec: Dictionary) -> void:
	var d := spec.duplicate(true)
	d["look"] = false
	hz_set.call("add", KHazard.record(hz_id, pos, d))
	_env_hazard_ids.append(hz_id)


func _sync_cb_env(env: Environment, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var haze_col := Color(0.75, 0.82, 0.87)
	var dens := 0.00032
	var v_dens := 0.00065
	match station_id:
		"bells", "tin-flume":
			# Dense 1.46..1.50 atm humid lower-scarp canopy air beneath the +1,250 m cloud sea!
			haze_col = Color(0.66, 0.76, 0.72)
			dens = 0.00058
			v_dens = 0.00120
		"stair":
			# +2,023 m mid-face spiral cloud-forest mist belt
			haze_col = Color(0.74, 0.80, 0.84)
			dens = 0.00046
			v_dens = 0.00095
		"mouths", "mariobredos", "husks":
			# Crisp 1.08..1.18 atm paramo crest air overlooking the distant +1,250 m cloud sea!
			haze_col = Color(0.76, 0.83, 0.90)
			dens = 0.00024
			v_dens = 0.00046

	env.glow_bloom = 0.0
	env.glow_intensity = 0.18
	env.glow_hdr_threshold = 1.45
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.025, 0.032, 0.045), night_k)
	env.fog_light_energy = lerpf(0.60, 0.035, night_k)
	env.fog_sun_scatter = lerpf(0.05, 0.0, night_k)
	env.fog_density = lerpf(dens * 0.75, dens * 0.28, night_k)
	env.fog_aerial_perspective = lerpf(0.12, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.08, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(v_dens, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.03, 0.04, 0.05), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
