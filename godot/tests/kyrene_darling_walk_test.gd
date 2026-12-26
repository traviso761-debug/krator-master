extends SceneTree
## Darling as it is drawn and as it stops a body: a person-sized capsule floods the town a metre at a time from the road outside the gate, against
## the drawn plate, the kit pieces' boxes, the goods and the carts. Every door off the steps must be reached; with the three gates barred, only
## the breakers' yard, which is outside: the tube's plating, the walls and the skirt under the steps have no way through. Then a walker goes from the road up the stair to a home,
## and is stopped by the tube's side at sixteen places.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_darling_walk_test.gd
## Needs the kit's pack: python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3

const S0 := -640
const C0 := -420
const NS := 700
const NC := 900

var s: Node3D
var free := PackedByteArray()               # 0 not asked yet, 1 room to stand, 2 none
var q := PhysicsShapeQueryParameters3D.new()
var sp: PhysicsDirectSpaceState3D
var came := {}                              # cell -> the cell it was reached from


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "kf-darling"
	root.add_child(s)
	await process_frame
	var d: RefCounted = s._darling
	while not d.solid():
		await process_frame
	var t1 := Time.get_ticks_msec()
	d.collide.near(Vector3.ZERO, INF, INF)
	for k in 3:
		await physics_frame
	print("%d boxes on %d pieces; scene %d ms, boxes %d ms" % [d.collide.boxes, d.collide.lots.size(), t1 - t0, Time.get_ticks_msec() - t1])
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.45
	q.shape = cap
	sp = s.get_world_3d().direct_space_state
	free.resize(NS * NC)
	var plan: Dictionary = d.plan()
	var doors := []
	var outside := 0
	var gates := []
	for p: Dictionary in plan.pieces:
		if p.use == "gate":
			gates.append(p)
		elif p.use != "wall" and not p.has("step"):
			doors.append(p)
			if String(p.id).begins_with("dl-yard-"):
				outside += 1                                                    # the breakers' yard lies past the south wall
	var road: Vector2 = d.tube_at(0.0, -90.0)
	var open := _missed(_flood(road, []), doors)
	var shut := _missed(_flood(road, gates), doors)
	print("doors %d: %d not reached %s; gates barred: %d reached %s; flood %d ms" % [doors.size(), open.size(), open.slice(0, 8), doors.size() - shut.size(),
		doors.map(func(p: Dictionary) -> String: return p.id).filter(func(i: String) -> bool: return not shut.has(i)).slice(0, 5), Time.get_ticks_msec() - t1])
	if shut.size() < doors.size() - outside:                                              # say how they got in
		for p: Dictionary in doors:
			if not shut.has(p.id) and not String(p.id).begins_with("dl-yard-"):
				_tell(p)
				break
	var way := await _walk(d, plan)
	var good := open.is_empty() and shut.size() == doors.size() - outside and way
	print("KYRENE DARLING WALK: %s" % ("PASS" if good else "FAILED"))
	quit(0 if good else 1)


func _flood(from: Vector2, bar: Array) -> PackedByteArray:
	var seen := PackedByteArray()
	seen.resize(NS * NC)
	for p: Dictionary in bar:                                                   # a gate barred: its own footprint and a metre round it
		for i in range(-14, 15):
			for j in range(-14, 15):
				var x := i * float(p.fc) - j * float(p.fs)
				var z := i * float(p.fs) + j * float(p.fc)
				if absf(x) <= float(p.w) * 0.5 and absf(z) <= float(p.d) * 0.5:
					seen[(roundi(float(p.s)) + i - S0) * NC + roundi(float(p.c)) + j - C0] = 2
	var a := (roundi(from.x) - S0) * NC + roundi(from.y) - C0
	var todo := PackedInt32Array([a])
	seen[a] = 1
	var n := 0
	while n < todo.size():
		var b := todo[n]
		n += 1
		var i := b / NC
		var j := b % NC
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var x: int = i + o.x
			var y: int = j + o.y
			if x < 0 or y < 0 or x >= NS or y >= NC:
				continue
			var k := x * NC + y
			if seen[k] == 0 and _room(k) and _between(b, k):
				seen[k] = 1
				came[k] = b
				todo.append(k)
	return seen


