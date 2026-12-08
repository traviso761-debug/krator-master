extends Node3D
## OPAL VALLEY STATION QUALITY PASS (`godot/opalvalley/ov_station_look.gd`).
## Brings the full Xanadu-grade 1K PBR material restoration, de-linearized AgX vertex colours, 3D mother-of-pearl lotus
## trumpet chalices, zero-bleed 3D dome-cambered `card.leaf.photonic` broadleaf crowns, continuous `0 -> 1` fiber-optic
## weeping willow ribbons, smoothed opaline sinter/cushion/druse/ice-serac geometry, drifting opaline silica prism-motes
## (`XaDreamAir` with `opaline_mode = 1.0`), and all 5 architectural growth stages (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) + parent-offspring dispersal halos (`OvOpalFlora`) to all 5 Opal Valley stations in
## `res://biome_testbed.tscn`:
##   - `glacier`   (Prism Glacier Snout & Opaline Ice-Caves, +4,150 m, ET, -2 °C)
##   - `upperbed`  (Milk-Opal Subalpine Tarns & Placer Bars, +2,540 m, Dfc, +8 °C)
##   - `middlebed` (Harlequin Sinter Lakes & Black-Opal Adits, +1,340 m, Cfb, +14 °C — default station)
##   - `lowerbed`  (Fire-Opal Canyon Pools & Tuff Galleries, +275 m, Cfa, +21 °C)
##   - `riftmouth` (Opal Cataract Gorge & Xanadu Threshold, +60 m, Af, +22 °C)

const OvOpalFlora := preload("res://opalvalley/ov_opal_flora.gd")
const XaDreamAir := preload("res://xanadu/xa_dream_air.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")

const LOTUS_CELL := Rect2(0.021, 0.361, 0.314, 0.273)
const RACEME_CELL := Rect2(0.352, 0.670, 0.301, 0.303)
const BEARD_CELL := Rect2(0.375, 0.348, 0.250, 0.309)
const WILLOW_CELL := Rect2(0.408, 0.336, 0.184, 0.330)
const HANG_CELL := Rect2(0.184, 0.016, 0.631, 0.936)

var _tex_cache := {}
var _opal_ready := false
var _opal_protos := {}
var _opal_by_species := {}
var _opal_root: Node3D = null
var _dream_air: Node3D = null
var last_stats := {}

var _nacre_lotus_mesh: ArrayMesh = null
var _smooth_dome_mesh: ArrayMesh = null


func _ready() -> void:
	_opal_root = Node3D.new()
	_opal_root.name = "OpalValleyHeroFlora"
	add_child(_opal_root)


func clear_pass() -> void:
	if _opal_root != null:
		for ch: Node in _opal_root.get_children():
			_opal_root.remove_child(ch)
			ch.queue_free()
		_opal_root.visible = false
	if _dream_air != null:
		_dream_air.visible = false


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	var key := abs_path + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	if not FileAccess.file_exists(abs_path):
		_tex_cache[key] = null
		return null
	var t := KratorCook.texture_file(abs_path, role)
	_tex_cache[key] = t
	return t


func _ensure_shared_assets() -> void:
	if _nacre_lotus_mesh == null:
		_nacre_lotus_mesh = _build_unit_nacre_lotus_cup()
	if _smooth_dome_mesh == null:
		_smooth_dome_mesh = _build_unit_smooth_dome()
	if not _opal_ready:
		_opal_ready = true
		OvOpalFlora.build_prototypes(_opal_protos, _opal_by_species)
		OvOpalFlora.dress_materials(_opal_protos, _repo_root(), _tex_cache, 1.02)


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "opalvalley"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()

	var repo := _repo_root()
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var dream_k := 0.84 if station_id == "glacier" else (1.10 if station_id in ["middlebed", "riftmouth"] else 0.98)

	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"opal_trees": 0,
		"opal_clusters": 0,
	}

	_dress_buckets(station_id, world_root, xa_tex, lib_dir, dream_k, stats)
	_dress_items(station_id, world_root, xa_tex, lib_dir, dream_k, stats)
	_dress_station_water(station_id, world_root)
	if station_id == "glacier":
		_build_glacier_ice_portal(sampler, lib_dir)
	_populate_opal_flora(station_id, sampler, stats)
	_ensure_opaline_air(cam, station_id)
	last_stats = stats
	return stats


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if station_id == "upperbed":
		# Step onto the terrace lip so the camera frames the milky-turquoise tarn, triple waterfalls, frost willows & cloud pines
		var ex := 656.0
		var ez := 438.0
		var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
		var tx := 796.0
		var tz := 496.0
		var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
		return {
			"eye": Vector3(ex, eg + 11.5, ez),
			"target": Vector3(tx, tg + 3.2, tz),
		}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if station_id == "middlebed":
		var ex := cx - 36.0
		var ez := cz + 42.0
		var ey := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez))) + 4.8
		var ty := maxf(float(sampler.call("terrain_h", cx + 28.0, cz - 24.0)), float(sampler.call("water_h", cx + 28.0, cz - 24.0))) + 4.2
		out.append({"label": "Opal-Bark & Sinter Candelabra Shore", "eye": Vector3(ex, ey, ez), "target": Vector3(cx + 28.0, ty, cz - 24.0)})
	elif station_id == "glacier":
		var gx := cx - 28.0
		var gz := cz + 38.0
		var gy := maxf(float(sampler.call("terrain_h", gx, gz)), float(sampler.call("water_h", gx, gz))) + 3.2
		var gty := maxf(float(sampler.call("terrain_h", cx + 32.0, cz - 14.0)), float(sampler.call("water_h", cx + 32.0, cz - 14.0))) + 3.5
		out.append({"label": "Moraine Hyalite Cryospires & Ice Portal", "eye": Vector3(gx, gy, gz), "target": Vector3(cx + 32.0, gty, cz - 14.0)})
	return out


func _ensure_opaline_air(cam: Camera3D, station_id: String) -> void:
	if cam == null:
		return
	if _dream_air == null or not is_instance_valid(_dream_air):
		_dream_air = XaDreamAir.new()
		_dream_air.name = "OpalValleyPrismMotes"
		cam.add_child(_dream_air)
	elif _dream_air.get_parent() != cam:
		if _dream_air.get_parent() != null:
			_dream_air.get_parent().remove_child(_dream_air)
		cam.add_child(_dream_air)
	var sm := (_dream_air as MultiMeshInstance3D).material_override as ShaderMaterial
	if sm != null:
		sm.set_shader_parameter("opaline_mode", 1.0)
	_dream_air.visible = true
	var mm := (_dream_air as MultiMeshInstance3D).multimesh
	if mm != null:
		mm.visible_instance_count = 115 if station_id == "glacier" else 160


