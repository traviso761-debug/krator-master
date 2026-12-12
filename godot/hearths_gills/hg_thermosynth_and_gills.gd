extends Node3D
## UNIFIED THERMOSYNTHETIC HEARTHS, HOT-COUNTRY STILLS & LIBRATION-BREATH GILLS PASS
## (`godot/hearths_gills/hg_thermosynth_and_gills.gd`).
##
## Implements the full canonical alien-flora, day/night/eclipse/tidal-breath cycle, setpieces,
## `KHazard` registration, and trade-goods wiring across all Hearths, Stills, and Gills biomes:
##
##   1. THE HEARTHS (Thermosynthetic heat-pipe lineage — silver & black, 0 iridescence, 0 glow):
##      - `godshearth/*`, `riftrim/hearths`, `riftrim/ledge` (Rim Hearths dress, 3.4-3.7 km),
##        `oidong/hearths`, `highrift/{valley,mirror,coulee}`, `godstep/hearths`,
##        `seouterwall/ambertarn`, `twins/route-b-brazier` (Cold Hearths dress, 4.0-4.8 km),
##        and underground Tungang chambers `hearths/crystals` & `hearths/hold`.
##      - Live clock & eclipse coupling (`work_k = max(night_k, eclipse_k * 0.96)`):
##        folded silvered spindle by day (green photosynthetic partner in sunward troughs) <->
##        matte-black ribbed radiator fans open flat to the cold zenith at night AND at midday
##        during Giant solar eclipses.
##      - Full temperature-zoned guild: `ember` (60-95 C fumarole aprons), `kettle` Boil cup
##        (40-80 C pool rims), `hearth` (25-60 C, 5 growth stages, sun-bowed stalks, creeping
##        limpet feet), non-emissive pale `tallow` wax beads, `coal` moss (20-40 C), creeping
##        finned `stoker` runners (10-25 C), noon-tilting / dusk-folding `shade` caps, and
##        concentric white hollow `stalkdead` migration rings (standing on Rim, wind-snapped
##        fallen pipes on Cold Hearths).
##      - Dalab Genepriest Hearth-Study Cold-Chain Camp (`riftrim/ledge`, `riftrim/hearths`),
##        Tungang wax & cold-remedy brine harvest sets, and illuminated `mineral.selenite`
##        crystal caverns & Tungang dark-crop shelves (`hearths/crystals`, `hearths/hold`).
##
##   2. THE STILLS (Hot-country cousin at 1.9-2.0 atm, 119 C boiling springs — 0 silver, 0 glow):
##      - `geyser/{stills,steampits,cove,basin,corona}`, `ringisles/geyser-salt-isle`,
##        `throne/geyser-spice-isle`.
##      - 15-28 m `still` trees (5 stages) rooted at boiling pools outside spray lines; all-black
##        radiator fans run day & night, stand across the sea wind & turn edge-on to daytime sun
##        (`sail_yaw`), and FLINCH / FOLD SHUT (`flinch_k`) during geyser warning & eruption!
##      - Full Stills guild: `still`, hollow white silicified `stillglass` dead trees, `sailcup`
##        in 40-80 C runoff channels, `spraymat` inside scalded spray rings, pooled foot tallow,
##        geyser scald/crust `KHazard`s, and silica/glass/wax/ranj/salt trade cargo.
##
##   3. THE GILLS (Sidereal tidal-libration chemolithotrophic battery pipes — 0 iridescence):
##      - All 6 canonical Gills stations:
##        1) `godthrone/gills` (The Red Gill, 5.4 km),
##        2) `godthrone/gills-ladder` (The Red Ladder: red pipes -> Erebus ice pipes -> frost jets),
##        3) `catch/gills` (The White Gill: ring crack, squat white branching pipe reef, Bitta road),
##        4) `catch/gills-candles` (Silent pipe field, solar-dimmed blue `Qadal` H2/CH4 flames,
##           History Monks' 2-cell habitable fallen-pipe hermitage, Geomancers' gas-house & smelting),
##        5) `catch/gills-pass` (The White Ladder & Lasso-Strongbow caravan crossing with chains),
##        6) `xanadu/alph-head` & `xanadu/gills` (Alph's Head subglacial pipes & 90 m breath-forced
##           Sacred River chasm fountain `Alph-bi Bhlo`).
##      - Live `BreathStates.gills_breath(day + hour / 24.0)` sync: drives `collar` wet-bright /
##        matte-dark redox charge, bulging/sinking `bellows`, streaming/sucked-in `fringe`,
##        rolling `rollbead` tide spheres, downwind SE steam walls, `Pivot_PressureBell`, Alph's
##        90 m forced fountain, `breathrider` lift, and **in-breath-only faint blue `lamp` (`glamp`)**!

const KRand := preload("res://tests/rand/krand.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")
const HearthFanShader := preload("res://shaders/hearth_fan_fold.gdshader")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const HEARTH_STATIONS := {
	"godshearth/prismbasin": "caldera",
	"godshearth/ventgrove": "caldera",
	"godshearth/amberheadwall": "caldera",
	"godshearth/terraces": "caldera",
	"godshearth/xanaduspill": "caldera",
	"riftrim/hearths": "rim",
	"riftrim/ledge": "rim",
	"oidong/hearths": "cold",
	"highrift/valley": "cold",
	"highrift/mirror": "cold",
	"highrift/coulee": "cold",
	"godstep/hearths": "cold",
	"seouterwall/ambertarn": "cold",
	"twins/route-b-brazier": "cold",
	"hearths/crystals": "underground",
	"hearths/hold": "underground",
}

const STILL_STATIONS := {
	"geyser/stills": true,
	"geyser/steampits": true,
	"geyser/cove": true,
	"geyser/basin": true,
	"geyser/corona": true,
	"ringisles/geyser-salt-isle": true,
	"throne/geyser-spice-isle": true,
}

const GILL_STATIONS := {
	"godthrone/gills": "red_gill",
	"godthrone/gills-ladder": "red_ladder",
	"catch/gills": "white_gill",
	"catch/gills-candles": "white_candles",
	"catch/gills-pass": "white_pass",
	"xanadu/alph-head": "alph_head",
	"xanadu/gills": "xanadu_gills",
}

const SIPHON_STATIONS := {
	"siphon-pits/pitfloor": "maar_floor",
	"siphon-pits/scarp": "cold_rim",
	"siphon-pits/arete": "cold_rim",
	"siphon-pits/polynya": "polynya_shore",
	"siphon-pits/terraces": "meltwater_braids",
	"siphon-pits/gjar-siphon-hinge": "breach_maar",
	"slabfields/siphon-breach": "breach_maar",
	"slabfields/halves": "cold_rim",
	"slabfields/leaner": "cold_rim",
	"throne/kipuka-frontier": "ancestral_throne",
	"throne/lava-tube": "ancestral_throne",
	"throne/shoulder-flows": "ancestral_throne",
}

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_MULTS := [0.18, 0.34, 0.58, 0.86, 1.16]

var _root: Node3D = null
var _tex_cache: Dictionary = {}
var _gltf_cache: Dictionary = {}
var _assets_ready := false
var _mats: Dictionary = {}
var _protos: Dictionary = {}

var _active_key := ""
var _active_family := "" # "hearths", "stills", "gills", "siphon"
var _active_subkind := ""
var _active_sampler: RefCounted = null
var _clock := 0.0

# Live-animated material & node handles
var _hearth_fan_mats: Array[ShaderMaterial] = []
var _still_fan_mats: Array[ShaderMaterial] = []
var _shade_cap_nodes: Array[Node3D] = []
var _gill_collar_mats: Array[StandardMaterial3D] = []
var _gill_lamp_mats: Array[StandardMaterial3D] = []
var _gill_lamp_lights: Array[OmniLight3D] = []
var _gill_bellows_nodes: Array[Node3D] = []
var _gill_fringe_nodes: Array[Node3D] = []
var _gill_rollbead_mm: MultiMeshInstance3D = null
var _gill_rollbead_bases: Array[Transform3D] = []
var _gill_rollbead_dirs: Array[Vector3] = []
var _gill_steam_nodes: Array[Node3D] = []
var _gill_candle_nodes: Array[Node3D] = []
var _gill_candle_mats: Array[StandardMaterial3D] = []
var _gill_pressure_bells: Array[Node3D] = []
var _alph_fountain_root: Node3D = null
var _gill_hexapods: Array[Dictionary] = []
var _siphon_bellows_nodes: Array[Node3D] = []
var _siphon_steam_nodes: Array[Node3D] = []
var _siphon_veil_nodes: Array[Node3D] = []
var _siphon_bladder_nodes: Array[Node3D] = []

# Public telemetry for tests & inspector
var last_stats: Dictionary = {}
var current_work_k := 0.0
var current_flinch_k := 0.0
var current_sail_yaw := 0.0
var current_breath_k := 0.0
var current_siphon_pulse_k := 0.0
var force_eclipse := -1.0
var force_flinch := -1.0
var force_breath := -1.0


static func handles_station(biome_id: String, station_id: String) -> bool:
	var k := biome_id + "/" + station_id
	return HEARTH_STATIONS.has(k) or STILL_STATIONS.has(k) or GILL_STATIONS.has(k) or SIPHON_STATIONS.has(k)


static func is_underground_station(biome_id: String, station_id: String) -> bool:
	var k := biome_id + "/" + station_id
	return HEARTH_STATIONS.get(k, "") == "underground" or k == "rift/maze" or k == "neouterwall/cave"


func _ready() -> void:
	_root = Node3D.new()
	_root.name = "HearthsStillsGillsPass"
	add_child(_root)
	set_process(true)


func _exit_tree() -> void:
	for v_n: Variant in _gltf_cache.values():
		if is_instance_valid(v_n) and v_n is Node and (v_n as Node).get_parent() == null:
			(v_n as Node).free()
	_gltf_cache.clear()
	_tex_cache.clear()
	_mats.clear()
	_protos.clear()


func clear_pass() -> void:
	_active_key = ""
	_active_family = ""
	_active_subkind = ""
	_active_sampler = null
	_shade_cap_nodes.clear()
	_gill_collar_mats.clear()
	_gill_lamp_mats.clear()
	_gill_lamp_lights.clear()
	_gill_bellows_nodes.clear()
	_gill_fringe_nodes.clear()
	_gill_rollbead_mm = null
	_gill_rollbead_bases.clear()
	_gill_rollbead_dirs.clear()
	_gill_steam_nodes.clear()
	_gill_candle_nodes.clear()
	_gill_candle_mats.clear()
	_gill_pressure_bells.clear()
	_alph_fountain_root = null
	_gill_hexapods.clear()
	_siphon_bellows_nodes.clear()
	_siphon_steam_nodes.clear()
	_siphon_veil_nodes.clear()
	_siphon_bladder_nodes.clear()
	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _load_glb_template(res_path: String) -> Node3D:
	if _gltf_cache.has(res_path):
		return _gltf_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_gltf_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	if doc.append_from_file(abs_p, st) != OK:
		_gltf_cache[res_path] = null
		return null
	var root := doc.generate_scene(st) as Node3D
	if root != null:
		_strip_accidental_emissive(root)
	_gltf_cache[res_path] = root
	return root


