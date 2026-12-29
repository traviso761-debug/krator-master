extends RefCounted
## WATER THAT MOVES (2026-12-24): what leaps, falls and runs in the citadel, on the shared water's own shaders (shaders/fountain_jet, water_plunge) and
## the citadel's (cd_water). A `Flow` gathers threads, plumes and sheets into one mesh; each is laid along the path a drop takes, so an arc thrown at
## 5 m/s lands where it would. `ribbon` lays running water along a channel, whichever way it turns.
const Cd := preload("res://citadel/cd_kit.gd")
const Rig := preload("res://krator/kit_fountains.gd")
const RIG_JET := "res://shaders/fountain_jet.gdshader"
const JET := "res://citadel/shaders/cd_jet.gdshader"
const PLUNGE := "res://shaders/water_plunge.gdshader"
const G := 9.8

var v := PackedVector3Array()
var n := PackedVector3Array()
var u := PackedVector2Array()
var c := PackedColorArray()
var i := PackedInt32Array()
## what is heard of it (cd_audio.gd): [what it sounds like, where it lands, how loud that is a metre off, in decibels]
var heard: Array = []
var _hush := false


func _tell(kind: String, p: Vector3, spl: float) -> void:
	if _hush:
		return
	for q: Array in heard:      # (threads that fall side by side are one sound)
		if (q[1] as Vector3).distance_to(p) < 1.6:
			q[2] = 10.0 * log(pow(10.0, float(q[2]) * 0.1) + pow(10.0, spl * 0.1)) / log(10.0)
			if kind != "rill":
				q[0] = kind
			return
	heard.append([kind, p, spl])


## rings round a path, one to each equal piece of time: how thick at each, how white at each (0..1), how dense; how long a drop is on the way
func _tube(pts: PackedVector3Array, rad: PackedFloat32Array, air: PackedFloat32Array, thick: float, sides: int, turn := 0.0, aloft := 0.6) -> void:
	var m := pts.size()
	var base := v.size()
	var x := Vector3.RIGHT
	var who := fposmod(turn * 0.713 + 0.17, 1.0) * 0.95
	for j in m:
		var d := (pts[mini(j + 1, m - 1)] - pts[maxi(j - 1, 0)]).normalized()
		x = (x - d * x.dot(d)).normalized() if absf(x.dot(d)) < 0.98 else d.cross(Vector3.FORWARD).normalized()
		var y := d.cross(x)
		for q in sides + 1:
			var a := TAU * q / sides
			var o := x * cos(a) + y * sin(a)
			v.append(pts[j] + o * rad[j])
			n.append(o)
			u.append(Vector2(float(q) / sides + turn, float(j) / (m - 1)))
			c.append(Color(minf(1.0, aloft * 0.25), air[j], thick, who))
	for j in m - 1:
		for q in sides:
			var a := base + j * (sides + 1) + q
			i.append_array(PackedInt32Array([a, a + sides + 1, a + 1, a + 1, a + sides + 1, a + sides + 2]))


## a thread of water that leaves p at w (metres a second) and lands at the height y1. -> where it lands
func arc(p: Vector3, w: Vector3, y1: float, r0 := 0.014, r1 := 0.05, sides := 5, seg := 12, thick := 0.95, white := 0.12) -> Vector3:
	var t1 := (w.y + sqrt(maxf(0.0, w.y * w.y + 2.0 * G * (p.y - y1)))) / G
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	var air := PackedFloat32Array()
	for j in seg + 1:
		var s := float(j) / seg
		var t := t1 * s
		pts.append(p + w * t - Vector3(0, 0.5 * G * t * t, 0))
		rad.append(lerpf(r0, r1, s * s))
		air.append(clampf(white + s * 0.85, 0.0, 1.0))
	_tube(pts, rad, air, thick, sides, p.x * 0.37 + p.z * 0.61 + w.x * 0.29 + w.z * 0.43, t1)
	if not _hush:      # (as much as comes down, times how far it falls)
		var fell := maxf(0.05, p.y + w.y * w.y / (2.0 * G) - y1)
		_tell("rill", pts[seg], 49.0 + 10.0 * log(maxf(0.02, r0 * r0 * maxf(0.4, w.length()) / 2.94e-4 * fell / 0.5)) / log(10.0))
	return pts[seg]


