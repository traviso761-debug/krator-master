extends RefCounted
## What stands in Darling's streets: draws the stalls, goods, carts, lamp posts, lines and shade sails of darling.json
## (openworld/kyrene-fall/tools/darling-dress.js). Goods are the item catalogue's cargo: a record says what share of its bed is full, and the
## catalogue says how many kilograms that is, so a pile never stands for more than it shows (krator/CARGO.md).

const CLOTH := [Color(0.30, 0.17, 0.06), Color(0.22, 0.055, 0.035), Color(0.075, 0.10, 0.14), Color(0.36, 0.30, 0.21), Color(0.42, 0.24, 0.045), Color(0.17, 0.12, 0.085)]
const CELL := 60.0                          # goods and carts are batched by this square, and drawn within SEEN of its middle
const SEEN := 170.0

var lamps: Array[OmniLight3D] = []
var h: Node3D                               # kf_sites
var town: RefCounted                        # kf_darling
var sh: RefCounted
var solids: Array[Dictionary] = []          # {t: Transform3D, size: Vector3}: goods and carts, for kf_collide.gd
var kg := {}                                # good -> kilograms lying in the town
var _batch := {}                            # [mesh, material, cell] -> [Transform3D]


func build(host: Node3D, t: RefCounted, shell: RefCounted) -> void:
	h = host
	town = t
	sh = shell
	var plan: Dictionary = town.plan()
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cat := KratorItemCatalog.shared()
	for p: Dictionary in plan.stalls:
		_stall(p, cloth, cat)
	for p: Dictionary in plan.goods:
		_goods(p, cat, _at(p), Vector2(p.w, p.d), float(p.h))
	_carts(plan.carts)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Dictionary in plan.posts:
		_post(p, glow)
	for p: Dictionary in plan.lines:
		_line(p, cloth)
	for p: Dictionary in plan.sails:
		_sail(p, cloth)
	_flush()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mat.backlight_enabled = true
	mat.backlight = Color(0.12, 0.10, 0.07)
	_show(cloth, mat)
	var lit := StandardMaterial3D.new()
	lit.albedo_color = Color(1.0, 0.72, 0.30)
	lit.emission_enabled = true
	lit.emission = Color(1.0, 0.62, 0.22)
	lit.emission_energy_multiplier = 1.6
	_show(glow, lit)


