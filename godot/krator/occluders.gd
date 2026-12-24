# OCCLUDERS THE GROUND GIVES (GODOT-LOOK-PLAN.md section 5, C6: the first half). Godot's occlusion culling hides a node
# whose box lies wholly behind an occluder, and a place cut into cells (krator/cells.gd) is nodes small enough for that
# to pay: the trees behind a hill, the halls under a terrace. `terrain` builds a ground mesh's occluder from the mesh
# itself: a coarse grid, each node at the lowest height within one coarse cell of it, lowered by `drop`. It never rises
# above the ground (a quad's corners are each no higher than every ground vertex in the quad), so it hides only what
# the ground hides; and a quad is left out wherever the ground has a hole (a place cut out of a chunk, the shaft under
# the monastery), so nothing seen through a hole is hidden.
#   KratorOccluders.terrain(ground_mesh_instance)          # adds an OccluderInstance3D named "Occluder" under it
#   get_viewport().use_occlusion_culling = true            # krator/look.gd does this by tier
#
# BUILDINGS (the second half; FEATURE-GAP-2026-12-21 "occlusion culling"). A building's occluder is a prism standing
# inside it: its footprint pulled in by B_INSET_M and its top B_INSET_M under the eave, so the walls, the roof and
# everything outside them stand outside it. A kit piece's footprint is not its bounds (eaves, porches and wings reach
# past the walls): it is the piece's enclosed rooms (meta "rooms"), or its lighting interiorBox when it is enclosed,
# cut to its structural bounds; a piece with neither, an open one (a stall, a shed, a ruin, a gate, one with a wide
# arch or mostly glass or openings) and a small one make none. A town's prisms are merged into one ArrayOccluder3D per
# chunk under the town's root (node "BuildingOccluders"), so they go when the town or its chunk is freed.
# A room's box would hide what is seen in it through a door or a window, and from inside it everything outside, so a
# building's prism is left out while the eye is within B_NEAR_M of it (krator/occluders_town.gd, the holder's own
# 4 Hz tick: no caller has to step it). Past B_NEAR_M a thing standing wholly inside a room (a lamp's mesh, a person)
# is hidden from outside: the trade this half takes, to be judged on the GPU.
#   KratorOccluders.building(parent, footprint, y0, eave, xf)       one building: a BoxOccluder3D for a rectangle
#   KratorOccluders.town(root, entries, chunk_m)                    entries [{ids, xf, boxes: [AABB] | poly, y0, eave}]
#   KratorOccluders.plan_buildings(root, protos, batches, massing, chunk_m, plan)   KratorMultikitCity.build_plan's call
#   KratorOccluders.remove_building(root, id) / remove_building_at(root, origin)    a lot burnt, ruined or swapped out
#   KratorOccluders.chunk_stats(root) / building_totals()           boxes and triangles a chunk, for the perf tests
#   --no-building-occluders (or KRATOR_BUILDING_OCCLUDERS=0, KRATOR_OCCLUDERS=0): none are made (the A/B)
class_name KratorOccluders
extends RefCounted

const COARSE_M := 24.0     # the coarse cell aimed at, metres
const MAX_QUADS := 4096    # the most quads one ground's occluder holds: a 16 km chunk at 64 m takes 256 m cells
const DROP_M := 0.75       # how far under the lowest height the occluder sits

const TownHolder := preload("res://krator/occluders_town.gd")
const B_INSET_M := 0.3       # a building's occluder stands this far inside its footprint and under its eave
const B_MIN_SIDE_M := 3.0    # after the inset: a narrower one hides nothing worth its triangles
const B_MIN_H_M := 2.2
const B_MIN_AREA_M2 := 14.0
const B_NEAR_M := 12.0       # the eye this near a building (or in it): its occluder is left out
const B_NEAR_HYST_M := 2.0
const B_CHUNK_M := 96.0      # a town that is not cut into chunks: its occluders' own cells
const B_GLASS_MAX := 0.25    # a piece with more of its triangles glass than this is see-through
const B_OPEN_MAX := 0.30     # ... or more of its rooms' wall area doors and windows than this
const B_ARCH_W := 2.4        # ... or an arch or gate this wide
const B_OPEN_WORDS := ["stall", "shed", "ruin", "ruined", "burnt", "pavilion", "pergola", "awning", "tent", "canopy", "gate", "arch",
	"arcade", "colonnade", "cloister", "courtyard", "scaffold", "boat", "ferry", "canoe", "barge", "hulk", "raft",
	"cart", "wagon", "fountain", "garden", "market", "kiosk", "gazebo", "bridge", "pier", "dock", "greenhouse",
	"glasshouse", "leanto", "wreck", "archway", "gateway"]
