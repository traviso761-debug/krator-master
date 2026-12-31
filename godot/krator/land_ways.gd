extends RefCounted
## THE LAND'S WAYS: the trails between the towns as the ground has them, trodden bare between low banks, instead of a plain brown strip laid
## over the land (openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md, T6). One line for all that must know where a trail runs:
##
##   the land's shape   (krator/land_shape.gd) lets its low humps begin beside it and raises its shoulders: it lies in a wide, shallow trough,
##                      which the collision, the plants and the stones have too, for it is the land's height
##   the chunks         (krator/eh_region_ground.gd) carry in UV2.y the metres to its middle, + on the one hand and - on the other (mark());
##                      the ground's shader lays the biome's trodden soil by them, out to the 16 m ring's end (lib/biome_soils bs_trod)
##   the near ground    (krator/near_ground.gd) is given the pieces round the walker and draws the tread, its banks and its stones (near_lie)
##   what is strewn     keeps off it by near(): the rocks and the crags (krator/rocks)
##
## The lines are the drawn index's `trails` (points 5 m apart) with their corners rounded, and straying a little, as feet do; not where they
## cross a river, for a bridge is straight. The decks (xanadu_open.gd _build_trails) lie on the tread (on()), and what is under one is not trodden
## (bridge()). Abora's trail is added when it has been routed, and so is what a town adds to an end (add_late): the land's shape does not
## know those. Read by the chunks' workers: nothing is changed once the first chunk is asked for. With the biomes' soils; --old-trails: the
## strips, as they were. tests/xanadu_ways_test.gd

const BiomeSoils := preload("res://krator/biome_soils.gd")
const ZERO := 1000.0                # what UV2.y says on the middle itself; 0: no way comes near this chunk
const LV_MAX := 2                   # the rings that carry it: 4, 8 and 16 m from vertex to vertex
const FAR_CELLS := 3.0              # and as far as the metres count, in cells: past a cell's own diagonal, wherever the line runs through it
const BIN := 64.0
const WANDER := Vector3(3.0, 0.85, 0.26)     # metres a way strays from its line: in long bends, over some 34 m and over 12. (The bends since 2026-12-26:
# half of all stretches of 60 m left the straight by less than 0.7 m, and past the first steps the path was a ruled strip)
const BENDS := 74.0
const BENCH := Vector3(7.0, 0.12, 0.30)      # no bends but on a bench wide enough: the ground so many metres to either hand, how much it may rise or fall
                                    # to there (metres a metre), and where they end. (On a hairpin of a steep face the tread hung on the slope beside it)
const CROSS := 16.0                 # metres from a river's own line: there the trail crosses it. (A trail beside one winds like any other: it was
# held straight wherever a river ran within 44 m, and that made ruled strips of a quarter of the way to Qiblai, 2026-12-26)
const BRIDGE := Vector2(44.0, 80.0) # nothing of WANDER so near a crossing, along the trail; all of it so far off. (A deck may begin 40 m from the river)
const FINE := 0.12                  # metres a point may lie off the line without being kept
const SHAPED := 1                   # a piece the land's shape knows
const TROD := 2                     # and one that is trodden: no deck carries the trail over it
const DECK := 2.6                   # metres either side of a deck's middle that lie under it

var stats := {"ways": 0, "pieces": 0, "metres": 0.0, "under_decks": 0.0}
var lines: Array[PackedVector2Array] = []      # in the scene's frame
var _s := PackedFloat32Array()      # a piece: ax az bx bz
var _f := PackedByteArray()         # what it is for
var _bins := {}                     # Vector2i -> PackedInt32Array of pieces
var _stray := FastNoiseLite.new()
var _had := {}                      # a trail's id -> how many of its points were there at the start


static func wanted() -> bool:
	return BiomeSoils.wanted() and not OS.get_cmdline_user_args().has("--old-trails")


## the ways of a ground (krator/xa_region_ground.gd) that has read its data, off its index; null where it has none
static func make(gr: RefCounted) -> RefCounted:
	var idx: Dictionary = gr.get("idx")
	var o: RefCounted = (load("res://krator/land_ways.gd") as GDScript).new()
	for t: Dictionary in idx.get("trails", []):
		o.call("add", _of(gr, t["pts"], 0), gr.get("region_streams"), 1.0, SHAPED | TROD, gr)
		(o.get("_had") as Dictionary)[str(t.get("id", ""))] = (t["pts"] as Array).size()
	return o if not (o.get("lines") as Array).is_empty() else null


