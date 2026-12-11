extends Node3D
## Godot-Native 1K-PBR Regional Look for NW Outer Wall — Yeti High Country (*Khaay Qantïr*)
## (`steppe`, `taiga`, `yeti`): 18 Fur-Themed & Thule-Package 5-Stage Flora (`0` Glow!),
## 4-Season `set_season("autumn"|"winter"|"spring"|"summer")` Hook (default `"autumn"`!),
## Aspect-Split Leng Forest-Steppe & `aufeis`, `38 m` Split-Ice-Core `Pingo` & Thermokarst
## `Alases`, Permanent Wood-Fiber Blue-White Pycrete Capital *Qoold Lheek* (`yeti.glb`),
## 6 100%-Terrestrial Fauna (`0` Hexapods!), 5 Trade Goods & `KHazardWorld` Hazards
## (`godot/nwouterwall/no_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const NoFloraAndPermafrost := preload("res://nwouterwall/no_flora_and_permafrost.gd")
const NoFauna := preload("res://nwouterwall/no_fauna.gd")
const NO_GROUND_SHADER := preload("res://shaders/nwouterwall_ground.gdshader")

const STATION_MODES: Dictionary = {
	"steppe": 0,
	"taiga": 1,
	"yeti": 2,
}

const SEASON_TINTS: Dictionary = {
	"autumn": Color(0.86, 0.58, 0.14),
	"summer": Color(0.24, 0.48, 0.20),
	"spring": Color(0.36, 0.58, 0.24),
	"winter": Color(0.76, 0.80, 0.86),
}

var _no_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _deciduous_crown_mat: StandardMaterial3D = null
var _kit_mat_cache: Dictionary = {}
var _yeti_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null

