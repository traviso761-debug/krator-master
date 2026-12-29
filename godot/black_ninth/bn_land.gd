extends RefCounted
## THE DRY HOLLOW: the hill the house stands on, the plain round it with its dry river, and the walls that keep the sun from it, kilometres off. One height
## for every place (`ground`), so that whatever is set on the land asks the same question as the land: the shell's mesh (bn_z_shell.gd), the gorge's finer one
## (bn_z_gorge.gd), the rocks and the thorn. Metres; the tower's foot is the origin, y 0 the temple's floor; north is -z.
##   ground(x, z)       how high the land is
##   stair_y(z), stair_x(z)   the way up through the gorge: the road, nine flights and eight landings, the forecourt
##   sky_line(dir)      how high the rim stands in that direction as seen from the house (radians): when the sun is up in the hollow
##   near(z), far(z)    the meshes, into the shell's zone: the hill; the floor, the rim, and the white range behind it
##   marks()            what feet and buckets have written on the floor: the road, the goats' ways, the ashes
## The rim is a file (tools/make_rim.py: water has cut it out of a tableland).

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

# the road, from the last bend over the floor to the low place in the rim where the sun comes up. It is no straight road: it was laid where the tower has whoever
# comes in sight for an hour (metres, x and z). In a stretch of `ROAD_W` it is trodden bare
const ROAD := [[48.6, 268.0], [50.5, 281.0], [55.0, 297.0], [61.0, 316.0], [62.0, 338.0], [57.0, 362.0], [59.0, 390.0], [77.0, 424.0], [111.0, 456.0], [156.0, 480.0], [204.0, 492.0],
	[262.0, 490.0], [330.0, 468.0], [404.0, 425.0], [480.0, 366.0], [566.0, 298.0], [664.0, 232.0], [776.0, 172.0], [900.0, 122.0], [1040.0, 84.0]]
const ROAD_W := 4.0
# where the goats go: up out of the river, along under the bluff and round the house's back to the kitchen's ash; and one over to the west, where there is grass
const GOATS := [[[170.0, 190.0], [139.0, 176.0], [112.0, 170.0], [92.0, 158.0], [80.0, 140.0], [77.0, 122.0], [84.0, 100.0], [82.0, 78.0], [87.0, 56.0], [80.0, 30.0], [83.0, 6.0], [76.0, -20.0], [58.0, -44.0], [34.0, -66.0],
	[6.0, -78.0], [-24.0, -74.0], [-50.0, -58.0], [-68.0, -34.0], [-74.0, -6.0], [-82.0, 22.0], [-79.0, 48.0], [-75.0, 66.0], [-73.0, 80.0]],
	[[-74.0, 78.0], [-92.0, 92.0], [-104.0, 114.0], [-128.0, 122.0], [-160.0, 118.0], [-214.0, 136.0], [-300.0, 122.0]],
	[[14.6, 133.2], [22.0, 130.6], [30.0, 130.9], [38.0, 133.4], [46.0, 132.4], [54.0, 131.0], [63.0, 127.6], [77.0, 122.0]],      # (and one to the straw)
	[[-62.2, 84.4], [-64.6, 85.8], [-66.8, 91.0], [-72.0, 97.0], [-81.0, 98.0], [-92.0, 92.0]],      # and the way the wood comes to the kitchen's door
	[[221.0, 233.0], [205.0, 222.0], [188.0, 205.0], [170.0, 190.0]],      # and the ice, from the pan (bn_hill.gd, `_ice`)
	[[-128.0, 122.0], [-133.5, 132.0], [-135.8, 142.5], [-137.2, 146.2]]]      # and the way home, for the goats
