extends Node3D
## BOWL DESERT, SE OUTER WALL / GODSGATE & STALKER-GATE CARAVAN CORRIDOR PASS
## (`godot/catch_twins_bowl/bc_region_look.gd`).
##
## Upgrades 16 walkable stations across 3 connected frontier biomes:
##   1. `bowl-sedesert` (6 stations):
##        - `bowl`          : Hypersaline Bowl Salt Lake (-990 m), polygonal halite pressure ridges, flamingos & Train of Jabal
##        - `jabal-solta`   : Bunded pink-halite evaporation pans, saqiya salt-rake rig & Dasri zabur wakala sheds under Kaluts
##        - `mantis`        : Dense-air (1.58 atm) Socotran Dragon's-Blood & Bottle-Tree monsoon oasis, Three-Fabric Dasri/Yuni/Izani
##                            compounds, resin steelyard rig & Giant Bowl Praying Mantises (1.15 m, 3D glossy compound eyes)
##        - `oasis`         : Red-sandstone wadi palm gorge, badgir wind-tower caravanserai & resting mezcal/resin caravan
##        - `parabola-apron`: Sealed Parabola north bore collar, sheared 30 m Ancient highway & Four-Tongue water-stage board
##        - `steppe`        : Tafoni granite kopjes, fairy-circle bunchgrass, Dasri black goat-hair bayt nomad camp & pronghorns
##   2. `seouterwall` (6 stations):
##        - `babalhawa`     : Godsgate & Bab al-Hawa Vent-Shaft Sanctuary (+3,550 m, 30 m broken Ancient highway, parabolic
##                            wind-baffles, 40 m warm-drafting bore ventilation collar, Four-Tongue rime stele & caravan halt)
##        - `gatetarn`, `ambertarn`, `mirrorscarp`, `coppertarn`, `crest`
##   3. `stalker-gate` (4 stations — STRICTLY ZERO STALKER MECHS, ZERO HUB 01):
##        - `defiles`, `gatehouse`, `north-col`, `vapora`

