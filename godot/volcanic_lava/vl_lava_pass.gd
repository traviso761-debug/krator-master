extends Node3D
## CANONICAL KRATOR ACTIVE VOLCANIC LAVA, `KLava` BINGHAM FLOWS & CONVECTIVE CRUST-AND-MELT PASS
## (`godot/volcanic_lava/vl_lava_pass.gd`).
##
## Implements Krator's MAGFLOW-family `KLava` (`godot/tests/terrain/klava.gd`) Bingham cellular-automaton
## lava flows and `ATMOS.lavaMaterial` (`godot/shaders/krator_lava.gdshader`) dual-Voronoi crust-and-melt
## surfaces across all 16 active volcanic stations in Biome Testbed & `Krator.exe`:
##   - Convective Lava Lakes & Sumps (`mode = 0`): `throne/caldera-rim`, `twins/trap-red-cistern`,
##     `godthrone/summit` throat, `rheolith/throat` (`580-750 C` deep conduit floor glow).
##   - Channeled Pyroducts, Lavafalls & Shear Clefts (`mode = 1`): `throne/lava-tube`, `godthrone/tube`,
##     `throne/lava-delta` 280 m Pali lavafall, and pressure-ridge tumulus / obsidian dome shear clefts on
##     `firebliss/mons`, `firebliss/glass`, `highrift/coulee`, `throne/blast`, and `godthrone/fumarole`.
##   - Live `KLava` Bingham Cellular-Automaton Lobes (`mode = 2`, `< 30 ms` budgeted, `-1.25 m` front-skirted):
##     `throne/rift-vents`, `throne/shoulder-flows`, `throne/lava-delta`, `godthrone/summit`,
##     `godthrone/scarp`, `throne/kipuka-frontier`, and `firebliss/glass`.
##   - Localized flickering warm lava `OmniLight3D` underglow, rising incandescent spatter embers,
##     billowing littoral `laze` & fumarole steam plumes, `ActiveLavaSurface` group tagging, and `KHazard`s.
##   - Strictly NEVER touches `WorldEnvironment` or `volumetric_fog_emission_energy` (stays `0.0`).

const KLavaSim := preload("res://tests/terrain/klava.gd")
const KRand := preload("res://tests/rand/krand.gd")
const LavaShader := preload("res://shaders/krator_lava.gdshader")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const LAVA_STATIONS := {
	"throne/caldera-rim": "caldera_lake",
	"throne/lava-delta": "littoral_delta",
	"throne/lava-tube": "pyroduct_tube",
	"throne/rift-vents": "fissure_klava",
	"throne/shoulder-flows": "klava_lobes",
	"throne/kipuka-frontier": "kipuka_margin",
	"throne/blast": "phreatic_scars",
	"godthrone/summit": "summit_overflow",
	"godthrone/tube": "pyroduct_tube",
	"godthrone/scarp": "cooling_lobes",
	"godthrone/fumarole": "vent_cracks",
	"twins/trap-red-cistern": "cistern_sump",
	"firebliss/mons": "dome_cracks",
	"firebliss/glass": "obsidian_coulee",
	"highrift/coulee": "inflation_cracks",
	"rheolith/throat": "deep_throat",
}

const EXCLUDE_SUBSTRINGS := [
	"bark", "pagoda", "fung", "flesh", "mushroom", "shroom", "fern", "leaf",
	"moss", "lichen", "pine", "tree", "frond", "card", "host_solid", "kcavern",
	"drained", "column", "boulder", "stone", "splat", "bomb", "kerb", "ashlar",
	"aufeis", "glacier", "ice", "tarn", "acidpool", "spring", "water", "terrain",
]

var _root: Node3D = null
var _tex_cache: Dictionary = {}
var _rock_mats: Dictionary = {}
var _puff_tex: ImageTexture = null
var _assets_ready: bool = false

var _active_key: String = ""
var _active_subkind: String = ""
var _clock: float = 0.0

var _lava_shader_mats: Array[ShaderMaterial] = []
var _steam_draw_mats: Array[StandardMaterial3D] = []
var _flicker_lights: Array[Dictionary] = []
var _upgraded_restore: Array[Dictionary] = []
var _added_hazard_ids: Array[String] = []
var _last_hazard_world: Variant = null

# Public telemetry for tests & inspector
var last_stats: Dictionary = {}
var current_night_k: float = 0.0
var current_erupt_k: float = 0.16


static func handles_station(biome_id: String, station_id: String) -> bool:
	var k: String = biome_id + "/" + station_id
	return LAVA_STATIONS.has(k)


func _ready() -> void:
	_root = Node3D.new()
	_root.name = "VolcanicLavaPass"
	add_child(_root)
	set_process(true)


func _ensure_root() -> void:
	if _root == null:
		_root = Node3D.new()
		_root.name = "VolcanicLavaPass"
		add_child(_root)


func clear_pass() -> void:
	# Restore any upgraded external meshes cleanly on station switch
	for rec: Dictionary in _upgraded_restore:
		var n_v: Variant = rec.get("node")
		if is_instance_valid(n_v):
			if rec.has("orig_mm") and n_v is MultiMeshInstance3D:
				(n_v as MultiMeshInstance3D).multimesh = rec.get("orig_mm") as MultiMesh
				continue
			var mi: MeshInstance3D = n_v as MeshInstance3D
			if mi != null:
				var orig_mat: Material = rec.get("orig_override") as Material
				mi.material_override = orig_mat
				mi.visible = bool(rec.get("orig_vis", true))
				if not bool(rec.get("orig_meta", false)):
					if mi.has_meta("is_active_lava"):
						mi.remove_meta("is_active_lava")
					if mi.is_in_group("ActiveLavaSurface"):
						mi.remove_from_group("ActiveLavaSurface")
	_upgraded_restore.clear()

	# Remove hazards registered by this pass
	if is_instance_valid(_last_hazard_world):
		var hw_obj: Object = _last_hazard_world as Object
		var hset_v: Variant = hw_obj.get("hazards")
		if hset_v is Object and (hset_v as Object).has_method("remove"):
			var hset_o: Object = hset_v as Object
			for hid: String in _added_hazard_ids:
				hset_o.call("remove", hid)
	_added_hazard_ids.clear()
	_last_hazard_world = null

	_active_key = ""
	_active_subkind = ""
	_lava_shader_mats.clear()
	_steam_draw_mats.clear()
	_flicker_lights.clear()

	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_key == "":
		return
	var dt: float = clampf(delta, 0.0, 0.1)
	_clock += dt
	_sync_live_state()


func sync_now() -> void:
	_sync_live_state()


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	_puff_tex = _build_radial_alpha_texture(64, 2.15)
	var lib_dir: String = _repo_root() + "/core/materials/library/"
	_rock_mats["vesicular_basalt"] = _make_rock_pbr(lib_dir + "rock.basalt.vesicular", Color(0.24, 0.22, 0.22), 0.86, 0.03, 0.22)
	_rock_mats["oxidised_scoria"] = _make_rock_pbr(lib_dir + "rock.basalt.oxidised", Color(0.34, 0.19, 0.15), 0.88, 0.03, 0.24)
	_rock_mats["aa_clinker"] = _make_rock_pbr(lib_dir + "ground.lava.aa", Color(0.20, 0.19, 0.19), 0.90, 0.02, 0.24)
	_rock_mats["tibasalt"] = _make_rock_pbr(lib_dir + "rock.basalt.titanium", Color(0.28, 0.29, 0.33), 0.82, 0.08, 0.20)
	_rock_mats["hyaloclastite"] = _make_rock_pbr(lib_dir + "rock.basalt.pillow", Color(0.14, 0.15, 0.17), 0.36, 0.08, 0.26)
	_rock_mats["obsidian"] = _make_rock_pbr(lib_dir + "stone.obsidian", Color(0.12, 0.13, 0.16), 0.18, 0.12, 0.30)
	_rock_mats["obsidian_pancake"] = _make_rock_pbr(lib_dir + "stone.obsidian.pancake_flaked", Color(0.18, 0.18, 0.22), 0.22, 0.10, 0.26)


func _make_rock_pbr(folder_abs: String, tint: Color, rough: float, metal: float, tri_scale: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_BACK
	var at: Texture2D = _tex(folder_abs + "/albedo.jpg", "albedo")
	if at == null:
		at = _tex(folder_abs + "/albedo.png", "albedo")
	if at != null:
		m.albedo_texture = at
	var nt: Texture2D = _tex(folder_abs + "/normal.jpg", "normal")
	if nt == null:
		nt = _tex(folder_abs + "/normal.png", "normal")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = 1.15
	var rt: Texture2D = _tex(folder_abs + "/roughness.png", "data")
	if rt == null:
		rt = _tex(folder_abs + "/roughness.jpg", "data")
	if rt != null:
		m.roughness_texture = rt
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(tri_scale, tri_scale, tri_scale)
	return m


static func _build_radial_alpha_texture(sz: int, power: float) -> ImageTexture:
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c: float = float(sz - 1) * 0.5
	for y: int in sz:
		for x: int in sz:
			var dx: float = (float(x) - c) / c
			var dy: float = (float(y) - c) / c
			var a: float = pow(clampf(1.0 - sqrt(dx * dx + dy * dy), 0.0, 1.0), power)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _make_lava_material(
	mode_i: int,
	opts: Dictionary = {}
) -> ShaderMaterial:
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = LavaShader
	sm.set_shader_parameter("mode", mode_i)
	var anc: Vector2 = opts.get("anchor_xz", Vector2.ZERO) as Vector2 if opts.get("anchor_xz") is Vector2 else Vector2.ZERO
	var fvel: Vector2 = opts.get("flow_vel", Vector2.ZERO) as Vector2 if opts.get("flow_vel") is Vector2 else Vector2.ZERO
	sm.set_shader_parameter("anchor_xz", anc)
	sm.set_shader_parameter("flow_vel", fvel)
	sm.set_shader_parameter("channel_width", float(opts.get("channel_width", 10.0)))
	sm.set_shader_parameter("flow_speed", float(opts.get("flow_speed", 1.1)))
	sm.set_shader_parameter("scale_factor", float(opts.get("scale_factor", 1.0)))
	sm.set_shader_parameter("crack_scale", float(opts.get("crack_scale", 1.0)))
	sm.set_shader_parameter("heat_scale", float(opts.get("heat_scale", 1.0)))
	sm.set_shader_parameter("temp_bias", float(opts.get("temp_bias", 0.0)))
	sm.set_shader_parameter("erupt_k", float(opts.get("erupt_k", 0.16)))
	sm.set_shader_parameter("night_k", current_night_k)
	sm.set_shader_parameter("swell_amp", float(opts.get("swell_amp", 1.0 if mode_i == 0 else 0.0)))
	sm.set_shader_parameter("emission_energy", float(opts.get("emission_energy", 1.0)))
	sm.set_shader_parameter("day_gain", float(opts.get("day_gain", 2.65)))
	sm.set_shader_parameter("night_gain", float(opts.get("night_gain", 4.75)))
	sm.set_shader_parameter("shimmer_amp", float(opts.get("shimmer_amp", 0.14)))
	sm.set_shader_parameter("crust_uv_scale", float(opts.get("crust_uv_scale", 0.11)))

	var domes_in: Variant = opts.get("vent_domes", [])
	var domes_arr: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]
	if domes_in is Array:
		var da: Array = domes_in as Array
		for di: int in mini(4, da.size()):
			if da[di] is Vector4:
				domes_arr[di] = da[di] as Vector4
	sm.set_shader_parameter("vent_domes", domes_arr)

	var crust_folder: String = str(opts.get("crust_folder", "ground.lava.crust"))
	var lib_dir: String = _repo_root() + "/core/materials/library/" + crust_folder
	var c_alb: Texture2D = _tex(lib_dir + "/albedo.jpg", "albedo")
	if c_alb != null:
		sm.set_shader_parameter("crust_albedo_tex", c_alb)
		sm.set_shader_parameter("has_crust_albedo", true)
	var c_nrm: Texture2D = _tex(lib_dir + "/normal.jpg", "normal")
	if c_nrm != null:
		sm.set_shader_parameter("crust_normal_tex", c_nrm)
		sm.set_shader_parameter("has_crust_normal", true)
	var c_rgh: Texture2D = _tex(lib_dir + "/roughness.png", "data")
	if c_rgh != null:
		sm.set_shader_parameter("crust_rough_tex", c_rgh)
		sm.set_shader_parameter("has_crust_rough", true)

	sm.set_meta("base_erupt_k", float(opts.get("erupt_k", 0.16)))
	_lava_shader_mats.append(sm)
	return sm


func _tag_active_lava(mi: MeshInstance3D) -> void:
	if mi == null:
		return
	mi.set_meta("is_active_lava", true)
	if not mi.is_in_group("ActiveLavaSurface"):
		mi.add_to_group("ActiveLavaSurface")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_lava_mesh_instance(nm: String, mesh_obj: Mesh, mat: ShaderMaterial, stats: Dictionary) -> MeshInstance3D:
	if mesh_obj == null:
		return null
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh_obj
	mi.material_override = mat
	_tag_active_lava(mi)
	_root.add_child(mi)
	stats["lava_surfaces"] = int(stats["lava_surfaces"]) + 1
	return mi


func _add_rock_mesh_instance(nm: String, mesh_obj: Mesh, mat_key: String) -> MeshInstance3D:
	if mesh_obj == null:
		return null
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh_obj
	var rmat: Material = _rock_mats.get(mat_key) as Material
	if rmat != null:
		mi.material_override = rmat
	_root.add_child(mi)
	return mi


# ==============================================================================
# ENTRY POINT: `apply_station`
# ==============================================================================