const B_LOT_FLAGS := ["open", "ruin", "ruined", "burnt", "courtyard", "no_occluder", "see_through", "constructing"]
## -1: by the command line and the environment (buildings_on); 0 off; 1 on (a test's own switch)
static var buildings_force := -1
static var _b_mx := Mutex.new()
static var _b_live := {}     # holder instance id -> true, while it may still be alive (building_totals drops the freed)


# Returns {node, quads, skipped, tris, cell, why}: the occluder made for `mi` (a KData._grid mesh: nx by nz vertices in
# row order, meta "grid"), or why none was (`why`). opts: coarse (COARSE_M), drop (DROP_M), max_quads (MAX_QUADS).
static func terrain(mi: MeshInstance3D, opts := {}) -> Dictionary:
	var out := {"node": null, "quads": 0, "skipped": 0, "tris": 0, "cell": 0.0, "why": ""}
	if mi == null or mi.mesh == null or not mi.has_meta("grid"):
		out["why"] = "no grid"
		return out
	if mi.get_node_or_null("Occluder") != null:
		out["why"] = "has one"
		return out
	var g: Dictionary = mi.get_meta("grid")
	var nx := int(g.get("nx", 0))
	var nz := int(g.get("nz", 0))
	var step := float(g.get("step", 0.0))
	if nx < 3 or nz < 3 or step <= 0.0 or mi.mesh.get_surface_count() < 1:
		out["why"] = "small"
		return out
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.size() != nx * nz or not (arr[Mesh.ARRAY_INDEX] is PackedInt32Array):
		out["why"] = "not the grid's vertices"
		return out
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	# which fine cells still hold both their triangles (KData._grid: a, a+1, a+nx and a+1, a+nx+1, a+nx). A ground no one
	# cut holds them all, and is not walked
	var holed := idx.size() != (nx - 1) * (nz - 1) * 6
	var have := PackedByteArray()
	if holed:
		have.resize((nx - 1) * (nz - 1))
		for t in idx.size() / 3:
			var i0 := idx[t * 3]
			var i1 := idx[t * 3 + 1]
			var i2 := idx[t * 3 + 2]
			var lo := mini(i0, mini(i1, i2))
			var hi := maxi(i0, maxi(i1, i2))
			var mid := i0 + i1 + i2 - lo - hi
			var a := lo if mid - lo == 1 else lo - 1
			if hi - a != nx and hi - a != nx + 1:
				continue
			var ci := a % nx
			var cj := a / nx
			if ci >= 0 and ci < nx - 1 and cj >= 0 and cj < nz - 1:
				have[cj * (nx - 1) + ci] += 1
	# the coarse cell: the size asked for, or larger where the ground is so wide that it would be over `max_quads`
	var k := clampi(int(round(float(opts.get("coarse", COARSE_M)) / step)), 1, 64)
	var max_quads := maxi(1, int(opts.get("max_quads", MAX_QUADS)))
	while ((nx - 1) / k) * ((nz - 1) / k) > max_quads and k < maxi(nx, nz):
		k += 1
	var drop := float(opts.get("drop", DROP_M))
	var cnx := (nx - 1) / k + 1
	var cnz := (nz - 1) / k + 1
	if cnx < 2 or cnz < 2:
		out["why"] = "small"
		return out
	# block minima: bm[J * cnx + I] is the lowest ground vertex with i in [I k, I k + k] and j in [J k, J k + k]. A coarse
	# node's height is the lowest of the four blocks that meet at it: every vertex within one coarse cell of it, each way
	var rowmin := PackedFloat32Array()
	rowmin.resize(nz * cnx)
	for j in nz:
		var row := j * nx
		for I in cnx:
			var m := INF
			for i in range(I * k, mini(nx - 1, I * k + k) + 1):
				m = minf(m, V[row + i].y)
			rowmin[j * cnx + I] = m
	var bm := PackedFloat32Array()
	bm.resize(cnz * cnx)
	for J in cnz:
		for I in cnx:
			var m := INF
			for j in range(J * k, mini(nz - 1, J * k + k) + 1):
				m = minf(m, rowmin[j * cnx + I])
			bm[J * cnx + I] = m
	var ch := PackedFloat32Array()
	ch.resize(cnx * cnz)
	var finite := true
	for J in cnz:
		for I in cnx:
			var m := bm[J * cnx + I]
			if I > 0:
				m = minf(m, bm[J * cnx + I - 1])
			if J > 0:
				m = minf(m, bm[(J - 1) * cnx + I])
				if I > 0:
					m = minf(m, bm[(J - 1) * cnx + I - 1])
			ch[J * cnx + I] = m - drop
			if not is_finite(m):
				finite = false
	var verts := PackedVector3Array()
	verts.resize(cnx * cnz)
	for J in cnz:
		for I in cnx:
			var p := V[J * k * nx + I * k]
			verts[J * cnx + I] = Vector3(p.x, ch[J * cnx + I], p.z)
	var oi := PackedInt32Array()
	for J in cnz - 1:
		for I in cnx - 1:
			var whole := finite or (is_finite(ch[J * cnx + I]) and is_finite(ch[J * cnx + I + 1]) and is_finite(ch[(J + 1) * cnx + I]) and is_finite(ch[(J + 1) * cnx + I + 1]))
			if whole and holed:
				for j in range(J * k, J * k + k):
					for i in range(I * k, I * k + k):
						if have[j * (nx - 1) + i] != 2:
							whole = false
							break
					if not whole:
						break
			if not whole:
				out["skipped"] += 1
				continue
			var a := J * cnx + I
			oi.append_array([a, a + 1, a + cnx, a + 1, a + cnx + 1, a + cnx])
			out["quads"] += 1
	out["cell"] = k * step
	if oi.is_empty():
		out["why"] = "all holes"
		return out
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(verts, oi)
	var node := OccluderInstance3D.new()
	node.name = "Occluder"
	node.occluder = occ
	node.set_meta("krator_occluder", {"of": str(mi.name), "cell": k * step, "drop": drop, "quads": out["quads"], "skipped": out["skipped"]})
	mi.add_child(node)
	out["node"] = node
	out["tris"] = oi.size() / 3
	return out


