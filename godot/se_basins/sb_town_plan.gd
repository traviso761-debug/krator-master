extends RefCounted
## A SETTLEMENT OF THE SE BASINS LAID OUT ON THE DRAWN GROUND (openworld/se-basins/PLAN.md step 2; the owner, 2026-12-23: full town builds).
## Godot-native (the HTML is retired): a spec (se_basins/sb_town_specs.gd) and the ground in the town's own frame in, the town as records
## out, drawn by sb_towns.gd through the kit packs (krator/multikit_city.gd). Everything follows from the town's id and its ground, so it is
## the same on every run. Metres; +x east, +z south; the origin is the town's seat.
##
## How a town is laid out:
##   1. the main street runs along the ground's contour (of twelve ways through the seat, the one whose ground varies least), its length
##      from the households; a square at its middle; lanes cross it every LANE_EVERY metres;
##   2. the civic and trade pieces round the square first (the spec's `civic`), then the special yards (`yards`: a quay, a kettle yard,
##      a breaking yard), each where the spec says (the lowest ground for a quay, the end of the street for a works);
##   3. the households along the main street, then along the lanes, outward, each a piece of the fabric's pool by its wealth, facing
##      its street: until there are people/HOUSEHOLD of them, or no more ground will take one;
##   4. a wall (the spec's `wall`: a kit's wall piece) on the town's rectangle with a gate where the main street leaves it, towers at
##      its corners; and pens, granaries and field huts outside it (`outside`).
## A piece is set on the highest ground under its footprint and stands on a stone plinth down to the lowest (nothing hangs over a slope,
## nothing is buried in it); a
## footprint whose ground falls more than MAX_STEP, or that is in a lake, takes no piece. Nothing overlaps: every footprint is kept in
## a grid of OCC cells and a new one must find its cells free, streets included.

const KRand := preload("res://tests/rand/krand.gd")
const HOUSEHOLD := 5.5
const LANE_EVERY := 64.0
const MAIN_W := 8.0
const LANE_W := 5.0
const GAP := 2.5                            # metres between neighbours' footprints
const SET_BACK := 1.5                       # a piece's front from its street's edge
const BACK_ROW := 16.0                      # how far behind the front row a back row stands (a yard between)
const MAX_STEP := 2.5                       # the most a footprint's ground may fall (the plinth takes it up: a stoop, not a storey)
const OCC := 2.0

var spec: Dictionary
var ground: Callable                        # (x, z) -> metres, town frame
var water: Callable                         # (x, z) -> true where a lake is
var dims := {}                              # "kit:key" -> Vector3(w, h, d), the packs' own
var lots: Array = []                        # [G data] {id, kit, key, v, x, y, z, ry, w, d, h, role, plinth}
var streets: Array = []                     # [G data] {pts: PackedVector2Array, w}
var ax := Vector2.RIGHT                     # the main street's way
var side := Vector2.DOWN
var half_len := 0.0
var stats := {}
var _occ := {}
var _seed := 0


func _init(p_spec: Dictionary, p_ground: Callable, p_water: Callable, p_dims: Dictionary) -> void:
	spec = p_spec
	ground = p_ground
	water = p_water
	dims = p_dims
	_seed = String(spec.id).hash() & 0x7fffffff


func _u(a: int, b: int, salt: int = 0) -> float:
	return KRand.unit(KRand.hash_ints(_seed, [a, b, salt]))


## the whole town: call once
func plan() -> void:
	var people := int(spec.people)
	var households := maxi(1, int(ceil(people / HOUSEHOLD)))
	_pick_axis()
	half_len = clampf(sqrt(float(households)) * 26.0, 40.0, 420.0) * float(spec.get("stretch", 1.0))
	_street([-ax * half_len, ax * half_len], MAIN_W)
	var sq: float = float(spec.get("square", 0.0))
	if sq > 0.0:
		_mark_rect(Vector2.ZERO, ax, Vector2(sq, sq), 0.0)
	var lanes: Array = []
	var k := 1
	while k * LANE_EVERY < half_len - 10.0:
		for sgn in [-1.0, 1.0]:
			var c: Vector2 = ax * (sgn * k * LANE_EVERY)
			var reach := clampf(half_len * 0.55, 24.0, 160.0)
			lanes.append([c, side, reach])
			_street([c - side * reach, c + side * reach], LANE_W)
		k += 1
	var placed_civic := _civic(sq)
	var placed_yards := _yards()
	var homes := _households(households, lanes)
	var walled := _wall()
	var out := _outside()
	stats = {"households_wanted": households, "households": homes, "civic": placed_civic, "yards": placed_yards, "wall": walled,
		"outside": out, "lots": lots.size(), "axis_deg": snappedf(rad_to_deg(ax.angle()), 0.1), "half_len": snappedf(half_len, 0.1)}