# where the last of the year's water stands, under the eastern fans, and freezes: its middle, and how far it goes each way
const PAN := [286.0, 246.0, 66.0, 40.0]
# ashes: where they fall, which way they run, how long and how wide the fan has got
const ASHES := [[-60.8, 78.25, -1.0, 0.0, 26.0, 9.5]]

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
	if z > 126.0 and z < 330.0:
		var sx := stair_x(z)
		var sy := stair_y(z) - 0.35 * (1.0 - smoothstep(Z0 - 1.6, Z0 - 0.4, z))      # (under the stair it lies a little deeper; at its foot it does not)
		var side := smoothstep(9.0, 15.0, x - sx)
		var n1 := noise("rough", 21, 23.0, 5, true).get_noise_2d(x * 1.6, z * 1.6)
		var bank := side * (0.1 + 1.3 * n1) * smoothstep(300.0, 210.0, z)      # (the lip on its east side; one looks out over it)
		var fall := smoothstep(13.0, 46.0 + 8.0 * n1, x - sx)
		var ends := 1.0 - smoothstep(262.0, 324.0, z)      # (the road goes down its nose: as steep as a loaded mule will, and no steeper)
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
const RIM := "res://black_ninth/tex/rim.bin.gz"
static var _rim := {}


## the file: {cols, rows, v: the corners column by column (north by east, from the floor outward; one column more than there are, to close it), a, b: its two
## pictures, line: how high it stands as one sees it from the house, every half degree from the south over the west, far: and how far off}
static func rim() -> Dictionary:
	if _rim.is_empty():
		var f := FileAccess.get_file_as_bytes(RIM)
		if f.is_empty():
			push_error("bn_land: no rim (tools/make_rim.py)")
			return {"cols": 0, "rows": 0, "line": [0.0], "far": [3450.0]}
		var b := f.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
		var e := b.find(10)
		_rim = JSON.parse_string(b.slice(0, e).get_string_from_ascii())
		var at := e + 1
		at += (4 - at % 4) % 4
		var n := (int(_rim["cols"]) + 1) * int(_rim["rows"]) * 12
		_rim["v"] = b.slice(at, at + n).to_vector3_array()
		at += n
		for j in 2:
			var im := Image.new()
			im.load_png_from_buffer(b.slice(at, at + int(_rim["png"][j])))
			at += int(_rim["png"][j])
			im.generate_mipmaps()
			_rim["ab"[j]] = ImageTexture.create_from_image(im)
	return _rim


static func _round(a: Array, dir: Vector3) -> float:
	var t := fposmod((rad_to_deg(atan2(dir.x, -dir.z)) + 180.0) / 360.0, 1.0) * a.size() - 0.5
	var j := int(floorf(t))
	return lerpf(float(a[posmod(j, a.size())]), float(a[posmod(j + 1, a.size())]), t - floorf(t))


static func sky_line(dir: Vector3) -> float:
	return deg_to_rad(_round(rim()["line"], dir))


## how much of the sun's disc stands over the rim
static func clear(sun: Vector3) -> float:
	return smoothstep(-0.0046, 0.0060, asin(clampf(sun.y, -1.0, 1.0)) - sky_line(sun))


# ------------------------------------------------------------------ the meshes
static func materials(m: RefCounted) -> void:
	for id: String in ["land", "land.far"]:
		if (m.get("added") as Dictionary).has(id):      # (one land for the gorge and for the shell)
			BnMats.again(m, id)
			continue
		var here := id == "land"
		var s := ShaderMaterial.new()
		s.shader = load(S + ("bn_land.gdshader" if here else "bn_rim.gdshader"))
		for q: Array in [["grass", "ground.puna"], ["scree", "rock.rubble.sturzstrom"], ["rock", "rock.basalt.flowbanded"], ["near", "rock.granite.tor"]]:
			if here or str(q[0]) != "rock":
				s.set_shader_parameter(str(q[0]) + "_a", m.call("tex", q[1], "albedo"))
			if here:
				s.set_shader_parameter(str(q[0]) + "_n", m.call("tex", q[1], "normal"))
		s.set_shader_parameter("snow_a", m.call("tex", "ground.snow.drift", "albedo"))
		if here:
			var w := marks()
			s.set_shader_parameter("pan", Vector4(PAN[0], PAN[1], PAN[2], PAN[3]))
			for j in 2:
				s.set_shader_parameter(["marks_a", "marks_b"][j], w[j])
				s.set_shader_parameter(["at_a", "at_b"][j], Vector4(MARKS[j][0], MARKS[j][1], 1.0 / (float(MARKS[j][2]) * float(MARKS[j][4])), 1.0 / (float(MARKS[j][3]) * float(MARKS[j][4]))))
		else:
			s.set_shader_parameter("rim_a", rim()["a"])
			s.set_shader_parameter("rim_b", rim()["b"])
		m.call("add", id, {"mat": s, "gi": Color(0.20, 0.17, 0.14), "cast": here})
	if (m.get("added") as Dictionary).has("land.white"):
		BnMats.again(m, "land.white")
	else:
		var w := ShaderMaterial.new()
		w.shader = load(S + "bn_white.gdshader")
		m.call("add", "land.white", {"mat": w, "gi": Color(0.4, 0.4, 0.42), "cast": false})


