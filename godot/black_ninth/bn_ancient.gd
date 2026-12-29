extends Node3D
## THE ANCIENTS' MACHINE (PLAN.md, section 10): a ring of a white stuff without a joint, eighteen metres across, that hangs in the air by nothing and turns against
## the hand once in three minutes. Nine sockets are in it. Eight hold a lens and throw a thin ray, and a wide light, at what stands under its middle; the ninth is a
## three-sided hole that one can look through: a prism goes in it. It has no ornament at all: everything else in this house has.
##   var m := Ancient.make(z, {"at": what it shines on, "tilt": 14 degrees in radians, "low": which way it hangs low, "casts": Kit.STANDS})      # z: the zone (it lends the lamps)
##   z.add_child(m) · m.step(dt) · m.push() (it slows, stands for a minute, and goes on) · m.want = 3.0 (it hurries), -1.0 (with the hand)
##   it goes by itself, and rests for twenty seconds whenever the empty one is at its low side (`resting`), where somebody can stand
##   m.at_low() (which socket is at its low side) · m.set_ninth() (the prism is in it; `ninth` 0..1 is how brightly it shines) · m.meet(1.0) (its rays go as far as where they meet)
## Its measures are a formula, not a mesh from anywhere: a thin tube that swells nine times, each swelling with its tail behind it, as a drop runs.

