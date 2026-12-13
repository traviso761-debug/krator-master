class_name KProtoArch
extends RefCounted
## Prototype Module 1: Procedural Building Architecture Upgrades (`godot/krator/proto/kproto_arch.gd`).
## Provides three reusable Godot 4.7.2 building systems:
##   1. `build_straight_skeleton_roof`: Event-driven 2D Weighted Straight-Skeleton roof generator (Felkel & Obdrzalek LAV
##      wavefront with both Edge-Collapse and Reflex-Split events) supporting convex, angled, L-shaped, and T-shaped
##      building footprints with eave overhang, world-metre slope-aligned tile UVs, underside soffits, and 3D ridge/hip caps.
##   2. `bake_mesh_cavity_curvature`: Welded-adjacency dihedral edge curvature + ground/concavity AO baker into `COLOR`
##      (`r = convex arris wear`, `g = ambient occlusion`, `b = concave valley/mortar dirt`) for `pom_cavity.gdshader`.
##   3. `build_room_atlas_texture` & `build_pom_material`: Composites a 2x2 Longsong PBR interior atlas for single-quad
##      raycast `interior_mapping.gdshader` windows, and derives heightfields from ashlar/brick maps for contact-shadowed POM.

const INTERIOR_MAPPING_SHADER := preload("res://shaders/proto/interior_mapping.gdshader")
const POM_CAVITY_SHADER := preload("res://shaders/proto/pom_cavity.gdshader")


# ======================================================================================================================
# 1. WEIGHTED STRAIGHT-SKELETON ROOF GENERATOR (Edge + Reflex-Split Wavefront LAV)
# ======================================================================================================================