static func _strip_accidental_emissive(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					(m as StandardMaterial3D).emission_enabled = false
		if mi.material_override is StandardMaterial3D:
			(mi.material_override as StandardMaterial3D).emission_enabled = false
	for ch: Node in n.get_children():
		_strip_accidental_emissive(ch)


func _spawn_glb(parent: Node3D, res_path: String, pos: Vector3, yaw_rad: float, scale_u := 1.0) -> Node3D:
	var tpl := _load_glb_template(res_path)
	if tpl == null:
		return null
	var inst := tpl.duplicate() as Node3D
	if inst == null:
		return null
	inst.position = pos
	inst.rotation.y = yaw_rad
	inst.scale = Vector3.ONE * scale_u
	parent.add_child(inst)
	return inst


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var k := biome_id + "/" + station_id
	if k == "hearths/crystals":
		return {
			"eye": Vector3(-528.01, -37.86, -328.10),
			"target": Vector3(-508.65, -33.06, -383.11),
		}
	elif k == "hearths/hold":
		return {
			"eye": Vector3(-487.29, -64.80, -352.72),
			"target": Vector3(-513.10, -54.20, -361.84),
		}
	elif k == "xanadu/alph-head":
		var ex := -432.0; var ez := 4.0
		var tx := -404.2; var tz := -58.3
		var eg := float(sampler.call("terrain_h", ex, ez))
		var tg := float(sampler.call("terrain_h", tx, tz))
		return {
			"eye": Vector3(ex, maxf(4514.8, eg + 8.5), ez),
			"target": Vector3(tx, maxf(4552.0, tg + 22.0), tz),
		}
	elif k == "catch/gills":
		var ex_c := 36.0; var ez_c := 710.0
		var tx_c := -4.0; var tz_c := 668.0
		var eg_c := float(sampler.call("terrain_h", ex_c, ez_c))
		var tg_c := float(sampler.call("terrain_h", tx_c, tz_c))
		return {
			"eye": Vector3(ex_c, eg_c + 7.2, ez_c),
			"target": Vector3(tx_c, tg_c + 4.0, tz_c),
		}
	elif k == "catch/gills-pass":
		var bx_p: Vector4 = sampler.get("core_box")
		var cx_p := 0.5 * (bx_p.x + bx_p.z)
		var cz_p := 0.5 * (bx_p.y + bx_p.w)
		var ex_p := cx_p - 44.0; var ez_p := cz_p + 46.0
		var eg_p := float(sampler.call("terrain_h", ex_p, ez_p))
		var tg_p := float(sampler.call("terrain_h", cx_p, cz_p))
		return {
			"eye": Vector3(ex_p, eg_p + 6.4, ez_p),
			"target": Vector3(cx_p, tg_p + 4.5, cz_p),
		}
	elif k == "godthrone/gills-ladder":
		var bx_l: Vector4 = sampler.get("core_box")
		var cx_l := 0.5 * (bx_l.x + bx_l.z)
		var cz_l := 0.5 * (bx_l.y + bx_l.w)
		var ex_l := cx_l - 48.0; var ez_l := cz_l + 44.0
		var eg_l := float(sampler.call("terrain_h", ex_l, ez_l))
		var tg_l := float(sampler.call("terrain_h", cx_l, cz_l))
		return {
			"eye": Vector3(ex_l, eg_l + 6.8, ez_l),
			"target": Vector3(cx_l, tg_l + 5.0, cz_l),
		}
	elif k == "riftrim/ledge":
		var bx_r: Vector4 = sampler.get("core_box")
		var cx_r := 0.5 * (bx_r.x + bx_r.z)
		var cz_r := 0.5 * (bx_r.y + bx_r.w)
		var ex_r := cx_r - 36.0; var ez_r := cz_r + 38.0
		var eg_r := float(sampler.call("terrain_h", ex_r, ez_r))
		var tg_r := float(sampler.call("terrain_h", cx_r, cz_r))
		return {
			"eye": Vector3(ex_r, eg_r + 5.2, ez_r),
			"target": Vector3(cx_r, tg_r + 3.4, cz_r),
		}
	return {}


# ==============================================================================
# 1. SHARED 1K-PBR MATERIALS & PROTOTYPE MESHES
# ==============================================================================

func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	# Hearth / Still fan shaders (`mode 0` Rim, `mode 0` Cold, `mode 1` Still)
	for variant: Array in [
		["hearth_fan_rim", 0, 1.34, 0.11],
		["hearth_fan_cold", 0, 1.48, 0.12],
		["still_fan", 1, 1.18, 0.14],
	]:
		var sm := ShaderMaterial.new()
		sm.shader = HearthFanShader
		sm.set_shader_parameter("mode", int(variant[1]))
		sm.set_shader_parameter("work_k", 0.0)
		sm.set_shader_parameter("flinch_k", 0.0)
		sm.set_shader_parameter("sail_yaw", 0.0)
		sm.set_shader_parameter("rest_tilt", 0.78)
		sm.set_shader_parameter("open_tilt", float(variant[2]))
		sm.set_shader_parameter("shut_tilt", float(variant[3]))
		sm.set_shader_parameter("wind_amp", 0.010 if int(variant[1]) == 0 else 0.028)
		var stex := _tex(lib_dir + "organic.pleat.skin/albedo.jpg", "albedo")
		if stex == null:
			stex = _tex(lib_dir + "organic.pleat.skin/albedo.png", "albedo")
		if stex != null:
			sm.set_shader_parameter("skin_tex", stex)
			sm.set_shader_parameter("has_skin_tex", true)
		var snrm := _tex(lib_dir + "organic.pleat.skin/normal.png", "normal")
		if snrm == null:
			snrm = _tex(lib_dir + "organic.pleat.skin/normal.jpg", "normal")
		if snrm != null:
			sm.set_shader_parameter("skin_nrm", snrm)
			sm.set_shader_parameter("has_skin_nrm", true)
		_mats[str(variant[0])] = sm
		if int(variant[1]) == 0:
			_hearth_fan_mats.append(sm)
		else:
			_still_fan_mats.append(sm)

	# Non-iridescent, non-emissive 1K PBR materials
	_mats["hearth_stalk"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tf, Color(0.70, 0.72, 0.74), 0.72, 0.05, Vector3(1.0, 2.0, 1.0), false)
	_mats["hearth_foot"] = OhFauna.make_pbr(lib_dir + "organic.chalicecap", tf, Color(0.32, 0.30, 0.29), 0.80, 0.0, Vector3(1.2, 1.2, 1.2), false)
	_mats["stalk_dead"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.90, 0.89, 0.86), 0.84, 0.0, Vector3(0.45, 0.45, 0.45), true)
	_mats["still_glass"] = OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.92, 0.95, 0.96), 0.26, 0.04, Vector3(0.42, 0.42, 0.42), true)
	_mats["ember_mat"] = OhFauna.make_pbr(lib_dir + "organic.crust.thermal", tf, Color(0.08, 0.08, 0.09), 0.88, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["coal_moss"] = OhFauna.make_pbr(lib_dir + "surface.cushion", tf, Color(0.11, 0.12, 0.11), 0.90, 0.0, Vector3(0.75, 0.75, 0.75), true)
	_mats["tallow_wax"] = OhFauna.make_pbr(lib_dir + "organic.tube.waxy", tf, Color(0.91, 0.86, 0.72), 0.44, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["shade_cap"] = OhFauna.make_pbr(lib_dir + "organic.chalicecap", tf, Color(0.84, 0.82, 0.76), 0.76, 0.0, Vector3(1.0, 1.0, 1.0), false)
	_mats["selenite_crystal"] = _make_selenite_mat(lib_dir)
	_mats["cavern_rock"] = OhFauna.make_pbr(lib_dir + "rock.limestone.ironstained", tf, Color(0.56, 0.50, 0.44), 0.84, 0.0, Vector3(0.18, 0.18, 0.18), true)
	_mats["dark_crop_fungus"] = OhFauna.make_pbr(lib_dir + "organic.cap.gillcoral", tf, Color(0.82, 0.76, 0.66), 0.78, 0.0, Vector3(1.1, 1.1, 1.1), false)

	# Gills 1K PBR materials (strictly non-iridescent!)
	_mats["pipe_red"] = OhFauna.make_pbr(lib_dir + "rock.lamina.pipe", tf, Color(0.68, 0.34, 0.24), 0.80, 0.02, Vector3(0.32, 0.48, 0.32), true)
	_mats["pipe_white"] = OhFauna.make_pbr(lib_dir + "rock.lamina.pipe", tf, Color(0.93, 0.91, 0.86), 0.76, 0.0, Vector3(0.34, 0.50, 0.34), true)
	_mats["pipe_ice"] = OhFauna.make_pbr(lib_dir + "ice.glacier.blue", tf, Color(0.80, 0.90, 0.96), 0.30, 0.04, Vector3(0.28, 0.28, 0.28), true)
	_mats["rime_ice"] = OhFauna.make_pbr(lib_dir + "snow.windpacked", tf, Color(0.92, 0.95, 0.99), 0.66, 0.0, Vector3(0.40, 0.40, 0.40), true)
	_mats["crust_red"] = OhFauna.make_pbr(lib_dir + "mineral.crust.ferromanganese", tf, Color(0.42, 0.20, 0.16), 0.74, 0.08, Vector3(0.50, 0.50, 0.50), true)
	_mats["crust_white"] = OhFauna.make_pbr(lib_dir + "mineral.crust.brucite", tf, Color(0.90, 0.89, 0.85), 0.72, 0.0, Vector3(0.50, 0.50, 0.50), true)
	_mats["heat_crust_black"] = OhFauna.make_pbr(lib_dir + "ground.burn", tf, Color(0.09, 0.09, 0.10), 0.90, 0.0, Vector3(0.60, 0.60, 0.60), true)
	_mats["dewmat_red"] = OhFauna.make_pbr(lib_dir + "card.turf.limed", tf, Color(0.62, 0.34, 0.24), 0.84, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["dewmat_white"] = OhFauna.make_pbr(lib_dir + "card.turf.limed", tf, Color(0.88, 0.87, 0.82), 0.82, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["gill_flesh"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tf, Color(0.62, 0.60, 0.58), 0.78, 0.0, Vector3(1.1, 1.1, 1.1), false)
	_mats["chitin_hex"] = OhFauna.make_pbr(lib_dir + "organic.chitin", tf, Color(0.36, 0.28, 0.24), 0.52, 0.04, Vector3(1.4, 1.4, 1.4), false)

	# Siphon Pits & Ancestral Throne Siphon 1K-PBR Materials (strictly non-iridescent, non-emissive!)
	_mats["siphon_flesh"] = OhFauna.make_pbr(lib_dir + "bark.flesh", tf, Color(0.50, 0.56, 0.48), 0.76, 0.0, Vector3(1.0, 2.0, 1.0), false)
	_mats["siphon_fleece"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.82, 0.62, 0.34), 0.70, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["siphon_wax_amber"] = OhFauna.make_pbr(lib_dir + "wax.machine", tf, Color(0.88, 0.60, 0.24), 0.36, 0.02, Vector3(1.2, 1.2, 1.2), false)
	_mats["siphon_wax_candle"] = OhFauna.make_pbr(lib_dir + "wax.candle", tf, Color(0.90, 0.76, 0.48), 0.42, 0.02, Vector3(1.0, 1.5, 1.0), false)
	_mats["siphon_felt_turf"] = OhFauna.make_pbr(lib_dir + "ground.feltturf.siphon", tf, Color(0.56, 0.62, 0.36), 0.88, 0.0, Vector3(1.6, 1.6, 1.6), true)
	_mats["siphon_sulfur_wax"] = OhFauna.make_pbr(lib_dir + "ground.sulfur.crust", tf, Color(0.88, 0.74, 0.24), 0.66, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["siphon_rim_crust"] = OhFauna.make_pbr(lib_dir + "organic.crust.thermal", tf, Color(0.36, 0.26, 0.17), 0.80, 0.0, Vector3(1.2, 1.2, 1.2), false)
	_mats["siphon_poly_cord"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tf, Color(0.64, 0.58, 0.48), 0.76, 0.0, Vector3(1.5, 1.5, 1.5), false)
	var s_frond := StandardMaterial3D.new()
	s_frond.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	s_frond.alpha_scissor_threshold = 0.34
	s_frond.cull_mode = BaseMaterial3D.CULL_DISABLED
	s_frond.albedo_color = Color(0.42, 0.64, 0.34)
	s_frond.roughness = 0.78
	s_frond.backlight_enabled = true
	s_frond.backlight = Color(0.20, 0.32, 0.14)
	var sf_tex := _tex(lib_dir + "card.fern.green/albedo.png", "albedo")
	if sf_tex != null:
		s_frond.albedo_texture = sf_tex
	_mats["throne_siphon_frond"] = s_frond
	var s_veil := StandardMaterial3D.new()
	s_veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	s_veil.alpha_scissor_threshold = 0.32
	s_veil.cull_mode = BaseMaterial3D.CULL_DISABLED
	s_veil.albedo_color = Color(0.90, 0.72, 0.38)
	s_veil.roughness = 0.56
	var sv_tex := _tex(lib_dir + "card.beard/albedo.png", "albedo")
	if sv_tex != null:
		s_veil.albedo_texture = sv_tex
	_mats["siphon_veil_strand"] = s_veil
	var s_straw := StandardMaterial3D.new()
	s_straw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	s_straw.alpha_scissor_threshold = 0.32
	s_straw.cull_mode = BaseMaterial3D.CULL_DISABLED
	s_straw.albedo_color = Color(0.82, 0.68, 0.40)
	s_straw.roughness = 0.72
	var sr_tex := _tex(lib_dir + "card.reed/albedo.png", "albedo")
	if sr_tex != null:
		s_straw.albedo_texture = sr_tex
	_mats["siphon_braid_straw"] = s_straw

	var bel := StandardMaterial3D.new()
	bel.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bel.cull_mode = BaseMaterial3D.CULL_DISABLED
	bel.albedo_color = Color(0.76, 0.74, 0.69, 0.76)
	bel.roughness = 0.54
	_mats["bellows_membrane"] = bel

	var fr := StandardMaterial3D.new()
	fr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	fr.alpha_scissor_threshold = 0.36
	fr.cull_mode = BaseMaterial3D.CULL_DISABLED
	fr.albedo_color = Color(0.86, 0.84, 0.79)
	fr.roughness = 0.78
	var fr_tex := _tex(lib_dir + "card.breathfringe/albedo.png", "albedo")
	if fr_tex != null:
		fr.albedo_texture = fr_tex
	_mats["breath_fringe"] = fr

	var puff_img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py_i: int in 64:
		for px_i: int in 64:
			var dx_p := (float(px_i) - 31.5) / 31.5
			var dy_p := (float(py_i) - 31.5) / 31.5
			var a_p := pow(clampf(1.0 - sqrt(dx_p * dx_p + dy_p * dy_p), 0.0, 1.0), 2.2)
			puff_img.set_pixel(px_i, py_i, Color(1.0, 1.0, 1.0, a_p))
	var puff_tex := ImageTexture.create_from_image(puff_img)
	_mats["puff_tex"] = puff_tex

	var stm := StandardMaterial3D.new()
	stm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	stm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	stm.billboard_keep_scale = true
	stm.vertex_color_use_as_albedo = true
	stm.cull_mode = BaseMaterial3D.CULL_DISABLED
	stm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	stm.albedo_color = Color(0.90, 0.92, 0.95, 1.0)
	stm.albedo_texture = puff_tex
	stm.roughness = 0.96
	_mats["steam_veil"] = stm

	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(0.03, 0.03, 0.04)
	eye_m.roughness = 0.03
	eye_m.clearcoat_enabled = true
	eye_m.clearcoat = 1.0
	_mats["glossy_eye"] = eye_m

	_build_prototypes()


func _make_selenite_mat(lib_dir: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.88, 0.93, 0.96, 0.82)
	m.roughness = 0.16
	m.metallic = 0.06
	m.refraction_enabled = true
	m.refraction_scale = 0.03
	var at := _tex(lib_dir + "mineral.selenite/albedo.jpg", "albedo")
	if at == null:
		at = _tex(lib_dir + "mineral.selenite/albedo.png", "albedo")
	if at != null:
		m.albedo_texture = at
	var nt := _tex(lib_dir + "mineral.selenite/normal.png", "normal")
	if nt == null:
		nt = _tex(lib_dir + "mineral.selenite/normal.jpg", "normal")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = 0.85
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.45, 0.45, 0.45)
	return m


func _build_prototypes() -> void:
	# 5 stages of Rim Hearths, Cold Hearths, and Hot-Country Stills
	for kind: String in ["rim_hearth", "cold_hearth", "still_tree"]:
		var stages: Array[ArrayMesh] = []
		for si: int in STAGES.size():
			stages.append(_build_thermosynth_tree_mesh(kind, si))
		_protos[kind] = stages
	# Dead stalks (standing Rim, fallen Cold, silicified Stillglass)
	_protos["stalkdead_standing"] = _build_hollow_pipe_mesh(0.24, 0.16, 5.4, true, _mats["stalk_dead"])
	_protos["stalkdead_fallen"] = _build_fallen_pipe_mesh(0.18, 2.3, _mats["stalk_dead"])
	_protos["stillglass"] = _build_hollow_pipe_mesh(0.36, 0.22, 14.5, true, _mats["still_glass"])
	# Boil cup / Sail cup
	_protos["boil_cup"] = _build_boil_or_sail_cup_mesh(false)
	_protos["sail_cup"] = _build_boil_or_sail_cup_mesh(true)
	# Stoker runner
	_protos["stoker_runner"] = _build_stoker_runner_mesh()
	# Whitewood / Rustwood 5 stages
	for wk: String in ["whitewood", "rustwood"]:
		var ws: Array[ArrayMesh] = []
		for si2: int in STAGES.size():
			ws.append(_build_gill_wood_mesh(wk == "rustwood", si2))
		_protos[wk] = ws
	# Saltcup & Rollbead
	_protos["saltcup_white"] = _build_saltcup_mesh(false)
	_protos["saltcup_red"] = _build_saltcup_mesh(true)
	var sp := SphereMesh.new()
	sp.radius = 0.11; sp.height = 0.22; sp.radial_segments = 12; sp.rings = 6
	sp.material = _mats["crust_white"]
	_protos["rollbead_white"] = sp
	var sp_r := SphereMesh.new()
	sp_r.radius = 0.11; sp_r.height = 0.22; sp_r.radial_segments = 12; sp_r.rings = 6
	sp_r.material = _mats["crust_red"]
	_protos["rollbead_red"] = sp_r

	# Siphon Lineage Prototypes (5-stage Ancestral Throne Siphon + Siphon Pits Maar/Cold/Polynya Guilds)
	var thr_siphons: Array[ArrayMesh] = []
	for si_ts: int in STAGES.size():
		thr_siphons.append(_build_ancestral_throne_siphon_mesh(si_ts))
	_protos["throne_siphon"] = thr_siphons
	_protos["siphon_waxpot"] = _build_siphon_waxpot_mesh()
	_protos["siphon_ventcollar"] = _build_siphon_ventcollar_mesh()
	_protos["siphon_chimneyspore"] = _build_siphon_chimneyspore_mesh()
	_protos["siphon_suturegall"] = _build_siphon_suturegall_mesh()
	_protos["siphon_felthummock"] = _build_siphon_felthummock_mesh()
	_protos["siphon_frostsiphon"] = _build_siphon_frostsiphon_mesh()
	_protos["siphon_rimwaxcrust"] = _build_siphon_rimwaxcrust_mesh()
	_protos["siphon_polygonrib"] = _build_siphon_polygonrib_mesh()
	_protos["siphon_braidstraw"] = _build_siphon_braidstraw_mesh(false)
	_protos["siphon_rimefeather"] = _build_siphon_braidstraw_mesh(true)


func _build_thermosynth_tree_mesh(kind: String, stage_idx: int) -> ArrayMesh:
	var smult: float = float(STAGE_MULTS[stage_idx])
	var is_cold := (kind == "cold_hearth")
	var is_still := (kind == "still_tree")
	var base_h := 2.4 if is_cold else (21.0 if is_still else 7.6)
	var h := base_h * smult
	var foot_r := (0.95 if is_cold else (1.85 if is_still else 1.45)) * sqrt(smult)
	var stalk_r := (0.12 if is_cold else (0.30 if is_still else 0.18)) * sqrt(smult)
	var n_fans := (14 if is_cold else (16 if is_still else 10))
	if stage_idx <= 1:
		n_fans = maxi(5, int(n_fans / 2))
	var fan_len := (0.92 if is_cold else (3.15 if is_still else 1.65)) * smult
	var fan_w := minf((0.19 if is_cold else (0.58 if is_still else 0.44)) * smult, fan_len * (TAU / float(n_fans)) * 0.78)

	var am := ArrayMesh.new()

	# Surface 0: Fleshy limpet foot (creeping toward warmer ground)
	var st_foot := SurfaceTool.new()
	st_foot.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foot_segs := 14
	var foot_h := 0.22 * sqrt(smult)
	for i: int in foot_segs:
		var a0 := float(i) / float(foot_segs) * TAU
		var a1 := float(i + 1) / float(foot_segs) * TAU
		# Asymmetric thermotropic creep lobe toward +X
		var r0 := foot_r * (1.0 + 0.28 * maxf(0.0, cos(a0)))
		var r1 := foot_r * (1.0 + 0.28 * maxf(0.0, cos(a1)))
		var p_top := Vector3(0.0, foot_h, 0.0)
		var p0 := Vector3(cos(a0) * r0, -0.05, sin(a0) * r0)
		var p1 := Vector3(cos(a1) * r1, -0.05, sin(a1) * r1)
		var nrm := (p1 - p_top).cross(p0 - p_top).normalized()
		st_foot.set_normal(nrm); st_foot.set_uv(Vector2(0.5, 0.5)); st_foot.add_vertex(p_top)
		st_foot.set_normal(nrm); st_foot.set_uv(Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1))); st_foot.add_vertex(p1)
		st_foot.set_normal(nrm); st_foot.set_uv(Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0))); st_foot.add_vertex(p0)
	var m_foot := st_foot.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m_foot.surface_get_arrays(0))
	am.surface_set_material(am.get_surface_count() - 1, _mats["hearth_foot"])

	# Surface 1: Heat-pipe stalk (sunward bow on Rim/Cold Hearths, upright heavy column on Stills)
	var bow_z := (0.0 if is_still else (0.14 * h))
	var st_stalk := SurfaceTool.new()
	st_stalk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 8
	var segs := 10
	for ri: int in (rings - 1):
		var t0 := float(ri) / float(rings - 1)
		var t1 := float(ri + 1) / float(rings - 1)
		var c0 := Vector3(0.0, t0 * h, bow_z * t0 * t0)
		var c1 := Vector3(0.0, t1 * h, bow_z * t1 * t1)
		var rad0 := lerpf(stalk_r * 1.25, stalk_r * 0.82, t0)
		var rad1 := lerpf(stalk_r * 1.25, stalk_r * 0.82, t1)
		for si: int in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			var v00 := c0 + d0 * rad0
			var v10 := c0 + d1 * rad0
			var v01 := c1 + d0 * rad1
			var v11 := c1 + d1 * rad1
			st_stalk.set_normal(d0); st_stalk.set_uv(Vector2(float(si) / float(segs), t0 * h * 0.5)); st_stalk.add_vertex(v00)
			st_stalk.set_normal(d1); st_stalk.set_uv(Vector2(float(si + 1) / float(segs), t0 * h * 0.5)); st_stalk.add_vertex(v10)
			st_stalk.set_normal(d1); st_stalk.set_uv(Vector2(float(si + 1) / float(segs), t1 * h * 0.5)); st_stalk.add_vertex(v11)
			st_stalk.set_normal(d0); st_stalk.set_uv(Vector2(float(si) / float(segs), t0 * h * 0.5)); st_stalk.add_vertex(v00)
			st_stalk.set_normal(d1); st_stalk.set_uv(Vector2(float(si + 1) / float(segs), t1 * h * 0.5)); st_stalk.add_vertex(v11)
			st_stalk.set_normal(d0); st_stalk.set_uv(Vector2(float(si) / float(segs), t1 * h * 0.5)); st_stalk.add_vertex(v01)
	var m_stalk := st_stalk.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m_stalk.surface_get_arrays(0))
	am.surface_set_material(am.get_surface_count() - 1, _mats["hearth_stalk"])

	# Surface 2: Non-emissive pale tallow wax beads exuded on stalk (or pooled at foot on Stills)
	if stage_idx >= 2:
		var st_wax := SurfaceTool.new()
		st_wax.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_beads := 7 if not is_still else 5
		for bi: int in n_beads:
			var tb := (0.04 if is_still else (0.30 + 0.52 * (float(bi) / float(n_beads))))
			var ba := float(bi) * 2.39996
			var bc := Vector3(0.0, tb * h, bow_z * tb * tb)
			var br := (foot_r * 0.55) if is_still else (lerpf(stalk_r * 1.25, stalk_r * 0.82, tb) * 1.02)
			var bpos := bc + Vector3(cos(ba) * br, 0.0, sin(ba) * br)
			_append_octa_bead(st_wax, bpos, (0.14 if is_still else 0.065) * sqrt(smult), 0.65 if is_still else 1.45)
		var m_wax := st_wax.commit()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m_wax.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, _mats["tallow_wax"])

	# Surface 3: Double-sided hinged radiator fans (`hearth_fan_fold.gdshader`)
	var crown := Vector3(0.0, h, bow_z)
	var rest_tilt := 0.78
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var COL := PackedColorArray()
	var IDX := PackedInt32Array()

	for fi: int in n_fans:
		var az := (float(fi) / float(n_fans)) * TAU
		var az_enc := fposmod(az, TAU) / TAU
		var radial := Vector3(cos(az), 0.0, sin(az))
		var lat := Vector3(-sin(az), 0.0, cos(az))
		var blade_axis := (radial * sin(rest_tilt) + Vector3.UP * cos(rest_tilt)).normalized()
		var blade_up := lat.cross(blade_axis).normalized() # points up/inward when open
		var hinge := crown + radial * (stalk_r * 0.78)
		# Sunward (+Z) spindle dorsal face gets stronger green photosynthetic partner under silver
		var sun_facing := clampf(0.5 + 0.5 * sin(az), 0.0, 1.0)
		var green_str := (0.16 if is_cold else 0.52) * sun_facing
		var dorsal_silver := Color(0.84, 0.86, 0.90, az_enc) if is_cold else Color(0.74, 0.77, 0.81, az_enc)
		var dorsal_green := Color(0.16, 0.34, 0.19, az_enc)
		var black_rad := Color(0.042, 0.043, 0.046, az_enc)

		var n_seg_l := 5
		for side: int in 2:
			# side 0 = outer dorsal spindle skin (silver+green on Hearths, matte-black on Stills)
			# side 1 = inner zenith radiator membrane (always matte-black)
			var s_sign := -1.0 if side == 0 else 1.0
			var base_v := V.size()
			for li: int in (n_seg_l + 1):
				var tl := float(li) / float(n_seg_l)
				var s_m := maxf(0.002, tl * fan_len)
				var w_here := fan_w * sin(clampf(0.16 + tl * 0.84, 0.0, 1.0) * PI)
				for wi: int in 3:
					var tw := float(wi) - 1.0 # -1, 0, +1 (ribbed trough in middle!)
					var rib_lift := (0.025 * fan_w) * (1.0 - absf(tw)) * s_sign
					var p := hinge + blade_axis * s_m + lat * (tw * w_here * 0.5) + blade_up * (s_sign * (0.014 + 0.008 * fan_len) + rib_lift)
					var nrm_f := (blade_up * s_sign + lat * (tw * 0.18 * s_sign)).normalized()
					var col_f := black_rad
					if not is_still and side == 0:
						var trough_k := (1.0 - absf(tw)) * green_str
						col_f = dorsal_silver.lerp(dorsal_green, trough_k)
						col_f.a = az_enc
					V.append(p)
					N.append(nrm_f)
					UV0.append(Vector2(0.5 + 0.5 * tw, tl))
					UV2.append(Vector2(hinge.y, s_m))
					COL.append(col_f)
			for li2: int in n_seg_l:
				for wi2: int in 2:
					var r0 := base_v + li2 * 3 + wi2
					var r1 := r0 + 1
					var r2 := r0 + 3
					var r3 := r2 + 1
					if side == 1:
						IDX.append(r0); IDX.append(r1); IDX.append(r3)
						IDX.append(r0); IDX.append(r3); IDX.append(r2)
					else:
						IDX.append(r0); IDX.append(r3); IDX.append(r1)
						IDX.append(r0); IDX.append(r2); IDX.append(r3)

	var fan_arr := []
	fan_arr.resize(Mesh.ARRAY_MAX)
	fan_arr[Mesh.ARRAY_VERTEX] = V
	fan_arr[Mesh.ARRAY_NORMAL] = N
	fan_arr[Mesh.ARRAY_TEX_UV] = UV0
	fan_arr[Mesh.ARRAY_TEX_UV2] = UV2
	fan_arr[Mesh.ARRAY_COLOR] = COL
	fan_arr[Mesh.ARRAY_INDEX] = IDX
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fan_arr)
	var fan_mat_key := "hearth_fan_cold" if is_cold else ("still_fan" if is_still else "hearth_fan_rim")
	am.surface_set_material(am.get_surface_count() - 1, _mats[fan_mat_key])
	return am


static func _append_octa_bead(st: SurfaceTool, c: Vector3, r: float, y_stretch: float) -> void:
	var top := c + Vector3(0.0, r * y_stretch, 0.0)
	var bot := c - Vector3(0.0, r * y_stretch, 0.0)
	var eq := [
		c + Vector3(r, 0.0, 0.0),
		c + Vector3(0.0, 0.0, r),
		c + Vector3(-r, 0.0, 0.0),
		c + Vector3(0.0, 0.0, -r),
	]
	for i: int in 4:
		var a: Vector3 = eq[i]
		var b: Vector3 = eq[(i + 1) % 4]
		var n1 := (b - top).cross(a - top).normalized()
		st.set_normal(n1); st.set_uv(Vector2(0.5, 1.0)); st.add_vertex(top)
		st.set_normal(n1); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(b)
		st.set_normal(n1); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(a)
		var n2 := (a - bot).cross(b - bot).normalized()
		st.set_normal(n2); st.set_uv(Vector2(0.5, 0.0)); st.add_vertex(bot)
		st.set_normal(n2); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(a)
		st.set_normal(n2); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(b)


func _build_hollow_pipe_mesh(r_bot: float, r_top: float, h: float, jagged_top: bool, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 12
	var wall_t := 0.72
	for i: int in segs:
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var h0 := h * (1.0 - (0.14 * absf(sin(a0 * 2.5)) if jagged_top else 0.0))
		var h1 := h * (1.0 - (0.14 * absf(sin(a1 * 2.5)) if jagged_top else 0.0))
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		# Outer wall
		var o00 := d0 * r_bot + Vector3(0.0, -0.2, 0.0)
		var o10 := d1 * r_bot + Vector3(0.0, -0.2, 0.0)
		var o01 := d0 * r_top + Vector3(0.0, h0, 0.0)
		var o11 := d1 * r_top + Vector3(0.0, h1, 0.0)
		st.set_normal(d0); st.set_uv(Vector2(float(i) / float(segs), 0.0)); st.add_vertex(o00)
		st.set_normal(d1); st.set_uv(Vector2(float(i + 1) / float(segs), 0.0)); st.add_vertex(o10)
		st.set_normal(d1); st.set_uv(Vector2(float(i + 1) / float(segs), 1.0)); st.add_vertex(o11)
		st.set_normal(d0); st.set_uv(Vector2(float(i) / float(segs), 0.0)); st.add_vertex(o00)
		st.set_normal(d1); st.set_uv(Vector2(float(i + 1) / float(segs), 1.0)); st.add_vertex(o11)
		st.set_normal(d0); st.set_uv(Vector2(float(i) / float(segs), 1.0)); st.add_vertex(o01)
		# Inner hollow bore + lip annulus
		var i01 := d0 * (r_top * wall_t) + Vector3(0.0, h0, 0.0)
		var i11 := d1 * (r_top * wall_t) + Vector3(0.0, h1, 0.0)
		var i00 := d0 * (r_top * wall_t) + Vector3(0.0, maxf(0.0, h0 - 1.5), 0.0)
		var i10 := d1 * (r_top * wall_t) + Vector3(0.0, maxf(0.0, h1 - 1.5), 0.0)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(o01)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(o11)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(i11)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(o01)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(i11)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(i01)
		st.set_normal(-d0); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(i01)
		st.set_normal(-d1); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(i11)
		st.set_normal(-d1); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(i10)
		st.set_normal(-d0); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(i01)
		st.set_normal(-d1); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(i10)
		st.set_normal(-d0); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(i00)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _build_fallen_pipe_mesh(rad: float, length_m: float, mat: Material) -> ArrayMesh:
	var m := _build_hollow_pipe_mesh(rad, rad * 0.92, length_m, true, mat)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arr := m.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var xf := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(86.0)), Vector3(0.0, rad * 0.85, -length_m * 0.45))
	var indices := IDX if not IDX.is_empty() else PackedInt32Array()
	if indices.is_empty():
		for vi: int in V.size():
			st.set_normal(xf.basis * N[vi])
			st.set_uv(UV0[vi])
			st.add_vertex(xf * V[vi])
	else:
		for ii: int in indices.size():
			var vi2 := indices[ii]
			st.set_normal(xf.basis * N[vi2])
			st.set_uv(UV0[vi2])
			st.add_vertex(xf * V[vi2])
	var out := st.commit()
	out.surface_set_material(0, mat)
	return out