const Kit := preload("res://sanctum/sn_kit.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const RR := 8.7                 # its radius
const DROP := 4.3               # how far below its middle is what it shines on
const NINE := 9
const SECT := TAU / 9.0
const THIN := 0.27
const ONCE := 180.0             # seconds, once round
const HOLE := 0.092             # from the middle of the ninth's hole to its three sides (each 32 cm long): what the Rainbow Temple had for a relic goes in it
const PRISM := Vector2(0.173, 0.50)      # that: from its middle to an edge (a side is 30 cm wide), and half as long as it is (bn_z_s9.gd, _prism)
const REST := 20.0              # how long it rests with the empty one where somebody can stand, seconds
const EASE := 0.12              # and how gently it comes to that rest (of its own speed, a second)

var spin: Node3D
var turn := 0.0                 # how far it has come round
var speed := 1.0                # of its own usual speed; below 0: with the hand
var want := 1.0
var ninth := 0.0                # 0 empty, 1 lit
var on := 1.0
var lamps: Array = []
var _z: Node3D
var _hold := 0.0
var _t := 0.0
var _lens: Array = []
var _rays: Array = []
var _skin: ShaderMaterial
var _e: Array = []
var _aim := Vector3.ZERO
var bringing := false            # it has the ninth on its way to the low side, or holds it there (`bring`)
var resting := 0.0              # it rests, and has so many seconds of it left. (It has not been stopped: nothing about it is as when it is)
var _rested := false
var _stop := 2.45
var prism: MeshInstance3D = null


static func make(z: Node3D, o := {}) -> Node3D:
	var m: Node3D = (load("res://black_ninth/bn_ancient.gd") as GDScript).new()
	m.call("setup", z, o)
	return m


## where a socket looks: along d, from the ring's thread down to what is under its middle (across the ring, up)
static func _d() -> Vector2:
	return Vector2(-RR, -DROP).normalized()


## how thick it is at `s` metres from a socket (forward is the way it turns): x toward what it shines on, y across that
static func _thick(s: float) -> Vector2:
	var L := RR * SECT
	var f := 0.0
	for q: float in [s - L, s, s + L]:
		f += exp(-pow(q / (0.92 if q > 0.0 else 1.75), 2.0))
	return Vector2(THIN + 0.28 * f, THIN + 0.50 * f)


## a point of its skin: s along the ring, a the way round the tube (0: toward what it shines on)
static func skin(s: float, a: float) -> Vector3:
	var w := _thick(s)
	var r := 1.0 / sqrt(pow(cos(a) / w.x, 2.0) + pow(sin(a) / w.y, 2.0))
	return place(s, Vector2(cos(a) * r, sin(a) * r))


## from (along the ring; toward, across) to the ring's own axes
static func place(s: float, q: Vector2) -> Vector3:
	var d := _d()
	var f := s / RR
	var out_ := RR + d.x * q.x - d.y * q.y
	return Vector3(cos(f) * out_, d.y * q.x + d.x * q.y, -sin(f) * out_)


## how far out along a socket's line the skin is, at (forward, across) from that line; `back`: on its other side
static func _out(u: float, v: float, back: bool) -> float:
	var d := _d()
	var a := _thick(0.0).x
	for i in 7:
		var g := func(x: float) -> float:
			var p := _line(u, v, -x if back else x)
			var r := Vector2(p.x, p.z).length()
			var s := RR * atan2(-p.z, p.x)
			var w := _thick(s)
			var q := Vector2(r - RR, p.y)
			var t := Vector2(q.dot(d), q.x * -d.y + q.y * d.x)
			return pow(t.x / w.x, 2.0) + pow(t.y / w.y, 2.0) - 1.0
		var g0: float = g.call(a)
		var g1: float = g.call(a + 0.002)
		a -= clampf(g0 * 0.002 / maxf(1e-6, g1 - g0), -0.12, 0.12)
	return a


## a point by a socket's own axes: u forward, v across, w toward what it shines on (straight lines, from the middle of its swelling)
static func _line(u: float, v: float, w: float) -> Vector3:
	var d := _d()
	return Vector3(RR + d.x * w - d.y * v, d.y * w + d.x * v, -u)


static func socket(j: int) -> Transform3D:      # -z: where it looks
	var d := _d()
	var fw := Vector3(d.x, d.y, 0)
	return Transform3D(Basis(Vector3.UP, SECT * j)) * Transform3D(Basis.looking_at(fw, Vector3(0, 0, -1)), Vector3(RR, 0, 0))


static var _m8: ArrayMesh = null
static var _m9: ArrayMesh = null

class Skin2:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var i := PackedInt32Array()

	func grid(rows: Array, inside: Vector3, closed: bool, skip := Callable(), ns := []) -> void:
		var m := (rows[0] as PackedVector3Array).size()
		var nr := rows.size()
		var base := v.size()
		var sum := 0.0
		for q in nr:
			for p in m:
				var row: PackedVector3Array = rows[q]
				var N := Vector3.ZERO
				if ns.is_empty() or (ns[q] as PackedVector3Array)[p] == Vector3.ZERO:
					var a := row[(p + 1) % (m - 1)] if closed and p == m - 1 else row[mini(p + 1, m - 1)]
					var b := row[m - 2] if closed and p == 0 else row[maxi(p - 1, 0)]
					N = (a - b).cross((rows[mini(q + 1, nr - 1)] as PackedVector3Array)[p] - (rows[maxi(q - 1, 0)] as PackedVector3Array)[p])
					N = N.normalized() if N.length_squared() > 1e-14 else (row[p] - inside).normalized()
				else:
					N = (ns[q] as PackedVector3Array)[p]
				v.append(row[p])
				n.append(N)
				sum += N.dot((row[p] - inside).normalized())
		var sg := 1.0 if sum > 0.0 else -1.0
		if ns.is_empty():
			for q in range(base, v.size()):
				n[q] *= sg
		for q in nr - 1:
			for p in m - 1:
				if skip.is_valid() and skip.call(q, p):
					continue
				var i0 := base + q * m + p
				var A := v[i0]
				var g := (v[i0 + 1] - A).cross(v[i0 + m] - A)
				if g.length_squared() < 1e-16:
					g = (v[i0 + 1] - v[i0 + m + 1]).cross(v[i0 + m] - v[i0 + m + 1]) * -1.0
				if g.dot(n[i0] + n[i0 + 1] + n[i0 + m] + n[i0 + m + 1]) < 0.0:
					i.append_array(PackedInt32Array([i0, i0 + 1, i0 + m, i0 + 1, i0 + m + 1, i0 + m]))
				else:
					i.append_array(PackedInt32Array([i0, i0 + m, i0 + 1, i0 + 1, i0 + m, i0 + m + 1]))

	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_INDEX] = i
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return am