## Builds a watertight, Vulkan CW-wound pitched roof mesh (+ underside soffit + 3D molded ridge/hip tile caps) over any
## simple 2D polygon `poly_xz` (ordered CCW in standard 2D (x, z) so +Y is up; auto-normalized if passed CW).
##   `edge_weights`: optional speed inverse per edge (1.0 = standard pitch `slope_tan`; >1.0 = steeper gable/mansard face).
## Returns `{mesh: ArrayMesh, ridge_mesh: ArrayMesh, skeleton_arcs: Array, apex_y: float, face_count: int, valley_count: int}`.
static func build_straight_skeleton_roof(
	poly_xz: PackedVector2Array,
	edge_weights: PackedFloat32Array,
	eave_y: float,
	slope_tan: float,
	overhang_m: float,
	mat_tile: Material,
	mat_soffit: Material,
	mat_ridge: Material
) -> Dictionary:
	var n_orig := poly_xz.size()
	if n_orig < 3:
		return {"mesh": ArrayMesh.new(), "ridge_mesh": ArrayMesh.new(), "skeleton_arcs": [], "apex_y": eave_y, "face_count": 0, "valley_count": 0}

	# Ensure standard 2D CCW orientation in (x, z): signed_area > 0 -> inward normal of edge (A->B) is (-dy, dx).normalized()
	var poly := PackedVector2Array()
	var weights := PackedFloat32Array()
	var area2 := 0.0
	for i in range(n_orig):
		var a := poly_xz[i]
		var b := poly_xz[(i + 1) % n_orig]
		area2 += a.x * b.y - b.x * a.y
	if area2 >= 0.0:
		for i in range(n_orig):
			poly.append(poly_xz[i])
			weights.append(maxf(edge_weights[i] if i < edge_weights.size() else 1.0, 0.15))
	else:
		# Reverse vertices and shift edge weights so edge i connects new poly[i] -> poly[i+1]
		for i in range(n_orig):
			var rev_i := n_orig - 1 - i
			poly.append(poly_xz[rev_i])
			var orig_edge := (rev_i - 1 + n_orig) % n_orig
			weights.append(maxf(edge_weights[orig_edge] if orig_edge < edge_weights.size() else 1.0, 0.15))

	# Precompute original edge frames (after outward eave overhang offset: t = -overhang_m)
	var edges: Array[Dictionary] = []
	for i in range(n_orig):
		var a := poly[i]
		var b := poly[(i + 1) % n_orig]
		var dir := (b - a).normalized()
		var n_in := Vector2(-dir.y, dir.x) # inward unit normal for 2D CCW polygon
		var spd := 1.0 / weights[i]        # wavefront inward speed per unit roof height/slope time
		edges.append({
			"id": i,
			"dir": dir,
			"n_in": n_in,
			"spd": spd,
			"c0": n_in.dot(a) - overhang_m * spd, # line at t=0 (eave overhang): dot(n_in, p) = c0 + spd * t
			"wall_c": n_in.dot(a),
			"origin": a - n_in * (overhang_m * spd),
		})

	# Build initial overhanging eave loop vertices (at t = 0)
	var eave_pts := PackedVector2Array()
	var lav: Array[Dictionary] = []
	for i in range(n_orig):
		var e_prev: Dictionary = edges[(i - 1 + n_orig) % n_orig]
		var e_curr: Dictionary = edges[i]
		var p0 := _intersect_offset_lines(e_prev, e_curr, 0.0, poly[i])
		eave_pts.append(p0)
		var vel := _bisector_velocity(e_prev, e_curr)
		var is_reflex := _cross2(e_prev["dir"], e_curr["dir"]) < -1e-5
		lav.append({
			"pos": p0,
			"t": 0.0,
			"e_left": e_prev["id"],  # incoming edge behind vertex
			"e_right": e_curr["id"], # outgoing edge ahead of vertex
			"vel": vel,
			"reflex": is_reflex,
		})

	# Face polygon boundary accumulators: for each edge id, store directed boundary segments [p_start, t_start, p_end, t_end]
	var face_segs: Array = []
	for i in range(n_orig):
		face_segs.append([])
	for i in range(n_orig):
		var p_a := eave_pts[i]
		var p_b := eave_pts[(i + 1) % n_orig]
		(face_segs[i] as Array).append([p_a, 0.0, p_b, 0.0, "eave"])

	var active_loops: Array = [lav]
	var skeleton_arcs: Array[Dictionary] = [] # {p0: Vector3, p1: Vector3, kind: "ridge"|"hip"|"valley"}
	var max_t := 0.0
	var valley_count := 0
	var guard := 0

	while not active_loops.is_empty() and guard < 256:
		guard += 1
		var loop: Array = active_loops.pop_back()
		var m := loop.size()
		if m < 2:
			continue
		if m == 2:
			var u0: Dictionary = loop[0]
			var u1: Dictionary = loop[1]
			if (u0["pos"] as Vector2).distance_to(u1["pos"]) > 1e-4:
				var y0 := eave_y + float(u0["t"]) * slope_tan
				var y1 := eave_y + float(u1["t"]) * slope_tan
				skeleton_arcs.append({
					"p0": Vector3(u0["pos"].x, y0, u0["pos"].y),
					"p1": Vector3(u1["pos"].x, y1, u1["pos"].y),
					"kind": "ridge",
				})
				(face_segs[int(u0["e_right"])] as Array).append([u1["pos"], u1["t"], u0["pos"], u0["t"], "ridge"])
				(face_segs[int(u1["e_right"])] as Array).append([u0["pos"], u0["t"], u1["pos"], u1["t"], "ridge"])
			max_t = maxf(max_t, maxf(float(u0["t"]), float(u1["t"])))
			continue
		if m == 3:
			# Exact triangle collapse to apex (or short ridge if two parallel opposite edges meet first)
			var best_ev := _find_earliest_event(loop, edges)
			if best_ev.is_empty() or best_ev["kind"] == "collapse3":
				var p_apex := _triangle_collapse_point(loop, edges)
				var t_apex: float = p_apex.z
				var xz_apex := Vector2(p_apex.x, p_apex.y)
				max_t = maxf(max_t, t_apex)
				for k in range(3):
					var uk: Dictionary = loop[k]
					var un: Dictionary = loop[(k + 1) % 3]
					var yk := eave_y + float(uk["t"]) * slope_tan
					var ya := eave_y + t_apex * slope_tan
					if (uk["pos"] as Vector2).distance_to(xz_apex) > 1e-4:
						skeleton_arcs.append({
							"p0": Vector3(uk["pos"].x, yk, uk["pos"].y),
							"p1": Vector3(xz_apex.x, ya, xz_apex.y),
							"kind": "valley" if bool(uk["reflex"]) else "hip",
						})
						if bool(uk["reflex"]):
							valley_count += 1
					var eid := int(uk["e_right"])
					(face_segs[eid] as Array).append([un["pos"], un["t"], xz_apex, t_apex, "skeleton"])
					(face_segs[eid] as Array).append([xz_apex, t_apex, uk["pos"], uk["t"], "skeleton"])
				continue

		var ev := _find_earliest_event(loop, edges)
		if ev.is_empty():
			# Fallback centroid apex closure so non-degenerate output is guaranteed
			var cx := Vector2.ZERO
			var t_max_l := 0.0
			for u: Dictionary in loop:
				cx += u["pos"]
				t_max_l = maxf(t_max_l, float(u["t"]))
			cx /= float(m)
			var t_end := t_max_l + 0.35
			max_t = maxf(max_t, t_end)
			for k in range(m):
				var uk: Dictionary = loop[k]
				var un: Dictionary = loop[(k + 1) % m]
				var eid := int(uk["e_right"])
				(face_segs[eid] as Array).append([un["pos"], un["t"], cx, t_end, "skeleton"])
				(face_segs[eid] as Array).append([cx, t_end, uk["pos"], uk["t"], "skeleton"])
			continue

		var t_ev: float = ev["t"]
		var p_ev: Vector2 = ev["pos"]
		max_t = maxf(max_t, t_ev)

		if ev["kind"] == "edge":
			var idx_a: int = ev["idx"]
			var idx_b := (idx_a + 1) % m
			var ua: Dictionary = loop[idx_a]
			var ub: Dictionary = loop[idx_b]
			var collapsed_eid := int(ua["e_right"])

			# Emit skeleton arcs from ua -> p_ev and ub -> p_ev
			for u_src: Dictionary in [ua, ub]:
				if (u_src["pos"] as Vector2).distance_to(p_ev) > 1e-4:
					var kind_s := "valley" if bool(u_src["reflex"]) else ("ridge" if _edges_nearly_opposite(edges[int(u_src["e_left"])], edges[int(u_src["e_right"])]) else "hip")
					if kind_s == "valley":
						valley_count += 1
					skeleton_arcs.append({
						"p0": Vector3(u_src["pos"].x, eave_y + float(u_src["t"]) * slope_tan, u_src["pos"].y),
						"p1": Vector3(p_ev.x, eave_y + t_ev * slope_tan, p_ev.y),
						"kind": kind_s,
					})

			# Record face boundary segments for collapsed edge and its two neighbours
			(face_segs[collapsed_eid] as Array).append([ub["pos"], ub["t"], p_ev, t_ev, "skeleton"])
			(face_segs[collapsed_eid] as Array).append([p_ev, t_ev, ua["pos"], ua["t"], "skeleton"])

			var e_new_left: int = int(ua["e_left"])
			var e_new_right: int = int(ub["e_right"])
			# Advance all OTHER vertices to stay at their own start nodes (event-driven LAV keeps each node at its birth time!)
			# Wait: along e_new_left, ua moved from ua.pos -> p_ev; along e_new_right, ub moved from ub.pos -> p_ev
			(face_segs[e_new_left] as Array).append([ua["pos"], ua["t"], p_ev, t_ev, "skeleton"])
			(face_segs[e_new_right] as Array).append([p_ev, t_ev, ub["pos"], ub["t"], "skeleton"])

			var en_l: Dictionary = edges[e_new_left]
			var en_r: Dictionary = edges[e_new_right]
			var new_node := {
				"pos": p_ev,
				"t": t_ev,
				"e_left": e_new_left,
				"e_right": e_new_right,
				"vel": _bisector_velocity(en_l, en_r),
				"reflex": _cross2(en_l["dir"], en_r["dir"]) < -1e-5,
			}
			var next_loop: Array[Dictionary] = []
			for k in range(m):
				if k == idx_a:
					next_loop.append(new_node)
				elif k == idx_b:
					continue
				else:
					next_loop.append(loop[k])
			active_loops.append(next_loop)

		elif ev["kind"] == "split":
			var idx_r: int = ev["idx"]       # reflex vertex index
			var idx_e: int = ev["opp_idx"]   # opposite segment loop[idx_e] -> loop[(idx_e+1)%m]
			var ur: Dictionary = loop[idx_r]
			var opp_eid := int((loop[idx_e] as Dictionary)["e_right"])

			if (ur["pos"] as Vector2).distance_to(p_ev) > 1e-4:
				valley_count += 1
				skeleton_arcs.append({
					"p0": Vector3(ur["pos"].x, eave_y + float(ur["t"]) * slope_tan, ur["pos"].y),
					"p1": Vector3(p_ev.x, eave_y + t_ev * slope_tan, p_ev.y),
					"kind": "valley",
				})

			var e_rl := int(ur["e_left"])
			var e_rr := int(ur["e_right"])
			(face_segs[e_rl] as Array).append([ur["pos"], ur["t"], p_ev, t_ev, "valley"])
			(face_segs[e_rr] as Array).append([p_ev, t_ev, ur["pos"], ur["t"], "valley"])

			# Split into two independent active sub-loops:
			# Node B1 pairs (e_rl, opp_eid); Node B2 pairs (opp_eid, e_rr)
			var n_b1 := {
				"pos": p_ev,
				"t": t_ev,
				"e_left": e_rl,
				"e_right": opp_eid,
				"vel": _bisector_velocity(edges[e_rl], edges[opp_eid]),
				"reflex": _cross2(edges[e_rl]["dir"], edges[opp_eid]["dir"]) < -1e-5,
			}
			var n_b2 := {
				"pos": p_ev,
				"t": t_ev,
				"e_left": opp_eid,
				"e_right": e_rr,
				"vel": _bisector_velocity(edges[opp_eid], edges[e_rr]),
				"reflex": _cross2(edges[opp_eid]["dir"], edges[e_rr]["dir"]) < -1e-5,
			}

			# Loop 1: n_b1 -> loop[(idx_e + 1)..idx_r - 1]
			var loop1: Array[Dictionary] = [n_b1]
			var cur := (idx_e + 1) % m
			while cur != idx_r:
				loop1.append(loop[cur])
				cur = (cur + 1) % m

			# Loop 2: n_b2 -> loop[(idx_r + 1)..idx_e]
			var loop2: Array[Dictionary] = [n_b2]
			cur = (idx_r + 1) % m
			var stop2 := (idx_e + 1) % m
			while cur != stop2:
				loop2.append(loop[cur])
				cur = (cur + 1) % m

			if loop1.size() >= 2:
				active_loops.append(loop1)
			if loop2.size() >= 2:
				active_loops.append(loop2)

	# Triangulate each planar roof face in its own 2D (s_along_eave, d_inward) coordinate frame -> Vulkan CW winding!
	var st_roof := SurfaceTool.new()
	st_roof.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat_tile != null:
		st_roof.set_material(mat_tile)

	var st_soffit := SurfaceTool.new()
	st_soffit.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat_soffit != null:
		st_soffit.set_material(mat_soffit)

	var built_faces := 0
	var apex_y := eave_y + max_t * slope_tan

	for i in range(n_orig):
		var segs: Array = face_segs[i]
		if segs.is_empty():
			continue
		var ed: Dictionary = edges[i]
		var e_dir: Vector2 = ed["dir"]
		var e_nin: Vector2 = ed["n_in"]
		var e_orig: Vector2 = ed["origin"]
		var e_spd: float = ed["spd"]

		# Assemble ordered closed loop(s) of 2D polygon vertices for face i from its directed boundary segments
		var loops_2d := _chain_face_segments(segs)
		# Outward face normal in 3D: rises at rate (slope_tan / e_spd) along inward normal e_nin
		var rise_per_m := slope_tan / maxf(e_spd, 1e-4)
		var n3_top := Vector3(-e_nin.x * rise_per_m, 1.0, -e_nin.y * rise_per_m).normalized()
		var n3_bot := -n3_top

		for poly_f: PackedVector2Array in loops_2d:
			if poly_f.size() < 3:
				continue
			# Project onto local planar coordinates (u_eave, v_inward)
			var local_uv := PackedVector2Array()
			for p2: Vector2 in poly_f:
				var rel := p2 - e_orig
				local_uv.append(Vector2(rel.dot(e_dir), rel.dot(e_nin)))
			# Ensure positive 2D area in (u_eave, v_inward) for Geometry2D.triangulate_polygon
			if _signed_area(local_uv) < 0.0:
				local_uv.reverse()
				poly_f.reverse()

			var tri_idx := Geometry2D.triangulate_polygon(local_uv)
			if tri_idx.size() < 3:
				continue
			built_faces += 1
			var slope_hyp := sqrt(1.0 + rise_per_m * rise_per_m)

			for ti in range(0, tri_idx.size(), 3):
				var i0 := tri_idx[ti]
				var i1 := tri_idx[ti + 1]
				var i2 := tri_idx[ti + 2]
				var pts3: Array[Vector3] = []
				var uvs: Array[Vector2] = []
				var cols: Array[Color] = []
				for vi: int in [i0, i1, i2]:
					var luv := local_uv[vi]
					var xz := poly_f[vi]
					var y_v := eave_y + maxf(luv.y, 0.0) * rise_per_m
					pts3.append(Vector3(xz.x, y_v, xz.y))
					# World-metre UVs aligned with eave (x) and true slope run (y)
					uvs.append(Vector2(luv.x, luv.y * slope_hyp))
					var ridge_near := clampf((y_v - eave_y) / maxf(apex_y - eave_y, 0.25), 0.0, 1.0)
					cols.append(Color(ridge_near * 0.65, lerpf(0.76, 1.0, ridge_near), (1.0 - ridge_near) * 0.35, 1.0))

				# Enforce strict Vulkan CW winding: ((v1 - v0).cross(v2 - v0)).dot(n3_top) < 0
				var c_n := (pts3[1] - pts3[0]).cross(pts3[2] - pts3[0])
				if c_n.dot(n3_top) > 0.0:
					var tmp_p := pts3[1]; pts3[1] = pts3[2]; pts3[2] = tmp_p
					var tmp_u := uvs[1]; uvs[1] = uvs[2]; uvs[2] = tmp_u
					var tmp_c := cols[1]; cols[1] = cols[2]; cols[2] = tmp_c

				for k in range(3):
					st_roof.set_normal(n3_top)
					st_roof.set_uv(uvs[k])
					st_roof.set_color(cols[k])
					st_roof.add_vertex(pts3[k])

				# Underside soffit (-0.05 m offset along roof normal so eye-level upward views never backface-cull!)
				var s_off := n3_bot * 0.05
				var sp0 := pts3[0] + s_off
				var sp1 := pts3[2] + s_off
				var sp2 := pts3[1] + s_off
				for k in range(3):
					var sv := sp0 if k == 0 else (sp1 if k == 1 else sp2)
					var su := uvs[0] if k == 0 else (uvs[2] if k == 1 else uvs[1])
					st_soffit.set_normal(n3_bot)
					st_soffit.set_uv(su)
					st_soffit.set_color(Color(0.0, 0.62, 0.25, 1.0))
					st_soffit.add_vertex(sv)

	st_roof.generate_tangents()
	var out_mesh := st_roof.commit()
	st_soffit.generate_tangents()
	st_soffit.commit(out_mesh)

	# Molded 3D half-round ridge & hip cap tiles along non-valley skeleton arcs
	var ridge_mesh := _build_ridge_caps_mesh(skeleton_arcs, mat_ridge)

	return {
		"mesh": out_mesh,
		"ridge_mesh": ridge_mesh,
		"skeleton_arcs": skeleton_arcs,
		"apex_y": apex_y,
		"face_count": built_faces,
		"valley_count": valley_count,
	}