# ==============================================================================
# 1. DRESS EXPORTED BUCKETS (Xanadu-kin boles, walk-in adit vug opal, glacial ice)
# ==============================================================================

func _dress_buckets(_station_id: String, world_root: Node3D, xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		var am := mi.mesh as ArrayMesh
		if am.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var bname := (str(meta.get("name", "")) + " " + str(meta.get("label", "")) + " " + mi.name).to_lower()
		var orig_mat := mi.material_override if mi.material_override != null else am.surface_get_material(0)
		var sm := (orig_mat.duplicate() as ShaderMaterial) if (orig_mat is ShaderMaterial) else null
		if sm == null:
			continue
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("dream_k", dream_k)

		if bname.contains("vug") or bname.contains("opal"):
			mi.mesh = _soften_array_mesh(am, 0.34)
			_bind_bark_pbr(sm, "opal_matrix", xa_tex, lib_dir)
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("irid_a", Vector3(1.06, 1.00, 0.96))
			sm.set_shader_parameter("irid_b", Vector3(0.70, 1.14, 1.34))
			mi.material_override = sm
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue

		if bname.contains("trumpet"):
			mi.mesh = _smooth_trumpet_funnel_mesh(am)
			_bind_bark_pbr(sm, "nacre", xa_tex, lib_dir)
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("silk_back_k", 0.56)
			mi.material_override = sm
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue

		mi.mesh = _soften_array_mesh(am, 0.28)
		var slot := "opal_matrix" if (bname.contains("agate") or bname.contains("bark1")) else _bark_slot_for_name(bname)
		_bind_bark_pbr(sm, slot, xa_tex, lib_dir)
		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


# ==============================================================================
# 2. DRESS EXPORTED ITEMS (Nacre Lotus Cups, Photonic Crowns, Cushions, Seracs)
# ==============================================================================

func _dress_items(_station_id: String, world_root: Node3D, xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var mat_cache := {}
	var broad_cache := {}
	var ribbon_cache := {}
	var soft_cache := {}

	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var raw_name := str(meta.get("name", mmi.name)).to_lower()
		var iname := raw_name.trim_prefix("biome:")

		if iname == "star":
			mmi.visible = false
			continue

		var orig_mat := mmi.material_override if mmi.material_override != null else mmi.multimesh.mesh.surface_get_material(0)
		var orig_sm := orig_mat as ShaderMaterial
		if orig_sm == null:
			continue

		# 1. Nacre Lotus Trumpet rim blooms -> 3D multi-whorl mother-of-pearl lotus chalices!
		if iname == "lotus":
			mmi.multimesh.mesh = _nacre_lotus_mesh
			if not mat_cache.has("nacre_lotus_3d"):
				var lsm := orig_sm.duplicate() as ShaderMaterial
				lsm.set_shader_parameter("srgb_vcol", false)
				lsm.set_shader_parameter("dream_k", dream_k)
				lsm.set_shader_parameter("flip_v", false)
				lsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				lsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				lsm.set_shader_parameter("alpha_test", 0.34)
				lsm.set_shader_parameter("back_light", 0.78)
				lsm.set_shader_parameter("petal_irid", Vector4(0.84, 1.10, 1.24, 0.62))
				var ltex := _tex(xa_tex + "lotus.albedo.webp", "albedo")
				if ltex != null:
					lsm.set_shader_parameter("albedo_tex", ltex)
					lsm.set_shader_parameter("has_tex", true)
				mat_cache["nacre_lotus_3d"] = lsm
			mmi.material_override = mat_cache["nacre_lotus_3d"]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 2. De-grid & 3D dome-camber `broad` broadleaf clumps onto zero-bleed single rosettes of 1K `card.leaf.photonic`!
		if iname == "broad" and mmi.multimesh.mesh is ArrayMesh:
			var bid_m := mmi.multimesh.mesh.get_instance_id()
			if not broad_cache.has(bid_m):
				broad_cache[bid_m] = _build_photonic_broad_clump(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = broad_cache[bid_m]
			var bm_key := "photonic_broad_%d" % orig_sm.get_instance_id()
			if not mat_cache.has(bm_key):
				var bsm := orig_sm.duplicate() as ShaderMaterial
				bsm.set_shader_parameter("srgb_vcol", false)
				bsm.set_shader_parameter("dream_k", dream_k)
				bsm.set_shader_parameter("flip_v", false)
				bsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				bsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				bsm.set_shader_parameter("alpha_test", 0.32)
				bsm.set_shader_parameter("desat_gain", 0.0)
				bsm.set_shader_parameter("back_light", 0.56)
				bsm.set_shader_parameter("petal_irid", Vector4(0.46, 1.04, 1.22, 0.46))
				bsm.set_shader_parameter("crown_b", Vector4(-0.45, 0.45, 0.72, 0.24))
				var ptex := _tex(lib_dir + "card.leaf.photonic/albedo.png", "albedo")
				if ptex != null:
					bsm.set_shader_parameter("albedo_tex", ptex)
					bsm.set_shader_parameter("has_tex", true)
				mat_cache[bm_key] = bsm
			mmi.material_override = mat_cache[bm_key]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 3. Stretch weeping `glassplume` frost-willow & hanging ribbons continuously `0 -> 1`
		if iname in ["raceme", "catkin", "beard", "willow", "strand", "strand1"] and mmi.multimesh.mesh is ArrayMesh:
			var rid_m := "%d|%s" % [mmi.multimesh.mesh.get_instance_id(), iname]
			if not ribbon_cache.has(rid_m):
				ribbon_cache[rid_m] = _stretch_unit_ribbon(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = ribbon_cache[rid_m]
			var rkey := "opal_ribbon_%s_%d" % [iname, orig_sm.get_instance_id()]
			if not mat_cache.has(rkey):
				var rsm := orig_sm.duplicate() as ShaderMaterial
				rsm.set_shader_parameter("srgb_vcol", false)
				rsm.set_shader_parameter("dream_k", dream_k)
				rsm.set_shader_parameter("flip_v", false)
				var rfile := "hang.albedo.webp"
				var rcell := HANG_CELL
				if iname in ["raceme", "catkin"]:
					rfile = "raceme.albedo.webp"; rcell = RACEME_CELL
				elif iname == "beard":
					rfile = "beard.albedo.webp"; rcell = BEARD_CELL
				elif iname == "willow":
					rfile = "willow.albedo.webp"; rcell = WILLOW_CELL
				var rtex := _tex(xa_tex + rfile, "albedo")
				if rtex != null:
					rsm.set_shader_parameter("albedo_tex", rtex)
					rsm.set_shader_parameter("has_tex", true)
					rsm.set_shader_parameter("uv_offset", rcell.position)
					rsm.set_shader_parameter("uv_repeat", rcell.size)
				rsm.set_shader_parameter("back_light", 0.68)
				rsm.set_shader_parameter("petal_irid", Vector4(0.74, 1.06, 1.24, 0.50))
				mat_cache[rkey] = rsm
			mmi.material_override = mat_cache[rkey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 4. Opaline silica cushions, sinter chalices, stalks, nacre caps & hyalite bracts -> smooth normals + 1K opaline PBR!
		if iname in ["opcushion", "opchalice", "opstalk", "opnacrecap", "ophyalitebract", "opmistbegonia", "opfirebract", "oppeacockmoss", "opheath", "ball", "cushion"]:
			if iname == "ball":
				mmi.multimesh.mesh = _smooth_dome_mesh
			elif mmi.multimesh.mesh is ArrayMesh:
				var sid0 := mmi.multimesh.mesh.get_instance_id()
				if not soft_cache.has(sid0):
					soft_cache[sid0] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.36)
				mmi.multimesh.mesh = soft_cache[sid0]
			var op_slot := "sinter_opaline"
			if iname in ["opnacrecap", "opmistbegonia"]:
				op_slot = "nacre"
			elif iname in ["opchalice", "opfirebract"]:
				op_slot = "ammolite"
			elif iname in ["opstalk"]:
				op_slot = "opal_matrix"
			var okey := "opal_solid_%s_%d" % [op_slot, orig_sm.get_instance_id()]
			if not mat_cache.has(okey):
				var osm := orig_sm.duplicate() as ShaderMaterial
				osm.shader = KratorBiome.BARK
				osm.set_shader_parameter("srgb_vcol", false)
				osm.set_shader_parameter("dream_k", dream_k)
				osm.set_shader_parameter("mode", 1)
				osm.set_shader_parameter("irid_a", Vector3(1.02, 1.02, 1.04))
				osm.set_shader_parameter("irid_b", Vector3(0.76, 1.12, 1.28))
				osm.set_shader_parameter("silk_back_k", 0.58 if op_slot == "nacre" else 0.26)
				_bind_bark_pbr(osm, op_slot, xa_tex, lib_dir)
				osm.set_shader_parameter("uv_repeat", Vector2(2.4, 2.4))
				mat_cache[okey] = osm
			mmi.material_override = mat_cache[okey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 5. Remaining items (prism ferns, lotus pads, seracs, boulders, reeds, blooms): linear AgX colours + photonic sheen
		if iname in ["boulder", "serac", "trunk", "rod"] and mmi.multimesh.mesh is ArrayMesh:
			var sid_b := mmi.multimesh.mesh.get_instance_id()
			if not soft_cache.has(sid_b):
				soft_cache[sid_b] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.34)
			mmi.multimesh.mesh = soft_cache[sid_b]

		var bslot_g := "glacier_ice" if iname == "serac" else _bark_slot_for_name(iname)
		var gkey := "%d|%s" % [orig_sm.get_instance_id(), bslot_g]
		if not mat_cache.has(gkey):
			var gsm := orig_sm.duplicate() as ShaderMaterial
			gsm.set_shader_parameter("srgb_vcol", false)
			gsm.set_shader_parameter("dream_k", dream_k)
			if bslot_g != "":
				_bind_bark_pbr(gsm, bslot_g, xa_tex, lib_dir)
			elif gsm.shader == KratorBiome.FOLIAGE:
				gsm.set_shader_parameter("back_light", 0.56)
				gsm.set_shader_parameter("petal_irid", Vector4(0.68, 1.06, 1.20, 0.38))
			mat_cache[gkey] = gsm
		mmi.material_override = mat_cache[gkey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


## Pearlescent colloidal silica rock-flour & harlequin lake water tuning per Opal Valley terrace (`PLAN.md` §1.2, §6).
func _dress_station_water(station_id: String, world_root: Node3D) -> void:
	var wnode := world_root.get_node_or_null("Water")
	if wnode == null:
		return
	var col := Color(0.18, 0.54, 0.60, 0.86) # middlebed opaline turquoise
	if station_id in ["glacier", "upperbed"]:
		col = Color(0.32, 0.68, 0.72, 0.90) # milky-turquoise colloidal silica nanosphere rock-flour!
	elif station_id == "lowerbed":
		col = Color(0.14, 0.48, 0.50, 0.84)
	elif station_id == "riftmouth":
		col = Color(0.16, 0.52, 0.56, 0.85)
	for ch: Node in wnode.get_children():
		var mi := ch as MeshInstance3D
		if mi == null:
			continue
		var mat := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh != null and mi.mesh.get_surface_count() > 0 else null)
		if mat is StandardMaterial3D:
			var smat := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			smat.albedo_color = col
			smat.roughness = 0.05
			mi.material_override = smat


# ==============================================================================
# 3. 5-STAGE ARCHITECTURAL OPALINE & EXTREME-CLIMATE FLORA PLACEMENT
# ==============================================================================

static func _append_station_plant(proto_xf: Dictionary, pkey: String, wx: float, wy: float, wz: float,
		snrm: Vector3, tilt_k: float, yaw: float, sxz: float, sy: float, sink: float) -> void:
	if pkey == "":
		return
	var up_v := Vector3(snrm.x * tilt_k, 1.0, snrm.z * tilt_k).normalized()
	var fwd_h := Vector3(sin(yaw), 0.0, cos(yaw))
	var right_v := up_v.cross(fwd_h)
	right_v = Vector3.RIGHT if right_v.length_squared() < 1e-6 else right_v.normalized()
	var fwd_v := right_v.cross(up_v).normalized()
	var basis := Basis(right_v * sxz, up_v * sy, fwd_v * sxz)
	if not proto_xf.has(pkey):
		proto_xf[pkey] = []
	(proto_xf[pkey] as Array).append(Transform3D(basis, Vector3(wx, wy - sink, wz)))


## True on the Prism Glacier's ice tongue (`x > -275, |z| < 345` or blue-white ice ground colour) so nothing ever roots on ice!
static func _on_glacier_ice(station_id: String, wx: float, wz: float, sampler: RefCounted) -> bool:
	if station_id != "glacier":
		return false
	if wx > -275.0 and absf(wz) < 348.0:
		return true
	var gc: Color = sampler.call("ground_color_linear", wx, wz)
	return gc.b > gc.r * 1.06 and gc.b > 0.36


func _populate_opal_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	if _opal_root == null or _opal_protos.is_empty():
		return
	_opal_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var ctr := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var existing: PackedVector3Array = sampler.get("existing_crowns")

	var tree_pool: Array = []
	var ug_pool: Array = []
	var tree_step := 21.0
	var tree_prob := 0.52
	var ug_step := 8.8
	var ug_prob := 0.62
	var rad := 360.0
	var urad := 260.0
	var max_tree_sl := 0.42
	var max_ug_sl := 0.48
	var sc_range := Vector2(0.88, 1.18)
	var is_climax := false
	var stg_tally := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}

	match station_id:
		"glacier":
			# +4,150 m ET/EF Prism Glacier snout: ice tongue strictly bare; terminal & lateral moraines grow
			# translucent `cryospire` hyalite pagodas, wind-sheared `prismkrummholz` bonsai, and `ov_hyalitecushion`!
			tree_pool = ["cryospire", "cryospire", "prismkrummholz"]
			ug_pool = ["ov_hyalitecushion", "ov_hyalitecushion", "ov_nacrelily"]
			tree_step = 18.5; tree_prob = 0.58; max_tree_sl = 0.66; max_ug_sl = 0.70
			ug_step = 9.2; ug_prob = 0.60
			rad = 420.0; urad = 320.0
			sc_range = Vector2(0.84, 1.20)
		"upperbed":
			# +2,540 m Dfc Milk-Opal Subalpine Tarns: `cryospire` on cold moraine bars, `prismkrummholz` on headlands,
			# and first sheltered `nacrepagoda` along tarn outlets!
			tree_pool = ["prismkrummholz", "cryospire", "nacrepagoda"]
			ug_pool = ["ov_hyalitecushion", "ov_prismfern", "ov_nacrelily"]
			tree_step = 20.5; tree_prob = 0.52; max_tree_sl = 0.54; max_ug_sl = 0.58
			ug_step = 8.8; ug_prob = 0.62
		"middlebed":
			# +1,340 m Cfb Harlequin Sinter Lakes & Black-Opal Adits: `opalbark_hero` photonic groves, `sintercandelabra`
			# around steaming vents & geyserite dams, `nacrepagoda` by cascades, and `prismkrummholz` on basalt scarps!
			tree_pool = ["opalbark_hero", "opalbark_hero", "sintercandelabra", "nacrepagoda", "prismkrummholz"]
			ug_pool = ["ov_prismfern", "ov_nacrelily", "ov_nacrelily"]
			tree_step = 20.0; tree_prob = 0.56; max_tree_sl = 0.48; max_ug_sl = 0.54
			ug_step = 8.4; ug_prob = 0.66
		"lowerbed":
			# +275 m Cfa Fire-Opal Canyon Pools: lush `opalbark_hero`, `nacrepagoda`, and `sintercandelabra` on tuff sills!
			tree_pool = ["opalbark_hero", "nacrepagoda", "nacrepagoda", "sintercandelabra"]
			ug_pool = ["ov_prismfern", "ov_prismfern", "ov_nacrelily"]
			tree_step = 20.0; tree_prob = 0.56; max_tree_sl = 0.46; max_ug_sl = 0.52
			ug_step = 8.2; ug_prob = 0.68
		"riftmouth":
			# +60 m Af Opal Cataract Gorge & Xanadu Threshold: towering mist-drenched `nacrepagoda` & `opalbark_hero`!
			tree_pool = ["nacrepagoda", "nacrepagoda", "opalbark_hero", "prismkrummholz"]
			ug_pool = ["ov_prismfern", "ov_prismfern", "ov_nacrelily"]
			tree_step = 19.5; tree_prob = 0.58; max_tree_sl = 0.50; max_ug_sl = 0.56
			ug_step = 8.0; ug_prob = 0.70
			sc_range = Vector2(0.98, 1.30)
			is_climax = true

	var proto_xf: Dictionary = {}

	# A. All 5 Architectural Growth Stages + Conspecific Seed-Parent Dispersal Halos
	var i0 := int(floor((ctr.x - rad) / tree_step))
	var i1 := int(ceil((ctr.x + rad) / tree_step))
	var j0 := int(floor((ctr.y - rad) / tree_step))
	var j1 := int(ceil((ctr.y + rad) / tree_step))
	for j: int in range(j0, j1 + 1):
		for i: int in range(i0, i1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 8101) - 0.5) * 0.84) * tree_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 8147) - 0.5) * 0.84) * tree_step
			var d_ctr := Vector2(wx - ctr.x, wz - ctr.y).length()
			if d_ctr > rad or _on_glacier_ice(station_id, wx, wz, sampler):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.22:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > max_tree_sl:
				continue
			var grove_n := SamplerScript.vnoise2(wx * 0.022, wz * 0.022, 8209)
			var slope_fade := 1.0 - smoothstep(max_tree_sl * 0.64, max_tree_sl, sl)
			if SamplerScript.hash01(i, j, 8243) > tree_prob * (0.48 + 0.82 * grove_n) * slope_fade:
				continue
			var blocked := false
			for k: int in existing.size():
				var ec := existing[k]
				if (wx - ec.x) * (wx - ec.x) + (wz - ec.y) * (wz - ec.y) < 15.0:
					blocked = true
					break
			if blocked:
				continue

			var u_sp := SamplerScript.hash01(i, j, 8293)
			var sp_name := str(tree_pool[int(floor(u_sp * float(tree_pool.size()))) % tree_pool.size()])
			var moist := float(sampler.call("shore_moisture", wx, wz))
			if station_id == "glacier":
				sp_name = "prismkrummholz" if (sl > 0.28 and u_sp < 0.64) else "cryospire"
			elif station_id == "upperbed":
				if sl > 0.24:
					sp_name = "prismkrummholz"
				elif moist > 0.32:
					sp_name = "cryospire" if u_sp < 0.36 else "nacrepagoda"
				else:
					sp_name = "prismkrummholz" if u_sp < 0.64 else "opalbark_hero"
			elif station_id == "middlebed":
				# Warm sinter vents ((180,-360), (-330,-300), (760,-160)) & geyserite dam rims favour `sintercandelabra`!
				var near_vent := Vector2(wx - 180.0, wz + 360.0).length() < 135.0 or Vector2(wx + 330.0, wz + 300.0).length() < 110.0
				if near_vent or (moist > 0.24 and u_sp < 0.48):
					sp_name = "sintercandelabra"
				elif sl > 0.26:
					sp_name = "prismkrummholz"
				elif moist > 0.16 and u_sp > 0.62:
					sp_name = "nacrepagoda"
				else:
					sp_name = "opalbark_hero"
			elif station_id == "lowerbed":
				if sl > 0.26:
					sp_name = "sintercandelabra" if u_sp < 0.55 else "prismkrummholz"
				elif moist > 0.18:
					sp_name = "nacrepagoda" if u_sp < 0.62 else "sintercandelabra"
				else:
					sp_name = "opalbark_hero"
			elif station_id == "riftmouth":
				if sl > 0.28:
					sp_name = "prismkrummholz"
				else:
					sp_name = "nacrepagoda" if (moist > 0.14 or u_sp < 0.56) else "opalbark_hero"

			var r_stg := SamplerScript.hash01(i, j, 8317)
			var stg_name := "mature"
			if is_climax:
				var c_cov := float(sampler.call("canopy_cover", wx, wz))
				if c_cov < 0.45 and r_stg < 0.15:
					stg_name = "seedling" if r_stg < 0.07 else "sapling"
				elif r_stg < 0.31:
					stg_name = "juvenile"
				elif r_stg < 0.72:
					stg_name = "mature"
				else:
					stg_name = "veteran"
			else:
				if r_stg < 0.12:
					stg_name = "seedling"
				elif r_stg < 0.28:
					stg_name = "sapling"
				elif r_stg < 0.48:
					stg_name = "juvenile"
				elif r_stg < 0.80:
					stg_name = "mature"
				else:
					stg_name = "veteran"

			var is_near_hero := d_ctr <= 92.0
			var var_u := SamplerScript.hash01(i, j, 8353) if is_near_hero else (0.15 if SamplerScript.hash01(i, j, 8353) < 0.5 else 0.50)
			var pkey := OvOpalFlora.pick_stage_key(_opal_by_species, sp_name, stg_name, is_near_hero, var_u)
			var sc := lerpf(sc_range.x, sc_range.y, SamplerScript.hash01(i, j, 8377))
			var yaw := SamplerScript.hash01(i, j, 8419) * TAU
			var snrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			var tilt_k := 0.26 if sp_name in ["cryospire", "prismkrummholz"] else 0.15
			var sink := 0.03 if stg_name == "seedling" else (0.05 if stg_name == "sapling" else 0.09)
			_append_station_plant(proto_xf, pkey, wx, gh, wz, snrm, tilt_k, yaw,
				sc * (1.06 if stg_name == "veteran" else 1.0), sc, sink)
			stats["opal_trees"] = int(stats["opal_trees"]) + 1
			stg_tally[stg_name] = int(stg_tally[stg_name]) + 1

			# Conspecific seed-parent dispersal halo: 1-2 seedlings/saplings around near/mid mature & veteran parents
			if stg_name in ["mature", "veteran"] and d_ctr <= 185.0:
				var n_kids := (2 if (stg_name == "veteran" and SamplerScript.hash01(i, j, 8431) < 0.54) else 1) if not is_climax else (1 if SamplerScript.hash01(i, j, 8431) < 0.52 else 0)
				for ki in n_kids:
					var kaz := SamplerScript.hash01(i * 3 + ki, j * 5 + 1, 8461) * TAU
					var kdist := lerpf(2.5, 6.6, SamplerScript.hash01(i * 3 + ki, j * 5 + 2, 8467))
					var kx := wx + cos(kaz) * kdist
					var kz := wz + sin(kaz) * kdist
					if _on_glacier_ice(station_id, kx, kz, sampler):
						continue
					var kgh := float(sampler.call("terrain_h", kx, kz))
					var kwh := float(sampler.call("water_h", kx, kz))
					var ksl := float(sampler.call("slope", kx, kz))
					if kwh > kgh - 0.14 or ksl > max_tree_sl + 0.06:
						continue
					var k_stg := "seedling" if SamplerScript.hash01(i + ki, j, 8501) < 0.58 else "sapling"
					var k_pkey := OvOpalFlora.pick_stage_key(_opal_by_species, sp_name, k_stg, is_near_hero, 0.20)
					var k_sc := sc * lerpf(0.86, 1.12, SamplerScript.hash01(i + ki * 7, j, 8521))
					var k_nrm: Vector3 = sampler.call("terrain_normal", kx, kz, 1.5)
					_append_station_plant(proto_xf, k_pkey, kx, kgh, kz, k_nrm, tilt_k + 0.07,
						SamplerScript.hash01(i, j + ki * 11, 8537) * TAU, k_sc, k_sc, 0.03 if k_stg == "seedling" else 0.05)
					stats["opal_trees"] = int(stats["opal_trees"]) + 1
					stg_tally[k_stg] = int(stg_tally[k_stg]) + 1

	# B. Multi-Phase Opaline Ground Clusters (`ov_prismfern`, `ov_nacrelily`, `ov_hyalitecushion`)
	var ui0 := int(floor((ctr.x - urad) / ug_step))
	var ui1 := int(ceil((ctr.x + urad) / ug_step))
	var uj0 := int(floor((ctr.y - urad) / ug_step))
	var uj1 := int(ceil((ctr.y + urad) / ug_step))
	for j: int in range(uj0, uj1 + 1):
		for i: int in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 8609) - 0.5) * 0.88) * ug_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 8627) - 0.5) * 0.88) * ug_step
			if Vector2(wx - ctr.x, wz - ctr.y).length() > urad or _on_glacier_ice(station_id, wx, wz, sampler):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.08:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > max_ug_sl:
				continue
			var patch_n := SamplerScript.vnoise2(wx * 0.042, wz * 0.042, 8647)
			if SamplerScript.hash01(i, j, 8669) > ug_prob * smoothstep(0.24, 0.80, patch_n) * (1.0 - smoothstep(max_ug_sl * 0.65, max_ug_sl, sl)):
				continue
			var u_usp := SamplerScript.hash01(i, j, 8689)
			var usp_name := str(ug_pool[int(floor(u_usp * float(ug_pool.size()))) % ug_pool.size()])
			var ug_keys: Array = (_opal_by_species.get(usp_name, {}) as Dictionary).get("ug", [])
			if ug_keys.is_empty():
				continue
			var u_cg := SamplerScript.hash01(i, j, 8713)
			var stage_sc := lerpf(0.48, 0.72, u_cg / 0.28) if u_cg < 0.28 else (lerpf(0.78, 1.08, (u_cg - 0.28) / 0.46) if u_cg < 0.74 else lerpf(1.12, 1.38, (u_cg - 0.74) / 0.26))
			var snrm_u: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			var tilt_u := 0.40 if usp_name == "ov_hyalitecushion" else 0.28
			_append_station_plant(proto_xf, str(ug_keys[0]), wx, gh, wz, snrm_u, tilt_u, SamplerScript.hash01(i, j, 8737) * TAU, stage_sc, stage_sc, 0.04)
			stats["opal_clusters"] = int(stats["opal_clusters"]) + 1

	stats["stages"] = stg_tally

	# Consolidate into 1 MultiMesh per active (prototype, part) centered at its instance centroid (keeping total flora draws ~70
	# instead of 4x quadrant explosion), and cast directional shadows ONLY on solid near/mid trunk geometry (`pi == 0`).
	for pkey: String in proto_xf.keys():
		var xfs: Array = proto_xf[pkey]
		var cnt := xfs.size()
		if cnt <= 0 or not _opal_protos.has(pkey):
			continue
		var pr: Dictionary = _opal_protos[pkey]
		var is_tree := pkey.begins_with("0|")
		var is_young := pkey.contains("|s0|") or pkey.contains("|s1|")
		var is_hero_lod := pkey.ends_with("|h")
		var vis_end := (220.0 if is_young else 540.0) if is_tree else 260.0
		var c_origin := Vector3.ZERO
		for xf_v: Variant in xfs:
			c_origin += (xf_v as Transform3D).origin
		c_origin /= float(cnt)
		var pi := 0
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var mat := pt.get("material") as Material
			if mesh == null or mat == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = false
			mm.use_custom_data = false
			mm.mesh = mesh
			mm.instance_count = cnt
			for idx_i: int in cnt:
				var lxf: Transform3D = xfs[idx_i]
				lxf.origin -= c_origin
				mm.set_instance_transform(idx_i, lxf)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_p%d" % [pkey.replace("|", "_"), pi]
			mmi.position = c_origin
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (is_tree and not is_young and is_hero_lod and pi == 0) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = vis_end
			_opal_root.add_child(mmi)
			pi += 1


