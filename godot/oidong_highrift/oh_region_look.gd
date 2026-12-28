extends Node3D
## COHESIVE OIDONG & HIGH RIFT GRAPHICAL, GEOLOGICAL, SHRINE & SERENE FAUNA PASS
## (`godot/oidong_highrift/oh_region_look.gd`).
##
## Unifies the 4 Oidong stations (`lotus-mirror`, `valley`, `passes`, `hearths`) and 5 High Rift stations
## (`valley`, `mirror`, `wedge`, `coulee`, `gjar`) into a continuous Sino-Himalayan Shangri-La-to-Axial-Rift
## world with:
##   - Full 1K-PBR material restoration across all exported buckets & items (`bark.cherry`, `bark.bamboo.jade`,
##     `bark.cedar.red`, `bark.larch`, `foliage.tea.clipped`, `ground.sinter.opaline`, `ice.aufeis`, etc.)
##   - Canonical 3D landmarks: 300 m Oidong Headwall Cataract, Longsong's Rock granite buttresses, +4,330 m
##     Cold Hearths 96 degC boiling sapphire spring & sinter rings, +5,050 m Tibetan granite tors & mani walls,
##     4-tier High Rift Opaline Sinter Cataract, specular steel-black Hematitic Fault-Mirror (`rock.hematite.mirror`),
##     +4,200 m Dorsal Wedge tors & stone polygons, Fire-and-Ice aa-andesite coulee & aufeis sheets, and the
##     310 m Singing Gjar columnar-basalt chasm with Amethyst Druze vugs (`stone.geode.druze`), Bladed-Quartz
##     aeolian combs (`rock.quartz.vein`), Wind-Harp Pipes, and Fellgang Vug Shrine.
##   - 5-stage (`seedling`..`veteran`) 1K-PBR flora (`OhFlora`) & peaceful Sino-Himalayan terrestrial wildlife
##     (`OhSereneFauna`) shared partially with Xanadu.
##   - Sky-coupled atmosphere with strictly zero night-haze glow (`volumetric_fog_emission_energy = 0.0`).

