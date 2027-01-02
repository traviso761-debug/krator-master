extends SceneTree
## THE NEAR GROUND (krator/near_ground.gd) AND THE RULES READ FOR THE PLANTS (krator/biome_lie.gd): the ground at a walker's feet lies on the
## land the chunks draw, keeps out of what it is kept out of, holds still as the walker goes, and goes away whole; and what the
## processor plants by is what the card paints. It draws, so it is never headless (a small window will do):
##   python tools/harness.py lock --lane auto -- <godot> --path godot --resolution 320x180 --script res://tests/xanadu_near_ground_test.gd
## Needs godot/data/xanadu-drawn (openworld/xanadu-sphere/tools/bake_drawn_ground.py).

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const NearGround := preload("res://krator/near_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const Sward := preload("res://krator/biome_testbed_grass.gd")
const Bushes := preload("res://xanadu/xa_bushes.gd")
## where it is read, the drawn world's own metres: grass in patches on the Bowl's red ground, and Xanadu's own hillside
const SPOTS := {"the Bowl": Vector2(-205970.0, -103633.0), "Xanadu": Vector2(-238929.0, -61045.0)}
const DUNES := Vector2(-212458.0, -81512.0)      # and the Catch's
const DRIFTS := Vector2(-144600.0, -58700.0)      # snow in drifts on bare ground, 6,700 m up beside the High Rift
const FAR := Vector3(INF, 0.0, 0.0)

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	root.disable_3d = true      # (only the maps are read)
	if DisplayServer.get_name() == "headless":
		print("FAIL  it draws: run it without --headless")
		quit(1)
		return
	_noise()
	var anchor := Node3D.new()
	root.add_child(anchor)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	var land := Node3D.new()
	var water := Node3D.new()
	anchor.add_child(land)
	anchor.add_child(water)
	region.call("build", land, water)
	var g: ShaderMaterial = region.get("mat_ground")
	(load("res://xanadu_open.gd") as GDScript).call("ground_look", g, region.get("meta"))
	BiomeSoils.switch_on(g, region.get("off"))
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	cam.far = 200.0
	var near := NearGround.new()
	root.add_child(near)
	# a yard of 24 m to keep out of, 30 m east of the first spot
	var a: Vector2 = region.call("sphere_to_scene", (SPOTS["the Bowl"] as Vector2).x, (SPOTS["the Bowl"] as Vector2).y)
	var yard := Rect2(a + Vector2(18.0, -12.0), Vector2(24.0, 24.0))
	ok("it is laid on a ground that has the biomes' soils", near.setup(region, {"keep_rects": [yard]}))
	# (its dry tufts stand between the grass and are its own: the plants' rules know the grass alone)
	var table := NearGround.soils_table()
	for i in table.get_width():
		table.set_pixel(i, 3, Color(0.0, 0.0, 0.0, 0.0))
	near.set_soils(table)
	var lie := BiomeLie.make(region.get("off"))
	for id: String in SPOTS:
		await _stand(region, near, cam, SPOTS[id])
		_grass(id, region, near, lie, yard.grow(16.0))
		if id == "the Bowl":
			_posts(region, near)
			_yard(near, yard)
			_city_paving(region, near)
			await _walk(region, near, cam)
			_off(region, near, cam)
	await _snow(region, near, cam)
	await _tracks(region, near, cam)
	await _feet(region, near, cam)
	_plants(region, lie)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _stand(region: RefCounted, near: NearGround, cam: Camera3D, at: Vector2) -> void:
	var s: Vector2 = region.call("sphere_to_scene", at.x, at.y)
	region.call("rebase_to", s.x, s.y)
	var org: Vector2 = region.get("origin")
	var e := s - org
	for i in 4000:
		cam.position = Vector3(e.x, float(region.call("local_h", e.x, e.y)) + 1.7, e.y)
		region.call("update_local", cam.position)
		await process_frame
		if i > 3 and bool(region.call("is_settled")):
			break
	near.on = true
	await _settle(near, cam)


func _settle(near: NearGround, cam: Camera3D) -> void:
	for i in 120:
		near.step(cam.global_position, FAR, 1.0)
		await process_frame
		if i > 4 and near.settled():
			break
	await RenderingServer.frame_post_draw


# ---- the noise: the ground's own text in the maps' pass, and the processor's twin of it
func _noise() -> void:
	var code := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	var made := NearGround.lie_shader(code).code
	var got := 0
	for f: String in ["float hsh(vec2 p)", "float hsh_fin(uint h)", "float vn(vec2 p)"]:
		var t := NearGround.function_of(code, f)
		got += 1 if t != "" and made.contains(t) else 0
	ok("the maps' pass has the ground's own noise, word for word", got == 3, "%d of 3" % got)
	ok("  negative: a function the ground has not is found nowhere", NearGround.function_of(code, "float vn3(vec2 p)") == "")
	var worst := 0.0
	var other := 0.0
	for i in 400:
		var x := -9000.0 + 47.31 * i
		var z := 700.0 - 31.7 * i
		worst = maxf(worst, absf(BiomeLie.vn(x * 0.13, z * 0.13) - Bushes.vn(x * 0.13, z * 0.13)))
		other = maxf(other, absf(BiomeLie.vn(x * 0.13, z * 0.13) - Bushes.vn(x * 0.13 + 1.0, z * 0.13)))
	ok("the plants' noise is the bushes' (es_ground vn)", worst < 1.0e-6, "%.7f" % worst)
	ok("  negative: a cell away it is not", other > 0.3, "%.2f" % other)


# ---- the land under it
func _posts(region: RefCounted, near: NearGround) -> void:
	var org: Vector2 = region.get("origin")
	var e := near.get_viewport().get_camera_3d().global_position
	var i0 := roundi((e.x + org.x) / 4.0)
	var j0 := roundi((e.z + org.y) / 4.0)
	var worst := 0.0
	var next := 0.0
	for j in range(-15, 16):
		for i in range(-15, 16):
			var x := (i0 + i) * 4.0 - org.x
			var z := (j0 + j) * 4.0 - org.y
			var h := float(region.call("local_h", x, z))
			worst = maxf(worst, absf(near.height_near(x, z) - h))
			next = maxf(next, absf(near.height_near(x + 4.0, z) - h))
	ok("its posts are the land the chunks draw, 60 m round", worst < 0.003, "worst %.4f m" % worst)
	ok("  negative: a post aside they are not", next > 0.05, "%.2f m" % next)


# the wide map's picture and a reader of it by the scene's place
func _map(near: NearGround) -> Image:
	var q: Variant = (near.get("_sheets") as Array)[1]
	var img := (q.lie as SubViewport).get_texture().get_image()
	img.convert(Image.FORMAT_RGBAF)
	return img


static func _px(v: float) -> int:
	return posmod(floori(v / 0.125), 1024)


# ---- the snow the ground is painted with stands on it: a drift has an edge and a thickness, and beside it the ground lies as it lay
func _snow(region: RefCounted, near: NearGround, cam: Camera3D) -> void:
	var paint := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	ok("what is painted and what stands are cut by one function", paint.count("bs_snow(") == 1 and FileAccess.get_file_as_string(NearGround.LIE).count("bs_snow(") == 1)
	var got := {}
	for id: String in ["the Bowl", "the drifts"]:
		await _stand(region, near, cam, DRIFTS if id == "the drifts" else SPOTS[id])
		var a := _map(near)
		# the same place with a snow line no land reaches
		var line := Image.create_empty(1, 1, false, Image.FORMAT_RGBAF)
		line.set_pixel(0, 0, Color(99999.0, 0.0, 0.0, 0.0))
		var was: Variant = _climate(near, ImageTexture.create_from_image(line))
		await _settle(near, cam)
		var b := _map(near)
		_climate(near, was)
		var org: Vector2 = region.get("origin")
		var c := Vector2(cam.global_position.x + org.x, cam.global_position.z + org.y)
		var n := 0
		var high := 0
		var same := 0
		var sum := 0.0
		for j in range(-160, 160):
			for i in range(-160, 160):
				var at := Vector2i(_px(c.x + i * 0.25), _px(c.y + j * 0.25))
				var d := a.get_pixelv(at).g - b.get_pixelv(at).g
				n += 1
				same += int(absf(d) < 0.001)
				if absf(d) > 0.03:
					high += 1
					sum += d
		got[id] = [float(high) / n, float(same) / n, sum / maxi(high, 1)]
	var g: Array = got["the drifts"]
	ok("a snow drift stands on the ground, a hand and more thick", g[0] > 0.05 and g[2] > 0.06 and g[2] < 0.25, "%.0f%% of the ground, %.2f m" % [100.0 * g[0], g[2]])
	ok("  and beside it the ground lies as it lay", g[1] > 0.05 and g[0] + g[1] > 0.80, "%.0f%% untouched, %.0f%% its edges" % [100.0 * g[1], 100.0 * (1.0 - g[0] - g[1])])
	ok("  negative: in the Bowl, where none lies, nothing stands", got["the Bowl"][0] == 0.0 and got["the Bowl"][1] == 1.0, str(got["the Bowl"]))


# ---- the tracks beasts have worn (lib/near_ground ng_track): narrow, hollow, bare of grass, a few of them on a green slope and none where nothing grazes
func _tracks(region: RefCounted, near: NearGround, cam: Camera3D) -> void:
	var got := {}
	for id: String in ["Xanadu", "the drifts"]:
		await _stand(region, near, cam, DRIFTS if id == "the drifts" else SPOTS[id])
		var a := _map(near)
		_tracked(near, 0.0)
		await _settle(near, cam)
		var b := _map(near)
		_tracked(near, 1.0)
		var org: Vector2 = region.get("origin")
		var c := Vector2(cam.global_position.x + org.x, cam.global_position.z + org.y)
		var worn := 0
		var deep := 0.0
		var with := 0.0
		var without := 0.0
		var wide := 0
		var run := 0
		for j in range(-320, 320):
			run = 0
			for i in range(-320, 320):
				var at := Vector2i(_px(c.x + i * 0.125), _px(c.y + j * 0.125))
				var p := a.get_pixelv(at)
				var q := b.get_pixelv(at)
				if p.r - q.r < -0.012:
					worn += 1
					deep += q.r - p.r
					with += floorf(p.a) / 15.0
					without += floorf(q.a) / 15.0
					run += 1
				else:
					wide = maxi(wide, run) if run < 40 else wide
					run = 0
		got[id] = [worn / 409600.0, deep / maxi(worn, 1), with / maxi(worn, 1), without / maxi(worn, 1), wide * 0.125]
	var g: Array = got["Xanadu"]
	ok("beasts have worn tracks along Xanadu's hillside", g[0] > 0.004 and g[0] < 0.08 and g[1] > 0.015 and g[1] < 0.16, "%.1f%% of the ground within 40 m, %.3f m deep" % [100.0 * g[0], g[1]])
	ok("  and the grass is off them", g[3] > 0.2 and g[2] < 0.45 * g[3], "%.2f of it, %.2f without the track" % [g[2], g[3]])
	ok("  negative: none 6,700 m up among the drifts", got["the drifts"][0] < 0.0005, "%.2f%%" % (100.0 * got["the drifts"][0]))


func _tracked(near: NearGround, share: float) -> void:
	for q: Variant in near.get("_sheets") as Array:
		(((q.lie as SubViewport).get_child(0) as CanvasItem).material as ShaderMaterial).set_shader_parameter("ng_tracks", share)
		(q.held as Array).fill(NearGround.NOWHERE)
		q.idle = false
		q.whole = false


# ---- whoever walks on it stands on its hummocks, by a small picture of the relief that comes back from the card; the plants read it there
func _feet(region: RefCounted, near: NearGround, cam: Camera3D) -> void:
	var NearLift: GDScript = load("res://krator/near_lift.gd")
	await _stand(region, near, cam, SPOTS["Xanadu"])
	near.set_soils(NearGround.soils_table())
	_tracked(near, 1.0)
	await _settle(near, cam)
	var flat := near.lift_at(cam.position.x, cam.position.z)
	var foot := Vector3.ZERO
	for i in 60:
		foot = Vector3(cam.position.x + 0.04 * i, 0.0, cam.position.z + 0.02 * i)
		foot.y = float(region.call("local_h", foot.x, foot.z))
		near.step(cam.global_position, foot, 0.05)
		await process_frame
	for i in 6:
		near.step(cam.global_position, foot, 0.4)
		await process_frame
	var fine: Variant = (near.get("_sheets") as Array)[0]
	var img := (fine.lie as SubViewport).get_texture().get_image()
	img.convert(Image.FORMAT_RGBAF)
	var org: Vector2 = region.get("origin")
	var worst := 0.0
	var aside := 0.0
	var high := -1.0
	var low := 1.0
	for j in range(-10, 11):
		for i in range(-10, 11):
			var x := foot.x + 0.1 * i
			var z := foot.z + 0.1 * j
			var at := func(X: float, Z: float) -> float:
				# (between the map's points, as the card reads it)
				var u := (X + org.x) / 0.03125 - 0.5
				var v := (Z + org.y) / 0.03125 - 0.5
				var a := floori(u)
				var b := floori(v)
				var g := func(p: int, q: int) -> float: return img.get_pixel(posmod(p, 1024), posmod(q, 1024)).r
				return lerpf(lerpf(g.call(a, b), g.call(a + 1, b), u - a), lerpf(g.call(a, b + 1), g.call(a + 1, b + 1), u - a), v - b)
			var h := near.lift_at(x, z)
			worst = maxf(worst, absf(h - float(at.call(x, z))))
			aside = maxf(aside, absf(h - float(at.call(x + 1.5, z))))
			high = maxf(high, h)
			low = minf(low, h)
	ok("a walker's ground is the drawn one, hummocks and all", flat == 0.0 and high - low > 0.02 and worst < 0.02, "worst %.3f m, it rises %.3f m within a step" % [worst, high - low])
	ok("  negative: a step and a half aside it is not", aside > 2.0 * worst, "%.3f m" % aside)
	var stood: float = near.feet_lift
	ok("  their feet stand on it", absf(stood - float(NearLift.call("at", foot.x, foot.z))) < 0.01 and absf(stood - near.lift_at(foot.x, foot.z)) < 0.01, "%.3f m over the land" % stood)
	var lay: Variant = near.get("_lay")      # (what the plants' shaders were told: a global cannot be asked for outside the editor)
	ok("  and so does what grows there", lay is Vector4 and (lay as Vector4).w == 1.0 and (lay as Vector4).z > 40.0, str(lay))
	near.step(cam.global_position, foot + Vector3(0.0, 0.9, 0.0), 0.4)
	ok("  negative: on a bridge nothing lifts them", float(NearLift.call("at", foot.x, foot.z)) == 0.0)
	near.on = false
	near.step(cam.global_position, foot, 0.4)
	lay = near.get("_lay")
	ok("  negative: nor where none of it is drawn", float(NearLift.call("at", foot.x, foot.z)) == 0.0 and lay is Vector4 and (lay as Vector4).w == 0.0, str(lay))
	near.on = true


# another climate for the maps' pass; gives the one it had
func _climate(near: NearGround, tex: Variant) -> Variant:
	var was: Variant = null
	for q: Variant in near.get("_sheets") as Array:
		var m: ShaderMaterial = ((q.lie as SubViewport).get_child(0) as CanvasItem).material
		was = m.get_shader_parameter("bs_climate")
		m.set_shader_parameter("bs_climate", tex)
		(q.held as Array).fill(NearGround.NOWHERE)
		q.idle = false
		q.whole = false
	return was


# ---- the grass the plants ask for against the grass the ground is painted with, by squares of 2 m; not: where none is let grow
func _grass(id: String, region: RefCounted, near: NearGround, lie: RefCounted, not_in: Rect2) -> void:
	var img := _map(near)
	var org: Vector2 = region.get("origin")
	var c := near.get_viewport().get_camera_3d().global_position
	var mid := Vector2(roundf((c.x + org.x) / 2.0), roundf((c.z + org.y) / 2.0)) * 2.0
	var P: Array[float] = []
	var C: Array[float] = []
	var lush := 0.0
	var n := 0
	for j in range(-24, 24):
		for i in range(-24, 24):
			var x := mid.x + i * 2.0
			var z := mid.y + j * 2.0
			if not_in.has_point(Vector2(x, z)):
				continue
			var card := 0.0
			var green := 0.0
			for v in 4:
				for u in 4:
					var t := img.get_pixel(_px(x + 0.25 + 0.5 * u), _px(z + 0.25 + 0.5 * v)).a
					card += floorf(t) / 15.0 / 16.0
					green += clampf((t - floorf(t) - 0.02) / 0.95, 0.0, 1.0) / 16.0
			var g := 0.0
			var lu := 0.0
			for v in 2:
				for u in 2:
					var px := x + 0.5 + u
					var pz := z + 0.5 + v
					var h: Vector3 = _land(near, px, pz)
					var q: PackedFloat32Array = lie.call("grass", px, pz, h.x, h.y, h.z)
					g += q[0] * 0.25
					lu += q[4] * 0.25
			P.append(g)
			C.append(card)
			lush += absf(lu - green)
			n += 1
	var r := _r(P, C, 0)
	var r1 := _r(P, C, 48 * 9 + 13)      # (some 20 m on)
	var off := 0.0
	var mp := 0.0
	var mc := 0.0
	for i in n:
		off += absf(P[i] - C[i]) / n
		mp += P[i] / n
		mc += C[i] / n
	ok("%s: the plants' grass is the painted grass" % id, absf(mp - mc) < 0.04 and off < 0.10 and r > 0.88,
		"%.0f%% of the ground against %.0f%%, %.3f apart a square, together %.2f; how lush %.3f apart" % [100.0 * mp, 100.0 * mc, off, r, lush / n])
	ok("  negative: 20 m aside it is not", r1 < 0.6, "together %.2f" % r1)


# height, how level, wet at a place of the scene, off the near ground's posts
func _land(near: NearGround, x: float, z: float) -> Vector3:
	var a: PackedFloat32Array = near.get("_land0")
	var b: PackedFloat32Array = near.get("_land1")
	var fx := x / 4.0
	var fz := z / 4.0
	var i := floori(fx)
	var j := floori(fz)
	fx -= i
	fz -= j
	var out := Vector3.ZERO
	for k in 4:
		var w := (fx if k & 1 else 1.0 - fx) * (fz if k >> 1 else 1.0 - fz)
		var at := (((j + (k >> 1)) & 63) * 64 + ((i + (k & 1)) & 63)) * 4
		out += w * Vector3(a[at], sqrt(maxf(1.0 - a[at + 1] * a[at + 1] - a[at + 2] * a[at + 2], 0.0)), b[at])
	return out


# how two lists go together, the second turned round by `by`
static func _r(p: Array[float], q: Array[float], by: int) -> float:
	var n := p.size()
	var mp := 0.0
	var mq := 0.0
	for i in n:
		mp += p[i] / n
		mq += q[i] / n
	var a := 0.0
	var b := 0.0
	var c := 0.0
	for i in n:
		var u := p[i] - mp
		var v := q[(i + by) % n] - mq
		a += u * v
		b += u * u
		c += v * v
	return a / maxf(sqrt(b * c), 1.0e-9)


# ---- what it is kept out of
func _yard(near: NearGround, yard: Rect2) -> void:
	var img := _map(near)
	var inside := 0.0
	var beside := 0.0
	for j in 40:
		for i in 40:
			var p := yard.position + Vector2(i + 0.5, j + 0.5) * yard.size / 40.0
			var c := img.get_pixel(_px(p.x), _px(p.y))
			inside = maxf(inside, maxf(absf(c.r), maxf(absf(c.b), floorf(c.a))))
			c = img.get_pixel(_px(p.x), _px(p.y - 34.0))
			beside = maxf(beside, absf(c.r))
	ok("nothing of it lies in a yard it is kept out of: no lump, no stone, no grass", inside < 0.002, "%.4f" % inside)
	ok("  negative: beside the yard it does", beside > 0.01, "%.3f m" % beside)


# ---- inside a city: paved streets and building footprints stay flat (0), while unpaved city parks and borders 8+ m off keep full relief and grass (1)
func _city_paving(region: RefCounted, near: NearGround) -> void:
	var xf := Transform3D(Basis.IDENTITY, Vector3(1200.0, 0.0, -800.0))
	var settlements := [{
		"name": "test_city",
		"xf": xf,
		"lots": [{"x": 20.0, "z": 0.0, "w": 12.0, "d": 10.0, "ry": 0.35}],
		"ways": [{"w": 6.0, "pts": [[-30.0, 0.0], [50.0, 0.0]]}],
	}]
	var tiles := NearGround.pave_tiles_of(settlements)
	var probe := NearGround.new()
	probe.hold(region, {"pave_tiles": tiles})
	var kept: Array = probe.call("_keep_outs", Rect2(1160.0, -840.0, 120.0, 80.0))
	var on_road := float(probe.call("_leave", kept, 1200.0, -800.0, 0.0))
	var on_house := float(probe.call("_leave", kept, 1220.0, -800.0, 0.0))
	var in_park := float(probe.call("_leave", kept, 1200.0, -784.0, 0.0))
	var park_ours := probe.ours(Rect2(1180.0, -760.0, 32.0, 32.0))
	var street_ours := probe.ours(Rect2(1184.0, -816.0, 32.0, 32.0))
	ok("city streets and houses stay flat while unpaved city ground 16 m off keeps full relief",
		on_road == 0.0 and on_house == 0.0 and in_park == 1.0 and park_ours,
		"road=%.3f house=%.3f park=%.3f park_ours=%s" % [on_road, on_house, in_park, str(park_ours)])
	ok("  negative: a grass cell crossing a paved city street is not wholly NearGround's", not street_ours)
	var probe2 := NearGround.new()
	probe2.hold(region, {"pave_bins": NearGround.pave_bins_of(settlements)})
	var kept2: Array = probe2.call("_keep_outs", Rect2(1160.0, -840.0, 120.0, 80.0))
	ok("  lazy 512 m pave_bins match eager pave_tiles",
		float(probe2.call("_leave", kept2, 1200.0, -800.0, 0.0)) == on_road
		and float(probe2.call("_leave", kept2, 1220.0, -800.0, 0.0)) == on_house
		and float(probe2.call("_leave", kept2, 1200.0, -784.0, 0.0)) == in_park
		and probe2.ours(Rect2(1180.0, -760.0, 32.0, 32.0)) == park_ours
		and probe2.ours(Rect2(1184.0, -816.0, 32.0, 32.0)) == street_ours)
	probe2.free()
	probe.free()


# ---- a walk of 40 m: what was under the eye stays as it was
func _walk(region: RefCounted, near: NearGround, cam: Camera3D) -> void:
	var before := _map(near)
	var org: Vector2 = region.get("origin")
	var at := Vector2(cam.position.x + org.x, cam.position.z + org.y)
	cam.position += Vector3(-40.0, 0.0, 0.0)
	cam.position.y = float(region.call("local_h", cam.position.x, cam.position.z)) + 1.7
	await _settle(near, cam)
	var after := _map(near)
	var same := 0.0
	var new := 0.0
	for j in 60:
		for i in 60:
			var x := at.x - 30.0 + i * 0.75
			var z := at.y - 22.0 + j * 0.75
			same = maxf(same, absf(before.get_pixel(_px(x), _px(z)).r - after.get_pixel(_px(x), _px(z)).r))
			new = maxf(new, absf(before.get_pixel(_px(x - 66.0), _px(z)).r - after.get_pixel(_px(x - 66.0), _px(z)).r))
	ok("the ground one walks over stays as it lay", same == 0.0, "%.4f m" % same)
	ok("  negative: where one has come to is new", new > 0.005, "%.3f m" % new)


# ---- the off switch
func _off(region: RefCounted, near: NearGround, cam: Camera3D) -> void:
	var g: ShaderMaterial = region.get("mat_ground")
	var down: Variant = g.get_shader_parameter("ng_sink")
	ok("the chunks step down under it", down is Vector4 and (down as Vector4).w > 0.1, str(down))
	near.on = false
	near.step(cam.global_position, FAR, 1.0)
	var back: Variant = g.get_shader_parameter("ng_sink")
	ok("switched off nothing of it is drawn and the chunks stand as they stood", not near.visible and back is Vector4 and (back as Vector4).w == 0.0, str(back))
	near.on = true


# ---- the meadow past it, by the rules
func _plants(region: RefCounted, lie: RefCounted) -> void:
	var s := Sward.new()
	var rings := func(elsewhere: bool) -> Dictionary:
		s.near_elsewhere = elsewhere
		s.set("_ctx", {"base_dens": 0.85, "plume_on": true})
		s.call("_plan", Vector3.ZERO)
		var of := {}
		for q: Array in s.get("_pending"):
			of[(q[1] as Vector3i).x] = true
		return of
	var with: Dictionary = rings.call(true)
	var without: Dictionary = rings.call(false)
	ok("the meadow leaves its near ring to it", with.has(1) and with.has(2) and not with.has(0) and not with.has(3), str(with.keys()))
	ok("  negative: alone it grows its own", without.has(0) and without.has(3), str(without.keys()))
	s.free()
	var smp: RefCounted = (load("res://xanadu/xa_sampler.gd") as GDScript).new(region)
	var n := {}
	for id: String in ["the Bowl", "the Catch"]:
		var at: Vector2 = SPOTS[id] if SPOTS.has(id) else DUNES
		var p: Vector2 = region.call("sphere_to_scene", at.x, at.y)
		for by in [null, lie]:
			smp.set("lie", by)
			var ctx: Dictionary = Sward._make_ctx(smp)
			var cells := 0
			for j in range(-2, 3):
				for i in range(-2, 3):
					var cell: Dictionary = Sward._build_cell(smp, ctx, 1, floori(p.x / 32.0) + i, floori(p.y / 32.0) + j)
					cells += (cell["mid"] as PackedFloat32Array).size() / 16
			n[[id, by != null]] = cells
	var bowl := float(n[["the Bowl", true]]) / maxf(n[["the Bowl", false]], 1.0)
	var dunes := float(n[["the Catch", true]]) / maxf(n[["the Catch", false]], 1.0)
	ok("the meadow thins where the rules have less grass: on the Catch's dunes to under half", dunes < 0.5 and bowl > dunes, "%.0f%% of its blades there, %.0f%% in the Bowl" % [100.0 * dunes, 100.0 * bowl])
	ok("  negative: without the rules it grew on the dunes too", int(n[["the Catch", false]]) > 200, "%d blades in 160 m" % n[["the Catch", false]])
	# and the trees: what may stand on a place, and how thick its biome's woods are
	var dune: Vector2 = region.call("sphere_to_scene", DUNES.x, DUNES.y)
	var hill: Vector2 = region.call("sphere_to_scene", (SPOTS["Xanadu"] as Vector2).x, (SPOTS["Xanadu"] as Vector2).y)
	var none: Vector2 = lie.call("stand", dune.x, dune.y, float(region.call("height_at", dune.x, dune.y)), 1.0)
	var all: Vector2 = lie.call("stand", hill.x, hill.y, float(region.call("height_at", hill.x, hill.y)), 1.0)
	var wall: Vector2 = lie.call("stand", hill.x, hill.y, float(region.call("height_at", hill.x, hill.y)), cos(deg_to_rad(62.0)))
	ok("no tree in the Catch, which has no woods, and none on a wall", none.y == 0.0 and wall.x == 0.0, "%s, %s" % [none, wall])
	ok("  negative: on Xanadu's level ground they stand as they stood", all == Vector2.ONE, str(all))
	# and how green the place is, which the country's own undergrowth is as thick as
	var bare := float(lie.call("green", dune.x, dune.y, float(region.call("height_at", dune.x, dune.y))))
	var lawn := float(lie.call("green", hill.x, hill.y, float(region.call("height_at", hill.x, hill.y))))
	ok("the Catch's dunes are not green, and Xanadu's hills are", bare < 0.04 and lawn > 0.4, "%.2f, %.2f" % [bare, lawn])
	ok("  negative: Xanadu's hills are not, 3 km up", float(lie.call("green", hill.x, hill.y, 3000.0)) == 0.0)
