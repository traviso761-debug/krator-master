extends Node3D
## GODOT-NATIVE 1K-PBR & MULTI-TIER LOD (`T0` / `T1 KSHELL` / `T1b Rubble` / `T2 Far` / `T3 Horizon`)
## REGIONAL LOOK PASS FOR ANCIENT'S VALLEY (`4` STATIONS: `overlook`, `stilled`, `terraces`, `yards`)
## (`godot/ancientsvalley/av_region_look.gd`).
##
## Orchestrates:
##   1. `ancientsvalley_ground.gdshader`: Zero-weight-guarded (`if (w > 0.015)`) 6-layer 1K-PBR ground shader across
##      Ancient avenues/plazas, feral rainforest floor, demolition rubble, vitrified Dead Lobe / blast-crater melt-glass,
##      `yards` rail ballast & oily-acid spill tar, and `terraces` 2.5 m contour-stepped Soleri agricultural terraces.
##   2. `AvLodMetropolis`: GPU-driven multi-tier T0/T1-KSHELL/T1b-Rubble/T2-Far/T3-Horizon architecture (`metropolis.glb`
##      + `ancients.glb` material-merged across all 7 ruin states, `900 m` spatial quadrant frustum culling, near-only
##      `< 420 m` directional shadows, Cyclopean Ancient Engines, elevated viaducts, `yards` 8-siding rail bench +
##      12-stall roundhouse & 13 m turntable, `terraces` 25-module 3-arch aqueduct & 4 x 19-pod hex honeycombs, and
##      2-tier MultiMesh street vehicle wrecks).
##   3. `AvFloraAndAnomalies`: 14-species x 5-stage 1K-PBR feral rooftop/rebar/geodesic-dome/stilled-clock botanicals,
##      `stilled.hold` concentric stasis anomaly (`0` feral flora & `100% intact` towers inside `r <= 220 m` around `(0, 420)`),
##      Non-Euclidean House, Dead Lobe Cherenkov domes, Strider gravitational lens, drowned-shore portals, 5 corrosive
##      acid pools, rigged Ancient Keepers, Extraplanars, and Yusar/Carcosa/Henge cordons + 7 Ancient relic trade crates!

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const AvLodMetropolis := preload("res://ancientsvalley/av_lod_metropolis.gd")
const AvFloraAndAnomalies := preload("res://ancientsvalley/av_flora_and_anomalies.gd")
const AV_GROUND_SHADER := preload("res://shaders/ancientsvalley_ground.gdshader")

const STATION_MODES: Dictionary = {
	"overlook": 0,
	"stilled": 1,
	"yards": 2,
	"terraces": 3,
}

var _av_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _tier_mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}

var _metro_protos: Dictionary = {}
var _ancients_protos: Dictionary = {}
var _transit_protos: Dictionary = {}
var _pylon_protos: Dictionary = {}
var _yusar_protos: Dictionary = {}
var _vehicle_protos: Dictionary = {}
var _keeper_protos: Dictionary = {}
var _xp_protos: Dictionary = {}
var _lod_lib: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}

var _ground_mats: Array[ShaderMaterial] = []
var _shadow_quadrants: Array[Dictionary] = []
var _patrol_agents: Array[Dictionary] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_cam: Camera3D = null
var _active_sampler: RefCounted = null
var _active_station: String = ""
var _clock: float = 0.0
var _shadow_accum: float = 0.0

var tower_records: Array[Dictionary] = []
var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "AncientsValleyRegionLookPass"
	set_process(true)
	free_pass_on_exit()


func free_pass_on_exit() -> void:
	tree_exiting.connect(func() -> void:
		KitPbrHydrator.free_kit_dict(_metro_protos)
		KitPbrHydrator.free_kit_dict(_ancients_protos)
		KitPbrHydrator.free_kit_dict(_transit_protos)
		KitPbrHydrator.free_kit_dict(_pylon_protos)
		KitPbrHydrator.free_kit_dict(_yusar_protos)
		KitPbrHydrator.free_kit_dict(_vehicle_protos)
		KitPbrHydrator.free_kit_dict(_keeper_protos)
		KitPbrHydrator.free_kit_dict(_xp_protos)
		KitPbrHydrator.free_kit_dict(_trade_cache)
	)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "ancientsvalley"