## the sun has gone behind the rim, or not yet come over it: what the land needs to know of it (black_ninth.gd, after the sky has set its lamps)
static func sun(m: Object, dir: Vector3, col: Color, e: float) -> void:
	var far_off := _round(rim()["far"], dir)
	var line := Vector2(far_off * tan(sky_line(dir)) + 45.0, far_off)
	for id: String in ["land", "land.far", "land.white"]:
		var s: ShaderMaterial = m.call("mat", id)
		s.set_shader_parameter("sun_dir", dir)
		s.set_shader_parameter("sun_col", Vector3(col.r, col.g, col.b) * e)
		s.set_shader_parameter("rim", line)


## the air that lies in the hollow: it has the colour of the sky just over the rim, a little less of it, and at night what the planet lends it (`look` is the
## sky's: display colours, as its own shader mixes them; `shine` colour times strength)
static func air(m: Object, look: Dictionary, over: float, to_sun: Vector3, sun_c: Color, to_planet: Vector3, shine: Color, hour := 12.0) -> void:
	# (the hollow is a bowl: what is cold runs down into it all night and lies there till the sun is over the rim, and comes back at dusk)
	var still := maxf(smoothstep(20.0, 25.5, hour) + smoothstep(8.8, 6.9, hour), 0.45 * smoothstep(16.2, 18.2, hour)) if hour > 12.0 else smoothstep(9.2, 7.0, hour)
	var hor: Array = look["hor"]
	var zen: Array = look["zen"]
	var c := Color(lerpf(zen[0], hor[0], 0.41), lerpf(zen[1], hor[1], 0.41), lerpf(zen[2], hor[2], 0.41)).srgb_to_linear()
	var l := c.get_luminance()
	# (by night it is thin and clear, and the walls of the hollow stand in the planet's light, bed over bed; the haze of the day laid over them made paper of them)
	var night := smoothstep(18.5, 20.6, hour) if hour > 12.0 else smoothstep(6.0, 4.6, hour)
	c = c.lerp(Color(l, l, l), 0.45 * over).lerp(Color(0.80 * l, 0.98 * l, 1.30 * l), 0.5 * (1.0 - over)) * AIR[0] + shine * float(AIR[1]) * lerpf(1.0, 0.6, night)
	var by_sun := over > 0.02
	var g := (sun_c if by_sun else shine) * float(AIR[2] if by_sun else AIR[3])
	for id: String in ["land", "land.far", "land.white"]:
		var s: ShaderMaterial = m.call("mat", id)
		s.set_shader_parameter("haze_col", Vector3(c.r, c.g, c.b))
		s.set_shader_parameter("haze", Vector4(0.00003, 0.0009 * lerpf(1.0, 0.36, night), 95.0, PLAIN))
		s.set_shader_parameter("mist", Vector2(0.0008 + 0.0092 * clampf(still, 0.0, 1.0), 7.0))
		s.set_shader_parameter("glow_dir", to_sun if by_sun else to_planet)
		s.set_shader_parameter("glow_col", Vector3(g.r, g.g, g.b))
	for id: String in ["yd.low", "yd.up", "gg.yard"]:      # (what the puddles mirror is as bright as the day)
		if (m.get("added") as Dictionary).has(id):
			(m.call("mat", id) as ShaderMaterial).set_shader_parameter("lum", c.get_luminance() * 1.6)