# the ground of a world (its meta "ground": the mesh itself, or a node holding "Terrain")
static func ground_of(w: Node) -> MeshInstance3D:
	if w == null or not w.has_meta("ground"):
		return null
	var g = w.get_meta("ground")
	if g is MeshInstance3D:
		return g
	return (g as Node).get_node_or_null("Terrain") as MeshInstance3D if g is Node else null


# ---- BUILDINGS ------------------------------------------------------------------------------------------------------

## false with --no-building-occluders, KRATOR_BUILDING_OCCLUDERS=0 or KRATOR_OCCLUDERS=0 (the A/B): none are made
static func buildings_on() -> bool:
	if buildings_force >= 0:
		return buildings_force == 1
	if OS.get_environment("KRATOR_BUILDING_OCCLUDERS") == "0" or OS.get_environment("KRATOR_OCCLUDERS") == "0":
		return false
	return not (OS.get_cmdline_user_args().has("--no-building-occluders") or OS.get_cmdline_args().has("--no-building-occluders"))


static func _area2(poly: PackedVector2Array) -> float:
	var a := 0.0
	for k in poly.size():
		var p := poly[k]
		var q := poly[(k + 1) % poly.size()]
		a += p.x * q.y - q.x * p.y
	return a


static func _is_rect(poly: PackedVector2Array) -> bool:
	if poly.size() != 4:
		return false
	for k in 4:
		var e0 := poly[(k + 1) % 4] - poly[k]
		var e1 := poly[(k + 2) % 4] - poly[(k + 1) % 4]
		if e0.length() < 1e-4 or absf(e0.normalized().dot(e1.normalized())) > 1e-3:
			return false
	return true


## a footprint (x, z in the building's frame) pulled in by `inset` all round; empty when nothing is left or the pull
## cannot be trusted (it split, it left a hole, a corner of it lies outside the footprint)
static func inset_footprint(poly: PackedVector2Array, inset: float) -> PackedVector2Array:
	if poly.size() < 3:
		return PackedVector2Array()
	if inset <= 0.0:
		return poly
	if _is_rect(poly):
		var c := (poly[0] + poly[1] + poly[2] + poly[3]) * 0.25
		var u := poly[1] - poly[0]
		var v := poly[2] - poly[1]
		var a := u.length() * 0.5 - inset
		var b := v.length() * 0.5 - inset
		if a <= 0.0 or b <= 0.0:
			return PackedVector2Array()
		u = u.normalized() * a
		v = v.normalized() * b
		return PackedVector2Array([c - u - v, c + u - v, c + u + v, c - u + v])
	for flip in 2:
		var src := poly.duplicate()
		if flip == 1:
			src.reverse()
		var res: Array = Geometry2D.offset_polygon(src, -inset, Geometry2D.JOIN_MITER)
		if res.size() != 1:
			continue
		var r: PackedVector2Array = res[0]
		if r.size() < 3 or absf(_area2(r)) >= absf(_area2(poly)):
			continue
		var inside := true
		for p in r:
			if not Geometry2D.is_point_in_polygon(p, poly):
				inside = false
				break
		if inside:
			return r
	return PackedVector2Array()


