extends Node3D
## UNIFIED 5-BIOME HIGHLANDS & LOWLANDS GODOT PUNCH-UP CONTROLLER
## (`godot/highlands_lowlands/hl_region_look.gd`).
##
## Orchestrates all 5 Highlands & Lowlands biomes (`22` high-res `2.0 m` walkable stations):
##   1. `swhighlands` (`7`: `caverns`, `coast`, `folds`, `pillars`, `rainwall`, `span`, `treeline`)
##   2. `swlowlands`  (`3`: `delta`, `gorge`, `plain`)
##   3. `nwlowlands`  (`2`: `lowlands`, `margins`)
##   4. `nhighlands`  (`5`: `alpine`, `bogs`, `foothills`, `montane`, `oldgrowth`)
##   5. `shighlands`  (`5`: `cloud`, `conifers`, `fellfield`, `ordeal`, `shumar`)
##
## Hard Visual, Ecological & Lore Invariants:
##   - SPIR-V-safe (`ln2*ln2*ln2`) 1K-PBR materials, Beer-Lambert + 3-angle raindrop-ripple water.
##   - 25 canonical species x 5 growth stages (`seedling`..`veteran`) + FarTerrain forest continuation.
##   - Canonical per-biome fauna ratios (`swhighlands` 100% xeno, `swlowlands` ~57% terr / ~43% xeno,
##     `nwlowlands` ~67% terr / ~33% xeno, `nhighlands` 75% terr / 25% xeno, `shighlands` 100% terr).
##   - `volumetric_fog_emission = Color.BLACK`, `volumetric_fog_emission_energy = 0.0` at all hours,
##     `volumetric_fog_enabled = false` at night (`0` night glow), `glow_bloom = 0.0` (`0` daytime washout).

const KRand := preload("res://tests/rand/krand.gd")
const HlLandforms := preload("res://highlands_lowlands/hl_materials_and_landforms.gd")
const HlFlora := preload("res://highlands_lowlands/hl_flora.gd")
const HlFaunaSites := preload("res://highlands_lowlands/hl_fauna_and_sites.gd")
const RsRegionLook := preload("res://ring_sea_hyperjungle/rs_region_look.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const HANDLED_BIOMES := [
	"nhighlands",
	"nwlowlands",
	"shighlands",
	"swhighlands",
	"swlowlands",
]

var _tex_cache: Dictionary = {}
var _assets_ready := false
var _mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _life: RefCounted = null
var _hl_root: Node3D = null
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id in HANDLED_BIOMES


func _ready() -> void:
	_hl_root = Node3D.new()
	_hl_root.name = "HighlandsLowlandsRegionPass"
	add_child(_hl_root)
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_active_cam = null
	if _life != null:
		_life.call("clear_all")
	if _hl_root != null:
		for ch: Node in _hl_root.get_children():
			_hl_root.remove_child(ch)
			ch.free()
		_hl_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0


