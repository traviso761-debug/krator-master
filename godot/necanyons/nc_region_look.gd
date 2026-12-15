extends Node3D
## Godot-Native 1K-PBR Regional Look, Navajo Cross-Bedded Red Sandstone & Silver-Grey Orthoquartzite
## Tepui Unconformity (`benches`), Polygonal White Salt-Pan Crusts (`savanna`), 285 m Headwall-Seated
## Spring Waterfall, Sculpted 30-38 m Natural Sandstone Arches, 20-Species 5-Stage Flora (incl. 7
## `1.9 atm` `KTRAPS` Carnivores, Nocturnal Cold Blue-Green `[0.45, 1.0, 0.62]` `monkeycup` Lures +
## Localized `OmniLight3D` Pools & Fireflies, Ontogenetic `turncoat` Switch & Hollow Clonal `ringgrass`),
## 9 Flyer / Beast-Rider & 6-Limbed Hexapod Fauna, Hydrated 5-Culture Kit Architecture, 5 Trade Goods &
## `KHazardWorld` Pass for NE Canyons (`godot/necanyons/nc_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const NcFloraAndTraps := preload("res://necanyons/nc_flora_and_traps.gd")
const NcFauna := preload("res://necanyons/nc_fauna.gd")
const NECANYONS_GROUND_SHADER := preload("res://shaders/necanyons_ground.gdshader")

const STATION_MODES: Dictionary = {
	"canyons": 0,
	"benches": 1,
	"savanna": 2,
	"fort-kreia": 3,
}

var _nc_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _kits: Dictionary = {
	"beast_riders": {},
	"painted_men": {},
	"iziz_vernacular": {},
	"locus": {},
	"korona": {},
}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _waterfall_mat: ShaderMaterial = null
var _monkeycup_lure_mat: StandardMaterial3D = null
var _monkeycup_lights: Array[OmniLight3D] = []
var _firefly_emitters: Array[GPUParticles3D] = []

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var current_night_k: float = 0.0
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "necanyons"


