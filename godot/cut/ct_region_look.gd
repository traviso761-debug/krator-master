extends Node3D
## Godot-Native 1K-PBR Regional Look for The Cut — The Eigenweapon Bowl (`floor`,
## `wall`, `face`): Mirror-Smooth Eigenweapon Geometry (`0` terrain noise on the cut surface!),
## `CUT.field(x, z)` Orthogonal Radial/Tangential Combing (`25° * s`), Strict `{0.7, 1.0, 1.4}`
## Eigenvalue Size Quantisation on Flora & Fauna (`floor`), Clean Mathematical Spherical Void
## Bites out of `hyperbamboo` Culms & Boulders, 3-State Crepuscular Ice-Blue `hecho` Dusk/Dawn
## Ghost Echo Culms (`floor` ONLY, `sunAlt_deg ∈ [-8°, +6°]` — `0.0` invisible at midday AND
## `0.0` invisible in full night!), `contact-marble` Skarn & 3-Size `measuremelon` Terraces
## (`14%` `stuck`), Nested Non-Touching `circlelichen` Rings on the `28°` Polished Cut Face
## (`0` glow & `0` echoes on `face` at all hours!), Hydrated `dilihan.glb` / `dilihan-landmarks.glb`
## + Godot-Native 1K-PBR Republican Astro-Watch Observatory (`0` `313 MB` `highlands-republican.glb`!),
## 8 Fauna, 5 Trade Goods & `KHazardWorld` Hazards (`godot/cut/ct_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const CtEigenFloraAndBowl := preload("res://cut/ct_eigen_flora_and_bowl.gd")
const CtFauna := preload("res://cut/ct_fauna.gd")
const CUT_GROUND_SHADER := preload("res://shaders/cut_ground.gdshader")

const STATION_MODES: Dictionary = {
	"floor": 0,
	"wall": 1,
	"face": 2,
}