func _build_boil_or_sail_cup_mesh(is_sail: bool) -> ArrayMesh:
	var am := ArrayMesh.new()
	var st_cup := SurfaceTool.new()
	st_cup.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 14
	var r_out := 0.34 if not is_sail else 0.42
	var r_in := r_out * 0.72
	var h := 0.24
	for i: int in segs:
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var b0 := d0 * (r_out * 0.65) + Vector3(0.0, -0.08, 0.0)
		var b1 := d1 * (r_out * 0.65) + Vector3(0.0, -0.08, 0.0)
		var t0 := d0 * r_out + Vector3(0.0, h, 0.0)
		var t1 := d1 * r_out + Vector3(0.0, h, 0.0)
		var c_in := Vector3(0.0, 0.03, 0.0)
		var i0 := d0 * r_in + Vector3(0.0, h, 0.0)
		var i1 := d1 * r_in + Vector3(0.0, h, 0.0)
		st_cup.set_normal(d0); st_cup.set_uv(Vector2(0, 0)); st_cup.add_vertex(b0)
		st_cup.set_normal(d1); st_cup.set_uv(Vector2(1, 0)); st_cup.add_vertex(b1)
		st_cup.set_normal(d1); st_cup.set_uv(Vector2(1, 1)); st_cup.add_vertex(t1)
		st_cup.set_normal(d0); st_cup.set_uv(Vector2(0, 0)); st_cup.add_vertex(b0)
		st_cup.set_normal(d1); st_cup.set_uv(Vector2(1, 1)); st_cup.add_vertex(t1)
		st_cup.set_normal(d0); st_cup.set_uv(Vector2(0, 1)); st_cup.add_vertex(t0)
		st_cup.set_normal(Vector3.UP); st_cup.set_uv(Vector2(0.5, 0.5)); st_cup.add_vertex(c_in)
		st_cup.set_normal(Vector3.UP); st_cup.set_uv(Vector2(0, 1)); st_cup.add_vertex(i0)
		st_cup.set_normal(Vector3.UP); st_cup.set_uv(Vector2(1, 1)); st_cup.add_vertex(i1)
	var m_cup := st_cup.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m_cup.surface_get_arrays(0))
	am.surface_set_material(0, _mats["hearth_foot"])

	# Small black radiator fan lip above water (`kettle` Boil cup / `sailcup` across wind)
	var st_lip := SurfaceTool.new()
	st_lip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fan_h := 0.56 if is_sail else 0.38
	var fan_w := 0.32 if is_sail else 0.24
	for side_s: float in [-1.0, 1.0]:
		var nrm := Vector3(0.0, 0.0, side_s)
		var p0 := Vector3(-fan_w * 0.5, h, r_out * 0.85)
		var p1 := Vector3(fan_w * 0.5, h, r_out * 0.85)
		var p2 := Vector3(fan_w * 0.7, h + fan_h, r_out * 0.98)
		var p3 := Vector3(-fan_w * 0.7, h + fan_h, r_out * 0.98)
		if side_s > 0.0:
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 0)); st_lip.add_vertex(p0)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 0)); st_lip.add_vertex(p1)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 1)); st_lip.add_vertex(p2)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 0)); st_lip.add_vertex(p0)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 1)); st_lip.add_vertex(p2)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 1)); st_lip.add_vertex(p3)
		else:
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 0)); st_lip.add_vertex(p0)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 1)); st_lip.add_vertex(p2)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 0)); st_lip.add_vertex(p1)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 0)); st_lip.add_vertex(p0)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(0, 1)); st_lip.add_vertex(p3)
			st_lip.set_normal(nrm); st_lip.set_uv(Vector2(1, 1)); st_lip.add_vertex(p2)
	var m_lip := st_lip.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m_lip.surface_get_arrays(0))
	am.surface_set_material(1, _mats["ember_mat"])
	return am


func _build_stoker_runner_mesh() -> ArrayMesh:
	# Creeping heat-seeker runner pointing toward warmer ground (+Z) with small dorsal black radiator fins
	var am := ArrayMesh.new()
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 8
	for i: int in segs:
		var z0 := -0.75 + 1.50 * (float(i) / float(segs))
		var z1 := -0.75 + 1.50 * (float(i + 1) / float(segs))
		var r0 := 0.08 * sin(clampf(0.15 + 0.75 * float(i) / float(segs), 0.0, 1.0) * PI)
		var r1 := 0.08 * sin(clampf(0.15 + 0.75 * float(i + 1) / float(segs), 0.0, 1.0) * PI)
		for s: int in 6:
			var a0 := float(s) / 6.0 * PI
			var a1 := float(s + 1) / 6.0 * PI
			var v00 := Vector3(cos(a0) * r0, sin(a0) * r0, z0)
			var v10 := Vector3(cos(a1) * r0, sin(a1) * r0, z0)
			var v01 := Vector3(cos(a0) * r1, sin(a0) * r1, z1)
			var v11 := Vector3(cos(a1) * r1, sin(a1) * r1, z1)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(0, 0)); st_b.add_vertex(v00)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(1, 0)); st_b.add_vertex(v10)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(1, 1)); st_b.add_vertex(v11)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(0, 0)); st_b.add_vertex(v00)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(1, 1)); st_b.add_vertex(v11)
			st_b.set_normal(Vector3.UP); st_b.set_uv(Vector2(0, 1)); st_b.add_vertex(v01)
	var mb := st_b.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mb.surface_get_arrays(0))
	am.surface_set_material(0, _mats["hearth_foot"])

	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fi: int in 6:
		var zc := -0.55 + float(fi) * 0.22
		var fh := 0.12 + 0.05 * (float(fi) / 5.0)
		for ss: float in [-1.0, 1.0]:
			var nrm := Vector3(ss, 0.0, 0.0)
			var p0 := Vector3(0.0, 0.04, zc - 0.07)
			var p1 := Vector3(0.0, 0.04, zc + 0.07)
			var p2 := Vector3(0.0, 0.04 + fh, zc + 0.05)
			if ss > 0.0:
				st_f.set_normal(nrm); st_f.set_uv(Vector2(0, 0)); st_f.add_vertex(p0)
				st_f.set_normal(nrm); st_f.set_uv(Vector2(1, 0)); st_f.add_vertex(p1)
				st_f.set_normal(nrm); st_f.set_uv(Vector2(1, 1)); st_f.add_vertex(p2)
			else:
				st_f.set_normal(nrm); st_f.set_uv(Vector2(0, 0)); st_f.add_vertex(p0)
				st_f.set_normal(nrm); st_f.set_uv(Vector2(1, 1)); st_f.add_vertex(p2)
				st_f.set_normal(nrm); st_f.set_uv(Vector2(1, 0)); st_f.add_vertex(p1)
	var mf := st_f.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mf.surface_get_arrays(0))
	am.surface_set_material(1, _mats["ember_mat"])
	return am


func _build_gill_wood_mesh(is_rust: bool, stage_idx: int) -> ArrayMesh:
	# Stubby 3-6 m mineral-crusted fungoid tree (`Limewood` / `Rustwood`) in breath meadows
	var smult: float = float(STAGE_MULTS[stage_idx])
	var h := 4.6 * smult
	var r0 := 0.34 * sqrt(smult)
	var am := ArrayMesh.new()
	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 10
	for i: int in segs:
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var b0 := d0 * r0 + Vector3(0.0, -0.15, 0.0)
		var b1 := d1 * r0 + Vector3(0.0, -0.15, 0.0)
		var t0 := d0 * (r0 * 0.68) + Vector3(0.0, h * 0.85, 0.0)
		var t1 := d1 * (r0 * 0.68) + Vector3(0.0, h * 0.85, 0.0)
		st_s.set_normal(d0); st_s.set_uv(Vector2(0, 0)); st_s.add_vertex(b0)
		st_s.set_normal(d1); st_s.set_uv(Vector2(1, 0)); st_s.add_vertex(b1)
		st_s.set_normal(d1); st_s.set_uv(Vector2(1, 1)); st_s.add_vertex(t1)
		st_s.set_normal(d0); st_s.set_uv(Vector2(0, 0)); st_s.add_vertex(b0)
		st_s.set_normal(d1); st_s.set_uv(Vector2(1, 1)); st_s.add_vertex(t1)
		st_s.set_normal(d0); st_s.set_uv(Vector2(0, 1)); st_s.add_vertex(t0)
	var ms := st_s.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ms.surface_get_arrays(0))
	am.surface_set_material(0, _mats["gill_flesh"])

	# Mineral-crusted shelf caps
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_caps := 1 if stage_idx <= 1 else 3
	for ci: int in n_caps:
		var cy := h * (0.88 - float(ci) * 0.18)
		var cx := (0.0 if ci == 0 else cos(float(ci) * 2.2) * r0 * 1.1)
		var cz := (0.0 if ci == 0 else sin(float(ci) * 2.2) * r0 * 1.1)
		var cr := (1.15 - float(ci) * 0.20) * smult
		var ch := 0.34 * smult
		var apex := Vector3(cx, cy + ch, cz)
		for si: int in 14:
			var a0 := float(si) / 14.0 * TAU
			var a1 := float(si + 1) / 14.0 * TAU
			var p0 := Vector3(cx + cos(a0) * cr, cy, cz + sin(a0) * cr)
			var p1 := Vector3(cx + cos(a1) * cr, cy, cz + sin(a1) * cr)
			var nrm := (p1 - apex).cross(p0 - apex).normalized()
			st_c.set_normal(nrm); st_c.set_uv(Vector2(0.5, 0.5)); st_c.add_vertex(apex)
			st_c.set_normal(nrm); st_c.set_uv(Vector2(1, 0)); st_c.add_vertex(p1)
			st_c.set_normal(nrm); st_c.set_uv(Vector2(0, 0)); st_c.add_vertex(p0)
	var mc := st_c.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mc.surface_get_arrays(0))
	am.surface_set_material(1, _mats["crust_red" if is_rust else "crust_white"])
	return am


func _build_saltcup_mesh(is_red: bool) -> ArrayMesh:
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 0.24
	var h := 0.18
	for i: int in 12:
		var a0 := float(i) / 12.0 * TAU
		var a1 := float(i + 1) / 12.0 * TAU
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		st.set_normal(d0); st.set_uv(Vector2(0, 0)); st.add_vertex(d0 * (r * 0.7) + Vector3(0, -0.05, 0))
		st.set_normal(d1); st.set_uv(Vector2(1, 0)); st.add_vertex(d1 * (r * 0.7) + Vector3(0, -0.05, 0))
		st.set_normal(d1); st.set_uv(Vector2(1, 1)); st.add_vertex(d1 * r + Vector3(0, h, 0))
		st.set_normal(d0); st.set_uv(Vector2(0, 0)); st.add_vertex(d0 * (r * 0.7) + Vector3(0, -0.05, 0))
		st.set_normal(d1); st.set_uv(Vector2(1, 1)); st.add_vertex(d1 * r + Vector3(0, h, 0))
		st.set_normal(d0); st.set_uv(Vector2(0, 1)); st.add_vertex(d0 * r + Vector3(0, h, 0))
	var mc := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mc.surface_get_arrays(0))
	am.surface_set_material(0, _mats["crust_red" if is_red else "crust_white"])

	# Condensate water disc inside cup
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wc := Vector3(0.0, h * 0.76, 0.0)
	for i2: int in 12:
		var a0 := float(i2) / 12.0 * TAU
		var a1 := float(i2 + 1) / 12.0 * TAU
		st_w.set_normal(Vector3.UP); st_w.add_vertex(wc)
		st_w.set_normal(Vector3.UP); st_w.add_vertex(wc + Vector3(cos(a1) * r * 0.82, 0.0, sin(a1) * r * 0.82))
		st_w.set_normal(Vector3.UP); st_w.add_vertex(wc + Vector3(cos(a0) * r * 0.82, 0.0, sin(a0) * r * 0.82))
	var mw := st_w.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mw.surface_get_arrays(0))
	var wmat := StandardMaterial3D.new()
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.albedo_color = Color(0.56, 0.24, 0.14, 0.88) if is_red else Color(0.68, 0.82, 0.86, 0.85)
	wmat.roughness = 0.08
	am.surface_set_material(1, wmat)
	return am


# ==============================================================================
# 2. ENTRY POINT: `apply_station`
# ==============================================================================

func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: KHazardWorld = null
) -> Dictionary:
	clear_pass()
	var k := biome_id + "/" + station_id
	if not handles_station(biome_id, station_id) or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_root.visible = true
	_active_key = k
	_active_sampler = sampler

	var stats := {
		"station_key": k,
		"family": "",
		"subkind": "",
		"hearth_trees": 0,
		"stalkdead_ring_count": 0,
		"ember_mats": 0,
		"boil_or_sail_cups": 0,
		"stokers": 0,
		"shade_caps": 0,
		"coal_moss_patches": 0,
		"still_trees": 0,
		"stillglass_trees": 0,
		"spray_mats": 0,
		"gill_pipes": 0,
		"gill_collars": 0,
		"gill_bellows": 0,
		"gill_fringes": 0,
		"gill_lamps": 0,
		"gill_rollbeads": 0,
		"gill_saltcups": 0,
		"gill_woods": 0,
		"ice_pipes": 0,
		"frost_jets": 0,
		"candles_lit": 0,
		"monk_pipe_cells": 0,
		"alph_fountain": 0,
		"siphon_trees": 0,
		"siphon_waxpots": 0,
		"siphon_bellows": 0,
		"siphon_ventcollars": 0,
		"siphon_spores": 0,
		"siphon_galls_veils": 0,
		"siphon_cold_xeno": 0,
		"siphon_polynya_xeno": 0,
		"fauna_spawned": 0,
		"trade_props": 0,
		"hazards_added": 0,
	}

	if HEARTH_STATIONS.has(k):
		_active_family = "hearths"
		_active_subkind = str(HEARTH_STATIONS[k])
		stats["family"] = "hearths"
		stats["subkind"] = _active_subkind
		if _active_subkind == "underground":
			_build_underground_hearths(station_id, world_root, hazard_world, stats)
		else:
			_build_surface_hearths(biome_id, station_id, _active_subkind, sampler, hazard_world, stats)
	elif STILL_STATIONS.has(k):
		_active_family = "stills"
		_active_subkind = "hot_basin"
		stats["family"] = "stills"
		stats["subkind"] = "hot_basin"
		_build_stills_station(biome_id, station_id, sampler, hazard_world, stats)
	elif GILL_STATIONS.has(k):
		_active_family = "gills"
		_active_subkind = str(GILL_STATIONS[k])
		stats["family"] = "gills"
		stats["subkind"] = _active_subkind
		_build_gills_station(biome_id, station_id, _active_subkind, world_root, sampler, hazard_world, stats)
	elif SIPHON_STATIONS.has(k):
		_active_family = "siphon"
		_active_subkind = str(SIPHON_STATIONS[k])
		stats["family"] = "siphon"
		stats["subkind"] = _active_subkind
		_build_siphon_station(biome_id, station_id, _active_subkind, world_root, sampler, hazard_world, stats)

	_sync_live_cycles(0.0)
	last_stats = stats
	return stats


# ==============================================================================
# 3. THE HEARTHS (RIM, COLD, CALDERA & UNDERGROUND TUNGANG HOLDS)
# ==============================================================================

func _find_dry_disc_center(sampler: RefCounted) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	# First scan a full 10x10 grid across the station's core_box for the bench with the most dry neighbors (`gh > wh + 1.2`)
	var best_pt := Vector3(cx, float(sampler.call("terrain_h", cx, cz)), cz)
	var best_score := -1.0
	for gx: int in 10:
		var px := lerpf(bx.x + 44.0, bx.z - 44.0, float(gx) / 9.0)
		for gz: int in 10:
			var pz := lerpf(bx.y + 44.0, bx.w - 44.0, float(gz) / 9.0)
			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if gh <= wh + 0.9:
				continue
			var dry_n := 1.0
			for ring_k: int in 6:
				var ang_k := float(ring_k) / 6.0 * TAU
				var tx_k := clampf(px + cos(ang_k) * 24.0, bx.x + 18.0, bx.z - 18.0)
				var tz_k := clampf(pz + sin(ang_k) * 24.0, bx.y + 18.0, bx.w - 18.0)
				if float(sampler.call("terrain_h", tx_k, tz_k)) > float(sampler.call("water_h", tx_k, tz_k)) + 0.6:
					dry_n += 1.0
			var dist_pen := Vector2(px - cx, pz - cz).length() * 0.002
			var sc := dry_n - dist_pen
			if sc > best_score:
				best_score = sc
				best_pt = Vector3(px, gh, pz)
	return best_pt


