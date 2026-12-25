extends Node3D
## Godot-Native 1K-PBR Regional Look for Ricochet Peaks (`ringlake`, `notch`, `vents`,
## `glasssheet`, `highbowl`): 12-Crater Secondary-Impact Boreal Archipelago, Inverted Bowl
## Treeline, Radial Shatter-Cone Suevite Tors, Boiling Fumarole Sinter Pools (`>60 C` Bare
## Scald), Glazed `tagamite` Impact-Melt Glass + Meteoritic Fe-Ni-Au Veins, 5 Hollow Erebus
## Rime-Ice Fumarole Chimneys, 19 5-Stage Boreal Flora (`0` Glow), 6 Terrestrial Fauna (`0`
## Hexapods), Boreal-Yuni `62 deg` Snow-Shingle Over-Roofs, *The Skippers* Bandit Toll-Gate +
## Spruce Abatis, 5 Trade Goods & `KHazardWorld` Hazards (`godot/ricochetpeaks/rp_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const RpFloraAndCraters := preload("res://ricochetpeaks/rp_flora_and_craters.gd")
const RpFauna := preload("res://ricochetpeaks/rp_fauna.gd")
const RP_GROUND_SHADER := preload("res://shaders/ricochetpeaks_ground.gdshader")

const STATION_MODES: Dictionary = {
	"ringlake": 0,
	"notch": 1,
	"vents": 2,
	"glasssheet": 3,
	"highbowl": 4,
}

var _rp_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _yuni_kit: Dictionary = {}
var _postapoc_kit: Dictionary = {}
var _tents_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _emerald_pool_mat: ShaderMaterial = null

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "ricochetpeaks"


