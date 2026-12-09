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
const OvCataract := preload("res://oidong/ov_cataract.gd")
const OvShrine := preload("res://oidong/ov_shrine.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _assets_ready := false
var _flora_protos := {}
var _flora_mats := {}
var _pbr_mats := {}
var _fauna: RefCounted = null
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
	if _oh_root != null:
		for ch: Node in _oh_root.get_children():
			_oh_root.remove_child(ch)
			ch.queue_free()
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
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_oh_env((sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)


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

	if _fauna == null:
		_fauna = OhSereneFauna.new()
	_fauna.call("ensure_materials", lib_dir, Callable(self, "_tex"))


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

	_populate_oh_flora(biome_id, station_id, sampler, stats)
	stats["fauna_species"] = (_fauna.get("species_counts") as Dictionary).size()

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
		return [{
			"label": "[Fauna] Cloud-Bamboo Red Pandas & Lotus Shore Cranes",
			"eye": p_eye + Vector3(0.0, 0.95, 0.0),
			"target": p_tgt + Vector3(0.0, 0.28, 0.0),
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
		var base_y := maxf(3395.35, float(sampler.call("terrain_h", 164.0, -34.0)))
		return [{
			"label": "[Landmark] Amethyst Vug Shrine & Singing Wind-Harp Pipes",
			"eye": Vector3(150.0, base_y + 2.2, -16.0),
			"target": Vector3(168.0, base_y + 1.8, -38.0),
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

			if tag.contains("hrcane") or tag.contains("hrnode") or tag.contains("hrbead"):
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
# 3. DEEP-ROOTED 3D GEOLOGICAL & HYDROTHERMAL LANDMARK BUILDERS
# ==============================================================================

## Builds a deeply rooted (-1.25 * ry below ground -> zero floating rock even on 45 deg cliffs!) craggy multi-spired 3D rock outcrop / tor / fault-mirror block.
static func _build_crag_massif(
	rx: float,
	ry: float,
	rz: float,
	seed_i: int,
	shear_x: float = 0.0,
	faceted_mirror: bool = false
) -> ArrayMesh:
	var B: Dictionary = RfGeo._new_buf()
	var rings := 16
	var segs := 28
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var sf := float(seed_i)

	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		# v=0 roots deeply at -1.25*ry; v=0.38 crosses ground y=0; v=1.0 reaches jagged summit spires
		var y_norm := lerpf(-1.25, 0.0, v / 0.38) if v < 0.38 else lerpf(0.0, 1.0, (v - 0.38) / 0.62)
		var u_up := clampf(y_norm, 0.0, 1.0)
		# Smooth C1 monotonic taper from wide talus apron up to sharp rocky summit crest (zero v<0.25 kink!)
		var env := 1.0 + 0.32 * pow(clampf(-y_norm / 1.25, 0.0, 1.0), 1.4) if y_norm < 0.0 else pow(clampf(1.0 - u_up * 0.86, 0.05, 1.0), 0.72)
		# Subtle horizontal structural strata benches
		var strata_step := 1.0 + 0.055 * sin(u_up * 17.0 + sf * 1.1) * (1.0 - u_up * 0.5)

		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			# Ridged-multifractal vertical jointing & buttress spurs (sharp rocky arêtes instead of smooth domes!)
			var r1 := 1.0 - absf(sin(ang * 2.0 + sf * 0.63 + u_up * 0.55))
			var r2 := 1.0 - absf(cos(ang * 3.0 - sf * 0.91 - u_up * 0.85))
			var r3 := 1.0 - absf(sin(ang * 6.0 + sf * 1.37 + u_up * 1.4))
			var rib := (0.64 + 0.34 * r1 + 0.22 * r2 + 0.10 * r3) * strata_step

			if faceted_mirror and sa > 0.12:
				# Crisp planar 76 deg slickenside fault-mirror face on the +Z sun-catching front with vertical fault grooves!
				var groove := 1.0 + 0.03 * sin(ca * 22.0 + sf)
				rib = (0.62 / maxf(0.46, sa)) * groove

			# Multi-spired irregular craggy crown height modulation
			var spire_h := 1.0 + (0.20 * sin(ang * 2.0 + sf * 0.8) + 0.14 * cos(ang * 3.0 - sf * 1.2) + 0.07 * sin(ang * 5.0 + sf)) * smoothstep(0.25, 0.92, u_up)
			var px := ca * rx * env * rib + shear_x * u_up * ry
			var pz := sa * rz * env * rib
			var py := (y_norm * spire_h if y_norm > 0.0 else y_norm) * ry

			V.append(Vector3(px, py, pz))
			N.append(Vector3.UP)
			UV0.append(Vector2(u * 4.0, v * 3.5))
			C.append(Color.WHITE)

	var stride := segs + 1
	var idx_arr: PackedInt32Array = B["idx"]
	for ri2: int in range(rings):
		for si2: int in range(segs):
			var a := base + ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			# Godot clockwise front-face winding when viewed from outside (+R looking inward): a -> b -> c and b -> d -> c
			idx_arr.append(a); idx_arr.append(b); idx_arr.append(c)
			idx_arr.append(b); idx_arr.append(d); idx_arr.append(c)
	B["idx"] = idx_arr

	var smooth_n := PackedVector3Array()
	smooth_n.resize(V.size())
	for ni: int in range(V.size()):
		smooth_n[ni] = Vector3.ZERO
	var tri_cnt := idx_arr.size() / 3
	for ti: int in range(tri_cnt):
		var ia := idx_arr[ti * 3]
		var ib := idx_arr[ti * 3 + 1]
		var ic := idx_arr[ti * 3 + 2]
		# Outward face normal for Godot CW triangle [ia, ib, ic] is (V[ic] - V[ia]).cross(V[ib] - V[ia])
		var fn := (V[ic] - V[ia]).cross(V[ib] - V[ia])
		smooth_n[ia] += fn
		smooth_n[ib] += fn
		smooth_n[ic] += fn
	for ni2: int in range(V.size()):
		var vn := smooth_n[ni2]
		smooth_n[ni2] = vn.normalized() if vn.length_squared() > 1e-10 else Vector3.UP
	# Stitch seam normals at si=0 and si=segs so UV wrap never creates a vertical seam line
	for ri3: int in range(rings + 1):
		var i0 := base + ri3 * stride
		var i1 := i0 + segs
		var avg := (smooth_n[i0] + smooth_n[i1]).normalized()
		smooth_n[i0] = avg
		smooth_n[i1] = avg

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = smooth_n
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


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
	faceted_mirror: bool = false
) -> MeshInstance3D:
	var gy := OhSereneFauna.min_corner_y(sampler, wx, wz, minf(28.0, maxf(rx, rz) * 0.55))
	var mi := MeshInstance3D.new()
	mi.name = "CragMassif_%d" % seed_i
	mi.mesh = _build_crag_massif(rx, ry, rz, seed_i, 0.12, faceted_mirror)
	mi.material_override = _pbr_mats[mat_key]
	mi.position = Vector3(wx, gy, wz)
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
			# Reinforce Longsong's Rock east/north cliff face with 3D Tibetan granite & white-marble buttresses
			_place_crag(_oh_root, sampler, 520.0, -72.0, 42.0, 44.0, 36.0, "granite_tor", 101, 0.35)
			_place_crag(_oh_root, sampler, 565.0, -108.0, 48.0, 54.0, 38.0, "granite_tor", 102, -0.25)
			_place_crag(_oh_root, sampler, 485.0, -48.0, 26.0, 28.0, 22.0, "marble_white", 103, 0.65)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 3

			# Dry eastern blossom-and-bamboo shore (`h = 1915.2..1916.8 > wl 1914.12`): Whitewashed/saffron Chorten + animated prayer flags + Longsong steles!
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 504.0, 22.0, 4, 9.5, 0.86, -0.45) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Longsong_QuietVaultStele", 514.0, 34.0, -0.62, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "Darling_PaperDryingBoards", 522.0, 42.0, -0.85, 0.95) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			# Serene terrestrial wildlife shared with Xanadu on dry shore (`(518..532, 26..40)`) + wading Cranes at the shallow water margin (`(502, 36)`)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 502.0, 34.0, -1.35, 3.0, 1.05)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 505.0, 40.0, -1.15, 3.0, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "red_panda", 522.0, 36.0, 0.85, 0.4, 1.18)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "red_panda", 523.8, 34.6, 0.55, 0.4, 1.08)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", 516.0, 28.0, -1.45, 3.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 520.5, 38.2, 0.95, 0.5, 1.08)
			var n_lm := 6
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "thermal_macaque", 528.0, 26.0, -1.3, 4.0) != null:
				n_lm += 1
			stats["fauna_total"] = n_lm

		"valley":
			# 300 m Eastern Headwall Cataract plunging into the Plunge Pool (`(1922, 145)`) + deeply rooted granite gorge crags!
			var lip_y := float(sampler.call("terrain_h", 2042.0, 148.0)) + 2.0
			var foot_y := maxf(1928.06, maxf(float(sampler.call("water_h", 1924.0, 145.0)), float(sampler.call("terrain_h", 1924.0, 145.0))))
			_add_waterfall_curtain(_oh_root, "OidongEasternHeadwallCataract", Vector3(2038.0, lip_y, 148.0), Vector3(1934.0, foot_y, 145.0), 22.0, 34.0, 34.0)
			_place_crag(_oh_root, sampler, 1992.0, 96.0, 36.0, 56.0, 30.0, "granite_tor", 111, 0.4)
			_place_crag(_oh_root, sampler, 1990.0, 194.0, 38.0, 60.0, 32.0, "granite_tor", 112, -0.35)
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
			stats["fauna_total"] = 4

		"passes":
			# +5,050 m Tibetan Granite & White-Marble Pilgrim Saddle: frost-riven tors, Mani walls, twin Chortens & Golden Takin
			_place_crag(_oh_root, sampler, -38.0, 112.0, 32.0, 36.0, 26.0, "granite_tor", 121, 0.45)
			_place_crag(_oh_root, sampler, -18.0, 236.0, 36.0, 42.0, 28.0, "granite_tor", 122, -0.55)
			_place_crag(_oh_root, sampler, -58.0, 148.0, 16.0, 18.0, 14.0, "marble_white", 123, 0.85)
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
			var n_p := 4
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "yak", -110.0, 204.0, 0.85, 5.5) != null:
				n_p += 1
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "yak", -116.0, 210.0, 1.05, 5.5) != null:
				n_p += 1
			stats["fauna_total"] = n_p

		"hearths":
			# +4,330 m Cold Hearths 96 degC Boiling Sapphire Spring, Scalloped Geyserite Rimstone Disc & Prayer Wheel Oasis
			_build_sinter_spring_disc(_oh_root, sampler, -92.0, 246.0, 17.5, 3, stats)
			_place_crag(_oh_root, sampler, -38.0, 196.0, 28.0, 26.0, 24.0, "granite_tor", 131, 0.5)
			_place_crag(_oh_root, sampler, -44.0, 294.0, 26.0, 24.0, 22.0, "granite_tor", 132, -0.4)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 2

			if _fauna.call("place_chorten_shrine", _oh_root, sampler, -120.0, 252.0, 4, 8.5, 0.82, 0.45) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_trailside_piece", _oh_root, sampler, "GreatWheelRoot", -114.0, 264.0, 0.65, 0.85) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -109.0, 258.0, 0.95, 3.8, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -105.0, 262.0, 1.25, 3.8, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -118.0, 270.0, 0.85, 5.0, 1.02)
			var n_h := 3
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "yak", -126.0, 274.0, 0.7, 5.5) != null:
				n_h += 1
			stats["fauna_total"] = n_h