func _show(st: SurfaceTool, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	h._piece.add_child(m)


## a record's frame: its middle on the ground (or its step's plate), +z the way it faces
func _at(p: Dictionary) -> Transform3D:
	var w: Vector2 = h._xz(p.s, p.c)
	var f: Vector2 = h._xz(p.fs, p.fc)
	var y: float = h.height(w.x, w.y)
	if p.has("step"):
		y = town.step_y(int(p.step))
	return Transform3D(Basis(Vector3.UP, atan2(f.x, f.y)), Vector3(w.x, y, w.y))


## a bench of cut plate under a cloth on four poles, the goods on the bench and beside it
func _stall(p: Dictionary, cloth: SurfaceTool, cat: KratorItemCatalog) -> void:
	var t := _at(p)
	var w := float(p.w) * 0.5
	var d := float(p.d) * 0.5
	for q in [Vector3(-w, 2.9, d), Vector3(w, 2.9, d), Vector3(-w, 2.35, -d), Vector3(w, 2.35, -d)]:
		var foot := Vector3(q.x, -0.4, q.z)
		sh.beam(t * foot, t * (q + Vector3(0, 0.12, 0)), 0.10)
	_hang(cloth, [t * Vector3(-w - 0.2, 2.9, d + 0.3), t * Vector3(w + 0.2, 2.9, d + 0.3), t * Vector3(w + 0.2, 2.35, -d - 0.2), t * Vector3(-w - 0.2, 2.35, -d - 0.2)], CLOTH[int(p.cloth)], 0.18)
	_hang(cloth, [t * Vector3(-w - 0.2, 2.9, d + 0.3), t * Vector3(w + 0.2, 2.9, d + 0.3), t * Vector3(w + 0.2, 2.55, d + 0.36), t * Vector3(-w - 0.2, 2.55, d + 0.36)], CLOTH[(int(p.cloth) + 3) % 6], 0.0)
	sh.beam(t * Vector3(-w * 0.9, 0.68, d * 0.55), t * Vector3(w * 0.9, 0.68, d * 0.55), 0.8, Color(0, 0.1, 0), 0.07)
	for x in [-0.8, 0.0, 0.8]:
		sh.beam(t * Vector3(w * x, -0.3, d * 0.55), t * Vector3(w * x, 0.66, d * 0.55), 0.12)
	_goods(p, cat, t * Transform3D(Basis.IDENTITY, Vector3(0, 0.715, d * 0.55)), Vector2(w * 1.7, 0.75), 0.45, false)
	_goods(p, cat, t * Transform3D(Basis.IDENTITY, Vector3(0, 0, -d * 0.55)), Vector2(w * 1.6, 1.0), 0.8)


func _goods(p: Dictionary, cat: KratorItemCatalog, t: Transform3D, bed: Vector2, high: float, solid := true) -> void:
	var holds := cat.cargo_bed_kg(p.good, bed, 1, high)
	if holds <= 0.0:
		push_error("Darling: a bed of %s takes no %s" % [bed, p.good])
		return
	var mass := holds * float(p.fill)
	var n := cat.instantiate_cargo(p.good, mass, "", {"bed": bed, "height": high})
	kg[p.good] = float(kg.get(p.good, 0.0)) + mass
	_gather(n, t)
	n.free()
	if solid:
		solids.append({"t": t * Transform3D(Basis.IDENTITY, Vector3(0, high * 0.4, 0)), "size": Vector3(bed.x, high * 0.8, bed.y)})


func _gather(n: Node, t: Transform3D) -> void:
	if n is Node3D and n.get_parent() != null:
		t = t * (n as Node3D).transform
	if n is MeshInstance3D:
		var m := n as MeshInstance3D
		var mat := m.material_override
		if mat == null and m.mesh.get_surface_count() == 1:
			mat = m.mesh.surface_get_material(0)
		_add(m.mesh, _dusty(mat), t)
	for q in n.get_children():
		_gather(q, t)


## the basin's dust on everything that stands out of doors
var _dust := {}
func _dusty(m: Material) -> Material:
	if not m is BaseMaterial3D:
		return m
	if not _dust.has(m):
		var d := m.duplicate() as BaseMaterial3D
		d.albedo_color = d.albedo_color * Color(0.70, 0.60, 0.48)
		d.metallic *= 0.4
		_dust[m] = d
	return _dust[m]


func _add(m: Mesh, mat: Material, t: Transform3D) -> void:
	_batch.get_or_add([m, mat, Vector2i((Vector2(t.origin.x, t.origin.z) / CELL).floor())], []).append(t)


func _carts(list: Array) -> void:
	var v := KratorVehiclesLoader.new()
	for p: Dictionary in list:
		var proto := v.get_proto("carts-sleds", p.key, int(p.v))
		if proto.is_empty():
			push_warning("Darling: no %s in the carts pack (git lfs pull --include=godot/data/vehicles/carts-sleds.glb)" % p.key)
			return
		var t := _at(p)
		var lo := Vector3.INF
		var hi := -Vector3.INF
		for s: Dictionary in proto.surfaces:
			var b := (s.array_mesh as Mesh).get_aabb()
			lo = lo.min(b.position)
			hi = hi.max(b.end)
		var off := Vector3(-(lo.x + hi.x) * 0.5, 0, -(lo.z + hi.z) * 0.5)
		if hi.x - lo.x > hi.z - lo.z and float(p.w) < float(p.d):                  # the pack's hand carts lie along x
			t = t * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)
		t = t * Transform3D(Basis.IDENTITY, off)
		for s: Dictionary in proto.surfaces:
			_add(s.array_mesh, null, t)
		solids.append({"t": t * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5), "size": (hi - lo) * Vector3(0.9, 1.0, 0.9)})


func _flush() -> void:
	for k: Array in _batch:
		var at: Array = _batch[k]
		var mid := Vector3.ZERO
		for t: Transform3D in at:
			mid += t.origin / at.size()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = k[0]
		mm.instance_count = at.size()
		for i in at.size():
			mm.set_instance_transform(i, Transform3D(at[i].basis, at[i].origin - mid))
		var o := MultiMeshInstance3D.new()
		o.multimesh = mm
		o.material_override = k[1]
		o.position = mid
		o.visibility_range_end = SEEN
		h._piece.add_child(o)


## the light a lamp throws, off by day; no shadows, and gone past the reach at which its drum is a spark
func _lamp(c: Vector3) -> void:
	var o := OmniLight3D.new()
	o.position = c - Vector3(0, 0.2, 0)
	o.light_color = Color(1.0, 0.72, 0.38)
	o.omni_range = 17.0
	o.omni_attenuation = 1.2
	o.light_specular = 0.1
	o.distance_fade_enabled = true
	o.distance_fade_begin = 170.0
	o.distance_fade_length = 60.0
	o.visible = false
	lamps.append(o)
	h._piece.add_child(o)


## how dark it is, 0 to 1: the lamps are lit as it falls
func dark(k: float) -> void:
	for o in lamps:
		o.visible = k > 0.02
		o.light_energy = 3.2 * k


