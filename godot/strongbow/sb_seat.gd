extends RefCounted
## SEATING STRONGBOW'S FULL DESIGN (kits/ancients' strongbow-today, exported as world-oidong-highrift/places/
## sfgtxw10kr-arcology) on a world's own ground. The page is drawn for its own flat floor, its own 2,200 m of straight cliff and
## its own plateau slab, so set down as it is on any other ground its town hovers over the apron, its slab ends in a square
## corner, and the world's scarp fills the bay. Shared by the streamed world (krator/world_stream.gd arcology) and Greater
## Xanadu (xanadu/xa_strongbow_mount.gd).
##
## THE DESIGN'S FRAME (KratorWorld.build's root): metres about the anchor, the lip at the bay's centre: y 0 the lip, y FLOOR the
## valley floor, +z out of the rock, the face's foot about z +32 and its rim about z 0, the bay |x| < BAY_HW back to z BAY_BACK.
## `ground` is always a Callable (x, z) -> the world's ground height in that frame (a scaled host divides by its scale).

const FLOOR := -900.0
const BAY_HW := 95.0
const BAY_BACK := -58.1               # the bay's back wall (the page's z -90, less the anchor's -31.9)
const FOOT_BOX := Rect2(-200.0, -70.0, 400.0, 310.0)   # x, z: the podium, lobby, wings and plaza, built as one level floor
const FOOT_EASE := 60.0
## how a world's foot is laid out: the boxes (x, z) kept level on the design's floor, and how far past them the pieces ease down to
## the world's ground. WORLD_FOOT: a ground left as it is, near level (the streamed world's apron). HILL_FOOT: a hillside whose host
## lays a terrace under the boxes itself (Greater Xanadu's apron falls a metre in four): the podium, the plaza's forecourt and
## the fallen drums west of the bay stand on the terrace, and past it every piece stands on the ground it has, its long faces
## (the road's, the line's bed) cut to "cell" metres to bend with it. "sink": how deep the cliff's ends go into the world's own face.
## "trim": where the world's cliff turns away from the design's line, the plateau's ends go down into the ground and stop there
const WORLD_FOOT := {"flat": [FOOT_BOX], "ease": FOOT_EASE, "sink": SINK}
const HILL_FOOT := {"flat": [FOOT_BOX, Rect2(-120.0, 0.0, 240.0, 298.0), Rect2(-345.0, -20.0, 200.0, 204.0)], "ease": 0.01, "cell": 12.0, "sink": 32.0, "trim": true}
const SbHuman := preload("res://strongbow/sb_human.gd")
## the lip as the design builds on it: the toll post, the caravan yard, the gatehouse and the rim gallery stand on y 0, and the page's
## plateau rolls 2 to 9 m over that floor (it buried them): it is cut down to the floor here, eased out over LIP_EASE
const LIP_BOX := Rect2(-815.0, -150.0, 722.0, 190.0)     # x, z (page z -182 to 8)
const LIP_EASE := 34.0
const LIP_CUT := 0.12                 # under the floor
const SINK := 6.0                     # how far the block's tapered ends and back go under the world's ground


# ---------------------------------------------------------------- the town on the apron

## how much a point of the foot follows the world's ground: 0 over the level floor, 1 from the ease outside it
static func drape_w(x: float, z: float, foot := WORLD_FOOT) -> float:
	return smoothstep(0.0, float(foot["ease"]), off_flat(x, z, foot))


## how far a point stands outside the foot's level boxes
static func off_flat(x: float, z: float, foot := WORLD_FOOT) -> float:
	var best := INF
	for b: Rect2 in foot["flat"]:
		var dx := maxf(maxf(b.position.x - x, x - b.end.x), 0.0)
		var dz := maxf(maxf(b.position.y - z, z - b.end.y), 0.0)
		best = minf(best, dx * dx + dz * dz)
	return sqrt(best)


