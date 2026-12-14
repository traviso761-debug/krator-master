extends Node3D
## Godot-Native 1K-PBR Regional Look for Greenstep (`tallwalls`, `gatestep`, `loamstep`,
## `rilleforge`, `cloudstep`, `headvent`): 5 Ponded Ti-Basalt Terraces, Twin 430 m Great Veil
## & 600 m Gate Curtain Waterfalls, Roofed Da-Holwey Lava-Tube `rilleforge` Vault with 90 m
## Circular Collapse Skylight (`0` Biological Cave Glow!), 3 Natural Columnar-Basalt Roof
## Bridges (`cloudstep`), Fissure Spatter Cones (`headvent`), 24 Right-Handed Chiral & Terrace
## 5-Stage Flora, 8 Fauna, Hydrated `vrivolci.glb` Four-Arm Free-Giant Sanctuary Architecture,
## 5 Trade Goods & `KHazardWorld` Hazards (`godot/greenstep/gs_region_look.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const GsFloraAndRilles := preload("res://greenstep/gs_flora_and_rilles.gd")
const GsFauna := preload("res://greenstep/gs_fauna.gd")
const GS_GROUND_SHADER := preload("res://shaders/greenstep_ground.gdshader")

const STATION_MODES: Dictionary = {
	"tallwalls": 0,
	"gatestep": 1,
	"loamstep": 2,
	"rilleforge": 3,
	"cloudstep": 4,
	"headvent": 5,
}

var _gs_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _tex_sets: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _vrivolci_kit: Dictionary = {}
var _flora_protos: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mat: ShaderMaterial = null
var _waterfall_mat: ShaderMaterial = null

var _active_station: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "greenstep"