func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world = null
) -> Dictionary:
	_ensure_root()
	clear_pass()
	var key: String = biome_id + "/" + station_id
	if not LAVA_STATIONS.has(key) or sampler == null:
		return {}

	_ensure_assets()
	var subkind: String = str(LAVA_STATIONS[key])
	_active_key = key
	_active_subkind = subkind
	_last_hazard_world = hazard_world
	_root.visible = true

	# Sync initial day/night state before creating materials so `night_k` starts accurate on frame 0
	_update_sky_factors()

	var stats: Dictionary = {
		"biome": biome_id,
		"station": station_id,
		"subkind": subkind,
		"upgraded_meshes": 0,
		"klava_cells": 0,
		"klava_steps": 0,
		"lava_surfaces": 0,
		"spatter_cones": 0,
		"omni_lights": 0,
		"steam_plumes": 0,
		"ember_emitters": 0,
		"hazards": 0,
	}

	# 1. Scan & upgrade any existing exported or sibling-pass flat lava meshes
	_scan_and_upgrade_existing_lava(world_root, subkind, stats)

	# 2. Build station-specific canonical hero lava landforms, `KLava` Bingham flows, lights & hazards
	match key:
		"throne/caldera-rim":
			_build_throne_caldera_rim(world_root, sampler, hazard_world, stats)
		"throne/lava-delta":
			_build_throne_lava_delta(sampler, hazard_world, stats)
		"throne/lava-tube":
			_build_throne_lava_tube(sampler, hazard_world, stats)
		"throne/rift-vents":
			_build_throne_rift_vents(sampler, hazard_world, stats)
		"throne/shoulder-flows":
			_build_throne_shoulder_flows(sampler, hazard_world, stats)
		"throne/kipuka-frontier":
			_build_throne_kipuka_frontier(sampler, hazard_world, stats)
		"throne/blast":
			_build_throne_blast_scars(sampler, hazard_world, stats)
		"godthrone/summit":
			_build_godthrone_summit(sampler, hazard_world, stats)
		"godthrone/tube":
			_build_godthrone_tube(sampler, hazard_world, stats)
		"godthrone/scarp":
			_build_godthrone_scarp(sampler, hazard_world, stats)
		"godthrone/fumarole":
			_build_godthrone_fumarole(sampler, hazard_world, stats)
		"twins/trap-red-cistern":
			_build_twins_red_cistern(sampler, hazard_world, stats)
		"firebliss/mons":
			_build_firebliss_mons(sampler, hazard_world, stats)
		"firebliss/glass":
			_build_firebliss_glass(sampler, hazard_world, stats)
		"highrift/coulee":
			_build_highrift_coulee(sampler, hazard_world, stats)
		"rheolith/throat":
			_build_rheolith_throat(sampler, hazard_world, stats)

	sync_now()
	last_stats = stats
	return stats


# ==============================================================================
# 1. SCAN & UPGRADE EXISTING EXPORTED / SIBLING LAVA MESHES
# ==============================================================================

func _scan_and_upgrade_existing_lava(world_root: Node3D, subkind: String, stats: Dictionary) -> void:
	var roots_to_scan: Array[Node] = []
	if world_root != null:
		roots_to_scan.append(world_root)
	var host_p: Node = get_parent()
	if host_p != null:
		for prop_nm: String in ["tw_station_pass", "mvg_region_pass", "rs_region_pass", "oh_region_pass"]:
			var p_v: Variant = host_p.get(prop_nm)
			if p_v is Node and p_v != self:
				roots_to_scan.append(p_v as Node)

	for r_node: Node in roots_to_scan:
		_traverse_for_lava_meshes(r_node, subkind, stats)


func _traverse_for_lava_meshes(node: Node, subkind: String, stats: Dictionary) -> void:
	if node == null or node == self or node == _root:
		return
	var nm_low: String = node.name.to_lower()
	if nm_low in ["terrain", "farterrain", "water", "farwater", "items", "hazards"]:
		return

	# Special upgrade of `tw_station_look`'s `RedCisternMoltenLavaPond` group
	if nm_low == "redcisternmoltenlavapond":
		var idx_c: int = 0
		for ch_rc: Node in node.get_children():
			if ch_rc is MeshInstance3D:
				var mi_rc: MeshInstance3D = ch_rc as MeshInstance3D
				_upgraded_restore.append({
					"node": mi_rc,
					"orig_override": mi_rc.material_override,
					"orig_vis": mi_rc.visible,
					"orig_meta": mi_rc.has_meta("is_active_lava"),
				})
				if idx_c == 0:
					var rc_mat: ShaderMaterial = _make_lava_material(0, {
						"scale_factor": 0.48,
						"crack_scale": 1.35,
						"heat_scale": 1.25,
						"temp_bias": 0.08,
						"erupt_k": 0.34,
						"swell_amp": 0.22,
					})
					mi_rc.material_override = rc_mat
					_tag_active_lava(mi_rc)
					stats["upgraded_meshes"] = int(stats["upgraded_meshes"]) + 1
				else:
					# Hide static 9-gon cylinder crust discs since dual-Voronoi plates render dynamic crust
					mi_rc.visible = false
				idx_c += 1
		return

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if _is_upgradeable_active_lava_mesh(mi):
			_upgraded_restore.append({
				"node": mi,
				"orig_override": mi.material_override,
				"orig_vis": mi.visible,
				"orig_meta": mi.has_meta("is_active_lava"),
			})
			var is_stream: bool = subkind == "pyroduct_tube" or nm_low.contains("stream") or nm_low.contains("channel") or nm_low.contains("skylight")
			var up_mat: ShaderMaterial = _make_lava_material(1 if is_stream else 0, {
				"scale_factor": 0.22 if is_stream else 0.45,
				"crack_scale": 1.45,
				"heat_scale": 1.20,
				"flow_speed": 1.05,
				"channel_width": 12.0,
				"swell_amp": 0.0 if is_stream else 0.24,
			})
			mi.material_override = up_mat
			_tag_active_lava(mi)
			stats["upgraded_meshes"] = int(stats["upgraded_meshes"]) + 1

	for ch: Node in node.get_children():
		_traverse_for_lava_meshes(ch, subkind, stats)


func _is_upgradeable_active_lava_mesh(mi: MeshInstance3D) -> bool:
	if mi == null or mi.mesh == null:
		return false
	if mi.has_meta("is_active_lava") and bool(mi.get_meta("is_active_lava")):
		return true
	if mi.has_meta("lava") and bool(mi.get_meta("lava")):
		return true

	var nm: String = mi.name.to_lower()
	if nm in ["summitventthroatshadow", "lavatubeskylightshadow"]:
		return true

	var kmeta: Dictionary = mi.get_meta("krator", {}) as Dictionary if (mi.has_meta("krator") and mi.get_meta("krator") is Dictionary) else {}
	var mat_nm: String = ""
	if mi.material_override != null:
		mat_nm = mi.material_override.resource_name.to_lower()
	elif mi.mesh.get_surface_count() > 0 and mi.mesh.surface_get_material(0) != null:
		mat_nm = mi.mesh.surface_get_material(0).resource_name.to_lower()

	var combined: String = (nm + " " + str(kmeta.get("id", "")) + " " + str(kmeta.get("name", "")) + " " + str(kmeta.get("label", "")) + " " + mat_nm).to_lower()
	for bad: String in EXCLUDE_SUBSTRINGS:
		if combined.contains(bad):
			return false

	for hit: String in [
		"lavalake", "lava_lake", "lava lake",
		"lavapond", "lava_pond", "lava pond",
		"lavasump", "lava_sump", "lava sump",
		"lavastream", "lava_stream", "lava stream",
		"lavachannel", "lava_channel", "lava channel",
		"molten_lava", "moltenlava", "magma_pond", "magma_lake", "active_lava",
	]:
		if combined.contains(hit):
			return true
	return false


# ==============================================================================
# 2. REAL `KLava` BINGHAM CELLULAR-AUTOMATON FLOW SIMULATOR & MESH BUILDER
# ==============================================================================

func _run_klava_flow_on_box(
	sampler: RefCounted,
	x0: float,
	z0: float,
	nx: int,
	nz: int,
	cs: float,
	vent_specs: Array,
	run_seconds: float,
	seed_i: int,
	opts: Dictionary,
	hazard_world,
	stats: Dictionary
) -> MeshInstance3D:
	var n_total: int = nx * nz
	var heights: PackedFloat32Array = PackedFloat32Array()
	heights.resize(n_total)

	var avoid_water: bool = bool(opts.get("avoid_water", true))
	var avoid_crowns: bool = bool(opts.get("avoid_crowns", false))
	var crowns: PackedVector3Array = PackedVector3Array()
	if avoid_crowns and sampler.get("existing_crowns") is PackedVector3Array:
		crowns = sampler.get("existing_crowns") as PackedVector3Array

	for j: int in nz:
		var wz: float = z0 + float(j) * cs
		for i: int in nx:
			var wx: float = x0 + float(i) * cs
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			if avoid_water:
				var wh: float = float(sampler.call("water_h", wx, wz))
				if wh > gh - 0.25:
					# Slight virtual dam at wet pools/streams so terrestrial Bingham lobes deflect naturally around water
					gh = maxf(gh, wh + 4.5)
			if avoid_crowns and not crowns.is_empty():
				for cr: Vector3 in crowns:
					var dx_c: float = wx - cr.x
					var dz_c: float = wz - cr.y
					var r_lim: float = cr.z + 3.5
					if dx_c * dx_c + dz_c * dz_c < r_lim * r_lim:
						gh += 6.0
						break
			heights[j * nx + i] = gh

	var sim_opt: Dictionary = {
		"seed": seed_i,
		"rough": float(opts.get("rough", 0.38)),
		"hmin": 0.03,
		"edge": str(opts.get("edge", "drain")),
		"cfl": float(opts.get("cfl", 1.5)),
		"dtMin": float(opts.get("dt_min", 22.0)),
		"dtMax": float(opts.get("dt_max", 55.0)),
	}
	if opts.has("rheo") and opts["rheo"] is Dictionary:
		sim_opt["rheo"] = opts["rheo"]

	var sim: KLava = KLavaSim.new(heights, nx, nz, x0, z0, cs, sim_opt)
	for vs_v: Variant in vent_specs:
		if not (vs_v is Dictionary):
			continue
		var vs: Dictionary = vs_v as Dictionary
		var vx: float = clampf(float(vs.get("x", x0 + float(nx) * cs * 0.5)), x0 + cs * 2.0, x0 + float(nx - 3) * cs)
		var vz: float = clampf(float(vs.get("z", z0 + float(nz) * cs * 0.5)), z0 + cs * 2.0, z0 + float(nz - 3) * cs)
		var vr: float = maxf(float(vs.get("r", cs * 1.35)), cs * 0.85)
		var vq: float = float(vs.get("Q", 16.0))
		var vt: float = float(vs.get("T", 1415.0))
		sim.vent({"x": vx, "z": vz, "r": vr, "Q": vq, "T": vt})

		if bool(vs.get("build_cone", true)):
			var cone_r: float = float(vs.get("cone_r", maxf(vr * 1.35, 8.5)))
			var cone_h: float = float(vs.get("cone_h", clampf(cone_r * 0.34, 2.6, 6.8)))
			_build_spatter_cone_collar(sampler, vx, vz, cone_r, cone_h, seed_i + int(vx * 3.0), str(opts.get("cone_mat", "oxidised_scoria")), true, stats)

	# Step `KLava` within a strict `< 28 ms` CPU budget
	var t_budget_end: int = Time.get_ticks_usec() + 28000
	var target_t: float = run_seconds
	var max_iters: int = int(opts.get("max_steps", 80))
	var iters: int = 0
	while sim.t < target_t - 1e-4 and iters < max_iters:
		var dt_s: float = minf(sim.dt_next, target_t - sim.t)
		sim.step(dt_s)
		iters += 1
		if Time.get_ticks_usec() >= t_budget_end:
			break

	stats["klava_steps"] = int(stats["klava_steps"]) + sim.steps

	# Compute mean flow velocity & active cell count
	var active_flags: PackedByteArray = PackedByteArray()
	active_flags.resize(n_total)
	active_flags.fill(0)

	var active_count: int = 0
	var wx_acc: float = 0.0
	var wz_acc: float = 0.0
	var w_tot: float = 0.0
	var cx_acc: float = 0.0
	var cz_acc: float = 0.0

	for k: int in n_total:
		var hh: float = float(sim.h[k])
		var dp: float = float(sim.dep[k])
		if hh > 0.035 or dp > 0.10:
			active_flags[k] = 1
			active_count += 1
			var i_c: int = k % nx
			var j_c: int = int((k - i_c) / nx)
			cx_acc += x0 + float(i_c) * cs
			cz_acc += z0 + float(j_c) * cs
			if hh > 0.035:
				wx_acc += float(sim.vx[k]) * hh
				wz_acc += float(sim.vz[k]) * hh
				w_tot += hh

	stats["klava_cells"] = int(stats["klava_cells"]) + maxi(sim.molten, active_count)
	if active_count == 0:
		return null

	var mean_vel: Vector2 = Vector2(wx_acc / w_tot, wz_acc / w_tot) if w_tot > 1e-4 else Vector2(0.18, 0.14)
	if mean_vel.length() < 0.08:
		mean_vel = mean_vel.normalized() * 0.16 if mean_vel.length() > 1e-4 else Vector2(0.16, 0.12)

	# Build tightly terrain-seated, `-1.25 m` front-skirted indexed `ArrayMesh`
	var lobe_mesh: ArrayMesh = _build_klava_lobe_mesh(sampler, sim, active_flags, float(opts.get("lift", 0.16)))
	if lobe_mesh == null:
		return null

	var lobe_mat: ShaderMaterial = _make_lava_material(2, {
		"anchor_xz": Vector2(x0, z0),
		"flow_vel": mean_vel,
		"scale_factor": float(opts.get("scale_factor", 0.36)),
		"crack_scale": float(opts.get("crack_scale", 1.25)),
		"heat_scale": float(opts.get("heat_scale", 1.15)),
		"temp_bias": float(opts.get("temp_bias", 0.0)),
		"erupt_k": float(opts.get("erupt_k", 0.20)),
		"crust_folder": str(opts.get("crust_folder", "ground.lava.aa")),
		"crust_uv_scale": 0.13,
	})
	var mi: MeshInstance3D = _add_lava_mesh_instance(str(opts.get("name", "KLavaBinghamFlow")), lobe_mesh, lobe_mat, stats)

	# Register `lava` hazard zones over active centroid + front lobes
	var mean_x: float = cx_acc / float(active_count)
	var mean_z: float = cz_acc / float(active_count)
	var mean_y: float = float(sampler.call("terrain_h", mean_x, mean_z))
	var approx_r: float = clampf(sqrt(float(active_count)) * cs * 0.56, 12.0, 140.0)
	_register_hazard(hazard_world, "klava_flow_%d" % seed_i, Vector3(mean_x, mean_y - 1.0, mean_z), {
		"kind": "lava",
		"danger": 1.0,
		"dose": 18.0,
		"shape": {"type": "cyl", "r": approx_r, "h": 8.0},
		"radiant": {"reach": 10.0, "dose": 2.4, "danger": 0.45},
		"look": false,
	}, stats)

	# Sample `sim.front()` to place a front-toe hazard & warm front light if large
	var fronts: Array = sim.front()
	if not fronts.is_empty():
		var f_mid: Vector2 = fronts[int(fronts.size() / 2)] as Vector2
		var fy: float = float(sampler.call("terrain_h", f_mid.x, f_mid.y))
		_register_hazard(hazard_world, "klava_front_%d" % seed_i, Vector3(f_mid.x, fy - 0.8, f_mid.y), {
			"kind": "heat",
			"danger": 0.80,
			"dose": 4.2,
			"shape": {"type": "cyl", "r": maxf(cs * 2.5, 14.0), "h": 5.0},
			"look": false,
		}, stats)

	return mi


