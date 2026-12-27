extends SceneTree
## THE FAR CARD BESIDE ITS TREE (the owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the darker
## foreground green"): past 320 m a tree is drawn as a flat card (krator/lplant/lplant_swap.gd, the far tier). Here each species' mid mesh and its
## card stand in the same place, as many pixels tall as in the game, under seven lights; the card's mean colour has to be the tree's.
## Needs a renderer (not --headless):
##   godot --path godot --script res://tests/lplant/far_card_look.gd -- [--only=ginkgo,agatetree] [--out=<folder for the sheets>] [--print]
##   [--far=330] [--card=alpha_test:0.4,parallax_k:0.8 (the card's own values, to tune them)]
##   [--green=0.0943,0.1577,0.0338,0.6 (the grass's own colour, linear, and how far leaves go to it: shaders/lib/land_green.gdshaderinc; these are Xanadu's)]
const LL := preload("res://krator/lplant/lplant_lib.gd")
const SW := preload("res://krator/lplant/lplant_swap.gd")
const XA := preload("res://krator/lplant/lplant_xanadu.gd")
const PX := 192
const PX_RAD := 965.0           # pixels a radian: 900 rows at 50 degrees
## the sun: [its bearing from the eye's way (0: behind the eye, 180: behind the tree), its height, its strength]
const SUNS := [[20.0, 14.0, 2.16], [35.0, 45.0, 2.16], [90.0, 14.0, 2.16], [-80.0, 40.0, 2.16], [180.0, 12.0, 2.16], [150.0, 45.0, 2.16], [0.0, 90.0, 0.0]]
## Oidong's and the High Rift's own (xanadu/xa_oh.gd, WOODY_SPECIES), cards past 320 m since 2026-12-27
const OI := ["oi.shangri_cherry", "oi.rift_larch", "oi.temple_cedar", "oi.jade_bamboo"]
const NAMES := ["low, behind the eye", "high, behind the eye", "low, from the side", "high, from the side", "low, behind the tree", "high, behind the tree", "shade"]
## how far the card's mean may be from the tree's: a species' over all lights, and in any one of them (as a factor)
const NEAR_ALL := 1.18
const NEAR_ONE := 1.45

var passed := 0
var failed := 0
var _vp: SubViewport
var _cam: Camera3D
var _sun: DirectionalLight3D
var _env: Environment


func ok(what: String, good: bool) -> void:
	print(("ok   " if good else "FAIL ") + what)
	if good:
		passed += 1
	else:
		failed += 1


