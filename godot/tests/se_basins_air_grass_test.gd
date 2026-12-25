extends SceneTree
## THE SE BASINS' SWARD AND AIR (se_basins/sb_grass.gd, sb_sampler.gd, sb_air.gd; openworld/se-basins/PLAN.md issues 7-9).
##   & <godot> --headless --path godot --script res://tests/se_basins_air_grass_test.gd
## In two parts that share nothing, each loading only what it reads, to run at once (one part a lane):
##   ... -- --part=grass --se-only=polynya --no-rocks        ... -- --part=air --no-kyrene --no-se-towns --no-grass --no-rocks
## Each check with a negative: the sward stands on the drawn ground, off water, footprints and towns, green in the maars and
## straw on the open basins; the veil goes with height and night and comes back; a station's haze is blended in by distance,
## adds no light at night and does not pile up frame on frame

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(nm: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), nm, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	var args := OS.get_cmdline_user_args()
	if not args.has("--part=air"):
		_grass()
		_foam()
	if not args.has("--part=grass"):
		_air()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the near ring built at a scene point: [blades, worst seat (m), in water or kept, straw share]
func _ring(at: Vector2) -> Array:
	var region: RefCounted = scene.get("region")
	var G: Node3D = scene.get("grass")
	var smp: RefCounted = scene.get("sampler")
	scene.call("jump_to", at.x, at.y, 1.7)
	var t0 := Time.get_ticks_msec()
	G.call("rebuild_now", G.call("_eye"))
	var ms := Time.get_ticks_msec() - t0
	var n := 0
	var worst := 0.0
	var bad := 0
	var straw := 0
	for k: Vector3i in (G.get("_cells") as Dictionary).keys():
		if k.x != 0:
			continue
		var cx := floorf(float(k.y) * 16.0 / 1024.0) * 1024.0
		var cz := floorf(float(k.z) * 16.0 / 1024.0) * 1024.0
		var buf: PackedFloat32Array = (G.get("_cells") as Dictionary)[k].get("near", PackedFloat32Array())
		for q in range(0, buf.size(), 16):
			n += 1
			if buf[q + 15] >= 8.0:
				straw += 1
			if n % 7 != 0:
				continue
			var x := buf[q + 3] + cx
			var z := buf[q + 11] + cz
			worst = maxf(worst, absf(buf[q + 7] - float(region.call("height_at", x, z))))
			if bool(smp.call("kept_out", x, z)) or float(smp.call("water_h", x, z)) > buf[q + 7]:
				bad += 1
	G.call("invalidate_cells")
	return [n, worst, bad, float(straw) / maxf(1.0, float(n)), ms]