## every piece at the foot moved up or down (never sideways, never turned) by the ground's height under it off the design's floor.
## `houses` (SbHuman.town's plots, each with its floor's "level"): a house goes up or down whole, by its floor, so on a hillside
## it stands upright and level instead of leaning with the slope
static func drape(design: Node3D, ground: Callable, foot := WORLD_FOOT, houses: Array = [], lift := 0.12) -> Dictionary:
	var hash := SbHuman.plot_hash(houses)
	var rep := {"vertices": 0, "instances": 0, "min": 0.0, "max": 0.0}
	var rock := rock_of(design)
	for b_v: Node in design.get_node("Buckets").get_children():
		var mi := b_v as MeshInstance3D
		if mi == null or mi.mesh == null or mi == rock or mi.mesh.get_aabb().position.y > FLOOR + 160.0:
			continue
		var out := ArrayMesh.new()
		var moved := 0
		var town := not houses.is_empty() and SbHuman.is_town(mi)
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			if foot.has("cell") and not town:
				refine(arr, foot)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in V.size():
				var v := V[i]
				if v.y > FLOOR + 160.0:
					continue
				var h := SbHuman.house_at(v, houses, hash) if town and v.y < FLOOR + SbHuman.TOWN_TOP * 1.6 else -1
				var d := float(houses[h]["level"]) - FLOOR if h >= 0 else drape_dy(v, ground, foot, lift)
				if d == 0.0:
					continue
				V[i] = Vector3(v.x, v.y + d, v.z)
				rep["min"] = minf(rep["min"], d)
				rep["max"] = maxf(rep["max"], d)
				moved += 1
			arr[Mesh.ARRAY_VERTEX] = V
			out.add_surface_from_arrays(mi.mesh.surface_get_primitive_type(s), arr)
		if moved > 0:
			mi.mesh = KratorCook.cook_mesh(out)
			rep["vertices"] = int(rep["vertices"]) + moved
	for mm: MultiMeshInstance3D in SbHuman.multis(design):
		var M := mm.multimesh
		var st := SbHuman.stride(M)
		var B := M.buffer
		var hit := 0
		for k in M.instance_count:
			var T := SbHuman.get_xf(B, k * st)
			if T.origin.y > FLOOR + 118.0 or T.origin.y < FLOOR - 50.0:
				continue
			var ax := long_axis(T)
			if ax != Vector3.ZERO:            # a beam laid along the ground (the line's): each end on the ground under it
				var a := T.origin - ax * 0.5
				var b := T.origin + ax * 0.5
				var a2 := a + Vector3(0.0, drape_dy(a, ground, foot, lift), 0.0)
				var b2 := b + Vector3(0.0, drape_dy(b, ground, foot, lift), 0.0)
				var turn := Quaternion(ax.normalized(), (b2 - a2).normalized())
				T = Transform3D(Basis(turn) * T.basis, (a2 + b2) * 0.5)
			else:
				var h := SbHuman.house_at(T.origin, houses, hash) if not houses.is_empty() and T.basis.get_scale().length() < 40.0 else -1
				if h >= 0:
					T.origin.y += float(houses[h]["level"]) - FLOOR
					SbHuman.put_xf(B, k * st, T)
					hit += 1
					continue
				var w := drape_w(T.origin.x, T.origin.z, foot)
				if w <= 0.0:
					continue
				T.origin.y += (float(ground.call(T.origin.x, T.origin.z)) - FLOOR) * w
			SbHuman.put_xf(B, k * st, T)
			hit += 1
		if hit > 0:
			M.buffer = B
			rep["instances"] = int(rep["instances"]) + hit
	return rep