# ==============================================================================
# 5. STAGING HIGH RIFT (`valley`, `mirror`, `wedge`, `coulee`, `gjar`)
# ==============================================================================

func _stage_highrift_station(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"valley":
			# The Caldron & 4-Tier 3D Opaline Sinter Cataract (`ground.sinter.opaline` + crisp streaming waterfall curtains + steaming rimstone)
			var tiers := [
				[Vector2(288.0, -196.0), 40.0, 34.0],
				[Vector2(254.0, -152.0), 44.0, 28.0],
				[Vector2(222.0, -108.0), 48.0, 22.0],
				[Vector2(192.0, -68.0), 52.0, 16.0],
			]
			var prev_lip := Vector3.ZERO
			for ti: int in range(tiers.size()):
				var tspec: Array = tiers[ti]
				var p2: Vector2 = tspec[0]
				var rw := float(tspec[1])
				var rh := float(tspec[2])
				_place_crag(_oh_root, sampler, p2.x, p2.y, rw, rh, 22.0, "sinter_opaline", 201 + ti, -0.68)
				var ty := maxf(2581.0, float(sampler.call("terrain_h", p2.x, p2.y))) + rh * 0.68
				var cur_pt := Vector3(p2.x, ty, p2.y)
				if ti > 0:
					_add_waterfall_curtain(_oh_root, "OpalineCataractTier_%d" % ti, prev_lip, cur_pt, 16.0 + float(ti) * 2.5, 22.0 + float(ti) * 3.0, 22.0)
				prev_lip = cur_pt
			var pool_wl := maxf(2580.1, float(sampler.call("water_h", 145.0, -20.0)))
			_add_waterfall_curtain(_oh_root, "OpalineCataractPlunge", prev_lip, Vector3(168.0, pool_wl, -38.0), 24.0, 34.0, 36.0)
			_fauna.call("add_steam_wisp_column", _oh_root, 264.0, pool_wl + 0.3, 64.0, 7.5, 2.8)
			_fauna.call("add_steam_wisp_column", _oh_root, 298.0, pool_wl + 0.5, 112.0, 6.2, 2.2)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 5

			# Dry eastern sinter shore (`x = 326..344, z = 132..162`, `terrain_h = 2581.0..2583.0 > wl 2580.0`): Chorten + cranes + musk-deer!
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 330.0, 140.0, 4, 8.5, 0.80, -0.65) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 318.0, 134.0, -0.55, 4.0, 1.05)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 322.0, 144.0, -0.35, 4.0, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", 336.0, 150.0, -0.65, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 334.0, 156.0, -0.45, 3.0, 1.04)
			stats["fauna_total"] = 4

		"mirror":
			# Towering Specular Steel-Black Hematitic Fault-Mirror Escarpment (`rock.hematite.mirror`) + Redbed Buttresses & Copper-Turquoise Seams
			for mi_i: int in range(6):
				var mx := -360.0 + float(mi_i) * 82.0
				var mz := -72.0 + sin(float(mi_i) * 0.9) * 14.0
				_place_crag(_oh_root, sampler, mx, mz, 56.0, 82.0 + float(mi_i % 3) * 14.0, 34.0, "hematite_mirror", 220 + mi_i, 0.05 * float(mi_i - 2), true)
				_place_crag(_oh_root, sampler, mx + 36.0, mz - 18.0, 38.0, 68.0 + float(mi_i % 2) * 16.0, 30.0, "redbed_arkose", 235 + mi_i, -0.25)
				if mi_i % 2 == 1:
					_place_crag(_oh_root, sampler, mx - 18.0, mz + 24.0, 22.0, 18.0, 14.0, "turquoise_vein", 230 + mi_i, 0.25)
			_build_sinter_spring_disc(_oh_root, sampler, -206.0, 232.0, 10.5, 2, stats)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 15

			if _fauna.call("place_trailside_piece", _oh_root, sampler, "VeinCamp_CoppersaltTrough", -222.0, 246.0, 0.45, 1.0) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1
			if _fauna.call("place_chorten_shrine", _oh_root, sampler, -252.0, 236.0, 3, 8.0, 0.78, 0.25) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -218.0, 254.0, 0.35, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", -212.0, 256.0, 0.65, 4.5, 0.98)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "cloud_musk_deer", -228.0, 242.0, 0.45, 5.5, 1.02)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -192.0, 218.0, -0.35, 5.5, 1.0)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", -232.0, 252.0, 0.25, 3.2, 1.02)
			stats["fauna_total"] = 5

		"wedge":
			# +4,200 m Dorsal Wedge Median Horst: Frost-riven tors, periglacial stone polygons, aufeis tarn collar & Golden Takin
			_place_crag(_oh_root, sampler, 266.0, 456.0, 42.0, 52.0, 32.0, "granite_tor", 241, -0.45)
			_place_crag(_oh_root, sampler, 232.0, 482.0, 32.0, 38.0, 26.0, "tibasalt", 242, 0.35)
			_place_crag(_oh_root, sampler, 148.0, 468.0, 24.0, 28.0, 20.0, "granite_tor", 243, 0.75)
			_build_periglacial_polygons(158.0, 396.0, 16, 36.0, sampler)
			_build_aufeis_shelves(198.0, 424.0, 7, 26.0, sampler)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 5

			if _fauna.call("place_chorten_shrine", _oh_root, sampler, 152.0, 386.0, 4, 8.5, 0.80, 0.55) != null:
				stats["shrines_placed"] = int(stats["shrines_placed"]) + 1

			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", 146.0, 392.0, 1.25, 4.5, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", 156.0, 398.0, 0.95, 4.5, 0.96)
			var n_w := 2
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "vicuna", 166.0, 384.0, 1.1, 6.0) != null:
				n_w += 1
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "viscacha", 138.0, 382.0, 0.8, 3.0) != null:
				n_w += 1
			stats["fauna_total"] = n_w

		"coulee":
			# Fire-and-Ice Blocky Andesite Coulee Front (`ground.lava.aa`) + Laminated Blue Aufeis Sheets + Hydrothermal Geyser Cone
			for ci: int in range(6):
				var lx := -395.0 + float(ci) * 38.0
				var lz := 142.0 + sin(float(ci) * 1.3) * 16.0
				_place_crag(_oh_root, sampler, lx, lz, 34.0, 28.0 + float(ci % 3) * 10.0, 28.0, "aa_andesite", 250 + ci, 0.35 * float(ci))
			_build_aufeis_shelves(-332.0, 234.0, 11, 44.0, sampler)
			_build_sinter_spring_disc(_oh_root, sampler, -288.0, 196.0, 8.5, 3, stats)
			stats["landmarks_built"] = int(stats["landmarks_built"]) + 7

			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -358.0, 248.0, 1.15, 5.0, 1.04)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", -348.0, 244.0, 1.45, 5.0, 0.96)
			_fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", -372.0, 254.0, 1.05, 3.2, 1.02)
			var n_c := 3
			if _fauna.call("spawn_peaceful_herbivore", _oh_root, sampler, "crater_caribou", -364.0, 258.0, 1.2, 6.5) != null:
				n_c += 1
			stats["fauna_total"] = n_c

		"gjar":
			# The Singing Gjar: 310 m Columnar-Basalt Chasm + Emergent Crystal Terrace (`y = 3395.35 > wl 3394.0`) + Amethyst Druzes & Wind-Harp Pipes!
			_build_singing_gjar_chasm_setpiece(sampler, stats)