func _tell(p: Dictionary) -> void:
	var k := (roundi(float(p.s) + float(p.fs) * (float(p.d) * 0.5 + 1.2)) - S0) * NC + roundi(float(p.c) + float(p.fc) * (float(p.d) * 0.5 + 1.2)) - C0
	var way := []
	while came.has(k):
		k = came[k]
		way.append("%d,%d" % [S0 + k / NC, C0 + k % NC])
	way.reverse()
	print("a way in to %s: " % p.id, " ".join(way.filter(func(_v: String) -> bool: return way.find(_v) % 6 == 0)))


func _room(k: int) -> bool:
	if free[k] == 0:
		free[k] = 1 if _stands(_xz_of(k)) else 2
	return free[k] == 1


## thin plate can stand between two cells and touch neither: halfway is asked too
func _between(a: int, b: int) -> bool:
	return _stands((_xz_of(a) + _xz_of(b)) * 0.5)


func _xz_of(k: int) -> Vector2:
	return s._xz(S0 + k / NC, C0 + k % NC)


func _stands(w: Vector2) -> bool:
	q.transform = Transform3D(Basis.IDENTITY, Vector3(w.x, s.height(w.x, w.y) + 1.15, w.y))         # from 0.42 m up: a sill or a slope is no wall
	return sp.intersect_shape(q, 1).is_empty()


func _missed(seen: PackedByteArray, doors: Array) -> Array:
	var out := []
	for p: Dictionary in doors:
		var at := Vector2(float(p.s) + float(p.fs) * (float(p.d) * 0.5 + 1.2) - S0, float(p.c) + float(p.fc) * (float(p.d) * 0.5 + 1.2) - C0)
		var hit := false
		for i in range(-2, 3):                                                  # round the porch, which may stand out past the piece's own depth
			for j in range(-2, 3):
				hit = hit or seen[(roundi(at.x) + i) * NC + roundi(at.y) + j] == 1
		if not hit:
			out.append(p.id)
	return out


## from the road through the gate, down Gate Street, up three flights and along the third step to its furthest home
func _walk(d: RefCounted, plan: Dictionary) -> bool:
	var far: Dictionary = {}
	for p: Dictionary in plan.pieces:
		if int(p.get("step", 0)) == 3 and (far.is_empty() or absf(_q(p)) > absf(_q(far))):
			far = p
	var pts := []
	for l: Dictionary in plan.streets:
		if l.id == "dl-gate":
			for v: Array in l.line:
				pts.append(Vector2(v[0], v[1]))
	for k in 4:
		pts.append(d.cap_at(0.0, k * 27.0 + 3.4))
	for k in range(1, 9):
		pts.append(d.cap_at(_q(far) * k / 8.0, 3 * 27.0 + 3.4))
	s.walk(pts[0].x, pts[0].y, pts[1].x, pts[1].y)
	await process_frame
	var f: CharacterBody3D = s._foot
	var go := PackedVector2Array()
	for v: Vector2 in pts:
		go.append(s._xz(v.x, v.y))
	var all := go.size()
	f.go = go.duplicate()
	var n := 0
	while not f.go.is_empty() and f.stuck < 120 and n < 20000:
		n += 1
		await physics_frame
	var up: float = f.position.y - s._base
	print("walker: %d of %d points, %d s, %.1f m up at %s%s" % [all - f.go.size(), all, n / 60, up, far.id, "" if f.go.is_empty() else ", STUCK at s %.1f c %.1f" % [Vector2(f.position.x, f.position.z).dot(s._ax), Vector2(f.position.x, f.position.z).dot(s._side)]])
	var there: bool = f.go.is_empty() and absf(up - d.step_y(3) + s._base) < 0.6
	var through := []                                                           # and nobody walks through the tube's side
	for u in [-210.0, -150.0, -90.0, -50.0, 60.0, 130.0, 200.0, 280.0]:
		for side in [-1.0, 1.0]:
			var a: Vector2 = d.tube_at(u, side * 27.0 - 6.0)
			var b: Vector2 = d.tube_at(u, side * 27.0 + 6.0)
			f.start(s, s._xz(a.x, a.y), s._xz(b.x - a.x, b.y - a.y))
			d.collide.near(f.position)
			f.stuck = 0
			f.go = PackedVector2Array([s._xz(b.x, b.y)])
			for k in 240:
				if f.go.is_empty() or f.stuck > 20:
					break
				await physics_frame
			if f.go.is_empty():
				through.append([u, side])
	print("walked through the plating at: %s" % [through])
	return there and through.is_empty()


func _q(p: Dictionary) -> float:
	return (float(String(p.id).get_slice("-", 3)) - 35.0) * 10.0