## Sculpted 1K PBR `ice.clear` peacock-blue opaline meltwater ice-cave arch at Prism Glacier's snout portal (`[-200.0, 4099.22, -296.92]`).
func _build_glacier_ice_portal(sampler: RefCounted, lib_dir: String) -> void:
	if _opal_root == null or sampler == null:
		return
	_opal_root.visible = true
	var px := -200.0
	var pz := -296.92
	var py := float(sampler.call("terrain_h", px - 6.0, pz)) - 0.8
	var B := OvOpalFlora._new_buf()
	var n_rings := 9
	var n_arc := 14
	var depth := 20.0
	var r_mouth_w := 12.6
	var r_mouth_h := 9.2
	var thick := 2.6
	var pts_out := []
	var pts_in := []
	for ri in range(n_rings + 1):
		var fz := float(ri) / float(n_rings)
		var x_ring := px - 5.0 + fz * depth
		var taper := 1.0 - 0.36 * fz * fz
		var ring_o := []
		var ring_i := []
		for ai in range(n_arc + 1):
			var fa := float(ai) / float(n_arc)
			var ang := lerpf(-0.12, PI + 0.12, fa)
			var scallop := 1.0 + 0.11 * sin(ang * 7.0 + fz * 5.0) + 0.06 * cos(ang * 13.0 - fz * 4.0)
			var ca := cos(ang)
			var sa := maxf(-0.18, sin(ang))
			var p_in := Vector3(x_ring + 1.4 * sin(ang * 3.0) * (1.0 - fz), py + sa * r_mouth_h * taper * scallop, pz + ca * r_mouth_w * taper * scallop)
			var out_n := Vector3(-0.22 * (1.0 - fz), maxf(0.15, sa), ca).normalized()
			var p_out := p_in + out_n * (thick * (1.15 - 0.35 * fz) * (0.85 + 0.30 * sin(ang * 5.0 + fz * 3.0)))
			ring_i.append(p_in)
			ring_o.append(p_out)
		pts_in.append(ring_i)
		pts_out.append(ring_o)

	var c_outer := Color(0.76, 0.90, 0.98, 1.0)
	var c_vault := Color(0.24, 0.72, 0.92, 1.0)
	var c_deep := Color(0.12, 0.46, 0.76, 1.0)
	for ri in n_rings:
		var f0 := float(ri) / float(n_rings)
		var f1 := float(ri + 1) / float(n_rings)
		for ai in n_arc:
			var u0 := float(ai) / float(n_arc) * 2.5
			var u1 := float(ai + 1) / float(n_arc) * 2.5
			# Outer glacier hood shell
			var o00: Vector3 = pts_out[ri][ai]; var o10: Vector3 = pts_out[ri][ai + 1]
			var o11: Vector3 = pts_out[ri + 1][ai + 1]; var o01: Vector3 = pts_out[ri + 1][ai]
			var no := (o10 - o00).cross(o01 - o00).normalized()
			if no.y < 0.0 and ai > 2 and ai < n_arc - 2:
				no = -no
			_portal_quad(B, o00, o10, o11, o01, no,
				Vector2(u0, f0 * 2.0), Vector2(u1, f0 * 2.0), Vector2(u1, f1 * 2.0), Vector2(u0, f1 * 2.0),
				c_outer, c_outer, c_outer.lerp(c_vault, 0.25), c_outer.lerp(c_vault, 0.25))
			# Inner scalloped peacock-blue meltwater vault
			var i00: Vector3 = pts_in[ri][ai]; var i10: Vector3 = pts_in[ri][ai + 1]
			var i11: Vector3 = pts_in[ri + 1][ai + 1]; var i01: Vector3 = pts_in[ri + 1][ai]
			var ni := (i01 - i00).cross(i10 - i00).normalized()
			var ci0 := c_vault.lerp(c_deep, f0)
			var ci1 := c_vault.lerp(c_deep, f1)
			_portal_quad(B, i00, i01, i11, i10, ni,
				Vector2(u0, f0 * 2.0), Vector2(u0, f1 * 2.0), Vector2(u1, f1 * 2.0), Vector2(u1, f0 * 2.0),
				ci0, ci1, ci1, ci0)
	# Front faceted calved ice-arch brow connecting outer hood to inner vault
	for ai in n_arc:
		var u0f := float(ai) / float(n_arc) * 2.5
		var u1f := float(ai + 1) / float(n_arc) * 2.5
		var fo0: Vector3 = pts_out[0][ai]; var fo1: Vector3 = pts_out[0][ai + 1]
		var fi1: Vector3 = pts_in[0][ai + 1]; var fi0: Vector3 = pts_in[0][ai]
		var nf := Vector3(-0.92, 0.22, 0.0).normalized()
		_portal_quad(B, fo0, fi0, fi1, fo1, nf,
			Vector2(u0f, 0.0), Vector2(u0f, 0.35), Vector2(u1f, 0.35), Vector2(u1f, 0.0),
			c_outer, c_vault, c_vault, c_outer)

	var arch_mesh := OvOpalFlora._commit_mesh(B, true)
	var ice_mat := StandardMaterial3D.new()
	ice_mat.vertex_color_use_as_albedo = true
	ice_mat.albedo_color = Color(0.88, 0.96, 1.0, 0.94)
	var at := _tex(lib_dir + "ice.clear/albedo.jpg", "albedo")
	var nt := _tex(lib_dir + "ice.clear/normal.jpg", "normal")
	var rt := _tex(lib_dir + "ice.clear/roughness.png", "data")
	if at != null:
		ice_mat.albedo_texture = at
	if nt != null:
		ice_mat.normal_enabled = true
		ice_mat.normal_texture = nt
		ice_mat.normal_scale = 1.25
	if rt != null:
		ice_mat.roughness_texture = rt
	ice_mat.roughness = 0.20
	ice_mat.metallic = 0.04
	ice_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ice_mat.emission_enabled = true
	ice_mat.emission = Color(0.06, 0.26, 0.38)
	ice_mat.emission_energy_multiplier = 0.28
	ice_mat.rim_enabled = true
	ice_mat.rim = 0.55
	ice_mat.rim_tint = 0.35
	var mi := MeshInstance3D.new()
	mi.name = "PrismGlacierMeltwaterPortal"
	mi.mesh = arch_mesh
	mi.material_override = ice_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_opal_root.add_child(mi)