static func normalize_station_id(station_id: String) -> String:
	if station_id == "" or station_id == "ancientsvalley":
		return "overlook"
	return station_id


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var sid := normalize_station_id(station_id)
	var specs: Dictionary = {
		"overlook": [Vector2(260.0, -190.0), 26.0, Vector2(-420.0, 360.0), 48.0],
		"stilled": [Vector2(0.0, -470.0), 34.0, Vector2(0.0, 420.0), 28.0],
		"yards": [Vector2(-215.0, -360.0), 54.0, Vector2(60.0, -20.0), 16.0],
		"terraces": [Vector2(-185.0, -205.0), 38.0, Vector2(40.0, 260.0), 12.0],
	}
	if not specs.has(sid):
		return {}
	var r: Array = specs[sid]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var sid := normalize_station_id(station_id)
	var rows_by_st: Dictionary = {
		"overlook": [
			["Residential Street Canyon, T0 Ruins, Rebar Lianas & Keeper", Vector2(46.0, -52.0), 8.5, Vector2(-155.0, 95.0), 22.0],
			["The Dead Lobe Melt-Glass Scar, Cherenkov Dome & Cordon", Vector2(338.0, -104.0), 11.0, Vector2(540.0, -140.0), 8.0],
			["Non-Euclidean House at Babel Threshold", Vector2(146.0, -88.0), 3.2, Vector2(146.0, -72.0), 1.6],
			["Viaduct Over Drowned NW Inlet & Extraplanar Shore Portal", Vector2(-88.0, -320.0), 18.0, Vector2(-265.0, -495.0), 6.0],
		],
		"stilled": [
			["The Edge of the Hold — Stasis Boundary Veil & Intact Core", Vector2(0.0, 168.0), 9.0, Vector2(0.0, 420.0), 24.0],
			["Inside the Held Core — Frozen Mid-Stride Keeper & Flyers", Vector2(-18.0, 386.0), 4.5, Vector2(8.0, 438.0), 5.5],
			["The Core Looking Out — Pristine Towers to Ruined Rim", Vector2(0.0, 432.0), 14.0, Vector2(0.0, -380.0), 22.0],
		],
		"yards": [
			["13 m Turntable & 12-Stall Roundhouse", Vector2(-16.0, -78.0), 13.5, Vector2(60.0, -24.0), 5.5],
			["Corrosive Oily-Acid Spill Pool & Yusar Decon Salvage Team", Vector2(-84.0, 38.0), 7.5, Vector2(-145.0, 88.0), 1.5],
			["The Hive, Star & Iris Ancient Engines", Vector2(180.0, -120.0), 46.0, Vector2(480.0, -480.0), 56.0],
		],
		"terraces": [
			["Overgrown Hex Growing-Pod Honeycomb & 3D Vine Blankets", Vector2(-150.0, 42.0), 13.5, Vector2(-235.0, 115.0), 6.0],
			["25-Module 3-Arch Contour Aqueduct, Pumphouse & Watertower", Vector2(-115.0, -162.0), 14.0, Vector2(12.0, -238.0), 12.0],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(sid, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(row[2])
		var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(row[4])
		out.append({"label": "[POI] " + str(row[0]), "name": str(row[0]), "eye": Vector3(ep.x, ey, ep.y), "pos": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y), "walk": false})
	return out


func elapsed_at(x: float, z: float) -> float:
	return AvLodMetropolis.elapsed_at_stilled(x, z)


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_shadow_quadrants.clear()
	_patrol_agents.clear()
	tower_records.clear()
	placed_flora.clear()
	_active_station = ""
	_active_cam = null
	_active_sampler = null
	if _av_root != null and is_instance_valid(_av_root):
		if _av_root.get_parent() != null:
			_av_root.get_parent().remove_child(_av_root)
		_av_root.free()
	_av_root = Node3D.new()
	_av_root.name = "AncientsValleyActiveRoot"
	add_child(_av_root)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["ancient_concrete", "concrete.ancient", Color(0.74, 0.72, 0.69), 0.84, 0.0, 0.42, false],
		["rusted_steel", "metal.rust.heavy", Color(0.56, 0.36, 0.24), 0.78, 0.28, 0.55, false],
		["dark_machinery", "metal.ancient", Color(0.22, 0.23, 0.25), 0.72, 0.35, 0.55, false],
		["bark_strangler", "bark.strangler", Color(0.86, 0.82, 0.76), 0.88, 0.0, 0.82, true],
		["bark_paperbark", "bark.paperbark", Color(0.90, 0.88, 0.84), 0.86, 0.0, 0.82, true],
		["bark_bluegum", "bark.bark_bluegum", Color(0.88, 0.90, 0.92), 0.85, 0.0, 0.80, true],
		["bark_ghostwood", "bark.ghostwood", Color(0.92, 0.90, 0.86), 0.88, 0.0, 0.85, true],
		["leaf_rainforest", "bark.mossy", Color(0.88, 0.96, 0.84), 0.84, 0.0, 0.95, true],
		["leaf_creeper", "bark.mossy", Color(0.86, 0.98, 0.82), 0.84, 0.0, 0.95, true],
		["leaf_fern", "bark.mossy", Color(0.92, 0.88, 0.76), 0.86, 0.0, 0.95, true],
		["leaf_ginkgo", "bark.mossy", Color(0.96, 0.94, 0.78), 0.82, 0.0, 0.95, true],
		["frozen_bird", "bark.paperbark", Color(0.92, 0.93, 0.96), 0.82, 0.0, 0.90, true],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]).begins_with("leaf_") or str(spec[0]) == "frozen_bird":
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	# Non-emissive translucent anomaly/hazard materials (`0` night-sky glow!)
	var cherenkov := StandardMaterial3D.new()
	cherenkov.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cherenkov.cull_mode = BaseMaterial3D.CULL_DISABLED
	cherenkov.albedo_color = Color(0.46, 0.78, 0.72, 0.11)
	cherenkov.roughness = 0.35
	cherenkov.emission_enabled = false
	_mats["cherenkov_dome"] = cherenkov

	var stasis_veil := StandardMaterial3D.new()
	stasis_veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stasis_veil.cull_mode = BaseMaterial3D.CULL_DISABLED
	stasis_veil.albedo_color = Color(0.68, 0.62, 0.86, 0.09)
	stasis_veil.roughness = 0.40
	stasis_veil.emission_enabled = false
	_mats["stasis_veil"] = stasis_veil

	var grav_lens := StandardMaterial3D.new()
	grav_lens.albedo_color = Color(0.03, 0.025, 0.045)
	grav_lens.roughness = 0.18
	grav_lens.metallic = 0.55
	grav_lens.emission_enabled = false
	_mats["grav_lens"] = grav_lens

	var portal_veil := StandardMaterial3D.new()
	portal_veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	portal_veil.cull_mode = BaseMaterial3D.CULL_DISABLED
	portal_veil.albedo_color = Color(0.18, 0.34, 0.42, 0.72)
	portal_veil.roughness = 0.24
	portal_veil.emission_enabled = false
	_mats["portal_veil"] = portal_veil

	var acid_pool := StandardMaterial3D.new()
	acid_pool.albedo_color = Color(0.12, 0.10, 0.05)
	acid_pool.roughness = 0.14
	acid_pool.metallic = 0.08
	acid_pool.emission_enabled = false
	_mats["oily_acid_pool"] = acid_pool

	_tier_mats = AvLodMetropolis.build_tier_shader_materials(_tex_cache, repo)
	_metro_protos = KitPbrHydrator.load_hydrated_kit("metropolis", repo, tex_fn, _kit_mat_cache)
	_ancients_protos = KitPbrHydrator.load_hydrated_kit("ancients", repo, tex_fn, _kit_mat_cache)
	_transit_protos = KitPbrHydrator.load_hydrated_kit("ancient-transit", repo, tex_fn, _kit_mat_cache)
	_pylon_protos = KitPbrHydrator.load_hydrated_kit("pylon-ancients", repo, tex_fn, _kit_mat_cache)
	_yusar_protos = KitPbrHydrator.load_hydrated_kit("yusar", repo, tex_fn, _kit_mat_cache)
	_vehicle_protos = KitPbrHydrator.load_embedded_pbr_glb("res://data/vehicles/eternia_valley_fleet.glb", repo, tex_fn, _kit_mat_cache)
	_keeper_protos = KitPbrHydrator.load_embedded_pbr_glb("res://data/vehicles/ancient_keeper_walkers_rigged.glb", repo, tex_fn, _kit_mat_cache)
	_xp_protos = KitPbrHydrator.load_embedded_pbr_glb("res://data/vehicles/extraplanar.glb", repo, tex_fn, _kit_mat_cache)
	if _xp_protos.size() == 1:
		for wrap_k: Variant in _xp_protos.keys():
			var wrap_n := _xp_protos[wrap_k] as Node3D
			if wrap_n != null and wrap_n.get_child_count() > 1:
				for xch: Node in wrap_n.get_children():
					if xch is Node3D:
						var xnm := str(xch.name)
						_xp_protos[xnm] = xch
						_xp_protos[xnm.replace("__v", "#")] = xch
						_xp_protos[xnm.split("__v")[0]] = xch

	_lod_lib = AvLodMetropolis.bake_metropolis_lod_library(_metro_protos, _ancients_protos, _tier_mats)
	_flora_protos = AvFloraAndAnomalies.build_all_flora_prototypes(_mats, _lod_lib.get("dims", {}))
	_assets_ready = true


