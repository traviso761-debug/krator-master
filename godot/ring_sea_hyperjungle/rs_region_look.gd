extends Node3D
## UNIFIED HYPERJUNGLE, BAYS, RING SEA ISLES, THRONE & GEYSER GODOT ELABORATION CONTROLLER
## (`godot/ring_sea_hyperjungle/rs_region_look.gd`).
##
## Orchestrates all 8 biomes (`37` high-res `2.0 m` walkable stations) to the Mav's Refuge standard:
##   1. `savage-hyperjungle` (`4`: `cathedral-canopy`, `flooded-varzea`, `great-bai`, `talon-bluff`)
##   2. `northern-hyperjungle` (`3`: `blind-grass-lanes`, `howl-bamboo-stream`, `screamer-wood-edge`)
##   3. `nwbay` (`4`: `caverns`, `stacks-jetty`, `travertine-falls`, `tsingy-tiankeng`)
##   4. `k-guilin` (`4`: `fengcong-peaks`, `lakeshore-fenglin`, `stone-forest`, `wadi-paddies`)
##   5. `swbay` (`4`: `cataract-springs`, `fungoid-shore`, `parasol-savanna`, `skarn-quarry`)
##   6. `ringisles` (`4`: `atoll-pass-motu`, `geyser-salt-isle`, `high-valley-falls`, `windward-spice-bay`)
##   7. `throne` (`7`: `ash-plume`, `caldera-rim`, `elfin-cloud`, `geyser-spice-isle`, `kipuka-frontier`, `lava-delta`, `rift-vents`)
##   8. `geyser` (`7`: `basin`, `corona`, `cove`, `ice`, `puna`, `steampits`, `stills`)
##
## Hard Visual & Ecological Invariants:
##   - SPIR-V-safe (`ln2*ln2*ln2`) 1K-PBR materials, curl-warped 3-angle (`24/61/109 deg`) non-grid raindrop ripples.
##   - 30 species x 5 growth stages (`seedling`..`veteran`) + 3D Far-Forest Hypertree Giants + real-time GPU Geothermal Show.
##   - Strict 75% Terrestrial (+ Giant Arthropods & Dense-Air Flyers) / 25% Alien-Xeno fauna ratio on all 35 habitable stations
##     (`0` fauna & `0` flora at `throne/caldera-rim` `0.41 atm` Death Zone and `geyser/ice` `-21 C` HF glacier hollow).
##   - Shadow-bounded daytime crepuscular canopy God-Rays (`volumetric_fog_length = 240 <= shadow_max_distance = 320`),
##     `volumetric_fog_emission = Color.BLACK`, `volumetric_fog_emission_energy = 0.0`, and `volumetric_fog_enabled = false`
##     at night (`0` night froxel cutouts, `0` night haze glow).

const RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")
const RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const AncientShipHulks := preload("res://krator/ancient_ship_hulks.gd")

const HANDLED_BIOMES := [
	"geyser",
	"k-guilin",
	"northern-hyperjungle",
	"nwbay",
	"ringisles",
	"savage-hyperjungle",
	"swbay",
	"throne",
]

var _tex_cache: Dictionary = {}
var _assets_ready := false
var _mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _blossom_3d_mesh: ArrayMesh = null
var _dome_sprig_mesh: ArrayMesh = null
var _life: RefCounted = null
var _rs_root: Node3D = null
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id in HANDLED_BIOMES


func _ready() -> void:
	_rs_root = Node3D.new()
	_rs_root.name = "RingSeaHyperjungleThroneGeyserPass"
	add_child(_rs_root)
	set_process(true)


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_active_hazard_world = null
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	if _life != null:
		_life.call("clear_all")
	if _rs_root != null:
		for ch: Node in _rs_root.get_children():
			_rs_root.remove_child(ch)
			ch.free()
		_rs_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0


func _process(delta: float) -> void:
	if _rs_root == null or not _rs_root.visible or _active_sampler == null:
		return
	var dt := clampf(delta, 0.0, 0.1)
	if _life != null:
		_life.call("step_all", dt, _active_sampler)
	_sync_atmosphere_from_host()


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	if not _assets_ready:
		_assets_ready = true
		_mats = RsLandforms.build_all_materials(repo, _tex_cache)
		RsFlora.build_all_prototypes(_flora_protos, _mats)
	if _life == null:
		_life = RsFaunaSites.new()
	_life.call("ensure_materials", lib_dir, Callable(self, "_tex"), _mats)