const AIR := [1.0, 0.085, 0.055, 0.06]      # how much of the sky's colour, of the planet's light; and toward the sun, toward the planet


## what falls on the two ranges of mountains, whose shaders reckon their light by themselves: the whole sky (a third brighter than it is just over the rim; by night some blue
## in the place of its stars), the sun, the planet. By night the eye is open for a yard with lanterns in it, and what stands in the planet's light four kilometres off would be
## as bright as a wall beside one: with a third of it they are mountains by night
static func far_light(m: Object, to_sun: Vector3, sun_c: Color, to_planet: Vector3, shine: Color, night: float) -> void:
	var less := lerpf(1.0, 0.31, night)
	for id: String in ["land.far", "land.white"]:
		var s: ShaderMaterial = m.call("mat", id)
		s.set_shader_parameter("all_col", ((s.get_shader_parameter("haze_col") as Vector3) * 1.33 + Vector3(0.15, 0.17, 0.205) * night) * less)
		s.set_shader_parameter("day_dir", to_sun)
		s.set_shader_parameter("day_col", Vector3(sun_c.r, sun_c.g, sun_c.b))
		s.set_shader_parameter("night_dir", to_planet)
		s.set_shader_parameter("night_col", Vector3(shine.r, shine.g, shine.b) * less)


## the fog the lamps stand in is ninety metres deep and lies over all that is behind it, the hollow's floor too; over the mountains it is laid by hand, as much of it as there
## is where one stands: without it a line ran round the hollow where its floor ends and they begin
static func veil(m: Object, env: Environment) -> void:
	for id: String in ["land.far", "land.white"]:
		(m.call("mat", id) as ShaderMaterial).set_shader_parameter("veil", exp(-env.volumetric_fog_density * env.volumetric_fog_length) if env.volumetric_fog_enabled else 1.0)


static func _mesh(st: Array, name: String, key: String, z: Node3D) -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = st[0]
	a[Mesh.ARRAY_NORMAL] = st[1]
	a[Mesh.ARRAY_COLOR] = st[2]
	a[Mesh.ARRAY_INDEX] = st[3]
	return _lay(a, name, key, z)


static func _lay(a: Array, name: String, key: String, z: Node3D) -> MeshInstance3D:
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


## a sheet of land: x0, z0 to x1, z1 every `st` metres, where `keep(x, z)` says so (and `more(x, z)` metres higher there)
static func patch(z: Node3D, name: String, x0: float, z0: float, x1: float, z1: float, st: float, keep: Callable, edge := 0.0, under := false, more := Callable()) -> MeshInstance3D:
	var nx := roundi((x1 - x0) / st) + 1
	var nz := roundi((z1 - z0) / st) + 1
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		var zz := z0 + st * j
		for i in nx:
			h[j * nx + i] = ground(x0 + st * i, zz, under) + (float(more.call(x0 + st * i, zz)) if more.is_valid() else 0.0)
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
	patch(z, "Hill", -186.0, -176.0, 186.0, 331.6, 1.8, func(x: float, zz: float) -> bool: return not hole(x, zz) and not in_gorge(x, zz), 0.6)


const RINGS := [150.0, 178.0, 210.0, 246.0, 288.0, 336.0, 392.0, 456.0, 530.0, 614.0, 706.0, 804.0, 906.0, 966.0]


## how high the far floor is DRAWN at a place out of the near sheet: between two of its rings it is a straight line, whatever `plain` says (up to 700 m from the axis)
static func far_floor(x: float, z: float) -> float:
	var r := V(x, z).length()
	var j := 0
	while j < RINGS.size() - 2 and r > float(RINGS[j + 1]):
		j += 1
	var u := V(x, z) / r
	var a := u * float(RINGS[j])
	var b := u * float(RINGS[j + 1])
	return lerpf(plain(a.x, a.y), plain(b.x, b.y), (r - float(RINGS[j])) / (float(RINGS[j + 1]) - float(RINGS[j]))) - 0.25