## a spout that falls a long way: a rope as clear as glass that grows thinner as it gathers speed and is gone after half a second, and what it comes apart into: strands, each on a way of
## its own, and drops between them. n: how many strands
func pour(p: Vector3, w: Vector3, y1: float, r := 0.040, n := 9, seed_ := 0) -> Vector3:
	var g := RandomNumberGenerator.new()
	g.seed = seed_ + int(p.x * 100.0)
	var t1 := (w.y + sqrt(maxf(0.0, w.y * w.y + 2.0 * G * (p.y - y1)))) / G
	var whole := minf(t1, 0.52)
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	var air := PackedFloat32Array()
	for j in 11:
		var t := whole * j / 10.0
		pts.append(p + w * t - Vector3(0, 0.5 * G * t * t, 0))
		rad.append(r * lerpf(1.0, 0.50, smoothstep(0.0, 0.8, j / 10.0)) * (1.0 + 0.07 * sin(j * 1.7 + p.x)))
		air.append(0.03 + 0.62 * pow(j / 10.0, 2.0))
	_tube(pts, rad, air, 0.92, 8, p.x * 0.37, whole)
	_tell("rill", Vector3(p.x + w.x * t1, y1, p.z + w.z * t1), 49.0 + 10.0 * log(maxf(0.02, r * r * maxf(0.4, w.length()) / 2.94e-4 * maxf(0.05, p.y - y1) / 0.5)) / log(10.0))
	var was := _hush
	_hush = true
	for j in n:
		var a := TAU * j / n + g.randf() * 0.7
		var o := Vector3(cos(a), 0, sin(a))
		var late := g.randf_range(0.06, 0.40) * minf(1.0, t1)      # (it leaves the rope there)
		var from := p + w * late - Vector3(0, 0.5 * G * late * late, 0) + o * r * 0.35
		var v0 := w + o * g.randf_range(0.03, 0.22) - Vector3(0, G * late, 0)
		arc(from, v0, y1, g.randf_range(0.005, 0.010), g.randf_range(0.016, 0.042), 5, 12, g.randf_range(0.34, 0.72), 0.30)
	_hush = was
	return Vector3(p.x + w.x * t1, y1, p.z + w.z * t1)


## the speed that carries a drop h metres up
static func up_to(h: float) -> float:
	return sqrt(2.0 * G * h)


## a column h high: the core that climbs, the mantle that falls back round it
func plume(p: Vector3, h: float, r := 0.35, r0 := 0.05) -> void:
	var a := PackedVector3Array()
	var ra := PackedFloat32Array()
	var ai := PackedFloat32Array()
	for j in 11:
		var s := j / 10.0
		a.append(p + Vector3(0, h * (1.0 - (1.0 - s) * (1.0 - s)), 0))
		ra.append(lerpf(r0, r * 0.62, pow(s, 1.4)) * (1.0 if j < 10 else 0.25))
		ai.append(lerpf(0.25, 1.0, s))
	_tube(a, ra, ai, 1.0, 9, 0.0, up_to(h) / G)
	var b := PackedVector3Array()
	var rb := PackedFloat32Array()
	var bi := PackedFloat32Array()
	for j in 11:
		var s := j / 10.0
		b.append(p + Vector3(0, h * (1.02 - 0.98 * s * s), 0))
		rb.append(r * lerpf(0.30, 1.25, sqrt(s)))
		bi.append(1.0)
	_tube(b, rb, bi, 0.42, 11, 0.3, up_to(h) / G)
	_tell("jet", p, 62.0 + 10.0 * log(maxf(0.05, h * 0.5)) / log(10.0) + 20.0 * log(r / 0.16) / log(10.0))