func _build_surface_hearths(
	biome_id: String,
	station_id: String,
	dress: String,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var is_cold := (dress == "cold")
	var is_caldera := (dress == "caldera")
	var disc := _find_dry_disc_center(sampler)
	var bx: Vector4 = sampler.get("core_box")

	# 1. Central Fumarole Crack (`>95 C` bare mouth) + `ember` Mat Aprons (`60-95 C`, flat matte-black radiators)
	var n_ember := 10 if not is_cold else 7
	for ei: int in n_ember:
		var a := float(ei) / float(n_ember) * TAU
		var er := 3.6 + 2.8 * fposmod(float(ei) * 0.618, 1.0)
		var ex := clampf(disc.x + cos(a) * er, bx.x + 12.0, bx.z - 12.0)
		var ez := clampf(disc.z + sin(a) * er, bx.y + 12.0, bx.w - 12.0)
		var ey := float(sampler.call("terrain_h", ex, ez))
		var em := _build_conformed_disc_mesh(sampler, ex, ez, 2.4 + 0.8 * float(ei % 3), 0.07, _mats["ember_mat"])
		var emi := MeshInstance3D.new()
		emi.name = "EmberMat_%d" % ei
		emi.mesh = em
		emi.position = Vector3(ex, ey, ez)
		_root.add_child(emi)
		stats["ember_mats"] = int(stats["ember_mats"]) + 1

	# 2. Warm Disc Floor `coal` Moss (`20-40 C` snow-free black fleshy turf between stalks)
	var n_coal := 16 if not is_cold else 12
	for ci: int in n_coal:
		var ac := float(ci) * 2.39996
		var rc := 9.0 + 18.0 * sqrt(float(ci + 1) / float(n_coal))
		var cx := clampf(disc.x + cos(ac) * rc, bx.x + 12.0, bx.z - 12.0)
		var cz := clampf(disc.z + sin(ac) * rc, bx.y + 12.0, bx.w - 12.0)
		var cy := float(sampler.call("terrain_h", cx, cz))
		if cy <= float(sampler.call("water_h", cx, cz)) + 0.2:
			continue
		var cm := _build_conformed_disc_mesh(sampler, cx, cz, 3.2, 0.05, _mats["coal_moss"])
		var cmi := MeshInstance3D.new()
		cmi.name = "CoalMoss_%d" % ci
		cmi.mesh = cm
		cmi.position = Vector3(cx, cy, cz)
		_root.add_child(cmi)
		stats["coal_moss_patches"] = int(stats["coal_moss_patches"]) + 1

	# 3. `kettle` Boil Cups (`40-80 C` hot pool rims)
	var boil_xfs: Array[Transform3D] = []
	for bi: int in 18:
		var ab := float(bi) / 18.0 * TAU
		var rb := 6.2 + 2.2 * sin(float(bi) * 1.7)
		var kx := clampf(disc.x + cos(ab) * rb, bx.x + 12.0, bx.z - 12.0)
		var kz := clampf(disc.z + sin(ab) * rb, bx.y + 12.0, bx.w - 12.0)
		var ky := maxf(float(sampler.call("terrain_h", kx, kz)), float(sampler.call("water_h", kx, kz)))
		var b_xf := Transform3D(Basis(Vector3.UP, ab + PI), Vector3(kx, ky + 0.02, kz))
		boil_xfs.append(b_xf)
	_add_multimesh("HearthBoilCups", _protos["boil_cup"] as ArrayMesh, boil_xfs)
	stats["boil_or_sail_cups"] = boil_xfs.size()

	# 4. 5-Stage `hearth` Trees (`25-60 C` disc; Rim vs Cold dress; Caldera supplements outer disc)
	var proto_key := "cold_hearth" if is_cold else "rim_hearth"
	var stage_meshes: Array = _protos[proto_key]
	var n_trees := (14 if is_caldera else (28 if is_cold else 34))
	var per_stage: Array = [[], [], [], [], []]
	for ti: int in n_trees:
		var at := float(ti) * 2.39996 + 0.4
		var rt := 8.5 + (24.0 if is_cold else 34.0) * sqrt(float(ti + 1) / float(n_trees))
		var hx := clampf(disc.x + cos(at) * rt, bx.x + 16.0, bx.z - 16.0)
		var hz := clampf(disc.z + sin(at) * rt, bx.y + 16.0, bx.w - 16.0)
		var hy := float(sampler.call("terrain_h", hx, hz))
		if hy <= float(sampler.call("water_h", hx, hz)) + 0.35:
			continue
		var st_i := (4 if ti % 5 == 0 else (3 if ti % 3 != 0 else (ti % 3)))
		# Foot thermotropism points toward hot disc center (+X rotated toward center)
		var to_hot := atan2(disc.z - hz, disc.x - hx)
		var sc := 0.88 + 0.26 * fposmod(float(ti) * 0.37, 1.0)
		var b_tree := Basis(Vector3.UP, -to_hot).scaled(Vector3.ONE * sc)
		(per_stage[st_i] as Array).append(Transform3D(b_tree, Vector3(hx, hy - 0.06, hz)))
		stats["hearth_trees"] = int(stats["hearth_trees"]) + 1

		# Mixed-ring `shade` cap (`10-25 C` outer ring): tilts to shade foot at noon, folds at dusk
		if rt > (18.0 if is_cold else 24.0) and (ti % 2 == 0):
			var sh_node := _build_shade_cap_node()
			sh_node.position = Vector3(hx + 1.15, float(sampler.call("terrain_h", hx + 1.15, hz + 0.6)) - 0.04, hz + 0.6)
			_root.add_child(sh_node)
			_shade_cap_nodes.append(sh_node)
			stats["shade_caps"] = int(stats["shade_caps"]) + 1

	for si_m: int in STAGES.size():
		var arr_xf: Array = per_stage[si_m]
		if not arr_xf.is_empty():
			var typed_xfs: Array[Transform3D] = []
			for xv: Variant in arr_xf:
				typed_xfs.append(xv as Transform3D)
			_add_multimesh("HearthTrees_%s" % STAGES[si_m], stage_meshes[si_m] as ArrayMesh, typed_xfs)

	# 5. `stoker` Runners (`10-25 C` disc edge, pointing upslope/inward toward warming ground!)
	var stoker_xfs: Array[Transform3D] = []
	var edge_r := 26.0 if is_cold else 36.0
	for ski: int in 22:
		var ask := float(ski) / 22.0 * TAU + 0.15
		var rsk := edge_r + 6.0 * sin(float(ski) * 2.1)
		var sx := clampf(disc.x + cos(ask) * rsk, bx.x + 14.0, bx.z - 14.0)
		var sz := clampf(disc.z + sin(ask) * rsk, bx.y + 14.0, bx.w - 14.0)
		var sy := float(sampler.call("terrain_h", sx, sz))
		if sy <= float(sampler.call("water_h", sx, sz)) + 0.3:
			continue
		var yaw_in := atan2(disc.x - sx, disc.z - sz)
		stoker_xfs.append(Transform3D(Basis(Vector3.UP, yaw_in), Vector3(sx, sy + 0.01, sz)))
	_add_multimesh("HearthStokerRunners", _protos["stoker_runner"] as ArrayMesh, stoker_xfs)
	stats["stokers"] = stoker_xfs.size()

	# 6. Concentric White `stalkdead` Migration Rings (centuries of vent walk: standing on Rim, wind-snapped pipes on Cold!)
	var dead_xfs: Array[Transform3D] = []
	var hist_offset := Vector2(-24.0, 18.0) # where the hot spot stood decades ago
	for ring_i: int in 2:
		var ring_r := (32.0 if is_cold else 44.0) + float(ring_i) * 14.0
		var n_ring := 16 + ring_i * 6
		for di: int in n_ring:
			var ad := float(di) / float(n_ring) * TAU + float(ring_i) * 0.23
			var dx := clampf(disc.x + hist_offset.x * float(ring_i + 1) * 0.5 + cos(ad) * ring_r, bx.x + 14.0, bx.z - 14.0)
			var dz := clampf(disc.z + hist_offset.y * float(ring_i + 1) * 0.5 + sin(ad) * ring_r, bx.y + 14.0, bx.w - 14.0)
			var dy := float(sampler.call("terrain_h", dx, dz))
			if dy <= float(sampler.call("water_h", dx, dz)) + 0.35:
				continue
			var d_yaw := float(di) * 1.17 if not is_cold else (0.65 + 0.18 * sin(float(di))) # wind-aligned snap on Cold Hearths
			var d_sc := 0.80 + 0.35 * fposmod(float(di) * 0.43, 1.0)
			dead_xfs.append(Transform3D(Basis(Vector3.UP, d_yaw).scaled(Vector3.ONE * d_sc), Vector3(dx, dy - 0.05, dz)))
	var dead_mesh: ArrayMesh = (_protos["stalkdead_fallen"] if is_cold else _protos["stalkdead_standing"]) as ArrayMesh
	_add_multimesh("HearthDeadMigrationRings", dead_mesh, dead_xfs)
	stats["stalkdead_ring_count"] = dead_xfs.size()

	# 7. Trade Goods & Dalab / Tungang Harvest Camps
	var camp_x := clampf(disc.x - 16.0, bx.x + 20.0, bx.z - 20.0)
	var camp_z := clampf(disc.z + 18.0, bx.y + 20.0, bx.w - 20.0)
	var camp_y := float(sampler.call("terrain_h", camp_x, camp_z))
	var trade_list := [
		["res://data/props/trade/combtree_honey_wax_firkin.glb", Vector3(0.0, 0.0, 0.0), 0.2],
		["res://data/props/trade/machine_wax_ingot_crate.glb", Vector3(0.75, 0.0, 0.15), -0.3],
		["res://data/props/trade/frost_coral_brine_carboy.glb", Vector3(-0.68, 0.0, 0.30), 0.5],
		["res://data/characters/pieces/props/msh_tungang_lamp_staff.glb", Vector3(0.35, 0.0, -0.55), 0.8],
	]
	if biome_id == "riftrim" and station_id in ["ledge", "hearths"]:
		# Dalab Genepriest Hearth-Study Cold-Chain Camp (`LORE.md` §6.1)
		trade_list.append(["res://data/props/trade/dalab_genecraft_coldchain_chest.glb", Vector3(1.55, 0.0, -0.20), 0.1])
		trade_list.append(["res://data/props/trade/dalab_vat_biogel_carboy_crate.glb", Vector3(2.25, 0.0, 0.25), -0.4])
		trade_list.append(["res://data/characters/pieces/props/dalab_specimen_cryo_caddy.glb", Vector3(1.25, 0.0, 0.55), 0.6])
	for tp: Array in trade_list:
		var off: Vector3 = tp[1]
		var py := float(sampler.call("terrain_h", camp_x + off.x, camp_z + off.z))
		if _spawn_glb(_root, str(tp[0]), Vector3(camp_x + off.x, maxf(camp_y - 1.2, py), camp_z + off.z), float(tp[2])) != null:
			stats["trade_props"] = int(stats["trade_props"]) + 1

	# 8. `KHazard` Wiring (central fumarole `heat` + fragile sinter `slip`/`heat` + cold rim outside disc)
	if hazard_world != null and hazard_world.hazards != null:
		hazard_world.hazards.add(KHazard.record("hearth_fumarole_core", Vector3(disc.x, disc.y, disc.z), {
			"kind": "heat", "danger": 0.85, "dose": 3.2, "shape": {"type": "cyl", "r": 5.5, "h": 2.6}, "look": false,
		}))
		hazard_world.hazards.add(KHazard.record("hearth_fumarole_gas", Vector3(disc.x, disc.y, disc.z), {
			"kind": "gas", "danger": 0.65, "dose": 0.8, "shape": {"type": "cyl", "r": 4.2, "h": 3.0}, "look": false,
		}))
		hazard_world.hazards.add(KHazard.record("hearth_frozen_rim", Vector3(disc.x + edge_r + 18.0, disc.y, disc.z), {
			"kind": "cold", "danger": 0.45, "dose": 0.35, "shape": {"type": "cyl", "r": 16.0, "h": 3.0}, "look": false,
		}))
		stats["hazards_added"] = 3


func _build_shade_cap_node() -> Node3D:
	var n := Node3D.new()
	n.name = "HearthShadeCap"
	var stalk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04; cm.bottom_radius = 0.06; cm.height = 0.48; cm.radial_segments = 8
	cm.material = _mats["hearth_stalk"]
	stalk.mesh = cm
	stalk.position.y = 0.24
	n.add_child(stalk)

	var hinge := Node3D.new()
	hinge.name = "CapHinge"
	hinge.position.y = 0.48
	n.add_child(hinge)

	var cap := MeshInstance3D.new()
	var cap_m := CylinderMesh.new()
	cap_m.top_radius = 0.08; cap_m.bottom_radius = 0.56; cap_m.height = 0.20; cap_m.radial_segments = 12
	cap_m.material = _mats["shade_cap"]
	cap.mesh = cap_m
	cap.position.y = 0.08
	hinge.add_child(cap)
	return n


func _build_underground_hearths(
	station_id: String,
	world_root: Node3D,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	# Dress exported cavern & crystal buckets with 1K `mineral.selenite` & `rock.limestone.ironstained`
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets != null:
		for ch: Node in buckets.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
			if nm.contains("crystal") or nm.contains("selenite") or nm.contains("beam") or nm.contains("gypsum") or nm.contains("chandelier"):
				mi.material_override = _mats["selenite_crystal"]
			elif nm.contains("fung") or nm.contains("crop"):
				mi.material_override = _mats["dark_crop_fungus"]
			else:
				var cav_m := (_mats["cavern_rock"] as StandardMaterial3D).duplicate() as StandardMaterial3D
				cav_m.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.material_override = cav_m

	# Hero camera anchor inside the cavern (`crystals` at y ~ -38 m, `hold` at y ~ -65 m)
	var center := Vector3(-514.0, -37.8, -366.0) if station_id == "crystals" else Vector3(-503.0, -65.5, -358.0)

	# Enclosing dark iron-stained limestone cavern vault dome so exterior brown fog sky never shows behind ceiling stalactites!
	var vault_mi := MeshInstance3D.new()
	vault_mi.name = "CavernOverheadRockVault"
	var vault_sm := SphereMesh.new()
	vault_sm.radius = 68.0
	vault_sm.height = 54.0
	vault_sm.is_hemisphere = true
	vault_sm.radial_segments = 28
	vault_sm.rings = 10
	var vault_mat := (_mats["cavern_rock"] as StandardMaterial3D).duplicate() as StandardMaterial3D
	vault_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	vault_mat.albedo_color = Color(0.24, 0.20, 0.17)
	vault_sm.material = vault_mat
	vault_mi.mesh = vault_sm
	vault_mi.position = center - Vector3(0.0, 5.5, 0.0)
	_root.add_child(vault_mi)

	# Giant faceted `mineral.selenite` megabeams spanning the chamber + localized warm Tungang hearth-wax lamps
	var beam_count := 14 if station_id == "crystals" else 8
	for bi: int in beam_count:
		var a := float(bi) * 2.39996
		var r := 6.0 + float(bi) * 2.1
		var bm := CylinderMesh.new()
		bm.top_radius = 0.42 + 0.22 * float(bi % 3)
		bm.bottom_radius = bm.top_radius * 1.18
		bm.height = 11.0 + 5.5 * float(bi % 4)
		bm.radial_segments = 6 # hexagonal selenite crystal prism!
		bm.material = _mats["selenite_crystal"]
		var bmi := MeshInstance3D.new()
		bmi.name = "SeleniteMegabeam_%d" % bi
		bmi.mesh = bm
		bmi.position = center + Vector3(cos(a) * r, 1.8 + float(bi % 3) * 1.4, sin(a) * r)
		bmi.rotation = Vector3(0.58 + 0.24 * sin(float(bi)), a, 0.35 * cos(float(bi)))
		_root.add_child(bmi)

	# Warm Tungang hearth-wax lamps (`light_volumetric_fog_energy = 0.0` so zero fog washout!)
	for li: int in 6:
		var la := float(li) / 6.0 * TAU
		var lp := center + Vector3(cos(la) * 11.5, 2.2, sin(la) * 11.5)
		var ol := OmniLight3D.new()
		ol.name = "TungangHearthWaxLamp_%d" % li
		ol.light_color = Color(1.0, 0.80, 0.54) if li % 2 == 0 else Color(0.76, 0.90, 0.98)
		ol.light_energy = 2.4
		ol.omni_range = 28.0
		ol.omni_attenuation = 1.15
		ol.shadow_enabled = false
		ol.light_volumetric_fog_energy = 0.0
		ol.position = lp
		_root.add_child(ol)

	# On `hold`: Tungang dark-crop fungus shelves & hearth-wax / stalk-brine stores (`riftrim/PLAN.md:287-288`)
	var trade_anchor := center + Vector3(4.5, -0.6, 5.2)
	var ug_trade_paths: Array[String] = [
		"res://data/props/trade/combtree_honey_wax_firkin.glb",
		"res://data/props/trade/machine_wax_ingot_crate.glb",
		"res://data/props/trade/frost_coral_brine_carboy.glb",
		"res://data/characters/pieces/props/msh_tungang_lamp_staff.glb",
	]
	for ti: int in 4:
		var path_t: String = ug_trade_paths[ti]
		if _spawn_glb(_root, path_t, trade_anchor + Vector3(float(ti) * 0.85, 0.0, 0.25 * float(ti % 2)), float(ti) * 0.5) != null:
			stats["trade_props"] = int(stats["trade_props"]) + 1

	if station_id == "hold":
		for si: int in 8:
			var shelf := MeshInstance3D.new()
			var cap_m := CylinderMesh.new()
			cap_m.top_radius = 0.45; cap_m.bottom_radius = 0.28; cap_m.height = 0.36; cap_m.radial_segments = 10
			cap_m.material = _mats["dark_crop_fungus"]
			shelf.mesh = cap_m
			shelf.position = trade_anchor + Vector3(-2.5 + float(si % 4) * 0.95, 0.18 + float(si / 4) * 0.45, -1.8)
			_root.add_child(shelf)

	if hazard_world != null and hazard_world.hazards != null:
		hazard_world.hazards.add(KHazard.record("cavern_scalding_sump", center + Vector3(0.0, -1.5, -4.0), {
			"kind": "heat", "danger": 0.90, "dose": 4.0, "shape": {"type": "cyl", "r": 9.0, "h": 3.5}, "look": false,
		}))
		hazard_world.hazards.add(KHazard.record("selenite_beam_slip", center, {
			"kind": "slip", "danger": 0.35, "dose": 0.0, "shape": {"type": "cyl", "r": 18.0, "h": 4.0}, "look": false,
		}))
		stats["hazards_added"] = 2


# ==============================================================================
# 4. HOT-COUNTRY COUSIN: THE STILLS (`119 C` BOILING BASINS, `1.9-2.0 atm`)
# ==============================================================================

func _build_stills_station(
	biome_id: String,
	_station_id: String,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# Locate 3 boiling spring / geyser-cone centers near the tile center
	var vents: Array[Vector3] = []
	for vi: int in 3:
		var av := float(vi) * TAU / 3.0 + 0.35
		var rv := 14.0 + float(vi) * 16.0
		var vx := clampf(cx + cos(av) * rv, bx.x + 34.0, bx.z - 34.0)
		var vz := clampf(cz + sin(av) * rv, bx.y + 34.0, bx.w - 34.0)
		var vy := maxf(float(sampler.call("terrain_h", vx, vz)), float(sampler.call("water_h", vx, vz)))
		vents.append(Vector3(vx, vy, vz))

	var still_stages: Array = _protos["still_tree"]
	var per_stage: Array = [[], [], [], [], []]
	var glass_xfs: Array[Transform3D] = []
	var sail_xfs: Array[Transform3D] = []

	for v_idx: int in vents.size():
		var vc := vents[v_idx]
		var spray_r := 6.5

		# 1. `spraymat` inside the scalded geyser spray ring (where Still trees cannot stand!)
		for smi: int in 6:
			var asm := float(smi) / 6.0 * TAU
			var sx := vc.x + cos(asm) * (spray_r * 0.58)
			var sz := vc.z + sin(asm) * (spray_r * 0.58)
			var sy := float(sampler.call("terrain_h", sx, sz))
			var sm_mesh := _build_conformed_disc_mesh(sampler, sx, sz, 2.3, 0.05, _mats["ember_mat"])
			var mn := MeshInstance3D.new()
			mn.name = "StillSprayMat_%d_%d" % [v_idx, smi]
			mn.mesh = sm_mesh
			mn.position = Vector3(sx, sy, sz)
			_root.add_child(mn)
			stats["spray_mats"] = int(stats["spray_mats"]) + 1

		# 2. Ring of 15-28 m `still` trees just outside the spray line (`r = 7.5 .. 13.5 m`)
		var n_ring := 9
		for ti: int in n_ring:
			var at := float(ti) / float(n_ring) * TAU + float(v_idx) * 0.4
			var rt := spray_r + 1.6 + 4.2 * fposmod(float(ti) * 0.618, 1.0)
			var tx := clampf(vc.x + cos(at) * rt, bx.x + 16.0, bx.z - 16.0)
			var tz := clampf(vc.z + sin(at) * rt, bx.y + 16.0, bx.w - 16.0)
			var ty := float(sampler.call("terrain_h", tx, tz))
			var wh_t := float(sampler.call("water_h", tx, tz))
			if wh_t > ty + 1.4: # stands on boiling margin/cone, not deep sea
				continue
			var st_i := (4 if ti % 4 == 0 else (3 if ti % 2 == 0 else (ti % 3)))
			var sc := 0.85 + 0.28 * fposmod(float(ti + v_idx) * 0.31, 1.0)
			(per_stage[st_i] as Array).append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), Vector3(tx, maxf(ty, wh_t - 0.35) - 0.10, tz)))
			stats["still_trees"] = int(stats["still_trees"]) + 1

		# 3. `sailcup` along warm 40-80 C runoff channel radiating from spring
		for sci: int in 8:
			var d_run := spray_r + 4.0 + float(sci) * 2.4
			var r_ang := 0.85 + float(v_idx) * 1.9
			var rcx := clampf(vc.x + cos(r_ang) * d_run, bx.x + 12.0, bx.z - 12.0)
			var rcz := clampf(vc.z + sin(r_ang) * d_run, bx.y + 12.0, bx.w - 12.0)
			var rcy := maxf(float(sampler.call("terrain_h", rcx, rcz)), float(sampler.call("water_h", rcx, rcz)))
			sail_xfs.append(Transform3D(Basis(Vector3.UP, 0.45), Vector3(rcx, rcy + 0.02, rcz)))

		# 4. `stillglass` hollow white silicified dead Still trees by shifted/dead spring plumbing
		for gi: int in 4:
			var ag := float(gi) * 1.57 + 0.3 + float(v_idx)
			var gx := clampf(vc.x + 18.0 + cos(ag) * 7.5, bx.x + 16.0, bx.z - 16.0)
			var gz := clampf(vc.z - 14.0 + sin(ag) * 7.5, bx.y + 16.0, bx.w - 16.0)
			var gy := float(sampler.call("terrain_h", gx, gz))
			if gy >= float(sampler.call("water_h", gx, gz)) - 0.2:
				var gsc := 0.78 + 0.36 * float(gi % 3) * 0.5
				glass_xfs.append(Transform3D(Basis(Vector3.UP, ag).scaled(Vector3.ONE * gsc), Vector3(gx, gy - 0.12, gz)))

		# 5. Periodic geyser scald `KHazard` synced with `flinch_k` cycle (`period = 24 s`)
		if hazard_world != null and hazard_world.hazards != null:
			hazard_world.hazards.add(KHazard.record("still_geyser_scald_%d" % v_idx, vc, {
				"kind": "heat", "danger": 0.92, "dose": 4.5,
				"shape": {"type": "cyl", "r": spray_r, "h": 8.0},
				"cycle": {"period": 24.0, "warn": 3.0, "ramp": 0.8, "on": 4.5, "after": 2.0, "afterK": 0.35, "offset": 0.0},
				"look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1

	for si_s: int in STAGES.size():
		var arr_s: Array = per_stage[si_s]
		if not arr_s.is_empty():
			var typed_s: Array[Transform3D] = []
			for xvs: Variant in arr_s:
				typed_s.append(xvs as Transform3D)
			_add_multimesh("StillTrees_%s" % STAGES[si_s], still_stages[si_s] as ArrayMesh, typed_s)

	if not glass_xfs.is_empty():
		_add_multimesh("SilicifiedStillglassTrees", _protos["stillglass"] as ArrayMesh, glass_xfs)
		stats["stillglass_trees"] = glass_xfs.size()
	if not sail_xfs.is_empty():
		_add_multimesh("StillSailCups", _protos["sail_cup"] as ArrayMesh, sail_xfs)
		stats["boil_or_sail_cups"] = sail_xfs.size()

	# 6. Stills Trade Cargo (pooled tallow wax, silica cullet from `stillglass`, spice/salt isle cargo)
	var c0 := vents[0] + Vector3(14.5, 0.0, 9.5)
	var trade_stills := [
		"res://data/props/trade/machine_wax_ingot_crate.glb",
		"res://data/props/trade/washed_silica_cullet_sack.glb",
		"res://data/props/trade/crown_glass_pane_and_bottle_crate.glb",
		"res://data/props/trade/matted_salt_bale.glb" if biome_id != "throne" else "res://data/props/trade/throne_wild_ranj_resin_fardel.glb",
	]
	for tsi: int in trade_stills.size():
		var px := clampf(c0.x + float(tsi) * 0.85, bx.x + 14.0, bx.z - 14.0)
		var pz := clampf(c0.z + 0.3 * float(tsi % 2), bx.y + 14.0, bx.w - 14.0)
		var py := float(sampler.call("terrain_h", px, pz))
		if py > float(sampler.call("water_h", px, pz)) + 0.3:
			if _spawn_glb(_root, trade_stills[tsi], Vector3(px, py, pz), float(tsi) * 0.45) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1


# ==============================================================================
# 5. THE GILLS (ALL 6 CANONICAL STATIONS + LIVE SIDEREAL TIDAL BREATH)
# ==============================================================================

func _build_gills_station(
	_biome_id: String,
	_station_id: String,
	subkind: String,
	world_root: Node3D,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var is_red := subkind in ["red_gill", "red_ladder"]
	var is_ladder := subkind in ["red_ladder", "white_pass"]
	var is_candles := (subkind == "white_candles")
	var is_alph := subkind in ["alph_head", "xanadu_gills"]

	# 1. Dress exported Buckets & Items with non-iridescent 1K `rock.lamina.pipe` & oxide/brucite crusts,
	#    and prune any stray desert scrub or glowing valley flowers on high alpine Gills
	var pipe_mat: Material = _mats["pipe_ice" if is_ladder else ("pipe_red" if is_red else "pipe_white")]
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets != null:
		for ch: Node in buckets.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
			if nm.contains("pipe") or nm.contains("chimney") or nm.contains("gill"):
				mi.material_override = pipe_mat
			elif nm.contains("collar") or nm.contains("crust"):
				mi.material_override = _mats["crust_red" if is_red else "crust_white"]

	var items := world_root.get_node_or_null("Items")
	if items != null and is_ladder:
		for ich: Node in items.get_children():
			var inm := ich.name.to_lower()
			if inm.contains("tree") or inm.contains("shrub") or inm.contains("bush") or inm.contains("poplar"):
				if ich is Node3D:
					(ich as Node3D).visible = false

	# Determine hero gill line inside core_box
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if subkind == "white_gill":
		cx = 0.0; cz = 674.0
	elif subkind == "alph_head":
		cx = -404.2; cz = -58.3
	cx = clampf(cx, bx.x + 48.0, bx.z - 48.0)
	cz = clampf(cz, bx.y + 48.0, bx.w - 48.0)

	# 2. Build live or dead Gill Lips, Breath Pipes (`pipe`), Collars (`collar`), Bellows (`bellows`),
	#    Fringes (`fringe`), and In-Breath-Only Blue Throat Lamps (`lamp` / `glamp`)!
	var pipe_xfs: Array[Transform3D] = []
	var fallen_xfs: Array[Transform3D] = []
	var n_pipes := 26 if not is_ladder else 18
	var gill_len := 130.0
	var gill_dir := Vector2(0.84, 0.54).normalized() # radial / ring trend
	var gill_nrm := Vector2(-gill_dir.y, gill_dir.x)

	# Dynamic redox collar material instance for this station (matte-dark on in-breath <-> wet-bright on out-breath)
	var collar_mat := (_mats["crust_red" if is_red else "crust_white"] as StandardMaterial3D).duplicate() as StandardMaterial3D
	_gill_collar_mats.append(collar_mat)

	# In-breath-only faint blue throat lamp material (`glamp`: glows ONLY on in-breath `1 - breath_k`!)
	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(0.55, 0.72, 0.88)
	lamp_mat.roughness = 0.42
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(0.24, 0.58, 1.0)
	lamp_mat.emission_energy_multiplier = 0.0
	_gill_lamp_mats.append(lamp_mat)

	var pipe_proto := _build_hollow_pipe_mesh(
		1.15 if is_red else 1.35,
		1.42 if is_red else 0.88, # Red = tall & flared; White = squat & tapering/branching
		14.5 if is_red else 6.8,
		false,
		pipe_mat
	)

	for pi: int in n_pipes:
		var u := (float(pi) / float(maxi(1, n_pipes - 1)) - 0.5) * gill_len
		var side_s := -1.0 if (pi % 2 == 0) else 1.0
		var curve := (0.004 * u * u) if not is_red else 0.0 # White gills curve in rings; Red gills are straight radial!
		var lip_off := (7.5 + 3.0 * fposmod(float(pi) * 0.37, 1.0)) * side_s + curve
		var px := clampf(cx + gill_dir.x * u + gill_nrm.x * lip_off, bx.x + 14.0, bx.z - 14.0)
		var pz := clampf(cz + gill_dir.y * u + gill_nrm.y * lip_off, bx.y + 14.0, bx.w - 14.0)
		var py := float(sampler.call("terrain_h", px, pz))
		var p_sc := (0.65 + 0.55 * fposmod(float(pi) * 0.618, 1.0)) * (0.72 if is_ladder else 1.0)
		pipe_xfs.append(Transform3D(Basis(Vector3.UP, float(pi) * 0.9).scaled(Vector3.ONE * p_sc), Vector3(px, py - 0.25, pz)))
		stats["gill_pipes"] = int(stats["gill_pipes"]) + 1

		if pi % 4 == 1:
			fallen_xfs.append(Transform3D(Basis(Vector3.UP, float(pi) * 1.4), Vector3(px - gill_nrm.x * lip_off * 0.5, py, pz - gill_nrm.y * lip_off * 0.5)))

		# Skip live biological collars/fringes/lamps on dead dry candle gills or above 8.5 km frost-jet zone
		if is_candles and pi % 3 != 0:
			continue

		var mouth_y := py - 0.25 + (14.5 if is_red else 6.8) * p_sc

		# Living oxide/brucite collar at pipe mouth & young gill lip
		if pi % 2 == 0:
			var col_mi := MeshInstance3D.new()
			var tor := CylinderMesh.new()
			tor.top_radius = 1.45 * p_sc; tor.bottom_radius = 1.62 * p_sc; tor.height = 0.42; tor.radial_segments = 12
			tor.material = collar_mat
			col_mi.mesh = tor
			col_mi.position = Vector3(px, mouth_y - 0.12, pz)
			_root.add_child(col_mi)
			stats["gill_collars"] = int(stats["gill_collars"]) + 1

		# Streaming / sucked-in `Breath fringe` (`1 m` filaments at mouth)
		if not is_ladder and pi % 3 == 0:
			var fr_node := _build_breath_fringe_crown(1.15 * p_sc)
			fr_node.position = Vector3(px, mouth_y, pz)
			_root.add_child(fr_node)
			_gill_fringe_nodes.append(fr_node)
			stats["gill_fringes"] = int(stats["gill_fringes"]) + 1

		# Deep throat `lamp` (`glamp` — faint blue ONLY on in-breath!)
		if pi % 4 == 0:
			var tx := clampf(cx + gill_dir.x * u, bx.x + 14.0, bx.z - 14.0)
			var tz := clampf(cz + gill_dir.y * u, bx.y + 14.0, bx.w - 14.0)
			var ty := float(sampler.call("terrain_h", tx, tz)) - 0.35
			var lmi := MeshInstance3D.new()
			var dm := CylinderMesh.new()
			dm.top_radius = 0.55; dm.bottom_radius = 0.65; dm.height = 0.12; dm.radial_segments = 10
			dm.material = lamp_mat
			lmi.mesh = dm
			lmi.position = Vector3(tx, ty, tz)
			_root.add_child(lmi)
			var lol := OmniLight3D.new()
			lol.light_color = Color(0.28, 0.62, 1.0)
			lol.light_energy = 0.0
			lol.omni_range = 7.5
			lol.shadow_enabled = false
			lol.light_volumetric_fog_energy = 0.0
			lol.position = Vector3(tx, ty + 0.45, tz)
			_root.add_child(lol)
			_gill_lamp_lights.append(lol)
			stats["gill_lamps"] = int(stats["gill_lamps"]) + 1

	_add_multimesh("GillBreathPipes", pipe_proto, pipe_xfs)
	if not fallen_xfs.is_empty():
		var f_proto := _build_fallen_pipe_mesh(0.85, 5.2, pipe_mat)
		_add_multimesh("GillFallenPipeRings", f_proto, fallen_xfs)

	# 3. `Bellows pad` diaphragms stretched across narrow cracks (`bulges up on out-breath, sinks on in-breath`)
	if not is_ladder:
		for bi: int in 7:
			var ub := (float(bi) / 6.0 - 0.5) * (gill_len * 0.72)
			var bpx := clampf(cx + gill_dir.x * ub + gill_nrm.x * 2.2 * sin(float(bi)), bx.x + 14.0, bx.z - 14.0)
			var bpz := clampf(cz + gill_dir.y * ub + gill_nrm.y * 2.2 * sin(float(bi)), bx.y + 14.0, bx.w - 14.0)
			var bpy := float(sampler.call("terrain_h", bpx, bpz))
			var bel_n := Node3D.new()
			bel_n.name = "GillBellowsPad_%d" % bi
			bel_n.position = Vector3(bpx, bpy + 0.08, bpz)
			var bel_mi := MeshInstance3D.new()
			var spm := SphereMesh.new()
			spm.radius = 1.45; spm.height = 0.85; spm.is_hemisphere = true; spm.radial_segments = 14; spm.rings = 5
			spm.material = _mats["bellows_membrane"]
			bel_mi.mesh = spm
			bel_n.add_child(bel_mi)
			_root.add_child(bel_n)
			_gill_bellows_nodes.append(bel_n)
			stats["gill_bellows"] = int(stats["gill_bellows"]) + 1

	# 4. Downwind SE (`+X, +Z`) Breath Meadow (`dewmat`, `saltcup`, `whitewood`/`rustwood`, rolling `rollbead`)
	if not is_ladder:
		var se_dir := Vector2(0.707, 0.707)
		# Dew mats
		for dmi: int in 14:
			var dist_m := 12.0 + float(dmi) * 3.4
			var lat_m := (float(dmi % 5) - 2.0) * 11.0
			var mx := clampf(cx + se_dir.x * dist_m - se_dir.y * lat_m, bx.x + 14.0, bx.z - 14.0)
			var mz := clampf(cz + se_dir.y * dist_m + se_dir.x * lat_m, bx.y + 14.0, bx.w - 14.0)
			var my := float(sampler.call("terrain_h", mx, mz))
			var dm_mesh := _build_conformed_disc_mesh(sampler, mx, mz, 3.8, 0.05, _mats["dewmat_red" if is_red else "dewmat_white"])
			var dm_mi := MeshInstance3D.new()
			dm_mi.mesh = dm_mesh
			dm_mi.position = Vector3(mx, my, mz)
			_root.add_child(dm_mi)

		# Salt cups (condensate water bowls along outer meadow edge)
		var cup_xfs: Array[Transform3D] = []
		for sci: int in 18:
			var u_c := (float(sci) / 17.0 - 0.5) * 76.0
			var scx := clampf(cx + se_dir.x * 26.0 + gill_dir.x * u_c, bx.x + 12.0, bx.z - 12.0)
			var scz := clampf(cz + se_dir.y * 26.0 + gill_dir.y * u_c, bx.y + 12.0, bx.w - 12.0)
			var scy := float(sampler.call("terrain_h", scx, scz))
			cup_xfs.append(Transform3D(Basis(Vector3.UP, float(sci) * 0.7), Vector3(scx, scy + 0.02, scz)))
		_add_multimesh("GillSaltCups", _protos["saltcup_red" if is_red else "saltcup_white"] as ArrayMesh, cup_xfs)
		stats["gill_saltcups"] = cup_xfs.size()

		# `Limewood` / `Rustwood` (`3-6 m` mineral-crusted fungoid trees, below `treeH`)
		if not is_alph: # Alph's Head is at 6.3 km (> White `treeH` 4,750 m!)
			var wood_stages: Array = _protos["rustwood" if is_red else "whitewood"]
			var wood_xfs: Array[Transform3D] = []
			for wi: int in 14:
				var uw := (float(wi) / 13.0 - 0.5) * 68.0
				var dw := 14.0 + 9.0 * fposmod(float(wi) * 0.618, 1.0)
				var wx := clampf(cx + se_dir.x * dw + gill_dir.x * uw, bx.x + 14.0, bx.z - 14.0)
				var wz := clampf(cz + se_dir.y * dw + gill_dir.y * uw, bx.y + 14.0, bx.w - 14.0)
				var wy := float(sampler.call("terrain_h", wx, wz))
				wood_xfs.append(Transform3D(Basis(Vector3.UP, float(wi) * 1.3), Vector3(wx, wy - 0.06, wz)))
			_add_multimesh("GillBreathMeadowWoods", wood_stages[3] as ArrayMesh, wood_xfs)
			stats["gill_woods"] = wood_xfs.size()

		# `rollbead` (`Tide bead` — 5-20 cm hollow spheres rolled out on out-breath and drawn back on in-breath!)
		var bead_xfs: Array[Transform3D] = []
		for rbi: int in 36:
			var ub2 := (float(rbi) / 35.0 - 0.5) * 84.0
			var side_b := -1.0 if rbi % 2 == 0 else 1.0
			var bx_p := clampf(cx + gill_dir.x * ub2 + gill_nrm.x * (5.5 * side_b), bx.x + 12.0, bx.z - 12.0)
			var bz_p := clampf(cz + gill_dir.y * ub2 + gill_nrm.y * (5.5 * side_b), bx.y + 12.0, bx.w - 12.0)
			var by_p := float(sampler.call("terrain_h", bx_p, bz_p)) + 0.11
			var bsc := 0.55 + 0.85 * fposmod(float(rbi) * 0.41, 1.0)
			var bxf := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * bsc), Vector3(bx_p, by_p, bz_p))
			bead_xfs.append(bxf)
			_gill_rollbead_bases.append(bxf)
			_gill_rollbead_dirs.append(Vector3(gill_nrm.x * side_b, 0.0, gill_nrm.y * side_b).normalized())
		_gill_rollbead_mm = _add_multimesh("GillTideRollbeads", _protos["rollbead_red" if is_red else "rollbead_white"] as Mesh, bead_xfs)
		stats["gill_rollbeads"] = bead_xfs.size()

	# 5. Downwind Out-Breath Steam Wall Columns (scale with `breath_k`)
	if not is_candles:
		for sti: int in 10:
			var ust := (float(sti) / 9.0 - 0.5) * (gill_len * 0.85)
			var stx := clampf(cx + gill_dir.x * ust, bx.x + 14.0, bx.z - 14.0)
			var stz := clampf(cz + gill_dir.y * ust, bx.y + 14.0, bx.w - 14.0)
			var sty := float(sampler.call("terrain_h", stx, stz))
			var st_n := _build_steam_column_node(16.0 if not is_ladder else 11.0)
			st_n.position = Vector3(stx, sty, stz)
			_root.add_child(st_n)
			_gill_steam_nodes.append(st_n)

	# 6. Station-Specific Landmarks:
	#    A) `red_ladder` & `white_pass`: Erebus `icepipe` towers + `>8.3 km` Vapor-Flash Frost Jets & SE Rime Fans (+ caravan chains/cairns on `white_pass`)
	if is_ladder:
		var ice_proto := _build_hollow_pipe_mesh(1.55, 0.92, 9.5, true, _mats["pipe_ice"])
		var ice_xfs: Array[Transform3D] = []
		for ii: int in 14:
			var ui := (float(ii) / 13.0 - 0.5) * 110.0
			var ix := clampf(cx + cos(float(ii) * 1.7) * 28.0 + ui * 0.4, bx.x + 16.0, bx.z - 16.0)
			var iz := clampf(cz + sin(float(ii) * 1.7) * 28.0 - ui * 0.3, bx.y + 16.0, bx.w - 16.0)
			var iy := float(sampler.call("terrain_h", ix, iz))
			ice_xfs.append(Transform3D(Basis(Vector3.UP, float(ii) * 0.8), Vector3(ix, iy - 0.2, iz)))
		_add_multimesh("ErebusFumarolicIcePipes", ice_proto, ice_xfs)
		stats["ice_pipes"] = ice_xfs.size()

		# Upslope Vapor-Flash Frost Jets & Leeward SE Rime Fans
		for fji: int in 8:
			var fjx := clampf(cx - 26.0 + float(fji) * 8.5, bx.x + 16.0, bx.z - 16.0)
			var fjz := clampf(cz - 24.0 + float(fji % 3) * 11.0, bx.y + 16.0, bx.w - 16.0)
			var fjy := float(sampler.call("terrain_h", fjx, fjz))
			# Leeward SE rime fan wedge
			var rime := MeshInstance3D.new()
			var rcm := PrismMesh.new()
			rcm.size = Vector3(3.4, 0.55, 6.8)
			rcm.material = _mats["rime_ice"]
			rime.mesh = rcm
			rime.position = Vector3(fjx + 2.2, fjy + 0.15, fjz + 2.2)
			rime.rotation.y = deg_to_rad(45.0)
			_root.add_child(rime)
			var jet_n := _build_steam_column_node(18.0)
			jet_n.position = Vector3(fjx, fjy, fjz)
			_root.add_child(jet_n)
			_gill_steam_nodes.append(jet_n)
			stats["frost_jets"] = int(stats["frost_jets"]) + 1

		# On `catch/gills-pass`: Lasso-Strongbow caravan crossing cairns & iron safety chains!
		if subkind == "white_pass":
			var prev_post := Vector3.ZERO
			for ci_p: int in 8:
				var cpx := clampf(cx - 32.0 + float(ci_p) * 9.5, bx.x + 14.0, bx.z - 14.0)
				var cpz := clampf(cz + 16.0 - float(ci_p) * 4.2, bx.y + 14.0, bx.w - 14.0)
				var cpy := float(sampler.call("terrain_h", cpx, cpz))
				var cairn := MeshInstance3D.new()
				var c_cyl := CylinderMesh.new()
				c_cyl.top_radius = 0.28; c_cyl.bottom_radius = 0.62; c_cyl.height = 1.45; c_cyl.radial_segments = 8
				c_cyl.material = _mats["pipe_white"]
				cairn.mesh = c_cyl
				cairn.position = Vector3(cpx, cpy + 0.68, cpz)
				_root.add_child(cairn)
				var top_pt := Vector3(cpx, cpy + 1.18, cpz)
				if ci_p > 0:
					var span := top_pt - prev_post
					var chain := MeshInstance3D.new()
					var ch_b := BoxMesh.new()
					ch_b.size = Vector3(0.06, 0.06, span.length())
					ch_b.material = _mats["crust_red"]
					chain.mesh = ch_b
					chain.position = (prev_post + top_pt) * 0.5 - Vector3(0.0, 0.12, 0.0)
					chain.look_at_from_position(chain.position, top_pt, Vector3.UP)
					_root.add_child(chain)
				prev_post = top_pt

	#    B) `white_candles` (`catch/gills-candles`): Dry-Gill Solar-Dimmed Blue `Qadal` Flames,
	#       History Monks' 2-Cell Habitable Fallen-Pipe Hermitage, Geomancers' Gas-House & Bloomery Smelting!
	if is_candles:
		var candle_mat := StandardMaterial3D.new()
		candle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		candle_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		candle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		candle_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		candle_mat.albedo_color = Color(0.20, 0.55, 1.0, 0.78)
		_gill_candle_mats.append(candle_mat)

		for qi: int in 16:
			var uq := (float(qi) / 15.0 - 0.5) * 86.0
			var qx := clampf(cx + gill_dir.x * uq + sin(float(qi) * 2.1) * 4.5, bx.x + 14.0, bx.z - 14.0)
			var qz := clampf(cz + gill_dir.y * uq + cos(float(qi) * 1.7) * 4.5, bx.y + 14.0, bx.w - 14.0)
			var qy := float(sampler.call("terrain_h", qx, qz))
			# Black baked carbonate heat crust round throat
			var hcrust := MeshInstance3D.new()
			hcrust.mesh = _build_conformed_disc_mesh(sampler, qx, qz, 1.65, 0.04, _mats["heat_crust_black"])
			hcrust.position = Vector3(qx, qy, qz)
			_root.add_child(hcrust)
			# 3-tongue 1 m blue H2/CH4 flame (`invisible/faint at noon, vivid blue at dusk/night`)
			var fl_root := _build_blue_candle_flame(candle_mat)
			fl_root.position = Vector3(qx, qy + 0.04, qz)
			_root.add_child(fl_root)
			_gill_candle_nodes.append(fl_root)
			stats["candles_lit"] = int(stats["candles_lit"]) + 1
			if hazard_world != null and hazard_world.hazards != null and qi % 3 == 0:
				hazard_world.hazards.add(KHazard.record("qadal_blue_candle_%d" % qi, Vector3(qx, qy, qz), {
					"kind": "heat", "danger": 0.78, "dose": 3.5, "shape": {"type": "cyl", "r": 1.8, "h": 1.8}, "look": false,
				}))
				stats["hazards_added"] = int(stats["hazards_added"]) + 1

		# History Monks' 2-Cell Habitable Fallen-Pipe Hermitage (count notches cut into bore + Longsong road bench)
		var mx_h := clampf(cx - 18.0, bx.x + 22.0, bx.z - 22.0)
		var mz_h := clampf(cz + 16.0, bx.y + 22.0, bx.w - 22.0)
		var my_h := float(sampler.call("terrain_h", mx_h, mz_h))
		for cell_i: int in 2:
			var cell_n := _build_monk_pipe_cell(cell_i)
			cell_n.position = Vector3(mx_h + float(cell_i) * 5.2, my_h - 0.12, mz_h + float(cell_i) * 1.4)
			cell_n.rotation.y = 0.35 + float(cell_i) * 0.25
			_root.add_child(cell_n)
			stats["monk_pipe_cells"] = int(stats["monk_pipe_cells"]) + 1

		# Geomancers' Capped-Throat Gas-House (`gills_pipe_corer_gashouse_rig.glb`) + Bloomery Iron & Lung-Salt Cargo
		var gh_pos := Vector3(mx_h + 11.5, float(sampler.call("terrain_h", mx_h + 11.5, mz_h - 4.0)), mz_h - 4.0)
		var gh_rig := _spawn_glb(_root, "res://data/catch_bowl/gills_pipe_corer_gashouse_rig.glb", gh_pos, -0.4)
		if gh_rig != null:
			var pbell := gh_rig.find_child("Pivot_PressureBell", true, false) as Node3D
			if pbell != null:
				_gill_pressure_bells.append(pbell)
		for g_item: Array in [
			["res://data/props/trade/valapo_charcoal_iron_bloom_cradle.glb", Vector3(2.8, 0.0, 1.2)],
			["res://data/props/trade/iron_bloom_tally_bundle.glb", Vector3(3.6, 0.0, 1.4)],
			["res://data/props/trade/charcoal_bundle.glb", Vector3(2.2, 0.0, 1.9)],
			["res://data/characters/pieces/props/car_lung_salt_chunk.glb", Vector3(-1.8, 0.0, 2.2)],
			["res://data/characters/pieces/props/hist_gills_brucite_corer.glb", Vector3(-2.5, 0.0, 1.8)],
		]:
			var off_g: Vector3 = g_item[1]
			var igy := float(sampler.call("terrain_h", gh_pos.x + off_g.x, gh_pos.z + off_g.z))
			if _spawn_glb(_root, str(g_item[0]), Vector3(gh_pos.x + off_g.x, igy, gh_pos.z + off_g.z), 0.3) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1

	#    C) `alph_head` & `xanadu_gills`: Sacred River Alph's 90 m Chasm Fountain (`Alph-bi Bhlo`) forced on the Out-Breath!
	if is_alph:
		var fx := clampf(-404.24, bx.x + 18.0, bx.z - 18.0)
		var fz := clampf(-58.28, bx.y + 18.0, bx.w - 18.0)
		var fy := float(sampler.call("terrain_h", fx, fz))
		_alph_fountain_root = _build_alph_forced_fountain()
		_alph_fountain_root.position = Vector3(fx, fy - 0.5, fz)
		_root.add_child(_alph_fountain_root)
		stats["alph_fountain"] = 1

	# 7. Native 6-Limbed Gills Hexapods (`breathrider`, `throatmaw`, `beadrunner`)
	if not is_ladder:
		var hex_kinds: Array[String] = ["breathrider", "beadrunner", "throatmaw"]
		for hi: int in 9:
			var h_kind: String = hex_kinds[hi % 3]
			var hx_p := clampf(cx + cos(float(hi) * 2.1) * 18.0, bx.x + 16.0, bx.z - 16.0)
			var hz_p := clampf(cz + sin(float(hi) * 2.1) * 18.0, bx.y + 16.0, bx.w - 16.0)
			var hy_p := float(sampler.call("terrain_h", hx_p, hz_p))
			var hex_n := _build_gills_hexapod(h_kind)
			hex_n.position = Vector3(hx_p, hy_p + (2.5 if h_kind == "breathrider" else 0.05), hz_p)
			hex_n.rotation.y = float(hi) * 1.1
			_root.add_child(hex_n)
			_gill_hexapods.append({
				"node": hex_n,
				"kind": h_kind,
				"base": Vector3(hx_p, hy_p, hz_p),
				"phase": float(hi) * 1.37,
			})
			stats["fauna_spawned"] = int(stats["fauna_spawned"]) + 1

	# 8. Gills `KHazard` Wiring (`GILLS.suck` in-breath throat suction, out-breath `gas`, trench `fall`, high `thin-air` & `cold`)
	if hazard_world != null and hazard_world.hazards != null:
		for si_h: int in 3:
			var uh := (float(si_h) - 1.0) * 32.0
			var sx_h := clampf(cx + gill_dir.x * uh, bx.x + 14.0, bx.z - 14.0)
			var sz_h := clampf(cz + gill_dir.y * uh, bx.y + 14.0, bx.w - 14.0)
			var sy_h := float(sampler.call("terrain_h", sx_h, sz_h))
			# In-breath suction (`GILLS.suck` state function in `breath.gd`)
			hazard_world.hazards.add(KHazard.record("gill_throat_suck_%d" % si_h, Vector3(sx_h, sy_h, sz_h), {
				"kind": "grab", "danger": 0.82, "stateFn": "GILLS.suck",
				"shape": {"type": "cyl", "r": 5.5, "h": 3.5},
				"move": {"speed": 0.45, "pull": 3.8},
				"look": false,
			}))
			# Reduced gas plume on gill throat
			hazard_world.hazards.add(KHazard.record("gill_exhale_gas_%d" % si_h, Vector3(sx_h, sy_h + 1.0, sz_h), {
				"kind": "gas", "danger": 0.65, "dose": 0.55,
				"shape": {"type": "cyl", "r": 6.5, "h": 5.0},
				"look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 2

		hazard_world.hazards.add(KHazard.record("gill_trench_fall", Vector3(cx, float(sampler.call("terrain_h", cx, cz)), cz), {
			"kind": "fall", "danger": 0.85, "shape": {"type": "box", "w": 12.0, "d": 70.0, "h": 4.0}, "look": false,
		}))
		stats["hazards_added"] = int(stats["hazards_added"]) + 1
		if is_ladder:
			# High-ladder thin air (`0.54 - 0.65 atm`) & freezing wind
			hazard_world.hazards.fields["pressure"] = func(_p: Vector3, _t: float) -> float: return 0.56
			hazard_world.hazards.fields["temperature"] = func(_p: Vector3, _t: float) -> float: return -22.0


func _build_breath_fringe_crown(rad: float) -> Node3D:
	var root := Node3D.new()
	root.name = "GillBreathFringe"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_strands := 10
	for i: int in n_strands:
		var a := float(i) / float(n_strands) * TAU
		var p0 := Vector3(cos(a) * rad * 0.82, 0.0, sin(a) * rad * 0.82)
		var lat := Vector3(-sin(a), 0.0, cos(a)) * 0.18
		var tip := Vector3(cos(a) * rad * 1.08, 0.96, sin(a) * rad * 1.08)
		var u0 := 0.02 + float(i % 3) * 0.33
		var u1 := u0 + 0.28
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p0 - lat)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p0 + lat)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, 0.02)); st.add_vertex(tip + lat * 0.6)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p0 - lat)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, 0.02)); st.add_vertex(tip + lat * 0.6)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, 0.02)); st.add_vertex(tip - lat * 0.6)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mats["breath_fringe"]
	root.add_child(mi)
	return root


