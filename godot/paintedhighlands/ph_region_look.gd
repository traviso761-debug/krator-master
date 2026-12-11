extends Node3D
## Godot-Native 1K-PBR Regional Look, Folded Danxia/10-Bed-Badland Strata, Seasonal `PAINTED_BLOOM`
## Clock (`snow` -> `melt` -> `bloom` -> `seed` -> `straw`), 16-Species 5-Stage Flora, 7 Terrestrial
## Fauna, Hydrated `painted-men.glb` Architecture, Yanta-Rringka Hand-Stencils, Teal Pigment Quarry,
## Cyclic Flash-Flood Stream & `KHazardWorld` Pass for Painted Highlands
## (`godot/paintedhighlands/ph_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const PhFloraAndLandforms := preload("res://paintedhighlands/ph_flora_and_landforms.gd")
const PhFauna := preload("res://paintedhighlands/ph_fauna.gd")
const PAINTED_GROUND_SHADER := preload("res://shaders/paintedhighlands_ground.gdshader")

const STATION_MODES: Dictionary = {
	"stripes": 0,
	"bloom": 1,
	"canyon": 2,
	"cliff": 3,
}

const SEASON_PRESETS: Dictionary = {
	"snow":  {"snow": 0.92, "melt": 0.05, "bloom": 0.00, "straw": 0.08, "temp_c": -9.5},
	"melt":  {"snow": 0.16, "melt": 0.90, "bloom": 0.25, "straw": 0.04, "temp_c": 4.0},
	"bloom": {"snow": 0.00, "melt": 0.22, "bloom": 0.95, "straw": 0.06, "temp_c": 14.5},
	"seed":  {"snow": 0.00, "melt": 0.05, "bloom": 0.36, "straw": 0.48, "temp_c": 19.0},
	"straw": {"snow": 0.00, "melt": 0.00, "bloom": 0.00, "straw": 0.94, "temp_c": 22.0},
}

var _ph_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _pm_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _stream_sheet: MeshInstance3D = null
var _stream_base_y: float = 0.0
var _bloom_mmis: Array[MultiMeshInstance3D] = []
var _bloom_full_counts: Array[int] = []

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []

var current_season_stage: String = "bloom"
var flood_surge_01: float = 0.0
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "paintedhighlands"


