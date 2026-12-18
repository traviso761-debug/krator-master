extends SceneTree
## The ground's control map (krator/kground_ctl.gd, esper/es_ground_ctl_bake.gdshader), on a GPU (windowed: a bake is drawn):
##   python tools/harness.py lock --lane arc -- godot --path godot --gpu-index 1 --script res://tests/ground_ctl_test.gd
## Bakes a box at a known corner and reads it back: each sampled texel of the macro, desert and relief tiles equals the field
## worked out here at the texel's centre (a GDScript twin of es_ground_fields.gdshaderinc vn, to the bit of its hash), within
## a half float's rounding; the negative: the same texel read one row off (the map flipped) does not.

var fails := 0
var ctl: KGroundCtl = null
var mat: ShaderMaterial = null
var frame := 0
const CORNER := Vector2(-3517.0, 1288.0)
const NOFF := Vector2(4000.0, -8000.0)


func _ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if not c:
		fails += 1


static func _fin(h: int) -> float:
	h &= 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = h ^ (h >> 16)
	return float(h & 16777215) / 16777215.0


static func vn(p: Vector2) -> float:
	var ix := floori(p.x)
	var iz := floori(p.y)
	var f := p - Vector2(ix, iz)
	var u := f * f * (Vector2(3, 3) - 2.0 * f)
	var x0 := (ix * 73856093) & 0xFFFFFFFF
	var x1 := (x0 + 73856093) & 0xFFFFFFFF
	var z0 := (iz * 19349663) & 0xFFFFFFFF
	var z1 := (z0 + 19349663) & 0xFFFFFFFF
	var a := _fin(x0 ^ z0)
	var b := _fin(x1 ^ z0)
	var c := _fin(x0 ^ z1)
	var d := _fin(x1 ^ z1)
	return lerpf(lerpf(a, b, u.x), lerpf(c, d, u.x), u.y)


static func macro(w: Vector2, ms: float) -> float:
	return vn(w * ms) * 0.6 + vn(w * ms * 3.7) * 0.4


static func m2(w: Vector2) -> float:
	return vn(w * 0.0011 + Vector2(17, 5)) * 0.6 + vn(w * 0.0062 + Vector2(3, 41)) * 0.4


static func relief(q: Vector2, oc: int) -> Vector3:
	var wl := [160.0, 60.0, 24.0][oc] as float
	var p := q / wl + Vector2(41, 3) * float(oc + 1)
	var e := 0.07
	var r0 := 1.0 - absf(vn(p) * 2.0 - 1.0)
	var rx := 1.0 - absf(vn(p + Vector2(e, 0)) * 2.0 - 1.0)
	var rz := 1.0 - absf(vn(p + Vector2(0, e)) * 2.0 - 1.0)
	var amp := [1.6, 0.9, 0.5][oc] as float
	return Vector3((rx - r0) / e * amp, (rz - r0) / e * amp, 1.0 - r0)


func _initialize() -> void:
	mat = ShaderMaterial.new()
	mat.shader = preload("res://esper/es_ground.gdshader")
	mat.set_shader_parameter("macro_scale", 0.0035)
	mat.set_shader_parameter("noise_off", NOFF)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	# the eye at the box's middle, so the corner is CORNER
	cam.global_position = Vector3(CORNER.x + 512.0, 10.0, CORNER.y + 512.0)
	ctl = KGroundCtl.new()
	ctl.mat = mat
	root.add_child(ctl)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	var st := ctl.state()
	_ok(int(st["bakes"]) == 1 and int(st["pending"]) < 0 and float(mat.get_shader_parameter("ctl_on")) > 0.5,
		"one bake, drawn, and the map on (%s)" % str(st))
	var box: Vector4 = st["box"]
	_ok(Vector2(box.x, box.y).is_equal_approx(CORNER), "the box's corner on the metre grid (%s)" % str(Vector2(box.x, box.y)))
	var img: Image = (mat.get_shader_parameter("ctl_tex") as Texture2D).get_image()
	_ok(img.get_width() == 1024 * 7 and img.get_height() == 1024, "the map: seven 1024 px tiles (%dx%d, format %d)" % [img.get_width(), img.get_height(), img.get_format()])
	var worst := 0.0
	var flip_sum := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for k in 60:
		var i := rng.randi_range(1, 1022)
		var j := rng.randi_range(1, 1022)
		var w := CORNER + Vector2(i + 0.5, j + 0.5)
		var c0 := img.get_pixel(i, j)
		var r1 := img.get_pixel(5 * 1024 + i, j)
		var want_r := relief(w + NOFF, 1)
		var d := maxf(absf(c0.r - macro(w, 0.0035)), absf(c0.g - m2(w)))
		d = maxf(d, maxf(absf(r1.r - want_r.x) / 4.0, absf(r1.b - want_r.z)))
		worst = maxf(worst, d)
		# the negative: the texel the other way up
		var cf := img.get_pixel(i, 1023 - j)
		flip_sum += maxf(absf(cf.r - macro(w, 0.0035)), absf(cf.g - m2(w)))
	_ok(worst < 0.004, "60 texels of the macro, desert and 60 m relief tiles are the fields at their centres (worst %.5f)" % worst)
	_ok(flip_sum / 60.0 > 0.01, "(negative) read the other way up they are not (mean %.5f)" % (flip_sum / 60.0))
	print("ground_ctl: %d failed" % fails)
	quit(1 if fails else 0)
	return true