## the faces lying at the foot outside its level boxes cut until no edge is longer than the foot's cell: an edge is cut by its own
## length alone, so the faces on both its sides are cut at the same point
static func refine(arr: Array, foot: Dictionary) -> void:
	var cell := float(foot["cell"])
	for pass_n in 8:
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I := SbHuman.index_of(arr)
		var mids := {}
		var add := []
		var out := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var c := [I[t], I[t + 1], I[t + 2]]
			var m := [-1, -1, -1]
			var n := 0
			for e in 3:
				var i: int = c[e]
				var j: int = c[(e + 1) % 3]
				var a := V[i]
				var b := V[j]
				if maxf(a.y, b.y) > FLOOR + 6.0 or minf(a.y, b.y) < FLOOR - 6.0 or Vector2(a.x - b.x, a.z - b.z).length() <= cell:
					continue
				if off_flat(a.x, a.z, foot) <= 0.0 and off_flat(b.x, b.z, foot) <= 0.0:
					continue
				var key := Vector2i(mini(i, j), maxi(i, j))
				if not mids.has(key):
					mids[key] = V.size() + add.size()
					add.append([i, j, i, Vector3(0.5, 0.5, 0.0)])
				m[e] = mids[key]
				n += 1
			if n == 0:
				out.append_array(PackedInt32Array(c))
			elif n == 3:
				out.append_array(PackedInt32Array([c[0], m[0], m[2], m[0], c[1], m[1], m[2], m[1], c[2], m[0], m[1], m[2]]))
			else:
				# turned so that the first edge is cut, and with two cut the first two
				var r := 0
				while m[r] < 0 or (n == 2 and m[(r + 1) % 3] < 0):
					r += 1
				var c0: int = c[r]
				var c1: int = c[(r + 1) % 3]
				var c2: int = c[(r + 2) % 3]
				var m0: int = m[r]
				if n == 1:
					out.append_array(PackedInt32Array([c0, m0, c2, m0, c1, c2]))
				else:
					var m1: int = m[(r + 1) % 3]
					out.append_array(PackedInt32Array([m0, c1, m1, c0, m0, m1, c0, m1, c2]))
		if add.is_empty():
			return
		SbHuman._append(arr, add)
		arr[Mesh.ARRAY_INDEX] = out


## how far the drape lifts a point of the foot
static func drape_dy(v: Vector3, ground: Callable, foot := WORLD_FOOT, lift := 0.12) -> float:
	var w := drape_w(v.x, v.z, foot) * smoothstep(FLOOR + 160.0, FLOOR + 80.0, v.y)
	return 0.0 if w <= 0.0 else (float(ground.call(v.x, v.z)) - FLOOR + lift) * w


## a piece's length where it is a level beam over 60 m long at the foot (its longest axis), else zero
static func long_axis(T: Transform3D) -> Vector3:
	if T.origin.y > FLOOR + 12.0:
		return Vector3.ZERO
	for c: Vector3 in [T.basis.x, T.basis.y, T.basis.z]:
		if c.length() > 60.0 and absf(c.normalized().y) < 0.1:
			return c
	return Vector3.ZERO


# ---------------------------------------------------------------- the cliff block

static func is_rock(mi: MeshInstance3D) -> bool:
	return mi.mesh != null and mi.mesh.get_aabb().size.x > 2000.0 and mi.mesh.get_aabb().size.y > 850.0


static func rock_of(design: Node3D) -> MeshInstance3D:
	if design.has_meta("sb_rock"):        # fitted: narrower than is_rock's
		return design.get_node_or_null(design.get_meta("sb_rock") as NodePath) as MeshInstance3D
	for b: Node in design.get_node("Buckets").get_children():
		if b is MeshInstance3D and is_rock(b as MeshInstance3D):
			return b as MeshInstance3D
	return null


