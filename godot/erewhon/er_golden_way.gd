extends RefCounted
## THE GOLDEN WAY OF EREHWON (er.lot.3, the citadel kit's xa_cit_golden_way; 2026-12-25): the climb from the avenue to the
## palace. The piece is a court at the foot of a terrace: a gate court, a stair lane rising east behind it, a turn, a second
## lane rising back west over the first, and a balcony 17.85 m over the court. It was drawn for a terrace the citadel's
## Dome closed on its upper side; here that side is Erehwon's own ground, cut to it by
## settlements/xanadu/tools/bake_erewhon_ground.py (GW_*). This gives it what a stair in a hillside needs:
##   floor_at / deck_at   the height of its floors, which people, the walker's landing and the sim's routes stand on
##   add_colliders        its floors, flights, walls, gates and rails as boxes, in place of the one box that filled it
##   build                the terrace behind it (paving, the arcade that carries its two roofs on that side, the parapets) and
##                        the stepped piers that hold the hillside either side of it
##   climb, postern, holds   the way through it and into its side court, for the sim
## Its frame is the lot's: x along the terrace (east), y up from its foot, +z to the palace. Every number below is measured on
## the pack's own mesh, not read from the kit's source (the pack's treads are 0.1733 m, the source's plan says 0.175).

const Masonry := preload("res://erewhon/er_masonry.gd")

const COURT_Y := 0.45
const TURN_Y := 12.061
const TOP_Y := 18.3
## the lanes' floors along x: a flight's line runs through the middle of its treads (0.1733 m by 0.32 m, 28 degrees)
const LOWER := [[12.0, 0.45], [14.84, 0.45], [19.96, 3.223], [23.82, 3.223], [29.26, 6.169], [33.12, 6.169], [38.56, 9.115],
	[42.42, 9.115], [47.86, 12.061], [50.4, 12.061]]
const UPPER := [[12.0, 18.3], [33.16, 18.3], [38.92, 15.181], [42.40, 15.181], [48.16, 12.061], [50.4, 12.061]]
## the lower lane's flat roofs, a step up with the stair: [x0, x1, top]
const LANE_ROOFS := [[12.0, 15.0, 6.2], [15.0, 23.98, 8.97], [23.98, 33.28, 11.92], [33.28, 42.58, 14.87], [42.58, 51.0, 17.81]]
## the arches across the lane and across the postern court: their piers stand a third of a metre in from the walls
const LANE_ARCHES := [15.0, 20.1, 23.9, 29.4, 33.3, 38.7, 42.55, 48.0]
const COURT_ARCHES := [-42.2, -35.8, -31.0, -25.5, -20.0, -14.5]
## the arcade on the upper lane's inner side, its columns' x; the first seven at the level walk
const COLUMNS := [12.35, 15.73, 19.12, 22.5, 25.88, 29.27, 32.65, 33.35, 35.88, 38.41, 39.11, 41.89, 42.59, 45.12, 47.65]
const LEVEL_COLUMNS := 7
const ROOF_STEP := 38.76        # west of it the upper lane's roof lies at 23.1 m, east of it at 19.98
const WALL_X := 33.0            # the level walk opens on the terrace west of it; east of it the stair falls below the terrace

## the terrace behind the piece, flush with its balcony: [x0, x1, z0, z1]. West of -38 it stops at the vizier's wall
const TERRACE := [[-38.0, 51.2, 4.65, 12.4], [-47.6, -38.0, 4.65, 8.3]]
## the hillside's stepped piers, a step for each 4 m of its bank: [z0, z1, top]; the first three stand before the piece's wall
const PIERS := [[-15.6, -11.6, 3.65], [-11.6, -7.6, 6.55], [-7.6, -3.6, 9.5], [-3.6, 0.4, 12.4], [0.4, 4.4, 15.35], [4.4, 8.4, 18.3]]

var xf := Transform3D.IDENTITY
var inv := Transform3D.IDENTITY
var lot := {}


func _init(L: Dictionary) -> void:
	lot = L
	xf = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	inv = xf.affine_inverse()


# ------------------------------------------------------------------------------------------------------------ the floors
static func _line(P: Array, x: float) -> float:
	for i in range(P.size() - 1):
		if x <= float(P[i + 1][0]):
			return lerpf(float(P[i][1]), float(P[i + 1][1]), clampf(inverse_lerp(float(P[i][0]), float(P[i + 1][0]), x), 0.0, 1.0))
	return float(P[P.size() - 1][1])