func _process(delta: float) -> void:
	if _hl_root == null or not _hl_root.visible or _active_sampler == null:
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
		_mats = HlLandforms.build_all_materials(repo, _tex_cache)
		HlFlora.build_all_prototypes(_flora_protos, _mats)
	if _life == null:
		_life = HlFaunaSites.new()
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

	var ex := float(pos_a[0]) if pos_a.size() >= 3 else cx - 44.0
	var ez := float(pos_a[2]) if pos_a.size() >= 3 else cz + 44.0
	var tx := float(tgt_a[0]) if tgt_a.size() >= 3 else cx
	var tz := float(tgt_a[2]) if tgt_a.size() >= 3 else cz
	var agl := clampf(float(hv.get("agl", 7.0)), 4.2, 26.0)
	var has_pos_y := pos_a.size() >= 3
	var has_tgt_y := tgt_a.size() >= 3
	var raw_ey := float(pos_a[1]) if has_pos_y else 0.0
	var raw_ty := float(tgt_a[1]) if has_tgt_y else 0.0

	ex = clampf(ex, bx.x + 20.0, bx.z - 20.0)
	ez = clampf(ez, bx.y + 20.0, bx.w - 20.0)
	tx = clampf(tx, bx.x - 950.0, bx.z + 950.0)
	tz = clampf(tz, bx.y - 950.0, bx.w + 950.0)
	if Vector2(tx - ex, tz - ez).length() < 14.0:
		tx = ex + 48.0
		tz = ez - 36.0

	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tgt_in_core := tx >= bx.x + 4.0 and tx <= bx.z - 4.0 and tz >= bx.y + 4.0 and tz <= bx.w - 4.0
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz))) if tgt_in_core else eg
	var ey := maxf(raw_ey if has_pos_y else (eg + agl), eg + 3.8)
	var ty := (maxf(raw_ty, tg + 1.8) if tgt_in_core else raw_ty) if has_tgt_y else (tg + 4.0)
	if ey > eg + 48.0:
		ey = eg + 16.0
	var horiz_d := maxf(Vector2(tx - ex, tz - ez).length(), 14.0)
	if tgt_in_core and ty > tg + 40.0 and not (biome_id == "swhighlands" and station_id in ["pillars", "caverns"]):
		ty = tg + 14.0
	# On `swhighlands/caverns` ("The skylight from the rim"), allow downward pitch into the collapse-doline cavern skylight!
	var min_ty := (ey - horiz_d * 0.85) if (biome_id == "swhighlands" and station_id == "caverns") else (ey - horiz_d * 0.35)
	ty = clampf(ty, min_ty, ey + horiz_d * 0.18)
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
		if pa.size() < 3 or ta.size() < 3:
			continue
		var ex := float(pa[0])
		var ez := float(pa[2])
		if ex < bx.x + 12.0 or ex > bx.z - 12.0 or ez < bx.y + 12.0 or ez > bx.w - 12.0:
			continue
		var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
		var ey := maxf(float(pa[1]), eg + 2.6)
		out.append({
			"label": str(vd.get("name", station_id)).capitalize(),
			"eye": Vector3(ex, ey, ez),
			"target": Vector3(float(ta[0]), float(ta[1]), float(ta[2])),
		})
		if out.size() >= 4:
			break
	return out


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null or not handles_biome(biome_id):
		return {}
	_ensure_shared_assets()
	_hl_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_active_cam = cam

	var stats := {
		"biome": biome_id,
		"station": station_id,
		"upgraded_buckets": 0,
		"landforms_built": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"far_trees_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
		"terrestrial_individuals": 0,
		"alien_individuals": 0,
		"terrestrial_fauna_ratio": 0.0,
		"setpieces_placed": 0,
	}

	var hero := curated_hero_override(biome_id, station_id, sampler)
	var h_eye: Vector3 = hero.get("eye", Vector3.ZERO)
	var h_tgt: Vector3 = hero.get("target", Vector3.ZERO)
	var nudged_eye := RsRegionLook._find_unobstructed_hero_eye(world_root, sampler, h_eye, h_tgt)
	if nudged_eye.distance_squared_to(h_eye) > 0.25:
		h_eye = nudged_eye
		var host_p := get_parent()
		if host_p != null and host_p.has_method("_pose_camera_and_walker"):
			host_p.call("_pose_camera_and_walker", h_eye, h_tgt, false)

	# 1. Upgrade exported water, rock/cave/tower host meshes, localized night glow & clear blocking lens trunks
	stats["upgraded_buckets"] = _upgrade_exported_world(biome_id, station_id, world_root, sampler, h_eye, h_tgt)

	# 2. Signature 3D Geological Landforms (Right-Spiral Tors, Cloud-Sea, Liesegang Pillars, Termite Mounds, Cirques, Godthrone Wall)
	HlLandforms.stage_station_landforms(_hl_root, biome_id, station_id, sampler, _mats, h_eye, h_tgt, stats)

	# 3. Cultural Trailside Setpieces & Canonical Biome Fauna Cohorts
	_life.call("stage_station_life_and_sites", _hl_root, biome_id, station_id, sampler, h_eye, h_tgt, stats)
	var excls: Array = (_life.get("structure_exclusions") as Array).duplicate()

	# 4. 5-Stage (`seedling`..`veteran`) Botanical Guilds + FarTerrain Forest Continuation
	_populate_station_flora(biome_id, station_id, sampler, h_eye, h_tgt, excls, stats)

	# 5. Sky-Coupled Zero-Night-Glow Atmosphere
	_sync_atmosphere_from_host()

	last_stats = stats
	return stats


