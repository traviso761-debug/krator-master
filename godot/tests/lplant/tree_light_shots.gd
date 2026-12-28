extends SceneTree
## The tree shader's light() under several lights (shaders/realistic_tree.gdshader), on the GPU, never headless:
##   git show <old commit>:godot/shaders/realistic_tree.gdshader > <old.gdshader>
##   python tools/harness.py lock --priority --lane rtx -- <godot> --path godot --resolution 1280x720 \
##       --script res://tests/lplant/tree_light_shots.gd -- --out=<dir> [--before=<old.gdshader>]
## KLPLANT trees under the world's own sky (krator/sky.gd: the sun and the Giant's shine), a campfire and a spot lamp
## beside the near ones. Each view is drawn with the shader as it is and, with --before, as it was: <view>.after.png,
## <view>.before.png. The clock is stopped, so two frames of one state are the same frame. Checks on the pictures:
##   sun only          the new shader draws what the old one did (needs --before)
##   lamp off / on     a crown out of the lamps' range does not change (the old shader's does: the negative)
##   the camp          lighting the lamps darkens no pixel (light only adds; the old shader's does by night: the negative)
##   away from lamps   the night draws as it did (needs --before)
## --sweep=<k,k,...> also draws the camp and the forest by day at other values of the sky's leaf_sun.

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const SkyScript := preload("res://krator/sky.gd")

const DAY := 13.0
const NIGHT := 0.5
const SETTLE := 45                # frames: the sky's radiance is drawn over several
const SWAP := 20                  # frames after the shader's code changes

var shader: Shader = KLPlantLib.SHADER   # the one every tree material holds: its code is swapped in place
var out_dir := ""
var before_code := ""
var sweep: PackedFloat64Array = []
var after_code := ""
var sky: Node3D = null
var cam: Camera3D = null
var lamps: Array[Light3D] = []
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s %s%s" % ["ok  " if good else "FAIL", name, (": " + detail) if detail != "" else ""])


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--before="):
			before_code = FileAccess.get_file_as_string(a.get_slice("=", 1))
		elif a.begins_with("--sweep="):
			sweep = a.get_slice("=", 1).split_floats(",")
	_run()


func _tree(species: String, v: int, at: Vector3) -> void:
	var vd: Dictionary = KLPlantLib.variants(species, 7, 2, 2)[v]
	var mi := MeshInstance3D.new()
	mi.mesh = vd["meshes"][0]
	mi.material_override = vd["material"]
	mi.position = at
	root.add_child(mi)


func _build() -> void:
	sky = SkyScript.new()
	sky.set("screen_clouds", false)
	sky.set("cloud_quality", "off")
	sky.set("hour", DAY)
	root.add_child(sky)
	var gr := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600.0, 600.0)
	gr.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.30, 0.30, 0.18)
	gm.roughness = 0.95
	gr.material_override = gm
	root.add_child(gr)
	# the camp: low crowns by the fire, tall violet ones behind it
	_tree("bush", 0, Vector3(-2.6, 0, -0.6))
	_tree("bush", 1, Vector3(2.8, 0, -1.2))
	_tree("xa.topiary", 0, Vector3(-8.0, 0, -5.0))
	_tree("hazeblossom", 0, Vector3(8.5, 0, -6.0))
	_tree("xa.amethystgiant", 0, Vector3(-3.0, 0, -24.0))
	_tree("xa.amethystgiant", 1, Vector3(17.0, 0, -27.0))
	_tree("xa.ginkgo", 0, Vector3(-22.0, 0, -28.0))
	# the forest, 200 m from any lamp
	var sp := ["xa.amethystgiant", "xa.ginkgo", "xa.topiary", "hazeblossom"]
	for i in range(16):
		_tree(sp[(i * 3 + i / 4) % 4], i % 2, Vector3(200.0 + (i % 4) * 15.0 - 22.0 + (i / 4) * 3.0, 0, -10.0 - (i / 4) * 16.0))
	var fire := OmniLight3D.new()
	fire.light_color = Color(1.0, 0.55, 0.2)
	fire.light_energy = 3.0
	fire.omni_range = 9.0
	fire.shadow_enabled = true
	fire.position = Vector3(0, 0.9, 0)
	root.add_child(fire)
	lamps.append(fire)
	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.8, 0.55)
	spot.light_energy = 4.0
	spot.spot_range = 9.0
	spot.spot_angle = 35.0
	spot.position = Vector3(4.5, 3.2, -1.0)
	spot.rotation_degrees = Vector3(-20.0, -40.0, 0.0)
	root.add_child(spot)
	lamps.append(spot)
	var ember := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22
	sm.height = 0.35
	ember.mesh = sm
	var em := StandardMaterial3D.new()
	em.emission_enabled = true
	em.emission = Color(1.0, 0.45, 0.12)
	em.emission_energy_multiplier = 3.0
	ember.material_override = em
	ember.position = Vector3(0, 0.15, 0)
	root.add_child(ember)
	cam = Camera3D.new()
	cam.fov = 60.0
	root.add_child(cam)
	cam.make_current()


func _frames(n: int) -> void:
	for i in range(n):
		await process_frame


func _state(hour: float, lit: bool, shine: bool, eye: Vector3, at: Vector3) -> void:
	sky.set("hour", hour)
	(sky.get("shine") as Light3D).visible = shine
	for l: Light3D in lamps:
		l.visible = lit
	cam.look_at_from_position(eye, at)
	await _frames(SETTLE)