## the floor at (x, z) of the piece's frame, NAN off it. The balcony stands over the court's back wall: the court's own floor
## there is not walked, the balcony's is
static func floor_at(x: float, z: float) -> float:
	if x < -47.6 or x > 51.2 or z < -5.65 or z > 12.4:
		return NAN
	if z >= 4.4:
		return TOP_Y if x >= -38.0 or z <= 8.3 else NAN
	if x >= 12.0:
		if z < -3.35 or x > 51.0:
			return NAN
		return _line(LOWER, x) if z < 0.7 else _line(UPPER, x)
	if x > -9.7:
		if z >= 2.0:
			return TOP_Y
		if x >= 7.5 or x <= -7.5:
			return COURT_Y if z >= -3.05 else NAN
		return COURT_Y if z >= 0.0 or absf(x) <= 4.5 else NAN
	if z >= 0.3:
		return TOP_Y
	return COURT_Y if z >= -3.05 or (x >= -41.2 and x <= -36.8) else NAN


## the floor's height at a point of the world, NAN where the ground is
func deck_at(x: float, z: float) -> float:
	var p := inv * Vector3(x, 0.0, z)
	var y := floor_at(p.x, p.z)
	return y if is_nan(y) else y + xf.origin.y


func to_world(x: float, z: float) -> Vector2:
	var p := xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)


## the way up through it, from the avenue before its foot to the avenue on the terrace
func climb() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p: Vector2 in [Vector2(0.0, -9.1), Vector2(0.0, -3.0), Vector2(0.0, 1.0), Vector2(9.4, 1.0), Vector2(11.0, -1.3), Vector2(14.84, -1.3),
			Vector2(19.96, -1.3), Vector2(23.82, -1.3), Vector2(29.26, -1.3), Vector2(33.12, -1.3), Vector2(38.56, -1.3), Vector2(42.42, -1.3),
			Vector2(47.86, -1.3), Vector2(49.1, -1.3), Vector2(48.9, 1.9), Vector2(48.16, 2.4), Vector2(42.4, 2.6), Vector2(38.92, 2.6),
			Vector2(33.16, 2.67), Vector2(23.0, 2.7), Vector2(12.0, 2.9), Vector2(5.0, 4.3), Vector2(0.0, 6.4), Vector2(0.0, 9.4)]:
		out.append(to_world(p.x, p.y))
	return out


## and off its gate court through the west gate into the postern court
func postern() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p: Vector2 in [Vector2(0.0, 1.0), Vector2(-8.6, 1.0), Vector2(-9.9, -1.3), Vector2(-14.0, -1.4), Vector2(-22.0, -1.4), Vector2(-32.0, -1.4)]:
		out.append(to_world(p.x, p.y))
	return out


## is a point of the world inside the piece, where one goes by its own way
func holds(q: Vector2) -> bool:
	var p := inv * Vector3(q.x, 0.0, q.y)
	return p.x > -47.7 and p.x < 51.3 and p.z > -5.7 and p.z < 4.4