const CtbFlora := preload("res://catch_twins_bowl/ctb_flora.gd")
const CtbLiving := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const SwMountainRelief := preload("res://catch_twins_bowl/sw_mountain_relief.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _flora_mats := {}
var _pbr_mats := {}
var _living: RefCounted = null
var _mtn_relief: RefCounted = null
var _bc_root: Node3D = null
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var last_stats := {}


func _ready() -> void:
	_bc_root = Node3D.new()
	_bc_root.name = "BowlAndMountainCaravansPass"
	add_child(_bc_root)
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	if _living != null:
		_living.call("clear_all")
	if _bc_root != null:
		for ch: Node in _bc_root.get_children():
			_bc_root.remove_child(ch)
			ch.free()
		_bc_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.fog_aerial_perspective = 0.0


func _process(delta: float) -> void:
	if _bc_root == null or not _bc_root.visible:
		return
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	if _living != null:
		_living.call("step", clampf(delta, 0.0, 0.1), _active_sampler, cam_pos)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_region_env((sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	if not _flora_ready:
		_flora_ready = true
		_flora_mats = CtbFlora.dress_materials(_flora_protos, repo, _tex_cache)
		_pbr_mats["palm_bark"] = CtbLiving._make_pbr(lib_dir + "bark.palm", Callable(self, "_tex"), Color(0.76, 0.65, 0.52), 0.88, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["acacia_bark"] = CtbLiving._make_pbr(lib_dir + "bark.mesquite", Callable(self, "_tex"), Color(0.72, 0.60, 0.48), 0.90, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["larch_bark"] = CtbLiving._make_pbr(lib_dir + "bark.larch", Callable(self, "_tex"), Color(0.72, 0.62, 0.52), 0.88, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["ancient_concrete"] = CtbLiving._make_pbr(lib_dir + "concrete.ancient", Callable(self, "_tex"), Color(0.80, 0.76, 0.70), 0.86, 0.0, Vector3(0.18, 0.18, 0.18), true)
		_pbr_mats["red_sandstone"] = CtbLiving._make_pbr(lib_dir + "rock.sandstone.bedded.red", Callable(self, "_tex"), Color(0.95, 0.88, 0.82), 0.84, 0.0, Vector3(0.16, 0.16, 0.16), true)
		_pbr_mats["pink_halite"] = CtbLiving._make_pbr(lib_dir + "ground.salt", Callable(self, "_tex"), Color(0.95, 0.82, 0.80), 0.62, 0.0, Vector3(0.32, 0.32, 0.32), true)
		_pbr_mats["white_halite"] = CtbLiving._make_pbr(lib_dir + "ground.soda.crust", Callable(self, "_tex"), Color(0.96, 0.95, 0.92), 0.66, 0.0, Vector3(0.28, 0.28, 0.28), true)
		_pbr_mats["megabreccia"] = CtbLiving._make_pbr(lib_dir + "rock.megabreccia", Callable(self, "_tex"), Color(0.72, 0.68, 0.64), 0.84, 0.04, Vector3(0.22, 0.22, 0.22), true)
		_pbr_mats["sinter_bench"] = CtbLiving._make_pbr(lib_dir + "ground.sinter", Callable(self, "_tex"), Color(0.90, 0.87, 0.80), 0.78, 0.0, Vector3(0.30, 0.30, 0.30), true)

		var vap_w := StandardMaterial3D.new()
		vap_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vap_w.albedo_color = Color(0.18, 0.62, 0.64, 0.84)
		vap_w.roughness = 0.07
		vap_w.metallic = 0.08
		_pbr_mats["thermal_water"] = vap_w

	if _living == null:
		_living = CtbLiving.new()
	_living.call("ensure_materials", lib_dir, Callable(self, "_tex"))
	if _mtn_relief == null:
		_mtn_relief = SwMountainRelief.new()
	_mtn_relief.call("ensure_assets", lib_dir, Callable(self, "_tex"))


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_bc_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam

	var stats := {
		"biome": biome_id,
		"station": station_id,
		"visible_stalkers": 0,
		"buckets_dressed": 0,
		"compounds_placed": 0,
		"hero_stations_placed": 0,
		"cargo_clusters": 0,
		"caravan_rigs": 0,
		"mountain_near_boulders": 0,
		"mountain_mid_massifs": 0,
		"mountain_far_peaks": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_exported_world(biome_id, station_id, world_root, stats)
	if biome_id in ["seouterwall", "stalker-gate"] and _mtn_relief != null:
		var hero := curated_hero_override(biome_id, station_id, sampler)
		_mtn_relief.call("build_station_relief", _bc_root, biome_id, station_id, sampler, hero.get("eye", Vector3.ZERO), hero.get("target", Vector3.ZERO), stats)
		if biome_id == "seouterwall" and station_id == "babalhawa":
			for ch_mtn: Node in _bc_root.find_children("*", "MultiMeshInstance3D", true, false):
				_filter_mm_box_or_disc(ch_mtn as MultiMeshInstance3D, "box", -5.0, 18.0, 36.0, 38.0)

	if biome_id == "bowl-sedesert":
		_stage_bowl_station(station_id, sampler, stats)
	elif biome_id == "seouterwall":
		_stage_seouterwall_station(station_id, sampler, stats)
	elif biome_id == "stalker-gate":
		_stage_stalker_gate_station(station_id, sampler, stats)

	_populate_region_flora(biome_id, station_id, sampler, stats)
	stats["fauna_species"] = (_living.get("species_anchors") as Dictionary).size()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.4
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_region_env((sky_v as Object).get("env") as Environment, biome_id, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS
# ==============================================================================

static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 44.0
	var ez := cz + 44.0
	var tx := cx
	var tz := cz
	var eh := 8.8
	var th := 3.6

	if biome_id == "bowl-sedesert":
		match station_id:
			"bowl":
				ex = 114.0; ez = 358.0; eh = 8.4
				tx = 172.0; tz = 312.0; th = 2.6
			"jabal-solta":
				ex = -732.0; ez = 404.0; eh = 9.0
				tx = -674.0; tz = 356.0; th = 3.2
			"mantis":
				ex = -1208.0; ez = 758.0; eh = 9.4
				tx = -1126.0; tz = 684.0; th = 4.2
			"oasis":
				ex = 544.0; ez = 122.0; eh = 9.5
				tx = 598.0; tz = 76.0; th = 4.2
			"parabola-apron":
				ex = -654.0; ez = -322.0; eh = 9.2
				tx = -698.0; tz = -284.0; th = 3.8
			"steppe":
				ex = 516.0; ez = -722.0; eh = 8.4
				tx = 572.0; tz = -768.0; th = 3.2
			"abyss-cataract":
				# Gentle north-bench red-sandstone river terrace overlooking the overhanging promontory cataract lip & 730 m East Abyss plunge!
				ex = 3042.0; ez = 64.0; eh = 11.0
				tx = 3136.0; tz = -24.0; th = 1.5
			"erg-kaluts":
				# Looking NNW down wind-fluted 30 m Kalut yardang & asymmetric barchan dune corridor!
				ex = -1945.0; ez = 1245.0; eh = 8.2
				tx = -1870.0; tz = 1135.0; th = 4.5
	elif biome_id == "seouterwall":
		match station_id:
			"babalhawa":
				ex = -54.0; ez = 48.0; eh = 9.8
				tx = 8.0; tz = -6.0; th = 4.5
			"gatetarn":
				ex = -346.0; ez = -256.0; eh = 8.4
				tx = -346.0; tz = -468.0; th = 22.0
			"ambertarn":
				ex = 248.0; ez = -268.0; eh = 6.8
				tx = 162.0; tz = -318.0; th = 3.2
			"mirrorscarp":
				ex = 110.0; ez = 372.0; eh = 7.2
				tx = 148.0; tz = 660.0; th = 26.0
			"jadecrest":
				ex = 152.0; ez = -512.0; eh = 7.2
				tx = 190.0; tz = -645.0; th = 16.0
			"coppertarn":
				ex = 228.0; ez = -356.0; eh = 7.6
				tx = 146.0; tz = -505.0; th = 20.0
			"crest":
				ex = -278.0; ez = -842.0; eh = 7.8
				tx = -224.0; tz = -1012.0; th = 22.0
	elif biome_id == "stalker-gate":
		match station_id:
			"defiles":
				ex = -48.0; ez = -28.0; eh = 7.6
				tx = 22.0; tz = -10.0; th = 12.0
			"gatehouse":
				ex = 68.0; ez = 58.0; eh = 8.6
				tx = -24.0; tz = -18.0; th = 8.0
			"north-col":
				# Dry NW saddle overlooking Stone Bothy, Ranger Cairn, Caravan, Gate Tarn & 175 m Stalker Horst Rampart
				ex = -84.0; ez = 62.0; eh = 7.6
				tx = 64.0; tz = -22.0; th = 16.0
			"vapora":
				# Dry SW hydrothermal sinter terrace overlooking Kept Wayhouse, Steaming Sinter & Lake Vapora Caldera
				ex = -156.0; ez = 98.0; eh = 8.2
				tx = -36.0; tz = 18.0; th = 6.0

	ex = clampf(ex, bx.x + 18.0, bx.z - 18.0)
	ez = clampf(ez, bx.y + 18.0, bx.w - 18.0)
	tx = clampf(tx, bx.x + 14.0, bx.z - 14.0)
	tz = clampf(tz, bx.y + 14.0, bx.w - 14.0)
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {"eye": Vector3(ex, eg + eh, ez), "target": Vector3(tx, tg + th, tz)}


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var out: Array = []
	if biome_id == "bowl-sedesert" and station_id == "mantis":
		var my := float(sampler.call("terrain_h", -1140.1, 760.1))
		var mty := float(sampler.call("terrain_h", -1137.5, 757.5))
		out.append({
			"label": "Giant Bowl Praying Mantis Ambush Terrace",
			"eye": Vector3(-1140.1, my + 1.45, 760.1),
			"target": Vector3(-1137.5, mty + 0.78, 757.5),
		})
	elif biome_id == "seouterwall" and station_id == "babalhawa":
		var by := float(sampler.call("terrain_h", -26.0, 24.0))
		var bty := float(sampler.call("terrain_h", 0.0, 0.0))
		out.append({
			"label": "40 m Ancient Bore Ventilation Collar & Rime Stele",
			"eye": Vector3(-26.0, by + 6.5, 24.0),
			"target": Vector3(0.0, bty + 3.5, 0.0),
		})
	return out


# ==============================================================================
# 2. EXPORTED BUCKET DRESSING & STALKER PRUNING
# ==============================================================================

static func _node_tag(n: Node) -> String:
	var s := String(n.name).to_lower()
	if n.has_meta("krator"):
		var km: Variant = n.get_meta("krator")
		if km is Dictionary:
			var d := km as Dictionary
			s += " " + String(d.get("id", "")).to_lower() + " " + String(d.get("name", "")).to_lower() + " " + String(d.get("kit", "")).to_lower()
	return s


static func _filter_mm_box_or_disc(mmi: MultiMeshInstance3D, mode: String, cx: float, cz: float, hx: float, hz: float) -> void:
	if mmi == null or mmi.multimesh == null or mmi.multimesh.instance_count <= 0:
		return
	var mm := mmi.multimesh
	var kept_idx: Array[int] = []
	for i: int in range(mm.instance_count):
		var xf := mm.get_instance_transform(i)
		var dx := xf.origin.x - cx
		var dz := xf.origin.z - cz
		var inside := (absf(dx) < hx and absf(dz) < hz) if mode == "box" else (dx * dx + dz * dz < hx * hx)
		if not inside:
			kept_idx.append(i)
	if kept_idx.size() == mm.instance_count:
		return
	var nmm := MultiMesh.new()
	nmm.transform_format = MultiMesh.TRANSFORM_3D
	nmm.use_colors = mm.use_colors
	nmm.use_custom_data = mm.use_custom_data
	nmm.mesh = mm.mesh
	nmm.instance_count = kept_idx.size()
	for j: int in range(kept_idx.size()):
		var oi := kept_idx[j]
		nmm.set_instance_transform(j, mm.get_instance_transform(oi))
		if mm.use_colors:
			nmm.set_instance_color(j, mm.get_instance_color(oi))
		if mm.use_custom_data:
			nmm.set_instance_custom_data(j, mm.get_instance_custom_data(oi))
	mmi.multimesh = nmm


func _dress_exported_world(biome_id: String, station_id: String, world_root: Node3D, stats: Dictionary) -> void:
	for n: Node in world_root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		var low := _node_tag(n3)
		if biome_id == "stalker-gate" and (low.contains("st_harpoon") or low.contains("st_blade") or low.contains("harpooner")):
			n3.visible = false
			continue
		if n3 is MultiMeshInstance3D:
			if biome_id == "seouterwall" and station_id == "babalhawa":
				_filter_mm_box_or_disc(n3 as MultiMeshInstance3D, "box", -5.0, 18.0, 31.0, 35.0)
			elif biome_id == "seouterwall" and station_id == "ambertarn" and (low.contains("hstalk") or low.contains("hfan") or low.contains("hfin") or low.contains("hfoot")):
				_filter_mm_box_or_disc(n3 as MultiMeshInstance3D, "disc", 236.0, -280.0, 26.0, 26.0)
			elif biome_id == "bowl-sedesert" and station_id == "mantis":
				_filter_mm_box_or_disc(n3 as MultiMeshInstance3D, "disc", -1138.5, 758.5, 5.5, 5.5)
			continue
		if not (n3 is MeshInstance3D):
			continue
		var mi := n3 as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		if low.contains("bark3") or low.contains("palm"):
			mi.material_override = _pbr_mats["palm_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("bark.larch") or low.contains("bark.pine"):
			mi.material_override = _pbr_mats["larch_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("bark") or low.contains("saxbark") or low.contains("wood"):
			mi.material_override = _pbr_mats["acacia_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("host_solid"):
			var has_vcol := (int(mi.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_COLOR) != 0
			var ref_m := _pbr_mats["red_sandstone" if biome_id == "bowl-sedesert" else "megabreccia"] as StandardMaterial3D
			if not has_vcol:
				mi.material_override = ref_m
			else:
				var up := StandardMaterial3D.new()
				up.vertex_color_use_as_albedo = true
				up.vertex_color_is_srgb = true
				up.albedo_color = Color(0.96, 0.94, 0.92)
				up.albedo_texture = ref_m.albedo_texture
				up.roughness = ref_m.roughness
				up.normal_enabled = ref_m.normal_enabled
				up.normal_texture = ref_m.normal_texture
				up.normal_scale = 0.80
				up.roughness_texture = ref_m.roughness_texture
				up.uv1_triplanar = true
				up.uv1_world_triplanar = true
				up.uv1_scale = ref_m.uv1_scale
				up.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.material_override = up
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


# ==============================================================================
# 3. STAGING: BOWL DESERT (`bowl-sedesert`, 6 STATIONS)
# ==============================================================================

func _place_sp(root_name: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, warm_lamp: bool = false) -> Node3D:
	var n := _living.call("place_setpiece", _bc_root, sampler, root_name, wx, wz, yaw, NAN, 1.0, warm_lamp) as Node3D
	if n != null:
		stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
	return n


func _place_hs(station_key: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary) -> void:
	if _living.call("place_hero_station", _bc_root, sampler, station_key, wx, wz, yaw) != null:
		stats["hero_stations_placed"] = int(stats["hero_stations_placed"]) + 1


func _place_cg(keys: Array, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary) -> Node3D:
	var n := _living.call("place_cargo_cluster", _bc_root, sampler, keys, wx, wz, yaw) as Node3D
	if n != null:
		stats["cargo_clusters"] = int(stats["cargo_clusters"]) + 1
	return n


func _build_halite_polygon_crust(cx: float, cz: float, count: int, rad_m: float, sampler: RefCounted) -> void:
	## Terrain-conformed hexagonal halite pressure-ridge rims (`0` primitive TorusMesh tubes, `0` floating edges on slopes!).
	var rng := KRand.Stream.new(int(absf(cx * 31.0 + cz * 17.0)) + 19)
	var grp := Node3D.new()
	grp.name = "PolygonalHalitePressureRidges"
	_bc_root.add_child(grp)
	for mat_idx: int in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var has_tris := false
		var rng_m := KRand.Stream.new(int(absf(cx * 31.0 + cz * 17.0)) + 19)
		for i: int in range(count):
			var r := 6.0 + rng_m.next() * rad_m
			var a := rng_m.next() * TAU
			var pr := 2.4 + rng_m.next() * 2.8
			var rw := 0.24 + rng_m.next() * 0.16
			var yaw0 := rng_m.next() * TAU
			if (i % 2) != mat_idx:
				continue
			var px := cx + cos(a) * r
			var pz := cz + sin(a) * r
			var n_sides := 6
			for si: int in n_sides:
				var a0 := yaw0 + float(si) * TAU / float(n_sides)
				var a1 := yaw0 + float(si + 1) * TAU / float(n_sides)
				var p_out0 := Vector2(px + cos(a0) * pr, pz + sin(a0) * pr)
				var p_out1 := Vector2(px + cos(a1) * pr, pz + sin(a1) * pr)
				var p_cr0 := Vector2(px + cos(a0) * (pr - rw * 0.5), pz + sin(a0) * (pr - rw * 0.5))
				var p_cr1 := Vector2(px + cos(a1) * (pr - rw * 0.5), pz + sin(a1) * (pr - rw * 0.5))
				var p_in0 := Vector2(px + cos(a0) * (pr - rw), pz + sin(a0) * (pr - rw))
				var p_in1 := Vector2(px + cos(a1) * (pr - rw), pz + sin(a1) * (pr - rw))
				var y_o0 := maxf(float(sampler.call("terrain_h", p_out0.x, p_out0.y)), float(sampler.call("water_h", p_out0.x, p_out0.y)) - 0.04) - 0.06
				var y_o1 := maxf(float(sampler.call("terrain_h", p_out1.x, p_out1.y)), float(sampler.call("water_h", p_out1.x, p_out1.y)) - 0.04) - 0.06
				var y_c0 := maxf(float(sampler.call("terrain_h", p_cr0.x, p_cr0.y)), float(sampler.call("water_h", p_cr0.x, p_cr0.y)) - 0.04) + 0.14
				var y_c1 := maxf(float(sampler.call("terrain_h", p_cr1.x, p_cr1.y)), float(sampler.call("water_h", p_cr1.x, p_cr1.y)) - 0.04) + 0.14
				var y_i0 := maxf(float(sampler.call("terrain_h", p_in0.x, p_in0.y)), float(sampler.call("water_h", p_in0.x, p_in0.y)) - 0.04) - 0.05
				var y_i1 := maxf(float(sampler.call("terrain_h", p_in1.x, p_in1.y)), float(sampler.call("water_h", p_in1.x, p_in1.y)) - 0.04) - 0.05
				var vo0 := Vector3(p_out0.x, y_o0, p_out0.y); var vo1 := Vector3(p_out1.x, y_o1, p_out1.y)
				var vc0 := Vector3(p_cr0.x, y_c0, p_cr0.y); var vc1 := Vector3(p_cr1.x, y_c1, p_cr1.y)
				var vi0 := Vector3(p_in0.x, y_i0, p_in0.y); var vi1 := Vector3(p_in1.x, y_i1, p_in1.y)
				for q: Array in [[vo0, vo1, vc1, vc0], [vc0, vc1, vi1, vi0]]:
					var nrm := ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[3] as Vector3) - (q[0] as Vector3)).normalized()
					if nrm.y < 0.0:
						nrm = -nrm
					for idx_q: int in [0, 1, 2, 0, 2, 3]:
						var vq := q[idx_q] as Vector3
						st.set_normal(nrm)
						st.set_uv(Vector2(vq.x * 0.35, vq.z * 0.35))
						st.add_vertex(vq)
				has_tris = true
		if has_tris:
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = _pbr_mats["pink_halite" if mat_idx == 0 else "white_halite"]
			grp.add_child(mi)


func _stage_bowl_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"bowl":
			# Bowl Salt Lake (-990 m): 3D polygonal halite pressure crusts, salt plankway, pink flamingos & Train of Jabal
			var sx := 168.0
			var sz := 316.0
			_build_halite_polygon_crust(sx, sz, 26, 48.0, sampler)
			_place_sp("Catch_SaltCrustTimberPlankway", sx + 8.0, sz - 8.0, -0.62, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", sx - 14.0, sz + 12.0, 0.45, sampler, stats)
			_place_sp("Dasri_BowlBeastBreakingCorral", sx - 26.0, sz + 22.0, 0.25, sampler, stats)
			_place_cg(["salt_block", "salt_block", "salt_bale", "mezcal_rack"], sx - 6.0, sz + 4.0, 0.3, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["dasri_salt_train", "dasri_salt_train", "dasri_salt_train", "dasri_nomad_dromedary"],
				[Vector2(106.0, 368.0), Vector2(148.0, 332.0), Vector2(192.0, 296.0), Vector2(236.0, 262.0)],
				1.26, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			for fi: int in range(5):
				_living.call("spawn_wild_fauna", _bc_root, sampler, "abyss_flamingo", sx + 18.0 + float(fi) * 5.0, sz - 14.0 - float(fi % 2) * 5.0, float(fi) * 0.8, 5.5)
			stats["fauna_total"] = 5

		"jabal-solta":
			# Jabal Solta Saltworks: Bunded pink-halite pans, saqiya salt-rake wheel, Dasri zabur wakala sheds & Train of Jabal
			_build_halite_polygon_crust(-674.0, 356.0, 22, 44.0, sampler)
			_place_sp("Catch_SaltAlBanEvaporitePans", -672.0, 354.0, -0.58, sampler, stats)
			_place_hs("dasri_saqiya_salt_rake_rig", -686.0, 366.0, 0.38, sampler, stats)
			_place_sp("Catch_SaltCrustTimberPlankway", -658.0, 342.0, 0.65, sampler, stats)
			_place_sp("Dasri_BowlBeastBreakingCorral", -702.0, 382.0, 0.25, sampler, stats)
			_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_zabur_courtyard", -696.0, 344.0, 0.55, 0.95)
			_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_zabur_courtyard", -654.0, 376.0, -2.35, 0.92)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 2
			_place_cg(["salt_block", "salt_block", "salt_bale", "alkali_keg", "mezcal_rack"], -680.0, 360.0, 0.4, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["dasri_salt_train", "dasri_salt_train", "dasri_salt_train", "donkey"],
				[Vector2(-742.0, 412.0), Vector2(-698.0, 376.0), Vector2(-652.0, 340.0), Vector2(-606.0, 304.0)],
				1.24, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "abyss_flamingo", -646.0, 336.0, 0.5, 5.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "abyss_flamingo", -638.0, 330.0, -0.7, 5.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "silt_skipper", -712.0, 368.0, 0.9, 6.5)
			stats["fauna_total"] = 3

		"mantis":
			# Mantis Socotran Monsoon Oasis (-980 m, 1.58 atm): Three-Fabric Dasri/Yuni/Izani houses on dry terraces ringing the (-1150, 700) spring pond!
			# where the town itself is built beside the station (the open world: meta town_built), its houses and set pieces are the town's
			if not bool(get_meta("town_built", false)):
				_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_zabur_courtyard", -1128.0, 638.0, 0.35, 1.0)
				_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_zabur_courtyard", -1182.0, 646.0, 0.72, 0.95)
				_living.call("build_vernacular_structure", _bc_root, sampler, "yuni_buttressed_dome", -1086.0, 654.0, -0.85, 1.0)
				_living.call("build_vernacular_structure", _bc_root, sampler, "izani_windcatcher_house", -1118.0, 756.0, -2.65, 1.05)
				stats["compounds_placed"] = int(stats["compounds_placed"]) + 4
				_place_sp("Catch_DomedSabilAndBirka", -1084.0, 696.0, -1.45, sampler, stats)
				_place_sp("Catch_FourTongueWaterRationBoard", -1094.0, 676.0, -1.15, sampler, stats)
				_place_sp("Xanadu_ExpatFactorCompoundGate", -1072.0, 718.0, -1.65, sampler, stats, true)
			_place_hs("mantis_resin_steelyard_winnow_rig", -1142.0, 766.0, -2.85, sampler, stats)
			_place_cg(["frankincense", "frankincense", "date_fardel", "tea_chest", "mezcal_rack"], -1134.0, 762.0, 0.3, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["yuni_high_wagon", "dasri_nomad_dromedary", "xanadu_camel_caravan", "donkey"],
				[Vector2(-1212.0, 766.0), Vector2(-1162.0, 774.0), Vector2(-1108.0, 752.0), Vector2(-1068.0, 712.0)],
				1.20, 13.5, PackedFloat32Array(), "yuni_merchant"
			))
			# 5 Giant Bowl Praying Mantises (1.15-1.40 m, 3D glossy compound eyes!) stalking the dry dragon's-blood & market terraces!
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, -1137.5, 757.5, -2.35, 1.22)
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, -1190.0, 731.5, 0.78, 1.12)
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, -1184.0, 738.0, -0.55, 0.96)
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, -1148.0, 772.0, 1.25, 1.02)
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, -1082.0, 708.0, -1.45, 1.04)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "abyss_frilled_lizard", -1156.0, 776.0, 0.4, 4.0)
			stats["fauna_total"] = 6

		"oasis":
			# Bowl Sandstone Palm Gorge: Badgir wind-tower caravanserai, alembic still, resting camel train & Giant Bowl Mantises
			_living.call("build_vernacular_structure", _bc_root, sampler, "izani_windcatcher_house", 606.0, 70.0, -0.75, 1.0)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
			_place_sp("Catch_WindBaffleManzilCourt", 584.0, 88.0, 0.55, sampler, stats, true)
			_place_sp("Catch_DomedSabilAndBirka", 568.0, 100.0, 0.35, sampler, stats)
			_place_hs("dasri_copper_mezcal_alembic_rig", 600.0, 96.0, -0.45, sampler, stats)
			_place_cg(["date_fardel", "mezcal_rack", "frankincense", "salt_bale"], 594.0, 92.0, 0.3, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["dasri_nomad_dromedary", "dasri_salt_train", "donkey"],
				[Vector2(534.0, 132.0), Vector2(572.0, 100.0), Vector2(612.0, 66.0), Vector2(652.0, 34.0)],
				1.22, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			_living.call("spawn_giant_bowl_mantis", _bc_root, sampler, 566.0, 104.0, 0.65, 1.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "abyss_frilled_lizard", 580.0, 92.0, -0.4, 4.0)
			stats["fauna_total"] = 2

		"parabola-apron":
			# Parabola Bore Mustering Apron: Sheared 30 m Ancient highway kerbstones, Four-Tongue water-stage board & Godsgate muster
			_place_sp("Catch_ParabolaMusteringApron", -698.0, -284.0, -0.68, sampler, stats, true)
			_place_sp("Parabola_AncientHighwayWaterBoard", -712.0, -274.0, 0.45, sampler, stats)
			_place_sp("Xanadu_ExpatFactorCompoundGate", -682.0, -296.0, -0.72, sampler, stats, true)
			_place_sp("Godsgate_FourTongueRimeShrine", -720.0, -264.0, 0.55, sampler, stats)
			_place_cg(["frankincense", "salt_bale", "talent_coffer", "tea_chest"], -704.0, -278.0, -0.5, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["yuni_high_wagon", "dasri_salt_train", "two_horns_tube_pack", "xanadu_camel_caravan"],
				[Vector2(-758.0, -228.0), Vector2(-722.0, -260.0), Vector2(-686.0, -292.0), Vector2(-648.0, -326.0)],
				1.22, 13.5, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "pm_cliff_pronghorn", -672.0, -258.0, 0.7, 9.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", -702.0, -280.0, 0.4, 24.0, NAN, 24.0)
			stats["fauna_total"] = 2

		"steppe":
			# Bowl Steppe & Kopjes: Dasri black goat-hair bayt nomad camp, thorn-zariba corral, mezcal still & pronghorn herd
			_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_black_bayt_tent", 568.0, -766.0, 0.48, 1.08)
			_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_black_bayt_tent", 584.0, -778.0, -0.65, 1.0)
			_living.call("build_vernacular_structure", _bc_root, sampler, "dasri_black_bayt_tent", 554.0, -782.0, 1.15, 0.95)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 3
			_place_sp("Dasri_BowlBeastBreakingCorral", 594.0, -758.0, 0.35, sampler, stats)
			_place_sp("Catch_WindBaffleManzilCourt", 546.0, -756.0, 0.65, sampler, stats)
			_place_hs("dasri_copper_mezcal_alembic_rig", 574.0, -758.0, -0.35, sampler, stats)
			_place_cg(["mezcal_rack", "salt_bale", "date_fardel"], 570.0, -760.0, 0.4, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["dasri_nomad_dromedary", "dasri_salt_train", "donkey"],
				[Vector2(506.0, -714.0), Vector2(548.0, -748.0), Vector2(592.0, -782.0), Vector2(636.0, -816.0)],
				1.28, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _bc_root, sampler,
				["goat", "sheep", "dromedary"], 594.0, -758.0, 5.5, 0.3, NAN, "dasri_drover"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "pm_cliff_pronghorn", 538.0, -796.0, 0.8, 11.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "pm_cliff_pronghorn", 528.0, -804.0, 0.6, 11.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "wild_desert_coyote", 612.0, -736.0, -0.7, 9.5)
			stats["fauna_total"] = 3


# ==============================================================================
# 4. STAGING: SE OUTER WALL & GODSGATE (`seouterwall`, 6 STATIONS)
# ==============================================================================

func _build_godsgate_highway_approach(sampler: RefCounted) -> void:
	## Cohesive cyclopean Ancient Godsgate Highway approach (`z = +11.6..+47.6 m`, `yaw = 0.0`) leading cleanly up to
	## the south threshold of `Catch_BabAlHawaVentSanctuary` at `(0, 0)` — zero colliding BoxMesh/PrismMesh/TorusMesh pile-ups!
	var grp := Node3D.new()
	grp.name = "GodsgateAncientHighwayApproach"
	_bc_root.add_child(grp)

	# 6 coursed 6.0 m Ancient highway carriageway bays (`z = +11.6..+47.6 m`) terrain-seated bay-by-bay with battered stone skirts
	var n_bays := 6
	var bay_len := 6.0
	var road_w := 14.4
	for bi: int in n_bays:
		var zc := 14.6 + float(bi) * bay_len
		var bay_y := CtbLiving._min_corner_y(sampler, 0.0, zc, 8.2)
		# Frost-heaved sheared terminal bay at the south end (`bi == 5`) steps down into weathered cyclopean blocks
		if bi < n_bays - 1:
			CtbLiving._add_box(grp, Vector3(road_w, 1.35, bay_len - 0.16), Vector3(0.0, bay_y - 0.38, zc), _pbr_mats["ancient_concrete"])
			for sgn: float in [-1.0, 1.0]:
				# Chamfered cyclopean ashlar kerbstones & low weathered wind-parapet bollards (never colliding with the sanctuary!)
				CtbLiving._add_box(grp, Vector3(1.35, 1.68, bay_len - 0.20), Vector3(sgn * (road_w * 0.5 + 0.55), bay_y - 0.24, zc), _pbr_mats["megabreccia"])
				if bi % 2 == 0:
					CtbLiving._add_box(grp, Vector3(1.15, 0.85, 1.45), Vector3(sgn * (road_w * 0.5 + 0.55), bay_y + 0.92, zc), _pbr_mats["ancient_concrete"])
		else:
			for si: int in 3:
				var xo := (float(si) - 1.0) * 4.6
				var drop := 0.14 * float(si % 2) + 0.12
				CtbLiving._add_box(grp, Vector3(4.3, 1.25, 4.4 - float(si) * 0.45), Vector3(xo, bay_y - 0.42 - drop, zc - 0.5 + float(si) * 0.25), _pbr_mats["ancient_concrete"])

	# Dressed stone winch plinth flanking the sanctuary's east court (`(+17.2, +1.5)` — completely clear of the crescent wall!)
	var wy := CtbLiving._min_corner_y(sampler, 17.2, 1.5, 3.4)
	CtbLiving._add_box(grp, Vector3(6.2, 1.25, 5.4), Vector3(17.2, wy - 0.42, 1.5), _pbr_mats["megabreccia"])


func _stage_seouterwall_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	match station_id:
		"babalhawa":
			# Godsgate & Bab al-Hawa Vent-Shaft Sanctuary (+3,550 m):
			# Single unified architectural axis (`yaw = 0.0`): North parabolic wind-baffle sanctuary at `(0, 0)` + warm +16 C
			# steam rising directly from its central masonry vent-shaft collar + Ancient Godsgate Highway approach from the south
			# (`z = +11.6..+47.6`) + sheltered Lee Manzil courtyard to the west (`(-22.5, +21.0)`) + east winch & Four-Tongue stele!
			_build_godsgate_highway_approach(sampler)
			var sanct := _place_sp("Catch_BabAlHawaVentSanctuary", 0.0, 0.0, 0.0, sampler, stats, true)
			var sy_vent := sanct.position.y if sanct != null else float(sampler.call("terrain_h", 0.0, 2.2))
			_living.call("build_steam_or_flame_plume", _bc_root, 0.0, sy_vent + 1.65, 2.4, "steam", 8.2, 2.4)
			_living.call("build_steam_or_flame_plume", _bc_root, 0.9, sy_vent + 1.55, 3.2, "steam", 6.0, 1.8)
			_place_hs("catch_bab_al_hawa_shaft_winch", 17.2, 1.5, -1.57, sampler, stats)
			_place_sp("Godsgate_FourTongueRimeShrine", 12.6, 15.6, -0.28, sampler, stats)
			_place_sp("Catch_WindBaffleManzilCourt", -22.5, 21.0, 0.0, sampler, stats, true)
			_place_cg(["tea_chest", "salt_bale", "memory_alloy", "talent_coffer"], -4.6, 16.2, 0.0, sampler, stats)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["two_horns_sinter_convoy", "yuni_high_wagon", "xanadu_heavy_vault", "two_horns_tube_pack"],
				[Vector2(2.4, 46.0), Vector2(2.8, 25.0), Vector2(16.5, 11.5), Vector2(24.5, -14.0)],
				1.14, 13.5, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "dv_crookwash_tur", 34.0, 18.0, -0.8, 7.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "suevite_lynx", -38.0, -24.0, 0.6, 8.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", 12.0, -8.0, 0.4, 26.0, NAN, 26.0)
			stats["fauna_total"] = 3

		"gatetarn":
			var gx := -342.0
			var gz := -284.0
			_place_sp("SEWall_GateBellFoghornCache", gx + 6.0, gz - 8.0, -0.45, sampler, stats)
			_place_sp("Godsgate_FourTongueRimeShrine", gx - 10.0, gz + 6.0, 0.35, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack"],
				[Vector2(gx - 34.0, gz + 26.0), Vector2(gx, gz), Vector2(gx + 34.0, gz - 28.0)],
				1.15, 12.0, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "crater_caribou", gx + 20.0, gz - 16.0, 0.5, 8.0)
			stats["fauna_total"] = 1

		"ambertarn":
			var ax := 228.0
			var az := -236.0
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", ax + 4.0, az - 6.0, -0.55, sampler, stats)
			_place_sp("Twins_ThreeBreathsWindbreakBothy", ax + 16.0, az + 8.0, -2.25, sampler, stats)
			var ay := float(sampler.call("terrain_h", 242.0, -312.0))
			_living.call("build_steam_or_flame_plume", _bc_root, 242.0, ay + 0.8, -312.0, "steam", 6.8, 2.1)
			_living.call("build_steam_or_flame_plume", _bc_root, 196.0, ay + 0.6, -302.0, "steam", 5.4, 1.8)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _bc_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack"], ax - 6.0, az - 10.0, 6.5, -0.8, NAN, "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "dv_crookwash_tur", ax - 18.0, az - 24.0, -0.6, 7.0)
			stats["fauna_total"] = 1

		"mirrorscarp":
			var mx := 132.0
			var mz := 424.0
			_place_sp("SEWall_MirrorSlumpAndSeismoVault", mx + 6.0, mz + 8.0, 0.25, sampler, stats)
			_place_sp("Frontier_RangersLastCairnAndSillStones", mx - 10.0, mz - 6.0, 0.45, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy"],
				[Vector2(mx - 36.0, mz - 12.0), Vector2(mx, mz + 12.0), Vector2(mx + 38.0, mz + 28.0)],
				1.12, 12.0, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "suevite_lynx", mx + 20.0, mz + 24.0, 0.7, 8.0)
			stats["fauna_total"] = 1

		"jadecrest":
			# Oasis 4: +4,380 m Jade-Karst Polje & +9 degC Resurgence Cave Halt on Dry Karst Shore Terrace `(180, -555)`
			var jx := 180.0
			var jz := -555.0
			var j_top := 1.25
			var sp1 := _place_sp("Frontier_RangersLastCairnAndSillStones", jx - 10.0, jz - 12.0, -0.35, sampler, stats)
			if sp1 != null:
				sp1.position.y = j_top
			var sp2 := _place_sp("Godsgate_FourTongueRimeShrine", jx + 12.0, jz - 16.0, -0.55, sampler, stats)
			if sp2 != null:
				sp2.position.y = j_top
			var cg_j := _place_cg(["tea_chest", "salt_bale", "talent_coffer"], jx + 2.0, jz - 10.0, 0.4, sampler, stats)
			if cg_j != null:
				cg_j.position.y = j_top
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _bc_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy"], jx - 4.0, jz - 4.0, 6.2, -0.4, j_top, "two_horns_guide"
			))
			var j_tur := _living.call("spawn_wild_fauna", _bc_root, sampler, "dv_crookwash_tur", jx + 18.0, jz - 8.0, -0.6, 0.0) as Node3D
			if j_tur != null:
				j_tur.position.y = j_top
			stats["fauna_total"] = 1

		"coppertarn":
			var cpx := 204.0
			var cpz := -396.0
			_place_sp("SEWall_CopperVeinFrozenStalker", cpx - 6.0, cpz - 12.0, -0.58, sampler, stats)
			_place_sp("Frontier_RangersLastCairnAndSillStones", cpx + 10.0, cpz - 4.0, -0.85, sampler, stats)
			_place_cg(["memory_alloy", "energy_cell", "talent_coffer"], cpx + 2.0, cpz - 8.0, 0.3, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _bc_root, sampler,
				["two_horns_tube_pack", "xanadu_heavy_vault"], cpx + 6.0, cpz - 16.0, 6.8, -0.7, NAN, "yuni_merchant"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "crater_caribou", cpx - 16.0, cpz - 26.0, -0.4, 8.0)
			stats["fauna_total"] = 1

		"crest":
			_place_sp("Godsgate_FourTongueRimeShrine", cx + 4.0, cz - 8.0, -0.35, sampler, stats)
			_place_sp("Frontier_RangersLastCairnAndSillStones", cx - 10.0, cz + 6.0, 0.45, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy"],
				[Vector2(cx - 34.0, cz + 28.0), Vector2(cx, cz), Vector2(cx + 34.0, cz - 28.0)],
				1.10, 11.5, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", cx, cz - 24.0, 0.4, 24.0, NAN, 24.0)
			stats["fauna_total"] = 1


# ==============================================================================
# 5. STAGING: STALKER-GATE PASS CORRIDOR (`stalker-gate`, 4 STATIONS — ZERO STALKERS!)
# ==============================================================================

func _stage_stalker_gate_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"defiles":
			# 85 m Strike-Slip Defile Floor & Kept Wayhouse on the Dry North Riverbank (`z = -18..-28`, strictly out of the stream & zero Stalkers!)
			_place_sp("StalkerGate_KeptWayhouseAndTank", 14.0, -24.0, -0.25, sampler, stats, true)
			_place_hs("stalker_pneumatic_gategun_turret", -4.0, -20.0, -0.25, sampler, stats)
			_place_sp("SEWall_GateBellFoghornCache", 28.0, -24.0, -0.45, sampler, stats)
			_place_sp("Godsgate_FourTongueRimeShrine", -16.0, -22.0, 0.25, sampler, stats)
			_place_cg(["tea_chest", "alkali_keg", "talent_coffer", "salt_bale"], 6.0, -20.0, -0.2, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["yuni_high_wagon", "xanadu_heavy_vault", "two_horns_sinter_convoy", "two_horns_tube_pack"],
				[Vector2(-38.0, -18.0), Vector2(-10.0, -16.0), Vector2(20.0, -15.0), Vector2(52.0, -18.0)],
				1.18, 13.5, PackedFloat32Array(), "yuni_merchant"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "crater_caribou", 28.0, 22.0, -0.6, 7.5)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "suevite_lynx", -28.0, -26.0, 0.7, 6.5)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", 12.0, -10.0, 0.4, 24.0, NAN, 24.0)
			stats["fauna_total"] = 3

		"gatehouse":
			# Four-Way Tectonic Pass Junction on Dry SE Bank Overlooking the (-28, -22) Spring Tarn!
			_place_sp("StalkerGate_KeptWayhouseAndTank", 38.0, 30.0, -2.35, sampler, stats, true)
			_place_hs("stalker_pneumatic_gategun_turret", 24.0, 20.0, -2.35, sampler, stats)
			_place_sp("SEWall_GateBellFoghornCache", 48.0, 18.0, -2.55, sampler, stats)
			_place_sp("Godsgate_FourTongueRimeShrine", 22.0, 36.0, -1.95, sampler, stats)
			_place_cg(["tea_chest", "alkali_keg", "talent_coffer", "salt_bale"], 32.0, 26.0, -2.2, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["yuni_high_wagon", "xanadu_heavy_vault", "two_horns_sinter_convoy", "two_horns_tube_pack"],
				[Vector2(-8.0, 58.0), Vector2(22.0, 38.0), Vector2(48.0, 14.0), Vector2(74.0, -12.0)],
				1.18, 13.5, PackedFloat32Array(), "yuni_merchant"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "crater_caribou", 16.0, 44.0, -1.8, 7.5)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "suevite_lynx", 54.0, 6.0, -2.4, 7.5)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", 12.0, -10.0, 0.4, 24.0, NAN, 24.0)
			stats["fauna_total"] = 3

		"north-col":
			# High North Col Unmanned Day-March Stone Bothy & Ranger Sill Cairn on Dry NW Saddle Overlooking Gate Tarn!
			_place_sp("Frontier_RangersLastCairnAndSillStones", -46.0, 36.0, 1.15, sampler, stats)
			_place_sp("Twins_ThreeBreathsWindbreakBothy", -58.0, 46.0, 0.95, sampler, stats)
			_place_sp("Godsgate_FourTongueRimeShrine", -40.0, 48.0, 1.35, sampler, stats)
			_place_cg(["tea_chest", "salt_bale", "alkali_keg"], -52.0, 42.0, 1.0, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["two_horns_tube_pack", "xanadu_camel_caravan", "two_horns_sinter_convoy"],
				[Vector2(-78.0, 68.0), Vector2(-52.0, 44.0), Vector2(-28.0, 32.0), Vector2(-2.0, 42.0)],
				1.16, 13.0, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "dv_crookwash_tur", -34.0, 26.0, 1.2, 6.5)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "condor", 24.0, -12.0, 0.5, 24.0, NAN, 24.0)
			stats["fauna_total"] = 2

		"vapora":
			# Lake Vapora Steaming Sinter Shore & Caravan Watering Halt on Dry SW Hydrothermal Apron (`r ~ 130-155 m`)!
			var vy := maxf(-INF if bool(_mtn_relief.get("near_only")) else 1910.45, CtbLiving._min_corner_y(sampler, -108.0, 66.0, 9.0))      # (1910.45: its own page's lake)
			var sinter := Node3D.new()
			sinter.name = "VaporaSinterTerrace"
			sinter.position = Vector3(-108.0, vy, 66.0)
			sinter.rotation.y = 0.98
			CtbLiving._add_box(sinter, Vector3(24.0, 0.65, 18.0), Vector3(0.0, 0.12, 0.0), _pbr_mats["sinter_bench"])
			CtbLiving._add_box(sinter, Vector3(20.0, 0.18, 14.0), Vector3(0.0, 0.38, 0.0), _pbr_mats["thermal_water"])
			_bc_root.add_child(sinter)
			_living.call("build_steam_or_flame_plume", _bc_root, -108.0, vy + 0.8, 66.0, "steam", 6.6, 2.2)
			_living.call("build_steam_or_flame_plume", _bc_root, -98.0, vy + 0.6, 58.0, "steam", 5.2, 1.8)
			_place_sp("StalkerGate_KeptWayhouseAndTank", -128.0, 82.0, 0.95, sampler, stats, true)
			_place_sp("Catch_DomedSabilAndBirka", -118.0, 74.0, 1.05, sampler, stats)
			_place_cg(["tea_chest", "salt_bale", "frankincense"], -122.0, 78.0, 0.9, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _bc_root, sampler,
				["yuni_high_wagon", "xanadu_camel_caravan", "donkey"],
				[Vector2(-152.0, 106.0), Vector2(-124.0, 86.0), Vector2(-94.0, 96.0), Vector2(-64.0, 114.0)],
				1.18, 13.0, PackedFloat32Array(), "yuni_merchant"
			))
			_living.call("spawn_wild_fauna", _bc_root, sampler, "vapora_wader", -102.0, 62.0, 0.9, 4.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "vapora_wader", -96.0, 68.0, 1.2, 4.0)
			_living.call("spawn_wild_fauna", _bc_root, sampler, "crater_caribou", -136.0, 64.0, 0.8, 7.5)
			stats["fauna_total"] = 3


# ==============================================================================
# 6. 5-STAGE (`seedling`..`veteran`) FLORA ACROSS BOWL, OUTER WALL & STALKER-GATE
# ==============================================================================

func _populate_region_flora(biome_id: String, station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rng := KRand.Stream.new(0x42435200 + (biome_id + ":" + station_id).hash())
	var stages := CtbFlora.STAGES
	var placements := {}

	var focus := Vector2(cx, cz)
	var woody_pool: Array = ["bowl_frankincense_thorn", "catch_saxaul_shrub"]
	var under_pool: Array = ["bowl_steppe_bunchgrass", "bowl_pan_glasswort"]
	var max_rad := 145.0
	var tree_goal := 85
	var under_goal := 150

	if biome_id == "bowl-sedesert":
		match station_id:
			"bowl":
				focus = Vector2(168.0, 316.0)
				woody_pool = ["bowl_wadi_palm", "catch_saxaul_shrub", "catch_tamarisk_nebkha"]
				under_pool = ["bowl_pan_glasswort", "catch_soda_halophytes"]
				tree_goal = 75; under_goal = 165
			"jabal-solta":
				focus = Vector2(-674.0, 356.0)
				woody_pool = ["catch_saxaul_shrub", "catch_tamarisk_nebkha", "bowl_frankincense_thorn"]
				under_pool = ["bowl_pan_glasswort", "catch_soda_halophytes"]
				tree_goal = 64; under_goal = 160
			"mantis":
				focus = Vector2(-1140.0, 678.0)
				woody_pool = ["bowl_dragons_blood", "bowl_dragons_blood", "bowl_bottle_tree", "bowl_wadi_palm", "bowl_frankincense_thorn"]
				under_pool = ["catch_oasis_reeds", "bowl_steppe_bunchgrass"]
				tree_goal = 135; under_goal = 185
			"oasis":
				focus = Vector2(590.0, 82.0)
				woody_pool = ["bowl_wadi_palm", "bowl_wadi_palm", "bowl_dragons_blood", "bowl_bottle_tree"]
				under_pool = ["catch_oasis_reeds", "bowl_steppe_bunchgrass"]
				tree_goal = 115; under_goal = 165
			"parabola-apron":
				focus = Vector2(-700.0, -280.0)
				woody_pool = ["bowl_frankincense_thorn", "bowl_dragons_blood", "bowl_bottle_tree"]
				under_pool = ["bowl_steppe_bunchgrass", "wall_alpine_goldroot"]
				tree_goal = 90; under_goal = 150
			"steppe":
				focus = Vector2(572.0, -768.0)
				woody_pool = ["bowl_frankincense_thorn", "bowl_bottle_tree", "catch_saxaul_shrub"]
				under_pool = ["bowl_steppe_bunchgrass", "bowl_steppe_bunchgrass"]
				tree_goal = 80; under_goal = 175
			"abyss-cataract":
				focus = Vector2(3105.0, 185.0)
				woody_pool = ["bowl_frankincense_thorn", "bowl_dragons_blood", "bowl_bottle_tree", "bowl_wadi_palm"]
				under_pool = ["bowl_steppe_bunchgrass", "catch_oasis_reeds"]
				tree_goal = 56; under_goal = 120
			"erg-kaluts":
				focus = Vector2(-1895.0, 1185.0)
				woody_pool = ["catch_tamarisk_nebkha", "catch_saxaul_shrub"]
				under_pool = ["bowl_pan_glasswort", "catch_soda_halophytes"]
				tree_goal = 34; under_goal = 90
	elif biome_id == "seouterwall":
		woody_pool = ["wall_pass_furlarch", "twins_agate_krummholz"]
		under_pool = ["wall_alpine_goldroot", "twins_bobbysock_turf"]
		tree_goal = 68; under_goal = 145
		match station_id:
			"babalhawa":
				focus = Vector2(0.0, 0.0)
			"gatetarn":
				focus = Vector2(-342.0, -284.0)
			"ambertarn":
				focus = Vector2(228.0, -236.0)
				woody_pool = ["twins_pocket_hearth", "wall_pass_furlarch"]
			"mirrorscarp":
				focus = Vector2(132.0, 424.0)
				tree_goal = 48
			"jadecrest":
				# Treeless +4,380 m ET alpine karst polje: 0 trees, rich 5-stage alpine cushions on dry karst terrace!
				focus = Vector2(180.0, -555.0)
				woody_pool = []
				tree_goal = 0; under_goal = 95; max_rad = 64.0
			"coppertarn":
				focus = Vector2(204.0, -396.0)
				tree_goal = 54
	elif biome_id == "stalker-gate":
		focus = Vector2(0.0, 0.0)
		woody_pool = ["wall_pass_furlarch", "twins_agate_krummholz"]
		under_pool = ["wall_alpine_goldroot", "twins_bobbysock_turf"]
		tree_goal = 82; under_goal = 155
		match station_id:
			"gatehouse":
				focus = Vector2(36.0, 28.0)
			"north-col":
				focus = Vector2(-52.0, 42.0)
				tree_goal = 48
			"vapora":
				focus = Vector2(-118.0, 78.0)
				woody_pool = ["wall_pass_furlarch", "twins_agate_krummholz", "twins_pocket_hearth"]

	var hero_f := curated_hero_override(biome_id, station_id, sampler)
	var hcam_2d := Vector2((hero_f["eye"] as Vector3).x, (hero_f["eye"] as Vector3).z) if hero_f.has("eye") else focus
	var htgt_2d := Vector2((hero_f["target"] as Vector3).x, (hero_f["target"] as Vector3).z) if hero_f.has("target") else focus
	var hseg := htgt_2d - hcam_2d
	var hsl2 := maxf(hseg.length_squared(), 1.0)

	var tries := 0
	while int(stats["trees_placed"]) < tree_goal and tries < tree_goal * 8:
		tries += 1
		var rad := 14.0 + pow(rng.next(), 0.74) * max_rad
		var ang := rng.next() * TAU
		var px := clampf(focus.x + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
		var pz := clampf(focus.y + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
		var hu := clampf((Vector2(px, pz) - hcam_2d).dot(hseg) / hsl2, 0.0, 1.0)
		if Vector2(px, pz).distance_to(hcam_2d + hseg * hu) < 13.5 and hu < 0.65:
			continue
		var sp := String(woody_pool[int(rng.next() * float(woody_pool.size())) % woody_pool.size()])
		var st_idx := int(stats["trees_placed"]) % 5 if int(stats["trees_placed"]) < 25 else int(rng.next() * 5.0) % 5
		_queue_region_plant(placements, sp, String(stages[st_idx]), px, pz, sampler, rng, stats, true)

	var utries := 0
	while int(stats["understory_placed"]) < under_goal and utries < under_goal * 6:
		utries += 1
		var rad2 := 8.0 + pow(rng.next(), 0.78) * (max_rad * 0.95)
		var ang2 := rng.next() * TAU
		var ux := clampf(focus.x + cos(ang2) * rad2, bx.x + 10.0, bx.z - 10.0)
		var uz := clampf(focus.y + sin(ang2) * rad2, bx.y + 10.0, bx.w - 10.0)
		var usp := String(under_pool[int(rng.next() * float(under_pool.size())) % under_pool.size()])
		var ust_i := int(stats["understory_placed"]) % 5 if int(stats["understory_placed"]) < 25 else int(rng.next() * 5.0) % 5
		var ust := String(stages[ust_i])
		_queue_region_plant(placements, usp, ust, ux, uz, sampler, rng, stats, false)

	var flora_grp := Node3D.new()
	flora_grp.name = "BowlAndMountain5StageFlora"
	_bc_root.add_child(flora_grp)
	for key_v: Variant in placements.keys():
		var key := String(key_v)
		var xfs: Array = placements[key]
		if xfs.is_empty() or not _flora_protos.has(key):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _flora_protos[key] as Mesh
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_" + key).validate_node_name()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		flora_grp.add_child(mmi)


func _queue_region_plant(
	placements: Dictionary,
	species: String,
	stage: String,
	px: float,
	pz: float,
	sampler: RefCounted,
	rng: RefCounted,
	stats: Dictionary,
	is_woody: bool
) -> void:
	if _active_biome == "seouterwall" and _active_station == "babalhawa" and px > -35.0 and px < 26.0 and pz > -15.0 and pz < 53.0:
		return
	if _active_biome == "bowl-sedesert" and _active_station == "mantis" and Vector2(px + 1138.5, pz - 758.5).length() < 6.0:
		return
	var th := float(sampler.call("terrain_h", px, pz))
	var wh := float(sampler.call("water_h", px, pz))
	if _active_biome == "seouterwall" and _active_station == "jadecrest" and Vector2(px - 180.0, pz + 555.0).length() < 64.5:
		th = maxf(th, 1.25)
	if not is_finite(th) or th < wh - 0.08:
		return
	var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
	if sl > (22.0 if (_active_biome == "bowl-sedesert" and _active_station == "abyss-cataract") else 31.0):
		return
	var key := species + ":" + stage
	if not _flora_protos.has(key):
		return
	if not placements.has(key):
		placements[key] = []
	var sc := 0.86 + float(rng.call("next")) * 0.28
	(placements[key] as Array).append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, th - 0.05, pz)))
	var st_dict := stats["stages"] as Dictionary
	st_dict[stage] = int(st_dict.get(stage, 0)) + 1
	if is_woody:
		stats["trees_placed"] = int(stats["trees_placed"]) + 1
	else:
		stats["understory_placed"] = int(stats["understory_placed"]) + 1


# ==============================================================================
# 7. SKY-COUPLED DENSE-AIR BOWL & HIGH-PASS ATMOSPHERE (ZERO NIGHT GLOW)
# ==============================================================================

func _sync_region_env(env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var haze_col := Color(0.86, 0.76, 0.62)
	var dens := 0.00058
	if biome_id == "bowl-sedesert" and station_id in ["bowl", "jabal-solta", "mantis"]:
		# Dense 1.58 atm Rayleigh + ochre salt-dust scatter at -990 m (strictly zero emission!)
		haze_col = Color(0.88, 0.78, 0.66)
		dens = 0.00066
	elif biome_id in ["seouterwall", "stalker-gate"]:
		haze_col = Color(0.76, 0.81, 0.88)
		dens = 0.00044
	env.glow_bloom = 0.0
	env.glow_intensity = 0.18
	env.glow_hdr_threshold = 1.50
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.64, 0.04, night_k)
	env.fog_sun_scatter = lerpf(0.05, 0.0, night_k)
	env.fog_density = lerpf(dens * 0.76, dens * 0.34, night_k)
	env.fog_aerial_perspective = lerpf(0.12, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.10, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(0.0009, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
