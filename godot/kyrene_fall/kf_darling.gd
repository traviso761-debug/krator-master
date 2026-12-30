extends RefCounted
## Darling, the scrap town and the hub of the basin (openworld/kyrene-fall/PLAN-DARLING.md): draws darling.json and adds no building of its own.
## The records come from openworld/kyrene-fall/tools/darling.js; the pieces from the abyss-salvage kit's pack (its swamp_* and ysc_* pieces):
##   python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3
## `s` is metres along Kyrene's slide, `c` across it. The two wrecks' seats are the plan's: tube_at and cap_at are darling.js's tubeAt and capAt.

const Collide := preload("res://kyrene_fall/kf_collide.gd")
const Dress := preload("res://kyrene_fall/kf_dress.gd")
const Rooms := preload("res://kyrene_fall/kf_rooms.gd")
const People := preload("res://kyrene_fall/kf_people.gd")
const DarlingSim := preload("res://kyrene_fall/kf_darling_sim.gd")
const SimCrowd := preload("res://krator/sim_crowd.gd")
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
var sim: Node3D = null                      # kf_darling_sim.gd (KTown* embodied open-world sim)
var sim_crowd: Node3D = null
var _sim_pending: Node3D = null
var _sim_steps: Array = []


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
	if not OS.get_cmdline_user_args().has("--no-hulk-irrigation"):
		_irrigation(pos, g)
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


static func _crop_card_mesh(card: String, fallback_tex: String, ht: float, wd: float, tint: Color) -> ArrayMesh:
	var m := StandardMaterial3D.new()
	var img := Image.new()
	var root_dir := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var path := root_dir + "/core/materials/library/" + card + "/albedo.png"
	if img.load(path) == OK:
		img.resize(256, 256, Image.INTERPOLATE_BILINEAR)
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.albedo_color = tint
	elif ResourceLoader.exists(fallback_tex):
		m.albedo_texture = load(fallback_tex)
		m.albedo_color = tint
	else:
		m.albedo_color = Color(0.32, 0.46, 0.18) * tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	m.alpha_hash_scale = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.86
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	for a: float in [0.0, PI * 0.33, PI * 0.66]:
		var dx := Vector3(cos(a), 0.0, sin(a)) * wd * 0.5
		var p0 := -dx
		var p1 := dx
		verts.append_array([p0, p1, p1 + Vector3.UP * ht, p0, p1 + Vector3.UP * ht, p0 + Vector3.UP * ht])
		for _ni in 6:
			norms.append(Vector3.UP)
		uvs.append_array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(0, m)
	return mesh


static func _add_box_st(st: SurfaceTool, c: Vector3, sz: Vector3, basis: Basis, col: Color) -> void:
	var hx := basis.x * (sz.x * 0.5)
	var hy := basis.y * (sz.y * 0.5)
	var hz := basis.z * (sz.z * 0.5)
	var faces := [
		[c - hx - hy + hz, c + hx - hy + hz, c + hx + hy + hz, c - hx + hy + hz, basis.z],
		[c + hx - hy - hz, c - hx - hy - hz, c - hx + hy - hz, c + hx + hy - hz, -basis.z],
		[c + hx - hy + hz, c + hx - hy - hz, c + hx + hy - hz, c + hx + hy + hz, basis.x],
		[c - hx - hy - hz, c - hx - hy + hz, c - hx + hy + hz, c - hx + hy - hz, -basis.x],
		[c - hx + hy + hz, c + hx + hy + hz, c + hx + hy - hz, c - hx + hy - hz, basis.y],
		[c - hx - hy - hz, c + hx - hy - hz, c + hx - hy + hz, c - hx - hy + hz, -basis.y],
	]
	st.set_color(col)
	for f: Array in faces:
		st.set_normal(f[4])
		for idx: int in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(f[idx])


