extends RefCounted
## Darling, the scrap town and the hub of the basin (openworld/kyrene-fall/PLAN-DARLING.md): draws darling.json and adds no building of its own.
## The records come from openworld/kyrene-fall/tools/darling.js; the pieces from the abyss-salvage kit's pack (its swamp_* and ysc_* pieces):
##   python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3
## `s` is metres along Kyrene's slide, `c` across it. The two wrecks' seats are the plan's: tube_at and cap_at are darling.js's tubeAt and capAt.

const Collide := preload("res://kyrene_fall/kf_collide.gd")
const Dress := preload("res://kyrene_fall/kf_dress.gd")
const Rooms := preload("res://kyrene_fall/kf_rooms.gd")
const People := preload("res://kyrene_fall/kf_people.gd")
const PACKS := "res://data/kits"
const KIT := "abyss-salvage"
const TREAD := 27.0
const RISE := 9.5

static var _plan := {}

var h: Node3D                               # kf_sites
var sh: RefCounted
var heaps := []                             # [shape, Transform3D]
var _yard_heaps := 0                        # the first of them, the big ones, are solid
var collide := Collide.new()
var dress := Dress.new()
var rooms := Rooms.new()
var people: Node3D                          # kf_people.gd


static func plan() -> Dictionary:
	if _plan.is_empty():
		_plan = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/darling.json"))
	return _plan


const PATCH := [-680.0, 160.0, -480.0, 760.0]                                   # the town's own solid ground, along and across; kf_field.gd's tiles carry on past it


## u metres along the sun tube from the gate, `off` metres off its axis toward the town
static func tube_at(u: float, off: float) -> Vector2:
	var t: Dictionary = plan().tube
	var a := deg_to_rad(float(t.ang))
	var n := off + 9.0 * smoothstep(-20.0, 20.0, u) - 40.0 * smoothstep(340.0, 400.0, u)
	return Vector2(float(t.s) + u * sin(a) + n * cos(a), float(t.c) + u * cos(a) - n * sin(a))


## q metres along the end cap's first step, `up` metres behind its lip
static func cap_at(q: float, up: float) -> Vector2:
	var t: Dictionary = plan().cap
	var a := deg_to_rad(float(t.ang))
	var arc := float(t.arc)
	var m := (arc + up) * cos(q / arc) - arc
	var n := (arc + up) * sin(q / arc)
	return Vector2(float(t.s) + m * cos(a) - n * sin(a), float(t.c) + m * sin(a) + n * cos(a))


## is there a building or a street within `r` metres of (s, c)
static func taken(s: float, c: float, r: float) -> bool:
	for p: Dictionary in plan().pieces + plan().stalls + plan().goods + plan().carts:
		var d := Vector2(s - float(p.s), c - float(p.c))
		if absf(d.x * float(p.fc) - d.y * float(p.fs)) < float(p.w) * 0.5 + r and absf(d.x * float(p.fs) + d.y * float(p.fc)) < float(p.d) * 0.5 + r:
			return true
	for l: Dictionary in plan().streets:
		for i in (l.line as Array).size() - 1:
			var a := Vector2(l.line[i][0], l.line[i][1])
			var b := Vector2(l.line[i + 1][0], l.line[i + 1][1])
			if Vector2(s, c).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(s, c), a, b)) < float(l.w) * 0.5 + r:
				return true
	return false


func build(host: Node3D, shell: RefCounted, pos: Callable, g: Dictionary) -> void:
	h = host
	sh = shell
	_steps(pos, g)
	_streets()
	_plating()
	_skirt(g)
	_gangways()
	_yard()
	_yards()
	dress.build(self.h, self, sh)
	_pieces()


## a step's plate, metres up in the scene
func step_y(k: int) -> float:
	return h._base + 1.5 + k * RISE