## a lamp post of cut pipe with an arm over the street
func _post(p: Dictionary, glow: SurfaceTool) -> void:
	var o := _at(p).origin
	var top := o + Vector3(0, p.h, 0)
	sh.beam(o - Vector3(0, 0.6, 0), top, 0.16)
	sh.beam(o - Vector3(0, 0.3, 0), o + Vector3(0, 0.7, 0), 0.34)
	var arm := Vector3(0, 0, 0)
	for l: Dictionary in town.plan().streets:                                   # toward the middle of its own street
		if String(p.id).begins_with(l.id + "-lamp"):
			var best := INF
			for i in (l.line as Array).size() - 1:
				var q := Geometry2D.get_closest_point_to_segment(Vector2(p.s, p.c), Vector2(l.line[i][0], l.line[i][1]), Vector2(l.line[i + 1][0], l.line[i + 1][1]))
				if q.distance_to(Vector2(p.s, p.c)) < best:
					best = q.distance_to(Vector2(p.s, p.c))
					var w: Vector2 = h._xz(q.x - float(p.s), q.y - float(p.c)).normalized()
					arm = Vector3(w.x, 0, w.y)
	sh.beam(top - Vector3(0, 0.5, 0), top - Vector3(0, 0.35, 0) + arm * 1.3, 0.09)
	var c := top - Vector3(0, 0.85, 0) + arm * 1.2
	_lamp(c)
	sh.beam(c + Vector3(0, 0.22, 0), c + Vector3(0, 0.5, 0), 0.05)
	sh.beam(c + Vector3(0, 0.17, 0), c + Vector3(0, 0.23, 0), 0.42)
	for i in 6:                                                                 # the lamp: a six-sided drum
		var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0)) * 0.13
		var b := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0)) * 0.13
		for q in [a, b, b + Vector3(0, 0.3, 0), a, b + Vector3(0, 0.3, 0), a + Vector3(0, 0.3, 0)]:
			glow.set_normal((a + b).normalized())
			glow.add_vertex(c + q - Vector3(0, 0.14, 0))


func _line(p: Dictionary, cloth: SurfaceTool) -> void:
	var a := _over(p.a, p.y)
	var b := _over(p.b, p.y)
	var n := 12
	var sag := a.distance_to(b) * 0.05
	var pts := PackedVector3Array()
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	for i in n:
		sh.beam(pts[i], pts[i + 1], 0.03)
	var k := int(p.flags)
	for i in k:
		var t := (i + 0.7) / (k + 0.4) * n
		var q := pts[int(t)].lerp(pts[mini(n, int(t) + 1)], t - int(t))
		var f := (b - a).normalized() * 0.24
		cloth.set_color(CLOTH[(i * 5 + int(absf(a.x))) % 6])
		cloth.set_normal(f.cross(Vector3.UP).normalized())
		for v in [q - f, q + f, q - Vector3(0, 0.62, 0)]:
			cloth.add_vertex(v)


func _over(q: Array, y: float) -> Vector3:
	var w: Vector2 = h._xz(q[0], q[1])
	return Vector3(w.x, h.height(w.x, w.y) + y, w.y)


func _sail(p: Dictionary, cloth: SurfaceTool) -> void:
	var c: Array[Vector3] = []
	for q: Array in p.at:
		c.append(_over(q, float(q[2]) - 0.1))
		sh.beam(_over(q, -0.6), _over(q, q[2]), 0.14)
	_hang(cloth, c, CLOTH[int(p.cloth)], 0.75)


## a cloth held at four corners, its middle and its edges sagging
func _hang(st: SurfaceTool, c: Array, col: Color, sag: float) -> void:
	var n := 6
	var pt := func(i: int, j: int) -> Vector3:
		var u := float(i) / n
		var v := float(j) / n
		var q: Vector3 = (c[0] as Vector3).lerp(c[1], u).lerp((c[3] as Vector3).lerp(c[2], u), v)
		return q - Vector3(0, sag * (4.0 * u * (1.0 - u) + 4.0 * v * (1.0 - v)) * 0.5, 0)
	for i in n:
		for j in n:
			var a: Vector3 = pt.call(i, j)
			var b: Vector3 = pt.call(i + 1, j)
			var d: Vector3 = pt.call(i + 1, j + 1)
			var e: Vector3 = pt.call(i, j + 1)
			var m := (d - a).cross(b - a).normalized()
			st.set_color(col * (0.86 + 0.14 * float((i / 2) % 2)))
			st.set_normal(m if m.y >= 0.0 else -m)
			for q in [a, b, d, a, d, e]:
				st.add_vertex(q)