func _grass() -> void:
	var smp: RefCounted = scene.get("sampler")
	var pits: Array = scene.get("metrics").get("pits", [])
	ok("the sward is set up", smp != null and scene.get("grass") != null and pits.size() > 0, str(scene.get("metrics").get("grass", {})))
	if smp == null or pits.is_empty():
		return
	var P: Dictionary = {}
	for p_v: Variant in pits:
		if p_v["station"] == "polynya" or P.is_empty():
			P = p_v
	# a dry point of the floor
	var c: Vector2 = P["at"]
	var pt := c
	for i in 24:
		var q := c + Vector2.from_angle(TAU * i / 24.0) * float(P["floor_r"]) * 0.6
		if float(smp.call("water_h", q.x, q.y)) < float(smp.call("terrain_h", q.x, q.y)):
			pt = q
			break
	var r := _ring(pt)
	ok("a maar's floor is swarded round the eye (%s)" % P["station"], int(r[0]) > 3000, "%d blades clumps, %d ms" % [r[0], r[4]])
	ok("its blades stand on the drawn ground", float(r[1]) < 0.35, "worst %.2f m" % r[1])
	ok("none in water or on a footprint", int(r[2]) == 0, "%d" % r[2])
	ok("the maar's sward is green", float(r[3]) < 0.1, "straw %.2f" % r[3])
	var open_p := Vector2.INF
	var best := -1.0
	for i in 400:
		var q2 := c + Vector2.from_angle(2.399963 * i) * (1800.0 + 14.0 * i)
		var cv := float(smp.call("shore_moisture", q2.x, q2.y))
		if str(scene.get("region").call("region_of", q2.x, q2.y)) != "ricochetpeaks" and float(smp.call("slope", q2.x, q2.y)) < 0.05 \
				and float(smp.call("water_h", q2.x, q2.y)) < -1e8 and cv > best:
			best = cv
			open_p = q2
	var r2 := _ring(open_p)
	ok("the open basin grows a thinner sward, straw", int(r2[0]) > 100 and int(r2[0]) < int(r[0]) and float(r2[3]) > 0.6, "%d clumps, straw %.2f, cover %.2f" % [r2[0], r2[3], best])
	ok("its blades stand on the drawn ground too", float(r2[1]) < 0.35, "worst %.2f m" % r2[1])
	var hb: Vector2 = scene.call("station_point", "highbowl")
	var g := 0
	var gn := 0
	var pk := 0
	var pkn := 0
	for i in 900:
		var q3 := hb + Vector2.from_angle(2.399963 * i) * (1500.0 + 20.0 * i)
		var real := float(scene.get("region").call("real_of_drawn", smp.call("terrain_h", q3.x, q3.y)))
		if str(scene.get("region").call("region_of", q3.x, q3.y)) != "ricochetpeaks":
			continue
		var on := float(smp.call("shore_moisture", q3.x, q3.y)) > 0.05
		if real < 5150.0:
			gn += 1
			g += int(on)
		elif real > 5650.0:
			pkn += 1
			pk += int(on)
	ok("Ricochet's hollows carry a sward", gn > 20 and g > gn * 0.7, "%d of %d points under 5,150 m" % [g, gn])
	var nm: ShaderMaterial = scene.get("grass").get("_near_mat")
	ok("the blades take the ranges' shade the ground takes", nm.get_shader_parameter("range_shade") == 1.0)
	ok("negative: the shared shader leaves it off", ShaderMaterial.new().get_shader_parameter("range_shade") == null and FileAccess.get_file_as_string("res://shaders/grass_sward.gdshader").contains("range_shade = 0.0"))
	ok("negative: its peaks above the plants' line carry none", pkn > 100 and pk == 0, "%d of %d" % [pk, pkn])
	var tw: Array = smp.get("town_rects")
	var inside := 0
	for t_v: Variant in tw:
		var tc := (t_v as Rect2).get_center()
		if float(smp.call("shore_moisture", tc.x, tc.y)) < 0.0:
			inside += 1
	ok("negative: nothing grows in a town or under a piece of Kyrene", tw.size() > 0 and inside == tw.size(), "%d of %d" % [inside, tw.size()])
	ok("negative: a blade's root lifted 1 m would fail the seat", float(r[1]) + 1.0 > 0.35)


## issue 9's white lines: the rivers' ribbons fade their foam with distance
func _foam() -> void:
	var region: RefCounted = scene.get("region")
	var S: Dictionary = (region.get("region_streams") as Array)[0]
	var p: Array = S["pts"][(S["pts"] as Array).size() / 2]
	scene.call("jump_to", float(p[0]), float(p[1]), 60.0)
	var got := int((region.get("stats") as Dictionary).get("foam_far_ribbons", 0))
	ok("the rivers' ribbons fade their white water with distance", got > 0, "%d ribbons" % got)
	var plain := ShaderMaterial.new()
	plain.shader = load("res://shaders/water_flow.gdshader")
	ok("negative: another region's river is as it was", plain.get_shader_parameter("foam_far") == null)


func _set_hour(h: float) -> void:
	var sky: Node = scene.get("sky")
	sky.set("hour", h)
	sky.call("_update")
	(scene.get("sites") as Node3D).call("tick_fog", true)


