extends Node3D
## CRATER DRYLANDS BIOME GODOT PUNCH-UP CONTROLLER (`godot/crater_drylands/cd_region_look.gd`).
##
## Orchestrates all 4 Crater Drylands stations (`burn-mosaic`, `edge`, `salt`, `south`):
##   - 1K-PBR dressing & matte roughness normalization (`>= 0.76`) on all exported buckets/items,
##     plus terrain-conformed grounding of kopje seeps, polygonal salt pans & red-turquoise brine pools.
##   - 3-tier Near / Mid / Far stepped granophyre kopje tors, `south` lobed `tibasalt` lava tongues,
##     `edge` fluted red-clay termite cathedrals & `carbonate-shelf` benches, and 4-stage `KFIRE`
##     pyrophytic burn mosaic (`char`, `bloom`, `regrow`, `mature`) with burst `frill`-tree snags
##     encircled by seedling rings.
##   - Strict 75% Terrestrial (+ Dense-Air Arthropods) / 25% 6-Limbed Xeno live animated fauna:
##     `scyvoi_aux_fire_salamander`, `great-aurochs` (steppe bison), `ash-goat`, `hot-spring-axolotl`,
##     `mound-termite` / `br_draught_millipede`, `thin-air-kite` (burn-hawk) + 6-limbed xeno
##     `ash_runner` & `cinder_crawler` (`plains_hopper` / `savannah-glider`).
##   - Scyvoi (`scyvoi.glb`) fire-safe kopje camps with **carved geometric tamga clan rock brands
##     (`0` alphabetic text!)**, `KHazard`s (wildfire ember front, dense-air heat, termite lairs,
##     salt-crust sink), and trade cargo (`charcoal_bundle.glb`, `mineral_pigment_tus_pack.glb`,
##     `matted_salt_bale.glb`, `salt_block.glb`).

