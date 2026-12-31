# Dollhouse cutaway material helper (`godot/krator/cutaway_mat.gd`).
# Swaps indoor room surfaces (`_in` MultiMeshes and `BlindInteriors` MeshInstances) within
# `KratorMultikitCity.CUTAWAY_R` to `library_cutaway.gdshader` while cutaway mode (`X`) is active,
# discarding near room walls and ceilings whose inward room normals face away from the camera while
# keeping far room walls, floors, partitions, and interior furnishings solid. Restores original
# material overrides cleanly when cutaway is turned off so disk kit caches stay untouched.
class_name KratorCutawayMat
extends RefCounted

const LIB_CUTAWAY := preload("res://shaders/library_cutaway.gdshader")


static func to_cutaway(m: Material) -> Material:
	if m == null:
		return null
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		if sm.shader == LIB_CUTAWAY:
			return sm
		if sm.shader == KratorKmat.LIB or sm.shader == KratorKmat.LIB_TWOSIDED:
			if sm.has_meta("_krator_cutaway_mat"):
				return sm.get_meta("_krator_cutaway_mat") as Material
			var dup := sm.duplicate() as ShaderMaterial
			dup.shader = LIB_CUTAWAY
			sm.set_meta("_krator_cutaway_mat", dup)
			return dup
	elif m is StandardMaterial3D:
		var bm := m as StandardMaterial3D
		if bm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and bm.cull_mode == BaseMaterial3D.CULL_DISABLED:
			if bm.has_meta("_krator_cutaway_mat"):
				return bm.get_meta("_krator_cutaway_mat") as Material
			var dup_b := bm.duplicate() as StandardMaterial3D
			dup_b.cull_mode = BaseMaterial3D.CULL_BACK
			bm.set_meta("_krator_cutaway_mat", dup_b)
			return dup_b
	return null


static func _apply_geom(gi: GeometryInstance3D, mesh: Mesh, want_cut: bool) -> void:
	if gi == null or not is_instance_valid(gi):
		return
	if want_cut:
		if not gi.has_meta("_pre_cutaway_ov"):
			gi.set_meta("_pre_cutaway_ov", gi.material_override)
		var base_m: Material = gi.get_meta("_pre_cutaway_ov") as Material
		if base_m == null and mesh != null and mesh.get_surface_count() > 0:
			base_m = mesh.surface_get_material(0)
		var cm := to_cutaway(base_m)
		if cm != null and gi.material_override != cm:
			gi.material_override = cm
	else:
		if gi.has_meta("_pre_cutaway_ov"):
			gi.material_override = gi.get_meta("_pre_cutaway_ov") as Material
			gi.remove_meta("_pre_cutaway_ov")


static func _mmi_bounds(mmi: MultiMeshInstance3D) -> Array:
	if mmi.has_meta("_cut_bounds"):
		return mmi.get_meta("_cut_bounds") as Array
	var mm := mmi.multimesh
	if mm == null or mm.instance_count <= 0:
		var fallback := [Vector3.ZERO, 32.0]
		mmi.set_meta("_cut_bounds", fallback)
		return fallback
	var ctr := Vector3.ZERO
	var n := mm.instance_count
	for i in range(n):
		ctr += mm.get_instance_transform(i).origin
	ctr /= float(n)
	var mesh_r := mm.mesh.get_aabb().size.length() * 0.5 if mm.mesh != null else 12.0
	var rad := mesh_r
	for i in range(n):
		rad = maxf(rad, mm.get_instance_transform(i).origin.distance_to(ctr) + mesh_r)
	var res := [ctr, rad]
	mmi.set_meta("_cut_bounds", res)
	return res


static func sync(city_root: Node3D, cam_pos: Vector3, cut: bool) -> void:
	if city_root == null or not is_instance_valid(city_root) or not city_root.is_inside_tree() or not city_root.has_meta("blind_interiors"):
		return
	var B: Dictionary = city_root.get_meta("blind_interiors")
	var cam_local := city_root.global_transform.affine_inverse() * cam_pos
	var last_loc: Vector3 = B.get("_cut_last_local", Vector3.INF)
	var moved_local := cam_local.distance_squared_to(last_loc) >= 0.09
	if moved_local and cam_pos.distance_squared_to(B.get("last_pos", Vector3.INF)) < 0.09:
		# Floating-origin rebase moved `city_root` while `cam_pos` stayed put: force `update_interiors` to re-evaluate
		B["last_pos"] = Vector3.INF
		KratorMultikitCity.update_interiors(city_root, cam_pos, KratorMultikitCity.active_viewers, cut)
	var was_on := bool(B.get("_cut_mat_on", false))
	if not cut and not was_on:
		B["_cut_last_local"] = cam_local
		return
	if cut == was_on and not moved_local:
		return
	B["_cut_last_local"] = cam_local
	var cut_r := KratorMultikitCity.CUTAWAY_R
	for ex_v: Variant in (B.get("ex_mmis", []) as Array):
		var ex_r: Array = ex_v
		var raw_ex: Variant = ex_r[0]
		if raw_ex != null and is_instance_valid(raw_ex):
			var ex_m := raw_ex as MultiMeshInstance3D
			var hide_shell := cut and cam_local.distance_to(ex_r[1] as Vector3) <= cut_r + float(ex_r[2])
			ex_m.visible = not hide_shell
	for wn_v: Variant in (B.get("win_mmis", []) as Array):
		var wn_r: Array = wn_v
		var raw_wn: Variant = wn_r[0]
		if raw_wn == null or not is_instance_valid(raw_wn):
			continue
		var wn_m := raw_wn as MultiMeshInstance3D
		if wn_m.multimesh == null:
			continue
		var want_w := false
		if cut:
			var bd := _mmi_bounds(wn_m)
			want_w = cam_local.distance_to(bd[0] as Vector3) <= cut_r + float(bd[1])
		wn_m.visibility_range_end = 0.0 if cut else float(wn_r[1])
		_apply_geom(wn_m, wn_m.multimesh.mesh, want_w)
	for rec_v: Variant in (B.get("lots", []) as Array):
		var rec: Dictionary = rec_v
		var raw_lnd: Variant = rec.get("node", null)
		if raw_lnd == null or not is_instance_valid(raw_lnd):
			continue
		var lnd := raw_lnd as Node3D
		var want_b := cut and cam_local.distance_to(rec["center"] as Vector3) <= cut_r + float(rec["radius"])
		for ch: Node in lnd.get_children():
			if ch is MeshInstance3D:
				var mi := ch as MeshInstance3D
				_apply_geom(mi, mi.mesh, want_b)
	B["_cut_mat_on"] = cut
