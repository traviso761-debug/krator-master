extends Node3D
## ARID EAST (SE DESERT / BOWL, E BADLANDS & EAST ABYSS) FULL GODOT ELABORATION & PUNCH-UP
## (`godot/arid_east/ae_region_look.gd`).
##
## Orchestrates all 19 high-res (`2.0 m`) walkable stations across:
##   1. `bowl-sedesert` (8 stations: `oasis`, `abyss-cataract`, `bowl`, `jabal-solta`, `erg-kaluts`,
##      `mantis`, `parabola-apron`, `steppe`) — layers 3-tier 1K-PBR Kalut yardangs, crescentic
##      barchan & 4-arm star dunes, buckled salt-thrust polygons, 7 new 5-stage desert species,
##      ~90%-terrestrial desert fauna, insolation-coupled heat shimmer/mirage, and 3D swirling
##      sand devils onto the Bowl corridor!
##   2. `ebadlands` (6 stations: `hoodoos`, `waste`, `slot-escarpment`, `canyons`, `montane`,
##      `tundra`) — polychrome Chinle toadstool hoodoos, Danakil sulfur chimneys & acid pools,
##      First Step slot canyon + Navajo slickrock domes + Yuni qanat/sabil, Grand Staircase Zion
##      Narrows + 8-bay rock-cut Yuni cliff colonnade + hanging gardens, montane ponderosa/aspen +
##      magenta fireweed burn scar, and valley glacier snout 1K blue-ice cave portal + 5,000-yr
##      strip-bark bristlecones, with ~90%-terrestrial fauna!
##   3. `eastabyss` (5 stations: `chasm`, `delta-sabkha`, `lakes`, `savanna-belt`, `bench`) —
##      `1.96-2.15 atm` dense-air Palaeozoic coal-swamp (`60-100 m` Lepidodendron scale-trees,
##      Sigillaria seal-trees, cordaites, Calamites, Girder Ruin), braided terminal delta + hot
##      naphtha seeps, crimson archaeal brine lakes + rose-halite evaporite strands, floor savanna
##      (`1-3` tier cork-bark umbrella trees, `5-14 m` clay-ant spires, purple `vain` burns), and
##      fixed `360 m` caprock scarp `bench` (`Pleuromeia` stub-lycopsids), with a strict ~50/50
##      terrestrial + dense-air alien fauna guild!
##
## Strictly enforces sky-coupled atmosphere with zero night glow (`volumetric_fog_emission_energy = 0.0`,
## sand devils & shimmer completely off at night), `0` Stalker mechs, and `0` English signage.