func _water_key_for_station(biome_id: String, station_id: String) -> String:
	match biome_id:
		"swhighlands":
			return "water_karst_clear"
		"swlowlands":
			return "water_bayou_tea" if station_id == "plain" else "water_klir_green"
		"nwlowlands":
			return "water_jade_lake"
		"nhighlands":
			return "water_bayou_tea" if station_id == "bogs" else "water_alpine_tarn"
		"shighlands":
			return "water_alpine_tarn"
	return "water_karst_clear"


func _upgrade_exported_world(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	h_eye: Vector3,
	h_tgt: Vector3
) -> int:
	var upgraded := 0
	var w_mat: Material = _mats.get(_water_key_for_station(biome_id, station_id))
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
						if wkind in ["flow", "fall"] or wmi.name.ends_with("_plunge"):
							continue
						if wkind == "open" and bool(wkm.get("bed", false)):
							continue
						wmi.material_override = w_mat
						upgraded += 1

	var look2 := Vector2(h_tgt.x - h_eye.x, h_tgt.z - h_eye.z)
	var f_dir := look2.normalized() if look2.length() > 0.1 else Vector2(1.0, 0.0)
	var lens_p0 := Vector2(h_eye.x, h_eye.z)
	var lens_p1 := lens_p0 + f_dir * 12.0
	var lens_p2 := lens_p0 + f_dir * 22.0
	var no_night_glow := biome_id in ["swlowlands", "shighlands"] or (biome_id == "nhighlands" and station_id == "alpine")

	var item_mmis: Array[MultiMeshInstance3D] = []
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
				if no_night_glow:
					_strip_emission_mi(mi)
				if lbl.contains("towerconcrete") or lbl.contains("girder") or lbl.contains("concrete"):
					mi.material_override = _mats["girder_concrete"]
					upgraded += 1
				elif lbl.contains("towerrust") or lbl.contains("rust"):
					mi.material_override = _mats["girder_rust"]
					upgraded += 1
				elif lbl.contains("caverock") or lbl.contains("karst") or lbl.contains("limestone"):
					mi.material_override = _mats["karst_fold_limestone"]
					upgraded += 1
				elif lbl.contains("pillarrock") or lbl.contains("pillar"):
					mi.material_override = _mats["liesegang_sandstone"]
					upgraded += 1
				elif lbl.contains("megabreccia") or lbl.contains("crag"):
					mi.material_override = _mats["megabreccia_rock"]
					upgraded += 1
				elif lbl.contains("granite") or lbl.contains("whorl") or lbl.contains("coil"):
					mi.material_override = _mats["spiral_granite"]
					upgraded += 1
				elif lbl.contains("marl"):
					mi.material_override = _mats["blue_marl_rock"]
					upgraded += 1
			elif ch is MultiMeshInstance3D:
				item_mmis.append(ch as MultiMeshInstance3D)

	# Two-pass foreground lens-corridor trunk + aerial-orphan culling (`0` camera-blocking trunks, `0` floating blossoms!)
	var culled_trunks: Array[Vector3] = []
	for mmi: MultiMeshInstance3D in item_mmis:
		var mm := mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var imeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var lbl_i := (str(imeta.get("label", "")) + " " + str(imeta.get("id", "")) + " " + mmi.name).to_lower()
		if lbl_i.contains("stalker") or lbl_i.contains("hub 01") or lbl_i.contains("hub01"):
			mmi.visible = false
			continue
		if no_night_glow:
			_strip_emission_mmi(mmi)
		else:
			# Bind sky-coupled `night_k` glow materials onto canonical bioluminescent items!
			if biome_id == "nhighlands" and lbl_i.contains("bulb"):
				mmi.material_override = _mats["nh_bell_amber"]
			elif biome_id == "nhighlands" and lbl_i.contains("lantern"):
				mmi.material_override = _mats["nh_pod_violet"]
			elif biome_id == "swhighlands" and (lbl_i.contains("glow") or lbl_i.contains("tube")):
				mmi.material_override = _mats["swh_glow_orange"]
			elif biome_id == "swhighlands" and lbl_i.contains("wisp"):
				mmi.material_override = _mats["swh_wisp_violet"]
			elif biome_id == "swhighlands" and lbl_i.contains("cell"):
				mmi.material_override = _mats["swh_cell_yellow"]
			elif biome_id == "nwlowlands" and (lbl_i.contains("veil") or lbl_i.contains("glow")):
				mmi.material_override = _mats["nwl_glow_willow_violet"]

		var is_wood := lbl_i.contains(":bark") or lbl_i.contains(":root") or lbl_i.contains("trunk") or lbl_i.contains("bole")
		if is_wood:
			var aabb_w := mm.mesh.get_aabb()
			for idx: int in mm.instance_count:
				var xf := mm.get_instance_transform(idx)
				var wp := mmi.position + xf.origin
				var p2 := Vector2(wp.x, wp.z)
				if p2.distance_to(lens_p0) < 9.5 or p2.distance_to(lens_p1) < 6.5 or p2.distance_to(lens_p2) < 5.0:
					var sp_r := clampf(maxf(aabb_w.size.x * xf.basis.x.length(), aabb_w.size.y * xf.basis.y.length()) * 0.45, 7.0, 26.0)
					culled_trunks.append(Vector3(p2.x, p2.y, sp_r))
					mm.set_instance_transform(idx, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0001), Vector3(0.0, -9000.0, 0.0)))

	if not culled_trunks.is_empty():
		for mmi2: MultiMeshInstance3D in item_mmis:
			var mm2 := mmi2.multimesh
			if mm2 == null or mm2.mesh == null or not mmi2.visible:
				continue
			var aabb2 := mm2.mesh.get_aabb()
			for idx2: int in mm2.instance_count:
				var xf2 := mm2.get_instance_transform(idx2)
				if xf2.origin.y < -4000.0:
					continue
				var wp2 := mmi2.position + xf2.origin
				var bot_y := wp2.y + xf2.basis.y.y * aabb2.position.y
				var gh2 := float(sampler.call("terrain_h", wp2.x, wp2.z))
				if bot_y <= gh2 + 1.2:
					continue
				var p2_2 := Vector2(wp2.x, wp2.z)
				var drop := (p2_2.distance_to(lens_p0) < 10.5 or p2_2.distance_to(lens_p1) < 7.5)
				if not drop:
					for ct: Vector3 in culled_trunks:
						if p2_2.distance_to(Vector2(ct.x, ct.y)) <= ct.z:
							drop = true
							break
				if drop:
					mm2.set_instance_transform(idx2, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0001), Vector3(0.0, -9000.0, 0.0)))

	return upgraded


