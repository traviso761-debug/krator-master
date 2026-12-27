extends RefCounted
## THE PALACE GATE ON THE AVENUE (er.lot.10, xa_palace_gate; 2026-12-25), opened for the golden way behind it. The kit's piece
## has a stair to its wall-walk set straight across the mouth of its passage on the palace side (50 steps of solid stone from
## one jamb to the other), so the avenue ended in it; and the town filled the piece with one box. In Erehwon, and nowhere
## else, this
##   clear_passage   takes that stair out of the loaded piece before the town is drawn (the kit and the other towns keep it)
##   build           stands the wall-walk's stair beside the passage instead: two flights against the wall's end, a landing on
##                   corbels at the walk's own door
##   add_colliders   gives the gate its volumes: plinth, passage, the masses either side, the drums, the wall over the arch
##   deck_at         the passage's floor
## Its frame is the lot's: the piece's front is +z (here the lake), so the palace side is -z.

const Masonry := preload("res://erewhon/er_masonry.gd")

const PID := "xanadu:xa_palace_gate#0"
const PLINTH := Vector3(12.0, 0.6, 6.0)     # half its width, its height, half its depth
const PASSAGE := Vector3(4.84, 0.66, 4.95)  # half its width, its tiled floor, half its length
const WALK_Y := 11.6
## the guard's things (XaFurnish.plan_lot `exact_room`): against the passage's walls between their doors, the way kept clear
const GUARD_ROOM := {
	"box": [-4.7, 0.66, -4.9, 4.7, 5.0, 4.9],
	"rows": [["xanadu_common_weapon_rack", -4.35, 0.0, 1], ["xanadu_common_armour_stand", -4.3, 1.45, 1], ["xanadu_common_bench", 4.35, -0.5, 3],
		["xanadu_common_alarm_gong", 4.25, 1.35, 3]],
}
## the stair in its new place: two flights of STEPS steps, out along x and back, on the palace side west of the passage
const STAIR_X0 := -5.35
const STAIR_X1 := -12.95
const STAIR_Z := [-8.7, -6.9, -5.1]         # the outer face, between the flights, the face on the wall
const RAIL := 0.22                          # a parapet's thickness, within them
const LANDING_X := -14.75
const HEAD_X := -3.55
const STEPS := 27

var xf := Transform3D.IDENTITY
var inv := Transform3D.IDENTITY
var foot_y := 0.36                          # the ground the stair starts from, in the lot's frame


func _init(L: Dictionary) -> void:
	xf = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	inv = xf.affine_inverse()


func deck_at(x: float, z: float) -> float:
	var p := inv * Vector3(x, 0.0, z)
	if absf(p.x) <= PASSAGE.x and absf(p.z) <= PASSAGE.z:
		return xf.origin.y + PASSAGE.y
	if absf(p.x) <= PLINTH.x and absf(p.z) <= PLINTH.z:
		return xf.origin.y + PLINTH.y
	return NAN