## the tube's holes, plated from inside: lapped sheets on posts down both walls of the market hall, and a return at each end to the shell, so the
## gates are the only way in. What of the old hull is whole stands in front of them.
func _plating() -> void:
	for side in [-1.0, 1.0]:
		for run in [[-268.0, -30.0 if side < 0.0 else -23.0], [30.0 if side < 0.0 else 23.0, 322.0]]:
			var n := int((run[1] - run[0]) / 4.6)
			var du: float = (run[1] - run[0]) / n
			for i in n:
				var u: float = run[0] + i * du
				var off: float = side * (27.7 + 0.16 * (i % 2))
				var tall: float = 5.5 + 3.5 * h._r(i, int(side * 2.0 + run[0]), "plate")
				_sheet(tube_at(u - 0.25, off), tube_at(u + du + 0.25, off), tall, side * 0.10)
				if h._r(i, int(side * 2.0 + run[0]), "patch") < 0.4:                # a second sheet over the first
					_sheet(tube_at(u + 0.8, off - side * 0.12), tube_at(u + 3.4, off - side * 0.12), tall * 0.55, side * 0.10)
				var p := tube_at(u, off - side * 0.2)
				sh.beam(h._p(p.x, p.y, 0.0) + Vector3(0, _on(p).y - h._base - 0.6, 0), h._p(p.x, p.y, 0.0) + Vector3(0, _on(p).y - h._base + tall + 0.5, 0), 0.26)
			for e in run:
				if side < 0.0 or absf(e) > 100.0:
					_sheet(tube_at(e, side * 27.4), tube_at(e + (0.0 if absf(e) > 100.0 else signf(e) * 2.2), side * 32.6), 6.5, 0.0)


func _sheet(a: Vector2, b: Vector2, tall: float, lean: float) -> void:
	var o: Vector2 = tube_at(0.0, 1.0) - tube_at(0.0, 0.0)
	var up: Vector2 = h._xz(o.x, o.y) * lean * tall
	var p := _on(a)
	var q := _on(b)
	var t := Vector3(up.x, tall, up.y)
	sh.quad(p - Vector3(0, 0.7, 0), q - Vector3(0, 0.7, 0), q + t * 0.96, p + t)


## plate under the first step's lip, so nobody walks in beneath the end cap; higher where the step itself is gone
func _skirt(g: Dictionary) -> void:
	for i in 70:
		var q := -350.0 + i * 10.0
		var here := whole(g, 0, clampi(int(roundf((q + 5.0) / 10.0)) + 35, 1, 68))
		var a := cap_at(q - 0.2, 0.3)
		var b := cap_at(q + 10.2, 0.3)
		var y: float = h._base + (1.45 if here else 3.6 + h._r(i, 0, "skirt"))
		var p := _on(a)
		var w := _on(b)
		sh.quad(p - Vector3(0, 0.7, 0), w - Vector3(0, 0.7, 0), Vector3(w.x, y, w.z), Vector3(p.x, y, p.z))


## plank ways over the plate: up the middle from flight to flight, and along each step past its homes, bridging what has rusted out
func _gangways() -> void:
	for k in 9:
		_way(func(t: float) -> Vector2: return cap_at(0.0, k * TREAD - 0.3 + t), TREAD - 12.0, k, 6.0)
	for k in range(1, 4):
		var far := [0.0, 0.0]
		for p: Dictionary in plan().pieces:
			if int(p.get("step", -1)) == k:
				var q := (float(String(p.id).get_slice("-", 3)) - 35.0) * 10.0
				far[0] = minf(far[0], q)
				far[1] = maxf(far[1], q)
		for e: float in far:
			_way(func(t: float) -> Vector2: return cap_at(signf(e) * t, k * TREAD + 3.4), absf(e) + 4.0, k, 2.6)


func _way(line: Callable, long: float, k: int, wide: float) -> void:
	var n := maxi(1, int(long / 5.0))
	for i in n:
		var a: Vector2 = line.call(long * i / n)
		var b: Vector2 = line.call(long * (i + 1) / n + 0.2)
		var y: float = 1.5 + k * RISE
		sh.beam(h._p(a.x, a.y, y), h._p(b.x, b.y, y), wide, Color(0, 0.15, 0), 0.16)


## the steps that kept their plate, for the planner: it puts homes only on these
static func whole(g: Dictionary, k: int, j: int) -> bool:
	for d in range(-1, 2):
		if not (g.up.has((k * 4) * g.w + j + d) and g.up.has((k * 4 + 2) * g.w + j + d)):
			return false
	return true


func _low(s: float, c: float, r: float) -> float:
	var y := INF
	for k in 4:
		var w: Vector2 = h._xz(s + (r if k < 2 else -r), c + (r if k % 2 == 0 else -r))
		y = minf(y, h.height(w.x, w.y))
	return y


