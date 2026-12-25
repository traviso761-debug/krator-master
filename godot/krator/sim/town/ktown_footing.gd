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
## that no lake is over, so a deck and not the stone or the water under it, a house's floor and not its roof.
## `stands(q)`: is it a good place to stand: dry, level, no edge, wall or heap at one's feet. `stand(q)`: the nearest that is (a
## spot laid out by the size of a lot falls in the basin of a quay, or in a wall).
## `feet(body, q, yaw, moving)` is the height of a body's feet from one frame to the next.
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
		# (a hair to the side: a line down the edge of two triangles may slip between them)
		var at := Vector3(q.x + 0.0013, low - 1.0, q.y + 0.0017)
		while got.size() < 64:
			var h := mesh.intersect_ray(at, Vector3.UP)
			if h.is_empty():
				break
			at.y = (h["position"] as Vector3).y
			got.append([at.y, out[h["face_index"]].y > 0.0])
			at.y += 0.001
		return got

	## is a point inside something solid of it? A line from there goes out of more solids than it goes into. Not all are closed (a
	## terrace may have no back, a plinth has no bottom), so three ways of eight are enough; under an awning, whose cloth is one
	## sheet, or in a room there are two at the most (every piece of the eternian and xanadu kits measured, 2026-12-25)
	func holds(p: Vector3) -> bool:
		var goes_out := 0
		for k in 8:
			var d := Vector3.RIGHT.rotated(Vector3.UP, 0.1 + k * TAU / 8.0)
			var at := p
			var n := 0
			for i in 40:
				var h := mesh.intersect_ray(at, d)
				if h.is_empty():
					break
				n += 1 if out[h["face_index"]].dot(d) > 0.0 else -1
				at = h["position"] + d * 0.001
			goes_out += 1 if n > 0 else 0
			if goes_out == 3 or k - goes_out == 5:
				break
		return goes_out == 3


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
	for f: Array in F:
		lake = f[0] - WADE if f[2] == LAKE else lake
	var at := -1
	var bed := -1                       # a lake's, where there is nothing else
	var foot := -1
	for i in F.size():
		var f: Array = F[i]
		if not f[1] or f[2] >= WATER or (f[2] == PIECE and f[0] - f[5] > STOREY):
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
func _dry(q: Vector2, near: float) -> float:
	var f := _look(q, near)
	return f.x if f.y <= WADE else NAN


## the same at a node of the lattice, looked up once
func _node(k: Vector2i, near: float) -> float:
	var seen: Dictionary = _seen.get_or_add(INF if is_nan(near) else snappedf(near, 0.5), {})
	if not seen.has(k):
		seen[k] = _dry(Vector2(k) * GRAIN, near)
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
	var y := _dry(q, near)
	for d: Vector2 in [Vector2(FOOT, 0.0), Vector2(0.0, FOOT)]:
		if not absf(_dry(q + d, near) + _dry(q - d, near) - y * 2.0) <= TILT:
			return false
	return true


## is a point a good place to stand
func stands(q: Vector2, near := NAN) -> bool:
	var k := Vector2i((q / GRAIN).round())
	return _firm(k, near) and absf(_dry(q, near) - _node(k, near)) <= LEVEL and _even(q, near)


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