static func _strip_emission_mi(mi: MeshInstance3D) -> void:
	if mi.material_override is StandardMaterial3D:
		var sm := (mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.emission_enabled = false
		sm.emission_energy_multiplier = 0.0
		mi.material_override = sm
	elif mi.mesh != null:
		for si: int in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(si)
			if m is StandardMaterial3D and (m as StandardMaterial3D).emission_enabled:
				var dm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				dm.emission_enabled = false
				dm.emission_energy_multiplier = 0.0
				mi.set_surface_override_material(si, dm)


static func _strip_emission_mmi(mmi: MultiMeshInstance3D) -> void:
	if mmi.material_override is StandardMaterial3D and (mmi.material_override as StandardMaterial3D).emission_enabled:
		var sm := (mmi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.emission_enabled = false
		sm.emission_energy_multiplier = 0.0
		mmi.material_override = sm


func _species_roster_for_station(biome_id: String, station_id: String) -> Dictionary:
	## Returns `{"trees": [...], "under": [...], "stand": "climax"|"open"|"sparse"|"treeless"}`.
	match biome_id:
		"swhighlands":
			if station_id == "coast":
				return {"trees": ["swh_anemone_tree", "swh_whorl_column"], "under": ["swh_star_caudex_glowwisp"], "stand": "sparse"}
			elif station_id == "treeline":
				return {"trees": ["swh_whorl_column"], "under": ["swh_star_caudex_glowwisp"], "stand": "sparse"}
			elif station_id in ["pillars", "span"]:
				return {"trees": ["swh_anemone_tree", "swh_lattice_oak", "swh_pillar_cap"], "under": ["swh_star_caudex_glowwisp", "swh_bead_cone"], "stand": "open"}
			else: # `folds`, `rainwall`, `caverns`
				return {"trees": ["swh_lattice_oak", "swh_pillar_cap", "swh_bead_cone"], "under": ["swh_star_caudex_glowwisp", "swh_anemone_tree"], "stand": "climax"}
		"swlowlands":
			if station_id == "delta":
				return {"trees": ["swl_lantern_mangrove_canepalm", "swl_knee_spring_cypress", "swl_sprawl_oak"], "under": ["swl_cork_oak_chaparral"], "stand": "open"}
			elif station_id == "gorge":
				return {"trees": ["swl_crimson_ghost_madrone", "swl_cork_oak_chaparral", "swl_sprawl_oak"], "under": ["swl_lantern_mangrove_canepalm"], "stand": "open"}
			else: # `plain`
				return {"trees": ["swl_sprawl_oak", "swl_knee_spring_cypress", "swl_crimson_ghost_madrone"], "under": ["swl_cork_oak_chaparral", "swl_lantern_mangrove_canepalm"], "stand": "climax"}
		"nwlowlands":
			if station_id == "margins":
				return {"trees": ["nwl_caranda_flood_palm", "nwl_tower_ash_bluegum", "nwl_glow_willow"], "under": ["nwl_ediacaran_sea_pen", "nwl_sky_bamboo_clump"], "stand": "open"}
			else: # `lowlands`
				return {"trees": ["nwl_tower_ash_bluegum", "nwl_sky_bamboo_clump", "nwl_glow_willow"], "under": ["nwl_ediacaran_sea_pen", "nwl_caranda_flood_palm"], "stand": "climax"}
		"nhighlands":
			if station_id == "alpine":
				return {"trees": ["nh_bog_krummholz_cottongrass"], "under": ["nh_bog_krummholz_cottongrass"], "stand": "sparse"}
			elif station_id == "bogs":
				return {"trees": ["nh_great_trumpet_xeno", "nh_bog_krummholz_cottongrass"], "under": ["nh_bog_krummholz_cottongrass"], "stand": "sparse"}
			elif station_id == "foothills":
				return {"trees": ["swl_sprawl_oak", "swl_cork_oak_chaparral", "swl_crimson_ghost_madrone"], "under": ["nh_bog_krummholz_cottongrass"], "stand": "open"}
			elif station_id == "montane":
				return {"trees": ["nh_ember_giant_sequoia", "nh_great_spruce_cedar", "nh_great_trumpet_xeno"], "under": ["nh_bog_krummholz_cottongrass"], "stand": "open"}
			else: # `oldgrowth`
				return {"trees": ["nh_great_spruce_cedar", "nh_hoh_moss_maple", "nh_great_trumpet_xeno", "nh_ember_giant_sequoia"], "under": ["nh_bog_krummholz_cottongrass"], "stand": "climax"}
		"shighlands":
			if station_id in ["fellfield", "ordeal"]:
				# Strictly TREELESS alpine fellfield & ordeal ramp (`0` trees! Fibonacci spiral cushions on dry frost-ground only!)
				return {"trees": [], "under": ["sh_helix_poplar_cushion"], "stand": "treeless"}
			elif station_id == "shumar":
				return {"trees": ["sh_rope_pine_helix_fir", "sh_volute_groundsel"], "under": ["sh_helix_poplar_cushion"], "stand": "sparse"}
			elif station_id == "conifers":
				return {"trees": ["sh_rope_pine_helix_fir", "sh_volute_groundsel", "sh_spiral_frill_xeno"], "under": ["sh_helix_poplar_cushion"], "stand": "open"}
			else: # `cloud`
				return {"trees": ["sh_spiral_frill_xeno", "sh_volute_groundsel", "sh_rope_pine_helix_fir"], "under": ["sh_helix_poplar_cushion"], "stand": "climax"}
	return {"trees": [], "under": [], "stand": "open"}


func _populate_station_flora(
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	h_eye: Vector3,
	h_tgt: Vector3,
	excls: Array,
	stats: Dictionary
) -> void:
	var cfg := _species_roster_for_station(biome_id, station_id)
	var tree_sps: Array = cfg["trees"]
	var under_sps: Array = cfg["under"]
	var stand := str(cfg["stand"])

	var grp := Node3D.new()
	grp.name = "HighlandsLowlandsFiveStageFlora"
	_hl_root.add_child(grp)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rng := KRand.Stream.new(((biome_id + "/" + station_id + ":flora").hash() & 0x7FFFFFFF) + 511)
	var look2 := Vector2(h_tgt.x - h_eye.x, h_tgt.z - h_eye.z)
	var fwd := look2.normalized() if look2.length() > 0.1 else Vector2(0.0, -1.0)
	var cam2 := Vector2(h_eye.x, h_eye.z)

	var buckets: Dictionary = {} # key "sp|stage" -> Array[Transform3D]
	var stage_counts: Dictionary = stats["stages"]

	# Stage weights by ecological succession mode (`climax`: elder-heavy; `open`/`sparse`: active multi-age recruitment!)
	var stage_weights: Array[float] = [0.24, 0.26, 0.24, 0.16, 0.10]
	if stand == "climax":
		stage_weights = [0.06, 0.08, 0.16, 0.42, 0.28]
	elif stand == "open":
		stage_weights = [0.20, 0.24, 0.22, 0.20, 0.14]

	# 1. Core 5-stage tree cohorts (`0` on `treeless` `fellfield` / `ordeal`!)
	if not tree_sps.is_empty():
		var want_trees := 56 if stand == "climax" else (42 if stand == "open" else 22)
		var placed_t := 0
		var tries := 0
		while placed_t < want_trees and tries < want_trees * 12:
			tries += 1
			var px := lerpf(bx.x + 16.0, bx.z - 16.0, rng.next())
			var pz := lerpf(bx.y + 16.0, bx.w - 16.0, rng.next())
			var p2 := Vector2(px, pz)
			var rel := p2 - cam2
			# Keep immediate hero lens corridor clear of blocking foreground trunks!
			var proj := rel.dot(fwd)
			if p2.distance_to(cam2) < 18.0 or (proj > -2.0 and proj < 46.0 and absf(rel.x * fwd.y - rel.y * fwd.x) < 12.5):
				continue
			# Preserve `swhighlands/pillars` bare `62x60 m` Watch Pillar top (elevated flat plateau near center/target)
			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if not is_finite(gh) or wh > gh - 0.35:
				continue
			if biome_id == "swhighlands" and station_id == "pillars" and gh > h_eye.y + 18.0:
				continue
			var sl := float(sampler.call("slope", px, pz))
			if sl > 0.52:
				continue
			var hit_ex := false
			for ex_v: Variant in excls:
				var ex3 := ex_v as Vector3
				if p2.distance_to(Vector2(ex3.x, ex3.y)) < ex3.z + 2.5:
					hit_ex = true
					break
			if hit_ex:
				continue

			# Guarantee all 5 stages appear on every treed station, then sample ecological stage distribution
			var st_i := placed_t if placed_t < 5 else _pick_weighted_stage(rng.next(), stage_weights)
			var st_nm: String = HlFlora.STAGES[st_i]
			var sp_nm: String = str(tree_sps[placed_t % tree_sps.size()])
			var bk := sp_nm + "|" + st_nm
			if not buckets.has(bk):
				buckets[bk] = []
			var sc := 0.86 + rng.next() * 0.32
			var gy := HlLandforms._min_perimeter_y(sampler, px, pz, 1.4 * sc)
			(buckets[bk] as Array).append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3.ONE * sc), Vector3(px, gy - 0.12, pz)))
			stage_counts[st_nm] = int(stage_counts[st_nm]) + 1
			placed_t += 1
		stats["trees_placed"] = placed_t

		# FarTerrain canopy continuation (`250..780 m`) so forested stations merge naturally into distant hills
		var want_far := 110 if stand == "climax" else (72 if stand == "open" else 28)
		var far_placed := 0
		var ftries := 0
		while far_placed < want_far and ftries < want_far * 8:
			ftries += 1
			var ang_f := rng.next() * TAU
			var rad_f := lerpf(255.0, 780.0, sqrt(rng.next()))
			var fx := cx + cos(ang_f) * rad_f
			var fz := cz + sin(ang_f) * rad_f
			if fx > bx.x - 10.0 and fx < bx.z + 10.0 and fz > bx.y - 10.0 and fz < bx.w + 10.0:
				continue
			# Keep northern cloud-sea abyss clear on `shighlands/cloud`
			if biome_id == "shighlands" and station_id == "cloud" and fz < bx.y - 40.0:
				continue
			var fgh := float(sampler.call("terrain_h", fx, fz))
			var fwh := float(sampler.call("water_h", fx, fz))
			if not is_finite(fgh) or fwh > fgh - 0.45 or float(sampler.call("slope", fx, fz)) > 0.55:
				continue
			var fsp: String = str(tree_sps[far_placed % tree_sps.size()])
			var fst: String = "veteran" if (far_placed % 3 == 0) else "mature"
			var fbk := fsp + "|" + fst
			if not buckets.has(fbk):
				buckets[fbk] = []
			var fsc := 0.92 + rng.next() * 0.34
			(buckets[fbk] as Array).append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3.ONE * fsc), Vector3(fx, fgh - 0.25, fz)))
			far_placed += 1
		stats["far_trees_placed"] = far_placed

	# 2. Understory / Cushion / Xerophyte 5-stage scatter
	if not under_sps.is_empty():
		var want_u := 86 if stand == "climax" else (68 if stand == "open" else 48)
		var placed_u := 0
		var utries := 0
		while placed_u < want_u and utries < want_u * 10:
			utries += 1
			var ux := lerpf(bx.x + 12.0, bx.z - 12.0, rng.next())
			var uz := lerpf(bx.y + 12.0, bx.w - 12.0, rng.next())
			if Vector2(ux, uz).distance_to(cam2) < 6.5:
				continue
			var ugh := float(sampler.call("terrain_h", ux, uz))
			var uwh := float(sampler.call("water_h", ux, uz))
			if not is_finite(ugh) or uwh > ugh - 0.20 or float(sampler.call("slope", ux, uz)) > 0.48:
				continue
			if biome_id == "swhighlands" and station_id == "pillars" and ugh > h_eye.y + 18.0:
				continue
			# On `shighlands/fellfield`, keep active blue/white glacier ice free of plants (place cushions on dry rocky fellfield!)
			if biome_id == "shighlands" and station_id == "fellfield":
				var gc_lin: Color = sampler.call("ground_color_linear", ux, uz)
				if gc_lin.b > 0.38 and gc_lin.b > gc_lin.r * 1.05:
					continue
			var ust_i := placed_u % 5
			var ust_nm: String = HlFlora.STAGES[ust_i]
			var usp_nm: String = str(under_sps[placed_u % under_sps.size()])
			var ubk := usp_nm + "|" + ust_nm
			if not buckets.has(ubk):
				buckets[ubk] = []
			var usc := 0.85 + rng.next() * 0.35
			(buckets[ubk] as Array).append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3.ONE * usc), Vector3(ux, ugh - 0.05, uz)))
			if tree_sps.is_empty():
				stage_counts[ust_nm] = int(stage_counts[ust_nm]) + 1
			placed_u += 1
		stats["understory_placed"] = placed_u

	for bk_key: String in buckets.keys():
		var xfs: Array = buckets[bk_key]
		if xfs.is_empty():
			continue
		var parts := bk_key.split("|")
		if parts.size() < 2 or not _flora_protos.has(parts[0]):
			continue
		var mesh_p: ArrayMesh = (_flora_protos[parts[0]] as Dictionary).get(parts[1], null)
		if mesh_p == null or mesh_p.get_surface_count() == 0:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_p
		mm.instance_count = xfs.size()
		for i: int in xfs.size():
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("Flora_" + parts[0] + "_" + parts[1]).validate_node_name()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		grp.add_child(mmi)