## a copy that no later trail and no deck changes (the land's shape is asked by workers from the first height on)
func frozen() -> RefCounted:
	var o: RefCounted = (load("res://krator/land_ways.gd") as GDScript).new()
	o.set("_s", _s.duplicate())
	o.set("_f", _f.duplicate())
	o.set("_bins", _bins.duplicate(true))
	return o


static func _of(gr: RefCounted, pts: Array, from: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(from, pts.size()):
		p.append(gr.call("sphere_to_scene", float(pts[i][0]), float(pts[i][1])))
	return p


## what has come to the trails since: a new one, or new points at an old one's end. Before the first chunk
func add_late(gr: RefCounted) -> void:
	for t: Dictionary in (gr.get("idx") as Dictionary).get("trails", []):
		var id := str(t.get("id", ""))
		var n: int = _had.get(id, 0)
		if (t["pts"] as Array).size() > n + 1:
			add(_of(gr, t["pts"], maxi(n - 1, 0)), gr.get("region_streams"), 0.4, TROD)
			_had[id] = (t["pts"] as Array).size()


## one more way, its points in the scene's frame. Before the first chunk. rivers: [{pts: [[x, z, ..], ..]}, ..], for the ways that cross them on
## decks; stray: how much of WANDER it has; gr: the ground whose heights say where there is room for its bends
func add(raw: PackedVector2Array, rivers: Array = [], stray := 1.0, use := SHAPED | TROD, gr: RefCounted = null) -> void:
	var p := PackedVector2Array()
	for q in raw:
		if p.is_empty() or p[-1].distance_to(q) > 0.6:
			p.append(q)
	if p.size() < 2:
		return
	for _again in 2:
		p = _round_off(p)
	if stray > 0.0:
		p = _wander(p, rivers, stray, _room(p, gr) if gr != null and stray > 0.5 else PackedFloat32Array())
	p = _thin(p, FINE)
	lines.append(p)
	for i in p.size() - 1:
		_piece(p[i], p[i + 1], use)
		stats["metres"] = float(stats["metres"]) + p[i].distance_to(p[i + 1])
	stats["ways"] = lines.size()


func _piece(a: Vector2, b: Vector2, use: int) -> void:
	var k := _f.size()
	_s.append_array([a.x, a.y, b.x, b.y])
	_f.append(use)
	for bj in range(floori(minf(a.y, b.y) / BIN), floori(maxf(a.y, b.y) / BIN) + 1):
		for bi in range(floori(minf(a.x, b.x) / BIN), floori(maxf(a.x, b.x) / BIN) + 1):
			var L: PackedInt32Array = _bins.get(Vector2i(bi, bj), PackedInt32Array())
			L.append(k)
			_bins[Vector2i(bi, bj)] = L
	stats["pieces"] = k + 1


## a deck carries the trail from a to b: what lies under it is not trodden. The pieces it covers in part are cut
func bridge(a: Vector2, b: Vector2) -> void:
	var e := b - a
	var ee := maxf(e.length_squared(), 1.0e-6)
	for k in within(Rect2(a, Vector2.ZERO).expand(b).grow(DECK), TROD):
		var p := Vector2(_s[k * 4], _s[k * 4 + 1])
		var q := Vector2(_s[k * 4 + 2], _s[k * 4 + 3])
		var n := maxi(ceili(p.distance_to(q) / 0.5), 1)
		var from := -1      # the first of the steps in a stretch that is not covered
		var bare: Array[Vector2i] = []
		for i in n + 1:
			var c := p.lerp(q, float(i) / n) - a
			var t := c.dot(e) / ee
			var under := t >= 0.0 and t <= 1.0 and (c - e * t).length_squared() < DECK * DECK
			if not under and from < 0:
				from = i
			if from >= 0 and (under or i == n):
				bare.append(Vector2i(from, i))
				from = -1
		if bare.size() == 1 and bare[0] == Vector2i(0, n):
			continue
		_f[k] = _f[k] & ~TROD
		var left := 0.0
		for r in bare:
			if r.y > r.x:
				_piece(p.lerp(q, float(r.x) / n), p.lerp(q, float(r.y) / n), TROD)
				left += p.distance_to(q) * (r.y - r.x) / n
		stats["under_decks"] = float(stats["under_decks"]) + p.distance_to(q) - left


# a line's corners cut (Chaikin): each piece gives its quarter points, the ends stay
static func _round_off(p: PackedVector2Array) -> PackedVector2Array:
	var o := PackedVector2Array([p[0]])
	for i in p.size() - 1:
		if i > 0:
			o.append(p[i].lerp(p[i + 1], 0.25))
		if i < p.size() - 2:
			o.append(p[i].lerp(p[i + 1], 0.75))
	o.append(p[-1])
	return o


# where there is room for a bend: 1 on a wide bench, 0 on a narrow one, for every ROOM-th of the line's points, some 20 m from one to the next
const ROOM := 16

func _room(p: PackedVector2Array, gr: RefCounted) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for i in range(0, p.size() + ROOM - 1, ROOM):
		var q := p[mini(i, p.size() - 1)]
		var n := (p[mini(i + 4, p.size() - 1)] - p[clampi(i - 4, 0, p.size() - 2)]).normalized().orthogonal() * BENCH.x
		var y: float = gr.call("height_at", q.x, q.y)
		var by := maxf(absf(float(gr.call("height_at", q.x + n.x, q.y + n.y)) - y), absf(float(gr.call("height_at", q.x - n.x, q.y - n.y)) - y)) / BENCH.x
		o.append(smoothstep(BENCH.z, BENCH.y, by))
	var r := o.duplicate()
	for i in o.size():
		r[i] = minf(o[i], minf(o[maxi(i - 1, 0)], o[mini(i + 1, o.size() - 1)]))
	return r


func _wander(p: PackedVector2Array, rivers: Array, k: float, room := PackedFloat32Array()) -> PackedVector2Array:
	_stray.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_stray.fractal_type = FastNoiseLite.FRACTAL_NONE
	_stray.frequency = 1.0
	_stray.seed = 5099
	# the rivers near the line, each piece in the bins it runs through
	var wet := {}
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p:
		r = r.expand(q)
	r = r.grow(BIN)
	for s: Dictionary in rivers:
		var was := Vector2.INF
		for q: Variant in s.get("pts", []):
			var at := Vector2(float((q as Array)[0]), float((q as Array)[1])) if q is Array else (Vector2(q.x, q.z) if q is Vector3 else q as Vector2)
			if was.is_finite() and r.intersects(Rect2(was, Vector2.ZERO).expand(at)):
				var n := ceili(was.distance_to(at) / 8.0)
				for j in n + 1:
					var c := was.lerp(at, float(j) / maxi(n, 1))
					var b := Vector2i(floori(c.x / BIN), floori(c.y / BIN))
					var L: PackedVector2Array = wet.get(b, PackedVector2Array())
					L.append(c)
					wet[b] = L
			was = at
	# the metres along the trail at which it crosses one
	var over := PackedFloat32Array()
	var gone := 0.0
	for i in p.size():
		gone += p[i].distance_to(p[i - 1]) if i > 0 else 0.0
		var c := Vector2i(floori(p[i].x / BIN), floori(p[i].y / BIN))
		var by := false
		for dj in range(-1, 2):
			for di in range(-1, 2):
				for q: Vector2 in wet.get(c + Vector2i(di, dj), PackedVector2Array()):
					by = by or q.distance_squared_to(p[i]) < CROSS * CROSS
		if by:
			over.append(gone)
	var o := PackedVector2Array()
	var m := 0.0
	var all := 0.0
	var salt := 11.0 * lines.size()
	for i in p.size() - 1:
		all += p[i].distance_to(p[i + 1])
	for i in p.size():
		if i > 0:
			m += p[i].distance_to(p[i - 1])
		var d := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var to := INF
		if not over.is_empty():
			var at := over.bsearch(m)
			to = minf(absf(over[mini(at, over.size() - 1)] - m), absf(over[maxi(at - 1, 0)] - m))
		var free := k * smoothstep(0.0, 30.0, minf(m, all - m)) * (smoothstep(BRIDGE.x, BRIDGE.y, to) if to < INF else 1.0)
		# (a trail on a narrow bench, k under a half, has none of the bends: Abora's)
		var bend := smoothstep(0.5, 1.0, k) * (1.0 if room.is_empty() else lerpf(room[i / ROOM], room[mini(i / ROOM + 1, room.size() - 1)], (i % ROOM) / float(ROOM)))
		o.append(p[i] + Vector2(-d.y, d.x) * free * 1.6 * (bend * WANDER.x * _stray.get_noise_2d(m / BENDS, 800.0 + salt)
			+ (WANDER.y if k > 0.5 else 0.6) * _stray.get_noise_2d(m / 34.0, salt) + WANDER.z * _stray.get_noise_2d(m / 12.0, 400.0 + salt)))
	return o


# the points without which the line would lie further than `off` from where it runs (Douglas and Peucker), and none more than 24 m from the next
static func _thin(p: PackedVector2Array, off: float) -> PackedVector2Array:
	var keep := PackedByteArray()
	keep.resize(p.size())
	keep[0] = 1
	keep[-1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, p.size() - 1)]
	while not stack.is_empty():
		var s: Vector2i = stack.pop_back()
		if s.y - s.x < 2:
			continue
		var a := p[s.x]
		var e := p[s.y] - a
		var ee := maxf(e.length_squared(), 1.0e-9)
		var worst := -1.0
		var at := -1
		for i in range(s.x + 1, s.y):
			var v := p[i] - a
			var d := (v - e * clampf(v.dot(e) / ee, 0.0, 1.0)).length_squared()
			if d > worst:
				worst = d
				at = i
		if worst > off * off or ee > 24.0 * 24.0:
			if worst <= off * off:
				at = (s.x + s.y) / 2
			keep[at] = 1
			stack.append(Vector2i(s.x, at))
			stack.append(Vector2i(at, s.y))
	var o := PackedVector2Array()
	for i in p.size():
		if keep[i] == 1:
			o.append(p[i])
	return o


