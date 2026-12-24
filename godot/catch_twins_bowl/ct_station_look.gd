extends Node3D
## CATCH BIOME GODOT PUNCH-UP & MICROSTATION SETPIECE PASS (`godot/catch_twins_bowl/ct_station_look.gd`).
## Implements dedicated walkable microstations for all 5 canonical Four-Tongue Catch Oases
## (`kolli`, `arfwai`, `stair` [+ Theodiga Bore Portal & Divers' Winch Camp], `bitta`, `lasso`)
## and all 4 canonical Catch basin/flank stops (`salt-al-ban`, `sand-sea`, `white-dragon`, `gills-candles`).
##
## Enforces:
##   - 100% 1K PBR materials from `core/materials/library/` while preserving `srgb_vcol` vertex colors on `host_solid_*`.
##   - 5 growth stages (`seedling`..`veteran`) of Catch gallery poplars, dead snags, tamarisk nebkhas, saxaul & halophytes.
##   - Live moving & halted Four-Tongue caravans, cultural trade cargo, and native desert/soda-pan fauna.
##   - STRICTLY ZERO visible Stalker mechs (`st_harpooner`, `st_blade`, `mech.st_*`) and ZERO night-haze glow (`emission_energy = 0.0`).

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
var _ct_root: Node3D = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_station := ""
var last_stats := {}