static func _read_station_meta(biome_id: String, station_id: String) -> Dictionary:
	var p := "res://data/biome-testbed/%s/%s/station_meta.json" % [biome_id, station_id]
	if not FileAccess.file_exists(p):
		return {}
	var raw := FileAccess.get_file_as_string(p)
	var parsed: Variant = JSON.parse_string(raw)
	return parsed if parsed is Dictionary else {}


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null or not handles_biome(biome_id):
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var meta := _read_station_meta(biome_id, station_id)
	var hv: Dictionary = meta.get("hero_view", {}) if meta.get("hero_view") is Dictionary else {}
	var pos_a: Array = hv.get("pos", []) if hv.get("pos") is Array else []
	var tgt_a: Array = hv.get("target", []) if hv.get("target") is Array else []

	var ex := float(pos_a[0]) if pos_a.size() >= 3 else float(hv.get("ex", cx - 48.0))
	var ez := float(pos_a[2]) if pos_a.size() >= 3 else float(hv.get("ez", cz + 48.0))
	var tx := float(tgt_a[0]) if tgt_a.size() >= 3 else float(hv.get("tx", cx))
	var tz := float(tgt_a[2]) if tgt_a.size() >= 3 else float(hv.get("tz", cz))
	var agl := clampf(float(hv.get("agl", 7.0)), 4.0, 26.0)
	var has_pos_y := pos_a.size() >= 3
	var has_tgt_y := tgt_a.size() >= 3
	var raw_ey := float(pos_a[1]) if has_pos_y else 0.0
	var raw_ty := float(tgt_a[1]) if has_tgt_y else 0.0

	if biome_id == "savage-hyperjungle" and station_id == "talon-bluff":
		ex = -78.0; ez = 36.0
		tx = 22.0; tz = -42.0
		has_pos_y = false; has_tgt_y = false
	elif biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard":
		ex = -26.0; ez = 44.0
		tx = 6.0; tz = -18.0
		has_pos_y = false; has_tgt_y = false
	elif biome_id == "northern-hyperjungle" and station_id == "howl-bamboo-stream":
		ex = -224.0; ez = -34.0
		tx = -148.0; tz = 24.0
		has_pos_y = false; has_tgt_y = false
	elif biome_id == "geyser" and station_id == "ice":
		ex = clampf(cx - 56.0, bx.x + 28.0, bx.z - 28.0)
		ez = clampf(cz + 44.0, bx.y + 28.0, bx.w - 28.0)
		tx = clampf(cx + 18.0, bx.x + 28.0, bx.z - 28.0)
		tz = clampf(cz - 16.0, bx.y + 28.0, bx.w - 28.0)
		has_pos_y = false; has_tgt_y = false

	ex = clampf(ex, bx.x + 20.0, bx.z - 20.0)
	ez = clampf(ez, bx.y + 20.0, bx.w - 20.0)
	# Allow far scenic targets (ocean delta, caldera lake, lakeshore fenglin) beyond core_box without folding back!
	tx = clampf(tx, bx.x - 900.0, bx.z + 900.0)
	tz = clampf(tz, bx.y - 900.0, bx.w + 900.0)
	if Vector2(tx - ex, tz - ez).length() < 14.0:
		tx = ex + 48.0
		tz = ez - 36.0

	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tgt_in_core := tx >= bx.x + 4.0 and tx <= bx.z - 4.0 and tz >= bx.y + 4.0 and tz <= bx.w - 4.0
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz))) if tgt_in_core else eg
	var ey := maxf(raw_ey if has_pos_y else (eg + agl), eg + 3.8)
	var ty := (maxf(raw_ty, tg + 1.8) if tgt_in_core else raw_ty) if has_tgt_y else (tg + 4.2)
	if ey > eg + 46.0:
		ey = eg + 18.0
	var horiz_d := maxf(Vector2(tx - ex, tz - ez).length(), 14.0)
	if tgt_in_core and ty > tg + 38.0:
		ty = tg + 12.0
	# Prevent steep upward sky-only pitch (e.g. `ringisles/high-valley-falls` aiming +520 m above eye)
	ty = clampf(ty, ey - horiz_d * 0.35, ey + horiz_d * 0.14)
	if biome_id == "geyser" and station_id == "ice":
		ey = eg + 5.8
		ty = tg + 4.2
	elif biome_id == "savage-hyperjungle" and station_id == "talon-bluff":
		ey = eg + 7.4
		ty = tg + 3.2
	elif biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard":
		ey = eg + 8.6
		ty = tg + 4.4
	elif biome_id == "northern-hyperjungle" and station_id == "howl-bamboo-stream":
		ey = eg + 6.4
		ty = tg + 4.2
	return {"eye": Vector3(ex, ey, ez), "target": Vector3(tx, ty, tz)}


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	if sampler == null or not handles_biome(biome_id):
		return []
	var bx: Vector4 = sampler.get("core_box")
	var meta := _read_station_meta(biome_id, station_id)
	var views: Array = meta.get("views", []) if meta.get("views") is Array else []
	var out: Array = []
	for v_v: Variant in views:
		if not (v_v is Dictionary):
			continue
		var vd: Dictionary = v_v
		var pa: Array = vd.get("pos", []) if vd.get("pos") is Array else []
		var ta: Array = vd.get("target", []) if vd.get("target") is Array else []
		var ex := float(pa[0]) if pa.size() >= 3 else float(vd.get("ex", 0.0))
		var ez := float(pa[2]) if pa.size() >= 3 else float(vd.get("ez", 0.0))
		if ex < bx.x + 12.0 or ex > bx.z - 12.0 or ez < bx.y + 12.0 or ez > bx.w - 12.0:
			continue
		var tx := float(ta[0]) if ta.size() >= 3 else float(vd.get("tx", ex + 30.0))
		var tz := float(ta[2]) if ta.size() >= 3 else float(vd.get("tz", ez - 30.0))
		var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
		var t_in := tx >= bx.x + 4.0 and tx <= bx.z - 4.0 and tz >= bx.y + 4.0 and tz <= bx.w - 4.0
		var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz))) if t_in else eg
		var ey := maxf(float(pa[1]) if pa.size() >= 3 else float(vd.get("ey", eg + 5.0)), eg + 2.5)
		var ty := (maxf(float(ta[1]), tg + 1.5) if t_in else float(ta[1])) if ta.size() >= 3 else maxf(float(vd.get("ty", tg + 3.0)), tg + 1.5)
		out.append({
			"label": str(vd.get("name", station_id)).capitalize(),
			"eye": Vector3(ex, ey, ez),
			"target": Vector3(tx, ty, tz),
		})
		if out.size() >= 4:
			break
	return out


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D, hazard_world: Variant = null) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null or not handles_biome(biome_id):
		return {}
	_ensure_shared_assets()
	_rs_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam
	_active_hazard_world = hazard_world

	var stats := {
		"biome": biome_id,
		"station": station_id,
		"upgraded_buckets": 0,
		"near_landforms": 0,
		"mid_landforms": 0,
		"far_landforms": 0,
		"far_hypertrees": 0,
		"travertine_cascades": 0,
		"geysers_active": 0,
		"springs_active": 0,
		"mudpots_active": 0,
		"steam_plumes": 0,
		"erebus_chimneys": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
		"terrestrial_species_count": 0,
		"alien_species_count": 0,
		"terrestrial_species_ratio": 1.0,
		"terrestrial_fauna_ratio": 1.0,
		"setpieces_placed": 0,
		"boats_moored": 0,
		"spider_webs_placed": 0,
	}

	var meta := _read_station_meta(biome_id, station_id)
	var geyser_recs: Dictionary = meta.get("geyser_records", {}) if meta.get("geyser_records") is Dictionary else {}
	var hero := curated_hero_override(biome_id, station_id, sampler)
	var h_eye: Vector3 = hero.get("eye", Vector3.ZERO)
	var h_tgt: Vector3 = hero.get("target", Vector3.ZERO)
	var nudged_eye := _find_unobstructed_hero_eye(world_root, sampler, h_eye, h_tgt)
	if nudged_eye.distance_squared_to(h_eye) > 0.25:
		h_eye = nudged_eye
		var host_p := get_parent()
		if host_p != null and host_p.has_method("_pose_camera_and_walker"):
			host_p.call("_pose_camera_and_walker", h_eye, h_tgt, false)
	var hero_dict := {"ex": h_eye.x, "ey": h_eye.y, "ez": h_eye.z, "tx": h_tgt.x, "ty": h_tgt.y, "tz": h_tgt.z}

	# 1. Upgrade exported water to Beer-Lambert + 3-angle raindrop-ripple shader, clear foreground lens trunks & sanitize buckets
	stats["upgraded_buckets"] = _upgrade_exported_world(biome_id, station_id, world_root, sampler, h_eye, h_tgt)

	# 2. Real-Time GPU Geothermal Show (`geyser` all 7 stations + `ringisles/geyser-salt-isle` + `throne/geyser-spice-isle` & `rift-vents`)
	var geyser_excls: Array = []
	var has_geothermal := (biome_id == "geyser") \
		or (biome_id == "ringisles" and station_id == "geyser-salt-isle") \
		or (biome_id == "throne" and station_id in ["geyser-spice-isle", "rift-vents"])
	if has_geothermal:
		var g_stats := RsLandforms.build_geyser_show(_rs_root, sampler, biome_id, station_id, geyser_recs, _mats, h_eye, h_tgt)
		for gk: String in g_stats.keys():
			stats[gk] = g_stats[gk]
		for s_v: Variant in (geyser_recs.get("springs", []) if geyser_recs.get("springs") is Array else []):
			if s_v is Dictionary:
				var sd: Dictionary = s_v
				geyser_excls.append(Vector3(float(sd.get("x", 0.0)), float(sd.get("z", 0.0)), float(sd.get("r", 4.5)) + 3.0))
		for gy_v: Variant in (geyser_recs.get("geysers", []) if geyser_recs.get("geysers") is Array else []):
			if gy_v is Dictionary:
				var gd: Dictionary = gy_v
				geyser_excls.append(Vector3(float(gd.get("x", 0.0)), float(gd.get("z", 0.0)), float(gd.get("r", 3.5)) + 4.0))
		if biome_id == "geyser" and station_id == "ice":
			var cp := h_eye.lerp(h_tgt, 0.78)
			geyser_excls.append(Vector3(cp.x, cp.z, 36.0))

	# Protect immediate hero camera eye & forward 0..50 m sightline corridor from blocking foreground trunks/rocks
	var fwd2 := Vector2(h_tgt.x - h_eye.x, h_tgt.z - h_eye.z)
	var fwd_len := fwd2.length()
	var fwd_dir := (fwd2 / fwd_len) if fwd_len > 0.01 else Vector2(1.0, 0.0)
	geyser_excls.append(Vector3(h_eye.x, h_eye.z, 20.0))
	geyser_excls.append(Vector3(h_eye.x + fwd_dir.x * minf(16.0, fwd_len * 0.4), h_eye.z + fwd_dir.y * minf(16.0, fwd_len * 0.4), 15.0))
	geyser_excls.append(Vector3(h_eye.x + fwd_dir.x * minf(32.0, fwd_len * 0.7), h_eye.z + fwd_dir.y * minf(32.0, fwd_len * 0.7), 13.0))
	geyser_excls.append(Vector3(h_eye.x + fwd_dir.x * minf(48.0, fwd_len * 0.9), h_eye.z + fwd_dir.y * minf(48.0, fwd_len * 0.9), 11.0))
	if biome_id == "throne" and station_id == "caldera-rim":
		# Keep the 560 m convective caldera lava lake `(1450, -80)` free of procedural rock-stack landforms!
		geyser_excls.append(Vector3(1450.0, -80.0, 568.0))

	# 2b. Hook Mangrove Ship Graveyard (`savage-hyperjungle/hook-ship-graveyard`): 7 Rusted Ancient Hulks (states 0..4),
	#     3D Stilt-Root Mangrove Swamp, Braided Strangler-Fig Hull Overgrowth, Hukoa Salvage Hoist & Trade Depot + KHazards!
	if biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard":
		var hk_stats := AncientShipHulks.populate_hook_ship_graveyard(
			_rs_root, sampler, _mats, _flora_protos, _tex_cache, geyser_excls, hazard_world, _hazard_ids
		)
		for hk_k: String in hk_stats.keys():
			stats[hk_k] = hk_stats[hk_k]

	# 3. Cultural pavilions, moored Ring Sea watercraft, spider-web catenaries & 75% Terrestrial / 25% Alien Fauna
	_life.call("populate_station_life_and_sites", _rs_root, sampler, biome_id, station_id, hero_dict, geyser_excls, stats)
	var all_excls: Array = (_life.get("structure_exclusions") as Array).duplicate()

	# 4. 3-Tier Near/Mid/Far Karst/Tsingy/Termite/Coral/Volcanic Landforms, Travertine Waterfalls & Far Hypertrees
	var relief_grp := Node3D.new()
	relief_grp.name = "ThreeTierLandformsAndHorizon"
	_rs_root.add_child(relief_grp)
	RsLandforms.populate_3tier_landforms_and_horizon(relief_grp, sampler, biome_id, station_id, _mats, all_excls, h_eye, h_tgt, stats)

	# 5. All 30 Species x 5 Growth Stages (`seedling`..`veteran`) 1K-PBR Flora
	RsFlora.populate_station_flora(_rs_root, sampler, biome_id, station_id, _flora_protos, all_excls, geyser_recs, stats)

	# 6. Sync Crepuscular Shadow-Bounded Canopy God-Rays & Sky-Coupled Zero-Night-Glow Atmosphere
	_sync_atmosphere_from_host()

	last_stats = stats
	return stats


