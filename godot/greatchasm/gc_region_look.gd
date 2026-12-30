extends Node3D
## Godot-Native 1K-PBR Regional Look for Great Chasm (`sill`, `bench`, `deep`, `headwall`, `eastrim`):
## 12.8 km-Deep Bone-Dry Failed-Rift Graben (**STRICTLY `0` Natural Surface Rivers, Lakes, or Springs**;
## **ONLY** the Yuni Qanat-Fed Dressed-Stone Cistern on `sill`!), Dual-Culture Sill Trade Post
## ("The Deppo" — Yuni West Caravanserai + 6-Shaft Qanat Chain vs Coyote East Half Separated by
## 7 `cy_boundary_stone#0`), -1,180 m Komatiite/Obsidian Furnace Floor + 3 Dry White `CO2` Salt
## Hollows + 5.7 m 6-Limbed `halite_sifter`s on `deep`, Back-Tilted Headwall Chaos Gem Mesas,
## +6,850 m Split Amethyst Geodes on `eastrim`, 18 5-Stage Flora (`0` Bioluminescence), 5 Trade Goods
## & `KHazardWorld` Hazards (`godot/greatchasm/gc_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const GcFloraAndLandforms := preload("res://greatchasm/gc_flora_and_landforms.gd")
const GcFauna := preload("res://greatchasm/gc_fauna.gd")
const GREATCHASM_GROUND_SHADER := preload("res://shaders/greatchasm_ground.gdshader")

const STATION_MODES: Dictionary = {
	"sill": 0,
	"bench": 1,
	"deep": 2,
	"headwall": 3,
	"eastrim": 4,
}

var _gc_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _kits: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _cistern_water_mat: ShaderMaterial = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "greatchasm"