const CUT := 0.545              # nothing of the ring's own skin comes nearer to a socket's line than this (its own part begins at 0.70: a cell of the skin is 0.14 across)
const FLOOR := 0.115            # how deep the lens sits

## a ninth part of the ring, with its socket in the middle (`empty`: the one that one can look through)
static func _sector(empty: bool) -> ArrayMesh:
	var k := Skin2.new()
	var L := RR * SECT * 0.5
	var su := PackedFloat32Array()
	for i in 45:      # (closer together at the socket)
		var x := -1.0 + 2.0 * i / 44.0
		su.append(L * (0.42 * x + 0.58 * x * x * x))
	var rows: Array = []
	var ns: Array = []
	var na := 40
	for s in su:
		var row := PackedVector3Array()
		var nr := PackedVector3Array()
		for p in na + 1:
			var a := TAU * (p % na) / na
			row.append(skin(s, a))
			nr.append(_normal(s, a))
		rows.append(row)
		ns.append(nr)
	k.grid(rows, Vector3(RR, 0, 0), true, func(q: int, p: int) -> bool:
		for c: Array in [[q, p], [q + 1, p], [q, p + 1], [q + 1, p + 1]]:
			var P: Vector3 = (rows[c[0]] as PackedVector3Array)[c[1]]
			var d := _d()
			var w := Vector2(P.x - RR, P.y)
			var t := w.dot(d)
			var v := w.x * -d.y + w.y * d.x
			if Vector2(P.z, v).length() < CUT and (t > 0.0 or empty):
				return true
		return false, ns)
	for back: bool in ([false, true] if empty else [false]):
		var qs: Array = [0.70, 0.66, 0.62, 0.59, 0.56, 0.53, 0.50, 0.475, 0.45, 0.43, 0.41, 0.395, 0.38, 0.365, 0.35, 0.30] if not empty else [0.70, 0.66, 0.62, 0.59, 0.56, 0.53, 0.50, 0.47, 0.44, 0.40, 0.36, 0.31, 0.26, 0.21, 0.172, 0.145, 0.124, 0.110, 0.100, HOLE]
		var pr: Array = []
		var pn: Array = []
		var nn := 66 if empty else 64      # (three corners come out even)
		for q: float in qs:
			var row := PackedVector3Array()
			var nr := PackedVector3Array()
			for p in nn + 1:
				var f := TAU * (p % nn) / nn
				var g := q
				if empty and q < 0.50:      # (round without, three-sided within, and nowhere a line between the two)
					var tri := HOLE / cos(fposmod(f + PI / 3.0, TAU / 3.0) - PI / 3.0)
					g = lerpf(tri, 0.50, (q - HOLE) / (0.50 - HOLE))
				var u := cos(f) * g
				var v := sin(f) * g
				var a := _out(cos(f) * maxf(g, 0.30), sin(f) * maxf(g, 0.30), back)
				if empty:
					var fl := 0.045 + 0.50 * pow(clampf((q - 0.07) / 0.45, 0.0, 1.0), 1.25)
					a = lerpf(fl, a, smoothstep(0.34, 0.53, q))
				else:
					a = lerpf(_thick(0.0).x - FLOOR, a, smoothstep(0.375, 0.475, g))
				a += 0.005 * smoothstep(0.52, 0.55, q) - 0.030 * smoothstep(0.66, 0.70, q)      # (it lies a little proud of the ring's skin, and its edge goes in under it: where that is cut is not seen)
				row.append(_line(u, v, -a if back else a))
				var c := (Vector2(cos(f), sin(f)) * g)
				nr.append(_normal_at(_line(c.x, c.y, -a if back else a)) if g > 0.535 else Vector3.ZERO)
			pr.append(row)
			pn.append(nr)
		# (the sign of the patch's own normals: out of the ring)
		var tmp := Skin2.new()
		tmp.grid(pr, _line(0, 0, 0.0), true)
		for q in pr.size():
			for p in nn + 1:
				if (pn[q] as PackedVector3Array)[p] == Vector3.ZERO:
					var N := tmp.n[q * (nn + 1) + p]
					pn[q][p] = N if N.dot(_line(0, 0, -1.0 if back else 1.0) - _line(0, 0, 0)) > -0.2 else -N
		k.grid(pr, _line(0, 0, 0.0), true, Callable(), pn)
	if empty:      # the three walls of the hole
		var deep_ := 0.045 + 0.50 * pow((HOLE - 0.07) / 0.45, 1.25)
		for f in 3:
			var a0 := TAU * (f + 0.5) / 3.0
			var a1 := TAU * (f + 1.5) / 3.0
			var R := HOLE * 2.0
			var N := (_line(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), 0) - _line(0, 0, 0)).normalized() * -1.0
			var r0 := PackedVector3Array([_line(cos(a0) * R, sin(a0) * R, deep_), _line(cos(a1) * R, sin(a1) * R, deep_)])
			var r1 := PackedVector3Array([_line(cos(a0) * R, sin(a0) * R, -deep_), _line(cos(a1) * R, sin(a1) * R, -deep_)])
			k.grid([r0, r1], Vector3.ZERO, false, Callable(), [PackedVector3Array([N, N]), PackedVector3Array([N, N])])
	return k.mesh()