static func _find_unobstructed_hero_eye(world_root: Node3D, sampler: RefCounted, h_eye: Vector3, h_tgt: Vector3) -> Vector3:
	var bnode := world_root.get_node_or_null("Buckets")
	if bnode == null or sampler == null:
		return h_eye
	var occ: Dictionary = {}
	for ch: Node in bnode.get_children():
		if not (ch is MeshInstance3D):
			continue
		var mi := ch as MeshInstance3D
		if not mi.visible or not (mi.mesh is ArrayMesh) or mi.mesh.get_surface_count() == 0:
			continue
		var am := mi.mesh as ArrayMesh
		if am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr := am.surface_get_arrays(0)
		if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var step_v := maxi(1, int(V.size() / 16000))
		for vi: int in range(0, V.size(), step_v):
			var wp := mi.position + V[vi]
			if absf(wp.x - h_eye.x) > 85.0 or absf(wp.z - h_eye.z) > 85.0:
				continue
			var gh := float(sampler.call("terrain_h", wp.x, wp.z))
			if wp.y >= gh + 0.75 and wp.y <= gh + 24.0:
				occ[Vector2i(int(floor(wp.x / 3.0)), int(floor(wp.z / 3.0)))] = true
	if occ.is_empty():
		return h_eye

	var score_fn := func(ex: float, ez: float) -> int:
		var look2 := Vector2(h_tgt.x - ex, h_tgt.z - ez)
		var fd := look2.normalized() if look2.length() > 0.1 else Vector2(1.0, 0.0)
		var pts := [
			Vector3(ex, ez, 12.5),
			Vector3(ex + fd.x * 11.0, ez + fd.y * 11.0, 8.5),
			Vector3(ex + fd.x * 21.0, ez + fd.y * 21.0, 7.0),
		]
		var hits := 0
		for p3: Vector3 in pts:
			var cr := int(ceil(p3.z / 3.0))
			var c0 := Vector2i(int(floor(p3.x / 3.0)), int(floor(p3.y / 3.0)))
			for dz: int in range(-cr, cr + 1):
				for dx: int in range(-cr, cr + 1):
					var cell := c0 + Vector2i(dx, dz)
					if occ.has(cell):
						var wx_c := (float(cell.x) + 0.5) * 3.0
						var wz_c := (float(cell.y) + 0.5) * 3.0
						if Vector2(wx_c - p3.x, wz_c - p3.y).length() <= p3.z:
							hits += 1
		return hits

	var base_hits: int = int(score_fn.call(h_eye.x, h_eye.z))
	if base_hits == 0:
		return h_eye

	var bx: Vector4 = sampler.get("core_box")
	var eg0 := maxf(float(sampler.call("terrain_h", h_eye.x, h_eye.z)), float(sampler.call("water_h", h_eye.x, h_eye.z)))
	var agl_keep := clampf(h_eye.y - eg0, 4.5, 24.0)
	var best_eye := h_eye
	var best_hits := base_hits
	for si: int in range(1, 56):
		var a := float(si) * 2.39996
		var rr := lerpf(10.0, 58.0, sqrt(float(si) / 56.0))
		var cx_e := clampf(h_eye.x + cos(a) * rr, bx.x + 22.0, bx.z - 22.0)
		var cz_e := clampf(h_eye.z + sin(a) * rr, bx.y + 22.0, bx.w - 22.0)
		var h_cnt: int = int(score_fn.call(cx_e, cz_e))
		if h_cnt < best_hits:
			var eg_c := maxf(float(sampler.call("terrain_h", cx_e, cz_e)), float(sampler.call("water_h", cx_e, cz_e)))
			best_eye = Vector3(cx_e, eg_c + agl_keep, cz_e)
			best_hits = h_cnt
			if best_hits == 0:
				break
	return best_eye


