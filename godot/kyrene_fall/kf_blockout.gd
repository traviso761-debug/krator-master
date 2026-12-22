extends Node3D
## Kyrene's wreck, the grey blockout (openworld/kyrene-fall/PLAN.md section 5, K0): true scale, for judging size only.
## Ground: scale model 5.1's 2 km cells (ground.json), smoothed, plus the skid groove and its banks. No texture, no detail.
## Krator's curve (radius 4,800 km) and the haze are in the shader. Metres; the origin is the wreck's px 1752,1104; +x east, +z south.
##   godot --path godot res://kyrene_fall/kf_blockout.tscn -- --kf-out=<folder>     (all shots, then quits; without it, 1-7 pick a shot)

const PIN := Vector2(1752.0, 1104.0)
const AXIS := Vector2(0.5980, -0.8015)      # the way it slid: 37 degrees east of north
const RX := 3200.0                          # half its width: Kyrene's own radius
const RY := 1800.0                          # crushed: half its height
const CY := 700.0                           # the axis over the ground: the top stands 2,500 m, the keel is buried
const TAIL := -3500.0                       # the open end, m along the axis
const NOSE := 1500.0                        # where the barrel meets the end cap
const CAP := 1344.0                         # the cap's depth: Kyrene's 0.42 of a radius
const SKID := 44000.0
const HAZE := 75000.0                       # m to fade by 1/e: a dry, thick-aired day (a guess)
const SHOTS := [                            # name, metres from the open end (along the axis, across it), eye height, look height, fov
	["1_at_500m", -500.0, 260.0, 1.7, 900.0, 75.0],
	["2_at_5km", -5000.0, 900.0, 1.7, 900.0, 50.0],
	["3_at_20km", -20000.0, 3500.0, 1.7, 700.0, 40.0],
	["4_at_40km", -40000.0, 2500.0, 1.7, 700.0, 25.0],
	["5_at_80km", -47000.0, -64700.0, 1.7, 900.0, 25.0],
	["6_from_the_air", -7000.0, 8500.0, 4200.0, 500.0, 50.0],
	["7_from_the_side", 2200.0, 11000.0, 1.7, 900.0, 50.0]]

const CODE := """shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 tint : source_color = vec3(0.5);
uniform float haze = 75000.0;
varying vec3 wp;
void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec2 d = w.xz - CAMERA_POSITION_WORLD.xz;
	w.y -= dot(d, d) / 9600000.0;
	wp = w.xyz;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w;
	VERTEX = (inverse(MODEL_MATRIX) * w).xyz;
}
void fragment() {
	float t = exp(-distance(wp, CAMERA_POSITION_WORLD) / haze);
	ALBEDO = tint * t;
	EMISSION = vec3(0.60, 0.67, 0.72) * (1.0 - t);
	ROUGHNESS = 1.0;
}"""

var _h := PackedFloat32Array()
var _gw := 0
var _gh := 0
var _g0 := Vector2.ZERO
var _noise := FastNoiseLite.new()
var _shader := Shader.new()
var _cam := Camera3D.new()
var _ground := MeshInstance3D.new()
var _people := Node3D.new()


func _ready() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/ground.json"))
	_gw = int(d.w); _gh = int(d.h); _g0 = Vector2(d.x0, d.y0)
	for v in d.m:
		_h.append(float(v))
	_noise.seed = 1974
	_noise.frequency = 1.0 / 900.0
	_noise.fractal_octaves = 4
	_shader.code = CODE
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, -68, 0)       # afternoon, from the west-north-west
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 26000.0
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.60, 0.67, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.70, 0.80)
	env.ambient_light_energy = 0.45
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	_cam.near = 0.5
	_cam.far = 260000.0
	add_child(_cam)
	_ground.material_override = _mat(Color(0.55, 0.43, 0.33))
	add_child(_ground)
	add_child(_people)
	_wreck()
	_town()
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kf-out="):
			out = a.get_slice("=", 1)
	if out == "":
		_shot(1)
		return
	for i in SHOTS.size():
		_shot(i)
		for k in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % SHOTS[i][0]))
		print("shot ", SHOTS[i][0], " eye ", _cam.position, " km to the open end ", snappedf(Vector2(SHOTS[i][1], SHOTS[i][2]).length() / 1000.0, 0.1))
	get_tree().quit()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode >= KEY_1 and e.keycode < KEY_1 + SHOTS.size():
		_shot(e.keycode - KEY_1)


