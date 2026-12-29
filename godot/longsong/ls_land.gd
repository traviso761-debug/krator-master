extends RefCounted
## THE GROUND: under the house, round it, and as far as anybody sees. One height for everything that asks (`ground(x, z)`, the house's own axes: x east,
## y up from the forecourt, z south), here and in the valley's own scene (`into_valley`), so that the house stands on the same rock from inside and from out.
##
##   far off      the valley as it is: its own baked heights (godot/data/oidong-valley/longsong: 4 m cells for 2.4 km, 32 m for 9.6, 160 m for 40), nothing changed.
##   near by      what the old house had been set down on is taken out again (`plain`): it was a rectangle of 692 x 556 m, turned by 28 degrees, with its edge
##                drawn out over 260 m of meadow (bake_valley.py, `_mon_shape`), and from anywhere above it one saw nothing else.
##   instead      THE ROCK: a whaleback of granite such as ice leaves behind: the side it came from is long and smooth and falls to the south; the side it went to
##                has been plucked away in steps, and looks north. The house is built into the steps. At its foot lies a shelf, and round the shelf
##                THE MERE: a bend that the river has left behind, open in the east, reeds in the west.

const DATA := "res://data/oidong-valley/longsong/"
const SEA := 2103.07              # the house's y 0, in metres above the sea
const RY := -0.49964413           # how the old house stood
const PAD := [-356.0, -292.0, 336.0, 264.0]
const APRON := 260.0
const MERE := -16.4               # the mere's water
const SHELF := -7.5               # the ward
const STEP2 := -4.0               # ... its second terrace
const BACK := 39.5                # what the rock is cut down to behind and beside the house

static var _near := PackedFloat32Array()
static var _mid := PackedFloat32Array()
static var _wide := PackedFloat32Array()
static var meta := {}
static var _fill := PackedFloat32Array()      # the meadow under the old pad, 8 m cells
const FN := 201
const FC := 8.0
const FH := 800.0


static func load_data() -> bool:
	if not _near.is_empty():
		return true
	if not FileAccess.file_exists(DATA + "near.bin"):
		return false
	_near = FileAccess.get_file_as_bytes(DATA + "near.bin").to_float32_array()
	_mid = FileAccess.get_file_as_bytes(DATA + "mid.bin").to_float32_array()
	_wide = FileAccess.get_file_as_bytes(DATA + "wide.bin").to_float32_array()
	meta = JSON.parse_string(FileAccess.get_file_as_string(DATA + "ground.json"))
	if _near.size() != 1201 * 1201 or _mid.size() != 601 * 601 or _wide.size() != 501 * 501:
		push_error("longsong: the valley's heights are not here (git lfs pull --include=godot/data/oidong-valley/**)")
		_near = PackedFloat32Array()
		return false
	_mend()
	return true


static func _grid(a: PackedFloat32Array, n: int, cell: float, half: float, x: float, z: float) -> float:
	var fx := (x + half) / cell
	var fz := (z + half) / cell
	var i := clampi(int(fx), 0, n - 2)
	var j := clampi(int(fz), 0, n - 2)
	var tx := clampf(fx - i, 0.0, 1.0)
	var tz := clampf(fz - j, 0.0, 1.0)
	var q := j * n + i
	return lerpf(lerpf(a[q], a[q + 1], tx), lerpf(a[q + n], a[q + n + 1], tx), tz)


## the valley as its data has it, the old pad and all
static func valley(x: float, z: float) -> float:
	var m := maxf(absf(x), absf(z))
	if m < 2392.0:
		return _grid(_near, 1201, 4.0, 2400.0, x, z) - SEA
	if m < 9560.0:
		return _grid(_mid, 601, 32.0, 9600.0, x, z) - SEA
	return _grid(_wide, 501, 160.0, 40000.0, x, z) - SEA


## how far outside the old pad a point lies
static func off_pad(x: float, z: float) -> float:
	var c := cos(RY)
	var s := sin(RY)
	var px := x * c - z * s
	var pz := x * s + z * c
	return Vector2(maxf(maxf(PAD[0] - px, px - PAD[2]), 0.0), maxf(maxf(PAD[1] - pz, pz - PAD[3]), 0.0)).length()


