# Dynamic multi-kit settlement builder for Godot 4.7.2 (Phase 4 of core/region/MULTI-KIT-SCOPE.md, Rulings #99-101).
# Lazily loads per-kit prototype libraries (`res://data/kits/<kitId>.glb` + `<kitId>.glb.json`, exported headlessly by
# `python3 tools/kit_pack.py --export-glb`), upgrades materials through `KratorKmat.apply` (`shaders/library.gdshader`),
# instantiates `MultiMeshInstance3D` batches per `(kitId, pieceKey, v, surface)` for completed lots, and slices the
# build-order-sorted `ARRAY_INDEX` buffers for mid-construction lots (`0 <= f < 1`, matching `KCITY.constructMesh`).
class_name KratorMultikitCity
extends RefCounted

const KitLighting := preload("res://krator/kit_lighting.gd")
const IndoorSplit := preload("res://krator/indoor_split.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const KWorkers := preload("res://krator/kworkers.gd")

var kit_dir := "res://data/kits"
var extra_kit_dirs: Array = []
var repo_root := ""
var default_kit := "islanders"
var enable_lighting := true
var enable_fixtures := true
var birdseye_lightweight := false
var load_textures := true
var enable_interior_mapping := true
var interior_map_all := false
var use_interior_map_distance := false
var interior_map_distance := 32.0
var interior_map_origin := Vector3.ZERO
var kits_reg: KratorKits = null
var loaded_kits := {}
var missing_kits := {}
var kit_fams := {}       # kit_id -> { fam_name -> [F_dict, tex_dir] }
var mural_mat_cache := {}
var _shared_mat_cache := {}   # shared across kits in this city so identical pack/plain materials merge into one draw call
var protos := {}   # "<kitId>:<pieceKey>#<v>" -> { "surfaces": [{mesh, material, tris, quantiles}], "meta": Dictionary }
## optional: "<kitId>:<pieceKey>#<v>" -> true. When set, ensure_kit prepares only these prototypes (the crease bake and the
## colour conversion are the costly part of a kit's load); empty, every prototype as before.
var only_protos := {}
var prune_stats := {}    # kit_id -> {kept, dropped}: proto subtrees generated vs skipped (_prune_unused_protos)
var kit_ms := {}         # kit_id -> {phase: ms}: where ensure_kit's time went (the parse, the scene, the materials, the surfaces, the GPU)
## false (the open world's shared city): each surface's GPU mesh is made as its kit loads and its CPU-side arrays dropped
## (12.7 M vertices for Erehwon City alone, ~1.1 GB); construction slicing (lot_progress < 1) then draws the lot whole
var keep_arrays := true
## true (the open world's shared city): the fixture lights are a lazy rig (KitLighting: made as the eye comes within
## light_fade_m, freed past 1.6 times it) instead of every building's lights and fixture meshes made up front
var lazy_lighting := false
var light_full_m := 130.0
var light_fade_m := 175.0
## true (the open world's shared city): a lazy door rig (KratorKitDoors.stream: leaves and colliders within door_stream_m)
var lazy_doors := false
var door_stream_m := 60.0
## > 0 (the open world's shared city): building MultiMeshes split into chunk_m cells (see build_plan); trim, glass and decor
## surfaces fade out past small_vis_m
var chunk_m := 0.0
var small_vis_m := 0.0
## > 0 (the open world's shared city, with chunk_m): THE SHADOW STAND-INS. A chunk whose centre is past shadow_near_m from the
## eye stops casting from its surfaces, and one box a building casts in their place: a shadow-only MultiMesh a chunk, so a
## far chunk is one draw a cascade instead of one a proto surface (Erehwon City's sun shadows were 7 M of the city block's
## 12 M primitives and most of its 15 ms of render CPU, 2026-12-14). The box is the proto's structural bounds pulled in
## (SHADOW_BOX_XZ of its footprint, SHADOW_BOX_Y of its height), so the building's own walls and roof stand outside it and
## are never shadowed by their own stand-in. update_lighting switches them at its 4 Hz. 0: every surface casts (as before)
var shadow_near_m := 0.0
const SHADOW_BOX_XZ := 0.82
const SHADOW_BOX_Y := 0.72
const SHADOW_HYST_M := 16.0
## > 0 (the open world's shared city): a surface standing lower than this over its lot (paving, beds, rills, steps, a
## floor's slab) casts no sun shadow. Erehwon City's 2,561 garden-tile MultiMeshes were 6.4 ms of the city block's render
## CPU, nearly all of them flat and casting (2026-12-14)
var shadow_min_h := 0.0
## true (the open world's shared city): each surface's GPU mesh carries meshoptimizer LODs (ImporterMesh.generate_lods, as
## Godot's own glTF import makes them; a runtime-parsed pack gets none), so a chunk's MultiMesh draws fewer triangles as it
## falls away. --no-mesh-lods turns it off (A/B)
var mesh_lods := false
## > 0 (the open world's shared city, with chunk_m and keep_arrays=false): THE FAR HLOD CELLS.
## Every chunk whose nearest building (and shadow-stand-in centre) is past hlod_near_m from the eye hides its
## per-(proto, surface, indoor/outdoor) MultiMeshes and draws one material-merged ArrayMesh per HLOD cell
## (layers = 1, simplified CPU LOD from ImporterMesh.generate_lods). Cuts lake-city overview draws 10-20x.
## --no-city-hlod turns off both within-proto surface merging and far HLOD cells (same-build A/B).
var hlod_near_m := 125.0
const HLOD_HYST_M := 16.0
const HLOD_MIN_CELL_M := 192.0
const HLOD_LOD_SIZE_MIN := 0.22
const HLOD_LOD_SIZE_MAX := 1.80
const HLOD_LOD_REL := 0.14
const HLOD_MIN_RATIO := 0.16
const HLOD_MIN_TRIS := 12
var _kit_mx := Mutex.new()
static var _surf_mx := Mutex.new()
## true: THE INDOOR LAYERS (krator/indoor_split.gd). A piece that records its rooms (the native packs) has each surface cut
## into the faces that look into a room, drawn on layers 1 + 2, and those that look out, on layer 1 alone, and its lamps in
## enclosed rooms light layer 2 only (KitLighting INDOOR LAYERS): no lamp light through a wall or a roof onto the outside
## of a lower block or a neighbour. A piece with no rooms is drawn as before. --no-indoor-split turns it off (the A/B)
var split_indoor := true
## ... and a JS kit's enclosed piece, which records no rooms, split by its lighting interiorBox (one room: its lamps keep
## off the neighbours and the outside of its own walls and roof). --no-indoor-split-kits: the native packs only
var split_indoor_kits := true
var indoor_split_us := 0   # the time the cuts took, all pieces (load profile)
## Windowed vs windowless indoor room culling (`--no-room-cull` restores always-on baseline):
##   - exterior ("ex") shells load & draw across full near/HLOD range;
##   - windowed interiors ("in") draw only within `window_interior_m` (or in cutaway mode);
##   - windowless interiors ("blind") stay unrendered (0 MultiMeshes / 0 draws outside) until a PC or flying camera steps
##     inside the building's OBB or activates cutaway (`[X]` / Host UI `Cutaway (X)` / `--cutaway`).
var window_interior_m := 48.0
const ENTRY_PAD_XZ := 1.45
const ENTRY_PAD_Y := 1.25
const CUTAWAY_R := 72.0
static var cutaway_active := OS.get_cmdline_user_args().has("--cutaway")
static var active_viewers := PackedVector3Array()


static func _xa_extra_rooms(pkey_str: String) -> Array:
	var hash_idx := pkey_str.rfind("#")
	var raw_k := pkey_str.substr(0, hash_idx) if hash_idx > 0 else pkey_str
	var v := int(pkey_str.substr(hash_idx + 1)) if hash_idx > 0 else 0
	if not XaRooms.walkable(raw_k, v):
		return []
	var it := XaRooms.item(raw_k, v)
	var out: Array = []
	for R_v: Variant in (it.get("rooms", []) as Array):
		var R: Dictionary = R_v
		if not bool(R.get("open", false)):
			continue
		var y0 := float(R.get("y", 0.0))
		var y1 := y0 + float(R.get("h", 2.8))
		var force_w := str(R.get("kind", "")) in ["porch", "loggia", "arcade", "veranda", "balcony", "terrace", "courtyard", "yard"]
		if R.has("rects") and not (R["rects"] as Array).is_empty():
			for q_v: Variant in (R["rects"] as Array):
				var q: Array = q_v
				if q.size() >= 4:
					out.append({"box": [float(q[0]), y0, float(q[1]), float(q[2]), y1, float(q[3])], "enclosed": true, "force_win": force_w})
		elif R.get("box") is Array and (R["box"] as Array).size() >= 4:
			var bx: Array = R["box"]
			out.append({"box": [float(bx[0]), y0, float(bx[1]), float(bx[2]), y1, float(bx[3])], "enclosed": true, "force_win": force_w})
	return out


static func _proto_bounds(surfaces: Array, pmeta: Dictionary) -> AABB:
	var have := false
	var bb := AABB()
	for s_v: Variant in surfaces:
		var sd: Dictionary = s_v
		var arrs: Variant = sd.get("arrays", null)
		if arrs is Array and not (arrs as Array).is_empty() and (arrs as Array)[Mesh.ARRAY_VERTEX] is PackedVector3Array:
			var V: PackedVector3Array = (arrs as Array)[Mesh.ARRAY_VERTEX]
			if not V.is_empty():
				var lo := V[0]
				var hi := V[0]
				for vp: Vector3 in V:
					lo = lo.min(vp)
					hi = hi.max(vp)
				var sbb := AABB(lo, hi - lo)
				bb = sbb if not have else bb.merge(sbb)
				have = true
	if have:
		return bb
	var w := maxf(2.0, float(pmeta.get("w", 8.0)))
	var d := maxf(2.0, float(pmeta.get("d", 8.0)))
	var h := maxf(2.4, float(pmeta.get("h", 6.0)))
	return AABB(Vector3(-w * 0.5, 0.0, -d * 0.5), Vector3(w, h, d))


## a surface's GPU mesh (its pack material), made once from its arrays; `lods`: with meshoptimizer LODs (0.8 ms a surface,
## LOD1 ~37% of the triangles, LOD2 ~11% on the xanadu kit); `want_hlod`: also extract compacted CPU LOD arrays before drop
static func _surface_mesh(surf: Dictionary, lods := false, part := "", want_hlod := false) -> ArrayMesh:
	var ck := "_sm_" + part
	var hk := "_hlod_" + part
	_surf_mx.lock()
	var single: ArrayMesh = surf.get(ck, null)
	var have_hl := surf.has(hk)
	if single != null and (not want_hlod or have_hl):
		_surf_mx.unlock()
		return single
	var arrs: Variant = surf.get("arrays", null) if part == "" else (surf.get("indoor", {}) as Dictionary).get(part, null)
	var tris_n := int(surf.get("tris", 0))
	var mat_v: Variant = surf.get("material")
	_surf_mx.unlock()
	if not (arrs is Array) or (arrs as Array).is_empty():
		return single
	var im: ImporterMesh = null
	var alone := DisplayServer.get_name() == "headless"
	if single == null:
		if lods and (arrs as Array)[Mesh.ARRAY_INDEX] is PackedInt32Array and tris_n >= LOD_MIN_TRIS:
			im = ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrs as Array, [], {}, mat_v)
			im.generate_lods(25.0, 60.0, [])
			if alone:
				KratorCook._made_mx.lock()
			single = im.get_mesh()
			if alone:
				KratorCook._made_mx.unlock()
		if single == null:
			if alone:
				KratorCook._made_mx.lock()
			single = ArrayMesh.new()
			single.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs as Array)
			if mat_v != null:
				single.surface_set_material(0, mat_v)
			if alone:
				KratorCook._made_mx.unlock()
	var ha: Array = []
	if want_hlod and not have_hl:
		ha = _extract_hlod_arrays(arrs as Array, im)
	_surf_mx.lock()
	if surf.has(ck):
		single = surf[ck]
	else:
		surf[ck] = single
	if want_hlod and not ha.is_empty() and not surf.has(hk):
		surf[hk] = ha
	_surf_mx.unlock()
	KratorCook.upload_throttle(KratorCook.mesh_bytes(arrs as Array) * (2 if lods else 1))   # a worker's uploads a slice a frame
	return single


static func _hlod_wanted() -> bool:
	var args := OS.get_cmdline_user_args()
	if args.has("--no-city-hlod"):
		return false
	return DisplayServer.get_name() != "headless" or args.has("--city-hlod")


