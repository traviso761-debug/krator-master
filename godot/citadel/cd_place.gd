extends RefCounted
## WHERE THE CITADEL STANDS IN EREHWON, AND WHAT GIVES WAY TO IT (2026-12-26): numbers and plain functions, no scene. The standalone scene's town (cd_town.gd) and the
## open world's (cd_mount.gd; xanadu/xa_erehwon_city_town.gd) go by the same rules, so that over the wall there is the same town in both.
## The plan's zero is the town's (0, 404), its height nought 170 m over the lake; not turned.
const Ground := preload("res://citadel/cd_ground.gd")

const TOWN_Z := 404.0
const OVER := 170.0
const LAKE := -520.0             # the lake's level in the open world

## the last stretch of the Golden Way is ours: the steps from the porch down to the shelf where the town's road leaves off climbing (cd_steps.gd), seven storeys of them,
## each before and below the last; the rail of the uppermost flight's wall, that of the lowest one's, the front of the square at the foot
const WAY_TOP := Vector3(0.0, -29.4, -39.63)
const WAY_DROP := 55.42
const STAGES := 7
const STEPS_FROM := -44.9
const STEPS_TO := -101.5
const PLAZA := -106.0
const WAY_FOOT := Vector3(0.0, -85.17, -106.72)      # its last step, in the dust of the road
## what is the citadel's own, in the plan's metres: the walls and a pace round them, the forebuilding on its bench, that stair
const SITE := Rect2(-212.0, -3.0, 424.0, 250.0)
const FORE := Rect2(-36.0, -50.0, 72.0, 55.0)
const STAIR := Rect2(-17.6, -106.72, 35.2, 68.72)
## its outline a hand's breadth off its walls: what is planted goes as far as that
static func on_steps(x: float, z: float, by := 0.5) -> bool:
	return z < -38.0 and z > WAY_FOOT.z - by and absf(x) < (17.0 if z > -53.0 - by else 13.4) + by


## the arches that bring the water, the pool it settles in, the cut from the river (cd_z_walls.gd `_aqueduct`): their lines, and half their breadth
const LINES := [[2.2, [[262.0, 398.0], [209.5, 246.0]]], [1.6, [[305.0, 408.0], [284.0, 404.0], [268.6, 399.4]]]]
const POOL := [262.0, 398.0, 8.4]


## Mounted by default on the open world (`--no-citadel` disables; `--citadel` explicit opt-in kept for compatibility)
static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-citadel")


