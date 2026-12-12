extends Node3D
## Godot-Native 1K-PBR Regional Look for Channeled Scablands & Floodlands (`coulee`, `highline`,
## `highline-nw` — Scale-Model `floodzone`):
##   - 107 m Horseshoe Dry Falls Plucked Columnar Ti-Basalt Fossil Cataract (`0` waterfall!),
##     Emerald Plunge Tarn, Kolk Potholes, Teardrop Palouse-Loess Islands, Rebar-Studded
##     Dam-Concrete Erratics & Hero Walkable `9x8x7 m` Hollow Amethyst-Druse Geode Cavern (`coulee`)
##   - +834 m Megaflood High-Water Wrack Line, Touchet Rhythmites, Giant Current Ripples &
##     5 Stranded `27-67 m` `DBW` Rusted Steel Working Craft (`highline`)
##   - +834 m Flood-Scoured NW Basalt Strait, Even-Aged Post-Flood Pioneer Birch/Alder/Willow
##     Cohort (`0` Stage-4 Snags Below +834 m!) & Negative-Paired Nocturnal Violet `glowwillow`
##     Blossoms (`0` Glow by Day, Active Violet Blossom Glow + `OmniLight3D`s at Night on
##     `highline-nw` ONLY!) (`godot/scablands/sc_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const ScFloraAndCataracts := preload("res://scablands/sc_flora_and_cataracts.gd")
const ScFauna := preload("res://scablands/sc_fauna.gd")
const SC_GROUND_SHADER := preload("res://shaders/scablands_ground.gdshader")

const STATION_MODES: Dictionary = {
	"coulee": 0,
	"highline": 1,
	"highline-nw": 2,
}

var _sc_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _postapoc_kit: Dictionary = {}
var _nomad_kit: Dictionary = {}
var _tents_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _glowwillow_calyx_mat: StandardMaterial3D = null
var _glowwillow_lights: Array[OmniLight3D] = []

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var _last_night_k: float = 0.0
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "scablands"


