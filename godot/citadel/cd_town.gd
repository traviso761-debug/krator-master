extends RefCounted
## THE TOWN, as one sees it over the walls (2026-12-24): in the standalone scene a stand-in for every lot of Erehwon (godot/data/erehwon-city/town-laid.json), in its place
## and of its size. In the open world the town itself is there (cd_mount.gd leaves this out).
## In colour since 2026-12-26 (the owner: *"we don't need to desaturate the whole city. Xanadu is meant to be extravagant and colorful"*): every ward limes its houses in its own
## pigments before the rains, so that from the water the hill is laid with bands of colour, one over the other, and from the terrace one looks down upon a carpet: blue at the harbour,
## orange, cochineal and orpiment in the bazaar, then a terrace of turquoise, one of yellow, one of rose; the gardens; and under the walls blue, white and madder.
## Battered walls, stepped or slanting windows with a painted frame, a band of discs under the coping, painted galleries, things drying on the roofs: all of it one stuff
## (shaders/cd_town.gdshader), every house an instance with its paints.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Place := preload("res://citadel/cd_place.gd")
const Andenes := preload("res://citadel/cd_andenes.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const SHADER := preload("res://citadel/shaders/cd_town.gdshader")
const PLUME := preload("res://citadel/shaders/cd_plume.gdshader")
const DATA := "res://data/erehwon-city/town-laid.json"
const SIZES := [[20, 16, 15], [16, 16, 9], [16, 12, 6], [20, 16, 18], [24, 20, 12], [8, 12, 18], [8, 8, 15], [24, 16, 9], [8, 8, 9], [24, 32, 18], [32, 24, 21], [48, 48, 21], [24, 20, 33], [5, 8, 12]]
const KINDS := 3               # of every size, so many houses that are built differently
const REACH := 900.0
const DEEP := [1.7, 4.9, 8.9, 13.0]      # how far down a house goes under its own floor, by how far the hill falls away under it
const LEAN := 0.055
const TILE := 450.0            # what is drawn together

# the paints, in the shader's order
const WHITE := 0
const BLUE := 1
const COBALT := 2
const TURQ := 3
const ROSE := 4
const COCH := 5
const OCHRE := 6
const ORPI := 7
const ORANGE := 8
const MADDER := 9
const LEAF := 10
const PIST := 11
const VIOLET := 12
const EARTH := 13
const SKY := 14
const PEACH := 15
const BLACK := 16
const SLATE := 17
const MALA := 18
const CINNA := 19
# what a face belongs to
const FOOT := 0
const BODY := 1
const BAND := 2
const EAVE := 3
const ROUND := 4
const GLASS := 5
const LIT := 6
const VAL := 7
const DOOR := 8
const WOOD := 9
const ROOF := 10
const CLOTH := 11
const TILES := 12
const GILT := 13
const DRY := 14
const MELON := 15                         # a ribbed dome
const AWN := 16                           # an awning: every shop has its own (the shader knows which)
const GOODS := 17                         # what lies in a shop's basket: what kind of thing by the house, and which of them by the basket's number

## which band, window frames, doors and timber go with a wall
const DRESS := {
	WHITE: [[MADDER, BLACK, ORPI, CINNA], [COBALT, COBALT, CINNA, TURQ], [COCH, BLACK, TURQ, MALA], [MADDER, OCHRE, BLUE, CINNA]],
	BLUE: [[WHITE, WHITE, ORPI, ORANGE], [ORPI, WHITE, CINNA, WHITE], [COBALT, WHITE, COCH, ORPI]],
	COBALT: [[ORPI, WHITE, CINNA, ORPI], [WHITE, WHITE, TURQ, ORANGE], [COCH, ORPI, WHITE, TURQ]],
	TURQ: [[MADDER, WHITE, CINNA, ORPI], [WHITE, WHITE, COCH, CINNA], [COBALT, WHITE, ORPI, WHITE]],
	ROSE: [[COCH, WHITE, TURQ, TURQ], [WHITE, WHITE, COBALT, MALA], [COBALT, WHITE, ORPI, WHITE]],
	COCH: [[ORPI, WHITE, TURQ, TURQ], [WHITE, WHITE, ORPI, SKY], [COBALT, PEACH, TURQ, ORPI]],
	OCHRE: [[MADDER, WHITE, COBALT, BLUE], [WHITE, COBALT, CINNA, TURQ], [COBALT, WHITE, MALA, CINNA]],
	ORPI: [[COCH, WHITE, MALA, COBALT], [COBALT, WHITE, CINNA, BLUE], [WHITE, MADDER, TURQ, CINNA]],
	ORANGE: [[COBALT, WHITE, BLUE, TURQ], [WHITE, WHITE, COBALT, MALA], [ORPI, WHITE, TURQ, COBALT]],
	MADDER: [[ORPI, WHITE, TURQ, ORPI], [WHITE, BLACK, ORPI, TURQ], [COBALT, WHITE, SKY, WHITE]],
	LEAF: [[COCH, WHITE, ORPI, CINNA], [WHITE, WHITE, COCH, ORPI]],
	PIST: [[MADDER, WHITE, COCH, CINNA], [WHITE, WHITE, MADDER, ORPI], [COBALT, WHITE, ORANGE, WHITE]],
	VIOLET: [[ORPI, WHITE, ORPI, TURQ], [WHITE, WHITE, CINNA, ORPI]],
	EARTH: [[MADDER, WHITE, TURQ, CINNA], [WHITE, WHITE, BLUE, TURQ], [COBALT, WHITE, CINNA, BLUE]],
	SKY: [[MADDER, WHITE, CINNA, ORANGE], [WHITE, WHITE, COCH, CINNA], [COBALT, WHITE, ORPI, WHITE]],
	PEACH: [[TURQ, WHITE, COBALT, TURQ], [COCH, WHITE, TURQ, MALA], [COBALT, WHITE, CINNA, BLUE]],
}


## the doors one can come out of, within a few streets of the steps: [the sill, which way it looks, what it is: 0 a gate for a loaded donkey, 1 a shop, 2 a small door with a bench beside
## it, 3 a house's front door]; and what stands there: [middle, half its breadth and depth, turn]. Empty where the town has not been built. cd_lanes.gd peoples it from these
static var doors: Array = []
static var stand: Array = []
static var silks: Array = []      # where the standards stand beside the road to the steps: the crimson ones first, west and east (cd_z_land.gd)
## trodden through the fields from that road to the two squares beside it: [the line, half its width]
const ALPH_PTS := [[315, 476], [292, 276], [268, 86], [252, -39], [232, -199], [208, -319], [195, -428]]
static var _alph_poly := PackedVector2Array()
static var _alph_hw := PackedFloat32Array()


static func _ensure_alph() -> void:
	if not _alph_poly.is_empty():
		return
	for j in ALPH_PTS.size() - 1:
		var a := v2(ALPH_PTS[j][0], ALPH_PTS[j][1])
		var b := v2(ALPH_PTS[j + 1][0], ALPH_PTS[j + 1][1])
		var n := int(a.distance_to(b) / 2.0)
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var idx := _alph_poly.size()
			_alph_poly.append(p + (b - a).orthogonal().normalized() * (sin(idx * 0.06) * 1.6 + sin(idx * 0.17 + 1.0) * 0.5))
			_alph_hw.append(3.3 + 0.9 * sin(idx * 0.11) + 0.5 * sin(idx * 0.31 + 2.0))


## distance beyond the River Alph's wet bank (< 0 means inside the stream)
static func alph_margin(x: float, z: float) -> float:
	if x < 176.0 or x > 334.0 or z < -442.0 or z > 490.0:
		return 999.0
	_ensure_alph()
	var p := v2(x, z)
	var best := 999.0
	for j in _alph_poly.size() - 1:
		var a := _alph_poly[j]
		if absf(a.y - z) > 28.0 and absf(_alph_poly[j + 1].y - z) > 28.0:
			continue
		var cp := Geometry2D.get_closest_point_to_segment(p, a, _alph_poly[j + 1])
		var hw := maxf(_alph_hw[j], _alph_hw[j + 1])
		best = minf(best, cp.distance_to(p) - hw)
	return best


static func on_alph(x: float, z: float, pad := 2.0) -> bool:
	return alph_margin(x, z) < pad


const PATHS := [[[4.2, -146.6, 9.4, -146.9, 15.6, -146.4], 1.15], [[-4.2, -146.6, -9.0, -146.3, -14.4, -146.8], 1.15],
	[[29.0, -98.2, 22.5, -102.5, 16.5, -107.6, 8.5, -111.0, 4.2, -111.7], 1.10], [[-29.0, -98.2, -22.5, -102.5, -16.5, -107.6, -8.5, -111.0, -4.2, -111.7], 1.10],      # from the lowest lanes to the road
	[[23.7, -163.4, 23.8, -166.0, 24.0, -169.2], 1.10],      # from the tea down to the road along the brink of the shelf
	[[29.0, -254.0, 24.5, -257.6, 20.2, -263.0, 17.2, -268.4], 1.20], [[-29.0, -254.0, -24.5, -257.6, -20.2, -263.0, -17.2, -268.4], 1.20],      # and down to the lower road
	# and before the ways into the gardens (cd_quarters.gd)
	[[78.0, -287.4, 78.0, -290.0], 1.45], [[-78.0, -287.4, -78.0, -290.0], 1.45], [[78.0, -350.6, 78.0, -353.0], 1.45], [[-78.0, -350.6, -78.0, -353.0], 1.45],
	[[19.6, -320.25, 22.2, -320.25], 3.20], [[-19.6, -320.25, -22.2, -320.25], 3.20],
	[[84.0, -280.6, 84.0, -278.7], 1.45], [[-84.0, -280.6, -84.0, -278.7], 1.45], [[84.0, -257.3, 84.0, -255.4], 1.45], [[-84.0, -257.3, -84.0, -255.4], 1.45],
	[[20.2, -268.0, 27.0, -268.3, 34.0, -268.0], 2.30], [[-20.2, -268.0, -27.0, -268.3, -34.0, -268.0], 2.30], [[134.0, -268.0, 143.0, -268.0], 1.90], [[-134.0, -268.0, -143.0, -268.0], 1.90],
	[[79.0, -128.7, 79.0, -125.4], 1.45], [[79.0, -167.3, 79.0, -169.0], 1.45], [[35.0, -141.6, 40.0, -142.0, 43.4, -143.2, 44.9, -145.6], 1.10],
	[[-94.0, -104.7, -94.0, -99.4], 1.45], [[-94.0, -167.3, -94.0, -169.0], 1.45], [[-60.0, -136.0, -53.6, -136.6, -46.0, -135.2], 1.10], [[-53.6, -136.6, -50.6, -139.4, -50.2, -143.2], 0.95]]


static func path_line(j: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var q: Array = PATHS[j][0]
	for i in range(0, q.size(), 2):
		out.append(v2(q[i], q[i + 1]))
	return out


## is it on one of them, or nearer than `by` to its edge?
static func on_path(x: float, z: float, by := 0.0) -> bool:
	for j in PATHS.size():
		var l := path_line(j)
		for i in l.size() - 1:
			if Geometry2D.get_closest_point_to_segment(v2(x, z), l[i], l[i + 1]).distance_to(v2(x, z)) < float(PATHS[j][1]) + by:
				return true
	return false
static var _sills := {}      # a house's mesh -> its front doors, in its own metres
static var _sill: Array = []


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## is it within a few streets of the road to the steps?
static func near(x: float, z: float, r := 104.0) -> bool:
	return Geometry2D.get_closest_point_to_segment(v2(x, z), v2(0, -96), v2(0, -330)).distance_to(v2(x, z)) < r


static func _r(c: int, p := -1) -> String:
	return "r%d" % c if p < 0 else "r%d.%d" % [c, p]


## what a ward paints with: mostly the first, then the others
static func ward(x: float, z: float) -> Array:
	if z < -372.0:
		return [BLUE, SKY, WHITE, BLUE, COBALT]      # the harbour
	if z < -258.0:
		return [ORANGE, COCH, ORPI, TURQ, VIOLET, OCHRE] if x < 0.0 else [ORPI, COCH, ORANGE, BLUE, ROSE, PIST]      # the bazaar: as its trades please
	if absf(x) < 420.0 and z < -236.0:
		return [TURQ, TURQ, PIST, WHITE, TURQ]
	if absf(x) < 420.0 and z < -210.0:
		return [ORPI, OCHRE, ORPI, WHITE, PEACH]
	if absf(x) < 420.0 and z < -180.0:
		return [ROSE, COCH, ROSE, WHITE, PEACH]
	if absf(x) < 240.0 and z < -84.0:
		return [BLUE, BLUE, SKY, WHITE, COBALT]
	if absf(x) < 240.0 and z < -52.0:
		return [WHITE, WHITE, SKY, WHITE, PEACH]
	if absf(x) < 240.0 and z < 0.0:
		return [MADDER, ORANGE, MADDER, WHITE, OCHRE]
	if z > 246.0 and absf(x) < 450.0:      # the great grid behind the citadel: every block its own
		var q: Array = [[OCHRE, ORPI, WHITE], [ROSE, PEACH, WHITE], [BLUE, SKY, WHITE], [PIST, LEAF, WHITE], [ORANGE, MADDER, WHITE], [TURQ, SKY, WHITE], [COCH, VIOLET, WHITE], [WHITE, WHITE, SKY]]
		return q[posmod(floori((x + 420.0) / 131.0) * 3 + floori((z - 252.0) / 93.0) * 5, q.size())]
	if x < 0.0:
		return [[PEACH, ORANGE, WHITE, EARTH], [VIOLET, ROSE, WHITE, SKY], [ORPI, OCHRE, WHITE, EARTH]][posmod(floori(z / 150.0), 3)]
	return [[LEAF, PIST, WHITE, ORPI], [OCHRE, ORPI, WHITE, EARTH], [SKY, TURQ, WHITE, PIST]][posmod(floori(z / 150.0), 3)]


## what flowers in a ward's gardens
static func blossom(x: float, z: float) -> Array:
	if z < -258.0:
		return ["wisteria", "ginkgo", "flame", "cherry", "pagfir", "haze"]
	if z < 0.0:
		return ["shangri", "parrotia", "wisteria", "ginkgo", "cypress.t", "maple", "cherry", "cypress"]
	return ["cherry", "ginkgo", "parrotia", "haze", "cedar.s", "flame", "cypress", "wisteria"]


static func build(z: Node3D) -> Dictionary:
	var k: Cd = z.k
	var d: Dictionary = Place.trim(JSON.parse_string(FileAccess.get_file_as_string(DATA)))      # (without what stood where the citadel stands)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var n := 0
	var g := 0
	var put := {}      # mesh -> [[Transform3D, Color], ...]
	var roofs: Array = []
	doors.clear()
	stand.clear()
	var lay := func(nm: String, xf: Transform3D, c: Color) -> void:
		if not put.has(nm):
			put[nm] = []
		(put[nm] as Array).append([xf, c])
	for l: Dictionary in d["lots"]:
		var x: float = l["x"]
		var zz: float = float(l["z"]) - 404.0
		if v2(x, zz - 122.0).length() > REACH:
			continue
		var y := Ground.town(x, zz)
		if y < Ground.LAKE + 1.0:
			continue
		if bool(l.get("garden", false)):
			if rng.randf() < 0.62 and v2(x, zz - 122.0).length() < 620.0 and not Quarters.over(x, zz, 2.5):
				var trees := blossom(x, zz)
				for _try_t in 4:
					var tx := x + rng.randf_range(-3.0, 3.0)
					var tzz := zz + rng.randf_range(-3.0, 3.0)
					if not on_alph(tx, tzz, 2.8) and not on_way(tx, tzz) and not on_path(tx, tzz, 0.8):
						z.grow().put(trees[rng.randi() % trees.size()], Vector3(tx, Ground.town(tx, tzz) - 0.1, tzz), INF, rng.randf_range(0.6, 0.95))
						g += 1
						break
			continue
		var w: float = l["w"]
		var dd: float = l["d"]
		var h: float = l["h"]
		var at := Vector3(x, y - 0.4, zz)
		var turn := Basis(Vector3.UP, float(l["ry"]))
		var kind := str(l["kind"])
		var falls := _falls(at, turn, w, dd)
		if v2(x, zz).length() < 260.0:
			k.push(Transform3D(turn, Vector3(x, y, zz)))
			k.sol_box(-w * 0.5, -falls.x - 1.0, -dd * 0.5, w * 0.5, h, dd * 0.5)
			k.pop()
		n += 1
		if near(x, zz, 130.0):
			stand.append([v2(x, zz), v2(w, dd) * 0.5, float(l["ry"])])
		if kind != "house" and minf(w, dd) > 11.0:
			var nm := "great_%s_%d_%d_%d" % [kind, int(w), int(dd), int(h)]
			if not _meshes.has(nm):
				_meshes[nm] = _great(kind, w, dd, h, rng)
			lay.call(nm, Transform3D(turn, at), Color(0, 0, 0, rng.randf()))
			continue
		var best := 0
		var err := 1e9
		for i in SIZES.size():
			var s: Array = SIZES[i]
			var e := absf(log(w / s[0])) + absf(log(dd / s[1])) + absf(log(h / s[2]))
			if e < err:
				err = e
				best = i
		var q: Array = SIZES[best]
		var paints := ward(x, zz)
		var body: int = paints[rng.randi() % paints.size()] if rng.randf() < 0.86 else [WHITE, OCHRE, BLUE, ROSE, TURQ, ORANGE, PIST][rng.randi() % 7]
		if kind == "military":
			body = [SLATE, EARTH][rng.randi() % 2]
		var dress: Array = DRESS.get(body, DRESS[WHITE])
		var c: Array = dress[rng.randi() % dress.size()]
		var shows := zz < -258.0 and rng.randf() < 0.30 or l.has("mural") or rng.randf() < 0.06
		var pic := 1 + rng.randi() % 3 if shows and body != SLATE else 0
		# (it stands on its own foot, down to the hill on every side; and it turns its face down the hill)
		var tall_: float = h / float(q[2])
		var deep := 0
		while deep < 3 and float(DEEP[deep]) * tall_ < falls.x + 0.7:
			deep += 1
		if int(falls.y) == 0 and deep > 0:
			turn = turn * Basis(Vector3.UP, PI)
		var nm := "house_%d_%d_%d" % [best, rng.randi() % KINDS, deep]
		if not _meshes.has(nm):
			_sill = []
			_meshes[nm] = _house(best, int(nm.get_slice("_", 2)), deep)
			_sills[nm] = _sill
		if near(x, zz):
			for s: Array in _sills[nm]:
				var o := at + turn * ((s[0] as Vector3) * Vector3(w / float(q[0]), 1.0, dd / float(q[1])))
				var g0 := Andenes.top(o.x, o.z)
				if absf(o.y - g0) < 0.8:
					doors.append([Vector3(o.x, g0, o.z), turn * (s[1] as Vector3), 3])
		var paint := Color(body + 32 * int(c[0]), int(c[1]) + 32 * int(c[2]), int(c[3]) + 32 * pic, rng.randf())
		var h_u := fposmod(absf(sin(x * 12.9898 + zz * 78.233) * 43758.5453), 1.0)
		var h_r := fposmod(absf(sin(x * 39.346 + zz * 11.135) * 24634.6345), 1.0)
		var h_vis: float = h * (0.86 + 0.30 * h_u + (0.14 if str(l.get("wealth", "")) == "rich" and h_r < 0.35 else 0.0))
		if deep > 0:
			h_vis = maxf(h, h_vis)
		lay.call(nm, Transform3D(turn * Basis.from_scale(Vector3(w / q[0], h_vis / q[2], dd / q[1])), at), paint)
		if deep > 0 and int(falls.y) % 2 == 0:      # down there is where one goes in: a door onto the lane below
			var ox := rng.randf_range(-0.24, 0.24) * w
			var sill := at + turn * Vector3(ox, 0, dd * 0.5 + 0.4)
			var down := at.y - Andenes.top(sill.x, sill.z)
			if down > 2.75:
				var kind_ := rng.randi() % 3
				if not _meshes.has("below_%d" % kind_):
					_meshes["below_%d" % kind_] = _below(kind_)
				lay.call("below_%d" % kind_, Transform3D(turn * Basis(Vector3.RIGHT, -atan(LEAN)), at + turn * Vector3(ox, -down, dd * 0.5 + LEAN * down)), paint)
				if near(x, zz):
					doors.append([at + turn * Vector3(ox, -down, dd * 0.5 + LEAN * down), turn * Vector3.BACK, kind_])
				if v2(x, zz).length() < 200.0:      # and beside it whatever has seeded itself, or been given water
					for j in rng.randi_range(1, 3):
						var gx := clampf(ox + (2.6 + 1.7 * j) * (1.0 if rng.randf() < 0.5 else -1.0), -w * 0.46, w * 0.46)
						if absf(gx - ox) < 2.2:
							continue
						var pl := at + turn * Vector3(gx, -down - 0.05, dd * 0.5 + LEAN * down + 0.45)
						if on_alph(pl.x, pl.z, 2.6):
							continue
						var sh: String = ["sh.fig", "sh.gloss", "sh.cloud"][rng.randi() % 3]
						z.grow().pressed(sh, pl, v2((turn * Vector3.BACK).x, (turn * Vector3.BACK).z), rng.randf_range(0.7, 1.15), 0.62, 0.02)
						if rng.randf() < 0.5:
							z.grow().pressed("bl." + ["mg", "or", "vi", "wh", "pk", "go"][rng.randi() % 6], pl + Vector3(0, 0.05, 0), v2((turn * Vector3.BACK).x, (turn * Vector3.BACK).z), 1.0, 0.62, 0.02)
		roofs.append([Vector3(x, y - 0.4 + h_vis, zz), l["ry"], w, dd])
		if str(l.get("wealth", "")) == "rich" and rng.randf() < 0.34 and w > 9.0 and dd > 9.0:      # (whoever can, puts a kiosk on it)
			var s := rng.randf_range(1.15, 1.75)
			var o := turn * Vector3((w * 0.5 - 2.1 - s) * (1.0 if rng.randf() < 0.5 else -1.0) * 0.86, h_vis - 0.35, (dd * 0.5 - 2.1 - s) * (1.0 if rng.randf() < 0.5 else -1.0) * 0.86)
			if not _meshes.has("kiosk"):
				_meshes["kiosk"] = _kiosk()
			lay.call("kiosk", Transform3D(turn * Basis.from_scale(Vector3.ONE * s), at + o), Color([TURQ, COBALT, MALA, TURQ, ORPI, WHITE][rng.randi() % 6] + 32 * MADDER, WHITE + 32 * CINNA, [CINNA, TURQ, MALA][rng.randi() % 3], rng.randf()))
	# prayer flags from roof to roof across the lanes
	_meshes["flags"] = _flags()
	var strung := 0
	for i in roofs.size():
		if strung > 260 or rng.randf() > 0.42:
			continue
		var a: Vector3 = roofs[i][0]
		for j in range(i + 1, mini(i + 60, roofs.size())):
			var b: Vector3 = roofs[j][0]
			var L := v2(a.x - b.x, a.z - b.z).length()
			if L > 19.0 and L < 40.0 and absf(a.y - b.y) < 7.0:
				var u := (b - a).normalized()
				var side := u.cross(Vector3.UP).normalized()
				lay.call("flags", Transform3D(Basis(u * (L / 20.0), Vector3.UP, side), a + Vector3(0, 1.5, 0)), Color(0, 0, 0, rng.randf()))
				strung += 1
				break
	_draw(z, put)
	_smoke(z, roofs)
	for q: Dictionary in d["ways"]:
		if str(q["cls"]) != "avenue":
			_way(k, q)
	for j in _avenues().size():
		_avenue(k, j)
	_hub(z, k)
	return {"houses": n, "trees": g}


## wisps of hearth smoke rising from scattered roofs across the town (seen from the lake and upper terraces)
static func _smoke(z: Node3D, roofs: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9411
	var at: Array = []
	for r: Array in roofs:
		var p: Vector3 = r[0]
		if p.z > -115.0 or absf(p.x) > 460.0:
			continue
		if rng.randf() < 0.055 and at.size() < 56:
			var w: float = r[2]
			var dd: float = r[3]
			var off := Basis(Vector3.UP, float(r[1])) * Vector3(rng.randf_range(-0.28, 0.28) * w, 0.15, rng.randf_range(-0.28, 0.28) * dd)
			at.append([p + off, rng.randf_range(0.75, 1.45), rng.randf()])
	if at.is_empty():
		return
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	const H := 17.0
	const SEG := 8
	for pl in 3:
		var ang := PI * pl / 3.0
		var ca := cos(ang)
		var sa := sin(ang)
		var nrm := Vector3(-sa, 0.0, ca)
		var base := V.size()
		for j in SEG + 1:
			var t := float(j) / SEG
			var hw := lerpf(0.38, 3.2, pow(t, 0.78))
			var dx := 4.4 * t * t + 0.55 * sin(t * PI * 1.6)
			var dz := -2.2 * t * t
			var y := H * t
			for s: float in [-1.0, 1.0]:
				V.append(Vector3(dx + s * hw * ca, y, dz + s * hw * sa))
				N.append(nrm)
				U.append(Vector2(s * 0.5, t))
		for j in SEG:
			var a := base + j * 2
			I.append_array(PackedInt32Array([a, a + 1, a + 3, a, a + 3, a + 2]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_INDEX] = I
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = me
	mm.instance_count = at.size()
	for i in at.size():
		var q: Array = at[i]
		var sc: float = q[1]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sc, sc, sc)), q[0]))
		mm.set_instance_custom_data(i, Color(0, 0, 0, float(q[2])))
	var mat := ShaderMaterial.new()
	mat.shader = PLUME
	var mi := MultiMeshInstance3D.new()
	mi.name = "TownSmoke"
	mi.multimesh = mm
	mi.material_override = mat
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 1600.0
	z.add_child(mi)


