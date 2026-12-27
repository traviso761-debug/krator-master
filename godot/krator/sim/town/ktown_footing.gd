extends RefCounted
## What is underfoot in a town. A town's sim walks its people on the plan and knows no heights, and the height of the ground is
## not the answer: over the ground lie the streets, the plinths and the decks and floors of the kit's pieces, and some of it lies
## under water. This answers from what the town was built of, triangle by triangle: the ground's own mesh (esper/es_ground.gd
## `drawn_at`), its streams, the streets and the masonry as they were laid (`laid_down`, there and in esper/es_town.gd), and the
## kit's pieces where the lots stand. Plain data: nothing here touches a node or draws a random number.
##
##   const KTownFooting := preload("res://krator/sim/town/ktown_footing.gd")
##   footing = KTownFooting.new(town, ground)         # once the town is built (a quarter to half a second)
##
## `floor_at(q)` is the height of the floor somebody stands on at a point of the plan: the lowest there with room to stand up in
## that no lake is over, so a deck and not the stone or the water under it, a house's floor and not its roof. `dry_at(q)`: the same,
## but NAN where water is over it (a basin's) or there is no room to stand up.
## `stands(q)`: is it a good place to stand: dry, level, no edge, wall or heap at one's feet. `stand(q)`: the nearest that is (a
## spot laid out by the size of a lot falls in the basin of a quay, or in a wall).
## `feet(body, q, yaw, moving)` is the height of a body's feet from one frame to the next.
## `clear(a, b)`: can one walk straight from one point to another: no water, no wall and no high step between.
## `way(from, to)`: the way on foot to the nearest of some points, round what stands between (from a door to the street). It is slow
## (tens of milliseconds): a town looks its doors up ahead (battered_port/bp_legs.gd).
## `across(a, b)`: is there something solid on a line in the world: for a thing's edges, that must not cut into a wall (a cart's).
## Each takes `near`, about how high they are, for who is on a stair or in the rock under the town: theirs is the dry floor nearest
## to it, and it is the answer where nothing is drawn. Without it they are in the open.

const HEAD := 1.9                       # m: the room to stand up in
const STOREY := 3.7                     # m over a piece's own foot: a floor above it is a roof or an upper storey, nobody's out of doors
const REACH := 3.5                      # m over or under `near`: how far off a floor may be to be theirs
const STEP := 0.6                       # m: a step up (a villa's plinth)
const EDGE := 6.5                       # m: how far a piece may run out past its lot (a wharf, a boat at a quay)
const WADE := 0.02                      # m: water that is no more than a wet floor
const SAME := 0.02                      # m: two faces no further apart than this are at one height
const GRAIN := 0.35                     # m: the lattice good places to stand are looked for on
const LEVEL := 0.25                     # m: how far the floor round a stand may be off its slope (the rows of a field are)
const FOOT := 0.12                      # m: half a foot's length
const TILT := 0.08                      # m: how far it may be off under the foot itself
const STRIDE := 0.7                     # m: how far ahead of a walker the floor is looked up
const CELL := 16.0                      # m: the grid the lots are kept on
const KERB := 0.36                      # m: a step up nobody minds; one as high as STEP is climbed if there is no way round
const BREAST := 1.1                     # m over the floor: what is across it there is a wall
const KNEE := 0.5                       # m: what is across it there is a fence
const BERTH := 0.3                      # m: how far to the side of a way that is looked for there must still be room
const FINE := 0.18                      # m: how close together the floor is looked at along a line
const HAIR := Vector2(0.0013, 0.0017)   # m: how far to the side of a point its faces are read: a line down the edge of two triangles
                                        # may slip between them
const PACE := 2                         # nodes of the lattice to a step of a search (and one between them is looked at)
const THROUGH := 400.0                  # times its length: what going through water or a wall or up a ledge costs a search

enum {GROUND, LAID, PIECE, WATER, LAKE} # what a face belongs to (WATER: a piece's own basin, or a stream)