## the stair across the passage dropped from the loaded piece: the triangles of its stone behind the wall's palace face,
## over the plinth and under the walk (the walk's door and its frame stand above it and stay). Returns how many
static func clear_passage(city: KratorMultikitCity) -> int:
	var n := 0
	for s_v: Variant in ((city.protos.get(PID, {}) as Dictionary).get("surfaces", []) as Array):
		var s: Dictionary = s_v
		if str(s.get("fam", "")) != "stone" or not (s["arrays"] is Array) or (s["arrays"] as Array).is_empty():
			continue
		var arr: Array = s["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I := PackedInt32Array()
		if arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			I = arr[Mesh.ARRAY_INDEX]
		else:
			I = PackedInt32Array(range(V.size()))
		var keep := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var a := V[I[t]]
			var b := V[I[t + 1]]
			var c := V[I[t + 2]]
			var hi := maxf(a.y, maxf(b.y, c.y))
			if maxf(a.z, maxf(b.z, c.z)) < -4.95 and minf(a.y, minf(b.y, c.y)) > 0.55 and hi > 0.65 and hi < WALK_Y + 0.05:
				n += 1
				continue
			keep.append_array([I[t], I[t + 1], I[t + 2]])
		if keep.size() == I.size():
			continue
		arr = arr.duplicate()
		arr[Mesh.ARRAY_INDEX] = keep
		s["arrays"] = arr
		s["tris"] = keep.size() / 3
	return n


func _mid_y() -> float:
	return foot_y + (WALK_Y - foot_y) * 0.5


func add_colliders(body: StaticBody3D) -> int:
	var n0 := body.get_child_count()
	var s := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		Masonry.solid(body, xf, Vector3(x0, y0, z0), Vector3(x1, y1, z1))
	s.call(-PLINTH.x, PLINTH.x, -1.0, PLINTH.y, -PLINTH.z, PLINTH.z)
	s.call(-PASSAGE.x, PASSAGE.x, 0.0, PASSAGE.y, -PASSAGE.z, PASSAGE.z)
	for sx: float in [-1.0, 1.0]:
		s.call(minf(4.9 * sx, 7.0 * sx), maxf(4.9 * sx, 7.0 * sx), 0.0, WALK_Y, -5.0, 5.0)
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 3.2
		cyl.height = 13.5
		cs.shape = cyl
		cs.transform = xf * Transform3D(Basis.IDENTITY, Vector3(8.0 * sx, 6.85, 0.0))
		body.add_child(cs)
		s.call(6.2 * sx - (1.6 if sx < 0.0 else 0.0), 6.2 * sx + (1.6 if sx > 0.0 else 0.0), 0.0, 0.8, 6.7, 7.3)   # the spears' block
		s.call(minf(6.5 * sx, 7.0 * sx), maxf(6.5 * sx, 7.0 * sx), WALK_Y, 13.0, -5.0, 5.0)
	s.call(-4.95, 4.95, 8.9, WALK_Y, -5.0, 5.0)
	# the walk's battlements, open at the stair's door
	s.call(-7.0, 7.0, WALK_Y, 13.0, 4.5, 5.0)
	s.call(-7.0, -5.15, WALK_Y, 13.0, -5.0, -4.5)
	s.call(-4.05, 7.0, WALK_Y, 13.0, -5.0, -4.5)
	# the stair beside it
	var ym := _mid_y()
	var z0: float = STAIR_Z[0]
	var z1: float = STAIR_Z[1]
	var z2: float = STAIR_Z[2]
	var za := (z0 + z1) * 0.5
	var zb := (z1 + z2) * 0.5
	var hw := (z1 - z0) * 0.5
	var half := (STAIR_X0 - STAIR_X1) / float(STEPS) * 0.5
	Masonry.ramp(body, xf, Vector3(STAIR_X0 + half, foot_y, za), Vector3(STAIR_X1 + half, ym, za), hw, 0.8)
	Masonry.ramp(body, xf, Vector3(STAIR_X1 - half, ym, zb), Vector3(STAIR_X0 - half, WALK_Y, zb), hw, 0.8)
	s.call(LANDING_X, STAIR_X1, -1.0, ym, z0, z2)
	s.call(STAIR_X1, STAIR_X1 + half, -1.0, ym, z0, z1)
	s.call(STAIR_X0 - half, HEAD_X, WALK_Y - 0.35, WALK_Y, z1, -5.0)
	# its mass under the flights, in four steps each, and its parapets
	for k in range(4):
		var t0 := float(k) / 4.0
		var t1 := float(k + 1) / 4.0
		s.call(lerpf(STAIR_X0, STAIR_X1, t1), lerpf(STAIR_X0, STAIR_X1, t0), -1.0, lerpf(foot_y, ym, t0), z0, z1)
		s.call(lerpf(STAIR_X1, STAIR_X0, t0), lerpf(STAIR_X1, STAIR_X0, t1), -1.0, lerpf(ym, WALK_Y, t0), z1, z2)
	var r := RAIL * 0.5
	Masonry.ramp(body, xf, Vector3(STAIR_X0, foot_y + 1.0, z0 + r), Vector3(STAIR_X1, ym + 1.0, z0 + r), r, 1.2)
	Masonry.ramp(body, xf, Vector3(STAIR_X1, ym + 1.0, z1 + r), Vector3(STAIR_X0, WALK_Y + 1.0, z1 + r), r, 1.2)
	Masonry.ramp(body, xf, Vector3(STAIR_X1, ym + 1.0, z2 - r), Vector3(-7.0, lerpf(ym, WALK_Y, inverse_lerp(STAIR_X1, STAIR_X0, -7.0)) + 1.0, z2 - r), r, 1.2)
	s.call(LANDING_X, STAIR_X1, ym, ym + 1.0, z0, z0 + RAIL)
	s.call(LANDING_X, LANDING_X + RAIL, ym, ym + 1.0, z0 + RAIL, z2)
	s.call(LANDING_X, STAIR_X1, ym, ym + 1.0, z2 - RAIL, z2)
	s.call(STAIR_X0, HEAD_X, WALK_Y, WALK_Y + 1.0, z1, z1 + RAIL)
	s.call(HEAD_X - RAIL, HEAD_X, WALK_Y, WALK_Y + 1.0, z1 + RAIL, -5.0)
	return body.get_child_count() - n0


## the wall-walk's stair in its new place, in the gate's own stone
func build(parent: Node3D, stone: Material) -> void:
	var M := Masonry.new(xf)
	M.extra["stone"] = stone
	var ym := _mid_y()
	var z0: float = STAIR_Z[0]
	var z1: float = STAIR_Z[1]
	var z2: float = STAIR_Z[2]
	var run := (STAIR_X0 - STAIR_X1) / float(STEPS)
	var rise_a := (ym - foot_y) / float(STEPS)
	var rise_b := (WALK_Y - ym) / float(STEPS)
	var m := M.block("stone")
	var q := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
		m.quad(xf * a, xf * b, xf * c, xf * d, xf.basis * n)
	for k in range(STEPS):
		# out along the outer face, rising west
		var x0 := STAIR_X0 - run * float(k)
		var x1 := x0 - run
		var y := foot_y + rise_a * float(k + 1)
		q.call(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP)
		q.call(Vector3(x0, y - rise_a, z0), Vector3(x0, y, z0), Vector3(x0, y, z1), Vector3(x0, y - rise_a, z1), Vector3.RIGHT)
		q.call(Vector3(x0, -0.6, z0), Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, -0.6, z0), Vector3.FORWARD)
		# and back against the wall, rising east
		var u0 := STAIR_X1 + run * float(k)
		var u1 := u0 + run
		var v := ym + rise_b * float(k + 1)
		q.call(Vector3(u0, v, z1), Vector3(u1, v, z1), Vector3(u1, v, z2), Vector3(u0, v, z2), Vector3.UP)
		q.call(Vector3(u0, v - rise_b, z1), Vector3(u0, v, z1), Vector3(u0, v, z2), Vector3(u0, v - rise_b, z2), Vector3.LEFT)
		q.call(Vector3(u0, foot_y, z1), Vector3(u0, v, z1), Vector3(u1, v, z1), Vector3(u1, foot_y, z1), Vector3.FORWARD)
		q.call(Vector3(u0, -0.6, z2), Vector3(u0, v, z2), Vector3(u1, v, z2), Vector3(u1, -0.6, z2), Vector3.BACK)
	# the foot of the second flight's mass, the turn's landing, the head's slab on its corbels
	q.call(Vector3(STAIR_X0, -0.6, z1), Vector3(STAIR_X0, WALK_Y, z1), Vector3(STAIR_X0, WALK_Y, z2), Vector3(STAIR_X0, -0.6, z2), Vector3.RIGHT)
	M.box("stone", Vector3(LANDING_X, -0.6, z0), Vector3(STAIR_X1, ym, z2), "yX")
	M.box("stone", Vector3(STAIR_X0, WALK_Y - 0.35, z1), Vector3(HEAD_X, WALK_Y, -5.0), "Zx")
	for x: float in [-4.95, -4.0]:
		M.box("stone", Vector3(x - 0.17, WALK_Y - 0.7, -6.2), Vector3(x + 0.17, WALK_Y - 0.35, -5.0), "YZ")
		M.box("stone", Vector3(x - 0.17, WALK_Y - 1.05, -5.7), Vector3(x + 0.17, WALK_Y - 0.7, -5.0), "YZ")
	# its parapets
	M.slope_wall("stone", STAIR_X0, foot_y + rise_a, STAIR_X1, ym, z0, z0 + RAIL, 0.95, 0.3, "b")
	M.slope_wall("stone", STAIR_X1, ym + rise_b, STAIR_X0, WALK_Y, z1, z1 + RAIL, 0.95, 0.3, "b")
	M.slope_wall("stone", STAIR_X1, ym + rise_b, -7.0, lerpf(ym + rise_b, WALK_Y, inverse_lerp(STAIR_X1, STAIR_X0, -7.0)), z2 - RAIL, z2, 0.95, 0.3, "b")
	M.box("stone", Vector3(LANDING_X, ym, z0), Vector3(STAIR_X1, ym + 0.95, z0 + RAIL), "yX")
	M.box("stone", Vector3(LANDING_X, ym, z0 + RAIL), Vector3(LANDING_X + RAIL, ym + 0.95, z2 - RAIL), "yzZ")
	M.box("stone", Vector3(LANDING_X, ym, z2 - RAIL), Vector3(STAIR_X1, ym + 0.95, z2), "yX")
	M.box("stone", Vector3(STAIR_X0, WALK_Y, z1), Vector3(HEAD_X, WALK_Y + 0.95, z1 + RAIL), "yx")
	M.box("stone", Vector3(HEAD_X - RAIL, WALK_Y, z1 + RAIL), Vector3(HEAD_X, WALK_Y + 0.95, -5.0), "yz")
	M.emit(parent, "PalaceGateStair")