## the main street's way: the one of twelve whose ground varies least over its length
func _pick_axis() -> void:
	var best := INF
	for i in 12:
		var a := Vector2.from_angle(PI * i / 12.0)
		var hs := []
		for t in range(-8, 9):
			hs.append(float(ground.call(a.x * t * 30.0, a.y * t * 30.0)))
		var m := 0.0
		for h in hs:
			m += h
		m /= hs.size()
		var v := 0.0
		for h in hs:
			v += (h - m) * (h - m)
		if v < best:
			best = v
			ax = a
	side = Vector2(-ax.y, ax.x)


func _street(pts: Array, w: float) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(q)
	streets.append({"pts": p, "w": w})
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	var d := b - a
	_mark_rect((a + b) * 0.5, d.normalized(), Vector2(d.length(), w), 0.0)


## the footprint's cells; `test` only asks whether they are free
func _cells(c: Vector2, f: Vector2, size: Vector2, pad: float) -> Array:
	var out := []
	var g := Vector2(-f.y, f.x)
	var hx := size.x * 0.5 + pad
	var hz := size.y * 0.5 + pad
	var step := OCC * 0.7
	var x := -hx
	while x <= hx + 0.01:
		var z := -hz
		while z <= hz + 0.01:
			var p := c + f * x + g * z
			out.append(Vector2i(floori(p.x / OCC), floori(p.y / OCC)))
			z += step
		x += step
	return out


func _mark_rect(c: Vector2, f: Vector2, size: Vector2, pad: float) -> void:
	for k in _cells(c, f, size, pad):
		_occ[k] = true


func _free(c: Vector2, f: Vector2, size: Vector2) -> bool:
	for k in _cells(c, f, size, GAP * 0.5):
		if _occ.has(k):
			return false
	return true


## a piece at c, its front facing `face` (a unit vector), if the ground and its neighbours let it: true when set
func _put(kit: String, key: String, v: int, c: Vector2, face: Vector2, role: String, max_step := MAX_STEP) -> bool:
	var dm: Vector3 = dims.get(kit + ":" + key, Vector3.ZERO)
	if dm == Vector3.ZERO:
		return false
	var along := Vector2(-face.y, face.x)                                      # the footprint's width runs along the street
	var size := Vector2(dm.x, dm.z)
	if not _free(c, along, size):
		return false
	var lo := INF
	var hi := -INF
	for p in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2.ZERO]:
		var q: Vector2 = c + along * (p.x * size.x) + face * (p.y * size.y)
		if bool(water.call(q.x, q.y)):
			return false
		var h := float(ground.call(q.x, q.y))
		lo = minf(lo, h)
		hi = maxf(hi, h)
	if hi - lo > max_step:
		return false
	_mark_rect(c, along, size, 0.0)
	# the kit's +z is the piece's front (krator/hamlet_rooms.gd: "+z the front"): turn it to `face`
	var ry := atan2(face.x, face.y)
	lots.append({"id": "%s:%d" % [spec.id, lots.size()], "kit": kit, "key": key, "v": v, "x": c.x, "y": hi, "z": c.y, "ry": ry,
		"w": dm.x, "d": dm.z, "h": dm.y, "role": role, "plinth": hi - lo})
	return true


## the civic and trade pieces round the square: each tried at the square's edges, facing it
func _civic(sq: float) -> int:
	var n := 0
	var want: Array = spec.get("civic", [])
	var slots := []
	var r := maxf(sq * 0.5, MAIN_W * 0.5) + SET_BACK
	for k in 24:
		var t := (k / 2) * 14.0
		for sgn in [-1.0, 1.0]:
			slots.append([side * sgn, ax * (t if k % 2 == 0 else -t)])
	for i in want.size():
		var e: Array = want[i]
		for s in slots:
			var face: Vector2 = -s[0]
			var dm: Vector3 = dims.get(e[0] + ":" + e[1], Vector3.ZERO)
			var c: Vector2 = s[1] + s[0] * (r + dm.z * 0.5)
			if _put(e[0], e[1], int(e[2]) if e.size() > 2 else 0, c, face, "civic"):
				n += 1
				break
	return n


## the special yards: [kit, key, v, where] with where "low" (the lowest ground in reach: a quay), "end" (past the street's end: a works),
## "edge" (outside the lanes)
func _yards() -> int:
	var n := 0
	for e: Array in spec.get("yards", []):
		var where: String = e[3]
		var tries := []
		for k in 48:
			var a := TAU * _u(k, 7, n)
			var rr := half_len * (0.6 + 0.8 * _u(k, 8, n))
			match where:
				"end":
					tries.append(ax * (half_len + 20.0 + 30.0 * _u(k, 9, n)) * (1.0 if k % 2 == 0 else -1.0) + side * (40.0 * (_u(k, 10, n) - 0.5)))
				_:
					tries.append(Vector2.from_angle(a) * rr)
		if where == "low":
			tries.sort_custom(func(p: Vector2, q: Vector2) -> bool: return float(ground.call(p.x, p.y)) < float(ground.call(q.x, q.y)))
		for c: Vector2 in tries:
			var face := (-c).normalized() if c.length() > 1.0 else ax
			if _put(e[0], e[1], int(e[2]), c, face, "yard", MAX_STEP * 1.5):
				n += 1
				break
	return n


