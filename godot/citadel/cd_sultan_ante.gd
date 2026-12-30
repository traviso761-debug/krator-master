extends RefCounted
## THE ANTECHAMBER (2026-12-28): a white floor for the light. Five windows of coloured glass stand in the north wall, and seven metres before them the back of the great Hall. So the sun
## comes in twice a day, round one end of the Hall and round the other, and long after noon the panes go on one after another, from the west, and lay themselves along the whole room. The
## floor is of white felt, that they may; and the ceiling of little mirrors, each as round as a saucer, in each of which it all is once more (shaders/cd_sheesh.gdshader). When it is dark
## one candle is brought in.
## Axes: the zone's. The windows look north.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const X0 := -12.0
const X1 := 12.0
const Z0 := -22.0
const Z1 := -13.0
const H := 5.6
const SILL := 1.25
const WIN := Vector2(1.5, 2.7)
const AT := [-8.4, -4.2, 0.0, 4.2, 8.4]
## what each lets through of the sky: gold, water, wine, night, leaves
const TINT := [Color(1.0, 0.92, 0.74), Color(0.68, 0.93, 1.0), Color(1.0, 0.84, 0.80), Color(0.66, 0.78, 1.0), Color(0.80, 1.0, 0.72)]      # (what comes through each from the open sky; the strong colour is the sun's)
const HALL := AABB(Vector3(-18.6, -13.0, -85.6), Vector3(37.2, 32.9, 56.2))      # (what stands in the way: cd_shell_palace.gd _hall)
const PITCH := 0.36
const FIRST := Vector2(-11.16, -21.40)
const MANY := Vector2i(63, 26)
const TRAY := Vector2(5.6, -17.3)
const SEATS := [[6.0, -18.6], [6.75, -16.95], [5.1, -16.35], [4.6, -17.8]]
const SILKS := {"go": "da.#a57a26", "sf": "da.#a8591f", "gr": "da.#2c6345", "tq": "da.#1f7275", "bl": "da.#24458c", "vi": "da.#54326f", "wh": "da.#c9c1b0", "cr": "da.#7d2224"}
static var mirrors := 0


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for j in 5:
		win.append({"x": AT[j], "y": SILL, "w": WIN.x, "h": WIN.y, "head": "persian", "orders": [[0.05, -0.03, "gilt.2"], [0.14, 0.05, "gg.#17404f"], [0.04, 0.04, "gilt.2"]], "rev": "leafg.v",
			"fill": "gl.five%d" % j, "fill_d": 0.10, "pic": true, "lamp": [TINT[j], [3.4, 4.2, 2.8, 5.0, 3.8][j], 9.0, 0.5]})      # (the glass stands well forward: the sun comes in very slantwise)
	var r := Rooms.dress(z, "sultan.ante", {
		"floor": {"key": "blk"},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.95, "wal.p"], [0.95, 1.02, "gilt.2"], [1.02, 4.2, "da.#1d5168"], [4.2, 4.26, "gilt.2"], [4.26, 4.92, "ink.k"], [4.92, 99.0, "lime"]],
		"frieze": {"ids": ["paradise"], "y": 4.29, "h": 0.60, "key": "ink.k"},
		"door": {"h": {"orders": [[0.05, -0.05, "gilt.2"], [0.20, 0.05, "wal.p"], [0.04, 0.05, "gilt.2"]], "rev": "ta.#1c3f4c"}},
		"wall": [], "corn": {"honey": ["lime", "gilt.2"], "edge": "gilt.2", "tiers": 2, "wide": 0.36, "hi": 0.24, "out": 0.17}, "ceil": {"k": "none"}}, {"win": {0: win}})
	_felt(z, k)
	_mirrors(z, k, r)
	for j in 5:
		z.glass_sun("Ante%d" % j, Transform3D(Basis.IDENTITY, Vector3(AT[j], SILL + WIN.y * 0.5, Z0 - 0.10)), WIN.x, WIN.y, "gl_five%d" % j, 170.0, Vector3(X0, 0.0, Z0), Vector3(X1, H, Z1),
			{"k": 0.0004, "sat": 1.6, "mean": TINT[j], "back": 0.12, "back_r": 8.0, "spec": 0.0, "veil": [HALL]})
	# the eight standards that go before him, along the wall
	for j in 8:
		var hue: String = ["go", "vi", "gr", "cr", "tq", "sf", "bl", "wh"][j]
		var x := -10.4 + 2.05 * j + (4.4 if j > 3 else 0.0)
		k.put(Regalia.standard(k, hue, 3.4, SILKS[hue]), Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -13.36)))
	k.put(Regalia.litter(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-5.1, 0.012, -18.6)))
	k.sol_box(-6.5, 0.0, -19.5, -3.7, 1.9, -17.7)
	Sets.seat(z, r, 0, 1.6, 11.2, {"base": "wal.p", "bed": "vt.#451519", "cushions": ["da.#5d3d18", "vt.#1f2a4c", "da.#1d4a44"], "roll": "vt.#451519", "d": 0.85})
	# the bearers' place: four cushions round a tray, and on it the candle
	for j in 4:
		var q: Array = SEATS[j]
		var a := atan2(TRAY.x - float(q[0]), TRAY.y - float(q[1]))
		k.put(Parts.cushion(k, ["felt.b", "felt.m"][j % 2], 0.62, 0.62, 0.13, "wo.#4a1c1a"), Transform3D(Basis(Vector3.UP, a + 0.08 * (j - 1.5)), Vector3(q[0], 0.012, q[1])))
	Sets.tray(z, r, TRAY.x, TRAY.y - (Z0 + Z1) * 0.5, ["nuts"], {"r": 0.42, "h": 0.42, "ewer": true, "cups": 4})
	var c := Vector3(TRAY.x, 0.0, TRAY.y)
	k.lathe_at("brass", TRAY, PackedVector2Array([v2(0.085, 0.425), v2(0.088, 0.436), v2(0.060, 0.446), v2(0.020, 0.462), v2(0.014, 0.52), v2(0.026, 0.545), v2(0.013, 0.565), v2(0.014, 0.62), v2(0.046, 0.640), v2(0.048, 0.648), v2(0.026, 0.650)]), 22)
	k.lathe_at("candle", TRAY, PackedVector2Array([v2(0.024, 0.645), v2(0.0238, 0.80), v2(0.021, 0.812), v2(0.012, 0.806), v2(0.0, 0.803)]), 14)
	k.lathe_at("g.flame", TRAY, PackedVector2Array([v2(0.0, 0.812), v2(0.0085, 0.824), v2(0.0075, 0.842), v2(0.0, 0.878)]), 8)
	z.omni(c + Vector3(0, 0.92, 0), Color(1.0, 0.72, 0.42), 1.7, 15.0, {"role": "eve", "by": 0.0, "shadow": true, "size": 0.02, "att": 1.35, "gi": 0.55, "fog": 0.5, "spec": 0.3, "name": "Candle"})
	z.area(Vector3(0, H - 0.05, -17.5), Vector3.DOWN, 20.0, 6.0, Color(1.0, 0.76, 0.50), 0.020, 9.0, {"role": "eve", "by": 0.0, "shadow": false, "spec": 0.0, "fog": 0.0})      # (the mirrors give it back, a grain from each)
	Rooms.furnish(z, r, [["xanadu_book_lectern", 1.3, 1.6, 200.0], ["xanadu_common_water_clock", -10.8, -3.6, 40.0]])
	k.put(Regalia.peacock(k), Transform3D(Basis(Vector3.UP, -0.7), Vector3(2.9, 0.012, -15.4)))
	for x: float in [-6.4, 6.4]:
		z.probe(Rooms.p3(r, x, 2.8, 0), Vector3(12.8, 5.8, 9.2), {"box": true, "interior": true, "off": Vector3(0, -0.8, 0)})
	z.thing({"id": "sultan.day", "p": Rooms.p3(r, 1.3, 1.1, 1.6), "kind": "read"})
	z.thing({"id": "sultan.litter", "p": Vector3(-5.1, 1.0, -18.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "sultan.peacock", "p": Vector3(2.9, 0.9, -15.4), "kind": "look"})
	z.thing({"id": "sultan.felt", "p": Vector3(-1.2, 0.05, -17.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "sultan.mirrors", "p": Vector3(6.6, H - 0.1, -18.4), "kind": "look", "reach": 6.0})


## the felt, in one piece, its edge turned over a cord
static func _felt(z: Node3D, k: Cd) -> void:
	var sm: ShaderMaterial = z.mats.mat("quilted")
	sm.set_shader_parameter("way", PackedVector4Array([Vector4(-11.9, -16.0, -7.2, -16.2), Vector4(-7.2, -16.2, 0.0, -13.2), Vector4(11.9, -18.5, 8.6, -17.0), Vector4(8.6, -17.0, 0.0, -13.2), Vector4(0.0, -13.0, 0.0, -14.6), Vector4(0.0, -14.6, -3.4, -17.4)]))
	sm.set_shader_parameter("ways", 6)
	sm.set_shader_parameter("stands", Vector4(-5.1, -18.6, 1.1, 0.85))
	var l := Cd.inset(Cd.rect2(X0, Z0, X1, Z1), 0.30)
	k.flat("quilted", Cd.inset(l, 0.012), 0.013, true)
	k.sweep("felt.w", l, PackedVector2Array([v2(0.0, 0.0), v2(0.003, 0.012), v2(0.010, 0.016), v2(0.020, 0.0135), v2(0.024, 0.012)]), 0.0, {"closed": true})
	var line := PackedVector3Array()
	for q in Cd.inset(l, 0.085):
		line.append(Vector3(q.x, 0.0145, q.y))
	line.append(line[0])
	k.tube("wo.#1c3f63", line, 0.0042, 6)


static func _mirrors(z: Node3D, k: Cd, r: Dictionary) -> void:
	var top: PackedVector2Array = r["top"]
	k.flat("sheesh", top, H, false)
	mirrors = ((MANY.y + 1) / 2) * MANY.x + (MANY.y / 2) * (MANY.x - 1)
	var sm: ShaderMaterial = z.mats.mat("sheesh")
	sm.set_shader_parameter("fives", z.mats.call("art", "gl_fives"))
	sm.set_shader_parameter("pitch", PITCH)
	sm.set_shader_parameter("first", FIRST)
	sm.set_shader_parameter("many", Vector2(MANY))
	z.beams.append(sm)
	# (the hour comes to them from the host, and from each window whether the sun has come round to it)
	var was := [-1.0, -1.0]
	z.tick(func(_dt: float) -> void:
		var on := PackedFloat32Array()
		for g: Dictionary in z.glass:
			if g.has("on"):
				on.append(clampf(float(g["on"]) * 1.7, 0.0, 1.0) if g["lamp"].name.begins_with("Ante") else 0.0)
		if on.size() >= 5 and on.size() == z.glass.size():
			var five := PackedFloat32Array()
			for i in z.glass.size():
				if str(z.glass[i]["lamp"].name).begins_with("Ante"):
					five.append(on[i])
			sm.set_shader_parameter("on", five)
		var d: Dictionary = z.host.get("daylight") if z.host != null else {}
		if not d.is_empty() and (absf(float(d["day"]) - float(was[0])) > 0.002 or absf(float(d["dark"]) - float(was[1])) > 0.002):
			was[0] = d["day"]
			was[1] = d["dark"]
			sm.set_shader_parameter("day", d["day"])
			sm.set_shader_parameter("eve", d["dark"]))