static func far(z: Node3D) -> void:
	# the floor, out to where the rim's own sheet begins
	var rs := PackedFloat32Array(RINGS)
	var na := 760
	var nr := rs.size()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	v.resize(na * nr)
	n.resize(na * nr)
	c.resize(na * nr)
	for j in nr:
		for i in na:
			var a := TAU * i / na
			var x := sin(a) * rs[j]
			var zz := -cos(a) * rs[j]
			# (toward the rim it takes the height of the rim's own edge, stands a hand over it there, and only then goes under it: where it did not, a crack of sky ran along the foot of the mountains)
			var y := plain(x, zz) - 0.25
			if rs[j] > 700.0:
				y = lerpf(y, _foot(a) + 0.3, smoothstep(700.0, 900.0, rs[j]))
			v[j * na + i] = Vector3(x, y - (0.0 if j < nr - 1 else 1.6), zz)
			c[j * na + i] = Color(1.0 - smoothstep(7.0, 12.0, absf(river(x, zz))), 0.12, 1.0, 1.0)
	for j in nr:
		for i in na:
			var du := v[j * na + (i + 1) % na] - v[j * na + (i + na - 1) % na]
			var dv := v[mini(nr - 2, j + 1) * na + i] - v[maxi(0, mini(nr - 2, j) - 1) * na + i]
			var nn := du.cross(dv).normalized()
			n[j * na + i] = nn if nn.y > 0.0 else -nn
	var t := PackedInt32Array()
	for j in nr - 1:
		for i in na:
			var a := j * na + i
			var b := j * na + (i + 1) % na
			t.append_array([a, a + na, b, b, a + na, b + na])
	_mesh([v, n, c, t], "Floor", "land", z)
	_rim_round(z)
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
	_mesh([v, n, c, t], "White", "land.white", z)


## how high the rim's inner edge lies in a direction (0 north, clockwise)
static func _foot(a: float) -> float:
	var q := rim()
	var n := int(q["cols"])
	if n == 0:
		return PLAIN
	var t := fposmod(a / TAU + 0.5, 1.0) * n
	var j := int(floorf(t))
	var v: PackedVector3Array = q["v"]
	return lerpf(v[j * int(q["rows"])].y, v[mini(j + 1, n) * int(q["rows"])].y, t - j)


## the rim itself: twelve pieces, so that what is behind one is not drawn
static func _rim_round(z: Node3D) -> void:
	var q := rim()
	var rows := int(q["rows"])
	var cols := int(q["cols"])
	if rows == 0:
		return
	var per := cols / 12
	var t := PackedInt32Array()
	for i in per:
		for j in rows - 1:
			var a := i * rows + j
			t.append_array([a, a + 1, a + rows, a + rows, a + 1, a + rows + 1])
	for k in 12:
		var from := k * per * rows
		var v: PackedVector3Array = (q["v"] as PackedVector3Array).slice(from, from + (per + 1) * rows)
		var uv := PackedVector2Array()
		uv.resize(v.size())
		for i in per + 1:
			for j in rows:
				uv[i * rows + j] = Vector2(float(k * per + i) / cols, (float(j) / (rows - 1) * (float(q["h"]) - 1.0) + 0.5) / float(q["h"]))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_INDEX] = t
		_lay(a, "Rim%02d" % k, "land.far", z)


# ------------------------------------------------------------------ what is written on the floor
# two pictures of it: near by, half a metre to a dot; and the whole floor to the south and east, a metre and a half (x0, z0, dots, dots, metres to a dot)
const MARKS := [[-186.0, -176.0, 744, 1016, 0.5], [-440.0, -440.0, 1024, 1024, 1.5]]
const WIDE := [6.0, 3.0]      # what a dot can say of how far the road is, and a path: metres