func _build_klava_lobe_mesh(
	sampler: RefCounted,
	sim: KLava,
	active_flags: PackedByteArray,
	lift: float
) -> ArrayMesh:
	var nx: int = sim.nx
	var nz: int = sim.nz
	var cs: float = sim.cs
	var x0: float = sim.x0
	var z0: float = sim.z0
	var n_total: int = nx * nz

	# Mark 1-ring margin skirt vertices adjacent to any active cell so `sim.front()` margins plunge `-1.25 m` into ground
	var include_v: PackedByteArray = PackedByteArray()
	include_v.resize(n_total)
	include_v.fill(0)

	for j: int in range(nz - 1):
		for i: int in range(nx - 1):
			var a: int = j * nx + i
			var b: int = a + 1
			var c: int = a + nx
			var d: int = c + 1
			if active_flags[a] == 1 or active_flags[b] == 1 or active_flags[c] == 1 or active_flags[d] == 1:
				include_v[a] = 1
				include_v[b] = 1
				include_v[c] = 1
				include_v[d] = 1

	var v_remap: PackedInt32Array = PackedInt32Array()
	v_remap.resize(n_total)
	v_remap.fill(-1)

	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()

	for j: int in nz:
		var wz: float = z0 + float(j) * cs
		for i: int in nx:
			var k: int = j * nx + i
			if include_v[k] == 0:
				continue
			var wx: float = x0 + float(i) * cs
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			v_remap[k] = verts.size()
			if active_flags[k] == 1:
				var hh: float = float(sim.h[k])
				var dp: float = float(sim.dep[k])
				var eff_h: float = clampf(hh + dp * 0.55, 0.22, 4.8)
				var heat_k: float = float(sim.heat(k))
				if hh <= 0.035 and dp > 0.10:
					heat_k = 0.10
				else:
					heat_k = clampf(heat_k, 0.12, 1.0)
				verts.append(Vector3(wx, gh + eff_h + lift, wz))
				uvs.append(Vector2(float(i) * cs * 0.1, float(j) * cs * 0.1))
				cols.append(Color(heat_k, 1.0, clampf(eff_h / 3.4, 0.06, 1.0), 1.0))
			else:
				# Skirted `-1.25 m` below exact `sampler.terrain_h` so ZERO lobe margins ever float on steep slopes!
				verts.append(Vector3(wx, gh - 1.25, wz))
				uvs.append(Vector2(float(i) * cs * 0.1, float(j) * cs * 0.1))
				cols.append(Color(0.05, 1.0, 0.12, 0.0))

	var idxs: PackedInt32Array = PackedInt32Array()
	for j: int in range(nz - 1):
		for i: int in range(nx - 1):
			var a: int = j * nx + i
			var b: int = a + 1
			var c: int = a + nx
			var d: int = c + 1
			if active_flags[a] == 0 and active_flags[b] == 0 and active_flags[c] == 0 and active_flags[d] == 0:
				continue
			var ia: int = v_remap[a]
			var ib: int = v_remap[b]
			var ic: int = v_remap[c]
			var id: int = v_remap[d]
			if ia < 0 or ib < 0 or ic < 0 or id < 0:
				continue
			idxs.append(ia); idxs.append(ib); idxs.append(ic)
			idxs.append(ib); idxs.append(id); idxs.append(ic)

	if verts.is_empty() or idxs.is_empty():
		return null

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	return _commit_indexed_mesh(verts, norms, uvs, cols, idxs)


static func _find_upper_dry_vent_in_box(
	sampler: RefCounted,
	x0: float,
	z0: float,
	span_x: float,
	span_z: float,
	prefer_u: Vector2
) -> Vector2:
	var best_pt: Vector2 = Vector2(x0 + span_x * prefer_u.x, z0 + span_z * prefer_u.y)
	var best_score: float = -1e12
	for gj: int in range(2, 11):
		var uz: float = float(gj) / 12.0
		var wz: float = z0 + span_z * uz
		for gi: int in range(2, 11):
			var ux: float = float(gi) / 12.0
			var wx: float = x0 + span_x * ux
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			var wh: float = float(sampler.call("water_h", wx, wz))
			if gh <= wh + 1.0:
				continue
			var d_pref: float = Vector2(ux - prefer_u.x, uz - prefer_u.y).length()
			var score: float = gh - d_pref * 18.0
			if score > best_score:
				best_score = score
				best_pt = Vector2(wx, wz)
	return best_pt


# ==============================================================================
# 3. REUSABLE PROCEDURAL VOLCANIC LANDFORM & LAVA SURFACE BUILDERS
# ==============================================================================

static func _compute_smooth_normals(verts: PackedVector3Array, idxs: PackedInt32Array) -> PackedVector3Array:
	var norms: PackedVector3Array = PackedVector3Array()
	norms.resize(verts.size())
	norms.fill(Vector3.ZERO)
	var n_tris: int = int(idxs.size() / 3)
	for ti: int in n_tris:
		var i0: int = idxs[ti * 3]
		var i1: int = idxs[ti * 3 + 1]
		var i2: int = idxs[ti * 3 + 2]
		var v0: Vector3 = verts[i0]
		var v1: Vector3 = verts[i1]
		var v2: Vector3 = verts[i2]
		var fn: Vector3 = (v2 - v0).cross(v1 - v0)
		norms[i0] += fn
		norms[i1] += fn
		norms[i2] += fn
	for vi: int in norms.size():
		var nv: Vector3 = norms[vi]
		norms[vi] = nv.normalized() if nv.length_squared() > 1e-8 else Vector3.UP
	return norms


static func _commit_indexed_mesh(
	verts: PackedVector3Array,
	norms: PackedVector3Array,
	uvs: PackedVector2Array,
	cols: PackedColorArray,
	idxs: PackedInt32Array
) -> ArrayMesh:
	if verts.is_empty() or idxs.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idxs
	var am: ArrayMesh = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return am


func _build_lobed_lava_lake_mesh(
	sampler: RefCounted,
	cx: float,
	cz: float,
	level_y: float,
	base_r: float,
	n_rings: int,
	n_segs: int,
	wobble_amp: float,
	clamp_to_pit: bool
) -> ArrayMesh:
	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idxs: PackedInt32Array = PackedInt32Array()

	# Center vertex
	verts.append(Vector3(cx, level_y, cz))
	uvs.append(Vector2(0.5, 0.5))
	cols.append(Color(1.0, 1.0, 1.0, 1.0))

	# Rings 1..n_rings + 1 outer skirt ring (`n_rings + 1`) tucked `-1.5 m` below shore
	var total_rings: int = n_rings + 1
	for ri: int in range(1, total_rings + 1):
		var is_skirt: bool = (ri == total_rings)
		var t_r: float = 1.04 if is_skirt else (float(ri) / float(n_rings))
		var shore_open: float = 0.0 if is_skirt else clampf(1.0 - pow(t_r, 3.2), 0.0, 1.0)
		for si: int in n_segs:
			var ang: float = float(si) / float(n_segs) * TAU
			var lobe_wob: float = 1.0 + wobble_amp * (
				0.50 * sin(2.0 * ang + 0.6) +
				0.34 * sin(3.0 * ang + 1.1) +
				0.22 * sin(5.0 * ang + 2.3)
			)
			var rad: float = base_r * lobe_wob * t_r
			var wx: float = cx + cos(ang) * rad
			var wz: float = cz + sin(ang) * rad
			var wy: float = level_y
			if is_skirt:
				var gh_s: float = float(sampler.call("terrain_h", wx, wz))
				wy = minf(level_y, gh_s) - 1.55
			elif clamp_to_pit and t_r > 0.86 and sampler != null:
				var gh_p: float = float(sampler.call("terrain_h", wx, wz))
				if gh_p > level_y + 0.35:
					shore_open *= 0.20
			verts.append(Vector3(wx, wy, wz))
			uvs.append(Vector2(0.5 + 0.5 * cos(ang) * t_r, 0.5 + 0.5 * sin(ang) * t_r))
			cols.append(Color(1.0, shore_open, 1.0, 1.0))

	# Center triangle fan
	for si: int in n_segs:
		var n1: int = 1 + si
		var n2: int = 1 + ((si + 1) % n_segs)
		idxs.append(0); idxs.append(n2); idxs.append(n1)

	# Annular rings
	for ri: int in range(1, total_rings):
		var row_a: int = 1 + (ri - 1) * n_segs
		var row_b: int = 1 + ri * n_segs
		for si: int in n_segs:
			var si_next: int = (si + 1) % n_segs
			var a0: int = row_a + si
			var a1: int = row_a + si_next
			var b0: int = row_b + si
			var b1: int = row_b + si_next
			idxs.append(a0); idxs.append(a1); idxs.append(b0)
			idxs.append(a1); idxs.append(b1); idxs.append(b0)

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	return _commit_indexed_mesh(verts, norms, uvs, cols, idxs)


func _build_channeled_stream_mesh(
	sampler: RefCounted,
	pts_3d: Array[Vector3],
	half_widths: PackedFloat32Array,
	use_sampler_y: bool,
	lift_y: float,
	levee_raise: float,
	skirt_drop: float
) -> ArrayMesh:
	var n_pts: int = pts_3d.size()
	if n_pts < 2:
		return null

	# 6 vertices across each cross-section:
	#   0: left grounded outer skirt (`UV.x = 0.00`, `-skirt_drop`)
	#   1: left clinker levee crest  (`UV.x = 0.05`, `+levee_raise`)
	#   2: left active shear channel (`UV.x = 0.16`, `+lift_y`)
	#   3: right active shear channel(`UV.x = 0.84`, `+lift_y`)
	#   4: right clinker levee crest (`UV.x = 0.95`, `+levee_raise`)
	#   5: right grounded outer skirt(`UV.x = 1.00`, `-skirt_drop`)
	var u_across: Array[float] = [0.00, 0.05, 0.16, 0.84, 0.95, 1.00]
	var lat_mult: Array[float] = [-1.32, -1.04, -0.78, 0.78, 1.04, 1.32]

	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idxs: PackedInt32Array = PackedInt32Array()

	var dist_along: float = 0.0
	var prev_c: Vector3 = pts_3d[0]

	for i: int in n_pts:
		var p_cur: Vector3 = pts_3d[i]
		var p_prev: Vector3 = pts_3d[maxi(0, i - 1)]
		var p_next: Vector3 = pts_3d[mini(n_pts - 1, i + 1)]
		var tan2: Vector2 = Vector2(p_next.x - p_prev.x, p_next.z - p_prev.z)
		if tan2.length_squared() < 1e-5:
			tan2 = Vector2(0.0, 1.0)
		else:
			tan2 = tan2.normalized()
		var side2: Vector2 = Vector2(-tan2.y, tan2.x)
		var hw: float = half_widths[mini(i, half_widths.size() - 1)] if not half_widths.is_empty() else 4.0

		var cy: float = p_cur.y
		if use_sampler_y and sampler != null:
			var gc: float = float(sampler.call("terrain_h", p_cur.x, p_cur.z))
			var gl_i: float = float(sampler.call("terrain_h", p_cur.x - side2.x * hw * 0.65, p_cur.z - side2.y * hw * 0.65))
			var gr_i: float = float(sampler.call("terrain_h", p_cur.x + side2.x * hw * 0.65, p_cur.z + side2.y * hw * 0.65))
			cy = minf(gc, minf(gl_i, gr_i)) + lift_y
		var cur_c: Vector3 = Vector3(p_cur.x, cy, p_cur.z)
		if i > 0:
			dist_along += cur_c.distance_to(prev_c)
		prev_c = cur_c

		for c_idx: int in 6:
			var lm: float = lat_mult[c_idx]
			var wx: float = p_cur.x + side2.x * hw * lm
			var wz: float = p_cur.z + side2.y * hw * lm
			var wy: float = cy
			if c_idx == 0 or c_idx == 5:
				var g_sk: float = float(sampler.call("terrain_h", wx, wz)) if (use_sampler_y and sampler != null) else cy
				wy = minf(cy, g_sk) - skirt_drop
			elif c_idx == 1 or c_idx == 4:
				var g_lv: float = float(sampler.call("terrain_h", wx, wz)) if (use_sampler_y and sampler != null) else cy
				wy = maxf(cy + levee_raise, g_lv + levee_raise * 0.55)
			verts.append(Vector3(wx, wy, wz))
			uvs.append(Vector2(u_across[c_idx], dist_along))
			cols.append(Color(1.0, 1.0, 1.0, 1.0))

	for r: int in range(n_pts - 1):
		var base_r: int = r * 6
		for c_i: int in 5:
			var a0: int = base_r + c_i
			var a1: int = a0 + 1
			var b0: int = a0 + 6
			var b1: int = b0 + 1
			idxs.append(a0); idxs.append(a1); idxs.append(b0)
			idxs.append(a1); idxs.append(b1); idxs.append(b0)

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	return _commit_indexed_mesh(verts, norms, uvs, cols, idxs)