## The meadow is laid again where the pad was: from the ground all round it, the nearest counting most
static func _mend() -> void:
	var c := cos(RY)
	var s := sin(RY)
	var ring: Array[Vector3] = []
	var out := APRON + 22.0
	for q: Array in [[PAD[0], PAD[1], PI, 1.5 * PI], [PAD[2], PAD[1], 1.5 * PI, TAU], [PAD[2], PAD[3], 0.0, 0.5 * PI], [PAD[0], PAD[3], 0.5 * PI, PI]]:      # the four corners, and the sides between them
		for j in 9:
			var a := lerpf(q[2], q[3], j / 8.0)
			ring.append(Vector3(float(q[0]) + cos(a) * out, 0, float(q[1]) + sin(a) * out))
	for j in range(1, 18):
		var t := j / 18.0
		for e: float in [PAD[1] - out, PAD[3] + out]:
			ring.append(Vector3(lerpf(PAD[0], PAD[2], t), 0, e))
		for e: float in [PAD[0] - out, PAD[2] + out]:
			ring.append(Vector3(e, 0, lerpf(PAD[1], PAD[3], t)))
	for j in ring.size():
		var p := ring[j]
		var x := p.x * c + p.z * s
		var z := -p.x * s + p.z * c
		ring[j] = Vector3(x, _grid(_near, 1201, 4.0, 2400.0, x, z) - SEA, z)
	# coarse first (40 m), then drawn smooth
	var n := 41
	var h := PackedFloat32Array()
	h.resize(n * n)
	for j in n:
		for i in n:
			var x := -FH + 40.0 * i
			var z := -FH + 40.0 * j
			if off_pad(x, z) > out:
				h[j * n + i] = _grid(_near, 1201, 4.0, 2400.0, x, z) - SEA
				continue
			var a := 0.0
			var b := 0.0
			for p in ring:
				var w := 1.0 / pow((p.x - x) * (p.x - x) + (p.z - z) * (p.z - z) + 400.0, 1.35)
				a += p.y * w
				b += w
			h[j * n + i] = a / b
	_fill.resize(FN * FN)
	for j in FN:
		var fz := j * FC / 40.0
		var jj := clampi(int(fz), 0, n - 2)
		for i in FN:
			var fx := i * FC / 40.0
			var ii := clampi(int(fx), 0, n - 2)
			var row := [0.0, 0.0, 0.0, 0.0]
			for r in 4:
				var o := clampi(jj + r - 1, 0, n - 1) * n
				row[r] = cubic_interpolate(h[o + ii], h[o + ii + 1], h[o + maxi(ii - 1, 0)], h[o + mini(ii + 2, n - 1)], fx - ii)
			_fill[j * FN + i] = cubic_interpolate(row[1], row[2], row[0], row[3], fz - jj)


## the valley's floor with nothing on it
static func plain(x: float, z: float) -> float:
	if maxf(absf(x), absf(z)) > 790.0:
		return valley(x, z)
	var o := off_pad(x, z)
	if o > 300.0:
		return valley(x, z)
	var y := _grid(_fill, FN, FC, FH, x, z)
	return y if o < 262.0 else lerpf(y, valley(x, z), smoothstep(262.0, 300.0, o))


static var _noise := {}
static func noise(id: String, seed: int, size: float, oct := 4, ridged := false, warp := 0.0) -> FastNoiseLite:
	if _noise.has(id):
		return _noise[id]
	var n := FastNoiseLite.new()
	n.seed = seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 1.0 / size
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED if ridged else FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = oct
	if warp > 0.0:
		n.domain_warp_enabled = true
		n.domain_warp_amplitude = warp
		n.domain_warp_frequency = 1.0 / (size * 1.7)
		n.domain_warp_fractal_octaves = 2
	_noise[id] = n
	return n