static func _normal(s: float, a: float) -> Vector3:
	var e := 0.004
	var n := (skin(s + e, a) - skin(s - e, a)).cross(skin(s, a + e) - skin(s, a - e)).normalized()
	return n if n.dot(skin(s, a) - place(s, Vector2.ZERO)) > 0.0 else -n


static func _normal_at(p: Vector3) -> Vector3:
	var d := _d()
	var r := Vector2(p.x, p.z).length()
	var s := RR * atan2(-p.z, p.x)
	var q := Vector2(r - RR, p.y)
	return _normal(s, atan2(q.x * -d.y + q.y * d.x, q.dot(d)))


static func ring_mesh(empty: bool) -> ArrayMesh:
	if empty:
		if _m9 == null:
			_m9 = _sector(true)
		return _m9
	if _m8 == null:
		_m8 = _sector(false)
	return _m8


static func _dome() -> ArrayMesh:
	var k := Skin2.new()
	var rows: Array = []
	for q in 13:
		var a := PI * 0.5 * q / 12.0
		var row := PackedVector3Array()
		for p in 49:
			var f := TAU * (p % 48) / 48.0
			row.append(Vector3(cos(f) * cos(a) * 0.345, sin(f) * cos(a) * 0.345, -sin(a) * 0.115))
		rows.append(row)
	k.grid(rows, Vector3(0, 0, 0.3), true)
	return k.mesh()


static func ribbon(n := 1) -> ArrayMesh:
	var v := PackedVector3Array()
	var i := PackedInt32Array()
	for q in n + 1:
		v.append(Vector3(-1, float(q) / n, 0))
		v.append(Vector3(1, float(q) / n, 0))
	for q in n:
		i.append_array(PackedInt32Array([q * 2, q * 2 + 1, q * 2 + 2, q * 2 + 1, q * 2 + 3, q * 2 + 2]))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = i
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	am.custom_aabb = AABB(Vector3(-0.3, 0, -0.3), Vector3(0.6, 1, 0.6))
	return am


static func hue(j: int) -> Color:
	return BnPlan.HUES[BnPlan.EIGHT[j]][1] if j < 8 else Color(1.0, 0.98, 0.94)


## a colour as a shader wants it: as full as it can be
static func vivid(c: Color) -> Vector3:
	var l := c
	var m := maxf(l.r, maxf(l.g, l.b))
	return Vector3(l.r, l.g, l.b) / maxf(m, 1e-3)