func _ready() -> void:
	_sc_root = Node3D.new()
	_sc_root.name = "ScablandsRegionPassRoot"
	add_child(_sc_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_postapoc_kit)
		KitPbrHydrator.free_kit_dict(_nomad_kit)
		KitPbrHydrator.free_kit_dict(_tents_kit)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mat = null
	_glowwillow_lights.clear()
	if _fauna != null:
		_fauna.clear_all()
	if _sc_root != null:
		for ch: Node in _sc_root.get_children():
			_sc_root.remove_child(ch)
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
		["basa", "rock.basalt.titanium"],
		["flow", "rock.basalt.flowbanded"],
		["loes", "rock.loess"],
		["grav", "rock.megabreccia"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["ti_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.titanium", tf, Color(0.24, 0.25, 0.29), 0.84, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["concrete_slab"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.60, 0.58, 0.54), 0.86, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["hull_rust"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.25, 0.14), 0.80, 0.24, Vector3(0.48, 0.48, 0.48), true)
	_mats["dark_steel"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.32, 0.34, 0.37), 0.64, 0.38, Vector3(0.55, 0.55, 0.55), true)
	_mats["loess_silt"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.68, 0.58, 0.44), 0.88, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["amethyst_druse"] = OhSereneFauna.make_pbr(lib + "mineral.opal.matrix", tf, Color(0.54, 0.30, 0.78), 0.54, 0.06, Vector3(1.15, 1.15, 1.15), true)
	_mats["celestine_druse"] = OhSereneFauna.make_pbr(lib + "mineral.opal.matrix", tf, Color(0.44, 0.68, 0.90), 0.54, 0.06, Vector3(1.15, 1.15, 1.15), true)

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.vertex_color_is_srgb = true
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

	# Dedicated negative-paired nocturnal violet `glowwillow` calyx material (`0` glow by day, active at night on `highline-nw` ONLY!)
	_glowwillow_calyx_mat = StandardMaterial3D.new()
	_glowwillow_calyx_mat.vertex_color_use_as_albedo = true
	_glowwillow_calyx_mat.vertex_color_is_srgb = true
	_glowwillow_calyx_mat.albedo_color = Color(0.70, 0.46, 0.96)
	_glowwillow_calyx_mat.roughness = 0.72
	_glowwillow_calyx_mat.metallic = 0.0
	_glowwillow_calyx_mat.metallic_specular = 0.12
	_glowwillow_calyx_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glowwillow_calyx_mat.clearcoat_enabled = false
	_glowwillow_calyx_mat.emission_enabled = false
	_glowwillow_calyx_mat.emission = Color(0.62, 0.36, 0.92)
	_glowwillow_calyx_mat.emission_energy_multiplier = 0.0

	_postapoc_kit = KitPbrHydrator.load_hydrated_kit("post-apoc", repo, tf, _kit_mat_cache)
	_nomad_kit = KitPbrHydrator.load_hydrated_kit("desert-nomads", repo, tf, _kit_mat_cache)
	_tents_kit = KitPbrHydrator.load_hydrated_kit("tents", repo, tf, _kit_mat_cache)

	_flora_protos = ScFloraAndCataracts.build_flora_prototypes(_mats["flora_vcol"] as Material, _glowwillow_calyx_mat)
	_detail_meshes["basalt_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.84, 0.34, 0.66), 0.14, _mats["ti_basalt"] as Material, 6511, 14, 10)
	_detail_meshes["gcr_cobble"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.62, 0.28, 0.52), 0.18, _mats["concrete_slab"] as Material, 6529, 12, 8)

	_fauna = ScFauna.new()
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
	var lichen_mesh: Mesh = (_flora_protos["rebarlichen"] as Array)[3] as Mesh
	var lf_stats := ScFloraAndCataracts.build_landforms_wrecks_and_camps(
		_sc_root, station_id, sampler, _mats, lichen_mesh,
		_postapoc_kit, _nomad_kit, _tents_kit, avoid_2d
	)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := ScFloraAndCataracts.scatter_station_flora(
		_sc_root, station_id, sampler, _flora_protos, avoid_2d, _glowwillow_lights
	)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_sc_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": ground_upgraded,
		"micro_clasts": micro_clasts,
		"erratics_built": int(lf_stats["erratics_built"]),
		"geodes_built": int(lf_stats["geodes_built"]),
		"walkable_geode": int(lf_stats["walkable_geode"]),
		"wrecks_built": int(lf_stats["wrecks_built"]),
		"kolk_rims": int(lf_stats["kolk_rims"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"sub_834_stage4_violations": int(fl_stats["sub_834_stage4_violations"]),
		"glowwillow_lights": _glowwillow_lights.size(),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
	}
	print("sc_region_look (scablands/%s): %d erratics, %d geodes (%d walkable), %d wrecks, %d flora (%d sp, %d sub834_s4_viol), %d fauna (%d hex), %d camps, %d trade, %d hazards" % [
		station_id, int(last_stats["erratics_built"]), int(last_stats["geodes_built"]), int(last_stats["walkable_geode"]),
		int(last_stats["wrecks_built"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["sub_834_stage4_violations"]), int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]),
		int(last_stats["buildings_placed"]), int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _make_water_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;
uniform vec3 deep_col : source_color = vec3(0.05, 0.22, 0.21);
uniform vec3 shal_col : source_color = vec3(0.11, 0.36, 0.32);
uniform float night_k = 0.0;
varying vec3 v_wp;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float w1 = sin(v_wp.x * 0.62 + TIME * 1.15) * cos(v_wp.z * 0.54 - TIME * 0.90);
	float w2 = sin((v_wp.x - v_wp.z) * 1.05 - TIME * 1.45);
	vec3 n_ws = normalize(vec3(0.04 * (w1 + 0.5 * w2), 1.0, 0.04 * (w2 - 0.5 * w1)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_ws, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(deep_col, shal_col, 0.34 + 0.30 * fres) * mix(1.0, 0.35, night_k);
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
	_water_mat = _make_water_shader_mat()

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
				mi.material_override = _water_mat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, _water_mat)
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = SC_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["basa", "flow", "loes", "grav", "moss"]:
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
	var rng := KRand.Stream.new(0x5343434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	for _i: int in range(520):
		var px := (rng.next() * 2.0 - 1.0) * 255.0
		var pz := (rng.next() * 2.0 - 1.0) * 255.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.14:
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
		var xf := ScFloraAndCataracts._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.80 * rng.next(), 0.7)
		if rng.next() < (0.72 if station_id == "highline" else 0.30):
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["basalt_clast", xforms_a], ["gcr_cobble", xforms_b]]:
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
		mmi.name = "ScMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_sc_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0
	match station_id:
		"coulee":
			var y_lip := float(sampler.call("terrain_h", 0.0, -96.0))
			var id1 := "sc_coulee_dry_falls_107m"
			hz_set.call("add", KHazard.record(id1, [0.0, y_lip, -96.0], {"kind": "fall", "radius": 84.0, "dose": 0.90}))
			_hazard_ids.append(id1)
			var y_lk := float(sampler.call("terrain_h", 0.0, -24.0))
			var id2 := "sc_coulee_kolk_plunge_lake"
			hz_set.call("add", KHazard.record(id2, [0.0, y_lk, -24.0], {"kind": "drown", "radius": 44.0, "dose": 0.65}))
			_hazard_ids.append(id2)
			var id3 := "sc_coulee_rebar_thorn"
			hz_set.call("add", KHazard.record(id3, [-8.0, float(sampler.call("terrain_h", -8.0, 56.0)), 56.0], {"kind": "thorn", "radius": 36.0, "dose": 0.35}))
			_hazard_ids.append(id3)
			added = 3
		"highline":
			var id4 := "sc_highline_wrack_steel_thorn"
			hz_set.call("add", KHazard.record(id4, [0.0, float(sampler.call("terrain_h", 0.0, -16.0)), -16.0], {"kind": "thorn", "radius": 68.0, "dose": 0.40}))
			_hazard_ids.append(id4)
			added = 1
		_:
			var id5 := "sc_highline_nw_strait_drown"
			hz_set.call("add", KHazard.record(id5, [0.0, float(sampler.call("terrain_h", 0.0, 0.0)), 0.0], {"kind": "drown", "radius": 36.0, "dose": 0.55}))
			_hazard_ids.append(id5)
			var id6 := "sc_highline_nw_rebar_thorn"
			hz_set.call("add", KHazard.record(id6, [24.0, float(sampler.call("terrain_h", 24.0, 22.0)), 22.0], {"kind": "thorn", "radius": 32.0, "dose": 0.30}))
			_hazard_ids.append(id6)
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
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.08) / 0.24, 0.0, 1.0)
	_last_night_k = night_k
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)

	# Negative-paired bioluminescence rule: ONLY `glowwillow` calyxes on `highline-nw` glow violet at night!
	var active_glow := night_k if _active_station == "highline-nw" else 0.0
	if _glowwillow_calyx_mat != null:
		_glowwillow_calyx_mat.emission_enabled = active_glow > 0.02
		_glowwillow_calyx_mat.emission_energy_multiplier = 1.65 * active_glow
	for omni: OmniLight3D in _glowwillow_lights:
		if omni != null and is_instance_valid(omni):
			omni.visible = active_glow > 0.02
			omni.light_energy = 1.15 * active_glow


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_sync_clock()
	if _fauna != null and _active_sampler != null:
		_fauna.step_fauna(delta, _active_sampler)