## some of the town's triangles, to be asked what lies on a line through them
class Solid:
	var mesh := TriangleMesh.new()
	var out := PackedVector3Array()     # the way each faces
	var plan := Rect2()
	var low := 0.0

	## `parts`: [[vertices, indices (null: they come three by three)], ...]
	func _init(parts: Array) -> void:
		var F := PackedVector3Array()
		var lo := Vector3.INF
		var hi := -Vector3.INF
		for p: Array in parts:
			var V: PackedVector3Array = p[0]
			var I: PackedInt32Array = p[1] if p[1] is PackedInt32Array else PackedInt32Array(range(V.size()))
			for t in range(0, I.size() - 2, 3):
				var a := V[I[t]]
				var b := V[I[t + 1]]
				var c := V[I[t + 2]]
				F.append(a)
				F.append(b)
				F.append(c)
				out.append((c - a).cross(b - a))         # (a front face is wound clockwise)
				lo = lo.min(a).min(b).min(c)
				hi = hi.max(a).max(b).max(c)
		if not F.is_empty():
			mesh.create_from_faces(F)
			plan = Rect2(lo.x, lo.z, hi.x - lo.x, hi.z - lo.z)
			low = lo.y

	## the faces over and under a point of its plan, from the lowest up: [height, does it face up]
	func column(q: Vector2) -> Array:
		var got: Array = []
		if not plan.has_point(q):
			return got
		var at := Vector3(q.x, low - 1.0, q.y)
		while got.size() < 64:
			var h := mesh.intersect_ray(at, Vector3.UP)
			if h.is_empty():
				break
			at.y = (h["position"] as Vector3).y
			got.append([at.y, out[h["face_index"]].y > 0.0])
			at.y += 0.001
		return got

	## is a point inside something solid of it? A line from there goes out of more solids than it goes into. Not all are closed (a
	## terrace may have no back, a plinth has no bottom), so three ways of eight are enough. But where two solids stand flush the way
	## out of the one and into the next are at one place and only one of them is met, so a line past a row of them may miscount: one
	## of the eight at least must meet its first face from behind, as nobody does who stands outside. (Against the winding number at
	## 104,000 places in and about the port's 61 pieces, 2026-12-25: nothing solid is missed; 1 in 100 of the rest is taken for it)
	func holds(p: Vector3) -> bool:
		var goes_out := 0
		var behind := false
		for k in 8:
			var d := Vector3.RIGHT.rotated(Vector3.UP, 0.1 + k * TAU / 8.0)
			var at := p
			var n := 0
			for i in 40:
				var h := mesh.intersect_ray(at, d)
				if h.is_empty():
					break
				var leaves := out[h["face_index"]].dot(d) > 0.0
				behind = behind or (leaves and i == 0)
				n += 1 if leaves else -1
				at = h["position"] + d * 0.001
			goes_out += 1 if n > 0 else 0
			if (behind and goes_out >= 3) or k - goes_out == 5:
				break
		return behind and goes_out >= 3


var _ground: RefCounted = null
var _laid: Solid = null                 # the streets and the masonry
var _streams: Solid = null
var _lots := {}                         # Vector2i cell -> [[[what is solid of its piece, its water], where it stands, its turn,
                                        # its foot, its ground], ...]
var _seen := {}                         # near -> {node of the lattice -> its dry floor, NAN where there is none}


func _init(town: RefCounted, ground: RefCounted) -> void:
	_ground = ground
	_laid = _handed(town)
	_streams = _handed(ground)
	var protos: Dictionary = town.get("city").get("protos") if town.get("city") != null else {}
	var pieces := {}
	for L: Dictionary in town.call("_plan_lots"):
		var piece := "%s:%s#%d" % [L.get("kit", town.get("default_kit")), L["key"], int(L.get("v", 0))]
		if not protos.has(piece):
			piece = piece.get_slice("#", 0) + "#0"
		if not protos.has(piece):
			continue
		if not pieces.has(piece):
			pieces[piece] = _piece(protos[piece])
		var at := Vector2(L["x"], L["z"])
		var half := Vector2(maxf(float(L["w"]), float(L.get("fw", 0.0))), maxf(float(L["d"]), float(L.get("fd", 0.0)))) * 0.5 + Vector2(EDGE, EDGE)
		var lot := [pieces[piece], at, float(L.get("ry", 0.0)), float(L["y"]), Rect2(-half, half * 2.0)]
		var r := half.length()
		var a := Vector2i(((at - Vector2(r, r)) / CELL).floor())
		var b := Vector2i(((at + Vector2(r, r)) / CELL).floor())
		for i in range(a.x, b.x + 1):
			for j in range(a.y, b.y + 1):
				_lots.get_or_add(Vector2i(i, j), []).append(lot)


