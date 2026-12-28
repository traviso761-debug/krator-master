extends Node3D
## Godot-Native 1K-PBR Regional Look, Radial Arch-Rift-Basalt Colonnades, Specular Vitrophyre Dike
## Hogbacks, 0.75 g Catenary Tsēk-Mā Bridge-Webs, 9 Turquoise Basalt-Weir Step-Pools, 25-Species
## 3-Zone Vertical-Inversion 5-Stage Flora, 6 Endemic Fauna, Hydrated Hum Works & `KHazardWorld`
## Pass for Arachnoid Canyons (`godot/arachnoids/ar_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const ArFloraAndWebs := preload("res://arachnoids/ar_flora_and_webs.gd")
const ArFauna := preload("res://arachnoids/ar_fauna.gd")
const ARACHNOIDS_GROUND_SHADER := preload("res://shaders/arachnoids_ground.gdshader")

const STATION_MODES: Dictionary = {
	"nexus": 0,
	"fumarole": 1,
	"ledges": 2,
	"frostrim": 3,
}

var _ar_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _kor_kit: Dictionary = {}
var _sl_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _soft_puff_tex: ImageTexture = null
var _fauna: RefCounted = null

var _water_mat: ShaderMaterial = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "arachnoids"


func _ready() -> void:
	_ar_root = Node3D.new()
	_ar_root.name = "ArachnoidsRegionPassRoot"
	add_child(_ar_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_kor_kit)
		KitPbrHydrator.free_kit_dict(_sl_kit)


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
	_water_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _ar_root != null:
		for ch: Node in _ar_root.get_children():
			_ar_root.remove_child(ch)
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
		["basalt", "rock.basalt.polygonal"],
		["vitro", "rock.basalt.flowbanded"],
		["bole", "rock.laterite"],
		["tuff", "rock.tuff"],
		["granite", "rock.granite.tor"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	# Build soft radial alpha puff texture for vertex-lit (0 emissive!) fumarole steam plumes
	var pimg := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for py_i: int in range(32):
		for px_i: int in range(32):
			var d := Vector2((float(px_i) - 15.5) / 15.5, (float(py_i) - 15.5) / 15.5).length()
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 2.0)
			pimg.set_pixel(px_i, py_i, Color(1.0, 1.0, 1.0, a))
	_soft_puff_tex = ImageTexture.create_from_image(pimg)

	_mats["basalt_col"] = OhSereneFauna.make_pbr(lib + "rock.basalt.polygonal", tf, Color(0.32, 0.33, 0.36), 0.84, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["vitrophyre"] = OhSereneFauna.make_pbr(lib + "rock.basalt.flowbanded", tf, Color(0.11, 0.12, 0.14), 0.54, 0.04, Vector3(0.45, 0.45, 0.45), true)
	_mats["red_bole"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.64, 0.25, 0.17), 0.88, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["golden_silk"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tf, Color(0.86, 0.72, 0.36), 0.62, 0.08, Vector3(2.2, 2.2, 2.2), false)
	(_mats["golden_silk"] as StandardMaterial3D).vertex_color_use_as_albedo = true
	_mats["saltpeter_nitre"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.86, 0.84, 0.78), 0.80, 0.0, Vector3(0.65, 0.65, 0.65), true)
	_mats["smoky_quartz"] = OhSereneFauna.make_pbr(lib + "rock.quartz.vein", tf, Color(0.34, 0.29, 0.26), 0.56, 0.06, Vector3(0.85, 0.85, 0.85), true)
	_mats["timber_plank"] = OhSereneFauna.make_pbr(lib + "wood.weathered_brown_planks", tf, Color(0.72, 0.56, 0.42), 0.86, 0.0, Vector3(1.2, 1.4, 1.2), true)
	_mats["hum_carving"] = OhSereneFauna.make_pbr(lib + "bark.carved", tf, Color(0.42, 0.43, 0.45), 0.82, 0.0, Vector3(0.75, 0.75, 0.75), true)
	_mats["crimson_lacquer"] = OhSereneFauna.make_pbr(lib + "wood.lacquer.crimson", tf, Color(0.95, 0.80, 0.78), 0.62, 0.04, Vector3(1.5, 1.5, 1.5), true)
	_mats["tin_metal"] = OhSereneFauna.make_pbr(lib + "metal.pewter", tf, Color(0.86, 0.88, 0.92), 0.54, 0.34, Vector3(1.6, 1.6, 1.6), true)
	_mats["tea_brick"] = OhSereneFauna.make_pbr(lib + "foliage.tea.clipped", tf, Color(0.24, 0.32, 0.16), 0.88, 0.0, Vector3(1.8, 1.8, 1.8), true)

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
				sm.metallic_specular = 0.14

	var puff_m := StandardMaterial3D.new()
	puff_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	puff_m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	puff_m.billboard_keep_scale = true
	puff_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff_m.albedo_texture = _soft_puff_tex
	puff_m.albedo_color = Color(0.90, 0.92, 0.95, 0.44)
	puff_m.roughness = 0.96
	puff_m.metallic = 0.0
	puff_m.metallic_specular = 0.04
	puff_m.emission_enabled = false
	_mats["steam_puff"] = puff_m

	_kor_kit = KitPbrHydrator.load_hydrated_kit("korona", repo, tf, _kit_mat_cache)
	_sl_kit = KitPbrHydrator.load_hydrated_kit("spider-lake", repo, tf, _kit_mat_cache)
	_flora_protos = ArFloraAndWebs.build_all_flora_prototypes(_mats)

	_detail_meshes["hex_basalt_prism"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 0.34, 0.72), 0.10, _mats["basalt_col"], 401, 6, 8)
	_detail_meshes["hex_basalt_prism"].surface_set_material(0, _mats["basalt_col"])
	_detail_meshes["vitrophyre_shard"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.82, 0.24, 0.52), 0.18, _mats["vitrophyre"], 419, 12, 8)
	_detail_meshes["vitrophyre_shard"].surface_set_material(0, _mats["vitrophyre"])

	_fauna = ArFauna.new()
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
	var wb_stats := ArFloraAndWebs.build_webs_speleo_hum_works_and_trade(_ar_root, station_id, sampler, _mats, _kor_kit, _sl_kit, avoid_2d)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := ArFloraAndWebs.scatter_station_flora(_ar_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_ar_root, station_id, sampler, wb_stats["web_specs"] as Array)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"webs_built": int(wb_stats["webs_built"]),
		"web_specs": wb_stats["web_specs"],
		"speleo_features": int(wb_stats["speleo_features"]),
		"buildings_placed": int(wb_stats["buildings_placed"]),
		"trade_cargo_placed": int(wb_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"sintermat_suppressed_hot": int(fl_stats["sintermat_suppressed_hot"]),
		"upright_trees_on_frostrim": int(fl_stats["upright_trees_on_frostrim"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
	}
	return last_stats


func _process(delta: float) -> void:
	if _ar_root == null or not _ar_root.visible or _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.step(clampf(delta, 0.0, 0.1), _active_sampler)


func _sync_clock() -> void:
	var hr := 13.4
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
	if _water_mat != null:
		_water_mat.set_shader_parameter("night_k", night_k)
	if env != null:
		env.volumetric_fog_enabled = false
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0
		env.glow_bloom = 0.0


func _bind_ground_and_water(
	station_id: String,
	mode: int,
	world_root: Node3D,
	far_root: Node3D,
	_sampler: RefCounted
) -> int:
	var upgraded := 0
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	if t_mi != null:
		var prev_m := t_mi.material_override as ShaderMaterial
		if prev_m == null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
			prev_m = t_mi.mesh.surface_get_material(0) as ShaderMaterial
		t_mi.material_override = _make_ground_mat(mode, prev_m)
		upgraded += 1

	if far_root != null:
		var f_mi := far_root.get_node_or_null("FarTerrain") as MeshInstance3D
		if f_mi != null:
			var prev_f := f_mi.material_override as ShaderMaterial
			if prev_f == null and f_mi.mesh != null and f_mi.mesh.get_surface_count() > 0:
				prev_f = f_mi.mesh.surface_get_material(0) as ShaderMaterial
			f_mi.material_override = _make_ground_mat(mode, prev_f)
			upgraded += 1

	if station_id == "frostrim":
		# Strictly ZERO standing liquid water on sub-zero ET `frostrim`!
		if gnode != null:
			var w_off := gnode.get_node_or_null("Water") as MeshInstance3D
			if w_off != null:
				w_off.visible = false
		return upgraded

	if station_id == "fumarole":
		# Mineralized milky-turquoise silica step-pools & cauldron torrent!
		_water_mat = OrganicLoft.make_depth_feathered_water_material(Color(0.14, 0.46, 0.44), Color(0.06, 0.24, 0.26), 0.06, Vector2(0.06, 0.03))
	else:
		# Deep emerald-slate `Ham-Tsek` 1,295 m3/s canyon whitewater!
		_water_mat = OrganicLoft.make_depth_feathered_water_material(Color(0.08, 0.26, 0.25), Color(0.03, 0.11, 0.13), 0.12, Vector2(0.02, 0.16))

	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = _water_mat
			# Replace discrete 2 m grid Water quads on both `nexus` and `fumarole` with smooth continuous sheets/discs!
			w_mi.visible = not (station_id in ["nexus", "fumarole"])
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = _water_mat

	# Continuous smooth river ribbons & 48-seg circular basalt-weir turquoise step-pool discs (`0` 2 m grid sawtooth jaggies!)
	if station_id == "nexus":
		_build_nexus_river_sheet()
	elif station_id == "fumarole":
		_build_fumarole_step_pools_and_river()
	return upgraded


func _make_ground_mat(mode: int, prev_mat: ShaderMaterial) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = ARACHNOIDS_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)
	for sk: String in ["basalt", "vitro", "bole", "tuff", "granite", "moss"]:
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


func _build_nexus_river_sheet() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nz := 140
	var nx := 14
	var grid: Array = []
	for iz: int in range(nz + 1):
		var tz := lerpf(-318.0, 318.0, float(iz) / float(nz))
		var cx := 14.0 * sin(tz * 0.011)
		var wy := 661.6 - 0.004 * tz
		var row: Array[Vector3] = []
		for ix: int in range(nx + 1):
			var u := (float(ix) / float(nx) - 0.5) * 2.0
			row.append(Vector3(cx + u * 16.0, wy, tz))
		grid.append(row)
	for i2: int in range(nz):
		for j2: int in range(nx):
			for p: Vector3 in [
				grid[i2][j2], grid[i2 + 1][j2], grid[i2][j2 + 1],
				grid[i2][j2 + 1], grid[i2 + 1][j2], grid[i2 + 1][j2 + 1],
			]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.name = "HamTsekNexusRiverSheet"
	mi.mesh = st.commit()
	mi.material_override = _water_mat
	_ar_root.add_child(mi)


func _build_fumarole_step_pools_and_river() -> void:
	# 1. 9 silky-smooth 48-segment circular turquoise step-pool water discs + sculpted basalt-sinter tufa weir rims!
	var rim_mat := _mats["basalt_col"] as Material
	for idx_p: int in range(9):
		var tp := float(idx_p) / 8.0
		var px := -64.0 + tp * 128.0 + 6.0 * sin(float(idx_p) * 1.3)
		var pz := 24.0 - tp * 72.0 + 5.0 * cos(float(idx_p) * 1.1)
		var pr := 11.2 - 1.4 * float(idx_p % 2)
		var lvl := 925.6 - float(idx_p) * 1.20

		var disc := CylinderMesh.new()
		disc.top_radius = pr
		disc.bottom_radius = pr
		disc.height = 0.04
		disc.radial_segments = 48
		disc.rings = 1
		var wmi := MeshInstance3D.new()
		wmi.name = "TurquoiseStepPoolWaterDisc_%d" % idx_p
		wmi.mesh = disc
		wmi.material_override = _water_mat
		wmi.scale = Vector3(1.08, 1.0, 1.0)
		wmi.position = Vector3(px, lvl - 0.02, pz)
		_ar_root.add_child(wmi)

		# Sculpted 24-block organic basalt-sinter tufa weir collar around the pool perimeter (`0` sawtooth terrain lip!)
		var n_rim := 22
		for ri: int in range(n_rim):
			var ang := float(ri) * TAU / float(n_rim)
			var rx := px + cos(ang) * (pr * 1.08 + 0.35)
			var rz := pz + sin(ang) * (pr + 0.35)
			var blk := MeshInstance3D.new()
			blk.name = "BasaltWeirRim_%d_%d" % [idx_p, ri]
			blk.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.6, 2.2, 1.8), 0.12, rim_mat, 3100 + idx_p * 31 + ri, 10, 8)
			blk.material_override = rim_mat
			blk.position = Vector3(rx, lvl - 1.85, rz)
			blk.rotation.y = -ang + PI * 0.5
			_ar_root.add_child(blk)

	# 2. Continuous smooth `Ham-Tsek` southern cauldron river ribbon (`z ~ -116`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 128
	var nz := 12
	var grid: Array = []
	for ix: int in range(nx + 1):
		var tx := lerpf(-318.0, 318.0, float(ix) / float(nx))
		var cz := -116.0 + 10.0 * sin(tx * 0.011)
		var wy := 913.4 - 0.004 * tx
		var row: Array[Vector3] = []
		for iz: int in range(nz + 1):
			var u := (float(iz) / float(nz) - 0.5) * 2.0
			row.append(Vector3(tx, wy, cz + u * 14.5))
		grid.append(row)
	for i2: int in range(nx):
		for j2: int in range(nz):
			for p: Vector3 in [
				grid[i2][j2], grid[i2 + 1][j2], grid[i2][j2 + 1],
				grid[i2][j2 + 1], grid[i2 + 1][j2], grid[i2 + 1][j2 + 1],
			]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p)
	var rmi := MeshInstance3D.new()
	rmi.name = "HamTsekFumaroleRiverSheet"
	rmi.mesh = st.commit()
	rmi.material_override = _water_mat
	_ar_root.add_child(rmi)