## the pieces that come within a box of the scene and are for `use`, by number (0: every piece, under a deck too)
func within(r: Rect2, use := SHAPED | TROD) -> PackedInt32Array:
	var out := PackedInt32Array()
	if _bins.is_empty():
		return out
	var had := {}
	for bj in range(floori(r.position.y / BIN), floori(r.end.y / BIN) + 1):
		for bi in range(floori(r.position.x / BIN), floori(r.end.x / BIN) + 1):
			var L: Variant = _bins.get(Vector2i(bi, bj))
			if L == null:
				continue
			for k in L as PackedInt32Array:
				if had.has(k) or (use != 0 and _f[k] & use == 0):
					continue
				had[k] = true
				var o := k * 4
				if maxf(_s[o], _s[o + 2]) >= r.position.x and minf(_s[o], _s[o + 2]) <= r.end.x and maxf(_s[o + 1], _s[o + 3]) >= r.position.y and minf(_s[o + 1], _s[o + 3]) <= r.end.y:
					out.append(k)
	return out


## the trodden pieces within a box, both ends of each in metres from o, for a shader: the nearest to its middle where there are more than `most`
func pieces(r: Rect2, o: Vector2, most: int) -> PackedVector4Array:
	var ks := within(r, TROD)
	if ks.size() > most:
		var c := r.get_center()
		var by := []
		for k in ks:
			by.append([_off(k, c.x, c.y).x, k])
		by.sort()
		ks.clear()
		for i in most:
			ks.append(by[i][1])
	var out := PackedVector4Array()
	for k in ks:
		out.append(Vector4(_s[k * 4] - o.x, _s[k * 4 + 1] - o.y, _s[k * 4 + 2] - o.x, _s[k * 4 + 3] - o.y))
	return out