func _upgrade_exported_world(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, h_eye: Vector3, h_tgt: Vector3) -> int:
	var upgraded := 0
	var look2 := Vector2(h_tgt.x - h_eye.x, h_tgt.z - h_eye.z)
	var f_dir := look2.normalized() if look2.length() > 0.1 else Vector2(1.0, 0.0)
	var lens_p0 := Vector2(h_eye.x, h_eye.z)
	var lens_p1 := lens_p0 + f_dir * 13.0
	var lens_p2 := lens_p0 + f_dir * 24.0
	var water_key := "water_turquoise"
	if biome_id == "ringisles" or (biome_id == "savage-hyperjungle" and station_id == "talon-bluff") or (biome_id == "throne" and station_id in ["geyser-spice-isle", "lava-delta"]):
		water_key = "water_atoll"
	elif (biome_id == "savage-hyperjungle" and station_id in ["flooded-varzea", "hook-ship-graveyard"]) or (biome_id == "swbay" and station_id == "fungoid-shore"):
		water_key = "water_blackwater"
	elif biome_id == "throne" and station_id in ["rift-vents", "caldera-rim", "ash-plume"]:
		water_key = "water_acid"

	var w_mat: Material = _mats.get(water_key)
	if w_mat != null:
		for wp_s: String in ["Water", "PageFrame/Water", "Ground/Water"]:
			var wn := world_root.get_node_or_null(wp_s)
			if wn is MeshInstance3D:
				(wn as MeshInstance3D).material_override = w_mat
				upgraded += 1
			elif wn != null:
				for wch: Node in wn.get_children():
					if wch is MeshInstance3D:
						var wmi := wch as MeshInstance3D
						var wkm: Dictionary = wmi.get_meta("krator", {}) if wmi.has_meta("krator") else {}
						var wkind := str(wkm.get("kind", ""))
						# Keep KWater's bank-feathered `flow`, vertical `fall`+`_plunge`, and bed-surf `open` coastal shaders intact;
						# upgrade flat water sheets, `still` ponds/paddies/lakes, varzea floodplains, and acid crater lakes to raindrop-rippled `w_mat`!
						if wkind in ["flow", "fall"] or wmi.name.ends_with("_plunge"):
							continue
						if wkind == "open" and bool(wkm.get("bed", false)) and water_key != "water_acid" and station_id not in ["flooded-varzea", "hook-ship-graveyard", "fungoid-shore"]:
							continue
						wmi.material_override = w_mat
						upgraded += 1

	if _blossom_3d_mesh == null:
		_blossom_3d_mesh = RsLandforms.build_cupped_blossom_mesh()
	if _dome_sprig_mesh == null:
		var B_sp := RsFlora.TbFlora._new_buf()
		RsFlora._add_dome_leaf_cluster(B_sp, Vector3.ZERO, 1.0, 0.62, Color.WHITE, 137)
		_dome_sprig_mesh = ArrayMesh.new()
		RsFlora.TbFlora._buf_to_surface(_dome_sprig_mesh, B_sp, _mats["foliage_baobab"])

	var item_mmis: Array[MultiMeshInstance3D] = []
	var culled_trunks: Array[Vector3] = []
	var lt_sprig_xfs: Array[Transform3D] = []

	for grp_nm: String in ["Buckets", "Items"]:
		var gnode := world_root.get_node_or_null(grp_nm)
		if gnode == null:
			continue
		for ch: Node in gnode.get_children():
			if ch is MeshInstance3D:
				var mi := ch as MeshInstance3D
				var bmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
				var lbl := (str(bmeta.get("label", "")) + " " + str(bmeta.get("id", "")) + " " + mi.name).to_lower()
				if lbl.contains("stalker") or lbl.contains("hub 01") or lbl.contains("hub_01") or lbl.contains("hub01"):
					mi.visible = false
					continue
				# Replace any legacy exported floating ice blocks on `geyser/ice` with our grounded glacier snowfield + blue-ice cave portal!
				if biome_id == "geyser" and station_id == "ice" and (lbl.contains("ice") or lbl.contains("boulder") or lbl.contains("cave")):
					mi.visible = false
					continue
				_strip_residual_emission(mi)
				if lbl.contains("karst") or lbl.contains("tsingy") or lbl.contains("limestone") or lbl.contains("feng"):
					mi.material_override = _mats["karst_limestone"]
					upgraded += 1
				elif lbl.contains("skarn") or lbl.contains("marble"):
					mi.material_override = _mats["skarn_marble"]
					upgraded += 1
				elif lbl.contains("sinter") or lbl.contains("travertine") or lbl.contains("tufa") or lbl.contains("geyserite"):
					mi.material_override = _mats["travertine_sinter"]
					upgraded += 1
				elif lbl.contains("throne/bark7") or lbl.contains("mangrove bark"):
					mi.material_override = _mats["bark_banyan"]
					_anchor_and_foliate_exported_mangroves(mi, sampler, lt_sprig_xfs, false)
					upgraded += 1
				elif biome_id in ["ringisles", "nwbay", "swbay", "throne"] and (lbl.contains("throne/bark3") or lbl.contains("throne/bark8") or lbl.contains("ringisles/bark3") or lbl.contains("ringisles/bark4")):
					if _is_untextured_white_geom(mi):
						mi.material_override = _mats["bark_banyan"]
						upgraded += 1
					_anchor_and_foliate_exported_mangroves(mi, sampler, lt_sprig_xfs, true)
				elif _is_untextured_white_geom(mi):
					mi.material_override = _fallback_pbr_for_label(lbl, biome_id)
					upgraded += 1
			elif ch is MultiMeshInstance3D:
				var mmi := ch as MultiMeshInstance3D
				var mmeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
				var mlbl := (str(mmeta.get("label", "")) + " " + str(mmeta.get("id", "")) + " " + mmi.name).to_lower()
				if mlbl.contains("stalker") or mlbl.contains("hub 01") or mlbl.contains("hub_01") or mlbl.contains("hub01"):
					mmi.visible = false
					continue
				# Upgrade aerial `lotus-trumpet fringe` (which exported `card.lotus` with a solid lily-pad background!)
				# and flat `orchidbloom` vector cards to sculpted 3D multi-petal blossoms (`0` square borders!).
				if mlbl.contains("lotus-trumpet fringe") or mlbl.contains("nwbay/lotus") or mlbl.contains("orchidbloom") or mlbl.contains("stone orchid flowers"):
					mmi.material_override = _mats["exported_blossom_3d"]
					if mmi.multimesh != null and mmi.multimesh.mesh != null:
						mmi.multimesh.mesh = _blossom_3d_mesh
					upgraded += 1
				elif mlbl.contains("nwbay/cup"):
					mmi.material_override = _mats["exported_cup_petal"]
					upgraded += 1
				elif _is_untextured_white_mmi(mmi):
					mmi.material_override = _fallback_pbr_for_label(mlbl, biome_id)
					upgraded += 1
				item_mmis.append(mmi)
			elif ch is Node3D:
				var nm_l := ch.name.to_lower()
				if nm_l.contains("stalker") or nm_l.contains("hub01"):
					(ch as Node3D).visible = false
				else:
					_strip_residual_emission(ch)

	# Pass 1 over Items: cull blocking foreground trunks inside camera lens corridor & record their XY canopy radii;
	# also dress bare lateral boughs of remaining `lotustrumpet` trees with lush 3D dome foliage!
	for mmi_t: MultiMeshInstance3D in item_mmis:
		var mm_t := mmi_t.multimesh
		if mm_t == null or mm_t.mesh == null or mm_t.instance_count <= 0 or sampler == null:
			continue
		var mmeta_t: Dictionary = mmi_t.get_meta("krator", {}) if mmi_t.has_meta("krator") else {}
		var mlbl_t := (str(mmeta_t.get("label", "")) + " " + str(mmeta_t.get("id", "")) + " " + mmi_t.name).to_lower()
		var aabb_t := mm_t.mesh.get_aabb()
		var mesh_h := aabb_t.size.y
		var mesh_rxz := maxf(aabb_t.size.x, aabb_t.size.z) * 0.5
		var is_trunk_kind := mlbl_t.contains(":bark") or mlbl_t.contains(":root") or mlbl_t.contains(":trumpet") or mlbl_t.contains("trunk") or mesh_h > 2.2
		if not is_trunk_kind:
			continue

		var is_lt_bark := mlbl_t.contains("lotustrumpet") and mlbl_t.contains("bark")
		var lt_tips: Array[Vector3] = []
		if is_lt_bark and mm_t.mesh is ArrayMesh and (mm_t.mesh as ArrayMesh).get_surface_count() > 0:
			var lt_arr := (mm_t.mesh as ArrayMesh).surface_get_arrays(0)
			if lt_arr.size() > Mesh.ARRAY_VERTEX and lt_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				lt_tips = _extract_lateral_branch_foliage_anchors(lt_arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)

		for ii: int in mm_t.instance_count:
			var xf := mm_t.get_instance_transform(ii)
			var sc_y := xf.basis.y.length()
			if sc_y < 1e-4:
				continue
			var p := mmi_t.position + xf.origin
			var p2 := Vector2(p.x, p.z)
			var cull_inst := false
			if biome_id == "geyser" and p.y > float(sampler.call("terrain_h", p.x, p.z)) + 20.0:
				cull_inst = true
			elif mesh_h * sc_y > 1.8:
				if p2.distance_to(lens_p0) < 13.0 or p2.distance_to(lens_p1) < 8.5 or p2.distance_to(lens_p2) < 7.0:
					cull_inst = true
			if cull_inst:
				var cr := clampf(mesh_rxz * maxf(xf.basis.x.length(), xf.basis.z.length()) + 4.5, 10.5, 24.0)
				culled_trunks.append(Vector3(p.x, p.z, cr))
				mm_t.set_instance_transform(ii, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), xf.origin))
			elif not lt_tips.is_empty():
				for anc: Vector3 in lt_tips:
					var wp_tip := mmi_t.position + (xf * Vector3(anc.x, anc.y, anc.z))
					var pad_sc := clampf(sc_y * 2.85, 1.8, 3.8)
					var yaw_t := atan2(anc.z, anc.x)
					var b_pad := Basis(Vector3.UP, yaw_t).scaled(Vector3(pad_sc, pad_sc * 0.85, pad_sc))
					lt_sprig_xfs.append(Transform3D(b_pad, wp_tip))

	# Pass 2 over Items: cull ANY elevated aerial blossom/tendril/vine/epiphyte/leaf inside the camera lens corridor,
	# attached to a culled foreground trunk, OR mid-air lianas/rods floating over open lagoon water above mangrove arms!
	if sampler != null:
		for mmi_a: MultiMeshInstance3D in item_mmis:
			var mm_a := mmi_a.multimesh
			if mm_a == null or mm_a.mesh == null or mm_a.instance_count <= 0:
				continue
			var mmeta_a: Dictionary = mmi_a.get_meta("krator", {}) if mmi_a.has_meta("krator") else {}
			var mlbl_a := (str(mmeta_a.get("label", "")) + " " + str(mmeta_a.get("id", "")) + " " + mmi_a.name).to_lower()
			var is_lagoon_vine_or_rod := mlbl_a.contains("liana") or mlbl_a.contains("/drape") or mlbl_a.contains("/rod")
			for ii2: int in mm_a.instance_count:
				var xf2 := mm_a.get_instance_transform(ii2)
				if xf2.basis.y.length_squared() < 1e-6:
					continue
				var pa := mmi_a.position + xf2.origin
				var gh_a := float(sampler.call("terrain_h", pa.x, pa.z))
				var wh_a := float(sampler.call("water_h", pa.x, pa.z))
				var cull_a := false
				if biome_id == "geyser" and pa.y > gh_a + 20.0:
					cull_a = true
				elif is_lagoon_vine_or_rod and gh_a < wh_a + 0.35 and pa.y > wh_a + 2.4:
					cull_a = true
				elif pa.y > gh_a + 1.15:
					var pa2 := Vector2(pa.x, pa.z)
					if pa2.distance_to(lens_p0) < 14.5 or pa2.distance_to(lens_p1) < 10.0 or pa2.distance_to(lens_p2) < 8.5:
						cull_a = true
					else:
						for ct: Vector3 in culled_trunks:
							if pa2.distance_to(Vector2(ct.x, ct.y)) < ct.z:
								cull_a = true
								break
				if cull_a:
					mm_a.set_instance_transform(ii2, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), xf2.origin))

	if not lt_sprig_xfs.is_empty() and _rs_root != null:
		var lt_mm := MultiMesh.new()
		lt_mm.transform_format = MultiMesh.TRANSFORM_3D
		lt_mm.mesh = _dome_sprig_mesh
		lt_mm.instance_count = lt_sprig_xfs.size()
		for li: int in lt_sprig_xfs.size():
			lt_mm.set_instance_transform(li, lt_sprig_xfs[li])
		var lt_mmi := MultiMeshInstance3D.new()
		lt_mmi.name = "LotusTrumpetLateralBoughCanopy"
		lt_mmi.multimesh = lt_mm
		lt_mmi.material_override = _mats["foliage_baobab"]
		lt_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_rs_root.add_child(lt_mmi)

	return upgraded