## (how far the hill falls away under a house's floor, on which of its sides: 0 behind, 1 its right, 2 before, 3 its left)
static func _falls(at: Vector3, turn: Basis, w: float, d: float) -> Vector2:
	var worst := 0.0
	var side := 2
	var least := INF
	for s in 4:
		var sum := 0.0
		for j in 5:
			var u := (j - 2.0) * 0.25
			var p := at + turn * (Vector3(u * w, 0, (0.5 * d + 0.3) * (-1.0 if s == 0 else 1.0)) if s % 2 == 0 else Vector3((0.5 * w + 0.3) * (1.0 if s == 1 else -1.0), 0, u * d))
			var g := Andenes.top(p.x, p.z)
			sum += g / 5.0
			worst = maxf(worst, at.y - g)
		if sum < least:
			least = sum
			side = s
	return v2(worst, side)


static var _meshes := {}
static func _draw(z: Node3D, put: Dictionary) -> void:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var mats: Object = z.mats
	m.set_shader_parameter("alb", mats.call("tex", "plaster.limewash.red", "albedo"))
	m.set_shader_parameter("nrm", mats.call("tex", "plaster.limewash.red", "normal"))
	m.set_shader_parameter("stone", mats.call("tex", "rock.basalt.polygonal", "albedo"))
	var a: Color = mats.call("avg", "plaster.limewash.red")
	m.set_shader_parameter("mean_l", maxf(0.05, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
	(mats.get("eves") as Array).append([m, 1.5, 0.03, false])
	(mats.get("dusks") as Array).append(m)
	for nm: String in put:
		var by := {}
		for q: Array in put[nm]:
			var p := (q[0] as Transform3D).origin
			var c := Vector2i(floori(p.x / TILE), floori(p.z / TILE))
			if not by.has(c):
				by[c] = []
			(by[c] as Array).append(q)
		for c: Vector2i in by:
			var all: Array = by[c]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = _meshes[nm]
			mm.instance_count = all.size()
			for i in all.size():
				mm.set_instance_transform(i, all[i][0])
				mm.set_instance_custom_data(i, all[i][1])
			var mi := MultiMeshInstance3D.new()
			mi.name = "Town_%s_%d_%d" % [nm, c.x, c.y]
			mi.multimesh = mm
			mi.material_override = m
			mi.layers = z.call("layers")
			mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if nm == "flags" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			z.add_child(mi)


## everything drawn into a kit under the names of `_r`, as one mesh that knows what is what
static func _fuse(q: Cd) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var T := PackedFloat32Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	for key: String in q.bufs:
		var b: Variant = q.bufs[key]
		var s := key.substr(1).split(".")
		var c := Color((int(s[0]) * 12 + 5) / 255.0, ((int(s[1]) + 1) * 12 + 5) / 255.0 if s.size() > 1 else 0.0, 0.0)
		var base := V.size()
		V.append_array(b.v)
		N.append_array(b.n)
		T.append_array(b.t)
		U.append_array(b.u)
		for j in (b.v as PackedVector3Array).size():
			C.append(c)
		for j: int in b.i:
			I.append(base + j)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TANGENT] = T
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return me


## where people live: cells of eight metres, 0 to 1
const CELL := 8.0
static var _cov := {}
static var _green := {}      # the public gardens' cells
static func cover() -> Dictionary:
	if not _cov.is_empty():
		return _cov
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for l: Dictionary in d["lots"]:
		var x: float = l["x"]
		var zz: float = float(l["z"]) - 404.0
		var green := bool(l.get("garden", false))
		var r := maxf(float(l["w"]), float(l["d"])) * 0.5 + (0.5 if green else 3.0)
		for i in range(floori((x - r) / CELL), floori((x + r) / CELL) + 1):
			for j in range(floori((zz - r) / CELL), floori((zz + r) / CELL) + 1):
				(_green if green else _cov)[Vector2i(i, j)] = 1.0
	return _cov


static func lived(c: Dictionary, x: float, z: float) -> float:
	var u := x / CELL - 0.5
	var v := z / CELL - 0.5
	var i := floori(u)
	var j := floori(v)
	var a := lerpf(float(c.get(Vector2i(i, j), 0.0)), float(c.get(Vector2i(i + 1, j), 0.0)), u - i)
	var b := lerpf(float(c.get(Vector2i(i, j + 1), 0.0)), float(c.get(Vector2i(i + 1, j + 1), 0.0)), u - i)
	return lerpf(a, b, v - j)


## the public gardens, planted in beds (0 to 1), kept clear of the River Alph's channel
static func green(x: float, z: float) -> float:
	cover()
	var g := lived(_green, x, z)
	if g <= 0.001:
		return 0.0
	var am := alph_margin(x, z)
	if am < 7.5:
		g *= clampf((am - 3.5) / 4.0, 0.0, 1.0)
	return g


## how far it is to the next house, in metres, as the crow hops from cell to cell (up to 400)
static var _far := PackedFloat32Array()
const FN := 256
static func away(x: float, z: float) -> float:
	if _far.is_empty():
		var c := cover()
		var a := PackedFloat32Array()
		a.resize(FN * FN)
		a.fill(400.0)
		for q: Vector2i in c:
			var i := q.x + FN / 2
			var j := q.y + FN / 2 - 15
			if i >= 0 and i < FN and j >= 0 and j < FN:
				a[j * FN + i] = 0.0
		for pass_ in 2:
			for s in FN * FN:
				var at := s if pass_ == 0 else FN * FN - 1 - s
				var i := at % FN
				var j := at / FN
				var g := -1 if pass_ == 0 else 1
				var m := a[at]
				if i + g >= 0 and i + g < FN:
					m = minf(m, a[at + g] + CELL)
				if j + g >= 0 and j + g < FN:
					m = minf(m, a[at + g * FN] + CELL)
					if i + g >= 0 and i + g < FN:
						m = minf(m, a[at + g * FN + g] + CELL * 1.41)
					if i - g >= 0 and i - g < FN:
						m = minf(m, a[at + g * FN - g] + CELL * 1.41)
				a[at] = m
		_far = a
	var i := floori(x / CELL) + FN / 2
	var j := floori(z / CELL) + FN / 2 - 15
	return _far[j * FN + i] if i >= 0 and i < FN and j >= 0 and j < FN else 400.0


## whether a street runs there
static var _ways := {}
## does it lie on one of the paved roads, `by` metres beyond its edge counted in?
static func on_avenue(x: float, z: float, by := 0.0) -> bool:
	for q: Array in _avenues():
		var l: PackedVector2Array = q[0]
		for i in l.size() - 1:
			if Geometry2D.get_closest_point_to_segment(v2(x, z), l[i], l[i + 1]).distance_to(v2(x, z)) < float(q[1]) + by:
				return true
	return false


static func on_way(x: float, z: float) -> bool:
	if _ways.is_empty():
		for q: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(DATA)) as Dictionary)["ways"]:
			var last := Vector2.INF
			for p: Array in q["pts"]:
				var c := v2(p[0], float(p[1]) - 404.0)
				if last.is_finite():
					for i in ceili(last.distance_to(c) / 2.0) + 1:
						var o := last.move_toward(c, 2.0 * i)
						for a in [-1, 0, 1]:
							for b in [-1, 0, 1]:
								_ways[Vector2i(floori(o.x / 3.0) + a, floori(o.y / 3.0) + b)] = true
				last = c
		for i in int(EAST.x / 2.0) + 1:      # (and what has been put in, above)
			for a in [-1, 0, 1]:
				for b in [-1, 0, 1]:
					_ways[Vector2i(floori(2.0 * i / 3.0) + a, floori(EAST.y / 3.0) + b)] = true
	return _ways.has(Vector2i(floori(x / 3.0), floori(z / 3.0)))