const OhFlora := preload("res://oidong_highrift/oh_flora.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const XaFauna := preload("res://xanadu/xa_fauna.gd")
const OvCataract := preload("res://oidong/ov_cataract.gd")
const OvShrine := preload("res://oidong/ov_shrine.gd")
const SwMountainRelief := preload("res://catch_twins_bowl/sw_mountain_relief.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")
const Wildflowers := preload("res://krator/wildflowers/wildflowers.gd")

var _tex_cache := {}
var _assets_ready := false
var _flora_protos := {}
var _flora_mats := {}
var _pbr_mats := {}
var _mtn_shader: Shader = null
var _fauna: RefCounted = null
var _xa_fauna: RefCounted = null
var _oh_root: Node3D = null
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var last_stats := {}


func _ready() -> void:
	_oh_root = Node3D.new()
	_oh_root.name = "OidongHighRiftCohesivePass"
	add_child(_oh_root)
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.call("clear_all")
	if _xa_fauna != null:
		_xa_fauna.call("clear_all")
	if _oh_root != null:
		for ch: Node in _oh_root.get_children():
			_oh_root.remove_child(ch)
			ch.free()
		_oh_root.visible = false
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
	if _oh_root == null or not _oh_root.visible:
		return
	if _fauna != null:
		_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler)
	if _xa_fauna != null:
		_xa_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_oh_env((sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)
			if _xa_fauna != null:
				_xa_fauna.call("set_diurnal_glow", night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	if not _assets_ready:
		_assets_ready = true
		_flora_mats = OhFlora.build_and_dress_prototypes(_flora_protos, repo, _tex_cache)
		var tf := Callable(self, "_tex")

		# Geological & architectural 1K PBR library materials
		_pbr_mats["granite_tor"] = OhSereneFauna.make_pbr(lib_dir + "rock.granite.tor", tf, Color(0.84, 0.82, 0.78), 0.82, 0.02, Vector3(0.14, 0.14, 0.14), true)
		_pbr_mats["marble_white"] = OhSereneFauna.make_pbr(lib_dir + "rock.marble.white", tf, Color(0.94, 0.94, 0.91), 0.58, 0.04, Vector3(0.18, 0.18, 0.18), true)
		_pbr_mats["sinter_opaline"] = OhSereneFauna.make_pbr(lib_dir + "ground.sinter.opaline", tf, Color(0.95, 0.94, 0.90), 0.42, 0.05, Vector3(0.18, 0.18, 0.18), true)
		_pbr_mats["geyserite"] = OhSereneFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.90, 0.85, 0.76), 0.68, 0.04, Vector3(0.22, 0.22, 0.22), true)
		_pbr_mats["redbed_arkose"] = OhSereneFauna.make_pbr(lib_dir + "rock.sandstone.bedded.red", tf, Color(0.76, 0.46, 0.34), 0.80, 0.03, Vector3(0.09, 0.09, 0.09), true)
		_pbr_mats["hematite_mirror"] = OhSereneFauna.make_pbr(lib_dir + "rock.hematite.mirror", tf, Color(0.22, 0.25, 0.30), 0.16, 0.26, Vector3(0.08, 0.08, 0.08), true)
		(_pbr_mats["hematite_mirror"] as StandardMaterial3D).clearcoat_enabled = true
		(_pbr_mats["hematite_mirror"] as StandardMaterial3D).clearcoat_roughness = 0.10
		_pbr_mats["turquoise_vein"] = OhSereneFauna.make_pbr(lib_dir + "rock.turquoise.vein", tf, Color(0.58, 0.84, 0.78), 0.46, 0.12, Vector3(0.22, 0.22, 0.22), true)
		_pbr_mats["columnar_basalt"] = OhSereneFauna.make_pbr(lib_dir + "rock.columnar", tf, Color(0.44, 0.46, 0.50), 0.78, 0.06, Vector3(0.14, 0.14, 0.14), true)
		_pbr_mats["tibasalt"] = OhSereneFauna.make_pbr(lib_dir + "rock.basalt.titanium", tf, Color(0.48, 0.50, 0.54), 0.80, 0.06, Vector3(0.16, 0.16, 0.16), true)
		_pbr_mats["aa_andesite"] = OhSereneFauna.make_pbr(lib_dir + "ground.lava.aa", tf, Color(0.42, 0.40, 0.40), 0.88, 0.04, Vector3(0.20, 0.20, 0.20), true)

		var aufeis := OhSereneFauna.make_pbr(lib_dir + "ice.aufeis", tf, Color(0.74, 0.90, 0.98), 0.16, 0.04, Vector3(0.22, 0.22, 0.22), true)
		aufeis.clearcoat_enabled = true
		aufeis.clearcoat_roughness = 0.08
		_pbr_mats["aufeis_ice"] = aufeis

		var am_druze := OhSereneFauna.make_pbr(lib_dir + "stone.geode.druze", tf, Color(0.74, 0.48, 0.96), 0.18, 0.16, Vector3(0.42, 0.42, 0.42), true)
		am_druze.clearcoat_enabled = true
		am_druze.clearcoat_roughness = 0.08
		_pbr_mats["amethyst_druze"] = am_druze

		var qtz_comb := OhSereneFauna.make_pbr(lib_dir + "rock.quartz.vein", tf, Color(0.92, 0.96, 1.0), 0.14, 0.10, Vector3(0.35, 0.35, 0.35), true)
		qtz_comb.clearcoat_enabled = true
		qtz_comb.clearcoat_roughness = 0.06
		_pbr_mats["quartz_comb"] = qtz_comb

		# Bucket bark overrides for exported Oidong trees
		_pbr_mats["bark_cherry"] = _flora_mats["bark_cherry"]
		_pbr_mats["bark_bamboo"] = _flora_mats["bark_bamboo"]
		_pbr_mats["bark_cedar"] = _flora_mats["bark_cedar"]
		_pbr_mats["bark_larch"] = _flora_mats["bark_larch"]
		_pbr_mats["bark_birch"] = OhSereneFauna.make_pbr(lib_dir + "bark.birch", tf, Color(0.92, 0.90, 0.86), 0.78, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["moss_bark"] = OhSereneFauna.make_pbr(lib_dir + "foliage.tea.clipped", tf, Color(0.38, 0.62, 0.34), 0.84, 0.0, Vector3(2.2, 2.2, 2.2), false)

		var hot_sapphire := StandardMaterial3D.new()
		hot_sapphire.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hot_sapphire.albedo_color = Color(0.08, 0.56, 0.68, 0.88)
		hot_sapphire.roughness = 0.05
		hot_sapphire.metallic = 0.08
		hot_sapphire.clearcoat_enabled = true
		hot_sapphire.clearcoat_roughness = 0.04
		_pbr_mats["hot_sapphire_water"] = hot_sapphire

		# Eroded 2D-heightfield Cordilleran mountain materials (couloir/bench snow, clastic scree fans & mossy/larch foothill aprons!)
		_mtn_shader = SwMountainRelief.create_cordilleran_shader()
		var snow_dir := lib_dir + ("ground.snow011" if DirAccess.dir_exists_absolute(lib_dir + "ground.snow011") else "ice.glacier")
		var scree_dir := lib_dir + "rock.megabreccia"
		var gran_dir := lib_dir + "rock.granite.tor"
		_pbr_mats["oidong_alpine"] = SwMountainRelief.make_eroded_cordilleran_mat(
			_mtn_shader, gran_dir, snow_dir, scree_dir, tf,
			Color(0.68, 0.67, 0.65), Color(0.30, 0.32, 0.35), Color(0.74, 0.72, 0.68), Color(0.18, 0.28, 0.16),
			0.46, 0.82, 1.05, 0.044, false
		)
		_pbr_mats["highrift_alpine"] = SwMountainRelief.make_eroded_cordilleran_mat(
			_mtn_shader, lib_dir + "rock.basalt.titanium", snow_dir, scree_dir, tf,
			Color(0.48, 0.50, 0.55), Color(0.20, 0.22, 0.27), Color(0.62, 0.60, 0.57), Color(0.28, 0.30, 0.20),
			0.42, 0.80, 1.08, 0.046, false
		)
		_pbr_mats["highrift_fault_mirror"] = SwMountainRelief.make_eroded_cordilleran_mat(
			_mtn_shader, gran_dir, snow_dir, scree_dir, tf,
			Color(0.50, 0.49, 0.51), Color(0.22, 0.22, 0.26), Color(0.60, 0.54, 0.49), Color(0.30, 0.30, 0.20),
			0.40, 0.78, 0.96, 0.046, true
		)
		_pbr_mats["coulee_andesite_mtn"] = SwMountainRelief.make_eroded_cordilleran_mat(
			_mtn_shader, lib_dir + "ground.lava.aa", snow_dir, scree_dir, tf,
			Color(0.38, 0.37, 0.38), Color(0.18, 0.18, 0.20), Color(0.52, 0.50, 0.48), Color(0.28, 0.29, 0.21),
			0.35, 0.88, 0.22, 0.058, false
		)

	if _fauna == null:
		_fauna = OhSereneFauna.new()
	_fauna.call("ensure_materials", lib_dir, Callable(self, "_tex"))
	if _xa_fauna == null:
		_xa_fauna = XaFauna.new()
	_xa_fauna.call("ensure_materials", lib_dir, Callable(self, "_tex"))


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, _cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_oh_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler

	var stats := {
		"biome": biome_id,
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"landmarks_built": 0,
		"shrines_placed": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_exported_world(biome_id, station_id, world_root, sampler, stats)
	if biome_id == "oidong":
		_stage_oidong_station(station_id, sampler, stats)
	elif biome_id == "highrift":
		_stage_highrift_station(station_id, sampler, stats)
	stats["ranges_out"] = ranges_out
	stats["landmarks_built"] = maxi(0, int(stats["landmarks_built"]) - ranges_out)

	_populate_oh_flora(biome_id, station_id, sampler, stats)
	if _cam != null and world_root.get_node_or_null("Terrain") != null and biome_id == "oidong" and OS.get_environment("KRATOR_OIDONG_WILDFLOWERS").strip_edges() != "0":
		_populate_oidong_wildflowers(station_id, sampler, _cam, stats)
	var merged_counts: Dictionary = (_fauna.get("species_counts") as Dictionary).duplicate()
	if _xa_fauna != null:
		_xa_fauna.call("step", 0.35, sampler)
		var xc: Dictionary = _xa_fauna.get("species_counts") as Dictionary
		for xk: String in xc.keys():
			merged_counts[xk] = int(merged_counts.get(xk, 0)) + int(xc[xk])
	var tot_f := 0
	for mk: String in merged_counts.keys():
		tot_f += int(merged_counts[mk])
	stats["fauna_total"] = tot_f
	stats["fauna_species"] = merged_counts.size()
	stats["fauna_by_species"] = merged_counts

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 14.9
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_oh_env((sky_v as Object).get("env") as Environment, biome_id, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS
# ==============================================================================

static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var ex := 0.5 * (bx.x + bx.z) - 42.0
	var ez := 0.5 * (bx.y + bx.w) + 42.0
	var tx := 0.5 * (bx.x + bx.z)
	var tz := 0.5 * (bx.y + bx.w)
	var eh := 6.8
	var th := 4.2

	if biome_id == "oidong":
		match station_id:
			"lotus-mirror":
				# Dry eastern blossom-and-bamboo shore (+1.4 m above wl=1914.12) overlooking Chorten flags, Red Pandas, wading cranes & The Lotus Pool
				ex = 546.0; ez = 54.0; eh = 5.2
				tx = 436.0; tz = 38.0; th = 3.6
			"valley":
				# Open plunge-pool glade framing the 300 m Eastern Headwall Cataract, Chorten shrine, cranes & red pandas
				ex = 1844.0; ez = 114.0; eh = 5.8
				tx = 1962.0; tz = 146.0; th = 24.0
			"passes":
				# +5,050 m Tibetan granite pilgrim saddle, twin Chortens, prayer-flag catenaries, snow lotuses & Golden Takin
				ex = -138.0; ez = 196.0; eh = 5.2
				tx = -72.0; tz = 172.0; th = 4.2
			"hearths":
				# +4,330 m Cold Hearths 96 degC steaming sapphire spring, scalloped geyserite sinter apron, spindles & cranes
				ex = -142.0; ez = 276.0; eh = 5.6
				tx = -92.0; tz = 246.0; th = 2.6
	elif biome_id == "highrift":
		match station_id:
			"valley":
				# Dry east sinter shore (+1.2 m above wl=2580.0) looking NW across the steaming Caldron Pool, Chorten & Opal Canes to the 4-tier Opaline Cataract
				ex = 346.0; ez = 166.0; eh = 6.2
				tx = 228.0; tz = -112.0; th = 14.0
			"mirror":
				# Lake Verdigris sinter spring shore looking through 5-stage Golden Rift Larch parkland to the Hematitic Fault-Mirror
				ex = -238.0; ez = 266.0; eh = 6.2
				tx = -175.0; tz = 95.0; th = 16.0
			"wedge":
				# +4,200 m Dorsal Wedge horst tarn, stone polygons, Chorten flags, granite tors & Golden Takin
				ex = 122.0; ez = 368.0; eh = 5.6
				tx = 205.0; tz = 428.0; th = 5.5
			"coulee":
				# Brant-Fell Gill aufeis ice sheets & cobble bars below the blocky aa-andesite coulee front & hydrothermal cone
				ex = -394.0; ez = 264.0; eh = 5.8
				tx = -296.0; tz = 178.0; th = 6.5
			"gjar":
				# Chasm-level view inside the 310 m Singing Gjar fissure looking across Verdigris Beck to the columnar-basalt crystal terrace, Amethyst Druzes & Wind-Harp Pipes
				ex = 114.0; ez = 48.0; eh = 5.4
				tx = 166.0; tz = -38.0; th = 11.5

	ex = clampf(ex, bx.x + 16.0, bx.z - 16.0)
	ez = clampf(ez, bx.y + 16.0, bx.w - 16.0)
	tx = clampf(tx, bx.x + 12.0, bx.z - 12.0)
	tz = clampf(tz, bx.y + 12.0, bx.w - 12.0)
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {"eye": Vector3(ex, eg + eh, ez), "target": Vector3(tx, tg + th, tz)}


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	if biome_id == "oidong" and station_id == "lotus-mirror":
		var p_eye := OhSereneFauna._safe_ground_point(sampler, 526.5, 39.2, false)
		var p_tgt := OhSereneFauna._safe_ground_point(sampler, 522.2, 35.6, false)
		var b_eye := OhSereneFauna._safe_ground_point(sampler, 531.6, 48.2, false)
		var b_tgt := OhSereneFauna._safe_ground_point(sampler, 525.5, 43.2, false)
		return [
			{
				"label": "[Fauna] Cloud-Bamboo Red Pandas & Lotus Shore Cranes",
				"eye": p_eye + Vector3(0.0, 0.95, 0.0),
				"target": p_tgt + Vector3(0.0, 0.28, 0.0),
			},
			{
				"label": "[Fauna] Oidong Moon Bear, Pool Deer, Mist Cranes & Pastel Lotus Carp",
				"eye": b_eye + Vector3(0.0, 1.55, 0.0),
				"target": b_tgt + Vector3(0.0, 0.65, 0.0),
			},
		]
	if biome_id == "oidong" and station_id == "hearths":
		var h_eye := OhSereneFauna._safe_ground_point(sampler, -116.0, 260.0, false)
		var h_tgt := OhSereneFauna._safe_ground_point(sampler, -94.0, 246.0, false)
		return [{
			"label": "[Fauna] Cold-Hearths Fin-Owls, Cinder-Crawlers & Mist Cranes",
			"eye": h_eye + Vector3(0.0, 2.4, 0.0),
			"target": h_tgt + Vector3(0.0, 1.4, 0.0),
		}]
	if biome_id == "oidong" and station_id == "passes":
		var t_eye := OhSereneFauna._safe_ground_point(sampler, -89.0, 184.0, false)
		var t_tgt := OhSereneFauna._safe_ground_point(sampler, -80.0, 177.0, false)
		return [{
			"label": "[Fauna] Golden Cloud-Takin & Glass-Bract Snow Lotuses",
			"eye": t_eye + Vector3(0.0, 1.55, 0.0),
			"target": t_tgt + Vector3(0.0, 0.98, 0.0),
		}]
	if biome_id == "highrift" and station_id == "gjar":
		var caps := _gjar_hex_caps()
		var c_eye: Dictionary = caps[16] # south-central hex column cap
		var c_tgt: Dictionary = caps[9]  # middle hex column cap carrying pikas & cavern-leapers
		var base_y := maxf(3395.35, float(sampler.call("terrain_h", 164.0, -34.0)))
		return [
			{
				"label": "[Landmark] Amethyst Vug Shrine & Singing Wind-Harp Pipes",
				"eye": Vector3(150.0, base_y + 2.2, -16.0),
				"target": Vector3(168.0, base_y + 1.8, -38.0),
			},
			{
				"label": "[Fauna] Singing Gjar Basalt-Colonnade Pikas & Cavern-Leapers",
				"eye": Vector3(float(c_tgt["x"]) - 3.1, float(c_tgt["y"]) + 1.15, float(c_tgt["z"]) + 3.4),
				"target": Vector3(float(c_tgt["x"]) + 0.3, float(c_tgt["y"]) + 0.32, float(c_tgt["z"]) - 0.3),
			},
		]
	if biome_id == "highrift" and station_id == "valley":
		var v_eye := OhSereneFauna._safe_ground_point(sampler, 326.0, 148.0, false)
		var v_tgt := OhSereneFauna._safe_ground_point(sampler, 314.0, 132.0, false)
		return [{
			"label": "[Fauna] Caldron Sinter-Striders, Cinnabar Swimmers & Fin-Owls",
			"eye": v_eye + Vector3(0.0, 2.1, 0.0),
			"target": v_tgt + Vector3(0.0, 0.7, 0.0),
		}]
	return []


# ==============================================================================
# 2. EXPORTED BUCKET & ITEM 1K-PBR RESTORATION + CAMERA SIGHTLINE DE-OCCLUSION
# ==============================================================================

static func _node_tag(n: Node) -> String:
	var s := String(n.name).to_lower()
	if n.has_meta("krator"):
		var km: Variant = n.get_meta("krator")
		if km is Dictionary:
			var d := km as Dictionary
			s += " " + String(d.get("id", "")).to_lower() + " " + String(d.get("name", "")).to_lower() + " " + String(d.get("kit", "")).to_lower()
	return s


static func _prune_sightline_corridor(mmi: MultiMeshInstance3D, p0: Vector2, p1: Vector2, half_w: float) -> void:
	if mmi == null or mmi.multimesh == null or mmi.multimesh.instance_count <= 0:
		return
	var mm := mmi.multimesh
	var seg := p1 - p0
	var sl2 := maxf(seg.length_squared(), 1.0)
	var kept: Array[Transform3D] = []
	for i: int in range(mm.instance_count):
		var xf := mm.get_instance_transform(i)
		var pt := Vector2(xf.origin.x, xf.origin.z)
		var u := clampf((pt - p0).dot(seg) / sl2, 0.0, 1.0)
		var d := pt.distance_to(p0 + seg * u)
		if d >= half_w:
			kept.append(xf)
	if kept.size() == mm.instance_count:
		return
	var nmm := MultiMesh.new()
	nmm.transform_format = MultiMesh.TRANSFORM_3D
	nmm.use_colors = mm.use_colors
	nmm.mesh = mm.mesh
	nmm.instance_count = kept.size()
	for j: int in range(kept.size()):
		nmm.set_instance_transform(j, kept[j])
	mmi.multimesh = nmm


func _dress_exported_world(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, stats: Dictionary) -> void:
	var hero := curated_hero_override(biome_id, station_id, sampler)
	var cam_2d := Vector2((hero["eye"] as Vector3).x, (hero["eye"] as Vector3).z) if hero.has("eye") else Vector2.ZERO
	var tgt_2d := Vector2((hero["target"] as Vector3).x, (hero["target"] as Vector3).z) if hero.has("target") else Vector2.ZERO
	var clear_end := cam_2d.lerp(tgt_2d, 0.48)

	for n: Node in world_root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		var tag := _node_tag(n3)

		if n3 is MultiMeshInstance3D:
			var mmi := n3 as MultiMeshInstance3D
			# Guarantee zero tree-crown branches bury the hero camera lens (fixing `before_oidong_valley.png`!)
			if biome_id == "oidong" and station_id in ["valley", "lotus-mirror"] and not tag.contains("stone") and not tag.contains("cushion"):
				_prune_sightline_corridor(mmi, cam_2d, clear_end, 13.5)

			if tag.contains("hrnode") or tag.contains("hrbead"):
				mmi.material_override = _pbr_mats["sinter_opaline"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
			elif tag.contains("hrcane"):
				# Keep alpha-cutout FOLIAGE ShaderMaterial on `hrcane` plume/cane cards so they never turn into opaque white rectangles!
				if mmi.material_override is ShaderMaterial and (mmi.material_override as ShaderMaterial).shader == KratorBiome.FOLIAGE:
					var csm := (mmi.material_override as ShaderMaterial).duplicate() as ShaderMaterial
					csm.set_shader_parameter("srgb_vcol", false)
					csm.set_shader_parameter("dream_k", 0.34)
					mmi.material_override = csm
				else:
					mmi.material_override = _pbr_mats["sinter_opaline"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
			elif tag.contains("hraufeis"):
				# Exported `hraufeis` consists of tiny geometric prisms scattered across entire meadows;
				# hide them on green/thermal meadows (`valley`, `mirror`) and dress them as frost-shattered basalt gravel
				# on periglacial stations (while our 3D `_build_aufeis_shelves` provide laminated river/tarn shore ice!).
				if station_id in ["valley", "mirror"]:
					mmi.visible = false
				else:
					mmi.material_override = _pbr_mats["tibasalt"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
			elif tag.contains("standing") or tag.contains("boulder"):
				mmi.material_override = _pbr_mats["granite_tor" if biome_id == "oidong" else "tibasalt"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
			elif mmi.material_override is ShaderMaterial:
				var sm := (mmi.material_override as ShaderMaterial)
				if sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK:
					var dsm := sm.duplicate() as ShaderMaterial
					dsm.set_shader_parameter("srgb_vcol", false)
					dsm.set_shader_parameter("dream_k", 0.58 if biome_id == "oidong" else 0.34)
					if tag.contains("cherrybloom") or tag.contains("blossom") or tag.contains("raceme") or tag.contains("snowlotus") or tag.contains("poppy"):
						dsm.set_shader_parameter("back_light", 0.72)
						dsm.set_shader_parameter("petal_irid", Vector4(1.02, 0.72, 0.88, 0.42))
					mmi.material_override = dsm
					stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		if not (n3 is MeshInstance3D):
			continue
		var mi := n3 as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		if tag.contains("bark6") or tag.contains("bamboo"):
			mi.material_override = _pbr_mats["bark_bamboo"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("bark1") or tag.contains("birch"):
			mi.material_override = _pbr_mats["bark_birch"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("bark2") or tag.contains("cherry"):
			mi.material_override = _pbr_mats["bark_cherry"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("barkm") or tag.contains("barkt"):
			mi.material_override = _pbr_mats["moss_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("bark4") or tag.contains("bark5") or tag.contains("cedar"):
			mi.material_override = _pbr_mats["bark_cedar"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("bark") or tag.contains("wood"):
			mi.material_override = _pbr_mats["bark_larch"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif tag.contains("host_solid"):
			mi.material_override = _pbr_mats["granite_tor" if biome_id == "oidong" else "sinter_opaline"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


# ==============================================================================
# 3. DEEP-ROOTED 2D HEIGHTFIELD ERODED CORDILLERAN RANGES, MASSIFS & LANDMARKS
# ==============================================================================

static func _build_crag_massif(
	rx: float,
	ry: float,
	rz: float,
	seed_i: int,
	_shear_x: float = 0.0,
	faceted_mirror: bool = false,
	has_snow: bool = false
) -> ArrayMesh:
	return SwMountainRelief._build_mountain_massif(rx, ry, rz, seed_i, true, faceted_mirror, has_snow)


func _place_crag(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	rx: float,
	ry: float,
	rz: float,
	mat_key: String,
	seed_i: int,
	yaw: float = 0.0,
	faceted_mirror: bool = false,
	has_snow: bool = false
) -> MeshInstance3D:
	var gy := OhSereneFauna.min_corner_y(sampler, wx, wz, minf(52.0, maxf(rx, rz) * 0.65))
	var mi := MeshInstance3D.new()
	mi.name = "CragMassif_%d" % seed_i
	mi.mesh = _build_crag_massif(rx, ry, rz, seed_i, 0.0, faceted_mirror, has_snow)
	mi.material_override = _pbr_mats[mat_key]
	mi.position = Vector3(wx, gy - 1.0, wz)
	mi.rotation.y = yaw
	parent.add_child(mi)
	return mi


## A host whose own land is the mountains (the open world, xanadu/xa_oh_sites.gd): the ranges are left out, and the fall that comes down one of
## them. ranges_out says how many were
var no_ranges := false
var ranges_out := 0


func _place_oh_range(
	parent: Node3D,
	sampler: RefCounted,
	toe_wx: float,
	toe_wz: float,
	span_x: float,
	depth_z: float,
	height_y: float,
	mat_key: String,
	seed_i: int,
	yaw: float = 0.0,
	n_peaks: float = 3.4,
	bow_forward_m: float = 0.0,
	notch_u: float = -1.0,
	notch_width_u: float = 0.11,
	notch_cut_frac: float = 0.14,
	has_snow: bool = true,
	own: bool = false          # the station's own landform (the Coulee's lava lobe), no backdrop: it stands everywhere
) -> MeshInstance3D:
	if no_ranges and not own:
		ranges_out += 1
		return null
	var gy := SwMountainRelief.min_range_footprint_y(sampler, toe_wx, toe_wz, span_x, depth_z, yaw)
	var mi := MeshInstance3D.new()
	mi.name = "ErodedAlpineRange_%d" % seed_i
	mi.mesh = SwMountainRelief.build_eroded_range_mesh(
		span_x, depth_z, height_y, seed_i, n_peaks, bow_forward_m, notch_u, notch_width_u, notch_cut_frac, has_snow
	)
	mi.material_override = _pbr_mats[mat_key]
	mi.position = Vector3(toe_wx, gy - 1.5, toe_wz)
	mi.rotation.y = yaw
	parent.add_child(mi)
	return mi


func _add_waterfall_curtain(
	parent: Node3D,
	nm: String,
	lip: Vector3,
	foot: Vector3,
	lip_w: float,
	foot_w: float,
	pool_r: float
) -> void:
	OhSereneFauna.build_station_waterfall(parent, nm, lip, foot, lip_w, foot_w, pool_r)


func _build_sinter_spring_disc(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	outer_r: float,
	tiers: int,
	stats: Dictionary
) -> void:
	var gy := OhSereneFauna.min_corner_y(sampler, cx, cz, outer_r * 0.85)
	var grp := Node3D.new()
	grp.name = "HydrothermalSinterSpringDisc"
	grp.position = Vector3(cx, gy, cz)
	parent.add_child(grp)

	for ti: int in range(tiers):
		var u := float(ti) / float(maxi(1, tiers - 1))
		var r_here := lerpf(outer_r, outer_r * 0.56, u)
		var h_here := 0.55 + float(ti) * 0.34
		var cyl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.bottom_radius = r_here * 1.12
		cm.top_radius = r_here
		cm.height = h_here + 1.4
		cm.radial_segments = 28
		cyl.mesh = cm
		cyl.material_override = _pbr_mats["sinter_opaline" if (ti % 2 == 0) else "geyserite"]
		cyl.position = Vector3(0.0, (h_here - 1.4) * 0.5, 0.0)
		grp.add_child(cyl)

		var lip := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.outer_radius = r_here + 0.35
		tm.inner_radius = maxf(0.5, r_here - 0.35)
		tm.rings = 24
		tm.ring_segments = 10
		lip.mesh = tm
		lip.material_override = _pbr_mats["sinter_opaline"]
		lip.position = Vector3(0.0, h_here, 0.0)
		lip.scale = Vector3(1.0, 0.42, 1.0)
		grp.add_child(lip)

	var top_y := 0.55 + float(tiers - 1) * 0.34 + 0.04
	var pool := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = outer_r * 0.54
	pm.bottom_radius = outer_r * 0.50
	pm.height = 0.16
	pm.radial_segments = 28
	pool.mesh = pm
	pool.material_override = _pbr_mats["hot_sapphire_water"]
	pool.position = Vector3(0.0, top_y, 0.0)
	grp.add_child(pool)

	_fauna.call("add_steam_wisp_column", parent, cx, gy + top_y, cz, 7.5, 2.8)
	_fauna.call("add_steam_wisp_column", parent, cx + outer_r * 0.25, gy + top_y, cz - outer_r * 0.20, 5.8, 2.1)
	_fauna.call("add_steam_wisp_column", parent, cx - outer_r * 0.22, gy + top_y, cz + outer_r * 0.24, 5.2, 1.9)
	stats["landmarks_built"] = int(stats["landmarks_built"]) + 1


# ==============================================================================
# 4. STAGING OIDONG (`lotus-mirror`, `valley`, `passes`, `hearths`)
# ==============================================================================

func _stage_oidong_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"lotus-mirror":
			# Reinforce Longsong's Rock east/north cliff with eroded Tibetan granite buttresses + distant Yading-style snow-couloir Cordillera across Lotus Pool!
			_place_crag(_oh_root, sampler, 520.0, -95.0, 56.0, 42.0, 46.0, "oidong_alpine", 101, 0.35, false, true)
			_place_crag(_oh_root, sampler, 575.0, -125.0, 64.0, 52.0, 50.0, "oidong_alpine", 102, -0.25, false, true)
			_place_oh_range(_oh_root, sampler, 95.0, 22.0, 960.0, 340.0, 235.0, "oidong_alpine", 104, PI * 0.52, 3.8, 72.0, -1.0, 0.1, 0.4, true)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 3

			# Dry eastern blossom-and-bamboo shore (`h = 1915.2..1916.8 > wl 1914.12`): Whitewashed/saffron Chorten + animated prayer flags + Longsong steles!
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 504.0, 22.0, 4, 9.5, 0.86, -0.45) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Longsong_QuietVaultStele", 514.0, 34.0, -0.62, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Darling_PaperDryingBoards", 522.0, 42.0, -0.85, 0.95) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			# Serene terrestrial wildlife & canonical peaceful Oidong endemics (`aggression == 0`):
			# Moon Bear, Pool Deer, Mist Crane, Blossom Petal-Moth, Pastel Lotus Carp, Terrace Honeybee, Red Panda, Yak & Cranes!
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 502.0, 34.0, -1.35, 3.0, 1.05)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "red_panda", 522.0, 36.0, 0.85, 0.4, 1.18)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "red_panda", 523.8, 34.6, 0.55, 0.4, 1.08)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", 516.0, 28.0, -1.45, 3.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 520.5, 38.2, 0.95, 0.5, 1.08)
			for sp_e: Array in [
				["moon_bear", 527.5, 44.5, 0.88, 0.35, 1.08, 0],
				["moon_bear", 521.0, 39.5, -1.15, 2.2, 0.96, 1],
				["pool_deer", 523.8, 42.8, 0.55, 0.45, 1.05, 0],
				["pool_deer", 522.4, 45.2, -0.75, 0.45, 0.98, 1],
				["pool_deer", 525.0, 41.2, 0.35, 0.40, 0.78, 2],
				["mist_crane", 518.5, 40.8, 0.65, 0.45, 1.05, 0],
				["mist_crane", 516.8, 43.4, -0.95, 0.45, 0.98, 1],
				["petal_moth", 526.0, 43.5, 0.35, 1.6, 1.08, 0],
				["petal_moth", 524.0, 45.0, 1.25, 1.8, 1.02, 1],
				["petal_moth", 518.0, 34.0, -0.65, 2.8, 0.98, 2],
				["petal_moth", 525.0, 32.0, 2.05, 2.8, 1.04, 3],
				["giant_honeybee", 528.2, 45.8, 0.45, 1.4, 1.06, 0],
				["giant_honeybee", 525.2, 42.2, 1.55, 1.4, 1.00, 1],
				["giant_honeybee", 521.0, 41.5, -0.85, 2.2, 1.04, 2],
				["lotus_carp", 482.0, 36.0, 0.45, 4.5, 1.08, 0],
				["lotus_carp", 484.5, 39.5, 1.15, 4.5, 1.02, 1],
				["lotus_carp", 479.0, 42.0, -0.65, 4.5, 1.05, 2],
				["lotus_carp", 476.5, 34.5, 1.85, 4.5, 0.96, 0],
				["lotus_carp", 486.0, 45.0, -1.25, 4.5, 1.00, 1],
				["lotus_carp", 474.0, 40.0, 0.25, 4.5, 0.94, 2],
				["yak", 536.0, 24.0, -1.35, 4.5, 1.02, 0],
				["yak", 541.0, 27.5, -1.15, 4.5, 0.96, 1],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_e[0]), float(sp_e[1]), float(sp_e[2]), float(sp_e[3]), float(sp_e[4]), float(sp_e[5]), int(sp_e[6]))

		"valley":
			# 300 m Eastern Headwall Cataract recessed inside and draped directly down the bowed Glaciated Tibetan-Granite Gorge Amphitheatre!
			var foot_y := maxf(1928.06, maxf(float(sampler.call("water_h", 1924.0, 145.0)), float(sampler.call("terrain_h", 1924.0, 145.0))))
			var v_rng := _place_oh_range(_oh_root, sampler, 1995.0, 146.0, 580.0, 270.0, 185.0, "oidong_alpine", 111, -PI * 0.5, 3.4, 58.0, 0.50, 0.10, 0.45, true)
			if v_rng != null:
				SwMountainRelief.attach_gorge_waterfall_to_range(_oh_root, v_rng, 0.50, foot_y, 16.0, 28.0, 32.0, "OidongEasternHeadwallCataract")
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 3

			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 1876.0, 108.0, 4, 9.0, 0.84, -0.45) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Oidong_ZenGraniteTriadAndManiWall", 1870.0, 132.0, -0.35, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Oidong_CourierRelayStele", 1862.0, 114.0, 0.55, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 1894.0, 138.0, 1.45, 4.0, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "red_panda", 1858.0, 124.0, 1.25, 3.5, 1.08)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", 1868.0, 118.0, 1.55, 4.5, 1.02)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 1852.0, 120.0, 1.15, 3.0, 1.04)
			for sp_v: Array in [
				["moon_bear", 1864.0, 128.0, 1.15, 3.8, 1.05, 0],
				["pool_deer", 1898.0, 134.0, 1.35, 3.2, 1.04, 0],
				["pool_deer", 1901.0, 139.0, 1.15, 3.2, 0.98, 1],
				["mist_crane", 1888.0, 132.0, 1.25, 3.5, 1.04, 0],
				["mist_crane", 1891.0, 127.0, 1.55, 3.5, 0.98, 1],
				["petal_moth", 1860.0, 122.0, 0.45, 3.0, 1.06, 0],
				["petal_moth", 1872.0, 130.0, 1.65, 3.0, 1.00, 1],
				["petal_moth", 1882.0, 116.0, -0.55, 3.0, 1.02, 2],
				["giant_honeybee", 1874.0, 112.0, 0.75, 2.4, 1.04, 0],
				["giant_honeybee", 1876.0, 114.0, -0.45, 2.4, 0.98, 1],
				["lotus_carp", 1916.0, 142.0, 0.55, 4.5, 1.06, 0],
				["lotus_carp", 1920.0, 147.0, 1.35, 4.5, 1.00, 1],
				["lotus_carp", 1912.0, 149.0, -0.75, 4.5, 1.02, 2],
				["yak", 1848.0, 98.0, 0.95, 5.0, 1.04, 0],
				["yak", 1854.0, 94.0, 1.15, 5.0, 0.96, 1],
				["plateau_kiang", 1836.0, 136.0, 0.85, 6.0, 1.02, 0],
				["plateau_kiang", 1840.0, 142.0, 1.05, 6.0, 0.96, 1],
				["bone_eater", 1920.0, 145.0, 0.35, 26.0, 1.04, 0],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_v[0]), float(sp_v[1]), float(sp_v[2]), float(sp_v[3]), float(sp_v[4]), float(sp_v[5]), int(sp_v[6]))

		"passes":
			# +5,050 m Tibetan Granite & White-Marble Pilgrim Saddle framed by Eroded Glaciated Snow-Couloir Massifs, Mani walls, twin Chortens & Golden Takin!
			_place_oh_range(_oh_root, sampler, 55.0, 145.0, 660.0, 280.0, 178.0, "oidong_alpine", 121, -1.92, 3.6, 52.0, -1.0, 0.1, 0.4, true)
			_place_crag(_oh_root, sampler, -38.0, 102.0, 44.0, 26.0, 34.0, "oidong_alpine", 122, 0.45, false, true)
			_place_crag(_oh_root, sampler, -48.0, 146.0, 18.0, 11.0, 14.0, "marble_white", 123, 0.85, false, false)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 3

			var sh1 := _fauna.call("place_chorten_shrine", _oh_root, sampler, -94.0, 182.0, 4, 9.5, 0.92, 0.35) as Node3D
			var sh2 := _fauna.call("place_chorten_shrine", _oh_root, sampler, -68.0, 164.0, 4, 8.5, 0.76, -0.45) as Node3D
			if sh1 != null and sh2 != null and sh1.has_meta("tie") and sh2.has_meta("tie"):
				_oh_root.add_child(OvShrine.flag_line(sh1.get_meta("tie") as Vector3, sh2.get_meta("tie") as Vector3, 0.06))
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 2
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Oidong_ZenGraniteTriadAndManiWall", -86.0, 190.0, 0.48, 1.05) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Oidong_CourierRelayStele", -106.0, 194.0, -0.35, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -80.0, 177.0, -1.35, 4.5, 1.05)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -74.0, 183.0, -1.65, 4.5, 0.96)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -64.0, 171.0, -1.15, 5.0, 0.92)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", -102.0, 188.0, 1.15, 3.0, 1.02)
			for sp_p: Array in [
				["yak", -110.0, 204.0, 0.85, 5.5, 1.04, 0],
				["yak", -116.0, 210.0, 1.05, 5.5, 0.98, 1],
				["yak", -104.0, 208.0, 0.65, 5.5, 0.72, 2],
				["alpaca", -96.0, 198.0, 0.95, 4.5, 1.02, 0],
				["alpaca", -92.0, 202.0, 1.15, 4.5, 0.96, 1],
				["plateau_kiang", -124.0, 176.0, 0.55, 6.5, 1.02, 0],
				["plateau_kiang", -118.0, 170.0, 0.75, 6.5, 0.96, 1],
				["bone_eater", -80.0, 176.0, 0.35, 24.0, 1.06, 0],
				["bone_eater", -64.0, 168.0, 2.25, 26.0, 0.98, 1],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_p[0]), float(sp_p[1]), float(sp_p[2]), float(sp_p[3]), float(sp_p[4]), float(sp_p[5]), int(sp_p[6]))

		"hearths":
			# +4,330 m Cold Hearths 96 degC Boiling Sapphire Spring, Scalloped Geyserite Rimstone Disc & Glaciated Tibetan-Granite Cirque Backdrop!
			_build_sinter_spring_disc(_oh_root, sampler, -92.0, 246.0, 17.5, 3, stats)
			_place_oh_range(_oh_root, sampler, 45.0, 165.0, 640.0, 270.0, 186.0, "oidong_alpine", 131, -2.05, 3.4, 54.0, -1.0, 0.1, 0.4, true)
			_place_crag(_oh_root, sampler, -36.0, 302.0, 38.0, 22.0, 30.0, "oidong_alpine", 132, -0.4, false, true)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 2

			if _fauna.call("place_chorten_shrine", _oh_root, sampler, -120.0, 252.0, 4, 8.5, 0.82, 0.45) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "GreatWheelRoot", -114.0, 264.0, 0.65, 0.85) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			# Peaceful Cold-Hearths vent-disc guild (`fin_mouse`, `fin_owl`, `cinder_crawler`) + `mist_crane`, `yak` & `golden_takin` (0 `hearth_stalker`!)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -109.0, 258.0, 0.95, 3.8, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -118.0, 270.0, 0.85, 5.0, 1.02)
			for sp_h: Array in [
				["mist_crane", -105.0, 262.0, 1.25, 3.8, 1.04, 0],
				["mist_crane", -101.0, 265.0, 1.05, 3.8, 0.98, 1],
				["yak", -126.0, 274.0, 0.70, 5.5, 1.04, 0],
				["yak", -131.0, 270.0, 0.90, 5.5, 0.96, 1],
				["fin_mouse", -108.0, 240.0, 0.45, 2.6, 1.08, 0],
				["fin_mouse", -104.0, 236.0, 1.35, 2.6, 1.00, 1],
				["fin_mouse", -78.0, 254.0, -0.75, 2.6, 1.04, 2],
				["fin_owl", -92.0, 246.0, 0.25, 18.0, 1.06, 0],
				["fin_owl", -94.0, 244.0, 2.15, 20.0, 1.00, 1],
				["fin_owl", -88.0, 250.0, 4.05, 19.0, 0.96, 2],
				["cinder_crawler", -111.0, 246.0, 0.65, 3.2, 1.04, 0],
				["cinder_crawler", -108.0, 252.0, 1.45, 3.2, 0.96, 1],
				["cinder_crawler", -74.0, 242.0, -1.15, 3.2, 1.00, 2],
				["bone_eater", -92.0, 246.0, 1.15, 28.0, 1.04, 0],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_h[0]), float(sp_h[1]), float(sp_h[2]), float(sp_h[3]), float(sp_h[4]), float(sp_h[5]), int(sp_h[6]))