static func _extract_lateral_branch_foliage_anchors(V: PackedVector3Array) -> Array[Vector3]:
	var anchors: Array[Vector3] = []
	if V.is_empty():
		return anchors
	var max_y := -1e9
	var max_r := 0.0
	for v: Vector3 in V:
		if v.y > max_y:
			max_y = v.y
		var r := Vector2(v.x, v.z).length()
		if r > max_r:
			max_r = r
	if max_y < 4.0 or max_r < 2.2:
		return anchors
	var best_tip: Array[Vector3] = []
	var best_r: Array[float] = []
	best_tip.resize(12)
	best_r.resize(12)
	for bi: int in range(12):
		best_tip[bi] = Vector3.ZERO
		best_r[bi] = 0.0
	for v2: Vector3 in V:
		if v2.y < max_y * 0.28 or v2.y > max_y * 0.90:
			continue
		var r2 := Vector2(v2.x, v2.z).length()
		if r2 < max_r * 0.36:
			continue
		var ang := fposmod(atan2(v2.z, v2.x), TAU)
		var sec := clampi(int(floor(ang / TAU * 12.0)), 0, 11)
		if r2 > best_r[sec]:
			best_r[sec] = r2
			best_tip[sec] = v2
	for s_i: int in range(12):
		if best_r[s_i] > max_r * 0.36:
			var tip_v := best_tip[s_i]
			anchors.append(tip_v)
			anchors.append(Vector3(tip_v.x * 0.64, tip_v.y * 0.96, tip_v.z * 0.64))
	return anchors


