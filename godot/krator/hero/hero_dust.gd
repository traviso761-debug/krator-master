extends MultiMeshInstance3D
# Dust from the hero's feet: fine earth thrown up where a boot comes down or pushes off, carried by the air, lit through by a
# low sun. A few dozen soft quads in one draw, moved here; none at all where there is no loose earth.
#   var d := HeroDust.new(); add_child(d); d.setup(earth); HeroLight.bind(d.material, L)
#   d.step(dt, hero)                      # every frame, after the hero's own step. earth: Callable (x, z) -> 0..1, how loose

const MOST := 112
const SHADER := preload("res://shaders/hero/hero_dust.gdshader")

var material: ShaderMaterial
var live := 0
var _earth := Callable()
var _p := PackedVector3Array()
var _v := PackedVector3Array()
var _a := PackedVector4Array()             # age, life, end size, strength
var _g := PackedFloat32Array()             # the ground's height under it
var _s := PackedFloat32Array()             # a number of its own
var _next := 0
var _down := [true, true]
var _buf := PackedFloat32Array()
var _rng := RandomNumberGenerator.new()
var _drift := Vector3.ZERO


func setup(earth: Callable) -> void:
	_earth = earth
	_rng.seed = 7
	_p.resize(MOST)
	_v.resize(MOST)
	_a.resize(MOST)
	_g.resize(MOST)
	_s.resize(MOST)
	_buf.resize(MOST * 16)
	material = ShaderMaterial.new()
	material.shader = SHADER
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	q.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = q
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true


func _puff(at: Vector3, push: Vector3, n: int, speed: float, earth: float) -> void:
	for i in n:
		var k := _next
		_next = (_next + 1) % MOST
		var th := _rng.randf() * TAU
		var out := Vector3(cos(th), 0.0, sin(th))
		_p[k] = at + out * _rng.randf() * 0.09 + Vector3(0, 0.02, 0)
		_v[k] = push * _rng.randf_range(0.4, 1.0) + out * _rng.randf_range(0.10, 0.22) * (0.8 + 0.5 * speed) + Vector3(0, _rng.randf_range(0.10, 0.34) * (0.6 + 0.35 * speed), 0)
		_a[k] = Vector4(0.0, _rng.randf_range(0.7, 1.7), _rng.randf_range(0.10, 0.20) * (0.8 + 0.42 * speed), earth * clampf(0.030 + 0.050 * speed, 0.0, 0.24) * _rng.randf_range(0.5, 1.0))
		_g[k] = at.y
		_s[k] = _rng.randf()


func step(dt: float, hero: Node3D) -> void:
	if dt <= 0.0:
		return
	var m: RefCounted = hero.motion
	var ahead: Vector3 = hero.global_basis.z
	for s in 2:
		var now: bool = m._held[s]
		if now != _down[s] and m.speed > 0.5:
			var at: Vector3 = hero.global_transform * (m.soles(s)[0 if now else 1] as Vector3)
			var loose: float = clampf(_earth.call(at.x, at.z), 0.0, 1.0)
			if loose > 0.05:
				if now:
					_puff(at, ahead * 0.10 * m.speed, 2 + int(m.speed * 1.8), m.speed, loose)
				elif m.speed > 1.8:                          # pushing off, he throws it behind him
					_puff(at, -ahead * 0.34 * m.speed, 1 + int(m.speed * 1.4), m.speed, loose)
		_down[s] = now
	var air: Vector3 = hero.wind
	_drift += air * 0.45 * dt
	material.set_shader_parameter("drift", _drift)
	live = 0
	for k in MOST:
		var a := _a[k]
		if a.y <= 0.0 or a.x >= a.y:
			continue
		a.x += dt
		_a[k] = a
		var drag := exp(-dt / 0.22)
		_v[k] = (_v[k] - air * 0.45) * drag + air * 0.45 + Vector3(0, -0.05 * dt, 0)
		_p[k] += _v[k] * dt
		if a.x >= a.y:
			continue
		var u := a.x / a.y
		var size := lerpf(0.045, a.z, sqrt(u))
		_p[k].y = maxf(_p[k].y, _g[k] + size * 0.25)
		var o := live * 16
		_buf[o] = size
		_buf[o + 1] = 0.0
		_buf[o + 2] = 0.0
		_buf[o + 3] = _p[k].x
		_buf[o + 4] = 0.0
		_buf[o + 5] = size
		_buf[o + 6] = 0.0
		_buf[o + 7] = _p[k].y
		_buf[o + 8] = 0.0
		_buf[o + 9] = 0.0
		_buf[o + 10] = size
		_buf[o + 11] = _p[k].z
		_buf[o + 12] = u
		_buf[o + 13] = _s[k]
		_buf[o + 14] = a.w
		_buf[o + 15] = _p[k].y - _g[k]
		live += 1
	multimesh.visible_instance_count = live
	if live > 0:
		multimesh.buffer = _buf