# ------------------------------------------------------------------ the mere
const MC := Vector2(0, 40)        # what it bends round
const BENDS := [[-82.0, 0.0], [-64.0, 0.0], [-54.0, 10.0], [-36.0, 15.0], [-16.0, 16.0], [0.0, 18.0], [14.0, 28.0], [32.0, 54.0], [50.0, 52.0], [66.0, 30.0], [79.0, 0.0], [90.0, 0.0]]


## [how far from its middle line (inwards negative), half its width there]
static func mere(x: float, z: float) -> Vector2:
	var d := Vector2(x, z) - MC
	var az := rad_to_deg(atan2(d.x, -d.y))
	if absf(az) > 88.0:
		return Vector2(999, 0)
	var sa := sin(deg_to_rad(az)) / 345.0
	var ca := cos(deg_to_rad(az)) / 266.0
	var r := 1.0 / sqrt(sa * sa + ca * ca)
	var w := 0.0
	for j in range(1, BENDS.size()):
		if az <= float(BENDS[j][0]):
			w = lerpf(BENDS[j - 1][1], BENDS[j][1], smoothstep(0.0, 1.0, inverse_lerp(BENDS[j - 1][0], BENDS[j][0], az)))
			break
	if w > 0.0:
		w += (2.6 + 0.12 * w) * noise("shore", 72, 46.0, 3).get_noise_2d(x, z) * smoothstep(1.0, 8.0, absf(az))
	return Vector2(d.length() - r, w)


# ------------------------------------------------------------------ the rock
## how high it stands along its back (over the meadow), from one end to the other
static func back(x: float) -> float:
	var u := x - 6.0
	var e := exp(-pow(absf(u) / (248.0 if u > 0.0 else 318.0), 2.7))
	return (53.0 + 3.0 * noise("lobe", 76, 260.0, 2).get_noise_1d(x + 90.0) * smoothstep(100.0, 180.0, absf(u))) * e + 12.0 * exp(-pow((x + 402.0) / 84.0, 2.0)) + 9.0 * exp(-pow((x - 344.0) / 56.0, 2.0))


## where its broken side begins. Before the house it is a cliff (the Great Stair goes up it: ls_z_front.gd); to either side it lies down
static func toe(x: float) -> float:
	var far := absf(x)
	var n := noise("toe", 73, 96.0, 3)
	return lerpf(-11.0 + 5.0 * n.get_noise_1d(x * 1.7 + 300.0), -36.0 + 0.00115 * x * x + 17.0 * n.get_noise_1d(x) * smoothstep(80.0, 150.0, far), smoothstep(94.0, 186.0, far))


## how far it takes from there to its back
static func climb(x: float) -> float:
	var far := absf(x)
	return lerpf(40.0, 104.0 + 0.12 * far, smoothstep(90.0, 190.0, far))