static func _cross2(a: Vector2, b: Vector2) -> float:
	return a.x * b.y - a.y * b.x


static func _signed_area(pts: PackedVector2Array) -> float:
	var s := 0.0
	var n := pts.size()
	for i in range(n):
		var a := pts[i]
		var b := pts[(i + 1) % n]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


static func _edges_nearly_opposite(e1: Dictionary, e2: Dictionary) -> bool:
	return (e1["n_in"] as Vector2).dot(e2["n_in"]) < -0.85


static func _intersect_offset_lines(e1: Dictionary, e2: Dictionary, t: float, fallback: Vector2) -> Vector2:
	var n1: Vector2 = e1["n_in"]
	var n2: Vector2 = e2["n_in"]
	var c1 := float(e1["c0"]) + float(e1["spd"]) * t
	var c2 := float(e2["c0"]) + float(e2["spd"]) * t
	var det := n1.x * n2.y - n1.y * n2.x
	if absf(det) < 1e-6:
		return fallback + n1 * (float(e1["spd"]) * t)
	return Vector2((c1 * n2.y - n1.y * c2) / det, (n1.x * c2 - c1 * n2.x) / det)


static func _bisector_velocity(e_left: Dictionary, e_right: Dictionary) -> Vector2:
	var n1: Vector2 = e_left["n_in"]
	var n2: Vector2 = e_right["n_in"]
	var s1 := float(e_left["spd"])
	var s2 := float(e_right["spd"])
	var det := n1.x * n2.y - n1.y * n2.x
	if absf(det) < 1e-5:
		# Collinear edges: advance perpendicular at average speed
		return ((n1 + n2) * 0.5).normalized() * ((s1 + s2) * 0.5)
	return Vector2((s1 * n2.y - n1.y * s2) / det, (n1.x * s2 - s1 * n2.x) / det)