func setup(z: Node3D, o: Dictionary) -> void:
	_z = z
	name = "AncientRing"
	var tilt: float = o.get("tilt", deg_to_rad(14.0))
	var low: float = o.get("low", 0.0)      # (the way round, from +x toward -z)
	_aim = o.get("at", Vector3.ZERO)
	var B := Basis(Vector3.UP, low) * Basis(Vector3(0, 0, 1), -tilt)
	transform = Transform3D(B, _aim + B * Vector3(0, DROP, 0))
	spin = Node3D.new()
	spin.name = "Spin"
	add_child(spin)
	var lay: int = z.call("layers") if z.has_method("layers") else 1
	_skin = ShaderMaterial.new()
	_skin.shader = load("res://black_ninth/shaders/bn_ancient.gdshader")
	var L := PackedVector4Array()
	var H := PackedVector3Array()
	for j in NINE:
		var p := socket(j) * Vector3(0, 0, -0.42)
		L.append(Vector4(p.x, p.y, p.z, 0.0))
		H.append(vivid(hue(j)))
	_skin.set_shader_parameter("lamp", L)
	_skin.set_shader_parameter("hue", H)
	_skin.set_shader_parameter("count", 9)
	_skin.set_shader_parameter("turns", 1557.0)      # (a line to every three and a half centimetres, and nine of them to a ring of growth)
	_skin.set_shader_parameter("girth", RR)
	_skin.set_shader_parameter("hand", 1.0)
	var B9 := Basis(Vector3.UP, SECT * 8.0)      # (where the empty one is: its edge is worn bright)
	_skin.set_shader_parameter("nine_r", HOLE)
	_skin.set_shader_parameter("nine_at", B9 * _line(0, 0, 0))
	_skin.set_shader_parameter("nine_u", B9 * (_line(1, 0, 0) - _line(0, 0, 0)))
	_skin.set_shader_parameter("nine_v", B9 * (_line(0, 1, 0) - _line(0, 0, 0)))
	var dome := _dome()
	var rib := ribbon()
	var reach := Vector2(RR, DROP).length()
	_stop = o.get("stop", 2.45)
	for j in NINE:
		# (the skin of every part is drawn in the ring's axes, so that the lamps inside it are where they are)
		var mi := MeshInstance3D.new()
		mi.name = "Part%d" % j
		mi.mesh = ring_part(j)
		_mind(mi, _skin, lay)
		spin.add_child(mi)
		if j < 8:
			var le := MeshInstance3D.new()
			le.name = "Lens%d" % j
			le.mesh = dome
			var m := ShaderMaterial.new()
			m.shader = load("res://black_ninth/shaders/bn_lens.gdshader")
			m.set_shader_parameter("hue", vivid(hue(j)))
			_mind(le, m, lay)
			le.transform = socket(j) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -(_thick(0.0).x - FLOOR - 0.012)))
			spin.add_child(le)
			_lens.append(m)
		var ray := MeshInstance3D.new()
		ray.name = "Ray%d" % j
		ray.mesh = rib
		var rm := ShaderMaterial.new()
		rm.shader = load("res://black_ninth/shaders/bn_ray.gdshader")
		rm.set_shader_parameter("hue", vivid(hue(j)))
		rm.set_shader_parameter("own", float(j))
		rm.set_shader_parameter("drunk", 1.0 if _stop > 0.0 else 0.0)      # (the black drinks it before it touches)
		_mind(ray, rm, lay)
		var from := 0.55 if j < 8 else 0.12
		var s := socket(j)
		var to: float = reach - _stop
		ray.transform = s * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -(to - from)), Vector3(0, 1, 0)), Vector3(0, 0, -from))
		spin.add_child(ray)
		_rays.append(rm)
		var e: float = o.get("e", 30.0)
		var lp := {"shadow": true, "casts": o.get("casts", 0xFFFFF), "att": o.get("att", 0.7), "edge": o.get("edge", 0.8), "fog": o.get("fog", 0.5), "spec": o.get("spec", 0.6), "live": o.get("live", true), "nogi": not o.get("live", true), "blur": o.get("blur", 1.0), "bias": 0.03, "nbias": 0.6,
			"name": "RingLamp%d" % j}
		if z.has_method("spot"):
			var sl: SpotLight3D = z.call("spot", transform * (s * Vector3(0, 0, -0.62)), _aim, hue(j), e * float((o.get("each", [1, 1, 1, 1, 1, 1, 1, 1, 1]) as Array)[j]), o.get("range", 30.0), o.get("angle", 31.0), lp)
			lamps.append([sl, s * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.62))])
			_e.append(sl.light_energy)
			if j == 8:
				sl.visible = false
	# what goes in the ninth: it is not there
	prism = MeshInstance3D.new()
	prism.name = "Ninth"
	prism.mesh = prism_mesh()
	var pm := ShaderMaterial.new()
	pm.shader = load("res://black_ninth/shaders/bn_lens.gdshader")
	pm.set_shader_parameter("three", 1.0)
	_mind(prism, pm, lay)
	prism.transform = socket(8)
	prism.visible = false
	spin.add_child(prism)
	step(0.0)