static func _pick_weighted_stage(r: float, weights: Array[float]) -> int:
	var acc := 0.0
	for i: int in weights.size():
		acc += weights[i]
		if r <= acc:
			return i
	return weights.size() - 1


func _sync_atmosphere_from_host() -> void:
	var host_p := get_parent()
	if host_p == null:
		return
	var sky_v: Variant = host_p.get("sky")
	if not (sky_v is Object):
		return
	var sky_o := sky_v as Object
	var hr := float(sky_o.get("hour")) if sky_o.get("hour") != null else 15.0
	var night_k := maxf(smoothstep(17.4, 20.2, hr), 1.0 - smoothstep(4.6, 7.3, hr))
	var day_w := clampf(1.0 - night_k, 0.0, 1.0)

	var sun_dir := Vector3(0.45, 0.78, 0.43)
	var sun_l := sky_o.get("sun") as DirectionalLight3D
	if sun_l != null:
		sun_dir = sun_l.global_transform.basis.z.normalized()
		sun_l.light_volumetric_fog_energy = 0.36 * day_w

	HlLandforms.update_materials_time_of_day(_mats, _active_biome, _active_station, night_k, sun_dir)

	var env := sky_o.get("env") as Environment
	if env == null:
		return
	# Strict Zero Night-Glow & Crisp Non-Washed-Out Daytime Atmosphere!
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	env.glow_bloom = 0.0
	env.glow_intensity = 0.16
	env.glow_hdr_threshold = 1.50

	var is_humid := _active_biome in ["swhighlands", "swlowlands", "nwlowlands"] or (_active_biome == "nhighlands" and _active_station in ["oldgrowth", "bogs"]) or (_active_biome == "shighlands" and _active_station == "cloud")
	if night_k > 0.72:
		env.volumetric_fog_enabled = false
	else:
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = (0.0014 if is_humid else 0.0008) * day_w
		env.volumetric_fog_anisotropy = 0.16
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_albedo = Color(0.76, 0.82, 0.86)

	var day_fog_col := Color(0.60, 0.68, 0.74) if is_humid else Color(0.58, 0.65, 0.75)
	env.fog_light_color = day_fog_col.lerp(Color(0.022, 0.026, 0.036), night_k)
	env.fog_light_energy = lerpf(0.72, 0.06, night_k)
	env.fog_sun_scatter = 0.032 * day_w
	env.fog_aerial_perspective = 0.075 * day_w
	env.fog_density = (0.00020 if is_humid else 0.00013) * lerpf(1.0, 0.22, night_k)