static func _portal_quad(B: Dictionary, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n_out: Vector3,
		uv0: Vector2, uv1: Vector2, uv2: Vector2, uv3: Vector2,
		c0: Color, c1: Color, c2: Color, c3: Color) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var b0 := V.size()
	var nrm := n_out.normalized() if n_out.length_squared() > 1e-6 else Vector3.UP
	V.append(p0); V.append(p1); V.append(p2); V.append(p3)
	N.append(nrm); N.append(nrm); N.append(nrm); N.append(nrm)
	UV0.append(uv0); UV0.append(uv1); UV0.append(uv2); UV0.append(uv3)
	UV2.append(Vector2.ZERO); UV2.append(Vector2.ZERO); UV2.append(Vector2.ZERO); UV2.append(Vector2.ZERO)
	C.append(c0); C.append(c1); C.append(c2); C.append(c3)
	OvOpalFlora._tri(B, b0, b0 + 1, b0 + 2, nrm)
	OvOpalFlora._tri(B, b0, b0 + 2, b0 + 3, nrm)


# ==============================================================================
# 4. GEOMETRY & PBR MATERIAL HELPERS
# ==============================================================================

static func _build_unit_nacre_lotus_cup() -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var whorls := [
		[Vector3(0.0, -0.10, 0.0), 0.64, 0.24, 8, 0.0, Color(1.12, 0.98, 0.84), Color(0.86, 1.04, 1.12)],
		[Vector3(0.0, -0.04, 0.0), 0.45, 0.36, 6, 0.39, Color(1.18, 0.96, 0.78), Color(1.06, 0.92, 1.14)],
	]
	for w_v: Variant in whorls:
		var w: Array = w_v
		var ctr: Vector3 = w[0]
		var rad := float(w[1])
		var lift := float(w[2])
		var ns := int(w[3])
		var ph := float(w[4])
		var c_ctr: Color = w[5]
		var c_rim: Color = w[6]
		var b0 := V.size()
		V.append(ctr)
		N.append(Vector3.UP)
		UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * 0.5)
		C.append(c_ctr)
		for k: int in ns:
			var a := ph + float(k) * TAU / float(ns)
			var ca := cos(a)
			var sa := sin(a)
			var dir := Vector3(ca, 0.0, sa)
			var wave := 0.88 + 0.24 * float(k & 1)
			V.append(ctr + dir * rad + Vector3.UP * (lift * wave))
			N.append((Vector3.UP * 0.80 + dir * 0.36).normalized())
			UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
			C.append(c_rim)
		for k: int in ns:
			IDX.append(b0)
			IDX.append(b0 + 1 + k)
			IDX.append(b0 + 1 + ((k + 1) % ns))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(m)