func _arg(k: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return ""


func _initialize() -> void:
	_go()


func _go() -> void:
	if DisplayServer.get_name() == "headless":
		print("far_card_look: nothing to draw with (--headless): not run")
		quit(0)
		return
	_vp = SubViewport.new()
	_vp.size = Vector2i(PX, PX)
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.use_hdr_2d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(_vp)
	_env = Environment.new()
	_env.background_mode = Environment.BG_CLEAR_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.51, 0.61, 0.72)
	_env.ambient_light_energy = 1.0
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = _env
	_vp.add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.light_color = Color(1.0, 0.93, 0.82)
	_vp.add_child(_sun)
	_cam = Camera3D.new()
	_cam.fov = rad_to_deg(2.0 * atan(PX * 0.5 / PX_RAD))
	_cam.far = 4000.0
	_vp.add_child(_cam)
	var only := _arg("--only").split(",", false)
	var out := _arg("--out")
	var keys: Array = only if not only.is_empty() else Array(XA.keys()).filter(func(k: String) -> bool: return not XA.keeps_kit(k)) + OI
	var say := OS.get_cmdline_user_args().has("--print")
	var green := _arg("--green").split_floats(",", false)
	if green.size() == 4:
		RenderingServer.global_shader_parameter_set("land_green", Vector4(green[0], green[1], green[2], green[3]))
	for key: String in keys:
		await _species(key, out, say)
	print("far_card_look: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _species(key: String, out: String, say: bool) -> void:
	var sp: Dictionary = XA.SPECIES.get(key, {})
	var h: Array = sp.get("H", [12.0, 12.0])
	var H := 0.0 if key.contains(".") else (float(h[0]) + float(h[1])) * 0.5      # (0: as tall as it is grown)
	var pk := "look|%s|1" % key
	var protos := {pk: {"H": H, "parts": [{}]}}
	var st: Dictionary = SW.adopt(protos, SW.bake([[key, pk, 2, H, 0]], 7))
	var fk := str((st["far"] as Dictionary).get(pk, ""))
	if fk == "":
		ok("%s has a far card" % key, false)
		return
	H = float(protos[pk]["H"])
	var tree := _stand((protos[pk]["parts"] as Array)[0])
	var card := _stand((protos[fk]["parts"] as Array)[0])
	for kv: String in _arg("--card").split(",", false):
		(card.material_override as ShaderMaterial).set_shader_parameter(kv.get_slice(":", 0), kv.get_slice(":", 1).to_float())
	var far := _arg("--far")
	_cam.look_at_from_position(Vector3(0.0, 2.0, far.to_float() if far != "" else 330.0), Vector3(0.0, minf(H * 0.5, 40.0), 0.0))
	var worst := 1.0
	var worst_at := ""
	var sum_t := Vector3.ZERO
	var sum_c := Vector3.ZERO
	var strip: Array = []
	for i in SUNS.size():
		var s: Array = SUNS[i]
		var a := deg_to_rad(float(s[0]))
		var e := deg_to_rad(float(s[1]))
		var to_sun := Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))
		_sun.light_energy = float(s[2])
		_sun.visible = float(s[2]) > 0.0
		_sun.look_at_from_position(to_sun * 10.0, Vector3.ZERO, Vector3.UP if absf(to_sun.y) < 0.99 else Vector3.RIGHT)
		RenderingServer.global_shader_parameter_set("atm_sun_dir", to_sun)
		var t := await _mean(tree, card)
		var c := await _mean(card, tree)
		strip.append([t[2], c[2]])
		sum_t += t[0]
		sum_c += c[0]
		var f := _factor(c[0], t[0])
		if f > worst:
			worst = f
			worst_at = NAMES[i]
		if say:
			print("   %-22s tree %s  card %s  card over tree %s   covers %.0f and %.0f px" % [NAMES[i], _v(t[0]), _v(c[0]), _v(c[0] / t[0].max(Vector3.ONE * 1e-4)), t[1], c[1]])
	var all := _factor(sum_c, sum_t)
	ok("%-14s the card's mean colour is the tree's: within %.2f over all lights, %.2f at worst (%s)" % [key, all, worst, worst_at], all <= NEAR_ALL and worst <= NEAR_ONE)
	if out != "":
		_sheet(out.path_join("card_%s.png" % key), strip)
	tree.queue_free()
	card.queue_free()


func _stand(part: Dictionary) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = part["mesh"]
	mi.material_override = part["material"]
	mi.visible = false
	_vp.add_child(mi)
	return mi


## [the mean colour where it is drawn, how many pixels that is, the picture]
func _mean(shown: Node3D, hidden: Node3D) -> Array:
	shown.visible = true
	hidden.visible = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := _vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBAF)
	var d := img.get_data().to_float32_array()
	var s := Vector3.ZERO
	var n := 0.0
	for i in d.size() / 4:
		if d[i * 4 + 3] > 0.5:
			s += Vector3(d[i * 4], d[i * 4 + 1], d[i * 4 + 2])
			n += 1.0
	return [s / maxf(n, 1.0), n, img]


## the most any channel is off, as a factor, weighed by how much the eye makes of it (a leaf's blue is a tenth of its green)
static func _factor(a: Vector3, b: Vector3) -> float:
	var y := Vector3(0.2126, 0.7152, 0.0722)
	var lum := a.dot(y) / maxf(b.dot(y), 1e-5)
	var f := maxf(lum, 1.0 / maxf(lum, 1e-5))
	# and the hue: each channel against the brightness it has
	for k in 3:
		var q := (a[k] / maxf(a.dot(y), 1e-5)) / maxf(b[k] / maxf(b.dot(y), 1e-5), 1e-3)
		var w := 0.5 if k == 2 else 1.0
		f = maxf(f, 1.0 + (maxf(q, 1.0 / maxf(q, 1e-3)) - 1.0) * w)
	return f


static func _v(v: Vector3) -> String:
	return "(%.3f %.3f %.3f)" % [v.x, v.y, v.z]


## the trees over their cards, a light a column, as the game shows them (a plain curve), twice as large
func _sheet(path: String, strip: Array) -> void:
	var o := Image.create(PX * strip.size(), PX * 2, false, Image.FORMAT_RGB8)
	o.fill(Color(0.62, 0.68, 0.74))
	for i in strip.size():
		for r in 2:
			var im: Image = strip[i][r]
			for y in PX:
				for x in PX:
					var c := im.get_pixel(x, y)
					if c.a > 0.5:
						o.set_pixel(i * PX + x, r * PX + y, Color(minf(c.r, 1.0), minf(c.g, 1.0), minf(c.b, 1.0)).linear_to_srgb())
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	o.resize(o.get_width() * 2, o.get_height() * 2, Image.INTERPOLATE_NEAREST)
	o.save_png(path)