func _build_spatter_cone_collar(
	sampler: RefCounted,
	cx: float,
	cz: float,
	outer_r: float,
	cone_h: float,
	seed_i: int,
	rock_mat_key: String,
	with_throat_lava: bool,
	stats: Dictionary
) -> void:
	var n_segs: int = 20
	# Radial profile: outer underground skirt -> flank base -> mid flank -> jagged crater rim -> inner crater throat wall
	var r_fracs: Array[float] = [1.18, 1.00, 0.68, 0.44, 0.30]
	var h_fracs: Array[float] = [-1.45, 0.05, 0.62, 1.00, 0.28]
	var n_prof: int = r_fracs.size()

	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idxs: PackedInt32Array = PackedInt32Array()

	# Sample 8-point perimeter min/avg terrain height so the cone sits solidly on steep slopes
	var center_g: float = float(sampler.call("terrain_h", cx, cz))
	var min_perim_g: float = center_g
	for k8: int in 8:
		var a8: float = float(k8) * (TAU / 8.0)
		var pg: float = float(sampler.call("terrain_h", cx + cos(a8) * outer_r, cz + sin(a8) * outer_r))
		min_perim_g = minf(min_perim_g, pg)

	var crater_y: float = center_g + cone_h * 0.34

	for pi: int in n_prof:
		var rf: float = r_fracs[pi]
		var hf: float = h_fracs[pi]
		for si: int in n_segs:
			var ang: float = float(si) / float(n_segs) * TAU
			var wob: float = 1.0 + 0.12 * sin(ang * 3.0 + float(seed_i) * 0.7) + 0.07 * cos(ang * 5.0 - float(seed_i) * 1.1)
			var notch: float = 1.0 - 0.34 * exp(-pow(sin((ang - float(seed_i % 7) * 0.9) * 0.5), 2.0) / 0.06)
			var rad: float = outer_r * rf * wob
			var wx: float = cx + cos(ang) * rad
			var wz: float = cz + sin(ang) * rad
			var local_g: float = float(sampler.call("terrain_h", wx, wz))
			var wy: float = local_g
			if pi == 0:
				wy = minf(local_g, min_perim_g) - 1.45
			elif pi == 1:
				wy = local_g + 0.08
			elif pi == 2:
				wy = lerpf(local_g, center_g, 0.55) + cone_h * hf * (0.85 + 0.15 * notch)
			elif pi == 3:
				wy = center_g + cone_h * (0.72 + 0.28 * wob) * notch
			else:
				wy = crater_y - 0.55

			verts.append(Vector3(wx, wy, wz))
			uvs.append(Vector2(float(si) / float(n_segs) * 4.0, float(pi) * 0.8))
			var c_shade: float = lerpf(0.52, 1.0, clampf(hf, 0.0, 1.0))
			if pi >= 3:
				cols.append(Color(c_shade * 1.12, c_shade * 0.78, c_shade * 0.68, 1.0))
			else:
				cols.append(Color(c_shade, c_shade, c_shade, 1.0))

	for pi: int in range(n_prof - 1):
		var ra: int = pi * n_segs
		var rb: int = (pi + 1) * n_segs
		for si: int in n_segs:
			var sn: int = (si + 1) % n_segs
			var a0: int = ra + si
			var a1: int = ra + sn
			var b0: int = rb + si
			var b1: int = rb + sn
			idxs.append(a0); idxs.append(b0); idxs.append(a1)
			idxs.append(a1); idxs.append(b0); idxs.append(b1)

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	var cone_mesh: ArrayMesh = _commit_indexed_mesh(verts, norms, uvs, cols, idxs)
	_add_rock_mesh_instance("SpatterConeCollar_%d" % int(stats["spatter_cones"]), cone_mesh, rock_mat_key)
	stats["spatter_cones"] = int(stats["spatter_cones"]) + 1

	if with_throat_lava:
		var throat_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, cx, cz, crater_y, outer_r * 0.33, 5, 20, 0.08, false)
		var throat_mat: ShaderMaterial = _make_lava_material(0, {
			"anchor_xz": Vector2(cx, cz),
			"scale_factor": 0.14,
			"crack_scale": 1.65,
			"heat_scale": 1.35,
			"erupt_k": 0.42,
			"swell_amp": 0.10,
		})
		_add_lava_mesh_instance("SpatterVentThroat_%d" % int(stats["spatter_cones"]), throat_mesh, throat_mat, stats)