## One building's occluder, in its own frame: {v, i, poly, y0, y1, tris, why}. `footprint` is its solid walls' outline
## (x, z), `eave` the height its walls are solid to. The prism is the footprint pulled in by opts.inset (B_INSET_M) and
## topped opts.drop (the inset) under the eave: its walls and its top, no underside. `why` says why none was made:
## "open" (opts.open: a stall, a ruin, a courtyard, a see-through footprint), "small", "low", "footprint".
## opts: inset, drop, min_side, min_h, min_area, open
static func building_solid(footprint: PackedVector2Array, y0: float, eave: float, opts := {}) -> Dictionary:
	var out := {"v": PackedVector3Array(), "i": PackedInt32Array(), "poly": PackedVector2Array(), "y0": y0, "y1": eave, "tris": 0, "why": ""}
	if bool(opts.get("open", false)):
		out["why"] = "open"
		return out
	var inset := maxf(0.0, float(opts.get("inset", B_INSET_M)))
	var y1 := eave - maxf(0.0, float(opts.get("drop", inset)))
	out["y1"] = y1
	if y1 - y0 < float(opts.get("min_h", B_MIN_H_M)):
		out["why"] = "low"
		return out
	var poly := inset_footprint(footprint, inset)
	if poly.size() < 3:
		out["why"] = "small" if _is_rect(footprint) else "footprint"
		return out
	var lo := poly[0]
	var hi := poly[0]
	for p in poly:
		lo = lo.min(p)
		hi = hi.max(p)
	var side := minf(hi.x - lo.x, hi.y - lo.y)
	if _is_rect(poly):
		side = minf((poly[1] - poly[0]).length(), (poly[2] - poly[1]).length())
	if side < float(opts.get("min_side", B_MIN_SIDE_M)) or absf(_area2(poly)) * 0.5 < float(opts.get("min_area", B_MIN_AREA_M2)):
		out["why"] = "small"
		return out
	var n := poly.size()
	var top := PackedInt32Array([0, 1, 2, 0, 2, 3]) if n == 4 and _is_rect(poly) else Geometry2D.triangulate_polygon(poly)
	if top.size() != (n - 2) * 3:
		out["why"] = "footprint"
		return out
	var V := PackedVector3Array()
	V.resize(n * 2)
	for k in n:
		V[k] = Vector3(poly[k].x, y0, poly[k].y)
		V[n + k] = Vector3(poly[k].x, y1, poly[k].y)
	var I := PackedInt32Array()
	for k in n:
		var k1 := (k + 1) % n
		I.append_array([k, k1, n + k, k1, n + k1, n + k])
	for t in top:
		I.append(n + t)
	out["v"] = V
	out["i"] = I
	out["poly"] = poly
	out["tris"] = I.size() / 3
	return out


## One building's own OccluderInstance3D under `parent` (a hero building outside a town's plan): a BoxOccluder3D where
## the footprint is a rectangle, an ArrayOccluder3D otherwise. Returns {node, tris, why}; opts as building_solid's
static func building(parent: Node, footprint: PackedVector2Array, y0: float, eave: float, xf := Transform3D.IDENTITY, opts := {}) -> Dictionary:
	var out := {"node": null, "tris": 0, "why": ""}
	if not buildings_on():
		out["why"] = "off"
		return out
	var s := building_solid(footprint, y0, eave, opts)
	if str(s["why"]) != "":
		out["why"] = s["why"]
		return out
	var node := OccluderInstance3D.new()
	node.name = "BuildingOccluder"
	var poly: PackedVector2Array = s["poly"]
	if _is_rect(poly):
		var c := (poly[0] + poly[2]) * 0.5
		var u := poly[1] - poly[0]
		var v := poly[2] - poly[1]
		var box := BoxOccluder3D.new()
		box.size = Vector3(u.length(), float(s["y1"]) - y0, v.length())
		node.occluder = box
		var ux := u.normalized()
		var bx := Vector3(ux.x, 0.0, ux.y)
		node.transform = xf * Transform3D(Basis(bx, Vector3.UP, bx.cross(Vector3.UP)), Vector3(c.x, (y0 + float(s["y1"])) * 0.5, c.y))
	else:
		var occ := ArrayOccluder3D.new()
		occ.set_arrays(s["v"], s["i"])
		node.occluder = occ
		node.transform = xf
	node.set_meta("krator_occluder", {"of": "building", "tris": s["tris"]})
	if parent != null:
		parent.add_child(node)
	out["node"] = node
	out["tris"] = s["tris"]
	return out


static func _tokens(s: String) -> Array:
	var out: Array = []
	var cur := ""
	for k in s.length():
		var ch := s[k]
		var low := ch.to_lower()
		var letter := low != ch.to_upper()
		if not letter or (ch != low and cur != "" and cur[cur.length() - 1] == cur[cur.length() - 1].to_lower()):
			if cur != "":
				out.append(cur.to_lower())
			cur = ""
		if letter:
			cur += ch
	if cur != "":
		out.append(cur.to_lower())
	return out