# ------------------------------------------------------------------------------------------------------------ its volumes
func add_colliders(body: StaticBody3D) -> int:
	var n0 := body.get_child_count()
	var s := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		Masonry.solid(body, xf, Vector3(x0, y0, z0), Vector3(x1, y1, z1))
	var bed := -1.5
	# the floors at the foot: the gate court and its platform on the avenue, the great arch, the postern court and its own
	s.call(-7.55, 7.55, bed, COURT_Y, 0.0, 4.65)
	s.call(-4.5, 4.5, bed, COURT_Y, -5.65, 0.0)
	s.call(7.5, 15.0, bed, COURT_Y, -3.35, 4.65)
	s.call(-47.6, -7.5, bed, COURT_Y, -3.05, 4.65)
	s.call(-41.2, -36.8, bed, COURT_Y, -5.65, -3.05)
	# the lanes: a slab a landing, a pitched slab a flight. A landing runs on under the flight that leaves it, never over the
	# head of the one that comes up to it: a lip of 5 cm there stops the walker
	for lane: Array in [[LOWER, -3.0, 0.45, 1.0], [UPPER, 0.7, 4.4, -1.0]]:
		var P: Array = lane[0]
		var zm: float = (float(lane[1]) + float(lane[2])) * 0.5
		var hw: float = (float(lane[2]) - float(lane[1])) * 0.5
		for i in range(P.size() - 1):
			var a := Vector3(float(P[i][0]), float(P[i][1]), zm)
			var b := Vector3(float(P[i + 1][0]), float(P[i + 1][1]), zm)
			if absf(a.y - b.y) < 0.01:
				s.call(a.x - (0.1 if float(lane[3]) < 0.0 else 0.0), b.x + (0.1 if float(lane[3]) > 0.0 else 0.0), a.y - 1.2, a.y, zm - hw, zm + hw)
			else:
				Masonry.ramp(body, xf, a, b, hw, 1.2)
	s.call(47.9, 50.5, TURN_Y - 1.2, TURN_Y, -3.0, 4.4)
	# the masonry: the mass the upper lane lies on, the wall behind it, the west range up to its strip of terrace, the end walls
	s.call(12.0, 33.16, bed, 18.29, 0.7, 4.65)
	s.call(33.16, 42.5, bed, 15.1, 0.7, 4.65)
	s.call(42.5, 48.1, bed, 12.0, 0.7, 4.65)
	s.call(-9.7, 51.2, bed, 18.0, 4.4, 4.65)
	s.call(-47.6, -9.7, bed, TOP_Y, 0.3, 4.65)
	s.call(-9.7, -7.5, bed, TOP_Y, 2.0, 4.65)
	s.call(-47.6, -47.0, bed, 8.8, -3.25, 0.3)
	s.call(50.4, 51.0, bed, 17.81, -3.5, 4.65)
	for R: Array in LANE_ROOFS:
		s.call(float(R[0]), float(R[1]), bed, float(R[2]), -3.35, -2.95)
		s.call(float(R[0]), minf(float(R[1]), 48.0), bed, float(R[2]), 0.45, 0.7)
		s.call(float(R[0]), float(R[1]), float(R[2]) - 0.35, float(R[2]), -3.35, 0.7)
	s.call(48.0, 50.4, 17.46, 17.81, 0.7, 4.4)
	s.call(-47.6, -9.7, 8.45, 8.8, -3.25, 0.3)
	# the arches' piers
	for x: float in LANE_ARCHES:
		var y := _line(LOWER, x)
		s.call(x - 0.25, x + 0.25, y - 0.6, y + 3.0, -2.95, -2.7)
		s.call(x - 0.25, x + 0.25, y - 0.6, y + 3.0, 0.15, 0.45)
	for x: float in COURT_ARCHES:
		s.call(x - 0.25, x + 0.25, COURT_Y, 3.4, -3.05, -2.75)
		s.call(x - 0.25, x + 0.25, COURT_Y, 3.4, 0.0, 0.3)
	# the three gates' walls round their openings (their leaves stand open: er_town.gd open_gates)
	s.call(12.15, 12.75, COURT_Y, 6.2, -2.95, -2.57)
	s.call(12.15, 12.75, COURT_Y, 6.2, -0.03, 0.45)
	s.call(12.15, 12.75, 3.39, 6.2, -2.57, -0.03)
	s.call(-12.5, -11.9, COURT_Y, 8.45, -3.05, -2.545)
	s.call(-12.5, -11.9, COURT_Y, 8.45, -0.205, 0.3)
	s.call(-12.5, -11.9, 3.39, 8.45, -2.545, -0.205)
	s.call(32.25, 32.85, TOP_Y, 23.1, 0.9, 1.4)
	s.call(32.25, 32.85, TOP_Y, 23.1, 3.95, 4.4)
	s.call(32.25, 32.85, 21.24, 23.1, 1.4, 3.95)
	# the balcony over the court, its rails and the two gilt balls on it, the basin under it, the planter on the turn
	s.call(-7.5, 12.0, 17.8, TOP_Y, 2.0, 4.4)
	s.call(-9.7, 12.0, TOP_Y, 19.38, 2.0, 2.16)
	s.call(-7.5, -7.34, TOP_Y, 19.38, 2.0, 4.4)
	s.call(11.92, 12.08, TOP_Y, 19.38, 0.75, 2.16)
	for sx: float in [-1.0, 1.0]:
		s.call(2.6 * sx - 0.3, 2.6 * sx + 0.3, TOP_Y, 19.82, 2.3, 2.9)
	s.call(-0.75, 0.75, COURT_Y, 0.95, 2.65, 4.15)
	s.call(48.7, 50.2, TURN_Y, 12.96, 2.7, 4.2)
	# the upper lane's rail and its columns
	for i in range(UPPER.size() - 2):
		var a := Vector3(float(UPPER[i][0]), float(UPPER[i][1]) + 1.0, 0.8)
		var b := Vector3(float(UPPER[i + 1][0]), float(UPPER[i + 1][1]) + 1.0, 0.8)
		Masonry.ramp(body, xf, a, b, 0.1, 1.3)
	for x: float in COLUMNS:
		s.call(x - 0.2, x + 0.2, _line(UPPER, x) - 0.3, _line(UPPER, x) + 3.2, 0.62, 1.02)
	# what is built round it (build(), the same measures)
	for T: Array in TERRACE:
		s.call(float(T[0]), float(T[1]), 16.3, TOP_Y, float(T[2]), float(T[3]))
	s.call(-9.7, WALL_X, 17.6, TOP_Y, 4.4, 4.65)
	for k in range(LEVEL_COLUMNS):
		s.call(float(COLUMNS[k]) - 0.22, float(COLUMNS[k]) + 0.22, TOP_Y, 22.7, 4.305, 4.745)
	s.call(WALL_X, ROOF_STEP, 17.6, 19.42, 4.34, 4.71)
	s.call(ROOF_STEP, 48.0, 17.6, 20.36, 4.4, 4.7)
	s.call(48.0, 52.2, 17.6, 19.42, 4.34, 4.89)
	s.call(-47.6, -9.7, TOP_Y, 19.42, 0.2, 0.75)
	s.call(-10.12, -9.62, TOP_Y, 19.42, 0.75, 2.2)
	s.call(-47.66, -47.11, TOP_Y, 19.42, 0.75, 4.4)
	s.call(-52.2, -47.11, TOP_Y, 19.42, 4.34, 4.89)
	s.call(47.9, 51.0, bed, 9.5, -3.6, -3.35)
	for k in range(PIERS.size()):
		var Q: Array = PIERS[k]
		for side: Array in _pier_x(k):
			s.call(float(side[0]), float(side[1]), bed, float(Q[2]), float(Q[0]), float(Q[1]))
	return body.get_child_count() - n0