func _ready() -> void:
	_nc_root = Node3D.new()
	_nc_root.name = "NeCanyonsRegionPassRoot"
	add_child(_nc_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for kk: String in _kits.keys():
			KitPbrHydrator.free_kit_dict(_kits[kk] as Dictionary)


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
				hz_set.call("provide", "temperature", Callable())
				hz_set.call("provide", "pressure", Callable())
	_hazard_ids.clear()
	_ground_mats.clear()
	_monkeycup_lights.clear()
	_firefly_emitters.clear()
	_water_mat = null
	_waterfall_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _nc_root != null:
		for ch: Node in _nc_root.get_children():
			_nc_root.remove_child(ch)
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
		["red_ss", "rock.sandstone.bedded.red"],
		["varn", "rock.sandstone.varnish"],
		["tepui", "rock.quartzite.tepui"],
		["salt", "ground.salt"],
		["sand", "rock.loess"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["red_sandstone"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.76, 0.36, 0.22), 0.86, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["tepui_quartzite"] = OhSereneFauna.make_pbr(lib + "rock.quartzite.tepui", tf, Color(0.62, 0.64, 0.68), 0.85, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["trade_grain"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.78, 0.66, 0.36), 0.86, 0.0, Vector3(1.2, 1.2, 1.2), true)
	_mats["trade_crimson"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.72, 0.18, 0.18), 0.72, 0.04, Vector3(1.2, 1.2, 1.2), true)
	_mats["trade_dark"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.varnish", tf, Color(0.22, 0.20, 0.18), 0.68, 0.12, Vector3(1.2, 1.2, 1.2), true)

	# Shaded `billboard_keep_scale = true` waterfall mist material (`0` night pearl-necklace glow!)
	var mst := StandardMaterial3D.new()
	mst.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mst.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mst.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mst.vertex_color_use_as_albedo = true
	mst.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mst.billboard_keep_scale = true
	mst.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	mst.albedo_color = Color(0.90, 0.93, 0.96, 0.42)
	mst.roughness = 0.95
	mst.emission_enabled = false
	_mats["steam_mist"] = mst

	# Animated falling-water curtain shader (`night_k`-dimmed so the 285 m waterfall NEVER glows at night!)
	var wf_sh := Shader.new()
	wf_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float night_k = 0.0;
void fragment() {
	vec2 uv = UV;
	float s1 = 0.5 + 0.5 * sin(uv.x * 26.0 + sin(uv.y * 8.0 - TIME * 5.2) * 2.2);
	float s2 = 0.5 + 0.5 * cos(uv.x * 48.0 - uv.y * 14.0 + TIME * 7.8);
	float foam = clamp(0.42 + 0.36 * s1 + 0.28 * s2, 0.0, 1.0);
	float dim = 1.0 - 0.88 * clamp(night_k, 0.0, 1.0);
	ALBEDO = mix(vec3(0.18, 0.42, 0.44), vec3(0.76, 0.84, 0.86), foam) * dim;
	ROUGHNESS = 0.32;
	SPECULAR = 0.26 * dim;
	ALPHA = clamp(0.74 + 0.22 * foam, 0.0, 0.96);
}
"""
	_waterfall_mat = ShaderMaterial.new()
	_waterfall_mat.shader = wf_sh
	_mats["waterfall_sheet"] = _waterfall_mat

	# Matte-organic flora material (`0` emission, `0` clearcoat)
	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.roughness = 0.85
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.11
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.emission_enabled = false
	fl_m.clearcoat_enabled = false
	_mats["flora_vcol"] = fl_m

	# Localized nocturnal `monkeycup` peristome lure material (`89g-host-nightlife.js`: cold blue-green `[0.45, 1.0, 0.62]` strictly at night!)
	_monkeycup_lure_mat = StandardMaterial3D.new()
	_monkeycup_lure_mat.albedo_color = Color(0.24, 0.54, 0.34)
	_monkeycup_lure_mat.roughness = 0.76
	_monkeycup_lure_mat.metallic_specular = 0.14
	_monkeycup_lure_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_monkeycup_lure_mat.emission_enabled = false
	_monkeycup_lure_mat.emission = Color(0.45, 1.0, 0.62)
	_monkeycup_lure_mat.emission_energy_multiplier = 0.0
	_monkeycup_lure_mat.clearcoat_enabled = false
	_mats["monkeycup_lure"] = _monkeycup_lure_mat

	_flora_protos = NcFloraAndTraps.build_all_species_prototypes(fl_m, _monkeycup_lure_mat)
	_detail_meshes["red_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.66, 0.36, 0.54), 0.18, _mats["red_sandstone"] as Material, 1411, 10, 6)
	_detail_meshes["tepui_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.60, 0.38, 0.50), 0.15, _mats["tepui_quartzite"] as Material, 1423, 10, 6)

	_kits["beast_riders"] = KitPbrHydrator.load_hydrated_kit("beast-riders", repo, tf, _kit_mat_cache)
	_kits["painted_men"] = KitPbrHydrator.load_hydrated_kit("painted-men", repo, tf, _kit_mat_cache)
	_kits["iziz_vernacular"] = KitPbrHydrator.load_hydrated_kit("iziz-vernacular", repo, tf, _kit_mat_cache)
	_kits["locus"] = KitPbrHydrator.load_hydrated_kit("locus", repo, tf, _kit_mat_cache)
	_kits["korona"] = KitPbrHydrator.load_hydrated_kit("korona", repo, tf, _kit_mat_cache)

	_fauna = NcFauna.new()
	_fauna.ensure_materials(repo, tf)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "necanyons":
		return {}
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	var mode := int(STATION_MODES.get(station_id, 0))
	var far_root: Node3D = get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var g_upgraded := _bind_ground_and_water(station_id, mode, world_root, far_root)

	var lf_stats := NcFloraAndTraps.build_arches_waterfall_streams_and_kits(
		_nc_root, station_id, sampler, _mats, _kits
	)
	var avoid_2d: Array = lf_stats["avoid_2d"]

	var fl_stats := NcFloraAndTraps.scatter_station_flora_and_lures(
		_nc_root, station_id, sampler, _flora_protos, avoid_2d
	)
	for lt: OmniLight3D in (fl_stats["monkeycup_lure_lights"] as Array):
		_monkeycup_lights.append(lt)

	var monkeycup_positions: Array = fl_stats["monkeycup_positions"]
	_spawn_nocturnal_fireflies(monkeycup_positions)

	var micro_clasts := _scatter_micro_clasts(station_id, sampler, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_nc_root, station_id, sampler, monkeycup_positions)
	var hz_added := _register_hazards(station_id, sampler, hazard_world, fl_stats["clapjaw_positions"] as Array)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"arches_built": int(lf_stats["arches_built"]),
		"waterfall_built": int(lf_stats["waterfall_built"]),
		"potholes_built": int(lf_stats["potholes_built"]),
		"cliff_roots_built": int(lf_stats["cliff_roots_built"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"carnivore_instances": int(fl_stats["carnivore_instances"]),
		"potholewort_count": int(fl_stats["potholewort_count"]),
		"monkeycup_lure_lights": _monkeycup_lights.size(),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
	}
	return last_stats


func _process(delta: float) -> void:
	if _nc_root == null or not _nc_root.visible or _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.step(clampf(delta, 0.0, 0.1), _active_sampler)


func _sync_clock() -> void:
	var hr := 15.1
	var env: Environment = null
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			if (sky_v as Object).get("hour") != null:
				hr = float((sky_v as Object).get("hour"))
			if (sky_v as Object).get("env") is Environment:
				env = (sky_v as Object).get("env") as Environment

	var h_mod := fposmod(hr, 24.0)
	var night_k := maxf(smoothstep(17.5, 20.5, h_mod), 1.0 - smoothstep(4.5, 7.2, h_mod))
	current_night_k = night_k

	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _waterfall_mat != null:
		_waterfall_mat.set_shader_parameter("night_k", night_k)

	# Ramp localized nocturnal `monkeycup` peristome lures (`[0.45, 1.0, 0.62]`) + soft `OmniLight3D` pools & fireflies!
	if _monkeycup_lure_mat != null:
		var on_night := (night_k > 0.03)
		_monkeycup_lure_mat.emission_enabled = on_night
		_monkeycup_lure_mat.emission_energy_multiplier = 2.65 * night_k if on_night else 0.0

	for lt: OmniLight3D in _monkeycup_lights:
		if is_instance_valid(lt):
			lt.visible = (night_k > 0.03)
			lt.light_energy = 1.85 * night_k

	for ff: GPUParticles3D in _firefly_emitters:
		if is_instance_valid(ff):
			ff.visible = (night_k > 0.25)

	if env != null:
		env.volumetric_fog_enabled = false
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0
		env.glow_bloom = 0.0


func _spawn_nocturnal_fireflies(monkeycup_positions: Array) -> void:
	if monkeycup_positions.is_empty():
		return
	var ff_mat := StandardMaterial3D.new()
	ff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ff_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	ff_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	ff_mat.billboard_keep_scale = true
	ff_mat.vertex_color_use_as_albedo = true
	ff_mat.albedo_color = Color(0.55, 1.0, 0.68, 0.88)

	var n_clusters := mini(6, monkeycup_positions.size())
	var stride := maxi(1, monkeycup_positions.size() / n_clusters)
	for i: int in range(n_clusters):
		var p: Vector3 = monkeycup_positions[mini(i * stride, monkeycup_positions.size() - 1)]
		var gp := GPUParticles3D.new()
		gp.name = "MonkeycupNocturnalFireflies_%d" % i
		gp.position = p + Vector3(0.0, 0.8, 0.0)
		gp.amount = 14
		gp.lifetime = 3.6
		gp.preprocess = 1.5
		gp.visible = false
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 4.2
		pm.direction = Vector3(0.0, 1.0, 0.0)
		pm.spread = 180.0
		pm.initial_velocity_min = 0.25
		pm.initial_velocity_max = 0.65
		pm.gravity = Vector3.ZERO
		pm.scale_min = 0.07
		pm.scale_max = 0.14
		gp.process_material = pm
		var qm := QuadMesh.new()
		qm.size = Vector2(1.0, 1.0)
		qm.material = ff_mat
		gp.draw_pass_1 = qm
		_nc_root.add_child(gp)
		_firefly_emitters.append(gp)


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D) -> int:
	var upgraded := 0
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	if t_mi != null:
		var prev_m := t_mi.material_override as ShaderMaterial
		if prev_m == null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
			prev_m = t_mi.mesh.surface_get_material(0) as ShaderMaterial
		var gm := _make_ground_mat(mode, prev_m)
		t_mi.material_override = gm
		_ground_mats.append(gm)
		upgraded += 1

	if far_root != null:
		var f_mi := far_root.get_node_or_null("FarTerrain") as MeshInstance3D
		if f_mi != null:
			var prev_f := f_mi.material_override as ShaderMaterial
			if prev_f == null and f_mi.mesh != null and f_mi.mesh.get_surface_count() > 0:
				prev_f = f_mi.mesh.surface_get_material(0) as ShaderMaterial
			var gmf := _make_ground_mat(mode, prev_f)
			f_mi.material_override = gmf
			_ground_mats.append(gmf)
			upgraded += 1

	_water_mat = OrganicLoft.make_depth_feathered_water_material(Color(0.08, 0.28, 0.28), Color(0.04, 0.14, 0.18), 0.06, Vector2(0.04, 0.08))
	_mats["water_clear"] = _water_mat

	# Hide discrete 2 m grid `Water` mesh on stations where our smooth 48-seg discs & continuous creek ribbons own the water!
	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = _water_mat
			w_mi.visible = false
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = _water_mat
	return upgraded


func _make_ground_mat(mode: int, prev_mat: ShaderMaterial) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = NECANYONS_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)
	for sk: String in ["red_ss", "varn", "tepui", "salt", "sand", "moss"]:
		var ts: Dictionary = _tex_sets[sk]
		sm.set_shader_parameter(sk + "_alb", ts["alb"])
		sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
		sm.set_shader_parameter(sk + "_rgh", ts["rgh"])
	if prev_mat != null:
		for pname: String in ["has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims", "has_far_col_tex", "far_col_tex", "far_col_box"]:
			var pv: Variant = prev_mat.get_shader_parameter(pname)
			if pv != null:
				sm.set_shader_parameter(pname, pv)
	return sm


func _scatter_micro_clasts(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4E434D43 + station_id.hash())
	var bufs := {"red_clast": [], "tepui_clast": []}
	for _i: int in range(440):
		var px := (rng.next() * 2.0 - 1.0) * 285.0
		var pz := (rng.next() * 2.0 - 1.0) * 285.0
		var skip := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				skip = true
				break
		if skip:
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.1:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.5)
		if nrm.y < 0.64:
			continue
		var key := "tepui_clast" if (station_id == "benches" and (py > 406.0 or rng.next() < 0.35)) else "red_clast"
		var sc := 0.55 + 0.85 * rng.next()
		(bufs[key] as Array).append(NcFloraAndTraps._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, sc, 0.70))

	var total := 0
	for k: String in bufs.keys():
		var arr: Array = bufs[k]
		if arr.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _detail_meshes[k] as Mesh
		mm.instance_count = arr.size()
		for ii: int in range(arr.size()):
			mm.set_instance_transform(ii, arr[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "NcMicroRelief_" + k
		mmi.multimesh = mm
		_nc_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(
	station_id: String,
	sampler: RefCounted,
	hazard_world: Variant,
	clapjaw_positions: Array
) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0

	var amb_temp := 31.0 if station_id == "canyons" else (34.5 if station_id == "savanna" else (24.0 if station_id == "benches" else 21.0))
	var amb_atm := 1.88 if station_id == "canyons" else (1.86 if station_id == "savanna" else (1.52 if station_id == "benches" else 1.40))
	if hz_set.has_method("provide"):
		hz_set.call("provide", "temperature", func(_pos: Vector3) -> float: return amb_temp)
		hz_set.call("provide", "pressure", func(_pos: Vector3) -> float: return amb_atm)

	var y0 := float(sampler.call("terrain_h", 0.0, 0.0))
	var recs: Array[Dictionary] = []

	# 1. Sub-lethal `clapjaw` 35 cm ankle-pinch snap-trap & `rockbottle` cardiac-sap `poison` hazards across all stations!
	var cj_p: Vector3 = (clapjaw_positions[0] as Vector3) if not clapjaw_positions.is_empty() else Vector3(12.0, y0, 12.0)
	recs.append({"id": "necanyons:clapjaw_ankle_trap", "kind": "trap", "effect": "hold", "danger": 0.46, "dose": 0.25, "at": [cj_p.x, cj_p.y, cj_p.z], "r": 12.0, "h": 3.0})
	recs.append({"id": "necanyons:rockbottle_cardiac_sap", "kind": "poison", "danger": 0.58, "dose": 0.32, "at": [28.0, float(sampler.call("terrain_h", 28.0, -12.0)), -12.0], "r": 16.0, "h": 4.0})

	if station_id == "canyons":
		recs.append({"id": "necanyons:mesa_cliff_fall", "kind": "fall", "danger": 0.92, "dose": 0.65, "at": [0.0, -820.0, -110.0], "r": 85.0, "h": 240.0})
		recs.append({"id": "necanyons:plunge_pool_drown", "kind": "drown", "danger": 0.74, "dose": 0.40, "at": [-52.0, -951.0, -104.0], "r": 24.0, "h": 8.0})
		recs.append({"id": "necanyons:seep_alcove_slip", "kind": "slip", "danger": 0.44, "dose": 0.22, "at": [-18.0, -949.0, -82.0], "r": 26.0, "h": 10.0})
		recs.append({"id": "necanyons:hookstalker_ambush", "kind": "hunter", "danger": 0.68, "dose": 0.38, "at": [-34.0, -950.0, 24.0], "r": 28.0, "h": 8.0})
	elif station_id == "benches":
		recs.append({"id": "necanyons:tepui_unconf_fall", "kind": "fall", "danger": 0.88, "dose": 0.58, "at": [0.0, 408.0, -90.0], "r": 85.0, "h": 120.0})
		recs.append({"id": "necanyons:quartzite_rockfall", "kind": "crush", "danger": 0.66, "dose": 0.36, "at": [22.0, 370.0, -68.0], "r": 28.0, "h": 24.0})
	elif station_id == "savanna":
		recs.append({"id": "necanyons:salt_pan_mirage_slip", "kind": "slip", "danger": 0.42, "dose": 0.22, "at": [-62.0, -1151.0, 46.0], "r": 36.0, "h": 4.0})
		recs.append({"id": "necanyons:wadi_flash_flood", "kind": "drown", "danger": 0.64, "dose": 0.34, "at": [16.0, -1151.0, -16.0], "r": 24.0, "h": 6.0})
		recs.append({"id": "necanyons:savanna_noon_heat", "kind": "hot", "effect": "burn", "danger": 0.48, "dose": 0.24, "at": [0.0, -1150.0, 0.0], "r": 120.0, "h": 12.0})
	else:
		recs.append({"id": "necanyons:fort_kreia_rim_drop", "kind": "fall", "danger": 0.95, "dose": 0.78, "at": [0.0, 1055.0, 74.0], "r": 110.0, "h": 340.0})
		recs.append({"id": "necanyons:oil_seep_fumes", "kind": "gas", "danger": 0.50, "dose": 0.26, "at": [-78.0, 1062.0, -32.0], "r": 18.0, "h": 8.0})

	for r: Dictionary in recs:
		var hid := str(r["id"])
		hz_set.call("add", r)
		_hazard_ids.append(hid)
	return recs.size()
