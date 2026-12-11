extends Node3D
## Godot-Native 1K-PBR Regional Look for N Semiarid — The Walking Steppe (`steppe`,
## `high`, `strandlines`): Wind-Spinning `trumpet` 8-Vane Rotor Bells, Negative-Paired
## Nocturnal Amber-Gold `lantern` Drift Bulbs (`steppe` ONLY — `0` Glow by Day, `0` Glow on
## `high`/`strandlines`, `0` Glow on `window`!), 18+ Dead-Level Evaporite Strandlines,
## South-Aspect Snowbed Exclusion (`0` Plants on Snow), 29 5-Stage Flora, 8 Fauna, Hydrated
## `desert-nomads.glb` Camps, 5 Trade Goods & `KHazardWorld` Alkali Dust Hazards
## (`godot/nsemiarid/ns_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const NsFloraAndSteppe := preload("res://nsemiarid/ns_flora_and_steppe.gd")
const NsFauna := preload("res://nsemiarid/ns_fauna.gd")
const NS_GROUND_SHADER := preload("res://shaders/nsemiarid_ground.gdshader")

const STATION_MODES: Dictionary = {
	"steppe": 0,
	"high": 1,
	"strandlines": 2,
}

var _ns_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _nomads_kit: Dictionary = {}
var _tents_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _lantern_bulb_mat: StandardMaterial3D = null
var _rotors: Array[Node3D] = []
var _drift_lanterns: Array[Dictionary] = []
var _lantern_lights: Array[OmniLight3D] = []
var _clock_t: float = 0.0
var _last_night_k: float = 0.0

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "nsemiarid"


