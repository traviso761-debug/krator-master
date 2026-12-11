extends Node3D
## Godot-Native 1K-PBR Regional Look for The Tiers (`lake`, `canyon`, `lip` [auto-paired
## with `ArOverlayPass`], `tread`): 5-Step `KSTRATA` Staircase + Grazed `0.5 m` Terracettes,
## Cream `stepmoss` Travertine Rimstone Pools, 911 m Great Lip Cataract Waterfall, Cyclic
## `TIERS_FLOOD` Canyon Flash-Flood Stage, 25 Horizontally-Tiered 5-Stage Terrestrial Flora
## (`0` Bioluminescence), 7 Terrestrial Fauna (`0` Hexapods, Sacred Taboo `goldbird`),
## Hydrated `coyote.glb` Kingdom Architecture, 5 Trade Goods & `KHazardWorld` Hazards
## (`godot/tiers/tr_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const TrFloraAndLandforms := preload("res://tiers/tr_flora_and_landforms.gd")
const TrFauna := preload("res://tiers/tr_fauna.gd")
const TIERS_GROUND_SHADER := preload("res://shaders/tiers_ground.gdshader")

const STATION_MODES: Dictionary = {
	"lake": 0,
	"canyon": 1,
	"lip": 2,
	"tread": 3,
}

var _tr_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _coyote_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _waterfall_mat: ShaderMaterial = null
var _flood_mat: ShaderMaterial = null
var _flood_stream_mi: MeshInstance3D = null
var _flood_base_y: float = 1589.45
var flood_surge_01: float = 0.0

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "tiers"


