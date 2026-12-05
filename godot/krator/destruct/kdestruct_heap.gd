class_name KDestructHeap
extends RefCounted
## The rubble mound a building's fallen masonry makes (krator/destruct/PLAN.md, "The heap"). A wall that comes down is not
## a stack of whole slabs: most of it breaks up on landing into a heap of loose rubble at its angle of repose, the larger
## pieces lying in it. So each fallen chunk of a mineral class (stone, brick, earth, a render's backing, tiles) puts its
## loose volume into a heightfield over the building's ground where it landed (a smooth mound, radius by its size), and the
## heap slumps to the angle of repose. Pieces that land later lie on the heap (KDestructible.support_at adds it), and the
## heap that grows after them buries their feet. Plain data (the heightfield and its arithmetic); the mesh is built on
## demand by the host.
##
##   var h := KDestructHeap.new(AABB_of_the_building_local)
##   h.deposit(Vector2(x, z), volume_m3, radius_m)      a landed piece's loose volume
##   h.at(x, z)                                         the heap's height over the ground there (m)
##   h.volume()                                         what it holds (m3): what was put in, none lost to the slump
##   h.mesh(base_fn)                                    an ArrayMesh of its top (base_fn(x, z) -> the ground under it)

const CELL := 0.25              # the heightfield's spacing (m)
const REPOSE := 0.70            # tan of the angle of repose of loose masonry rubble (35 degrees)
const MARGIN := 4.0             # the field reaches this far past the building's plan (m)
const SLUMP_PASSES := 120       # passes of the slump round each deposit at most (it stops when nothing moves)
## the loose volume a fallen chunk adds, per m3 of its solid volume: rubble bulks about 1.5 times, and about a third of
## it stays in the pieces still drawn whole (their own volume is not in the heap)
const BULK := 1.0
## classes whose fall makes rubble (a render's chunk is its backing's class by then: KDestructCut._backing)
const MINERAL := ["stone", "brick", "earth", "paving", "plaster", "painted", "roof", "plain"]

var o := Vector2.ZERO           # the corner node's place (local x z)
var nx := 0                     # nodes along x
var nz := 0
var h := PackedFloat32Array()   # height over the ground at each node
var by_cls := {}                # class -> m3 put in (the look follows the most)
var rev := 0                    # one more at each deposit (a host rebuilds its mesh on a change)
var slump_on := true            # off: the mound lies as put down (the test's negative)


func _init(plan: AABB = AABB()) -> void:
	o = Vector2(plan.position.x - MARGIN, plan.position.z - MARGIN)
	nx = int(ceil((plan.size.x + 2.0 * MARGIN) / CELL)) + 1
	nz = int(ceil((plan.size.z + 2.0 * MARGIN) / CELL)) + 1
	h.resize(nx * nz)
	h.fill(0.0)


## the loose volume a fallen chunk of class `cls` and mass `mass` adds (0 for a class that does not make rubble)
static func volume_of(cls: String, mass: float) -> float:
	if not cls in MINERAL:
		return 0.0
	var dens := float(KDestructParams.mat(cls)["density"])
	return mass / maxf(dens, 1.0) * BULK