## one of the town's houses: blind and battered below, slits above that, then windows that grow from storey to storey, and at the top a painted gallery on the side that has the
## sun; a room or two on the roof, and what is drying there. The third kind has a shop, and an awning over it
static func _house(i: int, v: int, deep := 0) -> ArrayMesh:
	var q: Array = SIZES[i]
	var w: float = q[0]
	var d: float = q[1]
	var h: float = q[2]
	var p := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31 * i + v
	var lean := LEAN
	_box(p, rng, Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5), 0.0, h, lean, true, v == 2, deep)
	_foot(p, rng, Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5), lean, v, deep)
	var t := Cd.inset(Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5), lean * h)
	var room := Rect2()
	if w > 11.0 and h > 7.0:      # what they built on the roof when the second son married
		var a := t[v % 2 * 2]
		var c := a + (Vector2.ZERO - a) * 0.12
		var e := v2(-signf(a.x) * w * rng.randf_range(0.30, 0.44), -signf(a.y) * d * rng.randf_range(0.34, 0.60))
		room = Rect2(c, e).abs()
		_box(p, rng, Cd.rect2(room.position.x, room.position.y, room.end.x, room.end.y), h - 0.4, h + rng.randf_range(2.5, 3.3), 0.03, false, false)
	var top := h - 0.33
	for j in 9:      # maize, chillies, apricots, a dyer's wool
		var c := v2(rng.randf_range(-0.40, 0.40) * w, rng.randf_range(-0.40, 0.40) * d)
		var s := v2(rng.randf_range(0.7, 1.5), rng.randf_range(0.5, 1.1))
		if room.grow(1.6).has_point(c) or absf(c.x) + s.x > w * 0.5 - lean * h - 0.3 or absf(c.y) + s.y > d * 0.5 - lean * h - 0.3:
			continue
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)), Vector3(c.x, top + 0.03 + 0.004 * j, c.y)))
		p.flat(_r(DRY, [CINNA, ORPI, ORANGE, COCH, MADDER, LEAF, VIOLET, OCHRE][rng.randi() % 8]), Cd.rect2(-s.x, -s.y, s.x, s.y), 0.0)
		p.pop()
	if w > 7.0:      # the washing, or yesterday's dyeing
		var z0 := rng.randf_range(-0.30, 0.30) * d
		var x0 := -w * 0.5 + lean * h + 0.9
		var x1 := w * 0.5 - lean * h - 0.9
		p.tube(_r(WOOD), PackedVector3Array([Vector3(x0, top, z0), Vector3(x0, top + 2.3, z0)]), 0.05, 4)
		p.tube(_r(WOOD), PackedVector3Array([Vector3(x1, top, z0), Vector3(x1, top + 2.3, z0)]), 0.05, 4)
		var x := x0 + 0.3
		while x < x1 - 1.4:
			var s := rng.randf_range(0.8, 1.7)
			if not room.grow(0.8).has_point(v2(x + s * 0.5, z0)) and rng.randf() < 0.8:
				var key := _r(CLOTH, [WHITE, COCH, WHITE, PEACH, WHITE, ORPI, WHITE, SKY, COBALT, WHITE, MADDER, EARTH][rng.randi() % 12])
				var low := top + rng.randf_range(0.35, 0.9)
				for n: float in [-1.0, 1.0]:
					p.quad(key, Vector3(x, low, z0 + 0.12 * n), Vector3(x + s, low, z0 + 0.12 * n), Vector3(x + s, top + 2.25, z0), Vector3(x, top + 2.25, z0), Vector3(0, 0.05, n))
			x += s + 0.15
	for j in 2:      # poles, each with its five colours
		var u := t[j * 2 + 1]
		var f := Vector3(u.x * 0.94, h - 0.3, u.y * 0.94)
		p.tube(_r(WOOD), PackedVector3Array([f, f + Vector3(0, 3.0, 0)]), 0.045, 4)
		for e in 5:
			var y := 2.95 - 0.44 * e
			for n: float in [-1.0, 1.0]:
				p.quad(_r(CLOTH, [BLUE, WHITE, CINNA, MALA, ORPI][e]), f + Vector3(0, y - 0.42, 0), f + Vector3(0.52, y - 0.46, 0.1), f + Vector3(0.50, y - 0.05, 0.06), f + Vector3(0, y, 0), Vector3(0, 0, n))
	return _fuse(p)