func _ready() -> void:
	_gs_root = Node3D.new()
	_gs_root.name = "GreenstepRegionPassRoot"
	add_child(_gs_root)
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		KitPbrHydrator.free_kit_dict(_vrivolci_kit)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null:
			if hz_set.has_method("remove"):
				for hid: String in _hazard_ids:
					hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mat = null
	if _fauna != null:
		_fauna.clear_all()
	if _gs_root != null:
		for ch: Node in _gs_root.get_children():
			_gs_root.remove_child(ch)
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
		["tibas", "rock.basalt.titanium"],
		["flow", "rock.basalt.flowbanded"],
		["moss", "bark.mossy"],
		["loam", "rock.loess"],
		["scor", "ground.lava.aa"],
	]:
		var sk := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[sk] = {
			"alb": _tex(dir + "/albedo.jpg"),
			"nrm": _tex(dir + "/normal.jpg"),
			"rgh": _tex(dir + "/roughness.png"),
		}

	_mats["ti_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.titanium", tf, Color(0.22, 0.23, 0.26), 0.84, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["paddy_bund"] = OhSereneFauna.make_pbr(lib + "rock.loess", tf, Color(0.42, 0.34, 0.24), 0.86, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["scoria_rock"] = OhSereneFauna.make_pbr(lib + "ground.lava.aa", tf, Color(0.24, 0.20, 0.19), 0.88, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["bronze_torc"] = OhSereneFauna.make_pbr(lib + "metal.copper.mantra", tf, Color(0.72, 0.50, 0.26), 0.56, 0.38, Vector3(1.2, 1.2, 1.2), true)
	_mats["forged_iron"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.36, 0.38, 0.41), 0.58, 0.42, Vector3(1.2, 1.2, 1.2), true)
	_mats["plaid_wool"] = OhSereneFauna.make_pbr(lib + "cloth.canvas", tf, Color(0.26, 0.48, 0.30), 0.86, 0.0, Vector3(1.4, 1.4, 1.4), true)
	_mats["cork_slab"] = OhSereneFauna.make_pbr(lib + "bark.pine", tf, Color(0.56, 0.42, 0.27), 0.86, 0.0, Vector3(0.85, 0.85, 0.85), true)

	var mst := StandardMaterial3D.new()
	mst.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mst.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mst.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mst.vertex_color_use_as_albedo = true
	mst.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mst.billboard_keep_scale = true
	mst.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	mst.albedo_color = Color(0.90, 0.94, 0.97, 0.40)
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
	float s1 = 0.5 + 0.5 * sin(uv.x * 26.0 + sin(uv.y * 8.5 - TIME * 5.2) * 2.1);
	float s2 = 0.5 + 0.5 * cos(uv.x * 48.0 - uv.y * 14.0 + TIME * 7.8);
	float foam = clamp(0.46 + 0.32 * s1 + 0.28 * s2, 0.0, 1.0);
	float dim = 1.0 - 0.88 * clamp(night_k, 0.0, 1.0);
	ALBEDO = mix(vec3(0.15, 0.42, 0.46), vec3(0.80, 0.88, 0.90), foam) * dim;
	ROUGHNESS = 0.30;
	SPECULAR = 0.26 * dim;
	ALPHA = clamp(0.78 + 0.18 * foam, 0.0, 0.96);
}
"""
	_waterfall_mat = ShaderMaterial.new()
	_waterfall_mat.shader = wf_sh
	_mats["waterfall_sheet"] = _waterfall_mat

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.vertex_color_is_srgb = true
	fl_m.roughness = 0.85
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

	_vrivolci_kit = KitPbrHydrator.load_hydrated_kit("vrivolci", repo, tf, _kit_mat_cache)
	_flora_protos = GsFloraAndRilles.build_flora_prototypes(_mats["flora_vcol"] as Material)
	_detail_meshes["basalt_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.86, 0.32, 0.68), 0.15, _mats["ti_basalt"] as Material, 4011, 14, 10)
	_detail_meshes["scoria_clast"] = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.78, 0.30, 0.64), 0.16, _mats["scoria_rock"] as Material, 4029, 12, 8)

	_fauna = GsFauna.new()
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
	var lf_stats := GsFloraAndRilles.build_landforms_culture_and_trade(
		_gs_root, station_id, sampler, _mats, _vrivolci_kit, avoid_2d
	)
	var micro_clasts := _scatter_micro_relief(station_id, sampler, avoid_2d)
	var fl_stats := GsFloraAndRilles.scatter_station_flora(_gs_root, station_id, sampler, _flora_protos, avoid_2d)
	var fn_stats: Dictionary = _fauna.spawn_station_fauna(_gs_root, station_id, sampler)
	var hz_added := _register_hazards(station_id, sampler, hazard_world)

	_sync_clock()

	last_stats = {
		"station": station_id,
		"ground_upgraded": g_upgraded,
		"micro_clasts": micro_clasts,
		"waterfalls_built": int(lf_stats["waterfalls_built"]),
		"natural_bridges": int(lf_stats["natural_bridges"]),
		"skylight_vault": int(lf_stats["skylight_vault"]),
		"spatter_cones": int(lf_stats["spatter_cones"]),
		"paddy_terraces": int(lf_stats["paddy_terraces"]),
		"buildings_placed": int(lf_stats["buildings_placed"]),
		"trade_cargo_placed": int(lf_stats["trade_cargo_placed"]),
		"total_flora": int(fl_stats["total_flora"]),
		"species_present": int(fl_stats["species_present"]),
		"stage_totals": fl_stats["stage_totals"],
		"fauna_total": int(fn_stats["total_fauna"]),
		"fauna_species": fn_stats["species_counts"],
		"hexapod_count": int(fn_stats["hexapod_count"]),
		"hazards_added": hz_added,
		"vrivolci_kit_protos": _vrivolci_kit.size(),
	}
	print("gs_region_look (greenstep/%s): %d falls, %d bridges, %d skylight, %d cones, %d flora (%d sp), %d fauna (%d hex), %d vrivolci, %d trade, %d hazards" % [
		station_id, int(last_stats["waterfalls_built"]), int(last_stats["natural_bridges"]), int(last_stats["skylight_vault"]),
		int(last_stats["spatter_cones"]), int(last_stats["total_flora"]), int(last_stats["species_present"]),
		int(last_stats["fauna_total"]), int(last_stats["hexapod_count"]), int(last_stats["buildings_placed"]),
		int(last_stats["trade_cargo_placed"]), hz_added
	])
	return last_stats


func _bind_ground_and_water(station_id: String, mode: int, world_root: Node3D, far_root: Node3D, sampler: RefCounted) -> int:
	var upgraded := 0
	var f_vel := Vector2(0.02, 0.14) if station_id in ["rilleforge", "cloudstep"] else Vector2(0.04, 0.08)
	var wmat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.16, 0.48, 0.48),
		OrganicLoft.srgb(0.05, 0.22, 0.26),
		0.08,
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
			sm.shader = GS_GROUND_SHADER
			sm.set_shader_parameter("station_mode", mode)
			sm.set_shader_parameter("use_vc", not is_far)
			for sk: String in ["tibas", "flow", "moss", "loam", "scor"]:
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
	var rng := KRand.Stream.new(0x4753434C + station_id.hash())
	var xforms_a: Array[Transform3D] = []
	var xforms_b: Array[Transform3D] = []
	var max_r := 46.0 if station_id == "rilleforge" else 255.0
	for _i: int in range(220 if station_id == "rilleforge" else 480):
		var px := (rng.next() * 2.0 - 1.0) * max_r
		var pz := (rng.next() * 2.0 - 1.0) * max_r
		if station_id == "rilleforge":
			px = clampf(px, -16.0, 16.0)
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
		if nrm.y < 0.60:
			continue
		var xf := GsFloraAndRilles._grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, 0.75 + 0.75 * rng.next(), 0.7)
		if rng.next() < (0.72 if station_id == "headvent" else 0.18):
			xforms_b.append(xf)
		else:
			xforms_a.append(xf)

	var total := 0
	for pair: Array in [["basalt_clast", xforms_a], ["scoria_clast", xforms_b]]:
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
		mmi.name = "GsMicroClast_" + str(pair[0])
		mmi.multimesh = mm
		_gs_root.add_child(mmi)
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
		"tallwalls":
			var id1 := "gs_tallwalls_430m_fall"
			hz_set.call("add", KHazard.record(id1, [0.0, 1978.0, 26.0], {"kind": "fall", "radius": 65.0, "dose": 0.90}))
			_hazard_ids.append(id1)
			var id2 := "gs_tallwalls_spray_slip"
			hz_set.call("add", KHazard.record(id2, [-42.0, 1979.0, 18.0], {"kind": "slip", "radius": 28.0, "dose": 0.35}))
			_hazard_ids.append(id2)
			added = 2
		"gatestep":
			var id3 := "gs_gatestep_600m_plunge"
			hz_set.call("add", KHazard.record(id3, [0.0, 920.2, -28.0], {"kind": "drown", "radius": 44.0, "dose": 0.65}))
			_hazard_ids.append(id3)
			var id4 := "gs_gatestep_slip"
			hz_set.call("add", KHazard.record(id4, [-26.0, 922.0, 8.0], {"kind": "slip", "radius": 26.0, "dose": 0.30}))
			_hazard_ids.append(id4)
			added = 2
		"loamstep":
			var id5 := "gs_loamstep_paddy_drown"
			var py := float(sampler.call("terrain_h", 0.0, -76.0))
			hz_set.call("add", KHazard.record(id5, [-8.0, py, -76.0], {"kind": "drown", "radius": 32.0, "dose": 0.45}))
			_hazard_ids.append(id5)
			added = 1
		"rilleforge":
			var id6 := "gs_rilleforge_trip_hammer_crush"
			var fy := float(sampler.call("terrain_h", -10.0, -24.0))
			hz_set.call("add", KHazard.record(id6, [-10.0, fy, -24.0], {"kind": "crush", "radius": 12.0, "dose": 0.55}))
			_hazard_ids.append(id6)
			var id7 := "gs_rilleforge_hearth_heat"
			hz_set.call("add", KHazard.record(id7, [-8.5, fy, -22.0], {"kind": "heat", "radius": 9.0, "dose": 0.40}))
			_hazard_ids.append(id7)
			added = 2
		"cloudstep":
			var id8 := "gs_cloudstep_rille_fall"
			var cy := float(sampler.call("terrain_h", 0.0, 12.0))
			hz_set.call("add", KHazard.record(id8, [0.0, cy, 12.0], {"kind": "fall", "radius": 38.0, "dose": 0.75}))
			_hazard_ids.append(id8)
			added = 1
		"headvent":
			var id9 := "gs_headvent_fumarole_heat"
			var hy := float(sampler.call("terrain_h", -44.0, -38.0))
			hz_set.call("add", KHazard.record(id9, [-44.0, hy + 8.0, -38.0], {"kind": "heat", "radius": 18.0, "dose": 0.50}))
			_hazard_ids.append(id9)
			var id10 := "gs_headvent_vent_gas"
			hz_set.call("add", KHazard.record(id10, [38.0, hy + 10.0, -52.0], {"kind": "gas", "radius": 18.0, "dose": 0.42}))
			_hazard_ids.append(id10)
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


func _process(delta: float) -> void:
	if _active_station == "":
		return
	_sync_clock()
	if _fauna != null:
		_fauna.tick(delta)