static func _pos_at_time(u: Dictionary, t: float) -> Vector2:
	return (u["pos"] as Vector2) + (u["vel"] as Vector2) * (t - float(u["t"]))


static func _triangle_collapse_point(loop: Array, edges: Array[Dictionary]) -> Vector3:
	# Solve intersection of 3 offset planes: dot(n_i, p) - spd_i * t = c0_i for (p.x, p.y, t)
	var e0: Dictionary = edges[int((loop[0] as Dictionary)["e_right"])]
	var e1: Dictionary = edges[int((loop[1] as Dictionary)["e_right"])]
	var e2: Dictionary = edges[int((loop[2] as Dictionary)["e_right"])]
	var n0: Vector2 = e0["n_in"]; var s0 := float(e0["spd"]); var c0 := float(e0["c0"])
	var n1: Vector2 = e1["n_in"]; var s1 := float(e1["spd"]); var c1 := float(e1["c0"])
	var n2: Vector2 = e2["n_in"]; var s2 := float(e2["spd"]); var c2 := float(e2["c0"])
	var m := Basis(
		Vector3(n0.x, n1.x, n2.x),
		Vector3(n0.y, n1.y, n2.y),
		Vector3(-s0, -s1, -s2)
	)
	var det := m.determinant()
	if absf(det) > 1e-6:
		var sol := m.inverse() * Vector3(c0, c1, c2)
		var min_t := maxf(float(loop[0]["t"]), maxf(float(loop[1]["t"]), float(loop[2]["t"])))
		if sol.z >= min_t - 1e-4:
			return Vector3(sol.x, sol.y, maxf(sol.z, min_t))
	# Fallback average
	var p_avg := Vector2.ZERO
	var t_m := 0.0
	for u: Dictionary in loop:
		p_avg += u["pos"]
		t_m = maxf(t_m, float(u["t"]))
	return Vector3(p_avg.x / 3.0, p_avg.y / 3.0, t_m + 0.2)


