class_name KDestructCut
extends RefCounted
## The cut: a kit prototype (KratorMultikitCity.protos[pid]) into chunks a building can lose one by one
## (krator/destruct/PLAN.md section 2). Every surface's index buffer is in build order (footing, walls and frame, roof:
## the pack's `phases`), so each triangle's part is read, not guessed. Big triangles are split along their longest edge
## until no edge is longer than MAX_EDGE (their attributes interpolated), then each goes by its centroid to a chunk:
## the footing one chunk; a wall triangle to a plan cell of CELL metres by a storey band; a roof triangle to a plan cell
## of ROOF_CELL. A chunk is one ArrayMesh with a surface per material it holds, shared by every building of that
## prototype. Its support (what is under it, what is beside it, its cost from the ground whole) is geometry only; the
## materials' slack that decides what still stands is KDestructParams'.
##
##   var cut := KDestructCut.cut(pid, proto)    cached by pid
##   KDestructCut.cut(pid, proto, true, {"cell": 1.25, "band": 1.5})   a finer cut (a rocket's hole the size of a window,
##                                              not a 2.5 m panel); cached apart; cut.cell is the cell it was cut to
##   cut.chunks[i] = {id, phase ("foot" | "wall" | "roof"), aabb, area, mass, cls, burn_cls, mix, mesh, under, beside,
##                    ground, cost0, tris}

const CELL := 2.5
const ROOF_CELL := 3.0
const BAND := 3.0
const MAX_EDGE := 1.6
const GROW := 0.3
const OVERLAP := 0.25           # plans overlapping this much (or half the thinner one) bear one on the other

static var _cache := {}
# the cell, band and longest edge of the cut being made (CELL, BAND, MAX_EDGE but for a finer cut's)
static var _cell := CELL
static var _band := BAND
static var _max_edge := MAX_EDGE
# where the wall cells start (x, z): 0 for the default cut; a finer cut starts at the building's own corner, so a wall
# on its edge lies whole inside its first cell and is not sliced into a skin and a core
static var _org := Vector2.ZERO