static func _add_tube_st(st: SurfaceTool, a: Vector3, b: Vector3, rad: float, segs: int, col: Color) -> void:
	var dir := b - a
	var L := dir.length()
	if L < 0.02:
		return
	var fwd := dir / L
	var ref := Vector3.UP if absf(fwd.y) < 0.92 else Vector3.RIGHT
	var rx := ref.cross(fwd).normalized()
	var ry := fwd.cross(rx).normalized()
	st.set_color(col)
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var n0 := rx * cos(a0) + ry * sin(a0)
		var n1 := rx * cos(a1) + ry * sin(a1)
		var p00 := a + n0 * rad
		var p10 := a + n1 * rad
		var p11 := b + n1 * rad
		var p01 := b + n0 * rad
		var nm := (n0 + n1).normalized()
		st.set_normal(nm)
		for v: Vector3 in [p00, p10, p11, p00, p11, p01]:
			st.add_vertex(v)


static func _add_cyl_st(st: SurfaceTool, base: Vector3, r_bot: float, r_top: float, ht: float, segs: int, col: Color, cap_top := true) -> void:
	st.set_color(col)
	var top := base + Vector3.UP * ht
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var p00 := base + d0 * r_bot
		var p10 := base + d1 * r_bot
		var p11 := top + d1 * r_top
		var p01 := top + d0 * r_top
		st.set_normal(((d0 + d1) * 0.5 + Vector3.UP * ((r_bot - r_top) / maxf(ht, 0.1))).normalized())
		for v: Vector3 in [p00, p10, p11, p00, p11, p01]:
			st.add_vertex(v)
		if cap_top and r_top > 0.02:
			st.set_normal(Vector3.UP)
			st.add_vertex(top)
			st.add_vertex(p11)
			st.add_vertex(p01)