## the two piers' x range at a step: full width before the piece's wall, a thinner fin beside it
static func _pier_x(k: int) -> Array:
	return [[-52.2, -47.5], [47.9, 52.2]] if k < 3 else [[-52.2, -47.6], [51.0, 52.2]]


# ------------------------------------------------------------------------------------------------------------ the terrace
func build(parent: Node3D) -> void:
	var M := Masonry.new(xf)
	# its paving: marble mosaic, a black border and a gold line at its edge on the garden side
	M.box("marble_floor", Vector3(-38.0, 17.3, 4.65), Vector3(51.2, TOP_Y, 11.8), "yzZ")
	M.box("gold_trim", Vector3(-38.0, 17.3, 11.8), Vector3(51.2, TOP_Y, 11.92), "yzZ")
	M.box("marble_black", Vector3(-38.0, 17.3, 11.92), Vector3(51.2, TOP_Y, 12.4), "yz")
	M.box("marble_floor", Vector3(-47.6, 17.3, 4.65), Vector3(-38.0, TOP_Y, 8.3), "yzX")
	# over the wall's head to the balcony and the level walk, and the strip over the west range
	M.box("marble_floor", Vector3(-9.7, 18.0, 4.4), Vector3(WALL_X, TOP_Y, 4.65), "yzZxX")
	M.box("marble_floor", Vector3(-47.17, 18.0, 0.69), Vector3(-10.06, TOP_Y, 4.65), "yzZxX")
	M.box("marble_floor", Vector3(-10.06, 18.0, 2.14), Vector3(-9.7, TOP_Y, 4.65), "yzZxX")
	M.box("marble_floor", Vector3(-9.7, 18.0, 2.0), Vector3(-7.5, TOP_Y, 4.4), "yZxX")
	# the arcade on the level walk's open side, its last columns on a dwarf wall beside the falling stair; the stair's lower
	# roof lies under a man's height over the terrace, so there the wall goes up to it
	for k in range(COLUMNS.size()):
		if float(COLUMNS[k]) < ROOF_STEP:
			_column(M, float(COLUMNS[k]), TOP_Y if k < LEVEL_COLUMNS else 19.42, 22.7, k < LEVEL_COLUMNS)
	M.box("marble_wall", Vector3(12.0, 22.7, 4.3), Vector3(ROOF_STEP, 23.1, 4.75), "Y")
	M.box("gold_trim", Vector3(11.98, 22.86, 4.27), Vector3(ROOF_STEP + 0.02, 22.94, 4.78))
	M.box("marble_wall", Vector3(11.95, 23.1, 4.4), Vector3(ROOF_STEP + 0.05, 23.48, 4.95))
	M.box("ashlar_plinth", Vector3(ROOF_STEP, 18.0, 4.4), Vector3(48.0, 19.98, 4.65), "yY")
	M.box("gold_trim", Vector3(ROOF_STEP, 19.8, 4.65), Vector3(48.0, 19.88, 4.68), "z")
	M.box("marble_wall", Vector3(ROOF_STEP + 0.05, 19.98, 4.4), Vector3(48.05, 20.36, 4.95))
	_parapet(M, WALL_X, ROOF_STEP, 4.4, 4.65, 18.0)
	_parapet(M, 48.0, 52.14, 4.4, 4.83, 18.0)
	# the parapets over the postern court, a gilt ball over each of its arches, returned to the balcony's rail and, west, to
	# the hillside's pier
	_parapet(M, -47.6, -9.68, 0.26, 0.69, 17.95)
	_parapet(M, -10.06, -9.68, 0.69, 2.14, 17.95)
	_parapet(M, -47.6, -47.17, 0.69, 4.4, 18.0)
	_parapet(M, -52.14, -47.17, 4.4, 4.83, 18.2)
	for x: float in COURT_ARCHES:
		_finial(M, Vector3(x, 19.42, 0.475), 0.2)
	# the hillside's piers: ashlar in steps under a marble coping, the lowest with a gilt ball
	for k in range(PIERS.size()):
		var Q: Array = PIERS[k]
		for side: Array in _pier_x(k):
			var x0 := float(side[0])
			var x1 := float(side[1])
			var top := float(Q[2])
			M.box("ashlar_plinth", Vector3(x0, -1.5, float(Q[0])), Vector3(x1, top - 0.16, float(Q[1])), "yY" if k == PIERS.size() - 1 or k == 2 else "yYZ")
			M.box("marble_wall", Vector3(x0 - 0.06, top - 0.16, float(Q[0]) - 0.06), Vector3(x1 + 0.06, top, float(Q[1]) - 0.06 if k < PIERS.size() - 1 else float(Q[1])))
			if k == 0:
				_finial(M, Vector3((x0 + x1) * 0.5, top, (float(Q[0]) + float(Q[1])) * 0.5), 0.55)
	M.box("ashlar_plinth", Vector3(47.9, -1.5, -3.6), Vector3(51.0, 9.34, -3.35), "yYzZX")
	M.box("marble_wall", Vector3(47.84, 9.34, -3.66), Vector3(51.0, 9.5, -3.35), "yzZX")
	M.emit(parent, "GoldenWayTerrace")