func _anchor_and_foliate_exported_mangroves(mi: MeshInstance3D, sampler: RefCounted, sprig_xfs: Array[Transform3D], lagoon_only: bool = false) -> void:
	## Grounds exported mangroves (`throne/bark7` AND coastal lagoon `throne/bark3` / `bark8` on `ringisles/windward-spice-bay`,
	## whose central trunks & prop-root tips stop `0.6–2.4 m` above the lagoon bed!) with tapered fluted central root-hearts
	## plus arched buttress stilt roots plunging into the mud, and foliates bare upper limb joints.
	if mi == null or sampler == null or _rs_root == null or not (mi.mesh is ArrayMesh) or (mi.mesh as ArrayMesh).get_surface_count() == 0:
		return
	var arr := (mi.mesh as ArrayMesh).surface_get_arrays(0)
	if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bole_cells: Dictionary = {}
	var tip_cells: Dictionary = {}
	var limb_cells: Dictionary = {}
	var step_v := maxi(1, int(V.size() / 32000))
	for vi: int in range(0, V.size(), step_v):
		var wp := mi.position + V[vi]
		var gh := float(sampler.call("terrain_h", wp.x, wp.z))
		var wh := float(sampler.call("water_h", wp.x, wp.z))
		if lagoon_only and gh > wh + 0.95:
			continue
		var surf_y := maxf(gh, wh)
		var h_above := wp.y - surf_y
		if h_above >= 1.15 and h_above <= 4.4:
			var ck := Vector2i(int(floor(wp.x / 3.4)), int(floor(wp.z / 3.4)))
			var rec: Vector4 = bole_cells.get(ck, Vector4.ZERO)
			bole_cells[ck] = Vector4(rec.x + wp.x, rec.y + wp.y, rec.z + wp.z, rec.w + 1.0)
		elif h_above >= 0.15 and h_above < 1.15 and gh <= wh + 0.45:
			var tk := Vector2i(int(floor(wp.x / 1.1)), int(floor(wp.z / 1.1)))
			if not tip_cells.has(tk) or wp.y < (tip_cells[tk] as Vector3).y:
				tip_cells[tk] = wp
		elif h_above > 4.6 and h_above <= 12.5 and not lagoon_only:
			var lk := Vector2i(int(floor(wp.x / 4.5)), int(floor(wp.z / 4.5)))
			if not limb_cells.has(lk):
				limb_cells[lk] = wp

	var B_root := RsFlora.TbFlora._new_buf()
	for ck_v: Variant in bole_cells.keys():
		var rec2: Vector4 = bole_cells[ck_v]
		if rec2.w < 6.0:
			continue
		var cx := rec2.x / rec2.w
		var cy := rec2.y / rec2.w
		var cz := rec2.z / rec2.w
		var gh_c := float(sampler.call("terrain_h", cx, cz))
		var pts: Array[Vector3] = [
			Vector3(cx, gh_c - 1.05, cz),
			Vector3(cx, gh_c + 0.35, cz),
			Vector3(cx, cy + 0.95, cz),
		]
		RsFlora.TbFlora._add_tube(B_root, pts, [0.84, 0.62, 0.46], 8, Color(0.50, 0.44, 0.36), Color(0.80, 0.74, 0.66), 6, 0.22, false)
		for ri_p: int in 4:
			var ang_p := float(ri_p) * (TAU * 0.25) + fposmod(cx * 0.31 + cz * 0.17, TAU)
			var dx_p := cos(ang_p)
			var dz_p := sin(ang_p)
			var prop_pts: Array[Vector3] = [
				Vector3(cx + dx_p * 0.28, cy + 0.35, cz + dz_p * 0.28),
				Vector3(cx + dx_p * 1.15, (cy + gh_c) * 0.50 + 0.25, cz + dz_p * 1.15),
				Vector3(cx + dx_p * 1.75, gh_c - 0.95, cz + dz_p * 1.75),
			]
			RsFlora.TbFlora._add_tube(B_root, prop_pts, [0.20, 0.15, 0.11], 6, Color(0.56, 0.50, 0.42), Color(0.76, 0.70, 0.62), 0, 0.0, false)

	# Extend any hovering prop-root tips (`0.15..1.15 m` above water) straight down into the lagoon seabed!
	for tk_v: Variant in tip_cells.keys():
		var tp: Vector3 = tip_cells[tk_v]
		var gh_t := float(sampler.call("terrain_h", tp.x, tp.z))
		RsFlora.TbFlora._add_tube(B_root, [Vector3(tp.x, tp.y + 0.22, tp.z), Vector3(tp.x, gh_t - 0.85, tp.z)],
			[0.09, 0.07], 5, Color(0.52, 0.46, 0.38), Color(0.72, 0.66, 0.58), 0, 0.0, false)

	if not (B_root["v"] as PackedVector3Array).is_empty():
		var am_r := ArrayMesh.new()
		RsFlora.TbFlora._buf_to_surface(am_r, B_root, _mats["bark_banyan"])
		var r_mi := MeshInstance3D.new()
		r_mi.name = "MangroveGroundedRootHearts"
		r_mi.mesh = am_r
		_rs_root.add_child(r_mi)

	var l_idx := 0
	for lk_v: Variant in limb_cells.keys():
		var lp: Vector3 = limb_cells[lk_v]
		if (l_idx % 2) == 0:
			var sc_p := 2.15 + float(l_idx % 3) * 0.35
			var b_p := Basis(Vector3.UP, float(l_idx) * 1.7).scaled(Vector3(sc_p, sc_p * 0.78, sc_p))
			sprig_xfs.append(Transform3D(b_p, lp))
		l_idx += 1