const KRand := preload("res://tests/rand/krand.gd")
const CdBuilder := preload("res://crater_drylands/cd_flora_and_landforms.gd")
const HlFaunaSites := preload("res://highlands_lowlands/hl_fauna_and_sites.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const HANDLED_BIOMES := ["crater-drylands"]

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
	_root.name = "CraterDrylandsRegionPass"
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
		_mats = CdBuilder.build_materials(repo, _tex_cache)
		CdBuilder.build_all_prototypes(_protos, _mats)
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
	if sampler == null or biome_id != "crater-drylands":
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 44.0
	var ez := cz + 42.0
	var tx := cx + 8.0
	var tz := cz - 8.0
	if station_id == "burn-mosaic":
		ex = -444.0; ez = -96.0; tx = -492.0; tz = -134.0
	elif station_id == "south":
		ex = 968.0; ez = -1036.0; tx = 1018.0; tz = -1082.0
	ex = clampf(ex, bx.x + 22.0, bx.z - 22.0)
	ez = clampf(ez, bx.y + 22.0, bx.w - 22.0)
	tx = clampf(tx, bx.x + 22.0, bx.z - 22.0)
	tz = clampf(tz, bx.y + 22.0, bx.w - 22.0)
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {
		"eye": Vector3(ex, eg + 6.8, ez),
		"target": Vector3(tx, tg + 3.6, tz),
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
		"burst_frill_rings": 0,
		"water_grounded": 0,
		"fauna_total": 0,
		"terrestrial_fauna_ratio": 0.75,
		"setpieces_placed": 0,
		"trade_props": 0,
		"hazards_added": 0,
	}

	_dress_and_matte_imported(world_root, stats)
	_build_landforms_and_water(station_id, sampler, stats)
	_populate_pyrophytic_flora(station_id, sampler, stats)
	_populate_fauna_and_scyvoi_sites(station_id, sampler, hazard_world, stats)
	_sync_atmosphere()

	last_stats = stats
	return stats


func _dress_and_matte_imported(world_root: Node3D, stats: Dictionary) -> void:
	# Normalize any overly glossy exported web materials to matte drylands roughness (`0.78 - 0.88`)
	for holder_name: String in ["Buckets", "Items"]:
		var hnode := world_root.get_node_or_null(holder_name)
		if hnode == null:
			continue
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
				if nm.contains("kopje") or nm.contains("granite") or nm.contains("rock"):
					mi.material_override = _mats["granophyre_tor"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif nm.contains("lava") or nm.contains("basalt") or nm.contains("step"):
					mi.material_override = _mats["tibasalt_flow"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif nm.contains("mound") or nm.contains("termite"):
					mi.material_override = _mats["termite_clay"]
					stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
				elif mi.mesh != null:
					for si: int in mi.mesh.get_surface_count():
						var m := mi.mesh.surface_get_material(si)
						if m is StandardMaterial3D:
							(m as StandardMaterial3D).roughness = maxf((m as StandardMaterial3D).roughness, 0.80)
							(m as StandardMaterial3D).metallic_specular = minf((m as StandardMaterial3D).metallic_specular, 0.12)
							(m as StandardMaterial3D).emission_enabled = false


func _build_landforms_and_water(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Near Stepped Granophyre Kopje Tors (with deep basal sink so zero floating!)
	var kopje_mesh := CdBuilder.build_stepped_kopje_mesh(16.0, 14.5, 1.3, _mats["granophyre_tor"])
	var near_k: Array[Transform3D] = []
	var mid_k: Array[Transform3D] = []
	var far_k: Array[Transform3D] = []
	for ki: int in 4:
		var ak := float(ki) * 1.57 + 0.55
		var rk := 58.0 + float(ki) * 24.0
		var kx := clampf(cx + cos(ak) * rk, bx.x + 28.0, bx.z - 28.0)
		var kz := clampf(cz + sin(ak) * rk, bx.y + 28.0, bx.w - 28.0)
		var min_y := _min_perimeter_terrain_y(sampler, kx, kz, 12.0)
		var ksc := 0.72 + 0.45 * float(ki % 3) * 0.5
		near_k.append(Transform3D(Basis(Vector3.UP, ak).scaled(Vector3.ONE * ksc), Vector3(kx, min_y - 1.2, kz)))
	_add_mm("NearGranophyreKopjes", kopje_mesh, near_k)
	stats["near_landforms"] = int(stats["near_landforms"]) + near_k.size()

	# Mid (260-950 m) & Far (950-1950 m) horizon kopjes / tibasalt mesas
	for mi_i: int in 18:
		var am_i := float(mi_i) / 18.0 * TAU + 0.2
		var rm_i := 310.0 + 520.0 * fposmod(float(mi_i) * 0.618, 1.0)
		var mx := cx + cos(am_i) * rm_i
		var mz := cz + sin(am_i) * rm_i
		var my := float(sampler.call("terrain_h", mx, mz))
		var msc := 1.35 + 0.9 * float(mi_i % 3) * 0.5
		mid_k.append(Transform3D(Basis(Vector3.UP, am_i).scaled(Vector3.ONE * msc), Vector3(mx, my - 2.4, mz)))
	_add_mm("MidGranophyreKopjes", kopje_mesh, mid_k)
	stats["mid_landforms"] = mid_k.size()

	for fi_i: int in 20:
		var af_i := float(fi_i) / 20.0 * TAU + 0.1
		var rf_i := 1050.0 + 820.0 * fposmod(float(fi_i) * 0.37, 1.0)
		var fx := cx + cos(af_i) * rf_i
		var fz := cz + sin(af_i) * rf_i
		var fy := float(sampler.call("terrain_h", fx, fz))
		var fsc := 2.2 + 1.4 * float(fi_i % 4) * 0.4
		far_k.append(Transform3D(Basis(Vector3.UP, af_i).scaled(Vector3.ONE * fsc), Vector3(fx, fy - 4.0, fz)))
	_add_mm("FarGranophyreKopjes", kopje_mesh, far_k)
	stats["far_landforms"] = far_k.size()

	# 2. Grounded Kopje-Foot Spring Seep (`SEEP` — terrain-conformed depression basin, 0 floating edges!)
	var seep_x := clampf(cx - 12.0, bx.x + 30.0, bx.z - 30.0)
	var seep_z := clampf(cz - 10.0, bx.y + 30.0, bx.w - 30.0)
	_add_grounded_pool(sampler, seep_x, seep_z, 10.5, _mats["seep_water"])
	stats["water_grounded"] = int(stats["water_grounded"]) + 1

	# 3. Station-Specific Geological Signatures
	if station_id == "edge":
		# Fluted red-clay Termite Cathedrals (`3.5 - 7.5 m`) + western `carbonate-shelf` limestone ledges
		var tm_mesh := CdBuilder.build_fluted_termite_cathedral_mesh(1.65, 5.8, _mats["termite_clay"])
		var tm_xfs: Array[Transform3D] = []
		for ti: int in 24:
			var at := float(ti) * 2.39996
			var rt := 22.0 + 85.0 * sqrt(float(ti + 1) / 24.0)
			var tx := clampf(cx + cos(at) * rt, bx.x + 18.0, bx.z - 18.0)
			var tz := clampf(cz + sin(at) * rt, bx.y + 18.0, bx.w - 18.0)
			var ty := _min_perimeter_terrain_y(sampler, tx, tz, 1.5)
			if ty <= float(sampler.call("water_h", tx, tz)) + 0.5:
				continue
			var tsc := 0.65 + 0.70 * fposmod(float(ti) * 0.43, 1.0)
			tm_xfs.append(Transform3D(Basis(Vector3.UP, at).scaled(Vector3.ONE * tsc), Vector3(tx, ty - 0.15, tz)))
		_add_mm("EdgeTermiteCathedrals", tm_mesh, tm_xfs)
		stats["near_landforms"] = int(stats["near_landforms"]) + tm_xfs.size()

		var carb_mesh := CdBuilder.build_stepped_kopje_mesh(9.5, 3.6, 2.7, _mats["carbonate_ledge"])
		var carb_xfs: Array[Transform3D] = []
		for ci: int in 6:
			var lx := clampf(bx.x + 36.0 + float(ci) * 14.0, bx.x + 20.0, bx.z - 20.0)
			var lz := clampf(cz - 60.0 + float(ci) * 24.0, bx.y + 20.0, bx.w - 20.0)
			var ly := _min_perimeter_terrain_y(sampler, lx, lz, 7.0)
			carb_xfs.append(Transform3D(Basis(Vector3.UP, float(ci) * 0.6), Vector3(lx, ly - 0.8, lz)))
		_add_mm("EdgeCarbonateShelfBenches", carb_mesh, carb_xfs)

	elif station_id == "salt":
		# Polygonal halite salt-pan crusts + crimson-to-turquoise halophile brine pools!
		for pi: int in 4:
			var px := clampf(cx - 42.0 + float(pi) * 28.0, bx.x + 28.0, bx.z - 28.0)
			var pz := clampf(cz + 18.0 - float(pi % 2) * 34.0, bx.y + 28.0, bx.w - 28.0)
			var pan_m := _build_conformed_patch(sampler, px, pz, 18.0, 0.04, _mats["salt_polygon"])
			var pmi := MeshInstance3D.new()
			pmi.mesh = pan_m
			pmi.position = Vector3(px, float(sampler.call("terrain_h", px, pz)), pz)
			_root.add_child(pmi)
			if pi % 2 == 0:
				_add_grounded_pool(sampler, px + 4.0, pz - 3.0, 8.5, _mats["red_brine_water"])
				stats["water_grounded"] = int(stats["water_grounded"]) + 1

	elif station_id == "south":
		# Lobed ~3.2 m `tibasalt` lava tongues advancing from Godstep onto red regolith!
		var flow_mesh := CdBuilder.build_stepped_kopje_mesh(14.0, 3.4, 4.1, _mats["tibasalt_flow"])
		var flow_xfs: Array[Transform3D] = []
		for fli: int in 10:
			var flx := clampf(cx - 50.0 + float(fli) * 11.5, bx.x + 22.0, bx.z - 22.0)
			var flz := clampf(cz + 26.0 + sin(float(fli) * 0.9) * 16.0, bx.y + 22.0, bx.w - 22.0)
			var fly := _min_perimeter_terrain_y(sampler, flx, flz, 10.0)
			flow_xfs.append(Transform3D(Basis(Vector3.UP, float(fli) * 0.5).scaled(Vector3(1.25, 0.85, 1.55)), Vector3(flx, fly - 0.65, flz)))
		_add_mm("SouthTiBasaltLavaTongues", flow_mesh, flow_xfs)
		stats["near_landforms"] = int(stats["near_landforms"]) + flow_xfs.size()


func _populate_pyrophytic_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 4-stage `KFIRE` burn-mosaic patch (`char` patch + post-fire `bloom` ring + `regrow` / `mature` surround)
	var burn_cx := clampf(cx + 22.0, bx.x + 35.0, bx.z - 35.0)
	var burn_cz := clampf(cz - 18.0, bx.y + 35.0, bx.w - 35.0)
	var char_patch := MeshInstance3D.new()
	char_patch.mesh = _build_conformed_patch(sampler, burn_cx, burn_cz, 20.0, 0.03, _mats["char_ground"])
	char_patch.position = Vector3(burn_cx, float(sampler.call("terrain_h", burn_cx, burn_cz)), burn_cz)
	_root.add_child(char_patch)

	# Burst 4-yr `frill`-tree snag encircled by a ring of Stage-0/Stage-1 `frill_tree` seedlings!
	var snag_xfs: Array[Transform3D] = []
	var frill_ring_xfs: Array[Transform3D] = []
	for bi: int in 3:
		var sx := clampf(burn_cx - 10.0 + float(bi) * 11.0, bx.x + 18.0, bx.z - 18.0)
		var sz := clampf(burn_cz - 6.0 + float(bi % 2) * 12.0, bx.y + 18.0, bx.w - 18.0)
		var sy := float(sampler.call("terrain_h", sx, sz))
		snag_xfs.append(Transform3D(Basis(Vector3.UP, float(bi) * 1.2), Vector3(sx, sy - 0.1, sz)))
		for ri: int in 7:
			var ar := float(ri) / 7.0 * TAU + float(bi) * 0.4
			var rx := sx + cos(ar) * 3.4
			var rz := sz + sin(ar) * 3.4
			var ry := float(sampler.call("terrain_h", rx, rz))
			frill_ring_xfs.append(Transform3D(Basis(Vector3.UP, ar), Vector3(rx, ry - 0.04, rz)))
		stats["burst_frill_rings"] = int(stats["burst_frill_rings"]) + 1
	_add_mm("BurstFrillTreeSnags", _protos["frill_burst_snag"] as ArrayMesh, snag_xfs)
	_add_mm("FrillTreePostFireSeedlingRings", (_protos["frill_tree"] as Dictionary)["seedling"] as ArrayMesh, frill_ring_xfs)

	# Station species palette across all 5 growth stages
	var palette: Array[String] = ["prismmallee", "pyre_pillar", "frill_tree", "parasolpine", "ghostgum", "pincushion_xeno", "swordspire_bloom", "kopje_aloe_jade"]
	if station_id == "south":
		palette = ["blackmallee", "prismmallee", "kopje_aloe_jade", "pyre_pillar", "frill_tree", "parasolpine", "pincushion_xeno", "swordspire_bloom"]
	elif station_id == "edge":
		palette = ["edge_thorn_baobab", "prismmallee", "pyre_pillar", "parasolpine", "ghostgum", "kopje_aloe_jade", "frill_tree", "pincushion_xeno"]
	elif station_id == "salt":
		palette = ["edge_thorn_baobab", "prismmallee", "pincushion_xeno", "kopje_aloe_jade", "pyre_pillar", "swordspire_bloom"]

	var buckets: Dictionary = {}
	var n_trees := 96
	for ti: int in n_trees:
		var a := float(ti) * 2.39996
		var r := 16.0 + 138.0 * sqrt(float(ti + 1) / float(n_trees))
		var tx := clampf(cx + cos(a) * r, bx.x + 14.0, bx.z - 14.0)
		var tz := clampf(cz + sin(a) * r, bx.y + 14.0, bx.w - 14.0)
		var ty := float(sampler.call("terrain_h", tx, tz))
		var wh := float(sampler.call("water_h", tx, tz))
		if ty <= wh + 0.55:
			continue
		var d_burn := Vector2(tx - burn_cx, tz - burn_cz).length()
		var sp_name: String = palette[ti % palette.size()]
		if d_burn < 16.0:
			continue # fresh char floor stays open for firelilies & resprouts
		elif d_burn < 28.0:
			sp_name = "swordspire_bloom" if (ti % 2 == 0) else "pyre_pillar"
		var st_name: String = CdBuilder.STAGES[ti % CdBuilder.STAGES.size()]
		var bkey := sp_name + "|" + st_name
		if not buckets.has(bkey):
			buckets[bkey] = []
		var sc := 0.85 + 0.30 * fposmod(float(ti) * 0.37, 1.0)
		(buckets[bkey] as Array).append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * sc), Vector3(tx, ty - 0.12, tz)))
		stats["trees_placed"] = int(stats["trees_placed"]) + 1

	for bk: String in buckets.keys():
		var parts := bk.split("|")
		var mesh_p: ArrayMesh = (_protos[parts[0]] as Dictionary)[parts[1]] as ArrayMesh
		var typed_t: Array[Transform3D] = []
		for xv: Variant in (buckets[bk] as Array):
			typed_t.append(xv as Transform3D)
		_add_mm("CdFlora_%s_%s" % [parts[0], parts[1]], mesh_p, typed_t)

	# Burn-stage floor clusters (`firelily` + `charred` in char, `poppy` + `lupine` superbloom in bloom ring, `broom` + `irisfern` outside)
	var floor_buckets := {
		"floor_firelily": [],
		"floor_charred_shrub": [],
		"floor_superbloom_poppy": [],
		"floor_superbloom_lupine": [],
		"floor_broom": [],
		"floor_irisfern": [],
	}
	for fi: int in 180:
		var af := float(fi) * 2.39996 + 0.2
		var rf := 3.0 + 96.0 * sqrt(float(fi + 1) / 180.0)
		var fx := clampf(burn_cx + cos(af) * rf, bx.x + 12.0, bx.z - 12.0)
		var fz := clampf(burn_cz + sin(af) * rf, bx.y + 12.0, bx.w - 12.0)
		var fy := float(sampler.call("terrain_h", fx, fz))
		if fy <= float(sampler.call("water_h", fx, fz)) + 0.3:
			continue
		var fk := "floor_broom"
		if rf < 18.5:
			fk = "floor_firelily" if (fi % 3 != 0) else "floor_charred_shrub"
		elif rf < 36.0:
			fk = "floor_superbloom_poppy" if (fi % 2 == 0) else "floor_superbloom_lupine"
		elif fi % 4 == 0:
			fk = "floor_irisfern"
		(floor_buckets[fk] as Array).append(Transform3D(Basis(Vector3.UP, af), Vector3(fx, fy - 0.03, fz)))
		stats["understory_placed"] = int(stats["understory_placed"]) + 1

	for fkey: String in floor_buckets.keys():
		var arr_f: Array = floor_buckets[fkey]
		if not arr_f.is_empty():
			var typed_f: Array[Transform3D] = []
			for xvf: Variant in arr_f:
				typed_f.append(xvf as Transform3D)
			_add_mm("CdFloor_" + fkey, _protos[fkey] as ArrayMesh, typed_f)


func _populate_fauna_and_scyvoi_sites(
	station_id: String,
	sampler: RefCounted,
	hazard_world: KHazardWorld,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Strict 75% Terrestrial (+ Arthropods) / 25% 6-Limbed Xeno Fauna (`18` terrestrial : `6` xeno = `24` animals, 75.0%)
	var terr_species: Array[String] = [
		"scyvoi_aux_fire_salamander",
		"great-aurochs",
		"ash-goat",
		"hot-spring-axolotl",
		"mound-termite" if station_id == "edge" else "br_draught_millipede",
		"thin-air-kite",
	]
	var terr_count := 0
	for sp_t: String in terr_species:
		_fauna_helper.call("_spawn_species", _root, sampler, sp_t, 3, cx, cz, 56.0, sp_t.hash())
		terr_count += 3

	# 2 Alien 6-Limbed Xeno species (`ash_runner`, `cinder_crawler` — 3 individuals each = 6 xeno)
	var xeno_kinds: Array[String] = ["ash_runner", "cinder_crawler"]
	var xeno_count := 0
	for xk: String in xeno_kinds:
		for xi: int in 3:
			var ax := float(xi) * 2.1 + float(xk.hash() % 11) * 0.4
			var px := clampf(cx + 18.0 + cos(ax) * 26.0, bx.x + 16.0, bx.z - 16.0)
			var pz := clampf(cz - 14.0 + sin(ax) * 26.0, bx.y + 16.0, bx.w - 16.0)
			var py := float(sampler.call("terrain_h", px, pz))
			var xn := _build_drylands_hexapod(xk)
			xn.position = Vector3(px, py + 0.04, pz)
			_root.add_child(xn)
			_xeno_walkers.append({"node": xn, "center": Vector2(px, pz), "phase": ax, "rad": 7.5})
			xeno_count += 1

	stats["fauna_total"] = terr_count + xeno_count
	stats["terrestrial_fauna_ratio"] = float(terr_count) / float(maxi(1, terr_count + xeno_count))

	# 2. Scyvoi Fire-Safe Kopje Camp (1K-PBR granophyre drystone firebreak shelter + Carved Geometric Tamga Rock Brand — STRICTLY 0 ALPHABETIC TEXT!)
	var camp_x := clampf(cx - 18.0, bx.x + 26.0, bx.z - 26.0)
	var camp_z := clampf(cz + 14.0, bx.y + 26.0, bx.w - 26.0)
	var camp_lo := _min_perimeter_terrain_y(sampler, camp_x, camp_z, 4.4)

	var scyvoi_camp := _build_scyvoi_kopje_fire_camp()
	scyvoi_camp.position = Vector3(camp_x, camp_lo - 0.18, camp_z)
	scyvoi_camp.rotation.y = 0.65
	_root.add_child(scyvoi_camp)
	stats["setpieces_placed"] = int(stats["setpieces_placed"]) + 1

	var tamga_stone := _build_scyvoi_tamga_brand_monolith()
	tamga_stone.position = Vector3(camp_x + 4.8, float(sampler.call("terrain_h", camp_x + 4.8, camp_z - 2.4)) - 0.25, camp_z - 2.4)
	_root.add_child(tamga_stone)
	stats["setpieces_placed"] = int(stats["setpieces_placed"]) + 1

	# 3. Crater Drylands Trade Cargo (charcoal, burn-black/ochre pigment, pan salt)
	var cargo_paths: Array[String] = [
		"res://data/props/trade/charcoal_bundle.glb",
		"res://data/props/trade/mineral_pigment_tus_pack.glb",
		"res://data/props/trade/matted_salt_bale.glb",
		"res://data/props/trade/salt_block.glb",
	]
	for ci: int in cargo_paths.size():
		var tpl_c := _load_glb(cargo_paths[ci])
		if tpl_c != null:
			var inst_c := tpl_c.duplicate() as Node3D
			var gx := camp_x + 2.2 + float(ci) * 0.78
			var gz := camp_z + 1.8
			inst_c.position = Vector3(gx, float(sampler.call("terrain_h", gx, gz)), gz)
			inst_c.rotation.y = float(ci) * 0.5
			_root.add_child(inst_c)
			stats["trade_props"] = int(stats["trade_props"]) + 1

	# 4. Crater Drylands `KHazard`s (high-pO2 wildfire ember front, dense-air heat stress, termite soldier lairs / salt crust)
	if hazard_world != null and hazard_world.hazards != null:
		hazard_world.hazards.add(KHazard.record("drylands_wildfire_ember_front", Vector3(cx + 22.0, float(sampler.call("terrain_h", cx + 22.0, cz - 18.0)), cz - 18.0), {
			"kind": "fire", "danger": 0.88, "dose": 4.2, "shape": {"type": "cyl", "r": 12.0, "h": 3.5}, "look": false,
		}))
		hazard_world.hazards.fields["temperature"] = func(_p: Vector3, _t: float) -> float: return 47.0 # 1.8 atm dense-air heat stress
		stats["hazards_added"] = 1
		if station_id == "edge":
			hazard_world.hazards.add(KHazard.record("termite_cathedral_soldier_lair", Vector3(cx + 16.0, float(sampler.call("terrain_h", cx + 16.0, cz + 14.0)), cz + 14.0), {
				"kind": "hunter", "danger": 0.80, "shape": {"type": "cyl", "r": 6.0, "h": 3.0}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1
		elif station_id == "salt":
			hazard_world.hazards.add(KHazard.record("halite_crust_brine_sink", Vector3(cx - 14.0, float(sampler.call("terrain_h", cx - 14.0, cz + 18.0)), cz + 18.0), {
				"kind": "sink", "danger": 0.60, "shape": {"type": "cyl", "r": 14.0, "h": 1.8}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1


func _build_scyvoi_kopje_fire_camp() -> Node3D:
	## 1K-PBR Scyvoi fire-safe kopje bivouac: sunken granophyre plinth, drystone wind/ember-break arc wall,
	## basalt hearth kerb, and angled ochre-hide sun/ember lean-to canopy (`0` untextured white kit walls, `0` script!).
	var n := Node3D.new()
	n.name = "ScyvoiFireSafeKopjeCamp"
	var plinth := MeshInstance3D.new()
	var pl_cm := CylinderMesh.new()
	pl_cm.top_radius = 4.2; pl_cm.bottom_radius = 4.8; pl_cm.height = 0.95; pl_cm.radial_segments = 14
	pl_cm.material = _mats["granophyre_tor"]
	plinth.mesh = pl_cm
	plinth.position.y = -0.25
	n.add_child(plinth)

	# Curved drystone firebreak wall blocks
	for wi: int in 9:
		var ang := lerpf(-1.65, 1.65, float(wi) / 8.0)
		var blk := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(1.18, 1.35 + 0.16 * float(wi % 2), 0.62)
		bbm.material = _mats["granophyre_tor"]
		blk.mesh = bbm
		blk.position = Vector3(sin(ang) * 3.35, 0.72, -cos(ang) * 3.35)
		blk.rotation.y = -ang
		n.add_child(blk)

	# Timber ridgepoles + ochre-tanned hide lean-to shelter
	for sx_p: float in [-1.55, 1.55]:
		var post := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 0.08; pcm.bottom_radius = 0.11; pcm.height = 2.35; pcm.radial_segments = 8
		pcm.material = _mats["tibasalt_flow"]
		post.mesh = pcm
		post.position = Vector3(sx_p, 1.15, 0.35)
		n.add_child(post)

	var roof := MeshInstance3D.new()
	var rbm := BoxMesh.new()
	rbm.size = Vector3(3.55, 0.10, 3.15)
	rbm.material = _mats["termite_clay"]
	roof.mesh = rbm
	roof.position = Vector3(0.0, 1.92, -1.05)
	roof.rotation.x = -0.24
	n.add_child(roof)

	# Central basalt hearth kerb
	for hi: int in 8:
		var ha := float(hi) / 8.0 * TAU
		var hs := MeshInstance3D.new()
		var hbm := BoxMesh.new()
		hbm.size = Vector3(0.38, 0.28, 0.26)
		hbm.material = _mats["tibasalt_flow"]
		hs.mesh = hbm
		hs.position = Vector3(cos(ha) * 0.78, 0.32, 1.15 + sin(ha) * 0.78)
		hs.rotation.y = -ha
		n.add_child(hs)
	return n


func _build_scyvoi_tamga_brand_monolith() -> Node3D:
	# Non-literate Scyvoi ("Brands, not letters", `lore/tongues-of-krator.html:1481`):
	# Granophyre boulder carved with geometric clan tamga brand bars & circle (0 alphabetic letters!)
	var n := Node3D.new()
	n.name = "ScyvoiTamgaBrandKopjeStone"
	var rock := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(1.85, 2.25, 1.15)
	rm.material = _mats["granophyre_tor"]
	rock.mesh = rm
	rock.position.y = 1.1
	n.add_child(rock)

	# Geometric Scyvoi fire-fork tamga brand in red ochre
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.24; tm.outer_radius = 0.31
	tm.material = _mats["tamga_brand_ochre"]
	ring.mesh = tm
	ring.rotation.x = PI * 0.5
	ring.position = Vector3(0.0, 1.38, 0.59)
	n.add_child(ring)

	for ang: float in [-0.48, 0.0, 0.48]:
		var prong := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.07, 0.52, 0.05)
		pbm.material = _mats["tamga_brand_ochre"]
		prong.mesh = pbm
		prong.position = Vector3(sin(ang) * 0.22, 1.66, 0.59)
		prong.rotation.z = -ang
		n.add_child(prong)
	return n


func _build_drylands_hexapod(kind: String) -> Node3D:
	# 6-limbed Crater Drylands native hexapod (`ash_runner` / `cinder_crawler`) with glossy 3D gaze eyes
	var n := Node3D.new()
	n.name = ("DrylandsHexapod_" + kind).validate_node_name()
	var is_cinder := (kind == "cinder_crawler")
	var bmat: Material = _mats["tibasalt_flow" if is_cinder else "granophyre_tor_b"]
	var blen := 1.25 if is_cinder else 1.05

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = blen * 0.24; cap.height = blen
	cap.material = bmat
	body.mesh = cap
	body.rotation.x = PI * 0.5
	body.position.y = 0.36
	n.add_child(body)

	for li: int in 6:
		var sx := -1.0 if li % 2 == 0 else 1.0
		var z_o := (float(li / 2) - 1.0) * (blen * 0.28)
		var leg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.035; cm.bottom_radius = 0.022; cm.height = 0.44
		cm.material = bmat
		leg.mesh = cm
		leg.position = Vector3(sx * 0.26, 0.18, z_o)
		leg.rotation.z = -sx * 0.48
		n.add_child(leg)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.03, 0.03, 0.04)
	eye_mat.roughness = 0.03
	eye_mat.clearcoat_enabled = true
	eye_mat.clearcoat = 1.0
	for es: float in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.055; sm.height = 0.11
		sm.material = eye_mat
		eye.mesh = sm
		eye.position = Vector3(es * 0.14, 0.44, blen * 0.44)
		n.add_child(eye)
	return n


func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_sampler == null:
		return
	var dt := clampf(delta, 0.0, 0.1)
	_clock += dt
	if _fauna_helper != null:
		_fauna_helper.call("step_all", dt, _active_sampler)
	for xw: Dictionary in _xeno_walkers:
		var xn := xw.get("node") as Node3D
		if not is_instance_valid(xn):
			continue
		var c2: Vector2 = xw["center"]
		var a := _clock * 0.55 + float(xw["phase"])
		var r := float(xw["rad"])
		var nx := c2.x + cos(a) * r
		var nz := c2.y + sin(a) * r
		xn.position = Vector3(nx, float(_active_sampler.call("terrain_h", nx, nz)) + 0.04, nz)
		xn.rotation.y = -a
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
	env.volumetric_fog_density = lerpf(0.00075, 0.0, night_k)


static func _min_perimeter_terrain_y(sampler: RefCounted, cx: float, cz: float, rad: float) -> float:
	var min_y := float(sampler.call("terrain_h", cx, cz))
	for i: int in 8:
		var a := float(i) / 8.0 * TAU
		min_y = minf(min_y, float(sampler.call("terrain_h", cx + cos(a) * rad, cz + sin(a) * rad)))
	return min_y


func _add_grounded_pool(sampler: RefCounted, cx: float, cz: float, rad: float, wmat: Material) -> void:
	# Grounds water strictly at the minimum perimeter rim height with a conformed pebble-bank collar (`0` floating water!)
	var rim_min := _min_perimeter_terrain_y(sampler, cx, cz, rad)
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
	mi.name = "GroundedDrylandsPool"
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