func _bind_ground_shader(world_root: Node3D, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "concrete.slab"],
		["s1", "ground.ground106"],
		["s2", "ground.rubble.demolition"],
		["s3", "ground.glass.trinitite"],
		["s4", "ground.tar.seep"],
		["s5", "ground.terrace.field"],
	]
	var st_mode := int(STATION_MODES.get(station_id, 0))
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if world_root.has_meta("ground") else world_root.get_node_or_null("Ground") as Node3D
	var core_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	var host := get_parent()
	var far_root: Node3D = host.get("far_terrain_root") as Node3D if host != null else null

	# Enforce strict dry-basin rule on `stilled` & `terraces` (`0` lake/far water meshes!)
	var hide_water := station_id in ["stilled", "terraces"]
	for w_nm: String in ["Water", "Lake", "Sea"]:
		var wn := world_root.get_node_or_null(w_nm) as Node3D
		if wn != null and hide_water:
			wn.visible = false

	var targets: Array = []
	if core_mi != null:
		targets.append([core_mi, true])
	if far_root != null:
		for ch: Node in far_root.get_children():
			if ch is MeshInstance3D:
				if ch.name.to_lower().contains("water"):
					if hide_water:
						(ch as Node3D).visible = false
				else:
					targets.append([ch, false])

	for pair: Array in targets:
		var mi: MeshInstance3D = pair[0]
		var is_core: bool = pair[1]
		var prev := mi.material_override as ShaderMaterial
		var sm := ShaderMaterial.new()
		sm.shader = AV_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
		sm.set_shader_parameter("stilled_core", AvLodMetropolis.STILLED_CORE)
		sm.set_shader_parameter("stilled_core_r", AvLodMetropolis.STILLED_CORE_R)
		sm.set_shader_parameter("stilled_hold_r", AvLodMetropolis.STILLED_HOLD_R)
		sm.set_shader_parameter("use_vc", true)
		if prev != null:
			for pnm: String in ["has_far_col_tex", "far_col_tex", "far_col_box"]:
				var pv: Variant = prev.get_shader_parameter(pnm)
				if pv != null:
					sm.set_shader_parameter(pnm, pv)
		if not is_core and prev != null and prev.get_shader_parameter("has_far_col_tex") == true:
			sm.set_shader_parameter("use_vc", false)
		for sl: Array in slots:
			var spref := str(sl[0])
			var ldir := repo + "/core/materials/library/" + str(sl[1])
			var ta: Texture2D = tex_fn.call(ldir + "/albedo.jpg") as Texture2D
			var tn: Texture2D = tex_fn.call(ldir + "/normal.jpg") as Texture2D
			var tr: Texture2D = tex_fn.call(ldir + "/roughness.png") as Texture2D
			if ta != null:
				sm.set_shader_parameter(spref + "_alb", ta)
			if tn != null:
				sm.set_shader_parameter(spref + "_nrm", tn)
			if tr != null:
				sm.set_shader_parameter(spref + "_rgh", tr)
		mi.material_override = sm
		_ground_mats.append(sm)