## the metres from a place to the middle of the nearest way, no further than `far`: + on the one hand of it, - on the other (`far` where there is
## none). (lib/near_ground ng_way_at is the same)
func near(x: float, z: float, far := 16.0, use := SHAPED | TROD) -> float:
	var best := far * far
	var side := 0.0
	for bj in range(floori((z - far) / BIN), floori((z + far) / BIN) + 1):
		for bi in range(floori((x - far) / BIN), floori((x + far) / BIN) + 1):
			var L: Variant = _bins.get(Vector2i(bi, bj))
			if L == null:
				continue
			for k in L as PackedInt32Array:
				if _f[k] & use == 0:
					continue
				var v := _off(k, x, z)
				if v.x < best - 1.0e-5 or (v.x < best + 1.0e-5 and absf(v.y) > absf(side)):
					best = minf(v.x, best)
					side = v.y
	return sqrt(best) * (-1.0 if side < 0.0 else 1.0)


## the place on the middle of the nearest way, no further than `far`; the place itself where there is none. (A deck's points: the bake's line, brought
## onto the tread)
func on(x: float, z: float, far := 8.0) -> Vector2:
	var best := far * far
	var at := Vector2(x, z)
	for k in within(Rect2(x - far, z - far, 2.0 * far, 2.0 * far), 0):
		var a := Vector2(_s[k * 4], _s[k * 4 + 1])
		var e := Vector2(_s[k * 4 + 2], _s[k * 4 + 3]) - a
		var q := a + e * clampf((Vector2(x, z) - a).dot(e) / maxf(e.length_squared(), 1.0e-6), 0.0, 1.0)
		var d := q.distance_squared_to(Vector2(x, z))
		if d < best:
			best = d
			at = q
	return at