## WHAT A HOUSE STANDS ON: stone, as deep as the hill makes it, wider at every metre down, the joists of the lowest floor sticking out over it, slits and then small windows
## for whatever is kept there (the donkey, the wood, a loom, a lodger). The second kind limes the upper half of it like the rest; the third has two buttresses
static func _foot(p: Cd, rng: RandomNumberGenerator, c: PackedVector2Array, lean: float, v: int, deep: int) -> void:
	var D: float = DEEP[deep]
	var limed := v == 1 and deep > 1
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, 0.0, lean))
		var row := func(key: String, ya: float, yb: float, zz: float) -> void:
			p.plate(key, PackedVector2Array([v2(lean * ya - zz, ya), v2(L - lean * ya + zz, ya), v2(L - lean * yb + zz, yb), v2(lean * yb - zz, yb)]), zz)
		row.call(_r(FOOT), -D, -3.05 if limed else 0.02, 0.05)
		if limed:
			row.call(_r(BODY), -3.05, 0.02, 0.02)
			p.bx(_r(BAND), 0.17, -3.16, -0.05, L - 0.17 + 0.34, -2.98, 0.10, 0.0, "n")
		if deep == 0:
			p.pop()
			continue
		if e == 2:
			var n := maxi(3, int(L / 0.82))
			for j in n:      # (the joists)
				var x := (j + 0.5) * L / n
				p.bx(_r(WOOD, SLATE), x - 0.065, -0.30, 0.0, x + 0.065, -0.14, 0.30, 0.0, "n")
			if v == 2 and deep > 1:
				for s: float in [0.16, 0.84]:
					var x := L * s
					p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, -0.8, 0.0)))
					p.bx(_r(FOOT), x - 0.62, 0.8 - D, -0.8, x + 0.62, 0.0, 0.22, 0.0, "nb")
					p.pop()
		var rows: Array = [] if deep < 2 else [-2.42] if deep == 2 else [-2.42, -5.65]
		for y: float in rows:
			var n := maxi(1, int((L - 2.0) / 3.5))
			for j in n:
				if rng.randf() < (0.16 if e == 2 else 0.42) or e == 0:
					continue
				var x := L * 0.5 + (j - (n - 1) * 0.5) * (L - 2.6) / n + rng.randf_range(-0.2, 0.2)
				if e % 2 == 1 and (x < L * 0.55 if e == 1 else x > L * 0.45):      # (at the sides only where it stands clear of the hill)
					continue
				var hw := 0.30 if y > -4.0 else 0.20
				var hh := 1.05 if y > -4.0 else 0.80
				p.plate(_r(ROUND), PackedVector2Array([v2(x - hw - 0.22, y - 0.16), v2(x + hw + 0.22, y - 0.16), v2(x + hw + 0.14, y + hh + 0.18), v2(x - hw - 0.14, y + hh + 0.18)]), 0.075)
				p.plate(_r(LIT) if rng.randf() < 0.35 else _r(GLASS), PackedVector2Array([v2(x - hw, y), v2(x + hw, y), v2(x + hw * 0.92, y + hh), v2(x - hw * 0.92, y + hh)]), 0.090)
		p.pop()


## an awning over what is open to the street: one cloth from the wall to its front edge, held out by struts and hanging through between them, with a flap that nobody cut straight.
## What it is made of each house has settled for itself (the shader: 16)
static func _awning(p: Cd, u0: float, u1: float, y: float, drop: float, out: float, rng: RandomNumberGenerator) -> void:
	var bays := maxi(1, roundi((u1 - u0) / 2.1))
	var n := bays * 5
	var rows: Array = []
	for i in 6:
		var row := PackedVector3Array()
		var v := minf(i / 4.0, 1.0)
		for j in n + 1:
			var u := float(j) / n
			var at := Vector3(lerpf(u0, u1, u), y - drop * v - 0.10 * sin(PI * fmod(u * bays, 1.0)) * v - 0.06 * sin(PI * v), lerpf(0.06, out, v))
			if i == 5:
				at += Vector3(0, -0.19 - 0.08 * rng.randf(), 0.012)
			row.append(at)
		rows.append(row)
	p.sheet(_r(AWN), rows, false, -1.0, true)
	for j in bays + 1:
		var x := lerpf(u0 + 0.05, u1 - 0.05, float(j) / bays)
		p.tube(_r(WOOD), PackedVector3Array([Vector3(x, y - drop - 0.92, 0.02), Vector3(x, y - drop - 0.03, out - 0.03)]), 0.025, 5)