## a name or key that says the thing is open or is not a building (B_OPEN_WORDS, by whole words: "marketStall", "xa_gate_2")
static func open_name(s: String) -> bool:
	for t: String in _tokens(s):
		if t in B_OPEN_WORDS or (t.ends_with("s") and t.substr(0, t.length() - 1) in B_OPEN_WORDS):
			return true
	return false


## why a plan's lot makes no occluder ("" when it may): a flag on it (B_LOT_FLAGS), died, or its key an open thing's
static func lot_skip(L: Dictionary) -> String:
	if L.get("died", null) != null:
		return "died"
	for f: String in B_LOT_FLAGS:
		if L.has(f) and L[f] is bool and bool(L[f]):
			return "open"
	if L.has("occluder") and L["occluder"] is bool and not bool(L["occluder"]):
		return "open"
	if open_name(str(L.get("key", ""))):
		return "open"
	return ""


## A kit prototype's solid ranges (KratorMultikitCity.protos[pid]), in the piece's frame: {boxes: [AABB], why}. Its
## enclosed rooms (meta "rooms"), else its lighting interiorBox when it is enclosed, each cut to the structural
## surfaces' bounds; none ("open", "glass", "openings") for an open or see-through piece. No inset here: town() takes it
static func proto_solids(proto: Dictionary, pid := "") -> Dictionary:
	var out := {"boxes": [], "why": ""}
	var meta: Dictionary = proto.get("meta", {}) if proto.get("meta") is Dictionary else {}
	var lm: Dictionary = meta.get("lighting", {}) if meta.get("lighting") is Dictionary else {}
	var key := pid.get_slice("#", 0)
	if open_name(key.get_slice(":", 1) if key.contains(":") else key) or open_name(str(meta.get("name", ""))) or open_name(str(meta.get("family", ""))):
		out["why"] = "open"
		return out
	for f: String in ["open", "ruin", "courtyard", "seeThrough"]:
		if meta.has(f) and meta[f] is bool and bool(meta[f]):
			out["why"] = "open"
			return out
	var tris := 0
	var glass := 0
	var have := false
	var bb := AABB()
	for s_v: Variant in (proto.get("surfaces", []) as Array):
		var s: Dictionary = s_v
		tris += int(s.get("tris", 0))
		if bool(s.get("glass", false)):
			glass += int(s.get("tris", 0))
		if bool(s.get("non_structural", false)) or bool(s.get("glass", false)):
			continue
		for smk: String in ["_sm_", "_sm_in", "_sm_ex"]:
			var sm := s.get(smk, null) as Mesh
			if sm == null:
				continue
			bb = sm.get_aabb() if not have else bb.merge(sm.get_aabb())
			have = true
	if tris > 0 and float(glass) / float(tris) > B_GLASS_MAX:
		out["why"] = "glass"
		return out
	var raw: Array = []
	var room_list: Array = meta.get("rooms", []) if meta.get("rooms") is Array else []
	for r_v: Variant in room_list:
		if r_v is Dictionary and bool((r_v as Dictionary).get("enclosed", true)) and (r_v as Dictionary).get("box") is Array:
			raw.append((r_v as Dictionary)["box"])
	if room_list.is_empty() and bool(lm.get("enclosed", false)) and lm.get("interiorBox") is Array:
		raw.append(lm["interiorBox"])
	var boxes: Array = []
	var wall_area := 0.0
	for b_v: Variant in raw:
		var b: Array = b_v
		if b.size() < 6:
			continue
		var p0 := Vector3(minf(float(b[0]), float(b[3])), minf(float(b[1]), float(b[4])), minf(float(b[2]), float(b[5])))
		var p1 := Vector3(maxf(float(b[0]), float(b[3])), maxf(float(b[1]), float(b[4])), maxf(float(b[2]), float(b[5])))
		var box := AABB(p0, p1 - p0)
		if have:
			box = box.intersection(bb)
		if box.size.x <= 0.0 or box.size.y <= 0.0 or box.size.z <= 0.0:
			continue
		boxes.append(box)
		wall_area += 2.0 * (box.size.x + box.size.z) * box.size.y
	if boxes.is_empty():
		out["why"] = "open"
		return out
	var open_area := 0.0
	for pd_v: Variant in (lm.get("portals", []) if lm.get("portals") is Array else []):
		if not (pd_v is Dictionary):
			continue
		var pd: Dictionary = pd_v
		var kind := str(pd.get("kind", ""))
		var pw := float(pd.get("w", 1.2))
		if kind in ["arch", "gate"] and pw >= B_ARCH_W:
			out["why"] = "openings"
			return out
		if kind in ["door", "arch", "gate", "window"]:
			open_area += pw * float(pd.get("h", 2.2))
	if wall_area > 0.0 and open_area / wall_area > B_OPEN_MAX:
		out["why"] = "openings"
		return out
	out["boxes"] = boxes
	return out


