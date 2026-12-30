extends Node3D
## SAVANNAH RIM BIOMES GODOT PUNCH-UP CONTROLLER (`godot/savannah_rim/sr_region_look.gd`).
##
## Orchestrates all 4 Savannah Rim stations (`serim`, `erim`, `north`, `rim-slope`), keeping
## each regional rim's distinct ecology, geology, tropisms, fauna ratio, cultural architecture,
## hazards, and trade cargo unmistakable:
##   1. `serim` ("The Incense Country"): Peeling-paperbark `incense` (*Boswellia*), kopje `rainrose`
##      (*Adenium*), candelabra `raindragon` (*Dracaena*), synchronized copper-red flushing
##      `rustmiombo` (`card.leaf.miombo`), NE wet-face `cloudavocado` with ENE (`az 66 deg`)
##      Gas-Giant epiphyte gardens, white-and-Iziz-orange Talei/Pylon milestone (`talia.glb` +
##      straight-cut Izani/Talei `KScript` plaque), frankincense & dragon's-blood trade cargo.
##   2. `erim` ("The Old Lines"): Pisolitic ferricrete ironstone pavements & laterite breakaways,
##      Palaeozoic `firescale` (*Sigillaria*), `az 66 deg` Giant-combed `emberspike`, `combtree`
##      hung with `3-5 m` `organic.comb.bee` giant-bee combs, alien translucent silica `glasswand`
##      rosettes (Fridon's wormwick source) & fire-orange `bolster` cushions, Iziz Fridon milestone
##      + Beast-Rider Fort Ordo hitching pole, wormwick & honey trade cargo.
##   3. `north` ("The Blind Grass"): Sea of `5-8 m` `blindgrass` cut by `3 m`-wide cleared Screamer
##      ambush lanes, towering bleached `bonegiant` skeletons draped in `widowhair`, bleeding
##      `bloodwood` galleries, and non-literate Screamer (`screamers.glb`) skull-and-bloodwood-ochre
##      territory pole (`0` written script!).
##   4. `rim-slope` ("Caprock Parkland & Stub Steppe"): Stratified redbed caprock scarp ledges,
##      3-tier `umbrella_shelf` trees, `stub_lycopsid` (*Pleuromeia*) colonies, alien pyrophytic
##      purple `vain` fronds, and 50/50 East Abyss bridge fauna.

const CdBuilder := preload("res://crater_drylands/cd_flora_and_landforms.gd")
const SrBuilder := preload("res://savannah_rim/sr_flora_and_landforms.gd")
const HlFaunaSites := preload("res://highlands_lowlands/hl_fauna_and_sites.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const HANDLED_BIOMES := ["savannah-rim"]

var _root: Node3D = null
var _tex_cache: Dictionary = {}
var _gltf_cache: Dictionary = {}
var _assets_ready := false
var _mats: Dictionary = {}
var _protos: Dictionary = {}
var _fauna_helper: RefCounted = null
var _xeno_walkers: Array[Dictionary] = []
var _active_station := ""
var _active_sampler: RefCounted = null
var _clock := 0.0
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id in HANDLED_BIOMES


func _ready() -> void:
	_root = Node3D.new()
	_root.name = "SavannahRimRegionPass"
	add_child(_root)
	set_process(true)


func _exit_tree() -> void:
	for v_n: Variant in _gltf_cache.values():
		if is_instance_valid(v_n) and v_n is Node and (v_n as Node).get_parent() == null:
			(v_n as Node).free()
	_gltf_cache.clear()
	_tex_cache.clear()
	_mats.clear()
	_protos.clear()


func clear_pass() -> void:
	_active_station = ""
	_active_sampler = null
	_xeno_walkers.clear()
	if _fauna_helper != null:
		_fauna_helper.call("clear_all")
	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_assets() -> void:
	var repo := _repo_root()
	if not _assets_ready:
		_assets_ready = true
		_mats = SrBuilder.build_materials(repo, _tex_cache)
		SrBuilder.build_all_prototypes(_protos, _mats)
	if _fauna_helper == null:
		_fauna_helper = HlFaunaSites.new()
	_fauna_helper.call("ensure_materials", repo + "/core/materials/library/", Callable(self, "_tex"), _mats)


func _load_glb(res_path: String) -> Node3D:
	if _gltf_cache.has(res_path):
		return _gltf_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_gltf_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		_gltf_cache[res_path] = null
		return null
	var sc := doc.generate_scene(st) as Node3D
	_gltf_cache[res_path] = sc
	return sc


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null or biome_id != "savannah-rim":
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 42.0
	var ez := cz + 42.0
	var tx := cx + 10.0
	var tz := cz - 10.0
	var agl := 6.8 if station_id != "north" else 7.8 # peer across 6 m blindgrass & cleared lane into bonegiant!
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {
		"eye": Vector3(ex, eg + agl, ez),
		"target": Vector3(tx, tg + (8.5 if station_id == "north" else 5.2), tz),
	}


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: KHazardWorld = null
) -> Dictionary:
	clear_pass()
	if not handles_biome(biome_id) or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_root.visible = true
	_active_station = station_id
	_active_sampler = sampler

	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"near_landforms": 0,
		"mid_landforms": 0,
		"far_landforms": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"ambush_lanes_cleared": 0,
		"water_grounded": 0,
		"fauna_total": 0,
		"terrestrial_fauna_ratio": 0.75 if station_id != "rim-slope" else 0.50,
		"setpieces_placed": 0,
		"trade_props": 0,
		"hazards_added": 0,
	}

	_dress_and_matte_imported(world_root, station_id, stats)
	_build_landforms_and_dambos(station_id, sampler, stats)
	_populate_rim_flora(station_id, sampler, stats)
	_populate_fauna_and_cultural_sites(station_id, sampler, hazard_world, stats)
	_sync_atmosphere()

	last_stats = stats
	return stats