static func _build_unit_smooth_dome() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 10
	var segs := 18
	var r_base := 0.86
	for r: int in rings:
		var phi0 := lerpf(-0.42 * PI, 0.50 * PI, float(r) / float(rings))
		var phi1 := lerpf(-0.42 * PI, 0.50 * PI, float(r + 1) / float(rings))
		for s: int in segs:
			var a0 := float(s) / float(segs) * TAU
			var a1 := float(s + 1) / float(segs) * TAU
			var pts: Array[Vector3] = []
			var nrms: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for pair_p: Array in [[phi0, a0], [phi0, a1], [phi1, a0], [phi1, a1]]:
				var ph := float(pair_p[0])
				var az := float(pair_p[1])
				var dir := Vector3(cos(ph) * cos(az), sin(ph) * 0.92, cos(ph) * sin(az))
				var lobe := 1.0 + 0.055 * sin(az * 3.0 + ph * 2.2) + 0.035 * cos(az * 5.0 - ph * 3.0)
				pts.append(dir * (r_base * lobe))
				nrms.append(dir.normalized())
				uvs.append(Vector2(az / TAU, (ph + 0.5 * PI) / PI))
			for idx_t: int in [0, 1, 3, 0, 3, 2]:
				st.set_normal(nrms[idx_t])
				st.set_uv(uvs[idx_t])
				st.set_color(Color.WHITE)
				st.add_vertex(pts[idx_t])
	return KratorCook.cook_mesh(st.commit())