func _ready() -> void:
	_ph_root = Node3D.new()
	_ph_root.name = "PaintedHighlandsRegionPassRoot"
	add_child(_ph_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_pm_kit)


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
	_hazard_ids.clear()
	_ground_mats.clear()
	_bloom_mmis.clear()
	_bloom_full_counts.clear()
	_stream_sheet = null
	_water_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _ph_root != null:
		for ch: Node in _ph_root.get_children():
			_ph_root.remove_child(ch)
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
		["danxia", "rock.sandstone.bedded.red"],
		["badland", "rock.badland.bedded"],
		["playa", "rock.loess"],
		["cobble", "rock.rock_wall_11"],
		["turf", "bark.coir"],
		["moss", "bark.mossy"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["danxia_rock"] = OhSereneFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.74, 0.36, 0.23), 0.86, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["badland_clay"] = OhSereneFauna.make_pbr(lib + "rock.badland.bedded", tf, Color(0.76, 0.56, 0.48), 0.88, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["celadonite_teal"] = OhSereneFauna.make_pbr(lib + "rock.marble012", tf, Color(0.24, 0.58, 0.50), 0.78, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["hand_stencil_a"] = OhSereneFauna.make_pbr(lib + "rock.danxia.handstencils", tf, Color(0.92, 0.84, 0.78), 0.86, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["hand_stencil_b"] = OhSereneFauna.make_pbr(lib + "rock.danxia.handstencils.b", tf, Color(0.92, 0.84, 0.78), 0.86, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["canyon_oak"] = OhSereneFauna.make_pbr(lib + "bark.whorled", tf, Color(0.48, 0.35, 0.23), 0.86, 0.0, Vector3(1.2, 1.4, 1.2), false)
	_mats["ochre_red"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.76, 0.32, 0.18), 0.88, 0.0, Vector3(1.4, 1.4, 1.4), true)
	_mats["pitch_tar"] = OhSereneFauna.make_pbr(lib + "bark.char", tf, Color(0.24, 0.20, 0.17), 0.74, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["scarlet_herb"] = OhSereneFauna.make_pbr(lib + "bark.coir", tf, Color(0.82, 0.28, 0.18), 0.90, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["obsidian_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.32, 0.26, 0.22), 0.82, 0.0, Vector3(1.6, 1.6, 1.6), true)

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

	_pm_kit = KitPbrHydrator.load_hydrated_kit("painted-men", repo, tf, _kit_mat_cache)
	_flora_protos = PhFloraAndLandforms.build_flora_prototypes(_mats)
	_detail_meshes["danxia_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.85, 0.28, 0.64), 0.16, _mats["danxia_rock"], 211, 14, 10)
	_detail_meshes["danxia_clast"].surface_set_material(0, _mats["danxia_rock"])
	_detail_meshes["bentonite_plate"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 0.12, 0.62), 0.14, _mats["badland_clay"], 229, 12, 8)
	_detail_meshes["bentonite_plate"].surface_set_material(0, _mats["badland_clay"])

	_fauna = PhFauna.new()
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

	# 1. Bind dedicated 1K-PBR `paintedhighlands_ground.gdshader` onto `Terrain` & `FarTerrain`
	var mode := int(STATION_MODES.get(station_id, 0))
	var far_root := get_parent().get("far_terrain_root") as Node3D if get_parent() != null else null
	var g_upgraded := _bind_ground_and_water(station_id, mode, world_root, far_root, sampler)

	# 2. Build Danxia sandstone fins, standing-stone circles, teal quarry, seep-alcoves, hand-stencils, Painted Men kit & trade goods
	var avoid_2d: Array = []
	var lf_stats := PhFloraAndLandforms.build_landforms_culture_and_trade(_ph_root, station_id, sampler, _mats, _pm_kit, avoid_2d)

	# 3. Scatter 3D bevelled sandstone clasts & bentonite mud-plates
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)

	# 4. Scatter all 16 5-stage flora species (`>= 78%` KSTRATA bed-keyed superbloom wildflower drifts!)
	var fl_stats := PhFloraAndLandforms.scatter_station_flora(_ph_root, station_id, sampler, _flora_protos, avoid_2d)
	for mmi_v: Variant in fl_stats["bloom_mmis"]:
		var mmi := mmi_v as MultiMeshInstance3D
		if mmi != null and mmi.multimesh != null:
			_bloom_mmis.append(mmi)
			_bloom_full_counts.append(mmi.multimesh.instance_count)

	# 5. Spawn all 7 terrestrial/avian/pollinator fauna
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_ph_root, station_id, sampler)

	# 6. Wire `KHazardWorld` spatial hazards & seasonal winter ambient cold channel
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	set_season_stage(current_season_stage)
	set_flood_surge(0.0)
	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"fins_placed": int(lf_stats["fins_placed"]),
		"stone_circles": int(lf_stats["stone_circles"]),
		"seep_alcoves": int(lf_stats["seep_alcoves"]),
		"hand_stencil_panels": int(lf_stats["hand_stencil_panels"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"bed_fidelity": float(fl_stats["bed_fidelity"]),
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hazards_added": hz_added,
		"pm_kit_protos_loaded": _pm_kit.size(),
	}
	return last_stats


func set_season_stage(stage_name: String) -> void:
	if not SEASON_PRESETS.has(stage_name):
		stage_name = "bloom"
	current_season_stage = stage_name
	var pr: Dictionary = SEASON_PRESETS[stage_name]
	var u_sn := float(pr["snow"])
	var u_ml := float(pr["melt"])
	var u_bl := float(pr["bloom"])
	var u_st := float(pr["straw"])

	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("u_snow", u_sn)
			gm.set_shader_parameter("u_melt", u_ml)
			gm.set_shader_parameter("u_bloom", u_bl)
			gm.set_shader_parameter("u_straw", u_st)

	# Scale visible superbloom wildflower counts directly with seasonal `u_bloom` (`0` flowers in winter snow or late-summer straw!)
	for i: int in range(_bloom_mmis.size()):
		var mmi := _bloom_mmis[i]
		if is_instance_valid(mmi) and mmi.multimesh != null:
			var full_n := _bloom_full_counts[i]
			var vis_n := int(round(float(full_n) * u_bl))
			mmi.multimesh.visible_instance_count = vis_n
			mmi.visible = (vis_n > 0)

	if _fauna != null:
		_fauna.set_bloom_level(u_bl)


func set_flood_surge(surge01: float) -> void:
	flood_surge_01 = clampf(surge01, 0.0, 1.0)
	if _stream_sheet != null and is_instance_valid(_stream_sheet):
		# Cyclic flash-flood rises up to +2.4 m in Painted Canyon / strike wadi (`PLAN.md` §3)!
		_stream_sheet.position.y = _stream_base_y + flood_surge_01 * 2.4
		_stream_sheet.visible = (_active_station == "canyon") or (flood_surge_01 > 0.05)


func _process(delta: float) -> void:
	if _ph_root == null or not _ph_root.visible or _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.step(clampf(delta, 0.0, 0.1), _active_sampler)


func _sync_clock() -> void:
	var hr := 14.4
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
	sampler: RefCounted
) -> int:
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

	# Clay-brown canyon snowmelt stream (`canyon`) vs clear spring-melt / seep pools (`stripes`, `bloom`, `cliff`)
	if station_id in ["canyon", "stripes"]:
		_water_mat = OrganicLoft.make_depth_feathered_water_material(Color(0.24, 0.16, 0.11), Color(0.14, 0.09, 0.06), 0.09, Vector2(0.12, 0.02))
	else:
		_water_mat = OrganicLoft.make_depth_feathered_water_material(Color(0.10, 0.22, 0.22), Color(0.05, 0.12, 0.14), 0.05, Vector2(0.03, 0.04))

	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = _water_mat
			w_mi.visible = (station_id != "canyon")
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = _water_mat

	# Continuous smooth stream / flash-flood ribbon on `canyon` (and surge sheet on `stripes`)
	if station_id in ["canyon", "stripes"]:
		_stream_sheet = _build_canyon_or_wadi_sheet(station_id, sampler)
	return upgraded


func _make_ground_mat(mode: int, prev_mat: ShaderMaterial) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = PAINTED_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)
	for sk: String in ["danxia", "badland", "playa", "cobble", "turf", "moss"]:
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


func _build_canyon_or_wadi_sheet(station_id: String, sampler: RefCounted) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ns := 128
	var nw := 12
	var grid: Array = []
	for i: int in range(ns + 1):
		var t := float(i) / float(ns)
		var row: Array[Vector3] = []
		if station_id == "canyon":
			var px := lerpf(-318.0, 318.0, t)
			var cz := 18.0 * sin(px * 0.0085)
			var wy := 2899.68 - 0.006 * px
			for j: int in range(nw + 1):
				var u := (float(j) / float(nw) - 0.5) * 2.0
				row.append(Vector3(px, wy, cz + u * 11.0))
		else:
			var pv := lerpf(-280.0, 280.0, t)
			var pu := 78.0 + 14.0 * sin(pv * 0.011)
			var wx := 0.9239 * pu - 0.3827 * pv
			var wz := -0.3827 * pu - 0.9239 * pv
			var ty := float(sampler.call("terrain_h", wx, wz))
			for j2: int in range(nw + 1):
				var u2 := (float(j2) / float(nw) - 0.5) * 2.0
				row.append(Vector3(wx + 0.9239 * u2 * 14.0, ty + 0.15, wz - 0.3827 * u2 * 14.0))
		grid.append(row)

	for i2: int in range(ns):
		for j3: int in range(nw):
			for p: Vector3 in [
				grid[i2][j3], grid[i2 + 1][j3], grid[i2][j3 + 1],
				grid[i2][j3 + 1], grid[i2 + 1][j3], grid[i2 + 1][j3 + 1],
			]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.name = "PaintedCanyonStreamSheet"
	mi.mesh = st.commit()
	mi.material_override = _water_mat
	_stream_base_y = 0.0
	mi.visible = (station_id == "canyon")
	_ph_root.add_child(mi)
	return mi


func _scatter_micro_relief(station_id: String, sampler: RefCounted, avoid_2d: Array) -> int:
	var rng := KRand.Stream.new(0x50484D52 + station_id.hash())
	var bufs := {"danxia_clast": [], "bentonite_plate": []}
	for _i: int in range(580):
		var px := (rng.next() * 2.0 - 1.0) * 290.0
		var pz := (rng.next() * 2.0 - 1.0) * 290.0
		if PhFloraAndLandforms._is_excluded(px, pz, station_id, avoid_2d):
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.05:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.5)
		if nrm.y < 0.65:
			continue
		var key := "danxia_clast" if (PhFloraAndLandforms.bed_index_at(px, py, pz, station_id) == 10 or rng.next() < 0.35) else "bentonite_plate"
		var sc := 0.55 + 0.85 * rng.next()
		(bufs[key] as Array).append(PhFloraAndLandforms._grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, sc, 0.70))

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
		mmi.name = "PhMicroRelief_" + k
		mmi.multimesh = mm
		_ph_root.add_child(mmi)
		total += arr.size()
	return total


func _register_hazards(station_id: String, sampler: RefCounted, hazard_world: Variant) -> int:
	if hazard_world == null:
		return 0
	var hz_set: Variant = hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0

	# Ambient seasonal winter cold temperature provider (`-9.5 C` in `"snow"` season -> `cold` freeze channel)
	if hz_set.has_method("provide"):
		hz_set.call("provide", "temperature", func(_pos: Vector3) -> float:
			var pr: Dictionary = SEASON_PRESETS.get(current_season_stage, SEASON_PRESETS["bloom"])
			return float(pr.get("temp_c", 14.5))
		)

	var recs: Array[Dictionary] = []
	var y0 := float(sampler.call("terrain_h", 0.0, 0.0))
	if station_id == "canyon":
		recs.append({"id": "painted:canyon_flood", "kind": "drown", "effect": "drown", "danger": 0.82, "dose": 0.42, "at": [0.0, 2900.0, 0.0], "r": 24.0, "h": 8.0})
		recs.append({"id": "painted:canyon_clay_slip", "kind": "slip", "effect": "fall", "danger": 0.45, "dose": 0.25, "at": [0.0, 2934.0, -52.0], "r": 42.0, "h": 28.0})
		recs.append({"id": "painted:canyon_cliff_fall", "kind": "fall", "danger": 0.88, "dose": 0.55, "at": [0.0, 2975.0, -124.0], "r": 65.0, "h": 95.0})
	elif station_id == "bloom":
		recs.append({"id": "painted:playa_mud_sink", "kind": "sink", "effect": "hold", "danger": 0.48, "dose": 0.26, "at": [16.0, 3393.0, -10.0], "r": 26.0, "h": 4.0})
		recs.append({"id": "painted:quarry_rockfall", "kind": "crush", "danger": 0.62, "dose": 0.34, "at": [-14.0, 3391.0, 54.0], "r": 18.0, "h": 10.0})
	elif station_id == "cliff":
		recs.append({"id": "painted:cliff_drop", "kind": "fall", "danger": 0.90, "dose": 0.55, "at": [0.0, y0, -40.0], "r": 90.0, "h": 120.0})
		recs.append({"id": "painted:alcove_rockfall", "kind": "crush", "danger": 0.68, "dose": 0.36, "at": [14.0, 2028.0, -46.0], "r": 26.0, "h": 20.0})
		recs.append({"id": "painted:seep_clay_slip", "kind": "slip", "danger": 0.40, "dose": 0.22, "at": [-82.0, 2025.0, -52.0], "r": 22.0, "h": 10.0})
	else:
		recs.append({"id": "painted:wadi_flash_flood", "kind": "drown", "effect": "drown", "danger": 0.72, "dose": 0.36, "at": [72.0, 2920.0, 0.0], "r": 24.0, "h": 8.0})
		recs.append({"id": "painted:fin_rockfall", "kind": "crush", "danger": 0.66, "dose": 0.34, "at": [-32.0, 2950.0, 12.0], "r": 32.0, "h": 34.0})
		recs.append({"id": "painted:bentonite_slip", "kind": "slip", "danger": 0.42, "dose": 0.22, "at": [22.0, y0, 18.0], "r": 38.0, "h": 16.0})

	for r: Dictionary in recs:
		var hid := str(r["id"])
		hz_set.call("add", r)
		_hazard_ids.append(hid)
	return recs.size()