## what somebody was asked to keep of what they laid: theirs only to hand over
static func _handed(by: RefCounted) -> Solid:
	var parts: Variant = by.get("laid_down")
	by.set("laid_down", null)
	return Solid.new(parts if parts != null else [])


static func _piece(proto: Dictionary) -> Array:
	var dry: Array = []
	var wet: Array = []
	for S: Dictionary in proto["surfaces"]:
		var A: Array = S["arrays"]
		if A.is_empty():
			continue                                  # (a city that keeps no arrays: its pieces are not known here)
		(wet if str(S.get("fam", "")).to_lower().ends_with("water") else dry).append([A[Mesh.ARRAY_VERTEX], A[Mesh.ARRAY_INDEX]])
	return [Solid.new(dry), Solid.new(wet)]


## every face over and under a point, from the lowest up: [height, does it face up, whose, its Solid, the point in it, its foot]
func _column(q: Vector2) -> Array:
	q += HAIR
	var F: Array = []
	var g := float(_ground.call("drawn_at", q.x, q.y))
	if not is_nan(g):
		F.append([g, true, GROUND])
	for f: Array in _laid.column(q):
		F.append([f[0], f[1], LAID, _laid, q, 0.0])
	for f: Array in _streams.column(q):
		F.append([f[0], f[1], WATER])
	for L: Array in _lots.get(Vector2i((q / CELL).floor()), []):
		var p: Vector2 = (q - L[1]).rotated(L[2])
		if not L[4].has_point(p):
			continue
		for f: Array in (L[0][0] as Solid).column(p):
			F.append([f[0] + L[3], f[1], PIECE, L[0][0], p, L[3]])
		for f: Array in (L[0][1] as Solid).column(p):
			F.append([f[0] + L[3], f[1], WATER])
	for K: Dictionary in _ground.get("lakes"):
		var box: Array = K["box"]
		if q.x > box[0] and q.y > box[1] and q.x < box[2] and q.y < box[3]:
			F.append([float(K["level"]), true, LAKE])
	F.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return F


## is there room to stand up on the face F[i]: nothing over it as high as HEAD, and what is over that is a ceiling or an awning,
## not the top of the wall, the plinth or the terrace they would be inside of, nor the ground (but over a cave's roof it may be)
func _room(F: Array, i: int) -> bool:
	var y: float = F[i][0]
	var over := {}
	var roofed := false
	for j in range(i + 1, F.size()):
		var f: Array = F[j]
		if f[2] >= WATER or f[0] <= y + SAME or (f[2] == GROUND and roofed):
			continue
		# (a street is one sheet on its ground, and masonry is closed: with a top of theirs next over the head one is in it)
		if f[2] == GROUND or f[0] < y + HEAD or (f[2] == LAID and f[1] and not roofed):
			return false
		over[[f[3], f[4]]] = f                        # (two houses of one kind may stand into each other)
		roofed = roofed or (f[2] == LAID and not f[1])
	return not over.values().any(func(f: Array) -> bool: return (f[3] as Solid).holds(Vector3(f[4].x, y + HEAD * 0.5 - f[5], f[4].y)))


## how deep the water is over the face F[i]: a lake's, which is under every deck too, or a basin's with no ceiling between
func _deep(F: Array, i: int) -> float:
	var deep := 0.0
	var roofed := false
	for j in range(i + 1, F.size()):
		var up: float = F[j][0] - F[i][0]
		if F[j][2] == LAKE:
			return up
		roofed = roofed or (not F[j][1] and up > (HEAD if F[j][2] == WATER else SAME))
		if F[j][2] == WATER and not roofed:
			deep = up
	return deep