func _build_tumulus_shear_cleft(
	sampler: RefCounted,
	cx: float,
	cz: float,
	len_m: float,
	half_w: float,
	ridge_h: float,
	yaw: float,
	rock_mat_key: String,
	temp_bias_v: float,
	stats: Dictionary
) -> void:
	# Sculpt two flanking fractured pressure-ridge carapace shoulders + a recessed glowing axial magma crack between them!
	var dir2: Vector2 = Vector2(cos(yaw), sin(yaw))
	var lat2: Vector2 = Vector2(-dir2.y, dir2.x)

	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idxs: PackedInt32Array = PackedInt32Array()

	var n_along: int = 14
	for side_s: float in [-1.0, 1.0]:
		var base_v: int = verts.size()
		# 4 cross points per shoulder: inner cleft wall -> sharp fractured crest -> outer carapace slope -> buried `-1.3 m` skirt
		var x_offs: Array[float] = [0.24, 0.44, 0.88, 1.22]
		var y_offs: Array[float] = [-0.25, 1.00, 0.36, -1.30]
		for ai: int in n_along:
			var u: float = float(ai) / float(n_along - 1)
			var taper: float = sin(u * PI)
			var s_pos: float = (u - 0.5) * len_m
			var bend: float = sin(u * PI * 2.0 + yaw) * (half_w * 0.16)
			for ci: int in 4:
				var lat_d: float = bend + side_s * half_w * (0.22 + x_offs[ci] * (0.45 + 0.55 * taper))
				var wx: float = cx + dir2.x * s_pos + lat2.x * lat_d
				var wz: float = cz + dir2.y * s_pos + lat2.y * lat_d
				var gh: float = float(sampler.call("terrain_h", wx, wz))
				var wy: float = gh + (y_offs[ci] * ridge_h * taper if ci < 3 else -1.30)
				verts.append(Vector3(wx, wy, wz))
				uvs.append(Vector2(u * 4.0, float(ci) * 0.7))
				var sh: float = 0.62 + 0.38 * clampf(y_offs[ci], 0.0, 1.0)
				cols.append(Color(sh, sh, sh, 1.0))

		for ai2: int in range(n_along - 1):
			var r0: int = base_v + ai2 * 4
			for ci2: int in 3:
				var a0: int = r0 + ci2
				var a1: int = a0 + 1
				var b0: int = a0 + 4
				var b1: int = b0 + 1
				if side_s > 0.0:
					idxs.append(a0); idxs.append(a1); idxs.append(b0)
					idxs.append(a1); idxs.append(b1); idxs.append(b0)
				else:
					idxs.append(a0); idxs.append(b0); idxs.append(a1)
					idxs.append(a1); idxs.append(b0); idxs.append(b1)

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	var rind_mesh: ArrayMesh = _commit_indexed_mesh(verts, norms, uvs, cols, idxs)
	_add_rock_mesh_instance("TumulusCarapace_%d" % int(stats["lava_surfaces"]), rind_mesh, rock_mat_key)

	# Recessed incandescent magma cleft ribbon seated cleanly inside the axial fracture
	var cleft_pts: Array[Vector3] = []
	var cleft_w: PackedFloat32Array = PackedFloat32Array()
	for ai3: int in n_along:
		var u3: float = float(ai3) / float(n_along - 1)
		var s3: float = (u3 - 0.5) * (len_m * 0.90)
		var bend3: float = sin(u3 * PI * 2.0 + yaw) * (half_w * 0.16)
		var wx3: float = cx + dir2.x * s3 + lat2.x * bend3
		var wz3: float = cz + dir2.y * s3 + lat2.y * bend3
		var gh3: float = float(sampler.call("terrain_h", wx3, wz3))
		var taper3: float = 0.35 + 0.65 * sin(u3 * PI)
		cleft_pts.append(Vector3(wx3, gh3 + 0.16 + ridge_h * 0.18 * sin(u3 * PI), wz3))
		cleft_w.append(maxf(half_w * 0.34 * taper3, 0.65))

	var cleft_mesh: ArrayMesh = _build_channeled_stream_mesh(sampler, cleft_pts, cleft_w, false, 0.0, 0.06, 1.15)
	var cleft_mat: ShaderMaterial = _make_lava_material(1, {
		"channel_width": half_w * 0.65,
		"flow_speed": 0.22,
		"scale_factor": 0.08,
		"crack_scale": 2.10,
		"heat_scale": 1.05,
		"temp_bias": temp_bias_v,
		"erupt_k": 0.18,
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("TumulusShearCleftLava_%d" % int(stats["lava_surfaces"]), cleft_mesh, cleft_mat, stats)


func _build_overhanging_spatter_shelf(
	sampler: RefCounted,
	cx: float,
	cz: float,
	ring_r: float,
	shelf_y: float,
	ang_center: float,
	ang_span: float,
	rock_mat_key: String
) -> void:
	var n_arc: int = 12
	var r_prof: Array[float] = [1.22, 1.08, 0.94, 0.86, 1.14]
	var y_prof: Array[float] = [-2.20, 0.18, 0.32, -0.22, -2.40]
	var verts: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idxs: PackedInt32Array = PackedInt32Array()

	for pi: int in r_prof.size():
		for ai: int in n_arc:
			var u: float = float(ai) / float(n_arc - 1)
			var ang: float = ang_center + (u - 0.5) * ang_span
			var taper: float = 0.45 + 0.55 * sin(u * PI)
			var rad: float = ring_r * lerpf(1.08, r_prof[pi], taper)
			var wx: float = cx + cos(ang) * rad
			var wz: float = cz + sin(ang) * rad
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			var wy: float = shelf_y + y_prof[pi] * taper
			if pi == 0 or pi == 4:
				wy = minf(wy, gh - 1.35)
			verts.append(Vector3(wx, wy, wz))
			uvs.append(Vector2(u * 3.0, float(pi) * 0.6))
			var sh: float = 0.42 if pi == 3 else 0.78
			cols.append(Color(sh, sh * 0.92, sh * 0.88, 1.0))

	for pi2: int in range(r_prof.size() - 1):
		var ra: int = pi2 * n_arc
		var rb: int = (pi2 + 1) * n_arc
		for ai2: int in range(n_arc - 1):
			var a0: int = ra + ai2
			var a1: int = a0 + 1
			var b0: int = rb + ai2
			var b1: int = b0 + 1
			idxs.append(a0); idxs.append(b0); idxs.append(a1)
			idxs.append(a1); idxs.append(b0); idxs.append(b1)

	var norms: PackedVector3Array = _compute_smooth_normals(verts, idxs)
	var smesh: ArrayMesh = _commit_indexed_mesh(verts, norms, uvs, cols, idxs)
	_add_rock_mesh_instance("AccretionarySpatterShelf", smesh, rock_mat_key)


# ==============================================================================
# 4. LIGHTING, RISING SPATTER EMBERS, LITTORAL STEAM & `KHazard` REGISTRATION
# ==============================================================================

func _spawn_lava_light(
	pos: Vector3,
	range_m: float,
	day_energy: float,
	night_energy: float,
	phase_seed: float,
	stats: Dictionary,
	col: Color = Color(1.0, 0.36, 0.07)
) -> OmniLight3D:
	if int(stats["omni_lights"]) >= 8:
		return null
	var ol: OmniLight3D = OmniLight3D.new()
	ol.name = "LavaUnderglow_%d" % int(stats["omni_lights"])
	ol.position = pos
	ol.light_color = col
	ol.omni_range = clampf(range_m, 22.0, 75.0)
	ol.omni_attenuation = 1.25
	ol.shadow_enabled = false
	ol.light_volumetric_fog_energy = 0.0
	ol.light_energy = lerpf(day_energy, night_energy, current_night_k)
	_root.add_child(ol)
	_flicker_lights.append({
		"light": ol,
		"day_e": day_energy,
		"night_e": night_energy,
		"phase": phase_seed,
	})
	stats["omni_lights"] = int(stats["omni_lights"]) + 1
	return ol


func _spawn_steam_plume(
	pos: Vector3,
	box_ext: Vector3,
	amount: int,
	sc_min: float,
	sc_max: float,
	rise_vel: float,
	warm_base: bool,
	nm: String,
	stats: Dictionary
) -> GPUParticles3D:
	var gp: GPUParticles3D = GPUParticles3D.new()
	gp.name = nm
	gp.position = pos
	gp.amount = amount
	gp.lifetime = 7.5
	gp.preprocess = 4.5
	gp.visibility_aabb = AABB(Vector3(-box_ext.x * 3.0, -4.0, -box_ext.z * 3.0), Vector3(box_ext.x * 6.0, rise_vel * 9.5 + 24.0, box_ext.z * 6.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = box_ext
	pm.direction = Vector3(0.36, 0.88, 0.30).normalized()
	pm.spread = 24.0
	pm.gravity = Vector3(0.18, 0.14, 0.12)
	pm.initial_velocity_min = rise_vel * 0.65
	pm.initial_velocity_max = rise_vel * 1.25
	pm.scale_min = sc_min
	pm.scale_max = sc_max

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.16, 0.62, 1.0])
	var c0: Color = Color(1.0, 0.56, 0.26, 0.0) if warm_base else Color(0.92, 0.93, 0.95, 0.0)
	var c1: Color = Color(0.98, 0.76, 0.58, 0.32) if warm_base else Color(0.93, 0.94, 0.96, 0.26)
	var c2: Color = Color(0.90, 0.91, 0.93, 0.20)
	var c3: Color = Color(0.86, 0.88, 0.90, 0.0)
	grad.colors = PackedColorArray([c0, c1, c2, c3])
	var gtex: GradientTexture1D = GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2.ONE
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color(0.94, 0.94, 0.96, 1.0)
	sm.albedo_texture = _puff_tex
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	qm.material = sm
	_steam_draw_mats.append(sm)

	gp.draw_pass_1 = qm
	_root.add_child(gp)
	stats["steam_plumes"] = int(stats["steam_plumes"]) + 1
	return gp


func _spawn_spatter_embers(
	pos: Vector3,
	radius_m: float,
	amount: int,
	vel_up: float,
	is_ballistic: bool,
	nm: String,
	stats: Dictionary
) -> GPUParticles3D:
	var gp: GPUParticles3D = GPUParticles3D.new()
	gp.name = nm
	gp.position = pos
	gp.amount = amount
	gp.lifetime = 2.6 if is_ballistic else 4.2
	gp.preprocess = 1.8
	gp.visibility_aabb = AABB(Vector3(-radius_m * 4.0, -6.0, -radius_m * 4.0), Vector3(radius_m * 8.0, vel_up * 3.5 + 24.0, radius_m * 8.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(radius_m, 0.8)
	pm.direction = Vector3(0.08, 1.0, 0.06).normalized()
	pm.spread = 26.0 if is_ballistic else 38.0
	pm.gravity = Vector3(0.0, -9.81, 0.0) if is_ballistic else Vector3(0.35, 0.65, 0.25)
	pm.initial_velocity_min = vel_up * 0.58
	pm.initial_velocity_max = vel_up * 1.18
	pm.scale_min = 0.22 if is_ballistic else 0.12
	pm.scale_max = 0.68 if is_ballistic else 0.30

	# Planckian cooling along trajectory: 1180 C yellow-white -> 1020 C amber -> 850 C molten red -> 650 C dark cherry
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.24, 0.64, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.90, 0.50, 0.95),
		Color(1.0, 0.54, 0.09, 0.90),
		Color(0.95, 0.20, 0.02, 0.65),
		Color(0.30, 0.025, 0.003, 0.0),
	])
	var gtex: GradientTexture1D = GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2.ONE
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color(1.35, 1.35, 1.35, 1.0)
	sm.albedo_texture = _puff_tex
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	qm.material = sm

	gp.draw_pass_1 = qm
	_root.add_child(gp)
	stats["ember_emitters"] = int(stats["ember_emitters"]) + 1
	return gp


func _register_hazard(
	hazard_world,
	hz_id: String,
	pos: Vector3,
	spec: Dictionary,
	stats: Dictionary
) -> void:
	if hazard_world == null or not (hazard_world is Object):
		return
	var hw_obj: Object = hazard_world as Object
	var hset_v: Variant = hw_obj.get("hazards")
	if hset_v is Object and (hset_v as Object).has_method("add"):
		var rec: Dictionary = KHazard.record(hz_id, pos, spec)
		(hset_v as Object).call("add", rec)
		_added_hazard_ids.append(hz_id)
		stats["hazards"] = int(stats["hazards"]) + 1
	elif hw_obj.has_method("add_zone"):
		hw_obj.call("add_zone", hz_id, pos, spec)
		_added_hazard_ids.append(hz_id)
		stats["hazards"] = int(stats["hazards"]) + 1


# ==============================================================================
# 5. STATION-SPECIFIC HERO VOLCANIC LAVA BUILDERS (ALL 16 STATIONS)
# ==============================================================================

func _get_core_box(sampler: RefCounted) -> Vector4:
	var bx_v: Variant = sampler.get("core_box")
	if bx_v is Vector4:
		return bx_v as Vector4
	return Vector4(-240.0, -240.0, 240.0, 240.0)


func _suppress_items_in_lava_disc(world_root: Node3D, cx: float, cz: float, rad: float, max_y: float) -> void:
	if world_root == null:
		return
	var items: Node = world_root.get_node_or_null("Items")
	if items == null:
		return
	var r2: float = rad * rad
	for ch: Node in items.get_children():
		var mmi: MultiMeshInstance3D = ch as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.instance_count <= 0:
			continue
		var mm: MultiMesh = mmi.multimesh
		var kept: Array[Transform3D] = []
		var any_dropped: bool = false
		for i: int in mm.instance_count:
			var xf: Transform3D = mm.get_instance_transform(i)
			var dx: float = xf.origin.x - cx
			var dz: float = xf.origin.z - cz
			if dx * dx + dz * dz < r2 and xf.origin.y < max_y:
				any_dropped = true
			else:
				kept.append(xf)
		if any_dropped:
			_upgraded_restore.append({"node": mmi, "orig_mm": mm})
			var nmm: MultiMesh = MultiMesh.new()
			nmm.transform_format = MultiMesh.TRANSFORM_3D
			nmm.mesh = mm.mesh
			nmm.instance_count = kept.size()
			for j: int in kept.size():
				nmm.set_instance_transform(j, kept[j])
			mmi.multimesh = nmm


func _build_throne_caldera_rim(world_root: Node3D, sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# Canonical `throne/caldera-rim`: 560 m lobed convective lava lake centered at (1450, -80) in the 10,273 m pit floor,
	# 4 eruptive vent domes, active fountaining spatter-dome collars, and glowing ring-fracture vents near (952, -224)!
	var lake_cx: float = 1450.0
	var lake_cz: float = -80.0
	var pit_g: float = float(sampler.call("terrain_h", 1410.0, -220.0))
	var lake_y: float = clampf(pit_g + 5.0, 10276.5, 10280.5)
	_suppress_items_in_lava_disc(world_root, lake_cx, lake_cz, 542.0, lake_y + 3.5)

	var v_domes: Array[Vector4] = [
		Vector4(1462.97, -286.33, 0.86, 52.0),
		Vector4(1411.39, 135.03, 0.68, 46.0),
		Vector4(1410.75, -231.83, 0.78, 44.0),
		Vector4(1465.60, -192.43, 0.88, 50.0),
	]
	var lake_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, lake_cx, lake_cz, lake_y, 558.0, 44, 160, 0.16, true)
	var lake_mat: ShaderMaterial = _make_lava_material(0, {
		"anchor_xz": Vector2(lake_cx, lake_cz),
		"scale_factor": 1.0,
		"crack_scale": 1.15,
		"heat_scale": 1.25,
		"erupt_k": 0.28,
		"swell_amp": 1.05,
		"vent_domes": v_domes,
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("ThroneCalderaConvectiveLavaLake", lake_mesh, lake_mat, stats)

	# Shoreline fountaining spatter cones & glowing ring-fracture magma fissures along the western pit terrace
	_build_spatter_cone_collar(sampler, 1018.0, -334.0, 16.5, 5.4, 8701, "oxidised_scoria", true, stats)
	_build_spatter_cone_collar(sampler, 1112.0, -456.0, 19.0, 6.2, 8702, "vesicular_basalt", true, stats)
	_build_tumulus_shear_cleft(sampler, 984.0, -264.0, 46.0, 5.2, 2.4, 0.92, "vesicular_basalt", 0.04, stats)
	_build_tumulus_shear_cleft(sampler, 1054.0, -388.0, 58.0, 6.0, 2.8, 1.15, "oxidised_scoria", 0.04, stats)

	# Ballistic fountain spatter & caldera lake steam plumes
	_spawn_spatter_embers(Vector3(1018.0, float(sampler.call("terrain_h", 1018.0, -334.0)) + 3.2, -334.0), 3.2, 140, 14.5, true, "CalderaRingVentSpatter", stats)
	_spawn_spatter_embers(Vector3(1410.8, lake_y + 1.6, -231.8), 12.0, 220, 22.0, true, "CalderaLakeFountainSpatter", stats)
	_spawn_steam_plume(Vector3(1018.0, float(sampler.call("terrain_h", 1018.0, -334.0)) + 3.5, -334.0), Vector3(5.0, 1.5, 5.0), 85, 5.5, 13.5, 3.2, true, "CalderaRingVentPlume", stats)
	_spawn_steam_plume(Vector3(1320.0, lake_y + 4.0, -210.0), Vector3(38.0, 3.0, 38.0), 140, 14.0, 32.0, 6.5, true, "CalderaLakeGasPlume", stats)

	# Warm underglow lights across shore fracture & lake edge
	_spawn_lava_light(Vector3(984.0, float(sampler.call("terrain_h", 984.0, -264.0)) + 3.2, -264.0), 46.0, 2.2, 4.8, 0.4, stats)
	_spawn_lava_light(Vector3(1018.0, float(sampler.call("terrain_h", 1018.0, -334.0)) + 4.2, -334.0), 62.0, 2.6, 5.6, 1.7, stats)
	_spawn_lava_light(Vector3(1054.0, float(sampler.call("terrain_h", 1054.0, -388.0)) + 3.8, -388.0), 54.0, 2.2, 4.8, 3.1, stats)
	_spawn_lava_light(Vector3(1112.0, float(sampler.call("terrain_h", 1112.0, -456.0)) + 4.4, -456.0), 65.0, 2.5, 5.4, 4.5, stats)
	_spawn_lava_light(Vector3(1240.0, lake_y + 4.5, -215.0), 75.0, 3.0, 6.4, 5.8, stats)

	_register_hazard(hazard_world, "caldera_lava_lake", Vector3(lake_cx, lake_y - 2.0, lake_cz), {
		"kind": "lava", "danger": 1.0, "dose": 25.0,
		"shape": {"type": "cyl", "r": 560.0, "h": 14.0},
		"radiant": {"reach": 28.0, "dose": 3.5, "danger": 0.65}, "look": false,
	}, stats)
	_register_hazard(hazard_world, "caldera_ring_fissure", Vector3(1018.0, float(sampler.call("terrain_h", 1018.0, -334.0)), -334.0), {
		"kind": "heat", "danger": 0.90, "dose": 6.0,
		"shape": {"type": "cyl", "r": 32.0, "h": 8.0}, "look": false,
	}, stats)


func _build_throne_lava_delta(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# Canonical `throne/lava-delta` (`45-host-stage.js` & `86-host-delta.js`):
	#   1) Main channeled lava stream pouring over the 280 m Pali sea cliff (`Lavafall`) & across the coastal bench to the Ring Sea (`-1500 m`)!
	#   2) Real `KLava` Bingham pahoehoe breakout tongues fanning down the coastal lava bench to the shoreline!
	#   3) Glowing littoral lava-sea entry apron, black-glass hyaloclastite littoral cones, multi-puff white `laze` plumes & glowing spatter!
	var sea_y: float = -1500.0
	var stream_pts: Array[Vector3] = []
	var stream_hw: PackedFloat32Array = PackedFloat32Array()
	var entry_pt: Vector3 = Vector3(64.0, sea_y + 0.35, 77.5)

	var s_cur: float = -460.0
	while s_cur <= 260.0:
		var t_val: float = -60.0 + 60.0 * sin(s_cur * 0.0021 + 0.4) + 18.0 * sin(s_cur * 0.011)
		var wx: float = (s_cur + t_val) * 0.7071068
		var wz: float = (s_cur - t_val) * 0.7071068
		var gh: float = float(sampler.call("terrain_h", wx, wz))
		var pali_s: float = -260.0 + 45.0 * sin(t_val * 0.0021 + 0.7) + 20.0 * sin(t_val * 0.009 + 1.9)
		var hw: float = 7.0 * (1.0 + 0.22 * sin(s_cur * 0.013)) * (1.38 if s_cur > pali_s else 1.0)
		var wy: float = maxf(gh + 0.32, sea_y + 0.22)
		stream_pts.append(Vector3(wx, wy, wz))
		stream_hw.append(hw)
		if s_cur > pali_s + 20.0 and gh <= sea_y + 0.45:
			entry_pt = Vector3(wx, sea_y + 0.30, wz)
			break
		s_cur += 4.0

	var chan_mesh: ArrayMesh = _build_channeled_stream_mesh(sampler, stream_pts, stream_hw, false, 0.0, 0.55, 1.45)
	var chan_mat: ShaderMaterial = _make_lava_material(1, {
		"channel_width": 16.0,
		"flow_speed": 1.35,
		"scale_factor": 0.14,
		"crack_scale": 2.15,
		"heat_scale": 1.40,
		"erupt_k": 0.30,
		"crust_folder": "ground.lava.aa",
	})
	_add_lava_mesh_instance("DeltaPaliLavafallAndChannel", chan_mesh, chan_mat, stats)

	# Real `KLava` Bingham breakout lobes spreading down the coastal bench toward the Ring Sea shoreline
	_run_klava_flow_on_box(
		sampler,
		-228.0, -184.0,
		52, 48, 6.0,
		[
			{"x": -176.0, "z": -84.0, "r": 10.5, "Q": 19.0, "T": 1425.0, "cone_r": 11.5, "cone_h": 3.8},
			{"x": -96.0, "z": -18.0, "r": 9.0, "Q": 13.5, "T": 1410.0, "cone_r": 9.5, "cone_h": 3.0},
		],
		1950.0,
		12801,
		{
			"name": "DeltaCoastalPahoehoeBreakouts",
			"avoid_water": false,
			"scale_factor": 0.24,
			"crack_scale": 1.35,
			"heat_scale": 1.25,
			"cone_mat": "vesicular_basalt",
			"crust_folder": "ground.lava.crust",
		},
		hazard_world,
		stats
	)

	# Glowing littoral lava-sea entry bench apron right where the channel & breakouts plunge into the Ring Sea
	var entry_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, entry_pt.x, entry_pt.z, sea_y + 0.34, 24.0, 10, 40, 0.22, false)
	var entry_mat: ShaderMaterial = _make_lava_material(0, {
		"anchor_xz": Vector2(entry_pt.x, entry_pt.z),
		"scale_factor": 0.22,
		"crack_scale": 1.80,
		"heat_scale": 1.45,
		"erupt_k": 0.48,
		"swell_amp": 0.25,
		"vent_domes": [Vector4(entry_pt.x, entry_pt.z, 0.90, 16.0)],
	})
	_add_lava_mesh_instance("DeltaLittoralSeaEntryBench", entry_mesh, entry_mat, stats)

	# Black-glass hyaloclastite littoral cones built by phreatomagmatic steam blasts on either side of the ocean entry
	_build_spatter_cone_collar(sampler, 48.35, -6.12, 18.5, 7.2, 12804, "hyaloclastite", true, stats)
	_build_spatter_cone_collar(sampler, -24.0, 56.0, 14.5, 5.4, 12805, "obsidian", false, stats)

	# Multi-puff rising white littoral `laze` (HCl acid-steam) columns + pali lavafall steam + glowing steam-blast spatter!
	_spawn_steam_plume(entry_pt + Vector3(0.0, 0.8, 0.0), Vector3(14.0, 1.5, 14.0), 180, 8.0, 24.0, 7.2, true, "LittoralOceanEntryLazeMain", stats)
	_spawn_steam_plume(Vector3(64.0, sea_y + 0.8, 77.5), Vector3(11.0, 1.2, 11.0), 130, 6.5, 18.5, 5.8, true, "LittoralBenchSteamSouth", stats)
	_spawn_steam_plume(Vector3(-194.0, float(sampler.call("terrain_h", -194.0, -88.0)) + 2.0, -88.0), Vector3(10.0, 3.0, 10.0), 95, 5.5, 14.0, 4.2, true, "PaliLavafallFootSteam", stats)
	_spawn_spatter_embers(entry_pt + Vector3(0.0, 0.9, 0.0), 4.5, 160, 14.0, true, "LittoralHyaloclastiteSpatter", stats)

	# Warm lavafall, breakout bench, and ocean-entry underglow lights
	_spawn_lava_light(Vector3(-232.0, float(sampler.call("terrain_h", -232.0, -125.0)) + 4.0, -125.0), 68.0, 2.4, 5.2, 0.5, stats)
	_spawn_lava_light(Vector3(-188.0, float(sampler.call("terrain_h", -188.0, -82.0)) + 3.8, -82.0), 62.0, 2.5, 5.5, 1.6, stats)
	_spawn_lava_light(Vector3(-116.0, float(sampler.call("terrain_h", -116.0, -25.0)) + 3.2, -25.0), 56.0, 2.2, 4.8, 2.7, stats)
	_spawn_lava_light(Vector3(48.35, float(sampler.call("terrain_h", 48.35, -6.12)) + 4.2, -6.12), 48.0, 2.0, 4.6, 3.8, stats)
	_spawn_lava_light(entry_pt + Vector3(0.0, 4.2, 0.0), 75.0, 3.2, 6.6, 5.1, stats)

	_register_hazard(hazard_world, "delta_littoral_entry_lava", entry_pt, {
		"kind": "lava", "danger": 1.0, "dose": 22.0,
		"shape": {"type": "cyl", "r": 28.0, "h": 10.0}, "look": false,
	}, stats)
	_register_hazard(hazard_world, "delta_littoral_acid_laze", entry_pt + Vector3(18.0, 0.0, 18.0), {
		"kind": "acid", "danger": 0.75, "dose": 1.4,
		"shape": {"type": "cyl", "r": 52.0, "h": 36.0}, "look": false,
	}, stats)


func _build_throne_lava_tube(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# Canonical `throne/lava-tube` (`45-host-stage.js` & `86-host-tube.js`):
	# Trace `TUBE` downstream of Skylight 1's siphon-tree garden (`u = 684..1160`), locking each cross-section
	# onto the lowest trench thalweg in `sampler.terrain_h`, with bank clinker levees, terminal sump & cave underglow!
	var d_dir: Vector2 = Vector2(cos(0.56), sin(0.56))
	var n_lat: Vector2 = Vector2(-d_dir.y, d_dir.x)
	var tx0: float = -640.0
	var tz0: float = -470.0

	var pts: Array[Vector3] = []
	var hws: PackedFloat32Array = PackedFloat32Array()
	var u_cur: float = 684.0
	while u_cur <= 1140.0:
		var wand: float = 55.0 * sin(u_cur * 0.0058) + 24.0 * sin(u_cur * 0.017 + 1.1) + 8.0 * sin(u_cur * 0.05 + 2.0)
		var bx_c: float = tx0 + d_dir.x * u_cur + n_lat.x * wand
		var bz_c: float = tz0 + d_dir.y * u_cur + n_lat.y * wand

		# Refine laterally across `-6..+6 m` so the pyroduct sits dead-center in the lowest trench floor
		var best_x: float = bx_c
		var best_z: float = bz_c
		var best_y: float = float(sampler.call("terrain_h", bx_c, bz_c))
		for li: int in range(-4, 5):
			var off_l: float = float(li) * 1.45
			var sx: float = bx_c + n_lat.x * off_l
			var sz: float = bz_c + n_lat.y * off_l
			var sy: float = float(sampler.call("terrain_h", sx, sz))
			if sy < best_y:
				best_y = sy
				best_x = sx
				best_z = sz

		var ramp_in: float = clampf((u_cur - 684.0) / 28.0, 0.35, 1.0)
		var w_half: float = (3.4 + 0.55 * sin(u_cur * 0.035)) * ramp_in
		pts.append(Vector3(best_x, best_y + 0.24, best_z))
		hws.append(w_half)
		u_cur += 3.0

	var stream_mesh: ArrayMesh = _build_channeled_stream_mesh(sampler, pts, hws, false, 0.0, 0.42, 1.25)
	var stream_mat: ShaderMaterial = _make_lava_material(1, {
		"channel_width": 7.4,
		"flow_speed": 0.95,
		"scale_factor": 0.07,
		"crack_scale": 2.60,
		"heat_scale": 1.45,
		"erupt_k": 0.24,
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("ThroneTubePyroductStream", stream_mesh, stream_mat, stats)

	# Terminal glowing lava sump where the hot reach plunges beneath the lower tube arch
	if not pts.is_empty():
		var sump_p: Vector3 = pts[pts.size() - 1]
		var sump_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, sump_p.x, sump_p.z, sump_p.y + 0.05, 8.2, 6, 28, 0.12, false)
		var sump_mat: ShaderMaterial = _make_lava_material(0, {
			"anchor_xz": Vector2(sump_p.x, sump_p.z),
			"scale_factor": 0.12,
			"crack_scale": 1.85,
			"heat_scale": 1.40,
			"erupt_k": 0.35,
			"swell_amp": 0.10,
		})
		_add_lava_mesh_instance("ThroneTubeTerminalSump", sump_mesh, sump_mat, stats)

	# Warm upward `OmniLight3D` bounce lights along the hot reach & cave-at-night sightline
	var n_p: int = pts.size()
	for li_idx: int in 6:
		var p_idx: int = clampi(int(float(li_idx) / 5.0 * float(n_p - 1)), 0, maxi(0, n_p - 1))
		if p_idx < n_p:
			var lp: Vector3 = pts[p_idx]
			_spawn_lava_light(lp + Vector3(0.0, 2.8, 0.0), 44.0, 2.5, 4.8, float(li_idx) * 1.3, stats)
			if li_idx % 2 == 0:
				_register_hazard(hazard_world, "throne_tube_pyroduct_%d" % li_idx, lp, {
					"kind": "lava", "danger": 1.0, "dose": 20.0,
					"shape": {"type": "cyl", "r": 18.0, "h": 6.0}, "look": false,
				}, stats)

	if n_p > 8:
		_spawn_spatter_embers(pts[4] + Vector3(0.0, 0.35, 0.0), 1.8, 65, 2.2, false, "TubePyroductEmbers", stats)


func _build_godthrone_tube(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `godthrone/tube`:
	#   1) Recessed active titanium-basalt pyroduct stream visible down inside the collapsed hexagonal skylight (`cx+6, cz-14`)!
	#   2) Continuous subterranean channeled pyroduct stream (`mode = 1`) along the eastern lateral melt-trench
	#      (`x = 20 m, z = -125..125 m, y = 12037.35 m`) of the sealed 54 m-high Ilmenite Pillar Vault (`KCAVERN`),
	#      bouncing warm molten orange underglow up the 30 m hexagonal ilmenite columns!
	var bx: Vector4 = _get_core_box(sampler)
	var cx: float = 0.5 * (bx.x + bx.z)
	var cz: float = 0.5 * (bx.y + bx.w)
	var sky_x: float = cx + 6.0
	var sky_z: float = cz - 14.0
	var sky_y: float = float(sampler.call("terrain_h", sky_x, sky_z))

	# 1. Skylight breach active pyroduct stream + clinker levees
	var sky_pts: Array[Vector3] = []
	var sky_hws: PackedFloat32Array = PackedFloat32Array()
	for si: int in 11:
		var u: float = float(si) / 10.0
		var sx: float = sky_x + (u - 0.5) * 20.0
		var sz: float = sky_z + (u - 0.5) * 11.0 + sin(u * PI) * 1.4
		var gh_s: float = float(sampler.call("terrain_h", sx, sz))
		var taper: float = 0.45 + 0.55 * sin(u * PI)
		sky_pts.append(Vector3(sx, minf(gh_s, sky_y) + 0.28, sz))
		sky_hws.append(3.6 * taper)

	var sky_mesh: ArrayMesh = _build_channeled_stream_mesh(sampler, sky_pts, sky_hws, false, 0.0, 0.32, 1.35)
	var sky_mat: ShaderMaterial = _make_lava_material(1, {
		"channel_width": 7.2,
		"flow_speed": 1.05,
		"scale_factor": 0.07,
		"crack_scale": 2.45,
		"heat_scale": 1.40,
		"erupt_k": 0.26,
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("GodthroneSkylightPyroduct", sky_mesh, sky_mat, stats)
	_spawn_lava_light(Vector3(sky_x, sky_y + 3.2, sky_z), 38.0, 2.8, 5.4, 0.7, stats)
	_spawn_spatter_embers(Vector3(sky_x, sky_y + 0.5, sky_z), 2.4, 70, 2.6, false, "GodthroneSkylightEmbers", stats)

	# 2. Subterranean KCAVERN Ilmenite Pillar Vault & North Shield `tube_god_n_12` lateral pyroduct channel (`y = 12037.35 m`)
	var vault_floor_y: float = 12037.35
	var v_pts: Array[Vector3] = []
	var v_hws: PackedFloat32Array = PackedFloat32Array()
	for vi: int in 45:
		var u_v: float = float(vi) / 44.0
		var vz_p: float = lerpf(-132.0, 132.0, u_v)
		var vx_p: float = 21.0 + 3.2 * sin(u_v * TAU * 1.5)
		v_pts.append(Vector3(vx_p, vault_floor_y, vz_p))
		v_hws.append(3.8 + 0.6 * sin(u_v * PI * 3.0))

	var vault_mesh: ArrayMesh = _build_channeled_stream_mesh(null, v_pts, v_hws, false, 0.0, 0.45, 0.85)
	var vault_mat: ShaderMaterial = _make_lava_material(1, {
		"channel_width": 7.8,
		"flow_speed": 1.15,
		"scale_factor": 0.08,
		"crack_scale": 2.50,
		"heat_scale": 1.50,
		"erupt_k": 0.28,
		"crust_folder": "ground.lava.aa",
	})
	_add_lava_mesh_instance("IlmeniteVaultSubterraneanPyroduct", vault_mesh, vault_mat, stats)

	for vl_z: float in [-84.0, -28.0, 28.0, 84.0]:
		_spawn_lava_light(Vector3(21.0, vault_floor_y + 3.6, vl_z), 58.0, 3.2, 4.6, vl_z * 0.05, stats)

	_register_hazard(hazard_world, "godthrone_skylight_pyroduct", Vector3(sky_x, sky_y, sky_z), {
		"kind": "lava", "danger": 1.0, "dose": 20.0,
		"shape": {"type": "cyl", "r": 13.0, "h": 6.0}, "look": false,
	}, stats)
	_register_hazard(hazard_world, "godthrone_vault_pyroduct", Vector3(21.0, vault_floor_y - 1.0, 0.0), {
		"kind": "lava", "danger": 1.0, "dose": 20.0,
		"shape": {"type": "cyl", "r": 24.0, "h": 6.0}, "look": false,
	}, stats)


func _build_throne_rift_vents(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `throne/rift-vents`: Real `KLava` Bingham fissure flow down the dry WNW->ESE graben floor + glowing fissure crack!
	var bx: Vector4 = _get_core_box(sampler)
	var x0: float = bx.x + 16.0
	var z0: float = bx.y + 44.0
	var nx: int = 52
	var nz: int = 52
	var cs: float = 7.4
	var v1: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, float(nx) * cs, float(nz) * cs, Vector2(0.18, 0.72))
	var v2: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, float(nx) * cs, float(nz) * cs, Vector2(0.32, 0.56))

	_run_klava_flow_on_box(
		sampler, x0, z0, nx, nz, cs,
		[
			{"x": v1.x, "z": v1.y, "r": 10.5, "Q": 17.5, "T": 1420.0, "cone_r": 12.5, "cone_h": 4.2},
			{"x": v2.x, "z": v2.y, "r": 9.5, "Q": 14.0, "T": 1415.0, "cone_r": 10.5, "cone_h": 3.5},
		],
		2100.0,
		9801,
		{
			"name": "RiftVentsFissureKLavaFlow",
			"avoid_water": true,
			"scale_factor": 0.28,
			"crack_scale": 1.35,
			"heat_scale": 1.20,
			"cone_mat": "oxidised_scoria",
		},
		hazard_world,
		stats
	)

	# En-echelon incandescent fissure crack linking the two eruptive spatter cones
	var mid_v: Vector2 = (v1 + v2) * 0.5
	var yaw_f: float = atan2(v2.y - v1.y, v2.x - v1.x)
	_build_tumulus_shear_cleft(sampler, mid_v.x, mid_v.y, maxf(v1.distance_to(v2) * 0.85, 36.0), 4.6, 2.2, yaw_f, "oxidised_scoria", 0.02, stats)

	var y1: float = float(sampler.call("terrain_h", v1.x, v1.y))
	var y2: float = float(sampler.call("terrain_h", v2.x, v2.y))
	_spawn_steam_plume(Vector3(v1.x, y1 + 3.2, v1.y), Vector3(4.5, 1.2, 4.5), 85, 4.5, 11.5, 3.0, true, "RiftFissureVentSteamA", stats)
	_spawn_steam_plume(Vector3(v2.x, y2 + 2.8, v2.y), Vector3(4.0, 1.2, 4.0), 75, 4.2, 10.5, 2.8, true, "RiftFissureVentSteamB", stats)
	_spawn_spatter_embers(Vector3(v1.x, y1 + 2.6, v1.y), 2.2, 95, 8.5, true, "RiftFissureSpatter", stats)

	_spawn_lava_light(Vector3(v1.x, y1 + 3.6, v1.y), 48.0, 2.3, 5.0, 0.8, stats)
	_spawn_lava_light(Vector3(mid_v.x, float(sampler.call("terrain_h", mid_v.x, mid_v.y)) + 2.8, mid_v.y), 42.0, 2.0, 4.5, 2.1, stats)
	_spawn_lava_light(Vector3(v2.x, y2 + 3.4, v2.y), 46.0, 2.2, 4.8, 3.6, stats)


func _build_throne_shoulder_flows(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `throne/shoulder-flows`: Real `KLava` Bingham lobes down the SE shoulder slope + glowing skylight pyroduct at (46.06, -55.61)!
	var bx: Vector4 = _get_core_box(sampler)
	var x0: float = bx.x + 18.0
	var z0: float = bx.y + 18.0
	var nx: int = 54
	var nz: int = 54
	var cs: float = 8.4
	var v1: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, float(nx) * cs, float(nz) * cs, Vector2(0.18, 0.22))
	var v2: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, float(nx) * cs, float(nz) * cs, Vector2(0.36, 0.16))

	_run_klava_flow_on_box(
		sampler, x0, z0, nx, nz, cs,
		[
			{"x": v1.x, "z": v1.y, "r": 12.0, "Q": 22.0, "T": 1422.0, "cone_r": 13.5, "cone_h": 4.6},
			{"x": v2.x, "z": v2.y, "r": 10.0, "Q": 15.5, "T": 1412.0, "cone_r": 11.0, "cone_h": 3.8},
		],
		2300.0,
		57101,
		{
			"name": "ShoulderFlowsKLavaLobes",
			"avoid_water": true,
			"avoid_crowns": true,
			"scale_factor": 0.34,
			"crack_scale": 1.28,
			"heat_scale": 1.18,
			"cone_mat": "vesicular_basalt",
		},
		hazard_world,
		stats
	)

	# Glowing pyroduct stream glimpsed inside the canonical `(46.06, -55.61)` lava-tube skylight
	var sk_x: float = 46.06
	var sk_z: float = -55.61
	if sk_x > bx.x + 12.0 and sk_x < bx.z - 12.0 and sk_z > bx.y + 12.0 and sk_z < bx.w - 12.0:
		var sk_y: float = float(sampler.call("terrain_h", sk_x, sk_z))
		var sk_pts: Array[Vector3] = []
		var sk_w: PackedFloat32Array = PackedFloat32Array()
		for si: int in 9:
			var u: float = float(si) / 8.0
			var px: float = sk_x + (u - 0.5) * 16.0
			var pz: float = sk_z + (u - 0.5) * 10.0
			var gh_p: float = float(sampler.call("terrain_h", px, pz))
			sk_pts.append(Vector3(px, minf(gh_p, sk_y) + 0.24, pz))
			sk_w.append(3.0 * (0.45 + 0.55 * sin(u * PI)))
		var sk_mesh: ArrayMesh = _build_channeled_stream_mesh(sampler, sk_pts, sk_w, false, 0.0, 0.30, 1.25)
		var sk_mat: ShaderMaterial = _make_lava_material(1, {
			"channel_width": 6.0, "flow_speed": 1.0, "scale_factor": 0.07, "crack_scale": 2.4, "heat_scale": 1.35,
		})
		_add_lava_mesh_instance("ShoulderSkylightPyroduct", sk_mesh, sk_mat, stats)
		_spawn_lava_light(Vector3(sk_x, sk_y + 2.8, sk_z), 36.0, 2.2, 4.8, 4.2, stats)

	var y1: float = float(sampler.call("terrain_h", v1.x, v1.y))
	var y2: float = float(sampler.call("terrain_h", v2.x, v2.y))
	_spawn_steam_plume(Vector3(v1.x, y1 + 3.4, v1.y), Vector3(4.5, 1.4, 4.5), 80, 4.8, 12.0, 3.0, true, "ShoulderVentSteam", stats)
	_spawn_spatter_embers(Vector3(v1.x, y1 + 2.8, v1.y), 2.5, 85, 7.5, true, "ShoulderVentSpatter", stats)
	_spawn_lava_light(Vector3(v1.x, y1 + 3.8, v1.y), 52.0, 2.3, 5.0, 1.1, stats)
	_spawn_lava_light(Vector3(v2.x, y2 + 3.5, v2.y), 46.0, 2.1, 4.6, 2.8, stats)


func _build_throne_kipuka_frontier(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `throne/kipuka-frontier`: Young Bingham pahoehoe lobe advancing along the bare NE/E lava frontier (`[-540..-335, -2140..-1920]`),
	# parting cleanly around the forested kipuka knoll & keeping clear of the kipuka stream!
	var bx: Vector4 = _get_core_box(sampler)
	var span: float = 264.0
	var x0: float = bx.z - span - 10.0
	var z0: float = bx.y + 12.0
	var nx: int = 48
	var nz: int = 48
	var cs: float = span / float(nx)
	var v1: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, span, span, Vector2(0.82, 0.18))

	_run_klava_flow_on_box(
		sampler, x0, z0, nx, nz, cs,
		[
			{"x": v1.x, "z": v1.y, "r": 9.0, "Q": 13.5, "T": 1405.0, "cone_r": 9.5, "cone_h": 3.0},
		],
		2100.0,
		59001,
		{
			"name": "KipukaFrontierKLavaMargin",
			"avoid_water": true,
			"avoid_crowns": true,
			"scale_factor": 0.24,
			"crack_scale": 1.10,
			"heat_scale": 0.98,
			"temp_bias": -0.05,
			"cone_mat": "vesicular_basalt",
			"crust_folder": "ground.lava.crust",
		},
		hazard_world,
		stats
	)

	var vy: float = float(sampler.call("terrain_h", v1.x, v1.y))
	_spawn_steam_plume(Vector3(v1.x, vy + 2.4, v1.y), Vector3(4.5, 1.2, 4.5), 70, 4.0, 10.0, 2.5, true, "KipukaMarginSteam", stats)
	_spawn_lava_light(Vector3(v1.x, vy + 3.0, v1.y), 44.0, 1.9, 4.4, 0.9, stats)
	_spawn_lava_light(Vector3(v1.x - 42.0, float(sampler.call("terrain_h", v1.x - 42.0, v1.y + 42.0)) + 2.6, v1.y + 42.0), 38.0, 1.8, 4.0, 2.4, stats)


func _build_throne_blast_scars(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `throne/blast`: Grounded phreatomagmatic blast-crater scars & fractured basalt tumuli near `(0, 0)` blowdown focus!
	var sites: Array[Vector3] = [
		Vector3(6.0, -6.0, 0.65),
		Vector3(-26.0, -24.0, -0.48),
		Vector3(24.0, 20.0, 1.22),
	]
	for si: int in sites.size():
		var sv: Vector3 = sites[si]
		var gh: float = float(sampler.call("terrain_h", sv.x, sv.y))
		_build_tumulus_shear_cleft(sampler, sv.x, sv.y, 34.0 + float(si) * 6.0, 4.8, 2.3, sv.z, "oxidised_scoria", -0.06, stats)
		_spawn_lava_light(Vector3(sv.x, gh + 2.6, sv.y), 36.0, 1.8, 4.2, float(si) * 1.9, stats)
		if si < 2:
			_spawn_steam_plume(Vector3(sv.x, gh + 1.8, sv.y), Vector3(4.0, 1.0, 4.0), 65, 4.0, 9.8, 2.6, true, "BlastScarSteam_%d" % si, stats)
		_register_hazard(hazard_world, "blast_phreatic_scar_%d" % si, Vector3(sv.x, gh, sv.y), {
			"kind": "heat", "danger": 0.85, "dose": 4.8,
			"shape": {"type": "cyl", "r": 16.0, "h": 5.0}, "look": false,
		}, stats)


func _build_godthrone_summit(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `godthrone/summit` (21.2 km summit vent & rampart):
	#   1) Canonical `world.json` summit vent throat lava pond at `(-15591.7, 15238.15)` (`r = 23 m`)!
	#   2) Upper spatter rampart vent collar & real `KLava` Bingham summit-overflow lobes spilling downslope
	#      from `(-15592, 15362)` right across both the `mvg_region_look` hero sightline and the pit rim!
	var bx: Vector4 = _get_core_box(sampler)

	# 1. Canonical throat pit magma pond (`-15591.7, 15238.15`)
	var thx: float = clampf(-15591.7, bx.x + 28.0, bx.z - 28.0)
	var thz: float = clampf(15238.15, bx.y + 28.0, bx.w - 28.0)
	var thy: float = float(sampler.call("terrain_h", thx, thz)) + 2.8
	var throat_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, thx, thz, thy, 22.5, 10, 40, 0.10, true)
	var throat_mat: ShaderMaterial = _make_lava_material(0, {
		"anchor_xz": Vector2(thx, thz),
		"scale_factor": 0.24,
		"crack_scale": 1.45,
		"heat_scale": 1.35,
		"erupt_k": 0.36,
		"swell_amp": 0.28,
		"vent_domes": [Vector4(thx, thz, 0.85, 14.0)],
	})
	_add_lava_mesh_instance("GodthroneSummitThroatPond", throat_mesh, throat_mat, stats)

	# 2. Real `KLava` Bingham overflow lobes from the upper spatter rampart (`-15592, 15362`)
	var rx_v: float = clampf(-15586.0, bx.x + 48.0, bx.z - 48.0)
	var rz_v: float = clampf(15338.0, bx.y + 48.0, bx.w - 48.0)
	var span: float = 364.0
	var kx0: float = clampf(rx_v - span * 0.5, bx.x + 8.0, bx.z - span - 8.0)
	var kz0: float = clampf(rz_v - span * 0.5, bx.y + 8.0, bx.w - span - 8.0)
	_run_klava_flow_on_box(
		sampler, kx0, kz0, 52, 52, span / 52.0,
		[
			{"x": rx_v, "z": rz_v, "r": 11.5, "Q": 24.0, "T": 1435.0, "cone_r": 14.5, "cone_h": 4.8},
		],
		1900.0,
		21130,
		{
			"name": "GodthroneSummitOverflowKLava",
			"avoid_water": false,
			"scale_factor": 0.32,
			"crack_scale": 1.35,
			"heat_scale": 1.28,
			"cone_mat": "tibasalt",
			"crust_folder": "ground.lava.crust",
		},
		hazard_world,
		stats
	)

	var rvy: float = float(sampler.call("terrain_h", rx_v, rz_v))
	_spawn_spatter_embers(Vector3(thx, thy + 1.2, thz), 6.5, 180, 20.0, true, "GodthroneThroatFountainSpatter", stats)
	_spawn_spatter_embers(Vector3(rx_v, rvy + 3.2, rz_v), 3.0, 110, 13.0, true, "GodthroneRampartSpatter", stats)
	_spawn_steam_plume(Vector3(thx, thy + 2.0, thz), Vector3(10.0, 2.0, 10.0), 110, 8.0, 22.0, 5.5, true, "GodthroneSummitFume", stats)

	_spawn_lava_light(Vector3(thx, thy + 4.2, thz), 68.0, 2.8, 5.8, 0.4, stats)
	_spawn_lava_light(Vector3(rx_v, rvy + 4.0, rz_v), 58.0, 2.5, 5.4, 2.0, stats)
	_spawn_lava_light(Vector3(-15592.0, float(sampler.call("terrain_h", -15592.0, 15362.0)) + 3.5, 15362.0), 48.0, 2.2, 4.8, 3.5, stats)

	_register_hazard(hazard_world, "godthrone_throat_pond", Vector3(thx, thy - 2.0, thz), {
		"kind": "lava", "danger": 1.0, "dose": 25.0,
		"shape": {"type": "cyl", "r": 25.0, "h": 12.0}, "look": false,
	}, stats)


func _build_godthrone_scarp(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `godthrone/scarp`: Real `KLava` Bingham cooling a'a lobes cascading down the steep titanium-basalt scarp ravine!
	var bx: Vector4 = _get_core_box(sampler)
	var nx: int = 54
	var nz: int = 54
	var cs: float = 8.8
	var span: float = float(nx) * cs
	var x0: float = bx.x + 32.0
	var z0: float = bx.y + 32.0
	var v1: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, span, span, Vector2(0.76, 0.76))
	var v2: Vector2 = _find_upper_dry_vent_in_box(sampler, x0, z0, span, span, Vector2(0.58, 0.62))

	_run_klava_flow_on_box(
		sampler, x0, z0, nx, nz, cs,
		[
			{"x": v1.x, "z": v1.y, "r": 12.0, "Q": 19.0, "T": 1395.0, "cone_r": 13.0, "cone_h": 4.2},
			{"x": v2.x, "z": v2.y, "r": 10.5, "Q": 14.0, "T": 1385.0, "cone_r": 11.5, "cone_h": 3.6},
		],
		1800.0,
		67481,
		{
			"name": "GodthroneScarpCoolingLobes",
			"avoid_water": false,
			"scale_factor": 0.36,
			"crack_scale": 1.05,
			"heat_scale": 0.95,
			"temp_bias": -0.10,
			"cone_mat": "tibasalt",
			"crust_folder": "ground.lava.aa",
		},
		hazard_world,
		stats
	)

	var y1: float = float(sampler.call("terrain_h", v1.x, v1.y))
	var y2: float = float(sampler.call("terrain_h", v2.x, v2.y))
	_spawn_lava_light(Vector3(v1.x, y1 + 3.8, v1.y), 54.0, 2.0, 4.6, 0.9, stats)
	_spawn_lava_light(Vector3(v2.x, y2 + 3.6, v2.y), 52.0, 2.0, 4.5, 2.5, stats)
	_spawn_steam_plume(Vector3(v2.x, y2 + 2.8, v2.y), Vector3(5.0, 1.5, 5.0), 65, 4.5, 11.0, 2.8, true, "ScarpLobeFume", stats)


func _build_godthrone_fumarole(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `godthrone/fumarole`: Dynamically grounded fractured titanium-basalt tumuli & glowing fumarolic vent cracks!
	var bx: Vector4 = _get_core_box(sampler)
	var cx: float = 0.5 * (bx.x + bx.z)
	var cz: float = 0.5 * (bx.y + bx.w)
	var offsets: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.52),
		Vector3(-28.0, 22.0, 0.68),
		Vector3(32.0, -18.0, 0.44),
	]
	for i: int in offsets.size():
		var ov: Vector3 = offsets[i]
		var px: float = clampf(cx + ov.x, bx.x + 28.0, bx.z - 28.0)
		var pz: float = clampf(cz + ov.y, bx.y + 28.0, bx.w - 28.0)
		var py: float = float(sampler.call("terrain_h", px, pz))
		_build_tumulus_shear_cleft(sampler, px, pz, 38.0, 4.5, 2.1, ov.z, "tibasalt", -0.05, stats)
		if i == 0:
			_build_spatter_cone_collar(sampler, px + 14.0, pz + 9.0, 9.5, 3.2, 84501, "tibasalt", true, stats)
		_spawn_steam_plume(Vector3(px, py + 2.0, pz), Vector3(4.5, 1.2, 4.5), 80, 4.5, 11.5, 3.2, true, "GodthroneFumaroleSteam_%d" % i, stats)
		_spawn_lava_light(Vector3(px, py + 2.6, pz), 38.0, 1.9, 4.4, float(i) * 1.7, stats)
		_register_hazard(hazard_world, "godthrone_fumarole_cleft_%d" % i, Vector3(px, py, pz), {
			"kind": "heat", "danger": 0.88, "dose": 5.5,
			"shape": {"type": "cyl", "r": 16.0, "h": 6.0}, "look": false,
		}, stats)


func _build_twins_red_cistern(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# Canonical `twins/trap-red-cistern`:
	# Sunken Red Cistern collapse amphitheatre at `(0, 4887..4889, 0)` — `1,150 C` churning basaltic-andesite molten sump
	# (`mode = 0`), peripheral paper-thin blister-crust collar, and overhanging dark accretionary spatter shelves!
	var floor_y: float = float(sampler.call("terrain_h", 0.0, 0.0))
	var sump_y: float = clampf(floor_y + 1.32, 4888.15, 4889.10)

	var v_domes: Array[Vector4] = [
		Vector4(0.0, 0.0, 0.90, 16.0),
		Vector4(14.0, -10.0, 0.68, 12.0),
		Vector4(-12.0, 15.0, 0.72, 13.0),
		Vector4(8.0, 16.0, 0.62, 11.0),
	]
	var sump_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, 0.0, 0.0, sump_y, 38.5, 20, 72, 0.11, true)
	var sump_mat: ShaderMaterial = _make_lava_material(0, {
		"anchor_xz": Vector2.ZERO,
		"scale_factor": 0.42,
		"crack_scale": 1.40,
		"heat_scale": 1.35,
		"temp_bias": 0.08,
		"erupt_k": 0.36,
		"swell_amp": 0.34,
		"vent_domes": v_domes,
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("RedCisternChurningMoltenSump", sump_mesh, sump_mat, stats)

	# Overhanging dark basaltic-andesite accretionary spatter shelves ringing the cistern basin
	# (leaving the NW ambush-court sector around `atan2(-33, -38) = -2.42 rad` clear!)
	for shelf_ang: float in [-1.35, -0.55, 0.25, 1.05, 1.85, 2.65]:
		_build_overhanging_spatter_shelf(sampler, 0.0, 0.0, 38.0, sump_y + 0.55, shelf_ang, 0.68, "tibasalt")

	_build_spatter_cone_collar(sampler, 16.0, -12.0, 7.5, 2.4, 48881, "oxidised_scoria", true, stats)

	_spawn_spatter_embers(Vector3(0.0, sump_y + 0.8, 0.0), 8.5, 130, 7.2, true, "RedCisternSumpSpatter", stats)
	_spawn_steam_plume(Vector3(0.0, sump_y + 1.2, 0.0), Vector3(16.0, 1.2, 16.0), 110, 6.0, 16.0, 3.8, true, "RedCisternSO2Plume", stats)

	_spawn_lava_light(Vector3(0.0, sump_y + 3.8, 0.0), 72.0, 2.8, 5.8, 0.3, stats)
	_spawn_lava_light(Vector3(18.0, sump_y + 3.2, -14.0), 52.0, 2.2, 4.8, 1.9, stats)
	_spawn_lava_light(Vector3(-16.0, sump_y + 3.2, 18.0), 52.0, 2.2, 4.8, 3.4, stats)
	_spawn_lava_light(Vector3(14.0, sump_y + 3.0, 16.0), 48.0, 2.0, 4.5, 4.8, stats)

	_register_hazard(hazard_world, "red_cistern_molten_sump", Vector3(0.0, sump_y - 1.5, 0.0), {
		"kind": "lava", "danger": 1.0, "dose": 24.0,
		"shape": {"type": "cyl", "r": 42.0, "h": 8.0},
		"radiant": {"reach": 14.0, "dose": 3.0, "danger": 0.6}, "look": false,
	}, stats)


func _build_firebliss_mons(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `firebliss/mons` (5,485 m glaciated crater): Vitreous `obsidian-pancake` dome spine ridges & glowing shear clefts
	# framing `(416, 1256) -> (456, 1196)` while staying clear of the `(446, 1212)` hot spring & `(462, 1184)` glacier cave!
	var clefts: Array[Vector3] = [
		Vector3(432.0, 1228.0, -0.62),
		Vector3(476.0, 1208.0, 0.88),
		Vector3(414.0, 1194.0, 0.36),
	]
	for i: int in clefts.size():
		var cv: Vector3 = clefts[i]
		var gh: float = float(sampler.call("terrain_h", cv.x, cv.y))
		_build_tumulus_shear_cleft(sampler, cv.x, cv.y, 28.0 + float(i) * 4.0, 4.2, 2.6, cv.z, "obsidian_pancake", -0.10, stats)
		_spawn_lava_light(Vector3(cv.x, gh + 2.5, cv.y), 32.0, 1.8, 4.2, float(i) * 1.8, stats)
		if i < 2:
			_spawn_steam_plume(Vector3(cv.x, gh + 1.8, cv.y), Vector3(3.5, 1.0, 3.5), 55, 3.8, 9.0, 2.4, true, "MonsDomeCrackSteam_%d" % i, stats)
		_register_hazard(hazard_world, "firebliss_mons_dome_cleft_%d" % i, Vector3(cv.x, gh, cv.y), {
			"kind": "heat", "danger": 0.85, "dose": 4.8,
			"shape": {"type": "cyl", "r": 13.0, "h": 5.0}, "look": false,
		}, stats)


func _build_firebliss_glass(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `firebliss/glass`: Vitreous `stone.obsidian` coulee pressure-ridge shear clefts + high-viscosity `KLava` coulee breakout
	# (kept safely `> 35 m` away from the `(323..374, 1327..1375)` Kimr knapping camp!).
	var clefts: Array[Vector3] = [
		Vector3(266.0, 1292.0, -0.54),
		Vector3(294.0, 1316.0, 0.74),
		Vector3(418.0, 1412.0, -0.38),
	]
	for i: int in clefts.size():
		var cv: Vector3 = clefts[i]
		var gh: float = float(sampler.call("terrain_h", cv.x, cv.y))
		_build_tumulus_shear_cleft(sampler, cv.x, cv.y, 34.0, 4.8, 2.8, cv.z, "obsidian", -0.10, stats)
		_spawn_lava_light(Vector3(cv.x, gh + 2.6, cv.y), 36.0, 1.8, 4.2, float(i) * 1.6, stats)
		_register_hazard(hazard_world, "firebliss_glass_cleft_%d" % i, Vector3(cv.x, gh, cv.y), {
			"kind": "heat", "danger": 0.85, "dose": 4.5,
			"shape": {"type": "cyl", "r": 14.0, "h": 5.0}, "look": false,
		}, stats)

	# Compact high-viscosity `KLava` obsidian coulee toe lobe on the NW thermal ground (`160..304, 1140..1284`)
	var kx0: float = 156.0
	var kz0: float = 1140.0
	var v_obs: Vector2 = _find_upper_dry_vent_in_box(sampler, kx0, kz0, 192.0, 192.0, Vector2(0.25, 0.25))
	_run_klava_flow_on_box(
		sampler, kx0, kz0, 36, 36, 5.4,
		[
			{"x": v_obs.x, "z": v_obs.y, "r": 8.0, "Q": 10.5, "T": 1365.0, "cone_r": 9.5, "cone_h": 3.4},
		],
		1600.0,
		42061,
		{
			"name": "FireblissObsidianCouleeLobe",
			"avoid_water": true,
			"scale_factor": 0.22,
			"crack_scale": 0.95,
			"heat_scale": 0.92,
			"temp_bias": -0.12,
			"cone_mat": "obsidian",
			"crust_folder": "ground.lava.aa",
		},
		hazard_world,
		stats
	)
	_spawn_steam_plume(Vector3(266.0, float(sampler.call("terrain_h", 266.0, 1292.0)) + 2.0, 1292.0), Vector3(4.5, 1.2, 4.5), 65, 4.0, 10.0, 2.5, true, "ObsidianCouleeSteam", stats)


func _build_highrift_coulee(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# `highrift/coulee`: Grounded inflated andesite/pahoehoe pressure-ridge tumuli & axial inflation clefts
	# on dry coulee benches (`terrain_h > water_h + 0.9 m`) near `station_hero` (`-256, 184`) and `"A lobe's front"` (`-580, -54`)!
	var candidates: Array[Vector3] = [
		Vector3(-254.0, 176.0, -0.68),
		Vector3(-278.0, 152.0, 0.46),
		Vector3(-576.0, -52.0, 1.12),
	]
	for i: int in candidates.size():
		var cv: Vector3 = candidates[i]
		var px: float = cv.x
		var pz: float = cv.y
		var gh: float = float(sampler.call("terrain_h", px, pz))
		var wh: float = float(sampler.call("water_h", px, pz))
		if gh <= wh + 0.85:
			# Shift upslope onto dry coulee bank if needed
			pz -= 26.0
			gh = float(sampler.call("terrain_h", px, pz))
		_build_tumulus_shear_cleft(sampler, px, pz, 32.0, 4.6, 2.4, cv.z, "aa_clinker", -0.08, stats)
		_spawn_lava_light(Vector3(px, gh + 2.5, pz), 34.0, 1.8, 4.2, float(i) * 1.7, stats)
		if i == 0:
			_spawn_steam_plume(Vector3(px, gh + 1.8, pz), Vector3(4.0, 1.0, 4.0), 60, 3.8, 9.2, 2.4, true, "HighriftCouleeInflationSteam", stats)
		_register_hazard(hazard_world, "highrift_inflation_cleft_%d" % i, Vector3(px, gh, pz), {
			"kind": "heat", "danger": 0.84, "dose": 4.4,
			"shape": {"type": "cyl", "r": 14.0, "h": 5.0}, "look": false,
		}, stats)


func _build_rheolith_throat(sampler: RefCounted, hazard_world, stats: Dictionary) -> void:
	# Canonical `rheolith/throat`:
	# Dynamically locate the central breached conduit throat pit (`min_y` inside `sampler.core_box`, gracefully handling
	# any `core_box` even while `world.json` is being exported!) and place a recessed `580-750 C` dull-cherry to deep-amber
	# magmatic conduit floor glow deep at the shaft bottom (`min_y + 0.45 m`, strictly below the `180-550 C` upper wall guilds!).
	var bx: Vector4 = _get_core_box(sampler)
	var cx: float = 0.5 * (bx.x + bx.z)
	var cz: float = 0.5 * (bx.y + bx.w)

	var best_x: float = cx
	var best_z: float = cz
	var min_y: float = float(sampler.call("terrain_h", cx, cz))

	# Coarse 4 m scan over central `240 x 240 m` window inside `core_box`
	var sx0: float = maxf(bx.x + 12.0, cx - 120.0)
	var sx1: float = minf(bx.z - 12.0, cx + 120.0)
	var sz0: float = maxf(bx.y + 12.0, cz - 120.0)
	var sz1: float = minf(bx.w - 12.0, cz + 120.0)
	var wz_s: float = sz0
	while wz_s <= sz1:
		var wx_s: float = sx0
		while wx_s <= sx1:
			var gh: float = float(sampler.call("terrain_h", wx_s, wz_s))
			if gh < min_y:
				min_y = gh
				best_x = wx_s
				best_z = wz_s
			wx_s += 4.0
		wz_s += 4.0

	# Fine 0.8 m refinement around `(best_x, best_z)` to hit the exact conduit shaft bottom
	var fz: float = best_z - 6.4
	while fz <= best_z + 6.4:
		var fx: float = best_x - 6.4
		while fx <= best_x + 6.4:
			var gh_f: float = float(sampler.call("terrain_h", fx, fz))
			if gh_f < min_y:
				min_y = gh_f
				best_x = fx
				best_z = fz
			fx += 0.8
		fz += 0.8

	# Estimate throat floor radius (`~6.2..7.8 m` in canonical `throatR = 7.4 m`)
	var rim_y: float = float(sampler.call("terrain_h", best_x + 24.0, best_z))
	var pit_depth: float = maxf(rim_y - min_y, 2.0)
	var floor_r: float = 6.6
	for ri_probe: int in range(3, 18):
		var rp: float = float(ri_probe) * 1.0
		var h_ring: float = 0.25 * (
			float(sampler.call("terrain_h", best_x + rp, best_z)) +
			float(sampler.call("terrain_h", best_x - rp, best_z)) +
			float(sampler.call("terrain_h", best_x, best_z + rp)) +
			float(sampler.call("terrain_h", best_x, best_z - rp))
		)
		if h_ring > min_y + minf(3.2, pit_depth * 0.25):
			floor_r = clampf(rp + 0.6, 4.8, 12.0)
			break

	var magma_y: float = min_y + 0.45
	var floor_mesh: ArrayMesh = _build_lobed_lava_lake_mesh(sampler, best_x, best_z, magma_y, floor_r, 8, 36, 0.07, true)
	var floor_mat: ShaderMaterial = _make_lava_material(0, {
		"anchor_xz": Vector2(best_x, best_z),
		"scale_factor": 0.13,
		"crack_scale": 1.15,
		"heat_scale": 0.72,
		"temp_bias": -0.26, # 580-750 C dull dark cherry to deep amber conduit bottom glow!
		"erupt_k": 0.12,
		"swell_amp": 0.12,
		"day_gain": 2.35,
		"night_gain": 4.25,
		"vent_domes": [Vector4(best_x, best_z, 0.45, floor_r * 0.75)],
		"crust_folder": "ground.lava.crust",
	})
	_add_lava_mesh_instance("RheolithBreachedConduitFloorGlow", floor_mesh, floor_mat, stats)

	# Dark vitrified basal basalt-foam crust shelf around the deep conduit floor margin
	for sh_i: int in 4:
		var ang_s: float = float(sh_i) * (TAU * 0.25) + 0.35
		_build_overhanging_spatter_shelf(sampler, best_x, best_z, floor_r * 0.94, magma_y + 0.22, ang_s, 0.95, "vesicular_basalt")

	# Localized deep cherry-amber upward conduit underglow (`range 24..28 m`, lighting lower shaft walls from below)
	var deep_col: Color = Color(1.0, 0.28, 0.05)
	_spawn_lava_light(Vector3(best_x, magma_y + 2.0, best_z), 26.0, 2.0, 4.2, 0.6, stats, deep_col)
	_spawn_lava_light(Vector3(best_x, magma_y + 4.4, best_z), 24.0, 1.2, 2.8, 2.3, stats, deep_col)

	_register_hazard(hazard_world, "rheolith_conduit_bottom_magma", Vector3(best_x, magma_y - 1.0, best_z), {
		"kind": "lava", "danger": 1.0, "dose": 18.0,
		"shape": {"type": "cyl", "r": floor_r + 1.0, "h": 4.5},
		"radiant": {"reach": 6.0, "dose": 2.2, "danger": 0.55}, "look": false,
	}, stats)


# ==============================================================================
# 6. LIVE CLOCK & `KratorSky` DAY/NIGHT / FLICKER SYNC (ZERO `WorldEnvironment` EDITS!)
# ==============================================================================

func _update_sky_factors() -> void:
	var hr: float = 15.0
	var host_p: Node = get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			var sky_o: Object = sky_v as Object
			if sky_o.get("hour") != null:
				hr = float(sky_o.get("hour"))
	current_night_k = clampf(maxf(smoothstep(17.4, 20.2, hr), 1.0 - smoothstep(4.8, 7.3, hr)), 0.0, 1.0)
	# Gentle deterministic convective pulse in `current_erupt_k`
	current_erupt_k = clampf(0.16 + 0.08 * sin(_clock * 0.37) + 0.04 * sin(_clock * 0.91), 0.05, 0.45)


func _sync_live_state() -> void:
	_update_sky_factors()

	for sm: ShaderMaterial in _lava_shader_mats:
		if sm != null:
			sm.set_shader_parameter("night_k", current_night_k)
			var base_e: float = float(sm.get_meta("base_erupt_k", 0.16))
			var pulse: float = 0.06 * sin(_clock * 0.43) + 0.03 * sin(_clock * 1.13)
			sm.set_shader_parameter("erupt_k", clampf(base_e + pulse, 0.0, 1.0))

	# Dim steam plume albedo at night so steam catches real orange `OmniLight3D` lava underglow instead of glowing white
	var steam_day: Color = Color(0.94, 0.94, 0.96, 1.0)
	var steam_night: Color = Color(0.24, 0.25, 0.28, 1.0)
	var steam_c: Color = steam_day.lerp(steam_night, current_night_k)
	for stm: StandardMaterial3D in _steam_draw_mats:
		if stm != null:
			stm.albedo_color = steam_c

	# Gentle deterministic multi-sine lava light flicker, stronger apparent contrast at night
	for lrec: Dictionary in _flicker_lights:
		var l_v: Variant = lrec.get("light")
		if not (l_v is Object) or not is_instance_valid(l_v):
			continue
		var ol: OmniLight3D = l_v as OmniLight3D
		if ol == null:
			continue
		var day_e: float = float(lrec.get("day_e", 2.2))
		var night_e: float = float(lrec.get("night_e", 4.8))
		var ph: float = float(lrec.get("phase", 0.0))
		var flk: float = 0.92 + 0.08 * sin(_clock * 1.85 + ph) + 0.05 * sin(_clock * 5.40 + ph * 1.7) + 0.03 * sin(_clock * 9.70 - ph * 0.9)
		ol.light_energy = maxf(0.1, lerpf(day_e, night_e, current_night_k) * flk)