func _mat(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("haze", HAZE)
	return m


## (along, across) the slide in metres to world x, z
func _xz(s: float, c: float) -> Vector2:
	return AXIS * s + Vector2(-AXIS.y, AXIS.x) * c


func _cell(x: int, y: int) -> float:
	return _h[clampi(y, 0, _gh - 1) * _gw + clampi(x, 0, _gw - 1)]


func height(x: float, z: float) -> float:
	var px := x / 2000.0 + PIN.x - _g0.x
	var pz := z / 2000.0 + PIN.y - _g0.y
	var ix := floori(px)
	var iz := floori(pz)
	var rows: Array[float] = []
	for j in range(-1, 3):
		rows.append(cubic_interpolate(_cell(ix, iz + j), _cell(ix + 1, iz + j), _cell(ix - 1, iz + j), _cell(ix + 2, iz + j), px - ix))
	var h := cubic_interpolate(rows[1], rows[2], rows[0], rows[3], pz - iz)
	h += _noise.get_noise_2d(x, z) * 14.0
	var p := Vector2(x, z)
	var s := p.dot(AXIS)
	var c := absf(p.dot(Vector2(-AXIS.y, AXIS.x)))
	var run := smoothstep(-SKID, -SKID + 9000.0, s) * (1.0 - smoothstep(NOSE, NOSE + 900.0, s))
	h -= 110.0 * run * (1.0 - smoothstep(1900.0, 2900.0, c))                    # the groove
	h += 90.0 * run * exp(-pow((c - 3500.0) / 420.0, 2.0))                      # its banks
	var e := Vector2((s - NOSE) / (CAP + 500.0), c / (RX + 500.0)).length()
	if s > NOSE - 1500.0:
		h += 260.0 * exp(-pow((e - 1.0) / 0.22, 2.0)) * smoothstep(NOSE - 1500.0, NOSE + 300.0, s)   # what the nose pushed up
	return h


func _shot(i: int) -> void:
	var q: Array = SHOTS[i]
	var e := _xz(TAIL + float(q[1]), float(q[2]))
	var y := height(e.x, e.y)
	_cam.position = Vector3(e.x, y + float(q[3]), e.y)
	_cam.fov = q[5]
	var t := _xz(TAIL + (2500.0 if i > 0 else 900.0), 0.0)
	var drop := (t - e).length_squared() / 9600000.0
	_cam.look_at(Vector3(t.x, height(t.x, t.y) + float(q[4]) - drop, t.y))
	_lay_ground(e)
	for n in _people.get_children():
		n.free()
	if float(q[3]) > 10.0:
		return
	var f := (t - e).normalized()
	var r := Vector2(-f.y, f.x)
	for k in 3:                                                                 # people 1.8 m tall, 24-32 m ahead
		var w := e + f * (24.0 + 4.0 * k) + r * (2.6 + 1.3 * k)
		var b := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.height = 1.8
		cm.radius = 0.26
		b.mesh = cm
		b.material_override = _mat(Color(0.75, 0.22, 0.12))
		b.position = Vector3(w.x, _drawn(e, w) + 0.9, w.y)
		_people.add_child(b)


## the drawn ground near the eye is flat between polar rings: close enough to stand a figure on
func _drawn(_e: Vector2, w: Vector2) -> float:
	return height(w.x, w.y)


func _lay_ground(e: Vector2) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na := 300
	var nr := 210
	for j in nr:
		var rad := 0.0 if j == 0 else 1.5 * pow(200000.0 / 1.5, float(j - 1) / (nr - 2))
		for i in na:
			var a := TAU * i / na
			var x := e.x + cos(a) * rad
			var z := e.y + sin(a) * rad
			st.add_vertex(Vector3(x, height(x, z), z))
	for j in nr - 1:
		for i in na:
			var a := j * na + i
			var b := j * na + (i + 1) % na
			for v in [a, a + na, b, b, a + na, b + na]:
				st.add_index(v)
	st.generate_normals()
	_ground.mesh = st.commit()


func _hash(a: int, b: int, c: int) -> float:
	return float(hash("kyrene-wreck|%d|%d|%d" % [a, b, c]) & 0xFFFFFF) / 16777215.0


## a point of the hull: s along the axis, th round it (0 one side, PI/2 the top), k 1 at the skin
func _hull(s: float, th: float, k := 1.0) -> Vector3:
	var f := k
	if s > NOSE:
		f *= sqrt(maxf(0.0, 1.0 - pow((s - NOSE) / CAP, 2.0)))
	var sag := 1.0 - 0.16 * smoothstep(NOSE, TAIL, s) * maxf(0.0, sin(th))      # it droops toward the open end
	var w := _xz(s, cos(th) * RX * f)
	return Vector3(w.x, _base + CY + sin(th) * RY * f * sag, w.y)

var _base := 0.0


func _beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float) -> void:
	var f := (b - a).normalized()
	var u := (Vector3.UP if absf(f.y) < 0.95 else Vector3.RIGHT).cross(f).normalized() * w * 0.5
	var v := f.cross(u).normalized() * w * 0.5
	var c := [u + v, v - u, -u - v, u - v]
	for i in 4:
		var p: Vector3 = c[i]
		var q: Vector3 = c[(i + 1) % 4]
		_quad(st, a + p, a + q, b + q, b + p)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var n := (c - a).cross(b - a).normalized()
	for p in [a, b, c, a, c, d]:
		st.set_normal(n)
		st.add_vertex(p)