## [the floor at a point, how deep the water is over it]; NAN where there is none. Where there is one but no room to stand up (who
## walks there goes through a wall) it is what the wall stands on, or its own foot if that is a step up, at the depth INF
func _look(q: Vector2, near: float) -> Vector2:
	var F := _column(q)
	var open := is_nan(near)
	var lake := -INF
	var under := -INF                   # what lies lower is a tunnel's: nobody's in the open
	for f: Array in F:
		lake = f[0] - WADE if f[2] == LAKE else lake
		under = f[0] - STOREY if f[2] == GROUND and open else under
	var at := -1
	var bed := -1                       # a lake's, where there is nothing else
	var foot := -1
	for i in F.size():
		var f: Array = F[i]
		if not f[1] or f[2] >= WATER or f[0] < under or (f[2] == PIECE and f[0] - f[5] > STOREY):
			continue
		if not open and (absf(f[0] - near) > (REACH if at < 0 else absf(F[at][0] - near)) or _deep(F, i) > WADE):
			continue
		if not _room(F, i):
			if f[2] != PIECE or (foot >= 0 and f[0] < F[foot][0] + STEP):
				foot = i
		elif open and f[0] < lake:
			bed = i if bed < 0 else bed
		else:
			at = i
			if open:
				break
	if at < 0 and open:
		if bed < 0 and foot >= 0:
			return Vector2(F[foot][0], INF)
		at = bed
	if at < 0:
		return Vector2(NAN, 0.0)
	return Vector2(F[at][0], _deep(F, at))


## the height of the floor somebody stands on at a point
func floor_at(q: Vector2, near := NAN) -> float:
	var y := _look(q, near).x
	if not is_nan(y):
		return y
	return near if not is_nan(near) else float(_ground.call("height_at", q.x, q.y))


## the height of the floor at a point if one can stand on it, dry and with room for it: else NAN
func dry_at(q: Vector2, near := NAN) -> float:
	var f := _look(q, near)
	return f.x if f.y <= WADE else NAN


## the same at a node of the lattice, looked up once
func _node(k: Vector2i, near: float) -> float:
	var seen: Dictionary = _seen.get_or_add(INF if is_nan(near) else snappedf(near, 0.5), {})
	if not seen.has(k):
		seen[k] = dry_at(Vector2(k) * GRAIN, near)
	return seen[k]


## does one stand well at a node: the eight nodes round it go on as it slopes, and so do three at least of eight a metre out (on
## a crate, a wall or a boat's thwart they do not)
func _firm(k: Vector2i, near: float) -> bool:
	var y := _node(k, near)
	if is_nan(y):
		return false
	var rise := Vector2(_node(k + Vector2i(1, 0), near) - _node(k - Vector2i(1, 0), near),
		_node(k + Vector2i(0, 1), near) - _node(k - Vector2i(0, 1), near)) * 0.5
	if not rise.length() <= GRAIN:                    # (one in one; a NAN is no floor)
		return false
	var out := 0
	for i in range(-1, 2):
		for j in range(-1, 2):
			if i == 0 and j == 0:
				continue
			var d := Vector2i(i, j)
			if not absf(_node(k + d, near) - y - rise.dot(Vector2(d))) <= LEVEL:
				return false
			var far := d * (3 if i == 0 or j == 0 else 2)
			if absf(_node(k + far, near) - y - rise.dot(Vector2(far))) <= LEVEL * 1.5:
				out += 1
	return out >= 3


## no step right under the feet: half a foot to every side the floor goes on as it slopes
func _even(q: Vector2, near: float) -> bool:
	var y := dry_at(q, near)
	for d: Vector2 in [Vector2(FOOT, 0.0), Vector2(0.0, FOOT)]:
		if not absf(dry_at(q + d, near) + dry_at(q - d, near) - y * 2.0) <= TILT:
			return false
	return true