func _build_periglacial_polygons(cx: float, cz: float, count: int, rad_m: float, sampler: RefCounted) -> void:
	var rng := KRand.Stream.new(0x57454447)
	var grp := Node3D.new()
	grp.name = "PeriglacialSortedPolygons"
	_oh_root.add_child(grp)
	for i: int in range(count):
		var r := 4.0 + rng.next() * rad_m
		var a := rng.next() * TAU
		var px := cx + cos(a) * r
		var pz := cz + sin(a) * r
		if float(sampler.call("water_h", px, pz)) > float(sampler.call("terrain_h", px, pz)) - 0.1:
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		var pr := 1.8 + rng.next() * 2.2
		tm.outer_radius = pr
		tm.inner_radius = pr - 0.28
		tm.rings = 6
		tm.ring_segments = 6
		ring.mesh = tm
		ring.material_override = _pbr_mats["granite_tor" if (i % 2 == 0) else "tibasalt"]
		ring.position = Vector3(px, py + 0.05, pz)
		ring.rotation.y = rng.next() * TAU
		ring.scale = Vector3(1.0, 0.45, 1.0)
		grp.add_child(ring)


func _build_aufeis_shelves(cx: float, cz: float, count: int, rad_m: float, sampler: RefCounted) -> void:
	var rng := KRand.Stream.new(0x41554645)
	var grp := Node3D.new()
	grp.name = "LaminatedAufeisIceSheets"
	_oh_root.add_child(grp)
	for i: int in range(count):
		var a := float(i) / float(count) * TAU + rng.next() * 0.3
		var r := 4.0 + rng.next() * rad_m
		var px := cx + cos(a) * r
		var pz := cz + sin(a) * (r * 0.55)
		var py := maxf(float(sampler.call("terrain_h", px, pz)), float(sampler.call("water_h", px, pz)))
		var slab := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var sr := 2.4 + rng.next() * 3.8
		cm.top_radius = sr
		cm.bottom_radius = sr * 1.12
		cm.height = 0.42
		cm.radial_segments = 9
		slab.mesh = cm
		slab.material_override = _pbr_mats["aufeis_ice"]
		slab.position = Vector3(px, py - 0.06, pz)
		slab.rotation.y = rng.next() * TAU
		slab.scale = Vector3(1.35, 1.0, 0.85)
		grp.add_child(slab)