func _scatter_micro_relief(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x41524D52 + station_id.hash())
	var bufs := {"hex_basalt_prism": [], "vitrophyre_shard": []}
	for _i: int in range(560):
		var px := (rng.next() * 2.0 - 1.0) * 290.0
		var pz := (rng.next() * 2.0 - 1.0) * 290.0
		if ArFloraAndWebs._is_excluded(px, pz, avoid_2d):
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.05:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.5)
		if nrm.y < 0.62:
			continue
		var key := "vitrophyre_shard" if (station_id == "frostrim" or rng.next() < 0.30) else "hex_basalt_prism"
		var sc := 0.55 + 0.85 * rng.next()
		(bufs[key] as Array).append(ArFloraAndWebs._grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, sc, 0.70))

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
		mmi.name = "ArMicroRelief_" + k
		mmi.multimesh = mm
		_ar_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, _sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0

	if hz_set.has_method("provide"):
		if station_id == "frostrim":
			hz_set.call("provide", "temperature", func(_p: Vector3) -> float: return -2.5)
			hz_set.call("provide", "pressure", func(_p: Vector3) -> float: return 0.88)

	var recs: Array[Dictionary] = []
	if station_id == "nexus":
		recs.append({"id": "arachnoids:webtrap", "kind": "grab", "effect": "hold", "danger": 0.55, "dose": 0.25, "at": [0.0, 682.0, -2.0], "r": 46.0, "h": 42.0})
		recs.append({"id": "arachnoids:slotflood", "kind": "drown", "effect": "drown", "danger": 0.80, "dose": 0.40, "at": [0.0, 661.5, 0.0], "r": 26.0, "h": 12.0})
	elif station_id == "fumarole":
		recs.append({"id": "arachnoids:fumarole", "kind": "heat", "effect": "burn", "danger": 0.75, "dose": 0.35, "radiant": {"reach": 9.0, "dose": 0.26}, "at": [-18.0, 922.0, 48.0], "r": 65.0, "h": 16.0})
		recs.append({"id": "arachnoids:slotflood", "kind": "drown", "effect": "drown", "danger": 0.70, "dose": 0.35, "at": [0.0, 913.4, -116.0], "r": 24.0, "h": 12.0})
	elif station_id == "ledges":
		recs.append({"id": "arachnoids:updraftdrop", "kind": "fall", "danger": 0.85, "dose": 0.50, "at": [0.0, 1612.0, 92.0], "r": 85.0, "h": 180.0})
	else:
		recs.append({"id": "arachnoids:updraftdrop", "kind": "fall", "danger": 0.90, "dose": 0.55, "at": [0.0, 4784.0, 136.0], "r": 95.0, "h": 220.0})

	for r: Dictionary in recs:
		hz_set.call("add", r)
		_hazard_ids.append(str(r["id"]))
	return recs.size()