## the households: along the main street both sides, then along the lanes, until there are enough
func _households(want: int, lanes: Array) -> int:
	var pool: Array = spec.homes                                               # [kit, key, v, weight]
	var tot := 0.0
	for e in pool:
		tot += float(e[3])
	var n := 0
	var runs := [[Vector2.ZERO, ax, half_len, MAIN_W]]
	for l in lanes:
		runs.append([l[0], l[1], l[2], LANE_W])
	var idx := 0
	# the front row on every street first, then a back row behind it where the slope turned the front lots away
	var rows := []
	for row in [0, 1]:
		for run in runs:
			rows.append([run, row])
	for rr in rows:
		var run: Array = rr[0]
		var back: float = BACK_ROW * float(rr[1])
		var o: Vector2 = run[0]
		var f: Vector2 = run[1]
		var g := Vector2(-f.y, f.x)
		var L: float = run[2]
		var w: float = run[3]
		for sgn in [-1.0, 1.0]:
			var t := -L + 4.0
			while t < L - 4.0 and n < want:
				idx += 1
				var pick := _u(idx, 1) * tot
				var e: Array = pool[0]
				for q in pool:
					pick -= float(q[3])
					if pick <= 0.0:
						e = q
						break
				var dm: Vector3 = dims.get(e[0] + ":" + e[1], Vector3.ZERO)
				if dm == Vector3.ZERO:
					t += 6.0
					continue
				var c: Vector2 = o + f * (t + dm.x * 0.5) + g * (sgn * (w * 0.5 + SET_BACK + back + dm.z * 0.5))
				if _put(e[0], e[1], int(e[2]), c, -g * sgn, "home"):
					n += 1
					t += dm.x + GAP
				else:
					t += 3.0
	return n


## the wall on the town's rectangle, a gate where the main street leaves it, towers at the corners
func _wall() -> int:
	var w: Array = spec.get("wall", [])
	if w.is_empty() or lots.is_empty():
		return 0
	var smin := INF
	var smax := -INF
	var cmin := INF
	var cmax := -INF
	for L in lots:
		var p := Vector2(L.x, L.z)
		var r := maxf(float(L.w), float(L.d)) * 0.6
		smin = minf(smin, p.dot(ax) - r)
		smax = maxf(smax, p.dot(ax) + r)
		cmin = minf(cmin, p.dot(side) - r)
		cmax = maxf(cmax, p.dot(side) + r)
	smin -= 8.0
	smax += 8.0
	cmin -= 8.0
	cmax += 8.0
	var kit: String = w[0]
	var key: String = w[1]
	var dm: Vector3 = dims.get(kit + ":" + key, Vector3.ZERO)
	if dm == Vector3.ZERO:
		return 0
	var n := 0
	var edges := [[Vector2(smin, cmin), Vector2(smax, cmin)], [Vector2(smax, cmin), Vector2(smax, cmax)], [Vector2(smax, cmax), Vector2(smin, cmax)], [Vector2(smin, cmax), Vector2(smin, cmin)]]
	for e in edges:
		var a: Vector2 = ax * e[0].x + side * e[0].y
		var b: Vector2 = ax * e[1].x + side * e[1].y
		var d := b - a
		var along := d.normalized()
		var cnt := int(floor(d.length() / dm.x))
		for i in cnt:
			var c := a + along * (dm.x * (i + 0.5))
			if absf(c.dot(side)) < MAIN_W * 0.5 + 3.0:
				continue                                                        # the gates: the main street goes through
			var face := Vector2(-along.y, along.x)
			if _put(kit, key, 0, c, face, "wall", 6.0):
				n += 1
	if w.size() > 2:
		for e in edges:
			var a: Vector2 = ax * e[0].x + side * e[0].y
			_put(w[2], w[3], 0, a, -a.normalized(), "tower", 6.0)
		for sgn in [-1.0, 1.0]:
			if w.size() > 4:
				_put(w[4], w[5], 0, ax * (smax if sgn > 0.0 else smin) + side * (MAIN_W * 0.5 + 8.0), side, "gate", 6.0)
	return n


## pens, granaries and field huts round the outside
func _outside() -> int:
	var n := 0
	var R := half_len + 40.0
	for e: Array in spec.get("outside", []):
		for k in int(e[3]):
			for tr in 12:
				var a := TAU * _u(k, 20 + tr, n)
				var rr := R * (1.0 + 0.6 * _u(k, 40 + tr, n))
				var c := Vector2.from_angle(a) * rr
				if _put(e[0], e[1], int(e[2]), c, (-c).normalized(), "outside", MAX_STEP * 1.4):
					n += 1
					break
	return n