const AeLandforms := preload("res://arid_east/ae_landforms_and_fx.gd")
const AeFlora := preload("res://arid_east/ae_flora.gd")
const AeFaunaSites := preload("res://arid_east/ae_fauna_and_sites.gd")
const BcRegionLook := preload("res://catch_twins_bowl/bc_region_look.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

const HANDLED_BIOMES := ["bowl-sedesert", "ebadlands", "eastabyss"]

var _tex_cache: Dictionary = {}
var _assets_ready := false
var _flora_protos: Dictionary = {}
var _flora_mats: Dictionary = {}
var _landform_mats: Dictionary = {}
var _life: RefCounted = null
var _ae_root: Node3D = null
var _shimmer_fx: Node3D = null
var _sand_devils: Array = []
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _clock := 0.0
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id in HANDLED_BIOMES


func _ready() -> void:
	_ae_root = Node3D.new()
	_ae_root.name = "AridEastElaborationPass"
	add_child(_ae_root)
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	_shimmer_fx = null
	_sand_devils.clear()
	if _life != null:
		_life.call("clear_all")
	if _ae_root != null:
		for ch: Node in _ae_root.get_children():
			_ae_root.remove_child(ch)
			ch.free()
		_ae_root.visible = false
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
	if _ae_root == null or not _ae_root.visible:
		return
	var dt := clampf(delta, 0.0, 0.1)
	_clock += dt
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	if _life != null:
		_life.call("step", dt, _active_sampler, cam_pos)

	var host_p := get_parent()
	var sun_node: DirectionalLight3D = null
	var hr := 15.2
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			if (sky_v as Object).get("hour") != null:
				hr = float((sky_v as Object).get("hour"))
			if (sky_v as Object).get("sun") is DirectionalLight3D:
				sun_node = (sky_v as Object).get("sun") as DirectionalLight3D
			if (sky_v as Object).get("env") is Environment:
				var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
				_sync_ae_env((sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)
				# Instant night shutoff on heat shimmer quad so clock jumps to night never linger!
				if _shimmer_fx != null and is_instance_valid(_shimmer_fx) and night_k > 0.85:
					_shimmer_fx.set("current_boil", 0.0)
					_shimmer_fx.set("current_mirage", 0.0)
					var q_v: Variant = _shimmer_fx.get("quad")
					if q_v is MeshInstance3D:
						(q_v as MeshInstance3D).visible = false

	AeLandforms.tick_sand_devils(_sand_devils, _active_sampler, sun_node, hr, _clock)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	if not _assets_ready:
		_assets_ready = true
		_flora_mats = AeFlora.build_all_prototypes(_flora_protos, repo, _tex_cache)
		var tf := Callable(self, "_tex")
		_landform_mats["kalut_silt"] = OhFauna.make_pbr(lib_dir + "rock.yardang.silt", tf, Color(0.86, 0.72, 0.56), 0.84, 0.0, Vector3(0.14, 0.14, 0.14), true)
		_landform_mats["dune_sand"] = OhFauna.make_pbr(lib_dir + "ground.sand.dune", tf, Color(0.90, 0.74, 0.52), 0.86, 0.0, Vector3(0.22, 0.22, 0.22), true)
		_landform_mats["halite_crust"] = OhFauna.make_pbr(lib_dir + "ground.salt", tf, Color(0.94, 0.84, 0.80), 0.58, 0.04, Vector3(0.26, 0.26, 0.26), true)
		_landform_mats["red_sandstone"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.bedded.red", tf, Color(0.88, 0.54, 0.38), 0.82, 0.0, Vector3(0.14, 0.14, 0.14), true)
		_landform_mats["navajo_sandstone"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.navajo", tf, Color(0.90, 0.60, 0.42), 0.80, 0.0, Vector3(0.15, 0.15, 0.15), true)
		_landform_mats["chinle_marl"] = OhFauna.make_pbr(lib_dir + "rock.badland.bedded", tf, Color(0.84, 0.58, 0.50), 0.84, 0.0, Vector3(0.16, 0.16, 0.16), true)
		_landform_mats["varnish_cap"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.varnish", tf, Color(0.38, 0.30, 0.28), 0.60, 0.06, Vector3(0.22, 0.22, 0.22), true)
		_landform_mats["desert_reg"] = OhFauna.make_pbr(lib_dir + "ground.pavement.desert", tf, Color(0.72, 0.58, 0.46), 0.86, 0.0, Vector3(0.24, 0.24, 0.24), true)
		_landform_mats["granite_tor"] = OhFauna.make_pbr(lib_dir + "rock.granite.tor", tf, Color(0.76, 0.72, 0.68), 0.80, 0.02, Vector3(0.16, 0.16, 0.16), true)
		_landform_mats["sulfur_crust"] = OhFauna.make_pbr(lib_dir + "ground.sulfur.crust", tf, Color(0.94, 0.84, 0.26), 0.66, 0.02, Vector3(0.28, 0.28, 0.28), true)
		_landform_mats["ancient_steel"] = OhFauna.make_pbr(lib_dir + "metal.bronze", tf, Color(0.36, 0.30, 0.26), 0.56, 0.78, Vector3(0.55, 0.55, 0.55), true)

		var gnamma_w := StandardMaterial3D.new()
		gnamma_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gnamma_w.albedo_color = Color(0.18, 0.46, 0.52, 0.86)
		gnamma_w.roughness = 0.05
		gnamma_w.metallic = 0.08
		gnamma_w.emission_enabled = false
		_landform_mats["gnamma_water"] = gnamma_w

	if _life == null:
		_life = AeFaunaSites.new()
	_life.call("ensure_materials", lib_dir, Callable(self, "_tex"))


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS
# ==============================================================================

static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if biome_id == "bowl-sedesert":
		return BcRegionLook.curated_hero_override(biome_id, station_id, sampler)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 44.0
	var ez := cz + 44.0
	var tx := cx
	var tz := cz
	var eh := 8.2
	var th := 3.8

	if biome_id == "ebadlands":
		match station_id:
			"hoodoos":
				ex = -1382.0; ez = 724.0; eh = 8.4
				tx = -1445.0; tz = 658.0; th = 4.5
			"waste":
				ex = -1515.0; ez = -1485.0; eh = 7.4
				tx = -1435.0; tz = -1420.0; th = 3.2
			"slot-escarpment":
				ex = 1436.0; ez = -624.0; eh = 7.2
				tx = 1548.0; tz = -654.0; th = 5.5
			"canyons":
				# Eye-level on the dry Grand Staircase canyon floor looking directly across at the 8-bay rock-cut Yuni pointed-arch cliff colonnade, maidenhair hanging gardens & 115 m desert-varnished Navajo sandstone wall!
				ex = 224.0; ez = 36.0; eh = 5.2
				tx = 266.0; tz = 58.0; th = 3.4
			"montane":
				ex = 66.0; ez = -714.0; eh = 8.2
				tx = -8.0; tz = -772.0; th = 5.2
			"tundra":
				# Look ENE past 5,000-yr bristlecones & moraine directly into the wide-open scalloped blue-ice GlacierSnoutAblationPortal embedded in the eastern snowfield!
				ex = 874.0; ez = 174.0; eh = 5.8
				tx = 938.0; tz = 146.0; th = 4.2
	elif biome_id == "eastabyss":
		match station_id:
			"chasm":
				ex = 2504.0; ez = -358.0; eh = 9.2
				tx = 2558.0; tz = -422.0; th = 22.0
			"delta-sabkha":
				# Standing on the dry braided delta sabkha looking WSW across the hot-brine naphtha condenser, totora dock & Calamophyton palms onto crimson archaeal brine!
				ex = 962.0; ez = 438.0; eh = 7.2
				tx = 868.0; tz = 356.0; th = 2.2
			"lakes":
				# Standing right on the open white-aragonite / rose-halite strand beach clear of shoreline trunks looking ENE across shore fauna & crimson archaeal brine!
				ex = -199.0; ez = -34.0; eh = 4.8
				tx = -134.0; tz = -96.0; th = 1.6
			"savanna-belt":
				ex = 486.0; ez = -238.0; eh = 6.6
				tx = 548.0; tz = -226.0; th = 5.2
			"bench":
				ex = -832.0; ez = -58.0; eh = 8.2
				tx = -908.0; tz = -124.0; th = 14.0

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
	if biome_id == "ebadlands" and station_id == "tundra":
		var ey := float(sampler.call("terrain_h", 910.0, 158.0))
		var ty := float(sampler.call("terrain_h", 938.0, 146.0))
		out.append({
			"label": "Valley Glacier Blue-Ice Cave Snout Portal",
			"eye": Vector3(910.0, ey + 3.6, 158.0),
			"target": Vector3(938.0, ty + 3.8, 146.0),
		})
	elif biome_id == "ebadlands" and station_id == "slot-escarpment":
		var ey2 := float(sampler.call("terrain_h", 1442.0, -622.0))
		var ty2 := float(sampler.call("terrain_h", 1468.0, -636.0))
		out.append({
			"label": "Yuni Qanat Mother-Wells & Vaulted Sabil Cistern",
			"eye": Vector3(1442.0, ey2 + 4.5, -622.0),
			"target": Vector3(1468.0, ty2 + 2.2, -636.0),
		})
	elif biome_id == "eastabyss" and station_id == "chasm":
		var ey3 := float(sampler.call("terrain_h", 2245.0, -135.0))
		var ty3 := float(sampler.call("terrain_h", 2335.0, -180.0))
		out.append({
			"label": "100 m Skyscale Lepidodendron Coal-Swamp Cathedral",
			"eye": Vector3(2245.0, ey3 + 8.5, -135.0),
			"target": Vector3(2335.0, ty3 + 18.0, -180.0),
		})
	elif biome_id == "bowl-sedesert" and station_id == "erg-kaluts":
		var ey4 := float(sampler.call("terrain_h", -1910.0, 1205.0))
		var ty4 := float(sampler.call("terrain_h", -1858.0, 1148.0))
		out.append({
			"label": "Kalut Yardang Lee Camp & Swirling Sand Devils",
			"eye": Vector3(-1910.0, ey4 + 5.2, 1205.0),
			"target": Vector3(-1858.0, ty4 + 8.5, 1148.0),
		})
	return out


# ==============================================================================
# 2. MAIN STATION ORCHESTRATION (`apply_station`)
# ==============================================================================

func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null or not handles_biome(biome_id):
		return {}
	_ensure_shared_assets()
	_ae_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam

	var stats := {
		"biome": biome_id,
		"station": station_id,
		"upgraded_buckets": 0,
		"near_landforms": 0,
		"mid_landforms": 0,
		"far_landforms": 0,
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
		"shimmer_active": false,
		"sand_devils_spawned": 0,
	}

	stats["upgraded_buckets"] = _upgrade_exported_world(biome_id, station_id, world_root)
	var hero := curated_hero_override(biome_id, station_id, sampler)
	var h_eye: Vector3 = hero.get("eye", Vector3.ZERO)
	var h_tgt: Vector3 = hero.get("target", Vector3.ZERO)

	# 1. Cultural setpieces, caravans & ecological fauna (populated first so structure_exclusions protect sightlines & yards!)
	_life.call("populate_station_life_and_sites", _ae_root, biome_id, station_id, sampler, h_eye, h_tgt, stats)
	var excls: Array = (_life.get("structure_exclusions") as Array).duplicate()
	# Protect immediate hero camera eye & sightline start from large blocking mid/near rock spires
	excls.append(Vector3(h_eye.x, h_eye.z, 18.0))
	excls.append(Vector3(lerpf(h_eye.x, h_tgt.x, 0.35), lerpf(h_eye.z, h_tgt.z, 0.35), 14.0))

	# 2. 3-Tier Near / Mid / Far 1K-PBR Geological Landforms + Hero Kopje Tors (`steppe`, `parabola-apron`, `bench`)
	var relief_grp := Node3D.new()
	relief_grp.name = "AridEast3TierRelief"
	_ae_root.add_child(relief_grp)
	AeLandforms.populate_3tier_relief(relief_grp, sampler, biome_id, station_id, _landform_mats, excls, stats)
	_place_hero_kopjes_if_needed(relief_grp, biome_id, station_id, sampler, h_tgt, excls, stats)

	# 3. 5-Stage (`seedling`..`veteran`) 1K-PBR Flora
	_populate_5stage_flora(biome_id, station_id, sampler, h_eye, h_tgt, excls, stats)

	# 4. Insolation-Coupled Heat Shimmer / Inferior Mirage + Dynamic 3D Swirling Sand Devils
	var host_p := get_parent()
	var sun_node: DirectionalLight3D = null
	var hr := 15.2
	var env_node: Environment = null
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			if (sky_v as Object).get("sun") is DirectionalLight3D:
				sun_node = (sky_v as Object).get("sun") as DirectionalLight3D
			if (sky_v as Object).get("hour") != null:
				hr = float((sky_v as Object).get("hour"))
			if (sky_v as Object).get("env") is Environment:
				env_node = (sky_v as Object).get("env") as Environment

	var hot_vents: Array = []
	if (biome_id == "ebadlands" and station_id == "waste") or (biome_id == "eastabyss" and station_id == "delta-sabkha"):
		hot_vents.append(Vector3(h_tgt.x, h_tgt.z, 65.0))
	_shimmer_fx = AeLandforms.create_station_shimmer(_ae_root, cam, sun_node, sampler, biome_id, station_id, hot_vents)
	if _shimmer_fx != null:
		var night_k0 := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
		if night_k0 < 0.35:
			# Prime initial daytime boil/mirage so single-shot batch renders show immediate desert mirage!
			var msc := float(_shimmer_fx.get("master_scale"))
			_shimmer_fx.set("current_boil", 0.38 * msc)
			_shimmer_fx.set("current_mirage", 0.46 * msc)
			_shimmer_fx.call("_process", 0.016)
		stats["shimmer_active"] = true

	_sand_devils = AeLandforms.spawn_station_sand_devils(_ae_root, sampler, biome_id, station_id, excls)
	# Also ensure at least 1 sand devil sits clearly inside the hero forward view frustum on signature erg/hoodoo/sabkha shots!
	if not _sand_devils.is_empty() and station_id in ["erg-kaluts", "jabal-solta", "bowl", "hoodoos", "lakes", "delta-sabkha"]:
		var d0: Dictionary = _sand_devils[0]
		var view_fwd := Vector2(h_tgt.x - h_eye.x, h_tgt.z - h_eye.z)
		if view_fwd.length() > 1.0:
			var vn := view_fwd.normalized()
			var side := Vector2(-vn.y, vn.x)
			var spot_xy := Vector2(h_eye.x, h_eye.z) + vn * 92.0 + side * 26.0
			var sgh := float(sampler.call("terrain_h", spot_xy.x, spot_xy.y))
			var swh := float(sampler.call("water_h", spot_xy.x, spot_xy.y))
			if sgh > swh + 0.8:
				d0["home"] = spot_xy
				(d0["root"] as Node3D).position = Vector3(spot_xy.x, sgh - 0.15, spot_xy.y)
	AeLandforms.tick_sand_devils(_sand_devils, sampler, sun_node, hr, _clock)
	stats["sand_devils_spawned"] = _sand_devils.size()

	if env_node != null:
		var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
		_sync_ae_env(env_node, biome_id, station_id, nk)

	last_stats = stats
	return stats


func _upgrade_exported_world(biome_id: String, station_id: String, world_root: Node3D) -> int:
	var upgraded := 0
	if biome_id == "eastabyss" and station_id == "lakes":
		var brine_m := StandardMaterial3D.new()
		brine_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		brine_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		brine_m.albedo_color = Color(0.56, 0.14, 0.13, 0.88)
		brine_m.roughness = 0.18
		brine_m.metallic = 0.04
		brine_m.metallic_specular = 0.36
		brine_m.proximity_fade_enabled = true
		brine_m.proximity_fade_distance = 1.85
		brine_m.emission_enabled = false
		for wp_s: String in ["Water", "PageFrame/Water", "Ground/Water"]:
			var wn := world_root.get_node_or_null(wp_s)
			if wn is MeshInstance3D:
				(wn as MeshInstance3D).material_override = brine_m
			elif wn != null:
				for wch: Node in wn.get_children():
					if wch is MeshInstance3D:
						var wmi := wch as MeshInstance3D
						var wkm: Dictionary = wmi.get_meta("krator", {}) if wmi.has_meta("krator") else {}
						var wkind := str(wkm.get("kind", ""))
						if wkind not in ["flow", "fall"] and not wmi.name.ends_with("_plunge"):
							wmi.material_override = brine_m
	var bnode := world_root.get_node_or_null("Buckets")
	if bnode != null:
		for ch: Node in bnode.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var bmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var lbl := (str(bmeta.get("label", "")) + " " + str(bmeta.get("id", "")) + " " + mi.name).to_lower()
			if lbl.contains("stalker") or lbl.contains("hub 01") or lbl.contains("hub_01"):
				mi.visible = false
				continue
			# Replace crude Three.js stick-and-plate umbrella tree boles with 5-stage 1K-PBR `abyss_shelf_umbrella`
			if biome_id == "eastabyss" and (lbl.contains("barku") or lbl.contains("umbrella-tree bark")):
				mi.visible = false
				continue
			# Strip any residual daytime emission on exported meshes
			AeFaunaSites._strip_emissives_and_colliders(mi)
			if lbl.contains("girder") or lbl.contains("tower") or lbl.contains("truss"):
				mi.material_override = _landform_mats["ancient_steel"]
				upgraded += 1
			elif biome_id == "eastabyss" and (lbl.contains("clay ant") or lbl.contains("spires")):
				mi.material_override = _landform_mats["red_sandstone"]
				upgraded += 1
			elif biome_id == "eastabyss" and lbl.contains("scale-tree bark"):
				mi.material_override = _flora_mats.get("bark_lepido")
				upgraded += 1
			elif biome_id == "eastabyss" and lbl.contains("seal-tree bark"):
				mi.material_override = _flora_mats.get("bark_pillar")
				upgraded += 1
			elif lbl.contains("kalut") or lbl.contains("yardang"):
				mi.material_override = _landform_mats["kalut_silt"]
				upgraded += 1
			elif lbl.contains("hoodoo") or lbl.contains("badland"):
				mi.material_override = _landform_mats["chinle_marl"]
				upgraded += 1
			elif lbl.contains("tor") or lbl.contains("kopje") or lbl.contains("granite") or lbl.contains("moraine"):
				mi.material_override = _landform_mats["granite_tor"]
				upgraded += 1
			elif lbl.contains("glacier") or lbl.contains("ice"):
				mi.material_override = (_life.get("_mats") as Dictionary).get("glacier_ice")
				upgraded += 1
			elif (biome_id == "ebadlands" and (lbl.contains("cliff") or lbl.contains("alcove") or lbl.contains("step"))):
				mi.material_override = _landform_mats["navajo_sandstone"]
				upgraded += 1
	var inode := world_root.get_node_or_null("Items")
	if inode != null:
		for ich: Node in inode.get_children():
			var imeta: Dictionary = ich.get_meta("krator", {}) if ich.has_meta("krator") else {}
			var nm := (str(imeta.get("id", "")) + " " + str(imeta.get("label", "")) + " " + ich.name).to_lower()
			var hide_ae_raw := biome_id == "eastabyss" and (
				nm.contains("eastabyss/pod")
				or nm.contains("hanging pods")
				or nm.contains("abyssal-savannah/rod")
				or nm.contains("abyssal-savannah/plate")
				or nm.contains("abyssal-savannah/twig")
				or nm.contains("abyssal-savannah/leaflet")
				or nm.contains("umbrella-tree crown plates")
				or nm.contains("umbrella-tree foliage")
			)
			if nm.contains("stalker") or nm.contains("hub01") or hide_ae_raw:
				if ich is Node3D:
					(ich as Node3D).visible = false
			else:
				AeFaunaSites._strip_emissives_and_colliders(ich)
	return upgraded


func _place_hero_kopjes_if_needed(parent: Node3D, biome_id: String, station_id: String, sampler: RefCounted, h_tgt: Vector3, excls: Array, stats: Dictionary) -> void:
	if not ((biome_id == "bowl-sedesert" and station_id in ["steppe", "parabola-apron"]) or (biome_id == "eastabyss" and station_id == "bench")):
		return
	for ki: int in 2:
		var ang := 0.65 + float(ki) * 2.15
		var dist := 48.0 + float(ki) * 26.0
		var kx := h_tgt.x + cos(ang) * dist
		var kz := h_tgt.z + sin(ang) * dist
		var min_y := AeLandforms._min_perim_y(sampler, kx, kz, 11.0)
		var max_w := AeLandforms._max_perim_water(sampler, kx, kz, 11.0)
		if min_y <= max_w + 0.6:
			continue
		var kopje := AeLandforms.build_kopje_tor_and_gnamma(11.5 + float(ki) * 3.0, 14.0 + float(ki) * 4.0, _landform_mats["granite_tor"], _landform_mats["gnamma_water"], 8400 + ki)
		kopje.position = Vector3(kx, min_y - 0.85, kz)
		kopje.rotation.y = float(ki) * 1.3
		parent.add_child(kopje)
		excls.append(Vector3(kx, kz, 14.0))
		stats["near_landforms"] = int(stats["near_landforms"]) + 1


# ==============================================================================
# 3. 5-STAGE (`seedling`..`veteran`) 1K-PBR FLORA PLACEMENT
# ==============================================================================

func _populate_5stage_flora(
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	h_eye: Vector3,
	h_tgt: Vector3,
	excls: Array,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var rng := KRand.Stream.new(0x41454600 + (biome_id + ":" + station_id).hash())
	var focus := Vector2(h_tgt.x, h_tgt.z)

	var woody_pool: Array = []
	var under_pool: Array = []
	var tree_goal := 75
	var under_goal := 130
	var max_rad := 175.0
	var max_slope_deg := 34.0
	var tree_scale_boost := 1.0

	if biome_id == "bowl-sedesert":
		match station_id:
			"erg-kaluts":
				woody_pool = ["bowl_nebkha_tamarisk", "sedesert_boojum_ocotillo"]
				under_pool = ["bowl_brinelamp", "sedesert_welwitschia"]
				tree_goal = 36; under_goal = 65
			"bowl", "jabal-solta":
				woody_pool = ["bowl_nebkha_tamarisk"]
				under_pool = ["bowl_brinelamp"]
				tree_goal = 28; under_goal = 75
			"abyss-cataract":
				woody_pool = ["sedesert_cardon_candelabra", "sedesert_boojum_ocotillo", "sedesert_cottonwood_acacia"]
				under_pool = ["sedesert_welwitschia", "bowl_nebkha_tamarisk"]
				tree_goal = 68; under_goal = 95
			"oasis":
				woody_pool = ["sedesert_cottonwood_acacia", "sedesert_cardon_candelabra", "sedesert_boojum_ocotillo"]
				under_pool = ["bowl_nebkha_tamarisk", "bowl_brinelamp"]
				tree_goal = 56; under_goal = 85
			"mantis":
				woody_pool = ["mantis_aerial_fig", "mantis_aerial_fig", "sedesert_cottonwood_acacia"]
				under_pool = ["sedesert_cardon_candelabra", "bowl_brinelamp"]
				tree_goal = 48; under_goal = 70
			_: # steppe, parabola-apron
				woody_pool = ["sedesert_cardon_candelabra", "sedesert_boojum_ocotillo", "sedesert_cottonwood_acacia"]
				under_pool = ["sedesert_welwitschia", "sedesert_welwitschia", "bowl_nebkha_tamarisk"]
				tree_goal = 54; under_goal = 105
	elif biome_id == "ebadlands":
		match station_id:
			"hoodoos":
				woody_pool = ["ebad_twisted_juniper", "ebad_cholla_yucca"]
				under_pool = ["ebad_sage_rabbitbrush", "ebad_cholla_yucca"]
				tree_goal = 48; under_goal = 125
			"waste":
				woody_pool = ["ebad_twisted_juniper", "bowl_nebkha_tamarisk"]
				under_pool = ["bowl_brinelamp", "ebad_sage_rabbitbrush"]
				tree_goal = 32; under_goal = 95
			"slot-escarpment":
				woody_pool = ["ebad_twisted_juniper", "ebad_pinyon_pine", "ebad_canyon_maple_cottonwood"]
				under_pool = ["ebad_cholla_yucca", "ebad_sage_rabbitbrush", "ebad_maidenhair_hanging_garden"]
				tree_goal = 72; under_goal = 135; max_slope_deg = 44.0
			"canyons":
				woody_pool = ["ebad_canyon_maple_cottonwood", "ebad_canyon_maple_cottonwood", "ebad_pinyon_pine", "ebad_twisted_juniper"]
				under_pool = ["ebad_maidenhair_hanging_garden", "ebad_maidenhair_hanging_garden", "ebad_cholla_yucca", "ebad_sage_rabbitbrush"]
				tree_goal = 96; under_goal = 155; max_slope_deg = 52.0
			"montane":
				woody_pool = ["ebad_ponderosa_aspen", "ebad_ponderosa_aspen", "ebad_pinyon_pine"]
				under_pool = ["ebad_fireweed_lupine", "ebad_fireweed_lupine", "ebad_sage_rabbitbrush"]
				tree_goal = 115; under_goal = 175
			"tundra":
				woody_pool = ["ebad_bristlecone_krummholz", "ebad_bristlecone_krummholz"]
				under_pool = ["ebad_alpine_cushion", "ebad_alpine_cushion", "ebad_fireweed_lupine"]
				tree_goal = 58; under_goal = 145
	elif biome_id == "eastabyss":
		match station_id:
			"chasm":
				woody_pool = ["abyss_skyscale_lepidodendron", "abyss_skyscale_lepidodendron", "abyss_sigillaria_sealtree", "abyss_strap_cordaite", "abyss_calamites_horsetail"]
				under_pool = ["abyss_tricolor_clubmoss", "abyss_calamites_horsetail", "abyss_purple_vain"]
				tree_goal = 125; under_goal = 190; tree_scale_boost = 1.48; max_rad = 245.0
			"delta-sabkha":
				woody_pool = ["abyss_calamophyton_palm", "abyss_calamophyton_palm", "abyss_calamites_horsetail", "abyss_strap_cordaite"]
				under_pool = ["abyss_salt_cycad_samphire", "abyss_tricolor_clubmoss", "bowl_brinelamp"]
				tree_goal = 82; under_goal = 150
			"lakes":
				woody_pool = ["abyss_calamophyton_palm", "abyss_sigillaria_sealtree", "bowl_nebkha_tamarisk"]
				under_pool = ["abyss_salt_cycad_samphire", "abyss_tricolor_clubmoss", "bowl_brinelamp"]
				tree_goal = 54; under_goal = 135
			"savanna-belt":
				woody_pool = ["abyss_shelf_umbrella", "abyss_shelf_umbrella", "abyss_rope_araucaria"]
				under_pool = ["abyss_purple_vain", "abyss_purple_vain", "abyss_salt_cycad_samphire", "abyss_tricolor_clubmoss"]
				tree_goal = 120; under_goal = 190; tree_scale_boost = 1.16; max_rad = 245.0
			"bench":
				woody_pool = ["abyss_stub_pleuromeia", "abyss_stub_pleuromeia", "abyss_shelf_umbrella", "abyss_rope_araucaria"]
				under_pool = ["abyss_salt_cycad_samphire", "abyss_purple_vain", "ebad_cholla_yucca"]
				tree_goal = 88; under_goal = 150

	var placements: Dictionary = {}
	var hcam_2d := Vector2(h_eye.x, h_eye.z)
	var htgt_2d := Vector2(h_tgt.x, h_tgt.z)
	var hseg := htgt_2d - hcam_2d
	var hsl2 := maxf(hseg.length_squared(), 1.0)

	for pass_k: int in 2:
		var is_woody := (pass_k == 0)
		var pool: Array = woody_pool if is_woody else under_pool
		var goal := tree_goal if is_woody else under_goal
		var stat_key := "trees_placed" if is_woody else "understory_placed"
		if pool.is_empty() or goal <= 0:
			continue
		var tries := 0
		while int(stats[stat_key]) < goal and tries < goal * 9:
			tries += 1
			var rad := (12.0 if is_woody else 7.0) + pow(rng.next(), 0.76) * max_rad
			var ang := rng.next() * TAU
			var px := clampf(focus.x + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
			var pz := clampf(focus.y + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
			# Keep immediate hero sightline corridor clear of blocking tree trunks
			if is_woody:
				var hu := clampf((Vector2(px, pz) - hcam_2d).dot(hseg) / hsl2, 0.0, 1.0)
				if Vector2(px, pz).distance_to(hcam_2d + hseg * hu) < 12.5 and hu < 0.72:
					continue
			# Keep tundra glacier snowfield & ice sheet free of trees and alpine cushions!
			if biome_id == "ebadlands" and station_id == "tundra" and (px > 918.0 or Vector2((px - 944.0) / 53.0, (pz - 146.0) / 57.0).length() < 1.0):
				continue

			var hit_ex := false
			for ex_v: Vector3 in excls:
				if Vector2(px - ex_v.x, pz - ex_v.y).length() < ex_v.z:
					hit_ex = true
					break
			if hit_ex:
				continue

			var sp := String(pool[int(rng.next() * float(pool.size())) % pool.size()])
			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if not is_finite(gh) or gh < wh + 0.12:
				continue
			var sl_deg := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
			# Maidenhair hanging gardens love steep canyon seep walls; regular trees stay on benches!
			if sp == "ebad_maidenhair_hanging_garden":
				if sl_deg < 14.0 and tries < goal * 5:
					continue
			elif sl_deg > max_slope_deg:
				continue

			var cur_n := int(stats[stat_key])
			var st_i := (cur_n % 5) if cur_n < 25 else (int(rng.next() * 5.0) % 5)
			var st_nm: String = AeFlora.STAGES[st_i]
			var pkey := sp + ":" + st_nm
			if not _flora_protos.has(pkey):
				continue
			if not placements.has(pkey):
				placements[pkey] = []
			var sc := (0.86 + rng.next() * 0.30) * (tree_scale_boost if is_woody else 1.0)
			var sink := 0.08 if not is_woody else 0.14
			(placements[pkey] as Array).append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3.ONE * sc), Vector3(px, gh - sink, pz)))
			var st_d: Dictionary = stats["stages"]
			st_d[st_nm] = int(st_d.get(st_nm, 0)) + 1
			stats[stat_key] = cur_n + 1

	# Also drape Maidenhair fern hanging-garden curtains directly along the 8-bay Yuni cliff colonnade cornice on `ebadlands/canyons`!
	if biome_id == "ebadlands" and station_id == "canyons":
		var arcade_n := _ae_root.find_child("YuniCliffColonnadeArcade", true, false) as Node3D
		if arcade_n != null:
			var hg_key := "ebad_maidenhair_hanging_garden:mature"
			if _flora_protos.has(hg_key):
				if not placements.has(hg_key):
					placements[hg_key] = []
				var ay := arcade_n.rotation.y
				var right_v := Vector3(cos(ay), 0.0, -sin(ay))
				var fwd_v := Vector3(sin(ay), 0.0, cos(ay))
				for hi: int in 6:
					var ox := -10.0 + float(hi) * 4.0
					var wp := arcade_n.position + right_v * ox + fwd_v * 1.45 + Vector3(0.0, 5.75, 0.0)
					(placements[hg_key] as Array).append(Transform3D(Basis(Vector3.UP, ay), wp))

	var flora_grp := Node3D.new()
	flora_grp.name = "AridEast5StageFlora"
	_ae_root.add_child(flora_grp)
	for k_v: Variant in placements.keys():
		var k_s := String(k_v)
		var xfs: Array = placements[k_s]
		if xfs.is_empty() or not _flora_protos.has(k_s):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _flora_protos[k_s] as Mesh
		mm.instance_count = xfs.size()
		for i: int in xfs.size():
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_" + k_s).validate_node_name()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		flora_grp.add_child(mmi)


# ==============================================================================
# 4. SKY-COUPLED ARID & DENSE-AIR ABYSSAL ATMOSPHERE (`0` NIGHT GLOW)
# ==============================================================================

func _sync_ae_env(env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var haze_col := Color(0.86, 0.75, 0.60)
	var dens := 0.00056
	var vol_dens := 0.0016

	if biome_id == "eastabyss":
		# 1.96-2.15 atm dense-air abyssal Rayleigh + warm amber/rose evaporite scatter!
		if station_id == "chasm":
			haze_col = Color(0.74, 0.82, 0.78)
			dens = 0.00072
			vol_dens = 0.0022
		elif station_id in ["lakes", "delta-sabkha"]:
			haze_col = Color(0.88, 0.76, 0.70)
			dens = 0.00066
			vol_dens = 0.0019
		else: # savanna-belt, bench
			haze_col = Color(0.86, 0.78, 0.64)
			dens = 0.00060
			vol_dens = 0.0017
	elif biome_id == "ebadlands":
		if station_id in ["tundra", "montane"]:
			haze_col = Color(0.76, 0.82, 0.90)
			dens = 0.00038
			vol_dens = 0.0010
		elif station_id == "waste":
			haze_col = Color(0.88, 0.80, 0.62)
			dens = 0.00062
			vol_dens = 0.0018
		else:
			haze_col = Color(0.86, 0.73, 0.60)
			dens = 0.00050
			vol_dens = 0.0014
	elif biome_id == "bowl-sedesert":
		haze_col = Color(0.88, 0.77, 0.63)
		dens = 0.00062 if station_id in ["bowl", "jabal-solta", "erg-kaluts"] else 0.00052
		vol_dens = 0.0017

	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.74, 0.04, night_k)
	env.fog_sun_scatter = lerpf(0.14, 0.0, night_k)
	env.fog_density = lerpf(dens, dens * 0.38, night_k)
	env.fog_aerial_perspective = lerpf(0.22, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.16, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(vol_dens, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