func _ready() -> void:
	_ct_root = Node3D.new()
	_ct_root.name = "CatchOasesAndCaravansPass"
	add_child(_ct_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	_active_station = ""
	if _living != null:
		_living.call("clear_all")
	if _ct_root != null:
		for ch: Node in _ct_root.get_children():
			_ct_root.remove_child(ch)
			ch.free()
		_ct_root.visible = false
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
	if _ct_root == null or not _ct_root.visible:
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
			_sync_catch_env((sky_v as Object).get("env") as Environment, sky_v as Object, _active_station, night_k)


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
		_pbr_mats["poplar_bark"] = CtbLiving._make_pbr(lib_dir + "bark.poplar.euphrates", Callable(self, "_tex"), Color(0.82, 0.77, 0.69), 0.88, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["tam_bark"] = CtbLiving._make_pbr(lib_dir + "bark.saxaul", Callable(self, "_tex"), Color(0.68, 0.56, 0.47), 0.90, 0.0, Vector3(1.0, 2.2, 1.0), false)
		_pbr_mats["yardang_marl"] = CtbLiving._make_pbr(lib_dir + "rock.yardang.silt", Callable(self, "_tex"), Color(0.94, 0.90, 0.82), 0.82, 0.0, Vector3(0.16, 0.16, 0.16), true)
		_pbr_mats["brucite_pipe"] = CtbLiving._make_pbr(lib_dir + "stone.geyserite", Callable(self, "_tex"), Color(0.96, 0.95, 0.92), 0.76, 0.0, Vector3(0.26, 0.26, 0.26), true)
		_pbr_mats["hill_concrete"] = CtbLiving._make_pbr(lib_dir + "concrete.ancient", Callable(self, "_tex"), Color(0.84, 0.79, 0.71), 0.86, 0.0, Vector3(0.20, 0.20, 0.20), true)
		_pbr_mats["bore_void"] = CtbLiving._make_pbr(lib_dir + "stone.obsidian", Callable(self, "_tex"), Color(0.08, 0.08, 0.09), 0.72, 0.04, Vector3(0.30, 0.30, 0.30), true)
		_pbr_mats["salt_crust"] = CtbLiving._make_pbr(lib_dir + "ground.soda.crust", Callable(self, "_tex"), Color(0.95, 0.93, 0.90), 0.70, 0.0, Vector3(0.25, 0.25, 0.25), true)
		_pbr_mats["stone_curb"] = CtbLiving._make_pbr(lib_dir + "stone.travertine", Callable(self, "_tex"), Color(0.84, 0.78, 0.68), 0.84, 0.0, Vector3(0.35, 0.35, 0.35), true)

		var clear_w := StandardMaterial3D.new()
		clear_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		clear_w.albedo_color = Color(0.12, 0.42, 0.46, 0.82)
		clear_w.roughness = 0.07
		clear_w.metallic = 0.08
		clear_w.normal_enabled = true
		if FileAccess.file_exists(lib_dir + "ground.sinter/normal.jpg"):
			clear_w.normal_texture = _tex(lib_dir + "ground.sinter/normal.jpg", "normal")
			clear_w.normal_scale = 0.18
		elif FileAccess.file_exists(lib_dir + "ground.sinter/normal.png"):
			clear_w.normal_texture = _tex(lib_dir + "ground.sinter/normal.png", "normal")
			clear_w.normal_scale = 0.18
		clear_w.uv1_triplanar = true
		clear_w.uv1_world_triplanar = true
		clear_w.uv1_scale = Vector3(0.25, 0.25, 0.25)
		_pbr_mats["spring_water"] = clear_w

		var soda_w := StandardMaterial3D.new()
		soda_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		soda_w.albedo_color = Color(0.68, 0.34, 0.40, 0.86)
		soda_w.roughness = 0.09
		soda_w.metallic = 0.06
		_pbr_mats["soda_brine"] = soda_w

	if _living == null:
		_living = CtbLiving.new()
	_living.call("ensure_materials", lib_dir, Callable(self, "_tex"))


func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_ct_root.visible = true
	_active_sampler = sampler
	_active_cam = cam
	_active_station = station_id

	var stats := {
		"station": station_id,
		"stalkers_pruned": 0,
		"visible_stalkers": 0,
		"buckets_dressed": 0,
		"compounds_placed": 0,
		"hero_stations_placed": 0,
		"cargo_clusters": 0,
		"caravan_rigs": 0,
		"trees_placed": 0,
		"understory_placed": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_strip_floating_lod_pancakes(world_root, sampler)
	_prune_stalkers_and_dress_world(station_id, world_root, stats)
	_stage_microstation(station_id, sampler, stats)
	_populate_catch_flora(station_id, sampler, stats)

	stats["fauna_species"] = (_living.get("species_anchors") as Dictionary).size()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.6
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_catch_env((sky_v as Object).get("env") as Environment, sky_v as Object, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS FOR ALL 9 CATCH MICROSTATIONS
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := cx - 44.0
	var ez := cz + 44.0
	var tx := cx
	var tz := cz
	var eh := 8.5
	var th := 3.5

	match station_id:
		"kolli":
			ex = 286.0; ez = 2044.0; eh = 16.5
			tx = 324.0; tz = 2014.0; th = 3.5
		"arfwai":
			ex = -688.0; ez = -1352.0; eh = 8.4
			tx = -636.0; tz = -1402.0; th = 3.8
		"stair":
			ex = 14.0; ez = 58.0; eh = 11.2
			tx = 122.0; tz = -18.0; th = 6.5
		"bitta":
			ex = 24.0; ez = 762.0; eh = 8.6
			tx = 62.0; tz = 726.0; th = 3.0
		"lasso":
			ex = -414.0; ez = -1904.0; eh = 9.8
			tx = -356.0; tz = -1952.0; th = 3.8
		"salt-al-ban":
			ex = 646.0; ez = 594.0; eh = 9.5
			tx = 716.0; tz = 542.0; th = 2.4
		"sand-sea":
			ex = -336.0; ez = 568.0; eh = 9.2
			tx = -268.0; tz = 508.0; th = 3.8
		"white-dragon":
			ex = -1224.0; ez = -1216.0; eh = 9.4
			tx = -1168.0; tz = -1268.0; th = 4.2
		"gills-candles":
			ex = -56.0; ez = -48.0; eh = 8.6
			tx = 8.0; tz = -116.0; th = 4.5

	ex = clampf(ex, bx.x + 20.0, bx.z - 20.0)
	ez = clampf(ez, bx.y + 20.0, bx.w - 20.0)
	tx = clampf(tx, bx.x + 16.0, bx.z - 16.0)
	tz = clampf(tz, bx.y + 16.0, bx.w - 16.0)
	var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
	var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
	return {"eye": Vector3(ex, eg + eh, ez), "target": Vector3(tx, tg + th, tz)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var out: Array = []
	match station_id:
		"stair":
			var ey := float(sampler.call("terrain_h", 294.0, -714.0))
			var ty := float(sampler.call("terrain_h", 328.0, -750.0))
			out.append({
				"label": "Theodiga Bore Portal & Divers' Winch Camp",
				"eye": Vector3(294.0, ey + 6.1, -714.0),
				"target": Vector3(328.0, ty + 3.6, -750.0),
			})
			var hy := float(sampler.call("terrain_h", 196.0, 24.0))
			var hty := float(sampler.call("terrain_h", 318.0, -16.0))
			out.append({
				"label": "Dead 111-Terrace Hill Arcology Slope",
				"eye": Vector3(196.0, hy + 12.0, 24.0),
				"target": Vector3(318.0, hty + 14.0, -16.0),
			})
		"white-dragon":
			var wy := float(sampler.call("terrain_h", -1154.0, -1164.0))
			var wty := float(sampler.call("terrain_h", -1112.0, -1196.0))
			out.append({
				"label": "Harpoon-Ambush Wagon Wreck Aftermath",
				"eye": Vector3(-1154.0, wy + 5.8, -1164.0),
				"target": Vector3(-1112.0, wty + 1.8, -1196.0),
			})
		"kolli":
			var ky := float(sampler.call("terrain_h", 296.0, 2046.0))
			var kty := float(sampler.call("terrain_h", 310.0, 2020.0))
			out.append({
				"label": "Shared Boundary Well & Ration Board",
				"eye": Vector3(296.0, ky + 4.2, 2046.0),
				"target": Vector3(310.0, kty + 2.2, 2020.0),
			})
	return out


# ==============================================================================
# 2. STALKER PRUNING & EXPORTED BUCKET / WATER PBR DRESSING
# ==============================================================================

static func _node_tag(n: Node) -> String:
	var s := String(n.name).to_lower()
	if n.has_meta("krator"):
		var km: Variant = n.get_meta("krator")
		if km is Dictionary:
			var d := km as Dictionary
			s += " " + String(d.get("id", "")).to_lower() + " " + String(d.get("name", "")).to_lower() + " " + String(d.get("kit", "")).to_lower()
	return s


static func _filter_mm_circle(mmi: MultiMeshInstance3D, cx: float, cz: float, rad: float) -> void:
	if mmi == null or mmi.multimesh == null or mmi.multimesh.instance_count <= 0:
		return
	var mm := mmi.multimesh
	var kept: Array[Transform3D] = []
	var r2 := rad * rad
	for i: int in range(mm.instance_count):
		var xf := mm.get_instance_transform(i)
		var dx := xf.origin.x - cx
		var dz := xf.origin.z - cz
		if dx * dx + dz * dz >= r2:
			kept.append(xf)
	if kept.size() == mm.instance_count:
		return
	var nmm := MultiMesh.new()
	nmm.transform_format = MultiMesh.TRANSFORM_3D
	nmm.mesh = mm.mesh
	nmm.instance_count = kept.size()
	for j: int in range(kept.size()):
		nmm.set_instance_transform(j, kept[j])
	mmi.multimesh = nmm


static func _taper_flat_topped_reed_mm(mmi: MultiMeshInstance3D) -> void:
	## Eliminates flat rectangular cut-off tops on exported Three.js reed/cane card tufts (`catch/lasso`):
	## pinches upper blade vertices (`y > 0.55 * max_y`) smoothly toward each blade's centerline + pointed arching tip!
	if mmi == null or mmi.multimesh == null or not (mmi.multimesh.mesh is ArrayMesh):
		return
	var am := mmi.multimesh.mesh as ArrayMesh
	if am.get_surface_count() == 0 or am.has_meta("reed_tip_tapered"):
		return
	var new_am := ArrayMesh.new()
	for si: int in am.get_surface_count():
		if am.surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr := am.surface_get_arrays(si)
		if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
		if V.size() < 3:
			continue
		var min_y := 1e9
		var max_y := -1e9
		for v: Vector3 in V:
			min_y = minf(min_y, v.y)
			max_y = maxf(max_y, v.y)
		var span_y := max_y - min_y
		if span_y < 0.25:
			continue
		# Group connected quad/triangle strips or taper each triangle's top edge vertices toward its horizontal centroid
		var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var n_tri := int(IDX.size() / 3) if not IDX.is_empty() else int(V.size() / 3)
		var tri_cx := PackedFloat32Array(); tri_cx.resize(V.size())
		var tri_cz := PackedFloat32Array(); tri_cz.resize(V.size())
		var tri_cnt := PackedFloat32Array(); tri_cnt.resize(V.size())
		for ti: int in n_tri:
			var i0 := IDX[ti * 3] if not IDX.is_empty() else (ti * 3)
			var i1 := IDX[ti * 3 + 1] if not IDX.is_empty() else (ti * 3 + 1)
			var i2 := IDX[ti * 3 + 2] if not IDX.is_empty() else (ti * 3 + 2)
			var c_xz := (Vector2(V[i0].x, V[i0].z) + Vector2(V[i1].x, V[i1].z) + Vector2(V[i2].x, V[i2].z)) / 3.0
			for vi_t: int in [i0, i1, i2]:
				tri_cx[vi_t] += c_xz.x
				tri_cz[vi_t] += c_xz.y
				tri_cnt[vi_t] += 1.0
		for vi: int in V.size():
			var p := V[vi]
			var u := clampf((p.y - min_y) / span_y, 0.0, 1.0)
			if u > 0.52 and tri_cnt[vi] > 0.5:
				var k := smoothstep(0.52, 0.99, u)
				var cx_l := tri_cx[vi] / tri_cnt[vi]
				var cz_l := tri_cz[vi] / tri_cnt[vi]
				p.x = lerpf(p.x, cx_l, k * 0.92) + sin(float(vi) * 1.7) * 0.06 * k
				p.z = lerpf(p.z, cz_l, k * 0.92) + cos(float(vi) * 2.1) * 0.06 * k
				p.y += sin(float(vi) * 2.9) * (0.14 * span_y * k)
				V[vi] = p
		arr[Mesh.ARRAY_VERTEX] = V
		var smat := am.surface_get_material(si)
		new_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		if smat != null:
			new_am.surface_set_material(new_am.get_surface_count() - 1, smat)
	if new_am.get_surface_count() > 0:
		new_am.set_meta("reed_tip_tapered", true)
		mmi.multimesh.mesh = new_am


static func _strip_floating_lod_pancakes(world_root: Node3D, sampler: RefCounted) -> void:
	## Eliminates unsupported mid/far-range horizontal LOD caprock slices (e.g. `catch/white-dragon` `host_solid_1`
	## strata discs floating in mid-air where `catch-lake.html` omitted distant vertical yardang riser walls!).
	if world_root == null or sampler == null:
		return
	var solids: Array[MeshInstance3D] = []
	for n: Node in world_root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).get_surface_count() > 0:
			if _node_tag(mi).contains("host_solid"):
				solids.append(mi)
	if solids.is_empty():
		return

	# Pass 1: record highest vertical/sloped wall elevation per 4.0 m XZ cell across all `host_solid_*` meshes
	var wall_top: Dictionary = {}
	var cell_sz := 4.0
	for mi_w: MeshInstance3D in solids:
		var arr_w := (mi_w.mesh as ArrayMesh).surface_get_arrays(0)
		if not (arr_w[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr_w[Mesh.ARRAY_NORMAL] is PackedVector3Array):
			continue
		var Vw: PackedVector3Array = arr_w[Mesh.ARRAY_VERTEX]
		var Nw: PackedVector3Array = arr_w[Mesh.ARRAY_NORMAL]
		var xf_w := mi_w.global_transform
		var cnt_w := mini(Vw.size(), Nw.size())
		for vi: int in cnt_w:
			var wn := (xf_w.basis * Nw[vi]).normalized()
			if absf(wn.y) < 0.82:
				var wp := xf_w * Vw[vi]
				var ck := Vector2i(int(floor(wp.x / cell_sz)), int(floor(wp.z / cell_sz)))
				var prev_y := float(wall_top.get(ck, -1e9))
				if wp.y > prev_y:
					wall_top[ck] = wp.y

	# Pass 2: filter out any horizontal cap triangle (`|ny| >= 0.85`) hovering >1.6 m above both terrain and nearby walls
	for mi_c: MeshInstance3D in solids:
		var am_c := mi_c.mesh as ArrayMesh
		if am_c.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr_c := am_c.surface_get_arrays(0)
		if not (arr_c[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var Vc: PackedVector3Array = arr_c[Mesh.ARRAY_VERTEX]
		var IDXc: PackedInt32Array = arr_c[Mesh.ARRAY_INDEX] if arr_c[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var n_tri := int(IDXc.size() / 3) if not IDXc.is_empty() else int(Vc.size() / 3)
		if n_tri <= 0:
			continue
		var xf_c := mi_c.global_transform
		var kept := PackedInt32Array()
		var stripped := false
		for ti: int in n_tri:
			var i0 := IDXc[ti * 3] if not IDXc.is_empty() else (ti * 3)
			var i1 := IDXc[ti * 3 + 1] if not IDXc.is_empty() else (ti * 3 + 1)
			var i2 := IDXc[ti * 3 + 2] if not IDXc.is_empty() else (ti * 3 + 2)
			var p0 := xf_c * Vc[i0]
			var p1 := xf_c * Vc[i1]
			var p2 := xf_c * Vc[i2]
			var fn := (p1 - p0).cross(p2 - p0)
			var fn_len := fn.length()
			if fn_len > 1e-6 and absf(fn.y / fn_len) >= 0.84:
				var ctr := (p0 + p1 + p2) / 3.0
				var gh := float(sampler.call("terrain_h", ctr.x, ctr.z))
				var support_y := gh
				var ckx := int(floor(ctr.x / cell_sz))
				var ckz := int(floor(ctr.z / cell_sz))
				for dx: int in range(-2, 3):
					for dz: int in range(-2, 3):
						var wy := float(wall_top.get(Vector2i(ckx + dx, ckz + dz), -1e9))
						if wy > support_y:
							support_y = wy
				if ctr.y > support_y + 1.6:
					stripped = true
					continue
			kept.append(i0); kept.append(i1); kept.append(i2)
		if stripped:
			if kept.is_empty():
				mi_c.visible = false
			else:
				arr_c[Mesh.ARRAY_INDEX] = kept
				var smat := am_c.surface_get_material(0)
				var new_am := ArrayMesh.new()
				new_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr_c)
				if smat != null:
					new_am.surface_set_material(0, smat)
				mi_c.mesh = new_am


func _prune_stalkers_and_dress_world(station_id: String, world_root: Node3D, stats: Dictionary) -> void:
	for n: Node in world_root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		var low := _node_tag(n3)
		# Canonical lore rule: Catch is desert/caravan country — strictly ZERO visible Stalker mechs!
		if low.contains("stalker") or low.contains("st_harpoon") or low.contains("st_blade") or low.contains("harpooner"):
			n3.visible = false
			stats["stalkers_pruned"] = int(stats["stalkers_pruned"]) + 1
			continue
		if n3 is MultiMeshInstance3D:
			var mmi_c := n3 as MultiMeshInstance3D
			if station_id == "kolli":
				_filter_mm_circle(mmi_c, 306.0, 2024.0, 24.0)
			elif station_id == "bitta":
				_filter_mm_circle(mmi_c, 36.0, 748.0, 20.0)
			# Taper flat-topped exported Three.js reed/sedge/cane/grass card tips (`catch/lasso`, `arfwai`, `bitta`) to natural pointed blades!
			if low.contains("reed") or low.contains("sedge") or low.contains("cane") or low.contains("rush") or low.contains("grass") or low.contains("phrag"):
				_taper_flat_topped_reed_mm(mmi_c)
			continue
		if not (n3 is MeshInstance3D):
			continue
		var mi := n3 as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		if low.contains("bark0") or low.contains("bark3"):
			mi.material_override = _pbr_mats["poplar_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("bark1"):
			mi.material_override = _pbr_mats["tam_bark"]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
		elif low.contains("host_solid"):
			var has_vcol := (int(mi.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_COLOR) != 0
			var base_m := mi.get_active_material(0)
			var orig_col := Color.WHITE
			if base_m is StandardMaterial3D:
				orig_col = (base_m as StandardMaterial3D).albedo_color
			elif base_m is ShaderMaterial:
				var cp: Variant = (base_m as ShaderMaterial).get_shader_parameter("colour")
				if cp is Color:
					orig_col = cp as Color
				elif cp is Vector3:
					var cv := cp as Vector3
					orig_col = Color(cv.x, cv.y, cv.z)
			if not has_vcol and orig_col.r < 0.10 and orig_col.g < 0.10 and orig_col.b < 0.10:
				mi.material_override = _pbr_mats["bore_void"]
			elif not has_vcol:
				var ref_plain := "hill_concrete"
				if station_id == "white-dragon":
					ref_plain = "yardang_marl"
				elif station_id == "gills-candles":
					ref_plain = "brucite_pipe"
				var plain_m := (_pbr_mats[ref_plain] as StandardMaterial3D).duplicate() as StandardMaterial3D
				plain_m.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.material_override = plain_m
			else:
				var ref_key := "hill_concrete"
				if station_id == "white-dragon":
					ref_key = "yardang_marl"
				elif station_id == "gills-candles":
					ref_key = "brucite_pipe"
				var ref_m := _pbr_mats[ref_key] as StandardMaterial3D
				var up := StandardMaterial3D.new()
				up.vertex_color_use_as_albedo = true
				up.vertex_color_is_srgb = true
				up.albedo_color = Color(maxf(orig_col.r, 0.45), maxf(orig_col.g, 0.43), maxf(orig_col.b, 0.40))
				up.albedo_texture = ref_m.albedo_texture
				up.roughness = ref_m.roughness
				up.normal_enabled = ref_m.normal_enabled
				up.normal_texture = ref_m.normal_texture
				up.normal_scale = 0.78
				up.roughness_texture = ref_m.roughness_texture
				up.uv1_triplanar = true
				up.uv1_world_triplanar = true
				up.uv1_scale = ref_m.uv1_scale
				up.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.material_override = up
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


func _build_stone_water_basin(wx: float, wz: float, len_x: float, len_z: float, yaw_rad: float, sampler: RefCounted, soda: bool = false) -> void:
	var gy := CtbLiving._min_corner_y(sampler, wx, wz, maxf(len_x, len_z) * 0.42)
	var grp := Node3D.new()
	grp.name = "OasisWaterBasin"
	grp.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, gy, wz))
	var curb_m: Material = _pbr_mats["salt_crust" if soda else "stone_curb"]
	# Curbed stone or salt-tufa rim + water sheet
	CtbLiving._add_box(grp, Vector3(len_x + 1.4, 0.65, 0.75), Vector3(0.0, 0.16, -len_z * 0.5 - 0.3), curb_m)
	CtbLiving._add_box(grp, Vector3(len_x + 1.4, 0.65, 0.75), Vector3(0.0, 0.16, len_z * 0.5 + 0.3), curb_m)
	CtbLiving._add_box(grp, Vector3(0.75, 0.65, len_z), Vector3(-len_x * 0.5 - 0.3, 0.16, 0.0), curb_m)
	CtbLiving._add_box(grp, Vector3(0.75, 0.65, len_z), Vector3(len_x * 0.5 + 0.3, 0.16, 0.0), curb_m)
	CtbLiving._add_box(grp, Vector3(len_x, 0.16, len_z), Vector3(0.0, 0.34, 0.0), _pbr_mats["soda_brine" if soda else "spring_water"])
	_ct_root.add_child(grp)


# ==============================================================================
# 3. BESPOKE SETPIECE, COMPOUND, CARAVAN & FAUNA STAGING PER MICROSTATION
# ==============================================================================

func _place_sp(root_name: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, warm_lamp: bool = false) -> void:
	if _living.call("place_setpiece", _ct_root, sampler, root_name, wx, wz, yaw, NAN, 1.0, warm_lamp) != null:
		stats["compounds_placed"] = int(stats["compounds_placed"]) + 1


func _place_hs(station_key: String, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary) -> void:
	if _living.call("place_hero_station", _ct_root, sampler, station_key, wx, wz, yaw) != null:
		stats["hero_stations_placed"] = int(stats["hero_stations_placed"]) + 1


func _place_cg(keys: Array, wx: float, wz: float, yaw: float, sampler: RefCounted, stats: Dictionary, on_pallet: bool = true) -> void:
	if _living.call("place_cargo_cluster", _ct_root, sampler, keys, wx, wz, yaw, NAN, on_pallet) != null:
		stats["cargo_clusters"] = int(stats["cargo_clusters"]) + 1


func _stage_microstation(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	match station_id:
		"kolli":
			# Kolli: Two rival Iziz fortified compounds deliberately apart sharing one deep boundary well at (310, 2020)!
			_living.call("build_vernacular_structure", _ct_root, sampler, "iziz_qasr_tower", 258.0, 1996.0, 0.42, 1.05)
			_place_sp("Catch_WindBaffleManzilCourt", 274.0, 2012.0, 0.42, sampler, stats)
			_living.call("build_vernacular_structure", _ct_root, sampler, "iziz_qasr_tower", 366.0, 2042.0, -2.45, 1.08)
			_place_sp("Xanadu_ExpatFactorCompoundGate", 346.0, 2030.0, -2.40, sampler, stats, true)
			# Neutral shared boundary wellhead in between
			_place_sp("Catch_KolliSharedWellBoundary", 310.0, 2020.0, 0.25, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", 322.0, 2006.0, -0.55, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", 302.0, 2028.0, 0.35, sampler, stats)
			_place_sp("Catch_KarezAirShaftLine", 336.0, 1984.0, 0.65, sampler, stats)
			_place_cg(["date_fardel", "alkali_keg", "salt_bale", "frankincense"], 294.0, 2018.0, 0.2, sampler, stats)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 2
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["dasri_nomad_dromedary", "yuni_high_wagon", "donkey"],
				[Vector2(226.0, 2088.0), Vector2(284.0, 2042.0), Vector2(338.0, 2006.0), Vector2(392.0, 1968.0)],
				1.22, 13.0, PackedFloat32Array(), "dasri_drover"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _ct_root, sampler,
				["dromedary", "mule", "donkey"], 312.0, 2038.0, 8.5, 0.4, NAN, "yuni_merchant"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "wild_desert_coyote", 236.0, 2034.0, 0.8, 9.0)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_frilled_lizard", 286.0, 2044.0, -0.5, 3.5)
			stats["fauna_total"] = 2

		"arfwai":
			# Arfwai: Deep stone-curbed reg well (`(-640, -1400)`), Sablah shade court, Train of Jabal salt train & 3 veteran poplars
			_place_sp("Catch_ArfwaiRegWellAndSablah", -640.0, -1400.0, 0.35, sampler, stats, true)
			_build_stone_water_basin(-626.0, -1392.0, 8.5, 3.2, 0.35, sampler, false)
			_place_sp("Catch_WindBaffleManzilCourt", -612.0, -1380.0, -0.80, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", -660.0, -1412.0, 0.55, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", -650.0, -1388.0, 0.18, sampler, stats)
			_place_hs("dasri_copper_mezcal_alembic_rig", -622.0, -1412.0, -0.45, sampler, stats)
			_place_cg(["salt_block", "salt_bale", "mezcal_rack", "alkali_keg"], -628.0, -1404.0, 0.3, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["dasri_salt_train", "dasri_salt_train", "dasri_nomad_dromedary", "donkey"],
				[Vector2(-718.0, -1336.0), Vector2(-668.0, -1374.0), Vector2(-618.0, -1422.0), Vector2(-564.0, -1466.0)],
				1.28, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _ct_root, sampler,
				["dasri_salt_train", "dromedary", "donkey"], -652.0, -1382.0, 8.2, 0.8, NAN, "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_frilled_lizard", -666.0, -1368.0, 0.4, 4.0)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "silt_skipper", -618.0, -1362.0, -0.9, 5.5)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "wild_desert_coyote", -696.0, -1434.0, 1.1, 10.0)
			stats["fauna_total"] = 3

		"stair":
			# Stair Zone A: Spring campground, Brotherhood of the Two Horns Guildhouse, Four-Tongue factor gates & 111-terrace Hill ruins
			_place_sp("Catch_StairTwoHornsGuildhouse", 88.0, -24.0, -0.65, sampler, stats, true)
			_place_sp("Xanadu_ExpatFactorCompoundGate", 134.0, 16.0, -1.15, sampler, stats, true)
			_place_sp("Catch_DomedSabilAndBirka", 58.0, 18.0, 0.35, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", 74.0, -4.0, -0.35, sampler, stats)
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", 104.0, -44.0, -0.75, sampler, stats)
			_place_sp("Catch_WindBaffleManzilCourt", 116.0, 46.0, -1.45, sampler, stats)
			_living.call("build_vernacular_structure", _ct_root, sampler, "dasri_black_bayt_tent", 36.0, 48.0, 0.45, 1.0)
			_living.call("build_vernacular_structure", _ct_root, sampler, "dasri_black_bayt_tent", 156.0, 62.0, -0.85, 1.05)
			_place_cg(["tea_chest", "prayer_chest", "salt_bale", "alkali_keg", "talent_coffer"], 96.0, -8.0, -0.5, sampler, stats)

			# Stepped dead Soleri concrete apse tiers of *The Hill* climbing the eastern mountain slope (`x = 270..430`)
			for tier: Array in [
				[272.0, -34.0, -1.57, 1.0],
				[312.0, -8.0, -1.57, 1.12],
				[318.0, -64.0, -1.52, 1.08],
				[362.0, -26.0, -1.57, 1.22],
				[408.0, -12.0, -1.57, 1.30],
			]:
				_living.call("build_vernacular_structure", _ct_root, sampler, "soleri_hill_terrace", float(tier[0]), float(tier[1]), float(tier[2]), float(tier[3]))
				stats["compounds_placed"] = int(stats["compounds_placed"]) + 1

			# Stair Zone B: Open Stair Mouth of the Sealed Theodiga Bore & Arcology Divers' Winch Camp at `(332, -756)`!
			_place_sp("Catch_StairTheodigaBorePortal", 332.0, -756.0, -0.72, sampler, stats, true)
			_place_sp("Stair_TheodigaBoreDiversWinchCamp", 312.0, -728.0, 0.55, sampler, stats, true)
			_place_hs("catch_bab_al_hawa_shaft_winch", 322.0, -740.0, -0.68, sampler, stats)
			_place_cg(["memory_alloy", "energy_cell", "talent_coffer", "memory_alloy"], 306.0, -722.0, 0.4, sampler, stats)
			_living.call("spawn_guide_or_drover", _ct_root, sampler, "arcology_diver", 318.0, -734.0, -0.6)
			_living.call("spawn_guide_or_drover", _ct_root, sampler, "arcology_diver", 304.0, -718.0, 1.1)

			# Four-Tongue caravans arriving at Stair & staging for the Two-Horns climb!
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["xanadu_silk_tea_train", "two_horns_sinter_convoy", "yuni_high_wagon", "dasri_salt_train"],
				[Vector2(-26.0, 94.0), Vector2(34.0, 44.0), Vector2(92.0, 2.0), Vector2(156.0, -44.0)],
				1.24, 13.5, PackedFloat32Array(), "two_horns_guide"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _ct_root, sampler,
				["xanadu_heavy_vault", "two_horns_tube_pack", "bactrian-camel"], 114.0, 12.0, 10.5, -0.4, NAN, "xanadu_factor"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "dv_crookwash_tur", 238.0, -56.0, -1.2, 6.5)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_frilled_lizard", 48.0, 32.0, 0.3, 4.0)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "condor", 180.0, -24.0, 0.5, 26.0, NAN, 28.0)
			stats["fauna_total"] = 3

		"bitta":
			# Bitta: Brackish soda-rimmed pool (`y = 992.11 m`), Alkali Soap-Ash Boiling Works, timber salt plankway & leach mill
			_place_sp("Catch_BittaAlkaliSoapWorks", 54.0, 726.0, -0.55, sampler, stats)
			_place_sp("Catch_BittaAshBoilingHearth", 74.0, 736.0, 0.35, sampler, stats, true)
			_place_hs("catch_bitta_alkali_ash_leach_mill", 64.0, 714.0, -0.35, sampler, stats)
			_place_sp("Catch_SaltCrustTimberPlankway", 36.0, 746.0, 0.62, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", 88.0, 718.0, -0.95, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", 44.0, 736.0, 0.25, sampler, stats)
			_place_cg(["alkali_keg", "alkali_keg", "salt_bale", "salt_block"], 60.0, 720.0, -0.4, sampler, stats)
			var bh := float(sampler.call("terrain_h", 74.0, 736.0))
			_living.call("build_steam_or_flame_plume", _ct_root, 74.0, bh + 1.4, 736.0, "steam", 5.2, 1.3)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["geomancer_oil_tanker", "dasri_salt_train", "donkey"],
				[Vector2(-14.0, 796.0), Vector2(32.0, 758.0), Vector2(82.0, 712.0), Vector2(134.0, 676.0)],
				1.18, 14.0, PackedFloat32Array(), "yuni_merchant"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _ct_root, sampler,
				["donkey", "dromedary", "mule"], 44.0, 758.0, 7.8, 0.5, NAN, "dasri_drover"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_flamingo", 22.0, 748.0, 0.7, 5.0)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "gills_salt_licker", 96.0, 748.0, -0.8, 6.0)
			stats["fauna_total"] = 2

		"lasso":
			# Lasso: Perennial cold mountain-foot water channel between two Yuni & Geomancer compounds + camel-to-yak transfer hoist!
			_build_stone_water_basin(-358.0, -1952.0, 42.0, 6.4, 0.58, sampler, false)
			_living.call("build_vernacular_structure", _ct_root, sampler, "yuni_buttressed_dome", -382.0, -1972.0, 0.58, 1.05)
			_place_sp("Xanadu_ExpatFactorCompoundGate", -364.0, -1976.0, 0.58, sampler, stats, true)
			_living.call("build_vernacular_structure", _ct_root, sampler, "izani_windcatcher_house", -326.0, -1922.0, -2.55, 1.05)
			_place_sp("Catch_WindBaffleManzilCourt", -382.0, -1924.0, -0.95, sampler, stats)
			_place_sp("Catch_LassoFreightTransferYard", -346.0, -1934.0, 0.58, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", -338.0, -1950.0, -0.45, sampler, stats)
			_place_cg(["tea_chest", "prayer_chest", "alkali_keg", "frankincense", "talent_coffer"], -352.0, -1938.0, 0.58, sampler, stats)
			stats["compounds_placed"] = int(stats["compounds_placed"]) + 2
			# Lowland camel caravan arriving on SE side + highland Two-Horns yak/mule convoy loading on NW side!
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["yuni_high_wagon", "xanadu_camel_caravan", "dasri_nomad_dromedary"],
				[Vector2(-426.0, -1894.0), Vector2(-384.0, -1926.0), Vector2(-344.0, -1958.0), Vector2(-302.0, -1992.0)],
				1.24, 13.5, PackedFloat32Array(), "yuni_merchant"
			))
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_halted_caravan", _ct_root, sampler,
				["two_horns_sinter_convoy", "two_horns_tube_pack", "xanadu_silk_tea_train"], -366.0, -1962.0, 8.5, 0.6, NAN, "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "dv_crookwash_tur", -316.0, -1982.0, -0.7, 7.5)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "scree_runner", -396.0, -1942.0, 0.4, 5.5)
			stats["fauna_total"] = 2

		"salt-al-ban":
			# Salt al-Ban: Terminal soda lake (`y = 318.0 m`), bunded pink evaporite pans, saqiya salt-rake & pink flamingos
			var sx := 694.0
			var sz := 552.0
			# Search nearby for shoreline bench just above soda-lake `318.0 m`
			for r_try: float in [0.0, 24.0, 48.0, 72.0]:
				var found := false
				for ai: int in range(8):
					var ang := float(ai) * TAU / 8.0
					var tx_try := 710.0 + cos(ang) * r_try
					var tz_try := 550.0 + sin(ang) * r_try
					var h_try := float(sampler.call("terrain_h", tx_try, tz_try))
					if h_try >= 318.15 and h_try <= 324.0:
						sx = tx_try; sz = tz_try; found = true; break
				if found:
					break
			_place_sp("Catch_SaltAlBanEvaporitePans", sx, sz, -0.55, sampler, stats)
			_place_sp("Catch_SaltCrustTimberPlankway", sx + 16.0, sz - 14.0, 0.72, sampler, stats)
			_place_hs("dasri_saqiya_salt_rake_rig", sx - 14.0, sz + 10.0, 0.35, sampler, stats)
			_place_sp("Dasri_BowlBeastBreakingCorral", sx - 26.0, sz + 22.0, 0.25, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", sx - 18.0, sz - 12.0, -0.45, sampler, stats)
			_place_cg(["salt_block", "salt_block", "salt_bale", "alkali_keg"], sx - 8.0, sz + 4.0, 0.2, sampler, stats)
			_build_stone_water_basin(sx + 16.0, sz + 14.0, 14.0, 9.0, -0.55, sampler, true)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["dasri_salt_train", "dasri_salt_train", "dasri_salt_train", "donkey"],
				[Vector2(sx - 68.0, sz + 52.0), Vector2(sx - 22.0, sz + 18.0), Vector2(sx + 24.0, sz - 16.0), Vector2(sx + 74.0, sz - 48.0)],
				1.20, 12.5, PackedFloat32Array(), "dasri_drover"
			))
			for fi: int in range(4):
				_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_flamingo", sx + 22.0 + float(fi) * 5.5, sz - 18.0 - float(fi % 2) * 4.5, float(fi) * 0.9, 5.0)
			stats["fauna_total"] = 4

		"sand-sea":
			# Catch Sand Sea: 140 m star-dune slipfaces, tamarisk nebkha corridor, marching Four-Tongue camel string
			_place_sp("TwinsGodshearth_SplitHornAndSulfurSet", -286.0, 524.0, 0.65, sampler, stats)
			_place_sp("Catch_KarezAirShaftLine", -254.0, 496.0, 0.72, sampler, stats)
			_place_cg(["salt_bale", "date_fardel", "tea_chest"], -282.0, 520.0, 0.5, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["dasri_nomad_dromedary", "xanadu_camel_caravan", "dasri_salt_train", "donkey"],
				[Vector2(-362.0, 584.0), Vector2(-306.0, 538.0), Vector2(-252.0, 492.0), Vector2(-196.0, 446.0)],
				1.32, 13.0, PackedFloat32Array(), "dasri_drover"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "silt_skipper", -298.0, 546.0, 0.4, 7.0)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "silt_skipper", -264.0, 512.0, -1.1, 6.5)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_frilled_lizard", -312.0, 528.0, 0.8, 4.5)
			stats["fauna_total"] = 3

		"white-dragon":
			# White-Dragon Yardangs: Lop-Nur wind-carved lacustrine slot storm refuge + harpoon-ambush wagon wreck aftermath (ZERO Stalkers!)
			_place_sp("Catch_WhiteDragonYardangShelterSlot", -1172.0, -1266.0, 0.68, sampler, stats, true)
			_place_sp("Catch_YardangStormShelterAndWreck", -1156.0, -1252.0, -0.85, sampler, stats)
			_place_sp("Catch_SaltCrustTimberPlankway", -1186.0, -1248.0, 0.45, sampler, stats)
			# Exposed flat aftermath stage (POI #2 — sheared wagon & harpoon cable, zero Stalker creature!)
			_place_sp("Catch_StalkerAmbushWreckAndHarpoonLine", -1112.0, -1196.0, 0.42, sampler, stats)
			_place_cg(["salt_bale", "tea_chest", "alkali_keg"], -1106.0, -1192.0, 1.1, sampler, stats, false)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["yuni_high_wagon", "xanadu_camel_caravan", "two_horns_tube_pack"],
				[Vector2(-1236.0, -1208.0), Vector2(-1192.0, -1244.0), Vector2(-1146.0, -1282.0), Vector2(-1098.0, -1318.0)],
				1.22, 14.0, PackedFloat32Array(), "two_horns_guide"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "wild_desert_coyote", -1132.0, -1212.0, -0.6, 8.5)
			_living.call("spawn_wild_fauna", _ct_root, sampler, "silt_skipper", -1196.0, -1234.0, 0.5, 6.0)
			stats["fauna_total"] = 2

		"gills-candles":
			# White Gills & Qadal Candles: Bone-white brucite pipes, blue hydrogen throat flames, White Gills Hermitage & lung-salt trade
			_place_sp("WhiteGills_MonkSaltcupApron", 6.0, -112.0, -0.55, sampler, stats)
			_place_sp("WhiteGills_CoreArchiveAndBloomery", 24.0, -98.0, -1.05, sampler, stats)
			_place_hs("gills_pipe_corer_gashouse_rig", -10.0, -96.0, 0.42, sampler, stats)
			_place_sp("Catch_DomedSabilAndBirka", -22.0, -118.0, 0.65, sampler, stats)
			_place_cg(["alkali_keg", "salt_block", "salt_bale", "talent_coffer"], 12.0, -98.0, -0.3, sampler, stats)
			_living.call("spawn_guide_or_drover", _ct_root, sampler, "white_gills_monk", 4.0, -106.0, -0.4)
			_living.call("spawn_guide_or_drover", _ct_root, sampler, "white_gills_monk", 18.0, -96.0, -1.2)
			# Crown 12 dry-gill brucite vents around `(-70..80, -180..-50)` with blue Qadal throat flames + 6 alkaline steam vents
			var rng_g := KRand.Stream.new(0x47494C4C)
			for qi: int in range(12):
				var qx := -68.0 + rng_g.next() * 146.0
				var qz := -186.0 + rng_g.next() * 136.0
				var qy := float(sampler.call("terrain_h", qx, qz))
				_living.call("build_steam_or_flame_plume", _ct_root, qx, qy + 1.8, qz, "qadal_blue_flame", 2.4 + rng_g.next() * 1.6, 0.55)
			for si: int in range(6):
				var sx2 := -54.0 + rng_g.next() * 116.0
				var sz2 := -164.0 + rng_g.next() * 108.0
				var sy2 := float(sampler.call("terrain_h", sx2, sz2))
				_living.call("build_steam_or_flame_plume", _ct_root, sx2, sy2 + 1.2, sz2, "steam", 5.5, 1.4)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["two_horns_sinter_convoy", "xanadu_camel_caravan", "donkey"],
				[Vector2(-74.0, -34.0), Vector2(-28.0, -74.0), Vector2(22.0, -118.0), Vector2(68.0, -158.0)],
				1.18, 13.5, PackedFloat32Array(), "two_horns_guide"
			))
			for li: int in range(3):
				_living.call("spawn_wild_fauna", _ct_root, sampler, "gills_salt_licker", -34.0 + float(li) * 28.0, -138.0 - float(li % 2) * 18.0, float(li) * 1.1, 6.5)
			stats["fauna_total"] = 3

		_:
			# Fallback for legacy Catch station IDs (`oasis`, `fan`, `lake`, `chotts`)
			_place_sp("Catch_DomedSabilAndBirka", 0.0, 0.0, 0.35, sampler, stats)
			_place_sp("Catch_FourTongueWaterRationBoard", 12.0, 8.0, -0.45, sampler, stats)
			stats["caravan_rigs"] = int(stats["caravan_rigs"]) + int(_living.call(
				"spawn_moving_convoy", _ct_root, sampler,
				["dasri_salt_train", "xanadu_camel_caravan"],
				[Vector2(-48.0, 42.0), Vector2(0.0, 0.0), Vector2(48.0, -42.0)],
				1.20, 13.0, PackedFloat32Array(), "dasri_drover"
			))
			_living.call("spawn_wild_fauna", _ct_root, sampler, "abyss_frilled_lizard", 16.0, -14.0, 0.5, 4.5)
			stats["fauna_total"] = 1


