extends RefCounted
## WHAT STANDS ON A FLOOR DARKENS IT. Lamps without a shadow light the floor under a table as if there were no table, and then the table, and whatever lies under it, seems to hang in
## the air. So wherever something solid stands on a floor one soft dark patch is laid round its foot, a finger over the boards: the zone's own bodies say where (they are what one bumps
## into), so nobody has to think of it when a room is furnished. One MultiMesh a zone. People have theirs in cd_people.gd. Off with --fx-off=cd_contact

const LOW := 0.12           # lower than this it is a carpet's edge
const LIFT := 0.014         # over the floor: thin inlays lie up to a centimetre on it


static func stuff() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_contact.gdshader")
	m.render_priority = -20      # (before glass, flames and water's foam)
	return m


## patches: [Transform3D without scale, Vector2 half size, reach, how dark (less than nothing: a round one)]
static func sheet(l: Array) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	mm.mesh = q
	mm.instance_count = l.size()
	for i in l.size():
		put(mm, i, l[i][0], l[i][1], l[i][2], l[i][3])
	return mm


static func put(mm: MultiMesh, i: int, t: Transform3D, half: Vector2, reach: float, dark: float) -> void:
	mm.set_instance_transform(i, Transform3D(t.basis * Basis.from_scale(Vector3(half.x + reach, 1.0, half.y + reach)), t.origin))
	mm.set_instance_custom_data(i, Color(half.x, half.y, reach, dark))


## a body seen from above: [its middle, yaw, half size, foot, head, the outline of its level top, if it is a slope, if it is round]
static func _seen(c: CollisionShape3D) -> Array:
	var t := c.transform
	if c.shape is BoxShape3D:
		var h := (c.shape as BoxShape3D).size * 0.5
		if absf(t.basis.y.y) < 0.99:
			return []
		var yaw := atan2(-t.basis.x.z, t.basis.x.x)
		var out := PackedVector2Array()
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var w := t * Vector3(e.x * h.x, 0, e.y * h.z)
			out.append(Vector2(w.x, w.z))
		return [Vector2(t.origin.x, t.origin.z), yaw, Vector2(h.x, h.z), t.origin.y - h.y, t.origin.y + h.y, out]
	if c.shape is CylinderShape3D:
		var s := c.shape as CylinderShape3D
		if absf(t.basis.y.y) < 0.99:
			return []
		return [Vector2(t.origin.x, t.origin.z), 0.0, Vector2.ONE * s.radius, t.origin.y - s.height * 0.5, t.origin.y + s.height * 0.5, PackedVector2Array(), false, true]
	if c.shape is ConvexPolygonShape3D:
		var lo := INF
		var hi := -INF
		var flat := PackedVector2Array()
		var top := PackedVector2Array()
		var pts: Array = []
		for p: Vector3 in (c.shape as ConvexPolygonShape3D).points:
			var w := t * p
			pts.append(w)
			lo = minf(lo, w.y)
			hi = maxf(hi, w.y)
			flat.append(Vector2(w.x, w.z))
		for w: Vector3 in pts:
			if w.y > hi - 0.004:
				top.append(Vector2(w.x, w.z))
		flat = Geometry2D.convex_hull(flat)
		top = Geometry2D.convex_hull(top)
		if flat.size() < 4:
			return []
		# (the least box round it that has one of its own sides)
		var best: Array = []
		var least := INF
		for i in flat.size() - 1:
			var d := (flat[i + 1] - flat[i]).normalized()
			var r := Rect2(flat[0].rotated(-d.angle()), Vector2.ZERO)
			for p: Vector2 in flat:
				r = r.expand(p.rotated(-d.angle()))
			if r.get_area() < least and d.length() > 0.5:
				least = r.get_area()
				best = [r.get_center().rotated(d.angle()), -d.angle(), r.size * 0.5]
		if best.is_empty():
			return []
		var level: bool = top.size() > 3 and _area(top) > 0.92 * _area(flat)
		var b2: Vector2 = best[2]
		return [best[0], best[1], b2, lo, hi, top if level else PackedVector2Array(), not level, flat.size() > 8 and maxf(b2.x, b2.y) < 1.12 * minf(b2.x, b2.y) and _area(flat) < 3.4 * b2.x * b2.y]
	return []