## Extract compact CPU arrays for far HLOD directly from ImporterMesh's generated LOD index buffer (no GPU readback,
## no extra generate_lods call). Drops UV2 (edge bevel fades out past 25 m).
static func _extract_hlod_arrays(arrs: Array, im: ImporterMesh) -> Array:
	if arrs.size() < Mesh.ARRAY_MAX or not (arrs[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return []
	var src_v: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
	var nv := src_v.size()
	if nv < 3:
		return []
	var src_n: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL] if arrs[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var src_uv: PackedVector2Array = arrs[Mesh.ARRAY_TEX_UV] if arrs[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var src_t: PackedFloat32Array = arrs[Mesh.ARRAY_TANGENT] if arrs[Mesh.ARRAY_TANGENT] is PackedFloat32Array else PackedFloat32Array()
	var src_c: PackedColorArray = arrs[Mesh.ARRAY_COLOR] if arrs[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var src_i: PackedInt32Array = arrs[Mesh.ARRAY_INDEX] if arrs[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()

	var use_idx := src_i
	var picked_lod := false
	if im != null and not src_i.is_empty():
		var n_lods := im.get_surface_lod_count(0)
		if n_lods > 0:
			var sm_bb := im.get_mesh().get_aabb()
			var max_ax := maxf(0.5, sm_bb.get_longest_axis_size())
			# Godot's ImporterMesh.get_surface_lod_size() is in world metres (error * mesh_scale).
			# At hlod_near_m (125 m, 900p, 70° FOV), 1 px ≈ 0.194 m; capping at 0.08..0.55 m keeps
			# crisp building silhouettes while collapsing 10k-tri ornament surfaces to ~15-30%.
			var max_lod_sz := clampf(max_ax * HLOD_LOD_REL, HLOD_LOD_SIZE_MIN, HLOD_LOD_SIZE_MAX)
			var min_idx := maxi(HLOD_MIN_TRIS * 3, int(float(src_i.size()) * HLOD_MIN_RATIO))
			for li in range(n_lods):
				if im.get_surface_lod_size(0, li) <= max_lod_sz:
					var cand := im.get_surface_lod_indices(0, li)
					if cand.size() >= min_idx and cand.size() < src_i.size():
						use_idx = cand
						picked_lod = true
			# Fallback for dense ornament surfaces whose first LOD step exceeds max_lod_sz
			if not picked_lod and src_i.size() >= 600 and im.get_surface_lod_size(0, 0) <= maxf(max_lod_sz * 2.5, max_ax * 0.25):
				var cand0 := im.get_surface_lod_indices(0, 0)
				if cand0.size() >= min_idx and cand0.size() < src_i.size():
					use_idx = cand0
					picked_lod = true

	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	if not picked_lod:
		out[Mesh.ARRAY_VERTEX] = src_v.duplicate()
		if src_n.size() == nv:
			out[Mesh.ARRAY_NORMAL] = src_n.duplicate()
		if src_uv.size() == nv:
			out[Mesh.ARRAY_TEX_UV] = src_uv.duplicate()
		if src_t.size() == nv * 4:
			out[Mesh.ARRAY_TANGENT] = src_t.duplicate()
		if src_c.size() == nv:
			out[Mesh.ARRAY_COLOR] = src_c.duplicate()
		if not src_i.is_empty():
			out[Mesh.ARRAY_INDEX] = src_i.duplicate()
		else:
			var seq := PackedInt32Array()
			seq.resize(nv)
			for k in range(nv):
				seq[k] = k
			out[Mesh.ARRAY_INDEX] = seq
		return out

	# Compact only vertices referenced by the chosen LOD index buffer
	var remap := PackedInt32Array()
	remap.resize(nv)
	remap.fill(-1)
	var new_idx := PackedInt32Array()
	new_idx.resize(use_idx.size())
	var keep := PackedInt32Array()
	var next_v := 0
	for k in range(use_idx.size()):
		var ov := use_idx[k]
		if ov < 0 or ov >= nv:
			return []
		var nv_i := remap[ov]
		if nv_i < 0:
			nv_i = next_v
			remap[ov] = nv_i
			keep.append(ov)
			next_v += 1
		new_idx[k] = nv_i
	var kv := keep.size()
	var new_v := PackedVector3Array()
	new_v.resize(kv)
	for i in range(kv):
		new_v[i] = src_v[keep[i]]
	out[Mesh.ARRAY_VERTEX] = new_v
	if src_n.size() == nv:
		var new_n := PackedVector3Array()
		new_n.resize(kv)
		for i in range(kv):
			new_n[i] = src_n[keep[i]]
		out[Mesh.ARRAY_NORMAL] = new_n
	if src_uv.size() == nv:
		var new_uv := PackedVector2Array()
		new_uv.resize(kv)
		for i in range(kv):
			new_uv[i] = src_uv[keep[i]]
		out[Mesh.ARRAY_TEX_UV] = new_uv
	if src_t.size() == nv * 4:
		var new_t := PackedFloat32Array()
		new_t.resize(kv * 4)
		for i in range(kv):
			var s4 := keep[i] * 4
			var d4 := i * 4
			new_t[d4] = src_t[s4]
			new_t[d4 + 1] = src_t[s4 + 1]
			new_t[d4 + 2] = src_t[s4 + 2]
			new_t[d4 + 3] = src_t[s4 + 3]
		out[Mesh.ARRAY_TANGENT] = new_t
	if src_c.size() == nv:
		var new_c := PackedColorArray()
		new_c.resize(kv)
		for i in range(kv):
			new_c[i] = src_c[keep[i]]
		out[Mesh.ARRAY_COLOR] = new_c
	out[Mesh.ARRAY_INDEX] = new_idx
	return out


## Concatenate multiple compatible surface array dicts into one Mesh array (used both for within-proto
## same-material merging and for combining _hlod_in + _hlod_ex).
static func _concat_surface_arrays(arr_list: Array) -> Array:
	if arr_list.is_empty():
		return []
	if arr_list.size() == 1:
		return arr_list[0] as Array
	var any_n := false
	var any_uv := false
	var any_uv2 := false
	var any_t := false
	var any_c := false
	var tot_v := 0
	var tot_i := 0
	for a_v: Variant in arr_list:
		var a: Array = a_v
		if a.size() < Mesh.ARRAY_MAX or not (a[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var nv := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		if nv == 0:
			continue
		tot_v += nv
		if a[Mesh.ARRAY_INDEX] is PackedInt32Array and not (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			tot_i += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		else:
			tot_i += nv
		if a[Mesh.ARRAY_NORMAL] is PackedVector3Array and (a[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == nv:
			any_n = true
		if a[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (a[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == nv:
			any_uv = true
		if a[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == nv:
			any_uv2 = true
		if a[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (a[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv * 4:
			any_t = true
		if a[Mesh.ARRAY_COLOR] is PackedColorArray and (a[Mesh.ARRAY_COLOR] as PackedColorArray).size() == nv:
			any_c = true
	if tot_v == 0 or tot_i == 0:
		return []
	var dst_v := PackedVector3Array()
	var dst_n := PackedVector3Array()
	var dst_uv := PackedVector2Array()
	var dst_uv2 := PackedVector2Array()
	var dst_t := PackedFloat32Array()
	var dst_c := PackedColorArray()
	var dst_i := PackedInt32Array()
	dst_i.resize(tot_i)
	var v_base := 0
	var i_pos := 0
	for a_v2: Variant in arr_list:
		var a2: Array = a_v2
		if a2.size() < Mesh.ARRAY_MAX or not (a2[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var sv: PackedVector3Array = a2[Mesh.ARRAY_VERTEX]
		var nv2 := sv.size()
		if nv2 == 0:
			continue
		dst_v.append_array(sv)
		if any_n:
			if a2[Mesh.ARRAY_NORMAL] is PackedVector3Array and (a2[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == nv2:
				dst_n.append_array(a2[Mesh.ARRAY_NORMAL] as PackedVector3Array)
			else:
				var fn := PackedVector3Array()
				fn.resize(nv2)
				fn.fill(Vector3.UP)
				dst_n.append_array(fn)
		if any_uv:
			if a2[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (a2[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == nv2:
				dst_uv.append_array(a2[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
			else:
				var fuv := PackedVector2Array()
				fuv.resize(nv2)
				fuv.fill(Vector2.ZERO)
				dst_uv.append_array(fuv)
		if any_uv2:
			if a2[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (a2[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == nv2:
				dst_uv2.append_array(a2[Mesh.ARRAY_TEX_UV2] as PackedVector2Array)
			else:
				var fuv2 := PackedVector2Array()
				fuv2.resize(nv2)
				fuv2.fill(Vector2.ZERO)
				dst_uv2.append_array(fuv2)
		if any_t:
			if a2[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (a2[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv2 * 4:
				dst_t.append_array(a2[Mesh.ARRAY_TANGENT] as PackedFloat32Array)
			else:
				var ft := PackedFloat32Array()
				ft.resize(nv2 * 4)
				for ti in range(nv2):
					ft[ti * 4] = 1.0
					ft[ti * 4 + 3] = 1.0
				dst_t.append_array(ft)
		if any_c:
			if a2[Mesh.ARRAY_COLOR] is PackedColorArray and (a2[Mesh.ARRAY_COLOR] as PackedColorArray).size() == nv2:
				dst_c.append_array(a2[Mesh.ARRAY_COLOR] as PackedColorArray)
			else:
				var fc := PackedColorArray()
				fc.resize(nv2)
				fc.fill(Color.WHITE)
				dst_c.append_array(fc)
		if a2[Mesh.ARRAY_INDEX] is PackedInt32Array and not (a2[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			var si2: PackedInt32Array = a2[Mesh.ARRAY_INDEX]
			for k in range(si2.size()):
				dst_i[i_pos + k] = si2[k] + v_base
			i_pos += si2.size()
		else:
			for k in range(nv2):
				dst_i[i_pos + k] = k + v_base
			i_pos += nv2
		v_base += nv2
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = dst_v
	if any_n:
		out[Mesh.ARRAY_NORMAL] = dst_n
	if any_uv:
		out[Mesh.ARRAY_TEX_UV] = dst_uv
	if any_uv2:
		out[Mesh.ARRAY_TEX_UV2] = dst_uv2
	if any_t:
		out[Mesh.ARRAY_TANGENT] = dst_t
	if any_c:
		out[Mesh.ARRAY_COLOR] = dst_c
	out[Mesh.ARRAY_INDEX] = dst_i
	return out


static func _is_wall_mural_fam(raw_sfam: String) -> bool:
	var sfam_tail := raw_sfam.get_slice(".", 1) if raw_sfam.contains(".") else raw_sfam
	return sfam_tail.begins_with("xatM_") and not (sfam_tail in [
		"xatM_tri_frieze", "xatM_tri_sunset", "xatM_lotus_xanadu", "xatM_greca_sanjuan",
		"xatM_sprites_band", "xatM_zocalo_guatape", "xatM_zigzag", "xatM_lozenge",
		"xatM_bird", "xatM_deer"
	])


## Merge surfaces within one prototype that resolved to the exact same upgraded Material and flags.
## Zero extra VRAM, 100% visually identical at 0 m, reduces near-chunk MultiMeshes and IndoorSplit work.
static func _merge_proto_surfaces(surfaces: Array) -> Array:
	if surfaces.size() < 2:
		return surfaces
	var groups := {}
	var order: Array = []
	for s_v: Variant in surfaces:
		var s: Dictionary = s_v
		var raw_f := str(s.get("fam", "")) if s.get("fam", null) != null else ""
		var mtag := raw_f if _is_wall_mural_fam(raw_f) else ""
		var arrs: Array = s["arrays"]
		var has_t := arrs.size() > Mesh.ARRAY_TANGENT and arrs[Mesh.ARRAY_TANGENT] is PackedFloat32Array and not (arrs[Mesh.ARRAY_TANGENT] as PackedFloat32Array).is_empty()
		var key := [s.get("material"), bool(s.get("glass", false)), bool(s.get("emissive", false)), bool(s.get("non_structural", false)), mtag, has_t]
		if not groups.has(key):
			groups[key] = []
			order.append(key)
		(groups[key] as Array).append(s)
	if order.size() == surfaces.size():
		return surfaces
	var out: Array = []
	for k: Variant in order:
		var grp: Array = groups[k]
		if grp.size() == 1:
			out.append(grp[0])
			continue
		var arr_list: Array = []
		var tot_tris := 0
		for g_v: Variant in grp:
			var g: Dictionary = g_v
			arr_list.append(g["arrays"])
			tot_tris += int(g.get("tris", 0))
		var first: Dictionary = grp[0]
		var merged := _concat_surface_arrays(arr_list)
		if merged.is_empty():
			continue
		out.append({
			"arrays": merged,
			"surface_index": int(first.get("surface_index", 0)),
			"material": first.get("material"),
			"tris": tot_tris,
			"fam": first.get("fam", null),
			"lib": first.get("lib", null),
			"glass": bool(first.get("glass", false)),
			"emissive": bool(first.get("emissive", false)),
			"non_structural": bool(first.get("non_structural", false)),
			"quantiles": [],
		})
	return out


const LOD_MIN_TRIS := 64   # a surface this small gains nothing from LODs


## a parsed kit's meshes, each scene mesh (ArrayMesh) to its import data (the glTF's ImporterMesh, the arrays on the CPU):
## the surfaces read from there, not back from the rendering server (a GPU readback, and with the rendering on its own
## thread a wait for it: about 100 s of the open world's city build, 2026-12-14; tests/kit_cpu_arrays_test.gd)
static func importer_meshes(state: GLTFState) -> Dictionary:
	var out := {}
	for gm: GLTFMesh in state.get_meshes():
		var im: ImporterMesh = gm.mesh
		if im == null:
			continue
		var am: ArrayMesh = im.get_mesh()   # the scene's own mesh (made once and kept by the ImporterMesh)
		if am != null:
			out[am] = im
	return out


## a kit surface's arrays from its import data (a copy), or read back from the renderer where the import data can't stand in
## for the renderer's copy: no import data, the surfaces not lining up, or the renderer's copy carrying tangents the import
## data lacks (its compressed format always stores them; about 6% of a kit's surfaces). Elsewhere the two differ only by
## the renderer's compression (positions within 1 mm, colours clamped to 0-1), tests/kit_cpu_arrays_test.gd
static func cpu_surface_arrays(msh: Mesh, si: int, im: ImporterMesh) -> Array:
	if im != null and im.get_surface_count() == msh.get_surface_count():
		var a: Array = im.get_surface_arrays(si)
		var has_t: bool = a.size() > Mesh.ARRAY_TANGENT and a[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (a[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() > 0
		if has_t or (int(msh.surface_get_format(si)) & Mesh.ARRAY_FORMAT_TANGENT) == 0:
			return a.duplicate()
	return msh.surface_get_arrays(si)


static func _lods_wanted() -> bool:
	return not OS.get_cmdline_user_args().has("--no-mesh-lods")


func _init(p_kit_dir := "res://data/kits", p_default_kit := "islanders") -> void:
	kit_dir = p_kit_dir.trim_suffix("/")
	default_kit = p_default_kit
	repo_root = ProjectSettings.globalize_path("res://..").trim_suffix("/")
	kits_reg = KratorKits.new()
	var mpath := kit_dir + "/kits-manifest.json"
	if FileAccess.file_exists(mpath):
		var mdata = KData.read_json(mpath)
		if mdata is Dictionary:
			kits_reg.load_manifest(mdata)


func ensure_kit(kit_id: String) -> bool:
	_kit_mx.lock()
	var ok := _ensure_kit_unlocked(kit_id)
	_kit_mx.unlock()
	return ok


func _ensure_kit_unlocked(kit_id: String) -> bool:
	if loaded_kits.has(kit_id):
		return true
	if missing_kits.has(kit_id):
		return false
	var src_dir := kit_dir
	var glb_path := src_dir + "/" + kit_id + ".glb"
	if not FileAccess.file_exists(glb_path):
		for d_v: Variant in extra_kit_dirs:
			var cand := str(d_v).trim_suffix("/")
			if FileAccess.file_exists(cand + "/" + kit_id + ".glb"):
				src_dir = cand
				glb_path = cand + "/" + kit_id + ".glb"
				break
	var meta_path := src_dir + "/" + kit_id + ".glb.json"
	if not FileAccess.file_exists(glb_path):
		missing_kits[kit_id] = true
		return false

	var km := {"_t": Time.get_ticks_usec(), "at": Time.get_ticks_msec()}   # ("at", "end": the engine's clock, ms)
	var meta_doc: Dictionary = {}
	if FileAccess.file_exists(meta_path):
		var md = KData.read_json(meta_path)
		if md is Dictionary:
			meta_doc = md
	_lap(km, "meta_json")

	var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
	var split_on := split_indoor and not OS.get_cmdline_user_args().has("--no-indoor-split")
	var split_kits_on := split_indoor_kits and not OS.get_cmdline_user_args().has("--no-indoor-split-kits")
	var use_kit_cache: bool = not keep_arrays and load_textures and bool(KBC.enabled()) and not OS.get_cmdline_user_args().has("--no-kit-cache")
	var kit_cache_name := ""
	var kit_ck := ""
	if use_kit_cache:
		var pair_ck := _kit_cache_key_pair(KBC, kit_id, glb_path, meta_path, meta_doc.get("prototypes", {}) as Dictionary, split_on, split_kits_on)
		kit_cache_name = str(pair_ck[0])
		kit_ck = str(pair_ck[1])
		if _load_kit_from_cache(KBC, kit_id, kit_cache_name, kit_ck, km):
			return true

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if not only_protos.is_empty():
		# the preflight (krator/gltf_keep_ext.gd) skips decoding every proto nobody asked for
		_ensure_keep_ext()
		state.set_additional_data(&"krator_keep_nodes", _wanted_node_names(kit_id, meta_doc.get("prototypes", {}) as Dictionary))
	var err := doc.append_from_file(glb_path, state)
	_lap(km, "gltf_parse")
	if err != OK:
		missing_kits[kit_id] = true
		return false
	var ks: Variant = state.get_additional_data(&"krator_keep_stats")
	if ks is Dictionary:
		prune_stats[kit_id + "#parse"] = ks
	if not only_protos.is_empty():
		_prune_unused_protos(state, kit_id, meta_doc.get("prototypes", {}) as Dictionary)
	_lap(km, "prune")
	var scene: Node = doc.generate_scene(state)
	_lap(km, "generate_scene")

	# Upgrade library & vertex-colored materials from the kit's pack.json chain
	var tex_rel := str(meta_doc.get("texDir", ""))
	var kmat_report := {}
	if load_textures:
		var tex_dirs := _resolve_tex_dirs(kit_id, tex_rel)
		kmat_report = _upgrade_kit_scene_materials(scene, state, tex_dirs, repo_root, kit_id, _shared_mat_cache)
		kit_fams[kit_id] = kmat_report.get("_fams", {})
		kmat_report.erase("_fams")
		for mk in ["ms_prefetch", "ms_make", "ms_apply", "ms_winds", "ms_set", "ms_twosided", "ms_basemat", "ms_imp", "ms_get"]:
			km["materials." + mk.substr(3)] = kmat_report.get(mk, 0)
	_lap(km, "materials")

	var proto_table: Dictionary = meta_doc.get("prototypes", {})
	# the surfaces' arrays from the import data (a copy each: the import data's own arrays are shared), not read back from
	# the renderer; --kit-gpu-arrays reads them back as before (the A/B)
	var imp := {} if OS.get_cmdline_user_args().has("--kit-gpu-arrays") else importer_meshes(state)
	_lap(km, "importer_meshes")
	var us_arr := 0
	var us_crease := 0
	var us_uv := 0
	var us_find := 0
	var indexed := 0
	var new_pids: Array = []
	var us_split := 0
	var n_split := 0
	var to_split: Array = []
	for pkey in proto_table:
		if not only_protos.is_empty() and not only_protos.has(kit_id + ":" + str(pkey)):
			continue
		var pmeta: Dictionary = proto_table[pkey]
		var node_name := str(pmeta.get("node", ""))
		var tf := Time.get_ticks_usec()
		var pnode := scene.find_child(node_name.validate_node_name(), true, false)
		if pnode == null:
			pnode = scene.find_child(node_name, true, false)
		us_find += Time.get_ticks_usec() - tf
		if pnode == null:
			continue
		var surfaces := []
		var surf_summaries: Array = pmeta.get("surfaces", [])
		var s_idx := 0
		for child in pnode.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
				var mi := child as MeshInstance3D
				var msh := mi.mesh
				for si in msh.get_surface_count():
					var s_meta: Dictionary = surf_summaries[s_idx] if s_idx < surf_summaries.size() else {}
					# Skip showcase-only lighthouse 140 m beam cones and Ortakoy's showcase-only fake water box in world scenes
					if (str(pkey).begins_with("xa_lighthouse#") and msh.get_aabb().get_longest_axis_size() > 80.0) \
							or (str(pkey).begins_with("xa_temple_ortakoy#") and str(s_meta.get("fam", "")) == "xWater"):
						s_idx += 1
						continue
					var mat := msh.surface_get_material(si)
					if mi.material_override != null:
						mat = mi.material_override
					var ta := Time.get_ticks_usec()
					var arrays := cpu_surface_arrays(msh, si, imp.get(msh, null))
					us_arr += Time.get_ticks_usec() - ta
					# Synthesize 1:1 world-metre planar UVs for UV-less merged kit surfaces (e.g. `beast-riders` hipRoof shingle/thatch slopes)
					if arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array and (not (arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array) or (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).is_empty()):
						var tu := Time.get_ticks_usec()
						var v_arr: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
						var n_arr: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
						var tm := Vector2(2.0, 2.0)
						if mat is ShaderMaterial:
							var tmv: Variant = (mat as ShaderMaterial).get_shader_parameter("tile_m")
							if tmv is Vector2 and (tmv as Vector2).x > 0.05 and (tmv as Vector2).y > 0.05:
								tm = tmv as Vector2
							mat = KratorKmat.twosided(mat)
						var syn_uv := PackedVector2Array()
						syn_uv.resize(v_arr.size())
						for uvi: int in range(v_arr.size()):
							var vp: Vector3 = v_arr[uvi]
							var vn: Vector3 = n_arr[uvi].abs() if uvi < n_arr.size() else Vector3.UP
							if vn.y >= vn.x and vn.y >= vn.z:
								syn_uv[uvi] = Vector2(vp.x / tm.x, vp.z / tm.y)
							elif vn.x >= vn.z:
								syn_uv[uvi] = Vector2(vp.z / tm.x, -vp.y / tm.y)
							else:
								syn_uv[uvi] = Vector2(vp.x / tm.x, -vp.y / tm.y)
						arrays[Mesh.ARRAY_TEX_UV] = syn_uv
						us_uv += Time.get_ticks_usec() - tu
					if mat is ShaderMaterial and (mat as ShaderMaterial).has_meta("srgb_vcol") and arrays[Mesh.ARRAY_COLOR] is PackedColorArray:
						var cols: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
						for ci in cols.size():
							cols[ci] = cols[ci].srgb_to_linear()
						arrays[Mesh.ARRAY_COLOR] = cols
					var skip_bevel := bool(s_meta.get("glass", false)) or bool(s_meta.get("emissive", false))
					if not skip_bevel and mat is ShaderMaterial and KratorKmat.is_lib((mat as ShaderMaterial).shader) and (mat as ShaderMaterial).shader != KratorKmat.LIB_CUTOUT:
						var tc := Time.get_ticks_usec()
						KratorKmat.bake_crease_uv2(arrays)
						us_crease += Time.get_ticks_usec() - tc
					var idx_arr: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
					var tri_cnt := int(idx_arr.size() / 3) if idx_arr.size() > 0 else int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
					surfaces.append({
						"arrays": arrays,
						"surface_index": si,
						"material": mat,
						"tris": tri_cnt,
						"fam": s_meta.get("fam", null),
						"lib": s_meta.get("lib", null),
						"glass": bool(s_meta.get("glass", false)),
						"emissive": bool(s_meta.get("emissive", false)),
						"non_structural": bool(s_meta.get("nonStructural", false)),
						"quantiles": s_meta.get("quantiles", [])
					})
					s_idx += 1
		if not surfaces.is_empty():
			if not keep_arrays and _hlod_wanted():
				surfaces = _merge_proto_surfaces(surfaces)
			# THE INDOOR LAYERS: a piece that records its enclosed rooms has each surface cut into the faces that look into a
			# room and those that look out (glass and glow are drawn whole on both layers)
			# (made when a plan first lays the piece, _indoor_split, so a kit's pieces no town lays cost nothing; now when the
			# arrays are about to be dropped)
			var open_compound := str(pmeta.get("key", "")) in ["xa_fort_march", "xa_fort_watch", "xa_fort_beacon", "xa_fort_gate", "xa_tempest_outer", "xa_tempest_inner"]
			if not open_compound:
				var ib_v: Variant = (pmeta.get("lighting", {}) as Dictionary).get("interiorBox", [])
				if ib_v is Array and (ib_v as Array).size() >= 6:
					var ib: Array = ib_v
					if (float(ib[3]) - float(ib[0])) > 60.0 or (float(ib[5]) - float(ib[2])) > 60.0:
						open_compound = true
			var proto_aabb := _proto_bounds(surfaces, pmeta)
			var extra_rooms := _xa_extra_rooms(str(pkey)) if (split_on and not open_compound and (pmeta.get("rooms", []) as Array).is_empty()) else []
			var ictx: Dictionary = IndoorSplit.plan(pmeta, split_kits_on, extra_rooms) if (split_on and not open_compound) else {}
			var P_new := {"surfaces": surfaces, "meta": pmeta, "aabb": proto_aabb, "indoor": not ictx.is_empty(),
				"indoor_rooms": ictx.get("rooms", PackedFloat32Array())}
			if not ictx.is_empty():
				P_new["indoor_ctx"] = ictx
				n_split += 1
				if not keep_arrays:
					to_split.append(P_new)
			protos[kit_id + ":" + str(pkey)] = P_new
			new_pids.append(kit_id + ":" + str(pkey))
			indexed += 1

	# the pieces' cuts, all at once across the worker pool (_indoor_split_all)
	us_split = _indoor_split_all(to_split)
	_lap(km, "surfaces")
	km["surfaces.get_arrays"] = us_arr / 1000
	km["surfaces.crease_bake"] = us_crease / 1000
	km["surfaces.synth_uv"] = us_uv / 1000
	km["surfaces.find_child"] = us_find / 1000
	km["surfaces.indoor_split"] = us_split / 1000
	km["indoor_split_protos"] = n_split
	scene.free()
	_lap(km, "scene_free")
	# arrays-dropping cities: each surface onto the GPU now (after the parsed scene's own meshes are gone, so the two
	# never coexist), then its CPU-side copy released
	if not keep_arrays:
		var want_hlod := _hlod_wanted()
		for np_v: Variant in new_pids:
			for s_d: Variant in ((protos[np_v] as Dictionary)["surfaces"] as Array):
				var sd: Dictionary = s_d
				if sd.has("indoor"):
					# a cut surface draws as its outdoor ("ex"), windowed indoor ("in") and windowless indoor ("blind") parts;
					# far HLOD keeps only exterior faces ("ex")
					var ind: Dictionary = sd["indoor"]
					for part: String in ["ex", "in", "blind"]:
						if ind.has(part) and not (ind[part] as Array).is_empty():
							var part_hlod := want_hlod and part == "ex"
							_surface_mesh(sd, mesh_lods and _lods_wanted(), part, part_hlod)
							if part_hlod and sd.has("_hlod_ex"):
								sd["_hlod"] = sd["_hlod_ex"]
								sd.erase("_hlod_ex")
						ind[part] = []
				else:
					_surface_mesh(sd, mesh_lods and _lods_wanted(), "", want_hlod)
					if want_hlod and sd.has("_hlod_"):
						sd["_hlod"] = sd["_hlod_"]
						sd.erase("_hlod_")
				sd["arrays"] = []
	_lap(km, "gpu_meshes")
	loaded_kits[kit_id] = {"kitId": kit_id, "prototypes": indexed, "kmat": kmat_report}
	if use_kit_cache and kit_ck != "" and not KWorkers.cancelled():
		_save_kit_to_cache(KBC, kit_id, kit_cache_name, kit_ck, new_pids)
		_lap(km, "cache_save")
	km.erase("_t")
	km["end"] = Time.get_ticks_msec()
	km["protos"] = indexed
	kit_ms[kit_id] = km
	if OS.get_cmdline_user_args().has("--kit-prof"):   # where each kit's load went (the thread-model hunt, 2026-12-14)
		print("kit-prof %s %s" % [kit_id, JSON.stringify(km)])
	return true


func _kit_cache_key_pair(KBC: GDScript, kit_id: String, glb_path: String, meta_path: String, proto_table: Dictionary,
		split_on: bool, split_kits_on: bool) -> Array:
	var want_list := PackedStringArray()
	if only_protos.is_empty():
		want_list.append("*")
	else:
		for pkey in proto_table:
			if only_protos.has(kit_id + ":" + str(pkey)):
				want_list.append(str(pkey))
		want_list.sort()
	var want_str := "|".join(want_list)
	var scope_tag := "all" if only_protos.is_empty() else want_str.md5_text().left(8)
	var cname := "mk_kit_v2_%s_%s" % [kit_id.validate_node_name(), scope_tag]
	var has_meta_f := FileAccess.file_exists(meta_path)
	var ck: String = KBC.key([
		"mk_kit_v2", kit_id, glb_path,
		FileAccess.get_size(glb_path), FileAccess.get_modified_time(glb_path),
		FileAccess.get_size(meta_path) if has_meta_f else 0,
		FileAccess.get_modified_time(meta_path) if has_meta_f else 0,
		want_str, KratorKmat.vram_mode(),
		str(mesh_lods and _lods_wanted()), str(_hlod_wanted()),
		str(split_on), str(split_kits_on),
		str(OS.get_cmdline_user_args().has("--no-room-cull")),
	], ["res://krator/multikit_city.gd", "res://krator/indoor_split.gd", "res://krator/kmat.gd", "res://shaders/library_body.gdshaderinc"])
	return [cname, ck]


static func _encode_kit_tex(t: Texture2D, tex_jobs: Array, seen_jobs: Dictionary) -> Variant:
	if t == null:
		return null
	if t.has_meta("_kmat_src"):
		var src: Array = t.get_meta("_kmat_src")
		if src.size() >= 2:
			var sk := str(src[0]) + "|" + str(src[1])
			if not seen_jobs.has(sk):
				seen_jobs[sk] = true
				tex_jobs.append([str(src[0]), str(src[1])])
			return {"_ktex": [str(src[0]), str(src[1])]}
	if t.resource_path != "":
		return {"_rpath": t.resource_path}
	var img := t.get_image()
	return {"_img": img} if img != null else null


static func _decode_kit_tex(v: Variant) -> Texture2D:
	if v == null or not (v is Dictionary):
		return null
	var d: Dictionary = v
	if d.has("_ktex"):
		var src: Array = d["_ktex"]
		if src.size() >= 2:
			return KratorKmat._tex(str(src[0]), {}, str(src[1]))
	if d.has("_rpath"):
		var rp := str(d["_rpath"])
		if rp != "" and ResourceLoader.exists(rp):
			return ResourceLoader.load(rp) as Texture2D
	if d.has("_img") and d["_img"] is Image:
		return ImageTexture.create_from_image(d["_img"] as Image)
	return null


static func _encode_kit_mat(m: Material, tex_jobs: Array, seen_jobs: Dictionary) -> Dictionary:
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		var spath := sm.shader.resource_path if sm.shader != null else ""
		var params := {}
		if sm.shader != null:
			for pr: Dictionary in RenderingServer.get_shader_parameter_list(sm.shader.get_rid()):
				var pn := str(pr.get("name", ""))
				if pn == "":
					continue
				var pv: Variant = sm.get_shader_parameter(pn)
				if pv == null:
					continue
				if pv is Texture2D:
					var et: Variant = _encode_kit_tex(pv as Texture2D, tex_jobs, seen_jobs)
					if et != null:
						params[pn] = et
				elif not (pv is Object):
					params[pn] = pv
		var pkeys: Array = params.keys()
		pkeys.sort()
		var sig := PackedStringArray([spath, "1" if sm.has_meta("srgb_vcol") else "0"])
		for pk_v: Variant in pkeys:
			sig.append(str(pk_v) + "=" + str(params[pk_v]))
		return {
			"kind": "shader",
			"shader": spath,
			"params": params,
			"srgb_vcol": sm.has_meta("srgb_vcol"),
			"ckey": "mkc|" + ("|".join(sig)).md5_text(),
		}
	if m is BaseMaterial3D:
		var bm := m as BaseMaterial3D
		return {
			"kind": "std",
			"albedo_color": bm.albedo_color,
			"albedo_tex": _encode_kit_tex(bm.albedo_texture, tex_jobs, seen_jobs),
			"normal_on": bm.normal_enabled,
			"normal_scale": bm.normal_scale,
			"normal_tex": _encode_kit_tex(bm.normal_texture, tex_jobs, seen_jobs) if bm.normal_enabled else null,
			"rough": bm.roughness,
			"rough_tex": _encode_kit_tex(bm.roughness_texture, tex_jobs, seen_jobs),
			"metal": bm.metallic,
			"spec": bm.metallic_specular,
			"cull": int(bm.cull_mode),
			"shade": int(bm.shading_mode),
			"trans": int(bm.transparency),
			"depth": int(bm.depth_draw_mode),
			"vcol": bm.vertex_color_use_as_albedo,
			"vsrgb": bm.vertex_color_is_srgb,
			"uv_sc": bm.uv1_scale,
			"uv_of": bm.uv1_offset,
			"em_on": bm.emission_enabled,
			"em_col": bm.emission,
			"em_mul": bm.emission_energy_multiplier,
			"em_same_albedo": bm.emission_enabled and bm.emission_texture != null and bm.emission_texture == bm.albedo_texture,
			"glass_rim": bm.next_pass != null,
		}
	return {"kind": "none"}


static func _decode_kit_mat(spec: Dictionary, mat_cache: Dictionary) -> Material:
	var kind := str(spec.get("kind", "none"))
	if kind == "shader":
		var ckey := str(spec.get("ckey", ""))
		if ckey != "" and mat_cache.has(ckey):
			return mat_cache[ckey]
		var spath := str(spec.get("shader", ""))
		if spath == "" or not ResourceLoader.exists(spath):
			return null
		var sm := ShaderMaterial.new()
		sm.shader = ResourceLoader.load(spath) as Shader
		var params: Dictionary = spec.get("params", {})
		for pn_v: Variant in params.keys():
			var pn := str(pn_v)
			var pv: Variant = params[pn_v]
			if pv is Dictionary and ((pv as Dictionary).has("_ktex") or (pv as Dictionary).has("_rpath") or (pv as Dictionary).has("_img")):
				var tx := _decode_kit_tex(pv)
				if tx != null:
					sm.set_shader_parameter(pn, tx)
			else:
				sm.set_shader_parameter(pn, pv)
		if bool(spec.get("srgb_vcol", false)):
			sm.set_meta("srgb_vcol", true)
		if ckey != "":
			mat_cache[ckey] = sm
		return sm
	if kind == "std":
		var bm := StandardMaterial3D.new()
		bm.albedo_color = spec.get("albedo_color", Color.WHITE)
		bm.albedo_texture = _decode_kit_tex(spec.get("albedo_tex", null))
		bm.normal_enabled = bool(spec.get("normal_on", false))
		bm.normal_scale = float(spec.get("normal_scale", 1.0))
		if bm.normal_enabled:
			bm.normal_texture = _decode_kit_tex(spec.get("normal_tex", null))
		bm.roughness = float(spec.get("rough", 0.85))
		bm.roughness_texture = _decode_kit_tex(spec.get("rough_tex", null))
		bm.metallic = float(spec.get("metal", 0.0))
		bm.metallic_specular = float(spec.get("spec", 0.5))
		bm.cull_mode = int(spec.get("cull", BaseMaterial3D.CULL_BACK)) as BaseMaterial3D.CullMode
		bm.shading_mode = int(spec.get("shade", BaseMaterial3D.SHADING_MODE_PER_PIXEL)) as BaseMaterial3D.ShadingMode
		bm.transparency = int(spec.get("trans", BaseMaterial3D.TRANSPARENCY_DISABLED)) as BaseMaterial3D.Transparency
		bm.depth_draw_mode = int(spec.get("depth", BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY)) as BaseMaterial3D.DepthDrawMode
		bm.vertex_color_use_as_albedo = bool(spec.get("vcol", false))
		bm.vertex_color_is_srgb = bool(spec.get("vsrgb", false))
		bm.uv1_scale = spec.get("uv_sc", Vector3.ONE)
		bm.uv1_offset = spec.get("uv_of", Vector3.ZERO)
		bm.emission_enabled = bool(spec.get("em_on", false))
		bm.emission = spec.get("em_col", Color.BLACK)
		bm.emission_energy_multiplier = float(spec.get("em_mul", 1.0))
		if bool(spec.get("em_same_albedo", false)):
			bm.emission_texture = bm.albedo_texture
		if bool(spec.get("glass_rim", false)):
			bm.next_pass = KDoor.glass_rim()
		return bm
	return null


func _save_kit_to_cache(KBC: GDScript, kit_id: String, cname: String, ck: String, new_pids: Array) -> void:
	var mat_to_idx := {}
	var mat_specs: Array = []
	var tex_jobs: Array = []
	var seen_jobs := {}
	var restore_meshes: Array = []
	var c_protos := {}
	for pid_v: Variant in new_pids:
		var pid := str(pid_v)
		if not protos.has(pid):
			continue
		var P: Dictionary = protos[pid]
		var c_surfs: Array = []
		for sd_v: Variant in (P["surfaces"] as Array):
			var sd: Dictionary = sd_v
			var sc := sd.duplicate()
			sc["arrays"] = []
			var m: Material = sd.get("material", null)
			var midx := -1
			if m != null:
				if mat_to_idx.has(m):
					midx = int(mat_to_idx[m])
				else:
					midx = mat_specs.size()
					mat_to_idx[m] = midx
					mat_specs.append(_encode_kit_mat(m, tex_jobs, seen_jobs))
			sc.erase("material")
			sc["_mat_idx"] = midx
			for smk: String in ["_sm_", "_sm_ex", "_sm_in", "_sm_blind"]:
				var am := sc.get(smk, null) as ArrayMesh
				if am != null and am.get_surface_count() > 0:
					var old_m := am.surface_get_material(0)
					if old_m != null:
						restore_meshes.append([am, old_m])
						am.surface_set_material(0, null)
			c_surfs.append(sc)
		c_protos[pid] = {
			"surfaces": c_surfs,
			"meta": P.get("meta", {}),
			"aabb": P.get("aabb", AABB()),
			"indoor": bool(P.get("indoor", false)),
			"indoor_rooms": P.get("indoor_rooms", PackedFloat32Array()),
		}
	var res := Resource.new()
	res.set_meta("d", {
		"kit_id": kit_id,
		"protos": c_protos,
		"mat_specs": mat_specs,
		"tex_jobs": tex_jobs,
		"kit_fams": kit_fams.get(kit_id, {}),
		"loaded_entry": loaded_kits.get(kit_id, {}),
	})
	KBC.save_entry(cname, ck, res)
	for pair_m: Array in restore_meshes:
		(pair_m[0] as ArrayMesh).surface_set_material(0, pair_m[1] as Material)


func _load_kit_from_cache(KBC: GDScript, kit_id: String, cname: String, ck: String, km: Dictionary) -> bool:
	var res: Resource = KBC.load_entry(cname, ck)
	if res == null or not res.has_meta("d"):
		return false
	var d: Variant = res.get_meta("d")
	if not (d is Dictionary):
		return false
	var dd: Dictionary = d
	if not (dd.get("protos") is Dictionary) or not (dd.get("mat_specs") is Array):
		return false
	_lap(km, "cache_read")
	var tex_jobs: Array = dd.get("tex_jobs", [])
	if load_textures and not tex_jobs.is_empty():
		KratorKmat.prefetch(tex_jobs)
	_lap(km, "cache_prefetch")
	var mat_specs: Array = dd["mat_specs"]
	var mats: Array = []
	mats.resize(mat_specs.size())
	for mi in mat_specs.size():
		mats[mi] = _decode_kit_mat(mat_specs[mi] as Dictionary, _shared_mat_cache)
	var c_protos: Dictionary = dd["protos"]
	for pid_v: Variant in c_protos.keys():
		var pid := str(pid_v)
		var P: Dictionary = c_protos[pid_v]
		for sd_v: Variant in (P["surfaces"] as Array):
			var sd: Dictionary = sd_v
			var midx := int(sd.get("_mat_idx", -1))
			var mat: Material = mats[midx] if (midx >= 0 and midx < mats.size()) else null
			sd["material"] = mat
			sd.erase("_mat_idx")
			sd["arrays"] = []
			for smk: String in ["_sm_", "_sm_ex", "_sm_in", "_sm_blind"]:
				var am := sd.get(smk, null) as ArrayMesh
				if am != null and am.get_surface_count() > 0 and mat != null:
					am.surface_set_material(0, mat)
		protos[pid] = P
	kit_fams[kit_id] = dd.get("kit_fams", {})
	var lentry: Dictionary = dd.get("loaded_entry", {"kitId": kit_id, "prototypes": c_protos.size(), "kmat": {}})
	loaded_kits[kit_id] = lentry
	_lap(km, "cache_bind")
	km.erase("_t")
	km["end"] = Time.get_ticks_msec()
	km["protos"] = c_protos.size()
	km["cached"] = true
	kit_ms[kit_id] = km
	if OS.get_cmdline_user_args().has("--kit-prof"):
		print("kit-prof %s (cached) %s" % [kit_id, JSON.stringify(km)])
	return true


## ensure_kit's phase timer: the ms since the last lap under `name`
static func _lap(km: Dictionary, name: String) -> void:
	var t := Time.get_ticks_usec()
	km[name] = int(km.get(name, 0)) + (t - int(km["_t"])) / 1000
	km["_t"] = t


## the proto node names of the protos asked for in one kit (only_protos), for the parse preflight and the scene prune
func _wanted_node_names(kit_id: String, proto_table: Dictionary) -> Dictionary:
	var want := {}
	for pkey in proto_table:
		if only_protos.has(kit_id + ":" + str(pkey)):
			var nn := str((proto_table[pkey] as Dictionary).get("node", ""))
			want[nn] = true
			want[nn.validate_node_name()] = true
	return want


## THE INDOOR LAYERS: a piece's surfaces cut by side (krator/indoor_split.gd), once; glass and glow stay whole on both
## layers. Returns the microseconds it took (0 when done already)
func _indoor_split(P: Dictionary) -> int:
	var us := _indoor_cut(P)
	indoor_split_us += us
	return us


## THE CUTS IN PARALLEL (2026-12-21: "greater xanadu buildings take a remarkably long time to fully load"): the shared city's
## first warm spent about 43 s of its 83 s cutting the pieces one after another on one worker (xanadu.glb alone 17 s). Each
## piece's cut is its own (IndoorSplit is static, on that piece's arrays only), so a kit's pieces are cut as one group task
## across the pool. Returns the wall-clock microseconds; indoor_split_us still sums each piece's own time.
## --serial-indoor-split cuts them one by one as before (the A/B)
## HALF THE POOL, NOT ALL OF IT (2026-12-24): the renderer culls and sorts each frame with tasks in this same pool, and the
## main thread waits for them. With a task on every thread a frame stood still for as long as the kit's cut took (2.8 s in
## xanadu.glb's 3.3 s, 1.3 of 1.5 in xanadu-atitlan's, 0.9 of 1.3 in qiblai's)
func _indoor_split_all(Ps: Array) -> int:
	if Ps.is_empty():
		return 0
	var ts := Time.get_ticks_usec()
	if Ps.size() < 4 or OS.get_cmdline_user_args().has("--serial-indoor-split"):
		for P_v: Variant in Ps:
			_indoor_split(P_v as Dictionary)
		return Time.get_ticks_usec() - ts
	var gid := WorkerThreadPool.add_group_task(_indoor_cut_at.bind(Ps), Ps.size(), maxi(2, OS.get_processor_count() / 2), true, "indoor split")
	WorkerThreadPool.wait_for_group_task_completion(gid)
	for P_v: Variant in Ps:
		indoor_split_us += int((P_v as Dictionary).get("_cut_us", 0))
		(P_v as Dictionary).erase("_cut_us")
	return Time.get_ticks_usec() - ts


## one piece of the group (its time kept on it: the pool's threads never touch indoor_split_us)
func _indoor_cut_at(i: int, Ps: Array) -> void:
	var P: Dictionary = Ps[i]
	P["_cut_us"] = _indoor_cut(P)


## a piece's cut, touching that piece alone. The microseconds it took (0 when done already)
func _indoor_cut(P: Dictionary) -> int:
	if not P.has("indoor_ctx"):
		return 0
	var ts := Time.get_ticks_usec()
	var ictx: Dictionary = P["indoor_ctx"]
	P.erase("indoor_ctx")
	var surfaces: Array = P["surfaces"]
	var all_arr: Array = []
	var glass_arr: Array = []
	for s_a: Variant in surfaces:
		var sa_d: Dictionary = s_a
		all_arr.append(sa_d["arrays"])
		if bool(sa_d.get("glass", false)):
			glass_arr.append(sa_d["arrays"])
	IndoorSplit.prepare(ictx, all_arr, glass_arr)
	for s_b: Variant in surfaces:
		var sd: Dictionary = s_b
		if bool(sd["glass"]) or bool(sd["emissive"]) or not (sd["arrays"] is Array) or (sd["arrays"] as Array).is_empty():
			continue
		var sp: Dictionary = IndoorSplit.split(ictx, sd["arrays"])
		sd["indoor"] = {
			"in": sp["in"], "ex": sp["ex"], "blind": sp.get("blind", []),
			"n_in": sp["n_in"], "n_ex": sp["n_ex"], "n_blind": int(sp.get("n_blind", 0)),
			"cut": sp["cut"]
		}
	return Time.get_ticks_usec() - ts


static var _keep_ext: GLTFDocumentExtension = null
static var _keep_mutex := Mutex.new()


## the parse preflight registered once (the first city to load with only_protos; call from the main thread first when
## possible: xs_lake_town_build.gd set_shared_city does)
static func _ensure_keep_ext() -> void:
	_keep_mutex.lock()
	if _keep_ext == null:
		_keep_ext = load("res://krator/gltf_keep_ext.gd").new()
		GLTFDocument.register_gltf_document_extension(_keep_ext)
	_keep_mutex.unlock()


## only_protos set: drop every proto subtree nobody asked for from the parsed glTF before generate_scene(), so the engine
## builds GPU meshes (and runs the material upgrade and crease bake) only for the protos used. The packs are one root node
## with a child per proto (tools/kit_pack.py): xanadu.glb holds 9,220 meshes of which a settlement uses a few hundred, and
## generating the whole scene spiked RAM and VRAM by gigabytes per parse (perf pass 2026-12-11)
func _prune_unused_protos(state: GLTFState, kit_id: String, proto_table: Dictionary) -> void:
	var want := {}
	for pkey in proto_table:
		if only_protos.has(kit_id + ":" + str(pkey)):
			var nn := str((proto_table[pkey] as Dictionary).get("node", ""))
			want[nn] = true
			want[nn.validate_node_name()] = true
	if want.is_empty():
		return
	var nodes: Array = state.get_nodes()
	var kept := 0
	var dropped := 0
	for r: int in state.root_nodes:
		if r < 0 or r >= nodes.size():
			continue
		var rn := nodes[r] as GLTFNode
		var all_ch: PackedInt32Array = rn.children
		var keep := PackedInt32Array()
		for ci: int in all_ch:
			var cn := nodes[ci] as GLTFNode
			var nm := str(cn.resource_name)
			var on := str(cn.get("original_name")) if cn.get("original_name") != null else nm
			if want.has(nm) or want.has(on) or want.has(nm.validate_node_name()):
				keep.append(ci)
		if keep.is_empty():
			continue   # names did not match (an older pack layout): generate it whole rather than nothing
		kept += keep.size()
		dropped += all_ch.size() - keep.size()
		rn.children = keep
	if kept > 0:
		prune_stats[kit_id] = {"kept": kept, "dropped": dropped}


# kits whose exported UVs are not in metres (their texture would stretch along a member): their textured surfaces are
# mapped triplanar in world metres at the family's tile size instead of by their UVs
const KIT_TRIPLANAR := ["voth-colony"]
# families whose meshes carry 0 to 1 UVs at any size (Dalab's awnings: one tile over 25 m), laid in metres instead
const FAM_TRIPLANAR := ["dHide"]

const KIT_TEX_FALLBACKS := {
	# the Voth colonies draw in the Voth catalog's families (vcTimber, vcTile, vcPalm ...); triplanar (KIT_TRIPLANAR)
	"voth-colony": ["settlements/voth/catalog/tex", "settlements/voth/tex"],
	"marr": ["kits/marr/dist/tex", "kits/marr/tex", "settlements/iziz/tex"],
	"pylon": ["kits/pylon/tex", "settlements/iziz/tex"],
	"talia": ["kits/talia/tex", "settlements/iziz/tex"],
	"dilihan": ["settlements/dalab/tex", "settlements/jimjam/tex", "settlements/iziz/tex"],
	"qiblai": ["kits/qiblai/tex", "kits/xanadu/tex", "settlements/iziz/tex"],
	"xanadu": ["kits/xanadu/tex", "settlements/iziz/tex"],
	"xanadu-scrap": ["kits/xanadu/tex", "settlements/iziz/tex", "kits/post-apoc/tex", "kits/catalog/tex"],
	"arcoforte": ["kits/ancients/tex", "settlements/noahs-regret/tex", "settlements/iziz/tex"],
	"ancients": ["kits/ancients/tex", "kits/metropolis/tex", "settlements/noahs-regret/tex"],
	"metropolis": ["kits/metropolis/tex", "kits/ancients/tex"],
	"kimr": ["kits/coyote/tex", "kits/dasri/tex", "settlements/iziz/tex", "kits/catalog/tex"],
	"warden-cliff": ["kits/warden-cliff/tex", "kits/coyote/tex", "kits/dasri/tex", "settlements/iziz/tex", "kits/catalog/tex"],
	"lizardmen": ["kits/lizardmen/tex", "settlements/gila/tex", "settlements/iziz/tex"],
	"hykkousoi": ["settlements/ys/tex", "settlements/iziz/tex"],
	"voth": ["kits/catalog/tex", "settlements/voth/tex", "settlements/voth/catalog/tex"],
	"voth-scrap": ["settlements/voth/catalog/tex", "kits/catalog/tex", "settlements/voth/tex", "kits/post-apoc/tex"],
	"beast-riders": ["kits/beast-riders/tex", "kits/catalog/tex"],
	"korona": ["kits/korona/tex", "kits/catalog/tex"],
	"highlands-republican": ["kits/highlands/tex", "settlements/iziz/tex"],
	"highlands-rustic": ["kits/highlands/tex", "settlements/iziz/tex"],
	"painted-men": ["kits/painted-men/tex", "kits/highlands/tex", "settlements/iziz/tex"],
	# the highland bands and frontier draw in the north-basin families (MAT.rv*/hf*, the pages' 'northbasin' pack)
	"highlands-frontier": ["kits/north-basin/tex", "kits/highlands/tex"],
	"highland-reivers": ["kits/north-basin/tex", "kits/highlands/tex"],
	"lake-pirates": ["kits/north-basin/tex", "kits/highlands/tex", "kits/highlands/lake-pirates/tex"],
	"dilihan-frontier": ["settlements/jimjam/tex", "kits/north-basin/tex"],
	"yuni-frontier": ["settlements/yuni/tex", "kits/north-basin/tex"],
	"glass-eaters": ["settlements/yuni/tex", "kits/north-basin/tex"],
	# each list below starts with the kit's own pack, so a family it already matched keeps that match; the rest fill gaps
	"iziz-vernacular": ["settlements/iziz/tex", "kits/iziz-vernacular/desert/tex"],
	"port": ["kits/port/tex", "kits/post-apoc/tex", "kits/hullfall/tex", "kits/metropolis/tex", "kits/catalog/tex"],
	"post-apoc": ["kits/post-apoc/tex", "kits/catalog/tex"],
	"islanders": ["kits/islanders/tex", "kits/catalog/tex"],
	"tungang": ["kits/tungang/tex", "kits/coyote/tex"],
	# the band packs cut from a parent kit's bundle draw in the parent's families
	"fellbands": ["kits/tungang/tex", "kits/coyote/tex"],
	"xanadu-bandits": ["kits/xanadu/tex", "settlements/iziz/tex"],
	"shore-kin": ["kits/shore-kin/tex", "kits/ria/tex", "kits/eternian/tex", "kits/hueru-kuran/tex"],
	"timpar-kuran": ["kits/timpar-kuran/tex", "kits/hueru-kuran/tex", "kits/hayrant/tex"],
	"hush-kin": ["kits/hush-kin/tex", "kits/dzagh-vardzi/tex", "kits/eternian/tex"],
	"jimjam": ["settlements/jimjam/tex", "settlements/iziz/tex", "kits/ancients/tex"],
	"dalab": ["settlements/dalab/tex", "settlements/highlands/tex", "settlements/iziz/tex", "biomes/twins/tex", "kits/hayrant/tex"],
	"reedlake": ["settlements/reedlake/tex", "settlements/highlands/tex", "settlements/iziz/tex", "kits/construction/tex", "kits/north-basin/tex"],
	"screamers": ["settlements/screamers/tex", "kits/ancients/tex", "kits/post-apoc/tex"],
	"noahs-regret": ["settlements/noahs-regret/tex", "kits/ancients/tex", "kits/post-apoc/tex"],
	"shade": ["settlements/shade/tex", "kits/desert-nomads/tex", "kits/dasri/tex"],
	"skywatch": ["settlements/jimjam/tex", "settlements/highlands/tex", "settlements/iziz/tex", "kits/ancients/tex"],
	"iziz-capital": ["settlements/iziz/tex", "kits/iziz-vernacular/tex", "kits/ancients/tex", "settlements/highlands/tex"],
	"flashing-eye": ["settlements/flashing-eye/tex", "kits/qiblai/tex", "settlements/xanadu/tex"],
	"azure-dream": ["kits/qiblai/tex", "settlements/xanadu/tex", "settlements/iziz/tex"],
	"viridian": ["kits/qiblai/tex", "settlements/xanadu/tex", "settlements/iziz/tex"],
	"opal-ford": ["kits/qiblai/tex", "settlements/xanadu/tex", "settlements/iziz/tex"],
	"thalaba": ["settlements/thalaba/tex", "kits/xanadu/tex", "settlements/xanadu/tex", "settlements/dalab/tex", "settlements/iziz/tex"],
	"marches": ["settlements/xanadu/tex", "settlements/iziz/tex"],
	"tempest": ["kits/qiblai/tex", "settlements/xanadu/tex", "settlements/iziz/tex"],
	"gila": ["settlements/gila/tex", "kits/lizardmen/tex"],
	"girder": ["settlements/girder/tex", "kits/beast-riders/tex", "kits/catalog/tex"],
	"mavs-refuge": ["settlements/mavs-refuge/tex", "settlements/girder/tex", "kits/beast-riders/tex", "kits/catalog/tex"],
	"longsong": ["settlements/longsong/tex", "settlements/xanadu/tex", "settlements/iziz/tex"],
	"dilihan-landmarks": ["settlements/jimjam/tex", "settlements/iziz/tex", "kits/iziz-vernacular/tex", "settlements/ys/tex"],
	"ys-landmarks": ["settlements/ys/tex", "settlements/iziz/tex", "kits/ancients/tex"],
	"xanadu-citadel": ["settlements/xanadu/tex", "kits/qiblai/tex", "settlements/iziz/tex"],
	"tabisti-desert": ["kits/tabisti/tex", "kits/desert-nomads/tex"],
	"pylon-ancients": ["settlements/iziz/tex", "kits/iziz-vernacular/tex", "kits/ancients/tex"],
	"chichani": ["settlements/voth/tex", "settlements/voth/catalog/tex", "kits/catalog/tex", "settlements/iziz/tex"],
	"ringsea-pirates": ["kits/islanders/tex", "kits/marr/tex", "kits/ringsea/tex", "kits/shore-kin/tex", "kits/catalog/tex", "settlements/iziz/tex"],
	"shell": ["settlements/iziz/tex", "kits/iziz-vernacular/tex", "kits/ancients/tex", "kits/post-apoc/tex", "kits/coyote/tex", "kits/metropolis/tex"],
	"iziz-ancient": ["settlements/iziz/tex", "kits/iziz-vernacular/tex", "kits/ancients/tex", "kits/metropolis/tex"],
	"eternian": ["kits/eternian/tex", "kits/post-apoc/tex", "kits/shore-kin/tex", "kits/islanders/tex"],
	# Yonni's own pack has no travertine, gilt or relief (kits/yonni/materials.json names the sets): its neighbours' do
	"yonni": ["kits/yonni/tex", "kits/ria/tex", "kits/eternian/tex", "settlements/yuni/tex"],
	"yusar": ["kits/eternian/tex", "kits/post-apoc/tex", "kits/metropolis/tex", "kits/shore-kin/tex", "kits/islanders/tex", "kits/catalog/tex"],
}

const FAM_ALIASES := {
	"afConc": "concrete",
	"afShell": "concrete",
	"afSoffit": "concrete",
	"afPave": "pave",
	"afTimber": "wood",
	"afBronze": "bronze",
	"afAccent": "rust",
	"dlBrick": "brick",
	"dlBrickBand": "brick",
	"dlBrickDeep": "brick",
	"dlBrickOchre": "brick",
	"dlLaterite": "stone",
	"dlMortar": "plaster",
	"dlTile": "tile",
	"dlGilt": "cityBrass",
	"rust": "cityRust",
	"scrap": "cityRust",
	"plank": "wood",
	"corrugate": "corrugated",
	"woodV": "wood",
	"clothR": "cloth",
	"adobe": "banco",
	"kaolin": "lime",
	"stoneD": "schist",
	"roofE": "ground",
	"pole": "timber",
	"dung": "ash",
	"sinew": "rope",
	"horn": "bone",
	"skull": "bone",
	"ivory": "bone",
	"plain": "plaster",
	"paint": "wood",
	"concreteR": "concrete",
	"vsMud": "banco",
	"vsWood": "wood",
	"vsStone": "stone",
	"vsBasalt": "schist",
	"hkShellI": "hkShell",
	"hkBoneI": "hkBone",
	"hkBarnI": "stone",
	"rvBasalt": "basalt",
	"rvTurf": "turf",
	"rvFelt": "felt",
	"rvPoplar": "poplar",
	"rvTarp": "tarp",
	"rvSalvage": "salvage",
	"rvPlaster": "plaster",
	"rvRammed": "rammed",
	"rvAdobe": "adobe",
	"rvDung": "dung",
	"hfBasalt": "basalt",
	"hfBrick": "brick",
	"hfDung": "dung",
	"hfFelt": "felt",
	"hfPlaster": "plaster",
	"hfPoplar": "poplar",
	"hfRammed": "rammed",
	"hfReed": "reed",
	"hfSalvage": "salvage",
	"hfTurf": "turf",
	"hfTurfWall": "turf",
	"hfWattle": "wattle",
	"nbSalvage": "salvage",
	"nbAdobe": "adobe",
	"nbPoplar": "poplar",
	"nbPlaster": "plaster",
	"nbClinker": "clinker",
	"lpBronze": "bronze",
	"lpTar": "tar",
	"lpSoda": "soda",
	"lpRope": "rope",
	"lpOilskin": "oilskin",
	"pkSteel": "steel",
	"chSteel": "steel",
	"pkConc": "conc",
	"pkHull": "hull",
	"pkRubber": "rubber",
	"xsBronze": "bronze",
	"xsSteel": "steel",
	"xsBottle": "bottle",
	"rlBundle": "bundle",
	"rlReed": "reed",
	"shlSlab": "slab",
	"shlBronze": "bronze",
	"dObsidian": "obsidian",
	"dGlaze": "glaze",
	"dTurqGlaze": "glaze",
	"dGilt": "gilt",
	"matW": "mat",
	"hideW": "hide",
}


## GENERIC FAMILIES NO PACK NAMES (2026-12-23): the pages drew these on a bare colour (MAT.iron, MAT.clay, MAT.xGold ...), so the
## packs carry no family for them and Godot drew flat vertex colour. Each takes the catalog furniture's DETAIL map for its
## material (kits/catalog/tex `f_<value>`), projected triplanar and gained to a mean of one: the page's colour stays, the
## surface gets its grain. A kit's own family of the same name always wins. Left out on purpose: paint that covers
## anything (xPaint, plain), unlit dots and strips, dark voids, leaves
const DETAIL_FAMS := {
	"iron": "metal", "steel": "metal", "pkiron": "metal", "hymagnetite": "metal", "cable": "metal", "xscable": "metal", "chain": "metal",
	"gold": "gold", "xgold": "gold", "xgoldds": "gold", "vpgilt": "gold", "gilt": "gold",
	"brass": "bronze", "nbbrass": "bronze", "rvbrass": "bronze", "bronze": "bronze", "rbbronze": "bronze", "afbronze": "bronze", "copper": "bronze",
	"clay": "clay", "terracotta": "clay", "nbterracotta": "clay",
	"bone": "bone", "rubber": "rubber", "dhide": "hide", "dbarkliving": "bark",
	"slab": "stone", "rock": "stone", "hbrock": "stone", "rcrock": "stone", "jjmilrock": "stone", "nbbasalt": "stone",
	"xslate": "slate", "xslated": "slate",
	"hxcell": "tgConcrete", "pkrip": "tgConcrete", "pkcope": "tgConcrete", "afpave": "tgConcrete",
	"flag": "canvasB", "nbtarp": "canvasB",
	"nbtimber": "wood", "nbreed": "reed", "nbwattle": "wicker", "hfadobe": "adobe",
}
const DETAIL_PACK := "kits/catalog/tex"


## the catalog pack's families, read once an upgrade ({}: no repo root, no pack, or KRATOR_TEXWIRE=0, the before picture)
static func _detail_pack(p_repo_root: String) -> Dictionary:
	var pj := p_repo_root + "/" + DETAIL_PACK + "/pack.json"
	if p_repo_root == "" or OS.get_environment("KRATOR_TEXWIRE") == "0" or not FileAccess.file_exists(pj):
		return {}
	var pack = KData.read_json(pj)
	return pack["families"] if pack is Dictionary and (pack as Dictionary).get("families") is Dictionary else {}


func _resolve_tex_dirs(kit_id: String, tex_rel: String) -> Array:
	return tex_dirs_of(repo_root, kit_id, tex_rel)


## the packs a kit's families are looked up in, in order (krator/kit_pbr_hydrator.gd reads them too)
static func tex_dirs_of(repo_root: String, kit_id: String, tex_rel: String) -> Array:
	var rels: Array = []
	# sets that came after the pages were retired: a Godot-only pack (tools/textures/pack.py godot/data/kit_tex/<kit>),
	# first, so its families win over the page pack's stand-ins
	if OS.get_environment("KRATOR_TEXWIRE") != "0":
		rels.append("godot/data/kit_tex/%s/tex" % kit_id)
	if KIT_TEX_FALLBACKS.has(kit_id):
		for r in KIT_TEX_FALLBACKS[kit_id]:
			rels.append(str(r))
	if not tex_rel.is_empty():
		if tex_rel.ends_with("/tex"):
			var dist_rel := tex_rel.substr(0, tex_rel.length() - 4) + "/dist/tex"
			if not rels.has(dist_rel) and FileAccess.file_exists(repo_root + "/" + dist_rel + "/pack.json"):
				rels.push_front(dist_rel)
		if not rels.has(tex_rel):
			rels.append(tex_rel)
	var abs_dirs: Array = []
	for r2 in rels:
		var ad := repo_root + "/" + str(r2)
		if FileAccess.file_exists(ad + "/pack.json") and not abs_dirs.has(ad):
			abs_dirs.append(ad)
	return abs_dirs


static func _strip_fam_prefix(fam_raw: String) -> String:
	for pfx in ["mp.", "av.", "tr.", "transit:"]:
		if fam_raw.begins_with(pfx):
			fam_raw = fam_raw.substr(pfx.length())
			break
	if fam_raw.begins_with("hk") and fam_raw.ends_with("I") and fam_raw.length() > 3:
		return fam_raw.substr(0, fam_raw.length() - 1)
	return fam_raw


static func _is_glow_fam(fam_clean: String) -> bool:
	var fl := fam_clean.to_lower()
	return fl in ["glowmat", "bulb", "ember", "hkglow", "hkglowcool", "warmpane", "kglass:lit", "repglow", "reparc", "cyan", "flare", "glow", "neon", "lumen"]


static func _is_glass_fam(fam_clean: String) -> bool:
	var fl := fam_clean.to_lower()
	return fl.contains("glass") or fl == "hklens"


static func _bevel_for_class(cls: String) -> float:
	match cls:
		"plaster", "earth", "brick":
			return 0.062
		"stone", "paving":
			return 0.055
		"roof", "thatch":
			return 0.044
		"wood":
			return 0.038
		"metal":
			return 0.024
		"glazed", "painted":
			return 0.028
	return 0.048


static func _pom_for_class(cls: String) -> float:
	match cls:
		"stone", "brick", "paving":
			return 0.024
		"roof":
			return 0.018
		"wood", "thatch":
			return 0.010
	return 0.0


## a glTF material's pack family (its extras fam, the fam without its prefix, an alias, else its lib): [F, tex_dir, name],
## or [] (glow and glass never take a family)
static func _match_family(ex: Dictionary, fams: Dictionary, by_lib: Dictionary) -> Array:
	var raw_fam := str(ex.get("fam", "")) if ex.get("fam", null) != null else ""
	var clean_fam := _strip_fam_prefix(raw_fam)
	var lib_id := str(ex.get("lib", "")) if ex.get("lib", null) != null else ""
	if bool(ex.get("emissive", false)) or _is_glow_fam(clean_fam) or bool(ex.get("glass", false)) or _is_glass_fam(clean_fam):
		return []
	if raw_fam != "" and fams.has(raw_fam):
		return [fams[raw_fam][0], fams[raw_fam][1], raw_fam]
	if clean_fam != "" and fams.has(clean_fam):
		return [fams[clean_fam][0], fams[clean_fam][1], clean_fam]
	if clean_fam != "" and FAM_ALIASES.has(clean_fam) and fams.has(str(FAM_ALIASES[clean_fam])):
		var al := str(FAM_ALIASES[clean_fam])
		return [fams[al][0], fams[al][1], al]
	if lib_id != "" and by_lib.has(lib_id):
		var bl: Array = by_lib[lib_id]
		return [bl[0], bl[1], str(bl[2])]
	return []


static func _upgrade_kit_scene_materials(scene: Node, state: GLTFState, tex_dirs: Array, p_repo_root := "", p_kit_id := "", p_mat_cache: Variant = null) -> Dictionary:
	var out := {"replaced": 0, "vertex_colored": 0, "families": {}, "unmatched": {}, "detailed": {}}
	var t_up := Time.get_ticks_usec()
	var fams := {}        # fam -> [F_dict, tex_dir]
	var by_lib := {}      # lib -> [F_dict, tex_dir, fam]
	var pack_cache := {}
	for td_v in tex_dirs:
		var td := str(td_v)
		var pack = KData.read_json(td + "/pack.json")
		if not (pack is Dictionary) or not (pack.get("families") is Dictionary):
			continue
		pack_cache[td] = pack["families"]
		var pf: Dictionary = pack["families"]
		for f in pf:
			var fk := str(f)
			var fd: Dictionary = pf[f]
			if not fams.has(fk):
				fams[fk] = [fd, td]
			var lk := str(fd.get("lib", ""))
			if lk != "" and not by_lib.has(lk):
				by_lib[lk] = [fd, td, fk]

	# Resolve zero-copy `<kit>/materials.json` `srcTex` ("<tex_dir>:<src_fam>") mappings (e.g. chichani, ringsea-pirates)
	if p_repo_root != "" and p_kit_id != "":
		var mat_json_path := p_repo_root + "/kits/" + p_kit_id + "/materials.json"
		if FileAccess.file_exists(mat_json_path):
			var mdoc = KData.read_json(mat_json_path)
			if mdoc is Dictionary and (mdoc as Dictionary).get("families") is Dictionary:
				var mfams: Dictionary = (mdoc as Dictionary)["families"]
				for mfk_v in mfams:
					var mfk := str(mfk_v)
					var mentry = mfams[mfk_v]
					if not (mentry is Dictionary):
						continue
					var md: Dictionary = mentry
					var src_tex := str(md.get("srcTex", ""))
					var colon := src_tex.find(":")
					if colon <= 0:
						continue
					var src_dir := p_repo_root + "/" + src_tex.substr(0, colon)
					var src_key := src_tex.substr(colon + 1)
					if not pack_cache.has(src_dir):
						var spack = KData.read_json(src_dir + "/pack.json")
						pack_cache[src_dir] = (spack as Dictionary)["families"] if (spack is Dictionary and (spack as Dictionary).get("families") is Dictionary) else {}
					var spf: Dictionary = pack_cache[src_dir]
					if not spf.has(src_key):
						continue
					var merged_f: Dictionary = (spf[src_key] as Dictionary).duplicate(true)
					for ovk in ["lib", "scale", "tint", "metal", "specular", "normalScale", "breakup"]:
						if md.has(ovk):
							merged_f[ovk] = md[ovk]
					fams[mfk] = [merged_f, src_dir]
					var mlk := str(merged_f.get("lib", ""))
					if mlk != "" and not by_lib.has(mlk):
						by_lib[mlk] = [merged_f, src_dir, mfk]

	var detail_fams := _detail_pack(p_repo_root)
	var gmats: Array = state.json.get("materials", [])
	var imported: Array = state.get_materials()
	var swap := {}
	var cache: Dictionary = p_mat_cache if p_mat_cache is Dictionary else {}
	# only the materials the scene's meshes draw with (perf, 2026-12-14): a pruned pack (_prune_unused_protos) keeps a few
	# hundred of its thousands of meshes, and making a material for every one of the pack's materials (xanadu-citadel: 315
	# for the 15 meshes of its 2 protos) cost tens of seconds of map loads the scene never used
	var used := {}
	var ustack: Array[Node] = [scene]
	while not ustack.is_empty():
		var un: Node = ustack.pop_back()
		var umesh: Mesh = null
		if un is MeshInstance3D:
			umesh = (un as MeshInstance3D).mesh
			if (un as MeshInstance3D).material_override != null:
				used[(un as MeshInstance3D).material_override] = true
		elif un is MultiMeshInstance3D and (un as MultiMeshInstance3D).multimesh:
			umesh = (un as MultiMeshInstance3D).multimesh.mesh
		if umesh != null:
			for us in umesh.get_surface_count():
				var um := umesh.surface_get_material(us)
				if um != null:
					used[um] = true
		for uc in un.get_children():
			ustack.append(uc)

	# every map the used materials' families will load, decoded on all cores first (KratorKmat.prefetch)
	var jobs: Array = []
	for i in mini(gmats.size(), imported.size()):
		if imported[i] == null or not used.has(imported[i]):
			continue
		var exp: Dictionary = (gmats[i] as Dictionary).get("extras", {})
		if exp.has("family") and imported[i] is BaseMaterial3D:
			continue
		var mtp := _match_family(exp, fams, by_lib)
		if not mtp.is_empty():
			jobs.append_array(KratorKmat.maps_of(mtp[0] as Dictionary, str(mtp[1])))
	out["maps_prefetched"] = KratorKmat.prefetch(jobs)
	out["ms_prefetch"] = (Time.get_ticks_usec() - t_up) / 1000

	for i in mini(gmats.size(), imported.size()):
		var gmat: Dictionary = gmats[i]
		var ex: Dictionary = gmat.get("extras", {})
		var imp = imported[i]
		if imp == null or not used.has(imp):
			continue

		# Catalog detail-mapped vertex-colored families (`extras.family`: beast-riders, voth, voth-scrap, catalog)
		if ex.has("family") and imp is BaseMaterial3D:
			var bm_cat := imp as BaseMaterial3D
			var fam_str := str(ex["family"])
			var fam_parts := fam_str.split("/")
			var fam_tail := fam_parts[fam_parts.size() - 1]
			var fam_tl := fam_tail.to_lower()
			var cat_glow := bool(ex.get("emissive", false)) or _is_glow_fam(fam_tail)
			var cat_glass := bool(ex.get("glass", false)) or _is_glass_fam(fam_tail) or fam_tl == "water"
			var cat_foliage := fam_tl in ["leafy", "fungus", "moss", "weed", "leafcard"]
			if cat_glow or cat_glass or cat_foliage or bm_cat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				bm_cat.vertex_color_use_as_albedo = true
				bm_cat.vertex_color_is_srgb = true
				if cat_glow:
					bm_cat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				elif cat_glass:
					bm_cat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					bm_cat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
					bm_cat.albedo_color.a = clampf(bm_cat.albedo_color.a if bm_cat.albedo_color.a < 0.96 else 0.34, 0.22, 0.48)
					bm_cat.roughness = minf(bm_cat.roughness, 0.14)
					bm_cat.metallic = maxf(bm_cat.metallic, 0.16)
					bm_cat.cull_mode = BaseMaterial3D.CULL_DISABLED
				continue
			var fc_key := "f_" + fam_str
			if not fams.has(fc_key):
				fc_key = "f_" + fam_tail
			var ds_cat := bool(gmat.get("doubleSided", false)) or bm_cat.cull_mode == BaseMaterial3D.CULL_DISABLED
			var cat_tex_id := bm_cat.albedo_texture.get_rid().get_id() if bm_cat.albedo_texture != null else 0
			var cat_ckey := "cat|%s|%d|%s|%d|%.3f|%.3f|%.3f" % [
				fc_key if fams.has(fc_key) else fam_tail,
				1 if ds_cat else 0,
				bm_cat.albedo_color.to_html(false),
				cat_tex_id,
				clampf(bm_cat.roughness, 0.04, 1.0),
				clampf(bm_cat.metallic, 0.0, 1.0),
				clampf(bm_cat.metallic_specular, 0.0, 1.0),
			]
			if cache.has(cat_ckey):
				swap[imp] = cache[cat_ckey]
				if fams.has(fc_key) and bm_cat.albedo_texture != null:
					out["detail"] = int(out.get("detail", 0)) + 1
				continue
			var sm_cat := ShaderMaterial.new()
			sm_cat.shader = KratorKmat.variant(ds_cat)
			var cat_lin := bm_cat.albedo_color.srgb_to_linear()
			sm_cat.set_shader_parameter("colour", Vector3(cat_lin.r, cat_lin.g, cat_lin.b))
			sm_cat.set_shader_parameter("tint", true)
			sm_cat.set_shader_parameter("has_normal", false)
			sm_cat.set_shader_parameter("has_rough", false)
			sm_cat.set_shader_parameter("roughness_k", clampf(bm_cat.roughness, 0.04, 1.0))
			sm_cat.set_shader_parameter("metal", clampf(bm_cat.metallic, 0.0, 1.0))
			sm_cat.set_shader_parameter("specular_k", clampf(bm_cat.metallic_specular, 0.0, 1.0))
			sm_cat.set_shader_parameter("weather_k", KratorWeather.amounts(null, fam_tail))
			if fams.has(fc_key) and bm_cat.albedo_texture != null:
				var F_cat: Dictionary = fams[fc_key][0]
				var tile: float = float((F_cat.get("scale", [1.0]) as Array)[0])
				var mean: float = float((F_cat.get("tint", {}) as Dictionary).get("mean", 0.5))
				sm_cat.set_shader_parameter("has_albedo", true)
				sm_cat.set_shader_parameter("albedo_tex", bm_cat.albedo_texture)
				sm_cat.set_shader_parameter("triplanar", true)
				sm_cat.set_shader_parameter("tri_per_m", 1.0 / maxf(tile, 0.01))
				sm_cat.set_shader_parameter("tri_gain", pow(1.0 / maxf(mean, 0.05), 2.2))
				out["detail"] = int(out.get("detail", 0)) + 1
			elif bm_cat.albedo_texture != null:
				sm_cat.set_shader_parameter("has_albedo", true)
				sm_cat.set_shader_parameter("albedo_tex", bm_cat.albedo_texture)
			else:
				sm_cat.set_shader_parameter("has_albedo", false)
			var cat_cls := KratorWeather.class_of(null, fam_tail)
			if not fams.has(fc_key) or bm_cat.albedo_texture == null:
				KratorDetail.set_on(sm_cat, cat_cls, Vector2(1.0, 1.0))
			sm_cat.set_shader_parameter("crease_uv2", true)
			sm_cat.set_shader_parameter("edge_bevel", _bevel_for_class(cat_cls))
			_tune_kit_surface_pbr(sm_cat, cat_cls, fam_tail)
			sm_cat.set_meta("srgb_vcol", true)
			cache[cat_ckey] = sm_cat
			swap[imp] = sm_cat
			continue

		var raw_fam := str(ex.get("fam", "")) if ex.get("fam", null) != null else ""
		var clean_fam := _strip_fam_prefix(raw_fam)
		var lib_id := str(ex.get("lib", "")) if ex.get("lib", null) != null else ""
		var is_glow := bool(ex.get("emissive", false)) or _is_glow_fam(clean_fam)
		var is_glass := bool(ex.get("glass", false)) or _is_glass_fam(clean_fam)

		var mt := _match_family(ex, fams, by_lib)
		var matched_pair: Array = [mt[0], mt[1]] if not mt.is_empty() else []
		var matched_name := str(mt[2]) if not mt.is_empty() else ""

		if not matched_pair.is_empty():
			var F_entry: Dictionary = matched_pair[0]
			var F_dir := str(matched_pair[1])
			var ds := bool(gmat.get("doubleSided", false))
			var uv_in_m := bool(ex.get("uvMetres", false))
			var use_tri := bool(ex.get("triplanar", false)) or KIT_TRIPLANAR.has(p_kit_id) or FAM_TRIPLANAR.has(matched_name)
			var col_hex := (imp as BaseMaterial3D).albedo_color.to_html(false) if imp is BaseMaterial3D else "ffffff"
			var has_uv_xf := (imp is BaseMaterial3D) and ((imp as BaseMaterial3D).uv1_scale != Vector3.ONE or (imp as BaseMaterial3D).uv1_offset != Vector3.ZERO)
			var mat_ckey := "%s|%s|%d|%d|%d|%s" % [F_dir, matched_name, 1 if ds else 0, 1 if uv_in_m else 0, 1 if use_tri else 0, col_hex]
			var apply_col := col_hex != "ffffff" and imp is BaseMaterial3D
			var col_vec := Vector3.ONE
			if apply_col:
				var bm_imp := imp as BaseMaterial3D
				var mean_c := float((F_entry.get("tint", {}) as Dictionary).get("mean", 0.5))
				var gain_c := 1.0 if use_tri else pow(1.0 / maxf(mean_c, 0.05), 2.2)
				# `beast-riders` pre-converted palette hex via `brmLin` before `GLTFExporter` linearized a second time,
				# so `bm_imp.albedo_color` (decoded back one step by GLTFDocument) already holds the exact linear `BRM` colour!
				if str(ex.get("krator_pack", "")) == "beast-riders":
					col_vec = Vector3(bm_imp.albedo_color.r, bm_imp.albedo_color.g, bm_imp.albedo_color.b) * gain_c
				else:
					var lc := bm_imp.albedo_color.srgb_to_linear()
					col_vec = Vector3(lc.r, lc.g, lc.b) * gain_c
			var built_sm: ShaderMaterial = null
			if has_uv_xf:
				built_sm = KratorKmat._material(F_entry, imp, F_dir, {}, ds, not uv_in_m and not use_tri)
				if apply_col and built_sm != null:
					built_sm.set_shader_parameter("colour", col_vec)
			else:
				if not cache.has(mat_ckey):
					var cm := KratorKmat._material(F_entry, imp, F_dir, {}, ds, not uv_in_m and not use_tri)
					if apply_col:
						cm.set_shader_parameter("colour", col_vec)
					if use_tri:
						var sc_t: Array = F_entry.get("scale", [2.0, 2.0])
						var tile_m := maxf(0.08, float(sc_t[0])) if sc_t.size() >= 1 else 2.0
						var mean_t := float((F_entry.get("tint", {}) as Dictionary).get("mean", 0.5))
						cm.set_shader_parameter("triplanar", true)
						cm.set_shader_parameter("tri_per_m", 1.0 / tile_m)
						cm.set_shader_parameter("tri_gain", pow(1.0 / maxf(mean_t, 0.05), 2.2))
					elif uv_in_m:
						var sc_a: Array = F_entry.get("scale", [2.0, 2.0])
						var tx_m := maxf(0.05, float(sc_a[0])) if sc_a.size() >= 1 else 2.0
						var ty_m := maxf(0.05, float(sc_a[1])) if sc_a.size() >= 2 else tx_m
						cm.set_shader_parameter("uv_scale", Vector3(1.0 / tx_m, 1.0 / ty_m, 1.0))
					var bev_cls := KratorWeather.class_of(F_entry.get("lib"), matched_name)
					cm.set_shader_parameter("crease_uv2", true)
					cm.set_shader_parameter("edge_bevel", _bevel_for_class(bev_cls))
					if not use_tri:
						cm.set_shader_parameter("pom_depth", _pom_for_class(bev_cls))
					_tune_kit_surface_pbr(cm, bev_cls, matched_name)
					cache[mat_ckey] = cm
				built_sm = cache[mat_ckey]
			if has_uv_xf and built_sm != null:
				var bev_cls_xf := KratorWeather.class_of(F_entry.get("lib"), matched_name)
				built_sm.set_shader_parameter("crease_uv2", true)
				built_sm.set_shader_parameter("edge_bevel", _bevel_for_class(bev_cls_xf))
				if not use_tri:
					built_sm.set_shader_parameter("pom_depth", _pom_for_class(bev_cls_xf))
				_tune_kit_surface_pbr(built_sm, bev_cls_xf, matched_name)
			swap[imp] = built_sm
			out["families"][matched_name] = int(out["families"].get(matched_name, 0)) + 1
		elif imp is BaseMaterial3D:
			var bm := imp as BaseMaterial3D
			var cf_low := clean_fam.to_lower()
			var is_fake_room := cf_low in ["room", "izroom", "pyroom"]
			var skip_plain_lib := is_glow or is_glass or is_fake_room or bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or bm.albedo_color.a < 0.99 or bm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or (cf_low in ["leafy", "leafcard", "hkweed", "moss", "fungus", "water", "mawater", "flumewater", "fig", "dark", "void"])
			if not skip_plain_lib:
				var ds_pl := bool(gmat.get("doubleSided", false)) or bm.cull_mode == BaseMaterial3D.CULL_DISABLED
				var pl_cls := KratorWeather.class_of(lib_id, clean_fam)
				var pl_wk := KratorWeather.amounts(lib_id, clean_fam)
				var pl_df_name := str(DETAIL_FAMS.get(cf_low, "")) if bm.albedo_texture == null else ""
				var pl_has_uv := bm.albedo_texture != null and (bm.uv1_scale != Vector3.ONE or bm.uv1_offset != Vector3.ZERO)
				var pl_ckey := "pl|%d|%s|%d|%d|%d|%.3f|%.3f|%.3f|%s|%s|%d|%s" % [
					1 if ds_pl else 0,
					bm.albedo_color.to_html(false),
					bm.albedo_texture.get_rid().get_id() if bm.albedo_texture != null else 0,
					bm.normal_texture.get_rid().get_id() if (bm.normal_enabled and bm.normal_texture != null) else 0,
					bm.roughness_texture.get_rid().get_id() if bm.roughness_texture != null else 0,
					clampf(bm.roughness, 0.04, 1.0),
					clampf(bm.metallic, 0.0, 1.0),
					clampf(bm.metallic_specular, 0.0, 1.0),
					pl_cls,
					str(pl_wk),
					1 if bool(ex.get("uvMetres", false)) else 0,
					pl_df_name,
				]
				var sm_pl: ShaderMaterial = null
				if not pl_has_uv and cache.has(pl_ckey):
					sm_pl = cache[pl_ckey]
					if pl_df_name != "" and detail_fams.has(pl_df_name):
						(out["detailed"] as Dictionary)[clean_fam] = true
				else:
					sm_pl = ShaderMaterial.new()
					sm_pl.shader = KratorKmat.variant(ds_pl)
					var pl_lin := bm.albedo_color.srgb_to_linear()
					sm_pl.set_shader_parameter("colour", Vector3(pl_lin.r, pl_lin.g, pl_lin.b))
					sm_pl.set_shader_parameter("tint", true)
					sm_pl.set_shader_parameter("has_albedo", bm.albedo_texture != null)
					if bm.albedo_texture != null:
						sm_pl.set_shader_parameter("albedo_tex", bm.albedo_texture)
						sm_pl.set_shader_parameter("uv_scale", bm.uv1_scale)
						sm_pl.set_shader_parameter("uv_offset", bm.uv1_offset)
					sm_pl.set_shader_parameter("has_normal", bm.normal_enabled and bm.normal_texture != null)
					if bm.normal_enabled and bm.normal_texture != null:
						sm_pl.set_shader_parameter("normal_tex", bm.normal_texture)
						sm_pl.set_shader_parameter("normal_scale", bm.normal_scale)
					sm_pl.set_shader_parameter("has_rough", bm.roughness_texture != null)
					if bm.roughness_texture != null:
						sm_pl.set_shader_parameter("rough_tex", bm.roughness_texture)
					sm_pl.set_shader_parameter("roughness_k", clampf(bm.roughness, 0.04, 1.0))
					sm_pl.set_shader_parameter("metal", clampf(bm.metallic, 0.0, 1.0))
					sm_pl.set_shader_parameter("specular_k", clampf(bm.metallic_specular, 0.0, 1.0))
					sm_pl.set_shader_parameter("weather_k", pl_wk)
					KratorDetail.set_on(sm_pl, pl_cls, Vector2(1.0, 1.0) if bool(ex.get("uvMetres", false)) else Vector2(2.0, 2.0))
					sm_pl.set_shader_parameter("crease_uv2", true)
					sm_pl.set_shader_parameter("edge_bevel", _bevel_for_class(pl_cls))
					if bm.roughness_texture != null:
						sm_pl.set_shader_parameter("pom_depth", _pom_for_class(pl_cls))
					_tune_kit_surface_pbr(sm_pl, pl_cls, clean_fam)
					var DF: Dictionary = detail_fams.get(pl_df_name, {}) if pl_df_name != "" else {}
					if not DF.is_empty():
						var dt := KratorKmat._tex(p_repo_root + "/" + DETAIL_PACK + "/" + str((DF["files"] as Dictionary)["map"]), {})
						if dt != null:
							sm_pl.set_shader_parameter("has_albedo", true)
							sm_pl.set_shader_parameter("albedo_tex", dt)
							sm_pl.set_shader_parameter("triplanar", true)
							sm_pl.set_shader_parameter("tri_per_m", 1.0 / maxf(float((DF.get("scale", [1.0]) as Array)[0]), 0.01))
							sm_pl.set_shader_parameter("tri_gain", pow(1.0 / maxf(float((DF.get("tint", {}) as Dictionary).get("mean", 0.5)), 0.05), 2.2))
							(out["detailed"] as Dictionary)[clean_fam] = true
					if not pl_has_uv:
						cache[pl_ckey] = sm_pl
				swap[imp] = sm_pl
				out["vertex_colored"] = int(out["vertex_colored"]) + 1
				if clean_fam != "":
					out["unmatched"][clean_fam] = true
			elif is_fake_room:
				swap[imp] = KratorInteriorMap.material_for_kit(p_kit_id, {"use_world_uv": true})
				out["interior_mapped"] = int(out.get("interior_mapped", 0)) + 1
			else:
				# Non-library special material (`leafy`, `fig`, `dark`, `glowmat`, `bulb`, `glass`, `water`, etc.): preserve vertex colors!
				bm.vertex_color_use_as_albedo = true
				bm.vertex_color_is_srgb = false
				if clean_fam == "kglass:stained" and p_repo_root != "" and OS.get_environment("KRATOR_TEXWIRE") != "0":
					# the leaded star panel, a window to a tile (its UVs run 0 to 1, a pane about 1.0 x 1.8 m), lit a little from
					# within; before the glow branch, which would take it (the kit exports it emissive)
					var lib_g := p_repo_root + "/core/materials/library/glass.stained.prismatic/"
					bm.albedo_texture = KratorKmat._tex(lib_g + "albedo.jpg", {})
					bm.albedo_color = Color(1.0, 1.0, 1.0, 0.86)
					bm.vertex_color_use_as_albedo = false
					bm.normal_enabled = true
					bm.normal_texture = KratorKmat._tex(lib_g + "normal.jpg", {}, "normal")
					bm.uv1_scale = Vector3(1.0, 2.0, 1.0)
					bm.emission_enabled = true
					bm.emission = Color.BLACK
					bm.emission_texture = bm.albedo_texture
					bm.emission_energy_multiplier = 0.35
					bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					bm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
					bm.roughness = 0.14
					bm.cull_mode = BaseMaterial3D.CULL_DISABLED
					bm.next_pass = KDoor.glass_rim()
					(out["detailed"] as Dictionary)[clean_fam] = true
				elif is_glow:
					bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				elif is_glass:
					bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					bm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
					bm.albedo_color.a = clampf(bm.albedo_color.a if bm.albedo_color.a < 0.96 else 0.34, 0.22, 0.48)
					bm.roughness = minf(bm.roughness, 0.14)
					bm.metallic = maxf(bm.metallic, 0.16)
					bm.cull_mode = BaseMaterial3D.CULL_DISABLED
					bm.next_pass = KDoor.glass_rim()   # the Fresnel rim (shaders/glass_rim.gdshader; SHADER-PARITY.md row 8)
				out["vertex_colored"] = int(out["vertex_colored"]) + 1
				if clean_fam != "":
					out["unmatched"][clean_fam] = true

	out["ms_make"] = (Time.get_ticks_usec() - t_up) / 1000
	t_up = Time.get_ticks_usec()
	var us_wind := 0
	var us_set := 0
	var us_two := 0
	var us_base := 0
	var t_imp := Time.get_ticks_usec()
	var imp := importer_meshes(state)   # the winding read from the import data, not back from the renderer
	out["ms_imp"] = (Time.get_ticks_usec() - t_imp) / 1000
	var us_get := 0
	# each mesh once: a mesh several nodes share was set again at every one of them, and each surface_set_material tells
	# every node using the mesh (its changed signal), so a much-shared mesh cost its users squared (xanadu.glb's apply: 55 s
	# of its pack's load, 2026-12-21). The second visit found its surfaces already swapped: it changed nothing
	var seen := {}
	var stack: Array[Node] = [scene]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		var mesh: Mesh = null
		if n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
		if mesh != null and seen.has(mesh):
			out["shared_visits"] = int(out.get("shared_visits", 0)) + 1
			mesh = null
		if mesh != null:
			seen[mesh] = true
			var tw := Time.get_ticks_usec()
			var mixed_wind := KratorKmat.winds_against(mesh, 1500, imp.get(mesh, null)) > 0.005
			us_wind += Time.get_ticks_usec() - tw
			for s in mesh.get_surface_count():
				var tg := Time.get_ticks_usec()
				var m := mesh.surface_get_material(s)
				us_get += Time.get_ticks_usec() - tg
				if m != null and swap.has(m):
					var nm: ShaderMaterial = swap[m]
					if mixed_wind and nm.shader == KratorKmat.LIB:
						var t2 := Time.get_ticks_usec()
						nm = KratorKmat.twosided(nm) as ShaderMaterial
						us_two += Time.get_ticks_usec() - t2
						out["twosided_fixed"] = int(out.get("twosided_fixed", 0)) + 1
					if (int(mesh.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TANGENT) != 0:
						var tkey := [nm, "tangents"]
						if not cache.has(tkey):
							var tm := nm.duplicate() as ShaderMaterial
							tm.set_shader_parameter("mesh_tangents", true)
							cache[tkey] = tm
						nm = cache[tkey]
						out["tangents"] = int(out.get("tangents", 0)) + 1
					var ts := Time.get_ticks_usec()
					mesh.surface_set_material(s, nm)
					us_set += Time.get_ticks_usec() - ts
					out["replaced"] = int(out["replaced"]) + 1
				elif m is BaseMaterial3D:
					# Safety net for any surface material not in state.get_materials() index range
					var tb := Time.get_ticks_usec()
					var bm_s := m as BaseMaterial3D
					if mixed_wind:
						bm_s.cull_mode = BaseMaterial3D.CULL_DISABLED
					if not bm_s.vertex_color_use_as_albedo:
						bm_s.vertex_color_use_as_albedo = true
						bm_s.vertex_color_is_srgb = false
					us_base += Time.get_ticks_usec() - tb
		for c in n.get_children():
			stack.append(c)
	out["ms_apply"] = (Time.get_ticks_usec() - t_up) / 1000
	out["ms_winds"] = us_wind / 1000
	# the apply's parts (--kit-prof: materials.set, .twosided, .basemat): 2026-12-21 its time swung 0.2-57 s for one pack
	# with the shared city's prewarm on a worker beside the world's load, against 1 s without
	out["ms_set"] = us_set / 1000
	out["ms_twosided"] = us_two / 1000
	out["ms_basemat"] = us_base / 1000
	out["ms_get"] = us_get / 1000
	out["_fams"] = fams
	return out


static func _tune_kit_surface_pbr(sm: ShaderMaterial, cls: String, fam_name: String) -> void:
	if sm == null:
		return
	var low := fam_name.to_lower()
	sm.set_shader_parameter("kit_lot_polish", 0.0 if cls == "furniture" else 1.0)
	var cur_r := float(sm.get_shader_parameter("roughness_k")) if sm.get_shader_parameter("roughness_k") != null else 0.85
	var cur_s := float(sm.get_shader_parameter("specular_k")) if sm.get_shader_parameter("specular_k") != null else 0.50
	var cur_n := float(sm.get_shader_parameter("normal_scale")) if sm.get_shader_parameter("normal_scale") != null else 1.0
	var cur_m := float(sm.get_shader_parameter("metal")) if sm.get_shader_parameter("metal") != null else 0.0
	var is_ceramic := cls == "glazed" or low.contains("zsolnay") or low.contains("celadon") or low.contains("kashi") or low.contains("glazed") or low.contains("lacquer") or low.contains("enamel")
	if cur_m > 0.45:
		sm.set_shader_parameter("specular_k", maxf(cur_s, 0.58))
		return
	if is_ceramic:
		sm.set_shader_parameter("roughness_k", clampf(minf(cur_r, 0.34), 0.14, 0.34))
		sm.set_shader_parameter("specular_k", clampf(maxf(cur_s, 0.62), 0.55, 0.78))
		sm.set_shader_parameter("normal_scale", maxf(cur_n, 1.08))
	elif cls in ["plaster", "earth", "thatch"]:
		# Royal Xanadu mineral matte discipline: zero plastic highlight sheen on sunlit limewash, stucco, and adobe
		sm.set_shader_parameter("roughness_k", clampf(maxf(cur_r, 0.84), 0.82, 0.96))
		sm.set_shader_parameter("specular_k", minf(cur_s, 0.30))
		sm.set_shader_parameter("normal_scale", maxf(cur_n, 1.04))
		sm.set_shader_parameter("cavity_k", 0.92)
	elif cls in ["stone", "brick", "paving"]:
		sm.set_shader_parameter("roughness_k", clampf(maxf(cur_r, 0.78), 0.76, 0.95))
		sm.set_shader_parameter("specular_k", minf(cur_s, 0.34))
		sm.set_shader_parameter("normal_scale", maxf(cur_n, 1.10))
		sm.set_shader_parameter("cavity_k", 0.94)
	elif cls == "wood":
		sm.set_shader_parameter("roughness_k", clampf(maxf(cur_r, 0.74), 0.72, 0.92))
		sm.set_shader_parameter("specular_k", minf(cur_s, 0.34))
		sm.set_shader_parameter("normal_scale", maxf(cur_n, 1.06))
	elif cls == "roof":
		sm.set_shader_parameter("roughness_k", clampf(maxf(cur_r, 0.70), 0.68, 0.90))
		sm.set_shader_parameter("specular_k", minf(cur_s, 0.38))
		sm.set_shader_parameter("normal_scale", maxf(cur_n, 1.10))


static func _bake_crease_uv2(arrays: Array) -> bool:
	return KratorKmat.bake_crease_uv2(arrays)


func _mural_override_mat(kit_id: String, mural_fam: String, base_mat: Material) -> Material:
	var fdict: Dictionary = kit_fams.get(kit_id, {})
	if not fdict.has(mural_fam):
		return null
	var ds := (base_mat is ShaderMaterial) and ((base_mat as ShaderMaterial).shader == KratorKmat.LIB_TWOSIDED)
	var ckey := "%s|%s|%d" % [kit_id, mural_fam, 1 if ds else 0]
	if mural_mat_cache.has(ckey):
		return mural_mat_cache[ckey]
	var pair: Array = fdict[mural_fam]
	var F_entry: Dictionary = pair[0]
	var F_dir := str(pair[1])
	var cm := KratorKmat._material(F_entry, base_mat, F_dir, {}, ds, false)
	var sc_a: Array = F_entry.get("scale", [3.0, 3.0])
	var tx_m := maxf(0.05, float(sc_a[0])) if sc_a.size() >= 1 else 3.0
	var ty_m := maxf(0.05, float(sc_a[1])) if sc_a.size() >= 2 else tx_m
	cm.set_shader_parameter("uv_scale", Vector3(1.0 / tx_m, 1.0 / ty_m, 1.0))
	cm.set_shader_parameter("mesh_tangents", true)
	var bev_cls := KratorWeather.class_of(F_entry.get("lib"), mural_fam)
	cm.set_shader_parameter("crease_uv2", true)
	cm.set_shader_parameter("edge_bevel", _bevel_for_class(bev_cls))
	_tune_kit_surface_pbr(cm, bev_cls, mural_fam)
	mural_mat_cache[ckey] = cm
	return cm


static func _lot_transform(L: Dictionary, scale_vec := Vector3.ONE) -> Transform3D:
	var ry := float(L.get("ry", 0.0))
	var pos := Vector3(float(L.get("x", 0.0)), float(L.get("y", 0.0)), float(L.get("z", 0.0)))
	var b := Basis(Vector3.UP, ry).scaled_local(scale_vec)
	return Transform3D(b, pos)


static func _slice_surface_mesh(surf: Dictionary, f: float) -> ArrayMesh:
	var cf := clampf(f, 0.0, 1.0)
	var total_tris := int(surf["tris"])
	var quants: Array = surf.get("quantiles", [])
	var keep_tris := int(floor(cf * float(total_tris)))
	if quants.size() == 21:
		var qf := cf * 20.0
		var q0 := mini(20, int(floor(qf)))
		var q1 := mini(20, q0 + 1)
		var frac := qf - float(q0)
		keep_tris = int(round(lerpf(float(quants[q0]), float(quants[q1]), frac)))
	keep_tris = clampi(keep_tris, 0, total_tris)
	if keep_tris <= 0:
		return null

	var src_arrays: Array = surf["arrays"]
	var new_arrays := src_arrays.duplicate()
	var idx_in: PackedInt32Array = src_arrays[Mesh.ARRAY_INDEX] if src_arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx_in.size() >= keep_tris * 3:
		new_arrays[Mesh.ARRAY_INDEX] = idx_in.slice(0, keep_tris * 3)
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arrays)
	if surf["material"] != null:
		am.surface_set_material(0, surf["material"])
	return am


func build_plan(plan: Dictionary, lot_progress := {}) -> Node3D:
	var root := Node3D.new()
	root.name = "MultikitCity"
	var raw_lots: Array = plan.get("lots", [])
	var standing := []
	for L in raw_lots:
		if L is Dictionary and L.get("died", null) == null:
			standing.append(L)

	var used_kits := KratorKits.kits_used_by_lots(standing, default_kit)
	for kid in used_kits:
		ensure_kit(str(kid))

	var batches := {}   # proto_id -> Array[Dictionary]
	var massing := []
	var constructing_parent := Node3D.new()
	constructing_parent.name = "Constructing"
	root.add_child(constructing_parent)
	var n_constructing := 0

	for L in standing:
		var fb = L.get("kit", null)
		if fb == null:
			fb = default_kit
		var parsed := KratorKits.parse_key(str(L.get("key", "")), fb)
		var v := int(L.get("v", 0))
		var pid := str(parsed["qkey"]) + "#" + str(v)
		if not protos.has(pid) and v != 0 and protos.has(str(parsed["qkey"]) + "#0"):
			pid = str(parsed["qkey"]) + "#0"

		var lot_key := str(L.get("tag", L.get("id", "")))
		var prog := float(lot_progress[lot_key]) if lot_progress.has(lot_key) else 1.0

		if prog < 1.0 and protos.has(pid) and keep_arrays:
			var P: Dictionary = protos[pid]
			var cgroup := Node3D.new()
			cgroup.name = "Construct_" + lot_key.validate_node_name()
			cgroup.transform = _lot_transform(L)
			for si in (P["surfaces"] as Array).size():
				var sm := _slice_surface_mesh(P["surfaces"][si], prog)
				if sm != null:
					var mi := MeshInstance3D.new()
					mi.name = "surf_%d" % si
					mi.mesh = sm
					if not bool(P["surfaces"][si].get("non_structural", false)):
						mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
					cgroup.add_child(mi)
			cgroup.set_meta("krator_lot", lot_key)
			cgroup.set_meta("krator_progress", prog)
			constructing_parent.add_child(cgroup)
			n_constructing += 1
		elif protos.has(pid):
			if not batches.has(pid):
				batches[pid] = []
			batches[pid].append(L)
		else:
			massing.append(L)

	var inst_parent := Node3D.new()
	inst_parent.name = "Buildings"
	root.add_child(inst_parent)
	var mm_nodes := 0

	var batch_keys: Array = batches.keys()
	batch_keys.sort()
	var n_imap_batches := 0
	var eff_chunk_m := float(plan["chunk_m"]) if plan.has("chunk_m") else chunk_m
	var sh_on := eff_chunk_m > 0.0 and shadow_near_m > 0.0
	var sh_casters := {}   # chunk -> the chunk's shadow-casting MultiMeshInstance3Ds (THE SHADOW STAND-INS)
	var hlod_on := eff_chunk_m > 0.0 and hlod_near_m > 0.0 and not keep_arrays and _hlod_wanted()
	var hlod_mult := maxi(1, int(ceil(HLOD_MIN_CELL_M / eff_chunk_m))) if hlod_on else 1
	var hlod_near_holders := {}   # Vector2i hck -> Node3D holding that cell's near MultiMeshInstance3Ds
	var hlod_jobs := {}           # Vector2i hck -> {aabb, have_aabb, casts_shadow, buckets: {[mat, has_tan] -> Array}}
	var room_cull_on := not OS.get_cmdline_user_args().has("--no-room-cull")
	var blind_lots: Array = []
	var win_mmis: Array = []
	var ex_mmis: Array = []
	for pid0 in batch_keys:
		var pid := str(pid0)
		var kit_id_b := pid.get_slice(":", 0)
		var P2: Dictionary = protos[pid]
		_indoor_split(P2)   # THE INDOOR LAYERS, the first time a plan lays this piece
		var lots_list: Array = batches[pid]
		var proto_aabb: AABB = P2.get("aabb", AABB(Vector3(-4.0, 0.0, -4.0), Vector3(8.0, 6.0, 8.0)))
		var proto_rad := proto_aabb.size.length() * 0.5
		var proto_no_hlod := kit_id_b == "tempest"
		if not proto_no_hlod and hlod_on:
			for L_sp: Variant in lots_list:
				if str((L_sp as Dictionary).get("spoke", "")) != "":
					proto_no_hlod = true
					break
		var surfs: Array = P2["surfaces"]
		var blind_surfs: Array = []
		if room_cull_on and not birdseye_lightweight:
			for si_b in surfs.size():
				var surf_b: Dictionary = surfs[si_b]
				if not surf_b.has("indoor") or int((surf_b["indoor"] as Dictionary).get("n_blind", 0)) <= 0:
					continue
				var bm := _surface_mesh(surf_b, mesh_lods and _lods_wanted(), "blind")
				if bm != null:
					var r_fam := str(surf_b.get("fam", "")) if surf_b.get("fam", null) != null else ""
					blind_surfs.append({
						"mesh": bm,
						"is_wall_mural": _is_wall_mural_fam(r_fam),
						"base_mat": surf_b.get("material"),
					})
		if not blind_surfs.is_empty():
			for L_bl_v: Variant in lots_list:
				var L_bl: Dictionary = L_bl_v
				var lxf := _lot_transform(L_bl)
				blind_lots.append({
					"xf": lxf,
					"inv_xf": lxf.affine_inverse(),
					"box": proto_aabb,
					"center": lxf * proto_aabb.get_center(),
					"radius": proto_rad,
					"pid": pid,
					"kit": kit_id_b,
					"mural": str(L_bl.get("mural", "")),
					"surfs": blind_surfs,
					"on": false,
					"node": null,
				})
		var parsed_im := KratorKits.parse_key(pid.split("#")[0], default_kit)
		var kid_im := str(parsed_im.get("kitId", default_kit))
		for si in surfs.size():
			var surf: Dictionary = surfs[si]
			if birdseye_lightweight and (bool(surf.get("non_structural", false)) or bool(surf.get("glass", false))):
				continue
			var raw_sfam := str(surf.get("fam", "")) if surf.get("fam", null) != null else ""
			var is_wall_mural := _is_wall_mural_fam(raw_sfam)
			var sub_groups := {}
			if is_wall_mural:
				for L_m in lots_list:
					var mk := str((L_m as Dictionary).get("mural", ""))
					if not sub_groups.has(mk):
						sub_groups[mk] = []
					(sub_groups[mk] as Array).append(L_m)
			else:
				sub_groups[""] = lots_list
			var sub_keys: Array = sub_groups.keys()
			sub_keys.sort()
			for mk_v in sub_keys:
				var mk_s := str(mk_v)
				var sub_lots: Array = sub_groups[mk_s]
				# one GPU mesh a surface (its pack material); a mural group draws that same mesh with its mural as the
				# instance's material override instead of a second copy of the mesh per mural
				# Exterior ("ex") first, windowed interior ("in") second; windowless ("blind") is omitted from outside MultiMeshes
				# unless --no-room-cull is active.
				var parts: Array = []
				if surf.has("indoor"):
					var part_names: Array = ["ex", "in"] if room_cull_on else ["ex", "in", "blind"]
					for part: String in part_names:
						if int((surf["indoor"] as Dictionary).get("n_" + part, 0)) > 0:
							var pm := _surface_mesh(surf, mesh_lods and _lods_wanted(), part)
							if pm != null:
								parts.append([pm, 1 if part == "ex" else KitLighting.BOTH_LAYERS, "_" + part])
				else:
					var whole := _surface_mesh(surf, mesh_lods and _lods_wanted())
					if whole != null:
						parts.append([whole, KitLighting.BOTH_LAYERS if bool(P2.get("indoor", false)) else 1, ""])
				if parts.is_empty():
					continue
				var mural_ov: Material = null
				if mk_s != "":
					mural_ov = _mural_override_mat(kit_id_b, mk_s, surf["material"])
				# glass beyond the interior-map distance (or flagged, or all of it) draws with the kit's interior-mapping
				# material as its own batch; the near panes keep the pack glass
				var is_gl := bool(surf.get("glass", false))
				var near_lots: Array = []
				var imap_lots: Array = []
				if is_gl and enable_interior_mapping:
					for lot_v in sub_lots:
						var lot_c: Dictionary = lot_v
						var force_im := interior_map_all or bool(lot_c.get("interior_map", false))
						if not force_im and use_interior_map_distance:
							force_im = _lot_transform(lot_c).origin.distance_to(interior_map_origin) >= interior_map_distance
						if force_im:
							imap_lots.append(lot_c)
						else:
							near_lots.append(lot_c)
				else:
					near_lots = sub_lots
				var groups := [[near_lots, mural_ov, ""]]
				if not imap_lots.is_empty():
					groups.append([imap_lots, KratorInteriorMap.material_for_kit(kid_im, {"use_world_uv": true}), "_imap"])
					n_imap_batches += 1
				for grp in groups:
					var g_lots: Array = grp[0]
					if g_lots.is_empty():
						continue
					var g_ov: Material = grp[1]
					var g_sfx := str(grp[2])
					# CHUNKS (chunk_m > 0, the open world): one MultiMesh a proto surface per chunk_m cell instead of one across
					# the whole town, so frustum, distance and shadow-cascade culling can drop the far ones (Erehwon City's 8,500
					# town-wide MultiMeshes drew 43 M primitives a frame, every instance in every shadow cascade)
					var cells := {}
					if eff_chunk_m > 0.0:
						for L_c in g_lots:
							var Lc: Dictionary = L_c
							var ck := Vector2i(floori(float(Lc.get("x", 0.0)) / eff_chunk_m), floori(float(Lc.get("z", 0.0)) / eff_chunk_m))
							if not cells.has(ck):
								cells[ck] = []
							(cells[ck] as Array).append(Lc)
					else:
						cells[Vector2i.ZERO] = g_lots
					var small := bool(surf.get("non_structural", false)) or bool(surf.get("glass", false))
					var sfx := ("_" + mk_s) if mk_s != "" else ""
					var surf_hlod: Array = surf.get("_hlod", []) if (hlod_on and not proto_no_hlod and g_sfx != "_imap" and surf.has("_hlod")) else []
					var surf_has_hlod := not surf_hlod.is_empty()
					var eff_mat: Material = g_ov if g_ov != null else (surf.get("material") as Material)
					var hlod_has_t := surf_has_hlod and surf_hlod[Mesh.ARRAY_TANGENT] is PackedFloat32Array and not (surf_hlod[Mesh.ARRAY_TANGENT] as PackedFloat32Array).is_empty()
					var bkey: Array = [eff_mat, hlod_has_t]
					for ck_v in cells.keys():
						var ck_i: Vector2i = ck_v
						var c_lots: Array = cells[ck_v]
						var mmi_parent: Node3D = inst_parent
						var hck := Vector2i(floori(float(ck_i.x) / float(hlod_mult)), floori(float(ck_i.y) / float(hlod_mult)))
						if surf_has_hlod:
							if not hlod_near_holders.has(hck):
								var nh := Node3D.new()
								nh.name = "NearHLOD_%d_%d" % [hck.x, hck.y]
								inst_parent.add_child(nh)
								hlod_near_holders[hck] = nh
							mmi_parent = hlod_near_holders[hck] as Node3D
						var c_xfs: Array[Transform3D] = []
						c_xfs.resize(c_lots.size())
						var y_sum_c := 0.0
						var batch_ctr := Vector3.ZERO
						for li_x in c_lots.size():
							var L_x: Dictionary = c_lots[li_x]
							var l_tr := _lot_transform(L_x)
							c_xfs[li_x] = l_tr
							y_sum_c += float(L_x.get("y", 0.0))
							batch_ctr += l_tr.origin
						batch_ctr /= float(maxi(1, c_lots.size()))
						var batch_rad := eff_chunk_m * 0.71 + proto_rad if eff_chunk_m > 0.0 else proto_rad
						if eff_chunk_m <= 0.0 and c_xfs.size() > 1:
							for xf_r: Transform3D in c_xfs:
								batch_rad = maxf(batch_rad, xf_r.origin.distance_to(batch_ctr) + proto_rad)
						var any_casts_c := false
						var part_aabb := AABB()
						var have_paabb := false
						for part_v: Variant in parts:
							var single: ArrayMesh = (part_v as Array)[0]
							var part_sfx := str((part_v as Array)[2])
							var sa := single.get_aabb()
							if part_sfx != "_in":
								part_aabb = sa if not have_paabb else part_aabb.merge(sa)
								have_paabb = true
							var mm := MultiMesh.new()
							mm.transform_format = MultiMesh.TRANSFORM_3D
							mm.mesh = single
							mm.instance_count = c_lots.size()
							for li in c_lots.size():
								mm.set_instance_transform(li, c_xfs[li])
							var mmi := MultiMeshInstance3D.new()
							if g_ov != null:
								mmi.material_override = g_ov
							mmi.name = (pid + "_s" + str(si) + sfx + g_sfx + part_sfx + ("_c%d_%d" % [ck_i.x, ck_i.y] if eff_chunk_m > 0.0 else "")).validate_node_name()
							mmi.multimesh = mm
							mmi.layers = int((part_v as Array)[1])
							if part_sfx != "":
								mmi.set_meta("krator_indoor_part", part_sfx.substr(1))
							if birdseye_lightweight or part_sfx == "_in" or bool(surf.get("non_structural", false)) or (shadow_min_h > 0.0 and sa.end.y < shadow_min_h):
								# Indoor linings ("_in") sit inside the double-sided exterior shell ("_ex") which already casts the building's sun shadow
								mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
							else:
								mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
								any_casts_c = true
							if room_cull_on and part_sfx == "_in" and window_interior_m > 0.0:
								# Windowed interiors draw only when close enough to see through windows; lifted in cutaway mode
								var win_end := window_interior_m + batch_rad
								mmi.visibility_range_end = win_end
								mmi.visibility_range_end_margin = 8.0
								win_mmis.append([mmi, win_end])
							elif eff_chunk_m > 0.0 and small and small_vis_m > 0.0:
								# trim, glass and decor fade out past small_vis_m (from the chunk's centre, so a chunk's half-diagonal more)
								mmi.visibility_range_end = small_vis_m + eff_chunk_m * 0.71
								mmi.visibility_range_end_margin = 20.0
							if room_cull_on and part_sfx == "_ex":
								ex_mmis.append([mmi, batch_ctr, batch_rad])
							mmi.set_meta("krator_proto", pid)
							mmi.set_meta("krator_count", c_lots.size())
							mmi_parent.add_child(mmi)
							mm_nodes += 1
							if sh_on and mmi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
								if not sh_casters.has(ck_v):
									sh_casters[ck_v] = []
								(sh_casters[ck_v] as Array).append(mmi)
						if surf_has_hlod:
							var hj: Dictionary
							if not hlod_jobs.has(hck):
								hj = {"aabb": AABB(), "have_aabb": false, "casts_shadow": false, "sub_cks": {}, "buckets": {}}
								hlod_jobs[hck] = hj
							else:
								hj = hlod_jobs[hck]
							(hj["sub_cks"] as Dictionary)[ck_i] = true
							if any_casts_c:
								hj["casts_shadow"] = true
							var bdict: Dictionary = hj["buckets"]
							if not bdict.has(bkey):
								bdict[bkey] = []
							var blist: Array = bdict[bkey]
							blist.append([surf_hlod, c_xfs])
							if have_paabb:
								var c_bb: AABB = hj["aabb"]
								var have_cb := bool(hj["have_aabb"])
								for xf_h: Transform3D in c_xfs:
									var wa := xf_h * part_aabb
									c_bb = wa if not have_cb else c_bb.merge(wa)
									have_cb = true
								hj["aabb"] = c_bb
								hj["have_aabb"] = have_cb

	var sh_chunks := 0
	if sh_on and not sh_casters.is_empty():
		sh_chunks = _build_shadow_stand_ins(root, inst_parent, batches, batch_keys, sh_casters, eff_chunk_m)

	var hlod_chunks := 0
	if hlod_on and not hlod_jobs.is_empty():
		hlod_chunks = _build_hlod_cells(root, inst_parent, hlod_jobs, hlod_near_holders, sh_on)

	if room_cull_on and (not blind_lots.is_empty() or not win_mmis.is_empty() or not ex_mmis.is_empty()):
		root.set_meta("blind_interiors", {
			"city": self,
			"lots": blind_lots,
			"win_mmis": win_mmis,
			"ex_mmis": ex_mmis,
			"holder": null,
			"was_cutaway": false,
			"last_pos": Vector3.INF,
			"last_p0": Vector3.INF,
			"last_n": -1,
			"active_count": 0,
		})

	var light_rig := {}
	var lit_buildings := 0
	if enable_lighting:
		light_rig = KitLighting.create_rig(root, "Lights")
		if lazy_lighting:
			light_rig["lazy"] = true
			light_rig["full_m"] = light_full_m
			light_rig["fade_m"] = light_fade_m
		for pid0 in batch_keys:
			var pid := str(pid0)
			var P3: Dictionary = protos[pid]
			var pmeta3: Dictionary = P3.get("meta", {})
			var lmeta: Dictionary = pmeta3.get("lighting", {})
			if lmeta.is_empty():
				continue
			var fixtures: Array = lmeta.get("fixtures", [])
			if fixtures.is_empty() and not bool(lmeta.get("enclosed", false)):
				continue
			var parsed_pid := KratorKits.parse_key(pid.split("#")[0], default_kit)
			var kid3 := str(parsed_pid.get("kitId", default_kit))
			var raw_k3 := str(parsed_pid.get("key", ""))
			var lots_list3: Array = batches[pid]
			for li3 in lots_list3.size():
				var lot3: Dictionary = lots_list3[li3]
				var lid3 := str(lot3.get("tag", lot3.get("id", "%s_%d" % [raw_k3, li3])))
				KitLighting.add_building_lights(light_rig, {
					"id": lid3,
					"kit_id": kid3,
					"piece_key": raw_k3,
					"transform": _lot_transform(lot3),
					"lighting": lmeta,
					# THE INDOOR LAYERS: a cut piece's lamps in its enclosed rooms light the indoor layer only
					"indoor_rooms": P3.get("indoor_rooms", PackedFloat32Array()) if bool(P3.get("indoor", false)) else PackedFloat32Array(),
				})
				lit_buildings += 1
		if not lazy_lighting:
			KitLighting.update_rig(light_rig, Vector3.ZERO, 0.35, KitLighting.MODE_AUTO, 0.0)
		root.set_meta("lighting_rig", light_rig)

	var door_rig := {}
	if enable_fixtures:
		door_rig = KratorKitDoors.create_rig(root, "Doors")
		if lazy_doors:
			door_rig["lazy"] = true
			door_rig["stream_m"] = door_stream_m
		for pid0_d in batch_keys:
			var pid_d := str(pid0_d)
			var P_d: Dictionary = protos[pid_d]
			var pmeta_d: Dictionary = P_d.get("meta", {})
			var lmeta_d: Dictionary = pmeta_d.get("lighting", {})
			if lmeta_d.is_empty():
				continue
			var parsed_d := KratorKits.parse_key(pid_d.split("#")[0], default_kit)
			var kid_d := str(parsed_d.get("kitId", default_kit))
			var raw_kd := str(parsed_d.get("key", ""))
			var lots_d: Array = batches[pid_d]
			for li_d in lots_d.size():
				var lot_d: Dictionary = lots_d[li_d]
				var lid_d := str(lot_d.get("tag", lot_d.get("id", "%s_%d" % [raw_kd, li_d])))
				KratorKitDoors.add_building_doors(door_rig, {
					"id": lid_d,
					"kit_id": kid_d,
					"piece_key": raw_kd,
					"building_name": str(pmeta_d.get("name", raw_kd)),
					"transform": _lot_transform(lot_d),
					"lighting": lmeta_d,
				}, true)
		root.set_meta("door_rig", door_rig)
	# what the first lamps and doors round the eye would read on the main thread, read here when this is a worker
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		if lazy_doors and not door_rig.is_empty():
			KratorKitDoors.warm(door_rig)
		if lazy_lighting and not light_rig.is_empty():
			KitLighting.warm()

	var fountains_parent := Node3D.new()
	fountains_parent.name = "Fountains"
	var total_fountains := 0
	if enable_fixtures:
		for pid0_f in batch_keys:
			var pid_f := str(pid0_f)
			var P_f: Dictionary = protos[pid_f]
			var pmeta_f: Dictionary = P_f.get("meta", {})
			var lmeta_f: Dictionary = pmeta_f.get("lighting", {})
			var fnt_arr: Array = lmeta_f.get("fountains", []) if lmeta_f.get("fountains") is Array else []
			if fnt_arr.is_empty():
				continue
			var lots_f: Array = batches[pid_f]
			for li_f in lots_f.size():
				var lot_f: Dictionary = lots_f[li_f]
				var fnode := KratorKitFountains.build_fountains_for_proto(fnt_arr, 150.0)
				if fnode != null:
					fnode.transform = _lot_transform(lot_f)
					fountains_parent.add_child(fnode)
					total_fountains += fnt_arr.size()
	if total_fountains > 0:
		root.add_child(fountains_parent)
	else:
		fountains_parent.free()

	if not massing.is_empty():
		var box := BoxMesh.new()
		box.size = Vector3.ONE
		var mmat := StandardMaterial3D.new()
		mmat.albedo_color = Color(0.72, 0.66, 0.58)
		mmat.roughness = 0.92
		var mmm := MultiMesh.new()
		mmm.transform_format = MultiMesh.TRANSFORM_3D
		mmm.mesh = box
		mmm.instance_count = massing.size()
		for mi2 in massing.size():
			var ML: Dictionary = massing[mi2]
			var w := float(ML.get("w", 6.0))
			var d := float(ML.get("d", 6.0))
			var h := float(ML.get("h", 6.0))
			var tr := _lot_transform(ML, Vector3(w, h, d))
			tr.origin.y += h * 0.5
			mmm.set_instance_transform(mi2, tr)
		var mass_node := MultiMeshInstance3D.new()
		mass_node.name = "MassingFallback"
		mass_node.multimesh = mmm
		mass_node.material_override = mmat
		root.add_child(mass_node)

	# BUILDING OCCLUDERS (krator/occluders.gd): one merged occluder a chunk from the standing lots' solid ranges
	KratorOccluders.plan_buildings(root, protos, batches, massing, eff_chunk_m, plan)

	root.set_meta("report", {
		"standing_lots": standing.size(),
		"used_kits": used_kits,
		"loaded_kits": loaded_kits.keys(),
		"missing_kits": missing_kits.keys(),
		"multimesh_nodes": mm_nodes,
		"interior_map_batches": n_imap_batches,
		"constructing_nodes": n_constructing,
		"massing_lots": massing.size(),
		"lit_buildings": lit_buildings,
		"light_fixtures": int(light_rig.get("total_fixtures", 0)),
		"doors": (door_rig.get("doors", []) as Array).size(),
		"shadow_chunks": sh_chunks,
		"hlod_chunks": hlod_chunks,
	})
	return root


## THE SHADOW STAND-INS (see shadow_near_m): a shadow-only box MultiMesh a chunk, hidden until update_lighting finds the
## chunk past shadow_near_m; the chunks' records on the root's "shadow_chunks" meta. Returns the chunks given stand-ins
func _build_shadow_stand_ins(root: Node3D, inst_parent: Node3D, batches: Dictionary, batch_keys: Array, sh_casters: Dictionary, p_chunk_m: float = -1.0) -> int:
	var cm := p_chunk_m if p_chunk_m >= 0.0 else chunk_m
	var bounds := {}   # pid -> its structural surfaces' AABB, in the lot's frame
	for pid_v in batch_keys:
		var pid := str(pid_v)
		var have := false
		var bb := AABB()
		for surf_v in (protos[pid]["surfaces"] as Array):
			var surf: Dictionary = surf_v
			if bool(surf.get("non_structural", false)) or bool(surf.get("glass", false)):
				continue
			for smk: String in ["_sm_", "_sm_in", "_sm_ex"]:   # a cut surface's two parts (THE INDOOR LAYERS)
				var sm: ArrayMesh = surf.get(smk, null)
				if sm == null:
					continue
				var a := sm.get_aabb()
				bb = a if not have else bb.merge(a)
				have = true
		if have and bb.size.x > 0.5 and bb.size.y > 0.5 and bb.size.z > 0.5:
			bounds[pid] = bb
	var per := {}   # chunk -> [box transforms, y sum]
	for pid_v in batch_keys:
		var pid := str(pid_v)
		if not bounds.has(pid):
			continue
		var bb: AABB = bounds[pid]
		var c := bb.get_center()
		var sz := Vector3(bb.size.x * SHADOW_BOX_XZ, bb.size.y * SHADOW_BOX_Y, bb.size.z * SHADOW_BOX_XZ)
		var box_xf := Transform3D(Basis.from_scale(sz), Vector3(c.x, bb.position.y + sz.y * 0.5, c.z))
		for L_v in (batches[pid] as Array):
			var L: Dictionary = L_v
			var ck := Vector2i(floori(float(L.get("x", 0.0)) / cm), floori(float(L.get("z", 0.0)) / cm))
			if not sh_casters.has(ck):
				continue
			if not per.has(ck):
				per[ck] = [[], 0.0]
			(per[ck][0] as Array).append(_lot_transform(L) * box_xf)
			per[ck][1] = float(per[ck][1]) + float(L.get("y", 0.0))
	var box := BoxMesh.new()
	var recs: Array = []
	for ck_v in per.keys():
		var ck: Vector2i = ck_v
		var xfs: Array = per[ck][0]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		var px := MultiMeshInstance3D.new()
		px.name = "ShadowStandIn_c%d_%d" % [ck.x, ck.y]
		px.multimesh = mm
		px.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		px.visible = false
		inst_parent.add_child(px)
		recs.append({"ck": ck, "proxy": px, "casters": sh_casters[ck], "near": true,
			"c": Vector3((float(ck.x) + 0.5) * cm, float(per[ck][1]) / float(xfs.size()), (float(ck.y) + 0.5) * cm)})
	root.set_meta("shadow_chunks", {"near_m": shadow_near_m, "chunks": recs})
	return recs.size()


## Merge one HLOD cell's material buckets into CPU surface arrays (pure, safe on WorkerThreadPool).
static func _build_one_hlod_cell_cpu(job: Dictionary) -> Array:
	var bdict: Dictionary = job["buckets"]
	var out_surfs: Array = []   # [[arrays, material], ...]
	for bkey_v: Variant in bdict.keys():
		var bkey: Array = bkey_v
		var mat: Material = bkey[0] as Material
		var items: Array = bdict[bkey]
		var any_n := false
		var any_uv := false
		var any_t := false
		var any_c := false
		var tot_v := 0
		var tot_i := 0
		for it_v: Variant in items:
			var it: Array = it_v
			var ha: Array = it[0]
			var xfs: Array = it[1]
			var sv: PackedVector3Array = ha[Mesh.ARRAY_VERTEX]
			var si: PackedInt32Array = ha[Mesh.ARRAY_INDEX]
			var nv := sv.size()
			var ni := si.size()
			var cnt := xfs.size()
			if nv == 0 or ni == 0 or cnt == 0:
				continue
			tot_v += nv * cnt
			tot_i += ni * cnt
			if ha[Mesh.ARRAY_NORMAL] is PackedVector3Array and (ha[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == nv:
				any_n = true
			if ha[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (ha[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == nv:
				any_uv = true
			if ha[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (ha[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv * 4:
				any_t = true
			if ha[Mesh.ARRAY_COLOR] is PackedColorArray and (ha[Mesh.ARRAY_COLOR] as PackedColorArray).size() == nv:
				any_c = true
		if tot_v == 0 or tot_i == 0:
			continue
		var dst_v := PackedVector3Array()
		var dst_n := PackedVector3Array()
		var dst_uv := PackedVector2Array()
		var dst_t := PackedFloat32Array()
		var dst_c := PackedColorArray()
		var dst_i := PackedInt32Array()
		dst_i.resize(tot_i)
		if any_t:
			dst_t.resize(tot_v * 4)
		var v_base := 0
		var i_pos := 0
		for it_v2: Variant in items:
			var it2: Array = it_v2
			var ha2: Array = it2[0]
			var xfs2: Array = it2[1]
			var sv2: PackedVector3Array = ha2[Mesh.ARRAY_VERTEX]
			var si2: PackedInt32Array = ha2[Mesh.ARRAY_INDEX]
			var nv2 := sv2.size()
			var ni2 := si2.size()
			if nv2 == 0 or ni2 == 0:
				continue
			var has_n2 := ha2[Mesh.ARRAY_NORMAL] is PackedVector3Array and (ha2[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == nv2
			var sn2: PackedVector3Array = ha2[Mesh.ARRAY_NORMAL] if has_n2 else PackedVector3Array()
			var has_uv2 := ha2[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (ha2[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == nv2
			var suv2: PackedVector2Array = ha2[Mesh.ARRAY_TEX_UV] if has_uv2 else PackedVector2Array()
			var has_t2 := ha2[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (ha2[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv2 * 4
			var st2: PackedFloat32Array = ha2[Mesh.ARRAY_TANGENT] if has_t2 else PackedFloat32Array()
			var has_c2 := ha2[Mesh.ARRAY_COLOR] is PackedColorArray and (ha2[Mesh.ARRAY_COLOR] as PackedColorArray).size() == nv2
			var sc2: PackedColorArray = ha2[Mesh.ARRAY_COLOR] if has_c2 else PackedColorArray()
			var fill_n := PackedVector3Array()
			if any_n and not has_n2:
				fill_n.resize(nv2)
				fill_n.fill(Vector3.UP)
			var fill_uv := PackedVector2Array()
			if any_uv and not has_uv2:
				fill_uv.resize(nv2)
				fill_uv.fill(Vector2.ZERO)
			var fill_c := PackedColorArray()
			if any_c and not has_c2:
				fill_c.resize(nv2)
				fill_c.fill(Color.WHITE)
			for xf_v: Variant in xfs2:
				var xf: Transform3D = xf_v
				dst_v.append_array(xf * sv2)
				if any_n:
					if has_n2:
						dst_n.append_array(Transform3D(xf.basis, Vector3.ZERO) * sn2)
					else:
						dst_n.append_array(fill_n)
				if any_uv:
					dst_uv.append_array(suv2 if has_uv2 else fill_uv)
				if any_c:
					dst_c.append_array(sc2 if has_c2 else fill_c)
				if any_t:
					var t_off := v_base * 4
					if has_t2:
						var bx := xf.basis.x
						var by := xf.basis.y
						var bz := xf.basis.z
						for ti in range(nv2):
							var s4 := ti * 4
							var tx := st2[s4]
							var ty := st2[s4 + 1]
							var tz := st2[s4 + 2]
							var d4 := t_off + s4
							dst_t[d4] = bx.x * tx + by.x * ty + bz.x * tz
							dst_t[d4 + 1] = bx.y * tx + by.y * ty + bz.y * tz
							dst_t[d4 + 2] = bx.z * tx + by.z * ty + bz.z * tz
							dst_t[d4 + 3] = st2[s4 + 3]
					else:
						for ti in range(nv2):
							var d4 := t_off + ti * 4
							dst_t[d4] = 1.0
							dst_t[d4 + 3] = 1.0
				for ki in range(ni2):
					dst_i[i_pos + ki] = si2[ki] + v_base
				i_pos += ni2
				v_base += nv2
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = dst_v
		if any_n:
			arr[Mesh.ARRAY_NORMAL] = dst_n
		if any_uv:
			arr[Mesh.ARRAY_TEX_UV] = dst_uv
		if any_t:
			arr[Mesh.ARRAY_TANGENT] = dst_t
		if any_c:
			arr[Mesh.ARRAY_COLOR] = dst_c
		arr[Mesh.ARRAY_INDEX] = dst_i
		out_surfs.append([arr, mat])
	return out_surfs


## Merge one HLOD cell's material buckets and run meshoptimizer LOD generation on ImporterMesh (100% pure CPU, zero RenderingServer RIDs, safe on WorkerThreadPool).
static func _build_one_hlod_cell_prep(job: Dictionary, gen_lods: bool) -> Array:
	var surfs_out := _build_one_hlod_cell_cpu(job)
	if surfs_out.is_empty():
		return [null, [], 0]
	var cell_bytes := 0
	if gen_lods:
		var im := ImporterMesh.new()
		for so_v: Variant in surfs_out:
			var so: Array = so_v
			var arr: Array = so[0]
			var mat: Material = so[1] as Material
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, mat)
			cell_bytes += KratorCook.mesh_bytes(arr)
		im.generate_lods(25.0, 60.0, [])
		return [im, [], cell_bytes]
	for so_v2: Variant in surfs_out:
		cell_bytes += KratorCook.mesh_bytes((so_v2 as Array)[0] as Array)
	return [null, surfs_out, cell_bytes]


static func _finalize_hlod_cell_mesh(prep: Array) -> ArrayMesh:
	var im: ImporterMesh = prep[0] as ImporterMesh
	var surfs_out: Array = prep[1]
	if im == null and surfs_out.is_empty():
		return null
	var alone := DisplayServer.get_name() == "headless"
	if alone:
		KratorCook._made_mx.lock()
	var am: ArrayMesh = null
	if im != null:
		am = im.get_mesh()
	else:
		am = ArrayMesh.new()
		var si_out := 0
		for so_v: Variant in surfs_out:
			var so: Array = so_v
			var arr: Array = so[0]
			var mat: Material = so[1] as Material
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			if mat != null:
				am.surface_set_material(si_out, mat)
			si_out += 1
	if alone:
		KratorCook._made_mx.unlock()
	return am


## THE FAR HLOD CELLS: one material-merged, distance-LOD'd MeshInstance3D per HLOD cell (layers = 1),
## hidden until update_hlod finds the cell past hlod_near_m (and all its sub-chunk ShadowStandIns active).
func _build_hlod_cells(root: Node3D, inst_parent: Node3D, hlod_jobs: Dictionary, hlod_near_holders: Dictionary, sh_on: bool) -> int:
	var keys: Array = hlod_jobs.keys()
	var results: Array = []
	results.resize(keys.size())
	var gen_lods := mesh_lods and _lods_wanted()
	if keys.size() >= 4:
		var work := func(i: int) -> void:
			results[i] = _build_one_hlod_cell_prep(hlod_jobs[keys[i]] as Dictionary, gen_lods)
		var gid := WorkerThreadPool.add_group_task(work, keys.size(), maxi(2, OS.get_processor_count() / 2), true, "city hlod")
		WorkerThreadPool.wait_for_group_task_completion(gid)
	else:
		for i in range(keys.size()):
			results[i] = _build_one_hlod_cell_prep(hlod_jobs[keys[i]] as Dictionary, gen_lods)

	var sh_by_ck := {}
	if sh_on and root.has_meta("shadow_chunks"):
		var S_meta: Dictionary = root.get_meta("shadow_chunks")
		for srec_v: Variant in (S_meta.get("chunks", []) as Array):
			var srec: Dictionary = srec_v
			if srec.has("ck"):
				sh_by_ck[srec["ck"]] = srec

	var recs: Array = []
	for i in range(keys.size()):
		var hck: Vector2i = keys[i]
		var res: Array = results[i]
		var am := _finalize_hlod_cell_mesh(res)
		var cell_bytes := int(res[2])
		if am == null or am.get_surface_count() == 0:
			continue
		var hj: Dictionary = hlod_jobs[hck]
		KratorCook.upload_throttle(cell_bytes)
		var mi := MeshInstance3D.new()
		mi.name = "HLOD_c%d_%d" % [hck.x, hck.y]
		mi.mesh = am
		mi.layers = 1
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (sh_on or not bool(hj["casts_shadow"])) else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		inst_parent.add_child(mi)
		var sh_recs: Array = []
		if sh_on:
			for sck_v: Variant in (hj["sub_cks"] as Dictionary).keys():
				if sh_by_ck.has(sck_v):
					sh_recs.append(sh_by_ck[sck_v])
		recs.append({
			"hlod": mi,
			"near_node": hlod_near_holders[hck],
			"aabb": hj["aabb"],
			"sh_recs": sh_recs,
			"near": true,
		})
	if not recs.is_empty():
		root.set_meta("hlod_chunks", {"near_m": hlod_near_m, "chunks": recs})
	return recs.size()


## THE FAR HLOD CELLS' switch (see hlod_near_m), from update_lighting: any HLOD cell whose nearest
## building is past hlod_near_m (with HLOD_HYST_M hysteresis) AND whose sub-chunk ShadowStandIns are
## already active hides its near MultiMeshes and shows its material-merged HLOD ArrayMesh.
static func update_hlod(city_root: Node3D, cam_pos: Vector3) -> int:
	if city_root == null or not city_root.has_meta("hlod_chunks") or not city_root.is_inside_tree():
		return 0
	var H: Dictionary = city_root.get_meta("hlod_chunks")
	var near_m := float(H["near_m"])
	var cam_local := city_root.global_transform.affine_inverse() * cam_pos
	var far_n := 0
	for rec_v: Variant in (H["chunks"] as Array):
		var rec: Dictionary = rec_v
		var hlod: MeshInstance3D = rec["hlod"] as MeshInstance3D
		var near_nd: Node3D = rec["near_node"] as Node3D
		if not is_instance_valid(hlod) or not hlod.is_inside_tree() or not is_instance_valid(near_nd) or not near_nd.is_inside_tree():
			continue
		var bb: AABB = rec["aabb"]
		var clamped := cam_local.clamp(bb.position, bb.end)
		var d := cam_local.distance_to(clamped)
		var near := bool(rec["near"])
		var want := d < near_m + (HLOD_HYST_M if near else -HLOD_HYST_M)
		if not want:
			for sr_v: Variant in (rec["sh_recs"] as Array):
				if bool((sr_v as Dictionary)["near"]):
					want = true
					break
		if want != near:
			rec["near"] = want
			near_nd.visible = want
			hlod.visible = not want
		if not want:
			far_n += 1
	return far_n


## THE SHADOW STAND-INS' switch (see shadow_near_m), from update_lighting: a chunk past shadow_near_m (with SHADOW_HYST_M
## either way) casts by its boxes, a nearer one by its surfaces. Returns the chunks now casting by their boxes
static func update_shadow_stand_ins(city_root: Node3D, cam_pos: Vector3) -> int:
	if not city_root.has_meta("shadow_chunks"):
		return 0
	var S: Dictionary = city_root.get_meta("shadow_chunks")
	var near_m := float(S["near_m"])
	var far_n := 0
	for rec_v in (S["chunks"] as Array):
		var rec: Dictionary = rec_v
		var px: MultiMeshInstance3D = rec["proxy"]
		if not is_instance_valid(px) or not px.is_inside_tree():
			continue
		var near := bool(rec["near"])
		var d := (px.global_transform * (rec["c"] as Vector3)).distance_to(cam_pos)
		var want := d < near_m + (SHADOW_HYST_M if near else -SHADOW_HYST_M)
		if want != near:
			rec["near"] = want
			px.visible = not want
			var cs := GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if want else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for m_v in (rec["casters"] as Array):
				var m := m_v as GeometryInstance3D
				if m != null and is_instance_valid(m):
					m.cast_shadow = cs
		if not want:
			far_n += 1
	return far_n


static func update_doors(city_root: Node3D, dt: float) -> int:
	if city_root == null or not city_root.has_meta("door_rig"):
		return 0
	var drig: Dictionary = city_root.get_meta("door_rig")
	return KratorKitDoors.tick(drig, dt)


## the last update_lighting's parts in microseconds (esper.gd --light-prof prints them): stand_ins, doors, rig
static var last_us := {}


## `budget_ms` (>= 0): the doors and the lamps made in this call, each held to it; last_waiting: how many are left for the next
static var last_waiting := 0


static func update_interiors(city_root: Node3D, cam_pos: Vector3, viewers: PackedVector3Array = PackedVector3Array(), cutaway := false) -> int:
	if city_root == null or not is_instance_valid(city_root) or not city_root.is_inside_tree() or not city_root.has_meta("blind_interiors"):
		return 0
	var B: Dictionary = city_root.get_meta("blind_interiors")
	var cut := cutaway or cutaway_active
	var pts: PackedVector3Array = viewers if not viewers.is_empty() else (active_viewers if not active_viewers.is_empty() else PackedVector3Array([cam_pos]))
	var p0 := pts[0] if not pts.is_empty() else cam_pos
	if cut == bool(B.get("was_cutaway", false)) and pts.size() == int(B.get("last_n", -1)) \
			and cam_pos.distance_squared_to(B.get("last_pos", Vector3.INF)) < 0.09 \
			and p0.distance_squared_to(B.get("last_p0", Vector3.INF)) < 0.09:
		return int(B.get("active_count", 0))
	B["last_pos"] = cam_pos
	B["last_p0"] = p0
	B["last_n"] = pts.size()
	var inv_city := city_root.global_transform.affine_inverse()
	var cam_local := inv_city * cam_pos
	var pts_local := PackedVector3Array()
	pts_local.resize(pts.size())
	for vi in pts.size():
		pts_local[vi] = inv_city * pts[vi]
	var raw_city: Variant = B.get("city", null)
	var city_obj: KratorMultikitCity = (raw_city as KratorMultikitCity) if (raw_city != null and is_instance_valid(raw_city)) else null
	var raw_holder: Variant = B.get("holder", null)
	var holder: Node3D = (raw_holder as Node3D) if (raw_holder != null and is_instance_valid(raw_holder)) else null
	var active_n := 0
	for rec_v: Variant in (B["lots"] as Array):
		var rec: Dictionary = rec_v
		var want := false
		var ctr: Vector3 = rec["center"]
		var rad := float(rec["radius"])
		if cut and cam_local.distance_to(ctr) <= CUTAWAY_R + rad:
			want = true
		if not want:
			var r_lim := rad + 2.5
			var r_lim2 := r_lim * r_lim
			for vp: Vector3 in pts_local:
				if vp.distance_squared_to(ctr) > r_lim2:
					continue
				var lp: Vector3 = (rec["inv_xf"] as Transform3D) * vp
				var bb: AABB = rec["box"]
				if lp.x >= bb.position.x - ENTRY_PAD_XZ and lp.x <= bb.end.x + ENTRY_PAD_XZ \
						and lp.z >= bb.position.z - ENTRY_PAD_XZ and lp.z <= bb.end.z + ENTRY_PAD_XZ \
						and lp.y >= bb.position.y - 0.65 and lp.y <= bb.end.y + ENTRY_PAD_Y:
					want = true
					break
		if want != bool(rec["on"]):
			rec["on"] = want
			if want:
				if holder == null or not is_instance_valid(holder):
					holder = Node3D.new()
					holder.name = "BlindInteriors"
					city_root.add_child(holder)
					B["holder"] = holder
				var lot_nd := Node3D.new()
				lot_nd.name = ("Blind_" + str(rec["pid"])).validate_node_name()
				lot_nd.transform = rec["xf"]
				var m_str := str(rec["mural"])
				var k_str := str(rec["kit"])
				var si_idx := 0
				for bs_v: Variant in (rec["surfs"] as Array):
					var bs: Dictionary = bs_v
					var mi := MeshInstance3D.new()
					mi.name = "b_%d" % si_idx
					mi.mesh = bs["mesh"]
					mi.layers = KitLighting.BOTH_LAYERS
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					if m_str != "" and bool(bs["is_wall_mural"]) and city_obj != null:
						var mov := city_obj._mural_override_mat(k_str, m_str, bs.get("base_mat"))
						if mov != null:
							mi.material_override = mov
					lot_nd.add_child(mi)
					si_idx += 1
				holder.add_child(lot_nd)
				rec["node"] = lot_nd
			else:
				var raw_old: Variant = rec.get("node", null)
				if raw_old != null and is_instance_valid(raw_old):
					(raw_old as Node).queue_free()
				rec["node"] = null
		if want:
			active_n += 1
	if cut or bool(B.get("was_cutaway", false)):
		for ex_v: Variant in (B.get("ex_mmis", []) as Array):
			var ex_r: Array = ex_v
			var raw_ex: Variant = ex_r[0]
			if raw_ex != null and is_instance_valid(raw_ex):
				var ex_m := raw_ex as MultiMeshInstance3D
				var hide_shell := cut and cam_local.distance_to(ex_r[1] as Vector3) <= CUTAWAY_R + float(ex_r[2])
				ex_m.visible = not hide_shell
		for wn_v: Variant in (B.get("win_mmis", []) as Array):
			var wn_r: Array = wn_v
			var raw_wn: Variant = wn_r[0]
			if raw_wn != null and is_instance_valid(raw_wn):
				var wn_m := raw_wn as MultiMeshInstance3D
				wn_m.visibility_range_end = 0.0 if cut else float(wn_r[1])
		B["was_cutaway"] = cut
	B["active_count"] = active_n
	return active_n


static func update_lighting(city_root: Node3D, cam_pos: Vector3, sun_alt_rad: float, override_mode := "auto", time_sec := 0.0, budget_ms := -1.0) -> Dictionary:
	last_waiting = 0
	if city_root == null:
		return {}
	var t0 := Time.get_ticks_usec()
	update_interiors(city_root, cam_pos)
	update_shadow_stand_ins(city_root, cam_pos)
	update_hlod(city_root, cam_pos)
	var t1 := Time.get_ticks_usec()
	last_us = {"stand_ins": t1 - t0, "doors": 0, "rig": 0}
	# lazy door rigs stream their leaves and colliders round the eye at the lighting's 4 Hz (KratorKitDoors.stream)
	if city_root.has_meta("door_rig"):
		var drig: Dictionary = city_root.get_meta("door_rig")
		if bool(drig.get("lazy", false)):
			var droot: Node3D = drig.get("root", null)
			if droot != null and is_instance_valid(droot) and droot.is_inside_tree():
				KratorKitDoors.stream(drig, droot.global_transform.affine_inverse() * cam_pos, float(drig.get("stream_m", 60.0)), budget_ms)
				last_waiting = int(drig.get("_waiting", 0))
	var t2 := Time.get_ticks_usec()
	last_us["doors"] = t2 - t1
	if not city_root.has_meta("lighting_rig"):
		return {}
	var rig: Dictionary = city_root.get_meta("lighting_rig")
	# the rig's building centres are in the city root's frame: the eye carried into it (an open-world settlement sits
	# kilometres from the scene's origin, under a floating-origin anchor)
	var cam_local := cam_pos
	var rig_root: Node3D = rig.get("root", null)
	if rig_root != null and is_instance_valid(rig_root) and rig_root.is_inside_tree():
		cam_local = rig_root.global_transform.affine_inverse() * cam_pos
	var res: Dictionary = KitLighting.update_rig(rig, cam_local, sun_alt_rad, override_mode, time_sec, budget_ms)
	last_waiting += int(rig.get("_waiting", 0))
	last_us["rig"] = Time.get_ticks_usec() - t2
	for k: String in ["us_mats", "us_buildings", "materialized", "visited", "indoor_mats", "active_buildings", "active_artificial_lights"]:
		last_us[k] = res.get(k, 0)
	last_us["pf"] = rig.get("_pf", {})
	return res