# from a place to piece k: x the metres squared, y how far it lies to the piece's one side (of the two pieces that meet at a corner the one it
# lies further to the side of says which side that is)
func _off(k: int, x: float, z: float) -> Vector2:
	var o := k * 4
	var ex := _s[o + 2] - _s[o]
	var ez := _s[o + 3] - _s[o + 1]
	var vx := x - _s[o]
	var vz := z - _s[o + 1]
	var ee := maxf(ex * ex + ez * ez, 1.0e-6)
	var t := clampf((vx * ex + vz * ez) / ee, 0.0, 1.0)
	var side := (vx * ez - vz * ex) / sqrt(ee)
	vx -= ex * t
	vz -= ez * t
	return Vector2(vx * vx + vz * vz, side)


## the same for n x n places `cell` metres apart, the first at x0, z0; empty where no way comes so near any of them
func grid(n: int, cell: float, x0: float, z0: float, far: float, use := SHAPED | TROD) -> PackedFloat32Array:
	var D := PackedFloat32Array()
	var ks := within(Rect2(x0 - far, z0 - far, (n - 1) * cell + 2.0 * far, (n - 1) * cell + 2.0 * far), use)
	if ks.is_empty():
		return D
	D.resize(n * n)
	D.fill(far * far)
	var S := PackedFloat32Array()
	S.resize(n * n)
	for k in ks:
		var o := k * 4
		var ax := _s[o]
		var az := _s[o + 1]
		var ex := _s[o + 2] - ax
		var ez := _s[o + 3] - az
		var ee := maxf(ex * ex + ez * ez, 1.0e-6)
		var len := sqrt(ee)
		for j in range(maxi(ceili((minf(az, az + ez) - far - z0) / cell), 0), mini(floori((maxf(az, az + ez) + far - z0) / cell), n - 1) + 1):
			var pz := z0 + j * cell - az
			for i in range(maxi(ceili((minf(ax, ax + ex) - far - x0) / cell), 0), mini(floori((maxf(ax, ax + ex) + far - x0) / cell), n - 1) + 1):
				var px := x0 + i * cell - ax
				var t := clampf((px * ex + pz * ez) / ee, 0.0, 1.0)
				var qx := px - ex * t
				var qz := pz - ez * t
				var d := qx * qx + qz * qz
				var a := j * n + i
				if d < D[a] + 1.0e-5:
					var side := (px * ez - pz * ex) / len
					if d < D[a] - 1.0e-5 or absf(side) > absf(S[a]):
						D[a] = minf(d, D[a])
						S[a] = side
	for a in n * n:
		D[a] = sqrt(D[a]) * (-1.0 if S[a] < 0.0 else 1.0)
	return D


## a chunk's second texture coordinates with the metres to the middle of a way in y, about ZERO; untouched where none comes near the chunk
func mark(UV2: PackedVector2Array, n: int, cell: float, x0: float, z0: float) -> PackedVector2Array:
	var D := grid(n, cell, x0, z0, FAR_CELLS * cell, TROD)
	for a in D.size():
		UV2[a].y = ZERO + D[a]
	return UV2


## what of it counts for a cached chunk (krator/kbuild_cache.gd)
func cache_state() -> Variant:
	return [_s, _f, ZERO, LV_MAX, FAR_CELLS]
