extends Node3D
## TWINS / TWO HORNS (*DALĪL AL-QARANAYN*) GUIDE-PATH MICROSTATIONS PASS (`godot/catch_twins_bowl/tw_station_look.gd`).
## Upgrades all 12 walkable Twins microstations into dedicated guide-path stops, subterranean lava-tube halls,
## geothermal temperature oases, treacherous decoy traps, and Mount Erebus fumarolic ice-chimney summit setpieces:
##
##   Route A — The Dark-Tube Road (*Darb al-Anfāq*):
##     1. `route-a-choke-portal`  (Vale Portal & 3.50 x 3.20 m bronze tell-tale Choke-Gauge into Tube A2)
##     2. `route-a-first-breath`  (First Skylight Break ladder + Three-Breaths obsidian scree sprint & windbreak bothy)
##     3. `route-a-tally-hall`    (Subterranean Hall of the Tally-Marks inside Tube A1, drip cistern, noon sun-shaft & bivouac)
##     4. `route-a-north-arch`    (18 m hexagonal columnar titanium-basalt North Arch & Stair fan switchbacks)
##
##   Route B — The Steaming-Stone Dash (*Darb al-Manāwir*):
##     5. `route-b-sinter-gate`   (Stop 1: Sinter-Gate toll arch, weighbridge, heated corrals & 4 m dwarf agate-pines)
##     6. `route-b-mud-kettle`    (Stop 2: 78 °C kaolinite mud-pots, driven-post scald duckboards, bathhouse & 2 m pocket-hearths)
##     7. `route-b-brazier`       (Stop 3: Mid-col Horn-Spout geysers, felt yurts under black pocket-hearth parasols & Split-Horn Shrine)
##     8. `route-b-brimstone-tarn`(Stop 4: 38 °C milky-turquoise colloidal-sulfur tarn, stilted drawing stage & sulfur stacks)
##     9. `route-b-catch-lookout` (Stop 5: 8 cascading 70 °C travertine eye-wash/soaking basins & Catch overlook cairn)
##
##   Treacherous Decoy Guide Traps & Summit Rime Twin:
##    10. `trap-red-cistern`      (Trap L1: Decoy tube portcullis court over a 1,150 °C degassing lava pond & abandoned strongboxes)
##    11. `trap-shroud-vale`      (Trap F1: -34 °C blue-ice katabatic sink, rimed betrayed wagon wrecks & 0.7 m Guide's Needle chimney)
##    12. `erebus-rime-twin`      (+5,420 m SE Twin glacier, 6-12 m hollow Erebus fumarolic ice chimneys & blue subglacial steam caves)

const CtbFlora := preload("res://catch_twins_bowl/ctb_flora.gd")
const CtbLiving := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _flora_mats := {}
var _pbr_mats := {}
var _living: RefCounted = null
var _tw_root: Node3D = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_station := ""
var last_stats := {}