func _is_land(th: float) -> bool:                                               # Kyrene: three land strips, three window strips
	return fposmod(rad_to_deg(th) + 22.0, 120.0) < 60.0


## how much of the hull is gone at a place: more toward the open end and the top, in patches
func _gone(s: float, th: float) -> float:
	var p := _hull(s, th)
	var n := _noise.get_noise_3d(p.x * 0.55, p.y * 0.9, p.z * 0.55) * 1.5
	return 0.12 + 0.55 * smoothstep(NOSE, TAIL, s) + 0.16 * maxf(0.0, sin(th)) + n


func _wreck() -> void:
	_base = height(0.0, 0.0)
	var frame := SurfaceTool.new()
	var skin := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := deg_to_rad(3.0)
	var i0 := -14                                                               # -42 degrees: below the ground
	var i1 := 74
	# what is still there, then only what still holds on: a flood from the ground and from the end cap's ring
	var ring := {}                                                              # Vector2i(j, i): the ring's piece from i to i + 1
	var lon := {}                                                               # Vector2i(j, i): the longeron from ring j to j + 1
	for j in 11:
		for i in range(i0, i1):
			if _gone(TAIL + 500.0 * j, i * step) <= 0.98:
				ring[Vector2i(j, i)] = true
			if i % 4 == 0 and j < 10 and _gone(TAIL + 500.0 * j + 250.0, i * step) < 0.86:
				lon[Vector2i(j, i)] = true
	var held := {}
	var queue: Array[Vector2i] = []
	for j in 11:
		for i in range(i0, i1 + 1):
			if j == 10 or _hull(TAIL, i * step).y < _base - 60.0:
				held[Vector2i(j, i)] = true
				queue.append(Vector2i(j, i))
	while not queue.is_empty():
		var n: Vector2i = queue.pop_back()
		for e in [[n, Vector2i(0, 1), ring], [n + Vector2i(0, -1), Vector2i(0, -1), ring], [n, Vector2i(1, 0), lon], [n + Vector2i(-1, 0), Vector2i(-1, 0), lon]]:
			var to: Vector2i = n + e[1]
			if e[2].has(e[0]) and not held.has(to):
				held[to] = true
				queue.append(to)
	var dropped := 0
	for k in ring.keys():
		if not held.has(k):
			ring.erase(k)
			dropped += 1
	for k in lon.keys():
		if not held.has(k):
			lon.erase(k)
			dropped += 1
	print("frame pieces ", ring.size() + lon.size(), ", left out as floating ", dropped)
	for k: Vector2i in ring:
		_beam(frame, _hull(TAIL + 500.0 * k.x, k.y * step, 0.985), _hull(TAIL + 500.0 * k.x, k.y * step + step * 1.05, 0.985), 62.0)
	for k: Vector2i in lon:
		_beam(frame, _hull(TAIL + 500.0 * k.x, k.y * step, 0.985), _hull(TAIL + 500.0 * k.x + 505.0, k.y * step, 0.985), 34.0)
	var plate := {}                                                             # Vector2i(j, i): 125 m by 3 degrees
	var on := {}
	var pq: Array[Vector2i] = []
	for i in range(i0, i1):
		for j in 40:
			var s := TAIL + 125.0 * j
			if _is_land(i * step):
				if _gone(s, i * step) + 0.18 * (_hash(i, j, 1) - 0.5) < 0.66:
					var c := Vector2i(j, i)
					plate[c] = true
					var r := j / 4
					if (j % 4 == 0 and ring.has(Vector2i(r, i))) or (j % 4 == 3 and ring.has(Vector2i(r + 1, i))) or lon.has(Vector2i(r, i)) or lon.has(Vector2i(r, i + 1)):
						on[c] = true
						pq.append(c)
			elif j % 2 == 0:                                                    # a mullion spans two longerons or is gone
				var l := floori(i / 4.0) * 4
				if lon.has(Vector2i(j / 4, l)) and lon.has(Vector2i(j / 4, l + 4)) and _gone(s, (l + 2) * step) < 0.62:
					_beam(frame, _hull(s, i * step), _hull(s, (i + 1) * step), 11.0)
	while not pq.is_empty():
		var n: Vector2i = pq.pop_back()
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if plate.has(n + o) and not on.has(n + o):
				on[n + o] = true
				pq.append(n + o)
	for c: Vector2i in on:
		var s := TAIL + 125.0 * c.x
		var th: float = c.y * step
		_quad(skin, _hull(s, th), _hull(s + 125.0, th), _hull(s + 125.0, th + step), _hull(s, th + step))
	for i in range(i0, i1, 2):                                                  # the end cap: ribs to the hub, and plate between
		for j in 14:
			var s := NOSE + CAP * sin(PI / 2 * j / 14.0) * 0.985
			var s2 := NOSE + CAP * sin(PI / 2 * (j + 1) / 14.0) * 0.985
			if i % 4 == 0:
				_beam(frame, _hull(s, i * step, 0.985), _hull(s2, i * step, 0.985), 46.0)
			if _gone(NOSE, i * step) + 0.35 * (_noise.get_noise_2d(i * 260.0, j * 260.0) + 0.5) < 0.62:
				_quad(skin, _hull(s, i * step), _hull(s2, i * step), _hull(s2, (i + 2) * step), _hull(s, (i + 2) * step))
	var hub_a := _hull(NOSE + CAP, 0.0, 0.0)
	var hub_b := _hull(NOSE - 500.0, 0.0, 0.0)
	_drum(frame, hub_b, hub_a, 260.0)
	var g := _xz(TAIL + 1300.0, 330.0)
	_drum(frame, hub_b, Vector3(g.x, height(g.x, g.y) - 20.0, g.y), 34.0)        # the sun tube, snapped and fallen to the floor
	_add(frame, Color(0.36, 0.35, 0.34))
	_add(skin, Color(0.62, 0.60, 0.57))