static func _find_earliest_event(loop: Array, edges: Array[Dictionary]) -> Dictionary:
	var m := loop.size()
	var best_t := INF
	var best := {}

	# 1. Edge-collapse events: adjacent vertices u_i and u_{i+1} sharing edge e = u_i.e_right collide
	for i in range(m):
		var ua: Dictionary = loop[i]
		var ub: Dictionary = loop[(i + 1) % m]
		var eid := int(ua["e_right"])
		var ed: Dictionary = edges[eid]
		var e_dir: Vector2 = ed["dir"]
		var t_base := maxf(float(ua["t"]), float(ub["t"]))
		var pa := _pos_at_time(ua, t_base)
		var pb := _pos_at_time(ub, t_base)
		var dist_along := (pb - pa).dot(e_dir)
		var rate_along := ((ua["vel"] as Vector2) - (ub["vel"] as Vector2)).dot(e_dir)
		if dist_along <= 1e-4:
			var pm := (pa + pb) * 0.5
			if t_base < best_t:
				best_t = t_base
				best = {"kind": "edge", "t": t_base, "pos": pm, "idx": i}
		elif rate_along > 1e-5:
			var t_hit := t_base + dist_along / rate_along
			if t_hit < best_t:
				var p_hit := _pos_at_time(ua, t_hit)
				best_t = t_hit
				best = {"kind": "edge", "t": t_hit, "pos": p_hit, "idx": i}

	# 2. Reflex-split events: reflex vertex u_r hits a non-adjacent active segment loop[j] -> loop[j+1]
	for i in range(m):
		var ur: Dictionary = loop[i]
		if not bool(ur["reflex"]):
			continue
		var vr: Vector2 = ur["vel"]
		var tr := float(ur["t"])
		var pr: Vector2 = ur["pos"]
		for j in range(m):
			var j_next := (j + 1) % m
			if j == i or j_next == i or ((i - 1 + m) % m) == j:
				continue
			var uj: Dictionary = loop[j]
			var uk: Dictionary = loop[j_next]
			var opp_eid := int(uj["e_right"])
			if opp_eid == int(ur["e_left"]) or opp_eid == int(ur["e_right"]):
				continue
			var eo: Dictionary = edges[opp_eid]
			var no: Vector2 = eo["n_in"]
			var so := float(eo["spd"])
			var co := float(eo["c0"])
			# Solve dot(no, pr + vr * (t - tr)) = co + so * t
			var denom := no.dot(vr) - so
			if absf(denom) < 1e-5:
				continue
			var numer := co + so * tr - no.dot(pr)
			var t_sp := tr + numer / denom
			var t_min_valid := maxf(tr, maxf(float(uj["t"]), float(uk["t"])))
			if t_sp < t_min_valid - 1e-4 or t_sp >= best_t:
				continue
			t_sp = maxf(t_sp, t_min_valid)
			var p_sp := _pos_at_time(ur, t_sp)
			# Check if p_sp lies strictly within segment [pj(t_sp), pk(t_sp)]
			var pj := _pos_at_time(uj, t_sp)
			var pk := _pos_at_time(uk, t_sp)
			var seg_dir: Vector2 = eo["dir"]
			var s_j := pj.dot(seg_dir)
			var s_k := pk.dot(seg_dir)
			var s_p := p_sp.dot(seg_dir)
			var s_lo := minf(s_j, s_k)
			var s_hi := maxf(s_j, s_k)
			if s_hi - s_lo > 1e-4 and s_p >= s_lo - 1e-3 and s_p <= s_hi + 1e-3:
				best_t = t_sp
				best = {"kind": "split", "t": t_sp, "pos": p_sp, "idx": i, "opp_idx": j}

	return best


static func _chain_face_segments(segs: Array) -> Array[PackedVector2Array]:
	var clean: Array = []
	for s: Array in segs:
		var a: Vector2 = s[0]
		var b: Vector2 = s[2]
		if a.distance_to(b) > 1e-4:
			clean.append([a, b])
	var used := PackedByteArray()
	used.resize(clean.size())
	var loops: Array[PackedVector2Array] = []

	for start_i in range(clean.size()):
		if used[start_i] == 1:
			continue
		used[start_i] = 1
		var pts := PackedVector2Array()
		pts.append(clean[start_i][0])
		var cur_end: Vector2 = clean[start_i][1]
		var safety := 0
		while safety < clean.size() + 2:
			safety += 1
			if cur_end.distance_to(pts[0]) <= 2e-3:
				break
			var best_j := -1
			var best_d := 0.04
			var flip := false
			for j in range(clean.size()):
				if used[j] == 1:
					continue
				var d_fwd := cur_end.distance_to(clean[j][0])
				if d_fwd < best_d:
					best_d = d_fwd
					best_j = j
					flip = false
			if best_j < 0:
				best_d = 0.04
				for j in range(clean.size()):
					if used[j] == 1:
						continue
					var d_rev := cur_end.distance_to(clean[j][1])
					if d_rev < best_d:
						best_d = d_rev
						best_j = j
						flip = true
			if best_j < 0:
				pts.append(cur_end)
				break
			used[best_j] = 1
			pts.append(cur_end)
			cur_end = clean[best_j][0] if flip else clean[best_j][1]
		if pts.size() >= 3:
			loops.append(pts)
	return loops