func _fields(rows: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var water_st := SurfaceTool.new()
	water_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plant_xfs: Array = [[], [], [], []]     # 0 grainhead, 1 yam/sweet-potato, 2 bean, 3 greens
	var ci := 0
	for r: Array in rows:
		ci += 1
		var cval := float(r[4])
		var kind := 0 if cval >= 0.58 else (1 if cval >= 0.30 else (2 if cval >= 0.14 else 3))
		var fwd_dir: Vector3 = (r[1] - r[0]).normalized()
		var lat_dir: Vector3 = (r[2] - r[0]).normalized()
		var b_cell := Basis(lat_dir, Vector3.UP, fwd_dir)
		# Salvaged rusted-steel retaining planter curb along the terrace step's front & back edges so irrigated soil holds on the hull plate
		var front_mid: Vector3 = (r[0] as Vector3).lerp(r[2] as Vector3, 0.5).lerp((r[1] as Vector3).lerp(r[3] as Vector3, 0.5), 0.045)
		var cell_w := maxf(2.0, (r[0] as Vector3).distance_to(r[2] as Vector3))
		_add_box_st(st, front_mid + Vector3(0, 0.24, 0), Vector3(cell_w * 0.98, 0.48, 0.14), b_cell, Color(0.28, 0.14, 0.08))
		for t in 11:                                                            # tilled irrigated loam ridges + wet furrow rills + 3D crop plants
			var u_row := 0.08 + 0.076 * float(t)
			var a: Vector3 = r[0].lerp(r[1], u_row)
			var b: Vector3 = r[2].lerp(r[3], u_row)
			var f: Vector3 = fwd_dir * 0.68
			var up := Vector3(0, 0.30 + 0.14 * cval, 0)
			var soil_col := Color(0.085, 0.058, 0.036).lerp(Color(0.135, 0.095, 0.058), float(t % 2) * 0.5 + cval * 0.4)
			st.set_color(soil_col)
			for q in [[a - f, a + up, b + up, b - f], [a + up, a + f, b + f, b + up]]:
				st.set_normal((Vector3.UP + (q[0] - q[1]).normalized() * 0.38).normalized())
				for k in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(q[k])
			if t % 3 == 1:
				var wa := a - f * 0.85 + Vector3(0, 0.08, 0)
				var wb := b - f * 0.85 + Vector3(0, 0.08, 0)
				var wf := fwd_dir * 0.18
				water_st.set_color(Color(0.10, 0.30, 0.32, 0.88))
				water_st.set_normal(Vector3.UP)
				for wv: Vector3 in [wa - wf, wb - wf, wb + wf, wa - wf, wb + wf, wa + wf]:
					water_st.add_vertex(wv)
			if not OS.get_cmdline_user_args().has("--no-darling-crops"):
				var n_pl := maxi(6, int(roundf(a.distance_to(b) / 0.88)))
				for pi in n_pl:
					var h1 := fposmod(sin(float(ci * 131 + t * 37 + pi * 17)) * 43758.5453, 1.0)
					var h2 := fposmod(sin(float(ci * 73 + t * 53 + pi * 29)) * 29431.173, 1.0)
					var frac := (float(pi) + 0.2 + 0.6 * h1) / float(n_pl)
					var p_pos := a.lerp(b, frac) + up * 0.82 + fwd_dir * ((h2 - 0.5) * 0.24)
					var sc := 0.82 + 0.44 * h2
					var yaw := h1 * TAU
					(plant_xfs[kind] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, 0.80 + 0.48 * h1, sc)), p_pos))
	var m := MeshInstance3D.new()
	m.name = "DarlingFieldBeds"
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.96
	m.material_override = mat
	h._piece.add_child(m)

	var wm := MeshInstance3D.new()
	wm.name = "DarlingFieldRills"
	wm.mesh = water_st.commit()
	var wmat := StandardMaterial3D.new()
	wmat.vertex_color_use_as_albedo = true
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	wmat.roughness = 0.08
	wmat.metallic = 0.14
	wm.material_override = wmat
	wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h._piece.add_child(wm)

	if OS.get_cmdline_user_args().has("--no-darling-crops"):
		return
	var specs := [
		["DarlingCrop_Grain", "card.crop.grainhead", "res://data/biome-testbed/loom-chasms/cradle/tex/cropGrain.albedo.webp", 1.12, 0.86, Color(0.96, 0.88, 0.62)],
		["DarlingCrop_SweetPotato", "card.crop.yam", "res://data/biome-testbed/loom-chasms/cradle/tex/crop.sweet.albedo.webp", 0.66, 0.92, Color(0.84, 0.95, 0.72)],
		["DarlingCrop_Bean", "card.crop.bean", "res://data/biome-testbed/loom-chasms/cradle/tex/cropBean.albedo.webp", 0.88, 0.80, Color(0.86, 0.94, 0.74)],
		["DarlingCrop_Greens", "card.crop.greens", "res://data/biome-testbed/loom-chasms/cradle/tex/cropGreens.albedo.webp", 0.54, 0.78, Color(0.80, 0.96, 0.76)],
	]
	var crops_root := Node3D.new()
	crops_root.name = "DarlingCrops"
	h._piece.add_child(crops_root)
	for ki in specs.size():
		var xfs: Array = plant_xfs[ki]
		if xfs.is_empty():
			continue
		var sp: Array = specs[ki]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _crop_card_mesh(str(sp[1]), str(sp[2]), float(sp[3]), float(sp[4]), sp[5] as Color)
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = str(sp[0])
		mmi.multimesh = mm
		mmi.visibility_range_end = 480.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crops_root.add_child(mmi)