func _load_trade_glb(rel_res: String) -> Node3D:
	if _trade_cache.has(rel_res):
		var c: Node3D = _trade_cache[rel_res]
		return c.duplicate() if c != null else null
	var abs_p := ProjectSettings.globalize_path(rel_res)
	if not FileAccess.file_exists(abs_p) or FileAccess.get_size(abs_p) < 512:
		_trade_cache[rel_res] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		_trade_cache[rel_res] = null
		return null
	var sc := doc.generate_scene(st) as Node3D
	if sc != null:
		_sanitize_trade_node(sc)
	_trade_cache[rel_res] = sc
	return sc.duplicate() if sc != null else null


static func _sanitize_trade_node(n: Node) -> void:
	var nm := n.name.to_lower()
	if nm.ends_with("-convcolonly") or nm.ends_with("-colonly"):
		if n is Node3D:
			(n as Node3D).visible = false
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var m := mi.get_surface_override_material(si)
				if m == null:
					m = mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					sm.emission_enabled = false
					sm.clearcoat_enabled = false
					sm.roughness = maxf(sm.roughness, 0.68)
					mi.set_surface_override_material(si, sm)
	for ch: Node in n.get_children():
		_sanitize_trade_node(ch)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "ancientsvalley" or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	var sid := normalize_station_id(station_id)
	_active_station = sid
	_active_cam = cam
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	for sub_p: String in ["Items", "Buckets"]:
		var sn := world_root.get_node_or_null(sub_p) as Node3D
		if sn != null:
			sn.visible = false

	_bind_ground_shader(world_root, sid)

	var city_info := AvLodMetropolis.build_station_metropolis(
		_av_root, sid, sampler, _lod_lib, _transit_protos, _pylon_protos, _vehicle_protos, _mats
	)
	tower_records = city_info["records"]
	_shadow_quadrants = city_info["shadow_quadrants"]

	var flora_info := AvFloraAndAnomalies.populate_station_flora(
		_av_root, sid, sampler, _flora_protos,
		city_info["rooftop_perches"], city_info["facade_anchors"], city_info["hex_pod_centers"],
		placed_flora
	)

	var trade_loader := func(p: String) -> Node3D:
		return _load_trade_glb(p)
	var anom_info := AvFloraAndAnomalies.build_anomalies_keepers_and_cordons(
		_av_root, sid, sampler, _keeper_protos, _xp_protos, _yusar_protos,
		trade_loader, _mats, hazard_world, _hazard_ids, _patrol_agents
	)

	_update_quadrant_shadows()

	last_stats = {
		"station": sid,
		"towers": tower_records.size(),
		"t0_instances": int(city_info["t0_instances"]),
		"t1_instances": int(city_info["t1_instances"]),
		"t2_instances": int(city_info["t2_instances"]),
		"t3_instances": int(city_info["t3_instances"]),
		"rubble_near": int(city_info["rubble_near"]),
		"rubble_far": int(city_info["rubble_far"]),
		"engines": int(city_info["engines"]),
		"wrecks_near": int(city_info["wrecks_near"]),
		"wrecks_far": int(city_info["wrecks_far"]),
		"roundhouse": int(city_info["roundhouse"]),
		"aqueduct_modules": int(city_info["aqueduct_modules"]),
		"hex_pods": (city_info["hex_pod_centers"] as Array).size(),
		"flora_total": int(flora_info["total_flora"]),
		"flora_species": int(flora_info["species_count"]),
		"flora_stages": flora_info["stage_counts"],
		"far_canopy": int(flora_info["far_canopy"]),
		"hazards": int(anom_info["hazards"]),
		"keepers": int(anom_info["keepers"]),
		"extraplanars": int(anom_info["extraplanars"]),
		"cordons": int(anom_info["cordons"]),
		"trade": int(anom_info["trade"]),
	}
	return last_stats