func _build_steam_column_node(h: float) -> Node3D:
	var n := Node3D.new()
	n.name = "GillBreathSteamColumn"
	var gp := GPUParticles3D.new()
	gp.amount = 28
	gp.lifetime = 5.5
	gp.preprocess = 3.5
	gp.visibility_aabb = AABB(Vector3(-18.0, -2.0, -18.0), Vector3(36.0, h + 24.0, 36.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(2.2, 0.8, 2.2)
	pm.direction = Vector3(0.32, 0.89, 0.32).normalized()
	pm.spread = 22.0
	pm.gravity = Vector3(0.16, 0.08, 0.16)
	pm.initial_velocity_min = maxf(1.2, h * 0.14)
	pm.initial_velocity_max = maxf(2.4, h * 0.24)
	pm.scale_min = 4.2
	pm.scale_max = 10.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(0.92, 0.94, 0.97, 0.0),
		Color(0.92, 0.94, 0.97, 0.20),
		Color(0.90, 0.93, 0.96, 0.12),
		Color(0.88, 0.91, 0.95, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE
	qm.material = _mats["steam_veil"]
	gp.draw_pass_1 = qm
	n.add_child(gp)
	return n


func _build_blue_candle_flame(cmat: StandardMaterial3D) -> Node3D:
	var n := Node3D.new()
	n.name = "QadalBlueCandle"
	cmat.albedo_color = Color(0.12, 0.42, 0.96, 0.46)
	for ti: int in 3:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var is_outer := (ti == 0)
		cm.top_radius = 0.015 if not is_outer else 0.04
		cm.bottom_radius = (0.20 if is_outer else (0.11 - float(ti) * 0.02))
		cm.height = (1.10 if is_outer else (0.76 - float(ti) * 0.14))
		cm.radial_segments = 10
		cm.cap_bottom = false
		cm.material = cmat
		mi.mesh = cm
		mi.position = Vector3(cos(float(ti) * 2.1) * (0.0 if is_outer else 0.04), cm.height * 0.5, sin(float(ti) * 2.1) * (0.0 if is_outer else 0.04))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n


func _build_monk_pipe_cell(idx: int) -> Node3D:
	# History Monks' habitable cell built inside a huge fallen white brucite breath pipe (`catch/gills-candles`)
	var n := Node3D.new()
	n.name = "HistoryMonkPipeCell_%d" % idx
	var shell := MeshInstance3D.new()
	shell.mesh = _build_fallen_pipe_mesh(1.85, 4.8, _mats["pipe_white"])
	n.add_child(shell)
	# Masonry end-wall bulkhead with arched doorway + carved KScript breath-count plaque
	for side_x: float in [-0.92, 0.92]:
		var jamb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.75, 2.15, 0.36)
		bm.material = _mats["crust_white"]
		jamb.mesh = bm
		jamb.position = Vector3(side_x, 1.08, 0.15)
		n.add_child(jamb)
	var lintel := MeshInstance3D.new()
	var lbm := BoxMesh.new()
	lbm.size = Vector3(2.55, 0.62, 0.38)
	lbm.material = _mats["crust_white"]
	lintel.mesh = lbm
	lintel.position = Vector3(0.0, 2.42, 0.15)
	n.add_child(lintel)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.85, 0.32)
	qm.material = KScript.vothic_plaque_mat("bhlo suq tally", "marble")
	var plq := MeshInstance3D.new()
	plq.name = "MonkBreathCountPlaque"
	plq.mesh = qm
	plq.position = Vector3(0.0, 2.42, 0.36)
	n.add_child(plq)
	return n


func _build_alph_forced_fountain() -> Node3D:
	# 90 m Sacred River Alph subglacial breath-forced fountain (`Alph-bi Bhlo`)
	var root := Node3D.new()
	root.name = "AlphBreathForcedFountain"
	var water_mat := StandardMaterial3D.new()
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	water_mat.albedo_color = Color(0.84, 0.93, 0.98, 0.72)
	water_mat.roughness = 0.22
	for tier: int in 3:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var h_t := 90.0 * (1.0 - float(tier) * 0.22)
		cm.bottom_radius = 2.1 + float(tier) * 0.9
		cm.top_radius = 7.5 + float(tier) * 3.8
		cm.height = h_t
		cm.radial_segments = 14
		cm.cap_top = false; cm.cap_bottom = false
		cm.material = water_mat if tier < 2 else _mats["steam_veil"]
		mi.mesh = cm
		mi.position.y = h_t * 0.5
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root


func _build_gills_hexapod(kind: String) -> Node3D:
	# Native 6-limbed Gills hexapod (`breathrider`, `throatmaw`, `beadrunner`) with skull-proud glossy 3D gaze eyes
	var n := Node3D.new()
	n.name = ("GillsHexapod_" + kind).validate_node_name()
	var body_len := 1.35 if kind == "breathrider" else (1.55 if kind == "throatmaw" else 0.78)
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = body_len * 0.22
	cap.height = body_len
	cap.material = _mats["chitin_hex"]
	body.mesh = cap
	body.rotation.x = PI * 0.5
	body.position.y = body_len * 0.28
	n.add_child(body)

	# 6 jointed hexapod limbs
	for li: int in 6:
		var sx := -1.0 if li % 2 == 0 else 1.0
		var z_off := (float(li / 2) - 1.0) * (body_len * 0.28)
		var leg := MeshInstance3D.new()
		var lcm := CylinderMesh.new()
		lcm.top_radius = 0.03; lcm.bottom_radius = 0.02; lcm.height = body_len * 0.42
		lcm.material = _mats["chitin_hex"]
		leg.mesh = lcm
		leg.position = Vector3(sx * body_len * 0.22, body_len * 0.16, z_off)
		leg.rotation.z = -sx * 0.55
		n.add_child(leg)

	# Patagial gliding foils on `breathrider`
	if kind == "breathrider":
		for ws: float in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			var wbm := BoxMesh.new()
			wbm.size = Vector3(1.15, 0.025, 0.62)
			wbm.material = _mats["bellows_membrane"]
			wing.mesh = wbm
			wing.position = Vector3(ws * 0.65, body_len * 0.30, 0.0)
			wing.rotation.z = ws * 0.12
			n.add_child(wing)

	# Mandatory 3D skull-proud glossy gaze eyes (`roughness = 0.03`)
	for es: float in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var esm := SphereMesh.new()
		esm.radius = body_len * 0.055; esm.height = body_len * 0.11
		esm.material = _mats["glossy_eye"]
		eye.mesh = esm
		eye.position = Vector3(es * body_len * 0.13, body_len * 0.33, body_len * 0.44)
		n.add_child(eye)
	return n


# ==============================================================================
# 6. LIVE FRAME CLOCK: DAY/NIGHT, ECLIPSE, WIND/SUN SAIL, GEYSER FLINCH & BREATH
# ==============================================================================

func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_family == "":
		return
	var dt := clampf(delta, 0.0, 0.1)
	_clock += dt
	_sync_live_cycles(dt)


func sync_now() -> void:
	_sync_live_cycles(0.0)


func _sync_live_cycles(_dt: float) -> void:
	var hr := 15.0
	var day_f := 0.0
	var eclipse_k := 0.0
	var sun_dir := Vector3(0.45, 0.78, 0.43)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			var sky_o := sky_v as Object
			if sky_o.get("hour") != null:
				hr = float(sky_o.get("hour"))
			if sky_o.get("day") != null:
				day_f = float(sky_o.get("day"))
			var st_v: Variant = sky_o.get("state")
			if st_v is Dictionary:
				var sd: Dictionary = st_v
				eclipse_k = float(sd.get("eclipse", 0.0))
				if sd.get("sunDir") is Vector3:
					sun_dir = sd["sunDir"] as Vector3
		if host_p.has_meta("bt_force_eclipse"):
			eclipse_k = maxf(eclipse_k, float(host_p.get_meta("bt_force_eclipse")))
	if force_eclipse >= 0.0:
		eclipse_k = force_eclipse

	var night_k := maxf(smoothstep(17.5, 19.6, hr), 1.0 - smoothstep(5.0, 7.1, hr))

	# 1. HEARTHS: open flat to cold zenith at night AND during midday Giant solar eclipse!
	current_work_k = clampf(maxf(night_k, eclipse_k * 0.96), 0.0, 1.0)
	for hm: ShaderMaterial in _hearth_fan_mats:
		if hm != null:
			hm.set_shader_parameter("work_k", current_work_k)
			hm.set_shader_parameter("sun_dir", sun_dir)

	# Sync God's Hearth `_radiator_mat` if `gh_station_pass` is active
	if host_p != null:
		var ghp: Variant = host_p.get("gh_station_pass")
		if ghp is Object and (ghp as Object).get("_radiator_mat") is ShaderMaterial:
			var grm := (ghp as Object).get("_radiator_mat") as ShaderMaterial
			grm.set_shader_parameter("work_k", current_work_k)

	# `shade` cap: tilts toward sun at noon (`work_k == 0`) to shade Hearth foot, folds down at dusk/night
	for sh_n: Node3D in _shade_cap_nodes:
		if is_instance_valid(sh_n):
			var hng := sh_n.get_node_or_null("CapHinge") as Node3D
			if hng != null:
				hng.rotation.x = lerpf(0.32, 0.0, current_work_k)
				hng.scale = Vector3(lerpf(1.0, 0.52, current_work_k), 1.0, lerpf(1.0, 0.52, current_work_k))

	# 2. STILLS: stand across sea wind & turn edge-on to daytime sun; flinch shut on geyser warning & eruption!
	var wind_az := atan2(0.42, 1.15) # across `atm_wind`
	var sun_az := atan2(sun_dir.z, sun_dir.x)
	var day_sun_w := 1.0 - night_k
	current_sail_yaw = lerpf(wind_az + PI * 0.5, sun_az, 0.55 * day_sun_w)

	# 24 s geyser eruption cycle (`warn` 17..20 s, `eruption` 20..23 s -> `flinch_k` 1.0, re-opening 23..24 s)
	var u_gey := fposmod(_clock, 24.0)
	var auto_flinch := smoothstep(16.5, 18.0, u_gey) * (1.0 - smoothstep(22.6, 23.8, u_gey))
	current_flinch_k = clampf(force_flinch if force_flinch >= 0.0 else auto_flinch, 0.0, 1.0)
	for sm: ShaderMaterial in _still_fan_mats:
		if sm != null:
			sm.set_shader_parameter("sail_yaw", current_sail_yaw)
			sm.set_shader_parameter("flinch_k", current_flinch_k)

	# 3. GILLS: sync `BreathStates.gills_days` & drive all 10 breath-coupled systems!
	BreathStates.gills_days = day_f + hr / 24.0
	var b_raw := BreathStates.gills_breath(BreathStates.gills_days)
	current_breath_k = clampf(force_breath if force_breath >= 0.0 else b_raw, 0.0, 1.0)
	var in_breath_k := 1.0 - current_breath_k

	# Collars: matte-dark charged (`in_breath_k == 1`) <-> wet-bright discharged (`current_breath_k == 1`)
	var is_red_g := _active_subkind in ["red_gill", "red_ladder"]
	for cm_g: StandardMaterial3D in _gill_collar_mats:
		if cm_g != null:
			var dark_c := Color(0.18, 0.10, 0.09) if is_red_g else Color(0.58, 0.57, 0.54)
			var wet_c := Color(0.64, 0.28, 0.18) if is_red_g else Color(0.96, 0.95, 0.91)
			cm_g.albedo_color = dark_c.lerp(wet_c, current_breath_k)
			cm_g.roughness = lerpf(0.88, 0.24, current_breath_k)

	# In-breath-only `lamp` (`glamp`): faint blue ONLY on in-breath, 0.0 on out-breath!
	var lamp_e := 0.88 * in_breath_k
	for lm_g: StandardMaterial3D in _gill_lamp_mats:
		if lm_g != null:
			lm_g.emission_energy_multiplier = lamp_e
	for ll_g: OmniLight3D in _gill_lamp_lights:
		if is_instance_valid(ll_g):
			ll_g.light_energy = 1.15 * in_breath_k

	# Bellows pads: bulge upward on out-breath (`+1`), sink concavely on in-breath (`-0.65`)
	var bel_y := lerpf(-0.62, 1.18, current_breath_k)
	for bn: Node3D in _gill_bellows_nodes:
		if is_instance_valid(bn):
			bn.scale = Vector3(1.0, bel_y, 1.0)

	# Breath fringes: stream upward/outward (`+1.15`) on out-breath, sucked flat down into throat (`-0.55`) on in-breath
	var fr_y := lerpf(-0.55, 1.15, current_breath_k)
	for fn: Node3D in _gill_fringe_nodes:
		if is_instance_valid(fn):
			fn.scale = Vector3(lerpf(0.72, 1.12, current_breath_k), fr_y, lerpf(0.72, 1.12, current_breath_k))

	# Tide `rollbead` spheres: roll 1.65 m outward from gill lip on out-breath, roll back on in-breath!
	if _gill_rollbead_mm != null and is_instance_valid(_gill_rollbead_mm) and _gill_rollbead_mm.multimesh != null:
		var mm := _gill_rollbead_mm.multimesh
		var shift_m := current_breath_k * 1.65
		for bi_r: int in mini(mm.instance_count, _gill_rollbead_bases.size()):
			var b0 := _gill_rollbead_bases[bi_r]
			var d_out := _gill_rollbead_dirs[bi_r]
			var p_new := b0.origin + d_out * shift_m
			if _active_sampler != null:
				p_new.y = float(_active_sampler.call("terrain_h", p_new.x, p_new.z)) + 0.10
			mm.set_instance_transform(bi_r, Transform3D(b0.basis, p_new))

	# Steam walls & frost jets: billow high on out-breath, drop to near-zero on in-breath
	for stn: Node3D in _gill_steam_nodes:
		if is_instance_valid(stn):
			stn.visible = current_breath_k > 0.04
			stn.scale = Vector3(lerpf(0.45, 1.18, current_breath_k), lerpf(0.15, 1.25, current_breath_k), lerpf(0.45, 1.18, current_breath_k))

	# Geomancers' `Pivot_PressureBell`
	for pb: Node3D in _gill_pressure_bells:
		if is_instance_valid(pb):
			pb.position.y = current_breath_k * 0.42

	# Sacred River Alph's 90 m Chasm Fountain (`Alph-bi Bhlo` — bursts out on the out-breath!)
	if _alph_fountain_root != null and is_instance_valid(_alph_fountain_root):
		_alph_fountain_root.visible = current_breath_k > 0.03
		_alph_fountain_root.scale = Vector3(
			lerpf(0.35, 1.08, current_breath_k),
			maxf(0.05, current_breath_k),
			lerpf(0.35, 1.08, current_breath_k)
		)

	# Dry-gill `Qadal` blue H2/CH4 flames: invisible/faint at noon (`alpha ~ 0.10`), plain vivid blue at dusk/night (`alpha ~ 0.90`)!
	var flame_vis := lerpf(0.11, 0.92, clampf(night_k + 0.35 * smoothstep(15.5, 18.0, hr), 0.0, 1.0))
	for cm_f: StandardMaterial3D in _gill_candle_mats:
		if cm_f != null:
			cm_f.albedo_color = Color(0.22, 0.58, 1.0, flame_vis)
	for fln: Node3D in _gill_candle_nodes:
		if is_instance_valid(fln):
			var flk := 0.88 + 0.16 * sin(_clock * 9.5 + fln.position.x)
			fln.scale = Vector3(1.0, flk, 1.0)

	# Gills hexapods: `breathrider` lifts aloft on out-breath thermal column; `beadrunner` leans against in-breath draught
	for hd: Dictionary in _gill_hexapods:
		var hn := hd.get("node") as Node3D
		if not is_instance_valid(hn):
			continue
		var hk := str(hd.get("kind", ""))
		var bpos: Vector3 = hd["base"]
		var ph := float(hd["phase"])
		if hk == "breathrider":
			var soar_h := lerpf(0.25, 11.5, current_breath_k)
			var orbit_r := lerpf(1.2, 8.5, current_breath_k)
			hn.position = bpos + Vector3(cos(_clock * 0.65 + ph) * orbit_r, soar_h, sin(_clock * 0.65 + ph) * orbit_r)
			hn.rotation.y = -(_clock * 0.65 + ph)
		elif hk == "beadrunner":
			var drift := sin(_clock * 1.4 + ph) * (2.5 if current_breath_k > 0.5 else 0.6)
			var nx := bpos.x + cos(ph) * drift
			var nz := bpos.z + sin(ph) * drift
			var ny := float(_active_sampler.call("terrain_h", nx, nz)) if _active_sampler != null else bpos.y
			hn.position = Vector3(nx, ny + 0.04, nz)

	# 4. SIPHONS: Soil-gas CO2 `bellowsroot` pneumatic pumping, cold-air / night / eclipse chimney-lip steam condensation,
	#    convective `condensateveil` curtain sway, and Lake Ostrukh `polynyabladder` geothermal shore bobbing!
	current_siphon_pulse_k = 0.5 + 0.5 * sin(_clock * 1.35 + current_breath_k * 2.2)
	var cold_condense_k := clampf(0.45 + 0.55 * maxf(night_k, eclipse_k) + 0.22 * current_breath_k, 0.35, 1.45)
	for sb_n: Node3D in _siphon_bellows_nodes:
		if is_instance_valid(sb_n):
			var ph_b := fposmod(sb_n.position.x * 0.19 + sb_n.position.z * 0.27, TAU)
			var pump := 0.5 + 0.5 * sin(_clock * 1.55 + ph_b)
			sb_n.scale = Vector3(lerpf(1.10, 0.88, pump), lerpf(0.76, 1.24, pump), lerpf(1.10, 0.88, pump))
	for ss_n: Node3D in _siphon_steam_nodes:
		if is_instance_valid(ss_n):
			var ph_s := fposmod(ss_n.position.x * 0.13 + ss_n.position.z * 0.17, TAU)
			var puff := 0.88 + 0.16 * sin(_clock * 1.85 + ph_s)
			ss_n.scale = Vector3(lerpf(0.82, 1.22, cold_condense_k * 0.7), cold_condense_k * puff, lerpf(0.82, 1.22, cold_condense_k * 0.7))
	for sv_n: Node3D in _siphon_veil_nodes:
		if is_instance_valid(sv_n):
			var ph_v := fposmod(sv_n.position.x * 0.21 + sv_n.position.z * 0.15, TAU)
			sv_n.rotation.z = 0.09 * sin(_clock * 1.10 + ph_v)
			sv_n.rotation.x = 0.06 * cos(_clock * 0.85 + ph_v)
	for pb_n: Node3D in _siphon_bladder_nodes:
		if is_instance_valid(pb_n):
			var ph_p := fposmod(pb_n.position.x * 0.29 + pb_n.position.z * 0.23, TAU)
			var bob := 0.94 + 0.10 * sin(_clock * 1.65 + ph_p)
			pb_n.scale = Vector3(bob, 1.94 - bob, bob)


# ==============================================================================
# 6B. THE SIPHON LINEAGE (ANCESTRAL THRONE SIPHON & SIPHON PITS / SLABFIELDS XENO GUILDS)
# ==============================================================================

func _build_ancestral_throne_siphon_mesh(stage_idx: int) -> ArrayMesh:
	## Canonical `biomes/throne` #13 Siphon Tree (`throne.siphon`, 5 stages, 2.5 m -> 25 m):
	## Rooted in hot lava-tube skylights on warm `1.26-1.80 atm` flanks (NO cold-maar machine-wax fleece!).
	## Ribbed grey-sage hollow chimney trunk flaring at foot & upper funnel lip, crowned by mist-fed emerald siphon fronds.
	var smult: float = float(STAGE_MULTS[stage_idx])
	var H := 21.5 * smult
	var rb := 1.28 * sqrt(smult)
	var am := ArrayMesh.new()

	var st_p := SurfaceTool.new()
	st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 8
	var segs := 12
	for ri: int in (rings - 1):
		var t0 := float(ri) / float(rings - 1)
		var t1 := float(ri + 1) / float(rings - 1)
		var r0 := rb * (1.0 + 0.72 * exp(-t0 * 5.0) - 0.24 * sin(t0 * PI * 0.75) + 0.56 * smoothstep(0.74, 1.0, t0))
		var r1 := rb * (1.0 + 0.72 * exp(-t1 * 5.0) - 0.24 * sin(t1 * PI * 0.75) + 0.56 * smoothstep(0.74, 1.0, t1))
		for si: int in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var fl0 := 1.0 + 0.11 * cos(a0 * 7.0)
			var fl1 := 1.0 + 0.11 * cos(a1 * 7.0)
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			var v00 := d0 * (r0 * fl0) + Vector3(0.0, t0 * H - 0.25, 0.0)
			var v10 := d1 * (r0 * fl1) + Vector3(0.0, t0 * H - 0.25, 0.0)
			var v01 := d0 * (r1 * fl0) + Vector3(0.0, t1 * H - 0.25, 0.0)
			var v11 := d1 * (r1 * fl1) + Vector3(0.0, t1 * H - 0.25, 0.0)
			for tri: Array in [[v00, v10, v11, d0, d1, d1], [v00, v11, v01, d0, d1, d0]]:
				for kv: int in 3:
					st_p.set_normal(tri[3 + kv] as Vector3)
					st_p.set_uv(Vector2(float(si) / float(segs), (tri[kv] as Vector3).y * 0.25))
					st_p.add_vertex(tri[kv] as Vector3)
	# Hollow darkened funnel throat inside upper lip
	var lip_y := H - 0.25
	var lip_r := rb * 1.54
	for si2: int in segs:
		var a0 := float(si2) / float(segs) * TAU
		var a1 := float(si2 + 1) / float(segs) * TAU
		var p_o0 := Vector3(cos(a0) * lip_r, lip_y, sin(a0) * lip_r)
		var p_o1 := Vector3(cos(a1) * lip_r, lip_y, sin(a1) * lip_r)
		var p_i0 := Vector3(cos(a0) * (rb * 0.42), lip_y - rb * 1.25, sin(a0) * (rb * 0.42))
		var p_i1 := Vector3(cos(a1) * (rb * 0.42), lip_y - rb * 1.25, sin(a1) * (rb * 0.42))
		var n_in := -Vector3(cos((a0 + a1) * 0.5), -0.45, sin((a0 + a1) * 0.5)).normalized()
		for tri2: Array in [[p_o0, p_i0, p_o1], [p_o1, p_i0, p_i1]]:
			for vp: Variant in tri2:
				st_p.set_normal(n_in); st_p.set_uv(Vector2(0.5, 0.5)); st_p.add_vertex(vp as Vector3)
	var mp := st_p.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mp.surface_get_arrays(0))
	am.surface_set_material(am.get_surface_count() - 1, _mats["siphon_flesh"])

	# Mist-fed emerald siphon frond whorl ringing the flared funnel lip
	if stage_idx >= 1:
		var st_f := SurfaceTool.new()
		st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_fr := 6 + stage_idx * 2
		var fr_l := (1.4 + 0.55 * float(stage_idx)) * sqrt(smult)
		var fr_w := fr_l * 0.48
		for fi: int in n_fr:
			var fa := float(fi) / float(n_fr) * TAU
			var fwd := Vector3(cos(fa), 0.36, sin(fa)).normalized()
			var side := Vector3(-sin(fa), 0.0, cos(fa)) * (fr_w * 0.5)
			var org := Vector3(cos(fa) * lip_r * 0.88, lip_y - 0.12, sin(fa) * lip_r * 0.88)
			var tip := org + fwd * fr_l - Vector3(0.0, fr_l * 0.22, 0.0)
			var q0 := org - side; var q1 := org + side
			var q2 := tip + side * 0.85; var q3 := tip - side * 0.85
			for tri_f: Array in [
				[q0, q1, q2, Vector2(0.345, 0.671), Vector2(0.648, 0.671), Vector2(0.648, 0.329)],
				[q0, q2, q3, Vector2(0.345, 0.671), Vector2(0.648, 0.329), Vector2(0.345, 0.329)],
			]:
				for kv_f: int in 3:
					st_f.set_normal(Vector3.UP)
					st_f.set_uv(tri_f[3 + kv_f] as Vector2)
					st_f.add_vertex(tri_f[kv_f] as Vector3)
		var mf := st_f.commit()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mf.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, _mats["throne_siphon_frond"])
	return am