## the end cap's steps: fields above the homes, the great stair up the middle
func _steps(pos: Callable, g: Dictionary) -> void:
	var green := []
	var cells := []
	for k in 13:
		for j in range(3, 68):
			if not whole(g, k, j):
				continue
			cells.append([k, j])
			if k > 3 and absi(j - 35) >= 2 and h._r(k, j / 4, "fallow") < 0.8:
				green.append([pos.call(k * 4, j), pos.call(k * 4 + 3, j), pos.call(k * 4, j + 1), pos.call(k * 4 + 3, j + 1), h._r(k, j / 4, "crop")])
	if OS.get_cmdline_user_args().has("--kf-dump-steps"):
		var f := FileAccess.open("res://kyrene_fall/darling-steps.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"note": "the end cap's whole plates as [step, column]: kf_sites.gd --kf-dump-steps; read by tools/darling.js", "cells": cells}) + "\n")
	_fields(green)
	for k in range(0, 9):                                                       # the great stair: 24 treads a riser, cut into the step below
		if not g.up.has(k * 4 * g.w + 35):
			break
		for t in 24:
			var y := k * RISE + 1.5 + RISE * (t + 1) / 24.0
			_tread((k + 1) * TREAD - 13.0 + 0.54 * t, y - 0.2, 0.4)
	for t in 8:                                                                 # and up onto the first step from the town
		_tread(-5.0 + 0.6 * t, 1.5 * (t + 1) / 8.0 - 0.6, 1.2)


func _tread(up: float, y: float, thick: float) -> void:
	var a := cap_at(0.0, up)
	var b := cap_at(0.0, up + 0.65)
	sh.beam(h._p(a.x, a.y, y), h._p(b.x, b.y, y), 6.0, Color(0, 0.2, 0), thick)


## trodden ground: a strip that fades out at its edges, following the land
func _streets() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Dictionary in plan().streets:
		var c := Curve2D.new()
		for q: Array in l.line:
			c.add_point(Vector2(q[0], q[1]))
		_path(st, c, float(l.w), [0.0, 0.62, 0.75, 0.62, 0.0], 0.0)
		for e in [-1.0, 1.0]:                                                   # the wheel ruts
			_path(st, c, 0.62, [0.0, 0.42, 0.5, 0.42, 0.0], e * 0.95)
	var m: Dictionary = plan().market
	var rings := []
	for i in 49:
		var row := []
		for r in [0.0, 0.5, 0.85, 1.1]:
			row.append(_on(Vector2(m.s, m.c) + Vector2.from_angle(TAU * i / 48.0) * float(m.r) * r))
		rings.append(row)
	_strip(st, rings, [0.75, 0.75, 0.6, 0.0])
	for l: Array in plan().lanes:                                               # the lanes between the rows, trodden less
		var c := Curve2D.new()
		for q: Array in l:
			c.add_point(Vector2(q[0], q[1]))
		_path(st, c, 4.2, [0.0, 0.40, 0.48, 0.40, 0.0], 0.0)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	o.material_override = mat
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h._piece.add_child(o)


func _path(st: SurfaceTool, c: Curve2D, wide: float, alpha: Array, off: float) -> void:
	var rows := []
	var long := c.get_baked_length()
	var n := int(long / 4.0)
	for i in n + 1:
		var p := c.sample_baked(long * i / n)
		var f := (c.sample_baked(minf(long, long * i / n + 3.0)) - c.sample_baked(maxf(0.0, long * i / n - 3.0))).normalized()
		var row := []
		for e in [-0.75, -0.4, 0.0, 0.4, 0.75]:
			row.append(_on(p + Vector2(-f.y, f.x) * (off + wide * (e + 0.05 * sin(i * 0.9 + e * 5.0)))) + Vector3(0, 0.03 if off != 0.0 else 0.0, 0))
		rows.append(row)
	_strip(st, rows, alpha)


func _on(q: Vector2) -> Vector3:
	var w: Vector2 = h._xz(q.x, q.y)
	return Vector3(w.x, h.height(w.x, w.y) + 0.07, w.y)


func _strip(st: SurfaceTool, rows: Array, alpha: Array) -> void:
	for i in rows.size() - 1:
		for j in alpha.size() - 1:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				st.set_color(Color(0.20, 0.135, 0.085, alpha[j + q[1]]))
				st.set_normal(Vector3.UP)
				st.add_vertex(rows[i + q[0]][j + q[1]])


func _fields(rows: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rows:
		for t in 11:                                                            # crop rows 1 m wide along the step
			var a: Vector3 = r[0].lerp(r[1], 0.08 + 0.076 * t)
			var b: Vector3 = r[2].lerp(r[3], 0.08 + 0.076 * t)
			var f: Vector3 = (r[1] - r[0]).normalized() * 0.75
			var up := Vector3(0, 0.35 + 0.5 * r[4], 0)
			st.set_color(Color(0.045, 0.075, 0.022).lerp(Color(0.17, 0.14, 0.045), r[4]))
			for q in [[a - f, a + up, b + up, b - f], [a + up, a + f, b + f, b + up]]:
				st.set_normal((Vector3.UP + (q[0] - q[1]).normalized() * 0.4).normalized())
				for k in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(q[k])
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	m.material_override = mat
	h._piece.add_child(m)


## the plan's yard fences and lean-tos, in hull plate
func _yards() -> void:
	for e: Dictionary in plan().fences:
		var a: Vector2 = h._xz(e.a[0], e.a[1])
		var b: Vector2 = h._xz(e.b[0], e.b[1])
		var ya: float = h.height(a.x, a.y)
		var yb: float = h.height(b.x, b.y)
		var t := float(e.h)
		sh.quad(Vector3(a.x, ya - 0.4, a.y), Vector3(b.x, yb - 0.4, b.y), Vector3(b.x, yb + t * 0.9, b.y), Vector3(a.x, ya + t, a.y))
	for p: Dictionary in plan().sheds:
		var w: Vector2 = h._xz(p.s, p.c)
		var f: Vector2 = h._xz(p.fs, p.fc)
		var y: float = h.height(w.x, w.y)
		if p.has("step"):
			y = h._base + 1.5 + float(p.step) * RISE
		var o := Vector3(w.x, y, w.y)
		var z := Vector3(f.x, 0, f.y) * float(p.d) * 0.5
		var x := Vector3(f.y, 0, -f.x) * float(p.w) * 0.5
		var up := Vector3(0, 2.7, 0)
		var lo := Vector3(0, 2.05, 0)
		sh.quad(o - x * 1.06 - z + up, o + x * 1.06 - z + up, o + x * 1.06 + z * 1.15 + lo, o - x * 1.06 + z * 1.15 + lo)   # the roof falls away from the house
		for s in [-1.0, 1.0]:
			sh.quad(o + x * s - z - lo * 0.2, o + x * s + z - lo * 0.2, o + x * s + z + lo, o + x * s - z + up)
		sh.quad(o - x + z - lo * 0.2, o + x * 0.1 + z - lo * 0.2, o + x * 0.1 + z + lo, o - x + z + lo)                   # half a front; the rest is the way in


## scraps blown and thrown against the fences and lean-tos
func _scraps() -> void:
	var i := 0
	for e: Dictionary in plan().fences:
		for k in 3:
			i += 1
			var q := Vector2(e.a[0], e.a[1]).lerp(Vector2(e.b[0], e.b[1]), h._r(i, 0, "scrap"))
			var w: Vector2 = h._xz(q.x + 0.5 * h._r(i, 1, "scrap") - 0.25, q.y + 0.5 * h._r(i, 2, "scrap") - 0.25)
			var d: float = 0.4 + 1.1 * pow(h._r(i, 3, "scrap"), 2.0)
			heaps.append([[13, 8, 12, 7][i % 4], Transform3D(Basis(Vector3.UP, TAU * h._r(i, 4, "scrap")).scaled(Vector3.ONE * d / 100.0), Vector3(w.x, h.height(w.x, w.y), w.y))])


## draw what is only drawn near the eye. True while there is more to come
func near(eye: Vector3) -> bool:
	var was := rooms.live()
	return rooms.near(eye) != was


## get the town ready to be walked: call each frame until it says true (the kit's boxes are worked out on worker threads)
var _solid := false
func solid() -> bool:
	if not _solid:
		_solid = true
		var f := PackedVector3Array()
		var by := {}
		for q in heaps.slice(0, _yard_heaps):
			if not by.has(q[0]):
				by[q[0]] = h._shapes[q[0]].get_faces()
			for v: Vector3 in by[q[0]]:
				f.append(q[1] * v)
		collide.ground(PATCH[0], PATCH[1], PATCH[2], PATCH[3], dress.solids, f)
	return collide.ready()


## the breakers' yard: the plan's heaps, and two shear-leg cranes standing over the biggest
func _yard() -> void:
	var by := (plan().heaps as Array).duplicate()
	by.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.r > b.r)
	for i in by.size():
		_heap(by[i].s, by[i].c, float(by[i].r) * 1.7, i)
	_yard_heaps = heaps.size()
	_scraps()
	for k in 2:
		var s: float = by[k * 2].s
		var c: float = by[k * 2].c
		var top: Vector3 = h._p(s, c, 34.0)
		for q in [Vector2(-9, -8), Vector2(9, -8), Vector2(0, 15)]:
			var f: Vector2 = h._xz(s + q.x, c + q.y)
			sh.beam(Vector3(f.x, h.height(f.x, f.y) - 0.5, f.y), top, 0.9)
		sh.beam(top, top - Vector3(0, 17.0, 0), 0.15)
		sh.beam(top - Vector3(3.0, 18.0, 0), top - Vector3(-3.0, 17.0, 0), 2.6)


func _heap(s: float, c: float, d: float, i: int) -> void:
	var w: Vector2 = h._xz(s, c)
	for k in 7:                                                                 # a heap is seven sheets and frames thrown on one another
		var o := w + Vector2.from_angle(TAU * k / 6.0) * d * (0.0 if k == 6 else 0.36)
		var b := Basis.from_euler(Vector3(0.5 * (h._r(i, k, "hx") - 0.5), TAU * h._r(i, k, "hy"), 0.5 * (h._r(i, k, "hz") - 0.5))).scaled(Vector3.ONE * d / 100.0)
		heaps.append([[13, 8, 13, 12, 7, 13, 12][(i + k) % 7], Transform3D(b, Vector3(o.x, h.height(o.x, o.y), o.y))])


func _pieces() -> void:
	for k in range(7, 14):
		h._many(h._shapes[k], heaps.filter(func(q: Array) -> bool: return q[0] == k).map(func(q: Array) -> Transform3D: return q[1]), h._piece)
	var city := KratorMultikitCity.new(PACKS, KIT)
	city.enable_lighting = false
	if not FileAccess.file_exists(PACKS + "/" + KIT + ".glb"):
		push_warning("Darling: no %s pack, so its buildings are not drawn; run python3 tools/kit_pack.py --export-glb %s --variants 3" % [KIT, KIT])
		return
	rooms.open(city, KIT, plan().pieces)
	var lots := []
	var live := 0
	var lifted := 0.0
	for p: Dictionary in plan().pieces:
		var s := float(p.s)
		var c := float(p.c)
		var w: Vector2 = h._xz(s, c)
		var f: Vector2 = h._xz(float(p.fs), float(p.fc))
		var y: float = _low(s, c, minf(float(p.w), float(p.d)) * 0.4)
		if p.has("step"):
			y = h._base + 1.5 + float(p.step) * RISE - 0.1
		live += int(p.live)
		var r := Rooms.room_of(p)
		if not r.is_empty():
			var up := rooms.lift(h, r, w.x, y, w.y, atan2(f.x, f.y))
			lifted = maxf(lifted, up)
			y += up
			rooms.add(h, p, w.x, y, w.y, atan2(f.x, f.y))
		lots.append({"id": p.id, "key": p.key, "v": int(p.v), "kit": KIT, "x": w.x, "y": y, "z": w.y, "ry": atan2(f.x, f.y)})
	h._piece.add_child(city.build_plan({"lots": lots}, {}))
	collide.setup(h, city, lots)
	people = People.new()
	h._piece.add_child(people)
	people.setup(h, rooms)
	if not KratorHamletRooms.prepare():
		push_warning("Darling: no catalog-props pack, so its rooms are empty: git lfs pull --include=\"godot/data/vehicles/catalog-props*.glb\"")
	print("Darling: %d pieces, %d rooms, %d people; a piece raised %.2f m at most" % [lots.size(), rooms.lots.size(), live, lifted])