func _drum(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void:
	var f := (b - a).normalized()
	var u := Vector3.UP.cross(f).normalized() * r
	var v := f.cross(u).normalized() * r
	for i in 24:
		var p := u * cos(TAU * i / 24) + v * sin(TAU * i / 24)
		var q := u * cos(TAU * (i + 1) / 24) + v * sin(TAU * (i + 1) / 24)
		_quad(st, a + p, a + q, b + q, b + p)
		_quad(st, a, a + p, a + q, a)
		_quad(st, b, b + q, b + p, b)


## a stand-in town of 420 m, for size: houses 8 m wide and 6 m high, a wall 9 m high, inside the open end
func _town() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-9, 10):
		for j in range(-9, 10):
			var o := Vector2(i * 21.0 + 7.0 * _hash(i, j, 2), j * 21.0 + 7.0 * _hash(i, j, 3))
			if o.length() > 195.0 or _hash(i, j, 4) < 0.15:
				continue
			var p := _xz(TAIL + 650.0 + o.x, 700.0 + o.y)
			var y := height(p.x, p.y)
			_beam(st, Vector3(p.x, y - 3.0, p.y), Vector3(p.x, y + 5.0 + 4.0 * _hash(i, j, 5), p.y), 9.0)
	for i in 72:
		var a := _xz(TAIL + 650.0 + 215.0 * cos(TAU * i / 72), 700.0 + 215.0 * sin(TAU * i / 72))
		var b := _xz(TAIL + 650.0 + 215.0 * cos(TAU * (i + 1) / 72), 700.0 + 215.0 * sin(TAU * (i + 1) / 72))
		_beam(st, Vector3(a.x, height(a.x, a.y) + 4.0, a.y), Vector3(b.x, height(b.x, b.y) + 4.0, b.y), 10.0)
	_add(st, Color(0.80, 0.66, 0.42))


func _add(st: SurfaceTool, c: Color) -> void:
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _mat(c)
	m.extra_cull_margin = 16000.0
	add_child(m)