static func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].cross(p[(i + 1) % p.size()])
	return absf(a) * 0.5


## -> how many patches. To be called when the zone's bodies are all there (citadel.gd `_make_zone`)
static func lay(z: Node3D) -> int:
	var all: Array = []
	for c: Node in (z.get("body") as Node).get_children():
		if c is CollisionShape3D and not c.has_meta("stirs"):
			var q := _seen(c)
			if not q.is_empty():
				all.append(q)
	# the floors: whatever has a level top one could stand on, by squares of 4 m
	var floors := {}
	for i in all.size():
		var q: Array = all[i]
		var o: PackedVector2Array = q[5]
		if o.size() < 3 or _area(o) < 0.7:
			continue
		var r := Rect2(o[0], Vector2.ZERO)
		for p: Vector2 in o:
			r = r.expand(p)
		for x in range(int(floorf(r.position.x / 4.0)), int(floorf(r.end.x / 4.0)) + 1):
			for y in range(int(floorf(r.position.y / 4.0)), int(floorf(r.end.y / 4.0)) + 1):
				(floors.get_or_add(Vector2i(x, y), []) as Array).append(i)
	var rugs: Array = []
	for t: Array in z.get_meta("treads", []):
		if str(t[0]) == "soft":
			var r := Rect2((t[1] as PackedVector2Array)[0], Vector2.ZERO)
			for p: Vector2 in (t[1] as PackedVector2Array):
				r = r.expand(p)
			rugs.append([r, t[1], t[2]])
	var laid: Array = []
	var had := {}
	for i in all.size():
		var q: Array = all[i]
		var half: Vector2 = q[2]
		var lo: float = q[3]
		var hi: float = q[4]
		if q.size() > 6 and bool(q[6]):      # (a flight's slope: its treads are drawn stones of their own)
			continue
		if hi - lo < LOW or half.x * half.y > 400.0:
			continue
		var levels := {}
		for e: Vector2 in [Vector2.ZERO, Vector2(-0.96, -0.96), Vector2(0.96, -0.96), Vector2(0.96, 0.96), Vector2(-0.96, 0.96), Vector2(1.04, 0), Vector2(-1.04, 0), Vector2(0, 1.04), Vector2(0, -1.04)]:
			var p: Vector2 = (q[0] as Vector2) + (e * half + e.sign() * (0.10 if absf(e.x) > 1.0 or absf(e.y) > 1.0 else 0.0)).rotated(-float(q[1]))
			var top := -INF
			for j: int in floors.get(Vector2i((p / 4.0).floor()), []):
				var f: Array = all[j]
				if j != i and float(f[4]) < hi - LOW and float(f[4]) > lo - 0.07 and float(f[4]) > top and Geometry2D.is_point_in_polygon(p, f[5]):
					top = f[4]
			if top != -INF:
				levels[snappedf(top, 0.01)] = top
		for y: float in levels.values():
			var tall := hi - y
			var on := y + LIFT
			for r: Array in rugs:
				if float(r[2]) > y and float(r[2]) < y + 0.07 and (r[0] as Rect2).has_point(q[0]) and Geometry2D.is_point_in_polygon(q[0], r[1]):
					on = maxf(on, float(r[2]) + 0.006)
			var key := Vector4i(roundi((q[0] as Vector2).x * 10), roundi((q[0] as Vector2).y * 10), roundi(half.x * half.y * 40), roundi(y * 20))
			if had.has(key):
				continue
			had[key] = true
			laid.append([Transform3D(Basis(Vector3.UP, float(q[1])), Vector3((q[0] as Vector2).x, on, (q[0] as Vector2).y)), half, clampf(0.10 + 0.24 * tall, 0.15, 0.62), lerpf(0.42, 0.72, clampf(tall / 0.7, 0.0, 1.0)) * (-1.0 if q.size() > 7 and bool(q[7]) else 1.0)])
	if laid.is_empty():
		return 0
	var mi := MultiMeshInstance3D.new()
	mi.name = "Contact"
	mi.multimesh = sheet(laid)
	mi.material_override = stuff()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = z.call("layers")
	mi.set_meta("shade", true)
	z.add_child(mi)
	return laid.size()