func _dress_and_matte_imported(world_root: Node3D, station_id: String, stats: Dictionary) -> void:
	for holder_name: String in ["Buckets", "Items"]:
		var hnode := world_root.get_node_or_null(holder_name)
		if hnode == null:
			continue
		_fix_grass_flip_v(hnode)
		for ch: Node in hnode.get_children():
			if ch is GeometryInstance3D:
				var gi := ch as GeometryInstance3D
				if gi.material_override is StandardMaterial3D:
					var sm := gi.material_override as StandardMaterial3D
					sm.roughness = maxf(sm.roughness, 0.80)
					sm.metallic_specular = minf(sm.metallic_specular, 0.12)
					sm.emission_enabled = false
			if ch is MeshInstance3D:
				var mi := ch as MeshInstance3D
				var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
				var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
				if nm.contains("mound") or nm.contains("termite"):
					mi.material_override = _mats["termite_cathedral"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif nm.contains("cap") or nm.contains("scarp") or (station_id == "rim-slope" and nm.contains("rock")):
					mi.material_override = _mats["redbed_caprock"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif nm.contains("kopje") or nm.contains("granite") or nm.contains("rock"):
					mi.material_override = _mats["laterite_breakaway" if station_id == "erim" else "granite_kopje"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif mi.mesh != null:
					for si: int in mi.mesh.get_surface_count():
						var m := mi.mesh.surface_get_material(si)
						if m is StandardMaterial3D:
							(m as StandardMaterial3D).roughness = maxf((m as StandardMaterial3D).roughness, 0.80)
							(m as StandardMaterial3D).metallic_specular = minf((m as StandardMaterial3D).metallic_specular, 0.12)
							(m as StandardMaterial3D).emission_enabled = false


static func _fix_grass_flip_v(node: Node) -> void:
	if node == null:
		return
	var meta: Dictionary = node.get_meta("krator", {}) if node.has_meta("krator") else {}
	var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + node.name).to_lower()
	if nm.contains("blindgrass") or nm.contains("redoat"):
		if node is GeometryInstance3D:
			var gi := node as GeometryInstance3D
			if gi.material_override is ShaderMaterial:
				var sm_o := gi.material_override as ShaderMaterial
				if sm_o.get_shader_parameter("flip_v") is bool and not bool(sm_o.get_shader_parameter("flip_v")):
					sm_o.set_shader_parameter("flip_v", true)
		var m_src: Mesh = null
		if node is MeshInstance3D:
			m_src = (node as MeshInstance3D).mesh
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			m_src = (node as MultiMeshInstance3D).multimesh.mesh
		if m_src != null:
			for si: int in m_src.get_surface_count():
				var sm_s := m_src.surface_get_material(si)
				if sm_s is ShaderMaterial:
					var ssm := sm_s as ShaderMaterial
					if ssm.get_shader_parameter("flip_v") is bool and not bool(ssm.get_shader_parameter("flip_v")):
						ssm.set_shader_parameter("flip_v", true)
	for ch: Node in node.get_children():
		_fix_grass_flip_v(ch)


func _build_landforms_and_dambos(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Fluted Dense-Air (`1.68 - 1.88 atm`) Red-Clay Termite Cathedrals (`6 - 13 m`) across all 4 stations!
	var tm_mesh := CdBuilder.build_fluted_termite_cathedral_mesh(2.1, 8.8, _mats["termite_cathedral"])
	var tm_xfs: Array[Transform3D] = []
	for ti: int in 20:
		var at := float(ti) * 2.39996 + 0.3
		var rt := 24.0 + 110.0 * sqrt(float(ti + 1) / 20.0)
		var tx := clampf(cx + cos(at) * rt, bx.x + 18.0, bx.z - 18.0)
		var tz := clampf(cz + sin(at) * rt, bx.y + 18.0, bx.w - 18.0)
		if station_id == "north" and _in_screamer_lane(tx - cx, tz - cz):
			continue
		var ty := _min_perimeter_y(sampler, tx, tz, 2.0)
		if ty <= float(sampler.call("water_h", tx, tz)) + 0.5:
			continue
		var tsc := 0.60 + 0.72 * fposmod(float(ti) * 0.41, 1.0)
		tm_xfs.append(Transform3D(Basis(Vector3.UP, at).scaled(Vector3.ONE * tsc), Vector3(tx, ty - 0.25, tz)))
	_add_mm("SavannahTermiteCathedrals", tm_mesh, tm_xfs)
	stats["near_landforms"] = int(stats["near_landforms"]) + tm_xfs.size()

	# 2. Regional Bedrock Landforms (`ironstone` pavements & laterite breakaways on `erim`/`serim`, redbed caprock on `rim-slope`)
	var rock_mat: Material = _mats["redbed_caprock" if station_id == "rim-slope" else ("laterite_breakaway" if station_id == "erim" else "granite_kopje")]
	var tor_mesh := CdBuilder.build_stepped_kopje_mesh(13.5, 10.5 if station_id != "erim" else 4.2, 2.1, rock_mat)
	var near_r: Array[Transform3D] = []
	var mid_r: Array[Transform3D] = []
	var far_r: Array[Transform3D] = []
	for ri: int in 5:
		var ar := float(ri) * 1.25 + 0.7
		var rr := 52.0 + float(ri) * 18.0
		var rx := clampf(cx + cos(ar) * rr, bx.x + 26.0, bx.z - 26.0)
		var rz := clampf(cz + sin(ar) * rr, bx.y + 26.0, bx.w - 26.0)
		var ry := _min_perimeter_y(sampler, rx, rz, 10.0)
		near_r.append(Transform3D(Basis(Vector3.UP, ar), Vector3(rx, ry - 1.1, rz)))
	_add_mm("NearSavannahOutcrops", tor_mesh, near_r)
	stats["near_landforms"] = int(stats["near_landforms"]) + near_r.size()

	if station_id in ["erim", "serim"]:
		var n_pav := 8 if station_id == "erim" else 4
		for pi: int in n_pav:
			var px := clampf(cx - 48.0 + float(pi) * 16.0, bx.x + 24.0, bx.z - 24.0)
			var pz := clampf(cz - 24.0 + sin(float(pi) * 1.4) * 28.0, bx.y + 24.0, bx.w - 24.0)
			var pav := MeshInstance3D.new()
			pav.mesh = _build_conformed_patch(sampler, px, pz, 14.0, 0.04, _mats["ironstone_pavement"])
			pav.position = Vector3(px, float(sampler.call("terrain_h", px, pz)), pz)
			_root.add_child(pav)

	for mi_i: int in 16:
		var am_i := float(mi_i) / 16.0 * TAU + 0.25
		var rm_i := 320.0 + 500.0 * fposmod(float(mi_i) * 0.618, 1.0)
		var mx := cx + cos(am_i) * rm_i
		var mz := cz + sin(am_i) * rm_i
		mid_r.append(Transform3D(Basis(Vector3.UP, am_i).scaled(Vector3.ONE * 1.6), Vector3(mx, float(sampler.call("terrain_h", mx, mz)) - 2.4, mz)))
	_add_mm("MidSavannahOutcrops", tor_mesh, mid_r)
	stats["mid_landforms"] = mid_r.size()

	for fi_i: int in 18:
		var af_i := float(fi_i) / 18.0 * TAU
		var rf_i := 1050.0 + 780.0 * fposmod(float(fi_i) * 0.37, 1.0)
		var fx := cx + cos(af_i) * rf_i
		var fz := cz + sin(af_i) * rf_i
		far_r.append(Transform3D(Basis(Vector3.UP, af_i).scaled(Vector3.ONE * 2.5), Vector3(fx, float(sampler.call("terrain_h", fx, fz)) - 3.8, fz)))
	_add_mm("FarSavannahOutcrops", tor_mesh, far_r)
	stats["far_landforms"] = far_r.size()

	# 3. Grounded Clear-Amber Dambo Waterhole (`0` floating water!)
	var wx := clampf(cx + 16.0, bx.x + 28.0, bx.z - 28.0)
	var wz := clampf(cz - 14.0, bx.y + 28.0, bx.w - 28.0)
	_add_grounded_dambo_pool(sampler, wx, wz, 11.0, _mats["amber_gallery_water"])
	stats["water_grounded"] = 1


static func _in_screamer_lane(dx: float, dz: float) -> bool:
	# Two intersecting 3.6 m-wide cleared Screamer ambush lanes cutting through the 6 m `blindgrass` on `north`!
	var d1 := absf(dx * 0.78 - dz * 0.62)
	var d2 := absf((dx + 14.0) * 0.52 + (dz - 8.0) * 0.85)
	return d1 < 2.2 or d2 < 2.0


func _populate_rim_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	var palette: Array[String] = []
	match station_id:
		"serim":
			palette = [
				"rustmiombo", "incense_boswellia", "raindragon_candelabra",
				"kopje_rainrose", "cloudavocado_leanfern", "borassus_fanpalm", "umbrella_thorn",
			]
		"erim":
			palette = [
				"firescale_sigillaria", "emberspike_giantlean", "combtree_beehives",
				"borassus_fanpalm", "umbrella_thorn", "rustmiombo",
			]
		"north":
			palette = [
				"bonegiant_widowhair", "bloodwood_gallery", "borassus_fanpalm", "umbrella_thorn",
			]
		_: # `rim-slope`
			palette = [
				"umbrella_shelf_absav", "stub_lycopsid_colony", "umbrella_thorn",
				"borassus_fanpalm", "kopje_rainrose",
			]

	var buckets: Dictionary = {}
	var n_trees := 72 if station_id == "north" else 94
	for ti: int in n_trees:
		var a := float(ti) * 2.39996 + 0.18
		var r := 15.0 + 138.0 * sqrt(float(ti + 1) / float(n_trees))
		var tx := clampf(cx + cos(a) * r, bx.x + 14.0, bx.z - 14.0)
		var tz := clampf(cz + sin(a) * r, bx.y + 14.0, bx.w - 14.0)
		if station_id == "north" and _in_screamer_lane(tx - cx, tz - cz):
			continue
		var ty := float(sampler.call("terrain_h", tx, tz))
		if ty <= float(sampler.call("water_h", tx, tz)) + 0.5:
			continue
		var sp_name: String = palette[ti % palette.size()]
		if sp_name == "bonegiant_widowhair" and (ti % 8 != 0 or r < 32.0):
			sp_name = "bloodwood_gallery"
		var st_name: String = SrBuilder.STAGES[ti % SrBuilder.STAGES.size()]
		if sp_name == "bonegiant_widowhair":
			st_name = "veteran" if ti % 2 == 0 else "mature"
		# Preserve exact ENE (`az 66 deg`) world orientation on Giant-leaning species (`yaw == 0`!)
		var yaw_t := 0.0 if sp_name in ["emberspike_giantlean", "firescale_sigillaria", "cloudavocado_leanfern"] else a
		var sc := 0.86 + 0.28 * fposmod(float(ti) * 0.37, 1.0)
		var bkey := sp_name + "|" + st_name
		if not buckets.has(bkey):
			buckets[bkey] = []
		(buckets[bkey] as Array).append(Transform3D(Basis(Vector3.UP, yaw_t).scaled(Vector3.ONE * sc), Vector3(tx, ty - 0.12, tz)))
		stats["trees_placed"] = int(stats["trees_placed"]) + 1

	for bk: String in buckets.keys():
		var parts := bk.split("|")
		var mesh_p: ArrayMesh = (_protos[parts[0]] as Dictionary)[parts[1]] as ArrayMesh
		var typed_t: Array[Transform3D] = []
		for xv: Variant in (buckets[bk] as Array):
			typed_t.append(xv as Transform3D)
		_add_mm("SrFlora_%s_%s" % [parts[0], parts[1]], mesh_p, typed_t)

	# Regional Floor Swards (`blindgrass` + ambush lanes on `north`; `glasswand` + `bolster` + `monsoon_cycad` on `erim`; `vain` on `rim-slope`; `redoat` everywhere)
	var floor_buckets := {
		"floor_redoat": [],
		"floor_blindgrass_tall": [],
		"floor_bolster_cushion": [],
		"floor_monsoon_cycad": [],
		"floor_vain_purple": [],
		"floor_glasswand_xeno": [],
	}
	var n_floor := 240 if station_id == "north" else 175
	for fi: int in n_floor:
		var af := float(fi) * 2.39996
		var rf := 6.0 + 115.0 * sqrt(float(fi + 1) / float(n_floor))
		var fx := clampf(cx + cos(af) * rf, bx.x + 12.0, bx.z - 12.0)
		var fz := clampf(cz + sin(af) * rf, bx.y + 12.0, bx.w - 12.0)
		if station_id == "north" and _in_screamer_lane(fx - cx, fz - cz):
			stats["ambush_lanes_cleared"] = int(stats["ambush_lanes_cleared"]) + 1
			continue
		var fy := float(sampler.call("terrain_h", fx, fz))
		if fy <= float(sampler.call("water_h", fx, fz)) + 0.35:
			continue
		var fk := "floor_redoat"
		if station_id == "north":
			fk = "floor_blindgrass_tall" if (fi % 5 != 0) else "floor_redoat"
		elif station_id == "erim":
			if fi % 5 == 0:
				fk = "floor_glasswand_xeno"
			elif fi % 4 == 1:
				fk = "floor_bolster_cushion"
			elif fi % 4 == 2:
				fk = "floor_monsoon_cycad"
		elif station_id == "rim-slope" and fi % 3 == 0:
			fk = "floor_vain_purple"
		var fyaw := 0.0 if fk == "floor_glasswand_xeno" else af
		(floor_buckets[fk] as Array).append(Transform3D(Basis(Vector3.UP, fyaw), Vector3(fx, fy - 0.04, fz)))
		stats["understory_placed"] = int(stats["understory_placed"]) + 1

	for fkey: String in floor_buckets.keys():
		var arr_f: Array = floor_buckets[fkey]
		if not arr_f.is_empty():
			var typed_f: Array[Transform3D] = []
			for xvf: Variant in arr_f:
				typed_f.append(xvf as Transform3D)
			_add_mm("SrFloor_" + fkey, _protos[fkey] as ArrayMesh, typed_f)


func _populate_fauna_and_cultural_sites(
	station_id: String,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Canonical Fauna Ratio (`75%` terr / `25%` xeno on `serim`, `erim`, `north`; `50%` / `50%` on `rim-slope` bridging into `eastabyss`)
	var terr_list: Array[String] = []
	var n_xeno_species := 2
	match station_id:
		"serim":
			terr_list = ["pm_cliff_pronghorn", "great-aurochs", "mound-termite", "giant-honeybee", "llama", "thin-air-kite"]
		"erim":
			terr_list = ["pm_cliff_pronghorn", "br_threehorn_tricorn", "mound-termite", "giant-honeybee", "br_draught_millipede", "thin-air-kite"]
		"north":
			terr_list = ["br_draught_millipede", "br_hardshell_glyptodont", "mound-termite", "emperor-hornet", "stilt-walkingstick", "br_giant_dragonfly"]
		_: # `rim-slope` (`50%` terr = 4 species x 3 = 12, `50%` xeno = 4 species x 3 = 12)
			terr_list = ["pm_cliff_pronghorn", "mound-termite", "ash-goat", "thin-air-kite"]
			n_xeno_species = 4

	var terr_n := 0
	for sp_t: String in terr_list:
		_fauna_helper.call("_spawn_species", _root, sampler, sp_t, 3, cx, cz, 58.0, sp_t.hash())
		terr_n += 3

	var xeno_pool: Array[String] = ["savannah-glider", "hookstalker", "capstilt", "reedneck"]
	var xeno_n := 0
	for xi_s: int in n_xeno_species:
		var sp_x: String = xeno_pool[xi_s]
		_fauna_helper.call("_spawn_species", _root, sampler, sp_x, 3, cx + 10.0, cz - 10.0, 54.0, sp_x.hash())
		xeno_n += 3

	stats["fauna_total"] = terr_n + xeno_n
	stats["terrestrial_fauna_ratio"] = float(terr_n) / float(maxi(1, terr_n + xeno_n))

	# 2. Authentic Regional Cultural Setpieces & Trade Cargo
	var sx := clampf(cx - 20.0, bx.x + 24.0, bx.z - 24.0)
	var sz := clampf(cz + 18.0, bx.y + 24.0, bx.w - 24.0)
	var sy := float(sampler.call("terrain_h", sx, sz))

	if station_id == "serim":
		# White-and-Iziz-orange Talei / Pylon Caravan Waypost (1K-PBR colonnaded shrine + straight-cut Izani/Talei `KScript` plaque)
		var milestone := _build_talia_iziz_milestone("talia road")
		milestone.position = Vector3(sx, sy - 0.1, sz)
		_root.add_child(milestone)
		stats["setpieces_placed"] = 1
		var sh_x := sx - 5.6; var sh_z := sz - 3.4
		_spawn_regional_waypost_shelter("serim", Vector3(sh_x, _min_perimeter_y(sampler, sh_x, sh_z, 2.8) - 0.15, sh_z), 0.4, stats)
		_spawn_trade_list(sampler, sx + 1.8, sz + 0.8, [
			"res://data/props/trade/frankincense_resin_sack.glb",
			"res://data/props/trade/date_dragonblood_fardel.glb",
			"res://data/props/trade/joinery_timber_plank_stack.glb",
		], stats)

	elif station_id == "erim":
		# Imperial Iziz Fridon March Milestone + Beast-Rider Fort Ordo Hitching Shelter + Wormwick & Honey Cargo!
		var fridon_ms := _build_talia_iziz_milestone("fridon marka")
		fridon_ms.position = Vector3(sx, sy - 0.1, sz)
		_root.add_child(fridon_ms)
		stats["setpieces_placed"] = 1
		var br_x := sx - 5.2; var br_z := sz + 2.6
		_spawn_regional_waypost_shelter("erim", Vector3(br_x, _min_perimeter_y(sampler, br_x, br_z, 2.8) - 0.15, br_z), -0.35, stats)
		_spawn_trade_list(sampler, sx + 1.8, sz + 0.8, [
			"res://data/props/trade/wormwick_fungus_lacquer_caddy.glb",
			"res://data/props/trade/stone_honey_jar_crate.glb",
			"res://data/props/trade/mineral_pigment_tus_pack.glb",
		], stats)

	elif station_id == "north":
		# Non-literate Screamer Skull-and-Bloodwood-Ochre Territory Pole + Bone-and-Thatch Ambush Blind (STRICTLY 0 WRITTEN SCRIPT!)
		var pole := _build_screamer_skull_ochre_pole()
		pole.position = Vector3(cx + 3.2, float(sampler.call("terrain_h", cx + 3.2, cz + 2.5)) - 0.1, cz + 2.5)
		_root.add_child(pole)
		stats["setpieces_placed"] = 1
		_spawn_regional_waypost_shelter("north", Vector3(sx, _min_perimeter_y(sampler, sx, sz, 2.6) - 0.15, sz), 0.5, stats)
		_spawn_trade_list(sampler, sx + 2.4, sz + 1.2, [
			"res://data/props/trade/mineral_pigment_tus_pack.glb",
			"res://data/props/trade/joinery_timber_plank_stack.glb",
		], stats)

	else: # `rim-slope`
		var cap_cairn := _build_caprock_way_cairn()
		cap_cairn.position = Vector3(sx, sy - 0.1, sz)
		_root.add_child(cap_cairn)
		stats["setpieces_placed"] = 1
		_spawn_trade_list(sampler, sx + 1.6, sz + 0.8, [
			"res://data/props/trade/matted_salt_bale.glb",
			"res://data/props/trade/charcoal_bundle.glb",
		], stats)

	# 3. Savannah Rim `KHazard`s
	if hazard_world != null and hazard_world.hazards != null:
		hazard_world.hazards.add(KHazard.record("savannah_monsoon_grass_fire", Vector3(cx + 26.0, float(sampler.call("terrain_h", cx + 26.0, cz + 20.0)), cz + 20.0), {
			"kind": "fire", "danger": 0.82, "dose": 3.5, "shape": {"type": "cyl", "r": 10.0, "h": 3.0}, "look": false,
		}))
		stats["hazards_added"] = 1
		if station_id == "north":
			hazard_world.hazards.add(KHazard.record("screamer_lane_punji_trap", Vector3(cx + 6.0, float(sampler.call("terrain_h", cx + 6.0, cz + 4.5)), cz + 4.5), {
				"kind": "trap", "danger": 0.85, "dose": 12.0, "shape": {"type": "cyl", "r": 2.2, "h": 1.6}, "look": false,
			}))
			hazard_world.hazards.add(KHazard.record("silica_blindgrass_serration", Vector3(cx - 12.0, float(sampler.call("terrain_h", cx - 12.0, cz - 8.0)), cz - 8.0), {
				"kind": "thorn", "danger": 0.45, "dose": 0.6, "shape": {"type": "cyl", "r": 14.0, "h": 5.5}, "look": false,
			}))
			stats["hazards_added"] = 3
		elif station_id == "erim":
			hazard_world.hazards.add(KHazard.record("combtree_giant_bee_defense", Vector3(cx - 10.0, float(sampler.call("terrain_h", cx - 10.0, cz + 12.0)), cz + 12.0), {
				"kind": "poison", "danger": 0.65, "dose": 0.8, "shape": {"type": "cyl", "r": 8.0, "h": 6.0}, "look": false,
			}))
			stats["hazards_added"] = 2
		elif station_id == "serim":
			hazard_world.hazards.add(KHazard.record("rainrose_glycoside_sap", Vector3(cx + 14.0, float(sampler.call("terrain_h", cx + 14.0, cz - 16.0)), cz - 16.0), {
				"kind": "poison", "danger": 0.55, "dose": 0.5, "shape": {"type": "cyl", "r": 6.0, "h": 3.0}, "look": false,
			}))
			stats["hazards_added"] = 2
		elif station_id == "rim-slope":
			hazard_world.hazards.add(KHazard.record("caprock_escarpment_drop", Vector3(cx - 28.0, float(sampler.call("terrain_h", cx - 28.0, cz)), cz), {
				"kind": "fall", "danger": 0.85, "shape": {"type": "box", "w": 8.0, "d": 42.0, "h": 4.0}, "look": false,
			}))
			stats["hazards_added"] = 2


func _spawn_regional_waypost_shelter(kind_id: String, pos: Vector3, yaw_r: float, stats: Dictionary) -> void:
	## Grounded 1K-PBR regional vernacular waypost (`0` untextured white raw kit palaces, `0` floating walkways!):
	##   - `serim`: White-marble & Iziz-terracotta 4-column Talei caravan shade kiosk
	##   - `erim` : Laterite-plinth & timber Beast-Rider Fort Ordo hitching rail & roof
	##   - `north`: Bleached bone-giant rib & dry-grass Screamer ambush blind (`0` script!)
	var n := Node3D.new()
	n.name = ("SavannahRimWaypost_" + kind_id).validate_node_name()
	n.position = pos
	n.rotation.y = yaw_r

	var pl := MeshInstance3D.new()
	var pbm := BoxMesh.new()
	pbm.size = Vector3(4.2, 0.85, 3.4)
	pbm.material = _mats["talia_marble" if kind_id == "serim" else ("laterite_breakaway" if kind_id == "erim" else "granite_kopje")]
	pl.mesh = pbm
	pl.position.y = -0.10
	n.add_child(pl)

	if kind_id == "serim":
		for cx_p: float in [-1.55, 1.55]:
			for cz_p: float in [-1.15, 1.15]:
				var col := MeshInstance3D.new()
				var ccm := CylinderMesh.new()
				ccm.top_radius = 0.16; ccm.bottom_radius = 0.20; ccm.height = 2.65; ccm.radial_segments = 12
				ccm.material = _mats["talia_marble"]
				col.mesh = ccm
				col.position = Vector3(cx_p, 1.62, cz_p)
				n.add_child(col)
		var ent := MeshInstance3D.new()
		var ebm := BoxMesh.new()
		ebm.size = Vector3(3.75, 0.28, 2.95)
		ebm.material = _mats["talia_marble"]
		ent.mesh = ebm
		ent.position.y = 3.05
		n.add_child(ent)
		var hip := MeshInstance3D.new()
		var hpm := PrismMesh.new()
		hpm.size = Vector3(4.05, 0.78, 3.25)
		hpm.material = _mats["iziz_terracotta"]
		hip.mesh = hpm
		hip.position.y = 3.56
		n.add_child(hip)
	elif kind_id == "erim":
		for sx_p: float in [-1.65, 0.0, 1.65]:
			var post := MeshInstance3D.new()
			var pcm := CylinderMesh.new()
			pcm.top_radius = 0.11; pcm.bottom_radius = 0.14; pcm.height = 2.25; pcm.radial_segments = 8
			pcm.material = _mats["bark_bleached_bone"]
			post.mesh = pcm
			post.position = Vector3(sx_p, 1.40, -0.55)
			n.add_child(post)
		var rail := MeshInstance3D.new()
		var rcm := CylinderMesh.new()
		rcm.top_radius = 0.07; rcm.bottom_radius = 0.07; rcm.height = 3.65; rcm.radial_segments = 8
		rcm.material = _mats["bark_bleached_bone"]
		rail.mesh = rcm
		rail.rotation.z = PI * 0.5
		rail.position = Vector3(0.0, 1.32, 0.85)
		n.add_child(rail)
		var shed := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(3.85, 0.14, 2.45)
		sbm.material = _mats["iziz_terracotta"]
		shed.mesh = sbm
		shed.position = Vector3(0.0, 2.52, -0.35)
		shed.rotation.x = 0.18
		n.add_child(shed)
	else:
		for ri: int in 5:
			var u := float(ri) / 4.0 - 0.5
			var rib := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.06; bcm.bottom_radius = 0.12; bcm.height = 2.55; bcm.radial_segments = 8
			bcm.material = _mats["screamer_skull_bone"]
			rib.mesh = bcm
			rib.position = Vector3(u * 2.8, 1.42, -0.35)
			rib.rotation = Vector3(0.36, 0.0, -u * 0.35)
			n.add_child(rib)
		var blind := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(3.35, 1.45, 0.24)
		bbm.material = _mats["termite_cathedral"]
		blind.mesh = bbm
		blind.position = Vector3(0.0, 0.98, 0.72)
		n.add_child(blind)

	_root.add_child(n)
	stats["setpieces_placed"] = int(stats["setpieces_placed"]) + 1


func _spawn_trade_list(sampler: RefCounted, bx0: float, bz0: float, paths: Array, stats: Dictionary) -> void:
	for i: int in paths.size():
		var p_str: String = str(paths[i])
		var tpl := _load_glb(p_str)
		if tpl == null:
			continue
		var inst := tpl.duplicate() as Node3D
		var px := bx0 + float(i) * 0.82
		var pz := bz0 + float(i % 2) * 0.35
		inst.position = Vector3(px, float(sampler.call("terrain_h", px, pz)), pz)
		inst.rotation.y = float(i) * 0.48
		_root.add_child(inst)
		stats["trade_props"] = int(stats["trade_props"]) + 1


func _build_talia_iziz_milestone(inscr: String) -> Node3D:
	# White-marble & Iziz-orange Talei / Fridon wayside milestone with straight-cut `KScript` glyph tablet
	var n := Node3D.new()
	n.name = "TaleiIzizWaysideMilestone"
	var plinth := MeshInstance3D.new()
	var pbm := BoxMesh.new()
	pbm.size = Vector3(1.35, 0.45, 1.35)
	pbm.material = _mats["talia_marble"]
	plinth.mesh = pbm
	plinth.position.y = 0.22
	n.add_child(plinth)

	var shaft := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(0.84, 2.35, 0.56)
	sbm.material = _mats["talia_marble"]
	shaft.mesh = sbm
	shaft.position.y = 1.60
	n.add_child(shaft)

	var frieze := MeshInstance3D.new()
	var fbm := BoxMesh.new()
	fbm.size = Vector3(0.92, 0.24, 0.64)
	fbm.material = _mats["iziz_terracotta"]
	frieze.mesh = fbm
	frieze.position.y = 2.68
	n.add_child(frieze)

	var qm := QuadMesh.new()
	qm.size = Vector2(0.58, 0.36)
	qm.material = KScript.vothic_plaque_mat(inscr, "marble")
	var plq := MeshInstance3D.new()
	plq.mesh = qm
	plq.position = Vector3(0.0, 1.85, 0.29)
	n.add_child(plq)
	return n


func _build_screamer_skull_ochre_pole() -> Node3D:
	# Non-literate Screamer (`north`) territory marker: bone-giant timber pole, beast skull & red bloodwood dots (0 script!)
	var n := Node3D.new()
	n.name = "ScreamerSkullOchrePole"
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.08; cm.bottom_radius = 0.13; cm.height = 3.8
	cm.material = _mats["bark_bleached_bone"]
	pole.mesh = cm
	pole.position.y = 1.9
	n.add_child(pole)

	var skull := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28; sm.height = 0.48
	sm.material = _mats["screamer_skull_bone"]
	skull.mesh = sm
	skull.position = Vector3(0.0, 3.65, 0.12)
	n.add_child(skull)

	for hs: float in [-1.0, 1.0]:
		var horn := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.02; hcm.bottom_radius = 0.06; hcm.height = 0.62
		hcm.material = _mats["screamer_skull_bone"]
		horn.mesh = hcm
		horn.position = Vector3(hs * 0.38, 3.82, 0.12)
		horn.rotation.z = -hs * 0.85
		n.add_child(horn)

	# 3 painted red bloodwood signal dots on shaft (pure non-verbal iconography)
	for di: int in 3:
		var dot := MeshInstance3D.new()
		var dsm := SphereMesh.new()
		dsm.radius = 0.065; dsm.height = 0.13
		dsm.material = _mats["iziz_terracotta"]
		dot.mesh = dsm
		dot.position = Vector3(0.0, 2.2 + float(di) * 0.32, 0.10)
		n.add_child(dot)
	return n


func _build_caprock_way_cairn() -> Node3D:
	var n := Node3D.new()
	n.name = "CaprockSandstoneCairn"
	for ti: int in 4:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var w := 1.5 - float(ti) * 0.28
		bm.size = Vector3(w, 0.42, w * 0.85)
		bm.material = _mats["redbed_caprock"]
		mi.mesh = bm
		mi.position.y = 0.21 + float(ti) * 0.40
		mi.rotation.y = float(ti) * 0.35
		n.add_child(mi)
	return n


func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_sampler == null:
		return
	var dt := clampf(delta, 0.0, 0.1)
	_clock += dt
	if _fauna_helper != null:
		_fauna_helper.call("step_all", dt, _active_sampler)
	_sync_atmosphere()


func _sync_atmosphere() -> void:
	var host_p := get_parent()
	if host_p == null:
		return
	var sky_v: Variant = host_p.get("sky")
	if not (sky_v is Object):
		return
	var sky_o := sky_v as Object
	if not (sky_o.get("env") is Environment):
		return
	var env := sky_o.get("env") as Environment
	var hr := float(sky_o.get("hour")) if sky_o.get("hour") != null else 15.0
	var night_k := maxf(smoothstep(17.4, 20.2, hr), 1.0 - smoothstep(4.6, 7.2, hr))
	env.glow_bloom = 0.0
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_enabled = (night_k < 0.35 and DisplayServer.get_name() != "headless")
	env.volumetric_fog_density = lerpf(0.00095, 0.0, night_k)


static func _min_perimeter_y(sampler: RefCounted, cx: float, cz: float, rad: float) -> float:
	var min_y := float(sampler.call("terrain_h", cx, cz))
	for i: int in 8:
		var a := float(i) / 8.0 * TAU
		min_y = minf(min_y, float(sampler.call("terrain_h", cx + cos(a) * rad, cz + sin(a) * rad)))
	return min_y


func _add_grounded_dambo_pool(sampler: RefCounted, cx: float, cz: float, rad: float, wmat: Material) -> void:
	var rim_min := _min_perimeter_y(sampler, cx, cz, rad)
	var cy := float(sampler.call("terrain_h", cx, cz))
	var wl := minf(cy, rim_min) + 0.03
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_pt := Vector3(0.0, wl, 0.0)
	for i: int in 18:
		var a0 := float(i) / 18.0 * TAU
		var a1 := float(i + 1) / 18.0 * TAU
		var x0 := cos(a0) * rad; var z0 := sin(a0) * rad
		var x1 := cos(a1) * rad; var z1 := sin(a1) * rad
		var y0 := minf(wl, float(sampler.call("terrain_h", cx + x0, cz + z0)) + 0.02)
		var y1 := minf(wl, float(sampler.call("terrain_h", cx + x1, cz + z1)) + 0.02)
		st.set_normal(Vector3.UP); st.add_vertex(c_pt)
		st.set_normal(Vector3.UP); st.add_vertex(Vector3(x1, y1, z1))
		st.set_normal(Vector3.UP); st.add_vertex(Vector3(x0, y0, z0))
	var mi := MeshInstance3D.new()
	mi.name = "GroundedSavannahDamboPool"
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, wmat)
	mi.position = Vector3(cx, 0.0, cz)
	_root.add_child(mi)


func _build_conformed_patch(sampler: RefCounted, cx: float, cz: float, rad: float, lift: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cy := float(sampler.call("terrain_h", cx, cz))
	var c_pt := Vector3(0.0, lift, 0.0)
	for i: int in 16:
		var a0 := float(i) / 16.0 * TAU
		var a1 := float(i + 1) / 16.0 * TAU
		var r0 := rad * (0.85 + 0.20 * sin(a0 * 3.0 + cx * 0.05))
		var r1 := rad * (0.85 + 0.20 * sin(a1 * 3.0 + cx * 0.05))
		var x0 := cos(a0) * r0; var z0 := sin(a0) * r0
		var x1 := cos(a1) * r1; var z1 := sin(a1) * r1
		var y0 := float(sampler.call("terrain_h", cx + x0, cz + z0)) - cy + lift
		var y1 := float(sampler.call("terrain_h", cx + x1, cz + z1)) - cy + lift
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(c_pt)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 0)); st.add_vertex(Vector3(x1, y1, z1))
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 0)); st.add_vertex(Vector3(x0, y0, z0))
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _add_mm(node_name: String, mesh: Mesh, xfs: Array[Transform3D]) -> MultiMeshInstance3D:
	if mesh == null or xfs.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	_root.add_child(mmi)
	return mmi