func _ready() -> void:
	_tw_root = Node3D.new()
	_tw_root.name = "TwinsTwoHornsGuidePathsPass"
	add_child(_tw_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	_active_station = ""
	if _living != null:
		_living.call("clear_all")
	if _tw_root != null:
		for ch: Node in _tw_root.get_children():
			_tw_root.remove_child(ch)
			ch.free()
		_tw_root.visible = false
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
	if _tw_root == null or not _tw_root.visible:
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
			_sync_twins_env((sky_v as Object).get("env") as Environment, sky_v as Object, _active_station, night_k)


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
		_pbr_mats["tibasalt"] = CtbLiving._make_pbr(lib_dir + "rock.basalt.titanium", Callable(self, "_tex"), Color(0.56, 0.58, 0.63), 0.78, 0.08, Vector3(0.18, 0.18, 0.18), true)
		_pbr_mats["obsidian"] = CtbLiving._make_pbr(lib_dir + "stone.obsidian", Callable(self, "_tex"), Color(0.20, 0.21, 0.25), 0.18, 0.12, Vector3(0.35, 0.35, 0.35), true)
		_pbr_mats["sinter"] = CtbLiving._make_pbr(lib_dir + "ground.sinter", Callable(self, "_tex"), Color(0.92, 0.89, 0.82), 0.76, 0.0, Vector3(0.26, 0.26, 0.26), true)
		_pbr_mats["sulfur_crust"] = CtbLiving._make_pbr(lib_dir + "ground.sulfur.crust", Callable(self, "_tex"), Color(0.95, 0.88, 0.28), 0.68, 0.0, Vector3(0.42, 0.42, 0.42), true)
		_pbr_mats["glacier_ice"] = CtbLiving._make_pbr(lib_dir + "ice.glacier", Callable(self, "_tex"), Color(0.76, 0.90, 0.98), 0.22, 0.04, Vector3(0.24, 0.24, 0.24), true)
		_pbr_mats["rime_snow"] = CtbLiving._make_pbr(lib_dir + "ground.travertine.white", Callable(self, "_tex"), Color(0.92, 0.96, 1.0), 0.62, 0.0, Vector3(0.35, 0.35, 0.35), true)
		_pbr_mats["lava_crust"] = CtbLiving._make_pbr(lib_dir + "ground.lava.crust", Callable(self, "_tex"), Color(0.28, 0.24, 0.23), 0.82, 0.04, Vector3(0.22, 0.22, 0.22), true)

		var molten := CtbLiving._make_pbr(lib_dir + "ground.lava.veins", Callable(self, "_tex"), Color(1.0, 0.48, 0.12), 0.45, 0.02, Vector3(0.18, 0.18, 0.18), true)
		molten.emission_enabled = true
		molten.emission = Color(1.0, 0.30, 0.04)
		molten.emission_texture = molten.albedo_texture
		molten.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		molten.emission_energy_multiplier = 3.4
		_pbr_mats["molten_lava"] = molten

		var turq_w := StandardMaterial3D.new()
		turq_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		turq_w.albedo_color = Color(0.22, 0.78, 0.76, 0.88)
		turq_w.roughness = 0.08
		turq_w.metallic = 0.06
		_pbr_mats["brimstone_water"] = turq_w

		var cave_ice := StandardMaterial3D.new()
		cave_ice.albedo_color = Color(0.16, 0.56, 0.88)
		cave_ice.roughness = 0.16
		cave_ice.subsurf_scatter_enabled = true
		cave_ice.subsurf_scatter_strength = 0.65
		_pbr_mats["blue_cave_ice"] = cave_ice

	if _living == null:
		_living = CtbLiving.new()
	_living.call("ensure_materials", lib_dir, Callable(self, "_tex"))


func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_tw_root.visible = true
	_active_sampler = sampler
	_active_cam = cam
	_active_station = station_id

	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"compounds_placed": 0,
		"hero_stations_placed": 0,
		"cargo_clusters": 0,
		"caravan_rigs": 0,
		"erebus_chimneys": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_twins_world(station_id, world_root, stats)
	_stage_twins_stop(station_id, sampler, stats)
	_populate_twins_flora(station_id, sampler, stats)
	stats["fauna_species"] = (_living.get("species_anchors") as Dictionary).size()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 14.8
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_twins_env((sky_v as Object).get("env") as Environment, sky_v as Object, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS FOR ALL 12 TWINS MICROSTATIONS
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	# Exact interior / amphitheatre overrides for subterranean lava tubes & collapse pits!
	if station_id == "route-a-tally-hall":
		return {
			"eye": Vector3(-1854.0, 4286.6, 1038.0),
			"target": Vector3(-1892.0, 4283.6, 1080.0),
		}
	if station_id == "route-a-choke-portal":
		return {
			"eye": Vector3(1532.0, 4342.4, -790.5),
			"target": Vector3(1562.0, 4338.4, -783.2),
		}
	if station_id == "trap-red-cistern":
		return {
			"eye": Vector3(-52.0, 4904.5, -46.0),
			"target": Vector3(4.0, 4888.5, 4.0),
		}

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 44.0
	var ez := cz + 44.0
	var tx := cx
	var tz := cz
	var eh := 8.8
	var th := 3.6

	match station_id:
		"route-a-first-breath":
			ex = -1512.0; ez = 738.0; eh = 9.0
			tx = -1564.0; tz = 782.0; th = 1.5
		"route-a-north-arch":
			ex = 434.0; ez = -10.0; eh = 9.2
			tx = 488.0; tz = 20.0; th = 5.4
		"route-b-sinter-gate":
			ex = -218.0; ez = 18.0; eh = 9.2
			tx = -166.0; tz = -22.0; th = 3.8
		"route-b-mud-kettle":
			ex = 176.0; ez = 252.0; eh = 8.6
			tx = 226.0; tz = 214.0; th = 2.8
		"route-b-brazier":
			ex = 6.0; ez = 14.0; eh = 9.4
			tx = 58.0; tz = -34.0; th = 3.8
		"route-b-brimstone-tarn":
			ex = -258.0; ez = -136.0; eh = 8.6
			tx = -210.0; tz = -174.0; th = 2.4
		"route-b-catch-lookout":
			ex = -38.0; ez = 30.0; eh = 9.5
			tx = 24.0; tz = -22.0; th = 2.8
		"trap-shroud-vale":
			ex = -792.0; ez = -1812.0; eh = 9.2
			tx = -716.0; tz = -1874.0; th = 3.2
		"erebus-rime-twin":
			ex = 122.0; ez = -86.0; eh = 10.2
			tx = 196.0; tz = -154.0; th = 5.2

	ex = clampf(ex, bx.x + 18.0, bx.z - 18.0)
	ez = clampf(ez, bx.y + 18.0, bx.w - 18.0)
	tx = clampf(tx, bx.x + 14.0, bx.z - 14.0)
	tz = clampf(tz, bx.y + 14.0, bx.w - 14.0)
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {"eye": Vector3(ex, eg + eh, ez), "target": Vector3(tx, tg + th, tz)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var out: Array = []
	match station_id:
		"route-b-catch-lookout":
			var cy := float(sampler.call("terrain_h", 292.0, -176.0))
			var cty := float(sampler.call("terrain_h", 326.0, -202.0))
			out.append({
				"label": "Sulfur-Capped Lip Cairn & Catch Basin Vista",
				"eye": Vector3(292.0, cy + 6.5, -176.0),
				"target": Vector3(326.0, cty + 2.5, -202.0),
			})
		"trap-shroud-vale":
			var ny := float(sampler.call("terrain_h", -576.0, -1932.0))
			var nty := float(sampler.call("terrain_h", -532.0, -1956.0))
			out.append({
				"label": "Guide's Needle 0.7 m Escape Chimney",
				"eye": Vector3(-576.0, ny + 6.8, -1932.0),
				"target": Vector3(-532.0, nty + 4.5, -1956.0),
			})
		"route-b-brazier":
			var gy := float(sampler.call("terrain_h", -48.0, 12.0))
			var gty := float(sampler.call("terrain_h", -14.0, -23.0))
			out.append({
				"label": "Horn-Spout Geyser & Sinter Terraces",
				"eye": Vector3(-48.0, gy + 6.4, 12.0),
				"target": Vector3(-14.0, gty + 2.8, -23.0),
			})
	return out


# ==============================================================================
# 2. EXPORTED `KCAVERN` / SINTER / SERAC PBR MATERIAL DRESSING
# ==============================================================================

static func _node_tag(n: Node) -> String:
	var s := String(n.name).to_lower()
	if n.has_meta("krator"):
		var km: Variant = n.get_meta("krator")
		if km is Dictionary:
			var d := km as Dictionary
			s += " " + String(d.get("id", "")).to_lower() + " " + String(d.get("name", "")).to_lower() + " " + String(d.get("kit", "")).to_lower()
	return s


func _dress_twins_world(station_id: String, world_root: Node3D, stats: Dictionary) -> void:
	# On +5,394 m freezing glaciated `erebus-rime-twin` & `-34 C` `trap-shroud-vale`, hide exported green paper-triangle moss/cushion/shrub Items!
	if station_id in ["erebus-rime-twin", "trap-shroud-vale"]:
		var items_n := world_root.get_node_or_null("Items")
		if items_n != null:
			for ch_i: Node in items_n.get_children():
				if ch_i is MultiMeshInstance3D:
					var tag_i := _node_tag(ch_i)
					if not (tag_i.contains("rock") or tag_i.contains("boulder") or tag_i.contains("stone") or tag_i.contains("ice") or tag_i.contains("serac")):
						(ch_i as MultiMeshInstance3D).visible = false
	for n: Node in world_root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var low := _node_tag(mi)
		if low.contains("serac"):
			mi.material_override = _pbr_mats["glacier_ice"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("host_solid"):
			var has_vcol := (int(mi.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_COLOR) != 0
			var ref_key := "sinter" if station_id.begins_with("route-b") else "tibasalt"
			var ref_m := _pbr_mats[ref_key] as StandardMaterial3D
			if not has_vcol:
				mi.material_override = ref_m
			else:
				var up := StandardMaterial3D.new()
				up.vertex_color_use_as_albedo = true
				up.vertex_color_is_srgb = true
				up.albedo_color = Color(0.95, 0.95, 0.95)
				var grain_m := _pbr_mats["sinter"] as StandardMaterial3D
				up.albedo_texture = grain_m.albedo_texture
				up.roughness = ref_m.roughness
				up.metallic = ref_m.metallic
				up.normal_enabled = ref_m.normal_enabled
				up.normal_texture = ref_m.normal_texture
				up.normal_scale = 0.82
				up.roughness_texture = ref_m.roughness_texture
				up.uv1_triplanar = true
				up.uv1_world_triplanar = true
				up.uv1_scale = ref_m.uv1_scale
				up.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.material_override = up
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


# ==============================================================================
# 3. BESPOKE STOP & TRAP SETPIECES, CARAVANS, CARGO & ENDEMIC FAUNA
# ==============================================================================

func _place_sp(root_name: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, exact_y: float = NAN, warm_lamp: bool = false) -> Node3D:
	var n := _living.call("place_setpiece", _tw_root, sampler, root_name, wx, wz, yaw, exact_y, 1.0, warm_lamp) as Node3D
	if n != null:
		stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
	return n


func _place_hs(station_key: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, exact_y: float = NAN) -> void:
	if _living.call("place_hero_station", _tw_root, sampler, station_key, wx, wz, yaw, exact_y) != null:
		stats["hero_stations_placed"] = int(stats["hero_stations_placed"]) + 1


func _place_cg(keys: Array, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, exact_y: float = NAN) -> void:
	if _living.call("place_cargo_cluster", _tw_root, sampler, keys, wx, wz, yaw, exact_y) != null:
		stats["cargo_clusters"] = int(stats["cargo_clusters"]) + 1


func _build_erebus_ice_chimney(wx: float, wz: float, h_m: float, r_base: float, sampler: RefCounted) -> void:
	var gy := CtbLiving._min_corner_y(sampler, wx, wz, r_base * 1.15) - 0.55
	var grp := Node3D.new()
	grp.name = "ErebusFumarolicIceChimney"
	grp.position = Vector3(wx, gy, wz)
	# Continuous 3D fluted rime-crusted Mount Erebus fumarolic ice tower (`ArrayMesh`, zero abrupt cylinder seam!)
	var B_ice := RfGeo._new_buf()
	var B_bore := RfGeo._new_buf()
	var n_rings := 8
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var cols: Array[Color] = []
	var seed_f := fposmod(wx * 0.17 + wz * 0.23, TAU)
	for ri: int in n_rings:
		var u := float(ri) / float(n_rings - 1)
		var flare := 1.32 * exp(-u * 3.2) + lerpf(0.88, 0.36, pow(u, 0.85))
		var drift_x := sin(u * 3.4 + seed_f) * 0.16 * r_base * u
		var drift_z := cos(u * 2.9 + seed_f) * 0.14 * r_base * u
		pts.append(Vector3(drift_x, u * h_m, drift_z))
		rads.append(r_base * flare)
		cols.append(Color(0.70, 0.82, 0.94).lerp(Color(0.95, 0.97, 1.0), smoothstep(0.25, 0.85, u)))
	RfGeo._add_tube(B_ice, pts, rads, cols, 16, 1.4, 0.55, 1.0, 0.45, seed_f, 9, 0.14, false)
	var top_p: Vector3 = pts[n_rings - 1]
	var top_r := float(rads[n_rings - 1])
	RfGeo._add_tube(B_bore, [top_p - Vector3(0.0, 1.6, 0.0), top_p + Vector3(0.0, 0.04, 0.0)],
		[top_r * 0.38, top_r * 0.68], [Color(0.02, 0.02, 0.03), Color(0.08, 0.10, 0.14)], 12, 1.0, 0.5, 1.0, 1.0, 0.0, 0, 0.0, false)
	var ice_mi := MeshInstance3D.new()
	ice_mi.mesh = RfGeo._commit_mesh(B_ice, true)
	var ice_mat := (_pbr_mats["rime_snow"] as StandardMaterial3D).duplicate() as StandardMaterial3D
	ice_mat.vertex_color_use_as_albedo = true
	ice_mat.vertex_color_is_srgb = true
	ice_mi.material_override = ice_mat
	grp.add_child(ice_mi)
	var throat := MeshInstance3D.new()
	throat.mesh = RfGeo._commit_mesh(B_bore, false)
	var void_m := StandardMaterial3D.new()
	void_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	void_m.albedo_color = Color(0.015, 0.018, 0.024)
	throat.material_override = void_m
	grp.add_child(throat)
	_tw_root.add_child(grp)
	_living.call("build_steam_or_flame_plume", _tw_root, wx + top_p.x, gy + h_m + 0.15, wz + top_p.z, "steam", 6.2, r_base * 0.68)


func _wreck_box(grp: Node3D, size: Vector3, pos: Vector3, rot: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	grp.add_child(mi)


func _wreck_wheel(grp: Node3D, pos: Vector3, rot: Vector3, r: float, wood: Material, rime: Material) -> void:
	var w := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = 0.12
	cm.radial_segments = 14
	w.mesh = cm
	w.position = pos
	w.rotation = rot
	w.material_override = wood
	grp.add_child(w)
	var rim := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - 0.07
	tm.outer_radius = r + 0.02
	tm.rings = 18
	tm.ring_segments = 6
	rim.mesh = tm
	rim.position = pos
	rim.rotation = rot
	rim.material_override = rime
	grp.add_child(rim)


# A high-sided caravan wagon frozen where the guide left it: bed tilted into the drift, a wheel off, the shafts snapped,
# rime feathers on every upwind edge and a snow wedge banked against it (Trap F1, biomes/twins/PLAN.md section 2.4)
func _build_rimed_wagon_wreck(wx: float, wz: float, yaw: float, v: float, sampler: RefCounted) -> void:
	var lm: Dictionary = _living.get("_mats")
	var wood: Material = lm.get("weathered_wood", _pbr_mats["tibasalt"])
	var rime: Material = _pbr_mats["rime_snow"]
	var gy := float(sampler.call("terrain_h", wx, wz))
	var grp := Node3D.new()
	grp.name = "RimedWagonWreck"
	grp.position = Vector3(wx, gy, wz)
	grp.rotation.y = yaw
	var tilt := lerpf(0.10, 0.26, v)
	# the bed, sunk at one corner into the drift
	_wreck_box(grp, Vector3(3.8, 0.16, 1.7), Vector3(0.0, 0.55, 0.0), Vector3(0.05, 0.0, tilt), wood)
	for sz: float in [-0.82, 0.82]:
		_wreck_box(grp, Vector3(3.8, 0.62, 0.08), Vector3(0.0, 0.92, sz), Vector3(0.05, 0.0, tilt), wood)
		_wreck_box(grp, Vector3(3.86, 0.06, 0.16), Vector3(0.0, 1.25 + 0.0, sz), Vector3(0.05, 0.0, tilt), rime)
	_wreck_box(grp, Vector3(0.08, 0.62, 1.7), Vector3(-1.88, 0.62, 0.0), Vector3(0.0, 0.0, tilt), wood)
	# three wheels on, one lying in the snow
	_wreck_wheel(grp, Vector3(1.25, 0.66, 0.95), Vector3(PI * 0.5, 0.0, 0.0), 0.62, wood, rime)
	_wreck_wheel(grp, Vector3(1.25, 0.66, -0.95), Vector3(PI * 0.5, 0.0, 0.0), 0.62, wood, rime)
	_wreck_wheel(grp, Vector3(-1.30, 0.30, 0.98), Vector3(PI * 0.5, 0.0, 0.0), 0.62, wood, rime)
	_wreck_wheel(grp, Vector3(-0.6, 0.08, -2.1), Vector3(0.0, 0.0, 0.08), 0.62, wood, rime)
	# snapped shafts and a load of chests spilled and frozen
	_wreck_box(grp, Vector3(2.6, 0.09, 0.09), Vector3(3.1, 0.38, 0.42), Vector3(0.0, 0.18, -0.12), wood)
	_wreck_box(grp, Vector3(1.4, 0.09, 0.09), Vector3(2.6, 0.12, -0.55), Vector3(0.0, -0.35, 0.05), wood)
	for k: int in 3:
		_wreck_box(grp, Vector3(0.7, 0.45, 0.5), Vector3(-0.4 + float(k) * 0.75, 0.95 + float(k % 2) * 0.12, 0.1), Vector3(0.0, 0.3 * float(k), tilt), wood)
	# the drift banked on the upwind side and a rime crust over the load
	var drift := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 1.0
	sm.radial_segments = 18
	sm.rings = 8
	drift.mesh = sm
	drift.scale = Vector3(2.6, 0.9, 1.3)
	drift.position = Vector3(-0.4, 0.0, -1.35)
	drift.material_override = rime
	grp.add_child(drift)
	_wreck_box(grp, Vector3(2.2, 0.05, 1.4), Vector3(-0.1, 1.24, 0.0), Vector3(0.05, 0.0, tilt), rime)
	_tw_root.add_child(grp)


func _build_subglacial_steam_cave(wx: float, wz: float, yaw_rad: float, sampler: RefCounted) -> void:
	## Sculpted 3D glacier-embedded Erebus steam-cave grotto (`0` primitive TorusMesh rings or SphereMesh balls!):
	## Wind-drifted firn snowback mound arching over a spoon-scalloped deep-blue glacial ice portal and dark basalt vent recess.
	var gy := CtbLiving._min_corner_y(sampler, wx, wz, 5.2) - 0.75
	var grp := Node3D.new()
	grp.name = "BlueSubglacialSteamCave"
	grp.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, gy, wz))

	var st_hood := SurfaceTool.new()
	st_hood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_arch := 18
	var n_depth := 9
	var seed_c := fposmod(wx * 0.13 + wz * 0.19, TAU)
	var grid_v: Array = []
	var grid_c: Array = []
	for di: int in range(n_depth + 1):
		var v := float(di) / float(n_depth) # 0 = front arch portal (+Z), 1 = buried rear glacier tail (-Z)
		var z_d := lerpf(2.4, -7.8, v)
		var tail_taper := sin(clampf(0.18 + (1.0 - v) * 0.82, 0.05, 1.0) * PI * 0.5)
		var row_v: Array[Vector3] = []
		var row_c: Array[Color] = []
		for ai: int in range(n_arch + 1):
			var u := float(ai) / float(n_arch)
			var ang := u * PI # 0 = right foot, PI/2 = crown, PI = left foot
			var ca := cos(ang)
			var sa := sin(ang)
			var rib := 0.24 * sin(ang * 7.0 + v * 4.2 + seed_c) + 0.14 * cos(ang * 13.0 - v * 3.1)
			var rx_out := (4.8 + 1.6 * v + rib) * (0.55 + 0.45 * tail_taper)
			var ry_out := (4.1 - 1.5 * v + rib * 0.65) * tail_taper
			var px := ca * rx_out
			var py := maxf(-0.35, sa * ry_out - 0.15)
			row_v.append(Vector3(px, py, z_d))
			var snow_k := clampf(smoothstep(0.18, 0.65, v) * 0.55 + smoothstep(0.35, 0.85, sa) * 0.60, 0.0, 1.0)
			row_c.append(Color(0.24, 0.56, 0.82).lerp(Color(0.92, 0.95, 0.99), snow_k))
		grid_v.append(row_v)
		grid_c.append(row_c)

	# Inner scalloped blue-ice vault lining (`v = 0..1` stepping back into dark steam throat)
	var in_v: Array = []
	var in_c: Array = []
	for di2: int in range(n_depth + 1):
		var v2 := float(di2) / float(n_depth)
		var z_in := lerpf(2.35, -5.2, v2)
		var throat_k := 1.0 - 0.68 * v2
		var row_iv: Array[Vector3] = []
		var row_ic: Array[Color] = []
		for ai2: int in range(n_arch + 1):
			var ang2 := (float(ai2) / float(n_arch)) * PI
			var scallop := 0.12 * sin(ang2 * 11.0 + v2 * 6.0 + seed_c)
			var rx_in := (2.65 + scallop) * throat_k
			var ry_in := (2.55 + scallop * 0.8) * throat_k
			row_iv.append(Vector3(cos(ang2) * rx_in, maxf(-0.35, sin(ang2) * ry_in - 0.10), z_in))
			var depth_dark := lerpf(1.0, 0.06, smoothstep(0.10, 0.92, v2))
			row_ic.append(Color(0.16 * depth_dark, 0.48 * depth_dark, 0.78 * depth_dark))
		in_v.append(row_iv)
		in_c.append(row_ic)

	for di3: int in n_depth:
		for ai3: int in n_arch:
			var a0: Vector3 = grid_v[di3][ai3]; var a1: Vector3 = grid_v[di3][ai3 + 1]
			var b0: Vector3 = grid_v[di3 + 1][ai3]; var b1: Vector3 = grid_v[di3 + 1][ai3 + 1]
			var n_ext := (b0 - a0).cross(a1 - a0).normalized()
			for tri_o: Array in [[a0, b0, a1, grid_c[di3][ai3], grid_c[di3 + 1][ai3], grid_c[di3][ai3 + 1]], [a1, b0, b1, grid_c[di3][ai3 + 1], grid_c[di3 + 1][ai3], grid_c[di3 + 1][ai3 + 1]]]:
				for kv: int in 3:
					st_hood.set_normal(n_ext); st_hood.set_color(tri_o[3 + kv] as Color); st_hood.add_vertex(tri_o[kv] as Vector3)
			var ia0: Vector3 = in_v[di3][ai3]; var ia1: Vector3 = in_v[di3][ai3 + 1]
			var ib0: Vector3 = in_v[di3 + 1][ai3]; var ib1: Vector3 = in_v[di3 + 1][ai3 + 1]
			var n_in := (ia1 - ia0).cross(ib0 - ia0).normalized()
			for tri_i: Array in [[ia0, ia1, ib0, in_c[di3][ai3], in_c[di3][ai3 + 1], in_c[di3 + 1][ai3]], [ia1, ib1, ib0, in_c[di3][ai3 + 1], in_c[di3 + 1][ai3 + 1], in_c[di3 + 1][ai3]]]:
				for kv2: int in 3:
					st_hood.set_normal(n_in); st_hood.set_color(tri_i[3 + kv2] as Color); st_hood.add_vertex(tri_i[kv2] as Vector3)

	# Weld front portal cornice lip connecting outer firn hood (`grid_v[0]`) to inner blue-ice vault (`in_v[0]`)
	for ai4: int in n_arch:
		var o0: Vector3 = grid_v[0][ai4]; var o1: Vector3 = grid_v[0][ai4 + 1]
		var i0: Vector3 = in_v[0][ai4]; var i1: Vector3 = in_v[0][ai4 + 1]
		var co0: Color = grid_c[0][ai4]; var co1: Color = grid_c[0][ai4 + 1]
		var ci0: Color = in_c[0][ai4]; var ci1: Color = in_c[0][ai4 + 1]
		var n_lip := (o1 - o0).cross(i0 - o0).normalized()
		for tri_l: Array in [[o0, o1, i0, co0, co1, ci0], [o1, i1, i0, co1, ci1, ci0]]:
			for kv3: int in 3:
				st_hood.set_normal(n_lip); st_hood.set_color(tri_l[3 + kv3] as Color); st_hood.add_vertex(tri_l[kv3] as Vector3)

	var hood_mi := MeshInstance3D.new()
	hood_mi.mesh = st_hood.commit()
	var hood_mat := (_pbr_mats["glacier_ice"] as StandardMaterial3D).duplicate() as StandardMaterial3D
	hood_mat.vertex_color_use_as_albedo = true
	hood_mat.vertex_color_is_srgb = true
	hood_mat.albedo_color = Color.WHITE
	hood_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	hood_mi.material_override = hood_mat
	grp.add_child(hood_mi)

	# Recessed dark fumarolic basalt backplate deep inside the cave throat (`z = -4.9 m`)
	var B_throat := RfGeo._new_buf()
	RfGeo._add_ellipsoid(B_throat, Vector3(0.0, 0.75, -4.6), Vector3(1.15, 1.05, 0.55), Color(0.03, 0.03, 0.04), Color(0.01, 0.01, 0.02), 10, 5)
	var bore_mi := MeshInstance3D.new()
	bore_mi.mesh = RfGeo._commit_mesh(B_throat, false)
	var dark_m := StandardMaterial3D.new()
	dark_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark_m.albedo_color = Color(0.015, 0.018, 0.022)
	bore_mi.material_override = dark_m
	grp.add_child(bore_mi)

	_tw_root.add_child(grp)
	var fwd_w := Vector2(sin(yaw_rad), cos(yaw_rad))
	_living.call("build_steam_or_flame_plume", _tw_root, wx + fwd_w.x * 1.4, gy + 1.35, wz + fwd_w.y * 1.4, "steam", 5.2, 1.4)


func _stage_twins_stop(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"route-a-choke-portal":
			# Route A Stop 1: Open sunlit Vale collapse trench approaching the 3.50 x 3.20 m bronze Choke-Gauge & dark Tube A2 portal!
			_place_sp("Twins_ChokeGaugeAndValePortal", 1558.0, -784.2, 1.78, sampler, stats, 4336.6, true)
			_place_sp("Twins_RockfallTimberGallery", 1516.0, -794.0, -1.36, sampler, stats, 4336.7)
			_place_sp("Twins_CliffCutPassingBay", 1544.0, -791.5, -1.36, sampler, stats, 4336.7)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 1547.0, -777.5, -0.7, sampler, stats, 4336.8)
			_place_cg(["tea_chest", "prayer_chest", "talent_coffer", "alkali_keg"], 1552.0, -789.2, -1.36, sampler, stats, 4336.8)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_tube_pack", "xanadu_silk_tea_train", "two_horns_tube_pack"],
				[Vector2(1516.0, -794.0), Vector2(1540.0, -788.5), Vector2(1560.0, -783.8), Vector2(1588.0, -777.5)],
				1.05, 10.5, PackedFloat32Array([4336.8, 4336.8, 4336.7, 4337.6]), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", 1544.0, -772.0, -0.8, 6.0)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", 1552.0, -786.0, 0.5, 12.0, 4345.0, 3.0)
			stats["fauna_total"] = 2

		"route-a-first-breath":
			# Route A Stop 2: First Skylight Break (`SKYL` at [-1565.2, 782.6], y = 4276.8) + Three-Breaths obsidian scree sprint!
			_place_sp("Twins_SkylightBreakdownLadder", -1565.2, 782.6, 0.72, sampler, stats, 4276.8, true)
			_place_sp("Twins_ThreeBreathsWindbreakBothy", -1530.0, 750.0, -0.85, sampler, stats)
			_place_sp("Twins_CliffCutPassingBay", -1546.0, 766.0, 0.75, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", -1556.0, 775.5, 0.65, sampler, stats)
			_place_cg(["tea_chest", "salt_bale", "talent_coffer"], -1524.0, 746.0, -0.8, sampler, stats)
			_living.call("build_steam_or_flame_plume", _tw_root, -1565.0, 4278.0, 782.6, "steam", 8.5, 2.2)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy", "two_horns_tube_pack"],
				[Vector2(-1502.0, 726.0), Vector2(-1524.0, 744.0), Vector2(-1544.0, 762.0), Vector2(-1558.0, 774.0)],
				1.38, 10.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", -1562.0, 780.0, 0.3, 12.0, NAN, 9.0)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "viscacha", -1526.0, 764.0, -0.5, 4.5)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", -1542.0, 732.0, 0.9, 6.5)
			stats["fauna_total"] = 3

		"route-a-tally-hall":
			# Route A Stop 3: SUBTERRANEAN Hall of the Tally-Marks inside `Tube A1` (`y = 4281..4288 m` beneath roof `4297.3 m`)!
			_place_sp("Twins_HallOfTallyMarksVault", -1893.0, 1082.0, 0.82, sampler, stats, 4281.0, true)
			_place_sp("Twins_HallOfTallyMarksCistern", -1879.0, 1068.0, -0.75, sampler, stats, 4282.2)
			_place_sp("Twins_RockfallTimberGallery", -1862.0, 1050.0, 0.82, sampler, stats, 4284.8, true)
			_place_cg(["prayer_chest", "tea_chest", "talent_coffer", "alkali_keg"], -1887.0, 1076.0, 0.8, sampler, stats, 4281.6)
			# Noon roof-crack sun-shaft & drip feeding the cool basalt cistern!
			_living.call("build_steam_or_flame_plume", _tw_root, -1895.0, 4296.8, 1084.0, "cave_sun_shaft", 15.5, 2.3)
			# Warm guide torchlight chain illuminating the KCAVERN lavacicles, golden/teal cave-lichens & 1,000 years of tally strokes
			for tp: Vector3 in [
				Vector3(-1856.0, 4288.2, 1042.0),
				Vector3(-1874.0, 4286.2, 1061.0),
				Vector3(-1892.0, 4285.4, 1081.0),
				Vector3(-1910.0, 4288.5, 1096.0),
			]:
				var tl := OmniLight3D.new()
				tl.light_color = Color(1.0, 0.72, 0.36)
				tl.light_energy = 1.65
				tl.omni_range = 18.0
				tl.shadow_enabled = false
				tl.position = tp
				_tw_root.add_child(tl)
			# (placeholder stick-figure mannequins removed per owner review)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy", "two_horns_tube_pack"],
				[Vector2(-1846.0, 1030.0), Vector2(-1868.0, 1054.0), Vector2(-1888.0, 1076.0), Vector2(-1912.0, 1096.0)],
				0.72, 9.5, PackedFloat32Array([4286.0, 4284.2, 4281.6, 4286.8]), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", -1882.0, 1068.0, 0.4, 6.5, 4291.2, 0.5)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", -1896.0, 1084.0, -1.1, 5.5, 4291.8, 0.5)
			stats["fauna_total"] = 2

		"route-a-north-arch":
			# Route A Stop 4: 18 m hexagonal columnar titanium-basalt North Arch (`[496, 18]`) & Stair switchbacks
			_place_sp("Twins_NorthBasaltArchMouth", 486.0, 20.0, 0.42, sampler, stats, NAN, true)
			_place_sp("Twins_RockfallTimberGallery", 465.0, 10.5, 0.42, sampler, stats)
			_place_sp("Twins_CliffCutPassingBay", 446.0, 2.0, 0.42, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 432.0, -4.5, -0.85, sampler, stats)
			_place_cg(["tea_chest", "prayer_chest", "salt_bale"], 456.0, 6.5, 0.42, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_tube_pack", "xanadu_silk_tea_train", "two_horns_sinter_convoy", "donkey"],
				[Vector2(506.0, 28.0), Vector2(482.0, 18.0), Vector2(456.0, 6.0), Vector2(428.0, -8.0)],
				1.18, 11.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", 472.0, 38.0, -0.6, 6.5)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "condor", 458.0, 12.0, 0.4, 22.0, NAN, 24.0)
			stats["fauna_total"] = 2

		"route-b-sinter-gate":
			# Route B Stop 1: Sinter-Gate Toll Compound, 4% gate weighbridge, heated corrals & 4 m dwarf agate-pines
			_place_sp("Twins_SinterGateTollCompound", -168.0, -22.0, -0.68, sampler, stats, NAN, true)
			_place_hs("twins_sinter_weighbridge_rig", -154.0, -14.0, -0.68, sampler, stats)
			_place_sp("Xanadu_ExpatFactorCompoundGate", -186.0, -34.0, -0.68, sampler, stats, NAN, true)
			_place_sp("Catch_FourTongueWaterRationBoard", -153.0, -31.0, 0.25, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", -146.0, -6.0, -0.45, sampler, stats)
			_place_cg(["tea_chest", "prayer_chest", "talent_coffer", "alkali_keg"], -162.0, -16.0, -0.6, sampler, stats)
			for sp_pt: Vector2 in [Vector2(-176.0, -28.0), Vector2(-152.0, -24.0), Vector2(-138.0, -10.0)]:
				var sy := float(sampler.call("terrain_h", sp_pt.x, sp_pt.y))
				_living.call("build_steam_or_flame_plume", _tw_root, sp_pt.x, sy + 0.8, sp_pt.y, "steam", 5.4, 1.4)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["yuni_high_wagon", "two_horns_sinter_convoy", "xanadu_heavy_vault"],
				[Vector2(-228.0, 26.0), Vector2(-192.0, -2.0), Vector2(-158.0, -24.0), Vector2(-122.0, -48.0)],
				1.15, 14.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", -142.0, -38.0, 0.7, 6.5)
			_living.call("spawn_cinder_viper", _tw_root, sampler, -158.0, -8.0, 0.5)
			stats["fauna_total"] = 2

		"route-b-mud-kettle":
			# Route B Stop 2: 78 °C kaolinite mud-pots, driven-post scald duckboards, slab laundry bathhouse & sunk careless wagon!
			_place_sp("Twins_MudKettleLaundryHollow", 224.0, 214.0, -0.58, sampler, stats, NAN, true)
			_place_sp("Twins_MudKettleAndLookoutBasins", 238.0, 224.0, 0.42, sampler, stats)
			_place_sp("Catch_SaltCrustTimberPlankway", 208.0, 222.0, -0.62, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 198.0, 232.0, 0.35, sampler, stats)
			# Half-sunk wagon frame warning beside boiling mudpot!
			var wy_sunk := float(sampler.call("terrain_h", 246.0, 204.0)) - 0.68
			_place_sp("Catch_YardangStormShelterAndWreck", 246.0, 204.0, 0.92, sampler, stats, wy_sunk)
			_place_cg(["alkali_keg", "tea_chest", "salt_bale"], 218.0, 220.0, -0.5, sampler, stats)
			for mp: Vector2 in [Vector2(236.0, 222.0), Vector2(244.0, 208.0), Vector2(216.0, 204.0), Vector2(228.0, 232.0)]:
				var my := float(sampler.call("terrain_h", mp.x, mp.y))
				_living.call("build_steam_or_flame_plume", _tw_root, mp.x, my + 0.6, mp.y, "steam", 6.2, 1.6)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack", "yuni_high_wagon"],
				[Vector2(168.0, 258.0), Vector2(202.0, 232.0), Vector2(234.0, 206.0), Vector2(268.0, 180.0)],
				1.12, 13.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_cinder_viper", _tw_root, sampler, 212.0, 226.0, -0.4)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "viscacha", 192.0, 218.0, 0.6, 5.0)
			stats["fauna_total"] = 2

		"route-b-brazier":
			# Route B Stop 3: Mid-col Horn-Spout geysers, felt yurts under 2.5 m black pocket-hearth parasols & Split-Horn Shrine!
			_place_sp("Twins_BrazierSplitHornSanctuary", 66.0, -37.0, -0.72, sampler, stats, NAN, true)
			_place_sp("Frontier_RangersLastCairnAndSillStones", 82.0, -48.0, -0.72, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 54.0, -28.0, 0.35, sampler, stats)
			# 3 alpine felt yurts pitched under live black pocket-hearth thermal radiator parasols!
			for yp: Vector2 in [Vector2(38.0, -20.0), Vector2(26.0, -38.0), Vector2(52.0, -52.0)]:
				_living.call("build_vernacular_structure", _tw_root, sampler, "twins_felt_yurt", yp.x, yp.y, 0.45, 1.0)
				stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
			_place_cg(["prayer_chest", "tea_chest", "sulfur_stack", "talent_coffer"], 60.0, -32.0, -0.6, sampler, stats)
			# Horn-Spout geyser & sinter apron steam plumes
			for gp: Vector2 in [Vector2(-14.0, -23.0), Vector2(12.0, -12.0), Vector2(46.0, -14.0), Vector2(72.0, -26.0)]:
				var gy := float(sampler.call("terrain_h", gp.x, gp.y))
				_living.call("build_steam_or_flame_plume", _tw_root, gp.x, gy + 0.9, gp.y, "steam", 7.8 if gp.x < 0.0 else 5.2, 1.8)
			# (placeholder stick-figure mannequins removed per owner review)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_sinter_convoy", "yuni_high_wagon", "xanadu_heavy_vault", "two_horns_tube_pack"],
				[Vector2(-4.0, 22.0), Vector2(28.0, -6.0), Vector2(62.0, -30.0), Vector2(98.0, -58.0)],
				1.14, 13.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", 18.0, -54.0, 0.6, 7.0)
			_living.call("spawn_cinder_viper", _tw_root, sampler, 48.0, -24.0, -0.8)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", 34.0, -26.0, 0.3, 18.0, NAN, 16.0)
			stats["fauna_total"] = 3

		"route-b-brimstone-tarn":
			# Route B Stop 4: 38 °C milky-turquoise colloidal-sulfur tarn, irregular banked sulfur rim, stilted drawing stage & sulfur stacks
			var tx0 := -212.0
			var tz0 := -174.0
			var n_tarn := 36
			var rim_pts: Array[Vector3] = []
			var water_pts: Array[Vector3] = []
			var min_rim_y := INF
			for ti: int in n_tarn:
				var ang := TAU * float(ti) / float(n_tarn)
				var rr := 13.5 + 2.4 * sin(ang * 2.0 + 0.4) + 1.5 * cos(ang * 3.0 - 0.7) + 0.9 * sin(ang * 5.0 + 1.1)
				var rx := cos(ang) * rr
				var rz := sin(ang) * rr
				var hy_rim := float(sampler.call("terrain_h", tx0 + rx, tz0 + rz))
				min_rim_y = minf(min_rim_y, hy_rim)
				rim_pts.append(Vector3(rx, hy_rim, rz))
				water_pts.append(Vector3(cos(ang) * rr * 0.80, 0.0, sin(ang) * rr * 0.80))
			var tarn_y := min_rim_y + 0.08
			var tarn := Node3D.new()
			tarn.name = "BrimstoneColloidalTarn"
			tarn.position = Vector3(tx0, tarn_y, tz0)
			# Sculpted irregular sulfur-crust bank rim skirting down into the slope (zero straight cutoff or floating edge)
			var st_rim := SurfaceTool.new()
			st_rim.begin(Mesh.PRIMITIVE_TRIANGLES)
			var lip_pts: Array[Vector3] = []
			var bank_pts: Array[Vector3] = []
			var skirt_pts: Array[Vector3] = []
			for ti2: int in n_tarn:
				var wp: Vector3 = water_pts[ti2]
				var rp: Vector3 = rim_pts[ti2]
				var ang2 := TAU * float(ti2) / float(n_tarn)
				var rr2 := 13.5 + 2.4 * sin(ang2 * 2.0 + 0.4) + 1.5 * cos(ang2 * 3.0 - 0.7) + 0.9 * sin(ang2 * 5.0 + 1.1)
				var sx := cos(ang2) * (rr2 + 2.8)
				var sz := sin(ang2) * (rr2 + 2.8)
				var hy_out := float(sampler.call("terrain_h", tx0 + sx, tz0 + sz))
				lip_pts.append(Vector3(wp.x, -0.04, wp.z))
				bank_pts.append(Vector3(rp.x, maxf(0.16, rp.y - tarn_y + 0.14), rp.z))
				skirt_pts.append(Vector3(sx, hy_out - tarn_y - 2.2, sz))
			for ti3: int in n_tarn:
				var nxt := (ti3 + 1) % n_tarn
				# Inner slope from water edge up to crust lip
				var l0: Vector3 = lip_pts[ti3]; var l1: Vector3 = lip_pts[nxt]
				var b0: Vector3 = bank_pts[ti3]; var b1: Vector3 = bank_pts[nxt]
				var o0: Vector3 = skirt_pts[ti3]; var o1: Vector3 = skirt_pts[nxt]
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 0.0)); st_rim.add_vertex(l0)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 0.0)); st_rim.add_vertex(l1)
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b0)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 0.0)); st_rim.add_vertex(l1)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b1)
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b0)
				# Outer skirt dipping -2.2 m into hillside
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b0)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b1)
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 2.0)); st_rim.add_vertex(o0)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 1.0)); st_rim.add_vertex(b1)
				st_rim.set_uv(Vector2(float(ti3 + 1) / float(n_tarn) * 8.0, 2.0)); st_rim.add_vertex(o1)
				st_rim.set_uv(Vector2(float(ti3) / float(n_tarn) * 8.0, 2.0)); st_rim.add_vertex(o0)
			st_rim.generate_normals()
			var rim_mi := MeshInstance3D.new()
			rim_mi.name = "BrimstoneBankRim"
			rim_mi.mesh = st_rim.commit()
			var s_mat := (_pbr_mats["sulfur_crust"] as StandardMaterial3D).duplicate() as StandardMaterial3D
			s_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			rim_mi.material_override = s_mat
			tarn.add_child(rim_mi)
			# Irregular milky-turquoise colloidal-sulfur water fan seated flush inside the crust basin
			var st_w := SurfaceTool.new()
			st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
			var ctr_w := Vector3(0.0, 0.08, 0.0)
			for ti4: int in n_tarn:
				var nxt4 := (ti4 + 1) % n_tarn
				var w0: Vector3 = water_pts[ti4] + Vector3(0.0, 0.08, 0.0)
				var w1: Vector3 = water_pts[nxt4] + Vector3(0.0, 0.08, 0.0)
				st_w.set_uv(Vector2(0.5, 0.5)); st_w.add_vertex(ctr_w)
				st_w.set_uv(Vector2(0.5 + w1.x * 0.03, 0.5 + w1.z * 0.03)); st_w.add_vertex(w1)
				st_w.set_uv(Vector2(0.5 + w0.x * 0.03, 0.5 + w0.z * 0.03)); st_w.add_vertex(w0)
			st_w.generate_normals()
			var w_mi := MeshInstance3D.new()
			w_mi.name = "BrimstoneWaterSheet"
			w_mi.mesh = st_w.commit()
			var bw_mat := (_pbr_mats["brimstone_water"] as StandardMaterial3D).duplicate() as StandardMaterial3D
			bw_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			w_mi.material_override = bw_mat
			tarn.add_child(w_mi)
			_tw_root.add_child(tarn)
			_place_sp("Twins_BrimstoneTarnSulfurStage", -196.0, -166.0, -0.65, sampler, stats)
			_place_sp("Twins_ThreeBreathsWindbreakBothy", -182.0, -182.0, -1.15, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", -228.0, -162.0, 0.45, sampler, stats)
			_place_cg(["sulfur_stack", "sulfur_stack", "sulfur_stack", "alkali_keg"], -192.0, -172.0, -0.5, sampler, stats)
			_living.call("build_steam_or_flame_plume", _tw_root, tx0, tarn_y + 0.8, tz0, "sulfur_fume", 5.8, 2.2)
			_living.call("build_steam_or_flame_plume", _tw_root, tx0 + 8.0, tarn_y + 0.8, tz0 - 5.0, "steam", 4.8, 1.5)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack", "donkey"],
				[Vector2(-264.0, -128.0), Vector2(-232.0, -152.0), Vector2(-196.0, -178.0), Vector2(-162.0, -204.0)],
				1.12, 12.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", -230.0, -192.0, 0.5, 6.5)
			_living.call("spawn_cinder_viper", _tw_root, sampler, -188.0, -164.0, 0.7)
			stats["fauna_total"] = 2

		"route-b-catch-lookout":
			# Route B Stop 5: 8 cascading 70 °C travertine soaking/eye-wash basins + sulfur-capped Catch overlook lip cairn!
			_place_sp("Twins_CatchLookoutSpringTerraces", 18.0, -18.0, -0.62, sampler, stats, NAN, true)
			_place_sp("Twins_MudKettleAndLookoutBasins", 40.0, -34.0, -0.62, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", -2.0, -6.0, 0.35, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", 8.0, -24.0, -0.45, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 326.0, -202.0, -0.65, sampler, stats)
			_place_cg(["tea_chest", "prayer_chest", "alkali_keg", "salt_bale"], 12.0, -12.0, -0.5, sampler, stats)
			for tp2: Vector2 in [Vector2(16.0, -18.0), Vector2(36.0, -32.0), Vector2(56.0, -46.0)]:
				var ty2 := float(sampler.call("terrain_h", tp2.x, tp2.y))
				_living.call("build_steam_or_flame_plume", _tw_root, tp2.x, ty2 + 0.8, tp2.y, "steam", 5.5, 1.5)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _tw_root, sampler,
				["yuni_high_wagon", "xanadu_camel_caravan", "two_horns_sinter_convoy"],
				[Vector2(-46.0, 36.0), Vector2(-6.0, 4.0), Vector2(34.0, -26.0), Vector2(78.0, -58.0)],
				1.18, 13.5, PackedFloat32Array(), ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", 52.0, -14.0, -0.9, 6.5)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "condor", 64.0, -42.0, 0.4, 24.0, NAN, 22.0)
			stats["fauna_total"] = 2

		"trap-red-cistern":
			# Trap L1: Decoy Tube & Red Cistern — drop-portcullis ambush ledge at (-38, -33, y = 4890.5) above 1,150 °C molten lava pond!
			_place_sp("Twins_RedCisternAmbushCourt", -38.0, -33.0, 0.78, sampler, stats, 4890.4, true)
			_place_hs("twins_red_cistern_portcullis_rig", -46.8, -41.0, 0.78, sampler, stats, 4891.2)
			_place_cg(["talent_coffer", "prayer_chest", "tea_chest", "talent_coffer"], -33.5, -29.5, 0.6, sampler, stats, 4890.1)
			# 62 x 56 m incandescent 1,150 °C degassing lava pond: seamless integer-hash animated magma shader,
			# irregular 36-lobe caldera rim collar & 6 organic jagged basalt pahoehoe crust rafts!
			var lava_grp := Node3D.new()
			lava_grp.name = "RedCisternMoltenLavaPond"
			lava_grp.position = Vector3(0.0, 4888.05, 0.0)
			var n_lava := 36
			var l_rim_in: Array[Vector3] = []
			var l_rim_top: Array[Vector3] = []
			var l_rim_out: Array[Vector3] = []
			for li: int in n_lava:
				var la := TAU * float(li) / float(n_lava)
				var lr := 30.5 + 3.0 * sin(la * 2.0 + 0.5) + 2.1 * cos(la * 3.0 - 0.8) + 1.4 * sin(la * 5.0 + 1.2) + 0.8 * cos(la * 7.0 - 0.4)
				var cr_h := 0.85 + 0.45 * sin(la * 4.0 + 0.9) + 0.35 * cos(la * 6.0 - 0.3)
				var rim_w := 2.8 + 1.4 * sin(la * 5.0 + 0.7)
				l_rim_in.append(Vector3(cos(la) * (lr - 2.2), -0.25, sin(la) * (lr - 2.2)))
				l_rim_top.append(Vector3(cos(la) * (lr + rim_w), cr_h, sin(la) * (lr + rim_w)))
				l_rim_out.append(Vector3(cos(la) * (lr + 9.5), -2.8, sin(la) * (lr + 9.5)))
			# Irregular magma surface fan (CW from +Y = front-facing up; cull_disabled guarantees full visibility)
			var st_lava := SurfaceTool.new()
			st_lava.begin(Mesh.PRIMITIVE_TRIANGLES)
			var l_ctr := Vector3(0.0, 0.30, 0.0)
			for li2: int in n_lava:
				var lnxt := (li2 + 1) % n_lava
				var la0 := TAU * float(li2) / float(n_lava)
				var la1 := TAU * float(lnxt) / float(n_lava)
				var lr0 := 30.5 + 3.0 * sin(la0 * 2.0 + 0.5) + 2.1 * cos(la0 * 3.0 - 0.8) + 1.4 * sin(la0 * 5.0 + 1.2) + 0.8 * cos(la0 * 7.0 - 0.4) + 0.5
				var lr1 := 30.5 + 3.0 * sin(la1 * 2.0 + 0.5) + 2.1 * cos(la1 * 3.0 - 0.8) + 1.4 * sin(la1 * 5.0 + 1.2) + 0.8 * cos(la1 * 7.0 - 0.4) + 0.5
				var p0 := Vector3(cos(la0) * lr0, 0.30, sin(la0) * lr0)
				var p1 := Vector3(cos(la1) * lr1, 0.30, sin(la1) * lr1)
				st_lava.set_uv(Vector2(0.5, 0.5)); st_lava.add_vertex(l_ctr)
				st_lava.set_uv(Vector2(0.5 + p0.x * 0.016, 0.5 + p0.z * 0.016)); st_lava.add_vertex(p0)
				st_lava.set_uv(Vector2(0.5 + p1.x * 0.016, 0.5 + p1.z * 0.016)); st_lava.add_vertex(p1)
			st_lava.generate_normals()
			var lsh := Shader.new()
			lsh.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 v_loc;
void vertex() { v_loc = VERTEX; }
float lh(vec2 p) {
	uint h = uint(int(p.x) * 73856093) ^ uint(int(p.y) * 19349663);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}
float ln(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(lh(i), lh(i + vec2(1.0, 0.0)), f.x), mix(lh(i + vec2(0.0, 1.0)), lh(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 p = v_loc.xz * 0.24 + vec2(TIME * 0.032, -TIME * 0.021);
	float n1 = ln(p);
	float n2 = ln(p * 2.6 + vec2(4.2, 1.9));
	float n3 = ln(p * 5.2 - vec2(1.3, 3.7));
	float ridge = abs(n1 * 2.0 - 1.0) * 0.58 + abs(n2 * 2.0 - 1.0) * 0.30 + abs(n3 * 2.0 - 1.0) * 0.12;
	float crack = 1.0 - smoothstep(0.05, 0.30, ridge);
	vec3 crust = vec3(0.055, 0.038, 0.032) + vec3(0.06, 0.02, 0.01) * n2;
	vec3 magma = mix(vec3(0.95, 0.16, 0.02), vec3(1.60, 0.76, 0.16), smoothstep(0.42, 0.94, crack));
	ALBEDO = mix(crust, magma, crack);
}
"""
			var lava_sm := ShaderMaterial.new()
			lava_sm.shader = lsh
			var lake_mi := MeshInstance3D.new()
			lake_mi.name = "MoltenMagmaSurface"
			lake_mi.mesh = st_lava.commit()
			lake_mi.material_override = lava_sm
			lava_grp.add_child(lake_mi)
			# Contoured dark basalt caldera shoreline collar skirting down into the pit slope
			var st_col := SurfaceTool.new()
			st_col.begin(Mesh.PRIMITIVE_TRIANGLES)
			for li3: int in n_lava:
				var lnxt3 := (li3 + 1) % n_lava
				var i0 := l_rim_in[li3]; var i1 := l_rim_in[lnxt3]
				var t0 := l_rim_top[li3]; var t1 := l_rim_top[lnxt3]
				var o0 := l_rim_out[li3]; var o1 := l_rim_out[lnxt3]
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 0.0)); st_col.add_vertex(i0)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 0.0)); st_col.add_vertex(i1)
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t0)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 0.0)); st_col.add_vertex(i1)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t1)
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t0)
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t0)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t1)
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 2.0)); st_col.add_vertex(o0)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 1.0)); st_col.add_vertex(t1)
				st_col.set_uv(Vector2(float(li3 + 1) / float(n_lava) * 10.0, 2.0)); st_col.add_vertex(o1)
				st_col.set_uv(Vector2(float(li3) / float(n_lava) * 10.0, 2.0)); st_col.add_vertex(o0)
			st_col.generate_normals()
			var col_mat := (_pbr_mats["lava_crust"] as StandardMaterial3D).duplicate() as StandardMaterial3D
			col_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var col_mi := MeshInstance3D.new()
			col_mi.name = "CalderaRimCollar"
			col_mi.mesh = st_col.commit()
			col_mi.material_override = col_mat
			lava_grp.add_child(col_mi)
			# 6 organic jagged 24-vertex basalt pahoehoe crust rafts floating in the magma lake
			var raft_specs := [
				[-10.5, -6.5, 7.6, 0.3, 1.1],
				[11.2, 8.2, 8.6, 1.1, 2.3],
				[-4.2, 14.5, 6.2, 2.0, 3.7],
				[15.4, -10.8, 6.8, 0.7, 5.1],
				[1.2, -1.2, 5.4, 1.6, 6.4],
				[-16.8, 7.4, 5.8, 2.6, 8.0],
			]
			for r_idx: int in raft_specs.size():
				var rs: Array = raft_specs[r_idx]
				var rad_r := float(rs[2])
				var seed_r := float(rs[4])
				var n_rv := 24
				var st_r := SurfaceTool.new()
				st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
				var top_ring: Array[Vector3] = []
				var bot_ring: Array[Vector3] = []
				for rv_i: int in n_rv:
					var ra := TAU * float(rv_i) / float(n_rv)
					var rr := rad_r * (0.78 + 0.16 * sin(ra * 3.0 + seed_r) + 0.11 * cos(ra * 5.0 - seed_r * 0.7) + 0.08 * sin(ra * 8.0 + seed_r * 1.3))
					var rh := 0.28 + 0.10 * cos(ra * 4.0 + seed_r)
					top_ring.append(Vector3(cos(ra) * rr * 0.88, rh, sin(ra) * rr * 0.88))
					bot_ring.append(Vector3(cos(ra) * rr * 1.06, -0.35, sin(ra) * rr * 1.06))
				var r_ctr := Vector3(0.0, 0.36, 0.0)
				for rv_j: int in n_rv:
					var rnxt := (rv_j + 1) % n_rv
					var t0 := top_ring[rv_j]; var t1 := top_ring[rnxt]
					var b0 := bot_ring[rv_j]; var b1 := bot_ring[rnxt]
					st_r.set_uv(Vector2(0.5, 0.5)); st_r.add_vertex(r_ctr)
					st_r.set_uv(Vector2(0.5 + t0.x * 0.08, 0.5 + t0.z * 0.08)); st_r.add_vertex(t0)
					st_r.set_uv(Vector2(0.5 + t1.x * 0.08, 0.5 + t1.z * 0.08)); st_r.add_vertex(t1)
					st_r.set_uv(Vector2(float(rv_j) / float(n_rv) * 4.0, 0.0)); st_r.add_vertex(t0)
					st_r.set_uv(Vector2(float(rv_j + 1) / float(n_rv) * 4.0, 0.0)); st_r.add_vertex(t1)
					st_r.set_uv(Vector2(float(rv_j) / float(n_rv) * 4.0, 1.0)); st_r.add_vertex(b0)
					st_r.set_uv(Vector2(float(rv_j + 1) / float(n_rv) * 4.0, 0.0)); st_r.add_vertex(t1)
					st_r.set_uv(Vector2(float(rv_j + 1) / float(n_rv) * 4.0, 1.0)); st_r.add_vertex(b1)
					st_r.set_uv(Vector2(float(rv_j) / float(n_rv) * 4.0, 1.0)); st_r.add_vertex(b0)
				st_r.generate_normals()
				var pl_mi := MeshInstance3D.new()
				pl_mi.name = "BasaltCrustRaft_%d" % r_idx
				pl_mi.mesh = st_r.commit()
				pl_mi.material_override = _pbr_mats["lava_crust"]
				pl_mi.position = Vector3(float(rs[0]), 0.22, float(rs[1]))
				pl_mi.rotation.y = float(rs[3])
				lava_grp.add_child(pl_mi)
			_tw_root.add_child(lava_grp)
			# Radiant 1,150 °C molten lava lake illumination & rising sulfurous fume columns over `[0, 4888.5, 0]`
			for lp: Vector3 in [Vector3(0.0, 4893.5, 0.0), Vector3(-20.0, 4892.5, -18.0), Vector3(20.0, 4892.5, 18.0)]:
				var lava_lgt := OmniLight3D.new()
				lava_lgt.light_color = Color(1.0, 0.36, 0.08)
				lava_lgt.light_energy = 3.6
				lava_lgt.omni_range = 72.0
				lava_lgt.shadow_enabled = false
				lava_lgt.position = lp
				_tw_root.add_child(lava_lgt)
				_living.call("build_steam_or_flame_plume", _tw_root, lp.x, 4888.4, lp.z, "sulfur_fume", 8.5, 2.5)
			# (placeholder stick-figure mannequin removed per owner review)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _tw_root, sampler,
				["two_horns_tube_pack", "donkey"], -36.0, -31.0, 3.6, 0.78, 4890.2, ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", -16.0, -14.0, 0.5, 18.0, 4908.0, 2.0)
			stats["fauna_total"] = 1

		"trap-shroud-vale":
			# Trap F1: Shroud-Vale Ice-Choke — -34 °C blue-ice katabatic sink, rimed betrayed wagon wrecks & 0.7 m Guide's Needle!
			_place_sp("Twins_GuidesNeedleRimeSlot", -532.0, -1956.0, -2.25, sampler, stats, NAN, true)
			var rng_sv := KRand.Stream.new(0x53485256)
			for wi: int in range(7):
				var wx_w := -758.0 + float(wi) * 14.5 + (rng_sv.next() - 0.5) * 8.0
				var wz_w := -1832.0 - float(wi % 3) * 22.0 + (rng_sv.next() - 0.5) * 8.0
				# the betrayed caravan's own wagons, rimed where they froze (quality pass 2026-12-14: these were the Catch's
				# ochre silt yardang shelter, seven times over, on blue ice)
				_build_rimed_wagon_wreck(wx_w, wz_w, rng_sv.next() * TAU, rng_sv.next(), sampler)
				stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
				if wi % 2 == 0:
					_place_cg(["talent_coffer", "prayer_chest", "tea_chest"], wx_w + 3.5, wz_w - 2.5, rng_sv.next() * TAU, sampler, stats)
			# Hanging blue glacier serac ribs framing the sink + rogue guide disappearing into Guide's Needle
			for si2: int in range(4):
				_build_subglacial_steam_cave(-706.0 + float(si2) * 24.0, -1896.0 - float(si2 % 2) * 16.0, float(si2) * 0.8, sampler)
			# (placeholder stick-figure mannequin removed per owner review)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _tw_root, sampler,
				["two_horns_tube_pack", "two_horns_sinter_convoy"], -742.0, -1846.0, 6.5, 0.4, NAN, ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "condor", -720.0, -1860.0, 0.6, 26.0, NAN, 26.0)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "scree_runner", -764.0, -1828.0, -0.5, 6.0)
			stats["fauna_total"] = 2

		"erebus-rime-twin":
			# Erebus Rime Twin (+5,420 m SE Twin summit): 11 hollow 6-12 m Mount Erebus fumarolic ice chimneys, blue subglacial steam caves & slush cauldrons!
			_place_sp("Twins_ThreeBreathsWindbreakBothy", 158.0, -124.0, -0.75, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 148.0, -114.0, 0.45, sampler, stats)
			_place_cg(["sulfur_stack", "tea_chest", "alkali_keg"], 162.0, -120.0, -0.6, sampler, stats)
			var chimney_specs := [
				[182.0, -142.0, 9.8, 2.5],
				[204.0, -162.0, 11.6, 2.9],
				[226.0, -148.0, 8.6, 2.2],
				[194.0, -184.0, 10.4, 2.6],
				[242.0, -176.0, 12.0, 3.1],
				[168.0, -166.0, 7.4, 1.9],
				[216.0, -126.0, 8.2, 2.1],
				[258.0, -152.0, 9.4, 2.4],
				[146.0, -148.0, 6.8, 1.8],
				[234.0, -202.0, 10.8, 2.7],
				[176.0, -198.0, 8.8, 2.3],
			]
			for cs: Array in chimney_specs:
				_build_erebus_ice_chimney(float(cs[0]), float(cs[1]), float(cs[2]), float(cs[3]), sampler)
				stats["erebus_chimneys"] = int(stats["erebus_chimneys"]) + 1
			for cave_pt: Array in [[188.0, -152.0, 2.16], [218.0, -170.0, 2.35], [248.0, -164.0, -1.75]]:
				_build_subglacial_steam_cave(float(cave_pt[0]), float(cave_pt[1]), float(cave_pt[2]), sampler)
				stats["compounds_placed"] = int(stats["compounds_placed"]) + 1
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _tw_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack"], 152.0, -118.0, 6.5, -0.6, NAN, ""
			))
			_living.call("spawn_wild_fauna", _tw_root, sampler, "slot_glider", 198.0, -154.0, 0.4, 16.0, NAN, 14.0)
			_living.call("spawn_wild_fauna", _tw_root, sampler, "dv_crookwash_tur", 138.0, -134.0, 0.8, 6.0)
			stats["fauna_total"] = 2


# ==============================================================================
# 4. 5-STAGE (`seedling`..`veteran`) GEOTHERMAL POCKET-HEARTH & KRUMMHOLZ FLORA
# ==============================================================================

func _populate_twins_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	# Subterranean lava-tube hall & Red Cistern collapse pit & -34 °C Shroud-Vale have minimal/rim-only flora;
	# Route B temperature oases & skylight lips burst with 5-stage dwarf agate-pines, pocket-hearths & bobby-sock turf!
	if station_id in ["route-a-tally-hall", "trap-red-cistern", "trap-shroud-vale"]:
		return
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rng := KRand.Stream.new(0x54574E00 + station_id.hash())
	var stages := CtbFlora.STAGES
	var placements := {}

	var focus := Vector2(cx, cz)
	var woody_pool: Array = ["twins_agate_krummholz", "twins_pocket_hearth"]
	var under_pool: Array = ["twins_bobbysock_turf", "twins_skylight_ferns"]
	var max_rad := 88.0
	var tree_goal := 70
	var under_goal := 135

	match station_id:
		"route-a-choke-portal":
			focus = Vector2(1610.0, -772.0); woody_pool = ["twins_agate_krummholz"]; tree_goal = 50; under_goal = 95
		"route-a-first-breath":
			focus = Vector2(-1560.0, 778.0); woody_pool = ["twins_agate_krummholz"]; under_pool = ["twins_skylight_ferns", "twins_bobbysock_turf"]; max_rad = 64.0; tree_goal = 55; under_goal = 120
		"route-a-north-arch":
			focus = Vector2(468.0, 14.0); woody_pool = ["twins_agate_krummholz"]; tree_goal = 65; under_goal = 115
		"route-b-sinter-gate":
			focus = Vector2(-166.0, -22.0); woody_pool = ["twins_agate_krummholz", "twins_agate_krummholz", "twins_pocket_hearth"]; tree_goal = 90; under_goal = 155
		"route-b-mud-kettle":
			focus = Vector2(224.0, 214.0); woody_pool = ["twins_pocket_hearth", "twins_pocket_hearth", "twins_agate_krummholz"]; tree_goal = 80; under_goal = 150
		"route-b-brazier":
			focus = Vector2(46.0, -30.0)
			# Canonical Brazier: Veteran 2.8 m black pocket-hearth radiator parasols directly sheltering the 3 felt yurts!
			for yp2: Vector2 in [Vector2(41.5, -18.5), Vector2(29.5, -36.5), Vector2(55.5, -50.5)]:
				_queue_twins_plant(placements, "twins_pocket_hearth", "veteran", yp2.x, yp2.y, sampler, rng, stats, true)
			woody_pool = ["twins_pocket_hearth", "twins_pocket_hearth", "twins_agate_krummholz"]
			tree_goal = 95; under_goal = 175
		"route-b-brimstone-tarn":
			focus = Vector2(-206.0, -172.0); woody_pool = ["twins_pocket_hearth", "twins_agate_krummholz"]; tree_goal = 65; under_goal = 135
		"route-b-catch-lookout":
			focus = Vector2(18.0, -18.0); woody_pool = ["twins_agate_krummholz", "twins_pocket_hearth"]; tree_goal = 85; under_goal = 155
		"erebus-rime-twin":
			# +5,394 m freezing glaciated volcano: strictly ZERO green ferns/grass scattered across the open snow/ash plain;
			# only a few compact dark pocket-hearth thermal cushions huddled right beside the warm steam-cave mouths!
			focus = Vector2(190.0, -150.0); woody_pool = ["twins_pocket_hearth"]; under_pool = []; max_rad = 6.5; tree_goal = 9; under_goal = 0

	var tries := 0
	while int(stats["trees_placed"]) < tree_goal and tries < tree_goal * 8:
		tries += 1
		var rad := 10.0 + pow(rng.next(), 0.75) * max_rad
		var ang := rng.next() * TAU
		var px := clampf(focus.x + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
		var pz := clampf(focus.y + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
		var sp := String(woody_pool[int(rng.next() * float(woody_pool.size())) % woody_pool.size()])
		var st_idx := int(stats["trees_placed"]) % 5 if int(stats["trees_placed"]) < 25 else int(rng.next() * 5.0) % 5
		_queue_twins_plant(placements, sp, String(stages[st_idx]), px, pz, sampler, rng, stats, true)

	var utries := 0
	while int(stats["understory_placed"]) < under_goal and utries < under_goal * 6:
		utries += 1
		var rad2 := 6.0 + pow(rng.next(), 0.8) * (max_rad * 0.95)
		var ang2 := rng.next() * TAU
		var ux := clampf(focus.x + cos(ang2) * rad2, bx.x + 10.0, bx.z - 10.0)
		var uz := clampf(focus.y + sin(ang2) * rad2, bx.y + 10.0, bx.w - 10.0)
		var usp := String(under_pool[int(rng.next() * float(under_pool.size())) % under_pool.size()])
		var ust := String(stages[int(rng.next() * 5.0) % 5])
		_queue_twins_plant(placements, usp, ust, ux, uz, sampler, rng, stats, false)

	var flora_grp := Node3D.new()
	flora_grp.name = "Twins5StageFlora"
	_tw_root.add_child(flora_grp)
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


func _queue_twins_plant(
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
	var th := float(sampler.call("terrain_h", px, pz))
	var wh := float(sampler.call("water_h", px, pz))
	if not is_finite(th) or th < wh - 0.08:
		return
	var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
	if sl > 32.0:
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
# 5. SKY-COUPLED VOLCANIC / FUMAROLIC / RIME ATMOSPHERE (ZERO NIGHT GLOW)
# ==============================================================================

func _sync_twins_env(env: Environment, _sky_obj: Object, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var is_sub := station_id in ["route-a-tally-hall", "trap-red-cistern"]
	var haze_col := Color(0.74, 0.78, 0.84)
	var dens := 0.00048
	if station_id in ["trap-shroud-vale", "erebus-rime-twin"]:
		haze_col = Color(0.80, 0.88, 0.96)
		dens = 0.00062
	elif station_id == "trap-red-cistern":
		haze_col = Color(0.32, 0.20, 0.14)
		dens = 0.00009
	elif station_id == "route-a-tally-hall":
		haze_col = Color(0.18, 0.18, 0.20)
		dens = 0.00006
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.28 if is_sub else 0.74, 0.04, night_k)
	env.fog_sun_scatter = 0.0 if is_sub else lerpf(0.10, 0.0, night_k)
	env.fog_density = lerpf(dens, dens * 0.40, night_k)
	env.fog_aerial_perspective = 0.0 if is_sub else lerpf(0.20, 0.0, night_k)
	env.fog_sky_affect = 0.04 if is_sub else lerpf(0.18, 0.0, night_k)
	env.volumetric_fog_enabled = (not is_sub) and (day_k > 0.08)
	env.volumetric_fog_density = 0.0 if is_sub else lerpf(0.0016, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