# ==============================================================================
# 5. STAGING HIGH RIFT (`valley`, `mirror`, `wedge`, `coulee`, `gjar`)
# ==============================================================================

func _stage_highrift_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"valley":
			# The Caldron & 4-Tier 3D Opaline Sinter Cataract emerging from an Eroded Glaciated High-Rift Gorge Headwall!
			_place_oh_range(_oh_root, sampler, 185.0, -240.0, 720.0, 290.0, 196.0, "highrift_alpine", 200, 0.44, 3.8, 62.0, 0.46, 0.11, 0.42, true)
			var tiers := [
				[Vector2(288.0, -196.0), 42.0, 24.0],
				[Vector2(254.0, -152.0), 46.0, 20.0],
				[Vector2(222.0, -108.0), 50.0, 16.0],
				[Vector2(192.0, -68.0), 54.0, 12.0],
			]
			var prev_lip := Vector3.ZERO
			for ti: int in range(tiers.size()):
				var tspec: Array = tiers[ti]
				var p2: Vector2 = tspec[0]
				var rw := float(tspec[1])
				var rh := float(tspec[2])
				_place_crag(_oh_root, sampler, p2.x, p2.y, rw, rh, 26.0, "sinter_opaline", 201 + ti, -0.68, false, false)
				var ty := maxf(2581.0, float(sampler.call("terrain_h", p2.x, p2.y))) + rh * 0.68
				var cur_pt := Vector3(p2.x, ty, p2.y)
				if ti > 0:
					_add_waterfall_curtain(_oh_root, "OpalineCataractTier_%d" % ti, prev_lip, cur_pt, 16.0 + float(ti) * 2.5, 22.0 + float(ti) * 3.0, 22.0)
				prev_lip = cur_pt
			var pool_wl := maxf(2580.1, float(sampler.call("water_h", 145.0, -20.0)))
			_add_waterfall_curtain(_oh_root, "OpalineCataractPlunge", prev_lip, Vector3(168.0, pool_wl, -38.0), 24.0, 34.0, 36.0)
			_fauna.call("add_steam_wisp_column", _oh_root, 264.0, pool_wl + 0.3, 64.0, 7.5, 2.8)
			_fauna.call("add_steam_wisp_column", _oh_root, 298.0, pool_wl + 0.5, 112.0, 6.2, 2.2)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 6

			# Dry eastern sinter shore (`x = 326..344, z = 132..162`, `terrain_h = 2581.0..2583.0 > wl 2580.0`): Chorten + cranes + musk-deer!
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 330.0, 140.0, 4, 8.5, 0.80, -0.65) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 318.0, 134.0, -0.55, 4.0, 1.05)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 322.0, 144.0, -0.35, 4.0, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", 336.0, 150.0, -0.65, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 334.0, 156.0, -0.45, 3.0, 1.04)
			for sp_hv: Array in [
				["sinter_strider", 312.0, 128.0, -0.65, 3.5, 1.04, 0],
				["sinter_strider", 315.0, 136.0, -0.45, 3.5, 0.98, 1],
				["sinter_strider", 308.0, 122.0, -0.85, 3.5, 1.02, 2],
				["cinnabar_brine_shrimp", 296.0, 118.0, 0.35, 4.0, 1.15, 0],
				["cinnabar_brine_shrimp", 300.0, 124.0, 1.25, 4.0, 1.08, 1],
				["cinnabar_brine_shrimp", 292.0, 112.0, -0.75, 4.0, 1.12, 2],
				["cinnabar_brine_shrimp", 288.0, 120.0, 2.05, 4.0, 1.04, 3],
				["ice_lake_char", 274.0, 96.0, 0.45, 6.5, 1.04, 0],
				["ice_lake_char", 280.0, 102.0, 0.95, 6.5, 0.96, 1],
				["fin_mouse", 328.0, 132.0, -0.55, 2.5, 1.06, 0],
				["fin_mouse", 332.0, 126.0, 0.75, 2.5, 1.00, 1],
				["fin_owl", 280.0, 88.0, 0.25, 20.0, 1.06, 0],
				["fin_owl", 268.0, 72.0, 2.35, 22.0, 0.98, 1],
				["cinder_crawler", 324.0, 122.0, -0.45, 3.2, 1.02, 0],
				["cinder_crawler", 320.0, 116.0, 0.85, 3.2, 0.96, 1],
				["hearth_stalker", 342.0, 118.0, -1.05, 4.5, 1.02, 0],
				["bone_eater", 245.0, -20.0, 0.45, 26.0, 1.05, 0],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_hv[0]), float(sp_hv[1]), float(sp_hv[2]), float(sp_hv[3]), float(sp_hv[4]), float(sp_hv[5]), int(sp_hv[6]))

		"mirror":
			# Continuous 2-Tier Naturally-Eroded High-Rift Fault-Mirror Cordillera:
			#   Tier 1 (Mid): Continuous 1,160 m normal-fault escarpment with lower triangular slickenside steel-hematite fault-mirror facets,
			#                 incised V-shaped cross-fault drainage gullies & weathered russet-grey scree fans (`0` shark-tooth cones, `0` red spikes!).
			#   Tier 2 (Far): Soaring 1,720 m Himalayan-scale glaciated snow-couloir High-Rift cordillera crowning the full northern skyline!
			_place_oh_range(_oh_root, sampler, -152.0, -48.0, 1160.0, 290.0, 156.0, "highrift_fault_mirror", 221, -0.20, 4.4, 52.0, -1.0, 0.1, 0.14, true)
			_place_oh_range(_oh_root, sampler, -88.0, -395.0, 1720.0, 460.0, 315.0, "highrift_alpine", 224, -0.22, 5.2, 92.0, -1.0, 0.1, 0.14, true)
			_build_sinter_spring_disc(_oh_root, sampler, -206.0, 232.0, 10.5, 2, stats)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 4

			if _fauna.call("place_trailside_piece", _oh_root, sampler, "VeinCamp_CoppersaltTrough", -222.0, 246.0, 0.45, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, -252.0, 236.0, 3, 8.0, 0.78, 0.25) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -218.0, 254.0, 0.35, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -212.0, 256.0, 0.65, 4.5, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", -228.0, 242.0, 0.45, 5.5, 1.02)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -192.0, 218.0, -0.35, 5.5, 1.0)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", -232.0, 252.0, 0.25, 3.2, 1.02)
			for sp_hm: Array in [
				["sinter_strider", -202.0, 244.0, 0.35, 3.2, 1.04, 0],
				["sinter_strider", -196.0, 238.0, 0.65, 3.2, 0.98, 1],
				["cinnabar_brine_shrimp", -198.0, 268.0, 0.45, 4.5, 1.12, 0],
				["cinnabar_brine_shrimp", -204.0, 274.0, 1.35, 4.5, 1.05, 1],
				["cinnabar_brine_shrimp", -192.0, 272.0, -0.65, 4.5, 1.08, 2],
				["ice_lake_char", -186.0, 282.0, 0.55, 7.0, 1.04, 0],
				["ice_lake_char", -194.0, 288.0, 0.95, 7.0, 0.96, 1],
				["fin_mouse", -214.0, 224.0, 0.45, 2.4, 1.05, 0],
				["fin_mouse", -196.0, 226.0, -0.65, 2.4, 0.98, 1],
				["fin_owl", -206.0, 232.0, 0.35, 18.0, 1.04, 0],
				["fin_owl", -202.0, 228.0, 2.45, 20.0, 0.98, 1],
				["cinder_crawler", -216.0, 234.0, 0.75, 2.8, 1.02, 0],
				["plateau_kiang", -174.0, 196.0, -0.45, 6.5, 1.02, 0],
				["plateau_kiang", -168.0, 190.0, -0.25, 6.5, 0.96, 1],
				["cloud_leopard", -162.0, 148.0, -0.65, 4.5, 1.05, 0],
				["bone_eater", -175.0, 115.0, 0.25, 28.0, 1.06, 0],
				["bone_eater", -195.0, 135.0, 2.25, 26.0, 0.98, 1],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_hm[0]), float(sp_hm[1]), float(sp_hm[2]), float(sp_hm[3]), float(sp_hm[4]), float(sp_hm[5]), int(sp_hm[6]))

		"wedge":
			# +4,200 m Dorsal Wedge Median Horst: Continuous Glaciated Horst Cordillera, weathered granite tors, stone polygons & Golden Takin!
			_place_oh_range(_oh_root, sampler, 275.0, 505.0, 680.0, 280.0, 182.0, "highrift_alpine", 240, -2.42, 3.6, 56.0, -1.0, 0.1, 0.4, true)
			_place_crag(_oh_root, sampler, 248.0, 462.0, 42.0, 22.0, 34.0, "oidong_alpine", 241, -0.45, false, true)
			_place_crag(_oh_root, sampler, 152.0, 474.0, 32.0, 16.0, 26.0, "oidong_alpine", 243, 0.75, false, false)
			_build_periglacial_polygons(158.0, 396.0, 16, 36.0, sampler)
			_build_aufeis_shelves(198.0, 424.0, 7, 26.0, sampler)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 5

			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 152.0, 386.0, 4, 8.5, 0.80, 0.55) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", 146.0, 392.0, 1.25, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", 156.0, 398.0, 0.95, 4.5, 0.96)
			for sp_hw: Array in [
				["colonnade_pika", 154.0, 390.0, 0.65, 2.2, 1.12, 0],
				["colonnade_pika", 159.0, 394.0, 1.35, 2.2, 1.05, 1],
				["colonnade_pika", 163.0, 399.0, -0.55, 2.2, 1.08, 2],
				["colonnade_pika", 149.0, 396.0, 2.05, 2.2, 1.00, 3],
				["frost_trunker", 174.0, 406.0, 0.95, 5.5, 1.05, 0],
				["frost_trunker", 180.0, 411.0, 1.15, 5.5, 0.98, 1],
				["frost_trunker", 170.0, 413.0, 0.75, 5.5, 0.70, 2],
				["plateau_kiang", 166.0, 382.0, 1.10, 6.0, 1.02, 0],
				["plateau_kiang", 172.0, 378.0, 1.30, 6.0, 0.96, 1],
				["gapebill", 204.0, 438.0, -2.15, 4.5, 1.04, 0],
				["cloud_leopard", 158.0, 446.0, -1.65, 4.5, 1.02, 0],
				["bone_eater", 190.0, 418.0, 0.45, 24.0, 1.06, 0],
				["bone_eater", 215.0, 435.0, 2.45, 26.0, 0.98, 1],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_hw[0]), float(sp_hw[1]), float(sp_hw[2]), float(sp_hw[3]), float(sp_hw[4]), float(sp_hw[5]), int(sp_hw[6]))

		"coulee":
			# Fire-and-Ice Blocky Andesite Coulee Bench + Soaring Glaciated Snow-Couloir High-Rift Cordillera behind it + Aufeis & Geyser Cone!
			_place_oh_range(_oh_root, sampler, -285.0, 138.0, 340.0, 145.0, 42.0, "coulee_andesite_mtn", 250, -0.68, 4.6, 22.0, -1.0, 0.1, 0.4, false, true)
			_place_oh_range(_oh_root, sampler, -185.0, 18.0, 820.0, 320.0, 215.0, "highrift_alpine", 254, -0.70, 3.8, 64.0, -1.0, 0.1, 0.4, true)
			_build_aufeis_shelves(-332.0, 234.0, 11, 44.0, sampler)
			_build_sinter_spring_disc(_oh_root, sampler, -288.0, 196.0, 8.5, 3, stats)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 5

			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -358.0, 248.0, 1.15, 5.0, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -348.0, 244.0, 1.45, 5.0, 0.96)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", -372.0, 254.0, 1.05, 3.2, 1.02)
			for sp_hc: Array in [
				["reindeer", -364.0, 258.0, 1.20, 5.5, 1.04, 0],
				["reindeer", -369.0, 262.0, 1.00, 5.5, 0.98, 1],
				["reindeer", -359.0, 264.0, 1.35, 5.5, 0.94, 2],
				["cavern_leaper", -306.0, 182.0, 0.85, 3.5, 1.04, 0],
				["cavern_leaper", -312.0, 188.0, 1.15, 3.5, 0.96, 1],
				["colonnade_pika", -324.0, 212.0, 0.65, 2.2, 1.08, 0],
				["colonnade_pika", -319.0, 208.0, -0.55, 2.2, 1.02, 1],
				["frost_trunker", -342.0, 236.0, 0.95, 5.0, 1.02, 0],
				["frost_trunker", -336.0, 240.0, 1.15, 5.0, 0.96, 1],
				["fin_mouse", -296.0, 198.0, 0.45, 2.4, 1.06, 0],
				["fin_mouse", -282.0, 202.0, -0.75, 2.4, 1.00, 1],
				["fin_owl", -288.0, 196.0, 0.35, 18.0, 1.05, 0],
				["cinder_crawler", -298.0, 194.0, 0.65, 2.8, 1.02, 0],
				["cinder_crawler", -280.0, 192.0, -1.05, 2.8, 0.96, 1],
				["hearth_stalker", -274.0, 206.0, 2.15, 4.5, 1.02, 0],
				["gapebill", -316.0, 168.0, 0.75, 4.5, 1.02, 0],
				["bone_eater", -296.0, 178.0, 0.45, 26.0, 1.05, 0],
			]:
				_xa_fauna.call("spawn_species", _oh_root, sampler, str(sp_hc[0]), float(sp_hc[1]), float(sp_hc[2]), float(sp_hc[3]), float(sp_hc[4]), float(sp_hc[5]), int(sp_hc[6]))

		"gjar":
			# The Singing Gjar: 310 m Columnar-Basalt Chasm + Emergent Crystal Terrace (`y = 3395.35 > wl 3394.0`) + Amethyst Druzes & Wind-Harp Pipes!
			_build_singing_gjar_chasm_setpiece(sampler, stats)