## r how near the road, g how near a path (1 on it, 0 at WIDE), b ashes and what else is thrown out
static func marks() -> Array:
	var out := []
	for q: Array in MARKS:
		var w := int(q[2])
		var h := int(q[3])
		var b := PackedByteArray()
		b.resize(w * h * 3)
		_tread(b, q, smoothed(ROAD), WIDE[0], 0)
		for g: Array in GOATS:
			_tread(b, q, smoothed(g), WIDE[1], 1)
		for a: Array in ASHES:
			_strew(b, q, a)
		var im := Image.create_from_data(w, h, false, Image.FORMAT_RGB8, b)
		im.generate_mipmaps()
		out.append(ImageTexture.create_from_image(im))
	return out


## a way through its points, rounded: a place every two metres or so
static func smoothed(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in a.size() - 1:
		var p0 := V(a[maxi(0, j - 1)][0], a[maxi(0, j - 1)][1])
		var p1 := V(a[j][0], a[j][1])
		var p2 := V(a[j + 1][0], a[j + 1][1])
		var p3 := V(a[mini(a.size() - 1, j + 2)][0], a[mini(a.size() - 1, j + 2)][1])
		var n := maxi(1, int(p1.distance_to(p2) / 2.0))
		for i in n:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(i) / n))
	out.append(V(a[-1][0], a[-1][1]))
	return out


static func _tread(b: PackedByteArray, q: Array, way: PackedVector2Array, wide: float, ch: int) -> void:
	var st: float = q[4]
	var w := int(q[2])
	var h := int(q[3])
	var wob := noise("tread", 91, 17.0, 2)
	for j in way.size() - 1:
		var a := (way[j] - V(q[0], q[1])) / st - V(0.5, 0.5)
		var e := (way[j + 1] - V(q[0], q[1])) / st - V(0.5, 0.5)
		var r := wide / st
		var x0 := maxi(0, int(minf(a.x, e.x) - r))
		var x1 := mini(w - 1, int(maxf(a.x, e.x) + r) + 1)
		var y0 := maxi(0, int(minf(a.y, e.y) - r))
		var y1 := mini(h - 1, int(maxf(a.y, e.y) + r) + 1)
		if x0 > x1 or y0 > y1:
			continue
		var d := e - a
		var l := maxf(d.length_squared(), 1e-6)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var p := V(x, y)
				var t := clampf((p - a).dot(d) / l, 0.0, 1.0)
				var k := 1.0 - (p - a - d * t).length() / r
				if k > 0.0:
					k = clampf(k + 0.05 * wob.get_noise_2d(float(q[0]) + x * st, float(q[1]) + y * st), 0.0, 1.0)
					var at := (y * w + x) * 3 + ch
					b[at] = maxi(b[at], int(k * 255.0))


## a fan of what is thrown out: from its head downhill, wider as it goes, thin at its foot
static func _strew(b: PackedByteArray, q: Array, f: Array) -> void:
	var st: float = q[4]
	var w := int(q[2])
	var h := int(q[3])
	var dir := V(f[2], f[3]).normalized()
	var o := V(f[0], f[1])
	var len: float = f[4]
	var c := (o + dir * len * 0.5 - V(q[0], q[1])) / st
	var r := int((len * 0.75 + float(f[5])) / st) + 2
	var wob := noise("strew", 92, 3.4, 3)
	for y in range(maxi(0, int(c.y) - r), mini(h - 1, int(c.y) + r) + 1):
		for x in range(maxi(0, int(c.x) - r), mini(w - 1, int(c.x) + r) + 1):
			var p := V(float(q[0]) + (x + 0.5) * st, float(q[1]) + (y + 0.5) * st) - o
			var s := p.dot(dir) / len
			var u := absf(p.dot(V(-dir.y, dir.x))) / (0.7 + float(f[5]) * pow(maxf(s, 0.0), 0.75))
			var e := wob.get_noise_2d(p.x, p.y)
			var k := smoothstep(-0.08, 0.02, s) * (1.0 - smoothstep(0.62, 1.05, s + 0.22 * e)) * (1.0 - smoothstep(0.55, 1.05, u + 0.30 * e))
			var at := (y * w + x) * 3 + 2
			b[at] = maxi(b[at], int(clampf(k, 0.0, 1.0) * 255.0))

