extends SceneTree
## THE LIGHT BY DAY (xanadu/xa_look.gd DAY) over the shared sky (krator/sky.gd), hour by hour, without a world:
##   godot --headless --path godot --script res://tests/xanadu_light_test.gd -- --soils
## (also -- --soils --look=low, and -- --soils --old-light)
## by day it is the new one, at night and in an eclipse the old one to the last digit, and it goes from one to the other without a step. The
## look itself is for tests/xanadu_terrain_look.gd: the grade draws nothing headless

const XaLook := preload("res://xanadu/xa_look.gd")
const SkyScript := preload("res://krator/sky.gd")
const LUM := Vector3(0.2126, 0.7152, 0.0722)
const SITE := Vector2(1306.0, 1634.0) + Vector2(-223008.0, -54432.0) / 2000.0

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


# everything of the light that either look sets
func _all(sky: Node) -> Dictionary:
	var env: Environment = sky.get("env")
	var sun: DirectionalLight3D = sky.get("sun")
	var shine: DirectionalLight3D = sky.get("shine")
	var c := sun.light_color.srgb_to_linear()
	var p := env.ambient_light_color.srgb_to_linear()
	return {"sun": sun.light_energy * c.get_luminance(), "sun_r": sun.light_energy * c.r, "sun_g": sun.light_energy * c.g, "sun_b": sun.light_energy * c.b, "shine": shine.light_energy,
		"plain_r": env.ambient_light_energy * p.r, "plain_g": env.ambient_light_energy * p.g, "plain_b": env.ambient_light_energy * p.b, "exposure": env.tonemap_exposure, "fog": env.fog_density, "aerial": env.fog_aerial_perspective,
		"scatter": env.fog_sun_scatter, "agx": env.tonemap_agx_contrast, "saturation": env.adjustment_saturation, "contrast": env.adjustment_contrast,
		"brightness": env.adjustment_brightness}


func _make(old: bool) -> Array:
	var sky: Node = SkyScript.new()
	sky.set("site_px", SITE)
	sky.set("day", 22.0)
	root.add_child(sky)
	sky.set_process(false)
	var x: RefCounted = XaLook.new()
	if old:
		x.set("light", {})
	var look: Dictionary = KratorLook.from_args(OS.get_cmdline_user_args(), "high")
	x.call("setup", sky, look, null)
	if old:
		sky.set("dress", Callable())
	return [sky, x]


func _at(sky: Node, hour: float) -> Dictionary:
	sky.set("hour", hour)
	sky.call("_update")
	return _all(sky)