func _ready() -> void:
	_rp_root = Node3D.new()
	_rp_root.name = "RicochetPeaksRegionPassRoot"
	add_child(_rp_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_yuni_kit)
		KitPbrHydrator.free_kit_dict(_postapoc_kit)
		KitPbrHydrator.free_kit_dict(_tents_kit)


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
	if _fauna != null:
		_fauna.clear_all()
	if _rp_root != null:
		for ch: Node in _rp_root.get_children():
			_rp_root.remove_child(ch)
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
		["suev", "rock.megabreccia"],
		["moss", "bark.mossy"],
		["taga", "ground.obsidian"],
		["sint", "rock.tuff"],
		["crat", "rock.basalt.frostshatter"],
		["snow", "rock.gypsum.bedded"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["suevite_rock"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.46, 0.44, 0.41), 0.85, 0.0, Vector3(0.35, 0.35, 0.35), true)
	_mats["tagamite_glass"] = OhSereneFauna.make_pbr(lib + "ground.obsidian", tf, Color(0.15, 0.17, 0.21), 0.56, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["taenite_metal"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.62, 0.58, 0.50), 0.54, 0.48, Vector3(0.9, 0.9, 0.9), true)
	_mats["sinter_apron"] = OhSereneFauna.make_pbr(lib + "rock.tuff", tf, Color(0.80, 0.76, 0.62), 0.80, 0.0, Vector3(0.40, 0.40, 0.40), true)
	_mats["rime_ice"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.82, 0.88, 0.96), 0.74, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["larch_shingle"] = OhSereneFauna.make_pbr(lib + "bark.pine", tf, Color(0.42, 0.31, 0.21), 0.86, 0.0, Vector3(0.65, 0.65, 0.65), true)
	_mats["cobalt_flux"] = OhSereneFauna.make_pbr(lib + "rock.skarn.banded", tf, Color(0.24, 0.46, 0.76), 0.78, 0.06, Vector3(1.2, 1.2, 1.2), true)

	_emerald_pool_mat = OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.18, 0.58, 0.48),
		OrganicLoft.srgb(0.05, 0.26, 0.24),
		0.07,
		Vector2(0.03, 0.04)
	)
	_mats["water_emerald"] = _emerald_pool_mat

	var mst := StandardMaterial3D.new()
	mst.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mst.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mst.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mst.vertex_color_use_as_albedo = true
	mst.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mst.billboard_keep_scale = true
	mst.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	mst.albedo_color = Color(0.90, 0.94, 0.98, 0.38)
	mst.roughness = 0.95
	mst.emission_enabled = false
	_mats["steam_mist"] = mst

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

	_yuni_kit = KitPbrHydrator.load_hydrated_kit("yuni", repo, tf, _kit_mat_cache)
	_postapoc_kit = KitPbrHydrator.load_hydrated_kit("post-apoc", repo, tf, _kit_mat_cache)
	_tents_kit = KitPbrHydrator.load_hydrated_kit("tents", repo, tf, _kit_mat_cache)
	_flora_protos = RpFloraAndCraters.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["suevite_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.84, 0.34, 0.68), 0.16, _mats["suevite_rock"] as Material, 3011, 14, 10)
	_detail_meshes["tagamite_shard"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 0.24, 0.62), 0.12, _mats["tagamite_glass"] as Material, 3029, 12, 8)

	_fauna = RpFauna.new()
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
	var lf_stats := RpFloraAndCraters.build_landforms_culture_and_trade(
		_rp_root, station_id, sampler, _mats, _yuni_kit, _postapoc_kit, _tents_kit, avoid_2d
	)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := RpFloraAndCraters.scatter_station_flora(_rp_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_rp_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"shatter_tors": int(lf_stats["shatter_tors"]),
		"fumarole_pools": int(lf_stats["fumarole_pools"]),
		"erebus_chimneys": int(lf_stats["erebus_chimneys"]),
		"feni_veins": int(lf_stats["feni_veins"]),
		"snow_overroofs": int(lf_stats["snow_overroofs"]),
		"abatis_built": int(lf_stats["abatis_built"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"census": lf_stats.get("census", {}),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"inverted_hollow_trees": int(fl_stats["inverted_hollow_trees"]),
		"nickel_on_veins": int(fl_stats["nickel_on_veins"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
	}
	print("rp_region_look (ricochetpeaks/%s): %d tors, %d pools, %d chimneys, %d veins, %d flora (%d sp), %d fauna, %d buildings (%d snowroofs), %d trade, %d hazards" % [
		station_id, int(last_stats["shatter_tors"]), int(last_stats["fumarole_pools"]), int(last_stats["erebus_chimneys"]),
		int(last_stats["feni_veins"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["buildings_placed"]), int(last_stats["snow_overroofs"]),
		int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> int:
	var upgraded := 0
	var sh_col := OrganicLoft.srgb(0.18, 0.54, 0.46) if station_id == "vents" else OrganicLoft.srgb(0.14, 0.42, 0.56)
	var dp_col := OrganicLoft.srgb(0.05, 0.24, 0.22) if station_id == "vents" else OrganicLoft.srgb(0.04, 0.16, 0.30)
	var wmat := OrganicLoft.make_depth_feathered_water_material(sh_col, dp_col, 0.08, Vector2(0.03, 0.04))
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
			sm.shader = RP_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["suev", "moss", "taga", "sint", "crat", "snow"]:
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
	var rng := KRand.Stream.new(0x5250434C + station_id.hash())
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
		var xf := RpFloraAndCraters._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.75 * rng.next(), 0.7)
		if rng.next() < (0.72 if station_id == "glasssheet" else 0.24):
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["suevite_clast", xforms_a], ["tagamite_shard", xforms_b]]:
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
		mmi.name = "RpMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_rp_root.add_child(mmi)
		total += arr.size()
	return total


## the station's hazards, in the set's own frame. A record's `at` is the page's point taken through this look's transform
## into the set's parent (the identity on the station page; in an open world the look stands at the station's drawn
## point, moved by its dy, and the set lives under the scene's floating-origin anchor: se_basins_open.gd). Every record
## carries its shape (KHazard.shape reads `shape`, not a `radius`): a cylinder over the ground, its foot 2 m under it
func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var n0 := _hazard_ids.size()
	match station_id:
		"ringlake":
			_hz(hz_set, "rp_ringlake_cold_hollow", Vector3(0.0, 3251.0, 72.0), "cold", 85.0, 0.25)
			_hz(hz_set, "rp_ringlake_drown", Vector3(0.0, 3250.0, 86.0), "drown", 65.0, 0.50, 6.0)
		"notch":
			var ny := float(sampler.call("terrain_h", 0.0, 6.0))
			_hz(hz_set, "rp_notch_skipper_ambush", Vector3(0.0, ny, 6.0), "hunter", 38.0, 0.55)
			_hz(hz_set, "rp_notch_cold_venturi", Vector3(0.0, ny + 1.0, 0.0), "cold", 62.0, 0.30)
		"vents":
			for vi: int in range(3):
				var vp: Array = RpFloraAndCraters.VENTS_POOLS[vi]
				var vy := float(sampler.call("terrain_h", float(vp[0]), float(vp[1])))
				_hz(hz_set, "rp_vents_scald_%d" % vi, Vector3(float(vp[0]), vy, float(vp[1])), "heat", float(vp[3]), 0.65)
			# the H2S pools in the hollow: from 1.5 m under its floor to 5 m over it
			var gy := float(sampler.call("terrain_h", -26.0, -14.0))
			_hz(hz_set, "rp_vents_h2s_gas", Vector3(-26.0, gy + 0.5, -14.0), "gas", 18.0, 0.45, 6.5)
		"glasssheet":
			var gy2 := float(sampler.call("terrain_h", 8.0, -6.0))
			_hz(hz_set, "rp_glass_slip", Vector3(8.0, gy2, -6.0), "slip", 58.0, 0.35)
		"highbowl":
			var by := float(sampler.call("terrain_h", 0.0, 0.0))
			_hz(hz_set, "rp_highbowl_hypothermia", Vector3(0.0, by, 0.0), "cold", 180.0, 0.65, 80.0)
			var cy := float(sampler.call("terrain_h", -18.0, -16.0))
			_hz(hz_set, "rp_highbowl_fumarole_gas", Vector3(-18.0, cy, -16.0), "gas", 14.0, 0.40, 12.0)
			# the thin, cold air is the station page's whole world; an open world's set holds every station's records, and
			# a field there would be the whole region's air, so the open world (whose sampler carries its region) takes none
			if hz_set.has_method("provide") and not ("region" in sampler):
				hz_set.call("provide", "pressure", func(_p: Vector3, _t: float) -> float: return 0.82)
				hz_set.call("provide", "temperature", func(_p: Vector3, _t: float) -> float: return -12.5)
	return _hazard_ids.size() - n0


## one cylinder record at a page point (its foot 2 m under `at`, `h` metres tall), into the set's frame
func _hz(hz_set: Variant, id: String, at: Vector3, kind: String, r: float, dose: float, h: float = 20.0) -> void:
	var p := at - Vector3(0.0, 2.0, 0.0)
	var hs := hz_set as Node3D
	if hs != null and hs.is_inside_tree() and is_inside_tree():
		p = hs.to_local(to_global(p))
	hz_set.call("add", KHazard.record(id, p, {"kind": kind, "dose": dose, "shape": {"type": "cyl", "r": r, "h": h}}))
	_hazard_ids.append(id)


func _sync_clock() -> void:
	var host := get_parent()
	var hr := 14.4
	if host != null and host.get("current_hour") != null:
		hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.08) / 0.24, 0.0, 1.0)
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if _emerald_pool_mat != null:
		_emerald_pool_mat.set_shader_parameter("night_k", night_k)


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.tick(delta)