static func rock(x: float, z: float, base: float) -> float:
	var top := back(x)
	if top < 0.05:
		return base
	var far := absf(x)
	# the north: pulled away in steps, along joints that stand upright and lie flat
	var jag := 12.0 * noise("joint", 74, 41.0, 2, true).get_noise_2d(x, z * 0.30) + 2.2 * noise("chip", 75, 9.0, 2).get_noise_2d(x, z)
	var t := (z - toe(x) + jag * smoothstep(84.0, 108.0, far) * lerpf(0.45, 1.0, smoothstep(94.0, 186.0, far))) / climb(x)
	if t <= 0.0:
		return base
	# the south: long, and smooth as a back
	var reach := 400.0 + 120.0 * noise("tail", 81, 470.0, 1).get_noise_1d(x + 60.0) - 0.35 * maxf(0.0, far - 120.0)
	var s := (z - (150.0 + 0.10 * far)) / reach
	var dn := 1.0 - smoothstep(0.0, 1.0, s) if s > 0.0 else 1.0
	var y := top * dn
	if t < 1.0:
		var f := smoothstep(0.0, 1.0, t) * 0.45 + t * 0.55
		var h := top * f
		# sheets: each lies flat and breaks off square
		var each := 8.6 + 2.6 * noise("sheet", 77, 120.0, 2).get_noise_1d(x)
		var q := h / each + 1.1 * noise("dip", 78, 74.0, 2).get_noise_2d(x, z)
		var fr := q - floorf(q)
		h += each * (smoothstep(0.50, 0.98, fr) - fr) * 0.94 * smoothstep(0.0, 0.10, t) * smoothstep(1.0, 0.80, t)
		y = minf(h, y)
	# (what is worn into the back: shallow, long, all one way; and a few low steps)
	var on := smoothstep(2.0, 12.0, y)
	y += (1.15 * noise("rub", 79, 44.0, 2).get_noise_2d(x * 1.7, z * 0.42) + 0.45 * noise("chip", 75, 9.0, 2).get_noise_2d(x, z)) * on
	var low := noise("ledge", 80, 58.0, 3, true).get_noise_2d(x * 1.2 + 40.0, z)
	y += 1.5 * smoothstep(0.30, 0.46, low) * on * smoothstep(1.0, 1.3, t)
	# (beside the house it does not stand over its walls: its back comes up with the house's own terraces)
	var side := 1.0 - smoothstep(118.0, 200.0, far)
	if side > 0.0 and z > 6.0:
		y = lerpf(y, minf(y, 36.5 + 0.30 * maxf(0.0, z - 15.0) + 1.6 * noise("dip", 78, 74.0, 2).get_noise_2d(x, z)), side)
	return base + maxf(y, 0.0)


## the shelf inside the mere's bend: how far in from its brow (m), and how high it lies
static func shelf(x: float, z: float) -> Vector2:
	if z > 64.0 or absf(x) > 260.0:
		return Vector2(-99, 0)
	var ragged := 2.0 * noise("chip", 75, 9.0, 2).get_noise_2d(x, z) + 4.0 * noise("joint", 74, 41.0, 2, true).get_noise_2d(x, z)
	var e := 1.0 - Vector2(x / 226.0, minf(z - 40.0, 0.0) / 250.0).length()
	var ins := e * 215.0 - ragged * smoothstep(20.0, 60.0, absf(x))
	var m := mere(x, z)
	if m.y > 0.0:
		ins = minf(ins, -(m.x + m.y) - 6.0 - ragged)
	var up := SHELF
	if absf(x) > 41.0:
		up = lerpf(SHELF, STEP2, smoothstep(-129.0, -127.0, z))
		up = lerpf(up, -0.06, smoothstep(-67.0, -65.0, z))
		up = lerpf(up, SHELF - 1.5, smoothstep(124.0, 214.0, absf(x)))      # (it was never level to its ends: only where somebody has built)
	elif z > -46.0:
		up = lerpf(SHELF, -0.06, smoothstep(-46.0, -30.0, z))
	return Vector2(ins, up)


## where the house and its courts stand on the rock, it is cut down to them: nobody sees this, but it must not come up through a floor
static func cut(x: float, z: float) -> float:
	var a := absf(x)
	if z < -34.0 or z > 193.0:
		return 999.0
	if z < 14.0:      # (the cliff behind the stair is `front`'s own; the two yards for goods are cut into its foot, and what stands in them has the rock at its back)
		if a < 62.0:
			return -0.1
		if a < 87.0:
			return -0.1 if z < 9.3 else (12.5 if z < 12.0 else 999.0)
		return 999.0
	if z < 45.0:
		return 30.4 if a < 95.0 else 999.0
	return BACK if a < (96.0 if x < 0.0 or z < 84.0 or z > 100.0 else 106.0) else 999.0


## the road from the river comes up to the bridge on a bank of earth
static func bank(x: float, z: float) -> float:
	if z > -247.0 or z < -350.0 or absf(x) > 40.0:
		return -999.0
	var top := lerpf(-7.62, -13.2, clampf((-250.0 - z) / 78.0, 0.0, 1.0))
	return top - maxf(0.0, absf(x) - 5.2) * 0.62