## one column of the world's scarp at x: where its face stands (z, a row every 20 m of height) and its rim's height
static func _column(ground: Callable, x: float) -> Dictionary:
	var zs := PackedFloat32Array()
	var hs := PackedFloat32Array()
	var z := 200.0
	while z >= -700.0:
		zs.append(z)
		hs.append(float(ground.call(x, z)))
		z -= 5.0
	var rows := PackedFloat32Array()
	for r in range(0, 61):
		var y := FLOOR + 20.0 * float(r)
		var at := -700.0 if rows.is_empty() else rows[rows.size() - 1]     # over the rim: the rim's own place
		for i in range(1, zs.size()):
			if hs[i] >= y:
				var f := clampf((y - hs[i - 1]) / maxf(hs[i] - hs[i - 1], 0.001), 0.0, 1.0)
				at = lerpf(zs[i - 1], zs[i], f)
				break
		rows.append(at)
	# the rim: the ground 120 m in from where the face starts to climb
	return {"rows": rows, "rim": float(ground.call(x, rows[2] - 120.0))}


static func _face_z(C: Dictionary, y: float) -> float:
	var f := clampf((y - FLOOR) / 20.0, 0.0, 59.999)
	var rows: PackedFloat32Array = C["rows"]
	return lerpf(rows[int(f)], rows[int(f) + 1], f - floorf(f))


## the block's own taper at x (0 the design's cliff, 1 wholly in the world's): ragged by the strata's beds (23 m), so the basalt
## ends in ledges let into the scarp rather than on one line
static func taper(x: float, y: float, x0: Vector2, x1: Vector2) -> float:
	var a := absf(x)
	var s0 := x0.x if x < 0.0 else x0.y
	var s1 := x1.x if x < 0.0 else x1.y
	var bed := floorf((y - FLOOR) / 23.0)
	var n := fposmod(sin(bed * 12.9898 + (3.0 if x < 0.0 else 7.0)) * 43758.5453, 1.0)
	return smoothstep(s0, s1, a + n * 0.25 * (s1 - s0) * (1.0 - smoothstep(s1 - 60.0, s1, a)))


## The page's cliff (face, plateau slab, scree, the slab's square ends: one bucket) let into the world's own scarp:
##   - the square ends dropped; from x0 to x1 (metres either side: x west, y east) the face goes back into the world's face and
##     its rim down to the world's rim;
##   - the plateau slab eased from z -170 into the world's ground by z -420 and dropped past it (nothing stands behind z -155);
##   - the scree follows the apron. `tint` colours the rock toward the world's own over the taper
static func fit_rock(design: Node3D, ground: Callable, x0 := Vector2(840, 840), x1 := Vector2(1095, 1095), tint := Color.WHITE, foot := WORLD_FOOT) -> Dictionary:
	var rep := {"found": false, "dropped": 0, "kept": 0}
	var mi := rock_of(design)
	if mi == null:
		return rep
	rep["found"] = true
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var U: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var V2 := PackedVector3Array()
	var N2 := PackedVector3Array()
	var U2 := PackedVector2Array()
	var C2 := PackedColorArray()
	var I2 := PackedInt32Array()
	var seen := {}
	var cols := {}
	for t in range(0, I.size(), 3):
		var a := V[I[t]]
		var b := V[I[t + 1]]
		var c := V[I[t + 2]]
		if maxf(a.x, maxf(b.x, c.x)) - minf(a.x, minf(b.x, c.x)) < 0.01 and absf(a.x) > 1099.0:
			rep["dropped"] = int(rep["dropped"]) + 1
			continue                      # the slab's square end
		var out_w := x1.x + 30.0
		var out_e := x1.y + 30.0
		if (a.x < -out_w and b.x < -out_w and c.x < -out_w) or (a.x > out_e and b.x > out_e and c.x > out_e):
			rep["dropped"] = int(rep["dropped"]) + 1
			continue
		var nn := (b - a).cross(c - a).normalized()
		var my := (a.y + b.y + c.y) / 3.0
		var kind := 0                     # the face
		if absf(nn.y) > 0.8 and my > -8.0:
			kind = 1                      # the plateau
		elif absf(nn.y) > 0.35 and my < FLOOR + 160.0:
			kind = 2                      # the scree
		if kind == 1 and maxf(a.z, maxf(b.z, c.z)) < -430.0:
			rep["dropped"] = int(rep["dropped"]) + 1
			continue
		if kind == 1 and foot.has("trim") and maxf(taper(a.x, a.y, x0, x1), maxf(taper(b.x, b.y, x0, x1), taper(c.x, c.y, x0, x1))) > 0.97:
			rep["dropped"] = int(rep["dropped"]) + 1
			continue
		rep["kept"] = int(rep["kept"]) + 1
		for k in 3:
			var i := I[t + k]
			var key := i * 4 + kind
			if not seen.has(key):
				seen[key] = V2.size()
				var v := V[i]
				var tp := 0.0
				if absf(v.x) > (x0.x if v.x < 0.0 else x0.y) * 0.6:
					tp = taper(v.x, v.y, x0, x1)
				V2.append(_fit(v, kind, tp, ground, cols, foot))
				N2.append(N[i])
				U2.append(U[i])
				if not C.is_empty():
					C2.append(C[i] * Color.WHITE.lerp(tint, tp))
			I2.append(int(seen[key]))
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = V2
	o[Mesh.ARRAY_NORMAL] = N2
	o[Mesh.ARRAY_TEX_UV] = U2
	if not C2.is_empty():
		o[Mesh.ARRAY_COLOR] = C2
	o[Mesh.ARRAY_INDEX] = I2
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	design.set_meta("sb_rock", NodePath("Buckets/" + str(mi.name)))
	mi.mesh = KratorCook.cook_mesh(m)
	return rep