func _ready() -> void:
	_gc_root = Node3D.new()
	_gc_root.name = "GreatChasmRegionPassRoot"
	add_child(_gc_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for kd: Variant in _kits.values():
			if kd is Dictionary:
				KitPbrHydrator.free_kit_dict(kd as Dictionary)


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
	_cistern_water_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _gc_root != null:
		for ch: Node in _gc_root.get_children():
			_gc_root.remove_child(ch)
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
		["basalt", "rock.basalt.flowbanded"],
		["obsid", "ground.obsidian"],
		["salt", "ground.salt"],
		["rego", "rock.loess"],
		["ochre", "rock.sandstone.navajo"],
		["frost", "rock.basalt.frostshatter"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	# the set is already basalt-dark (its albedo 0.11 linear): a tint of 0.24 (0.05 linear) over it drew the dikes, cistern and stones near-black
	_mats["flood_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.flowbanded", tf, Color(0.9, 0.9, 0.93), 0.85, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["obsidian_crust"] = OhSereneFauna.make_pbr(lib + "ground.obsidian", tf, Color(0.14, 0.15, 0.18), 0.58, 0.06, Vector3(0.42, 0.42, 0.42), true)
	_mats["komatiite"] = OhSereneFauna.make_pbr(lib + "ground.komatiite.pavement", tf, Color(0.78, 0.80, 0.80), 0.86, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["arid_loess"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.62, 0.50, 0.38), 0.88, 0.0, Vector3(0.45, 0.45, 0.45), true)
	_mats["ochre_cap"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.navajo", tf, Color(0.76, 0.52, 0.26), 0.86, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["trade_emerald"] = OhSereneFauna.make_pbr(lib + "mineral.quartz.smoky", tf, Color(0.14, 0.62, 0.34), 0.54, 0.08, Vector3(1.4, 1.4, 1.4), true)
	_mats["trade_turquoise"] = OhSereneFauna.make_pbr(lib + "rock.limestone.opal", tf, Color(0.20, 0.68, 0.68), 0.60, 0.04, Vector3(1.4, 1.4, 1.4), true)

	var am_m := OhSereneFauna.make_pbr(lib + "mineral.quartz.smoky", tf, Color(0.78, 0.54, 0.96), 0.50, 0.08, Vector3(1.8, 1.8, 1.8), false)
	am_m.vertex_color_use_as_albedo = true
	_mats["amethyst_druse"] = am_m

	var dk := StandardMaterial3D.new()
	dk.albedo_color = Color(0.03, 0.03, 0.04)
	dk.roughness = 0.96
	dk.emission_enabled = false
	_mats["cave_dark"] = dk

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
				sm.metallic_specular = 0.13

	_kits = {
		"yuni": KitPbrHydrator.load_hydrated_kit("yuni", repo, tf, _kit_mat_cache),
		"coyote": KitPbrHydrator.load_hydrated_kit("coyote", repo, tf, _kit_mat_cache),
		"tents": KitPbrHydrator.load_hydrated_kit("tents", repo, tf, _kit_mat_cache),
	}
	_flora_protos = GcFloraAndLandforms.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["basalt_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.86, 0.30, 0.66), 0.16, _mats["flood_basalt"] as Material, 1711, 14, 10)
	_detail_meshes["obsidian_flake"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 0.16, 0.64), 0.12, _mats["obsidian_crust"] as Material, 1729, 12, 8)

	_fauna = GcFauna.new()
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

	# Sole water shader used ONLY on `sill` Yuni Qanat Stone Cistern (`0` natural surface water meshes anywhere!)
	var c_wmat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.16, 0.46, 0.50),
		OrganicLoft.srgb(0.05, 0.20, 0.28),
		0.05,
		Vector2(0.02, 0.02)
	)
	_cistern_water_mat = c_wmat
	_mats["cistern_water"] = c_wmat

	var mode := int(STATION_MODES.get(station_id, 0))
	var far_root := get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var g_info := _bind_ground_and_audit_zero_natural_water(mode, world_root, far_root, sampler)

	var avoid_2d: Array = []
	var lf_stats := GcFloraAndLandforms.build_landforms_culture_and_trade(_gc_root, station_id, sampler, _mats, _kits, avoid_2d)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := GcFloraAndLandforms.scatter_station_flora(_gc_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_gc_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": int(g_info["upgraded"]),
		"natural_water_meshes": int(g_info["natural_water_meshes"]),
		"cistern_built": int(lf_stats["cistern_built"]),
		"qanat_shafts": int(lf_stats["qanat_shafts"]),
		"boundary_stones": int(lf_stats["boundary_stones"]),
		"dike_fins": int(lf_stats["dike_fins"]),
		"geodes_built": int(lf_stats["geodes_built"]),
		"gem_veins": int(lf_stats["gem_veins"]),
		"micro_clasts": micro_clasts,
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"census": lf_stats.get("census", {}),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"ember_count": int(fl_stats["ember_count"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
	}
	print("gc_region_look (greatchasm/%s): %d natural_water, %d cistern, %d qanat, %d geodes, %d flora (%d sp), %d fauna (%d hex), %d buildings, %d trade, %d hazards" % [
		station_id, int(last_stats["natural_water_meshes"]), int(last_stats["cistern_built"]), int(last_stats["qanat_shafts"]),
		int(last_stats["geodes_built"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]), int(last_stats["buildings_placed"]),
		int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_audit_zero_natural_water(mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> Dictionary:
	var upgraded := 0
	var natural_water_meshes := 0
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
				mi.visible = false
				natural_water_meshes += 1
				continue
			if not ("terrain" in nm or "ground" in nm):
				continue
			var is_far := ("far" in nm) or (rt == far_root)
			var sm := ShaderMaterial.new()
			sm.shader = GREATCHASM_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for pair: Array in [
				["basalt", "basalt"], ["obsid", "obsid"], ["salt", "salt"],
				["rego", "rego"], ["ochre", "ochre"], ["frost", "frost"],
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
				for si: int in range(mi.mesh.get_surface_count()):
					mi.set_surface_override_material(si, sm)
			upgraded += 1
	return {"upgraded": upgraded, "natural_water_meshes": natural_water_meshes}


func _scatter_micro_relief(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x4743434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	for _i: int in range(540):
		var px := (rng.next() * 2.0 - 1.0) * 265.0
		var pz := (rng.next() * 2.0 - 1.0) * 265.0
		var bad := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z * 0.7:
				bad = true
				break
		if bad:
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		if nrm.y < 0.62:
			continue
		var xf := GcFloraAndLandforms._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.80 * rng.next(), 0.7)
		if station_id == "deep" and rng.next() < 0.65:
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["basalt_clast", xforms_a], ["obsidian_flake", xforms_b]]:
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
		mmi.name = "GcMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_gc_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0

	if station_id == "sill":
		# on the ground the sampler gives (the page's own, or an open world's drawn ground) and into the set's frame,
		# as Ricochet's look does: the sill also stands in the SE basins' world (se_basins/sb_sites.gd)
		_hz_ground(hz_set, sampler, "gc_sill_qanat_shaft_pit", -87.0, -5.0, {"kind": "pit", "radius": 38.0, "dose": 0.75})
		_hz_ground(hz_set, sampler, "gc_sill_cistern_drown", -20.0, -6.0, {"kind": "drown", "radius": 8.0, "dose": 0.45})
		_hz_ground(hz_set, sampler, "gc_sill_graben_fall", 0.0, -134.0, {"kind": "fall", "radius": 45.0, "dose": 0.90})
		added = 3
	elif station_id == "bench":
		var id4 := "gc_bench_2900m_abyss_fall"
		hz_set.call("add", KHazard.record(id4, [-68.0, 1742.0, 0.0], {"kind": "fall", "radius": 42.0, "dose": 0.95}))
		_hazard_ids.append(id4)
		var id5 := "gc_bench_stalker_hunter"
		hz_set.call("add", KHazard.record(id5, [34.0, 1752.0, -48.0], {"kind": "hunter", "radius": 28.0, "dose": 0.40}))
		_hazard_ids.append(id5)
		added = 2
	elif station_id == "deep":
		# 3 Pooled CO2 suffocation hollows (`pool: 4.5 m`) + 52 C furnace heat!
		for hi: int in range(3):
			var hp: Array = [[-16.0, -28.0, 34.0], [68.0, 36.0, 28.0], [-84.0, 56.0, 26.0]][hi]
			var hy := float(sampler.call("terrain_h", float(hp[0]), float(hp[1])))
			var gid := "gc_deep_co2_hollow_%d" % hi
			hz_set.call("add", KHazard.record(gid, [float(hp[0]), hy, float(hp[1])], {
				"kind": "gas", "dose": 0.85,
				"shape": {"type": "cylinder", "r": float(hp[2]), "y0": -1.5, "y1": 5.0, "pool": 4.5},
			}))
			_hazard_ids.append(gid)
			added += 1
		var hid_hot := "gc_deep_52c_furnace"
		hz_set.call("add", KHazard.record(hid_hot, [0.0, -1180.0, 0.0], {"kind": "heat", "radius": 220.0, "dose": 0.45}))
		_hazard_ids.append(hid_hot)
		added += 1
		if hz_set.has_method("provide"):
			hz_set.call("provide", "pressure", func(_p: Vector3) -> float: return 1.86)
			hz_set.call("provide", "temperature", func(_p: Vector3) -> float: return 48.0)
	elif station_id == "headwall":
		var id6 := "gc_headwall_chaos_crush"
		hz_set.call("add", KHazard.record(id6, [-48.0, 1632.0, -34.0], {"kind": "crush", "radius": 26.0, "dose": 0.55}))
		_hazard_ids.append(id6)
		var id7 := "gc_headwall_stalker_hunter"
		hz_set.call("add", KHazard.record(id7, [38.0, 1630.0, 36.0], {"kind": "hunter", "radius": 32.0, "dose": 0.45}))
		_hazard_ids.append(id7)
		added = 2
	elif station_id == "eastrim":
		var id8 := "gc_eastrim_7900m_precipice_fall"
		hz_set.call("add", KHazard.record(id8, [-38.0, 6845.0, 0.0], {"kind": "fall", "radius": 46.0, "dose": 1.0}))
		_hazard_ids.append(id8)
		var id9 := "gc_eastrim_freezing_cold"
		hz_set.call("add", KHazard.record(id9, [48.0, 6865.0, 0.0], {"kind": "cold", "radius": 180.0, "dose": 0.50}))
		_hazard_ids.append(id9)
		added = 2
		if hz_set.has_method("provide"):
			hz_set.call("provide", "pressure", func(_p: Vector3) -> float: return 0.68)
			hz_set.call("provide", "temperature", func(_p: Vector3) -> float: return -16.0)
	return added


## a record on the sampler's ground at a page point, taken through this look's transform into the set's parent (the
## identity on the station page; in an open world the look stands at the station's drawn point under a floating anchor)
func _hz_ground(hz_set: Variant, sampler: RefCounted, id: String, x: float, z: float, opts: Dictionary) -> void:
	var p := Vector3(x, float(sampler.call("terrain_h", x, z)), z)
	var hs := hz_set as Node3D
	if hs != null and hs.is_inside_tree() and is_inside_tree():
		p = hs.to_local(to_global(p))
	hz_set.call("add", KHazard.record(id, [p.x, p.y, p.z], opts))
	_hazard_ids.append(id)


func _sync_clock() -> void:
	var host := get_parent()
	var hr := 14.0
	if host != null and host.get("current_hour") != null:
		hr = float(host.get("current_hour"))
	var sun_alt := sin(((hr - 6.0) / 12.0) * PI)
	var night_k := clampf((-sun_alt + 0.08) / 0.24, 0.0, 1.0)
	if _cistern_water_mat != null:
		_cistern_water_mat.set_shader_parameter("night_k", night_k)


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.tick(delta)