func _ready() -> void:
	_ns_root = Node3D.new()
	_ns_root.name = "NSemiaridRegionPassRoot"
	add_child(_ns_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_nomads_kit)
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
	_rotors.clear()
	_drift_lanterns.clear()
	_lantern_lights.clear()
	_water_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _ns_root != null:
		for ch: Node in _ns_root.get_children():
			_ns_root.remove_child(ch)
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
		["loes", "rock.loess"],
		["evap", "rock.gypsum.bedded"],
		["turf", "bark.mossy"],
		["grav", "rock.basalt.frostshatter"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["steppe_rock"] = OhSereneFauna.make_pbr(lib + "rock.basalt.frostshatter", tf, Color(0.42, 0.39, 0.35), 0.86, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["selenite_gypsum"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.84, 0.82, 0.76), 0.74, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["rose_potash"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.80, 0.52, 0.50), 0.78, 0.0, Vector3(0.85, 0.85, 0.85), true)
	_mats["saxaul_char"] = OhSereneFauna.make_pbr(lib + "bark.char", tf, Color(0.22, 0.20, 0.19), 0.88, 0.0, Vector3(0.95, 0.95, 0.95), true)
	_mats["pistachio_wood"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.56, 0.44, 0.28), 0.85, 0.0, Vector3(0.95, 0.95, 0.95), true)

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

	# Dedicated nocturnal-only amber-gold `[0.94, 0.82, 0.44]` `lantern` bulb material (`steppe` ONLY!)
	_lantern_bulb_mat = OhSereneFauna.make_pbr(lib + "bark.lichen", tf, Color(0.86, 0.72, 0.36), 0.76, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_lantern_bulb_mat.emission_enabled = false
	_lantern_bulb_mat.emission = Color(0.94, 0.82, 0.44)
	_lantern_bulb_mat.emission_energy_multiplier = 0.0
	_lantern_bulb_mat.clearcoat_enabled = false
	_mats["lantern_bulb"] = _lantern_bulb_mat

	_nomads_kit = KitPbrHydrator.load_hydrated_kit("desert-nomads", repo, tf, _kit_mat_cache)
	_tents_kit = KitPbrHydrator.load_hydrated_kit("tents", repo, tf, _kit_mat_cache)
	_flora_protos = NsFloraAndSteppe.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["steppe_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.82, 0.28, 0.64), 0.16, _mats["steppe_rock"] as Material, 5011, 14, 10)
	_detail_meshes["aragonite_crust"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.90, 0.18, 0.72), 0.14, _mats["selenite_gypsum"] as Material, 5029, 12, 8)

	_fauna = NsFauna.new()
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
	var lf_stats := NsFloraAndSteppe.build_landforms_rotors_lanterns_and_camps(
		_ns_root, station_id, sampler, _mats, _nomads_kit, _tents_kit, avoid_2d
	)
	_rotors = lf_stats["rotors"]
	_drift_lanterns = lf_stats["drift_lanterns"]
	_lantern_lights = lf_stats["lantern_lights"]

	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := NsFloraAndSteppe.scatter_station_flora(_ns_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_ns_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"rotors_placed": _rotors.size(),
		"lantern_bulbs": _drift_lanterns.size(),
		"lantern_lights": _lantern_lights.size(),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"snowbed_violations": int(fl_stats["snowbed_violations"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
	}
	print("ns_region_look (nsemiarid/%s): %d rotors, %d lanterns, %d flora (%d sp), %d fauna (%d hex), %d camps, %d trade, %d hazards" % [
		station_id, _rotors.size(), _drift_lanterns.size(), int(last_stats["total_flora"]),
		int(last_stats["species_present"]), int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]),
		int(last_stats["buildings_placed"]), int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(_station_id: String, mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> int:
	var upgraded := 0
	var wmat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.46, 0.34, 0.36),
		OrganicLoft.srgb(0.24, 0.16, 0.20),
		0.05,
		Vector2(0.02, 0.02)
	)
	_water_mat = wmat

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
			sm.shader = NS_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["loes", "evap", "turf", "grav"]:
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
	var rng := KRand.Stream.new(0x4E53434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	for _i: int in range(480):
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
		var xf := NsFloraAndSteppe._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.75 * rng.next(), 0.7)
		if rng.next() < (0.75 if station_id == "strandlines" else 0.25):
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["steppe_clast", xforms_a], ["aragonite_crust", xforms_b]]:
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
		mmi.name = "NsMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_ns_root.add_child(mmi)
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
		"steppe":
			var id1 := "ns_steppe_alkali_dust"
			var y1 := float(sampler.call("terrain_h", -28.0, 18.0))
			hz_set.call("add", KHazard.record(id1, [-28.0, y1, 18.0], {"kind": "gas", "radius": 52.0, "dose": 0.35}))
			_hazard_ids.append(id1)
			var id2 := "ns_steppe_hitcher_thorn"
			hz_set.call("add", KHazard.record(id2, [12.0, y1, 24.0], {"kind": "thorn", "radius": 24.0, "dose": 0.25}))
			_hazard_ids.append(id2)
			added = 2
		"high":
			var id3 := "ns_high_steppe_cold"
			var y3 := float(sampler.call("terrain_h", 0.0, 0.0))
			hz_set.call("add", KHazard.record(id3, [0.0, y3, 0.0], {"kind": "cold", "radius": 65.0, "dose": 0.25}))
			_hazard_ids.append(id3)
			added = 1
		_:
			var id4 := "ns_strandlines_caustic_borate_dust"
			var y4 := float(sampler.call("terrain_h", 0.0, 0.0))
			hz_set.call("add", KHazard.record(id4, [0.0, y4, 0.0], {"kind": "acid", "radius": 68.0, "dose": 0.50}))
			_hazard_ids.append(id4)
			added = 1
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

	# Negative-paired bioluminescence rule: ONLY `lantern` on `steppe` glows at night!
	var active_glow := night_k if _active_station == "steppe" else 0.0
	if _lantern_bulb_mat != null:
		_lantern_bulb_mat.emission_enabled = active_glow > 0.02
		_lantern_bulb_mat.emission_energy_multiplier = 1.75 * active_glow
	for omni: OmniLight3D in _lantern_lights:
		if omni != null and is_instance_valid(omni):
			omni.visible = active_glow > 0.02
			omni.light_energy = 1.25 * active_glow


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_clock_t += delta
	_sync_clock()
	# Spin 8-vane `trumpet` rotor bells in the steppe wind!
	for ri: int in range(_rotors.size()):
		var rot := _rotors[ri]
		if rot != null and is_instance_valid(rot):
			rot.rotation.z += delta * (3.6 + float(ri % 4) * 0.65)
	# Detached night-drifting `lantern` bulbs float gently upward in calm night air on `steppe`!
	if _active_station == "steppe":
		for rec: Dictionary in _drift_lanterns:
			var nd := rec["node"] as Node3D
			if nd == null or not is_instance_valid(nd):
				continue
			var bp: Vector3 = rec["base"]
			var ph := float(rec["ph"])
			var lift := (2.8 * _last_night_k + 0.45 * sin(_clock_t * 1.3 + ph)) if bool(rec["detached"]) else (0.12 * sin(_clock_t * 1.8 + ph))
			var sway := (0.65 * sin(_clock_t * 0.7 + ph)) * _last_night_k if bool(rec["detached"]) else 0.0
			nd.position = bp + Vector3(sway, lift, sway * 0.6)
	if _fauna != null:
		_fauna.tick(delta)