func _ready() -> void:
	_tr_root = Node3D.new()
	_tr_root.name = "TiersRegionPassRoot"
	add_child(_tr_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_coyote_kit)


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
				hz_set.call("provide", "pressure", Callable())
				hz_set.call("provide", "temperature", Callable())
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mat = null
	_flood_stream_mi = null
	if _fauna != null:
		_fauna.clear_all()
	if _tr_root != null:
		for ch: Node in _tr_root.get_children():
			_tr_root.remove_child(ch)
			ch.free()
	_active_station = ""
	_active_sampler = null
	_active_hazard_world = null


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	for pair: Array in [
		["trav", "ground.travertine.white"],
		["basalt", "rock.basalt.flowbanded"],
		["red", "rock.sandstone.bedded.red"],
		["white", "rock.sandstone.navajo"],
		["grey", "rock.tuff"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["travertine_rim"] = OhSereneFauna.make_pbr(lib + "ground.travertine.white", tf, Color(0.84, 0.80, 0.72), 0.80, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["black_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.flowbanded", tf, Color(0.24, 0.25, 0.28), 0.84, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["red_sandstone"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.72, 0.34, 0.22), 0.86, 0.0, Vector3(0.34, 0.34, 0.34), true)
	_mats["white_sandstone"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.navajo", tf, Color(0.76, 0.71, 0.59), 0.86, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["trade_saffron"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.86, 0.36, 0.12), 0.82, 0.0, Vector3(1.4, 1.4, 1.4), true)
	_mats["trade_orchil"] = OhSereneFauna.make_pbr(lib + "rock.tuff", tf, Color(0.48, 0.20, 0.44), 0.82, 0.0, Vector3(1.4, 1.4, 1.4), true)
	_mats["trade_copper"] = OhSereneFauna.make_pbr(lib + "metal.copper.mantra", tf, Color(0.74, 0.44, 0.26), 0.58, 0.35, Vector3(1.4, 1.4, 1.4), true)

	var mst := StandardMaterial3D.new()
	mst.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mst.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mst.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mst.vertex_color_use_as_albedo = true
	mst.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mst.billboard_keep_scale = true
	mst.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	mst.albedo_color = Color(0.90, 0.94, 0.97, 0.42)
	mst.roughness = 0.95
	mst.emission_enabled = false
	_mats["steam_mist"] = mst

	var wf_sh := Shader.new()
	wf_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float night_k = 0.0;
void fragment() {
	vec2 uv = UV;
	float s1 = 0.5 + 0.5 * sin(uv.x * 28.0 + sin(uv.y * 9.0 - TIME * 5.4) * 2.2);
	float s2 = 0.5 + 0.5 * cos(uv.x * 52.0 - uv.y * 15.0 + TIME * 8.1);
	float foam = clamp(0.44 + 0.34 * s1 + 0.28 * s2, 0.0, 1.0);
	float dim = 1.0 - 0.88 * clamp(night_k, 0.0, 1.0);
	ALBEDO = mix(vec3(0.16, 0.40, 0.46), vec3(0.78, 0.86, 0.89), foam) * dim;
	ROUGHNESS = 0.32;
	SPECULAR = 0.26 * dim;
	ALPHA = clamp(0.76 + 0.20 * foam, 0.0, 0.96);
}
"""
	_waterfall_mat = ShaderMaterial.new()
	_waterfall_mat.shader = wf_sh
	_mats["waterfall_sheet"] = _waterfall_mat

	var fl_sh := Shader.new()
	fl_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float night_k = 0.0;
uniform float surge_k = 0.0;
varying vec3 v_fwp;
float fl_h12(vec2 p) {
	vec3 p3 = fract(vec3(mod(p, 4096.0).xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
float fl_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(fl_h12(i), fl_h12(i + vec2(1.0, 0.0)), u.x), mix(fl_h12(i + vec2(0.0, 1.0)), fl_h12(i + vec2(1.0, 1.0)), u.x), u.y);
}
void vertex() {
	v_fwp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p1 = vec2(v_fwp.x * 0.22 - TIME * 2.4, v_fwp.z * 0.34 + sin(v_fwp.x * 0.05) * 1.4);
	vec2 p2 = vec2(v_fwp.x * 0.68 - TIME * 4.2, v_fwp.z * 0.92 - TIME * 0.6);
	float n1 = fl_vn(p1);
	float n2 = fl_vn(p2);
	float n3 = fl_vn(p2 * 2.3 + vec2(4.7, -3.1));
	float churn = clamp(0.48 * n1 + 0.32 * n2 + 0.20 * n3, 0.0, 1.0);
	float bank = smoothstep(0.30, 0.49, abs(UV.y - 0.5) + (n1 - 0.5) * 0.10);
	float rapid = smoothstep(0.66, 0.86, churn) * 0.65 + bank * 0.45;
	float dim = 1.0 - 0.88 * clamp(night_k, 0.0, 1.0);
	vec3 silt = mix(vec3(0.32, 0.13, 0.07), vec3(0.50, 0.22, 0.11), churn);
	vec3 foam = vec3(0.74, 0.56, 0.40);
	ALBEDO = mix(silt, foam, clamp(rapid * surge_k, 0.0, 0.88)) * dim;
	vec3 wn = normalize(vec3((n2 - 0.5) * 0.28, 1.0, (n3 - 0.5) * 0.28));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = mix(0.26, 0.48, clamp(rapid, 0.0, 1.0));
	SPECULAR = 0.28 * dim;
}
"""
	_flood_mat = ShaderMaterial.new()
	_flood_mat.shader = fl_sh
	_mats["flood_water"] = _flood_mat

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.roughness = 0.86
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.11
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.emission_enabled = false
	fl_m.clearcoat_enabled = false
	_mats["flora_vcol"] = fl_m

	for mk: String in _mats.keys():
		if _mats[mk] is StandardMaterial3D:
			var sm := _mats[mk] as StandardMaterial3D
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.12

	_coyote_kit = KitPbrHydrator.load_hydrated_kit("coyote", repo, tf, _kit_mat_cache)
	_flora_protos = TrFloraAndLandforms.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["basalt_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.84, 0.30, 0.66), 0.16, _mats["black_basalt"] as Material, 911, 14, 10)
	_detail_meshes["sandstone_slab"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.92, 0.22, 0.72), 0.14, _mats["white_sandstone"] as Material, 929, 12, 8)

	_fauna = TrFauna.new()
	_fauna.ensure_materials(repo, tf)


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
	var g_upgraded := _bind_ground_and_water(station_id, mode, world_root, far_root, sampler)

	var avoid_2d: Array = []
	var lf_stats := TrFloraAndLandforms.build_landforms_culture_and_trade(_tr_root, station_id, sampler, _mats, _coyote_kit, avoid_2d)
	_flood_stream_mi = lf_stats["flood_stream_mi"] as MeshInstance3D
	_flood_base_y = float(lf_stats["flood_base_y"])

	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := TrFloraAndLandforms.scatter_station_flora(_tr_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_tr_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	set_flood_surge(0.0)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"travertine_pools": int(lf_stats["travertine_pools"]),
		"shore_stacks": int(lf_stats["shore_stacks"]),
		"waterfall_built": int(lf_stats["waterfall_built"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"saffron_count": int(fl_stats["saffron_count"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
		"coyote_kit_protos": _coyote_kit.size(),
	}
	print("tr_region_look (tiers/%s): %d pools, %d stacks, %d fall, %d flora (%d sp), %d fauna, %d buildings, %d trade, %d hazards" % [
		station_id, int(last_stats["travertine_pools"]), int(last_stats["shore_stacks"]), int(last_stats["waterfall_built"]),
		int(last_stats["total_flora"]), int(last_stats["species_present"]), int(last_stats["fauna_total"]),
		int(last_stats["buildings_placed"]), int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func set_flood_surge(surge_01: float) -> void:
	flood_surge_01 = clampf(surge_01, 0.0, 1.0)
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("flood_surge_01", flood_surge_01)
	if _flood_mat != null:
		_flood_mat.set_shader_parameter("surge_k", flood_surge_01)
	if _flood_stream_mi != null and is_instance_valid(_flood_stream_mi):
		_flood_stream_mi.visible = flood_surge_01 > 0.02
		_flood_stream_mi.position.y = flood_surge_01 * 3.15
	if _water_mat != null and _active_station == "canyon":
		var sh_c := OrganicLoft.srgb(0.18, 0.48, 0.50).lerp(Color(0.46, 0.20, 0.09), flood_surge_01 * 0.94)
		var dp_c := OrganicLoft.srgb(0.05, 0.20, 0.28).lerp(Color(0.30, 0.12, 0.05), flood_surge_01 * 0.94)
		_water_mat.set_shader_parameter("shallow_col", Vector3(sh_c.r, sh_c.g, sh_c.b))
		_water_mat.set_shader_parameter("deep_col", Vector3(dp_c.r, dp_c.g, dp_c.b))
		_water_mat.set_shader_parameter("flow_vel", Vector2(0.14 + flood_surge_01 * 0.72, 0.02 + flood_surge_01 * 0.08))
		_water_mat.set_shader_parameter("ripple_amp", 0.09 + flood_surge_01 * 0.18)


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> int:
	var upgraded := 0
	var f_vel := Vector2(0.14, 0.02) if station_id == "canyon" else Vector2(0.02, 0.12 if station_id == "lip" else 0.04)
	var wmat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.18, 0.48, 0.52),
		OrganicLoft.srgb(0.05, 0.20, 0.30),
		0.09,
		f_vel
	)
	_water_mat = wmat
	_mats["water_clear"] = wmat

	var roots: Array[Node] = []
	if world_root != null:
		roots.append(world_root)
	if far_root != null:
		roots.append(far_root)

	for rt: Node in roots:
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
				mi.material_override = wmat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, wmat)
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = TIERS_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for pair: Array in [
				["trav", "trav"], ["basalt", "basalt"], ["red", "red"],
				["white", "white"], ["grey", "grey"], ["moss", "moss"],
			]:
				var pk := str(pair[0])
				var ts: Dictionary = _tex_sets[str(pair[1])]
				sm.set_shader_parameter(pk + "_alb", ts["alb"])
				sm.set_shader_parameter(pk + "_nrm", ts["nrm"])
				sm.set_shader_parameter(pk + "_rgh", ts["rgh"])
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
	var rng := KRand.Stream.new(0x5452434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	for _i: int in range(520):
		var px := (rng.next() * 2.0 - 1.0) * 265.0
		var pz := (rng.next() * 2.0 - 1.0) * 265.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.12:
			continue
		var bad := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.7:
				bad = true
				break
		if bad:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		if nrm.y < 0.62:
			continue
		var xf := TrFloraAndLandforms._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.75 * rng.next(), 0.7)
		if rng.next() < (0.65 if station_id == "tread" else 0.35):
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["basalt_clast", xforms_a], ["sandstone_slab", xforms_b]]:
		var arr: Array = pair[1]
		if arr.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _detail_meshes[str(pair[0])] as Mesh
		mm.instance_count = arr.size()
		for idx: int in range(arr.size()):
			mm.set_instance_transform(idx, arr[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "TrMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_tr_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0

	if station_id == "lake":
		var id1 := "tiers_lake_drown"
		hz_set.call("add", KHazard.record(id1, [0.0, 1150.0, 64.0], {"kind": "drown", "radius": 85.0, "dose": 0.45}))
		_hazard_ids.append(id1)
		var id2 := "tiers_travertine_slip"
		var sy := float(sampler.call("terrain_h", -18.0, -34.0))
		hz_set.call("add", KHazard.record(id2, [-18.0, sy, -34.0], {"kind": "slip", "radius": 26.0, "dose": 0.25}))
		_hazard_ids.append(id2)
		var id3 := "tiers_black_scarp_fall"
		hz_set.call("add", KHazard.record(id3, [0.0, 1205.0, -102.0], {"kind": "fall", "radius": 45.0, "dose": 0.65}))
		_hazard_ids.append(id3)
		added = 3
	elif station_id == "canyon":
		var id4 := "tiers_canyon_flash_flood"
		hz_set.call("add", KHazard.record(id4, [0.0, 1589.5, 0.0], {"kind": "drown", "radius": 18.0, "dose": 0.55}))
		_hazard_ids.append(id4)
		var id5 := "tiers_canyon_rockfall_crush"
		hz_set.call("add", KHazard.record(id5, [32.0, 1612.0, 52.0], {"kind": "crush", "radius": 22.0, "dose": 0.50}))
		_hazard_ids.append(id5)
		added = 2
	elif station_id == "lip":
		var id6 := "tiers_lip_911m_fall"
		hz_set.call("add", KHazard.record(id6, [-8.0, 1176.0, -22.0], {"kind": "fall", "radius": 38.0, "dose": 0.95}))
		_hazard_ids.append(id6)
		var id7 := "tiers_lip_plunge_drown"
		hz_set.call("add", KHazard.record(id7, [-8.0, 268.2, 198.0], {"kind": "drown", "radius": 32.0, "dose": 0.60}))
		_hazard_ids.append(id7)
		var id8 := "tiers_lip_spray_slip"
		hz_set.call("add", KHazard.record(id8, [12.0, 1178.0, -28.0], {"kind": "slip", "radius": 24.0, "dose": 0.35}))
		_hazard_ids.append(id8)
		added = 3
	elif station_id == "tread":
		var id9 := "tiers_tread_gorge_fall"
		hz_set.call("add", KHazard.record(id9, [0.0, 4632.0, 74.0], {"kind": "fall", "radius": 32.0, "dose": 0.70}))
		_hazard_ids.append(id9)
		var id10 := "tiers_tread_cold"
		hz_set.call("add", KHazard.record(id10, [0.0, 4638.0, 0.0], {"kind": "cold", "radius": 160.0, "dose": 0.25}))
		_hazard_ids.append(id10)
		if hz_set.has_method("provide"):
			hz_set.call("provide", "pressure", func(_p: Vector3) -> float: return 0.90)
			hz_set.call("provide", "temperature", func(_p: Vector3) -> float: return -4.5)
		added = 2
	return added


func _sync_clock() -> void:
	var host := get_parent()
	var hr := 14.4
	if host != null and host.get("current_hour") != null:
		hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.08) / 0.24, 0.0, 1.0)
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _waterfall_mat != null:
		_waterfall_mat.set_shader_parameter("night_k", night_k)
	if _flood_mat != null:
		_flood_mat.set_shader_parameter("night_k", night_k)


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.tick(delta)