## Ancient, semi-functional atmospheric condenser towers, patched gravity downcomer mains, and lateral terrace irrigation flumes on the End-Cap Hulk
func _irrigation(pos: Callable, g: Dictionary) -> void:
	var st_metal := SurfaceTool.new()
	st_metal.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_water := SurfaceTool.new()
	st_water.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_glow := SurfaceTool.new()
	st_glow.begin(Mesh.PRIMITIVE_TRIANGLES)

	var col_anc := Color(0.56, 0.53, 0.47)      # weathered Ancient titanium-ceramic casing
	var col_dark := Color(0.18, 0.17, 0.16)     # corroded structural manifold steel
	var col_rust := Color(0.44, 0.21, 0.11)     # Yuni salvage rust plate & iron flumes
	var col_brass := Color(0.58, 0.43, 0.18)    # patched brass repair collars & valves
	var col_water := Color(0.09, 0.31, 0.34, 0.90)

	# 1. Three salvaged Ancient atmospheric dew/rain condenser towers seated on intact upper hulk steps (k = 8..11)
	var tower_targets := [23, 35, 47]
	var towers: Array = []
	for ti in tower_targets.size():
		var jt: int = tower_targets[ti]
		var found := Vector2i(-1, -1)
		for kk in range(11, 6, -1):
			for dj in [0, -1, 1, -2, 2, -3, 3, -4, 4]:
				var jj: int = clampi(jt + dj, 5, 65)
				if ti != 1 and absi(jj - 35) < 3:
					continue
				if whole(g, kk, jj):
					found = Vector2i(kk, jj)
					break
			if found.x >= 0:
				break
		if found.x < 0:
			continue
		var k_t := found.x
		var j_t := found.y
		var p00: Vector3 = pos.call(k_t * 4, j_t)
		var p10: Vector3 = pos.call(k_t * 4 + 3, j_t)
		var p01: Vector3 = pos.call(k_t * 4, j_t + 1)
		var p11: Vector3 = pos.call(k_t * 4 + 3, j_t + 1)
		var base := p00.lerp(p01, 0.5).lerp(p10.lerp(p11, 0.5), 0.62)
		var fwd := (p10 - p00).normalized()
		var lat := (p01 - p00).normalized()
		var b_loc := Basis(lat, Vector3.UP, fwd)
		towers.append({"base": base, "k": k_t, "j": j_t, "fwd": fwd, "lat": lat, "idx": ti})

		# Octagonal Ancient alloy manifold plinth & flooded settling catch-basin
		_add_cyl_st(st_metal, base - Vector3(0, 0.35, 0), 4.1, 3.85, 1.15, 8, col_dark)
		_add_cyl_st(st_metal, base + Vector3(0, 0.80, 0), 2.55, 2.35, 5.40, 12, col_anc)
		_add_cyl_st(st_metal, base + Vector3(0, 6.20, 0), 2.50, 1.15, 1.65, 12, col_rust if ti == 2 else col_anc)
		_add_cyl_st(st_metal, base + Vector3(0, 7.85, 0), 0.52, 0.36, 1.55, 8, col_brass)
		# Patched Yuni hull-plate repair bands & 8 radial angled dew-condenser collector vanes (1-2 bent/missing = semi-functional!)
		_add_cyl_st(st_metal, base + Vector3(0, 2.40, 0), 2.62, 2.62, 0.38, 12, col_brass, false)
		_add_cyl_st(st_metal, base + Vector3(0, 4.55, 0), 2.54, 2.54, 0.34, 12, col_rust, false)
		for vi in 8:
			if ti == 2 and vi == 3:
				continue    # torn-off condenser vane on the east hulk unit
			var ang := TAU * float(vi) / 8.0 + 0.2
			var rdir := Vector3(cos(ang), 0.0, sin(ang))
			var tilt := 0.26 if (ti == 0 and vi == 5) else 0.06
			var vb := Basis(rdir.cross(Vector3.UP).normalized(), Vector3.UP.rotated(rdir, tilt), rdir)
			var vc := base + rdir * 3.15 + Vector3(0, 3.75, 0)
			var vcol := col_rust if (vi + ti) % 3 == 0 else col_anc
			_add_box_st(st_metal, vc, Vector3(0.12, 4.65, 1.35), vb, vcol)
			_add_tube_st(st_metal, base + rdir * 2.4, base + rdir * 3.7 + Vector3(0, 1.2, 0), 0.09, 6, col_dark)
		# Active Ancient amber-teal condenser core slit on the 2 semi-functional towers (3rd unit runs passive rain-catch only)
		if ti != 2:
			for gi in 4:
				var ga := TAU * float(gi) / 4.0 + 0.39
				var gd := Vector3(cos(ga), 0.0, sin(ga))
				var gb := Basis(gd.cross(Vector3.UP).normalized(), Vector3.UP, gd)
				_add_box_st(st_glow, base + gd * 2.48 + Vector3(0, 3.55, 0), Vector3(0.32, 1.55, 0.08), gb, Color(0.32, 0.86, 0.78) if ti == 1 else Color(0.95, 0.64, 0.22))
		# Flooded stone/steel catch-trough in front of each condenser tower
		var c_trough := base - fwd * 4.45 + Vector3(0, 0.42, 0)
		_add_box_st(st_metal, c_trough - Vector3(0, 0.22, 0), Vector3(5.4, 0.56, 2.5), b_loc, col_dark)
		for wall_o: Array in [[Vector3(0, 0.2, -1.18), Vector3(5.4, 0.55, 0.16)], [Vector3(0, 0.2, 1.18), Vector3(5.4, 0.55, 0.16)],
				[Vector3(-2.62, 0.2, 0), Vector3(0.16, 0.55, 2.5)], [Vector3(2.62, 0.2, 0), Vector3(0.16, 0.55, 2.5)]]:
			_add_box_st(st_metal, c_trough + b_loc * (wall_o[0] as Vector3), wall_o[1] as Vector3, b_loc, col_rust)
		_add_box_st(st_water, c_trough + Vector3(0, 0.36, 0), Vector3(5.05, 0.08, 2.15), b_loc, col_water)

	# 2. Lateral open U-channel sheet-metal irrigation flumes & glistening water strips along cultivated steps k = 4..10
	var max_k := 10
	for tw: Dictionary in towers:
		max_k = maxi(max_k, int(tw["k"]))
	for k in range(4, mini(max_k + 1, 12)):
		var run_start := -1
		for j in range(4, 67):
			var ok_cell := whole(g, k, j) and absi(j - 35) >= 2
			if ok_cell and run_start < 0:
				run_start = j
			if (not ok_cell or j == 66) and run_start >= 0:
				var j_end := j if ok_cell and j == 66 else j - 1
				if j_end - run_start >= 1:
					for jj in range(run_start, j_end + 1):
						var a0: Vector3 = pos.call(k * 4 + 3, jj).lerp(pos.call(k * 4, jj), 0.10) + Vector3(0, 0.52, 0)
						var a1: Vector3 = pos.call(k * 4 + 3, jj + 1).lerp(pos.call(k * 4, jj + 1), 0.10) + Vector3(0, 0.52, 0)
						var seg := a1 - a0
						var slen := seg.length()
						if slen < 0.5:
							continue
						var lx := seg / slen
						var lz := lx.cross(Vector3.UP).normalized()
						var bf := Basis(lx, Vector3.UP, lz)
						var mid := (a0 + a1) * 0.5
						_add_box_st(st_metal, mid - Vector3(0, 0.12, 0), Vector3(slen + 0.08, 0.10, 0.74), bf, col_dark)
						_add_box_st(st_metal, mid + lz * 0.33 + Vector3(0, 0.06, 0), Vector3(slen + 0.08, 0.34, 0.08), bf, col_rust)
						_add_box_st(st_metal, mid - lz * 0.33 + Vector3(0, 0.06, 0), Vector3(slen + 0.08, 0.34, 0.08), bf, col_rust)
						_add_box_st(st_water, mid + Vector3(0, 0.14, 0), Vector3(slen + 0.04, 0.06, 0.56), bf, col_water)
						if jj % 2 == 0:
							_add_tube_st(st_metal, a0 - Vector3(0, 0.58, 0), a0, 0.08, 6, col_dark)
							# Sluice spout pouring into the terrace crop furrows
							var fwd_sp: Vector3 = ((pos.call(k * 4, jj) as Vector3) - (pos.call(k * 4 + 3, jj) as Vector3)).normalized()
							_add_tube_st(st_metal, mid, mid + fwd_sp * 0.95 - Vector3(0, 0.18, 0), 0.09, 6, col_brass)
				run_start = -1

	# 3. Dual patched Ancient gravity downcomer conduits flanking the Great Stair (q = +-18 m, high overhead trestles on k <= 3 -> town cisterns!)
	var cisterns: Array = []
	for p_c: Dictionary in plan().pieces:
		if str(p_c.get("key", "")) == "ysc_cistern":
			var wc: Vector2 = h._xz(float(p_c.s), float(p_c.c))
			cisterns.append(Vector3(wc.x, h.height(wc.x, wc.y) + 6.3, wc.y))
	for side_i in [-1, 1]:
		var q_off := float(side_i) * 18.0
		var prev_pt := Vector3.INF
		for k in range(mini(max_k, 10), -1, -1):
			# Elevated 3.2 m above step plate on steps 0..3 so walkers and flood checks pass cleanly beneath
			var clearance := 3.25 if k <= 3 else 1.05
			var a2 := cap_at(q_off, float(k) * TREAD + 22.5)
			var b2 := cap_at(q_off, float(k) * TREAD + 2.2)
			var pa: Vector3 = h._p(a2.x, a2.y, 1.5 + float(k) * RISE + clearance)
			var pb: Vector3 = h._p(b2.x, b2.y, 1.5 + float(k) * RISE + clearance - 0.35)
			if prev_pt != Vector3.INF:
				_add_tube_st(st_metal, prev_pt, pa, 0.28, 8, col_anc)
				_add_cyl_st(st_metal, (prev_pt + pa) * 0.5 - Vector3(0, 0.2, 0), 0.36, 0.36, 0.42, 8, col_brass)
			_add_tube_st(st_metal, pa, pb, 0.28, 8, col_rust if k % 3 == 1 else col_anc)
			# Trestle support leg at step riser back (clear of step 1..3 gangways at up = k*TREAD + 3.4!)
			var base_a: Vector3 = h._p(a2.x, a2.y, 1.5 + float(k) * RISE - 0.15)
			_add_tube_st(st_metal, base_a, pa, 0.11, 6, col_dark)
			# Connect step k >= 4 downcomer into that step's lateral flume header
			if k >= 4:
				var fl_a := cap_at(q_off + float(side_i) * 4.5, float(k) * TREAD + 23.5)
				var pfl: Vector3 = h._p(fl_a.x, fl_a.y, 1.5 + float(k) * RISE + 0.62)
				_add_tube_st(st_metal, pa, pfl, 0.16, 6, col_brass)
			prev_pt = pb
		# Overhead aqueduct pipe span from step 0 downcomer header to the nearest ground ysc_cistern tank (if within 190 m)
		if prev_pt != Vector3.INF and not cisterns.is_empty():
			var best_c: Vector3 = cisterns[0]
			var best_d := prev_pt.distance_to(best_c)
			for c3: Vector3 in cisterns:
				if prev_pt.distance_to(c3) < best_d:
					best_d = prev_pt.distance_to(c3)
					best_c = c3
			if best_d < 210.0:
				var mid_aq := prev_pt.lerp(best_c, 0.5)
				mid_aq.y = maxf(prev_pt.y, best_c.y) - 0.8
				_add_tube_st(st_metal, prev_pt, mid_aq, 0.22, 8, col_rust)
				_add_tube_st(st_metal, mid_aq, best_c, 0.22, 8, col_anc)
	# Header pipes linking the 3 upper condenser towers into the two main downcomers
	for tw2: Dictionary in towers:
		var tb: Vector3 = tw2["base"] + Vector3(0, 1.15, 0)
		var near_side := -1.0 if int(tw2["j"]) < 35 else 1.0
		var hm2 := cap_at(near_side * 18.0, float(mini(int(tw2["k"]), 10)) * TREAD + 22.5)
		var phm: Vector3 = h._p(hm2.x, hm2.y, 1.5 + float(mini(int(tw2["k"]), 10)) * RISE + 1.05)
		if tb.distance_to(phm) < 180.0:
			_add_tube_st(st_metal, tb, phm, 0.20, 8, col_brass)

	var root_irr := Node3D.new()
	root_irr.name = "DarlingHulkIrrigation"
	h._piece.add_child(root_irr)

	var mm_metal := MeshInstance3D.new()
	mm_metal.name = "CondensersAndFlumes"
	mm_metal.mesh = st_metal.commit()
	var mat_m := StandardMaterial3D.new()
	mat_m.vertex_color_use_as_albedo = true
	mat_m.vertex_color_is_srgb = false
	mat_m.roughness = 0.72
	mat_m.metallic = 0.32
	mat_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mm_metal.material_override = mat_m
	root_irr.add_child(mm_metal)

	var mm_water := MeshInstance3D.new()
	mm_water.name = "FlumeWater"
	mm_water.mesh = st_water.commit()
	var mat_w := StandardMaterial3D.new()
	mat_w.vertex_color_use_as_albedo = true
	mat_w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_w.roughness = 0.06
	mat_w.metallic = 0.18
	mat_w.cull_mode = BaseMaterial3D.CULL_DISABLED
	mm_water.material_override = mat_w
	mm_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root_irr.add_child(mm_water)

	var mm_glow := MeshInstance3D.new()
	mm_glow.name = "CondenserGauges"
	mm_glow.mesh = st_glow.commit()
	var mat_g := StandardMaterial3D.new()
	mat_g.vertex_color_use_as_albedo = true
	mat_g.emission_enabled = true
	mat_g.emission = Color(0.55, 0.78, 0.65)
	mat_g.emission_energy_multiplier = 2.2
	mat_g.roughness = 0.35
	mm_glow.material_override = mat_g
	mm_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root_irr.add_child(mm_glow)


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


