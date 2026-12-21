extends RefCounted
## Skyroost's plan, engine-neutral: the 2 x 2 km valley ringed by mountains, the river from the hanging valley's
## waterfall in the north to the gorge in the south, and the flat pads of each site. Everything is a pure function of
## (x, z), so the ground mesh, collision, flora seating and the tests all read the same numbers.
##
## Axes: x east, z south, y up; the valley's centre is the origin. The floor lies about 0-25 m; the ring's crests
## stand 380-520 m; the hanging valley's lip is 92 m above the plunge pool.
##
##   var L := SkLayout.new()
##   var y := L.height(x, z)           # the drawn ground
##   var w := L.water_level(x, z)      # the river surface (or -INF away from it)

## Half the side of the build area (the valley and its ring), and of the drawn far field beyond it.
const HALF := 1000.0
const FAR := 1700.0
## Where the ring starts to rise and where its crest stands (the square-ish distance of `ring_d`).
const RING_IN := 640.0
const RING_CREST := 960.0
const CREST_H := 430.0
## The flight bounds: soft wall at the ring's foot, hard at the crest; the ceiling above the floor.
const FLY_WALL := 820.0
const FLY_CEIL := 620.0

## The river: a hanging valley in the north rim, the waterfall lip, then the meanders to the gorge in the south.
## Each point: x, z, and the water level there. The level falls in the hanging valley, drops at the lip (index 3 to 4),
## then falls gently to the south.
const RIVER := [
	[-150.0, -1180.0, 150.0],
	[-120.0, -940.0, 112.0],
	[-95.0, -800.0, 100.0],
	[-80.0, -682.0, 96.0],   # the lip
	[-80.0, -652.0, 4.0],    # the plunge pool
	[-40.0, -560.0, 3.6],
	[40.0, -420.0, 3.0],
	[60.0, -260.0, 2.4],
	[-10.0, -90.0, 1.9],
	[20.0, 90.0, 1.4],
	[110.0, 250.0, 0.9],
	[90.0, 420.0, 0.4],
	[160.0, 600.0, -0.2],
	[150.0, 820.0, -1.2],
	[200.0, 1180.0, -4.0],
]
const LIP_I := 3
const RIVER_HALF_W := 11.0
const RIVER_DEPTH := 2.6
const BANK_W := 26.0

## The sites: centre (x, z), the flat pad's radius, its height (or NAN for the natural ground's mean).
const SITES := {
	"tree": {"at": Vector2(300.0, -40.0), "pad": 70.0, "y": NAN},
	"farm": {"at": Vector2(400.0, 430.0), "pad": 130.0, "y": NAN},
	"bamboo": {"at": Vector2(220.0, 470.0), "pad": 60.0, "y": NAN},
	"tribal": {"at": Vector2(-390.0, 120.0), "pad": 105.0, "y": NAN},
	"spider": {"at": Vector2(-560.0, -470.0), "pad": 0.0, "y": NAN},
	"bats": {"at": Vector2(590.0, -590.0), "pad": 0.0, "y": NAN},
	"rocks": {"at": Vector2(-200.0, 560.0), "pad": 0.0, "y": NAN},
	"log_bridge": {"at": Vector2(10.0, -480.0), "pad": 0.0, "y": NAN},
}

## The sites, with each pad's level filled in (a copy of SITES: a const Dictionary is read-only).
var sites: Dictionary = SITES.duplicate(true)
var _n_hill := FastNoiseLite.new()
var _n_ridge := FastNoiseLite.new()
var _n_fine := FastNoiseLite.new()
## The river resampled finely: [Vector3(x, level, z)] at about 4 m.
var river_pts: Array[Vector3] = []
var _river_grid := {}   # cell key -> Array of indices of river_pts near it (an Array: a Packed array is copied on read)
const _RG := 40.0


func _init() -> void:
	_n_hill.seed = 7101
	_n_hill.frequency = 1.0 / 340.0
	_n_hill.fractal_octaves = 4
	_n_ridge.seed = 7102
	_n_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_n_ridge.frequency = 1.0 / 340.0
	_n_ridge.fractal_octaves = 5
	_n_fine.seed = 7103
	_n_fine.frequency = 1.0 / 46.0
	_n_fine.fractal_octaves = 3
	_build_river()
	for k: String in sites:
		var s: Dictionary = sites[k]
		if float(s["pad"]) > 0.0:
			var a: Vector2 = s["at"]
			s["y"] = _pad_level(a.x, a.y, float(s["pad"]))