static func _lot_xf(L: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L.get("x", 0.0)), float(L.get("y", 0.0)), float(L.get("z", 0.0))))


static func _lot_ids(L: Dictionary) -> Array:
	var ids: Array = []
	for k: String in ["tag", "id"]:
		if L.has(k) and str(L[k]) != "" and not ids.has(str(L[k])):
			ids.append(str(L[k]))
	return ids


static func _tally(d: Dictionary, why: String, n := 1) -> void:
	d[why] = int(d.get(why, 0)) + n


## KratorMultikitCity.build_plan's call, once its lots are sorted: the standing lots laid from prototypes (`batches`:
## pid -> lots) by each prototype's solid ranges, and the lots drawn as plain boxes (`massing`: w, d, h) by their box.
## Lots under construction are in neither and make none. plan.occluders == false leaves a plan out (boats that sail).
## Returns town()'s report with `skipped` {why: lots}; it is also the root's meta "building_occluders"
static func plan_buildings(root: Node3D, protos: Dictionary, batches: Dictionary, massing: Array, chunk_m := 0.0, plan := {}) -> Dictionary:
	var skipped := {}
	if root == null or not buildings_on() or (plan.has("occluders") and plan["occluders"] is bool and not bool(plan["occluders"])):
		return {"node": null, "nodes": 0, "buildings": 0, "boxes": 0, "tris": 0, "skipped": skipped, "why": "off"}
	var entries: Array = []
	var pids: Array = batches.keys()
	pids.sort()
	for pid_v: Variant in pids:
		var pid := str(pid_v)
		var lots: Array = batches[pid_v]
		if not protos.has(pid):
			_tally(skipped, "no proto", lots.size())
			continue
		var ps := proto_solids(protos[pid], pid)
		if (ps["boxes"] as Array).is_empty():
			_tally(skipped, str(ps["why"]), lots.size())
			continue
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			var why := lot_skip(L)
			if why != "":
				_tally(skipped, why)
				continue
			entries.append({"ids": _lot_ids(L), "xf": _lot_xf(L), "boxes": ps["boxes"]})
	for M_v: Variant in massing:
		var ML: Dictionary = M_v
		var why_m := lot_skip(ML)
		if why_m != "":
			_tally(skipped, why_m)
			continue
		var w := float(ML.get("w", 6.0))
		var d := float(ML.get("d", 6.0))
		var h := float(ML.get("h", 6.0))
		entries.append({"ids": _lot_ids(ML), "xf": _lot_xf(ML), "boxes": [AABB(Vector3(-w * 0.5, 0.0, -d * 0.5), Vector3(w, h, d))]})
	var out := town(root, entries, chunk_m)
	if str(out["why"]) == "has one":
		return out
	for k: String in (out["skipped"] as Dictionary):
		_tally(skipped, k, int(out["skipped"][k]))
	out["skipped"] = skipped
	if out["node"] != null:
		(out["node"] as Node).set_meta("krator_building_report", {"buildings": out["buildings"], "boxes": out["boxes"], "tris": out["tris"], "nodes": out["nodes"], "skipped": skipped})
	root.set_meta("building_occluders", {"buildings": out["buildings"], "boxes": out["boxes"], "tris": out["tris"], "nodes": out["nodes"], "skipped": skipped})
	return out