## a door onto the lane below, its sill on the ground: 0 an arch wide enough for a loaded donkey, 1 a shop with its shutter let down for a counter, 2 a small door with a bench
static func _below(kind: int) -> ArrayMesh:
	var p := Cd.new()
	var frame := func(w: float, h: float, by: float) -> void:
		p.plate(_r(ROUND), Cd.moved(Cd.outline("persian" if kind == 0 else "flat", w + by * 2.0, h + by, 9), v2(0, -0.05)), 0.10)
	match kind:
		0:
			frame.call(2.1, 2.45, 0.30)
			p.plate(_r(DOOR), Cd.outline("persian", 2.1, 2.45, 9), 0.125)
			p.bx(_r(WOOD), -0.035, 0.0, 0.10, 0.035, 2.3, 0.165, 0.0, "n")
			for y: float in [0.55, 1.45]:
				p.bx(_r(WOOD), -1.0, y, 0.10, 1.0, y + 0.10, 0.150, 0.0, "n")
			p.bx(_r(FOOT), -1.5, -0.6, 0.0, 1.5, 0.10, 0.62, 0.0, "nb")
		1:
			frame.call(3.6, 2.1, 0.22)
			p.plate(_r(GLASS), Cd.rect2(-1.8, 0.85, 1.8, 2.1), 0.120)
			p.plate(_r(WOOD), Cd.rect2(-1.8, 0.0, 1.8, 0.85), 0.125)
			p.bx(_r(WOOD), -1.7, 0.80, 0.0, 1.7, 0.88, 0.80, 0.0, "n")
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			# two rows of flat baskets, the hinder ones a step up, and in each a heap as steep as the stuff will lie
			p.bx(_r(WOOD), -1.7, 0.88, 0.12, 1.7, 1.00, 0.36, 0.0, "nb")
			for j in 11:
				var back := j >= 6
				var at := v2((j - 2.5) * 0.56, 0.60) if not back else v2((j - 8.0) * 0.62, 0.235)
				at += v2(rng.randf_range(-0.035, 0.035), rng.randf_range(-0.02, 0.02))
				var y := 1.0 if back else 0.88
				var r := rng.randf_range(0.150, 0.185) if not back else rng.randf_range(0.118, 0.135)
				var up := rng.randf_range(0.055, 0.115)
				p.lathe_at(_r(DRY, EARTH), at, PackedVector2Array([v2(r * 0.80, y), v2(r, y + 0.085), v2(r + 0.014, y + 0.093), v2(r + 0.004, y + 0.100), v2(r - 0.012, y + 0.080)]), 9)
				p.lathe_at(_r(GOODS, j), at, PackedVector2Array([v2(r - 0.004, y + 0.074), v2(r * 0.72, y + 0.080 + up * 0.40), v2(r * 0.36, y + 0.080 + up * 0.82), v2(0.0, y + 0.080 + up)]), 9)
			_awning(p, -2.05, 2.05, 2.78, 0.50, 1.5, rng)
		_:
			frame.call(1.05, 2.05, 0.24)
			p.plate(_r(DOOR), Cd.rect2(-0.525, 0.0, 0.525, 2.05), 0.125)
			for y: float in [0.45, 1.60]:
				p.bx(_r(WOOD), -0.52, y, 0.10, 0.52, y + 0.09, 0.150, 0.0, "n")
			p.bx(_r(FOOT), -0.9, -0.6, 0.0, 0.9, 0.09, 0.45, 0.0, "nb")
			p.bx(_r(BODY), 1.0, -0.6, 0.0, 2.9, 0.44, 0.52, 0.0, "nb")
	return _fuse(p)


static func _box(p: Cd, rng: RandomNumberGenerator, c: PackedVector2Array, y0: float, h: float, lean: float, whole: bool, shop: bool, deep := 0) -> void:
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		var H := h - y0
		var fr := Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, y0, lean)
		p.push(fr)
		var row := func(key: String, ya: float, yb: float, zz: float, cap_top := false) -> void:
			var ext := zz if zz > 0.002 else 0.0
			var xa0 := lean * ya - ext
			var xa1 := L - lean * ya + ext
			var xb0 := lean * yb - ext
			var xb1 := L - lean * yb + ext
			p.plate(key, PackedVector2Array([v2(xa0, ya), v2(xa1, ya), v2(xb1, yb), v2(xb0, yb)]), zz)
			if zz > 0.002:
				var z_in := -0.04
				if ya > 0.01:
					p.quad(key, Vector3(xa0, ya, zz), Vector3(xa1, ya, zz), Vector3(L - lean * ya, ya, z_in), Vector3(lean * ya, ya, z_in), Vector3.DOWN)
				p.quad(key, Vector3(xb0, yb, zz), Vector3(xb1, yb, zz), Vector3(L - lean * yb, yb, z_in), Vector3(lean * yb, yb, z_in), Vector3.UP)
				if cap_top:
					var y_dk := maxf(0.0, yb - 0.42)
					p.quad(key, Vector3(lean * y_dk, y_dk, z_in), Vector3(L - lean * y_dk, y_dk, z_in), Vector3(L - lean * yb, yb, z_in), Vector3(lean * yb, yb, z_in), Vector3.FORWARD)
		if whole:
			row.call(_r(FOOT), 0.0, 1.1, 0.05)
		row.call(_r(BODY), 1.1 if whole else 0.0, H - 1.15, 0.0)
		row.call(_r(BAND), H - 1.15, H - 0.25, 0.04)
		row.call(_r(EAVE), H - 0.25, H, 0.14, true)
		var storeys := maxi(1, int((H - 1.4) / 2.95))
		for s in storeys:
			var y := (1.75 if whole else 0.7) + 2.95 * s
			var up := float(s + 1) / storeys if storeys > 1 else 1.0
			if s == 0 and whole and storeys > 1 and not (deep > 0 and e == 2):      # (a door as high as a house over the lane would be a trap)
				if e % 2 == 0:
					var x := L * 0.5 + rng.randf_range(-0.16, 0.16) * L
					var out := fr.basis * Vector3.BACK
					_sill.append([fr * Vector3(x, 0.3, 0.1), Vector3(out.x, 0.0, out.z).normalized()])
					p.plate(_r(ROUND), PackedVector2Array([v2(x - 0.98, 0.3), v2(x + 0.98, 0.3), v2(x + 0.80, 3.0), v2(x - 0.80, 3.0)]), 0.07)
					p.plate(_r(DOOR), PackedVector2Array([v2(x - 0.66, 0.3), v2(x + 0.66, 0.3), v2(x + 0.57, 2.65), v2(x - 0.57, 2.65)]), 0.09)
					p.bx(_r(WOOD), x - 0.022, 0.3, 0.05, x + 0.022, 2.64, 0.125, 0.0, "nb")      # two leaves, a bar across each at the hinges, a lintel, a strip of pleated cloth under the eave, a step
					for y1: float in [0.62, 2.06]:
						p.bx(_r(WOOD), x - 0.62, y1, 0.05, x + 0.62, y1 + 0.11, 0.122, 0.0, "n")
					p.bx(_r(WOOD), x - 0.94, 2.64, 0.0, x + 0.94, 2.80, 0.17, 0.0, "n")
					p.bx(_r(VAL), x - 0.98, 2.80, 0.0, x + 0.98, 3.06, 0.13, 0.0, "n")
					p.bx(_r(BAND), x - 1.06, 3.06, 0.0, x + 1.06, 3.15, 0.30, 0.0, "n")
					p.bx(_r(FOOT), x - 1.02, -0.5, 0.0, x + 1.02, 0.30, 0.34, 0.0, "nb")
					p.bx(_r(FOOT), x - 1.18, -0.5, 0.0, x + 1.18, 0.15, 0.66, 0.0, "nb")
					if shop:      # open to the street from end to end, and an awning over it
						for s2: float in [-1.0, 1.0]:
							var x0 := x + 1.3 if s2 > 0.0 else 1.0
							var x1 := L - 1.0 if s2 > 0.0 else x - 1.3
							if x1 - x0 < 1.6:
								continue
							p.plate(_r(GLASS), Cd.rect2(x0, 1.0, x1, 2.7), 0.06)
							_awning(p, x0 - 0.15, x1 + 0.15, 3.15, 0.72, 1.55, rng)
				continue
			if s == storeys - 1 and whole and e % 2 == 0 and L > 9.0 and storeys > 1:      # the gallery
				var g := L * rng.randf_range(0.20, 0.30)
				p.bx(_r(WOOD), L * 0.5 - g, y - 0.35, 0.0, L * 0.5 + g, y + 2.05, 0.62, 0.0, "n")
				p.bx(_r(DOOR), L * 0.5 - g - 0.22, y + 2.05, 0.0, L * 0.5 + g + 0.22, y + 2.22, 0.86, 0.0, "n")
				p.bx(_r(BAND), L * 0.5 - g - 0.05, y - 0.55, 0.0, L * 0.5 + g + 0.05, y - 0.35, 0.68, 0.0, "n")
				var m := maxi(2, int(g * 2.0 / 1.05))
				for j in m:
					var x := L * 0.5 - g + g * 2.0 * (j + 0.5) / m
					p.plate(_r(ROUND), Cd.rect2(x - 0.43, y + 0.36, x + 0.43, y + 1.84), 0.625)
					p.plate(_r(LIT) if rng.randf() < 0.45 else _r(GLASS), Cd.rect2(x - 0.34, y + 0.45, x + 0.34, y + 1.75), 0.632)
				continue
			var hw := lerpf(0.24, 0.50, up)
			var hh := lerpf(0.9, 1.60, up)
			var n := maxi(1, int((L - 1.6) / lerpf(3.7, 2.7, up)))
			for j in n:
				if rng.randf() < lerpf(0.34, 0.05, up) or y + hh + 0.5 > H - 1.10:
					continue
				var x := L * 0.5 + (j - (n - 1) * 0.5) * (L - 2.4) / n + rng.randf_range(-0.14, 0.14)
				p.plate(_r(ROUND), PackedVector2Array([v2(x - hw - 0.30, y), v2(x + hw + 0.30, y), v2(x + hw + 0.17, y + hh + 0.25), v2(x - hw - 0.17, y + hh + 0.25)]), 0.025)
				p.plate(_r(LIT) if rng.randf() < 0.3 else _r(GLASS), PackedVector2Array([v2(x - hw, y + 0.28), v2(x + hw, y + 0.28), v2(x + hw * 0.92, y + hh), v2(x - hw * 0.92, y + hh)]), 0.04)
				if up > 0.45:
					p.plate(_r(VAL), PackedVector2Array([v2(x - hw - 0.28, y + hh + 0.16), v2(x + hw + 0.28, y + hh + 0.16), v2(x + hw + 0.28, y + hh + 0.48), v2(x - hw - 0.28, y + hh + 0.48)]), 0.09)
		p.pop()
	p.flat(_r(ROOF), Cd.inset(c, lean * (h - y0)), h - 0.35)


## a ribbed dome in glazed tile with its gilt point, its foot at y: the shape they have here, narrow at the neck, wide a third of the way up
## a dome as they are built here: ribs as round as a melon's with a sharp furrow between one and the next, tiled in two glazes and white (shaders/cd_town.gdshader, 15).
## UV: which rib, and how far across it; and how far up, in radii
static func _dome(p: Cd, paint: int, c: Vector2, y: float, r: float, ribs := 14) -> void:
	const PROFILE := [[0.94, 0.0], [1.02, 0.14], [1.075, 0.32], [1.09, 0.52], [1.055, 0.74], [0.965, 0.96], [0.82, 1.16], [0.64, 1.34], [0.44, 1.50], [0.24, 1.63], [0.05, 1.74]]
	var key := _r(MELON) if paint < 0 else _r(MELON, paint)
	var up := PackedFloat32Array([0.0])
	for q in range(1, PROFILE.size()):
		up.append(up[-1] + v2(PROFILE[q][0], PROFILE[q][1]).distance_to(v2(PROFILE[q - 1][0], PROFILE[q - 1][1])))
	for j in ribs:
		var rows: Array = []
		for q: Array in PROFILE:
			var row := PackedVector3Array()
			for i in 5:
				var a := TAU * (j + i / 4.0) / ribs
				var s: float = r * float(q[0]) * (0.955 + 0.075 * sin(PI * i / 4.0))
				row.append(Vector3(c.x + cos(a) * s, y + r * float(q[1]), c.y + sin(a) * s))
			rows.append(row)
		var b: Variant = p.buf(key)
		var n0: int = (b.u as PackedVector2Array).size()
		p.sheet(key, rows, false, -1.0)
		for q in PROFILE.size():
			for i in 5:
				b.u[n0 + q * 5 + i] = v2(j + i / 4.0, up[q])
	p.push(Transform3D(Basis.IDENTITY, Vector3(c.x, y + r * 1.70, c.y)))
	p.lathe(_r(GILT), PackedVector2Array([v2(0.0, 0.0), v2(r * 0.10, 0.0), v2(r * 0.05, r * 0.10), v2(r * 0.13, r * 0.22), v2(r * 0.03, r * 0.36), v2(r * 0.07, r * 0.44), v2(0.0, r * 0.72)]), 8)
	p.pop()