static func ground(x: float, z: float) -> float:
	if maxf(absf(x), absf(z)) > 790.0:
		return valley(x, z)
	# (what is laid new is not smoother than what was there, nor rougher: the same low swells go over both, and run out before the edge)
	var y := plain(x, z) + 0.8 * noise("sward", 71, 150.0, 2).get_noise_2d(x, z) * smoothstep(780.0, 460.0, Vector2(x, z).length())
	y = maxf(y, bank(x, z))
	# the mere takes its bed out of the meadow
	var m := mere(x, z)
	if m.y > 0.0 and z < 40.0:
		var a := absf(m.x)
		if a < m.y:
			y = minf(y, MERE - 0.2 - 4.4 * (1.0 - pow(a / m.y, 2.0)) * smoothstep(0.0, 16.0, m.y))
		else:
			y = minf(y, MERE - 0.2 + (a - m.y) * lerpf(0.22, 0.55, smoothstep(2.0, 12.0, a - m.y)))
	# the shelf inside its bend
	var h := shelf(x, z)
	if h.x > -7.0:
		y = maxf(y, lerpf(minf(y, h.y), h.y, smoothstep(-7.0, 0.0, h.x)))
	y = maxf(y, rock(x, z, minf(y, SHELF)))
	return minf(y, cut(x, z))


# ------------------------------------------------------------------ to walk on
const LAID := [[-40.0, -176.0, 40.0, -30.0], [-14.0, -200.0, 14.0, -176.0], [-84.0, -30.0, 84.0, -14.0], [-92.0, -62.0, -44.0, -30.0], [-62.0, -14.0, 62.0, 14.0], [62.0, -14.0, 84.0, 11.6], [-84.0, -14.0, -62.0, 11.6]]      # what `front` lays itself
const FIELD := [-240, -284, 240, 72]      # what is ground under one's feet: x0, z0, x1, z1
const EACH := 2
const HOUSE := [-97.0, 9.0, 97.0, 90.0]      # (the rock it stands on goes through its rooms: nobody sees that, and nobody may run into it)


## the open ground as a body. Where the front has floors of its own, and under the house, it falls away
static func solid() -> StaticBody3D:
	load_data()
	var nx := (int(FIELD[2]) - int(FIELD[0])) / EACH + 1
	var nz := (int(FIELD[3]) - int(FIELD[1])) / EACH + 1
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		for i in nx:
			var x := float(int(FIELD[0]) + EACH * i)
			var z := float(int(FIELD[1]) + EACH * j)
			var laid := false
			for q: Array in LAID + [HOUSE]:
				laid = laid or (x > float(q[0]) and x < float(q[2]) and z > float(q[1]) and z < float(q[3]))
			h[j * nx + i] = (-90.0 if laid else ground(x, z)) / EACH      # (a shape takes one scale for all three ways)
	var s := HeightMapShape3D.new()
	s.map_width = nx
	s.map_depth = nz
	s.map_data = h
	var c := CollisionShape3D.new()
	c.shape = s
	c.scale = Vector3.ONE * EACH
	var b := StaticBody3D.new()
	b.name = "OpenGround"
	b.position = Vector3((int(FIELD[0]) + int(FIELD[2])) * 0.5, 0.0, (int(FIELD[1]) + int(FIELD[3])) * 0.5)
	b.add_child(c)
	return b


# ------------------------------------------------------------------ the valley's own scene
## its near and middle heights, with this ground in them (before the valley draws them): how many cells were moved
static func into_valley(near: PackedFloat32Array, mid: PackedFloat32Array) -> Array:
	var moved := 0
	for j in 401:
		for i in 401:
			var x := -800.0 + 4.0 * i
			var z := -800.0 + 4.0 * j
			var q := (j + 400) * 1201 + i + 400
			var y := ground(x, z) + SEA
			if absf(near[q] - y) > 0.01:
				near[q] = y
				moved += 1
	for j in 51:
		for i in 51:
			var x := -800.0 + 32.0 * i
			var z := -800.0 + 32.0 * j
			var q := (j + 275) * 601 + i + 275
			var y := ground(x, z) + SEA
			if absf(mid[q] - y) > 0.01:
				mid[q] = y
				moved += 1
	return [near, mid, moved]