func step_sim_setup(now := false) -> void:
	if sim != null or h == null or OS.get_cmdline_user_args().has("--no-darling-sim"):
		return
	if _sim_pending == null:
		var crd: Node3D = null
		if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd") and SimCrowd.has_character_pieces():
			crd = SimCrowd.new()
			crd.name = "DarlingSimCrowd"
			crd.set("external_sim_driven", true)
			crd.set("ground_fn", Callable(h, "height"))
			crd.set("cloth_hero_dist", 0.0)
		sim_crowd = crd
		var a: Array = DarlingSim.adapt_from_host(h, rooms)
		var s := DarlingSim.new()
		s.name = "DarlingCitySim"
		s.set("budget_ms", DarlingSim.TICK_MS)
		_sim_steps = s.call("setup_steps", a[0], a[1], 30.0, 8.0, crd)
		_sim_pending = s
	var budget := _sim_steps.size() if now else mini(2, _sim_steps.size())
	for _k in budget:
		var st: Array = _sim_steps.pop_front()
		_sim_pending.call("run_step", st)
	if _sim_steps.is_empty():
		var holder := Node3D.new()
		holder.name = "DarlingSimPeople"
		if sim_crowd != null:
			holder.add_child(sim_crowd)
			if people != null:
				people.visible = false
		holder.add_child(_sim_pending)
		h._piece.add_child(holder)
		var nf: Dictionary = _sim_pending.get("not_floor")
		for b_v: Variant in h._piece.find_children("*", "CollisionObject3D", true, false):
			var b := b_v as CollisionObject3D
			if b != null and not String(b.name).contains("Shell") and not String(b.name).contains("Ground"):
				nf[b.get_rid()] = true
		sim = _sim_pending
		_sim_pending = null