## is a point a good place to stand
func stands(q: Vector2, near := NAN) -> bool:
	var k := Vector2i((q / GRAIN).round())
	return _firm(k, near) and absf(dry_at(q, near) - _node(k, near)) <= LEVEL and _even(q, near)


## the nearest good place to stand to a point, the point itself if it is one or there is none in `reach`; `apart`: people it must
## be clear of
func stand(q: Vector2, near := NAN, reach := 12.0, apart: Array = []) -> Vector2:
	var clear := func(p: Vector2) -> bool: return apart.all(func(o: Vector2) -> bool: return o.distance_to(p) >= STRIDE)
	if stands(q, near) and clear.call(q):
		return q
	var k := Vector2i((q / GRAIN).round())
	var best := q
	var how_far := reach
	for r in range(0, ceili(reach / GRAIN) + 1):
		if (r - 1) * GRAIN > how_far:
			break
		for i in range(-r, r + 1):
			for j in (range(-r, r + 1) if absi(i) == r else [-r, r]):
				var p := Vector2(k + Vector2i(i, j)) * GRAIN
				var d := p.distance_to(q)
				if d < how_far and _firm(k + Vector2i(i, j), near) and _even(p, near) and clear.call(p):
					best = p
					how_far = d
	return best


## the height of a body's feet at q, from one frame to the next. Somebody standing is on their floor. For somebody walking the floor
## is looked up a stride ahead and gone to over that stride: they climb to a deck, and a frame has few floors to look up. `body` is
## the body's own record: the stride in hand is kept in it
func feet(body: Dictionary, q: Vector2, yaw: float, moving: bool, near := NAN) -> float:
	var y := NAN
	var was: Array = body.get("stride", [])           # [where the stride in hand began, where it ends]
	if not was.is_empty():
		var a: Vector3 = was[0]
		var b: Vector3 = was[1]
		var gone := q - Vector2(a.x, a.z)
		var way := Vector2(b.x - a.x, b.z - a.z)
		if not moving and way == Vector2.ZERO and gone.length() < 0.01:
			return a.y
		if moving and gone.length() < STRIDE * 1.5:   # (further: they are somewhere else, or somebody else)
			var k := gone.dot(way) / maxf(way.length_squared(), 1e-6)
			y = lerpf(a.y, b.y, clampf(k, 0.0, 1.0))
			if k > 0.0 and k < 1.0 and (gone - way * k).length() < 0.2:
				return y                              # (else they have come to its end, or turned: a new one from here)
	if is_nan(y):
		y = floor_at(q, near)
	var from := Vector3(q.x, y, q.y)
	var to := from
	if moving:
		var ahead := q + Vector2(sin(yaw), cos(yaw)) * STRIDE
		to = Vector3(ahead.x, floor_at(ahead, near), ahead.y)
	body["stride"] = [from, to]
	return y


## does something the town was built of stand across a line in the world, a few metres long at the most? (Not the ground, nor water)
func across(a: Vector3, b: Vector3) -> bool:
	if not _laid.mesh.intersect_segment(a, b).is_empty():
		return true
	for L: Array in _lots.get(Vector2i((Vector2(a.x, a.z) / CELL).floor()), []):
		var p: Vector2 = (Vector2(a.x, a.z) - L[1]).rotated(L[2])
		if not L[4].has_point(p):
			continue
		var q: Vector2 = (Vector2(b.x, b.z) - L[1]).rotated(L[2])
		if not (L[0][0] as Solid).mesh.intersect_segment(Vector3(p.x, a.y - L[3], p.y), Vector3(q.x, b.y - L[3], q.y)).is_empty():
			return true
	return false


## is there a wall between two points at the height of a breast over their floors, or a fence at the height of a knee (over the higher
## one: what is under that is a ledge)
func _walled(a: Vector2, ya: float, b: Vector2, yb: float) -> bool:
	for up: float in [BREAST, KNEE]:
		var y := maxf(ya, yb) + up
		if across(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y)):
			return true
	return false