static func _kiosk() -> ArrayMesh:
	var p := Cd.new()
	p.lathe(_r(WOOD), PackedVector2Array([v2(1.25, 0.0), v2(1.25, 0.22), v2(0.0, 0.22)]), 8)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		p.tube(_r(WOOD), PackedVector3Array([Vector3(cos(a) * 1.02, 0.2, sin(a) * 1.02), Vector3(cos(a) * 1.02, 1.75, sin(a) * 1.02)]), 0.07, 5)
	p.lathe(_r(DOOR), PackedVector2Array([v2(0.0, 1.70), v2(1.50, 1.62), v2(1.55, 1.70), v2(1.05, 1.98), v2(0.0, 2.0)]), 8)
	_dome(p, -1, Vector2.ZERO, 1.95, 0.98, 12)
	return _fuse(p)


static func _flags() -> ArrayMesh:
	var p := Cd.new()
	for j in 34:
		var x := 0.7 + 18.6 * j / 33.0
		var u := (x - 10.0) / 10.0
		var y := -1.7 * (1.0 - u * u)
		var u2 := (x + 0.40 - 10.0) / 10.0
		var y1 := -1.7 * (1.0 - u2 * u2)
		var key := _r(CLOTH, [BLUE, WHITE, CINNA, MALA, ORPI][j % 5])
		var out := 0.12 * sin(j * 1.9)
		for n: float in [-1.0, 1.0]:
			p.quad(key, Vector3(x, y - 0.52, out), Vector3(x + 0.40, y1 - 0.52, out * 0.6), Vector3(x + 0.40, y1, 0), Vector3(x, y, 0), Vector3(0, 0, n))
	return _fuse(p)


# ------------------------------------------------------------------ the great houses
## a block of a great house: a battered wall, rows of arches or windows in it, a frieze of glazed tile, a coping
static func _block(p: Cd, c: PackedVector2Array, y0: float, y1: float, lean: float, o: Dictionary) -> void:
	var H := y1 - y0
	var fr: float = o.get("frieze", 1.8)
	var body: int = o["body"]
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, y0, lean))
		var row := func(key: String, ya: float, yb: float, zz: float, cap_top := false) -> void:
			var ext := zz if zz > 0.002 else 0.0
			var xa0 := lean * ya - ext
			var xa1 := L - lean * ya + ext
			var xb0 := lean * yb - ext
			var xb1 := L - lean * yb + ext
			p.plate(key, PackedVector2Array([v2(xa0, ya), v2(xa1, ya), v2(xb1, yb), v2(xb0, yb)]), zz)
			if zz > 0.002:
				var z_in := -0.05
				if ya > 0.01:
					p.quad(key, Vector3(xa0, ya, zz), Vector3(xa1, ya, zz), Vector3(L - lean * ya, ya, z_in), Vector3(lean * ya, ya, z_in), Vector3.DOWN)
				p.quad(key, Vector3(xb0, yb, zz), Vector3(xb1, yb, zz), Vector3(L - lean * yb, yb, z_in), Vector3(lean * yb, yb, z_in), Vector3.UP)
				if cap_top:
					var y_dk := maxf(0.0, yb - 0.56)
					p.quad(key, Vector3(lean * y_dk, y_dk, z_in), Vector3(L - lean * y_dk, y_dk, z_in), Vector3(L - lean * yb, yb, z_in), Vector3(lean * yb, yb, z_in), Vector3.FORWARD)
		row.call(_r(BODY, body), 0.0, H - fr - 0.5, 0.0)
		row.call(_r(TILES, o["tile"]), H - fr - 0.5, H - 0.5, 0.05)
		row.call(_r(BAND, o["band"]), H - fr - 0.95, H - fr - 0.5, 0.09)
		row.call(_r(EAVE, o.get("cope", SLATE)), H - 0.5, H, 0.30, true)
		var storey: float = o.get("storey", 5.0)
		var rows := maxi(1, int((H - fr - 1.4) / storey))
		var m := maxi(1, int((L - 3.0) / float(o.get("bay", 5.0))))
		for s in rows:
			var y := 0.8 + storey * s
			for j in m:
				var x := L * 0.5 + (j - (m - 1) * 0.5) * (L - 3.0) / m
				if o.get("arch", true):
					var w := minf(3.1, (L - 3.0) / m - 1.0)
					var h := minf(storey - 0.9, w * 1.35)
					p.push(Transform3D(Basis.IDENTITY, Vector3(x, y, 0)))
					p.plate(_r(ROUND, o["round"]), Cd.outline("persian", w + 0.7, h + 0.45, 5), 0.06)
					p.plate(_r(TILES, o["in"]) if (j + s) % 3 else _r(LIT), Cd.outline("persian", w, h, 5), 0.10)
					p.pop()
				else:
					p.plate(_r(ROUND, o["round"]), PackedVector2Array([v2(x - 0.95, y), v2(x + 0.95, y), v2(x + 0.76, y + 2.6), v2(x - 0.76, y + 2.6)]), 0.05)
					p.plate(_r(LIT) if (j * 7 + s * 3) % 5 < 2 else _r(GLASS), PackedVector2Array([v2(x - 0.55, y + 0.3), v2(x + 0.55, y + 0.3), v2(x + 0.48, y + 2.3), v2(x - 0.48, y + 2.3)]), 0.08)
					p.plate(_r(VAL, o["band"]), Cd.rect2(x - 1.0, y + 2.5, x + 1.0, y + 2.95), 0.14)
		p.pop()
	p.flat(_r(ROOF), Cd.inset(c, lean * H), y1 - 0.5)