## A town's building occluders, merged per chunk under `root` (node "BuildingOccluders", in root's frame, so freed with
## it). entries: [{ids: [String], xf: Transform3D (the building in root's frame), boxes: [AABB] (its solid ranges in its
## own frame, not yet pulled in) | poly: PackedVector2Array + y0 + eave, open: bool}]. chunk_m: the town's chunk (0:
## B_CHUNK_M cells). opts: building_solid's, and near (B_NEAR_M). Returns {node, nodes, buildings, boxes, tris, skipped}
static func town(root: Node3D, entries: Array, chunk_m := 0.0, opts := {}) -> Dictionary:
	var out := {"node": null, "nodes": 0, "buildings": 0, "boxes": 0, "tris": 0, "skipped": {}, "why": ""}
	if root == null or not buildings_on():
		out["why"] = "off"
		return out
	if root.get_node_or_null("BuildingOccluders") != null:
		out["why"] = "has one"
		return out
	var cm := chunk_m if chunk_m > 0.0 else B_CHUNK_M
	var chunks := {}
	for e_v: Variant in entries:
		var e: Dictionary = e_v
		var xf: Transform3D = e.get("xf", Transform3D.IDENTITY)
		var shapes: Array = []   # [footprint, y0, eave]
		if e.has("poly"):
			shapes.append([e["poly"], float(e.get("y0", 0.0)), float(e.get("eave", 0.0))])
		for b_v: Variant in (e.get("boxes", []) as Array):
			var b: AABB = b_v
			shapes.append([PackedVector2Array([Vector2(b.position.x, b.position.z), Vector2(b.end.x, b.position.z), Vector2(b.end.x, b.end.z), Vector2(b.position.x, b.end.z)]), b.position.y, b.end.y])
		var o2 := opts
		if bool(e.get("open", false)):
			o2 = opts.duplicate()
			o2["open"] = true
		var made := 0
		for sh: Array in shapes:
			var s := building_solid(sh[0], float(sh[1]), float(sh[2]), o2)
			if str(s["why"]) != "":
				_tally(out["skipped"], str(s["why"]))
				continue
			var lv: PackedVector3Array = s["v"]
			var wv := PackedVector3Array()
			wv.resize(lv.size())
			var lb := AABB(lv[0], Vector3.ZERO)
			var wb := AABB(xf * lv[0], Vector3.ZERO)
			for k in lv.size():
				wv[k] = xf * lv[k]
				lb = lb.expand(lv[k])
				wb = wb.expand(wv[k])
			var ck := Vector2i(floori(xf.origin.x / cm), floori(xf.origin.z / cm))
			if not chunks.has(ck):
				chunks[ck] = {"node": null, "solids": [], "aabb": wb, "near_n": 0, "boxes": 0, "tris": 0}
			var rec: Dictionary = chunks[ck]
			rec["aabb"] = (rec["aabb"] as AABB).merge(wb)
			(rec["solids"] as Array).append({"ids": e.get("ids", []), "origin": xf.origin, "v": wv, "i": s["i"], "inv": xf.affine_inverse(), "box": lb, "on": true, "near": false})
			made += 1
		if made > 0:
			out["buildings"] += 1
	if chunks.is_empty():
		out["why"] = "none"
		return out
	var holder: Node3D = TownHolder.new()
	holder.name = "BuildingOccluders"
	holder.set("step", update_buildings)
	var keys: Array = chunks.keys()
	keys.sort()
	for ck_v: Variant in keys:
		var ck: Vector2i = ck_v
		var rec: Dictionary = chunks[ck]
		var node := OccluderInstance3D.new()
		node.name = "c%d_%d" % [ck.x, ck.y]
		holder.add_child(node)
		rec["node"] = node
		_rebuild(rec)
		out["nodes"] += 1
		out["boxes"] += int(rec["boxes"])
		out["tris"] += int(rec["tris"])
	holder.set_meta("krator_building_occluders", {"chunk_m": cm, "near_m": float(opts.get("near", B_NEAR_M)), "chunks": chunks})
	root.add_child(holder)
	_b_mx.lock()
	_b_live[holder.get_instance_id()] = true
	_b_mx.unlock()
	out["node"] = holder
	return out


# a chunk's occluder from its solids that stand and are not near the eye
static func _rebuild(rec: Dictionary) -> void:
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var boxes := 0
	for s: Dictionary in (rec["solids"] as Array):
		if not bool(s["on"]) or bool(s["near"]):
			continue
		var base := V.size()
		V.append_array(s["v"])
		for k: int in (s["i"] as PackedInt32Array):
			I.append(base + k)
		boxes += 1
	rec["boxes"] = boxes
	rec["tris"] = I.size() / 3
	var node := rec["node"] as OccluderInstance3D
	if node == null or not is_instance_valid(node):
		return
	if I.is_empty():
		node.occluder = null
		return
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(V, I)
	node.occluder = occ


# the holders under (or at) a node: a city root's own, or every town's under a scene
static func _holders(n: Node, deep := true) -> Array:
	var out: Array = []
	if n == null or not is_instance_valid(n):
		return out
	if n.has_meta("krator_building_occluders"):
		out.append(n)
		return out
	var h := n.get_node_or_null("BuildingOccluders")
	if h != null and h.has_meta("krator_building_occluders"):
		out.append(h)
		return out
	if deep:
		for ch in n.get_children():
			out.append_array(_holders(ch, true))
	return out


static func _dist_box(p: Vector3, b: AABB) -> float:
	return Vector3(maxf(maxf(b.position.x - p.x, p.x - b.end.x), 0.0), maxf(maxf(b.position.y - p.y, p.y - b.end.y), 0.0), maxf(maxf(b.position.z - p.z, p.z - b.end.z), 0.0)).length()