static func _is_untextured_white_mat(m: Material) -> bool:
	if m == null:
		return false
	if m is ShaderMaterial:
		var shm := m as ShaderMaterial
		var has_a: Variant = shm.get_shader_parameter("has_albedo")
		var alb_t: Variant = shm.get_shader_parameter("albedo_tex")
		if has_a == false or alb_t == null:
			return true
	if m is StandardMaterial3D:
		var sm := m as StandardMaterial3D
		if sm.albedo_texture == null and not sm.vertex_color_use_as_albedo:
			var c := sm.albedo_color
			return (c.r + c.g + c.b) > 2.25 and absf(c.r - c.b) < 0.15
	return false


static func _is_untextured_white_geom(mi: MeshInstance3D) -> bool:
	if mi.material_override != null:
		return _is_untextured_white_mat(mi.material_override)
	if mi.mesh != null and mi.mesh.get_surface_count() > 0:
		return _is_untextured_white_mat(mi.mesh.surface_get_material(0))
	return false


static func _is_untextured_white_mmi(mmi: MultiMeshInstance3D) -> bool:
	if mmi.multimesh != null and mmi.multimesh.use_colors:
		return false
	if mmi.material_override != null:
		return _is_untextured_white_mat(mmi.material_override)
	if mmi.multimesh != null and mmi.multimesh.mesh != null and mmi.multimesh.mesh.get_surface_count() > 0:
		return _is_untextured_white_mat(mmi.multimesh.mesh.surface_get_material(0))
	return false


