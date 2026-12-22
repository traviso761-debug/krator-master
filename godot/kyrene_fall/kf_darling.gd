extends RefCounted
## Darling, the scrap town and the hub of the basin (openworld/kyrene-fall/PLAN-DARLING.md): draws darling.json and adds no building of its own.
## The records come from openworld/kyrene-fall/tools/darling.js; the pieces from the abyss-salvage kit's pack (its swamp_* and ysc_* pieces):
##   python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3
## `s` is metres along Kyrene's slide, `c` across it. The two wrecks' seats are the plan's: tube_at and cap_at are darling.js's tubeAt and capAt.

const PACKS := "res://data/kits"
const KIT := "abyss-salvage"
const TREAD := 27.0
const RISE := 9.5

static var _plan := {}

var h: Node3D                               # kf_sites
var sh: RefCounted
var heaps := []


static func plan() -> Dictionary:
	if _plan.is_empty():
		_plan = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/darling.json"))
	return _plan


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
	for p: Dictionary in plan().pieces:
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
	_market()
	_yard()
	_yards()
	_pieces()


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
		var n := int(c.get_baked_length() / 4.0)
		var rows := []
		for i in n + 1:
			var p := c.sample_baked(c.get_baked_length() * i / n)
			var f := (c.sample_baked(minf(c.get_baked_length(), c.get_baked_length() * i / n + 3.0)) - c.sample_baked(maxf(0.0, c.get_baked_length() * i / n - 3.0))).normalized()
			var row := []
			for e in [-0.75, -0.4, 0.0, 0.4, 0.75]:
				row.append(_on(p + Vector2(-f.y, f.x) * float(l.w) * (e + 0.05 * sin(i * 0.9 + e * 5.0))))
			rows.append(row)
		_strip(st, rows, [0.0, 0.62, 0.75, 0.62, 0.0])
	var m: Dictionary = plan().market
	var rings := []
	for i in 49:
		var row := []
		for r in [0.0, 0.5, 0.85, 1.1]:
			row.append(_on(Vector2(m.s, m.c) + Vector2.from_angle(TAU * i / 48.0) * float(m.r) * r))
		rings.append(row)
	_strip(st, rings, [0.75, 0.75, 0.6, 0.0])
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


## stalls under sheets of hull, in rings round the open middle of the market, clear of the streets
func _market() -> void:
	var m: Dictionary = plan().market
	for i in 48:
		var r := 13.0 + 6.5 * (i % 4)
		var a: float = TAU * (i / 4) / 11.5 + 0.5 * h._r(i, 1, "st") + (i % 4) * 0.27
		var p := Vector2(m.s, m.c) + Vector2.from_angle(a) * r
		if not taken(p.x, p.y, 3.0):
			_stall(p.x, p.y, _low(p.x, p.y, 1.0), i)
			var y := _low(p.x, p.y, 1.0)                                        # a bench of cut plate, and what the finder brought in under it
			sh.beam(h._p(p.x - 1.1, p.y - 1.3, y - h._base + 0.5), h._p(p.x - 1.1, p.y + 1.3, y - h._base + 0.5), 0.8, Color(0, 0.1, 0), 0.9)
			_heap(p.x + 1.0, p.y, 1.5 + 1.1 * h._r(i, 9, "st"), 40 + i)


func _stall(s: float, c: float, y: float, i: int) -> void:
	var w: float = 2.0 + h._r(i, 3, "st")
	for k in 4:
		var p: Vector2 = h._xz(s + (w if k < 2 else -w), c + (w if k % 2 == 0 else -w))
		sh.beam(Vector3(p.x, y - 0.4, p.y), Vector3(p.x, y + (2.9 if k < 2 else 2.3), p.y), 0.14)
	var q: Array[Vector3] = []
	for k in [0, 1, 3, 2]:
		var p: Vector2 = h._xz(s + (w + 0.4 if k < 2 else -w - 0.4), c + (w + 0.4 if k % 2 == 0 else -w - 0.4))
		q.append(Vector3(p.x, y + (2.95 if k < 2 else 2.3), p.y))
	sh.quad(q[0], q[1], q[2], q[3], Color(0, 0.3 * h._r(i, 4, "st"), 0))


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


## the breakers' yard: the plan's heaps, and two shear-leg cranes standing over the biggest
func _yard() -> void:
	var by := (plan().heaps as Array).duplicate()
	by.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.r > b.r)
	for i in by.size():
		_heap(by[i].s, by[i].c, float(by[i].r) * 1.7, i)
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
	var lots := []
	var live := 0
	for p: Dictionary in plan().pieces:
		var s := float(p.s)
		var c := float(p.c)
		var w: Vector2 = h._xz(s, c)
		var f: Vector2 = h._xz(float(p.fs), float(p.fc))
		var y: float = _low(s, c, minf(float(p.w), float(p.d)) * 0.4)
		if p.has("step"):
			y = h._base + 1.5 + float(p.step) * RISE - 0.1
		live += int(p.live)
		lots.append({"id": p.id, "key": p.key, "v": int(p.v), "kit": KIT, "x": w.x, "y": y, "z": w.y, "ry": atan2(f.x, f.y)})
	h._piece.add_child(city.build_plan({"lots": lots}, {}))
	print("Darling: %d pieces, %d people" % [lots.size(), live])