## a jet as one sees it: a thin core that whitens as it climbs, and at every height threads that have lost their way and fall back round it, down to y1
func jet(p: Vector3, h: float, y1: float, o := {}) -> void:
	var r: float = o.get("r", 0.16)
	var m: int = o.get("n", 26)
	var a := PackedVector3Array()
	var ra := PackedFloat32Array()
	var ai := PackedFloat32Array()
	for j in 13:
		var s := j / 12.0
		a.append(p + Vector3(0.02 * sin(j * 2.1), h * (1.0 - (1.0 - s) * (1.0 - s)), 0.02 * cos(j * 1.7)))
		ra.append(r * (0.30 + 0.70 * s) * (1.0 + 0.12 * sin(j * 1.9)) * (1.0 if j < 12 else 0.2))
		ai.append(lerpf(0.35, 1.0, sqrt(s)))
	_tube(a, ra, ai, 0.95, 10, h * 0.31, up_to(h) / G)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(h * 100.0) + m
	m = int(m * 1.5)
	_tell("jet", Vector3(p.x, y1, p.z), 62.0 + 10.0 * log(maxf(0.05, h * 0.5)) / log(10.0) + 20.0 * log(r / 0.16) / log(10.0))
	var was := _hush
	_hush = true
	for j in m:
		var th := TAU * j * 0.381966
		var s := sqrt((j + 0.5) / m)
		var from := p + Vector3(cos(th) * r * 0.5, h * lerpf(0.52, 0.99, s), sin(th) * r * 0.5)
		var w := Vector3(cos(th), 0.0, sin(th)) * rng.randf_range(0.35, 1.0) * float(o.get("wide", 1.0)) + Vector3(0, rng.randf_range(0.4, 1.9), 0)
		arc(from, w, y1, 0.05, rng.randf_range(0.10, 0.24) * (0.6 + 0.04 * h), 6, 12, rng.randf_range(0.30, 0.62), 0.75)      # (a veil of drops, not a string)
	_hush = was


## a small jet that opens like a tulip: n threads of water, h high, that come down in a ring `wide` across. For rows of them
func tulip(p: Vector3, h: float, y1: float, n := 8, wide := 0.5) -> void:
	_tell("jet", Vector3(p.x, y1, p.z), 53.0 + 10.0 * log(maxf(0.05, h / 0.6)) / log(10.0))
	_hush = true
	var up := sqrt(2.0 * G * h)
	var t := up / G + sqrt(2.0 * maxf(0.01, p.y + h - y1) / G)
	for j in n:
		var a := TAU * j / n + p.z
		var s := wide * 0.5 / t
		arc(p + Vector3(cos(a), 0, sin(a)) * 0.02, Vector3(cos(a) * s, up * (0.95 + 0.05 * sin(j * 2.6)), sin(a) * s), y1, 0.005, 0.011, 4, 14)
	arc(p, Vector3(0.02, up * 1.10, 0.01), y1, 0.007, 0.014, 5, 12)
	_hush = false


## a sheet that leaves the edge (points in order) at w and falls to y1. thin: how much one sees through it
func sheet(edge: PackedVector3Array, w: Vector3, y1: float, o := {}) -> void:
	var seg: int = o.get("seg", 8)
	var m := edge.size()
	var base := v.size()
	var L := 0.0
	var dense: float = o.get("dense", 0.9)
	for q in m:
		if q > 0:
			L += edge[q].distance_to(edge[q - 1])
		var t1 := (w.y + sqrt(maxf(0.0, w.y * w.y + 2.0 * G * (edge[q].y - y1)))) / G
		for j in seg + 1:
			var s := float(j) / seg
			var t := t1 * s
			var p := edge[q] + w * t - Vector3(0, 0.5 * G * t * t, 0)
			v.append(p)
			var d := (w - Vector3(0, G * t, 0)).normalized()
			var e := (edge[mini(q + 1, m - 1)] - edge[maxi(q - 1, 0)]).normalized()
			var nn := e.cross(d).normalized()
			n.append(nn if nn.dot(Vector3(w.x, 0.0, w.z)) >= 0.0 else -nn)
			u.append(Vector2(L * float(o.get("grain", 0.8)), s))
			c.append(Color(minf(1.0, t1 * 0.25), lerpf(float(o.get("air", 0.15)), 0.95, s * s), dense, 1.0))
	if m > 1:
		var high := maxf(0.05, edge[m / 2].y - y1)
		var land := edge[m / 2] + Vector3(w.x, 0, w.z) * sqrt(2.0 * high / G)
		_tell("fall" if high > 2.4 else "sheet", Vector3(land.x, y1, land.z), 58.0 + 10.0 * log(maxf(0.05, L * dense * 0.5 * high)) / log(10.0) + (11.0 if high > 8.0 else 0.0))
	for q in m - 1:
		for j in seg:
			var a := base + q * (seg + 1) + j
			i.append_array(PackedInt32Array([a, a + seg + 1, a + 1, a + 1, a + seg + 1, a + seg + 2]))