static func _build_photonic_broad_clump(_src: ArrayMesh) -> ArrayMesh:
	var B := OvOpalFlora._new_buf()
	var n_cards := 5
	for k: int in n_cards:
		var az := float(k) * TAU / float(n_cards) + 0.37
		var elev := 0.24 if (k % 2 == 0) else 0.44
		var out_d := Vector3(cos(az) * cos(elev), sin(elev), sin(az) * cos(elev)).normalized()
		var stem := -out_d * 0.28 + Vector3(0.0, -0.05 + 0.04 * float(k % 2), 0.0)
		OvOpalFlora._add_cambered_quad_uv4(B, stem, out_d, Vector3.UP, 0.98, 1.06, 0.20,
			OvOpalFlora.PHOTONIC_QUADS[k % 3], Color(0.84, 0.98, 0.96, 1.0), Color(1.06, 0.94, 1.10, 1.0))
	return OvOpalFlora._commit_mesh(B, false)


static func _stretch_unit_ribbon(src: ArrayMesh) -> ArrayMesh:
	if src.get_surface_count() == 0:
		return src
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var UV0: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
	if V.size() != UV0.size() or V.is_empty():
		return src
	var y_min := 1e9
	var y_max := -1e9
	for v: Vector3 in V:
		y_min = minf(y_min, v.y)
		y_max = maxf(y_max, v.y)
	var span := maxf(y_max - y_min, 0.01)
	for i: int in V.size():
		var t_down := clampf((y_max - V[i].y) / span, 0.0, 1.0)
		UV0[i].y = lerpf(0.01, 0.99, t_down)
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_TEX_UV] = UV0
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(src.surface_get_primitive_type(0), new_arr)
	return out