## the dry floor at a point of a line, or 2 cm on: an open joint between two slabs is no gap
func _next(q: Vector2, on: Vector2, near: float) -> float:
	var y := dry_at(q, near)
	return y if not is_nan(y) else dry_at(q + on * 0.02, near)


## can one walk straight from a to b: a dry floor with room to stand up all the way, no step in it higher than `up` and no wall across
## it. `berth`: with so much room to either side too (but for the ends: one may be a door)
func clear(a: Vector2, b: Vector2, near_a := NAN, near_b := NAN, berth := 0.0, up := KERB) -> bool:
	var L := a.distance_to(b)
	var n := maxi(1, ceili(L / FINE))
	var p := a
	var y := NAN
	var on := (b - a).normalized()
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		var h := _next(q, on, lerpf(near_a, near_b, float(i) / n))
		if is_nan(h) or absf(h - y) > up or (i > 0 and _walled(p, y, q, h)):
			return false
		p = q
		y = h
	for i in n * 3:                                      # (and between those: a gap or a post no wider than a foot)
		if i % 3 > 0 and is_nan(_next(a.lerp(b, i / (n * 3.0)), on, lerpf(near_a, near_b, i / (n * 3.0)))):
			return false
	if berth <= 0.0 or L < berth * 4.0:
		return true
	var d := on * berth
	return [d.orthogonal(), -d.orthogonal()].all(func(o: Vector2) -> bool: return clear(a + d + o, b - d + o, near_a, near_b, 0.0, up))


## the way on foot from a point to whichever of some others is nearest on foot: {to: which one, by: the corners between, through: is
## there no way but through water or something solid or over a ledge higher than STEP, out: how many of the corners are passed before
## the last of that is behind them}; {} if none is to be reached. Whoever starts in a solid kiln comes out of it by the shortest way
## through: `by[out]` is where they stand clear of it
func way(from: Vector2, to: PackedVector2Array, near := NAN) -> Dictionary:
	var shut := {}                      # steps of the lattice that are found not to be clear, looked at closely
	for go in 80:
		var got := _search(from, to, near, shut)
		if got.is_empty():
			return {}
		var line: PackedVector2Array = got[0]
		var bars: Array = got[1]        # is it hard to come to each from the one before
		var steps: Array = got[2]       # the nodes they are
		var last := bars.rfind(true)    # (the last step through something)
		var by := PackedVector2Array()
		var out := 0
		var was := shut.size()
		var i := 0
		while i < line.size() - 1:
			var j := i + 1
			if not bars[j]:
				var free := bars.find(true, j)
				for berth: float in [BERTH, BERTH * 0.5, 0.0]:
					var far := (free if free > 0 else line.size()) - 1
					while far > j and not clear(line[i], line[far], near, near, berth):
						far -= 1
					if far > j:
						j = far
						break
				if j == i + 1 and not clear(line[i], line[j], near, near, 0.0, STEP):
					shut[[steps[i], steps[j]]] = true
			i = j
			if i < line.size() - 1:
				by.append(line[i])
				out += 1 if i < last else 0
		if shut.size() == was or go == 79:
			return {"to": got[3], "by": by, "out": out, "through": last > 0}
	return {}