## -> the mesh, in the zone (o: rate, flutter, opacity, tint, foam, far, on: the node it hangs from)
func build(z: Node3D, nm: String, o := {}) -> MeshInstance3D:
	var m := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = i
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var s := ShaderMaterial.new()
	s.shader = load(JET if KFxSwitch.on("cd_jet") else RIG_JET)
	s.set_shader_parameter("flow_rate", o.get("rate", 1.5))
	s.set_shader_parameter("flutter_amp", o.get("flutter", 0.012))
	# (under a roof there is no sky for the rig's turquoise to stand against, and a jet came out dark: there it is nearly clear and nearly white)
	var sp: Dictionary = z.get("spec")
	var out := sp.is_empty() or bool(sp.get("out", false))      # (land and shells are no rooms of the plan)
	s.set_shader_parameter("opacity", o.get("opacity", 0.88 if out else 0.55))
	if o.has("tint") or not out:
		s.set_shader_parameter("water_tint", o.get("tint", Vector3(0.78, 0.90, 0.94)))
	if o.has("foam"):
		s.set_shader_parameter("foam_tint", o["foam"])
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = m
	mi.material_override = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = z.call("layers")
	mi.visibility_range_end = o.get("far", 260.0)
	mi.set_meta("heard", heard)
	(o.get("on", z) as Node3D).add_child(mi)
	return mi


## a heap of lather on whatever carries it: c its foot, a and b its half breadths, h its height
static func suds(k: Cd, c: Vector3, a: float, b: float, h: float, sd: float, key := "suds") -> void:
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		for i in 37:
			var g := TAU * i / 36.0
			var q := pow(cos(t * PI * 0.5), 0.55)
			var bump := 1.0 + 0.13 * sin(g * 3.0 + sd + t * 2.0) + 0.09 * sin(g * 5.0 - sd * 2.0 + t * 7.0) + 0.05 * absf(sin(g * 8.0 + t * 11.0 + sd))
			row.append(c + Vector3(cos(g) * a * q * bump, h * sin(t * PI * 0.5) * (1.0 + 0.10 * sin(g * 2.0 + sd) + 0.05 * sin(g * 7.0 + t * 6.0)) if j < 12 else h, sin(g) * b * q * bump))
		rows.append(row)
	k.sheet(key, rows, true, -1.0)