static func _soften_array_mesh(src: ArrayMesh, cos_thr: float) -> ArrayMesh:
	if src.get_surface_count() == 0:
		return src
	var arr := src.surface_get_arrays(0)
	if src.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return src
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
	var nv := V.size()
	if nv < 3:
		return src
	var fnorms := PackedVector3Array()
	fnorms.resize(nv)
	if not IDX.is_empty():
		for t: int in int(IDX.size() / 3):
			var i0 := IDX[t * 3]; var i1 := IDX[t * 3 + 1]; var i2 := IDX[t * 3 + 2]
			var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
			if fn.dot(N[i0] + N[i1] + N[i2]) < 0.0:
				fn = -fn
			fnorms[i0] += fn; fnorms[i1] += fn; fnorms[i2] += fn
	else:
		for t2: int in int(nv / 3):
			var b := t2 * 3
			var fn2 := (V[b + 2] - V[b]).cross(V[b + 1] - V[b])
			if fn2.dot(N[b] + N[b + 1] + N[b + 2]) < 0.0:
				fn2 = -fn2
			fnorms[b] += fn2; fnorms[b + 1] += fn2; fnorms[b + 2] += fn2
	for i: int in nv:
		if fnorms[i].length_squared() > 1e-12:
			N[i] = fnorms[i].normalized()
	var buckets := {}
	for i: int in nv:
		var p := V[i]
		var k := Vector3i(roundi(p.x * 250.0), roundi(p.y * 250.0), roundi(p.z * 250.0))
		if not buckets.has(k):
			buckets[k] = PackedInt32Array()
		(buckets[k] as PackedInt32Array).append(i)
	var N2 := N.duplicate()
	for k_v: Variant in buckets.keys():
		var grp: PackedInt32Array = buckets[k_v]
		if grp.size() < 2:
			continue
		for idx_a: int in grp:
			var na := N[idx_a]
			var acc := Vector3.ZERO
			for idx_b: int in grp:
				if na.dot(N[idx_b]) >= cos_thr:
					acc += N[idx_b]
			if acc.length_squared() > 1e-8:
				N2[idx_a] = acc.normalized()
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_NORMAL] = N2
	new_arr[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return out


static func _smooth_trumpet_funnel_mesh(src: ArrayMesh) -> ArrayMesh:
	return _soften_array_mesh(src, 0.24)


func _bark_slot_for_name(nm: String) -> String:
	if nm.contains("opal_matrix") or nm.contains("agate") or nm.contains("bark1"):
		return "opal_matrix"
	if nm.contains("sinter"):
		return "sinter_opaline"
	if nm.contains("nacre"):
		return "nacre"
	if nm.contains("ammolite"):
		return "ammolite"
	if nm.contains("glacier_ice") or nm.contains("serac"):
		return "glacier_ice"
	if nm.contains("boulder") or nm.contains("rock"):
		return "opal_matrix"
	if nm.contains("bark2") or nm.contains("pine") or nm.contains("redwood"):
		return "prism_peel"
	if nm.contains("bark") or nm.contains("trunk") or nm.contains("limb") or nm.contains("wood") or nm.contains("rod"):
		return "prism_peel"
	return ""


func _bind_bark_pbr(sm: ShaderMaterial, slot: String, _xa_tex: String, lib_dir: String) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var alb_p := ""
	var nrm_p := ""
	var rgh_p := ""
	var n_scale := 1.05
	var r_lift := 0.12
	match slot:
		"opal_matrix":
			alb_p = lib_dir + "rock.opal.matrix/albedo.jpg"
			nrm_p = lib_dir + "rock.opal.matrix/normal.jpg"
			rgh_p = lib_dir + "rock.opal.matrix/roughness.png"
			n_scale = 1.15; r_lift = 0.08
		"sinter_opaline":
			alb_p = lib_dir + "ground.sinter.opaline/albedo.jpg"
			nrm_p = lib_dir + "ground.sinter.opaline/normal.jpg"
			rgh_p = lib_dir + "ground.sinter.opaline/roughness.png"
			n_scale = 1.10; r_lift = 0.08
		"nacre":
			alb_p = lib_dir + "shell.nacre/albedo.jpg"
			nrm_p = lib_dir + "shell.nacre/normal.jpg"
			rgh_p = lib_dir + "shell.nacre/roughness.png"
			n_scale = 0.90; r_lift = 0.06
		"ammolite":
			alb_p = lib_dir + "stone.ammolite.opalshell/albedo.jpg"
			nrm_p = lib_dir + "stone.ammolite.opalshell/normal.jpg"
			rgh_p = lib_dir + "stone.ammolite.opalshell/roughness.png"
			n_scale = 1.05; r_lift = 0.07
		"glacier_ice":
			alb_p = lib_dir + "ice.clear/albedo.jpg"
			nrm_p = lib_dir + "ice.clear/normal.jpg"
			rgh_p = lib_dir + "ice.clear/roughness.png"
			n_scale = 1.10; r_lift = 0.05
		_:
			alb_p = lib_dir + "bark.prismgum/albedo.jpg"
			nrm_p = lib_dir + "bark.prismgum/normal.jpg"
			rgh_p = lib_dir + "bark.prismgum/roughness.png"
			n_scale = 1.05; r_lift = 0.10

	var at := _tex(alb_p, "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", 0.0)
	var nt := _tex(nrm_p, "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(rgh_p, "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