static func _fit(v: Vector3, kind: int, tp: float, ground: Callable, cols: Dictionary, foot: Dictionary) -> Vector3:
	if kind == 2:
		var d := float(ground.call(v.x, v.z)) - FLOOR
		# behind the face's foot the ground is the scarp itself: the scree is not carried up it
		d = clampf(d, -60.0, 25.0) * drape_w(v.x, v.z, foot)
		return Vector3(v.x, lerpf(v.y + d, FLOOR + d - SINK, tp), v.z)
	var rim := 0.0
	var K := {}
	if tp > 0.0:
		var ck := int(roundf(v.x / 6.0))
		if not cols.has(ck):
			cols[ck] = _column(ground, float(ck) * 6.0)
		K = cols[ck]
		rim = lerpf(0.0, clampf(float(K["rim"]), -300.0, 60.0), tp)
	if kind == 0:
		var y := FLOOR + (v.y - FLOOR) * (1.0 + rim / 900.0)
		return Vector3(v.x, y, v.z if K.is_empty() else lerpf(v.z, _face_z(K, y) - float(foot["sink"]), tp))
	var z := v.z
	if not K.is_empty():
		z += (_face_z(K, rim) - SINK - 2.0) * tp * smoothstep(-260.0, -10.0, v.z)
	var y1 := lerpf(v.y, minf(v.y, -LIP_CUT), lip_w(v.x, v.z)) * (1.0 - tp) + rim - SINK * tp * 0.5
	var back := smoothstep(-170.0, -420.0, v.z)
	if back > 0.0:
		y1 = lerpf(y1, float(ground.call(v.x, z)) - SINK, back)
	if tp > 0.7 and foot.has("trim"):
		y1 = lerpf(y1, minf(y1, float(ground.call(v.x, z)) - SINK), smoothstep(0.7, 0.95, tp))
	return Vector3(v.x, y1, z)