## the white water where something falls: a disc on the pool at p
static func foam(z: Node3D, p: Vector3, r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Plunge"
	mi.mesh = Rig._build_basin_disc(r, 24, r * 2.0, r * 2.0, "circle")
	mi.position = p
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = z.call("layers")
	mi.visibility_range_end = 140.0
	var m := ShaderMaterial.new()
	m.shader = load(PLUNGE)
	m.set_shader_parameter("plunge_local", true)
	m.set_shader_parameter("wk_plunge", Vector4(0.0, 0.0, r * 0.72, 0.0))
	m.set_shader_parameter("wk_plunge_k", Vector2(1.0 / clampf(r * 0.32, 0.18, 0.65), 0.75))
	m.set_shader_parameter("plunge_fade", Vector3(0.0, 0.0, r))
	mi.material_override = m
	z.add_child(mi)
	return mi


## drops: thrown h metres up from p, or (h 0) smoking off a fall. o: amount, spread (degrees), wide (where they start), size, far
static func spray(z: Node3D, p: Vector3, h: float, o := {}) -> GPUParticles3D:
	Rig._ensure_particle_assets()
	var g := GPUParticles3D.new()
	g.name = "Spray"
	g.position = p
	g.amount = o.get("amount", 40)
	var up := up_to(maxf(h, 0.12))
	g.lifetime = clampf(2.0 * up / G + float(o.get("more", 0.0)), 0.5, 3.4)
	g.randomness = 0.4
	g.fixed_fps = 30
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = o.get("far", 90.0)
	g.layers = z.call("layers")
	var wide: float = o.get("wide", 0.08)
	g.visibility_aabb = AABB(Vector3(-3.0 - wide, -2.5, -3.0 - wide), Vector3(6.0 + wide * 2.0, h + 5.0, 6.0 + wide * 2.0))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = wide
	m.direction = o.get("way", Vector3.UP)
	m.spread = o.get("spread", 12.0)
	m.initial_velocity_min = up * 0.78
	m.initial_velocity_max = up * 1.03
	m.gravity = Vector3(0.0, -G, 0.0)
	m.damping_min = 0.2
	m.damping_max = 0.6
	m.scale_min = 0.5 * float(o.get("size", 1.0))
	m.scale_max = 1.3 * float(o.get("size", 1.0))
	var q := Gradient.new()
	q.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	q.colors = PackedColorArray([Color(0.9, 0.97, 1.0, 0.6), Color(0.95, 0.99, 1.0, 0.8), Color(0.9, 0.97, 1.0, 0.5), Color(0.85, 0.95, 1.0, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = q
	m.color_ramp = gt
	g.process_material = m
	g.draw_pass_1 = Rig._particle_quad
	z.add_child(g)
	return g


## running water along a line on the plan: w wide, its face at y (a number, or a height for each point). UV: across, and along as it runs
static func ribbon(k: Cd, key: String, line: PackedVector2Array, w: float, y: Variant, o := {}) -> void:
	var b = k.buf(key)
	var m := line.size()
	var closed: bool = o.get("closed", false)
	var L: float = o.get("from", 0.0)
	for j in m - (0 if closed else 1):
		var p := line[j]
		var q := line[(j + 1) % m]
		var d := (q - p).normalized()
		var s := Vector2(-d.y, d.x)
		var pre := line[(j + m - 1) % m] if j > 0 or closed else p - d
		var nxt := line[(j + 2) % m] if j < m - 2 or closed else q + d
		var a := _mitre(pre, p, q) * w * 0.5
		var e := _mitre(p, q, nxt) * w * 0.5
		var ya := float(y[j]) if y is PackedFloat32Array or y is Array else float(y)
		var yb := float(y[(j + 1) % m]) if y is PackedFloat32Array or y is Array else float(y)
		var one := p.distance_to(q)
		var base: int = b.v.size()
		var T := Vector3(s.x, 0, s.y)
		var N := T.cross(Vector3(d.x * one, yb - ya, d.y * one)).normalized()
		if N.y < 0.0:
			N = -N
		for t: Array in [[p + a, ya, w * 0.5, L + a.dot(d)], [p - a, ya, -w * 0.5, L - a.dot(d)], [q - e, yb, -w * 0.5, L + one - e.dot(d)], [q + e, yb, w * 0.5, L + one + e.dot(d)]]:
			b.v.append(k.xf * Vector3((t[0] as Vector2).x, t[1], (t[0] as Vector2).y))
			b.n.append((k.xf.basis * N).normalized())
			var tt := (k.xf.basis * T).normalized()
			b.t.append_array(PackedFloat32Array([tt.x, tt.y, tt.z, 1.0]))
			b.u.append(Vector2(t[2], t[3]))
		var cw: bool = (b.v[base + 1] - b.v[base]).cross(b.v[base + 2] - b.v[base]).dot(b.n[base]) < 0.0
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
		L += one
	if key.get_slice(".", 1) in ["run", "rill", "brook", "maze", "chute", "trough", "strand"] and key.begins_with("wa."):
		var P := PackedVector3Array()
		for j in m + (1 if closed else 0):
			P.append(k.xf * Vector3(line[j % m].x, float(y[j % m]) if y is PackedFloat32Array or y is Array else float(y), line[j % m].y))
		k.streams.append([P, w])
	elif Cd.TREAD.has(key.get_slice(".", 0)) and w > 0.5:
		for j in m - (0 if closed else 1):
			var d := (line[(j + 1) % m] - line[j]).normalized()
			var s := Vector2(-d.y, d.x) * w * 0.5
			k.tread(Cd.TREAD[key.get_slice(".", 0)], PackedVector2Array([line[j] + s, line[j] - s, line[(j + 1) % m] - s, line[(j + 1) % m] + s]), float(y[j]) if y is PackedFloat32Array or y is Array else float(y))


static func _mitre(a: Vector2, b: Vector2, c2: Vector2) -> Vector2:
	var d0 := (b - a).normalized()
	var d1 := (c2 - b).normalized()
	var s0 := Vector2(-d0.y, d0.x)
	var s1 := Vector2(-d1.y, d1.x)
	var h := (s0 + s1).normalized()
	return h / maxf(0.35, h.dot(s0))