## a dwarf wall under a marble coping, from `y0` to a rail's height over the terrace
func _parapet(M: Masonry, x0: float, x1: float, z0: float, z1: float, y0: float) -> void:
	M.box("ashlar_plinth", Vector3(x0, y0, z0), Vector3(x1, 19.3, z1), "Y")
	M.box("marble_wall", Vector3(x0 - 0.06, 19.3, z0 - 0.06), Vector3(x1 + 0.06, 19.42, z1 + 0.06))


## a column of the arcade, as the piece's own on its other side: a black shaft, a gold head
func _column(M: Masonry, x: float, y0: float, y1: float, based: bool) -> void:
	var z := 4.525
	var foot := y0
	if based:
		M.box("marble_wall", Vector3(x - 0.27, y0, z - 0.27), Vector3(x + 0.27, y0 + 0.22, z + 0.27), "y")
		foot = y0 + 0.22
	M.shaft("gold_trim", Vector3(x, foot, z), 0.09, 0.24, 0.215)
	M.shaft("marble_black", Vector3(x, foot + 0.09, z), y1 - 0.42 - foot - 0.09, 0.2, 0.175)
	M.shaft("gold_trim", Vector3(x, y1 - 0.42, z), 0.3, 0.18, 0.29)
	M.box("gold_trim", Vector3(x - 0.3, y1 - 0.12, z - 0.3), Vector3(x + 0.3, y1, z + 0.3), "Y")


func _finial(M: Masonry, at: Vector3, r: float) -> void:
	M.box("marble_wall", at + Vector3(-r * 0.9, 0.0, -r * 0.9), at + Vector3(r * 0.9, r * 0.7, r * 0.9), "y")
	M.shaft("gold_trim", at + Vector3(0.0, r * 0.7, 0.0), r * 0.3, r * 0.5, r * 0.35)
	M.ball("gold_trim", at + Vector3(0.0, r * 1.9, 0.0), r, 16)