func _build_siphon_waxpot_mesh() -> ArrayMesh:
	## `waxpot` (*Ceramphora guttata*): fluted amber machine-wax condensate cistern urn + funnel rim + condensed water!
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prof := [[0.20, -0.06], [0.34, 0.20], [0.25, 0.44], [0.40, 0.62], [0.26, 0.52]]
	var segs := 12
	for ri: int in (prof.size() - 1):
		var r0 := float(prof[ri][0]); var y0 := float(prof[ri][1])
		var r1 := float(prof[ri + 1][0]); var y1 := float(prof[ri + 1][1])
		for si: int in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var fl0 := 1.0 + 0.10 * cos(a0 * 10.0)
			var fl1 := 1.0 + 0.10 * cos(a1 * 10.0)
			var v00 := Vector3(cos(a0) * r0 * fl0, y0, sin(a0) * r0 * fl0)
			var v10 := Vector3(cos(a1) * r0 * fl1, y0, sin(a1) * r0 * fl1)
			var v01 := Vector3(cos(a0) * r1 * fl0, y1, sin(a0) * r1 * fl0)
			var v11 := Vector3(cos(a1) * r1 * fl1, y1, sin(a1) * r1 * fl1)
			var nrm := (v10 - v00).cross(v01 - v00).normalized()
			if ri == prof.size() - 2:
				nrm = -nrm
			for tri: Array in [[v00, v10, v11], [v00, v11, v01]]:
				for vp: Variant in tri:
					st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(vp as Vector3)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_wax_amber"])
	return am