## the rock's scree as ground: (x, z) -> the higher of `ground` and the fitted scree there (the design's frame). The page stands the
## houses nearest the cliff on its scree, up to 5.7 m over the floor: set on the ground alone they are sunk in it
const SCREE_TOP := FLOOR + 190.0      # nothing of it stands higher, the hillside's 25 m under it counted
const SCREE_CELL := 16.0
static func on_scree(design: Node3D, ground: Callable) -> Callable:
	var mi := rock_of(design)
	if mi == null:
		return ground
	var F := mi.mesh.get_faces()
	var H := {}
	for i in range(0, F.size(), 3):
		var a := F[i]
		var b := F[i + 1]
		var c := F[i + 2]
		if maxf(a.y, maxf(b.y, c.y)) > SCREE_TOP or absf((b - a).cross(c - a).normalized().y) < 0.35:
			continue
		var r := Rect2(a.x, a.z, 0.0, 0.0).expand(Vector2(b.x, b.z)).expand(Vector2(c.x, c.z))
		for u in range(int(floorf(r.position.x / SCREE_CELL)), int(floorf(r.end.x / SCREE_CELL)) + 1):
			for v in range(int(floorf(r.position.y / SCREE_CELL)), int(floorf(r.end.y / SCREE_CELL)) + 1):
				(H.get_or_add(Vector2i(u, v), []) as Array).append([a, b, c])
	return func(x: float, z: float) -> float:
		var h := float(ground.call(x, z))
		for t: Array in H.get(Vector2i(int(floorf(x / SCREE_CELL)), int(floorf(z / SCREE_CELL))), []):
			var a: Vector3 = t[0]
			var b: Vector3 = t[1]
			var c: Vector3 = t[2]
			var d := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
			if absf(d) < 0.0001:
				continue
			var u := ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / d
			var v := ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / d
			if u >= 0.0 and v >= 0.0 and u + v <= 1.0:
				h = maxf(h, a.y * u + b.y * v + c.y * (1.0 - u - v))
		return h


## the blocks fallen from the cliff: the one row of pieces lying along its whole foot and nowhere else (two rows out over the farms run as far)
static func blocks_of(design: Node3D) -> MultiMeshInstance3D:
	for mm: MultiMeshInstance3D in SbHuman.multis(design):
		var M := mm.multimesh
		var st := SbHuman.stride(M)
		var B := M.buffer
		var x := Vector2(INF, -INF)
		var low := M.instance_count > 0
		for k in M.instance_count:
			var o := SbHuman.get_xf(B, k * st).origin
			x = Vector2(minf(x.x, o.x), maxf(x.y, o.x))
			low = low and o.y < FLOOR + 400.0 and o.z > 0.0 and o.z < 170.0
		if low and x.y - x.x > 1800.0:
			return mm
	return null


## each of them on the scree or the ground there (`land`, on_scree's), as deep in it as the page lays them: moved with the ground alone
## they hung in the air where the fit takes the scree down. One that lies in a house (the page has two in one) is left out
const BLOCK_UP := 0.46                # a block's middle over what it lies on, metres of the design
static func seat_blocks(design: Node3D, land: Callable, houses: Array) -> Dictionary:
	var rep := {"seated": 0, "left_out": 0, "hung": 0}
	var mm := blocks_of(design)
	if mm == null:
		return rep
	var M := mm.multimesh
	var st := SbHuman.stride(M)
	var B := M.buffer
	var F := M.mesh.get_faces()
	var hash := SbHuman.plot_hash(houses)
	for k in M.instance_count:
		var T := SbHuman.get_xf(B, k * st)
		var h := float(land.call(T.origin.x, T.origin.z))
		var low := INF
		var wide := 0.0
		for p: Vector3 in F:
			var q := T.basis * p
			low = minf(low, q.y)
			wide = maxf(wide, Vector2(q.x, q.z).length())
		rep["hung"] = int(rep["hung"]) + (1 if T.origin.y + low > h else 0)
		if SbHuman.house_at(T.origin, houses, hash, wide * 0.7) >= 0:
			SbHuman.put_xf(B, k * st, SbHuman.hide_xf(T))
			rep["left_out"] = int(rep["left_out"]) + 1
			continue
		T.origin.y = h + BLOCK_UP
		SbHuman.put_xf(B, k * st, T)
		rep["seated"] = int(rep["seated"]) + 1
	M.buffer = B
	return rep


