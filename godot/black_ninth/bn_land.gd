extends RefCounted
## THE DRY HOLLOW: the hill the house stands on, the plain round it with its dry river, and the walls that keep the sun from it, kilometres off. One height
## for every place (`ground`), so that whatever is set on the land asks the same question as the land: the shell's mesh (bn_z_shell.gd), the gorge's finer one
## (bn_z_gorge.gd), the rocks and the thorn. Metres; the tower's foot is the origin, y 0 the temple's floor; north is -z.
##   ground(x, z)       how high the land is
##   stair_y(z), stair_x(z)   the way up through the gorge: the road, nine flights and eight landings, the forecourt
##   sky_line(dir)      how high the rim stands in that direction as seen from the house (radians): when the sun is up in the hollow
##   near(z), far(z)    the two meshes, into the shell's zone

const BnPlan := preload("res://black_ninth/bn_plan.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const S := "res://black_ninth/shaders/"

const PLAIN := -36.0
# the stair: nine flights of fifteen, 0.163 by 0.36, and between them landings of 3.1 m
const Z0 := 215.8
const RISE := 22.0 / 135.0
const RUN := 0.36
const LAND := 3.1
const STEP := 15 * RUN + LAND                                   # a flight and its landing
const XM := [1.5, 0.5, -0.7, -1.2, -0.3, 0.9, 1.5, 0.9, 0.0]    # the flights' middles: nothing here goes straight to its door
const ROAD_UP := 8.6                                            # how much higher than the stair's foot the last bend is

# what the walls stand on: middle, half sizes, how high the rock is at their foot
const BLOCKS := [
	[0.0, 107.0, 54.0, 23.0, -14.2],       # the lower court
	[-1.5, 64.0, 58.5, 20.5, -9.6],        # the upper court between the quarters and the dojo
	[-39.0, 45.5, 8.5, 14.0, -8.0],        # the Comb
	[0.0, 11.0, 26.5, 37.5, -4.6],         # the temple
	[39.0, 9.0, 12.5, 36.0, -3.0]]         # the rib of rock the course is cleft in

# the rim as one sees it from the house: how high (degrees), all the way round from the south over the west; low in the north, where the sky has to be behind
# the tower, and for a few degrees in the east, where the sun comes up
const RIM := [[-180, 20.0], [-158, 23.0], [-132, 21.0], [-112, 23.5], [-90, 17.5], [-70, 20.5], [-50, 17.0], [-34, 13.0], [-21, 8.5], [-9, 6.2], [4, 7.6], [16, 11.5],
	[30, 14.5], [46, 18.5], [62, 17.0], [71, 12.0], [77, 7.6], [81, 4.2], [85, 2.4], [89, 2.0], [93, 4.6], [99, 12.0], [109, 19.0], [126, 21.5], [146, 17.0], [164, 18.0], [180, 20.0]]

static var _n := {}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func noise(id: String, seed: int, size: float, oct: int, ridged := false, warp := 0.0) -> FastNoiseLite:
	if not _n.has(id):
		var f := FastNoiseLite.new()
		f.seed = seed
		f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = 1.0 / size
		f.fractal_type = FastNoiseLite.FRACTAL_RIDGED if ridged else FastNoiseLite.FRACTAL_FBM
		f.fractal_octaves = oct
		f.fractal_gain = 0.48
		if warp > 0.0:
			f.domain_warp_enabled = true
			f.domain_warp_amplitude = warp
			f.domain_warp_frequency = 0.6 / size
		_n[id] = f
	return _n[id]


# ------------------------------------------------------------------ the way up
static func stair_y(z: float) -> float:
	if z >= Z0:
		return -34.0 + ROAD_UP * smoothstep(219.0, 256.0, z)
	var t := (Z0 - z) / STEP
	var j := floorf(t)
	if j >= 9.0 or (j == 8.0 and (t - j) * STEP >= 15 * RUN):
		return -12.0
	return -34.0 + 15.0 * RISE * (j + minf(1.0, (t - j) * STEP / (15 * RUN)))


static func stair_x(z: float) -> float:
	if z >= Z0:
		var t := clampf((z - 217.0) / 40.0, 0.0, 1.3)
		return 1.5 + 34.0 * t * t * (1.6 - 0.6 * t)      # (it comes in from the east along the crest: so one has the eight in a row before one, and not one behind the other)
	var t := (Z0 - z) / STEP
	var j := mini(8, int(t))
	var f := (t - j) * STEP
	return lerpf(XM[j], XM[mini(8, j + 1)], smoothstep(15 * RUN + 0.2, STEP - 0.3, f))


# ------------------------------------------------------------------ the hill
static func _box(x: float, z: float, b: Array) -> float:
	var qx := absf(x - float(b[0])) - float(b[2])
	var qz := absf(z - float(b[1])) - float(b[3])
	return Vector2(maxf(qx, 0.0), maxf(qz, 0.0)).length() + minf(maxf(qx, qz), 0.0)


## the crag behind the temple, that the Mouth is in: how high it is at a place (it has no edge toward the temple: there it is a wall, bn_z_shell.gd)
static func crag(x: float, z: float) -> float:
	var q := Vector2((x + 2.0) / 23.0, (z + 36.5) / 15.0)
	var a := 1.0 - q.length()
	return -60.0 + 80.5 * smoothstep(-0.42, 0.16, a) + 3.6 * noise("crag", 71, 9.0, 4, true).get_noise_2d(x, z)


static func plain(x: float, z: float) -> float:
	var y := PLAIN + 1.3 * noise("plain", 11, 130.0, 3).get_noise_2d(x, z) + 0.35 * noise("tuss", 12, 17.0, 3).get_noise_2d(x, z)
	return y - 1.7 * (1.0 - smoothstep(5.0, 13.0, absf(river(x, z))))


## how far a place is from the middle of the dry river, east of the hill
static func river(x: float, z: float) -> float:
	return x - (142.0 + 34.0 * sin(z / 96.0) + 13.0 * sin(z / 39.0 + 1.0) + 0.10 * z)


## under: what one walks on below the overhang, not the top of the rock
static func ground(x: float, z: float, under := false) -> float:
	var y := plain(x, z)
	# how far one is from the nearest wall, and what that wall stands on
	var d := 1e9
	var w := 0.0
	var b := 0.0
	for q: Array in BLOCKS:
		var e := _box(x, z, q)
		d = minf(d, e)
		var k := 1.0 / pow(maxf(e, 0.0) + 2.0, 3.0)
		w += k
		b += k * float(q[4])
	b /= w
	if d < 112.0:
		var rough := noise("rough", 21, 23.0, 5, true)
		var r0 := rough.get_noise_2d(x, z) * 0.5 + 0.5
		var t := clampf((d - 6.0) / (84.0 + 26.0 * (noise("lobes", 23, 90.0, 2).get_noise_2d(x, z))), 0.0, 1.0)
		var sheer := 8.6 * (1.0 - 0.45 * smoothstep(0.8, 4.4, d + 2.4 * r0) - 0.55 * smoothstep(6.0, 12.5, d + 5.0 * (r0 - 0.4)))
		var h := maxf(b - 8.6 - PLAIN, 0.0) * pow(1.0 - t, 1.65) + sheer
		# ribs of rock running down it, and beds that stand out along it
		h += 5.2 * (r0 - 0.55) * smoothstep(2.0, 12.0, d) * pow(1.0 - t, 0.55) * smoothstep(1.0, 0.72, t)
		var bed := fposmod((h + 1.4 * r0) / 4.6, 1.0)
		h += 1.15 * (smoothstep(0.0, 0.75, bed) - bed) * smoothstep(3.0, 14.0, d) * (1.0 - t)
		y = maxf(y, PLAIN + h) if t < 1.0 else y
	# the crag, and the rib's own top
	if z < 4.0:
		y = maxf(y, crag(x, z))
	var rib := _box(x, z, [38.6, 10.0, 11.0, 36.5])
	if rib < 14.0:
		y = maxf(y, lerpf(y, 10.6 + 1.7 * noise("rib", 27, 8.0, 3, true).get_noise_2d(x, z) + 0.045 * (30.0 - z), 1.0 - smoothstep(-1.0, 9.0, rib + 3.0 * noise("rough", 21, 23.0, 5, true).get_noise_2d(z, x))))
	# (toward the dojo it was quarried down, till that house's eave went over it)
	if z > 36.5 and z < 60.0 and x > 25.0 and x < 64.0:
		y = minf(y, lerpf(14.0, lerpf(5.6, 1.6, smoothstep(45.0, 50.0, x)), smoothstep(36.5, 42.4, z)))
	# the shoulder the stair goes up by, and the ridge the road comes over
	if z > 126.0 and z < 300.0:
		var sx := stair_x(z)
		var sy := stair_y(z) - 0.35 * (1.0 - smoothstep(Z0 - 1.6, Z0 - 0.4, z))      # (under the stair it lies a little deeper; at its foot it does not)
		var side := smoothstep(9.0, 15.0, x - sx)
		var n1 := noise("rough", 21, 23.0, 5, true).get_noise_2d(x * 1.6, z * 1.6)
		var bank := side * (0.1 + 1.3 * n1) * smoothstep(300.0, 210.0, z)      # (the lip on its east side; one looks out over it)
		var fall := smoothstep(13.0, 46.0 + 8.0 * n1, x - sx)
		var ends := 1.0 - smoothstep(263.0, 292.0, z)
		if x > sx - 14.0:
			y = maxf(y, lerpf(y, sy + bank, (1.0 - fall) * ends))
		else:
			y = maxf(y, lerpf(y, sy + 1.2, ends * (1.0 - smoothstep(14.0, 52.0, sx - x))))
		if not under:
			y = maxf(y, bluff(x, z))
	return y


## the bluff west of the stair that the eight lean out of: its top, and nothing east of its brow
static func brow_x(z: float) -> float:
	return -1.4 + 1.9 * noise("brow", 31, 15.0, 3).get_noise_1d(z) - 17.0 * pow(clampf((z - 212.0) / 15.0, 0.0, 1.0), 1.5) - 5.5 * smoothstep(147.0, 137.0, z)


static func brow_y(z: float) -> float:
	return lerpf(9.6, -8.4, clampf((z - 142.0) / 74.0, 0.0, 1.0)) + 1.3 * noise("browy", 32, 12.0, 3).get_noise_1d(z)


static func bluff(x: float, z: float) -> float:
	var top := brow_y(clampf(z, 140.0, 219.0)) + 1.6 * noise("rib", 27, 8.0, 3, true).get_noise_2d(x, z) - 0.10 * maxf(0.0, -12.0 - x)
	# (behind the gatehouse it comes down to the wall as a slope: cut off upright there it stood over the lower court like a curtain)
	top -= 17.0 * (1.0 - smoothstep(131.0, 157.0, z + 6.0 * noise("rough", 21, 23.0, 5, true).get_noise_2d(x * 1.3, z))) * smoothstep(-15.5, -24.0, x)
	# (and back from its brow it is worn: one flat top with one slope at its end was a box from the courts)
	top -= 6.5 * smoothstep(5.2, 13.0, brow_x(z) - x) * smoothstep(-0.35, 0.75, noise("worn", 33, 19.0, 3, true).get_noise_2d(x, z * 0.8))
	top -= 12.5 * (1.0 - smoothstep(130.2, 135.4, z + 0.8 * noise("browy", 32, 12.0, 3).get_noise_1d(x * 3.0)))
	var w := smoothstep(-58.0, -26.0, x + 7.0 * noise("rough", 21, 23.0, 5, true).get_noise_2d(x, z)) * (1.0 - smoothstep(214.0, 231.0, z + 3.0 * noise("lobes", 23, 90.0, 2).get_noise_2d(x * 3.0, z))) * smoothstep(127.6, 133.0, z)
	return lerpf(PLAIN - 4.0, top, w) if x < brow_x(z) + 0.4 else -99.0


# ------------------------------------------------------------------ the rim
static func rim_deg(az: float) -> float:
	az = wrapf(az, -180.0, 180.0)
	for j in range(1, RIM.size()):
		if az <= float(RIM[j][0]):
			return lerpf(RIM[j - 1][1], RIM[j][1], smoothstep(0.0, 1.0, inverse_lerp(RIM[j - 1][0], RIM[j][0], az)))
	return RIM[0][1]


static func rim_r(az: float) -> float:
	var a := deg_to_rad(az)
	return 3450.0 + 520.0 * noise("rimr", 41, 0.9, 2).get_noise_2d(cos(a), sin(a)) + 900.0 * smoothstep(9.0, 3.0, rim_deg(az))


static func walls(x: float, z: float) -> Array:
	var r := Vector2(x, z).length()
	var az := rad_to_deg(atan2(x, -z))
	var rc := rim_r(az)
	var hc := rc * tan(deg_to_rad(rim_deg(az))) + 40.0 - PLAIN
	var rf := rc * 0.27
	var s := (r - rf) / (rc - rf)
	var y := plain(x, z)
	if s <= 0.0:
		return [y, 0.0, 0.0]
	var n1 := noise("spur", 51, 1050.0, 5, true, 260.0).get_noise_2d(x, z) * 0.5 + 0.5
	var n2 := noise("gully", 52, 300.0, 4, true, 60.0).get_noise_2d(x, z) * 0.5 + 0.5
	var p := 0.12 * smoothstep(0.0, 0.34, s) * minf(1.0, s / 0.34) + 0.88 * pow(smoothstep(0.24, 1.0, s), 1.12)
	if s > 1.0:
		p = 1.0 - 0.75 * smoothstep(1.0, 1.42, s)
	var up := smoothstep(0.16, 0.52, s) * (1.0 - 0.55 * smoothstep(0.82, 1.02, s))
	var h := hc * p + hc * 0.42 * (n1 - 0.62) * up + minf(hc, 900.0) * 0.15 * (n2 - 0.55) * up
	# beds of hard rock: cliffs of a hundred metres with slopes of rubble between
	var bed := h / 118.0 + 0.35 * noise("tilt", 53, 2400.0, 2).get_noise_2d(x, z) + 0.00012 * x
	var f := bed - floorf(bed)
	h += 118.0 * (smoothstep(0.30, 0.78, f) - f) * 0.62 * smoothstep(0.2, 0.45, s)
	return [y + maxf(h, 0.0), n1, s]


static var _line := PackedFloat32Array()
static func sky_line(dir: Vector3) -> float:
	if _line.is_empty():
		_line.resize(180)
		for j in 180:
			var a := deg_to_rad(2.0 * j - 180.0)
			var m := 0.0
			var r := 700.0
			while r < 5200.0:
				m = maxf(m, atan2(float(walls(sin(a) * r, -cos(a) * r)[0]) - 45.0, r))
				r += 75.0
			_line[j] = m
	var t := fposmod((rad_to_deg(atan2(dir.x, -dir.z)) + 180.0) / 2.0, 180.0)
	var j := int(t) % 180
	return lerpf(_line[j], _line[(j + 1) % 180], t - floorf(t))


## how much of the sun's disc stands over the rim
static func clear(sun: Vector3) -> float:
	return smoothstep(-0.0046, 0.0060, asin(clampf(sun.y, -1.0, 1.0)) - sky_line(sun))


# ------------------------------------------------------------------ the meshes
static func materials(m: RefCounted) -> void:
	for id: String in ["land", "land.far"]:
		if (m.get("added") as Dictionary).has(id):      # (one land for the gorge and for the shell)
			BnMats.again(m, id)
			continue
		var s := ShaderMaterial.new()
		s.shader = load(S + "bn_land.gdshader")
		for q: Array in [["grass", "ground.puna"], ["scree", "rock.rubble.sturzstrom"], ["rock", "rock.basalt.flowbanded"], ["near", "rock.granite.tor"]]:
			s.set_shader_parameter(str(q[0]) + "_a", m.call("tex", q[1], "albedo"))
			s.set_shader_parameter(str(q[0]) + "_n", m.call("tex", q[1], "normal"))
		s.set_shader_parameter("snow_a", m.call("tex", "ground.snow.drift", "albedo"))
		m.call("add", id, {"mat": s, "gi": Color(0.20, 0.17, 0.14), "cast": id == "land"})


## the sun has gone behind the rim, or not yet come over it: what the land needs to know of it (black_ninth.gd, after the sky has set its lamps)
static func sun(m: Object, dir: Vector3, col: Color, e: float) -> void:
	var az := rad_to_deg(atan2(dir.x, -dir.z))
	for id: String in ["land", "land.far"]:
		var s: ShaderMaterial = m.call("mat", id)
		s.set_shader_parameter("sun_dir", dir)
		s.set_shader_parameter("sun_col", Vector3(col.r, col.g, col.b) * e)
		s.set_shader_parameter("rim", Vector2(rim_r(az) * tan(deg_to_rad(rim_deg(az))) + 40.0, rim_r(az)))


static func _mesh(st: Array, name: String, key: String, z: Node3D) -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = st[0]
	a[Mesh.ARRAY_NORMAL] = st[1]
	a[Mesh.ARRAY_COLOR] = st[2]
	a[Mesh.ARRAY_INDEX] = st[3]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.material_override = (z.get("mats") as Object).call("mat", key)
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	return mi


## what the house's own builders draw instead (x0, z0, x1, z1): the courts, the houses, the temple with its terrace, the cleft of the course
const HOLES := [[-53.4, 83.0, 53.4, 129.6], [-59.4, 58.2, -30.6, 83.5], [-46.6, 32.6, -30.6, 58.6], [-30.8, 37.6, 30.8, 83.5], [30.4, 44.6, 56.4, 81.6], [-25.2, -26.0, 25.2, 38.2], [31.4, -25.0, 44.6, 45.0], [-15.4, -26.6, -4.6, -13.0], [30.7, 37.6, 31.5, 45.2]]      # (the last: one row of the sheet between the upper court and the cleft, a fin eleven metres high)


static func hole(x: float, z: float) -> bool:
	for q: Array in HOLES:
		if x > float(q[0]) and x < float(q[2]) and z > float(q[1]) and z < float(q[3]):
			return true
	return false


## where the gorge has ground of its own (bn_z_gorge.gd)
static func in_gorge(x: float, z: float) -> bool:
	if z > 217.5:
		return z < 266.0 and x > -15.0 and x < maxf(13.4, stair_x(z) + 11.0)
	return z > 129.6 and x < 13.4 and x > (-15.0 if z < 142.0 else brow_x(z) - 5.0)


## a sheet of land: x0, z0 to x1, z1 every `st` metres, where `keep(x, z)` says so
static func patch(z: Node3D, name: String, x0: float, z0: float, x1: float, z1: float, st: float, keep: Callable, edge := 0.0, under := false) -> MeshInstance3D:
	var nx := roundi((x1 - x0) / st) + 1
	var nz := roundi((z1 - z0) / st) + 1
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		var zz := z0 + st * j
		for i in nx:
			h[j * nx + i] = ground(x0 + st * i, zz, under)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	v.resize(nx * nz)
	n.resize(nx * nz)
	c.resize(nx * nz)
	var wide := maxi(1, roundi(5.0 / st))
	for j in nz:
		var zz := z0 + st * j
		for i in nx:
			var x := x0 + st * i
			var y := h[j * nx + i]
			var a := h[j * nx + maxi(0, i - 1)]
			var b := h[j * nx + mini(nx - 1, i + 1)]
			var e := h[maxi(0, j - 1) * nx + i]
			var f := h[mini(nz - 1, j + 1) * nx + i]
			var m := (h[j * nx + maxi(0, i - wide)] + h[j * nx + mini(nx - 1, i + wide)] + h[maxi(0, j - wide) * nx + i] + h[mini(nz - 1, j + wide) * nx + i]) * 0.25
			var q := j * nx + i
			var out := i == 0 or j == 0 or i == nx - 1 or j == nz - 1
			v[q] = Vector3(x, y - (edge if out else 0.0), zz)
			n[q] = Vector3(a - b, 2.0 * st, e - f).normalized()
			var open := clampf(1.0 - 0.16 * (m - y), 0.38, 1.0)
			var wash := 1.0 - smoothstep(7.0, 12.0, absf(river(x, zz)))
			var cold := clampf(0.10 + 0.30 * (1.0 - open) + 0.16 * smoothstep(0.1, 0.6, n[q].z) + 0.010 * (y - PLAIN), 0.0, 1.0)
			if zz > 129.0 and zz < 264.0:      # (what is trodden)
				var way := 1.0 - smoothstep(2.4, 5.6, absf(x - stair_x(zz)) * (1.0 if zz < 219.0 else 0.72))
				wash = maxf(wash, 0.85 * way)
				open = lerpf(open, 1.0, way)
			c[q] = Color(wash, cold * (1.0 - wash), 1.0 - 0.85 * wash, open)
	var t := PackedInt32Array()
	for j in nz - 1:
		for i in nx - 1:
			if not bool(keep.call(x0 + st * (i + 0.5), z0 + st * (j + 0.5))):
				continue
			var a := j * nx + i
			t.append_array([a, a + 1, a + nx, a + 1, a + nx + 1, a + nx])
	return _mesh([v, n, c, t], name, "land", z)


static func near(z: Node3D) -> void:
	patch(z, "Hill", -186.0, -176.0, 186.0, 292.0, 1.8, func(x: float, zz: float) -> bool: return not hole(x, zz) and not in_gorge(x, zz), 0.6)


static func far(z: Node3D) -> void:
	var rs := PackedFloat32Array([150, 178, 210, 246, 288, 336, 392, 456, 530, 614, 706, 804, 906, 1008, 1108, 1204])
	while rs[-1] < 4650.0:
		rs.append(rs[-1] + 84.0)
	rs.append_array([4900.0, 5250.0])
	var na := 760
	var nr := rs.size()
	var h := PackedFloat32Array()
	var g := PackedFloat32Array()
	h.resize(na * nr)
	g.resize(na * nr)
	for j in nr:
		for i in na:
			var a := TAU * i / na
			var q := walls(sin(a) * rs[j], -cos(a) * rs[j])
			h[j * na + i] = float(q[0]) - 0.25
			g[j * na + i] = q[1]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	v.resize(na * nr)
	n.resize(na * nr)
	c.resize(na * nr)
	for j in nr:
		for i in na:
			var a := TAU * i / na
			var q := j * na + i
			v[q] = Vector3(sin(a) * rs[j], h[q], -cos(a) * rs[j])
	for j in nr:
		for i in na:
			var q := j * na + i
			var du := v[j * na + (i + 1) % na] - v[j * na + (i + na - 1) % na]
			var dv := v[mini(nr - 1, j + 1) * na + i] - v[maxi(0, j - 1) * na + i]
			var nn := du.cross(dv).normalized()
			if nn.y < 0.0:
				nn = -nn
			n[q] = nn
			var m := (h[j * na + (i + 3) % na] + h[j * na + (i + na - 3) % na] + h[mini(nr - 1, j + 2) * na + i] + h[maxi(0, j - 2) * na + i]) * 0.25
			var open := clampf(1.0 - 0.0075 * (m - h[q]), 0.35, 1.0)
			var y := h[q] - PLAIN
			var cold := smoothstep(420.0, 1050.0, y + 260.0 * (nn.z) + 200.0 * (0.6 - g[q]))
			var wash := 1.0 - smoothstep(7.0, 12.0, absf(river(v[q].x, v[q].z))) if rs[j] < 1100.0 else 0.0
			c[q] = Color(wash, cold, 1.0 - smoothstep(140.0, 420.0, y), open)
	var t := PackedInt32Array()
	for j in nr - 1:
		for i in na:
			var a := j * na + i
			var b := j * na + (i + 1) % na
			t.append_array([a, a + na, b, b, a + na, b + na])
	_mesh([v, n, c, t], "Hollow", "land.far", z)
	# and beyond the low places a white range that has nothing to do with any of this
	v = PackedVector3Array()
	n = PackedVector3Array()
	c = PackedColorArray()
	t = PackedInt32Array()
	var rg := noise("range", 61, 2600.0, 5, true, 500.0)
	for j in 9:
		var r := lerpf(9800.0, 14200.0, j / 8.0)
		for i in 421:
			var az := deg_to_rad(-62.0 + 0.5 * i)
			var p := Vector3(sin(az) * r, 0.0, -cos(az) * r)
			var low := smoothstep(4.0, 16.0, absf(rad_to_deg(az) - 87.0))
			var top := (0.35 + 0.65 * (rg.get_noise_2d(p.x, p.z) * 0.5 + 0.5)) * 2650.0 * lerpf(0.14, 1.0, low) * sin(PI * clampf(j / 8.0, 0.02, 0.98))
			p.y = PLAIN + top
			v.append(p)
			c.append(Color(0.0, 1.0, 0.0, 1.0))
	for j in 9:
		for i in 421:
			var du := v[j * 421 + mini(420, i + 1)] - v[j * 421 + maxi(0, i - 1)]
			var dv := v[mini(8, j + 1) * 421 + i] - v[maxi(0, j - 1) * 421 + i]
			var nn := du.cross(dv).normalized()
			n.append(nn if nn.y > 0.0 else -nn)
	for j in 8:
		for i in 420:
			var a := j * 421 + i
			t.append_array([a, a + 421, a + 1, a + 1, a + 421, a + 422])
	_mesh([v, n, c, t], "White", "land.far", z)
