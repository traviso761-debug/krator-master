extends RefCounted
## Horizon-ring baked town LOD manager (`res://xanadu/xa_town_lods.gd`).
## Loads all 32 pre-baked single-surface exterior settlement LOD `.glb` shells (`res://data/xanadu-lods/manifest.json`)
## under `TownRoot` (under `SceneAnchor`, moving rigidly on floating-origin rebases with 32 draw calls total),
## aligns each shell to its live settlement mount's exact `xf`, and performs a zero-pop dithered crossfade
## (`GeometryInstance3D.transparency`) whenever the full-detail `LOD0` town mounts or unmounts.

const KBuildCache := preload("res://krator/kbuild_cache.gd")
const MANIFEST_PATH := "res://data/xanadu-lods/manifest.json"
const DATA_DIR := "res://data/xanadu-lods"
const FADE_SPEED := 3.2   # ~0.31 s smooth dithered crossfade once LOD0 enters tree (zero empty frames)

var holder: Node3D = null
var root: Node3D = null
var mat: StandardMaterial3D = null
var entries: Array = []   # [{slug, kind, key, name, mi, alpha, target_alpha, tris, mount_ref, sub_dict}]
var stats := {"count": 0, "visible": 0, "fading": 0, "total_tris": 0, "load_ms": 0}


static func _extract_first_mesh(nd: Node) -> Mesh:
	if nd is ImporterMeshInstance3D:
		var im: ImporterMesh = (nd as ImporterMeshInstance3D).mesh
		if im != null:
			return im.get_mesh()
	elif nd is MeshInstance3D:
		return (nd as MeshInstance3D).mesh
	for ch: Node in nd.get_children():
		var m := _extract_first_mesh(ch)
		if m != null:
			return m
	return null