var _ct_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _echo_mat: StandardMaterial3D = null
var _glowwillow_mat: StandardMaterial3D = null
var _trumpet_pod_mat: StandardMaterial3D = null
var _kit_mat_cache: Dictionary = {}
var _dilihan_kit: Dictionary = {}
var _dilihan_landmarks_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _echo_nodes: Array = []
var _night_lights: Array = []

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var _last_echo_alpha: float = 0.0
var _last_night_k: float = 0.0
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "CutEigenRegionPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "cut"


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mat = null
	_echo_nodes.clear()
	_night_lights.clear()
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _ct_root != null and is_instance_valid(_ct_root):
		_ct_root.queue_free()
	_ct_root = Node3D.new()
	_ct_root.name = "CutEigenActiveRoot"
	add_child(_ct_root)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_dilihan_kit)
		KitPbrHydrator.free_kit_dict(_dilihan_landmarks_kit)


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
		["sawn", "rock.cut.polished"],
		["salt", "rock.gypsum.bedded"],
		["marb", "rock.marble.white"],
		["crag", "rock.megabreccia"],
		["turf", "bark.mossy"],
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
	fl_m.roughness = 0.84
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.12
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.clearcoat_enabled = false
	fl_m.emission_enabled = false
	_mats["flora_vcol"] = fl_m

	_mats["cut_polished"] = OhSereneFauna.make_pbr(lib + "rock.cut.polished", tf, Color(0.72, 0.70, 0.68), 0.56, 0.0, Vector3(0.24, 0.24, 0.24), true)
	_mats["contact_marble"] = OhSereneFauna.make_pbr(lib + "rock.marble.white", tf, Color(0.86, 0.87, 0.90), 0.68, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["epidote_skarn"] = OhSereneFauna.make_pbr(lib + "rock.skarn.banded", tf, Color(0.26, 0.36, 0.28), 0.74, 0.0, Vector3(0.30, 0.30, 0.30), true)
	_mats["breccia_rock"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.56, 0.53, 0.50), 0.86, 0.0, Vector3(0.26, 0.26, 0.26), true)
	_mats["brass_transit"] = OhSereneFauna.make_pbr(lib + "rock.cut.polished", tf, Color(0.78, 0.64, 0.26), 0.54, 0.42, Vector3(0.65, 0.65, 0.65), true)

	var m_ripe := StandardMaterial3D.new()
	m_ripe.albedo_color = Color(0.78, 0.64, 0.22)
	m_ripe.roughness = 0.78
	m_ripe.metallic = 0.0
	m_ripe.metallic_specular = 0.12
	m_ripe.clearcoat_enabled = false
	m_ripe.emission_enabled = false
	_mats["melon_ripe_gold"] = m_ripe

	var m_stuck := StandardMaterial3D.new()
	m_stuck.albedo_color = Color(0.26, 0.56, 0.20)
	m_stuck.roughness = 0.78
	m_stuck.metallic = 0.0
	m_stuck.metallic_specular = 0.12
	m_stuck.clearcoat_enabled = false
	m_stuck.emission_enabled = false
	_mats["melon_stuck_green"] = m_stuck

	for mk: String in _mats.keys():
		if _mats[mk] is StandardMaterial3D:
			var sm := _mats[mk] as StandardMaterial3D
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.12

	# 1. Crepuscular Eigenweapon Dusk/Dawn `hecho` Ghost Echo Material (`floor` ONLY, `sunAlt ∈ [-8°, +6°]`!)
	_echo_mat = StandardMaterial3D.new()
	_echo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_echo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	_echo_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_echo_mat.cull_mode = BaseMaterial3D.CULL_BACK
	_echo_mat.albedo_color = Color(0.66, 0.77, 0.86, 0.0)
	_echo_mat.roughness = 0.76
	_echo_mat.metallic = 0.0
	_echo_mat.metallic_specular = 0.10
	_echo_mat.clearcoat_enabled = false
	_echo_mat.emission_enabled = false
	_echo_mat.emission = Color(0.56, 0.68, 0.80)
	_echo_mat.emission_energy_multiplier = 0.0

	# 2. Neighbor-read-in nocturnal `glowwillow` calyxes (`floor` shore ONLY) & `greattrumpet` pods (`wall` ravine ONLY)
	_glowwillow_mat = StandardMaterial3D.new()
	_glowwillow_mat.vertex_color_use_as_albedo = true
	_glowwillow_mat.vertex_color_is_srgb = true
	_glowwillow_mat.albedo_color = Color(0.70, 0.46, 0.96)
	_glowwillow_mat.roughness = 0.74
	_glowwillow_mat.metallic = 0.0
	_glowwillow_mat.metallic_specular = 0.12
	_glowwillow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glowwillow_mat.clearcoat_enabled = false
	_glowwillow_mat.emission_enabled = false
	_glowwillow_mat.emission = Color(0.62, 0.36, 0.92)
	_glowwillow_mat.emission_energy_multiplier = 0.0

	_trumpet_pod_mat = StandardMaterial3D.new()
	_trumpet_pod_mat.vertex_color_use_as_albedo = true
	_trumpet_pod_mat.vertex_color_is_srgb = true
	_trumpet_pod_mat.albedo_color = Color(0.88, 0.56, 0.36)
	_trumpet_pod_mat.roughness = 0.74
	_trumpet_pod_mat.metallic = 0.0
	_trumpet_pod_mat.metallic_specular = 0.12
	_trumpet_pod_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_trumpet_pod_mat.clearcoat_enabled = false
	_trumpet_pod_mat.emission_enabled = false
	_trumpet_pod_mat.emission = Color(0.86, 0.50, 0.32)
	_trumpet_pod_mat.emission_energy_multiplier = 0.0

	# Load compact `dilihan.glb` (69.4 MB) & `dilihan-landmarks.glb` (15.8 MB) — NEVER load 313.5 MB `highlands-republican.glb`!
	_dilihan_kit = KitPbrHydrator.load_hydrated_kit("dilihan", repo, tf, _kit_mat_cache)
	_dilihan_landmarks_kit = KitPbrHydrator.load_hydrated_kit("dilihan-landmarks", repo, tf, _kit_mat_cache)

	_flora_protos = CtEigenFloraAndBowl.build_flora_prototypes(
		_mats["flora_vcol"] as Material, _glowwillow_mat, _trumpet_pod_mat
	)
	_detail_meshes["crest_clast"] = OrganicLoft.build_bevelled_rock_mesh(
		Vector3(0.84, 0.36, 0.68), 0.16, _mats["breccia_rock"] as Material, 8511, 12, 8
	)

	_fauna = CtFauna.new()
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
	var ground_upgraded := _bind_ground_and_water(mode, world_root, far_root, sampler)

	var avoid_2d: Array = []
	var melon_records: Array = []
	var flora_quant_scales: Array = []
	var fauna_quant_scales: Array = []

	var lf_stats := CtEigenFloraAndBowl.build_bowl_features_architecture_and_echoes(
		_ct_root, station_id, sampler, _mats, _echo_mat,
		_dilihan_kit, _dilihan_landmarks_kit, avoid_2d, _echo_nodes, melon_records
	)
	var micro_clasts := _scatter_crest_clasts_only(station_id, sampler, avoid_2d)
	var fl_stats := CtEigenFloraAndBowl.scatter_station_flora(
		_ct_root, station_id, sampler, _flora_protos, avoid_2d, _night_lights, flora_quant_scales
	)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(
		_ct_root, station_id, sampler, fauna_quant_scales
	)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"warp_strength": CtEigenFloraAndBowl.warp_strength(station_id),
		"ground_upgraded": ground_upgraded,
		"micro_clasts": micro_clasts,
		"bitten_boulders": int(lf_stats["bitten_boulders"]),
		"hero_bitten_culms": int(lf_stats["hero_bitten_culms"]),
		"echo_culms": int(lf_stats["echo_culms"]),
		"echo_alpha": _last_echo_alpha,
		"melon_terraces": int(lf_stats["melon_terraces"]),
		"melon_total": melon_records.size(),
		"stuck_melons": int(lf_stats["stuck_melons"]),
		"melon_records": melon_records,
		"skarn_blocks": int(lf_stats["skarn_blocks"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"flora_quant_scales": flora_quant_scales,
		"fauna_quant_scales": fauna_quant_scales,
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"night_lights": _night_lights.size(),
		"hazards_added": hz_added,
	}
	print("ct_region_look (cut/%s, s=%.2f): %d bitten_culms, %d echoes, %d melons (%d stuck), %d flora (%d sp), %d fauna (%d hex), %d bldgs, %d trade, %d hazards" % [
		station_id, float(last_stats["warp_strength"]), int(last_stats["hero_bitten_culms"]),
		int(last_stats["echo_culms"]), int(last_stats["melon_total"]), int(last_stats["stuck_melons"]),
		int(last_stats["total_flora"]), int(last_stats["species_present"]), int(last_stats["fauna_total"]),
		int(last_stats["hexapod_count"]), int(last_stats["buildings_placed"]), int(last_stats["trade_cargo_placed"]),
		hz_added
	])
	return last_stats


func _make_water_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;
uniform vec3 deep_col : source_color = vec3(0.05, 0.21, 0.24);
uniform vec3 shal_col : source_color = vec3(0.12, 0.36, 0.36);
uniform float night_k = 0.0;
varying vec3 v_wp;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	// Mirror-calm endorheic Upper Salt Lake (`0` surf/breakers!): tiny gentle capillary ripple only!
	float w1 = sin(v_wp.x * 0.42 + TIME * 0.65) * cos(v_wp.z * 0.38 - TIME * 0.55);
	vec3 n_ws = normalize(vec3(0.014 * w1, 1.0, 0.014 * w1));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_ws, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(deep_col, shal_col, 0.30 + 0.28 * fres) * mix(1.0, 0.34, night_k);
	ROUGHNESS = 0.09;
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
			sm.shader = CUT_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["sawn", "salt", "marb", "crag", "turf"]:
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


func _scatter_crest_clasts_only(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	## Mirror-smooth Eigenweapon rule (`PLAN.md` §3): ZERO random rock clasts on the smooth cut `floor`
	## OR on the `28°` sawn `face` (`z < 18 m`)! Scatter clasts ONLY in the natural `wall` ravine (`|x| < 24 m`)
	## and on the uncut jagged Outer Wall mountain crest (`face`, `z > 22 m`)!
	if station_id == "floor":
		return 0
	var rng := KRand.Stream.new(0x4354434C + station_id.hash())
	var target := 95 if station_id == "wall" else 160
	var xforms: Array[Transform3D] = []
	for _i: int in range(target * 6):
		if xforms.size() >= target:
			break
		var px := ((rng.next() * 2.0 - 1.0) * 22.0) if station_id == "wall" else ((rng.next() * 2.0 - 1.0) * 235.0)
		var pz := ((rng.next() * 2.0 - 1.0) * 220.0) if station_id == "wall" else (24.0 + rng.next() * 210.0)
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.12:
			continue
		var hit_av := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.75:
				hit_av = true
				break
		if hit_av:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		var sc := 0.55 + 0.85 * rng.next()
		xforms.append(CtEigenFloraAndBowl._combed_xform(px, py - 0.08 * sc, pz, nrm, rng.next() * TAU, sc, 0.75, Vector2.ZERO, 0.0))

	if xforms.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _detail_meshes["crest_clast"] as Mesh
	mm.instance_count = xforms.size()
	for idx: int in range(xforms.size()):
		mm.set_instance_transform(idx, xforms[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "CutUncutCrestClasts"
	mmi.multimesh = mm
	_ct_root.add_child(mmi)
	return xforms.size()


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0
	match station_id:
		"floor":
			# `-1,456 m`, `1.92 atm` dense-air summer `heat` + calm Upper Salt Lake `drown`!
			var id1 := "cut_floor_192atm_dense_heat"
			hz_set.call("add", KHazard.record(id1, [0.0, float(sampler.call("terrain_h", 0.0, 24.0)), 24.0], {"kind": "heat", "radius": 110.0, "dose": 0.42}))
			_hazard_ids.append(id1)
			var id2 := "cut_floor_upper_salt_lake_drown"
			hz_set.call("add", KHazard.record(id2, [0.0, float(sampler.call("terrain_h", 0.0, -90.0)), -90.0], {"kind": "drown", "radius": 52.0, "dose": 0.55}))
			_hazard_ids.append(id2)
			added = 2
		"wall":
			var id3 := "cut_wall_ravine_fall"
			hz_set.call("add", KHazard.record(id3, [0.0, float(sampler.call("terrain_h", 0.0, 0.0)), 0.0], {"kind": "fall", "radius": 28.0, "dose": 0.45}))
			_hazard_ids.append(id3)
			added = 1
		_:
			# `face`: Unweathered `28°` mirror-polished sawn megabreccia (`0` handholds -> lethal `slip` + `fall`!)
			var id4 := "cut_face_28deg_polished_slip"
			hz_set.call("add", KHazard.record(id4, [0.0, float(sampler.call("terrain_h", 0.0, -56.0)), -56.0], {"kind": "slip", "radius": 115.0, "dose": 0.85}))
			_hazard_ids.append(id4)
			var id5 := "cut_face_lip_drop_fall"
			hz_set.call("add", KHazard.record(id5, [0.0, float(sampler.call("terrain_h", 0.0, 14.0)), 14.0], {"kind": "fall", "radius": 95.0, "dose": 0.90}))
			_hazard_ids.append(id5)
			added = 2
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

	var sun_sin := sin(((hr - 6.0) / 12.0) * PI)
	var sun_alt_deg := rad_to_deg(asin(clampf(sun_sin, -1.0, 1.0)))
	var night_k := clampf((-sun_sin + 0.08) / 0.24, 0.0, 1.0)
	_last_night_k = night_k

	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)

	# 1. Strict 3-State Crepuscular Eigenweapon Dusk/Dawn `hecho` Echo Rule (`PLAN.md` §5):
	#    ONLY on `floor`, and ONLY when `sun_alt_deg ∈ [-8.0°, +6.0°]` (`0.0` at midday `14.4h` AND `0.0` in full night `1.5h`!)
	var echo_alpha := 0.0
	if _active_station == "floor" and sun_alt_deg >= -8.0 and sun_alt_deg <= 6.0:
		echo_alpha = 0.55 * maxf(0.0, 1.0 - absf(sun_alt_deg + 1.0) / 7.0)
	_last_echo_alpha = echo_alpha
	var show_echo := (echo_alpha > 0.015)

	if _echo_mat != null:
		_echo_mat.albedo_color = Color(0.66, 0.77, 0.86, echo_alpha)
		_echo_mat.emission_enabled = show_echo
		_echo_mat.emission_energy_multiplier = 0.65 * (echo_alpha / 0.55)
	for en: Variant in _echo_nodes:
		if en is Node3D and is_instance_valid(en):
			(en as Node3D).visible = show_echo

	# 2. Neighbor-read-in nocturnal glow (`glowwillow` on `floor` shore at night; `greattrumpet` on `wall` ravine at night;
	#    STRICTLY `0` glow & `0` echoes on `face` at all hours!)
	var gw_k := night_k if _active_station == "floor" else 0.0
	var gt_k := night_k if _active_station == "wall" else 0.0
	if _glowwillow_mat != null:
		_glowwillow_mat.emission_enabled = gw_k > 0.02
		_glowwillow_mat.emission_energy_multiplier = 1.65 * gw_k
	if _trumpet_pod_mat != null:
		_trumpet_pod_mat.emission_enabled = gt_k > 0.02
		_trumpet_pod_mat.emission_energy_multiplier = 1.55 * gt_k

	var active_l := gw_k if _active_station == "floor" else gt_k
	for omni: Variant in _night_lights:
		if omni is OmniLight3D and is_instance_valid(omni):
			var ol := omni as OmniLight3D
			ol.visible = active_l > 0.02
			ol.light_energy = 1.15 * active_l

	if not last_stats.is_empty():
		last_stats["echo_alpha"] = _last_echo_alpha
		last_stats["echoes_visible"] = show_echo


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_sync_clock()
	if _fauna != null and _active_sampler != null:
		_fauna.step_fauna(delta, _active_sampler)