## the scree taken out of the houses it runs into, as their host takes its hill out of them (sb_homes.gd): `holes`, convex outlines
## (PackedVector2Array: the design's x, z). Returns the faces cut
static func cut_scree(design: Node3D, holes: Array) -> int:
	var mi := rock_of(design)
	if mi == null or holes.is_empty():
		return 0
	var E := []                           # [bounds, its sides: [outward, how far out]]
	for h: PackedVector2Array in holes:
		var r := Rect2(h[0], Vector2.ZERO)
		var mid := Vector2.ZERO
		for q: Vector2 in h:
			r = r.expand(q)
			mid += q / float(h.size())
		var sides := []
		for i in h.size():
			var d := h[(i + 1) % h.size()] - h[i]
			var o := Vector2(d.y, -d.x).normalized()
			if o.dot(mid - h[i]) > 0.0:
				o = -o
			sides.append([o, o.dot(h[i])])
		E.append([r, sides])
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I := SbHuman.index_of(arr)
	var keep := PackedInt32Array()
	var add := []                         # [i0, i1, i2, weights], as SbHuman._append takes them
	var cut := 0
	for t in range(0, I.size(), 3):
		var tri := [V[I[t]], V[I[t + 1]], V[I[t + 2]]]
		var polys := [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]]
		var hit := false
		if maxf(tri[0].y, maxf(tri[1].y, tri[2].y)) < SCREE_TOP:
			var A := Rect2(tri[0].x, tri[0].z, 0.0, 0.0).expand(Vector2(tri[1].x, tri[1].z)).expand(Vector2(tri[2].x, tri[2].z)).grow(0.001)
			for e: Array in E:
				if not A.intersects(e[0]):
					continue
				var next := []
				for p: Array in polys:
					var o := _beside(p, tri, e[1])
					hit = hit or bool(o[1])
					next.append_array(o[0] if o[1] else [p])
				polys = next
		if not hit:
			keep.append_array(I.slice(t, t + 3))
			continue
		cut += 1
		for p: Array in polys:
			for j in range(1, p.size() - 1):
				for w: Vector3 in [p[0], p[j], p[j + 1]]:
					keep.append(V.size() + add.size())
					add.append([I[t], I[t + 1], I[t + 2], w])
	if cut == 0:
		return 0
	SbHuman._append(arr, add)
	arr[Mesh.ARRAY_INDEX] = keep
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mi.mesh = KratorCook.cook_mesh(m)
	return cut


## a face's piece p (corners as weights of the face's own) less what stands within all of `sides`: [the pieces left, any taken]
static func _beside(p: Array, tri: Array, sides: Array) -> Array:
	var left := []
	var inside := p
	for s: Array in sides:
		var o: Vector2 = s[0]
		var D := PackedFloat32Array()
		for w: Vector3 in inside:
			var q: Vector3 = tri[0] * w.x + tri[1] * w.y + tri[2] * w.z
			D.append(o.x * q.x + o.y * q.z - float(s[1]))
		var out := []
		var within := []
		for i in inside.size():
			var j := (i + 1) % inside.size()
			(out if D[i] > 0.0 else within).append(inside[i])
			if (D[i] > 0.0) != (D[j] > 0.0):
				var m := (inside[i] as Vector3).lerp(inside[j], D[i] / (D[i] - D[j]))
				out.append(m)
				within.append(m)
		if out.size() >= 3:
			left.append(out)
		inside = within
		if inside.size() < 3:
			return [left, false]
	return [left, true]


## The rock as a walker meets it, its points taken by X. The design draws it from both sides and winds its plateau face down: solid
## from below only, that is a ceiling where it comes up out of the ground, and a walker stops at it. Its floors are turned up here
## (not in the drawn mesh: that would change its light) and its faces solid from both sides
static func rock_shape(mi: MeshInstance3D, X := Transform3D.IDENTITY) -> ConcavePolygonShape3D:
	var F := mi.mesh.get_faces()
	for i in F.size():
		F[i] = X * F[i]
	for i in range(0, F.size(), 3):
		if floor_down(F, i):
			var q := F[i + 1]
			F[i + 1] = F[i + 2]
			F[i + 2] = q
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(F)
	return sh