static func _rect(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## the grounds as outlines
static var _g: Array = []
static func grounds() -> Array:
	if _g.is_empty():
		for r: Rect2 in [SITE, FORE, STAIR]:
			_g.append(_rect(r))
		for q: Array in LINES:
			var l: Array = q[1]
			for j in l.size() - 1:
				var a := Vector2(l[j][0], l[j][1])
				var b := Vector2(l[j + 1][0], l[j + 1][1])
				var o := (b - a).orthogonal().normalized() * float(q[0])
				_g.append(PackedVector2Array([a + o, b + o, b - o, a - o]))
		var ring := PackedVector2Array()
		for j in 12:
			ring.append(Vector2(POOL[0], POOL[1]) + Vector2.from_angle(TAU * j / 12.0) * float(POOL[2]))
		_g.append(ring)
	return _g


## does something w by d metres, turned by ry about its middle (x, z), stand on them?
static func taken(x: float, z: float, w: float, d: float, ry: float) -> bool:
	if x < -260.0 or x > 340.0 or z < -140.0 or z > 450.0:
		return false
	var u := Vector2(cos(ry), -sin(ry)) * w * 0.5
	var v := Vector2(sin(ry), cos(ry)) * d * 0.5
	var c := Vector2(x, z)
	var foot := PackedVector2Array([c - u - v, c + u - v, c + u + v, c - u + v])
	for g: PackedVector2Array in grounds():
		for p: PackedVector2Array in Geometry2D.intersect_polygons(foot, g):
			if absf(_area(p)) > 0.05:
				return true
	return false


static func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for j in p.size():
		s += p[j].cross(p[(j + 1) % p.size()])
	return s * 0.5


## the town as it was laid (data/erehwon-city/town-laid.json) without what stands where the citadel stands: its old palace, the first ministries, the lamps and the ramp of the
## way up; streets that run onto the grounds end at their edge. A copy; everything outside is as it was
static func trim(laid: Dictionary) -> Dictionary:
	var out := laid.duplicate()
	out["lots"] = (laid.get("lots", []) as Array).filter(func(q: Dictionary) -> bool:
		return not taken(float(q["x"]), float(q["z"]) - TOWN_Z, float(q.get("w", 8.0)), float(q.get("d", 8.0)), float(q.get("ry", 0.0))))
	out["stations"] = (laid.get("stations", []) as Array).filter(func(q: Dictionary) -> bool:
		var s := float(q.get("half", 2.0)) * 2.0
		return not taken(float(q["x"]), float(q["z"]) - TOWN_Z, s, s, float(q.get("ry", 0.0))))
	out["setpieces"] = (laid.get("setpieces", []) as Array).filter(func(q: Dictionary) -> bool:
		var b: Array = q.get("box", [3.0, 2.0, 3.0])
		return not taken(float(q["x"]), float(q["z"]) - TOWN_Z, float(b[0]), float(b[2]), float(q.get("ry", 0.0))))
	out["lamps"] = (laid.get("lamps", []) as Array).filter(func(q: Array) -> bool:      # (they stand a pace beside the way they light)
		return not taken(float(q[0]), float(q[1]) - TOWN_Z, 3.2, 3.2, 0.0))
	var ways: Array = []
	for w: Dictionary in (laid.get("ways", []) as Array):
		var line := PackedVector2Array()
		for p: Array in (w["pts"] as Array):
			line.append(Vector2(float(p[0]), float(p[1]) - TOWN_Z))
		var left: Array = [line]
		for g: PackedVector2Array in grounds().slice(0, 3):      # (a street goes through under the arches)
			var rest: Array = []
			for l: PackedVector2Array in left:
				rest.append_array(Geometry2D.clip_polyline_with_polygon(l, g))
			left = rest
		if left.size() == 1 and absf(_long(left[0]) - _long(line)) < 0.05:
			ways.append(w)
			continue
		for l: PackedVector2Array in left:
			if _long(l) < 2.0:
				continue
			if l[0].distance_to(line[0]) > l[-1].distance_to(line[0]) and l[0].distance_to(line[-1]) < 0.01:
				l.reverse()      # (the clipper gives a line back from whichever end it likes)
			var q := w.duplicate()
			q["pts"] = Array(l).map(func(p: Vector2) -> Array: return [p.x, p.y + TOWN_Z])
			ways.append(q)
	out["ways"] = ways
	return out


static func _long(l: PackedVector2Array) -> float:
	var s := 0.0
	for j in l.size() - 1:
		s += l[j].distance_to(l[j + 1])
	return s


# ------------------------------------------------------------------ the ground
## The open world's ground is one sheet with a corner every four metres; it cannot have a hole in it, so where the citadel's floors are it is let down under the lowest of
## them. How low that is at each corner is in data/mount.bin, measured from what is drawn (tools/make_mount.py): the lowest floor within a cell of it, in decimetres.
## Outside the walls, before the porch and at both gates nothing is touched: there the ground must meet ours as it is.
const FLOORS := "res://citadel/data/mount.bin"
const FX := -208
const FZ := -40
const NX := 105
const NZ := 73
const STEP := 4
## the walls; the porch, its stairs and the outfall under them; the Gate of Loads; the foot of the water tower; and two towers of the south wall, whose winding stairs begin
## lower than the ground outside. The corners strictly within are let down
const HOLES := [Rect2(-208, 0, 416, 244), Rect2(-28, -40, 56, 49), Rect2(164, 240, 20, 8), Rect2(-12, 240, 28, 8), Rect2(180, 240, 12, 8), Rect2(-136, 240, 12, 8)]
const UNDER := 0.5               # so far below the lowest floor

static var _f := PackedByteArray()
## the lowest floor drawn within a cell of the corner (x, z); INF: none
static func floor_near(x: int, z: int) -> float:
	if _f.is_empty():
		_f = FileAccess.get_file_as_bytes(FLOORS)
		if _f.size() != NX * NZ * 2:
			push_error("cd_place: %s is not there, or is of another size" % FLOORS)
			_f.resize(NX * NZ * 2)
	var i := (x - FX) / STEP
	var j := (z - FZ) / STEP
	if i < 0 or i >= NX or j < 0 or j >= NZ:
		return INF
	var v := _f.decode_s16((j * NX + i) * 2)
	return INF if v == -32768 else v * 0.1


## the height of the corner (x, z) within the holes: let down as far as is wanted, never raised; INF outside them
static func let_down(x: int, z: int) -> float:
	for r: Rect2 in HOLES:
		if x > r.position.x and x < r.end.x and z > r.position.y and z < r.end.y:
			return minf(floor_near(x, z) - UNDER, Ground.town(x, z))
	return INF


## the same as a record the region's ground understands (xsphere/xs_lake_mount.gd `cut_h`), to come after the town's own; `pin`: the plan's nought in the scene's frame
const HALF := 256
const MID_Z := 104               # the record's middle on the plan
static func cut(pin: Vector2) -> Dictionary:
	var n := HALF * 2 / STEP + 1
	var grid := PackedFloat32Array()
	var mask := PackedFloat32Array()
	grid.resize(n * n)
	mask.resize(n * n)
	for j in n:
		for i in n:
			var h := let_down(i * STEP - HALF, j * STEP - HALF + MID_Z)
			if h < INF:
				grid[j * n + i] = h + OVER
				mask[j * n + i] = 1.0
	for j in range(1, n - 1):      # (a corner at the edge keeps its height; that the slope to it be a straight one, it must be told by how much its neighbour went down)
		for i in range(1, n - 1):
			if mask[j * n + i] > 0.0:
				continue
			var by := 0.0
			for q: Array in [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, -1], [-1, 1], [1, 1]]:
				if mask[(j + q[1]) * n + i + q[0]] > 0.0:
					by = minf(by, grid[(j + q[1]) * n + i + q[0]] - OVER - Ground.town((i + q[0]) * STEP - HALF, (j + q[1]) * STEP - HALF + MID_Z))
			grid[j * n + i] = Ground.town(i * STEP - HALF, j * STEP - HALF + MID_Z) + by + OVER
	return {"key": "citadel", "pin": pin + Vector2(0.0, MID_Z), "rot": PI, "c0": 0.0, "c1": 0.0, "level": LAKE, "grid": grid, "gn": n, "gcell": float(STEP), "ghalf": float(HALF),
		"mn": n, "mcell": float(STEP), "mask": mask, "box": Rect2(pin + Vector2(FX - STEP, FZ - STEP), Vector2(416 + 2 * STEP, 288 + 2 * STEP))}