func _build_siphon_ventcollar_mesh() -> ArrayMesh:
	## `acidventcollar` (*Thiocera crateris*): 45-68 C crusty yellow-ochre sulfur-wax collar + 4 chimneylet flues.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 14
	for si: int in segs:
		var a0 := float(si) / float(segs) * TAU
		var a1 := float(si + 1) / float(segs) * TAU
		var r0 := 0.85 * (1.0 + 0.24 * sin(a0 * 7.0))
		var r1 := 0.85 * (1.0 + 0.24 * sin(a1 * 7.0))
		var apex := Vector3(0.0, 0.16, 0.0)
		var p0 := Vector3(cos(a0) * r0, -0.05, sin(a0) * r0)
		var p1 := Vector3(cos(a1) * r1, -0.05, sin(a1) * r1)
		var nrm := (p1 - apex).cross(p0 - apex).normalized()
		st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(apex)
		st.set_normal(nrm); st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	for fi: int in 4:
		var fa := float(fi) * (TAU * 0.25) + 0.35
		var fc := Vector3(cos(fa) * 0.28, 0.05, sin(fa) * 0.28)
		var fh := 0.42 + 0.10 * float(fi % 2)
		for ci: int in 8:
			var b0 := float(ci) / 8.0 * TAU
			var b1 := float(ci + 1) / 8.0 * TAU
			var q00 := fc + Vector3(cos(b0) * 0.14, 0.0, sin(b0) * 0.14)
			var q10 := fc + Vector3(cos(b1) * 0.14, 0.0, sin(b1) * 0.14)
			var q01 := fc + Vector3(cos(b0) * 0.17, fh, sin(b0) * 0.17)
			var q11 := fc + Vector3(cos(b1) * 0.17, fh, sin(b1) * 0.17)
			var fn := Vector3(cos(b0), 0.1, sin(b0)).normalized()
			for tri2: Array in [[q00, q10, q11], [q00, q11, q01]]:
				for vp2: Variant in tri2:
					st.set_normal(fn); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(vp2 as Vector3)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_sulfur_wax"])
	return am


func _build_siphon_chimneyspore_mesh() -> ArrayMesh:
	## `chimneyspore` (*Ceratubea procera*): 3 tall hollow 0.9-1.7 m wax-sheathed spore candles + ribbed amber wax collar.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ti: int in 3:
		var ta := float(ti) * 2.09 + 0.2
		var tc := Vector3(cos(ta) * 0.18, -0.05, sin(ta) * 0.18)
		var th := 1.45 - 0.26 * float(ti)
		for ci: int in 8:
			var a0 := float(ci) / 8.0 * TAU
			var a1 := float(ci + 1) / 8.0 * TAU
			var v00 := tc + Vector3(cos(a0) * 0.09, 0.0, sin(a0) * 0.09)
			var v10 := tc + Vector3(cos(a1) * 0.09, 0.0, sin(a1) * 0.09)
			var v01 := tc + Vector3(cos(a0) * 0.065, th, sin(a0) * 0.065)
			var v11 := tc + Vector3(cos(a1) * 0.065, th, sin(a1) * 0.065)
			var nrm := Vector3(cos(a0), 0.0, sin(a0))
			for tri: Array in [[v00, v10, v11], [v00, v11, v01]]:
				for vp: Variant in tri:
					st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(vp as Vector3)
		_append_octa_bead(st, tc + Vector3(0.0, th * 0.72, 0.0), 0.14, 0.55)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_wax_candle"])
	return am


func _build_siphon_suturegall_mesh() -> ArrayMesh:
	## `suturegall`: cluster of fleshy wax-storing amber bulbs growing in damp columnar-basalt wall-foot fractures.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gi: int in 3:
		var gp := Vector3((float(gi) - 1.0) * 0.34, 0.22 + 0.08 * float(gi % 2), 0.06 * float(gi))
		_append_octa_bead(st, gp, 0.24 - 0.03 * float(gi), 1.35)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_wax_amber"])
	return am


func _build_siphon_felthummock_mesh() -> ArrayMesh:
	## `siphonfelt` (`spfelt` + `spfelthum`): spongy olive-ochre hollow-thread turf mat & dome hummock (`10-60 C`).
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var apex := Vector3(0.0, 0.28, 0.0)
	var segs := 12
	for si: int in segs:
		var a0 := float(si) / float(segs) * TAU
		var a1 := float(si + 1) / float(segs) * TAU
		var r0 := 1.15 * (1.0 + 0.22 * sin(a0 * 5.0))
		var r1 := 1.15 * (1.0 + 0.22 * sin(a1 * 5.0))
		var p0 := Vector3(cos(a0) * r0, -0.06, sin(a0) * r0)
		var p1 := Vector3(cos(a1) * r1, -0.06, sin(a1) * r1)
		var nrm := (p1 - apex).cross(p0 - apex).normalized()
		st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(apex)
		st.set_normal(nrm); st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_felt_turf"])
	return am


func _build_siphon_frostsiphon_mesh() -> ArrayMesh:
	## `frostsiphon` (*Siphonostoma nanum*): squat 0.25-0.48 m insulated wax-dome dwarf siphon hugging subzero scarp/arete cracks.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_octa_bead(st, Vector3(0.0, 0.18, 0.0), 0.34, 0.78)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_fleece"])
	var st_lip := SurfaceTool.new()
	st_lip.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_octa_bead(st_lip, Vector3(0.0, 0.38, 0.0), 0.13, 0.45)
	var ml := st_lip.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ml.surface_get_arrays(0))
	am.surface_set_material(1, _mats["siphon_wax_amber"])
	return am


func _build_siphon_rimwaxcrust_mesh() -> ArrayMesh:
	## `rimwaxcrust` (*Melanocera glacialis*): dark-rimmed amber-hearted solar-absorbing hydrocarbon rock crust.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var apex := Vector3(0.0, 0.09, 0.0)
	for si: int in 12:
		var a0 := float(si) / 12.0 * TAU
		var a1 := float(si + 1) / 12.0 * TAU
		var r0 := 0.72 * (1.0 + 0.28 * sin(a0 * 6.0))
		var r1 := 0.72 * (1.0 + 0.28 * sin(a1 * 6.0))
		var p0 := Vector3(cos(a0) * r0, -0.04, sin(a0) * r0)
		var p1 := Vector3(cos(a1) * r1, -0.04, sin(a1) * r1)
		var nrm := (p1 - apex).cross(p0 - apex).normalized()
		st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(apex)
		st.set_normal(nrm); st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_rim_crust"])
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_octa_bead(st_b, Vector3(0.0, 0.11, 0.0), 0.20, 0.50)
	var mb := st_b.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mb.surface_get_arrays(0))
	am.surface_set_material(1, _mats["siphon_wax_amber"])
	return am


func _build_siphon_polygonrib_mesh() -> ArrayMesh:
	## `polygonrib` (*Cordicera polygona*): 1.6 m spongy grey-amber insulating hydrocarbon cord segment + amber node pod.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for si: int in 8:
		var a0 := float(si) / 8.0 * TAU
		var a1 := float(si + 1) / 8.0 * TAU
		var y0 := sin(a0) * 0.11 + 0.05; var z0 := cos(a0) * 0.14
		var y1 := sin(a1) * 0.11 + 0.05; var z1 := cos(a1) * 0.14
		var v00 := Vector3(-0.82, y0, z0); var v10 := Vector3(-0.82, y1, z1)
		var v01 := Vector3(0.82, y0, z0); var v11 := Vector3(0.82, y1, z1)
		var nrm := Vector3(0.0, sin(a0), cos(a0)).normalized()
		for tri: Array in [[v00, v01, v11], [v00, v11, v10]]:
			for vp: Variant in tri:
				st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(vp as Vector3)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_poly_cord"])
	var st_n := SurfaceTool.new()
	st_n.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_octa_bead(st_n, Vector3(0.80, 0.14, 0.0), 0.18, 1.15)
	var mn := st_n.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mn.surface_get_arrays(0))
	am.surface_set_material(1, _mats["siphon_wax_amber"])
	return am


func _build_siphon_braidstraw_mesh(is_rimebush: bool) -> ArrayMesh:
	## `braidstraw` (*Siphonocallamus riparius*) / `rimefeatherbush` (*Pterocera rigida*):
	## Full-card tapered wax-sheathed culms / wire twigs (`UV` `0.02..0.98` -> zero flat tops!) + basal wax rootstock tubes.
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := 0.56 if is_rimebush else 1.08
	var w := 0.68 if is_rimebush else 0.76
	for plane_i: int in 2:
		var ang := float(plane_i) * PI * 0.5 + 0.25
		var ex := Vector3(cos(ang), 0.0, sin(ang)) * (w * 0.5)
		var q0 := -ex + Vector3(0.0, -0.05, 0.0)
		var q1 := ex + Vector3(0.0, -0.05, 0.0)
		var q2 := ex * 0.82 + Vector3(0.0, h, 0.0)
		var q3 := -ex * 0.82 + Vector3(0.0, h, 0.0)
		for tri: Array in [
			[q0, q1, q2, Vector2(0.02, 0.98), Vector2(0.98, 0.98), Vector2(0.98, 0.01)],
			[q0, q2, q3, Vector2(0.02, 0.98), Vector2(0.98, 0.01), Vector2(0.02, 0.01)],
		]:
			for kv: int in 3:
				st.set_normal(Vector3.UP)
				st.set_uv(tri[3 + kv] as Vector2)
				st.add_vertex(tri[kv] as Vector3)
	var m := st.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	am.surface_set_material(0, _mats["siphon_braid_straw"])
	return am


func _spawn_siphon_bellows_node(pos: Vector3, sc: float) -> Node3D:
	## Live-pulsing `bellowsroot` (*Pneumatorhiza follis*) pneumatic CO2 root-bladder + valve flue!
	var n := Node3D.new()
	n.name = "SiphonBellowsRoot"
	n.position = pos
	var sm := SphereMesh.new()
	sm.radius = 0.36 * sc; sm.height = 0.56 * sc; sm.radial_segments = 12; sm.rings = 6
	sm.material = _mats["siphon_poly_cord"]
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.position.y = 0.20 * sc
	n.add_child(mi)
	var vm := CylinderMesh.new()
	vm.top_radius = 0.09 * sc; vm.bottom_radius = 0.13 * sc; vm.height = 0.28 * sc; vm.radial_segments = 8
	vm.material = _mats["siphon_wax_amber"]
	var vmi := MeshInstance3D.new()
	vmi.mesh = vm
	vmi.position.y = 0.48 * sc
	n.add_child(vmi)
	_root.add_child(n)
	_siphon_bellows_nodes.append(n)
	return n


func _spawn_siphon_steam_puff(pos: Vector3, h_m: float, r_m: float) -> Node3D:
	var n := Node3D.new()
	n.name = "SiphonChimneySteam"
	n.position = pos
	var cm := CylinderMesh.new()
	cm.bottom_radius = r_m * 0.45; cm.top_radius = r_m * 1.35; cm.height = h_m; cm.radial_segments = 10
	cm.material = _mats["steam_veil"]
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position.y = h_m * 0.5
	n.add_child(mi)
	_root.add_child(n)
	_siphon_steam_nodes.append(n)
	return n


func _spawn_siphon_condensate_veil(pos: Vector3, yaw_rad: float, len_m: float) -> Node3D:
	## `condensateveil` (*Velicera pendula*): amber bracket holdfast + swaying beaded wax-thread curtain!
	var n := Node3D.new()
	n.name = "SiphonCondensateVeil"
	n.position = pos
	n.rotation.y = yaw_rad
	var bm := SphereMesh.new()
	bm.radius = 0.32; bm.height = 0.24; bm.radial_segments = 10; bm.rings = 4
	bm.material = _mats["siphon_wax_amber"]
	var holdfast := MeshInstance3D.new()
	holdfast.mesh = bm
	n.add_child(holdfast)
	var pivot := Node3D.new()
	pivot.position = Vector3(0.0, -0.05, 0.0)
	n.add_child(pivot)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.86, len_m)
	qm.material = _mats["siphon_veil_strand"]
	for pi: int in 2:
		var qmi := MeshInstance3D.new()
		qmi.mesh = qm
		qmi.position.y = -len_m * 0.5
		qmi.rotation.y = float(pi) * PI * 0.5
		pivot.add_child(qmi)
	_root.add_child(n)
	_siphon_veil_nodes.append(pivot)
	return n


func _spawn_siphon_polynya_bladder(pos: Vector3, sc: float) -> Node3D:
	## `polynyabladder` (*Vesicera ostrukhensis*): buoyant warm-amber wax-bladder cluster on steaming Lake Ostrukh leads!
	var n := Node3D.new()
	n.name = "SiphonPolynyaWaxBladder"
	n.position = pos
	for bi: int in 3:
		var sm := SphereMesh.new()
		var r := (0.24 - 0.04 * float(bi)) * sc
		sm.radius = r; sm.height = r * 2.35; sm.radial_segments = 10; sm.rings = 5
		sm.material = _mats["siphon_wax_amber"]
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		var ba := float(bi) * 2.1
		mi.position = Vector3(cos(ba) * 0.22 * sc, r * 0.9, sin(ba) * 0.22 * sc)
		n.add_child(mi)
	_root.add_child(n)
	_siphon_bladder_nodes.append(n)
	return n