# ------------------------------------------------------------------------------------------------------------------
# The river

func _build_river() -> void:
	var n := RIVER.size()
	for i in n - 1:
		var p0 := _rp(maxi(0, i - 1))
		var p1 := _rp(i)
		var p2 := _rp(i + 1)
		var p3 := _rp(mini(n - 1, i + 2))
		var seg := p1.distance_to(p2)
		var steps := maxi(2, int(ceil(Vector2(p1.x, p1.z).distance_to(Vector2(p2.x, p2.z)) / 4.0)))
		for s in steps:
			var t := float(s) / float(steps)
			var p := _cr(p0, p1, p2, p3, t)
			# the level: straight between the control points (no overshoot), a step at the lip
			p.y = lerpf(p1.y, p2.y, t) if i != LIP_I else (p1.y if t < 0.5 else p2.y)
			river_pts.append(p)
		if seg < 0.0:
			break
	river_pts.append(_rp(n - 1))
	for idx in river_pts.size():
		var p := river_pts[idx]
		var cx := int(floor(p.x / _RG))
		var cz := int(floor(p.z / _RG))
		# each cell lists the points within one cell of it: any point within _RG (40 m, past the banks' 37 m) of a
		# query is found
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var key := Vector2i(cx + dx, cz + dz)
				if not _river_grid.has(key):
					_river_grid[key] = []
				(_river_grid[key] as Array).append(idx)


func _rp(i: int) -> Vector3:
	var r: Array = RIVER[i]
	return Vector3(r[0], r[2], r[1])