## a surface's vertex pool: its own arrays and every split's midpoints (members, so appends happen in place: a packed
## array read out of a Dictionary is a copy)
class Pool:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedFloat32Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var has_n := false
	var has_t := false
	var has_c := false
	var has_uv := false
	var has_uv2 := false
	var mids := {}

	func _init(arrays: Array) -> void:
		v = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
		has_n = arrays[Mesh.ARRAY_NORMAL] != null and (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == v.size()
		if has_n:
			n = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
		has_t = arrays[Mesh.ARRAY_TANGENT] != null and (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == v.size() * 4
		if has_t:
			t = (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate()
		has_c = arrays[Mesh.ARRAY_COLOR] != null and (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).size() == v.size()
		if has_c:
			c = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
		has_uv = arrays[Mesh.ARRAY_TEX_UV] != null and (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == v.size()
		if has_uv:
			uv = (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
		has_uv2 = arrays[Mesh.ARRAY_TEX_UV2] != null and (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == v.size()
		if has_uv2:
			uv2 = (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).duplicate()

	## the midpoint of an edge (one per edge, so the split surface stays closed)
	func mid(i: int, j: int) -> int:
		var ek := Vector2i(mini(i, j), maxi(i, j))
		if mids.has(ek):
			return mids[ek]
		v.append((v[i] + v[j]) * 0.5)
		if has_n:
			var nn := n[i] + n[j]
			n.append(nn.normalized() if nn.length_squared() > 1e-8 else n[i])
		if has_t:
			for k in 4:
				t.append(t[i * 4 + k] if k == 3 else (t[i * 4 + k] + t[j * 4 + k]) * 0.5)
		if has_c:
			c.append(c[i].lerp(c[j], 0.5))
		if has_uv:
			uv.append((uv[i] + uv[j]) * 0.5)
		if has_uv2:
			uv2.append((uv2[i] + uv2[j]) * 0.5)
		var m := v.size() - 1
		mids[ek] = m
		return m


static func cut(pid: String, proto: Dictionary, caps: bool = true, fine: Dictionary = {}) -> Dictionary:
	var cell := float(fine.get("cell", CELL))
	var band := float(fine.get("band", BAND))
	var ckey := pid if caps else pid + "#open"
	if cell != CELL or band != BAND:
		ckey += "#%.2fx%.2f" % [cell, band]
	if _cache.has(ckey):
		return _cache[ckey]
	_cell = cell
	_band = band
	_max_edge = MAX_EDGE
	_org = Vector2.ZERO
	if cell != CELL or band != BAND:
		_max_edge = minf(MAX_EDGE, cell * 0.6)
		_org = Vector2(INF, INF)
		for s_v: Variant in proto.get("surfaces", []):
			var s: Dictionary = s_v
			var arrays: Array = s.get("arrays", [])
			if arrays.is_empty() and s.get("mesh") is Mesh:
				arrays = (s["mesh"] as Mesh).surface_get_arrays(int(s.get("surface_index", 0)))
			if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
				continue
			for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
				_org = Vector2(minf(_org.x, v.x), minf(_org.y, v.z))
		if _org.x == INF:
			_org = Vector2.ZERO
		_org -= Vector2(0.01, 0.01)
	var out := _cut(pid, proto, caps)
	out["cell"] = cell
	out["org"] = _org
	_cell = CELL
	_band = BAND
	_max_edge = MAX_EDGE
	_org = Vector2.ZERO
	_cache[ckey] = out
	return out


static func _cut(pid: String, proto: Dictionary, caps: bool) -> Dictionary:
	var meta: Dictionary = proto.get("meta", {})
	var msurfs: Array = meta.get("surfaces", [])
	var surfaces: Array = proto.get("surfaces", [])
	var buckets := {}        # chunk key -> {phase, surf: {si: Array of pool indices}}
	var pools: Array = []    # [Pool] per surface
	var tri_total := 0
	var lim := _max_edge * _max_edge
	for si in surfaces.size():
		var s: Dictionary = surfaces[si]
		var arrays: Array = s.get("arrays", [])
		if arrays.is_empty() and s.get("mesh") is Mesh:
			arrays = (s["mesh"] as Mesh).surface_get_arrays(int(s.get("surface_index", 0)))
		var pool := Pool.new(arrays)
		pools.append(pool)
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx.resize(pool.v.size())
			for i in idx.size():
				idx[i] = i
		var ms: Dictionary = msurfs[si] if si < msurfs.size() else {}
		var ph: Array = ms.get("phases", [0, idx.size() / 3, 0])
		var n_foot := int(ph[0])
		var n_wall := int(ph[1])
		var stack: Array = []
		for t in idx.size() / 3:
			var phase := "foot" if t < n_foot else ("wall" if t < n_foot + n_wall else "roof")
			stack.append(idx[t * 3])
			stack.append(idx[t * 3 + 1])
			stack.append(idx[t * 3 + 2])
			while not stack.is_empty():
				var i2: int = stack.pop_back()
				var i1: int = stack.pop_back()
				var i0: int = stack.pop_back()
				var a: Vector3 = pool.v[i0]
				var b: Vector3 = pool.v[i1]
				var c: Vector3 = pool.v[i2]
				var lab := a.distance_squared_to(b)
				var lbc := b.distance_squared_to(c)
				var lca := c.distance_squared_to(a)
				var lm := maxf(lab, maxf(lbc, lca))
				if lm > lim:
					if lm == lab:
						var m := pool.mid(i0, i1)
						stack.append_array([i0, m, i2, m, i1, i2])
					elif lm == lbc:
						var m2 := pool.mid(i1, i2)
						stack.append_array([i0, i1, m2, i0, m2, i2])
					else:
						var m3 := pool.mid(i2, i0)
						stack.append_array([i0, i1, m3, m3, i1, i2])
					continue
				var key := _key(phase, (a + b + c) / 3.0)
				if not buckets.has(key):
					buckets[key] = {"phase": phase, "surf": {}}
				var sb: Dictionary = buckets[key]["surf"]
				if not sb.has(si):
					sb[si] = []
				(sb[si] as Array).append_array([i0, i1, i2])
				tri_total += 1
	# every edge's use across the whole building (by place): an edge a chunk uses once that another chunk uses too is
	# where the cut tore the shell, and is capped
	var edges_all := {}
	for key0: String in buckets:
		for si0: int in buckets[key0]["surf"]:
			var ids0: Array = buckets[key0]["surf"][si0]
			var V0: PackedVector3Array = (pools[si0] as Pool).v
			for k0 in range(0, ids0.size(), 3):
				for e0 in 3:
					var ek := edge_key(V0[ids0[k0 + e0]], V0[ids0[k0 + (e0 + 1) % 3]])
					edges_all[ek] = int(edges_all.get(ek, 0)) + 1
	var chunks: Array = []
	var keys := buckets.keys()
	keys.sort()
	for key: String in keys:
		chunks.append(_chunk(pid, key, buckets[key], surfaces, msurfs, pools, edges_all, caps))
	_backing(chunks)
	_supports(chunks)
	return {"pid": pid, "chunks": chunks, "tris": tri_total, "meta": meta, "caps": caps}


## an edge by its two ends' places (to the millimetre), either way round: the pair in order as a Basis's first two rows
## (a Variant compared by value, cheaper to make than a string)
static func edge_key(a: Vector3, b: Vector3) -> Basis:
	var ka := (a * 1000.0).round()
	var kb := (b * 1000.0).round()
	return Basis(ka, kb, Vector3.ZERO) if ka < kb else Basis(kb, ka, Vector3.ZERO)


## the edges of a chunk's triangles where the cut tore it: used once in it, and also by another chunk
static func torn_edges(tris_v: Array, edges_all: Dictionary) -> Array:
	var here := {}
	for k in range(0, tris_v.size(), 3):
		for e in 3:
			var ek := edge_key(tris_v[k + e], tris_v[k + (e + 1) % 3])
			here[ek] = int(here.get(ek, 0)) + 1
	var out: Array = []
	for k2 in range(0, tris_v.size(), 3):
		for e2 in 3:
			var ek2 := edge_key(tris_v[k2 + e2], tris_v[k2 + (e2 + 1) % 3])
			if int(here[ek2]) == 1 and int(edges_all.get(ek2, 0)) >= 2:
				out.append([k2, e2])
	return out


const CAP_SEG := 0.3            # a cap's break face is cut every this many metres along the torn edge, each step rough
const CAP_MIN := 0.03           # the least depth a break face goes back into the wall (m)


## a small, fixed jitter (0..1) for a place: the same place breaks the same way every time
static func _jit(p: Vector3, salt: int) -> float:
	var h := hash(Vector3i(roundi(p.x * 200.0), roundi(p.y * 200.0), roundi(p.z * 200.0)) + Vector3i(salt, salt * 3, salt * 7))
	return float(absi(h) % 10007) / 10006.0


static func _key(phase: String, c: Vector3) -> String:
	match phase:
		"foot":
			return "foot"
		"roof":
			return "roof:%d:%d" % [floori(c.x / ROOF_CELL), floori(c.z / ROOF_CELL)]
		_:
			return "wall:%d:%d:%d" % [floori((c.x - _org.x) / _cell), floori((c.z - _org.y) / _cell), floori(c.y / _band)]

static func _chunk(pid: String, key: String, b: Dictionary, surfaces: Array, msurfs: Array, pools: Array, edges_all: Dictionary = {}, caps: bool = true) -> Dictionary:
	var mesh := ArrayMesh.new()
	var mix := {}
	var area := 0.0
	var mass := 0.0
	var tris := 0
	var box := AABB()
	var first := true
	var sis: Array = (b["surf"] as Dictionary).keys()
	sis.sort()
	# where the cut tore it (over all its surfaces), and its box's least extent (how deep a break face can go)
	var tris_v: Array = []
	var from: Array = []          # [si, k] per triangle
	for si0: int in sis:
		var ids0: Array = b["surf"][si0]
		var V0: PackedVector3Array = (pools[si0] as Pool).v
		for k0 in range(0, ids0.size(), 3):
			tris_v.append_array([V0[ids0[k0]], V0[ids0[k0 + 1]], V0[ids0[k0 + 2]]])
			from.append([si0, k0])
	var torn := torn_edges(tris_v, edges_all)
	var torn_by := {}              # si -> [[k, e]]
	for te: Array in torn:
		var fr: Array = from[int(te[0]) / 3]
		if not torn_by.has(fr[0]):
			torn_by[fr[0]] = []
		(torn_by[fr[0]] as Array).append([int(fr[1]), int(te[1])])
	var box0 := AABB()
	for q0 in tris_v.size():
		box0 = AABB(tris_v[q0], Vector3.ZERO) if q0 == 0 else box0.expand(tris_v[q0])
	var least := minf(box0.size.x, minf(box0.size.y, box0.size.z))
	var capped := 0
	var cap_tris := 0
	for si: int in sis:
		var ids: Array = b["surf"][si]
		var pool: Pool = pools[si]
		var s: Dictionary = surfaces[si]
		var ms: Dictionary = msurfs[si] if si < msurfs.size() else {}
		var cls := KDestructParams.class_of(ms.get("lib", s.get("lib")), ms.get("fam", s.get("fam")))
		var structural := not bool(s.get("non_structural", ms.get("nonStructural", false))) and not bool(s.get("glass", false))
		var remap := {}
		var V := pool.v
		var out_v := PackedVector3Array()
		var out_n := PackedVector3Array()
		var out_t := PackedFloat32Array()
		var out_c := PackedColorArray()
		var out_uv := PackedVector2Array()
		var out_uv2 := PackedVector2Array()
		var out_i := PackedInt32Array()
		for k in ids.size():
			var o: int = ids[k]
			if not remap.has(o):
				remap[o] = out_v.size()
				out_v.append(V[o])
				if pool.has_n:
					out_n.append(pool.n[o])
				if pool.has_t:
					for q in 4:
						out_t.append(pool.t[o * 4 + q])
				if pool.has_c:
					out_c.append(pool.c[o])
				if pool.has_uv:
					out_uv.append(pool.uv[o])
				if pool.has_uv2:
					out_uv2.append(pool.uv2[o])
				if first:
					box = AABB(V[o], Vector3.ZERO)
					first = false
				else:
					box = box.expand(V[o])
			out_i.append(remap[o])
		var a := 0.0
		for k in range(0, ids.size(), 3):
			a += 0.5 * (V[ids[k + 1]] - V[ids[k]]).cross(V[ids[k + 2]] - V[ids[k]]).length()
		tris += ids.size() / 3
		if structural:
			mix[cls] = float(mix.get(cls, 0.0)) + a
			area += a
			var m := KDestructParams.mat(cls)
			mass += a * float(m["thick"]) * float(m["density"])
		else:
			mix["~" + cls] = float(mix.get("~" + cls, 0.0)) + a
		# its torn edges capped: a break face back into the wall, in this surface's own material
		if caps and torn_by.has(si):
			var depth_cls := float(KDestructParams.mat(cls)["thick"])
			# (a wall drawn as two faces: each face's cap goes half way back; a single sheet: its class's thickness)
			var depth := depth_cls if least < 0.06 else minf(depth_cls, least * 0.5 + 0.02)
			depth = maxf(depth, CAP_MIN)
			var tgt := {"v": out_v, "n": out_n, "t": out_t, "c": out_c, "uv": out_uv, "uv2": out_uv2, "i": out_i}
			out_v = PackedVector3Array()
			out_n = PackedVector3Array()
			out_t = PackedFloat32Array()
			out_c = PackedColorArray()
			out_uv = PackedVector2Array()
			out_uv2 = PackedVector2Array()
			out_i = PackedInt32Array()
			for te2: Array in torn_by[si]:
				var k := int(te2[0])
				var e := int(te2[1])
				var ia: int = ids[k + e]
				var ib: int = ids[k + (e + 1) % 3]
				var ic: int = ids[k + (e + 2) % 3]
				cap_tris += _cap(pool, ia, ib, ic, depth, tgt)
				capped += 1
			out_v = tgt["v"]
			out_n = tgt["n"]
			out_t = tgt["t"]
			out_c = tgt["c"]
			out_uv = tgt["uv"]
			out_uv2 = tgt["uv2"]
			out_i = tgt["i"]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = out_v
		if not out_n.is_empty():
			arr[Mesh.ARRAY_NORMAL] = out_n
		if not out_t.is_empty():
			arr[Mesh.ARRAY_TANGENT] = out_t
		if not out_c.is_empty():
			arr[Mesh.ARRAY_COLOR] = out_c
		if not out_uv.is_empty():
			arr[Mesh.ARRAY_TEX_UV] = out_uv
		if not out_uv2.is_empty():
			arr[Mesh.ARRAY_TEX_UV2] = out_uv2
		arr[Mesh.ARRAY_INDEX] = out_i
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, s.get("material"))
	# its class: the structural class with the most area; it burns as the most flammable class holding a fifth of it
	var cls_main := "plain"
	var best := -1.0
	for c: String in mix:
		if not c.begins_with("~") and float(mix[c]) > best:
			best = float(mix[c])
			cls_main = c
	var burn_cls := ""
	var fastest := INF
	for c2: String in mix:
		var cc := c2.trim_prefix("~")
		var share := float(mix[c2]) / maxf(area, 1e-4)
		var ign := float(KDestructParams.mat(cc)["ign_min"])
		if ign > 0.0 and (share >= 0.2 or (area < 1e-3)) and ign < fastest:
			fastest = ign
			burn_cls = cc
	# its plan: its box clipped to its cell (a triangle goes to a cell by its centroid, so the box reaches past it)
	var plan := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
	var kp := key.split(":")
	if kp.size() >= 3:
		var cs := ROOF_CELL if kp[0] == "roof" else _cell
		var o := Vector2.ZERO if kp[0] == "roof" else _org
		var cell := Rect2(o.x + float(kp[1]) * cs, o.y + float(kp[2]) * cs, cs, cs)
		var clip := cell.intersection(plan)
		if clip.size.x > 0.0 or clip.size.y > 0.0:
			plan = clip
	return {"id": pid + "/" + key, "key": key, "plan": plan, "phase": String(b["phase"]), "aabb": box, "area": area, "mass": mass,
		"cls": cls_main, "burn_cls": burn_cls, "mix": mix, "mesh": mesh, "tris": tris, "under": [], "beside": [],
		"ground": false, "cost0": -1, "torn": torn.size(), "capped": capped, "cap_tris": cap_tris}


## a break face on a torn edge a..b of triangle (a, b, c): the edge cut into CAP_SEG steps, each step's inner point set
## back into the wall by `depth` (roughly, by place) and in from the edge a little, so the face is rough and sits inset;
## the triangles appended to tgt's arrays (packed arrays: written back by the caller). Returns how many
static func _cap(pool: Pool, ia: int, ib: int, ic: int, depth: float, tgt: Dictionary) -> int:
	var pa: Vector3 = pool.v[ia]
	var pb: Vector3 = pool.v[ib]
	var pc: Vector3 = pool.v[ic]
	var ed := pb - pa
	var L := ed.length()
	if L < 1e-4:
		return 0
	# the face's outward normal (the pack's normals; else the winding's, Godot's fronts being clockwise)
	var nf := -(pb - pa).cross(pc - pa)
	if pool.has_n:
		var ns := pool.n[ia] + pool.n[ib] + pool.n[ic]
		if ns.length_squared() > 1e-8:
			nf = ns
	if nf.length_squared() < 1e-10:
		return 0
	nf = nf.normalized()
	# out of the chunk across the edge, in the face's plane
	var out := ed.cross(nf).normalized()
	if out.dot((pa + pb) * 0.5 - (pa + pb + pc) / 3.0) < 0.0:
		out = -out
	var segs := maxi(1, ceili(L / CAP_SEG))
	# (packed arrays out of a Dictionary are copies: taken out here, written back at the end)
	var V: PackedVector3Array = tgt["v"]
	var NN: PackedVector3Array = tgt["n"]
	var TT: PackedFloat32Array = tgt["t"]
	var CC: PackedColorArray = tgt["c"]
	var UV: PackedVector2Array = tgt["uv"]
	var UV2: PackedVector2Array = tgt["uv2"]
	var I: PackedInt32Array = tgt["i"]
	# (and the Dictionary's hold dropped, so the appends write in place, not copy-on-write each time)
	for k0: String in ["v", "n", "t", "c", "uv", "uv2", "i"]:
		tgt[k0] = null
	var base := V.size()
	var ua: Vector2 = pool.uv[ia] if pool.has_uv else Vector2.ZERO
	var ub: Vector2 = pool.uv[ib] if pool.has_uv else Vector2.ZERO
	for j in segs + 1:
		var f := float(j) / float(segs)
		var p := pa.lerp(pb, f)
		var r1 := _jit(p, 1)
		var r2 := _jit(p, 2)
		var r3 := _jit(p, 3)
		# (the ends stay on the edge's own line back, so the next edge's face meets this one)
		var end := j == 0 or j == segs
		var q := p - nf * depth * (0.75 + 0.5 * r1) - out * (0.0 if end else 0.015 + 0.05 * r2) + ed / L * ((r3 - 0.5) * 0.08 if not end else 0.0)
		for pt: Vector3 in [p, q]:
			V.append(pt)
			if pool.has_n:
				NN.append(out)
			if pool.has_t:
				var tt := ed / L
				TT.append_array([tt.x, tt.y, tt.z, 1.0])
			if pool.has_c:
				CC.append(pool.c[ia].lerp(pool.c[ib], f))
			if pool.has_uv:
				# (the face takes the wall's texture where it tore, run back over the depth)
				var u := ua.lerp(ub, f)
				UV.append(u if pt == p else u + Vector2(0.0, depth * 0.5))
			if pool.has_uv2:
				UV2.append(pool.uv2[ia].lerp(pool.uv2[ib], f))
	tgt["v"] = V
	tgt["n"] = NN
	tgt["t"] = TT
	tgt["c"] = CC
	tgt["uv"] = UV
	tgt["uv2"] = UV2
	var n := 0
	for j2 in segs:
		var p0 := base + j2 * 2
		var q0 := p0 + 1
		var p1 := p0 + 2
		var q1 := p0 + 3
		for tri: Array in [[p0, p1, q1], [p0, q1, q0]]:
			var a: Vector3 = V[tri[0]]
			var b2: Vector3 = V[tri[1]]
			var c2: Vector3 = V[tri[2]]
			# (front clockwise: its cross product against the face's outward direction)
			if (b2 - a).cross(c2 - a).dot(out) > 0.0:
				I.append_array([tri[0], tri[2], tri[1]])
			else:
				I.append_array([tri[0], tri[1], tri[2]])
			n += 1
	tgt["i"] = I
	return n


## a render is a skin: a chunk whose structural class is plaster or paint stands on what the building's walls are built
## of under it (the wall phase's largest class that is not a skin or glass), its mass and strength that backing's;
## a building of nothing but render (wattle and daub) keeps the render's own
const SKINS := ["plaster", "painted"]
const BEARING := ["stone", "brick", "earth", "wood", "metal", "paving"]   # what a wall under a render can be


static func _backing(chunks: Array) -> void:
	var by := {}
	for ch: Dictionary in chunks:
		if String(ch["phase"]) != "wall":
			continue
		for c: String in (ch["mix"] as Dictionary):
			if not c in BEARING:
				continue
			by[c] = float(by.get(c, 0.0)) + float(ch["mix"][c])
	var back := ""
	var best := 0.0
	for c2: String in by:
		if float(by[c2]) > best:
			best = float(by[c2])
			back = c2
	if back == "":
		return
	var mb := KDestructParams.mat(back)
	for ch2: Dictionary in chunks:
		if String(ch2["cls"]) in SKINS:
			ch2["skin"] = ch2["cls"]
			ch2["cls"] = back
			ch2["mass"] = float(ch2["area"]) * float(mb["thick"]) * float(mb["density"])


## what holds what: B is under A when they touch and B starts lower (its bottom 0.2 m under A's); else they are beside
## each other. Grounded: the footing, and any chunk starting within 0.35 m of the building's lowest point. cost0: the
## support cost whole (free up through `under`, one a sideways hop; -1 when nothing grounded reaches it)
static func _supports(chunks: Array) -> void:
	if chunks.is_empty():
		return
	var lo := INF
	for ch: Dictionary in chunks:
		lo = minf(lo, (ch["aabb"] as AABB).position.y)
	for i in chunks.size():
		var A: Dictionary = chunks[i]
		var ab: AABB = A["aabb"]
		A["ground"] = String(A["phase"]) == "foot" or ab.position.y <= lo + 0.35
		var ag := ab.grow(GROW)
		for j in chunks.size():
			if i == j:
				continue
			var bb: AABB = chunks[j]["aabb"]
			if not ag.intersects(bb):
				continue
			# (held from under only where their plans overlap: a wall over a hole is not held by the chunks either side
			# of the hole below it, only beside them, which its material's slack may or may not span)
			var pa: Rect2 = A["plan"]
			var pb: Rect2 = chunks[j]["plan"]
			var ox := minf(pa.end.x, pb.end.x) - maxf(pa.position.x, pb.position.x)
			var oz := minf(pa.end.y, pb.end.y) - maxf(pa.position.y, pb.position.y)
			var over := ox >= minf(OVERLAP, minf(pa.size.x, pb.size.x) * 0.5) and oz >= minf(OVERLAP, minf(pa.size.y, pb.size.y) * 0.5)
			if over and bb.position.y < ab.position.y - 0.2:
				(A["under"] as Array).append(j)
			elif not (over and ab.position.y < bb.position.y - 0.2):
				(A["beside"] as Array).append(j)
	# the reverse of `under`: whom each chunk holds up
	for i in chunks.size():
		chunks[i]["holds"] = []
	for i in chunks.size():
		for j: int in chunks[i]["under"]:
			(chunks[j]["holds"] as Array).append(i)
	var alive := PackedByteArray()
	alive.resize(chunks.size())
	alive.fill(1)
	var cost := support_costs(chunks, alive)
	for i in chunks.size():
		chunks[i]["cost0"] = cost[i]


## each chunk's support cost over the chunks still standing (alive[i] 1): a 0-1 search from the grounded ones, free up
## through what a chunk holds, one a sideways hop; -1 where nothing standing and grounded reaches it
static func support_costs(chunks: Array, alive: PackedByteArray) -> PackedInt32Array:
	var n := chunks.size()
	var cost := PackedInt32Array()
	cost.resize(n)
	cost.fill(-1)
	var buckets: Array = [[]]
	for i in n:
		if alive[i] == 1 and bool(chunks[i]["ground"]):
			cost[i] = 0
			(buckets[0] as Array).append(i)
	var k := 0
	while k < buckets.size():
		var b: Array = buckets[k]
		var at := 0
		while at < b.size():
			var i: int = b[at]
			at += 1
			if cost[i] != k:
				continue
			for j: int in chunks[i]["holds"]:
				if alive[j] == 1 and (cost[j] == -1 or cost[j] > k):
					cost[j] = k
					b.append(j)
			for j2: int in chunks[i]["beside"]:
				if alive[j2] == 1 and (cost[j2] == -1 or cost[j2] > k + 1):
					cost[j2] = k + 1
					if buckets.size() <= k + 1:
						buckets.append([])
					(buckets[k + 1] as Array).append(j2)
		k += 1
	return cost


# ---- what a piece rests on and what lies there: its support points, its triangles, heightfields --------------------------

const REST_DIRS := 64           # a chunk's support points: its vertices furthest out in this many directions
const GRID_CELL := 0.2          # a heightfield's cell (m): what lies where, walked on and steered round

static var _dirs := PackedVector3Array()


## the directions a chunk's support points are taken in: the 26 of a cube (faces, edges, corners) and a spiral's
static func rest_dirs() -> PackedVector3Array:
	if not _dirs.is_empty():
		return _dirs
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			for z in [-1, 0, 1]:
				if x != 0 or y != 0 or z != 0:
					_dirs.append(Vector3(x, y, z).normalized())
	var n := REST_DIRS - _dirs.size()
	for k in n:
		var yy := 1.0 - 2.0 * (k + 0.5) / n
		var r := sqrt(maxf(0.0, 1.0 - yy * yy))
		var ph := k * PI * (3.0 - sqrt(5.0))
		_dirs.append(Vector3(cos(ph) * r, yy, sin(ph) * r))
	return _dirs


## a chunk's triangles, three points each (chunk-local, as its mesh has them); cached in the chunk
static func tris(ch: Dictionary) -> PackedVector3Array:
	if ch.has("tri_pts"):
		return ch["tri_pts"]
	var out := PackedVector3Array()
	var m := ch.get("mesh") as ArrayMesh
	if m != null:
		for s in m.get_surface_count():
			var arr := m.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: Variant = arr[Mesh.ARRAY_INDEX]
			if I is PackedInt32Array and not (I as PackedInt32Array).is_empty():
				for ix: int in I:
					out.append(V[ix])
			else:
				out.append_array(V)
	ch["tri_pts"] = out
	return out


## what a piece of a chunk rests on: {pts: its vertices furthest out in REST_DIRS directions (a stand-in for its convex
## hull: a post's foot, a slab's corners), com: its centre of mass (its faces' area-weighted middles)}, both relative to its
## box's middle (the fall's pivot). Its box's corners when it has no faces. Cached in the chunk, so once a prototype
static func rest_points(ch: Dictionary) -> Dictionary:
	if ch.has("rest_pts"):
		return {"pts": ch["rest_pts"], "com": ch["rest_com"]}
	var ab: AABB = ch["aabb"]
	var c := ab.get_center()
	var tv := tris(ch)
	var pts := PackedVector3Array()
	var com := Vector3.ZERO
	if tv.size() < 3:
		for cx in [-0.5, 0.5]:
			for cy in [-0.5, 0.5]:
				for cz in [-0.5, 0.5]:
					pts.append(ab.size * Vector3(cx, cy, cz))
	else:
		# (its distinct vertices first, on a 1 cm grid: a mesh repeats each one in every face round it)
		var seen := {}
		var U := PackedVector3Array()
		for p: Vector3 in tv:
			var k := Vector3i(roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0))
			if not seen.has(k):
				seen[k] = true
				U.append(p - c)
		var D := rest_dirs()
		var best := PackedInt32Array()
		best.resize(D.size())
		var bd := PackedFloat32Array()
		bd.resize(D.size())
		bd.fill(-INF)
		for ui in U.size():
			var u: Vector3 = U[ui]
			for di in D.size():
				var dd := u.dot(D[di])
				if dd > bd[di]:
					bd[di] = dd
					best[di] = ui
		var took := {}
		for bi: int in best:
			if not took.has(bi):
				took[bi] = true
				pts.append(U[bi])
		var area := 0.0
		for k2 in range(0, tv.size() - 2, 3):
			var a := (tv[k2 + 1] - tv[k2]).cross(tv[k2 + 2] - tv[k2]).length() * 0.5
			area += a
			com += (tv[k2] + tv[k2 + 1] + tv[k2 + 2]) / 3.0 * a
		com = (com / area - c) if area > 1e-6 else Vector3.ZERO
	ch["rest_pts"] = pts
	ch["rest_com"] = com
	return {"pts": pts, "com": com}


## a heightfield of triangles `tv` placed by `xf`: the highest surface over each GRID_CELL cell (its faces' middles in the
## cell, its edges and corners). {o: Vector2 (its corner, x z), nx, nz, h: PackedFloat32Array (-INF where nothing lies),
## lo: Vector3, hi: Vector3 (its bounds)}
static func grid(tv: PackedVector3Array, xf: Transform3D, cell: float = GRID_CELL, under: bool = false) -> Dictionary:
	# (under: the lowest surface over each cell instead, its underside, as -height so the same raster serves)
	if under:
		var flip := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1)), Vector3.ZERO) * xf
		var gu := grid(tv, flip, cell, false)
		var hu: PackedFloat32Array = gu["h"]
		for k in hu.size():
			hu[k] = INF if hu[k] == -INF else -hu[k]
		gu["h"] = hu
		var lo_u: Vector3 = gu["lo"]
		var hi_u: Vector3 = gu["hi"]
		gu["lo"] = Vector3(lo_u.x, -hi_u.y, lo_u.z)
		gu["hi"] = Vector3(hi_u.x, -lo_u.y, hi_u.z)
		return gu
	var W := PackedVector3Array()
	W.resize(tv.size())
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for k in tv.size():
		var p: Vector3 = xf * tv[k]
		W[k] = p
		lo = lo.min(p)
		hi = hi.max(p)
	if tv.is_empty():
		return {"o": Vector2.ZERO, "nx": 0, "nz": 0, "h": PackedFloat32Array(), "lo": Vector3.ZERO, "hi": Vector3.ZERO, "cell": cell}
	var o := Vector2(lo.x, lo.z)
	var nx := maxi(1, int(ceil((hi.x - lo.x) / cell)) + 1)
	var nz := maxi(1, int(ceil((hi.z - lo.z) / cell)) + 1)
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	h.fill(-INF)
	for k in range(0, W.size() - 2, 3):
		var a: Vector3 = W[k]
		var b: Vector3 = W[k + 1]
		var c: Vector3 = W[k + 2]
		# its edges and corners (a post thinner than a cell, a face on its edge)
		for e in 3:
			var p0: Vector3 = W[k + e]
			var p1: Vector3 = W[k + (e + 1) % 3]
			var n := maxi(1, int(ceil(Vector2(p1.x - p0.x, p1.z - p0.z).length() / (cell * 0.5))))
			for s in n + 1:
				var q := p0.lerp(p1, float(s) / n)
				var qi := clampi(int(floor((q.x - o.x) / cell)), 0, nx - 1)
				var qj := clampi(int(floor((q.z - o.y) / cell)), 0, nz - 1)
				if q.y > h[qj * nx + qi]:
					h[qj * nx + qi] = q.y
		# its face: every cell middle inside it, at the face's height there
		var den := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(den) < 1e-8:
			continue
		var i0 := maxi(0, int(floor((minf(a.x, minf(b.x, c.x)) - o.x) / cell)))
		var i1 := mini(nx - 1, int(floor((maxf(a.x, maxf(b.x, c.x)) - o.x) / cell)))
		var j0 := maxi(0, int(floor((minf(a.z, minf(b.z, c.z)) - o.y) / cell)))
		var j1 := mini(nz - 1, int(floor((maxf(a.z, maxf(b.z, c.z)) - o.y) / cell)))
		for j in range(j0, j1 + 1):
			var pz := o.y + (j + 0.5) * cell
			for i in range(i0, i1 + 1):
				var px := o.x + (i + 0.5) * cell
				var w0 := ((b.z - c.z) * (px - c.x) + (c.x - b.x) * (pz - c.z)) / den
				var w1 := ((c.z - a.z) * (px - c.x) + (a.x - c.x) * (pz - c.z)) / den
				var w2 := 1.0 - w0 - w1
				if w0 < -1e-4 or w1 < -1e-4 or w2 < -1e-4:
					continue
				var y := w0 * a.y + w1 * b.y + w2 * c.y
				var ci := j * nx + i
				if y > h[ci]:
					h[ci] = y
	# (stored when done: a packed array in a dictionary is a copy once written to)
	return {"o": o, "nx": nx, "nz": nz, "h": h, "lo": lo, "hi": hi, "cell": cell}


## the heightfield's top at (x, z), -INF off it or where nothing lies
static func grid_at(g: Dictionary, x: float, z: float) -> float:
	var nx := int(g.get("nx", 0))
	if nx == 0:
		return -INF
	var cell := float(g["cell"])
	var o: Vector2 = g["o"]
	var i := int(floor((x - o.x) / cell))
	var j := int(floor((z - o.y) / cell))
	if i < 0 or j < 0 or i >= nx or j >= int(g["nz"]):
		return -INF
	return float((g["h"] as PackedFloat32Array)[j * nx + i])