func _fallback_pbr_for_label(lbl: String, biome_id: String) -> Material:
	if lbl.contains("lobe") or lbl.contains("shrub") or lbl.contains("bush") or lbl.contains("moss") or lbl.contains("cushion") or lbl.contains("yareta"):
		return _mats["karst_moss_cap"]
	if lbl.contains("wood") or lbl.contains("bark") or lbl.contains("stem") or lbl.contains("rod") or lbl.contains("trunk") or lbl.contains("fence") or lbl.contains("tower") or lbl.contains("hut") or lbl.contains("pier") or lbl.contains("jetty"):
		return _mats["bark_banyan"]
	if lbl.contains("bloom") or lbl.contains("flower") or lbl.contains("fruit") or lbl.contains("pod") or lbl.contains("pandan"):
		return _mats["baobab_pod"]
	if lbl.contains("fung") or lbl.contains("mushroom") or lbl.contains("cap") or lbl.contains("jelly"):
		return _mats["captree_cap"]
	if biome_id in ["throne", "geyser"]:
		return _mats["geyserite_cone"] if biome_id == "geyser" else _mats["tibasalt"]
	if biome_id in ["ringisles", "swbay"]:
		return _mats["coquina_reef"]
	return _mats["karst_limestone"]


static func _strip_residual_emission(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.material_override is StandardMaterial3D:
			(mi.material_override as StandardMaterial3D).emission_enabled = false
			(mi.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
		if mi.mesh != null:
			for si: int in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					(m as StandardMaterial3D).emission_enabled = false
					(m as StandardMaterial3D).emission_energy_multiplier = 0.0
	for ch: Node in node.get_children():
		_strip_residual_emission(ch)


func _sync_atmosphere_from_host() -> void:
	var host_p := get_parent()
	if host_p == null:
		return
	var sky_v: Variant = host_p.get("sky")
	if not (sky_v is Object):
		return
	var sky_o := sky_v as Object
	var hr := float(sky_o.get("hour")) if sky_o.get("hour") != null else 10.6
	var night_k := maxf(smoothstep(17.4, 20.2, hr), 1.0 - smoothstep(4.6, 7.3, hr))
	var sun_dir := Vector3(0.45, 0.78, 0.43)
	if sky_o.get("sun") is DirectionalLight3D:
		var sun_l := sky_o.get("sun") as DirectionalLight3D
		sun_dir = sun_l.global_transform.basis.z.normalized()
		sun_l.directional_shadow_max_distance = maxf(sun_l.directional_shadow_max_distance, 320.0)
		sun_l.light_volumetric_fog_energy = 0.42
	if sky_o.get("shine") is DirectionalLight3D:
		var shine_l := sky_o.get("shine") as DirectionalLight3D
		shine_l.light_volumetric_fog_energy = 0.0
	RsLandforms.update_materials_time_of_day(_mats, night_k, sun_dir)
	if sky_o.get("env") is Environment:
		_sync_rs_env(sky_o.get("env") as Environment, _active_biome, _active_station, night_k)


static func _sync_rs_env(env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var haze_col := Color(0.72, 0.82, 0.78)
	var dens := 0.00028
	var vol_dens := 0.0014

	match biome_id:
		"savage-hyperjungle", "northern-hyperjungle":
			# 1.88-1.93 atm warm humid jungle canopy crepuscular God-Ray scatter (crisp foreground trunks, zero washout!)
			haze_col = Color(0.74, 0.83, 0.73)
			dens = 0.00032
			vol_dens = 0.0018
		"k-guilin", "nwbay":
			# Tropical tower-karst & jade sea-stack mist (deep midground contrast, subtle far fenglin perspective)
			haze_col = Color(0.72, 0.83, 0.82)
			dens = 0.00026
			vol_dens = 0.0013
		"swbay":
			haze_col = Color(0.74, 0.81, 0.76)
			dens = 0.00030
			vol_dens = 0.0015
		"ringisles":
			haze_col = Color(0.70, 0.83, 0.88)
			dens = 0.00024
			vol_dens = 0.0011
		"throne":
			# Barometric pressure transect from `1.93 atm` shore up to `0.41 atm` `+10.9 km` stratospheric caldera!
			match station_id:
				"caldera-rim":
					haze_col = Color(0.60, 0.74, 0.94)
					dens = 0.00009
					vol_dens = 0.0003
				"rift-vents":
					haze_col = Color(0.72, 0.78, 0.84)
					dens = 0.00018
					vol_dens = 0.0008
				"elfin-cloud":
					haze_col = Color(0.78, 0.83, 0.88)
					dens = 0.00042
					vol_dens = 0.0022
				"ash-plume":
					haze_col = Color(0.80, 0.74, 0.62)
					dens = 0.00036
					vol_dens = 0.0018
				_:
					haze_col = Color(0.72, 0.82, 0.84)
					dens = 0.00026
					vol_dens = 0.0014
		"geyser":
			match station_id:
				"ice":
					haze_col = Color(0.72, 0.82, 0.94)
					dens = 0.00016
					vol_dens = 0.0007
				"puna", "basin":
					haze_col = Color(0.74, 0.81, 0.88)
					dens = 0.00022
					vol_dens = 0.0011
				"corona":
					haze_col = Color(0.78, 0.83, 0.78)
					dens = 0.00034
					vol_dens = 0.0018
				_:
					haze_col = Color(0.76, 0.83, 0.81)
					dens = 0.00028
					vol_dens = 0.0014

	env.glow_bloom = 0.0
	env.glow_intensity = 0.18
	env.glow_hdr_threshold = 1.50
	env.glow_hdr_luminance_cap = 5.5

	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.025, 0.035, 0.055), night_k)
	env.fog_light_energy = lerpf(0.58, 0.03, night_k)
	env.fog_sun_scatter = lerpf(0.035, 0.0, night_k)
	env.fog_density = lerpf(dens, dens * 0.30, night_k)
	env.fog_aerial_perspective = lerpf(0.08, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.08, 0.0, night_k)

	# Mav's-Refuge shadow-bounded crepuscular canopy God-Rays by day; completely disabled at night (`0` froxel cutouts, `0` glow)!
	if night_k > 0.72:
		env.volumetric_fog_enabled = false
		env.volumetric_fog_density = 0.0
	else:
		env.volumetric_fog_enabled = true
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_anisotropy = 0.18
		env.volumetric_fog_ambient_inject = 0.0
		env.volumetric_fog_sky_affect = 0.08
		env.volumetric_fog_density = lerpf(vol_dens, 0.0, night_k)
		env.volumetric_fog_albedo = haze_col
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