func _build_periglacial_polygons(cx: float, cz: float, count: int, rad_m: float, sampler: RefCounted) -> void:
	## Terrain-conformed sorted-stone frost-wedge polygons (`0` primitive TorusMesh rings, `0` floating edges on slopes!).
	for mat_idx: int in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var has_tris := false
		var rng := KRand.Stream.new(0x57454447)
		for i: int in range(count):
			var r := 4.0 + rng.next() * rad_m
			var a := rng.next() * TAU
			var pr := 1.8 + rng.next() * 2.2
			var yaw0 := rng.next() * TAU
			if (i % 2) != mat_idx:
				continue
			var px := cx + cos(a) * r
			var pz := cz + sin(a) * r
			if float(sampler.call("water_h", px, pz)) > float(sampler.call("terrain_h", px, pz)) - 0.1:
				continue
			var rw := 0.30
			for si: int in 6:
				var a0 := yaw0 + float(si) * TAU / 6.0
				var a1 := yaw0 + float(si + 1) * TAU / 6.0
				var po0 := Vector2(px + cos(a0) * pr, pz + sin(a0) * pr)
				var po1 := Vector2(px + cos(a1) * pr, pz + sin(a1) * pr)
				var pc0 := Vector2(px + cos(a0) * (pr - rw * 0.5), pz + sin(a0) * (pr - rw * 0.5))
				var pc1 := Vector2(px + cos(a1) * (pr - rw * 0.5), pz + sin(a1) * (pr - rw * 0.5))
				var pi0 := Vector2(px + cos(a0) * (pr - rw), pz + sin(a0) * (pr - rw))
				var pi1 := Vector2(px + cos(a1) * (pr - rw), pz + sin(a1) * (pr - rw))
				var vo0 := Vector3(po0.x, float(sampler.call("terrain_h", po0.x, po0.y)) - 0.06, po0.y)
				var vo1 := Vector3(po1.x, float(sampler.call("terrain_h", po1.x, po1.y)) - 0.06, po1.y)
				var vc0 := Vector3(pc0.x, float(sampler.call("terrain_h", pc0.x, pc0.y)) + 0.12, pc0.y)
				var vc1 := Vector3(pc1.x, float(sampler.call("terrain_h", pc1.x, pc1.y)) + 0.12, pc1.y)
				var vi0 := Vector3(pi0.x, float(sampler.call("terrain_h", pi0.x, pi0.y)) - 0.05, pi0.y)
				var vi1 := Vector3(pi1.x, float(sampler.call("terrain_h", pi1.x, pi1.y)) - 0.05, pi1.y)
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
			mi.name = "PeriglacialSortedPolygons_" + str(mat_idx)
			mi.mesh = st.commit()
			mi.material_override = _pbr_mats["granite_tor" if mat_idx == 0 else "tibasalt"]
			_oh_root.add_child(mi)