func _grab(name: String, code: String) -> Image:
	if shader.code != code:
		shader.code = code
		await _frames(SWAP)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if out_dir != "":
		img.save_png(out_dir.path_join(name + ".png"))
	return img


## b - a over a rectangle (fractions of the picture): {max, mean, up, down} in 8-bit steps; up and down count the pixels
## that moved by more than 3
func _diff(a: Image, b: Image, r: Rect2 = Rect2(0, 0, 1, 1)) -> Dictionary:
	var w := a.get_width()
	var h := a.get_height()
	var da := a.get_data()
	var db := b.get_data()
	var mx := 0
	var sum := 0
	var n := 0
	var up := 0
	var down := 0
	for y in range(int(r.position.y * h), int(r.end.y * h)):
		for x in range(int(r.position.x * w), int(r.end.x * w)):
			var i := (y * w + x) * 3
			var d := (db[i] + db[i + 1] + db[i + 2]) - (da[i] + da[i + 1] + da[i + 2])
			mx = maxi(mx, maxi(absi(db[i] - da[i]), maxi(absi(db[i + 1] - da[i + 1]), absi(db[i + 2] - da[i + 2]))))
			sum += d
			n += 1
			if d > 9:
				up += 1
			elif d < -9:
				down += 1
	return {"max": mx, "mean": snappedf(sum / 3.0 / maxi(1, n), 0.01), "up": up, "down": down}


func _run() -> void:
	await process_frame
	Engine.time_scale = 0.0
	after_code = shader.code
	_build()
	await _frames(30)
	ok("the shader compiles", shader.get_shader_uniform_list().size() > 30, "%d uniforms" % shader.get_shader_uniform_list().size())
	for l: Light3D in [sky.get("sun"), sky.get("shine")]:
		print("     day light %s energy %.3f" % ["sun" if l == sky.get("sun") else "shine", l.light_energy])
	var camp := [Vector3(1.0, 1.9, 9.5), Vector3(0.0, 3.6, -8.0)]
	var wood := [Vector3(200.0, 3.0, 24.0), Vector3(200.0, 9.0, -20.0)]
	# [name, hour, lamps, shine, eye, target]
	var views := [
		["camp-day", DAY, true, true, camp],
		["camp-day-unlit", DAY, false, true, camp],
		["camp-day-sun-only", DAY, false, false, camp],
		["forest-day", DAY, true, true, wood],
		["camp-night", NIGHT, true, true, camp],
		["camp-night-unlit", NIGHT, false, true, camp],
		["forest-night", NIGHT, true, true, wood],
		["forest-dusk", 18.2, true, true, wood],
	]
	var got := {}
	for v: Array in views:
		await _state(v[1], v[2], v[3], v[4][0], v[4][1])
		# one sun and no KratorSky: the sky is held still and the share it set goes back to its default
		sky.process_mode = Node.PROCESS_MODE_INHERIT if bool(v[3]) else Node.PROCESS_MODE_DISABLED
		if not bool(v[3]):
			RenderingServer.global_shader_parameter_set("atm_leaf_sun", 1.0)
			await _frames(3)
		print("     %s: sun %.3f, shine %.3f" % [v[0], (sky.get("sun") as Light3D).light_energy, (sky.get("shine") as Light3D).light_energy])
		var set_ := ["after"] if before_code == "" else ["after", "before"]
		for k: String in set_:
			got["%s.%s" % [v[0], k]] = await _grab("%s.%s" % [v[0], k], after_code if k == "after" else before_code)
		if before_code != "":
			print("     %s, before to after: %s" % [v[0], str(_diff(got[v[0] + ".before"], got[v[0] + ".after"]))])
	shader.code = after_code
	for k: float in sweep:
		sky.set("leaf_sun", k)
		for v: Array in [["camp-day", camp], ["forest-day", wood]]:
			await _state(DAY, true, true, v[1][0], v[1][1])
			await _grab("%s.k%.2f" % [v[0], k], after_code)
	# a violet crown 24 m off, seen between the near ones (a near twig may cross it)
	var far := Rect2(0.40, 0.18, 0.045, 0.34)
	var far_n := far.get_area() * float((got["camp-day.after"] as Image).get_width() * (got["camp-day.after"] as Image).get_height())
	for t: String in ["day", "night"]:
		var d := _diff(got["camp-%s-unlit.after" % t], got["camp-%s.after" % t])
		ok("%s: lighting the lamps darkens nothing" % t, d["down"] == 0 and d["up"] > 200, str(d))
		var f := _diff(got["camp-%s-unlit.after" % t], got["camp-%s.after" % t], far)
		ok("%s: a crown out of the lamps' range does not change" % t, (f["up"] + f["down"]) < 0.02 * far_n, str(f))
		if before_code != "":
			var nf := _diff(got["camp-%s-unlit.before" % t], got["camp-%s.before" % t], far)
			ok("%s negative: the old shader changes that crown" % t, (nf["up"] + nf["down"]) > 0.3 * far_n, str(nf))
	if before_code != "":
		var nd := _diff(got["camp-night-unlit.before"], got["camp-night.before"])
		ok("night negative: under the old shader the lamps darken crowns", nd["down"] > 200, str(nd))
		for v: String in ["camp-night-unlit", "forest-night"]:
			var q := _diff(got[v + ".before"], got[v + ".after"])
			ok("%s draws as it did" % v, q["max"] <= 1, str(q))
		var s := _diff(got["camp-day-sun-only.before"], got["camp-day-sun-only.after"])
		ok("one sun alone draws as it did", s["max"] <= 1, str(s))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