func _initialize() -> void:
	await process_frame
	var a := _make(false)
	var b := _make(true)
	# (the old one: the same look with nothing laid over it. What the new one changed of the environment at setup is put back)
	var env: Environment = (b[0] as Node).get("env")
	var was: Dictionary = (a[1] as RefCounted).get("_was")
	var old_light := OS.get_cmdline_user_args().has("--old-light")
	ok("--old-light: no light by day" if old_light else "the day has its own light", ((a[1] as RefCounted).get("light") as Dictionary).is_empty() == old_light)
	if not old_light:
		env.fog_aerial_perspective = was["aerial"]
		env.tonemap_agx_contrast = was["agx_contrast"]
		env.adjustment_saturation = was["saturation"]
		env.adjustment_contrast = was["contrast"]
		env.adjustment_brightness = was["brightness"]
	var night := 0
	var night_same := 0
	var most := {}
	var large := {}
	var before := {}
	var were := {}
	var shares := []
	var stronger := Vector2(INF, 0.0)
	var dark := 0
	for i in 24 * 720 + 1:
		# (every five seconds of the day's clock)
		var h := fmod(i / 720.0, 24.0)
		var n := _at(a[0], h)
		var o := _at(b[0], h)
		var d := float((a[1] as RefCounted).get("day"))
		var s: Dictionary = (a[0] as Node).get("state")
		if d <= 0.0:
			night += 1
			var same := true
			for k: String in n:
				same = same and n[k] == o[k]
			night_same += int(same)
			dark += int(float(s["eclipse"]) > 0.99 and float(s["sunAlt"]) > 10.0)
		if d >= 1.0 and float(o["sun"]) > 0.0:
			stronger = Vector2(minf(stronger.x, float(n["sun"]) / float(o["sun"])), maxf(stronger.y, float(n["sun"]) / float(o["sun"])))
		shares.append(d)
		for two: Array in [[n, "", before], [o, "old ", were]]:
			for k: String in n:
				var q := str(two[1]) + k
				large[q] = maxf(float(large.get(q, 0.0)), absf(float(two[0][k])))
				if not before.is_empty():
					most[q] = maxf(float(most.get(q, 0.0)), absf(float(two[0][k]) - float(two[2][k])))
		before = n
		were = o
	if old_light:
		ok("at every hour it is the look as it was", night == night_same and night == shares.size(), "%d of %d minutes" % [night_same / 12, shares.size() / 12])
	else:
		ok("at night and in an eclipse it is the look as it was, to the last digit", night > 3600 and dark > 60 and night_same == night, "%d of %d minutes, %d of them an eclipse" % [night_same / 12, night / 12, dark / 12])
		ok("  negative: by day it is not", shares.max() == 1.0 and shares.count(1.0) > 2880, "%d minutes all of it" % (shares.count(1.0) / 12))
		ok("its sun is the stronger one, more so low than high", stronger.x > 1.3 and stronger.y > stronger.x + 0.15, "%.2f to %.2f times" % [stronger.x, stronger.y])
		var worst := ""
		var by := Vector2.ZERO
		for k: String in before:
			var q := Vector2(float(most[k]) / maxf(float(large[k]), 1.0e-6), float(most["old " + k]) / maxf(float(large["old " + k]), 1.0e-6))
			if q.x > by.x:
				worst = k
				by = q
		ok("nothing of it jumps, not even as an eclipse begins: no faster by much than the look as it was", by.x < 0.05 + 1.5 * by.y and by.x < 0.2,
			"%s by %.3f of its most in five seconds, %.3f there" % [worst, by.x, by.y])
		# its colour: warm when low, near white when high, as the air between leaves it
		var low := {}
		var high := {}
		for i in 24 * 12:
			var n := _at(a[0], i / 12.0)
			var alt := float(((a[0] as Node).get("state") as Dictionary)["sunAlt"])
			if float((a[1] as RefCounted).get("day")) >= 1.0 and float(((a[0] as Node).get("state") as Dictionary)["eclipse"]) <= 0.0:
				if low.is_empty() or alt < float(low["alt"]):
					low = n.merged({"alt": alt})
				if high.is_empty() or alt > float(high["alt"]):
					high = n.merged({"alt": alt})
		ok("a low sun is warm, a high one nearly white", float(low["sun_b"]) < 0.35 * float(low["sun_r"]) and float(high["sun_b"]) > 0.65 * float(high["sun_r"]),
			"blue beside red %.2f at %.0f degrees, %.2f at %.0f" % [float(low["sun_b"]) / float(low["sun_r"]), float(low["alt"]), float(high["sun_b"]) / float(high["sun_r"]), float(high["alt"])])
		# what the lit ground throws back into the shade: beside what the sky gives it (its own colour over the horizon's half, hemiS), and none without a sun
		var fill := func(hour: float) -> Array:
			var n := _at(a[0], hour)
			var o := _at(b[0], hour)
			var share := 1.0 - ((a[0] as Node).get("env") as Environment).ambient_light_sky_contribution
			var v := Vector3(float(n["plain_r"]) - float(o["plain_r"]), float(n["plain_g"]) - float(o["plain_g"]), float(n["plain_b"]) - float(o["plain_b"])) * share
			return [v, v.dot(LUM) / Vector3(float(o["plain_r"]), float(o["plain_g"]), float(o["plain_b"])).dot(LUM)]
		var morning: Array = fill.call(8.6)
		ok("the lit ground throws a warm light into the shade", float(morning[1]) > 0.1 and float(morning[1]) < 0.6 and (morning[0] as Vector3).z < 0.6 * (morning[0] as Vector3).x,
			"%.2f of the sky's, blue beside red %.2f" % [morning[1], (morning[0] as Vector3).z / maxf((morning[0] as Vector3).x, 1.0e-6)])
		ok("  negative: none at midnight", (fill.call(0.5)[0] as Vector3) == Vector3.ZERO)
		# (the low tier draws no grade: its light is the darker for it, and a grade's numbers under that sun would say nothing)
		var graded := ((a[1] as RefCounted).get("light") as Dictionary).has("grade")
		ok("this tier's light has a grade" if graded else "the low tier's light has no grade", graded == (str(KratorLook.from_args(OS.get_cmdline_user_args(), "high").get("tier", "high")) != "low"))
		if graded:
			# the grade's meter (shaders/hero/grade_meter), worked by hand on the frames of two places under one sun: the open meadow at the first trail (its middle
			# light .213, .72 of its land in the sun) and the west rim's beneath dark spruces (.108, .43)
			var g: Dictionary = XaLook.DAY["grade"]
			var meter := func(mean: float, sunny: float, top: float) -> float:
				var hi := lerpf(float(g["most"]), clampf(top, 0.6, float(g["most"])), smoothstep(0.12, 0.45, sunny))
				return lerpf(1.0, clampf(float(g["key"]) / mean, 0.6, hi), float(g["adapt"])) * float(g["exposure"])
			var at := func(hour: float) -> Vector2:
				var sun := float(_at(a[0], hour)["sun"])
				return XaLook.in_the_sun(sun, float(((a[0] as Node).get("state") as Dictionary)["sunAlt"]), g)
			var early: Vector2 = at.call(8.6)
			var open_: float = meter.call(0.213, 0.72, early.y)
			var trees: float = meter.call(0.108, 0.43, early.y)
			ok("the same turf in the same sun stands about as bright beneath dark trees as in the open", trees / open_ < 1.25 and trees >= open_, "%.2f times" % (trees / open_))
			ok("  negative: by the meter alone it does not", meter.call(0.108, 0.0, early.y) / open_ > 1.5, "%.2f times" % (meter.call(0.108, 0.0, early.y) / open_))
			ok("a frame in the shade is opened as far as it was", absf(meter.call(0.053, 0.10, early.y) - meter.call(0.053, 0.0, 99.0)) < 1.0e-6)
			var late: Vector2 = at.call(18.0)
			ok("an evening's meadow is not held down: its sun is weak", late.y >= float(g["most"]) - 0.4 and late.x < 0.5 * early.x, "the top %.2f, by morning %.2f" % [late.y, early.y])
			# burning in (shaders/hero/grade_apply), worked by hand: out of the Rift's dark grove (its middle light .035, a sixth of its land in the sun) and from
			# the open meadow, the same white crown in the sun beyond, four times as light as the turf at its foot
			var burnt := func(ex: float, light: float, firm: float) -> float:
				var la := light * ex
				return la * pow(1.0 + pow(la, 2.0), -float(g["burn"]) * (1.0 + firm * maxf(log(ex) / log(2.0), 0.0)))
			var crown := 4.0 * 2.0 * early.x
			var firm_k := float(g["burn_open"])
			var grove: float = meter.call(0.035, 0.17, early.y)
			var was_w: float = burnt.call(grove, crown, 0.0)
			var now_w: float = burnt.call(grove, crown, firm_k)
			ok("a white crown in the sun, seen out of a dark grove, keeps its drawing", grove > 1.6 and now_w < XaLook.HeroGrade.new().guard_at, "light %.2f at exposure %.2f" % [now_w, grove])
			ok("  negative: as firmly burnt in as in the open it is flat white", was_w > XaLook.HeroGrade.new().guard_at, "%.2f" % was_w)
			ok("  and from the open it stands as it did", burnt.call(open_, crown, firm_k) > 0.97 * burnt.call(open_, crown, 0.0), "%.2f beside %.2f" % [burnt.call(open_, crown, firm_k), burnt.call(open_, crown, 0.0)])
		# the curve of the shade: the look's own at night, none of its lift by day
		_at(a[0], 0.5)
		var e: Environment = (a[0] as Node).get("env")
		ok("at night the shade is lifted as it was", e.adjustment_color_correction == was["curve"])
		var noon := 0.0
		for i in 24:
			_at(a[0], float(i))
			noon = float((a[1] as RefCounted).get("day"))
			if noon >= 1.0:
				break
		var img := (e.adjustment_color_correction as Texture2D).get_image()
		var foot := img.get_pixel(0, 0)
		var want: Color = ((a[1] as RefCounted).get("light") as Dictionary)["lift"]
		ok("  by day it is not", img.get_size() == Vector2i(256, 1) and absf(foot.b - want.b) < 0.005 and absf(img.get_pixel(255, 0).r - 1.0) < 0.005, "the darkest %s" % str(foot))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
