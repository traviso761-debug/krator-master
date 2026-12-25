extends SceneTree
## IS A WALKER EVER HELD AT A CORNER? Nothing but a floor and corners (walls, counters, benches, six-sided piers, columns, at five
## turns), and a body slid to within a millimetre of each edge and then sent away from it. The capsule every world here walks in is the
## fault of the pair (it must be held somewhere, or the test no longer sees what it is for); sanctum/sn_walker.gd's round foot is the
## cure (it must be held nowhere, and climb the same kerb).
##
##   godot --headless --path godot --script res://tests/walker_corner_test.gd        (in a lane; ten seconds)

const Walker := preload("res://sanctum/sn_walker.gd")
const O := Vector3(0, 0.5, 300)       # (as far from the origin as a building's first room: an edge's last digits matter)
var b: CharacterBody3D
var world: Node3D
var corners: Array = []               # [the corner, the way out of it, its name]
var n := 0
var bad := 0


func _solid(sh: Shape3D, xf: Transform3D) -> void:
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = sh
	s.add_child(c)
	s.transform = xf
	world.add_child(s)


func _box(size: Vector3, at: Vector3, yaw: float) -> void:
	var q := BoxShape3D.new()
	q.size = size
	_solid(q, Transform3D(Basis(Vector3.UP, yaw), O + at))


func _initialize() -> void:
	world = Node3D.new()
	root.add_child(world)
	_box(Vector3(200, 1.0, 200), Vector3(0, -0.5, 0), 0.0)
	for j in 15:                       # kerbs of 2 to 30 cm, in a row
		_box(Vector3(6, 0.02 * (j + 1), 6), Vector3(-60.0 + 8.0 * j, 0.01 * (j + 1), 60.0), 0.0)
	var i := 0
	for deg: float in [0.0, 30.0, 41.64, 11.0, 45.0]:
		var turn := Basis(Vector3.UP, deg_to_rad(deg))
		for kind in 5:
			var h: float = [9.2, 0.45, 1.0, 9.2, 9.2][kind]
			var at := Vector3(-60.0 + 12.0 * kind, 0, -60.0 + 14.0 * i)
			if kind == 3:
				var hull := ConvexPolygonShape3D.new()
				var pts := PackedVector3Array()
				for k in 6:
					for y: float in [0.0, h]:
						pts.append(Vector3(1.2 * cos(k * PI / 3.0), y, 1.2 * sin(k * PI / 3.0)))
				hull.points = pts
				_solid(hull, Transform3D(turn, O + at))
				corners.append([at + turn * Vector3(1.2, 0, 0), turn * Vector3(1, 0, 0), "a six-sided pier"])
			elif kind == 4:
				var cy := CylinderShape3D.new()
				cy.radius = 0.6
				cy.height = h
				_solid(cy, Transform3D(turn, O + at + Vector3(0, h * 0.5, 0)))
				corners.append([at + turn * Vector3(0.6, 0, 0), turn * Vector3(1, 0, 0), "a column"])
			else:
				_box(Vector3(3.9, h, 3.05), at + Vector3(0, h * 0.5, 0), deg_to_rad(deg))
				corners.append([at + turn * Vector3(1.95, 0, 1.525), turn * Vector3(1, 0, 1).normalized(), ["a wall", "a bench", "a counter"][kind]])
		i += 1
	b = CharacterBody3D.new()
	b.floor_max_angle = deg_to_rad(52.0)
	b.floor_snap_length = 0.55
	b.floor_block_on_wall = false
	world.add_child(b)


func _go(dir: Vector3, k: int) -> float:
	var from := b.global_position
	for i in k:
		b.velocity = Vector3(dir.x * 6.5, -0.5, dir.z * 6.5)
		b.move_and_slide()
	var d := b.global_position - from
	return Vector2(d.x, d.z).length()


func _held() -> Array:
	var by := {}
	var held := 0
	var all := 0
	for c: Array in corners:
		for turn: float in [0.0, -PI * 0.25, PI * 0.25]:         # (straight off the corner, and square off each of its two faces)
			var out := (c[1] as Vector3).rotated(Vector3.UP, turn)
			var side := out.cross(Vector3.UP)
			for i in range(-3, 4):
				for gap: float in [0.3595, 0.3605, 0.3612]:
					for into: float in [0.35, -0.8]:
						b.global_transform = Transform3D(Basis.IDENTITY, O + (c[0] as Vector3) + out * gap + side * (0.0005 * i) + Vector3(0, 0.0009, 0))
						b.velocity = Vector3.ZERO
						_go((-out).rotated(Vector3.UP, into), 6)
						var h := false
						for d: float in [-0.6, 0.0, 0.6]:
							h = h or _go(out.rotated(Vector3.UP, d), 5) < 0.05
						all += 1
						if h:
							held += 1
							by[c[2]] = int(by.get(c[2], 0)) + 1
	return [held, all, by]


func _kerb() -> float:
	var best := 0.0
	for j in 15:
		var h := 0.02 * (j + 1)
		b.global_transform = Transform3D(Basis.IDENTITY, O + Vector3(-60.0 + 8.0 * j, 0.01, 64.5))
		var vy := -0.5
		for i in 40:
			b.velocity = Vector3(0, vy, -6.5)
			b.move_and_slide()
			vy = -0.5 if b.is_on_floor() else vy - 20.0 / 60.0
		if b.global_position.y - O.y > h - 0.01 and b.global_position.z < O.z + 62.0:
			best = h
	return best


func _say(ok: bool, text: String) -> void:
	print("  %s %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		bad += 1


func _physics_process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	var cap := CapsuleShape3D.new()
	cap.radius = Walker.R
	cap.height = Walker.H
	var cs := CollisionShape3D.new()
	cs.shape = cap
	cs.position.y = Walker.H * 0.5
	b.add_child(cs)
	var was := _held()
	var kerb := _kerb()
	_say(int(was[0]) > 0, "the fault: a capsule is held in %d of %d tries at a corner %s" % [was[0], was[1], str(was[2])])
	Walker.round_foot(b)
	var now := _held()
	_say(int(now[0]) == 0, "the cure: a round foot with a straight side is held in %d of %d %s" % [now[0], now[1], "" if (now[2] as Dictionary).is_empty() else str(now[2])])
	var k := _kerb()
	_say(k >= kerb and k < 0.20, "and it climbs a kerb of %.2f m (the capsule %.2f)" % [k, kerb])
	print("walker_corner_test: %d passed, %d failed" % [3 - bad, bad])
	quit(1 if bad > 0 else 0)
	return true