func _step(at: Vector3) -> Environment:
	var A: Node = scene.get("air")
	A.call("frame", 0.016, at, Vector3(0.0, at.y, 0.0), float(scene.call("_under", at)))
	return (scene.get("sky") as Node).get("env")


func _air() -> void:
	var A: Node = scene.get("air")
	var region: RefCounted = scene.get("region")
	ok("the air is set up, a haze for each basin station", A != null and (A.get("haze") as Dictionary).size() == 18, "%d" % (0 if A == null else (A.get("haze") as Dictionary).size()))
	if A == null:
		return
	A.set("_vfog", true)                   # (the headless look's tier may leave the veil off)
	A.set("_veil", true)
	var p: Vector2 = scene.call("station_point", "pitfloor")
	var g := float(region.call("height_at", p.x, p.y))
	var low := Vector3(p.x, g + 2.0, p.y)
	var high := Vector3(p.x, g + 2000.0, p.y)
	(scene.get("sky") as Node).set("day", 30.0)
	_set_hour(9.3)
	var e := _step(low)
	e = _step(high)
	ok("2 km up it is gone (issue 9)", not e.volumetric_fog_enabled or e.volumetric_fog_density <= 0.00002, "%s %.6f" % [e.volumetric_fog_enabled, e.volumetric_fog_density])
	e.volumetric_fog_enabled = true
	(A.get("air") as Node).call("update", e, scene.get("sky").get("sun"), scene.get("sky").get("state"), 9.3, {}, null, high, 0.016, g)
	ok("negative: without the look's frame it would stand there", e.volumetric_fog_density > 0.00002, "%.6f" % e.volumetric_fog_density)
	_set_hour(6.6)
	e = _step(low)
	ok("at dawn the maar's own pool is drawn, the veil at nothing", e.volumetric_fog_enabled and e.volumetric_fog_density <= 0.00002, "fog %.2f" % float(scene.get("sites").get("fog_now")["fog"]))
	_set_hour(3.0)
	A.set("_veil", true)
	e = _step(low)
	ok("at night the veil itself is nothing", not e.volumetric_fog_enabled or e.volumetric_fog_density <= 0.00002, "%.6f" % e.volumetric_fog_density)
	_set_hour(9.3)
	var far := low + Vector3(0.0, 0.0, 0.0)
	for i in 200:
		far = Vector3(p.x + 400.0 * i, 0.0, p.y - 300.0 * i)
		far.y = float(region.call("height_at", far.x, far.z)) + 2.0
		_step(far)
		if float(A.get("now")["w"]) == 0.0:
			break
	e = _step(far)
	var base := e.fog_light_color
	var bd := e.fog_density
	e = _step(low)
	var at_pit := e.fog_light_color
	ok("the pit floor's own amber haze stands in it", float(A.get("now")["w"]) > 0.99 and A.get("now")["station"] == "pitfloor" and at_pit.r / at_pit.b > 1.2 * base.r / base.b and e.fog_density > bd,
		"r/b %.2f against %.2f, density %.6f against %.6f" % [at_pit.r / at_pit.b, base.r / base.b, e.fog_density, bd])
	for i in 50:
		e = _step(low)
	ok("it does not pile up with the clock stopped", e.fog_light_color.is_equal_approx(at_pit), str(e.fog_light_color))
	e = _step(far)
	ok("negative: away from every station the haze is the region's", float(A.get("now")["w"]) == 0.0 and e.fog_light_color.is_equal_approx(base) and is_equal_approx(e.fog_density, bd))
	_set_hour(3.0)
	e = _step(far)
	var ln := SbLum(e.fog_light_color)
	e = _step(low)
	ok("at night the pit's haze is no brighter than the region's", SbLum(e.fog_light_color) <= ln * 1.02, "%.4f against %.4f" % [SbLum(e.fog_light_color), ln])
	ok("negative: the builder's day colour unscaled would be", SbLum((A.get("haze") as Dictionary)["pitfloor"]["col"]) > ln * 1.02)


func SbLum(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