var _active_station: String = ""
var _active_season: String = "autumn"
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "NwOuterWallRegionPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "nwouterwall"


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mat = null
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _no_root != null and is_instance_valid(_no_root):
		_no_root.queue_free()
	_no_root = Node3D.new()
	_no_root.name = "NwOuterWallActiveRoot"
	add_child(_no_root)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_yeti_kit)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	for pair: Array in [
		["tund", "rock.ground111"],
		["poly", "rock.periglacial_polygons"],
		["moss", "bark.mossy"],
		["gran", "rock.old_stone_wall"],
		["snow", "rock.gypsum.bedded"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.vertex_color_is_srgb = true
	fl_m.roughness = 0.85
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.12
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.clearcoat_enabled = false
	fl_m.emission_enabled = false
	_mats["flora_vcol"] = fl_m

	_deciduous_crown_mat = StandardMaterial3D.new()
	_deciduous_crown_mat.vertex_color_use_as_albedo = true
	_deciduous_crown_mat.vertex_color_is_srgb = true
	_deciduous_crown_mat.albedo_color = SEASON_TINTS["autumn"]
	_deciduous_crown_mat.roughness = 0.84
	_deciduous_crown_mat.metallic = 0.0
	_deciduous_crown_mat.metallic_specular = 0.12
	_deciduous_crown_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_deciduous_crown_mat.clearcoat_enabled = false
	_deciduous_crown_mat.emission_enabled = false

	_mats["granite_tor"] = OhSereneFauna.make_pbr(lib + "rock.old_stone_wall", tf, Color(0.60, 0.58, 0.55), 0.84, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["tundra_peat"] = OhSereneFauna.make_pbr(lib + "rock.ground111", tf, Color(0.42, 0.36, 0.26), 0.90, 0.0, Vector3(0.30, 0.30, 0.30), true)
	_mats["pingo_ice"] = OhSereneFauna.make_pbr(lib + "rock.cut.polished", tf, Color(0.64, 0.80, 0.92), 0.36, 0.02, Vector3(0.32, 0.32, 0.32), true)
	_mats["pycrete_plinth"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.74, 0.81, 0.86), 0.74, 0.0, Vector3(0.34, 0.34, 0.34), true)
	_mats["qiviut_wool"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.36, 0.28, 0.22), 0.90, 0.0, Vector3(0.65, 0.65, 0.65), true)
	_mats["birch_tar"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.26, 0.20, 0.16), 0.84, 0.0, Vector3(0.45, 0.45, 0.45), true)

	for mk: String in _mats.keys():
		if _mats[mk] is StandardMaterial3D:
			var sm := _mats[mk] as StandardMaterial3D
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.12

	_yeti_kit = KitPbrHydrator.load_hydrated_kit("yeti", repo, tf, _kit_mat_cache)
	_flora_protos = NoFloraAndPermafrost.build_flora_prototypes(_mats["flora_vcol"] as Material, _deciduous_crown_mat)
	_detail_meshes["frost_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 0.32, 0.62), 0.16, _mats["granite_tor"] as Material, 7511, 12, 8)

	_fauna = NoFauna.new()
	_fauna.ensure_materials(repo, tf)


func set_season(season_str: String) -> void:
	var s := season_str.strip_edges().to_lower()
	if not SEASON_TINTS.has(s):
		s = "autumn"
	_active_season = s
	if _deciduous_crown_mat != null:
		_deciduous_crown_mat.albedo_color = SEASON_TINTS[s] as Color
	var winter_k := 1.0 if s == "winter" else (0.22 if s == "spring" else 0.0)
	var autumn_k := 1.0 if s == "autumn" else (0.30 if s == "winter" else 0.0)
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("winter_snow", winter_k)
			gm.set_shader_parameter("autumn_gold", autumn_k)
	if not last_stats.is_empty():
		last_stats["season"] = _active_season


func apply_station(
	_biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	var mode := int(STATION_MODES.get(station_id, 0))
	var far_root := get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var ground_upgraded := _bind_ground_and_water(mode, world_root, far_root, sampler)

	var avoid_2d: Array = []
	var lf_stats := NoFloraAndPermafrost.build_landforms_architecture_and_gardens(
		_no_root, station_id, sampler, _mats, _yeti_kit, avoid_2d
	)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := NoFloraAndPermafrost.scatter_station_flora(
		_no_root, station_id, sampler, _flora_protos, avoid_2d
	)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_no_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	set_season(_active_season)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"season": _active_season,
		"ground_upgraded": ground_upgraded,
		"micro_clasts": micro_clasts,
		"tors_built": int(lf_stats["tors_built"]),
		"solar_pockets": int(lf_stats["solar_pockets"]),
		"pingo_built": int(lf_stats["pingo_built"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
	}
	print("no_region_look (nwouterwall/%s, season=%s): %d tors, %d pockets, %d pingo, %d flora (%d sp), %d fauna (%d hex), %d bldgs, %d trade, %d hazards" % [
		station_id, _active_season, int(last_stats["tors_built"]), int(last_stats["solar_pockets"]),
		int(last_stats["pingo_built"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]), int(last_stats["buildings_placed"]),
		int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _make_water_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;
uniform vec3 deep_col : source_color = vec3(0.06, 0.16, 0.22);
uniform vec3 shal_col : source_color = vec3(0.14, 0.30, 0.36);
uniform float night_k = 0.0;
varying vec3 v_wp;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float w1 = sin(v_wp.x * 0.58 + TIME * 0.95) * cos(v_wp.z * 0.50 - TIME * 0.78);
	float w2 = sin((v_wp.x - v_wp.z) * 0.95 - TIME * 1.15);
	vec3 n_ws = normalize(vec3(0.03 * (w1 + 0.5 * w2), 1.0, 0.03 * (w2 - 0.5 * w1)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_ws, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(deep_col, shal_col, 0.34 + 0.30 * fres) * mix(1.0, 0.32, night_k);
	ROUGHNESS = 0.14;
	METALLIC = 0.02;
	SPECULAR = 0.35;
	ALPHA = 0.94;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


func _bind_ground_and_water(mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> int:
	var upgraded := 0
	var base_y := float(sampler.call("terrain_h", 0.0, 0.0)) if sampler != null else 4597.0
	_water_mat = _make_water_shader_mat()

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
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = NO_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("base_elev_m", base_y)
			sm.set_shader_parameter("winter_snow", 1.0 if _active_season == "winter" else 0.0)
			sm.set_shader_parameter("autumn_gold", 1.0 if _active_season == "autumn" else 0.0)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["tund", "poly", "moss", "gran", "snow"]:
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
	return upgraded


func _scatter_micro_relief(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4E4F4D43 + station_id.hash())
	var target := 220 if station_id == "steppe" else (240 if station_id == "taiga" else 310)
	var xforms: Array[Transform3D] = []
	for _i: int in range(target * 4):
		if xforms.size() >= target:
			break
		var px := (rng.next() * 2.0 - 1.0) * 240.0
		var pz := (rng.next() * 2.0 - 1.0) * 240.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.10:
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
		xforms.append(NoFloraAndPermafrost._grounded_xform(px, py - 0.08 * sc, pz, nrm, rng.next() * TAU, sc, 0.78))

	if xforms.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _detail_meshes["frost_clast"] as Mesh
	mm.instance_count = xforms.size()
	for idx: int in range(xforms.size()):
		mm.set_instance_transform(idx, xforms[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "NoFrostShatteredClasts"
	mmi.multimesh = mm
	_no_root.add_child(mmi)
	return xforms.size()


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0
	match station_id:
		"steppe":
			var id1 := "no_steppe_aufeis_slip"
			hz_set.call("add", KHazard.record(id1, [0.0, float(sampler.call("terrain_h", 0.0, 0.0)), 0.0], {"kind": "slip", "radius": 38.0, "dose": 0.35}))
			_hazard_ids.append(id1)
			var id2 := "no_steppe_bearroot_poison"
			hz_set.call("add", KHazard.record(id2, [-30.0, float(sampler.call("terrain_h", -30.0, 36.0)), 36.0], {"kind": "poison", "radius": 24.0, "dose": 0.55}))
			_hazard_ids.append(id2)
			added = 2
		"taiga":
			var id3 := "no_taiga_permafrost_cold"
			hz_set.call("add", KHazard.record(id3, [0.0, float(sampler.call("terrain_h", 0.0, 0.0)), 0.0], {"kind": "cold", "radius": 95.0, "dose": 0.42}))
			_hazard_ids.append(id3)
			var id4 := "no_taiga_alas_drown"
			hz_set.call("add", KHazard.record(id4, [-62.0, float(sampler.call("terrain_h", -62.0, -28.0)), -28.0], {"kind": "drown", "radius": 34.0, "dose": 0.55}))
			_hazard_ids.append(id4)
			added = 2
		_:
			# `yeti`: +5,716 m `0.78 atm` hypoxic thin-air moat (`gas`) + severe freezing (`cold`) + lake ice (`slip`)!
			var id5 := "no_yeti_hypoxic_078atm_moat"
			hz_set.call("add", KHazard.record(id5, [0.0, float(sampler.call("terrain_h", 0.0, 20.0)), 20.0], {"kind": "gas", "radius": 135.0, "dose": 0.48}))
			_hazard_ids.append(id5)
			var id6 := "no_yeti_high_freeze_cold"
			hz_set.call("add", KHazard.record(id6, [0.0, float(sampler.call("terrain_h", 0.0, 0.0)), 0.0], {"kind": "cold", "radius": 135.0, "dose": 0.62}))
			_hazard_ids.append(id6)
			var id7 := "no_yeti_frozen_lake_slip"
			hz_set.call("add", KHazard.record(id7, [0.0, float(sampler.call("terrain_h", 0.0, -76.0)), -76.0], {"kind": "slip", "radius": 58.0, "dose": 0.40}))
			_hazard_ids.append(id7)
			added = 3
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
	var night_k := clampf((-sun_alt + 0.08) / 0.24, 0.0, 1.0)
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_sync_clock()
	if _fauna != null and _active_sampler != null:
		_fauna.step_fauna(delta, _active_sampler)
