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
##   cut.chunks[i] = {id, phase ("foot" | "wall" | "roof"), aabb, area, mass, cls, burn_cls, mix, mesh, under, beside,
##                    ground, cost0, tris}

const CELL := 2.5
const ROOF_CELL := 3.0
const BAND := 3.0
const MAX_EDGE := 1.6
const GROW := 0.3
const OVERLAP := 0.25           # plans overlapping this much (or half the thinner one) bear one on the other

static var _cache := {}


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


static func cut(pid: String, proto: Dictionary) -> Dictionary:
	if _cache.has(pid):
		return _cache[pid]
	var meta: Dictionary = proto.get("meta", {})
	var msurfs: Array = meta.get("surfaces", [])
	var surfaces: Array = proto.get("surfaces", [])
	var buckets := {}        # chunk key -> {phase, surf: {si: Array of pool indices}}
	var pools: Array = []    # [Pool] per surface
	var tri_total := 0
	var lim := MAX_EDGE * MAX_EDGE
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
	var chunks: Array = []
	var keys := buckets.keys()
	keys.sort()
	for key: String in keys:
		chunks.append(_chunk(pid, key, buckets[key], surfaces, msurfs, pools))
	_backing(chunks)
	_supports(chunks)
	var out := {"pid": pid, "chunks": chunks, "tris": tri_total, "meta": meta}
	_cache[pid] = out
	return out


static func _key(phase: String, c: Vector3) -> String:
	match phase:
		"foot":
			return "foot"
		"roof":
			return "roof:%d:%d" % [floori(c.x / ROOF_CELL), floori(c.z / ROOF_CELL)]
		_:
			return "wall:%d:%d:%d" % [floori(c.x / CELL), floori(c.z / CELL), floori(c.y / BAND)]

static func _chunk(pid: String, key: String, b: Dictionary, surfaces: Array, msurfs: Array, pools: Array) -> Dictionary:
	var mesh := ArrayMesh.new()
	var mix := {}
	var area := 0.0
	var mass := 0.0
	var tris := 0
	var box := AABB()
	var first := true
	var sis: Array = (b["surf"] as Dictionary).keys()
	sis.sort()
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
		var ign := float(KDestructParams.mat(cc)["ign_s"])
		if ign > 0.0 and (share >= 0.2 or (area < 1e-3)) and ign < fastest:
			fastest = ign
			burn_cls = cc
	# its plan: its box clipped to its cell (a triangle goes to a cell by its centroid, so the box reaches past it)
	var plan := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
	var kp := key.split(":")
	if kp.size() >= 3:
		var cs := ROOF_CELL if kp[0] == "roof" else CELL
		var cell := Rect2(float(kp[1]) * cs, float(kp[2]) * cs, cs, cs)
		var clip := cell.intersection(plan)
		if clip.size.x > 0.0 or clip.size.y > 0.0:
			plan = clip
	return {"id": pid + "/" + key, "key": key, "plan": plan, "phase": String(b["phase"]), "aabb": box, "area": area, "mass": mass,
		"cls": cls_main, "burn_cls": burn_cls, "mix": mix, "mesh": mesh, "tris": tris, "under": [], "beside": [],
		"ground": false, "cost0": -1}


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