## the heap's height over the ground at local (x, z): bilinear between nodes; 0 off the field
func at(x: float, z: float) -> float:
	var fx := (x - o.x) / CELL
	var fz := (z - o.y) / CELL
	if fx < 0.0 or fz < 0.0 or fx > nx - 1 or fz > nz - 1:
		return 0.0
	var i0 := mini(int(fx), nx - 2)
	var j0 := mini(int(fz), nz - 2)
	var tx := fx - i0
	var tz := fz - j0
	var a := h[j0 * nx + i0]
	var b := h[j0 * nx + i0 + 1]
	var c := h[(j0 + 1) * nx + i0]
	var d := h[(j0 + 1) * nx + i0 + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


func volume() -> float:
	var s := 0.0
	for v in h:
		s += v
	return s * CELL * CELL


func peak() -> float:
	var m := 0.0
	for v in h:
		m = maxf(m, v)
	return m


## put `vol` m3 of loose rubble down as a mound round `c` (local x z) of radius `r`, then let it slump to the angle of
## repose round there. The volume is kept: what falls past the field's edge is put back on the node it would leave
func deposit(c: Vector2, vol: float, r: float, cls: String = "stone") -> void:
	if vol <= 0.0 or nx < 2 or nz < 2:
		return
	r = maxf(r, CELL * 2.0)
	var i_lo := maxi(0, int(floor((c.x - r - o.x) / CELL)))
	var i_hi := mini(nx - 1, int(ceil((c.x + r - o.x) / CELL)))
	var j_lo := maxi(0, int(floor((c.y - r - o.y) / CELL)))
	var j_hi := mini(nz - 1, int(ceil((c.y + r - o.y) / CELL)))
	# the mound's shape (1 - (d/r)^2)^2, scaled so its nodes hold vol exactly
	var wsum := 0.0
	var W := {}
	for j in range(j_lo, j_hi + 1):
		for i in range(i_lo, i_hi + 1):
			var p := Vector2(o.x + i * CELL, o.y + j * CELL)
			var u := p.distance_to(c) / r
			if u >= 1.0:
				continue
			var wv := (1.0 - u * u) * (1.0 - u * u)
			W[j * nx + i] = wv
			wsum += wv
	if wsum <= 0.0:
		# (a mound smaller than a node: all of it on the nearest)
		var ic := clampi(roundi((c.x - o.x) / CELL), 0, nx - 1)
		var jc := clampi(roundi((c.y - o.y) / CELL), 0, nz - 1)
		W[jc * nx + ic] = 1.0
		wsum = 1.0
	var per := vol / (CELL * CELL) / wsum
	for k: int in W:
		h[k] += float(W[k]) * per
	by_cls[cls] = float(by_cls.get(cls, 0.0)) + vol
	if slump_on:
		_slump(i_lo - 4, i_hi + 4, j_lo - 4, j_hi + 4)
	rev += 1


## loose rubble steeper than its angle of repose runs down: each node over a neighbour by more than REPOSE x CELL gives
## it half the excess (shared among the neighbours it is over), a few passes over the window round a deposit; the window
## grows a node a pass so a slide runs out past it
func _slump(i_lo: int, i_hi: int, j_lo: int, j_hi: int) -> void:
	var maxd := REPOSE * CELL
	var nb := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for _p in SLUMP_PASSES:
		i_lo = maxi(0, i_lo - 1)
		j_lo = maxi(0, j_lo - 1)
		i_hi = mini(nx - 1, i_hi + 1)
		j_hi = mini(nz - 1, j_hi + 1)
		var moved := false
		for j in range(j_lo, j_hi + 1):
			for i in range(i_lo, i_hi + 1):
				var k := j * nx + i
				var hk := h[k]
				if hk <= 0.0:
					continue
				var ex := 0.0
				var tot := 0.0
				var outs: Array = []
				for dv: Vector2i in nb:
					var i2 := i + dv.x
					var j2 := j + dv.y
					if i2 < 0 or j2 < 0 or i2 >= nx or j2 >= nz:
						continue
					var dd := hk - h[j2 * nx + i2] - maxd
					if dd > 1e-4:
						outs.append([j2 * nx + i2, dd])
						tot += dd
						ex = maxf(ex, dd)
				if outs.is_empty():
					continue
				# half the largest excess leaves, no more than the node holds, shared by excess
				var give := minf(ex * 0.5, hk)
				for ov: Array in outs:
					h[int(ov[0])] += give * float(ov[1]) / tot
				h[k] = hk - give
				moved = true
		if not moved:
			break


## the class the heap looks most of
func main_cls() -> String:
	var best := ""
	var bv := -1.0
	for c: String in by_cls:
		if float(by_cls[c]) > bv:
			bv = float(by_cls[c])
			best = c
	return best


## the heap as a save holds it (plain JSON: numbers and arrays): its field's corner and size, the nodes that hold rubble
## and their heights to the millimetre, and what it holds by class (its look)
func to_record() -> Dictionary:
	var ks: Array = []
	var mm: Array = []
	for k in h.size():
		if h[k] > 0.0005:
			ks.append(k)
			mm.append(roundi(h[k] * 1000.0))
	var bc := {}
	for c: String in by_cls:
		bc[c] = snappedf(float(by_cls[c]), 0.001)
	return {"o": [snappedf(o.x, 0.0001), snappedf(o.y, 0.0001)], "nx": nx, "nz": nz, "k": ks, "mm": mm, "cls": bc}


## put the heap back as a record left it (to_record's); a record for another field (another size) is refused (false)
func load_record(rec: Dictionary) -> bool:
	if int(rec.get("nx", -1)) != nx or int(rec.get("nz", -1)) != nz:
		return false
	var oa: Array = rec.get("o", [o.x, o.y])
	o = Vector2(float(oa[0]), float(oa[1]))
	h.fill(0.0)
	var ks: Array = rec.get("k", [])
	var mm: Array = rec.get("mm", [])
	for q in mini(ks.size(), mm.size()):
		var k := int(ks[q])
		if k >= 0 and k < h.size():
			h[k] = float(mm[q]) / 1000.0
	by_cls = {}
	for c: String in (rec.get("cls", {}) as Dictionary):
		by_cls[c] = float(rec["cls"][c])
	rev += 1
	return true


## where the heap is (nodes over 2 cm): [lo, hi] corners (local x z), or [] when there is none
func extent() -> Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for j in nz:
		for i in nx:
			if h[j * nx + i] > 0.02:
				lo = Vector2(minf(lo.x, o.x + i * CELL), minf(lo.y, o.y + j * CELL))
				hi = Vector2(maxf(hi.x, o.x + i * CELL), maxf(hi.y, o.y + j * CELL))
	return [] if lo.x == INF else [lo, hi]


## a small fixed lump for a node: loose rubble is not a smooth hill
static func _lump(i: int, j: int) -> float:
	var hs := hash(Vector2i(i * 7919, j * 104729))
	return float(absi(hs) % 1009) / 1008.0 - 0.5


## its top as a mesh (local), over base_fn(x, z) (the ground and footing under it): a quad per cell with any of its four
## nodes in the heap; a node out of it sits 3 cm under the base, so the heap's edge meets the ground without a seam.
## Lumped by up to 7 cm where it is deep (none at its edge). null when there is no heap
func mesh(base_fn: Callable) -> ArrayMesh:
	var on := PackedByteArray()
	on.resize(nx * nz)
	var any := false
	for k in h.size():
		on[k] = 1 if h[k] > 0.01 else 0
		any = any or on[k] == 1
	if not any:
		return null
	var Y := PackedFloat32Array()
	Y.resize(nx * nz)
	var used := PackedByteArray()
	used.resize(nx * nz)
	for j in nz - 1:
		for i in nx - 1:
			if on[j * nx + i] + on[j * nx + i + 1] + on[(j + 1) * nx + i] + on[(j + 1) * nx + i + 1] > 0:
				for k2: int in [j * nx + i, j * nx + i + 1, (j + 1) * nx + i, (j + 1) * nx + i + 1]:
					used[k2] = 1
	var V := PackedVector3Array()
	var idx := PackedInt32Array()
	var vid := PackedInt32Array()
	vid.resize(nx * nz)
	vid.fill(-1)
	for j in nz:
		for i in nx:
			var k := j * nx + i
			if used[k] == 0:
				continue
			var x := o.x + i * CELL
			var z := o.y + j * CELL
			var base := float(base_fn.call(x, z))
			var hk := h[k]
			var y := base - 0.03 if hk <= 0.01 else base + hk + _lump(i, j) * 0.14 * minf(1.0, hk / 0.5)
			vid[k] = V.size()
			V.append(Vector3(x, y, z))
	for j in nz - 1:
		for i in nx - 1:
			var a := vid[j * nx + i]
			var b := vid[j * nx + i + 1]
			var c := vid[(j + 1) * nx + i]
			var d := vid[(j + 1) * nx + i + 1]
			if a < 0 or b < 0 or c < 0 or d < 0:
				continue
			if on[j * nx + i] + on[j * nx + i + 1] + on[(j + 1) * nx + i] + on[(j + 1) * nx + i + 1] == 0:
				continue
			# (fronts clockwise seen from above: up-facing)
			idx.append_array([a, b, d, a, d, c])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k3 in idx:
		st.add_vertex(V[k3])
	st.index()
	st.generate_normals()
	return st.commit()