static func _cr(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


## The nearest point of the river's centre line: {d: horizontal distance, level, i: index, s: 0..1 along}.
func river_near(x: float, z: float) -> Dictionary:
	var key := Vector2i(int(floor(x / _RG)), int(floor(z / _RG)))
	var best_d2 := INF
	var best_i := -1
	if _river_grid.has(key):
		for idx: int in _river_grid[key]:
			var p := river_pts[idx]
			var d2 := (p.x - x) * (p.x - x) + (p.z - z) * (p.z - z)
			if d2 < best_d2:
				best_d2 = d2
				best_i = idx
	if best_i < 0:
		return {"d": INF, "level": -INF, "i": -1}
	# refine on the segment to the better neighbour
	var p := river_pts[best_i]
	var lvl := p.y
	var d := sqrt(best_d2)
	for nb in [best_i - 1, best_i + 1]:
		if nb < 0 or nb >= river_pts.size():
			continue
		var q := river_pts[nb]
		var ab := Vector2(q.x - p.x, q.z - p.z)
		var l2 := ab.length_squared()
		if l2 < 1e-6:
			continue
		var t := clampf(Vector2(x - p.x, z - p.z).dot(ab) / l2, 0.0, 1.0)
		var c := Vector2(p.x, p.z) + ab * t
		var dd := c.distance_to(Vector2(x, z))
		if dd < d:
			d = dd
			lvl = lerpf(p.y, q.y, t) if absf(p.y - q.y) < 20.0 else (p.y if t < 0.5 else q.y)
	return {"d": d, "level": lvl, "i": best_i}


## The river's surface over (x, z), or -INF where there is no water.
func water_level(x: float, z: float) -> float:
	var r := river_near(x, z)
	if float(r["d"]) > RIVER_HALF_W + 1.0:
		return -INF
	return float(r["level"])


## The lip of the falls and the plunge pool (world points on the centre line).
func lip() -> Vector3:
	return _rp(LIP_I)


func plunge() -> Vector3:
	return _rp(LIP_I + 1)


# ------------------------------------------------------------------------------------------------------------------
# The ground

## The square-ish distance from the centre (a superellipse, p = 4), so the ring follows the 2 km square's sides.
static func ring_d(x: float, z: float) -> float:
	return pow(pow(absf(x), 4.0) + pow(absf(z), 4.0), 0.25)


## The ground before the river and the pads: valley hills, the ring of mountains, the hanging valley's shelf.
func raw_height(x: float, z: float) -> float:
	var d := ring_d(x, z)
	var hills := _n_hill.get_noise_2d(x, z) * 16.0 + 10.0 + _n_fine.get_noise_2d(x, z) * 1.6
	# the valley floor tilts gently from north (+) to south (-), as the river does
	hills += -z * 0.006
	var ring_t := clampf((d - RING_IN) / (RING_CREST - RING_IN), 0.0, 1.6)
	var rise := smoothstep(0.0, 1.0, minf(ring_t, 1.0))
	var ridge := _n_ridge.get_noise_2d(x * 0.8, z * 0.8) * 0.5 + 0.5
	var crest := CREST_H * (0.84 + 0.28 * ridge)
	var ring := crest * pow(rise, 1.35)
	# past the crest: the far ranges, falling a little then rising into a second line
	if ring_t > 1.0:
		var o := ring_t - 1.0
		ring = crest * (1.0 - 0.25 * sin(minf(o * 2.4, PI))) + 140.0 * o
	# craggy faces on the inner slopes
	ring += _n_fine.get_noise_2d(x * 0.45, z * 0.45) * 13.0 * rise
	var h := hills * (1.0 - rise * 0.7) + ring
	# the escarpment the falls drop over: a near-vertical face at z = -675, merging into the ring at its ends
	var esc_a := smoothstep(-668.0, -684.0, z)
	var esc_w := 1.0 - smoothstep(170.0, 340.0, absf(x + 80.0))
	if esc_a * esc_w > 0.0:
		var esc_h := 114.0 + _n_fine.get_noise_2d(x * 1.7, 40.0) * 7.0 + maxf(0.0, -690.0 - z) * 0.12
		h = maxf(h, lerpf(h, esc_h, esc_a * esc_w))
	# the bat cliff in the north-east: a bluff with a near-vertical face looking into the valley along the diagonal
	var u := Vector2(0.7071, -0.7071)
	var s := x * u.x + z * u.y
	var lat := absf(x * u.y - z * u.x)
	var bl_w := 1.0 - smoothstep(110.0, 190.0, lat)
	if bl_w > 0.0 and s > 820.0:
		var bl_a := smoothstep(834.0, 860.0, s)   # 26 m: a steeper step saw-toothed on the 5 m grid
		var bl_h := 150.0 + _n_fine.get_noise_2d(lat * 1.3, 77.0) * 9.0 + (s - 850.0) * 0.35
		h = maxf(h, lerpf(h, bl_h, bl_a * bl_w))
	# the hanging valley: a shelf at ~100 m cut into the north rim, where the river comes in
	var hv := _hanging_valley(x, z)
	if hv > 0.0:
		var shelf := 104.0 - (z + 690.0) * 0.06
		h = lerpf(h, minf(h, shelf), hv)
	# the gorge in the south rim, where the river leaves
	var gz := smoothstep(560.0, 900.0, z)
	if gz > 0.0:
		var gx := absf(x - (150.0 + (z - 600.0) * 0.12))
		var cut := 1.0 - smoothstep(30.0, 150.0, gx)
		h = lerpf(h, minf(h, 6.0 - (z - 600.0) * 0.012), cut * gz)
	return h


## 0..1: inside the hanging valley's notch in the north rim (a trough from the lip northwards).
func _hanging_valley(x: float, z: float) -> float:
	if z > -674.0:
		return 0.0
	var cx := -80.0 - (z + 690.0) * 0.16
	var w := lerpf(70.0, 140.0, clampf((-690.0 - z) / 400.0, 0.0, 1.0))
	var across := 1.0 - smoothstep(w * 0.55, w, absf(x - cx))
	var along := smoothstep(-674.0, -690.0, z)
	return across * along


## The drawn ground: the raw ground, with the river channel carved, the falls' cliff and the sites' pads.
func height(x: float, z: float) -> float:
	var h := raw_height(x, z)
	# pads: blend the ground to the pad's level over a 30 m skirt
	for k: String in sites:
		var s: Dictionary = sites[k]
		var pr: float = s["pad"]
		if pr <= 0.0:
			continue
		var a: Vector2 = s["at"]
		var dd := Vector2(x, z).distance_to(a)
		if dd < pr + 30.0:
			var t := 1.0 - smoothstep(pr * 0.85, pr + 30.0, dd)
			h = lerpf(h, float(s["y"]), t)
	# the river: banks fall to the water, the bed below it
	var r := river_near(x, z)
	var d: float = r["d"]
	if d < RIVER_HALF_W + BANK_W:
		var lvl: float = r["level"]
		var bed := lvl - RIVER_DEPTH * (1.0 - smoothstep(0.0, RIVER_HALF_W, d) * 0.7)
		var bank := lvl + 0.6 + smoothstep(RIVER_HALF_W, RIVER_HALF_W + BANK_W, d) * 4.0
		if d < RIVER_HALF_W:
			h = minf(h, bed)
		else:
			var t := smoothstep(RIVER_HALF_W + BANK_W, RIVER_HALF_W, d)
			# raise low banks to just above the water (not where the ground is far below it: beside the falls)
			var lo := lvl + 0.6 if h > lvl - 8.0 else h
			# the raise holds fully out to 10 m past the water's edge, then fades with the bank's skirt
			var t_lo := 1.0 - smoothstep(RIVER_HALF_W + 10.0, RIVER_HALF_W + BANK_W, d)
			h = lerpf(h, minf(h, maxf(bank, lo)), t)
			h = lerpf(h, maxf(h, lo), t_lo)
	# the plunge pool: a round basin under the falls
	var pp := plunge()
	var dp := Vector2(x - pp.x, z - pp.z).length()
	if dp < 46.0:
		h = minf(h, lerpf(pp.y - 5.0, h, smoothstep(14.0, 46.0, dp)))
	# the cliff of the falls: the hanging valley's shelf ends in a near-vertical face at z = -680
	return h


## The pad's level: the mean of the raw ground over it (sampled on a ring and the centre).
func _pad_level(x: float, z: float, r: float) -> float:
	var sum := raw_height(x, z)
	var n := 1
	for k in 16:
		var a := TAU * float(k) / 16.0
		for f: float in [0.4, 0.8]:
			sum += raw_height(x + cos(a) * r * f, z + sin(a) * r * f)
			n += 1
	return sum / float(n)


## The ground's normal by central differences.
func normal(x: float, z: float, e := 1.0) -> Vector3:
	var hx := height(x + e, z) - height(x - e, z)
	var hz := height(x, z + e) - height(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()


func site(id: String) -> Vector3:
	var s: Dictionary = sites[id]
	var a: Vector2 = s["at"]
	return Vector3(a.x, height(a.x, a.y), a.y)


## 0..1 masks the ground shader reads from the vertex colour: r = river bank / bed, g = trodden earth (pads), b = fields.
func masks(x: float, z: float) -> Color:
	var r := river_near(x, z)
	var bank := 1.0 - smoothstep(RIVER_HALF_W - 2.0, RIVER_HALF_W + 9.0, float(r["d"]))
	var pp := plunge()
	bank = maxf(bank, 1.0 - smoothstep(30.0, 50.0, Vector2(x - pp.x, z - pp.z).length()))
	var trod := 0.0
	for k: String in ["tree", "tribal"]:
		var s: Dictionary = sites[k]
		var dd := Vector2(x, z).distance_to(s["at"] as Vector2)
		trod = maxf(trod, 1.0 - smoothstep(float(s["pad"]) * 0.45, float(s["pad"]) * 0.9, dd))
	var fs: Dictionary = sites["farm"]
	var fc: Vector2 = fs["at"]
	var fpr: float = fs["pad"]
	# tilled earth under the dry fields only (east of the paddies), trodden earth round the farm's threshing floor
	var fx0 := fc.x + fpr * 0.2 - 16.0
	var fx1 := fc.x + fpr * 0.2 + 2.0 * 26.0 + 16.0
	var fz0 := fc.y + 12.0 - 18.0
	var fz1 := fc.y + 12.0 + 2.0 * 30.0 + 18.0
	var field := smoothstep(fx0 - 6.0, fx0, x) * (1.0 - smoothstep(fx1, fx1 + 6.0, x)) * smoothstep(fz0 - 6.0, fz0, z) \
			* (1.0 - smoothstep(fz1, fz1 + 6.0, z))
	if Vector2(x, z).distance_to(fc) > fpr * 0.95:
		field = 0.0
	var floor_c := fc + Vector2(fpr * 0.1, -fpr * 0.62)
	trod = maxf(trod, 1.0 - smoothstep(26.0, 44.0, Vector2(x, z).distance_to(floor_c)))
	return Color(bank, trod, field, 1.0)