## the prism of the Rainbow Temple, along z
static func prism_mesh() -> ArrayMesh:
	var k := Skin2.new()
	for f in 3:
		var a0 := TAU * (f + 0.5) / 3.0
		var a1 := TAU * (f + 1.5) / 3.0
		var A := Vector3(cos(a0), sin(a0), 0) * PRISM.x
		var B := Vector3(cos(a1), sin(a1), 0) * PRISM.x
		var N := (A + B).normalized()
		var z := Vector3(0, 0, PRISM.y)
		k.grid([PackedVector3Array([A - z, B - z]), PackedVector3Array([A + z, B + z])], Vector3.ZERO, false, Callable(), [PackedVector3Array([N, N]), PackedVector3Array([N, N])])
		for s: float in [-1.0, 1.0]:
			var E := Vector3(0, 0, s)
			k.grid([PackedVector3Array([A + z * s, B + z * s]), PackedVector3Array([z * s, z * s])], Vector3.ZERO, false, Callable(), [PackedVector3Array([E, E]), PackedVector3Array([E, E])])
	return k.mesh()


## the prism is in it
func set_ninth(there := true) -> void:
	prism.visible = there
	bringing = bringing and not there


static var _parts: Array = []
## a ninth of the ring, already turned to its place
static func ring_part(j: int) -> ArrayMesh:
	if _parts.is_empty():
		for i in NINE:
			var a := ring_mesh(i == 8).surface_get_arrays(0)
			var B := Basis(Vector3.UP, SECT * i)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for q in v.size():
				v[q] = B * v[q]
				n[q] = B * n[q]
			a[Mesh.ARRAY_VERTEX] = v
			a[Mesh.ARRAY_NORMAL] = n
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			_parts.append(am)
	return _parts[j]