func _build_aufeis_shelves(cx: float, cz: float, count: int, rad_m: float, sampler: RefCounted) -> void:
	## Terrain-conformed laminated Aufeis river-icing sheets: every vertex hugs `maxf(terrain_h, water_h)` across
	## gentle cobble benches (`slope < 0.24`), with the outer rim tucked `-0.22 m` into the gravel (`0` floating discs!).
	var rng := KRand.Stream.new(0x41554645)
	var grp := Node3D.new()
	grp.name = "LaminatedAufeisIceSheets"
	_oh_root.add_child(grp)
	var B := RfGeo._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]

	for i: int in range(count):
		var a := float(i) / float(count) * TAU + rng.next() * 0.3
		var r := 4.0 + rng.next() * rad_m
		var px := cx + cos(a) * r
		var pz := cz + sin(a) * (r * 0.55)
		var sl_dx := absf(float(sampler.call("terrain_h", px + 3.0, pz)) - float(sampler.call("terrain_h", px - 3.0, pz))) / 6.0
		var sl_dz := absf(float(sampler.call("terrain_h", px, pz + 3.0)) - float(sampler.call("terrain_h", px, pz - 3.0))) / 6.0
		if sqrt(sl_dx * sl_dx + sl_dz * sl_dz) > 0.24:
			continue
		var rx := (2.6 + rng.next() * 3.6) * 1.30
		var rz := (2.4 + rng.next() * 3.2) * 0.86
		var yaw := rng.next() * TAU
		var cs_y := cos(yaw)
		var sn_y := sin(yaw)
		var rings := 3
		var segs := 12
		var base := V.size()
		for ri: int in range(rings + 1):
			var vr := float(ri) / float(rings)
			var lift := lerpf(0.14, -0.22, vr * vr * vr)
			for si: int in range(segs + 1):
				var us := float(si) / float(segs)
				var ang := us * TAU
				var wob := 1.0 + 0.15 * sin(ang * 3.0 + float(i)) + 0.08 * cos(ang * 5.0 - float(i))
				var lx := cos(ang) * rx * vr * wob
				var lz := sin(ang) * rz * vr * wob
				var wx := px + lx * cs_y - lz * sn_y
				var wz := pz + lx * sn_y + lz * cs_y
				var wy := maxf(float(sampler.call("terrain_h", wx, wz)), float(sampler.call("water_h", wx, wz))) + lift
				V.append(Vector3(wx, wy, wz))
				N.append(Vector3(cos(ang) * 0.14 * vr, 1.0, sin(ang) * 0.14 * vr).normalized())
				UV0.append(Vector2(wx * 0.18, wz * 0.18))
				C.append(Color(0.94, 0.98, 1.0))
		var stride := segs + 1
		for r2: int in range(rings):
			for s2: int in range(segs):
				var i0 := base + r2 * stride + s2
				var i1 := i0 + 1
				var i2 := i0 + stride
				var i3 := i2 + 1
				RfGeo._tri(B, i0, i2, i1, Vector3.UP)
				RfGeo._tri(B, i1, i2, i3, Vector3.UP)

	if not V.is_empty():
		var am := ArrayMesh.new()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_TEX_UV] = UV0
		arr[Mesh.ARRAY_COLOR] = C
		arr[Mesh.ARRAY_INDEX] = B["idx"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var sheet := MeshInstance3D.new()
		sheet.name = "ConformedAufeisIceMesh"
		sheet.mesh = am
		sheet.material_override = _pbr_mats["aufeis_ice"]
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grp.add_child(sheet)


static func _gjar_hex_caps() -> Array[Dictionary]:
	var wl := 3394.0
	var top_y := wl + 1.35
	var rng := KRand.Stream.new(0x474A4152)
	var out: Array[Dictionary] = []
	for bi: int in range(28):
		var bx_off := lerpf(138.0, 186.0, float(bi % 7) / 6.0) + (rng.next() - 0.5) * 4.5
		var bz_off := lerpf(-56.0, 6.0, float(bi / 7) / 3.0) + (rng.next() - 0.5) * 5.0
		var col_r := 4.8 + rng.next() * 3.6
		var step_h := top_y + (rng.next() - 0.3) * 0.45
		var rot_y := rng.next() * TAU
		out.append({"x": bx_off, "y": step_h, "z": bz_off, "r": col_r, "rot_y": rot_y})
	return out


func _build_singing_gjar_chasm_setpiece(sampler: RefCounted, stats: Dictionary) -> void:
	var wl := 3394.0
	var top_y := wl + 1.35
	var grp := Node3D.new()
	grp.name = "SingingGjarColumnarCrystalChasm"
	_oh_root.add_child(grp)

	# 1. Emergent dry hexagonal columnar-basalt causeway & crystal bench (`(142..186, -54..+4)`) rising +1.35 m out of Verdigris Beck!
	var rng := KRand.Stream.new(0x474A4152)
	var hex_caps: Array[Dictionary] = []
	for bi: int in range(28):
		var bx_off := lerpf(138.0, 186.0, float(bi % 7) / 6.0) + (rng.next() - 0.5) * 4.5
		var bz_off := lerpf(-56.0, 6.0, float(bi / 7) / 3.0) + (rng.next() - 0.5) * 5.0
		var col_r := 4.8 + rng.next() * 3.6
		var step_h := top_y + (rng.next() - 0.3) * 0.45
		var rot_y := rng.next() * TAU
		hex_caps.append({"x": bx_off, "y": step_h, "z": bz_off, "r": col_r})
		var col := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = col_r
		cm.bottom_radius = col_r * 1.12
		cm.height = 7.0
		cm.radial_segments = 6
		col.mesh = cm
		col.material_override = _pbr_mats["columnar_basalt"]
		col.position = Vector3(bx_off, step_h - 3.5, bz_off)
		col.rotation.y = rot_y
		grp.add_child(col)

	# Dry viewing promontory on the south side (`(114, 48)`) so the chasm hero camera stands on solid hexagonal basalt above water!
	for vi: int in range(6):
		var va := float(vi) / 6.0 * TAU
		var pcol := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 6.2; pcm.bottom_radius = 7.0; pcm.height = 6.5; pcm.radial_segments = 6
		pcol.mesh = pcm
		pcol.material_override = _pbr_mats["columnar_basalt"]
		pcol.position = Vector3(114.0 + cos(va) * 5.0, wl + 1.0 - 3.25, 48.0 + sin(va) * 5.0)
		grp.add_child(pcol)

	# 2. Soaring Hexagonal Columnar-Basalt Palisades lining BOTH jaws of the Singing Gjar fissure!
	for ci: int in range(18):
		var u := float(ci) / 17.0
		# East fissure wall (`x ~ 192..214, z = -110..+45`)
		var ex_c := 192.0 + sin(u * 9.0) * 8.0 + rng.next() * 6.0
		var ez_c := lerpf(-98.0, 38.0, u)
		var eh_c := 46.0 + float(ci % 4) * 18.0 + rng.next() * 22.0
		var er_c := 5.5 + rng.next() * 3.8
		var ecol := MeshInstance3D.new()
		var ecm := CylinderMesh.new()
		ecm.top_radius = er_c * 0.92; ecm.bottom_radius = er_c * 1.08; ecm.height = eh_c + 14.0; ecm.radial_segments = 6
		ecol.mesh = ecm
		ecol.material_override = _pbr_mats["columnar_basalt"]
		ecol.position = Vector3(ex_c, wl + eh_c * 0.5 - 7.0, ez_c)
		ecol.rotation.y = rng.next() * TAU
		grp.add_child(ecol)

		# West/North inner horst colonnade (`x ~ 72..126, z = -108..-58`) framing the fissure slot!
		var wx_c := lerpf(64.0, 148.0, u)
		var wz_c := -96.0 + cos(u * 7.0) * 10.0
		var wh_c := 42.0 + float((ci + 2) % 4) * 16.0 + rng.next() * 18.0
		var wr_c := 5.2 + rng.next() * 3.6
		var wcol := MeshInstance3D.new()
		var wcm := CylinderMesh.new()
		wcm.top_radius = wr_c * 0.92; wcm.bottom_radius = wr_c * 1.08; wcm.height = wh_c + 14.0; wcm.radial_segments = 6
		wcol.mesh = wcm
		wcol.material_override = _pbr_mats["columnar_basalt"]
		wcol.position = Vector3(wx_c, wl + wh_c * 0.5 - 7.0, wz_c)
		wcol.rotation.y = rng.next() * TAU
		grp.add_child(wcol)

	# 3. Giant Sparkling Purple Amethyst Geode Druze Clusters & Translucent Bladed-Quartz Aeolian Crystal Combs on the Dry Terrace!
	var crystal_clusters := [
		Vector2(174.0, -42.0),
		Vector2(180.0, -30.0),
		Vector2(166.0, -50.0),
		Vector2(183.0, -18.0),
		Vector2(154.0, -48.0),
	]
	for cl_pt: Vector2 in crystal_clusters:
		for ki: int in range(9):
			var is_amethyst := (ki % 2 == 0)
			var blade := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			var br := (0.48 + rng.next() * 0.58) if is_amethyst else (0.26 + rng.next() * 0.34)
			var bh := (2.6 + rng.next() * 3.2) if is_amethyst else (3.6 + rng.next() * 3.8)
			bcm.bottom_radius = br
			bcm.top_radius = br * 0.06
			bcm.height = bh
			bcm.radial_segments = 6
			blade.mesh = bcm
			blade.material_override = _pbr_mats["amethyst_druze" if is_amethyst else "quartz_comb"]
			var ang_k := float(ki) / 9.0 * TAU + rng.next() * 0.4
			var dist_k := 0.4 + rng.next() * 2.2
			blade.position = Vector3(cl_pt.x + cos(ang_k) * dist_k, top_y + bh * 0.38 - 0.3, cl_pt.y + sin(ang_k) * dist_k)
			blade.rotation_degrees = Vector3(-24.0 + rng.next() * 48.0, rng.next() * 360.0, -24.0 + rng.next() * 48.0)
			grp.add_child(blade)

	# 4. Singing Gjar Wind-Harp Pipes, Fellgang Vug Shrine, Chorten & Peaceful Mountain Fauna placed directly on the dry crystal terrace!
	_ensure_trail_on_terrace("SingingGjar_WindHarpPipes", Vector3(166.0, top_y + 0.05, -36.0), -0.55, 1.12, stats)
	_ensure_trail_on_terrace("SingingGjar_FellgangVugShrine", Vector3(172.0, top_y + 0.05, -44.0), -0.75, 1.08, stats)
	var h_terrace := func(_px: float, _pz: float) -> float:
		return top_y
	if OvShrine.shrine(_oh_root, Vector3(156.0, top_y + 0.05, -32.0), h_terrace, 3, 7.5, 0.78, -0.45) != null:
		stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

	var c10: Dictionary = hex_caps[10]
	var c11: Dictionary = hex_caps[11]
	var c15: Dictionary = hex_caps[15]
	var takin := _fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", float(c10["x"]), float(c10["z"]), -0.45, 0.0, 1.04) as Node3D
	if takin != null:
		takin.position = Vector3(float(c10["x"]) + 0.4, float(c10["y"]) + 0.01, float(c10["z"]) - 0.3)
	var pheas := _fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", float(c11["x"]), float(c11["z"]), -0.55, 0.0, 1.06) as Node3D
	if pheas != null:
		pheas.position = Vector3(float(c11["x"]) - 0.5, float(c11["y"]) + 0.01, float(c11["z"]) + 0.4)
	var crane := _fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", float(c15["x"]), float(c15["z"]), -0.45, 0.0, 1.04) as Node3D
	if crane != null:
		crane.position = Vector3(float(c15["x"]), float(c15["y"]) + 0.01, float(c15["z"]))

	# Singing Gjar endemic basalt-joint climbers (`colonnade_pika`, `cavern_leaper`) seated flush on exact hex column caps (`hex_caps[9]`, `[8]`, `[12]`, `[16]`)!
	var c9: Dictionary = hex_caps[9]
	var c8: Dictionary = hex_caps[8]
	var c12: Dictionary = hex_caps[12]
	var c16: Dictionary = hex_caps[16]
	for gj_p: Array in [
		["colonnade_pika", Vector3(float(c9["x"]) - 0.85, float(c9["y"]) + 0.01, float(c9["z"]) + 0.65), -0.65, 1.22],
		["colonnade_pika", Vector3(float(c9["x"]) + 0.45, float(c9["y"]) + 0.01, float(c9["z"]) + 0.25), -0.85, 1.15],
		["colonnade_pika", Vector3(float(c9["x"]) - 0.25, float(c9["y"]) + 0.01, float(c9["z"]) - 0.85), 0.35, 1.12],
		["colonnade_pika", Vector3(float(c12["x"]) + 0.5, float(c12["y"]) + 0.01, float(c12["z"]) - 0.4), -0.85, 1.15],
		["colonnade_pika", Vector3(float(c16["x"]) - 0.4, float(c16["y"]) + 0.01, float(c16["z"]) + 0.5), 0.25, 1.12],
		["cavern_leaper", Vector3(float(c9["x"]) + 1.15, float(c9["y"]) + 0.01, float(c9["z"]) - 0.75), -0.75, 1.04],
		["cavern_leaper", Vector3(float(c8["x"]) + 0.6, float(c8["y"]) + 0.01, float(c8["z"]) + 0.4), -0.35, 0.98],
		["cavern_leaper", Vector3(float(c12["x"]) - 0.8, float(c12["y"]) + 0.01, float(c12["z"]) + 0.6), -0.95, 1.06],
		["cavern_leaper", Vector3(float(c16["x"]) + 0.9, float(c16["y"]) + 0.01, float(c16["z"]) - 0.5), 0.35, 0.96],
	]:
		_xa_fauna.call("spawn_perched_at", _oh_root, str(gj_p[0]), gj_p[1] as Vector3, float(gj_p[2]), float(gj_p[3]))
	for gj_w: Array in [
		["bone_eater", 158.0, -24.0, 0.35, 22.0, 1.06, 0],
		["bone_eater", 172.0, -40.0, 2.25, 24.0, 1.00, 1],
		["cinnabar_brine_shrimp", 132.0, 12.0, 0.45, 3.8, 1.12, 0],
		["cinnabar_brine_shrimp", 128.0, 18.0, 1.35, 3.8, 1.05, 1],
		["cinnabar_brine_shrimp", 136.0, 8.0, -0.65, 3.8, 1.08, 2],
		["ice_lake_char", 126.0, 24.0, 0.55, 6.0, 1.04, 0],
		["ice_lake_char", 130.0, 28.0, 0.95, 6.0, 0.96, 1],
	]:
		_xa_fauna.call("spawn_species", _oh_root, sampler, str(gj_w[0]), float(gj_w[1]), float(gj_w[2]), float(gj_w[3]), float(gj_w[4]), float(gj_w[5]), int(gj_w[6]))

	_fauna.call("add_steam_wisp_column", _oh_root, 142.0, wl + 0.1, -22.0, 6.5, 2.4)
	stats["landmarks_built"] = int(stats["landmarks_built"]) + 6


func _ensure_trail_on_terrace(piece_name: String, pos: Vector3, yaw: float, sc: float, stats: Dictionary) -> void:
	var n := _fauna.call("place_trailside_piece", _oh_root, _active_sampler, piece_name, pos.x, pos.z, yaw, sc) as Node3D
	if n != null:
		n.position = pos
		stats["shrines_placed"] = int(stats["shrines_placed"]) + 1


# ==============================================================================
# 6. 5-STAGE (`seedling`..`veteran`) FLORA POPULATION ACROSS ALL 9 STATIONS
# ==============================================================================

func _populate_oh_flora(biome_id: String, station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var hero := curated_hero_override(biome_id, station_id, sampler)
	var cam_v: Vector3 = hero.get("eye", Vector3.ZERO)
	var tgt_v: Vector3 = hero.get("target", Vector3.ZERO)
	var focus := Vector2(cam_v.x, cam_v.z).lerp(Vector2(tgt_v.x, tgt_v.z), 0.45)

	var rng := KRand.Stream.new(0x4F485200 + (biome_id + ":" + station_id).hash())
	var stages := OhFlora.STAGES
	var placements := {}

	var woody_pool: Array = []
	var under_pool: Array = []
	var tree_goal := 0
	var under_goal := 110
	var lotus_goal := 0
	var max_rad := 145.0

	if biome_id == "oidong":
		match station_id:
			"lotus-mirror":
				woody_pool = ["shangri_cherry", "shangri_cherry", "jade_bamboo", "temple_cedar"]
				under_pool = ["himalayan_blue_poppy", "himalayan_blue_poppy"]
				tree_goal = 58; under_goal = 120; lotus_goal = 75
			"valley":
				woody_pool = ["shangri_cherry", "jade_bamboo", "temple_cedar", "rift_larch"]
				under_pool = ["himalayan_blue_poppy", "geyserite_beadcap"]
				tree_goal = 54; under_goal = 115; lotus_goal = 22
			"passes":
				# Treeless +5,050 m Tibetan granite pass: 5-stage Glass-Bract Snow Lotuses & Himalayan Sky-Blue Poppies!
				woody_pool = []
				under_pool = ["snow_lotus_rosette", "snow_lotus_rosette", "himalayan_blue_poppy"]
				tree_goal = 0; under_goal = 155
			"hearths":
				# +4,330 m Cold Hearths disc: concentric 5-stage Cold-Hearth Thermal Spindles, Bead-Caps & Snow Lotuses!
				focus = Vector2(-92.0, 246.0)
				woody_pool = ["cold_hearth_spindle"]
				under_pool = ["geyserite_beadcap", "snow_lotus_rosette"]
				tree_goal = 36; under_goal = 135; max_rad = 68.0
	elif biome_id == "highrift":
		match station_id:
			"valley":
				woody_pool = ["opal_cane", "opal_cane", "cold_hearth_spindle"]
				under_pool = ["geyserite_beadcap", "himalayan_blue_poppy"]
				tree_goal = 52; under_goal = 135
			"mirror":
				woody_pool = ["rift_larch", "rift_larch", "rift_larch", "opal_cane"]
				under_pool = ["geyserite_beadcap", "himalayan_blue_poppy"]
				tree_goal = 84; under_goal = 140
			"wedge":
				woody_pool = []
				under_pool = ["snow_lotus_rosette", "himalayan_blue_poppy"]
				tree_goal = 0; under_goal = 145
			"coulee":
				woody_pool = ["rift_larch", "opal_cane"]
				under_pool = ["geyserite_beadcap", "snow_lotus_rosette"]
				tree_goal = 34; under_goal = 125
			"gjar":
				woody_pool = ["opal_cane"]
				under_pool = ["snow_lotus_rosette", "himalayan_blue_poppy"]
				tree_goal = 22; under_goal = 130

	var cam_2d := Vector2(cam_v.x, cam_v.z)
	var tgt_2d := Vector2(tgt_v.x, tgt_v.z)

	# 1. Woody / Tall Thermal 5-stage cohorts (strictly keeping camera sightline cone open!)
	var tries := 0
	while int(stats["trees_placed"]) < tree_goal and tries < tree_goal * 10:
		tries += 1
		var rad := (15.0 if station_id == "hearths" else 16.0) + pow(rng.next(), 0.76) * max_rad
		if station_id == "hearths":
			rad = 14.5 + rng.next() * 24.0
		var ang := rng.next() * TAU
		var px := clampf(focus.x + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
		var pz := clampf(focus.y + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
		var seg := tgt_2d - cam_2d
		var u_s := clampf((Vector2(px, pz) - cam_2d).dot(seg) / maxf(seg.length_squared(), 1.0), 0.0, 1.0)
		if Vector2(px, pz).distance_to(cam_2d + seg * u_s) < 12.0 and u_s < 0.65:
			continue
		var sp := String(woody_pool[int(rng.next() * float(woody_pool.size())) % woody_pool.size()])
		var st_idx := int(stats["trees_placed"]) % 5 if int(stats["trees_placed"]) < 25 else int(rng.next() * 5.0) % 5
		_queue_oh_plant(placements, sp, String(stages[st_idx]), px, pz, sampler, rng, stats, true, false)

	# 2. Understory / Alpine Snow-Lotus & Blue-Poppy 5-stage cohorts
	var utries := 0
	while int(stats["understory_placed"]) < under_goal and utries < under_goal * 8:
		utries += 1
		var rad2 := 5.0 + pow(rng.next(), 0.80) * (max_rad * 0.92)
		var ang2 := rng.next() * TAU
		var ux := clampf(focus.x + cos(ang2) * rad2, bx.x + 10.0, bx.z - 10.0)
		var uz := clampf(focus.y + sin(ang2) * rad2, bx.y + 10.0, bx.w - 10.0)
		if station_id == "hearths" and Vector2(ux + 92.0, uz - 246.0).length() < 12.0:
			continue
		var usp := String(under_pool[int(rng.next() * float(under_pool.size())) % under_pool.size()])
		var ust_idx := int(stats["understory_placed"]) % 5 if int(stats["understory_placed"]) < 25 else int(rng.next() * 5.0) % 5
		_queue_oh_plant(placements, usp, String(stages[ust_idx]), ux, uz, sampler, rng, stats, false, false)

	# 3. Floating 3D Giant Lotus beds on Oidong pools (`lotus-mirror` & `valley`)
	var placed_lotus := 0
	var ltries := 0
	var lcenter := Vector2(412.0, 42.0) if station_id == "lotus-mirror" else Vector2(1914.0, 145.0)
	var lrad := 115.0 if station_id == "lotus-mirror" else 34.0
	while placed_lotus < lotus_goal and ltries < lotus_goal * 12:
		ltries += 1
		var lr := 4.0 + sqrt(rng.next()) * lrad
		var la := rng.next() * TAU
		var lx := clampf(lcenter.x + cos(la) * lr, bx.x + 10.0, bx.z - 10.0)
		var lz := clampf(lcenter.y + sin(la) * lr, bx.y + 10.0, bx.w - 10.0)
		var lst := String(stages[placed_lotus % 5])
		if _queue_oh_plant(placements, "giant_lotus_cluster", lst, lx, lz, sampler, rng, stats, false, true):
			placed_lotus += 1

	var fgrp := Node3D.new()
	fgrp.name = "OidongHighRift5StageFlora"
	_oh_root.add_child(fgrp)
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
		fgrp.add_child(mmi)


func _queue_oh_plant(
	placements: Dictionary,
	species: String,
	stage: String,
	px: float,
	pz: float,
	sampler: RefCounted,
	rng: RefCounted,
	stats: Dictionary,
	is_woody: bool,
	on_water: bool
) -> bool:
	var th := float(sampler.call("terrain_h", px, pz))
	var wh := float(sampler.call("water_h", px, pz))
	if not is_finite(th):
		return false
	var y_place := th - 0.05
	if on_water:
		var depth := wh - th
		if depth < 0.18 or depth > 3.2:
			return false
		y_place = wh + 0.01
	else:
		if wh > th - 0.06:
			return false
		var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
		if sl > (18.5 if is_woody else 25.0):
			return false
	var key := species + ":" + stage
	if not _flora_protos.has(key):
		return false
	if not placements.has(key):
		placements[key] = []
	var sc := 0.88 + float(rng.call("next")) * 0.26
	(placements[key] as Array).append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, y_place, pz)))
	var st_dict := stats["stages"] as Dictionary
	st_dict[stage] = int(st_dict.get(stage, 0)) + 1
	if is_woody:
		stats["trees_placed"] = int(stats["trees_placed"]) + 1
	else:
		stats["understory_placed"] = int(stats["understory_placed"]) + 1
	return true


# ==============================================================================
# 7. SKY-COUPLED SHANGRI-LA & HIGH-RIFT ATMOSPHERE (STRICTLY ZERO NIGHT GLOW)
# ==============================================================================

func _sync_oh_env(env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var haze_col := Color(0.78, 0.83, 0.90)
	var dens := 0.00038
	if biome_id == "oidong" and station_id in ["lotus-mirror", "valley"]:
		# Soft lilac-pearl Shangri-La lake mist reflecting the sky (strictly zero emission!)
		haze_col = Color(0.81, 0.84, 0.91)
		dens = 0.00044
	elif station_id in ["passes", "wedge", "gjar"]:
		# Razor-clear +3,700-5,050 m cold-thin high cordilleran air
		haze_col = Color(0.73, 0.80, 0.90)
		dens = 0.00028
	env.glow_bloom = 0.0
	env.glow_intensity = 0.18
	env.glow_hdr_threshold = 1.50
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.64, 0.04, night_k)
	env.fog_sun_scatter = lerpf(0.045, 0.0, night_k)
	env.fog_density = lerpf(dens * 0.72, dens * 0.32, night_k)
	env.fog_aerial_perspective = lerpf(0.11, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.09, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(0.00075, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0


func _populate_oidong_wildflowers(station_id: String, sampler: RefCounted, cam: Camera3D, stats: Dictionary) -> void:
	if _oh_root == null or sampler == null or cam == null:
		return
	var cov := 0.14
	var den := 0.95
	var far_r := 750.0
	if station_id == "hearths":
		cov = 0.10
		den = 0.45
		far_r = 520.0
	elif station_id == "passes":
		cov = 0.08
		den = 0.22
		far_r = 420.0
	var wf: Node3D = Wildflowers.new()
	wf.name = "OidongWildflowers"
	var height_fn := func(x: float, z: float) -> float:
		return float(sampler.call("terrain_h", x, z))
	var water_fn := func(x: float, z: float) -> bool:
		var th := float(sampler.call("terrain_h", x, z))
		if float(sampler.call("water_h", x, z)) > th - 0.12:
			return true
		if float(sampler.call("slope", x, z)) > 0.36:
			return true
		if station_id == "hearths" and Vector2(x + 92.0, z - 246.0).length_squared() < 196.0:
			return true
		return false
	var start_xz := Vector2(cam.global_position.x, cam.global_position.z)
	wf.call("setup", 5309 + station_id.hash(), start_xz, 56.0, height_fn, water_fn)
	wf.call("configure", {
		"palette": "pastel",
		"layout": "clusters",
		"coverage": cov,
		"cluster_m": 42.0,
		"scatter_k": 0.28,
		"density": den,
		"far_r": far_r,
	})
	_oh_root.add_child(wf)
	wf.call("rebuild")
	stats["wildflowers"] = wf.get("stats")
	wf.call("follow", func() -> Vector2:
		return Vector2(cam.global_position.x, cam.global_position.z) if is_instance_valid(cam) else wf.get("centre"))