# ==============================================================================
# 4. 5-STAGE (`seedling`..`veteran`) CATCH GALLERY, NEBKHA & HALOPHYTE FLORA
# ==============================================================================

func _populate_catch_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rng := KRand.Stream.new(0x43415400 + station_id.hash())
	var stages := CtbFlora.STAGES
	var placements := {}

	var woody_pool: Array = ["catch_euphrates_poplar", "catch_tamarisk_nebkha", "catch_saxaul_shrub", "catch_dead_poplar"]
	var under_pool: Array = ["catch_oasis_reeds", "catch_soda_halophytes"]
	var center_focus := Vector2(cx, cz)
	var tree_goal := 95
	var under_goal := 140

	match station_id:
		"kolli":
			center_focus = Vector2(310.0, 2020.0)
			woody_pool = ["catch_euphrates_poplar", "catch_euphrates_poplar", "catch_tamarisk_nebkha", "catch_saxaul_shrub"]
			tree_goal = 115; under_goal = 165
		"arfwai":
			center_focus = Vector2(-640.0, -1400.0)
			# Canonical Arfwai: 3 veteran living poplars at the deep stone well surrounded by dead bleached snags & tamarisk!
			for vp: Vector2 in [Vector2(-634.0, -1406.0), Vector2(-646.0, -1394.0), Vector2(-638.0, -1412.0)]:
				_queue_plant(placements, "catch_euphrates_poplar", "veteran", vp.x, vp.y, sampler, rng, stats, true)
			woody_pool = ["catch_dead_poplar", "catch_dead_poplar", "catch_tamarisk_nebkha", "catch_saxaul_shrub"]
			under_pool = ["catch_soda_halophytes", "bowl_steppe_bunchgrass"]
			tree_goal = 85; under_goal = 130
		"stair":
			center_focus = Vector2(88.0, 4.0)
			woody_pool = ["catch_euphrates_poplar", "catch_euphrates_poplar", "catch_tamarisk_nebkha", "catch_dead_poplar", "catch_saxaul_shrub"]
			tree_goal = 135; under_goal = 185
		"bitta":
			center_focus = Vector2(56.0, 734.0)
			woody_pool = ["catch_tamarisk_nebkha", "catch_euphrates_poplar", "catch_dead_poplar", "catch_saxaul_shrub"]
			under_pool = ["catch_soda_halophytes", "catch_oasis_reeds"]
			tree_goal = 95; under_goal = 160
		"lasso":
			center_focus = Vector2(-358.0, -1952.0)
			woody_pool = ["catch_euphrates_poplar", "catch_tamarisk_nebkha", "twins_agate_krummholz", "catch_saxaul_shrub"]
			under_pool = ["catch_oasis_reeds", "bowl_steppe_bunchgrass"]
			tree_goal = 105; under_goal = 155
		"salt-al-ban":
			center_focus = Vector2(694.0, 552.0)
			woody_pool = ["catch_tamarisk_nebkha", "catch_saxaul_shrub", "catch_dead_poplar"]
			under_pool = ["catch_soda_halophytes", "bowl_pan_glasswort"]
			tree_goal = 65; under_goal = 175
		"sand-sea":
			center_focus = Vector2(-280.0, 520.0)
			woody_pool = ["catch_tamarisk_nebkha", "catch_saxaul_shrub", "catch_dead_poplar"]
			under_pool = ["catch_soda_halophytes", "bowl_steppe_bunchgrass"]
			tree_goal = 72; under_goal = 125
		"white-dragon":
			center_focus = Vector2(-1168.0, -1260.0)
			woody_pool = ["catch_saxaul_shrub", "catch_tamarisk_nebkha", "catch_dead_poplar"]
			under_pool = ["catch_soda_halophytes", "bowl_pan_glasswort"]
			tree_goal = 68; under_goal = 145
		"gills-candles":
			center_focus = Vector2(4.0, -110.0)
			woody_pool = ["catch_saxaul_shrub", "catch_tamarisk_nebkha", "catch_dead_poplar"]
			under_pool = ["catch_soda_halophytes", "bowl_pan_glasswort"]
			tree_goal = 64; under_goal = 140

	# Guarantee all 5 growth stages (`seedling`..`veteran`) are represented in every microstation
	var min_tree_r := 26.0 if station_id == "kolli" else (21.0 if station_id == "bitta" else 16.0)
	var tries := 0
	while int(stats["trees_placed"]) < tree_goal and tries < tree_goal * 8:
		tries += 1
		var rad := min_tree_r + pow(rng.next(), 0.72) * 165.0
		var ang := rng.next() * TAU
		var px := clampf(center_focus.x + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
		var pz := clampf(center_focus.y + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
		var sp := String(woody_pool[int(rng.next() * float(woody_pool.size())) % woody_pool.size()])
		var st_idx := int(stats["trees_placed"]) % 5 if int(stats["trees_placed"]) < 25 else int(rng.next() * 5.0) % 5
		_queue_plant(placements, sp, String(stages[st_idx]), px, pz, sampler, rng, stats, true)

	var utries := 0
	while int(stats["understory_placed"]) < under_goal and utries < under_goal * 6:
		utries += 1
		var rad2 := 10.0 + pow(rng.next(), 0.78) * 150.0
		var ang2 := rng.next() * TAU
		var ux := clampf(center_focus.x + cos(ang2) * rad2, bx.x + 10.0, bx.z - 10.0)
		var uz := clampf(center_focus.y + sin(ang2) * rad2, bx.y + 10.0, bx.w - 10.0)
		var usp := String(under_pool[int(rng.next() * float(under_pool.size())) % under_pool.size()])
		var ust := String(stages[int(rng.next() * 5.0) % 5])
		_queue_plant(placements, usp, ust, ux, uz, sampler, rng, stats, false)

	_commit_multimeshes(placements)


func _queue_plant(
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
	if not is_finite(th) or th < wh - 0.12:
		return
	var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
	if sl > 31.0:
		return
	var key := species + ":" + stage
	if not _flora_protos.has(key):
		return
	if not placements.has(key):
		placements[key] = []
	var sc := 0.88 + float(rng.call("next")) * 0.28
	var xf := Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, th - 0.05, pz))
	(placements[key] as Array).append(xf)
	var st_dict := stats["stages"] as Dictionary
	st_dict[stage] = int(st_dict.get(stage, 0)) + 1
	if is_woody:
		stats["trees_placed"] = int(stats["trees_placed"]) + 1
	else:
		stats["understory_placed"] = int(stats["understory_placed"]) + 1


func _commit_multimeshes(placements: Dictionary) -> void:
	var flora_grp := Node3D.new()
	flora_grp.name = "Catch5StageFlora"
	_ct_root.add_child(flora_grp)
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


# ==============================================================================
# 5. SKY-COUPLED ARID ALKALI ATMOSPHERE (STRICTLY ZERO NIGHT GLOW)
# ==============================================================================

func _sync_catch_env(env: Environment, _sky_obj: Object, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - night_k
	var dust_tint := Color(0.84, 0.77, 0.65)
	var dens := 0.00052
	if station_id in ["salt-al-ban", "white-dragon", "sand-sea"]:
		dust_tint = Color(0.87, 0.80, 0.68)
		dens = 0.00068
	elif station_id == "gills-candles":
		dust_tint = Color(0.82, 0.83, 0.80)
		dens = 0.00058
	env.fog_enabled = true
	env.fog_light_color = dust_tint.lerp(Color(0.03, 0.04, 0.06), night_k)
	env.fog_light_energy = lerpf(0.76, 0.05, night_k)
	env.fog_sun_scatter = lerpf(0.14, 0.0, night_k)
	env.fog_density = lerpf(dens, dens * 0.45, night_k)
	env.fog_aerial_perspective = lerpf(0.24, 0.0, night_k)
	env.fog_sky_affect = lerpf(0.20, 0.0, night_k)
	# Strictly ZERO emissive volumetric fog washout day or night!
	env.volumetric_fog_enabled = day_k > 0.08
	env.volumetric_fog_density = lerpf(0.0018, 0.0, night_k)
	env.volumetric_fog_albedo = dust_tint.lerp(Color(0.04, 0.05, 0.07), night_k)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