static func _build_ridge_caps_mesh(arcs: Array[Dictionary], mat_ridge: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat_ridge != null:
		st.set_material(mat_ridge)
	var r_cap := 0.11
	var sides := 5
	var count := 0
	for arc: Dictionary in arcs:
		if String(arc.get("kind", "")) == "valley":
			continue
		var a: Vector3 = arc["p0"]
		var b: Vector3 = arc["p1"]
		var ab := b - a
		var len_ab := ab.length()
		if len_ab < 0.04:
			continue
		count += 1
		var fwd := ab / len_ab
		var side := fwd.cross(Vector3.UP)
		if side.length_squared() < 1e-5:
			side = Vector3.RIGHT
		else:
			side = side.normalized()
		var up_n := side.cross(fwd).normalized()
		if up_n.y < 0.0:
			up_n = -up_n
			side = -side

		for s in range(sides):
			var th0 := PI * float(s) / float(sides)
			var th1 := PI * float(s + 1) / float(sides)
			var d0 := side * cos(th0) + up_n * sin(th0)
			var d1 := side * cos(th1) + up_n * sin(th1)
			var v00 := a + d0 * r_cap - up_n * 0.02
			var v01 := a + d1 * r_cap - up_n * 0.02
			var v10 := b + d0 * r_cap - up_n * 0.02
			var v11 := b + d1 * r_cap - up_n * 0.02
			var u0 := float(s) / float(sides) * 0.5
			var u1 := float(s + 1) / float(sides) * 0.5
			_emit_cw_quad(st, v00, v10, v11, v01, d0, d0, d1, d1,
				Vector2(0.0, u0), Vector2(len_ab, u0), Vector2(len_ab, u1), Vector2(0.0, u1),
				Color(0.85, 0.95, 0.0, 1.0))

	if count == 0:
		return ArrayMesh.new()
	st.generate_tangents()
	return st.commit()


static func _emit_cw_quad(
	st: SurfaceTool,
	p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3,
	n0: Vector3, n1: Vector3, n2: Vector3, n3: Vector3,
	uv0: Vector2, uv1: Vector2, uv2: Vector2, uv3: Vector2,
	col: Color
) -> void:
	var n_avg := (n0 + n1 + n2 + n3).normalized()
	if ((p1 - p0).cross(p2 - p0)).dot(n_avg) < 0.0:
		for idx: int in [0, 1, 2, 0, 2, 3]:
			var pv := p0 if idx == 0 else (p1 if idx == 1 else (p2 if idx == 2 else p3))
			var nv := n0 if idx == 0 else (n1 if idx == 1 else (n2 if idx == 2 else n3))
			var uv := uv0 if idx == 0 else (uv1 if idx == 1 else (uv2 if idx == 2 else uv3))
			st.set_normal(nv)
			st.set_uv(uv)
			st.set_color(col)
			st.add_vertex(pv)
	else:
		for idx: int in [0, 2, 1, 0, 3, 2]:
			var pv := p0 if idx == 0 else (p1 if idx == 1 else (p2 if idx == 2 else p3))
			var nv := n0 if idx == 0 else (n1 if idx == 1 else (n2 if idx == 2 else n3))
			var uv := uv0 if idx == 0 else (uv1 if idx == 1 else (uv2 if idx == 2 else uv3))
			st.set_normal(nv)
			st.set_uv(uv)
			st.set_color(col)
			st.add_vertex(pv)


# ======================================================================================================================
# 2. VERTEX CURVATURE & CAVITY AO BAKER (`COLOR.r = convex wear, COLOR.g = AO, COLOR.b = concave dirt`)
# ======================================================================================================================

static func bake_mesh_cavity_curvature(src: ArrayMesh, ground_y := 0.0, ao_height := 2.4) -> ArrayMesh:
	var out := ArrayMesh.new()
	for si in range(src.get_surface_count()):
		var arr := src.surface_get_arrays(si)
		var mat := src.surface_get_material(si)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var nv := verts.size()
		if nv == 0:
			continue

		# Spatial welding (2 mm grid) so split-normal box/ashlar corners detect true 90-degree dihedral edges!
		var weld_id := PackedInt32Array()
		weld_id.resize(nv)
		var grid_map := {}
		var weld_pos := PackedVector3Array()
		var weld_nrm_sum := PackedVector3Array()
		for vi in range(nv):
			var p := verts[vi]
			var key := Vector3i(roundi(p.x * 500.0), roundi(p.y * 500.0), roundi(p.z * 500.0))
			var wid: int
			if grid_map.has(key):
				wid = int(grid_map[key])
				weld_nrm_sum[wid] = weld_nrm_sum[wid] + norms[vi]
			else:
				wid = weld_pos.size()
				grid_map[key] = wid
				weld_pos.append(p)
				weld_nrm_sum.append(norms[vi])
			weld_id[vi] = wid

		var nw := weld_pos.size()
		var weld_nrm := PackedVector3Array()
		weld_nrm.resize(nw)
		for wi in range(nw):
			var ns := weld_nrm_sum[wi]
			weld_nrm[wi] = ns.normalized() if ns.length_squared() > 1e-6 else Vector3.UP

		# Accumulate dihedral curvature across triangle edges
		var curv_sum := PackedFloat32Array()
		var curv_cnt := PackedInt32Array()
		curv_sum.resize(nw)
		curv_cnt.resize(nw)

		var n_tris := (indices.size() / 3) if not indices.is_empty() else (nv / 3)
		for ti in range(n_tris):
			var i0 := indices[ti * 3] if not indices.is_empty() else (ti * 3)
			var i1 := indices[ti * 3 + 1] if not indices.is_empty() else (ti * 3 + 1)
			var i2 := indices[ti * 3 + 2] if not indices.is_empty() else (ti * 3 + 2)
			var w0 := weld_id[i0]; var w1 := weld_id[i1]; var w2 := weld_id[i2]
			var pairs := [[w0, w1], [w1, w2], [w2, w0]]
			for pr: Array in pairs:
				var a: int = pr[0]
				var b: int = pr[1]
				if a == b:
					continue
				var dp := weld_pos[b] - weld_pos[a]
				var dlen := dp.length()
				if dlen < 1e-4:
					continue
				var dn := weld_nrm[b] - weld_nrm[a]
				# Positive when normals diverge along dp (convex corner), negative when normals converge (concave valley)
				var signed_c := dn.dot(dp) / (dlen * maxf(dlen, 0.35))
				curv_sum[a] += signed_c
				curv_cnt[a] += 1
				curv_sum[b] += signed_c
				curv_cnt[b] += 1

		var cols := PackedColorArray()
		cols.resize(nv)
		for vi in range(nv):
			var wi := weld_id[vi]
			var p := verts[vi]
			var n_face := norms[vi]
			var n_avg := weld_nrm[wi]
			# Split-normal arris bonus: if face normal differs from welded corner average normal, determine convex vs concave!
			var split_diff := 1.0 - clampf(n_face.dot(n_avg), -1.0, 1.0)
			var mean_c := (curv_sum[wi] / float(maxi(curv_cnt[wi], 1)))
			var convex := clampf(maxf(mean_c, 0.0) * 0.85 + (split_diff * 0.90 if mean_c >= -0.05 else 0.0), 0.0, 1.0)
			var concave := clampf(maxf(-mean_c, 0.0) * 0.95 + (split_diff * 0.70 if mean_c < -0.05 else 0.0), 0.0, 1.0)
			var h_rel := clampf((p.y - ground_y) / maxf(ao_height, 0.2), 0.0, 1.0)
			var ground_ao := lerpf(0.42, 1.0, sqrt(h_rel))
			var overhang_ao := lerpf(0.68, 1.0, clampf(n_face.y * 0.5 + 0.5, 0.0, 1.0))
			var ao := clampf(ground_ao * overhang_ao * (1.0 - concave * 0.45), 0.18, 1.0)
			var damp := clampf(concave + (1.0 - h_rel) * 0.38, 0.0, 1.0)
			cols[vi] = Color(convex, ao, damp, 1.0)

		var new_arr := arr.duplicate()
		new_arr[Mesh.ARRAY_COLOR] = cols
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
		if mat != null:
			out.surface_set_material(out.get_surface_count() - 1, mat)
	return out


# ======================================================================================================================
# 3. LONGSONG PBR 2x2 ROOM ATLAS & HEIGHTFIELD POM MATERIAL BUILDERS
# ======================================================================================================================

static func _load_img_safe(path: String, fallback_col: Color, sz := 256) -> Image:
	if FileAccess.file_exists(path):
		var img := KratorCook.decode(FileAccess.get_file_as_bytes(path), path, "albedo", true)
		if img != null and not img.is_empty():
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			img.resize(sz, sz, Image.INTERPOLATE_BILINEAR)
			return img
	var fb := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	fb.fill(fallback_col)
	return fb


## Composites a 512x512 2x2 Longsong PBR room atlas:
##   Tile 0 (top-left):     Warm lime plaster wall + dark teak wainscot dado + centred mandala tapestry
##   Tile 1 (top-right):    Longsong carved timber bookcase shelves filled with books (`books.albedo.webp`)
##   Tile 2 (bottom-left):  Coffered rosewood/teak ceiling beams over plaster
##   Tile 3 (bottom-right): Bordered Longsong woven carpet (`rug.albedo.webp`) over stone paving
static func build_room_atlas_texture(repo_root: String) -> ImageTexture:
	var ls := repo_root + "/settlements/longsong/tex/"
	var ts := 256
	var img_wall := _load_img_safe(ls + "wall.albedo.webp", Color(0.84, 0.78, 0.68), ts)
	var img_wood := _load_img_safe(ls + "wood.albedo.webp", Color(0.32, 0.18, 0.10), ts)
	var img_books := _load_img_safe(ls + "books.albedo.webp", Color(0.45, 0.24, 0.16), ts)
	var img_rug := _load_img_safe(ls + "rug.albedo.webp", Color(0.58, 0.20, 0.15), ts)
	var img_pave := _load_img_safe(ls + "paving.albedo.webp", Color(0.52, 0.48, 0.43), ts)
	var img_mandala := _load_img_safe(ls + "mandala.albedo.webp", Color(0.64, 0.36, 0.22), ts)

	var atlas := Image.create(ts * 2, ts * 2, false, Image.FORMAT_RGBA8)

	# Tile 0 (0, 0): Plaster wall + lower timber wainscot + mandala tapestry medallion
	for y in range(ts):
		var v := float(y) / float(ts)
		for x in range(ts):
			var u := float(x) / float(ts)
			var c := img_wall.get_pixel(x, y) * Color(0.92, 0.85, 0.74, 1.0)
			if v > 0.72:
				var wc := img_wood.get_pixel(x, y)
				var lum := wc.r * 0.3 + wc.g * 0.59 + wc.b * 0.11
				c = Color(0.32 * (0.55 + lum), 0.17 * (0.55 + lum), 0.09 * (0.55 + lum), 1.0)
			elif u > 0.26 and u < 0.74 and v > 0.16 and v < 0.62:
				var mu := clampi(int(((u - 0.26) / 0.48) * float(ts)), 0, ts - 1)
				var mv := clampi(int(((v - 0.16) / 0.46) * float(ts)), 0, ts - 1)
				c = img_mandala.get_pixel(mu, mv)
			atlas.set_pixel(x, y, c)

	# Tile 1 (ts, 0): Multi-tier Longsong library bookshelves with timber stiles & rails
	for y in range(ts):
		var v := float(y) / float(ts)
		var shelf_row := fmod(v * 4.0, 1.0)
		for x in range(ts):
			var u := float(x) / float(ts)
			var bay_col := fmod(u * 3.0, 1.0)
			var is_frame := shelf_row < 0.11 or shelf_row > 0.93 or bay_col < 0.07 or bay_col > 0.93
			var c: Color
			if is_frame:
				var wc := img_wood.get_pixel(x, y)
				var lum := wc.r * 0.3 + wc.g * 0.59 + wc.b * 0.11
				c = Color(0.28 * (0.5 + lum), 0.15 * (0.5 + lum), 0.08 * (0.5 + lum), 1.0)
			else:
				var bx := (x * 2) % ts
				var by := (y * 2) % ts
				c = img_books.get_pixel(bx, by)
			atlas.set_pixel(ts + x, y, c)

	# Tile 2 (0, ts): Coffered dark timber ceiling over plaster panels
	for y in range(ts):
		var gy := fmod(float(y) / float(ts) * 4.0, 1.0)
		for x in range(ts):
			var gx := fmod(float(x) / float(ts) * 4.0, 1.0)
			var on_beam := gx < 0.16 or gx > 0.84 or gy < 0.16 or gy > 0.84
			var c: Color
			if on_beam:
				var wc := img_wood.get_pixel(x, y)
				var lum := wc.r * 0.3 + wc.g * 0.59 + wc.b * 0.11
				c = Color(0.24 * (0.5 + lum), 0.13 * (0.5 + lum), 0.07 * (0.5 + lum), 1.0)
			else:
				c = img_wall.get_pixel(x, y) * Color(0.76, 0.70, 0.60, 1.0)
			atlas.set_pixel(x, ts + y, c)

	# Tile 3 (ts, ts): Stone flagstone perimeter with centred bordered Longsong rug
	for y in range(ts):
		var v := float(y) / float(ts)
		for x in range(ts):
			var u := float(x) / float(ts)
			var c: Color
			if u > 0.14 and u < 0.86 and v > 0.14 and v < 0.86:
				var ru := clampi(int(((u - 0.14) / 0.72) * float(ts)), 0, ts - 1)
				var rv := clampi(int(((v - 0.14) / 0.72) * float(ts)), 0, ts - 1)
				c = img_rug.get_pixel(ru, rv)
			else:
				var pc := img_pave.get_pixel(x, y)
				c = Color(pc.r * 0.68, pc.g * 0.63, pc.b * 0.56, 1.0)
			atlas.set_pixel(ts + x, ts + y, c)

	atlas.generate_mipmaps()
	return ImageTexture.create_from_image(atlas)


static func build_interior_window_material(repo_root: String, atlas_tex: Texture2D, flat_baseline := false, grid := Vector2(3.0, 2.0)) -> ShaderMaterial:
	var ls := repo_root + "/settlements/longsong/tex/"
	var sm := ShaderMaterial.new()
	sm.shader = INTERIOR_MAPPING_SHADER
	sm.set_shader_parameter("room_atlas_tex", atlas_tex)
	sm.set_shader_parameter("frame_albedo_tex", ImageTexture.create_from_image(_load_img_safe(ls + "wood.albedo.webp", Color(0.35, 0.20, 0.10), 256)))
	sm.set_shader_parameter("frame_normal_tex", ImageTexture.create_from_image(_load_img_safe(ls + "wood.normal.webp", Color(0.5, 0.5, 1.0), 256)))
	sm.set_shader_parameter("room_grid", grid)
	sm.set_shader_parameter("room_depth", 1.35)
	sm.set_shader_parameter("lamp_warmth", 0.54)
	sm.set_shader_parameter("lit_fraction", 0.78)
	sm.set_shader_parameter("flat_baseline", flat_baseline)
	return sm


## Derives a continuous 8-bit heightfield `ImageTexture` from an albedo+roughness masonry pair (bright proud stone blocks
## vs dark recessed mortar joints, smoothed with a 2-pass separable box filter for clean Secant POM slopes) and returns
## a configured `ShaderMaterial` on `pom_cavity.gdshader`.
static func build_pom_material(
	tex_dir: String,
	fam_prefix: String,
	tile_m: Vector2,
	tint_lin: Vector3,
	pom_depth := 0.038,
	use_world_box_uv := true,
	flat_baseline := false
) -> ShaderMaterial:
	var alb_img := _load_img_safe(tex_dir + "/" + fam_prefix + ".albedo.webp", Color(0.62, 0.54, 0.45), 256)
	var nrm_img := _load_img_safe(tex_dir + "/" + fam_prefix + ".normal.webp", Color(0.5, 0.5, 1.0), 256)
	var rgh_img := _load_img_safe(tex_dir + "/" + fam_prefix + ".rough.webp", Color(0.75, 0.75, 0.75), 256)

	var w := alb_img.get_width()
	var h := alb_img.get_height()
	var raw_h := PackedFloat32Array()
	raw_h.resize(w * h)
	var lo := 1e5
	var hi := -1e5
	for y in range(h):
		for x in range(w):
			var c := alb_img.get_pixel(x, y)
			var r := rgh_img.get_pixel(x, y).g
			# Proud stone blocks have higher luminance and lower mortar-grit roughness
			var hv := (c.r * 0.30 + c.g * 0.55 + c.b * 0.15) * 0.78 + (1.0 - r) * 0.22
			raw_h[y * w + x] = hv
			lo = minf(lo, hv)
			hi = maxf(hi, hv)

	var span := maxf(hi - lo, 1e-4)
	var h_img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var ym := (y - 1 + h) % h
		var yp := (y + 1) % h
		for x in range(w):
			var xm := (x - 1 + w) % w
			var xp := (x + 1) % w
			var avg := (
				raw_h[y * w + x] * 4.0
				+ raw_h[y * w + xm] + raw_h[y * w + xp]
				+ raw_h[ym * w + x] + raw_h[yp * w + x]
			) / 8.0
			var norm_h := clampf((avg - lo) / span, 0.0, 1.0)
			# Contrast S-curve so stone faces form crisp proud tables above mortar channels
			norm_h = smoothstep(0.14, 0.86, norm_h)
			h_img.set_pixel(x, y, Color(norm_h, norm_h, norm_h, 1.0))

	alb_img.generate_mipmaps()
	nrm_img.generate_mipmaps()
	rgh_img.generate_mipmaps()
	h_img.generate_mipmaps()

	var sm := ShaderMaterial.new()
	sm.shader = POM_CAVITY_SHADER
	sm.set_shader_parameter("albedo_tex", ImageTexture.create_from_image(alb_img))
	sm.set_shader_parameter("normal_tex", ImageTexture.create_from_image(nrm_img))
	sm.set_shader_parameter("rough_tex", ImageTexture.create_from_image(rgh_img))
	sm.set_shader_parameter("height_tex", ImageTexture.create_from_image(h_img))
	sm.set_shader_parameter("tile_m", tile_m)
	sm.set_shader_parameter("colour", tint_lin)
	sm.set_shader_parameter("pom_depth", pom_depth)
	sm.set_shader_parameter("use_world_box_uv", use_world_box_uv)
	sm.set_shader_parameter("flat_baseline", flat_baseline)
	return sm