func setup(p_holder: Node3D, lake_towns: RefCounted, erehwon_m: RefCounted, caves_m: RefCounted,
		pher_m: RefCounted, thalaba_m: RefCounted, south_m: RefCounted) -> int:
	if p_holder == null or not FileAccess.file_exists(MANIFEST_PATH):
		return 0
	var t0 := Time.get_ticks_msec()
	var doc_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not (doc_v is Dictionary):
		return 0
	holder = p_holder
	root = Node3D.new()
	root.name = "BakedTownLODs"
	holder.add_child(root)

	mat = StandardMaterial3D.new()
	mat.resource_name = "baked_town_lod_vcol"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = 0.86
	mat.metallic = 0.03
	mat.cull_mode = BaseMaterial3D.CULL_BACK

	var lake_by_key := {}
	_lake_towns_ref = lake_towns
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			var T: Dictionary = T_v
			lake_by_key[str(T["key"])] = T
	var south_by_key := {}
	if south_m != null:
		for S_v: Variant in (south_m.get("sites") as Array):
			var S: Dictionary = S_v
			south_by_key[str(S["key"])] = S

	entries.clear()
	var total_tris := 0
	var lod_ck := ""
	var cached_meshes: Dictionary = {}
	var cache_hit := false
	if KBuildCache.enabled():
		lod_ck = KBuildCache.key(["xa_town_lods_v1", KBuildCache.dir_stat(DATA_DIR), KBuildCache.file_hash("res://xanadu/xa_town_lods.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_town_lods", lod_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			cached_meshes = cr.get_meta("d")
			cache_hit = not cached_meshes.is_empty()
	var built_meshes: Dictionary = {}
	for item_v: Variant in ((doc_v as Dictionary).get("settlements", []) as Array):
		var item: Dictionary = item_v
		var slug := str(item.get("slug", ""))
		var kind := str(item.get("kind", ""))
		var key := str(item.get("key", ""))
		var glb_rel := DATA_DIR + "/" + str(item.get("glb", ""))
		var glb_abs := ProjectSettings.globalize_path(glb_rel)
		if not cache_hit and not FileAccess.file_exists(glb_rel) and not FileAccess.file_exists(glb_abs):
			continue

		var xf := Transform3D.IDENTITY
		var mount_ref: RefCounted = null
		var sub_dict: Dictionary = {}
		var resolved := false
		match kind:
			"lake":
				if lake_by_key.has(key):
					sub_dict = lake_by_key[key]
					xf = sub_dict["xf"]
					resolved = true
			"erehwon":
				if erehwon_m != null:
					mount_ref = erehwon_m
					xf = erehwon_m.get("xf")
					resolved = true
			"caves_of_ice":
				if caves_m != null:
					mount_ref = caves_m
					xf = caves_m.get("xf")
					resolved = true
			"pher":
				if pher_m != null:
					mount_ref = pher_m
					xf = pher_m.get("xf")
					resolved = true
			"thalaba":
				if thalaba_m != null:
					mount_ref = thalaba_m
					xf = thalaba_m.get("xf")
					resolved = true
			"south":
				if south_by_key.has(key):
					sub_dict = south_by_key[key]
					xf = sub_dict["xf"]
					resolved = true
		if not resolved:
			continue

		var mesh: Mesh = cached_meshes.get(slug) as Mesh if cache_hit else null
		if mesh == null:
			var gdoc := GLTFDocument.new()
			var gstate := GLTFState.new()
			var err := gdoc.append_from_file(glb_abs, gstate)
			if err != OK:
				continue
			var gen := gdoc.generate_scene(gstate)
			mesh = _extract_first_mesh(gen) if gen != null else null
			if gen != null:
				gen.free()
			if mesh == null:
				continue
		built_meshes[slug] = mesh

		var mi := MeshInstance3D.new()
		mi.name = "LOD_" + slug
		mi.mesh = mesh
		mi.material_override = mat
		mi.transform = xf
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.visibility_range_end = 56000.0
		mi.visibility_range_end_margin = 2000.0
		root.add_child(mi)

		var nt := int(item.get("tris", 0))
		total_tris += nt
		entries.append({
			"slug": slug,
			"kind": kind,
			"key": key,
			"name": str(item.get("name", slug)),
			"mi": mi,
			"alpha": 1.0,
			"tris": nt,
			"mount_ref": mount_ref,
			"sub_dict": sub_dict,
			"drop_r": float(item.get("drop_r", 7000.0)),
		})

	if not cache_hit and lod_ck != "" and not built_meshes.is_empty():
		var sr := Resource.new()
		sr.set_meta("d", built_meshes)
		KBuildCache.save_entry("xa_town_lods", lod_ck, sr)
	stats["count"] = entries.size()
	stats["visible"] = entries.size()
	stats["total_tris"] = total_tris
	stats["load_ms"] = Time.get_ticks_msec() - t0
	return entries.size()


## the settlement's live drop radius (its town's or its mount's: the open world narrows them, xanadu_open.gd
## _narrow_detail_radii), else the manifest's, so the shell is up before LOD0 is dropped at whatever radius it is dropped
func _drop_r_of(E: Dictionary) -> float:
	var sub: Dictionary = E["sub_dict"]
	if sub.has("drop_r"):
		return float(sub["drop_r"])
	var m: RefCounted = E["mount_ref"]
	if m != null:
		var d: Variant = m.get("drop_r")
		if d != null:
			return float(d)
	return float(E.get("drop_r", 7000.0))


func _is_lod0_mounted(E: Dictionary) -> bool:
	var sub: Dictionary = E["sub_dict"]
	if not sub.is_empty():
		var nd: Variant = sub.get("node")
		if nd != null and is_instance_valid(nd as Object):
			return true
		if bool(sub.get("staging", false)) and lake_stage_ex_ready(sub):
			return true
		return false
	var m: RefCounted = E["mount_ref"]
	if m != null:
		var nd2: Variant = m.get("node")
		if nd2 != null and is_instance_valid(nd2 as Object):
			return true
		var stg_v: Variant = m.get("_stage")
		if stg_v is Dictionary and not (stg_v as Dictionary).is_empty():
			var stg: Dictionary = stg_v
			var ex_end := maxi(1, int(stg.get("ex_end", (stg.get("q", []) as Array).size())))
			if int(stg.get("i", 0)) >= ex_end:
				return true
	return false


var _lake_towns_ref: RefCounted = null


func lake_stage_ex_ready(sub: Dictionary) -> bool:
	if _lake_towns_ref == null:
		return false
	var stg_v: Variant = _lake_towns_ref.get("_stage")
	if not (stg_v is Dictionary) or (stg_v as Dictionary).is_empty():
		return false
	var stg: Dictionary = stg_v
	if stg.get("T") != sub:
		return false
	var ex_end := maxi(1, int(stg.get("ex_end", (stg.get("q", []) as Array).size())))
	return int(stg.get("i", 0)) >= ex_end


func update(cam_global: Vector3, dt: float, instant: bool = false) -> void:
	var n_vis := 0
	var n_fade := 0
	var step := 1.0 if instant else clampf(dt * FADE_SPEED, 0.01, 1.0)
	for E_v: Variant in entries:
		var E: Dictionary = E_v
		var mi := E["mi"] as MeshInstance3D
		if mi == null or not is_instance_valid(mi):
			continue
		var mounted := _is_lod0_mounted(E)
		# Pre-warm LOD shell just before drop_r so unmounting LOD0 never leaves an empty frame either
		var pre_drop := false
		if mounted and cam_global != Vector3.INF:
			var dist := mi.global_position.distance_to(cam_global)
			var drop_r := _drop_r_of(E)
			if dist > drop_r - 220.0:
				pre_drop = true
		var target := 0.0 if (mounted and not pre_drop) else 1.0
		var cur := float(E["alpha"])
		if absf(target - cur) > 1e-4:
			cur = target if absf(target - cur) <= step else (cur + (step if target > cur else -step))
			E["alpha"] = cur
		if cur <= 0.005:
			mi.visible = false
			mi.transparency = 1.0
		else:
			mi.visible = true
			mi.transparency = clampf(1.0 - cur, 0.0, 1.0)
			n_vis += 1
			if cur < 0.995:
				n_fade += 1
	stats["visible"] = n_vis
	stats["fading"] = n_fade