## the search under way(): [its points, is it hard to come to each from the one before, the lattice's nodes they are, which of `to` it
## ends at], or []
func _search(from: Vector2, to: PackedVector2Array, near: float, shut: Dictionary) -> Array:
	var pace := GRAIN * PACE
	var goals := {}
	for i in to.size():
		if not is_nan(dry_at(to[i], near)):
			goals.get_or_add(Vector2i((to[i] / pace).round()) * PACE, i)
	if goals.is_empty():
		return []
	# the node of the lattice they start by: the nearest there is nothing before
	var first := Vector2i((from / pace).round()) * PACE
	var round := range(9).map(func(i: int) -> Vector2i: return first + Vector2i(i % 3 - 1, i / 3 - 1) * PACE)
	round.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (Vector2(a) * GRAIN).distance_to(from) < (Vector2(b) * GRAIN).distance_to(from))
	round = round.filter(func(k: Vector2i) -> bool: return clear(from, Vector2(k) * GRAIN, near, near, 0.0, STEP))
	var shut_in := round.is_empty()
	first = first if shut_in else round[0]
	var ahead := func(k: Vector2i) -> float:              # (never more than what is left to walk)
		var best := INF
		for g: Vector2i in goals:
			best = minf(best, Vector2(g - k).length_squared())
		return sqrt(best) * GRAIN
	var home: Array = _lots.get(Vector2i((from / CELL).floor()), []).filter(func(L: Array) -> bool: return L[4].grow(2.0 - EDGE).has_point((from - L[1]).rotated(L[2])))
	var cost := {first: 0.0}
	var back := {}                      # node -> [the one before it, was it hard to come from there]
	var done := {}
	var open: Array = [[ahead.call(first), first]]        # (a binary heap)
	var end := Vector2i.MAX
	while not open.is_empty() and done.size() < 40000:
		var k: Vector2i = _pop(open)[1]
		if done.has(k):
			continue
		done[k] = true
		if goals.has(k):
			end = k
			break
		var y := _node(k, near)
		for i in range(-1, 2):
			for j in range(-1, 2):
				var m := k + Vector2i(i, j) * PACE
				if m == k or done.has(m):
					continue
				var h := _node(m, near)
				var mid := _node((k + m) / 2, near)
				var hard: bool = is_nan(h) or is_nan(mid) or absf(h - mid) > STEP or (not is_nan(y) and (absf(mid - y) > STEP or _walled(Vector2(k) * GRAIN, y, Vector2(m) * GRAIN, h)))
				var c := Vector2(i, j).length() * pace
				if hard or shut.has([k, m]):
					hard = true
					c *= THROUGH
				else:
					var up := 0.0 if is_nan(y) else maxf(absf(h - mid), absf(mid - y))
					c += maxf(up - 0.2, 0.0) * (4.0 if up <= KERB else 20.0)
					if [Vector2i(PACE, 0), Vector2i(-PACE, 0), Vector2i(0, PACE), Vector2i(0, -PACE)].any(func(o: Vector2i) -> bool: return not absf(_node(m + o, near) - h) <= STEP):
						c *= 1.6                      # (hard by a wall or an edge)
					if _yard(Vector2(m) * GRAIN, home):
						c *= 2.0
				c += cost[k]
				if c < cost.get(m, INF):
					cost[m] = c
					back[m] = [k, hard or is_nan(y)]
					_push(open, [c + ahead.call(m), m])
	if end == Vector2i.MAX:
		return []
	var line := PackedVector2Array([to[goals[end]]])      # from its end to its beginning, then turned round
	var bars := [false]
	var steps := [end]
	var at := end
	while back.has(at):
		bars[-1] = bars[-1] or back[at][1]
		at = back[at][0]
		line.append(Vector2(at) * GRAIN)
		bars.append(false)
		steps.append(at)
	if shut_in and is_nan(dry_at(from, near)):
		line[-1] = from
	else:
		bars[-1] = shut_in
		line.append(from)
		bars.append(false)
		steps.append(first)
	line.reverse()
	bars.reverse()
	steps.reverse()
	return [line, bars, steps, goals[end]]


## is a point in the yard or the house of a lot that is not one of these
func _yard(q: Vector2, home: Array) -> bool:
	return _lots.get(Vector2i((q / CELL).floor()), []).any(func(L: Array) -> bool:
		return not home.has(L) and L[4].grow(-EDGE).has_point((q - L[1]).rotated(L[2])))


static func _push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0 and heap[(i - 1) >> 1][0] > item[0]:
		heap[i] = heap[(i - 1) >> 1]
		i = (i - 1) >> 1
	heap[i] = item


static func _pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var item: Array = heap.pop_back()
	var i := 0
	while i * 2 + 1 < heap.size():
		var c := i * 2 + 1
		if c + 1 < heap.size() and heap[c + 1][0] < heap[c][0]:
			c += 1
		if heap[c][0] >= item[0]:
			break
		heap[i] = heap[c]
		i = c
	if not heap.is_empty():
		heap[i] = item
	return top