func _build_singing_gjar_chasm_setpiece(sampler: RefCounted, stats: Dictionary) -> void:
	var wl := 3394.0
	var top_y := wl + 1.35
	var grp := Node3D.new()
	grp.name = "SingingGjarColumnarCrystalChasm"
	_oh_root.add_child(grp)

	# 1. Emergent dry hexagonal columnar-basalt causeway & crystal bench (`(142..186, -54..+4)`) rising +1.35 m out of Verdigris Beck!
	var rng := KRand.Stream.new(0x474A4152)
	for bi: int in range(28):
		var bx_off := lerpf(138.0, 186.0, float(bi % 7) / 6.0) + (rng.next() - 0.5) * 4.5
		var bz_off := lerpf(-56.0, 6.0, float(bi / 7) / 3.0) + (rng.next() - 0.5) * 5.0
		var col_r := 4.8 + rng.next() * 3.6
		var step_h := top_y + (rng.next() - 0.3) * 0.45
		var col := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = col_r
		cm.bottom_radius = col_r * 1.12
		cm.height = 7.0
		cm.radial_segments = 6
		col.mesh = cm
		col.material_override = _pbr_mats["columnar_basalt"]
		col.position = Vector3(bx_off, step_h - 3.5, bz_off)
		col.rotation.y = rng.next() * TAU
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

	var takin := _fauna.call("spawn_serene_species", _oh_root, sampler, "golden_takin", 161.0, -24.0, -0.35, 0.0, 1.04) as Node3D
	if takin != null:
		takin.position = Vector3(161.0, top_y + 0.08, -24.0)
	var pheas := _fauna.call("spawn_serene_species", _oh_root, sampler, "eared_pheasant", 164.0, -29.0, -0.55, 0.0, 1.06) as Node3D
	if pheas != null:
		pheas.position = Vector3(164.0, top_y + 0.08, -29.0)
	var crane := _fauna.call("spawn_serene_species", _oh_root, sampler, "shangri_crane", 148.0, -14.0, -0.45, 0.0, 1.04) as Node3D
	if crane != null:
		crane.position = Vector3(148.0, top_y + 0.08, -14.0)

	_fauna.call("add_steam_wisp_column", _oh_root, 142.0, wl + 0.1, -22.0, 6.5, 2.4)
	stats["landmarks_built"] = int(stats["landmarks_built"]) + 6
	stats["fauna_total"] = 3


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
	env.fog_enabled = true
	env.fog_light_color = haze_col.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.76, 0.04, night_k)
	env.fog_sun_scatter = lerpf(0.14, 0.0, night_k)
	env.fog_density = lerpf(dens, dens * 0.38, night_k)
	env.fog_aerial_perspective = lerpf(0.20, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.16, 0.0, night_k)
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(0.0014, 0.0, night_k)
	env.volumetric_fog_albedo = haze_col.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