## the triangle at i is a floor (under 70 degrees) the physics engine takes to face down
static func floor_down(F: PackedVector3Array, i: int) -> bool:
	return (F[i] - F[i + 2]).cross(F[i] - F[i + 1]).normalized().y < -0.35


## how far the plateau is cut to the lip's floor at a point: 1 under everything built there, 0 from LIP_EASE out
static func lip_w(x: float, z: float) -> float:
	var dx := maxf(maxf(LIP_BOX.position.x - x, x - LIP_BOX.end.x), 0.0)
	var dz := maxf(maxf(LIP_BOX.position.y - z, z - LIP_BOX.end.y), 0.0)
	return 1.0 - smoothstep(0.0, LIP_EASE, sqrt(dx * dx + dz * dz))


# ---------------------------------------------------------------- the bay

## a world's ground mesh opened where the design's bay is quarried: its triangles standing in the bay over the floor dropped
## (the design's own walls and paving stand there). `to_design` takes the mesh's points into the design's frame
static func notch(mi: MeshInstance3D, to_design: Transform3D) -> int:
	if mi == null or mi.mesh == null:
		return 0
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var hit := PackedByteArray()
	hit.resize(V.size())
	for i in V.size():
		if in_bay(to_design * V[i]):
			hit[i] = 1
	var keep := PackedInt32Array()
	for t in range(0, I.size(), 3):
		if hit[I[t]] == 1 or hit[I[t + 1]] == 1 or hit[I[t + 2]] == 1:
			continue
		keep.append(I[t])
		keep.append(I[t + 1])
		keep.append(I[t + 2])
	var dropped := (I.size() - keep.size()) / 3
	if dropped > 0:
		arr[Mesh.ARRAY_INDEX] = keep
		arr[Mesh.ARRAY_TANGENT] = null
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mi.mesh.surface_get_material(0))
		mi.mesh = m
	return dropped


## a world's ground brought up under the foot's level boxes and out over their ease, to FILL_UNDER below what stands there: the
## apron lay up to 3 m under the design's floor there, and the houses and streets round the plaza hung over it. Its height grid
## (KData.height_at's) and its mesh `mi` alike. Returns the grid's points raised
const FILL_UNDER := 0.15
static func fill(g: Node3D, mi: MeshInstance3D, grid_to_design: Transform3D, mesh_to_design: Transform3D, foot := WORLD_FOOT) -> int:
	if g == null or mi == null or mi.mesh == null or not g.has_meta("grid") or g.has_meta("field"):
		return 0
	var up := func(p: Vector3) -> float:      # how far a point of the ground goes up
		return maxf(lerpf(FLOOR - FILL_UNDER, p.y, drape_w(p.x, p.z, foot)) - p.y, 0.0) if p.y < FLOOR and p.y > FLOOR - 12.0 else 0.0
	var grid: Dictionary = (g.get_meta("grid") as Dictionary).duplicate()
	var h: PackedFloat32Array = grid["h"]
	var nx := int(grid["nx"])
	var n := 0
	for i in h.size():
		var d: float = up.call(grid_to_design * Vector3(float(grid["x0"]) + float(i % nx) * float(grid["step"]), h[i], float(grid["z0"]) + float(i / nx) * float(grid["step"])))
		if d > 0.0:
			h[i] += d
			n += 1
	if n == 0:
		return 0
	grid["h"] = h
	g.set_meta("grid", grid)
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in V.size():
		V[i].y += float(up.call(mesh_to_design * V[i]))
	arr[Mesh.ARRAY_VERTEX] = V
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mi.mesh.surface_get_material(0))
	mi.mesh = m
	return n


## a point of the design's frame standing in the open bay, over its floor
static func in_bay(p: Vector3) -> bool:
	return absf(p.x) < BAY_HW and p.z > BAY_BACK and p.z < 10.0 and p.y > FLOOR + 3.0