static func _great(kind: String, w: float, d: float, h: float, rng: RandomNumberGenerator) -> ArrayMesh:
	var p := Cd.new()
	var R := func(m: float) -> PackedVector2Array: return Cd.rect2(-w * 0.5 + m, -d * 0.5 + m, w * 0.5 - m, d * 0.5 - m)
	var least := minf(w, d)
	match kind:
		"landmark":      # the great bath: white, a deep frieze of turquoise, and domes like a pot on the boil
			var y := h * 0.36
			_block(p, R.call(0.0), 0.0, y, 0.05, {"body": WHITE, "tile": TURQ, "band": COBALT, "round": OCHRE, "in": COBALT, "frieze": 2.4, "cope": COBALT})
			var r := least * 0.20
			p.lathe(_r(TILES, COBALT), PackedVector2Array([v2(r * 1.05, y - 0.5), v2(r * 1.05, y + r * 0.55), v2(r * 0.96, y + r * 0.60)]), 24)
			_dome(p, TURQ, Vector2.ZERO, y + r * 0.58, r, 22)
			for sx: float in [-1.0, 1.0]:
				for j in 4:
					var z := (j - 1.5) * d * 0.235
					var c := v2(sx * w * 0.33, z)
					var q := least * (0.105 if j % 3 else 0.085)
					p.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
					p.lathe(_r(TILES, WHITE), PackedVector2Array([v2(q * 1.05, y - 0.5), v2(q * 1.05, y + q * 0.6), v2(q * 0.95, y + q * 0.64)]), 16)
					p.pop()
					_dome(p, [MALA, COBALT, COBALT, MALA][j], c, y + q * 0.62, q, 14)
		"sacred":      # steps of white, madder and gold
			_block(p, R.call(0.0), 0.0, h * 0.40, 0.09, {"body": WHITE, "tile": MADDER, "band": ORPI, "round": BLACK, "in": MADDER, "frieze": 1.4, "arch": false, "storey": 4.2, "bay": 4.0})
			_block(p, R.call(least * 0.13), h * 0.40 - 0.5, h * 0.70, 0.07, {"body": MADDER, "tile": COBALT, "band": WHITE, "round": BLACK, "in": MADDER, "frieze": 1.4, "arch": false, "storey": 3.8, "bay": 3.8})
			_block(p, R.call(least * 0.27), h * 0.70 - 0.5, h * 0.84, 0.05, {"body": ORPI, "tile": TURQ, "band": MADDER, "round": CINNA, "in": COBALT, "frieze": 1.0, "arch": false, "storey": 3.4, "bay": 3.4})
			var t: PackedVector2Array = R.call(least * 0.22)
			var y := h * 0.84 - 0.3
			var hip := minf(t[2].x - t[0].x, t[2].y - t[0].y) * 0.5
			var lx := (t[2].x - t[0].x) * 0.5 - hip * 0.86
			var lz := (t[2].y - t[0].y) * 0.5 - hip * 0.86
			var e := y + h * 0.13
			var u := PackedVector3Array([Vector3(-lx, e, -lz), Vector3(lx, e, -lz), Vector3(lx, e, lz), Vector3(-lx, e, lz)])
			for j in 4:
				var a := t[j]
				var b := t[(j + 1) % 4]
				p.quad(_r(GILT), Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), u[(j + 1) % 4], u[j], (Vector3(a.x + b.x, 0, a.y + b.y).normalized() + Vector3.UP).normalized())
			p.flat(_r(GILT), PackedVector2Array([v2(-lx, -lz), v2(lx, -lz), v2(lx, lz), v2(-lx, lz)]), e)
			_dome(p, ORPI, Vector2.ZERO, e, maxf(1.2, least * 0.055), 10)
		"civic":
			var b: int = [COBALT, COCH, OCHRE, ROSE][rng.randi() % 4]
			var t: int = {COBALT: ORPI, COCH: TURQ, OCHRE: COBALT, ROSE: TURQ}[b]
			_block(p, R.call(0.0), 0.0, h * 0.72, 0.05, {"body": b, "tile": t, "band": WHITE, "round": WHITE, "in": COBALT if b != COBALT else TURQ, "frieze": 1.5})
			_dome(p, MALA if b == COCH else TURQ, v2(0, 0), h * 0.72 - 0.6, least * 0.24, 18)
			for s: float in [-1.0, 1.0]:
				_dome(p, ORPI if b != OCHRE else MALA, v2(s * (w * 0.5 - 3.2), -d * 0.5 + 3.2), h * 0.72 - 0.6, 1.7, 10)
		"trade":      # a merchants' yard: two storeys of arches round a court full of awnings
			var b: int = [OCHRE, ORANGE, COCH, ORPI][rng.randi() % 4]
			_block(p, R.call(0.0), 0.0, h * 0.86, 0.045, {"body": b, "tile": COBALT if b != COCH else TURQ, "band": WHITE, "round": WHITE, "in": COBALT, "frieze": 1.4, "bay": 4.4})
			var y := h * 0.86 - 0.45
			var n := maxi(2, int((d - 6.0) / 3.4))
			var two: Array = [[CINNA, WHITE], [ORPI, MADDER], [TURQ, WHITE], [COBALT, WHITE], [COCH, ORPI], [MALA, WHITE]][rng.randi() % 6]      # (a market has its two colours, and here and there somebody who does not care)
			for j in n:
				var z := -d * 0.5 + 3.0 + (d - 6.0) * (j + 0.5) / n
				for i in 2:
					if rng.randf() < 0.25:
						continue
					var x := (i - 0.5) * w * 0.44
					var s := w * 0.19
					var key := _r(CLOTH, int(two[rng.randi() % 2]) if rng.randf() < 0.86 else EARTH)
					for e: float in [-1.0, 1.0]:
						p.quad(key, Vector3(x - s, y + 1.9, z + 1.35 * e), Vector3(x + s, y + 1.9, z + 1.35 * e), Vector3(x + s, y + 2.7, z), Vector3(x - s, y + 2.7, z), Vector3(0, 0.86, 0.5 * e))
		_:
			var b: int = {"work": [EARTH, ROSE, PEACH, TURQ][rng.randi() % 4], "military": SLATE}.get(kind, OCHRE)
			_block(p, R.call(0.0), 0.0, h * 0.8, 0.05, {"body": b, "tile": MADDER if b != ROSE else COBALT, "band": WHITE, "round": WHITE, "in": COBALT, "frieze": 1.0, "arch": kind == "work", "storey": 4.0})
			if kind == "work":      # chimneys, and what the dyers hang out
				for j in 3:
					var c := v2(rng.randf_range(-0.34, 0.34) * w, rng.randf_range(-0.34, 0.34) * d)
					p.push(Transform3D(Basis.IDENTITY, Vector3(c.x, h * 0.8 - 0.6, c.y)))
					for q in 4:
						var y := h * 0.16 * q
						p.lathe(_r(BODY, BLACK if q == 3 else EARTH), PackedVector2Array([v2(1.05 - 0.10 * q, y), v2(1.05 - 0.10 * (q + 1), y + h * 0.16)]), 10)
					p.pop()
				var dye: Array = [[COBALT, BLUE, SKY, WHITE], [COCH, MADDER, ROSE, WHITE], [ORPI, OCHRE, PEACH, WHITE], [MALA, LEAF, PIST, WHITE], [MADDER, ORANGE, PEACH, WHITE]][rng.randi() % 5]      # (a dyer has one vat in hand at a time)
				for j in 7:
					var x := (j - 3.0) * w * 0.115
					var y1 := h * 0.8 + 3.1
					var a := -d * 0.38
					p.tube(_r(WOOD, EARTH), PackedVector3Array([Vector3(x, h * 0.8 - 0.4, a - 0.2), Vector3(x, y1 + 0.2, a - 0.2)]), 0.07, 4, false)
					p.tube(_r(WOOD, EARTH), PackedVector3Array([Vector3(x, h * 0.8 - 0.4, d * 0.05), Vector3(x, y1 + 0.2, d * 0.05)]), 0.07, 4, false)
					while a < d * 0.02 - 1.0:      # along each line lengths that are not alike, with the gap of a hand or an arm between them, and some taken in already
						var l := minf(rng.randf_range(1.3, 2.6), d * 0.02 - a)
						var y0 := y1 - rng.randf_range(1.9, 3.0)
						if rng.randf() < 0.84:
							var key := _r(CLOTH, int(dye[mini(int(rng.randf() * 1.7 + j * 0.36), 3)]))
							for n: float in [-1.0, 1.0]:
								p.quad(key, Vector3(x, y0, a), Vector3(x, y0, a + l), Vector3(x, y1, a + l), Vector3(x, y1, a), Vector3(n, 0, 0))
						a += l + rng.randf_range(0.12, 0.7)
	for e in 4:      # (its foot in the ground: the shelf slopes, if one looks along it)
		var c := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, 0.0, 0.05))
		p.plate(_r(FOOT), PackedVector2Array([v2(-0.05 * 5.0 - 0.12, -5.0), v2(L + 0.05 * 5.0 + 0.12, -5.0), v2(L - 0.03 + 0.12, 0.6), v2(0.03 - 0.12, 0.6)]), 0.12)
		p.bx(_r(EAVE, SLATE), 0.0, 0.6, -0.02, L, 0.78, 0.18, 0.0, "nb")
		p.pop()
	return _fuse(p)


## A ROAD FOR PROCESSIONS: down its middle a strip of great flags, worn, where the litters go; cobbles on either side of it for whatever has hoofs; and a kerb a hand high, which stops
## where another road comes in. Along the flags on either side runs a course of long stones, sunk flush, so that the cobbles have something to be driven against; where two strips of
## flags cross it leaves them open to one another. All the avenues of the town are laid so; they are the Sultan's, and the lanes are everybody's
static var _aves: Array = []      # [[the line, half its width], …]
## Their lines. A corner is a bend of six metres' radius, wide enough for a cart with oxen before it; and a road that ends at another one's corner runs on straight through it.
const EAST := Vector2(44.0, -172.0)
static func _avenues() -> Array:
	if not _aves.is_empty():
		return _aves
	for q: Dictionary in (Place.trim(JSON.parse_string(FileAccess.get_file_as_string(DATA))) as Dictionary)["ways"]:
		if str(q["cls"]) != "avenue":
			continue
		var l := PackedVector2Array()
		for p: Array in q["pts"]:
			var c := v2(p[0], float(p[1]) - 404.0)
			if absf(c.x) < 3.0 and c.y < -173.0 and c.y > -267.0:      # (as steep as a roof: down there goes nothing but water, cd_white.gd)
				continue
			if l.size() > 1 and (l[-1] - l[-2]).normalized().dot((c - l[-1]).normalized()) > 0.99999:      # (the points on a straight are put in again below)
				l[-1] = c
			elif l.is_empty() or l[-1].distance_to(c) > 0.05:
				l.append(c)
		if l.size() > 1 and l[0].distance_to(EAST) < 1.0:      # (the one from the east stops a street short of the white water. It is carried through: the road opens in two arms round the basin)
			l.insert(0, v2(0.0, EAST.y))
			l.insert(0, v2(0.0, EAST.y + 30.0))
		if l.size() > 1:
			for e: int in [0, l.size() - 1]:      # (the one from the hill's stair begins at the very edge of the square)
				if absf(l[e].x) < 0.5 and absf(l[e].y - Place.WAY_FOOT.z) < 0.3:
					l[e].y = Place.PLAZA
			_aves.append([l, float(q["w"]) * 0.5])
	_aves.append([PackedVector2Array([v2(-16, -269.4), v2(16, -269.4)]), 2.3])      # (from one carriageway to the other, before the drum at the foot of it)
	var corners: Array = []      # [whose, where, toward the point before, toward the one after]
	for j in _aves.size():
		var l: PackedVector2Array = _aves[j][0]
		for i in range(1, l.size() - 1):
			var u := (l[i - 1] - l[i]).normalized()
			var v := (l[i + 1] - l[i]).normalized()
			if u.dot(v) > -0.86:
				corners.append([j, l[i], u, v])
	for j in _aves.size():
		var l: PackedVector2Array = _aves[j][0]
		for e in 2:
			var p := l[0] if e == 0 else l[-1]
			var d := (p - (l[1] if e == 0 else l[-2])).normalized()
			for c: Array in corners:
				if int(c[0]) != j and p.distance_to(c[1]) < 8.0 and maxf(d.dot(c[2]), d.dot(c[3])) > 0.95:
					var far: Vector2 = (c[1] as Vector2) + d * 12.0
					if e == 0:
						l.insert(0, far)
					else:
						l.append(far)
					break
		var out := PackedVector2Array([l[0]])
		for i in range(1, l.size()):
			if i < l.size() - 1:
				var u := l[i - 1] - l[i]
				var v := l[i + 1] - l[i]
				var half := absf(u.angle_to(v)) * 0.5
				if half < PI * 0.5 - 0.27:
					var t := minf(6.0 / tan(half), minf(u.length(), v.length()) * 0.48)      # (from the corner to where the bend begins)
					var m := l[i] + (u.normalized() + v.normalized()).normalized() * (t / cos(half))
					var from := l[i] + u.normalized() * t - m
					var turn := from.angle_to(l[i] + v.normalized() * t - m)
					_onward(out, m + from)
					for n in range(1, 9):
						out.append(m + from.rotated(turn * n / 8.0))
					continue
			_onward(out, l[i])
		if l[0].distance_to(v2(0.0, EAST.y + 30.0)) < 0.1:      # (as far as its bend it would lie on the other one)
			while out.size() > 2 and out[0].x < 0.01 and out[1].x < 0.01:
				out.remove_at(0)
		_aves[j][0] = out
	return _aves


## a point every four metres, and one wherever it goes over a line of the ground's own net: from one such line to the next the ground is straight, and a road that is not bent where
## the ground is has grass growing through it
static func _onward(out: PackedVector2Array, to: Vector2) -> void:
	var from := out[-1]
	var far := from.distance_to(to)
	var n := ceili(far / 4.0)
	var at := PackedFloat32Array()
	for i in n:
		at.append(float(i + 1) / n)
	for q: Array in [[from.x, to.x], [from.y, to.y]]:
		var a: float = q[0]
		var b: float = q[1]
		if absf(b - a) < 0.2:
			continue
		var g := ceilf(minf(a, b) / Ground.STEP) * Ground.STEP
		while g < maxf(a, b):
			at.append((g - a) / (b - a))
			g += Ground.STEP
	at.sort()
	var was := 0.0
	for t in at:
		if t > 0.99999 or ((t - was) * far > 0.25 and (1.0 - t) * far > 0.05):
			out.append(from.lerp(to, minf(t, 1.0)))
			was = t
			if t > 0.99999:
				return