func _mind(mi: MeshInstance3D, m: Material, lay: int) -> void:
	mi.material_override = m
	mi.layers = lay
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func tris() -> int:
	var n := 0
	for mi: Node in spin.get_children():
		n += ((mi as MeshInstance3D).mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	return n


# ------------------------------------------------------------------ what it does
func step(dt: float) -> void:
	_t += dt
	if _hold > 0.0 and absf(speed) < 1e-4:      # it stands. It is not broken
		_hold -= dt
		if _hold <= 0.0:
			want = 1.0
	var rate := TAU / ONCE
	if not bringing and want == 1.0 and _hold <= 0.0 and not prism.visible and (resting > 0.0 or not _rested):      # it goes by itself; and there it rests
		var go := ninth_to_go()
		if resting > 0.0:
			resting -= dt
			speed = 0.0
			_rested = resting <= 0.0
		elif go < 0.005 or go > TAU - 0.02:
			resting = REST
			speed = 0.0
		else:
			speed = minf(move_toward(speed, 1.0, dt * (0.10 if speed < 1.5 else 8.8)), maxf(0.05, sqrt(2.0 * EASE * go / rate)))
	elif bringing:      # it hurries, it slows in time, and it stops with the empty one where it is wanted
		var go := ninth_to_go()
		if go < 0.006 or go > TAU - 0.02:
			speed = 0.0
		else:
			speed = minf(speed + BRAKE * dt, minf(12.0, maxf(0.06, sqrt(2.0 * BRAKE * go / rate) * 0.95)))
	else:
		speed = move_toward(speed, want, dt * (0.28 if absf(want) < 0.01 else 0.10 if absf(want) <= 1.0 else 1.1) * (8.0 if speed > 1.5 else 1.0))
	turn += rate * speed * dt
	spin.rotation.y = turn
	if _rested and absf(ninth_to_go() - PI) < 1.5:      # (it has gone on: the next time it rests again)
		_rested = false
	for j in lamps.size():
		var l: SpotLight3D = lamps[j][0]
		var x := transform * spin.transform * (lamps[j][1] as Transform3D)
		l.transform = x
		var k := on if j < 8 else ninth
		l.visible = k > 0.001
		l.light_energy = float(_e[j]) * k * _beat(j)
	for j in 8:
		(_lens[j] as ShaderMaterial).set_shader_parameter("on", on * _beat(j))
	if prism.visible:
		(prism.material_override as ShaderMaterial).set_shader_parameter("on", ninth)
	var L := PackedVector4Array()
	for j in NINE:
		var k := (on if j < 8 else ninth) * _beat(j)
		var p := socket(j) * Vector3(0, 0, -0.42 if j < 8 else 0.0)
		L.append(Vector4(p.x, p.y, p.z, k * (0.62 if j < 7 else 0.44)))
		(_rays[j] as ShaderMaterial).set_shader_parameter("on", k)
		(_rays[j] as ShaderMaterial).set_shader_parameter("t", _t)
	_skin.set_shader_parameter("lamp", L)


## no flicker: a slow swell that goes round it
func _beat(j: int) -> float:
	return 1.0 + 0.10 * sin(_t * 0.55 - j * SECT)


## somebody has leaned on it. It slows, it stands for a while, and then it remembers
func push(secs := 60.0) -> void:
	want = 0.0
	_hold = secs
	resting = 0.0


## how far its rays go: up to the skin of what stands there (0), or as far as where they meet (1)
func meet(k: float) -> void:
	var reach := Vector2(RR, DROP).length()
	for j in NINE:
		var from := 0.55 if j < 8 else 0.12
		var to := lerpf(reach - _stop, reach + 0.02, k)
		(spin.get_node("Ray%d" % j) as Node3D).transform = socket(j) * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -(to - from)), Vector3(0, 1, 0)), Vector3(0, 0, -from))
		(_rays[j] as ShaderMaterial).set_shader_parameter("drunk", 1.0 - k)


func stands() -> bool:
	return absf(speed) < 0.02


## somebody stands at its low side with what goes in the ninth: it brings the ninth there, in twenty seconds at the most, and holds it. `yes` false: it goes on
const BRAKE := 2.0
func bring(yes: bool) -> void:
	bringing = yes and _hold <= 0.0 and want >= 0.0 and not prism.visible
	if bringing:
		resting = 0.0
		_rested = true      # (and when one has gone down again with it, it goes on at once)


## which socket is nearest to the low side, and how far from it, radians (above 0: still to come)
func at_low() -> Array:
	var best := 0
	var off := 9.0
	for j in NINE:
		var a := wrapf(-(turn + SECT * j), -PI, PI)
		if absf(a) < absf(off):
			off = a
			best = j
	return [best, off]


## how far the empty one still has to go to the low side, radians (0..TAU)
func ninth_to_go() -> float:
	return fposmod(-(turn + SECT * 8.0), TAU)


## a socket's middle, in the zone's axes; `out`: so far behind it (away from what it shines on)
func where(j: int, out := 0.0) -> Vector3:
	return transform * spin.transform * (socket(j) * Vector3(0, 0, out))