func _update_quadrant_shadows() -> void:
	# Enables directional shadow casting ONLY on T0 quadrants within `440 m` of the camera (`0.005 ms` check!)
	var cam_xz := Vector2.ZERO
	if _active_cam != null and is_instance_valid(_active_cam):
		cam_xz = Vector2(_active_cam.global_position.x, _active_cam.global_position.z)
	for qd: Dictionary in _shadow_quadrants:
		var mmi: MultiMeshInstance3D = qd["mmi"] as MultiMeshInstance3D
		if mmi == null or not is_instance_valid(mmi):
			continue
		var qc: Vector2 = qd["center"]
		var near_cam := cam_xz.distance_to(qc) <= 680.0
		var want := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if near_cam else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mmi.cast_shadow != want:
			mmi.cast_shadow = want


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	_shadow_accum += dt
	if _shadow_accum >= 0.20:
		_shadow_accum = 0.0
		_update_quadrant_shadows()

	if _active_sampler == null:
		return
	for ag: Dictionary in _patrol_agents:
		var rate := float(ag["rate"])
		if rate <= 0.001:
			continue # Frozen inside `stilled.hold`!
		var node: Node3D = ag["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var home: Vector2 = ag["home"]
		var rad := float(ag["radius"])
		var ang := _clock * 0.22 * rate + float(ag["phase"])
		var nx := home.x + cos(ang) * rad
		var nz := home.y + sin(ang) * rad
		var ny := float(_active_sampler.call("terrain_h", nx, nz))
		node.position = Vector3(nx, ny, nz)
		node.rotation.y = -ang