## The eye's step (krator/occluders_town.gd calls it at 4 Hz with the eye in the holder's frame): a building the eye is
## in, or within near_m of, has its prism left out of its chunk's occluder, and put back once the eye is
## B_NEAR_HYST_M further. Returns the chunks rebuilt
static func update_buildings(root: Node, eye: Vector3) -> int:
	var n := 0
	for h: Node in _holders(root, false):
		var S: Dictionary = h.get_meta("krator_building_occluders")
		var near_m := float(S["near_m"])
		for rec: Dictionary in (S["chunks"] as Dictionary).values():
			if int(rec["near_n"]) == 0 and not (rec["aabb"] as AABB).grow(near_m).has_point(eye):
				continue
			var changed := false
			var cnt := 0
			for s: Dictionary in (rec["solids"] as Array):
				if not bool(s["on"]):
					continue
				var was := bool(s["near"])
				var want := _dist_box((s["inv"] as Transform3D) * eye, s["box"]) < near_m + (B_NEAR_HYST_M if was else 0.0)
				if want != was:
					s["near"] = want
					changed = true
				if want:
					cnt += 1
			rec["near_n"] = cnt
			if changed:
				_rebuild(rec)
				n += 1
	return n


# a holder's solids `pick` takes are struck out; a chunk left with none loses its node. Returns the solids struck
static func _strike(h: Node, pick: Callable) -> int:
	var S: Dictionary = h.get_meta("krator_building_occluders")
	var chunks: Dictionary = S["chunks"]
	var n := 0
	for ck: Variant in chunks.keys():
		var rec: Dictionary = chunks[ck]
		var hit := 0
		var left := 0
		for s: Dictionary in (rec["solids"] as Array):
			if bool(s["on"]) and bool(pick.call(s)):
				s["on"] = false
				hit += 1
			elif bool(s["on"]):
				left += 1
		if hit == 0:
			continue
		n += hit
		if left > 0:
			_rebuild(rec)
			continue
		var node := rec["node"] as Node
		if node != null and is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
		chunks.erase(ck)
	return n


## A building that no longer stands whole (burnt, ruined, swapped for a KDestructible, pulled down): its occluder goes.
## `root`: its city root, or any node over it; `id`: the lot's tag or id. Returns the prisms removed
static func remove_building(root: Node, id: String) -> int:
	var n := 0
	for h: Node in _holders(root):
		n += _strike(h, func(s: Dictionary) -> bool: return (s["ids"] as Array).has(id))
	return n


## ... by where the lot stands, in its city root's frame (KDestructWorld.swap_lot knows the lot by its transform)
static func remove_building_at(root: Node, origin: Vector3, tol := 0.05) -> int:
	var n := 0
	for h: Node in _holders(root):
		n += _strike(h, func(s: Dictionary) -> bool: return (s["origin"] as Vector3).distance_to(origin) < tol)
	return n


## a town's occluders freed (the look turned them off, a plan laid again). Returns the nodes freed
static func free_buildings(root: Node) -> int:
	var n := 0
	for h: Node in _holders(root):
		n += h.get_child_count()
		if h.get_parent() != null:
			h.get_parent().remove_child(h)
		h.free()
	return n


## {"c<x>_<z>": {boxes, tris, near_off, total}} a chunk of the town under `root`: what its occluder holds now (boxes, tris),
## the buildings left out for the eye's nearness (near_off) and all that stand (total)
static func chunk_stats(root: Node) -> Dictionary:
	var out := {}
	for h: Node in _holders(root):
		var chunks: Dictionary = (h.get_meta("krator_building_occluders") as Dictionary)["chunks"]
		for ck: Variant in chunks:
			var rec: Dictionary = chunks[ck]
			var total := 0
			for s: Dictionary in (rec["solids"] as Array):
				if bool(s["on"]):
					total += 1
			out["c%d_%d" % [(ck as Vector2i).x, (ck as Vector2i).y]] = {"boxes": rec["boxes"], "tris": rec["tris"], "near_off": rec["near_n"], "total": total}
	return out


## every live town's building occluders: {on, towns, nodes, boxes, tris, near_off} (the perf tests' counter). A town
## freed with its chunk is no longer counted
static func building_totals() -> Dictionary:
	var out := {"on": buildings_on(), "towns": 0, "nodes": 0, "boxes": 0, "tris": 0, "near_off": 0}
	_b_mx.lock()
	var ids: Array = _b_live.keys()
	_b_mx.unlock()
	for id: int in ids:
		var h := instance_from_id(id) as Node
		if h == null or not is_instance_valid(h) or not h.has_meta("krator_building_occluders"):
			_b_mx.lock()
			_b_live.erase(id)
			_b_mx.unlock()
			continue
		out["towns"] += 1
		for rec: Dictionary in ((h.get_meta("krator_building_occluders") as Dictionary)["chunks"] as Dictionary).values():
			out["nodes"] += 1
			out["boxes"] += int(rec["boxes"])
			out["tris"] += int(rec["tris"])
			out["near_off"] += int(rec["near_n"])
	return out