func _build_siphon_station(
	biome_id: String,
	station_id: String,
	subkind: String,
	_world_root: Node3D,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var disc := _find_dry_disc_center(sampler)

	if subkind == "ancestral_throne":
		# Ancestral `biomes/throne` #13 Volcanic Siphon Tree (`throne.siphon`) rooted over warm lava-tube skylights!
		var stage_arr: Array = _protos["throne_siphon"]
		var per_st: Array = [[], [], [], [], []]
		for ti: int in 18:
			var ang := float(ti) * 2.39996 + 0.35
			var rad := 10.0 + 38.0 * sqrt(float(ti + 1) / 18.0)
			var sx := clampf(disc.x + cos(ang) * rad, bx.x + 18.0, bx.z - 18.0)
			var sz := clampf(disc.z + sin(ang) * rad, bx.y + 18.0, bx.w - 18.0)
			var sy := float(sampler.call("terrain_h", sx, sz))
			if sy <= float(sampler.call("water_h", sx, sz)) + 0.3:
				continue
			var st_i := ti % 5
			var sc := 0.88 + 0.24 * fposmod(float(ti) * 0.41, 1.0)
			(per_st[st_i] as Array).append(Transform3D(Basis(Vector3.UP, ang).scaled(Vector3.ONE * sc), Vector3(sx, sy - 0.08, sz)))
			stats["siphon_trees"] = int(stats["siphon_trees"]) + 1
			if st_i >= 2 and (ti % 2 == 0):
				var top_h := 21.5 * float(STAGE_MULTS[st_i]) * sc
				_spawn_siphon_steam_puff(Vector3(sx, sy + top_h - 0.3, sz), 3.4 * sqrt(sc), 1.15 * sc)
		for si_m: int in STAGES.size():
			var xfs_raw: Array = per_st[si_m]
			if not xfs_raw.is_empty():
				var typed: Array[Transform3D] = []
				for xv: Variant in xfs_raw:
					typed.append(xv as Transform3D)
				_add_multimesh("AncestralThroneSiphons_%s" % STAGES[si_m], stage_arr[si_m] as ArrayMesh, typed)
		if hazard_world != null:
			hazard_world.hazards.add(KHazard.record("throne_siphon_skylight_heat", disc, {
				"kind": "heat", "danger": 0.62, "dose": 0.50, "shape": {"type": "cyl", "r": 9.0, "h": 4.0}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1
		return

	if subkind in ["maar_floor", "breach_maar"]:
		# Temperature-zoned Siphon Maar Inversion Guild (`PLAN.md` §3-4 & `50-biome-siphon-species.js`):
		var center2 := Vector2(235.0, -215.0) if station_id == "pitfloor" else (Vector2(102.0, -68.0) if station_id == "gjar-siphon-hinge" else Vector2(45.0, -148.0))
		center2.x = clampf(center2.x, bx.x + 36.0, bx.z - 36.0)
		center2.y = clampf(center2.y, bx.y + 36.0, bx.w - 36.0)
		var cy0 := float(sampler.call("terrain_h", center2.x, center2.y))

		# 1. `acidventcollar` (*Thiocera crateris*, 45-68 C hottest fumarole aprons where siphonfelt thins out)
		var collar_xfs: Array[Transform3D] = []
		var n_col := 16 if subkind == "maar_floor" else 10
		for ci: int in n_col:
			var ac := float(ci) / float(n_col) * TAU
			var rc := 5.5 + 8.5 * fposmod(float(ci) * 0.618, 1.0)
			var vx := clampf(center2.x + cos(ac) * rc, bx.x + 14.0, bx.z - 14.0)
			var vz := clampf(center2.y + sin(ac) * rc, bx.y + 14.0, bx.w - 14.0)
			var vy := float(sampler.call("terrain_h", vx, vz))
			if vy <= float(sampler.call("water_h", vx, vz)) + 0.15:
				continue
			collar_xfs.append(Transform3D(Basis(Vector3.UP, ac), Vector3(vx, vy, vz)))
			if ci % 4 == 0:
				_spawn_siphon_steam_puff(Vector3(vx, vy + 0.45, vz), 2.8, 0.65)
		_add_multimesh("SiphonSulfurWaxVentCollars", _protos["siphon_ventcollar"] as ArrayMesh, collar_xfs)
		stats["siphon_ventcollars"] = collar_xfs.size()

		# 2. `waxpot` (*Ceramphora guttata*, 20-52 C drip-line condensate cistern rings) & live `woollysiphon` chimney steam!
		var waxpot_xfs: Array[Transform3D] = []
		var n_groves := 14 if subkind == "maar_floor" else 8
		for gi: int in n_groves:
			var ag := float(gi) * 2.39996
			var rg := 14.0 + (48.0 if subkind == "maar_floor" else 28.0) * sqrt(float(gi + 1) / float(n_groves))
			var gx := clampf(center2.x + cos(ag) * rg, bx.x + 18.0, bx.z - 18.0)
			var gz := clampf(center2.y + sin(ag) * rg, bx.y + 18.0, bx.w - 18.0)
			var gy := float(sampler.call("terrain_h", gx, gz))
			if gy <= float(sampler.call("water_h", gx, gz)) + 0.25:
				continue
			# Live chimney-lip exhalation puff above Woolly Siphon grove!
			if gi % 2 == 0:
				_spawn_siphon_steam_puff(Vector3(gx, gy + 16.5 + float(gi % 3) * 3.2, gz), 4.6, 1.45)
			stats["siphon_trees"] = int(stats["siphon_trees"]) + 1
			for wi: int in 3:
				var aw := ag + float(wi) * (TAU / 3.0)
				var wx := clampf(gx + cos(aw) * 2.6, bx.x + 14.0, bx.z - 14.0)
				var wz := clampf(gz + sin(aw) * 2.6, bx.y + 14.0, bx.w - 14.0)
				var wy := float(sampler.call("terrain_h", wx, wz))
				waxpot_xfs.append(Transform3D(Basis(Vector3.UP, aw), Vector3(wx, wy, wz)))
		_add_multimesh("SiphonDripLineWaxPots", _protos["siphon_waxpot"] as ArrayMesh, waxpot_xfs)
		stats["siphon_waxpots"] = waxpot_xfs.size()

		# 3. Live-pulsing `bellowsroot` (*Pneumatorhiza follis*, 18-45 C pneumatic CO2 root-bladders)
		var n_bel := 18 if subkind == "maar_floor" else 10
		for bi: int in n_bel:
			var ab := float(bi) * 2.39996 + 1.1
			var rb_d := 12.0 + 42.0 * sqrt(float(bi + 1) / float(n_bel))
			var bx_p := clampf(center2.x + cos(ab) * rb_d, bx.x + 16.0, bx.z - 16.0)
			var bz_p := clampf(center2.y + sin(ab) * rb_d, bx.y + 16.0, bx.w - 16.0)
			var by_p := float(sampler.call("terrain_h", bx_p, bz_p))
			if by_p > float(sampler.call("water_h", bx_p, bz_p)) + 0.2:
				_spawn_siphon_bellows_node(Vector3(bx_p, by_p, bz_p), 0.85 + 0.30 * float(bi % 3) * 0.5)
				stats["siphon_bellows"] = int(stats["siphon_bellows"]) + 1

		# 4. `chimneyspore` (*Ceratubea procera*, 0.9-1.8 m wax spore-candles) & `siphonfelt` spongy turf hummocks (`10-60 C`)
		var spore_xfs: Array[Transform3D] = []
		var felt_xfs: Array[Transform3D] = []
		var n_flr := 28 if subkind == "maar_floor" else 16
		for fi: int in n_flr:
			var af := float(fi) * 2.39996 + 0.5
			var rf := 10.0 + 56.0 * sqrt(float(fi + 1) / float(n_flr))
			var fx := clampf(center2.x + cos(af) * rf, bx.x + 14.0, bx.z - 14.0)
			var fz := clampf(center2.y + sin(af) * rf, bx.y + 14.0, bx.w - 14.0)
			var fy := float(sampler.call("terrain_h", fx, fz))
			if fy <= float(sampler.call("water_h", fx, fz)) + 0.2:
				continue
			felt_xfs.append(Transform3D(Basis(Vector3.UP, af), Vector3(fx, fy, fz)))
			if fi % 2 == 0:
				spore_xfs.append(Transform3D(Basis(Vector3.UP, af + 0.8), Vector3(fx + 0.9, float(sampler.call("terrain_h", fx + 0.9, fz)), fz)))
		_add_multimesh("SiphonFeltTurfHummocks", _protos["siphon_felthummock"] as ArrayMesh, felt_xfs)
		_add_multimesh("SiphonChimneySporeCandles", _protos["siphon_chimneyspore"] as ArrayMesh, spore_xfs)
		stats["siphon_spores"] = spore_xfs.size()

		# 5. Cliff-foot `suturegall` rows & swaying amber-beaded `condensateveil` curtains (`10-45 C` below inversion lid)
		var gall_xfs: Array[Transform3D] = []
		for wi_c: int in 14:
			var aw_c := float(wi_c) / 14.0 * TAU
			var wx_c := clampf(center2.x + cos(aw_c) * 68.0, bx.x + 14.0, bx.z - 14.0)
			var wz_c := clampf(center2.y + sin(aw_c) * 68.0, bx.y + 14.0, bx.w - 14.0)
			var wy_c := float(sampler.call("terrain_h", wx_c, wz_c))
			gall_xfs.append(Transform3D(Basis(Vector3.UP, aw_c), Vector3(wx_c, wy_c + 0.45, wz_c)))
			if wi_c % 2 == 0:
				_spawn_siphon_condensate_veil(Vector3(wx_c, wy_c + 2.4, wz_c), aw_c + PI, 1.85)
			stats["siphon_galls_veils"] = int(stats["siphon_galls_veils"]) + 1
		_add_multimesh("SiphonBasaltSutureGalls", _protos["siphon_suturegall"] as ArrayMesh, gall_xfs)

		# 6. Canonical Machine-Wax Ingots, Flensing Spade & Hazards (`PLAN.md` §4 & §6)
		for ig_i: int in 4:
			var px_ig := center2.x + 8.5 + float(ig_i) * 0.75
			var pz_ig := center2.y + 5.5
			var py_ig := float(sampler.call("terrain_h", px_ig, pz_ig))
			if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_machine_wax_ingot.glb", Vector3(px_ig, py_ig + 0.04, pz_ig), float(ig_i) * 0.5, 1.35) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1
		var sp_y := float(sampler.call("terrain_h", center2.x + 6.8, center2.y + 4.8))
		if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_flensing_spade.glb", Vector3(center2.x + 6.8, sp_y + 0.05, center2.y + 4.8), 0.4, 1.15) != null:
			stats["trade_props"] = int(stats["trade_props"]) + 1

		if hazard_world != null:
			hazard_world.hazards.add(KHazard.record("siphon_maar_geyser_heat", Vector3(center2.x, cy0, center2.y), {
				"kind": "heat", "danger": 0.84, "dose": 0.70, "shape": {"type": "cyl", "r": 12.0, "h": 4.0}, "look": false,
			}))
			hazard_world.hazards.add(KHazard.record("siphon_bellows_co2_pocket", Vector3(center2.x + 18.0, cy0, center2.y - 14.0), {
				"kind": "gas", "danger": 0.48, "dose": 0.35, "shape": {"type": "cyl", "r": 14.0, "h": 2.4}, "look": false,
			}))
			hazard_world.hazards.add(KHazard.record("siphon_maar_ringwall_fall", Vector3(bx.x + 18.0, float(sampler.call("terrain_h", bx.x + 18.0, center2.y)), center2.y), {
				"kind": "fall", "danger": 0.90, "dose": 0.90, "shape": {"type": "cyl", "r": 16.0, "h": 12.0}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 3

	elif subkind == "cold_rim":
		# Treeless Cold Scarp, Arete Way & Slabfields Ramp Xeno Guild (`SIPHON.buildCold` — strictly ZERO trees!):
		# `rimwaxcrust`, `frostsiphon` (steaming pore domes), `polygonrib` (frost-polygon trough networks), `rimefeatherbush`!
		var frost_xfs: Array[Transform3D] = []
		var crust_xfs: Array[Transform3D] = []
		var poly_xfs: Array[Transform3D] = []
		var rime_xfs: Array[Transform3D] = []
		var focus_c := Vector2(-35.0, 0.0) if station_id == "arete" else Vector2(disc.x, disc.z)
		var spread_c := 32.0 if station_id == "arete" else 68.0
		for ci_r: int in 26:
			var ar := float(ci_r) * 2.39996
			var rr := 4.0 + spread_c * sqrt(float(ci_r + 1) / 26.0)
			var rx := clampf(focus_c.x + cos(ar) * rr, bx.x + 14.0, bx.z - 14.0)
			var rz := clampf(focus_c.y + sin(ar) * rr, bx.y + 14.0, bx.w - 14.0)
			if station_id == "arete":
				rz = clampf(rz, -2.6, 2.6) # stay strictly on the 6 m razor-edge bridge crest!
			var ry := float(sampler.call("terrain_h", rx, rz))
			frost_xfs.append(Transform3D(Basis(Vector3.UP, ar), Vector3(rx, ry, rz)))
			crust_xfs.append(Transform3D(Basis(Vector3.UP, ar + 1.1), Vector3(rx + 0.9, float(sampler.call("terrain_h", rx + 0.9, rz)), rz)))
			rime_xfs.append(Transform3D(Basis(Vector3.UP, ar + 2.0), Vector3(rx - 0.8, float(sampler.call("terrain_h", rx - 0.8, rz)), rz)))
			if ci_r < 8 and station_id != "arete":
				# Hexagonal frost-polygon trough cord-ribs (`Cordicera polygona`)
				for side_h: int in 6:
					var ha := float(side_h) / 6.0 * TAU
					var hx := rx + cos(ha) * 1.45
					var hz := rz + sin(ha) * 1.45
					var hy := float(sampler.call("terrain_h", hx, hz))
					poly_xfs.append(Transform3D(Basis(Vector3.UP, ha + PI * 0.5), Vector3(hx, hy, hz)))
			if ci_r % 6 == 0:
				_spawn_siphon_steam_puff(Vector3(rx, ry + 0.36, rz), 0.95, 0.24)
		_add_multimesh("SiphonDwarfFrostSiphons", _protos["siphon_frostsiphon"] as ArrayMesh, frost_xfs)
		_add_multimesh("SiphonRimWaxCrusts", _protos["siphon_rimwaxcrust"] as ArrayMesh, crust_xfs)
		_add_multimesh("SiphonFrostPolygonCordRibs", _protos["siphon_polygonrib"] as ArrayMesh, poly_xfs)
		_add_multimesh("SiphonRimeFeatherWirebushes", _protos["siphon_rimefeather"] as ArrayMesh, rime_xfs)
		stats["siphon_cold_xeno"] = frost_xfs.size() + crust_xfs.size() + poly_xfs.size() + rime_xfs.size()

		# Boot-grease machine-wax ingots & flensing spade at rim windlass / scarp tollhouse
		var tx_c := focus_c.x + 3.2
		var tz_c := 0.5 if station_id == "arete" else (focus_c.y + 3.2)
		var ty_c := float(sampler.call("terrain_h", tx_c, tz_c))
		for k_ig: int in 2:
			if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_machine_wax_ingot.glb", Vector3(tx_c + float(k_ig) * 0.7, ty_c + 0.04, tz_c), float(k_ig), 1.25) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1
		if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_flensing_spade.glb", Vector3(tx_c - 0.8, ty_c + 0.05, tz_c), 0.7, 1.15) != null:
			stats["trade_props"] = int(stats["trade_props"]) + 1

		if hazard_world != null:
			var hy_f := float(sampler.call("terrain_h", focus_c.x, focus_c.y))
			hazard_world.hazards.add(KHazard.record("siphon_rim_precipice_fall", Vector3(focus_c.x, hy_f, focus_c.y + (3.5 if station_id == "arete" else 14.0)), {
				"kind": "fall", "danger": 0.95, "dose": 0.95, "shape": {"type": "cyl", "r": 12.0, "h": 14.0}, "look": false,
			}))
			hazard_world.hazards.add(KHazard.record("siphon_flenser_ambush_lair", Vector3(focus_c.x - 14.0, hy_f, focus_c.y), {
				"kind": "hunter", "danger": 0.78, "dose": 0.65, "shape": {"type": "cyl", "r": 14.0, "h": 4.0}, "look": false,
			}))
			hazard_world.hazards.add(KHazard.record("siphon_katabatic_rime_cold", Vector3(focus_c.x + 12.0, hy_f, focus_c.y), {
				"kind": "cold", "danger": 0.68, "dose": 0.55, "shape": {"type": "cyl", "r": 22.0, "h": 5.0}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 3

	elif subkind in ["polynya_shore", "meltwater_braids"]:
		# Lake Ostrukh Geothermal Polynya & Meltwater Braids (`polynyabladder`, `braidstraw`, `polygonrib`, `maar_yam` & `machine_wax`)!
		var focus_p := Vector2(815.0, -12.0) if station_id == "polynya" else Vector2(168.0, 66.0)
		focus_p.x = clampf(focus_p.x, bx.x + 28.0, bx.z - 28.0)
		focus_p.y = clampf(focus_p.y, bx.y + 28.0, bx.w - 28.0)
		var straw_xfs: Array[Transform3D] = []
		var poly2_xfs: Array[Transform3D] = []
		for pi_s: int in 28:
			var ap := float(pi_s) * 2.39996
			var rp := 6.0 + 58.0 * sqrt(float(pi_s + 1) / 28.0)
			var sx_p := clampf(focus_p.x + cos(ap) * rp, bx.x + 14.0, bx.z - 14.0)
			var sz_p := clampf(focus_p.y + sin(ap) * rp, bx.y + 14.0, bx.w - 14.0)
			var sy_p := float(sampler.call("terrain_h", sx_p, sz_p))
			var sw_p := float(sampler.call("water_h", sx_p, sz_p))
			var shore_y := maxf(sy_p, sw_p)
			straw_xfs.append(Transform3D(Basis(Vector3.UP, ap), Vector3(sx_p, shore_y, sz_p)))
			if pi_s < 14:
				_spawn_siphon_polynya_bladder(Vector3(sx_p + 1.1, shore_y + 0.02, sz_p), 0.90 + 0.20 * float(pi_s % 3) * 0.5)
				if pi_s % 4 == 0:
					_spawn_siphon_steam_puff(Vector3(sx_p + 1.1, shore_y + 0.35, sz_p), 2.2, 0.75)
			else:
				poly2_xfs.append(Transform3D(Basis(Vector3.UP, ap + 0.6), Vector3(sx_p, sy_p, sz_p)))
		_add_multimesh("SiphonWaxSheathedBraidStraw", _protos["siphon_braidstraw"] as ArrayMesh, straw_xfs)
		_add_multimesh("SiphonUplandPolygonRibs", _protos["siphon_polygonrib"] as ArrayMesh, poly2_xfs)
		stats["siphon_polynya_xeno"] = straw_xfs.size() + _siphon_bladder_nodes.size() + poly2_xfs.size()

		# Canonical Region-98 `homeOnly` Maar Yam harvest & Machine-Wax Ingot expedition staging crates!
		var cy_t := float(sampler.call("terrain_h", focus_p.x, focus_p.y))
		for ym_i: int in 3:
			if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_roasted_maar_yam.glb", Vector3(focus_p.x + float(ym_i) * 0.65, cy_t + 0.06, focus_p.y), float(ym_i) * 0.8, 1.6) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1
		for wx_i: int in 2:
			if _spawn_glb(_root, "res://data/characters/pieces/props/siphon_machine_wax_ingot.glb", Vector3(focus_p.x + 2.2 + float(wx_i) * 0.7, cy_t + 0.04, focus_p.y + 0.8), float(wx_i) * 0.4, 1.3) != null:
				stats["trade_props"] = int(stats["trade_props"]) + 1

		if hazard_world != null:
			hazard_world.hazards.add(KHazard.record("siphon_polynya_thermal_lead", Vector3(focus_p.x + 14.0, cy_t, focus_p.y), {
				"kind": "cold", "danger": 0.44, "dose": 0.32, "shape": {"type": "cyl", "r": 16.0, "h": 3.0}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1


# ==============================================================================
# 7. GEOMETRY HELPERS
# ==============================================================================

func _build_conformed_disc_mesh(sampler: RefCounted, cx: float, cz: float, rad: float, lift_y: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cy := float(sampler.call("terrain_h", cx, cz))
	var segs := 14
	var c_pt := Vector3(0.0, lift_y, 0.0)
	for i: int in segs:
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var r0 := rad * (0.86 + 0.18 * sin(a0 * 3.0 + cx * 0.1))
		var r1 := rad * (0.86 + 0.18 * sin(a1 * 3.0 + cx * 0.1))
		var x0 := cos(a0) * r0; var z0 := sin(a0) * r0
		var x1 := cos(a1) * r1; var z1 := sin(a1) * r1
		var y0 := float(sampler.call("terrain_h", cx + x0, cz + z0)) - cy + lift_y * 0.35
		var y1 := float(sampler.call("terrain_h", cx + x1, cz + z1)) - cy + lift_y * 0.35
		var p0 := Vector3(x0, y0, z0)
		var p1 := Vector3(x1, y1, z1)
		var nrm := (p1 - c_pt).cross(p0 - c_pt).normalized()
		if nrm.y < 0.0:
			nrm = -nrm
		st.set_normal(nrm); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(c_pt)
		st.set_normal(nrm); st.set_uv(Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1))); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0))); st.add_vertex(p0)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _add_multimesh(node_name: String, mesh: Mesh, xfs: Array[Transform3D]) -> MultiMeshInstance3D:
	if mesh == null or xfs.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	_root.add_child(mmi)
	return mmi
