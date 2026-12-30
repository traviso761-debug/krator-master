extends SceneTree
## DOES A WHITE SUN STILL FLASH AMONG THE GUEST'S THORNS? The Guest alone under its eight lamps, with the house's bloom and four samples a pixel, from 260 places round it.
## A sun is a black dot in the middle of a white disc: a gloss, however bright, has no hole in it.
##   python tools/harness.py lock --desc "black-ninth: white suns" --lane auto --stall 60 -- godot --path godot --resolution 640x360 --script res://black_ninth/tools/white_sun.gd
## First with the old line put back into nu_spine.gdshader (in memory only): there the test has to find suns, or it proves nothing. Then with the file as it is: there none may be.
##   after `--`:  --looks=260   --out=<folder> (the first pictures that have a sun are laid there)
## What it was: a shader is asked for points beside its triangle too when a pixel has several samples. Seen from its end a thorn's `along` is there far under 0, and exp(-along * 15) has no bound.
const Grade := preload("res://black_ninth/bn_grade.gd")
const SPINE := "res://krator/creature/nu_spine.gdshader"
const NOW := "exp(-clamp(along, 0.0, 1.0) * 15.0)"
const OLD := "exp(-along * 15.0)"
const MID := Vector3(0, 4.0, 0)      # (bn_z_deep.gd: where the Guest hangs)

var o := {"looks": "260", "out": ""}
var cam: Camera3D
var spine: Shader
var good := ""
var fault := true
var i := 0
var wait := 30
var suns: Array = []
var saved := 0
var bad := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		var q := a.trim_prefix("--").split("=", true, 1)
		o[q[0]] = q[1] if q.size() > 1 else "1"
	root.msaa_3d = Viewport.MSAA_4X
	spine = load(SPINE)
	good = spine.code
	if good.count(NOW) != 1:
		print("WHITE SUN: `%s` is not in %s: this test knows another file\n0 passed, 1 failed" % [NOW, SPINE])
		quit(1)
		return
	spine.code = good.replace(NOW, OLD)
	var r := Node3D.new()
	root.add_child(r)
	# the Guest as bn_z_deep.gd makes it (_guest)
	var con: Dictionary = (load("res://black_ninth/bn_z_deep.gd") as Script).get_script_constant_map()
	var arms: Array = []
	for a: Dictionary in con["ARMS"]:
		var b := a.duplicate(true)
		b["palm"] = (a["palm"] as Basis).orthonormalized()
		arms.append(b)
	var u: Node3D = (load("res://krator/creature/nightmare_urchin.gd") as Script).call("make", {"r": con["BALL"], "arms": arms, "auto": false, "layers": 1, "take": 0.28,
		"spines": [130, 380, 1200], "long": [0.95, 2.05], "mid": [0.32, 0.80], "short": [0.08, 0.20], "thick": 1.35, "column": 3.0, "teeth": 0.5})
	r.add_child(u)
	u.call("step", 0.5)
	# the ring's eight lamps
	for j in 8:
		var l := SpotLight3D.new()
		l.light_color = Color.from_hsv(j / 8.0, 0.75, 1.0)
		l.light_energy = 46.0
		l.spot_range = 34.0
		l.spot_angle = 33.0
		l.spot_attenuation = 0.75
		l.light_specular = 0.5
		r.add_child(l)
		l.look_at_from_position(Vector3(cos(j * TAU / 9.0), 0.12, sin(j * TAU / 9.0)) * 9.0, Vector3.ZERO)
	# the house's picture: nearly dark, and what is over 1.15 blooms
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.010)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.ambient_light_energy = 0.02
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 8.0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true
	env.adjustment_color_correction = Grade.lut(Grade.AMBER)
	var we := WorldEnvironment.new()
	we.environment = env
	r.add_child(we)
	cam = Camera3D.new()
	cam.far = 200.0
	r.add_child(cam)
	_eye()


## where look `i` stands: every third one near the platform (view 89), the others anywhere round the pit
func _eye() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 5000 + i
	var to := Vector3(g.randf_range(-1.5, 1.5), g.randf_range(-1.0, 1.0), g.randf_range(-1.5, 1.5))
	var p := Vector3.ZERO
	if i % 3 == 0:
		p = Vector3(10.65, 7.29, 4.25) - MID + Vector3(g.randf_range(-0.8, 0.8), g.randf_range(-0.5, 0.5), g.randf_range(-0.8, 0.8))
		to = Vector3(-2, 4.1, -0.6) - MID + 0.3 * to
	else:
		var a := g.randf_range(0.0, TAU)
		p = Vector3(cos(a), g.randf_range(-0.35, 0.7), sin(a)) * g.randf_range(5.0, 14.0)
	cam.look_at_from_position(p, to)
	cam.fov = g.randf_range(34.0, 66.0) if i % 3 else 60.0


func _has_sun(im: Image) -> bool:
	im.convert(Image.FORMAT_RGB8)
	var W := im.get_width()
	var H := im.get_height()
	var d := im.get_data()
	for y in range(4, H - 4):
		for x in range(4, W - 4):
			var a := (y * W + x) * 3
			if d[a] < 40 and d[a + 1] < 40 and d[a + 2] < 40:
				var ring := true
				for q: int in [a + 12, a - 12, a + 12 * W, a - 12 * W]:
					if d[q] < 170 or d[q + 1] < 170 or d[q + 2] < 170:
						ring = false
						break
				if ring:
					return true
	return false


func _process(_dt: float) -> bool:
	if cam == null:
		return true
	wait -= 1
	if wait > 0:
		return false
	var im := root.get_texture().get_image()
	if _has_sun(im):
		suns.append(i)
		if o["out"] != "" and saved < 6:
			saved += 1
			im.save_png(str(o["out"]).path_join("white_sun_%s_%03d.png" % ["old" if fault else "now", i]))
	i += 1
	wait = 1
	if i < int(o["looks"]):
		_eye()
		return false
	var ok := suns.size() > 0 if fault else suns.is_empty()
	bad += 0 if ok else 1
	print("WHITE SUN %s: %d looks, %d with a sun, at %s: %s" % ["with the old line put back" if fault else "with the file as it is", i, suns.size(), str(suns), "ok" if ok else "FAIL"])
	if fault:
		fault = false
		spine.code = good
		suns = []
		i = 0
		wait = 30
		_eye()
		return false
	print("%d passed, %d failed" % [2 - bad, bad])
	quit(1 if bad else 0)
	return true
