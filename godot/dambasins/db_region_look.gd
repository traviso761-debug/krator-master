extends Node3D
## Godot-Native 1K-PBR Regional Look for Dam Basins (`port` [strictly `0` water!],
## `graveyard` [strictly `0` water!], `east`): Drained Pre-Breach Lakebed, +640 m Calcite
## Bathtub Ring, High-and-Dry Concrete Harbor Quays on Exposed Pilings & Gantry Cranes,
## Sheared Rebar-Bristling Gravity-Dam Abutments, Procedural 1K-PBR Rusted Steel Ship Hulks
## (`0` LFS `port-ships.glb`!), 16 5-Stage Flora (`0` Glow), 6 Fauna, 5 Trade Goods &
## `KHazardWorld` Hazards (`godot/dambasins/db_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const DbWrecksAndFlora := preload("res://dambasins/db_wrecks_and_flora.gd")
const DbFauna := preload("res://dambasins/db_fauna.gd")
const DB_GROUND_SHADER := preload("res://shaders/dambasins_ground.gdshader")

const STATION_MODES: Dictionary = {
	"port": 0,
	"graveyard": 1,
	"east": 2,
}

var _db_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _postapoc_kit: Dictionary = {}
var _tents_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "dambasins"


func _ready() -> void:
	_db_root = Node3D.new()
	_db_root.name = "DamBasinsRegionPassRoot"
	add_child(_db_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_postapoc_kit)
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
	if _fauna != null:
		_fauna.clear_all()
	if _db_root != null:
		for ch: Node in _db_root.get_children():
			_db_root.remove_child(ch)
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
		["silt", "rock.loess"],
		["calc", "rock.gypsum.bedded"],
		["rust", "rock.laterite"],
		["conc", "rock.megabreccia"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["concrete_slab"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.58, 0.56, 0.52), 0.86, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["hull_rust"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.25, 0.14), 0.80, 0.24, Vector3(0.48, 0.48, 0.48), true)
	_mats["dark_steel"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.32, 0.34, 0.37), 0.64, 0.38, Vector3(0.55, 0.55, 0.55), true)
	_mats["calcite_tufa"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.84, 0.82, 0.76), 0.82, 0.0, Vector3(0.45, 0.45, 0.45), true)
	_mats["bronze_prop"] = OhSereneFauna.make_pbr(lib + "metal.copper.mantra", tf, Color(0.68, 0.48, 0.26), 0.56, 0.38, Vector3(1.1, 1.1, 1.1), true)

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

	_postapoc_kit = KitPbrHydrator.load_hydrated_kit("post-apoc", repo, tf, _kit_mat_cache)
	_tents_kit = KitPbrHydrator.load_hydrated_kit("tents", repo, tf, _kit_mat_cache)
	_flora_protos = DbWrecksAndFlora.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["concrete_chunk"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.88, 0.34, 0.68), 0.14, _mats["concrete_slab"] as Material, 5411, 14, 10)
	_detail_meshes["rusted_flotsam"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.95, 0.26, 0.58), 0.10, _mats["hull_rust"] as Material, 5429, 12, 8)

	_fauna = DbFauna.new()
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
	var bind_res := _bind_ground_and_water(station_id, mode, world_root, far_root, sampler)

	var avoid_2d: Array = []
	var lf_stats := DbWrecksAndFlora.build_landforms_wrecks_and_salvage(
		_db_root, station_id, sampler, _mats, _postapoc_kit, _tents_kit, avoid_2d
	)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := DbWrecksAndFlora.scatter_station_flora(_db_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_db_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": int(bind_res["upgraded"]),
		"water_meshes_visible": int(bind_res["water_visible"]),
		"micro_clasts": micro_clasts,
		"wrecks_built": int(lf_stats["wrecks_built"]),
		"quays_built": int(lf_stats["quays_built"]),
		"dam_stubs": int(lf_stats["dam_stubs"]),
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
	print("db_region_look (dambasins/%s): %d water_vis, %d wrecks, %d quays, %d dam_stubs, %d flora (%d sp), %d fauna (%d hex), %d camps, %d trade, %d hazards" % [
		station_id, int(last_stats["water_meshes_visible"]), int(last_stats["wrecks_built"]), int(last_stats["quays_built"]),
		int(last_stats["dam_stubs"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]), int(last_stats["buildings_placed"]),
		int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> Dictionary:
	var upgraded := 0
	var water_visible := 0
	var must_be_dry := station_id in ["port", "graveyard"]
	var wmat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.18, 0.38, 0.32),
		OrganicLoft.srgb(0.06, 0.18, 0.16),
		0.06,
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
				if must_be_dry:
					mi.visible = false
				else:
					mi.material_override = wmat
					if mi.visible:
						water_visible += 1
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = DB_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["silt", "calc", "rust", "conc", "moss"]:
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
	return {"upgraded": upgraded, "water_visible": water_visible}


func _scatter_micro_relief(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4442434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	for _i: int in range(460):
		var px := (rng.next() * 2.0 - 1.0) * 255.0
		var pz := (rng.next() * 2.0 - 1.0) * 255.0
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.12:
			continue
		var bad := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.65:
				bad = true
				break
		if bad:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		if nrm.y < 0.62:
			continue
		var xf := DbWrecksAndFlora._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.75 * rng.next(), 0.7)
		if rng.next() < 0.42:
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["concrete_chunk", xforms_a], ["rusted_flotsam", xforms_b]]:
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
		mmi.name = "DbMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_db_root.add_child(mmi)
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
		"port":
			var y1 := float(sampler.call("terrain_h", -8.0, 8.0))
			var id1 := "db_port_caustic_lakebed_dust"
			hz_set.call("add", KHazard.record(id1, [0.0, y1, 0.0], {"kind": "acid", "radius": 58.0, "dose": 0.40}))
			_hazard_ids.append(id1)
			var id2 := "db_port_rusted_hull_thorn"
			hz_set.call("add", KHazard.record(id2, [-8.0, y1, 8.0], {"kind": "thorn", "radius": 24.0, "dose": 0.35}))
			_hazard_ids.append(id2)
			added = 2
		"graveyard":
			var y2 := float(sampler.call("terrain_h", 0.0, 0.0))
			var id3 := "db_graveyard_rebar_thorn"
			hz_set.call("add", KHazard.record(id3, [0.0, y2, 0.0], {"kind": "thorn", "radius": 62.0, "dose": 0.50}))
			_hazard_ids.append(id3)
			var id4 := "db_graveyard_crush"
			hz_set.call("add", KHazard.record(id4, [-68.0, y2, -34.0], {"kind": "crush", "radius": 26.0, "dose": 0.55}))
			_hazard_ids.append(id4)
			added = 2
		_:
			var y3 := float(sampler.call("terrain_h", -18.0, 4.0))
			var id5 := "db_east_rust_thorn"
			hz_set.call("add", KHazard.record(id5, [-18.0, y3, 4.0], {"kind": "thorn", "radius": 28.0, "dose": 0.30}))
			_hazard_ids.append(id5)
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
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.tick(delta)
