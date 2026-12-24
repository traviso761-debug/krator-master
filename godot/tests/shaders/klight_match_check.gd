extends SceneTree
## lib/klight's klight_std against Godot's own light (SHADER-PARITY.md row 1). A ball under one sun and an ambient sky is
## drawn twice per case, once on a shader with no light() (the engine's Burley + Schlick-GGX + back light) and once on
## the same shader with light() = klight_std, and the two pictures are compared pixel by pixel. With k_cloud_shade_on
## at 0 the custom light must equal the built-in: a shader moved onto klight changes nothing until the clouds shade it.
## The negative: the same pair with the cloud shade forced to 0.5 must differ.
##   godot --path godot --script res://tests/shaders/klight_match_check.gd [-- --out=<dir>]   (a GPU: never --headless)

const BODY := """
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform vec3 t_c = vec3(0.6);
uniform float t_r = 0.6;
uniform float t_m = 0.0;
uniform float t_bl = 0.0;
uniform float t_sp = 0.5;
uniform float force_shade = 1.0;
"""
const FRAG_STD := "void fragment() { ALBEDO = t_c; ROUGHNESS = t_r; METALLIC = t_m; BACKLIGHT = vec3(t_bl); SPECULAR = t_sp; }\n"
const FRAG_K := """
#include "res://shaders/lib/klight.gdshaderinc"
void fragment() { ALBEDO = t_c; ROUGHNESS = t_r; METALLIC = t_m; BACKLIGHT = vec3(t_bl); SPECULAR = t_sp; k_specular = t_sp; k_sun_shade = force_shade; }
void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
"""
const CASES := [
	{"c": Vector3(0.6, 0.6, 0.6), "r": 0.6, "m": 0.0, "bl": 0.0},
	{"c": Vector3(0.8, 0.2, 0.1), "r": 0.25, "m": 0.0, "bl": 0.0, "sp": 0.16},
	{"c": Vector3(0.9, 0.7, 0.3), "r": 0.35, "m": 1.0, "bl": 0.0, "tol": 0.02, "tol_max": 0.11},   # metals: the engine's multi-scatter term is not written out (lib/klight)
	{"c": Vector3(0.2, 0.5, 0.1), "r": 0.8, "m": 0.0, "bl": 0.5},
	{"c": Vector3(0.5, 0.5, 0.5), "r": 1.0, "m": 0.0, "bl": 0.0},
]
const TOL_MEAN := 0.004   # mean absolute difference over the ball, 0..1 a channel
const TOL_MAX := 0.06     # worst pixel

var ball: MeshInstance3D
var step := 0
var frames := 0
var shots: Array = []
var out_dir := ""
var sun: DirectionalLight3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	RenderingServer.global_shader_parameter_set("atm_sun_dir", Vector3(0.4, 0.75, 0.3).normalized())
	RenderingServer.global_shader_parameter_set("k_cloud_shade_on", 0.0)
	root.size = Vector2i(512, 512)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position = Vector3(0, 0, 3.2)
	cam.current = true
	sun = DirectionalLight3D.new()
	root.add_child(sun)
	sun.look_at_from_position(Vector3.ZERO, -Vector3(0.4, 0.75, 0.3).normalized(), Vector3.UP)
	sun.light_energy = 2.0
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.4, 0.5)
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	ball = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radial_segments = 96
	sm.rings = 48
	ball.mesh = sm
	root.add_child(ball)
	_set_material()


func _material(k: bool, cs: Dictionary, shade: float) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type spatial;\n" + BODY + (FRAG_K if k else FRAG_STD)
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("t_c", cs["c"])
	m.set_shader_parameter("t_r", cs["r"])
	m.set_shader_parameter("t_m", cs["m"])
	m.set_shader_parameter("t_bl", cs["bl"])
	m.set_shader_parameter("t_sp", cs.get("sp", 0.5))
	m.set_shader_parameter("force_shade", shade)
	return m


## steps: for each case, built-in, klight, then (the first case only) klight at shade 0.5
func _set_material() -> void:
	var ci := step / 2
	if ci < CASES.size():
		ball.material_override = _material(step % 2 == 1, CASES[ci], 1.0)
	else:
		ball.material_override = _material(true, CASES[0], 0.5)


func _process(_d: float) -> bool:
	frames += 1
	if frames < 8:
		return false
	var img := root.get_texture().get_image()
	shots.append(img)
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
		img.save_png(out_dir.path_join("klight-%02d.png" % step))
	step += 1
	frames = 0
	if step > CASES.size() * 2:
		_report()
		quit(0 if _ok else 1)
		return true
	_set_material()
	return false


var _ok := true

func _diff(a: Image, b: Image) -> Vector2:
	var s := 0.0
	var mx := 0.0
	var n := 0
	for y in range(0, a.get_height(), 2):
		for x in range(0, a.get_width(), 2):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if ca.r + ca.g + ca.b < 0.16 and cb.r + cb.g + cb.b < 0.16:
				continue   # the background
			var d := maxf(absf(ca.r - cb.r), maxf(absf(ca.g - cb.g), absf(ca.b - cb.b)))
			s += d
			mx = maxf(mx, d)
			n += 1
	return Vector2(s / maxf(1.0, float(n)), mx)


func _report() -> void:
	for ci in CASES.size():
		var d := _diff(shots[ci * 2], shots[ci * 2 + 1])
		var ok := d.x <= float(CASES[ci].get("tol", TOL_MEAN)) and d.y <= float(CASES[ci].get("tol_max", TOL_MAX))
		_ok = _ok and ok
		print("klight case %d %s: mean %.4f max %.4f %s" % [ci, str(CASES[ci]), d.x, d.y, "ok" if ok else "FAIL"])
	var dn := _diff(shots[1], shots[CASES.size() * 2])
	var neg_ok := dn.x > TOL_MEAN * 4.0
	_ok = _ok and neg_ok
	print("klight negative (shade 0.5): mean %.4f %s" % [dn.x, "differs, ok" if neg_ok else "FAIL: the shade did nothing"])
	print("klight_match_check: %s" % ("PASS" if _ok else "FAIL"))
