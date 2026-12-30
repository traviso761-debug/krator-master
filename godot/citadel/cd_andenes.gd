extends RefCounted
## THE ANDENES (2026-12-28; the critic: "flowers are flat blots with hard edges … houses end in a level shelf while the slope falls away below … this is the first view anyone has of
## the town"). The hill between the lake and the walls is not a slope with houses on it: it is held. Under every lane stands a stack of dry walls, seven of them one over the
## other, each as high as a man can reach with a basket on his head, each with a yard of red earth behind it that was carried up *(p)*; where the hill is gentler the walls stand
## four metres apart and one can turn a plough there. They follow the town's own levels (godot/data/erehwon-city/town-ground.bin), they bend out where the great stair and the
## stair lanes come down through them, and they stop at the rock wherever it was harder than the people. A flight of steps to every wall is the way up, to and fro, with a landing at
## each turn, and for it the walls step out as far as it needs (the owner, 2026-12-28, of the loose stones that stuck out of the walls before: "this does not look like a useable staircase").
##   On the west side, beside the Seven Waters, the city's share of the river goes down in the open (cd_water.gd, outfall to city); on the east side one climbs.
## Only the standalone scene draws them (cd_z_land.gd): in the open world the town's own ground is there. World axes. Walls are numbered from the top down.
const Cd := preload("res://citadel/cd_kit.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Place := preload("res://citadel/cd_place.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const SHADER := preload("res://citadel/shaders/cd_anden.gdshader")
const LOTS := "res://data/erehwon-city/town-laid.json"

const WEST := -232.0
const EAST := 224.0
const BATTER := 0.24            # how far a wall's foot stands out before its head
const UPPER := 6                # so many banks above the shelf with the baths and the temple; the others below it
## [z and height of the lane or bench above, z and height of what is below, how many walls, where it begins off the axis]
const BANKS := [
	[-16.9, -18.1, -20.8, -22.25, 2, 36.6],
	[-27.4, -22.35, -32.6, -29.35, 3, 34.4],
	[-41.2, -29.5, -48.2, -49.3, 7, 16.9],
	[-56.0, -49.55, -64.2, -56.65, 3, 13.3],
	[-70.6, -56.9, -77.2, -76.45, 7, 13.3],
	[-84.0, -77.0, -92.2, -84.2, 3, 13.3],
	[-176.4, -87.8, -182.7, -103.0, 5, 5.4],
	[-191.4, -103.7, -196.4, -110.2, 3, 5.4],
	[-203.9, -110.4, -208.7, -125.0, 5, 5.4],
	[-215.6, -125.5, -220.6, -132.1, 3, 5.4],
	[-229.9, -132.6, -234.3, -147.5, 5, 5.4],
]
const KERB := [2, 4, 6, 8, 10]      # over these runs a lane: a parapet on the topmost wall
const PATH_Y := -57.11          # the path from the gap half way up the stair (cd_steps.gd _path)
const FALL_X := -23.6               # the city's share
# the gardeners' stairs
const CLIMB_X := 25.4               # the one beside the great stair: twenty flights, from the lowest lane to the head of the hill
const RISER := 0.176                # a step's height and its depth, as a foot wants them that belongs to somebody with a basket on the head
const GOING := 0.290
const LAND := 1.20                  # a landing's length
const CLEAR := 1.26                 # from a flight's outer face to the foot of the wall it goes up beside
const LANE := CLEAR + BATTER        # from flight to flight, where the walls are steep: there they step out by what is wanting
const FLAT := 3.9                   # so far to either side of it the walls run straight; and so far again until they are back where the hill has them
const EASE := 3.6
const RAIL := 0.92


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the walls as data
static var N := 0
static var bank := PackedInt32Array()
static var nr := PackedInt32Array()          # which of its bank's, 0 the topmost
static var y1 := PackedFloat32Array()        # its head, its foot
static var y0 := PackedFloat32Array()
static var _reg := PackedFloat32Array()      # where its head runs, away from every stair
static var _av := PackedFloat32Array()       # and where beside the great stair (the road, in the lower half)
static var _ln := PackedFloat32Array()       # and beside a stair lane
static var _wob := PackedFloat32Array()
static var crags: Array = []                 # [bank, x, half its width, its topmost wall, its lowest]: where the rock has stayed
static var _nz: FastNoiseLite = null


static func lay() -> void:
	if N > 0:
		return
	_nz = FastNoiseLite.new()
	_nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_nz.frequency = 1.0
	_nz.seed = 404
	for b in BANKS.size():
		var q: Array = BANKS[b]
		var n: int = q[4]
		var up := b < UPPER
		for j in n:
			bank.append(b)
			nr.append(j)
			y1.append(lerpf(q[1], q[3], float(j) / n))
			y0.append(lerpf(q[1], q[3], float(j + 1) / n))
			var a: float = q[0]
			var c: float = float(q[2]) + BATTER
			_reg.append(lerpf(a, c, float(j) / (n - 1)))
			var gap := absf(a - c) / (n - 1)
			_wob.append((0.0 if j == 0 else 1.0) * minf(0.16 * gap, 0.42))
			var mid := (y1[-1] + y0[-1]) * 0.5
			_av.append(_where(13.4 if up else 5.4, mid, up))
			_ln.append((_where(103.4 if up else 153.4, mid, up) + _where(-103.4 if up else -153.4, mid, up)) * 0.5)
	N = bank.size()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2828
	for b in [2, 4, 6, 8, 10]:
		var up: bool = b < UPPER
		var first := bank.find(b)
		var n: int = BANKS[b][4]
		var x := WEST + rng.randf_range(6.0, 20.0)
		while x < EAST - 5.0:
			var hw := rng.randf_range(1.6, 3.9)
			var a := absf(x)
			if a > (33.0 if up else 21.0) and absf(a - (100.0 if up else 150.0)) > 13.5:
				var many := rng.randi_range(2, mini(4, n - 1))
				var j := rng.randi_range(0, n - many)
				crags.append([b, x, hw, first + j, first + j + many - 1])
			x += rng.randf_range(17.0, 43.0)
	in_house(0.0, 0.0)      # (reads where the houses are)
	crags = crags.filter(func(q: Array) -> bool: return not _built(q))      # (where a house stands there is no rock, and the walls go on under it)
	_rows.clear()
	# the ways up: one close to the great stair through all four banks, and in every bank as many more as there is room for, sixty paces and more from one to the next
	var got := {}
	for b in BANKS.size():
		var up := b < UPPER
		var first := bank.find(b)
		var gap := _reg[first] - _reg[first + 1]
		got[b] = []
		if b in [2, 3, 4, 5]:      # (each begins where the one below it has ended; and all the lanes begin where one of them does)
			(got[b] as Array).append([CLIMB_X, -72.0 if b == 4 else _reg[first], maxf(gap, LANE), 1.0 if b % 2 == 0 else -1.0])
		var open: Array = []
		for i in N:
			if bank[i] == b:
				open.append(runs(i))
		var c := WEST + 9.0 + 26.0 * h1(b * 9.0)
		while c < EAST - 9.0:
			var q := [c, _reg[first], maxf(gap, LANE), 1.0 if h1(b * 5.0 + floorf(c) * 3.0) > 0.5 else -1.0]
			var foot := bank.rfind(b)
			var level: bool = b != UPPER - 1 and b != BANKS.size() - 1 or absf(Ground.town(c, float(q[1]) - float(q[2]) * nr[foot] - LANE) - y0[foot]) < 0.12      # (the lowest ones begin on the town's own ground)
			if b == UPPER:      # (and these end on it)
				level = absf(Ground.town(c, float(q[1]) + 1.2) - y1[first]) < 0.12
			var clear: bool = level and absf(c) > (46.0 if up else 27.0) and absf(absf(c) - (100.0 if up else 150.0)) > 9.7 + FLAT and not (got[b] as Array).any(func(e: Array) -> bool: return absf(float(e[0]) - c) < 46.0)
			if clear and _fits(q, open):
				(got[b] as Array).append(q)
				c += 46.0 + 30.0 * h1(b * 7.0 + c)
			else:
				c += 1.5
	stairs = got
	_rows.clear()


## bank -> [[x of its middle, z of its topmost wall's head, how far from one wall to the next, which way its lowest flight goes (1 east)], …]
static var stairs := {}


## is there room for a stair: no rock, no lane (open: the stretches of its bank's walls), and no house
static func _fits(q: Array, open: Array) -> bool:
	var c: float = q[0]
	for l: Array in open:
		if not l.any(func(r: Array) -> bool: return c - FLAT - EASE > float(r[0]) and c + FLAT + EASE < float(r[1])):
			return false
	var low := float(q[1]) - float(q[2]) * (open.size() - 1) - LANE - 0.9
	var room := Rect2(c - FLAT - 0.5, low, (FLAT + 0.5) * 2.0, float(q[1]) + 1.6 - low)
	for l: Rect2 in _lots:
		if l.intersects(room):
			return false
	return true


static func rise(i: int) -> int:      # how many steps go up beside wall i
	return maxi(8, roundi((y1[i] - y0[i]) / RISER))


static func _way(i: int, q: Array) -> float:      # and which way: 1 to the east
	var j := int(BANKS[bank[i]][4]) - 1 - nr[i]
	return float(q[3]) * (1.0 if j % 2 == 0 else -1.0)


## how far down the hill, on the line at x, the ground has come to y
static func _where(x: float, y: float, up: bool) -> float:
	var z := -13.0 if up else -174.0
	var end := -104.0 if up else -262.0
	while z > end:
		if Ground.town(x, z) <= y:
			return z
		z -= 0.2
	return end


## wall i's head line at x
static func head(i: int, x: float) -> float:
	var up := bank[i] < UPPER
	var a := absf(x)
	var z := _reg[i] + _nz.get_noise_2d(x * 0.033, i * 9.7) * _wob[i] * 2.0
	if bank[i] > 1:
		var e := 13.3 if up else 5.4
		z = lerpf(z, _av[i], 1.0 - smoothstep(e, e + (8.4 if up else 13.5), a))
		if bank[i] == 4 and nr[i] < 2 and a < 23.5:      # (half way up a path comes out of the stair onto the town's own lane: the wall under the lane keeps to the far side of it)
			z = minf(z, lerpf(-72.55 - 0.62 * nr[i], z, smoothstep(19.8, 23.5, a)))
	for q: Array in stairs.get(bank[i], []):
		var d := absf(x - float(q[0]))
		if d < FLAT + EASE:
			z = lerpf(float(q[1]) - float(q[2]) * nr[i], z, smoothstep(FLAT, FLAT + EASE, d))
	return lerpf(z, _ln[i], 1.0 - smoothstep(3.3, 9.5, absf(a - (100.0 if up else 150.0))))


static var _rows := {}
static func _row(x: float, up: bool) -> PackedFloat32Array:
	var c := Vector2i(roundi(x * 8.0), int(up))
	if _rows.has(c):
		return _rows[c]
	var r := PackedFloat32Array()
	for i in N:
		r.append(head(i, x) if (bank[i] < UPPER) == up else 0.0)
	_rows[c] = r
	return r


## what the ground's mesh does at a point: INF, where nothing is walled; else the height of the bench there, or, under the terraces, that of the bench below them
static func under(x: float, z: float) -> float:
	var g := _under(x, z)
	if g != INF and absf(x - FALL_X) < 0.95 and z < -47.6 and z > -91.6:      # (the bed of the city's water across the benches)
		g -= 0.62
	return g


static func _under(x: float, z: float) -> float:
	lay()
	if x < WEST or x > EAST or z > -16.0 or z < -234.6 or z < -92.0 and z > -176.0:
		return INF
	var up := z > -140.0
	var a := absf(x)
	if absf(a - (100.0 if up else 150.0)) < 3.3 or a < (13.3 if up else 5.4):
		return INF
	var r := _row(x, up)
	var over := -1      # the next wall up the hill
	for i in N:
		if (bank[i] < UPPER) != up or a < float(BANKS[bank[i]][5]):
			continue
		if z < r[i]:
			over = i
			continue
		if nr[i] == 0 and z >= r[i] + 0.35:      # a bench: from this wall's head back to the foot of the one above
			if over < 0:
				return INF if bank[i] == 0 or bank[i] == UPPER else y1[i]
			var h := lerpf(y1[i], y0[over], clampf((z - r[i]) / maxf(0.1, r[over] - BATTER - r[i]), 0.0, 1.0))
			return h if bank[i] != 4 or a > 23.5 else lerpf(minf(h, PATH_Y - 0.09), h, smoothstep(20.2, 23.5, a))
		var j := i
		while j + 1 < N and bank[j + 1] == bank[i]:
			j += 1
		return y0[j] - 0.04
	return INF


## the terraces' own height there (what a plant, a stone or a foot stands on)
static func top(x: float, z: float) -> float:
	var g := _under(x, z)
	if g == INF:
		return Ground.town(x, z)
	var up := z > -140.0
	var r := _row(x, up)
	for i in N:
		if (bank[i] < UPPER) == up and absf(x) >= float(BANKS[bank[i]][5]) and z >= r[i]:
			return maxf(g, y1[i]) if nr[i] > 0 else maxf(g, y1[i] - 0.3)
	return g


static func held(x: float, z: float) -> bool:
	return under(x, z) != INF


# ------------------------------------------------------------------ the houses' ground (no wall is drawn, and nothing planted, where a house stands on it)
static var _lots: Array = []
static func in_house(x: float, z: float, by := 0.0) -> bool:
	if _lots.is_empty():
		for l: Dictionary in Place.trim(JSON.parse_string(FileAccess.get_file_as_string(LOTS)))["lots"]:
			var c := v2(l["x"], float(l["z"]) - 404.0)
			if bool(l.get("garden", false)) or c.y > 0.0 or c.y < -262.0 or absf(c.x) > 252.0:
				continue
			var s := v2(l["w"], l["d"]) * 0.5
			var t: float = l["ry"]
			if absf(sin(t)) > 0.7:
				s = v2(s.y, s.x)
			_lots.append(Rect2(c - s, s * 2.0))
	for r: Rect2 in _lots:
		if x > r.position.x - by and x < r.end.x + by and z > r.position.y - by and z < r.end.y + by:
			return true
	return false


## the stretches of a wall between what interrupts it: the stairs, the stair lanes, the rock, the water
static func runs(i: int) -> Array:
	lay()
	var b := bank[i]
	var up := b < UPPER
	var from: float = BANKS[b][5]
	var lane := 100.0 if up else 150.0
	var out: Array = [[WEST, -lane - 3.3], [-lane + 3.3, -from], [from, lane - 3.3], [lane + 3.3, EAST]]
	var cuts: Array = []
	for q: Array in crags:
		if i >= int(q[3]) and i <= int(q[4]):
			var hw := _girth(q, (i - int(q[3]) + 0.5) / (int(q[4]) - int(q[3]) + 1.0)) * 0.74
			cuts.append([float(q[1]) - hw, float(q[1]) + hw])
	if b in [2, 3, 4, 5]:
		cuts.append([FALL_X - 1.0, FALL_X + 1.0])
	for c: Array in cuts:
		var next: Array = []
		for r: Array in out:
			if float(c[1]) <= float(r[0]) or float(c[0]) >= float(r[1]):
				next.append(r)
				continue
			if float(c[0]) - float(r[0]) > 0.8:
				next.append([r[0], c[0]])
			if float(r[1]) - float(c[1]) > 0.8:
				next.append([c[1], r[1]])
		out = next
	return out


## where a parapet is open, because a flight comes up there: the middles of the landings
static func gaps(i: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if nr[i] == 0 and bank[i] in KERB:
		for q: Array in stairs.get(bank[i], []):
			out.append(float(q[0]) + _way(i, q) * ((rise(i) - 1) * GOING + LAND) * 0.5)
	return out


## how far a point on wall i's line is from a stair: 0 between its two ends and a pace beyond
static func _off(i: int, x: float) -> float:
	var out := 99.0
	for q: Array in stairs.get(bank[i], []):
		out = minf(out, maxf(0.0, absf(x - float(q[0])) - (rise(i) - 1) * GOING * 0.5 - LAND - 0.12))
	return out


static func _columns(i: int, x0: float, x1: float) -> PackedFloat32Array:
	var b := bank[i]
	var up := b < UPPER
	var open := gaps(i)
	var out := PackedFloat32Array([x0])
	var x := x0
	while true:
		var a := absf(x)
		var step := 2.4
		if a < 70.0:
			step = 1.1
		if b > 1 and a < (23.0 if up else 20.0) or absf(a - (100.0 if up else 150.0)) < 10.5:
			step = 0.55
		if stairs.get(b, []).any(func(q: Array) -> bool: return absf(x + 1.0 - float(q[0])) < FLAT + EASE + 1.0):
			step = 0.55
		x += step
		if x > x1 - step * 0.5:
			break
		out.append(x)
	out.append(x1)
	for g in open:
		if g > x0 + 1.0 and g < x1 - 1.0:
			var keep := PackedFloat32Array()
			for c in out:
				if absf(c - g) > LAND * 0.5 + 0.16:
					keep.append(c)
			keep.append_array(PackedFloat32Array([g - LAND * 0.5 - 0.07, g - LAND * 0.5, g + LAND * 0.5, g + LAND * 0.5 + 0.07]))
			keep.sort()
			out = keep
	return out


# ------------------------------------------------------------------ what is drawn
## one lump of mesh for a stretch of the hill
class Lump:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var u := PackedVector2Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()

	func add(p: Vector3, nn: Vector3, uv: Vector2, col: Color) -> int:
		v.append(p)
		n.append(nn)
		u.append(uv)
		c.append(col)
		return v.size() - 1

	## four corners as one sees them: lower left, lower right, upper right, upper left
	func quad(a: int, b: int, d: int, e: int) -> void:
		i.append_array(PackedInt32Array([a, e, b, b, e, d]))

	## (four corners the other way about: lower right, lower left, upper left, upper right)
	func face(a: Vector3, b: Vector3, d: Vector3, e: Vector3, uv: Vector2, col: Color) -> void:
		var nn := (e - a).cross(b - a).normalized()
		var w := a.distance_to(b)
		var h := a.distance_to(e)
		quad(add(b, nn, uv + Vector2(w, 0), col), add(a, nn, uv, col), add(e, nn, uv + Vector2(0, -h), col), add(d, nn, uv + Vector2(w, -h), col))

	## four corners one after the other round the face, whichever way, to be seen from where `to` points
	func ring(p: Array, to: Vector3, uv: Array, col: Array) -> void:
		var g := ((p[1] as Vector3) - (p[0] as Vector3)).cross((p[2] as Vector3) - (p[0] as Vector3))
		var turned := g.dot(to) > 0.0
		var nn := g.normalized() * (1.0 if turned else -1.0)
		var b := v.size()
		for j in 4:
			add(p[j], nn, uv[j], col[j])
		i.append_array(PackedInt32Array([b, b + 2, b + 1, b, b + 3, b + 2] if turned else [b, b + 1, b + 2, b, b + 2, b + 3]))

	func mesh() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = u
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_INDEX] = i
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m


static var _lumps := {}
static var flights := 0      # (counted: the note says twenty)
static func _lump(x: float, z: float) -> Lump:
	var c := Vector2i(floori(x / 76.0), 0 if z > -140.0 else 1)
	if not _lumps.has(c):
		_lumps[c] = Lump.new()
	return _lumps[c]


static func h1(n: float) -> float:
	return fposmod(sin(fposmod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453, 1.0)


## one stretch of one wall with the earth behind it. Gives its line back: [[x, z, the way out of the wall], …], for what is planted along it
static func _wall(i: int, x0: float, x1: float) -> Array:
	var b := bank[i]
	var xs := _columns(i, x0, x1)
	var open := gaps(i)
	var m := xs.size()
	var up := b < UPPER
	var line := PackedVector2Array()
	for x in xs:
		line.append(v2(x, _row(x, up)[i] if absf(x * 8.0 - roundf(x * 8.0)) < 0.001 else head(i, x)))
	var back := PackedFloat32Array()      # how deep the earth is, straight back to the wall above
	var bench := nr[i] == 0
	for j in m:
		back.append((1.9 if b != 4 else lerpf(0.42, 1.9, smoothstep(19.8, 23.5, absf(xs[j])))) if bench else head(i - 1, xs[j]) - line[j].y)
	var kerb := bench and b in KERB and not (b == 2 and x0 > FALL_X and x1 < 0.0)      # (there the channel is the parapet)
	var H := y1[i] - y0[i]
	var out: Array = []
	var L := 0.0
	var lot := h1(i * 7.0 + floorf(x0 * 0.1))
	var prev: Array = []
	var lump := _lump((x0 + x1) * 0.5, line[0].y)
	for j in m:
		var t := (line[mini(j + 1, m - 1)] - line[maxi(j - 1, 0)]).normalized()
		var o := v2(t.y, -t.x)      # out of the wall, down the hill
		if j > 0:
			L += line[j].distance_to(line[j - 1])
		var p := line[j]
		var js := _nz.get_noise_2d(L * 1.7 + i * 31.0, 5.0)
		var off := _off(i, p.x)
		var lift := lerpf(-0.035, js * 0.075 + _nz.get_noise_2d(L * 0.21, i * 3.0) * 0.10, smoothstep(0.0, 1.2, off))
		var hy := y1[i] + lift + (0.58 if kerb and not Array(open).any(func(g: float) -> bool: return absf(g - p.x) < LAND * 0.5 + 0.02) else 0.0)
		var nn := Vector3(o.x, BATTER / H, o.y).normalized()
		var hidden := in_house(p.x, p.y, -0.7) and in_house(p.x, p.y + 1.2, -0.7)
		var tone := h1(floorf(L / 9.0 + i * 5.0) + i)
		var now: Array = [hidden]
		# the wall: from half a metre in the ground up to its head, leaning back, and never quite plain
		for q: Array in [[-0.5, 1.12], [0.12, 0.90], [0.45, 0.55], [0.78, 0.22], [1.0, 0.0]]:
			var f: float = q[0]
			var y := y0[i] + H * f if f < 0.99 else hy
			var bulge := _nz.get_noise_3d(p.x * 0.9, y * 0.9, p.y * 0.9) * 0.075 * (1.0 if f < 0.99 else 0.5)
			var c := p + o * (BATTER * float(q[1]) + bulge)
			now.append(lump.add(Vector3(c.x, y, c.y), nn, v2(L + i * 3.7, -y), Color(0.0, tone, 0.0, clampf(f, 0.0, 1.0))))
		# the stones on top of it
		var c0 := p + o * (_nz.get_noise_3d(p.x * 0.9, hy * 0.9, p.y * 0.9) * 0.0375)
		var c1 := p - o * (0.40 + js * 0.05)
		now.append(lump.add(Vector3(c0.x, hy, c0.y), Vector3.UP, v2(L + i * 3.7, 0.0), Color(0.0, tone, 0.0, 0.9)))
		now.append(lump.add(Vector3(c1.x, hy - 0.02, c1.y), Vector3.UP, v2(L + i * 3.7, 0.4), Color(0.0, tone, 0.0, 0.9)))
		# the earth behind them. Straight back it goes to the next wall's foot
		var deep := back[j]
		var ey := y1[i] - 0.07
		if bench:
			ey = maxf(ey, under(p.x, p.y + 1.2) + 0.03 if under(p.x, p.y + 1.2) != INF else ey)
		if off < 0.05:      # (under the paving)
			ey -= 0.13
		if kerb:      # (its inner side, toward the lane)
			now.append(lump.add(Vector3(c1.x, hy - 0.02, c1.y), Vector3(-o.x, 0, -o.y), v2(L, -0.6), Color(0.0, tone, 0.0, 0.9)))
			now.append(lump.add(Vector3(c1.x, ey - 0.1, c1.y), Vector3(-o.x, 0, -o.y), v2(L, 0.0), Color(0.0, tone, 0.0, 0.3)))
		var es: Array = []
		for q: Array in ([[0.18, -0.02], [0.40, 0.035], [0.75, 0.02], [1.0, -0.12]] if bench else [[0.24 / maxf(deep, 0.5), 0.0], [0.42, 0.045], [0.75, 0.03], [1.0, 0.05]]):
			var d := deep * float(q[0])
			# (behind a wall that bends round, straight back is the hill's way and not the wall's)
			var e := v2(p.x, p.y + d) if not bench else p - o * d
			var y := ey + float(q[1]) + _nz.get_noise_2d(e.x * 0.8, e.y * 0.8) * 0.05
			es.append(lump.add(Vector3(e.x, y, e.y), Vector3(0, 1, -0.08).normalized(), v2(L + i * 3.7, d), Color(1.0, tone, 0.0, float(q[0]))))
		now.append(es)
		if not prev.is_empty() and not (hidden and bool(prev[0])):
			for s in 4:      # (seen from down the hill, the east is on the left)
				lump.quad(now[1 + s], prev[1 + s], prev[2 + s], now[2 + s])
			lump.quad(now[6], prev[6], prev[7], now[7])
			if kerb:
				lump.quad(prev[9], now[9], now[8], prev[8])
			var pe: Array = prev[-1]
			for s in 3:
				lump.quad(es[s], pe[s], pe[s + 1], es[s + 1])
		prev = now
		out.append([p.x, p.y, o, deep, L, hidden])
	return out


## A FLIGHT OF STEPS up beside wall i. It is built up solid, of the walls' own stone, on the terrace below; the steps on it are sawn, each in one piece from its outer end into the
## wall, hollowed where people tread, and their edges are limed. At its head a landing goes over the wall's head, and from there the next flight goes back the other way.
## near: how a step has been worn is drawn, and not only that it is there
static func _flight(i: int, q: Array, near: bool) -> void:
	var c: float = q[0]
	var w := _way(i, q)
	var n := rise(i)
	var run := (n - 1) * GOING
	var a := c - w * run * 0.5
	var H := y1[i] - y0[i]
	var r := H / n
	var zo := float(q[1]) - float(q[2]) * nr[i] - LANE
	var yb := y0[i] - 0.45
	var lump := _lump(c, zo)
	var tone := h1(i * 3.3 + floorf(c))
	const NOSE := 0.03
	const THICK := 0.065
	const OVER := 0.05
	var P := func(s: float, y: float, d: float) -> Vector3: return Vector3(a + w * s, y, zo + d)
	var back := Vector3(-w, 0, 0)      # (toward whoever comes up)
	var south := Vector3(0, 0, -1)     # (toward whoever looks up from below: the hill's face looks to the lake)
	for j in n:
		var y := y0[i] + r * (j + 1)
		var f := float(j + 1) / n
		var s0 := j * GOING - NOSE
		var s1 := (j + 1) * GOING + (0.012 if j < n - 1 else 0.05)
		var deep := CLEAR + BATTER * f + 0.14      # (into the wall, that leans away from it)
		var lot := h1(j * 7.7 + i * 3.1 + floorf(c))
		var D := PackedFloat32Array([-OVER, 0.17, 0.34, 0.48, 0.60, 0.72, 0.84, 0.98, 1.14, deep] if near else [-OVER, deep])
		var hollow := (0.010 + 0.010 * lot) if near else 0.0
		for m in D.size() - 1:
			var d0 := D[m]
			var d1 := D[m + 1]
			var w0 := hollow * exp(-pow((d0 - 0.70) / 0.27, 2.0))
			var w1 := hollow * exp(-pow((d1 - 0.70) / 0.27, 2.0))
			var c0 := Color(0.5, lot, clampf(d0 * 0.5, 0.0, 1.0), 0.0)
			var c1 := Color(0.5, lot, clampf(d1 * 0.5, 0.0, 1.0), 0.0)
			var e0 := Color(0.5, lot, c0.b, (s1 - s0) / 1.6)
			var e1 := Color(0.5, lot, c1.b, (s1 - s0) / 1.6)
			var o := lot * 5.0
			lump.ring([P.call(s0, y - w0, d0), P.call(s0, y - w1, d1), P.call(s1, y - w1 * 0.3, d1), P.call(s1, y - w0 * 0.3, d0)], Vector3.UP,
				[v2(d0 + o, 0), v2(d1 + o, 0), v2(d1 + o, s1 - s0), v2(d0 + o, s1 - s0)], [c0, c1, e1, e0])
			lump.ring([P.call(s0, y - THICK, d0), P.call(s0, y - THICK, d1), P.call(s0, y - w1, d1), P.call(s0, y - w0, d0)], back,
				[v2(d0 + o, THICK), v2(d1 + o, THICK), v2(d1 + o, 0), v2(d0 + o, 0)], [c0, c1, c1, c0])
			var g0 := Color(0.5, lot, c0.b, 1.0)
			var g1 := Color(0.5, lot, c1.b, 1.0)
			lump.ring([P.call(j * GOING, y - r - 0.03, d0), P.call(j * GOING, y - r - 0.03, d1), P.call(j * GOING, y - THICK + 0.004, d1), P.call(j * GOING, y - THICK + 0.004, d0)], back,
				[v2(d0 + o, 0.3 + r), v2(d1 + o, 0.3 + r), v2(d1 + o, 0.3), v2(d0 + o, 0.3)], [g0, g1, g1, g0])
		# its outer end, that stands a thumb's length over the masonry, and what one sees of it from below
		var e := Color(0.5, lot, 0.0, 0.0)
		var k := Color(0.5, lot, 0.0, 1.0)
		var s2 := s1 if j < n - 1 else run + LAND + NOSE
		lump.ring([P.call(s0, y - THICK, -OVER), P.call(s2, y - THICK, -OVER), P.call(s2, y, -OVER), P.call(s0, y, -OVER)], south, [v2(s0, THICK), v2(s2, THICK), v2(s2, 0), v2(s0, 0)], [e, e, e, e])
		lump.ring([P.call(s0, y - THICK, -OVER), P.call(s2, y - THICK, -OVER), P.call(s2, y - THICK, 0.02), P.call(s0, y - THICK, 0.02)], Vector3.DOWN, [v2(s0, 0), v2(s2, 0), v2(s2, OVER), v2(s0, OVER)], [k, k, k, k])
		# the masonry under it
		var from := j * GOING
		var to := (j + 1) * GOING if j < n - 1 else run + LAND
		var x0 := a + w * from
		var x1 := a + w * to
		var hd := Color(0.0, tone, 0.0, clampf(0.25 + 0.5 * f, 0.0, 1.0))
		var ft := Color(0.0, tone, 0.0, 0.17)
		lump.ring([P.call(from, yb, 0.0), P.call(to, yb, 0.0), P.call(to, y - THICK + 0.004, 0.0), P.call(from, y - THICK + 0.004, 0.0)], south, [v2(x0, -yb), v2(x1, -yb), v2(x1, -y), v2(x0, -y)], [ft, ft, hd, hd])
	# the landing's far end, and the bed its slabs lie in
	var ye := y1[i] - THICK + 0.004
	var s3 := run + LAND
	var ft := Color(0.0, tone, 0.0, 0.17)
	var hd := Color(0.0, tone, 0.0, 0.75)
	var bed := Color(0.0, tone, 0.0, 0.0)
	lump.ring([P.call(run, y1[i] - 0.03, 0.0), P.call(s3, y1[i] - 0.03, 0.0), P.call(s3, y1[i] - 0.03, LANE + 0.2), P.call(run, y1[i] - 0.03, LANE + 0.2)], Vector3.UP, [v2(0, 0), v2(LAND, 0), v2(LAND, LANE), v2(0, LANE)], [bed, bed, bed, bed])
	lump.ring([P.call(s3, yb, 0.0), P.call(s3, yb, CLEAR + 0.12), P.call(s3, ye, CLEAR + BATTER + 0.12), P.call(s3, ye, 0.0)], Vector3(w, 0, 0), [v2(zo, -yb), v2(zo + CLEAR, -yb), v2(zo + CLEAR, -ye), v2(zo, -ye)], [ft, ft, hd, hd])
	var e2 := Color(0.5, tone, 0.0, 0.0)
	lump.ring([P.call(s3 + NOSE, y1[i] - THICK, -OVER), P.call(s3 + NOSE, y1[i] - THICK, CLEAR + BATTER), P.call(s3 + NOSE, y1[i], CLEAR + BATTER), P.call(s3 + NOSE, y1[i], -OVER)], Vector3(w, 0, 0),
		[v2(0, THICK), v2(1.5, THICK), v2(1.5, 0), v2(0, 0)], [e2, e2, e2, e2])


## Slabs laid close over whatever is asked for (rectangles of the plan, as many as one likes: where they overlap there is only one paving), in courses as deep as the quarry gave
## them, their joints never one behind the other. level(x, z): how high. mid(x, z): how far from the middle of the way that point is (it is worn there)
static func _pave(rects: Array, level: Callable, mid: Callable) -> void:
	var z0 := INF
	var z1 := -INF
	for r: Rect2 in rects:
		z0 = minf(z0, r.position.y)
		z1 = maxf(z1, r.end.y)
	var z := z0
	var row := 0
	while z < z1 - 0.02:
		var d := 0.44 + 0.22 * h1(floorf(z0 * 3.0) + row * 2.3)
		if z1 - z - d < 0.24:
			d = z1 - z
		var spans: Array = []
		for r: Rect2 in rects:
			if r.position.y < z + d * 0.5 and r.end.y > z + d * 0.5:
				spans.append([r.position.x, r.end.x])
		spans.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
		var runs_: Array = []
		for s: Array in spans:
			if not runs_.is_empty() and float(s[0]) <= float(runs_[-1][1]) + 0.05:
				runs_[-1][1] = maxf(runs_[-1][1], s[1])
			else:
				runs_.append([s[0], s[1]])
		for s: Array in runs_:
			var x: float = s[0]
			var j := 0
			while x < float(s[1]) - 0.02:
				var l := 0.42 + 0.52 * h1(row * 7.1 + j * 3.7 + floorf(z0))
				if float(s[1]) - x - l < 0.30:
					l = float(s[1]) - x
				var lot := h1(row * 3.3 + j * 11.9 + floorf(x))
				var tip := (lot - 0.5) * 0.008
				var lump := _lump(x, z)
				var p: Array = []
				var uv: Array = []
				var col: Array = []
				for q: Vector2 in [v2(x + 0.006, z + 0.006), v2(x + l - 0.006, z + 0.006), v2(x + l - 0.006, z + d - 0.006), v2(x + 0.006, z + d - 0.006)]:
					p.append(Vector3(q.x, float(level.call(q.x, q.y)) + tip, q.y))
					uv.append(q + v2(lot * 4.0, 0))
					col.append(Color(0.5, lot, clampf((0.70 + float(mid.call(q.x, q.y))) * 0.5, 0.0, 1.0), 0.75))
				lump.ring(p, Vector3.UP, uv, col)
				x += l
				j += 1
		z += d
		row += 1


## the bench between wall i, the topmost of its bank, and the one behind it: how high it lies at z
static func _bench(i: int, x: float, z: float) -> float:
	if i == 0 or bank[i] == UPPER:
		return Ground.town(x, z) + 0.05
	var za := head(i, x)
	var zb := head(i - 1, x) - BATTER
	return lerpf(y1[i], y0[i - 1], clampf((z - za) / maxf(0.1, zb - za), 0.0, 1.0)) + 0.02


## the paving over the bench behind bank b's topmost wall: from that stair's last landing to the first flight of the next bank's, or as far as there is anything to pave (over the
## highest wall of all there is one bed, and then the rock)
static func _crossing(b: int, q: Array) -> Rect2:
	var i := bank.find(b)
	if b == 0:
		return Rect2()
	var w := _way(i, q)
	var m := float(q[0]) + w * ((rise(i) - 1) * GOING + LAND) * 0.5
	var x0 := m - LAND * 0.5 - (0.0 if w > 0.0 else 0.03)
	var x1 := m + LAND * 0.5 + (0.03 if w > 0.0 else 0.0)
	var far := float(q[1]) + 2.1
	if q[0] == CLIMB_X and b > 2:
		var u: Array = (stairs[b - 1] as Array)[0]
		var w2 := _way(i - 1, u)
		var a := CLIMB_X - w2 * (rise(i - 1) - 1) * GOING * 0.5
		far = head(i - 1, CLIMB_X) - BATTER + 0.06
		x0 = minf(x0, minf(a, a - w2 * LAND))
		x1 = maxf(x1, maxf(a, a - w2 * LAND))
	elif q[0] == CLIMB_X:
		far = -38.5
		x1 = 30.0
	return Rect2(x0, float(q[1]) + 0.40, x1 - x0, far - float(q[1]) - 0.40)


## the ways from flight to flight: over each terrace, over the benches from one bank's to the next one's, and out to the lanes
static func _ways(b: int, q: Array) -> void:
	var c: float = q[0]
	var great := c == CLIMB_X
	var gap: float = q[2]
	var first := bank.find(b)
	var last := bank.rfind(b)
	for i in range(first, last + 1):
		var w := _way(i, q)
		var m := c + w * ((rise(i) - 1) * GOING + LAND) * 0.5
		var x0 := m - LAND * 0.5 - (0.0 if w > 0.0 else 0.03)
		var x1 := m + LAND * 0.5 + (0.03 if w > 0.0 else 0.0)
		var zh := float(q[1]) - gap * nr[i]
		var mid := func(x: float, _z: float) -> float: return x - m
		var level := func(_x: float, _z: float) -> float: return y1[i]
		var o0 := x0 + (0.345 if w > 0.0 else 0.0)      # (the topmost step's own stone is a foot deep, and goes as far as the wall)
		var o1 := x1 - (0.345 if w < 0.0 else 0.0)
		_pave([Rect2(o0, zh - LANE - 0.05, o1 - o0, LANE + 0.19)], level, mid)
		if i > first:      # (and on over the wall's head to where the next flight begins)
			_pave([Rect2(x0, zh + 0.14, x1 - x0, gap - BATTER - 0.06)], level, mid)
		else:
			_pave([Rect2(x0, zh + 0.14, x1 - x0, 0.26)], level, mid)
			var all: Array = [_crossing(b, q)] if b > 0 else []
			if great and b == 4:      # (half way up: a small square between the path out of the great stair, the lane that begins here, and the steps)
				all.append(Rect2(19.45, -71.45, 9.7, 5.93))
				_pave(all, func(x: float, z: float) -> float: return lerpf(PATH_Y + 0.004, maxf(_bench(i, x, z), PATH_Y + 0.004), smoothstep(19.5, 23.5, x)), func(x: float, z: float) -> float: return minf(absf(x - m), absf(z + 69.6)))
			else:
				_pave(all, func(x: float, z: float) -> float: return _bench(i, x, z), mid)
	# where the lowest begins
	if not great or b == 5:
		var w := _way(last, q)
		var a := c - w * (rise(last) - 1) * GOING * 0.5
		var zw := float(q[1]) - gap * nr[last] - BATTER
		var r := Rect2(minf(a, a - w * LAND) - 0.1, zw - CLEAR - 0.5, LAND + 0.2, CLEAR + 0.6)
		if great:
			r = Rect2(26.6, -95.75, 4.0, zw + 95.85)
		var floor_ := func(x: float, z: float) -> float:
			if last + 1 < N and bank[last] != UPPER - 1:
				return _bench(last + 1, x, z)
			return maxf(Ground.town(x, z), y0[last] - 0.05) + 0.045
		_pave([r], floor_, func(x: float, _z: float) -> float: return x - (a - w * LAND * 0.5))


## the rail along a flight's open side and round its landing: stone posts, a bar of timber at the height of a hand and one at the knee, painted with what was left of the great rails'
static func _rail(k: Cd, i: int, q: Array) -> void:
	const FAR := 150.0
	if not k.has_part("gs_post"):
		var p := k.piece("gs_post", FAR)
		p.loft("cu.#7d7567", [[Cd.rect2(-0.070, -0.070, 0.070, 0.070), -0.12], [Cd.rect2(-0.062, -0.062, 0.062, 0.062), RAIL - 0.02], [Cd.rect2(-0.062, -0.062, 0.062, 0.062), RAIL + 0.06], [Cd.rect2(-0.022, -0.022, 0.022, 0.022), RAIL + 0.115]], false)
		var b := k.piece("gs_bar", FAR)
		b.bx("wd.#4a2a26", -0.031, -0.5, -0.040, 0.031, 0.5, 0.040, 0.014)      # (upright: so the grain runs along it)
		var u := k.piece("gs_low", FAR)
		u.bx("wd.#4a2a26", -0.022, -0.5, -0.024, 0.022, 0.5, 0.024, 0.008)
	var c: float = q[0]
	var w := _way(i, q)
	var n := rise(i)
	var run := (n - 1) * GOING
	var a := c - w * run * 0.5
	var r := (y1[i] - y0[i]) / n
	var zo := float(q[1]) - float(q[2]) * nr[i] - LANE
	var pts := PackedVector3Array()
	var on := PackedInt32Array([0, roundi((n - 1) / 3.0), roundi((n - 1) * 2.0 / 3.0), n - 1])
	for j in on:
		pts.append(Vector3(a + w * (j * GOING + 0.13), y0[i] + r * (j + 1), zo + 0.075))
	pts.append(Vector3(a + w * (run + LAND - 0.06), y1[i], zo + 0.075))
	pts.append(Vector3(a + w * (run + LAND - 0.06), y1[i], zo + LANE + 0.10))
	for j in pts.size():
		k.put("gs_post", Transform3D(Basis.IDENTITY, pts[j]))
		if j == 0:
			continue
		var d := pts[j] - pts[j - 1]
		var l := d.length()
		var x := d / l
		var z := x.cross(Vector3.UP).normalized()
		var y := z.cross(x)
		var m := (pts[j] + pts[j - 1]) * 0.5
		k.put("gs_bar", Transform3D(Basis(y, x * l, -z), m + Vector3(0, RAIL, 0)))
		k.put("gs_low", Transform3D(Basis(y, x * l, -z), m + Vector3(0, RAIL * 0.52, 0)))
		var hull := PackedVector3Array()
		for e: Vector3 in [pts[j - 1], pts[j]]:
			for s: float in [-0.05, 0.05]:
				hull.append(e + z * s - Vector3(0, 0.3, 0))
				hull.append(e + z * s + Vector3(0, RAIL + 0.03, 0))
		k.sol_hull(hull)


## a lamp on a pole where a stair leaves a lane
static func _light(z: Node3D, k: Cd, p: Vector3, way: float) -> void:
	k.prism("cu.#7d7567", Cd.rect2(p.x - 0.13, p.z - 0.13, p.x + 0.13, p.z + 0.13), p.y - 0.4, p.y + 0.34)
	k.tube("wd.#3a2b22", PackedVector3Array([p + Vector3(0, 0.2, 0), p + Vector3(0.01, 1.6, 0.01), p + Vector3(0, 2.86, 0)]), [0.046, 0.040, 0.032], 8, true)
	k.tube("iron", PackedVector3Array([p + Vector3(0, 2.62, 0), p + Vector3(way * 0.24, 2.76, 0), p + Vector3(way * 0.44, 2.70, 0)]), 0.011, 5)
	k.put(Parts.horn_lamp(k, 1.35, 0.52, "horn.s"), Transform3D(Basis.IDENTITY, p + Vector3(way * 0.44, 2.70, 0)))
	z.omni(p + Vector3(way * 0.5, 1.9, 0), Color(1.0, 0.78, 0.50), 1.5, 9.0, {"role": "soon", "by": 0.0, "nogi": true})
	k.sol_cyl(p, 0.10, 2.4)


## along a stair lane, or the road in the lower half: a wall on either side that goes down with it, and holds what the terraces end against
static func _flank(x: float, s: float, za: float, zb: float) -> void:
	var n := ceili((za - zb) / 1.6)
	var prev: Array = []
	var L := 0.0
	for j in n + 1:
		var z := lerpf(za, zb, float(j) / n)
		var g := Ground.town(x + s * 3.0 if absf(x) > 50.0 else x + s * 5.0, z)
		var cx := x + s * (3.3 if absf(x) > 50.0 else 5.4)
		var y := g + 0.62 + _nz.get_noise_1d(z * 0.9) * 0.05
		var lump := _lump(x, za)
		L += 1.6
		var tone := h1(floorf(L / 7.0) + x)
		var now: Array = []
		for q: Array in [[0.10 * s, y - 4.6, s], [0.0, y, s]]:      # (outside)
			now.append(lump.add(Vector3(cx + float(q[0]), q[1], z), Vector3(s, 0.03, 0), v2(z, -float(q[1])), Color(0, tone, 0, 0.8)))
		now.append(lump.add(Vector3(cx, y, z), Vector3.UP, v2(z, 0), Color(0, tone, 0, 0.9)))
		now.append(lump.add(Vector3(cx - s * 0.42, y - 0.02, z), Vector3.UP, v2(z, 0.4), Color(0, tone, 0, 0.9)))
		for yy: float in [y - 0.02, g - 0.3]:      # (toward the lane)
			now.append(lump.add(Vector3(cx - s * 0.42, yy, z), Vector3(-s, 0, 0), v2(z, -yy), Color(0, tone, 0, 0.5)))
		if not prev.is_empty():
			if s > 0.0:      # (z falls as j grows: seen from the east the next one lies to the right)
				lump.quad(prev[0], now[0], now[1], prev[1])
				lump.quad(now[3], prev[3], prev[2], now[2])
				lump.quad(now[5], prev[5], prev[4], now[4])
			else:
				lump.quad(now[0], prev[0], prev[1], now[1])
				lump.quad(prev[3], now[3], now[2], prev[2])
				lump.quad(prev[5], now[5], now[4], prev[4])
		prev = now


## how wide a crag is on either side of its middle, t of the way down it
static func _girth(q: Array, t: float) -> float:
	return float(q[2]) * (0.62 + 0.38 * sin(PI * clampf(t * 0.86 + 0.14, 0.0, 1.0)))


## a house stands on it: then nothing is drawn of it
static func _built(q: Array) -> bool:
	return in_house(q[1], head(q[3], q[1]) + 1.0, 1.0) or in_house(q[1], head(q[4], q[1]) - 1.0, 1.0)


## where the rock has stayed: a crag as high as two, three, four of the walls, that they run up against from either side, split along its joints and stepped where a bed has come away
static func _rock(q: Array) -> ArrayMesh:
	var i0: int = q[3]
	var i1: int = q[4]
	var x: float = q[1]
	var a := Vector3(x, y1[i0] + 0.75, head(i0, x) + 0.55)
	var c := Vector3(x, y0[i1] - 0.75, head(i1, x) - BATTER - 0.35)
	var dir := (c - a)
	var out := Vector3(0, -dir.z, dir.y).normalized()
	if out.z > 0.0:
		out = -out
	const NX := 27
	var nt := ceili(dir.length() / 0.27)
	var P: Array = []
	for j in nt + 1:
		var t := float(j) / nt
		var row := PackedVector3Array()
		for i in NX:
			var s := i / (NX - 1.0) * 2.0 - 1.0
			var p := a + dir * t + Vector3(s * _girth(q, t) * (1.0 + 0.30 * _nz.get_noise_2d(p_(t), x + signf(s) * 9.0)), 0, 0)
			# joints: the rock stands in blocks, each set back or forward of its fellows as a whole, with a gap between them
			var u := p.x * 0.62 + 0.55 * _nz.get_noise_2d(p.y * 0.35, x)
			var w := p.y * 0.52 + 0.45 * _nz.get_noise_2d(p.x * 0.40, x + 50.0)
			var f := v2(fposmod(u, 1.0), fposmod(w, 1.0))
			var gap := minf(minf(f.x, 1.0 - f.x), minf(f.y, 1.0 - f.y))
			var block := h1(floorf(u) * 7.0 + floorf(w) * 31.0 + x) * 0.95
			var big := 0.35 + block * smoothstep(0.02, 0.16, gap) + 0.55 * absf(_nz.get_noise_3d(p.x * 0.30, p.y * 0.22, p.z * 0.30)) + 0.20 * _nz.get_noise_3d(p.x * 1.6, p.y * 1.1, p.z * 1.6)
			var rim := maxf(pow(absf(s), 4.0), pow(absf(t * 2.0 - 1.0), 9.0))
			row.append(p + out * (big * (1.0 - rim) - 1.05 * rim))
		P.append(row)
	var V := PackedVector3Array()
	var M := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	for j in nt + 1:
		for i in NX:
			V.append(P[j][i])
			var du: Vector3 = (P[j][mini(i + 1, NX - 1)] as Vector3) - (P[j][maxi(i - 1, 0)] as Vector3)
			var dv: Vector3 = (P[maxi(j - 1, 0)][i] as Vector3) - (P[mini(j + 1, nt)][i] as Vector3)
			var nn := du.cross(dv).normalized()
			M.append(nn if nn.dot(out) > 0.0 else -nn)
			C.append(Color(0, 0, 0, 1))
	for j in nt:
		for i in NX - 1:
			var f := j * NX + i
			I.append_array(PackedInt32Array([f, f + NX, f + 1, f + 1, f + NX, f + NX + 1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = M
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func p_(t: float) -> float:
	return t * 4.0


## what one can walk on and run into: every wall with its earth is a body, a flight is a slope with a level at its head, a crag is as hard as it looks, and the parapets hold
static func _bodies(k: Cd) -> void:
	for i in N:
		var b := bank[i]
		var lane := 100.0 if b < UPPER else 150.0
		for r: Array in runs(i):
			var x1: float = r[1]
			var at := PackedFloat32Array([r[0]])
			while at[-1] < x1 - 0.05:
				var here := at[-1]
				var a := absf(here + 0.4)
				var bent: bool = b > 1 and a < 24.0 or absf(a - lane) < 11.0 or stairs.get(b, []).any(func(q: Array) -> bool: return absf(absf(here + 0.35 - float(q[0])) - FLAT - EASE * 0.5) < EASE * 0.5 + 0.7)
				var next := here + (0.7 if bent else 2.2 if a < 70.0 else 4.4)
				at.append(x1 if x1 - next < 0.3 else next)
			for j in at.size() - 1:
				var a := at[j]
				var c := at[j + 1]
				var za := head(i, a)
				var zc := head(i, c)
				var ba := za + 1.7 if nr[i] == 0 else head(i - 1, a) + 0.4
				var bc := zc + 1.7 if nr[i] == 0 else head(i - 1, c) + 0.4
				var lid := y1[i] - 0.05 if b != 4 or nr[i] > 0 or minf(absf(a), absf(c)) > 23.5 else PATH_Y - 0.04
				if absf(za - zc) < 0.06:
					k.sol_box(a, y0[i] - 0.4, minf(za, zc), c, lid, maxf(ba, bc))
				else:      # (where the wall bends it runs slantwise)
					var h := PackedVector3Array()
					for p: Vector2 in [v2(a, za), v2(c, zc), v2(c, bc), v2(a, ba)]:
						h.append(Vector3(p.x, y0[i] - 0.4, p.y))
						h.append(Vector3(p.x, lid, p.y))
					k.sol_hull(h)
				if nr[i] == 0 and b in KERB:
					var parts: Array = [[a, c]]
					for g in gaps(i):
						if g > a - LAND * 0.5 and g < c + LAND * 0.5:
							parts = [[a, g - LAND * 0.5], [g + LAND * 0.5, c]]
					for e: Array in parts:
						if float(e[1]) - float(e[0]) > 0.05:
							k.sol_box(e[0], y1[i] - 0.1, maxf(za, zc) - 0.02, e[1], y1[i] + 0.60, maxf(za, zc) + 0.42)
	for q: Array in crags:
		var x: float = q[1]
		var a := Vector3(x, y1[int(q[3])] + 0.75, head(q[3], x) + 0.55)
		var dir := Vector3(x, y0[int(q[4])] - 0.75, head(q[4], x) - BATTER - 0.35) - a
		var out := Vector3(0, dir.z, -dir.y).normalized()
		out *= -signf(out.z)
		var h := PackedVector3Array()
		for t: float in [0.04, 0.30, 0.62, 0.95]:
			for s: float in [-0.92, -0.5, 0.5, 0.92]:
				var p := a + dir * t + Vector3(s * _girth(q, t), 0, 0)
				h.append(p + out * (0.5 if absf(s) < 0.6 else 0.0))
				h.append(p - out * 1.7)
		k.sol_hull(h)
	for b: int in stairs:
		for q: Array in stairs[b]:
			var c: float = q[0]
			for i in range(bank.find(b), bank.rfind(b) + 1):
				var w := _way(i, q)
				var run := (rise(i) - 1) * GOING
				var r := (y1[i] - y0[i]) / rise(i)
				var zh := float(q[1]) - float(q[2]) * nr[i]
				var zo := zh - LANE
				var a := c - w * run * 0.5
				var h := PackedVector3Array()
				for zz: float in [zo, zh + 0.25]:      # (the slope goes over the steps' edges: from half a tread before the first of them)
					h.append(Vector3(a - w * 0.30, y0[i] - 0.30, zz))
					h.append(Vector3(a - w * 0.30, y0[i] + 0.0, zz))
					h.append(Vector3(a + w * run, y1[i] + 0.012, zz))
					h.append(Vector3(a + w * run, y0[i] - 0.30, zz))
				k.sol_hull(h)
				var x0 := minf(a + w * run, a + w * (run + LAND))
				k.sol_box(x0, y0[i] - 0.4, zo, x0 + LAND, y1[i] + 0.012, zh + (float(q[2]) - BATTER + 0.1 if nr[i] > 0 else 0.5))
				if nr[i] == 0 and i > 0:      # (over the bench, that rises a little to the next wall's foot)
					var o := _crossing(b, q)
					var m := PackedVector3Array()
					for x: float in [o.position.x - 0.3, o.end.x + 0.3]:
						m.append(Vector3(x, y1[i] - 0.6, zh))
						m.append(Vector3(x, y1[i] + 0.012, zh))
						m.append(Vector3(x, _bench(i, c, o.end.y) - 0.6, o.end.y))
						m.append(Vector3(x, _bench(i, c, o.end.y), o.end.y))
					k.sol_hull(m)


## THE CITY'S SHARE. What the basin under the forebuilding does not give to the carriers goes west along the head of the highest wall, and down: over every wall in one leap, into
## a trough on the terrace below, over its lip and down the next, twenty times; across the lanes it goes in the floor, under slabs, and at the foot into a half-round pool, and from
## there under the streets. (Tipón has such stairs, and Pisac; 271 litres a second here.)
static func _share(z: Node3D, k: Cd) -> void:
	const HALF := 0.64
	const CHEEK := 1.06
	const POLE := "poly"
	const CAP := "cu.#8a8073"
	var X := FALL_X
	var first := bank.find(2)
	# the channel on the head of the wall, out of the basin's western side
	var line := PackedVector2Array()
	var x := -15.7
	while x > X:
		line.append(v2(x, head(first, x) + 0.34 if x < -17.0 else head(first, -17.0) + 0.34))
		x -= 0.9
	line.append(v2(X, head(first, X) + 0.34))
	var wet := PackedVector3Array()
	var wet2 := PackedVector3Array()
	var rows := {}
	for q: Array in [["out", -0.60, -31.0], ["o1", -0.60, -28.74], ["i1", -0.36, -28.74], ["b1", -0.36, -29.3], ["b2", 0.36, -29.3], ["i2", 0.36, -28.74], ["o2", 0.60, -28.74], ["in", 0.60, -30.2]]:
		var r := PackedVector3Array()
		for p in line:
			r.append(Vector3(p.x, q[2], p.y + float(q[1])))
		rows[q[0]] = r
	for p in line:
		wet.append(Vector3(p.x, -28.98 - 0.012 * (-15.7 - p.x), p.y - 0.36))
		wet2.append(Vector3(p.x, -28.98 - 0.012 * (-15.7 - p.x), p.y + 0.36))
	for q: Array in [["out", "o1", POLE, Vector3(0, 0, -1)], ["o1", "i1", CAP, Vector3.UP], ["i1", "b1", CAP, Vector3(0, 0, 1)], ["b2", "i2", CAP, Vector3(0, 0, -1)], ["i2", "o2", CAP, Vector3.UP], ["o2", "in", POLE, Vector3(0, 0, 1)]]:
		var A: PackedVector3Array = rows[q[0]]
		var B: PackedVector3Array = rows[q[1]]
		for j in A.size() - 1:
			k.quad(q[2], A[j], A[j + 1], B[j + 1], B[j], q[3])
	for j in wet.size() - 1:
		k.quad("wa.run", wet[j], wet[j + 1], wet2[j + 1], wet2[j], Vector3.UP)
	# the trough it turns in, over the first wall
	var zt := head(first, X)
	k.bx(POLE, X - CHEEK, -31.0, zt + 0.10, X + CHEEK, -29.24, zt + 1.10, 0.0)
	for q: Array in [[X - CHEEK, zt - 0.28, X - HALF, zt + 1.26], [X - HALF, zt + 0.94, X + CHEEK, zt + 1.26]]:
		k.bx(CAP, q[0], -31.0, q[1], q[2], -28.72, q[3], 0.012)
	k.bx(CAP, X + HALF, -31.0, zt - 0.28, X + CHEEK, -28.72, zt - 0.02, 0.012)
	k.flat("wa.run", Cd.rect2(X - HALF, zt, X + HALF, zt + 0.94), -29.07)
	var f := Flow.new()
	var last := bank.rfind(5)
	var water := -29.07      # the level it leaves the step above at
	for i in range(first, last + 1):
		var z1 := head(i, X)
		var bench := nr[i] == 0
		var end := i == last or bank[i + 1] != bank[i]
		var down := y0[i]
		# the face it falls down, black and green, and the cheeks beside it, a step to every wall
		k.quad("wetr", Vector3(X + HALF, down - 0.7, z1 - 0.05), Vector3(X - HALF, down - 0.7, z1 - 0.05), Vector3(X - HALF, water - 0.05, z1 + 0.02), Vector3(X + HALF, water - 0.05, z1 + 0.02), Vector3(0, 0, -1))
		var back := z1 + 0.5 if bench else head(i - 1, X) - 0.28
		if i > first:
			for s: float in [-1.0, 1.0]:
				var x0 := minf(X + s * HALF, X + s * CHEEK)
				var wet_top := minf(y1[i] + 0.25, down + 1.15)
				k.bx("wetr", x0, down - 0.7, z1 - 0.30, x0 + CHEEK - HALF, wet_top, back + 0.02, 0.0, "bt")
				if y1[i] + 0.42 > wet_top:
					k.bx(POLE, x0, wet_top, z1 - 0.30, x0 + CHEEK - HALF, y1[i] + 0.42, back + 0.02, 0.0, "b")
				k.bx(CAP, x0 - 0.04, y1[i] + 0.42, z1 - 0.35, x0 + CHEEK - HALF + 0.04, y1[i] + 0.52, back, 0.015, "b")
		else:
			for s: float in [-1.0, 1.0]:
				var x0 := minf(X + s * HALF, X + s * CHEEK)
				k.bx("wetr", x0, down - 0.7, z1 - 0.30, x0 + CHEEK - HALF, minf(-28.9, down + 1.25), z1 + 0.12, 0.0, "bt")
				if -28.9 > down + 1.25:
					k.bx(POLE, x0, down + 1.25, z1 - 0.30, x0 + CHEEK - HALF, -28.9, z1 + 0.12, 0.0, "b")
		# (what goes over a lip is not a board: five tongues side by side and over one another, each a little faster or slower than the next, closed at the lip and in rags below; and drops beside them)
		var on := down + (0.16 if not end else -0.12 if i < last else 0.32)
		f._hush = false
		for t: Array in [[-0.60, 0.02, 0.78, 0.62], [-0.16, 0.60, 0.70, 0.62], [-0.44, 0.30, 0.92, 0.46], [-0.58, -0.30, 1.02, 0.36], [0.22, 0.59, 0.98, 0.36]]:
			var a: float = X - float(t[0]) - 0.03 * sin(i * 2.1)
			var c: float = X - float(t[1]) - 0.03 * sin(i * 3.7 + 1.0)
			var e := PackedVector3Array()
			for j in 5:
				e.append(Vector3(lerpf(a, c, j / 4.0), water + 0.010 * sin(j * 1.9 + i), z1 - 0.02 - 0.012 * sin(j * 2.7 + i * 1.3)))
			f.sheet(e, Vector3(0.05 * sin(i + float(t[0]) * 9.0), 0, -float(t[2]) + 0.10 * sin(i * 1.7)), on, {"dense": t[3], "air": 0.10, "seg": 10, "grain": 2.4})
			f._hush = true
		for j in 9:
			var px := X + (h1(i * 5.0 + j) - 0.5) * 1.24
			f.arc(Vector3(px, water, z1 - 0.03), Vector3((h1(j * 3.0 + i) - 0.5) * 0.35, 0.10 * h1(j + i * 7.0), -0.70 - 0.55 * h1(j * 2.0 + i * 3.0)), on, 0.008, 0.018 + 0.03 * h1(j * 9.0 + i), 5, 11, 0.55, 0.35)
		if end:
			continue
		# the trough on the terrace below it, and the wet darkened lip it leaves it by
		var z2 := head(i + 1, X)
		k.bx("wetr", X - HALF, down - 0.7, z2 + 0.02, X + HALF, down + 0.02, z1, 0.0, "bs")
		k.bx("wetr", X - HALF, down - 0.2, z2, X + HALF, down + 0.13, z2 + 0.16, 0.02, "b")
		k.flat("wa.foe", Cd.rect2(X - HALF, z2 + 0.03, X + HALF, z1 - 0.04), down + 0.165)
		Flow.foam(z, Vector3(X, down + 0.18, z1 - 0.60), 0.50)
		water = down + 0.165
	# across the benches, in the floor
	for b in [2, 3, 4]:
		var i := bank.rfind(b)
		var n := i + 1
		var za := head(i, X) - 0.05
		var zb := head(n, X)
		var ya := y0[i]
		var yb := y1[n]
		var at := func(px: float, pz: float, dy: float) -> Vector3: return Vector3(px, lerpf(ya, yb, clampf((pz - za) / (zb - za), 0.0, 1.0)) + dy, pz)
		for s: float in [-1.0, 1.0]:
			var ln := [X + s * HALF, X + s * 1.55]
			var i0 := minf(ln[0], ln[1])
			var i1 := maxf(ln[0], ln[1])
			var m := maxi(4, int((za - zb) / 0.95))
			for j in m:      # (paved a pace wide on either side, in slabs; dark and wet where the waterfall splashes at the foot)
				var p0 := za + (zb - za) * (j + 0.012) / m
				var p1 := za + (zb - za) * (j + 0.988) / m
				k.quad("wetr" if j < 2 else CAP, at.call(i0, p0, 0.05), at.call(i1, p0, 0.05), at.call(i1, p1, 0.05), at.call(i0, p1, 0.05), Vector3.UP)
			k.quad("wetr", at.call(X + s * HALF, za, -0.75), at.call(X + s * HALF, zb, -0.75), at.call(X + s * HALF, zb, 0.05), at.call(X + s * HALF, za, 0.05), Vector3(-s, 0, 0))
			k.quad(CAP, at.call(X + s * 1.55, za, -0.3), at.call(X + s * 1.55, zb, -0.3), at.call(X + s * 1.55, zb, 0.05), at.call(X + s * 1.55, za, 0.05), Vector3(s, 0, 0))
		k.quad("wa.run", at.call(X - HALF, za, -0.13), at.call(X + HALF, za, -0.13), at.call(X + HALF, zb, -0.13), at.call(X - HALF, zb, -0.13), Vector3.UP)
		k.quad("wetr", at.call(X - HALF, za, -0.52), at.call(X + HALF, za, -0.52), at.call(X + HALF, zb, -0.52), at.call(X - HALF, zb, -0.52), Vector3.UP)
		Flow.foam(z, at.call(X, za - 0.62, -0.115), 0.60)
		var bridges: Array = [-69.6, -68.6, -67.6, -66.6] if b == 3 else [(za + zb) * 0.5 + 0.5, (za + zb) * 0.5 - 0.5]
		for c: float in bridges:      # (where the lane goes over it; elsewhere two slabs, for the gardeners)
			var p: Vector3 = at.call(X, c, 0.05)
			k.bx("andf", X - 0.98, p.y - 0.13, c - 0.47, X + 0.98, p.y + 0.02, c + 0.47, 0.018)
	# the pool at the foot of the last wall: half a round, a rim to sit on, and its overflow under a grating
	var zf := head(last, X) - BATTER
	var g := Ground.town(X, zf - 1.5)
	const R := 2.7
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for j in 25:
		var a := PI * j / 24.0
		outer.append(v2(X - cos(a) * R, zf - sin(a) * R + 0.15))
		inner.append(v2(X - cos(a) * (R - 0.42), zf - sin(a) * (R - 0.42) + 0.15))
	k.prism(POLE, outer, g - 0.6, g + 0.42, {"top": false, "bot": false})
	for j in 24:
		var A := outer[j]
		var B := outer[j + 1]
		var C := inner[j + 1]
		var D := inner[j]
		var rim_k := "wetr" if (j < 4 or j >= 20) else CAP
		k.quad(rim_k, Vector3(A.x, g + 0.50, A.y), Vector3(B.x, g + 0.50, B.y), Vector3(C.x, g + 0.50, C.y), Vector3(D.x, g + 0.50, D.y), Vector3.UP)
		var o := ((A + B) * 0.5 - v2(X, zf + 0.15)).normalized()
		k.quad(rim_k, Vector3(A.x + o.x * 0.0, g + 0.40, A.y), Vector3(B.x, g + 0.40, B.y), Vector3(B.x, g + 0.50, B.y), Vector3(A.x, g + 0.50, A.y), Vector3(o.x, 0, o.y))
		k.quad("tl.tq", Vector3(D.x, g - 0.4, D.y), Vector3(C.x, g - 0.4, C.y), Vector3(C.x, g + 0.50, C.y), Vector3(D.x, g + 0.50, D.y), Vector3(-o.x, 0, -o.y))
		if j % 2 == 0:
			k.sol_box(minf(A.x, D.x) - 0.02, g - 0.5, minf(A.y, C.y) - 0.02, maxf(B.x, C.x) + 0.02, g + 0.50, maxf(B.y, D.y) + 0.02)
	k.flat("wa.pool", inner, g + 0.34)
	Flow.foam(z, Vector3(X, g + 0.35, zf - 0.55), 0.78)
	Flow.foam(z, Vector3(X, g + 0.35, zf - 0.80), 0.55)
	for j in 7:      # (the grating it leaves by, in the paving before it)
		k.bx("bron.v", X - 0.55, g + 0.02, zf - R - 0.42 - 0.09 * j, X + 0.55, g + 0.045, zf - R - 0.38 - 0.09 * j, 0.0)
	k.flat("void", Cd.rect2(X - 0.60, zf - R - 1.02, X + 0.60, zf - R - 0.32), g + 0.012)
	f.build(z, "CityShare", {"rate": 1.15, "far": 420.0})
	z.thing({"id": "land.share", "p": Vector3(X, g + 0.9, zf - 0.9), "kind": "look", "reach": 4.5})


# ------------------------------------------------------------------ all of it
## `land`: the ground's own material (for the rock); `add`: cd_z_land.gd's way of hanging a mesh into the zone
static func draw(z: Node3D, k: Cd, land: Material, add: Callable) -> void:
	lay()
	var t0 := Time.get_ticks_msec()
	_lumps = {}
	var lines: Array = []
	for i in N:
		for r: Array in runs(i):
			lines.append([i, _wall(i, r[0], r[1])])
	flights = 0
	var other := 0
	for b: int in stairs:
		for q: Array in stairs[b]:
			for i in range(bank.find(b), bank.rfind(b) + 1):
				_flight(i, q, absf(q[0]) < 120.0 and b < UPPER)
				_rail(k, i, q)
				if q[0] == CLIMB_X:
					flights += 1
				else:
					other += 1
			_ways(b, q)
	# a lamp at the lowest lane, on the terrace over it, half way up, on the next, and at the head: where a flight begins, or the last one ends
	for q: Array in [[28.85, bank.rfind(5), -1.0, false], [21.65, bank.rfind(4), 1.0, false], [28.85, bank.rfind(3), -1.0, false], [21.65, bank.rfind(2), 1.0, false], [29.25, bank.find(2), -1.0, true]]:
		var i: int = q[1]
		var top_: bool = q[3]
		_light(z, k, Vector3(q[0], y1[i] if top_ else y0[i], head(i, CLIMB_X) + (0.75 if top_ else -LANE + 0.2)), q[2])
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_flank(s * 100.0, t, -20.0, -96.0)
			_flank(s * 150.0, t, -176.0, -236.0)
		_flank(0.0, s, -176.0, -236.0)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var mats: Object = z.mats
	for q: Array in [["stone_a", "rock.basalt.polygonal", "albedo"], ["stone_n", "rock.basalt.polygonal", "normal"], ["soil_a", "ground.steppe", "albedo"], ["herb_a", "ground.turf.native", "albedo"], ["step_a", "stone.chiselled", "albedo"], ["step_n", "stone.chiselled", "normal"]]:
		m.set_shader_parameter(q[0], mats.call("tex", q[1], q[2]))
	var tris := 0
	for c: Vector2i in _lumps:
		var l: Lump = _lumps[c]
		tris += l.i.size() / 3
		add.call(z, "Andenes_%d_%d" % [c.x, c.y], l.mesh(), m)
	_lumps = {}
	var rocks := 0
	for q: Array in crags:
		add.call(z, "Rock_%d_%d" % [q[0], rocks], _rock(q), land)
		rocks += 1
	_share(z, k)
	_bodies(k)
	var low := bank.rfind(3)
	z.thing({"id": "land.flights", "p": Vector3(CLIMB_X + 1.5, y0[low] + 1.2, head(low, CLIMB_X) - 0.9), "kind": "look", "reach": 3.2})
	print("  andenes: %d walls, %d stretches, %d rocks, %d flights beside the steps and %d elsewhere, %dk triangles, %d ms" % [N, lines.size(), rocks, flights, other, tris / 1000, Time.get_ticks_msec() - t0])
	_plant(z, lines)


# ------------------------------------------------------------------ what grows on them
## Every stretch of a terrace, ten to twenty metres of it, has one thing on it, or two. What is behind the lanes near the walls is violet and blue, and it warms as one goes down.
const SHRUBS := ["sh.fig", "sh.gloss", "sh.cloud", "sh.fig", "sh.grape", "sh.gloss", "sh.sage"]
const HUES := [["vi", "bl", "wh"], ["bl", "wh", "vi"], ["mg", "vi", "pk", "wh"], ["wh", "go", "mg"], ["or", "go", "cr", "pk"], ["pk", "wh", "go"], ["cr", "or", "wh"], ["go", "wh", "or"], ["mg", "wh", "pk"], ["wh", "bl", "go"], ["bl", "vi", "wh"]]
const CROPS := {"cr": ["quin.cr", "quin.cr", "fireweed"], "or": ["quin.sf", "quin.sf", "aloe"], "go": ["quin.go", "grain", "quin.go"], "mg": ["fireweed", "thule.pk", "fireweed"], "pk": ["thule.pk", "spike", "thule.pk"],
	"vi": ["quin.vi", "lupin", "thule.vi"], "bl": ["lupin", "indigo", "lupin"], "wh": ["cotton", "spike", "grain"]}


## what terrace i has room for at x: 0 whatever there is, 1 nothing (a flight stands there, or a landing), 2 something low before a flight's foot
static func _room(i: int, x: float) -> int:
	for q: Array in stairs.get(bank[i], []):
		var d := x - float(q[0])
		var half := (rise(i) - 1) * GOING * 0.5
		if absf(d) > half + LAND + 0.75:
			continue
		if nr[i] == 0 or float(q[2]) < 2.2 or d * _way(i, q) > half - 0.6:
			return 1
		return 2
	return 0


static func _plant(z: Node3D, lines: Array) -> void:
	var g := Plants.new(2828)
	g.tile = 128.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 1789
	var n := 0
	for q: Array in lines:
		var i: int = q[0]
		var b := bank[i]
		var l: Array = q[1]
		var up := b < UPPER
		var hues: Array = HUES[b]
		var s := 0.0
		var end := 0.0
		var what := ""
		var hue := ""
		var second := ""
		var green := ""
		var tall := 1.0
		for j in l.size() - 1:
			var a: Array = l[j]
			var c: Array = l[j + 1]
			var len_ := float(c[4]) - float(a[4])
			while s < float(c[4]):
				if s >= end:
					end = s + rng.randf_range(8.0, 21.0)
					var r := rng.randf()
					what = "green" if r < 0.24 else "flower" if r < 0.60 else "crop" if r < 0.76 else "hang" if r < 0.92 else "earth"
					hue = hues[mini(int(rng.randf() * rng.randf() * hues.size() * 1.25), hues.size() - 1)]
					second = hues[rng.randi() % hues.size()] if rng.randf() < 0.28 else hue
					green = SHRUBS[rng.randi() % SHRUBS.size()]
					tall = rng.randf_range(0.78, 1.22)
				var t := clampf((s - float(a[4])) / maxf(len_, 0.01), 0.0, 1.0)
				var p := v2(lerpf(a[0], c[0], t), lerpf(a[1], c[1], t))
				var o: Vector2 = a[2]
				var deep := lerpf(a[3], c[3], t)
				var near := absf(p.x) < 125.0 and up
				var bench := nr[i] == 0
				var step := 1.25
				var room := _room(i, p.x)
				if room == 2 and not bool(a[5]):
					step = 0.62
					g.put("bl." + hue if rng.randf() < 0.55 else "sh.sage", Vector3(p.x - o.x * 0.55, y1[i] - 0.12, p.y - o.y * 0.55), INF, rng.randf_range(0.42, 0.58))
					n += 1
				elif room == 0 and not bool(a[5]) and not in_house(p.x, p.y + 0.4, 0.2):
					var y := y1[i] - 0.10
					var over := b in KERB and bench      # (a lane: only what hangs over its parapet)
					match what:
						"green", "flower":
							var sz := tall * rng.randf_range(0.72, 1.22) * (0.92 if deep < 1.4 else 1.12)
							step = 1.02 * sz * (1.0 if near else 1.7)
							if not over:
								var at := Vector3(p.x - o.x * 0.42, y, p.y - o.y * 0.42)
								if rng.randf() < 0.93:
									g.put(green, at, INF, sz)
									n += 1
								if what == "flower" and rng.randf() < 0.86:
									g.put("bl." + (second if rng.randf() < 0.3 else hue), at + Vector3(0, 0.05, 0), INF, sz * 1.04)
						"crop":
							step = 0.52 if near else 1.0
							if not over:
								var key: String = CROPS[hue][0 if rng.randf() < 0.8 else rng.randi() % 3]
								for w in clampi(int((deep - 0.35) / 0.62), 1, 4):
									g.put(key, Vector3(p.x + rng.randf_range(-0.12, 0.12) - o.x * 0.45, y + 0.02, p.y - o.y * 0.45 + 0.62 * w + rng.randf_range(-0.1, 0.1)), INF, rng.randf_range(0.8, 1.15) * tall)
									n += 1
						"hang" when not over and absf(p.x) < 78.0 and up:      # (near by: thick with leaves and blossom, over soil terraces only — never bare lane parapets)
							step = 0.95
							var y_ := Vector3(-o.x * BATTER, y1[i] - y0[i], -o.y * BATTER).normalized()
							var x_ := Vector3.UP.cross(Vector3(o.x, 0, o.y)).normalized()
							var from := 0.10
							var long := rng.randf_range(0.8, 2.1)
							var u := rng.randf_range(-0.2, 0.2)
							g.climb(Transform3D(Basis(x_, y_, x_.cross(y_)), Vector3(p.x, y1[i], p.y)), PackedVector2Array([v2(u, from), v2(u + rng.randf_range(-0.25, 0.25), from - long * 0.5), v2(u + rng.randf_range(-0.4, 0.4), from - long)]),
								rng.randf_range(0.7, 1.0), "boon." + (second if rng.randf() < 0.2 else hue), {"gap": 0.20, "deep": 0.34, "share": 0.64, "s": 1.1})
							n += 1
						"hang" when not over:
							step = 0.40 if near else 0.95
							g.put("rac." + (second if rng.randf() < 0.25 else hue) if rng.randf() < 0.62 else "sprig", Vector3(p.x + o.x * rng.randf_range(0.0, 0.14), y + 0.10 + rng.randf_range(-0.05, 0.16), p.y + o.y * rng.randf_range(0.0, 0.14)), INF, rng.randf_range(0.9, 1.9))
							n += 1
						_:
							step = 2.4
							if not over and rng.randf() < 0.7:
								g.put(["stipa", "tussock", "bent", "sh.sage"][rng.randi() % 4], Vector3(p.x - o.x * 0.5, y, p.y - o.y * 0.5 + rng.randf() * maxf(0.0, deep - 1.0)), INF, rng.randf_range(0.7, 1.2))
								n += 1
					# where there is room behind it, a tree now and then
					if deep > 2.6 and not bench and rng.randf() < (0.055 if near else 0.03) * step:
						g.put(["cypress.s", "arbutus", "cherry", "bush", "gold.s"][rng.randi() % 5], Vector3(p.x, y - 0.1, p.y + deep * 0.55), INF, rng.randf_range(0.45, 0.72))
				s += step
	for q: Array in crags:      # what holds on in the cracks of the rock
		if absf(q[1]) < 125.0 and int(q[0]) < UPPER:
			for j in 7:
				var i := rng.randi_range(q[3], q[4])
				var x: float = float(q[1]) + rng.randf_range(-0.8, 0.8) * float(q[2])
				g.pressed(["fern", "sprig", "sh.sage", "stipa", "aloe"][rng.randi() % 5], Vector3(x, lerpf(y0[i], y1[i], rng.randf()), head(i, x) - 0.75), v2(0, -1), rng.randf_range(0.6, 1.1), 0.6, 0.25)
	# beside the pool where the city's water goes under the street
	var foot := head(bank.rfind(5), FALL_X) - BATTER
	for q: Array in [["willow.g", -4.6, -0.9, 0.62], ["cornlily", -3.1, -0.5, 1.0], ["cornlily", -3.4, -1.2, 0.9], ["cornlily", 3.1, -0.4, 1.0], ["paddle", 3.6, -0.9, 0.9], ["cornlily", 3.2, -1.7, 0.85], ["ferng", -3.0, -1.9, 1.0]]:
		g.put(q[0], Vector3(FALL_X + float(q[1]), Ground.town(FALL_X + float(q[1]), foot + float(q[2])) - 0.03, foot + float(q[2])), INF, q[3])
	var got: Dictionary = g.build(z, z.call("layers"), null, 1.9, 1500.0)
	print("  andenes: %d plants in %d meshes" % [got["plants"], got["nodes"]])