static func _avenue(k: Cd, me: int) -> void:
	var pts: PackedVector2Array = _aves[me][0]
	var w: float = _aves[me][1]
	var crossed := func(c: Vector2, by: float) -> bool:      # (is it on another road?)
		for j in _aves.size():
			if j == me:
				continue
			var l: PackedVector2Array = _aves[j][0]
			for i in l.size() - 1:
				if absf(l[i].x - c.x) < 24.0 and absf(l[i].y - c.y) < 24.0 and Geometry2D.get_closest_point_to_segment(c, l[i], l[i + 1]).distance_to(c) < float(_aves[j][1]) + by:
					return true
		return false
	var flagged := func(c: Vector2) -> bool:      # (does it lie on another road's flags?)
		for j in _aves.size():
			if j == me:
				continue
			var l: PackedVector2Array = _aves[j][0]
			for i in l.size() - 1:
				if absf(l[i].x - c.x) < 24.0 and absf(l[i].y - c.y) < 24.0 and Geometry2D.get_closest_point_to_segment(c, l[i], l[i + 1]).distance_to(c) < float(_aves[j][1]) * 0.36 - 0.04:
					return true
		return false
	var K := 0.34
	var M := w * 0.36
	var bands := [[-w + K, -M, "cobb", 0.0], [-M, M, "flag.m", 0.012], [M, w - K, "cobb", 0.0]]
	var prev: Array = []
	var laid := [false, false]
	for i in pts.size():
		var a := pts[maxi(0, i - 1)]
		var b := pts[mini(pts.size() - 1, i + 1)]
		if a.distance_to(b) < 0.01:
			continue
		var n := (b - a).normalized().orthogonal()
		var p := pts[i]
		var at := func(d: float, dy: float) -> Vector3:
			var c := p + n * d
			return Vector3(c.x, maxf(Ground.town(c.x, c.y), Ground.town(p.x, p.y) - 0.3) + 0.08 + 0.0006 * me + dy, c.y)
		var row: Array = []
		for q: Array in bands:
			row.append([at.call(q[0], q[3]), at.call(q[1], q[3])])
		for s: float in [-1.0, 1.0]:
			row.append([at.call(s * w, -0.35), at.call(s * w, 0.13), at.call(s * (w - K), 0.13), at.call(s * (w - K), -0.05)])
		for s: float in [-1.0, 1.0]:
			row.append([at.call(s * (M - 0.03), 0.017), at.call(s * (M + 0.20), 0.017)])
		if (i == 0 or i == pts.size() - 1) and not flagged.call(p) and v2(p.x, p.y - 122.0).length() < 420.0:      # (and across, where they begin and end)
			var to := (b - a).normalized() * (0.23 if i == 0 else -0.23)
			var l0: Vector3 = at.call(-M - 0.20, 0.0172)
			var l1: Vector3 = at.call(M + 0.20, 0.0172)
			k.quad("cu.#7d7466", l0, l1, l1 + Vector3(to.x, 0, to.y), l0 + Vector3(to.x, 0, to.y), Vector3.UP)
		if not prev.is_empty() and v2(p.x, p.y - 122.0).length() < REACH + 200.0:
			for s in 3:
				k.quad(str(bands[s][2]), prev[s][0], prev[s][1], row[s][1], row[s][0], Vector3.UP)
			for s in 2:
				if v2(p.x, p.y - 122.0).length() >= 420.0:
					continue
				var P: Array = prev[5 + s]
				var Q: Array = row[5 + s]
				var c: Vector3 = ((P[0] as Vector3) + (Q[0] as Vector3)) * 0.5
				var parts := 1 if not crossed.call(v2(c.x, c.z), 3.0) else ceili((P[0] as Vector3).distance_to(Q[0]) / 0.35)
				for h in parts:
					var e: Array = []
					for g: float in [float(h) / parts, float(h + 1) / parts]:
						e.append((P[0] as Vector3).lerp(Q[0], g))
						e.append((P[1] as Vector3).lerp(Q[1], g))
					var mid: Vector3 = ((e[0] as Vector3) + (e[3] as Vector3)) * 0.5
					if parts == 1 or not flagged.call(v2(mid.x, mid.z)):
						k.quad("cu.#7d7466", e[0], e[1], e[3], e[2], Vector3.UP)
			for s in 2:
				var P: Array = prev[3 + s]
				var Q: Array = row[3 + s]
				if v2(p.x, p.y - 122.0).length() >= 420.0:
					continue
				var out := n * (-1.0 if s == 0 else 1.0)
				var whole: Vector3 = ((P[1] as Vector3) + (Q[1] as Vector3)) * 0.5
				var parts := 1 if not crossed.call(v2(whole.x, whole.z), 3.0) else ceili((P[1] as Vector3).distance_to(Q[1]) / 0.4)      # (near another road it is laid stone by stone, and stops at the edge of it)
				var A: Array = P
				for h in parts:
					var B: Array = []
					for e in 4:
						B.append((P[e] as Vector3).lerp(Q[e], float(h + 1) / parts))
					var mid: Vector3 = ((A[1] as Vector3) + (B[1] as Vector3)) * 0.5
					var on: bool = not crossed.call(v2(mid.x, mid.z), -0.25)      # (it goes as far as the other one's kerb; two roads that run along together have one between them)
					var end := (b - a).normalized() * (-1.0 if on else 1.0)
					if on != bool(laid[s]):      # (where it begins and where it leaves off one sees the last stone's end)
						k.quad("cu.#8a8073", A[0], A[1], A[2], A[3], Vector3(end.x, 0, end.y))
					laid[s] = on
					if on:
						k.quad("cu.#8a8073", A[0], B[0], B[1], A[1], Vector3(out.x, 0, out.y))
						k.quad("cu.#8a8073", A[1], B[1], B[2], A[2], Vector3.UP)
						k.quad("cu.#8a8073", A[2], B[2], B[3], A[3], Vector3(-out.x, 0, -out.y))
					A = B
		prev = row


## where the road from the harbour meets the one from the eastern gate and goes on up to the stair, somebody has let a wheel into it: eight spokes, and at the end of each a stone of
## the colour of one of the eight Orders. Three of the spokes are roads
const WHEEL := Vector2(0.0, -122.0)

static func _hub(z: Node3D, k: Cd) -> void:
	var at := func(r: float, a: float, dy: float) -> Vector3:
		var c := WHEEL + v2(cos(a), sin(a)) * r
		return Vector3(c.x, Ground.town(c.x, c.y) + 0.112 + dy, c.y)
	var ring := func(key: String, r0: float, r1: float, a0: float, a1: float, n: int, dy: float, m: int) -> void:      # (what lies on it lies round: the picture goes along with the ring)
		var b := k.buf(key)
		for i in n:
			for j in m:
				var from := b.v.size()
				for q: Array in [[0, 0], [1, 0], [1, 1], [0, 1]]:
					var a := lerpf(a0, a1, (i + float(q[0])) / n)
					var r := lerpf(r0, r1, (j + float(q[1])) / m)
					b.v.append(at.call(r, a, dy))
					b.n.append(Vector3.UP)
					b.t.append_array(PackedFloat32Array([-sin(a), 0.0, cos(a), 1.0]))
					b.u.append(v2(a * (r0 + r1) * 0.5, r))
				b.i.append_array(PackedInt32Array([from, from + 2, from + 1, from, from + 3, from + 2]))
	ring.call("cobb", 2.55, 4.02, 0.0, TAU, 72, 0.0, 2)
	ring.call("cobb", 1.22, 2.41, 0.0, TAU, 60, 0.0, 2)
	ring.call("cu.#7d7466", 2.41, 2.55, 0.0, TAU, 60, 0.003, 1)
	ring.call("cu.#46443f", 0.0, 1.08, 0.0, TAU, 40, 0.004, 2)
	ring.call("cu.#8a8073", 1.08, 1.22, 0.0, TAU, 40, 0.006, 1)
	ring.call("bron", 0.0, 0.17, 0.0, TAU, 24, 0.009, 1)
	for j in 28:      # (its rim, stone by stone)
		ring.call("cu.#8a8073", 4.02, 4.32, TAU * j / 28.0 + 0.0022, TAU * (j + 1) / 28.0 - 0.0022, 3, 0.004, 1)
	ring.call("cu.#4a463f", 4.02, 4.32, 0.0, TAU, 72, 0.0, 1)
	const EIGHT := ["742f2c", "a86b2b", "9d8038", "3d6144", "3f787a", "354d80", "5e4274", "d2cbbb"]
	for j in 8:
		var a := TAU * j / 8.0 + PI * 0.5
		var b := k.buf("cu.#a59c8b")
		var d := v2(cos(a), sin(a))
		var s := d.orthogonal()
		for i in 7:      # the spoke: seven long stones, one behind the other
			var r0 := 1.23 + 0.3985 * i
			var from := b.v.size()
			for q: Array in [[r0, -1.0], [r0 + 0.390, -1.0], [r0 + 0.390, 1.0], [r0, 1.0]]:
				var c := WHEEL + d * float(q[0]) + s * 0.105 * float(q[1])
				b.v.append(Vector3(c.x, Ground.town(c.x, c.y) + 0.118, c.y))
				b.n.append(Vector3.UP)
				b.t.append_array(PackedFloat32Array([d.x, 0.0, d.y, 1.0]))
				b.u.append(v2(float(q[0]) + j * 3.1, 0.105 * float(q[1]) + i * 0.7))
			var up := (b.v[from + 1] - b.v[from]).cross(b.v[from + 2] - b.v[from]).y < 0.0
			b.i.append_array(PackedInt32Array([from, from + 1, from + 2, from, from + 2, from + 3] if up else [from, from + 2, from + 1, from, from + 3, from + 2]))
		ring.call("cu.#" + str(EIGHT[j]), 4.045, 4.295, a - 0.040, a + 0.040, 2, 0.009, 1)
	z.thing({"id": "land.wheel", "p": Vector3(WHEEL.x, Ground.town(WHEEL.x, WHEEL.y) + 0.14, WHEEL.y), "kind": "look", "reach": 4.4})


## a street: a ribbon laid on the ground
static func _way(k: Cd, q: Dictionary) -> void:
	var pts := PackedVector2Array()
	for p: Array in q["pts"]:
		var c := v2(p[0], float(p[1]) - 404.0)
		if pts.is_empty():
			pts.append(c)
		elif pts[-1].distance_to(c) > 0.02:
			_onward(pts, c)
	var w := float(q["w"]) * 0.5
	var key := "track"
	var prev: Array = []
	for i in pts.size():
		var a := pts[maxi(0, i - 1)]
		var b := pts[mini(pts.size() - 1, i + 1)]
		if a.distance_to(b) < 0.01:
			continue
		var n := (b - a).normalized().orthogonal() * w
		var p := pts[i]
		var row: Array = []
		for s: float in [-1.0, 0.0, 1.0]:
			var c := p + n * s
			row.append(Vector3(c.x, maxf(Ground.town(c.x, c.y), Ground.town(p.x, p.y) - 0.3) + 0.10, c.y))
		if not prev.is_empty() and v2(p.x, p.y - 122.0).length() < REACH + 200.0:
			for s in 2:
				var A: Vector3 = prev[s]
				var B: Vector3 = prev[s + 1]
				var C: Vector3 = row[s + 1]
				var D: Vector3 = row[s]
				k.quad(key, A, B, C, D, Vector3.UP)
		prev = row
