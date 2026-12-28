extends RefCounted
## STANDING ROCK: crags where the land itself has a knoll (krator/land_shape.gd `knolls`), the class "crag" of the rock stream. A knoll of
## 20 m and more has cliffs let into its steep side, one to three in a bow, now and then a second behind each looking the other way; a small one
## a face or two; and what broke off them lies about the foot. Where the land is held as it was (along a trail, round a yard) there are no
## knolls: there a small outcrop breaks the ground here and there, and along a worn trail oftener. The rock is the repo's own, the hero slice's scans
## (data/hero/ground/crags.bin: a cliff 20 m wide, two faces of 5.1 and 2.8 m, three blocks), so no licensed pack is needed, in the colour of its
## biome's rock. How many knolls bear rock is the biome's (data/xanadu-sphere/terrain_rules.json, "land": "crags"). And out of a hillside the rock
## breaks along its beds, or in ribs down the slope: `_ledges`, the class "ledge".
##
## Pure data and the same whatever order it is asked in, like krock_scatter.gd; krock_stream.gd calls both. The same crag is worked out by both
## rings: the far one (256 m cells) draws the rock of the big knolls, the near one (64 m) their fallen blocks and the small knolls whole.
##   color   rgb the rock's colour (linear), a the ground's height where it stands
##   custom  r, g the ground's fall there (metres a metre, along x and z), b its soil's colour (pack_rgb), a its own number and its moss
## shaders/near/crag.gdshader reads them: it knows by these how high over the turf each of its pixels is.
## A piece may be its own mirror image (a basis that turns the hand): the shader draws both sides, so nothing is lost by it

const KRand := preload("res://tests/rand/krand.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")

const BIG := 20.0              # metres of reach from which a knoll has cliffs and not faces
const PIECES := ["cliff", "face1", "face2", "long", "tall", "block"]
const LYING := [["long", "block"], ["block", "face2"], ["tall", "block"], ["long", "face2"]]      # what lies about one crag: two kinds, so few nodes
const SMALL := {"long": 1.9, "tall": 1.7}      # metres across at the most: scans of stones one can lift, smooth as clay when they are drawn larger
const DEEP := 0.03             # how much of a piece is under the ground at the least, past its whole underside
const RIM_MOST := 0.34         # and how much more of it may be, for the lower edge of its front to be in the turf too
const LEAN := Vector2(-7.0, 8.0)        # degrees a cliff or a face leans back. (Little: the scans do already, and the further back the higher over the turf that edge)
const TALLER := {"cliff": 1.25}         # the scanned cliff is a low one, 20 m wide and 8 high: drawn this much taller than wide
const OUT := {"cliff": 0.66}   # and how much of its height stands out by and large, where that is not SHOWN
const SHOWN := 0.80
const SHOWS := 0.18            # a piece of which less than that would show is left out
const CLIFF := Vector2(0.20, 0.85)      # what a scan may be scaled by
const FACE := Vector2(0.24, 0.95)
const UP := 0.72               # a crag stands on ground no steeper than this (44 degrees): past it the wall itself is rock
const ASKED_UP := 0.55         # and what a station's builder set stands on steeper ground too (57)
const BY_WAY := 4              # as many a cell of the near ring may have by a trail
const WAY_FAR := 40.0          # metres from a trail that count for that
const WAY_OFF := Vector2(4.5, 13.0)     # and how far from its middle they stand
const LONE := 5                # as many lone blocks a cell of the near ring may have, half sunk in the turf
const LONE_WIDE := Vector2(0.7, 3.1)     # metres across
const ASKED_FAR := 4.0         # metres long from which a station's boulder (krock_asks.gd) is laid with the far ring, to be seen past the near one's
const LEDGES := 16             # lines of rock tried on a cell of the far ring
const LEDGE_ON := Vector2(0.945, 0.80)  # none breaks out of ground less steep than the first (19 degrees), from the second on (37) as many as anywhere
const LEDGE_UP := 0.48         # nor out of any steeper than this (61 degrees)
const LEDGE_TALL := Vector2(2.4, 17.0)  # metres
const LEDGE_CLIFF := 3.6       # from which one is of cliffs and not of faces
const LEDGE_MOST := 1.9        # what a scan is scaled by at the most
const BEDS := 46.0             # metres from one hard bed to the next, where the rock lies in beds; and how these dip, as lib/biome_soils bs_bed has it
const DIP := Vector2(0.0078, -0.0104)


## the crags of a cell of `tier` ("far" or "near"), as krock_scatter.plan_cell gives its records
static func plan_cell(G: Object, tier: String, ix: int, iz: int, ctx: Dictionary) -> Array:
	var out: Array = []
	var land: Object = G.get("land_shape") if "land_shape" in G else null
	var lie: Object = ctx.get("lie")
	if land == null or lie == null:
		return out
	var far := tier == "far"
	var cm := Scatter.cell_m(tier)
	var salt := KRand.child(int(ctx["seed"]), "rocks.crag")
	for k: Array in land.call("knolls", G, Rect2(ix * cm, iz * cm, cm, cm)):
		var big := float(k[2]) >= BIG
		if far and not big:
			continue
		var h := KRand.hash_ints(salt, [roundi(float(k[0]) * 4.0), roundi(float(k[1]) * 4.0)])
		var row: Object = lie.call("row_at", k[0], k[1])
		if _u(h, 0x51) < float(row.get("crags")) * (lerpf(0.55, 1.0, smoothstep(3.0, 6.5, float(k[3]))) if big else 0.62):
			_crag(G, k, h, row, far, ctx, out)
	if far and ledges():
		_ledges(G, salt, ix, iz, cm, ctx, out)
	if not far:
		var h := KRand.hash_ints(KRand.child(salt, "flat"), [ix, iz])
		var at := Vector2((ix + _u(h, 1)) * cm, (iz + _u(h, 2)) * cm)
		var row: Object = lie.call("row_at", at.x, at.y)
		if _u(h, 3) < 0.55 * float(row.get("crags")) * smoothstep(0.42, 0.72, KRand.vnoise(at.x / 170.0, 0.5, at.y / 170.0, salt)):
			var n := Scatter.normal_at(G, at.x, at.y, 5.0)
			var side := Vector2(n.x, n.z).normalized() if n.y < 0.99 else Vector2.from_angle(_u(h, 4) * TAU)
			_crag(G, [at.x, at.y, lerpf(6.0, 14.0, _u(h, 5)), lerpf(0.8, 2.6, _u(h, 6) * _u(h, 7)), side, 1.0], h, row, false, ctx, out)
		_wayside(G, salt, ix, iz, cm, ctx, out)
		_lone(G, salt, ix, iz, cm, ctx, out)
	for a: Array in (ctx.get("asks", {}) as Dictionary).get(Vector3i(ix, iz, int(far)), []):
		_asked(G, a, ctx, out)
	return out


## the height of the k-th hard bed (DIP taken off)
static func bed_height(salt: int, k: int) -> float:
	return BEDS * (k + 0.5 * (KRand.unit(KRand.hash_ints(salt, [k, 77])) - 0.5))


static func ledges() -> bool:
	return not OS.get_cmdline_user_args().has("--no-ledges")


## ROCK THAT BREAKS OUT OF A HILLSIDE (2026-12-26: a slope seen along its valley is seen at ten degrees, and there every picture on it is drawn out into
## strokes: only what stands on it shows how far off it is and how steep). Where the rock lies in beds, a line of low cliffs at the height at which a hard
## one comes to the day, the same height all round the hill, with gaps in it, one to seven slabs long; where it does not, half of them are ribs that run
## down the slope. Below them a few of their blocks
static func _ledges(G: Object, salt: int, ix: int, iz: int, cm: float, ctx: Dictionary, out: Array) -> void:
	# (one kind of fallen block to a square of 512 m, which the streamer draws at one go)
	var fallen: String = ["block", "face2"][KRand.hash_ints(KRand.child(salt, "fallen"), [floori(ix / 2.0), floori(iz / 2.0)]) & 1]
	for i in LEDGES:
		var h := KRand.hash_ints(KRand.child(salt, "ledge"), [ix, iz, i])
		var at := Vector2((ix + _u(h, 1)) * cm, (iz + _u(h, 2)) * cm)
		var row: Object = (ctx["lie"] as Object).call("row_at", at.x, at.y)
		if _u(h, 3) > 2.0 * float(row.get("crags")) * smoothstep(0.20, 0.55, KRand.vnoise(at.x / 240.0, 2.5, at.y / 240.0, salt)):
			continue
		var n := Scatter.normal_at(G, at.x, at.y, 8.0)
		if _u(h, 4) >= smoothstep(LEDGE_ON.x, LEDGE_ON.y, n.y) * smoothstep(LEDGE_UP, LEDGE_UP + 0.08, n.y):
			continue
		var beds: bool = row.get("beds")
		var bed := float(G.call("height_at", at.x, at.y)) + DIP.dot(at)
		if beds:
			bed = bed_height(salt, roundi(bed / BEDS))
		var rib := not beds and _u(h, 9) < 0.5
		var tone := Vector2(_u(h, 0x61), _u(h, 0x62))
		var tall := lerpf(LEDGE_TALL.x, LEDGE_TALL.y, pow(_u(h, 6), 1.7))
		var name_ := "cliff" if tall > LEDGE_CLIFF else "face1"
		var size := _size(ctx, name_)
		var hand := 1.0 if _u(h, 7) < 0.5 else -1.0
		for j in 1 + int(pow(_u(h, 5), 1.2) * 6.99):
			var hj := KRand.mix32(h ^ (0x2000 + j * 97))
			n = Scatter.normal_at(G, at.x, at.y, 6.0)
			var side := Vector2(n.x, n.z) / maxf(n.y, 0.2)
			var steep := side.length()
			if steep < 0.28:
				break
			side /= steep
			if not rib:
				# (up or down the slope to the bed's own height, not quite)
				at += side * clampf((float(G.call("height_at", at.x, at.y)) + DIP.dot(at) - bed) / steep, -28.0, 28.0) * lerpf(0.85, 1.0, _u(hj, 9))
			var along := Vector2(-side.y, side.x)
			var up: float = TALLER.get(name_, 1.0)
			var s := minf(tall * lerpf(0.60, 1.20, _u(hj, 1)) / (size.y * up * float(OUT.get(name_, SHOWN))), LEDGE_MOST)
			var sc := Vector3(s * lerpf(0.85, 1.35, _u(hj, 2)), s * up, s * lerpf(0.8, 1.1, _u(hj, 3)))
			var wide := size.x * sc.x
			if _u(hj, 5) < 0.86:
				var dir := (side if not rib else (side * 0.45 + along * (1.0 if _u(hj, 11) < 0.5 else -1.0)).normalized()).rotated((_u(hj, 4) - 0.5) * 0.8)
				var had := out.size()
				_put(G, name_, at, dir, sc, deg_to_rad(lerpf(LEAN.x, LEAN.y, _u(hj, 7))), (_u(hj, 8) - 0.5) * 0.18, 0.0, hj, tone, row, ctx, out, LEDGE_UP, "ledge")
				if out.size() > had and _u(hj, 10) < 0.55:
					var hb := KRand.mix32(hj ^ 0x3B3B)
					var sz := _size(ctx, fallen)
					var s1 := lerpf(1.0, minf(4.2, 0.35 * tall + 0.8), pow(_u(hb, 2), 1.6)) / maxf(sz.x, sz.z)
					var q := at + side * (lerpf(1.5, 26.0, pow(_u(hb, 3), 1.5)) + 0.25 * size.z * sc.z) + along * ((_u(hb, 4) - 0.5) * wide)
					_put(G, fallen, q, Vector2.from_angle(_u(hb, 5) * TAU), Vector3(s1, s1 * lerpf(0.8, 1.15, _u(hb, 6)), s1), (_u(hb, 7) - 0.5) * 0.7, (_u(hb, 8) - 0.5) * 0.7,
						lerpf(0.05, 0.28, _u(hb, 9)), hb, tone, row, ctx, out, LEDGE_UP, "ledge")
			at += (along * hand if not rib else side) * wide * lerpf(0.55, 1.05, _u(hj, 6)) * (0.7 if rib else 1.0)


## by a trail worn into the ground (krator/land_ways.gd), here two or three in a stretch and there none for a while, a small crag a few steps from
## the tread, as they stand along the hero slice's path: over it on a slope, looking down on it, and to either hand on the level
static func _wayside(G: Object, salt: int, ix: int, iz: int, cm: float, ctx: Dictionary, out: Array) -> void:
	var ways: Object = G.get("land_ways") if "land_ways" in G else null
	if ways == null:
		return
	for i in BY_WAY:
		var h := KRand.hash_ints(KRand.child(salt, "way"), [ix, iz, i])
		var p := Vector2((ix + _u(h, 1)) * cm, (iz + _u(h, 2)) * cm)
		var d: float = ways.call("near", p.x, p.y, WAY_FAR)
		if absf(d) >= WAY_FAR:
			continue
		var row: Object = (ctx["lie"] as Object).call("row_at", p.x, p.y)
		if _u(h, 3) > 1.5 * float(row.get("crags")) * smoothstep(0.44, 0.62, KRand.vnoise(p.x / 150.0, 1.5, p.y / 150.0, salt)):
			continue
		# (from where the dice fell to its few steps from the way: across it, on the hand it lies)
		var off := Vector2(float(ways.call("near", p.x + 1.0, p.y, WAY_FAR + 2.0)) - float(ways.call("near", p.x - 1.0, p.y, WAY_FAR + 2.0)),
			float(ways.call("near", p.x, p.y + 1.0, WAY_FAR + 2.0)) - float(ways.call("near", p.x, p.y - 1.0, WAY_FAR + 2.0)))
		if off.length() < 0.5:
			continue
		off = off.normalized()
		var n := Scatter.normal_at(G, p.x, p.y, 6.0)
		var fall := Vector2(n.x, n.z) / maxf(n.y, 0.1)
		var hand := signf(d) if d != 0.0 else 1.0
		if fall.length() > 0.10 and fall.dot(off) * hand > 0.0 and _u(h, 4) < 0.7:
			# (most of those below a trail on a slope stand over it instead)
			hand = -hand
		p += off * (hand * lerpf(WAY_OFF.x, WAY_OFF.y, pow(_u(h, 5), 1.4)) - d)
		if absf(float(ways.call("near", p.x, p.y, WAY_FAR))) < WAY_OFF.x - 0.6:
			continue
		var side := (-off * hand if fall.length() < 0.10 else (fall.normalized() - 0.6 * off * hand)).normalized().rotated((_u(h, 6) - 0.5) * 1.5)
		_crag(G, [p.x, p.y, lerpf(5.0, 12.0, _u(h, 7)), lerpf(0.9, 3.0, _u(h, 8) * _u(h, 9)), side, 1.0], h, row, false, ctx, out)


## LONE BLOCKS, on any ground that is not a wall: strays, a few within some eighty metres of each other and then none for a while, let into the turf by a
## tenth to a third of their height. (To 2026-12-26 the sward had boulders of its own, xanadu/xa_flora's xa_boulder: smooth striped eggs lying on the grass)
static func _lone(G: Object, salt: int, ix: int, iz: int, cm: float, ctx: Dictionary, out: Array) -> void:
	var kinds: Array = LYING[KRand.hash_ints(KRand.child(salt, "lone kinds"), [ix >> 1, iz >> 1]) & 3]      # (two shapes to a 128 m block: two nodes)
	for i in LONE:
		var h := KRand.hash_ints(KRand.child(salt, "lone"), [ix, iz, i])
		var p := Vector2((ix + _u(h, 1)) * cm, (iz + _u(h, 2)) * cm)
		var row: Object = (ctx["lie"] as Object).call("row_at", p.x, p.y)
		if _u(h, 3) > 2.0 * float(row.get("crags")) * smoothstep(0.44, 0.72, KRand.vnoise(p.x / 80.0, 2.5, p.y / 80.0, salt)):
			continue
		var nm: String = kinds[int(_u(h, 4) * 1.99)]
		var size := _size(ctx, nm)
		var s := minf(lerpf(LONE_WIDE.x, LONE_WIDE.y, pow(_u(h, 5), 2.4)), SMALL.get(nm, INF)) / maxf(size.x, size.z)
		var tone := Vector2(_u(h, 6), _u(h, 7))
		_put(G, nm, p, Vector2.from_angle(_u(h, 8) * TAU), Vector3(s, s * lerpf(0.85, 1.2, _u(h, 9)), s), (_u(h, 10) - 0.5) * 0.5, (_u(h, 11) - 0.5) * 0.5,
			lerpf(0.10, 0.34, _u(h, 12)), h, tone, row, ctx, out, UP, "lone")


## what a station's builder laid as a lump (krock_asks.gd: a row of its take): a stone up to the size a scan of one is drawn at, from there on a face for
## the high ones and for the low and the largest a cliff, its beds a bench of rock, with another behind it that looks the other way; as long, as deep and as
## high over the ground as the lump was, and a stone or two broken off it
static func _asked(G: Object, a: Array, ctx: Dictionary, out: Array) -> void:
	var p := Vector2(a[0], a[1])
	var long := 2.0 * float(a[2])
	var deep := 2.0 * float(a[3])
	var h := KRand.hash_ints(KRand.child(int(ctx["seed"]), "rocks.asked"), [roundi(p.x * 4.0), roundi(p.y * 4.0)])
	var tall := maxf(float(a[4]) - float(G.call("height_at", p.x, p.y)), 0.22 * long)
	var row: Object = (ctx["lie"] as Object).call("row_at", p.x, p.y)
	var tone := Vector2(_u(h, 1), _u(h, 2))
	# it looks across its length, to where the ground falls
	var dir := Vector2.from_angle(float(a[5]) + PI * 0.5)
	var n := Scatter.normal_at(G, p.x, p.y, 3.0)
	if Vector2(n.x, n.z).dot(dir) < 0.0 or n.y > 0.995 and _u(h, 3) < 0.5:
		dir = -dir
	dir = dir.rotated((_u(h, 4) - 0.5) * 0.5)
	var low := tall < 0.42 * long
	var kinds: Array = ["cliff"] if low or long >= 6.6 else ["face1"]
	if long < 1.5:
		kinds = ["long", "tall", "block"]
	elif long < 3.0:
		kinds = ["block", "face2"]
	elif long < 4.4:
		kinds = ["block", "block", kinds[0]]
	var nm: String = kinds[int(_u(h, 5) * (kinds.size() - 0.01))]
	var size := _size(ctx, nm)
	# (a lying scan's length may be its depth: a block's is)
	var turned := size.z > size.x
	var s := minf(long, SMALL.get(nm, INF)) / maxf(size.x, size.z)
	var sy := clampf(tall / (size.y * float(OUT.get(nm, SHOWN))), s * 0.75, s * 1.5)
	var sd := clampf(deep / minf(size.x, size.z), s * 0.75, s * 1.3)
	var look := dir.rotated(PI * 0.5) if turned else dir
	var had := out.size()
	_put(G, nm, p, look, Vector3(sd if turned else s, sy, s if turned else sd), deg_to_rad(lerpf(LEAN.x, LEAN.y, _u(h, 6))) if long >= 3.0 else (_u(h, 6) - 0.5) * 0.3,
		(_u(h, 7) - 0.5) * 0.2, 0.0, h, tone, row, ctx, out, ASKED_UP, "asked")
	if out.size() == had or long < 3.0:
		return
	if nm == "cliff":
		var k := lerpf(0.62, 0.84, _u(h, 8))
		_put(G, nm, p - dir * size.z * sd * lerpf(0.30, 0.45, _u(h, 9)), (-dir).rotated((_u(h, 10) - 0.5) * 0.6), Vector3(s, sy, sd) * k,
			deg_to_rad(lerpf(LEAN.x, LEAN.y, _u(h, 11))), (_u(h, 12) - 0.5) * 0.2, 0.04, h ^ 0x5A5A, tone, row, ctx, out, ASKED_UP, "asked")
	for j in 1 + int(_u(h, 13) * 2.9):
		var hj := KRand.mix32(h ^ (0x70000 + j * 131))
		var q := p + dir * (deep * 0.5 + lerpf(0.2, 0.35 * long, pow(_u(hj, 1), 1.6))) + Vector2(-dir.y, dir.x) * (_u(hj, 2) - 0.5) * long * 1.1
		var nj: String = ["long", "block"][int(_u(hj, 3) * 1.99)]
		var zj := _size(ctx, nj)
		var sj := lerpf(0.35, 1.3, pow(_u(hj, 4), 2.0)) / maxf(zj.x, zj.z)
		_put(G, nj, q, Vector2.from_angle(_u(hj, 5) * TAU), Vector3(sj, sj * lerpf(0.8, 1.15, _u(hj, 6)), sj), (_u(hj, 7) - 0.5) * 0.6, (_u(hj, 8) - 0.5) * 0.6,
			lerpf(0.05, 0.3, _u(hj, 9)), hj, tone, row, ctx, out, UP, "lone")


static func _u(h: int, salt: int) -> float:
	return KRand.unit(KRand.mix32(h ^ (salt * 0x9E3779B1 & 0x7FFFFFFF)))


static func _crag(G: Object, k: Array, h: int, row: Object, far: bool, ctx: Dictionary, out: Array) -> void:
	var at := Vector2(k[0], k[1])
	var reach := float(k[2])
	var high := float(k[3])
	var side: Vector2 = k[4]          # its steep side
	var strike := Vector2(-side.y, side.x)
	var big := reach >= BIG
	var tone := Vector2(_u(h, 0x61), _u(h, 0x62))       # (one crag is of one rock)
	var n := 1 + int(_u(h, 0x64) * (2.9 if big else 1.9))
	var stand := reach * lerpf(0.26, 0.50, _u(h, 0x65))
	var name_ := "cliff" if big else ("face1" if _u(h, 0x66) < 0.6 else "face2")
	var lim := CLIFF if big else FACE
	var size := _size(ctx, name_)
	var up: float = TALLER.get(name_, 1.0)
	var feet: Array = []
	var bow := 0.0
	for i in n:
		var hi := KRand.mix32(h ^ (0x1000 + i * 77))
		# from the middle outward, each beside the last
		var turn := float(i) - 0.5 * float(n - 1)
		var s := 0.0
		var p := at + side * stand
		var dir := side
		for pass_ in 2:
			p = at + side * (stand * lerpf(0.85, 1.12, _u(hi, 1)) - 0.22 * bow * bow / maxf(reach, 1.0)) + strike * bow
			dir = side.rotated(-clampf(bow / maxf(reach, 1.0), -0.9, 0.9) * 0.9 + (_u(hi, 2) - 0.5) * 0.6)
			# as high as the ground falls from its back to its foot, and what of it stands out
			var gb: float = G.call("height_at", p.x - dir.x * 3.5, p.y - dir.y * 3.5)
			var gf: float = G.call("height_at", p.x + dir.x * 3.5, p.y + dir.y * 3.5)
			var tall := absf(gb - gf) + high * lerpf(0.30, 0.85, _u(hi, 3)) + (0.8 if big else 0.35)
			s = clampf(tall / (size.y * up * float(OUT.get(name_, SHOWN))), lim.x, lim.y)
			bow = turn * size.x * s * lerpf(0.62, 0.86, _u(hi, 4))
		var sc := Vector3(s * lerpf(0.82, 1.22, _u(hi, 5)), s * up, s * lerpf(0.85, 1.15, _u(hi, 6)))
		# (the near ring draws none of the large ones, but has to know whether one stands: nothing breaks off a wall that was left out)
		var here: Array = out if far == big else []
		var had := here.size()
		_put(G, name_, p, dir, sc, deg_to_rad(lerpf(LEAN.x, LEAN.y, _u(hi, 7))), (_u(hi, 8) - 0.5) * 0.16, 0.0, hi, tone, row, ctx, here)
		if here.size() > had:
			feet.append([p, dir, size.x * sc.x])
		if far == big:
			if _u(hi, 9) < 0.55 or high < 2.7 and not big:
				# and its back, lower: from behind a crag is rock too
				var k2 := lerpf(0.62, 0.86, _u(hi, 10))
				var back := p - dir * size.z * sc.z * lerpf(0.42, 0.58, _u(hi, 11))
				_put(G, name_, back, (-dir).rotated((_u(hi, 12) - 0.5) * 0.7), sc * k2, deg_to_rad(lerpf(LEAN.x, LEAN.y, _u(hi, 13))), (_u(hi, 14) - 0.5) * 0.2, 0.06,
					hi ^ 0x5A5A, tone, row, ctx, out)
	if far or feet.is_empty():
		return
	# what has broken off lies before the foot, the most of it close, the big ones among the small
	var kinds: Array = LYING[mini(int(_u(h, 0x68) * 4.0), 3)]
	var many := int(lerpf(3.0, 13.0, _u(h, 0x67)) if big else lerpf(1.0, 7.0, _u(h, 0x67)))
	for j in many:
		var hj := KRand.mix32(h ^ (0x70000 + j * 131))
		var f: Array = feet[j % feet.size()]
		var dir: Vector2 = f[1]
		var width: float = f[2]
		var p: Vector2 = (f[0] as Vector2) + dir * (lerpf(0.10, 0.85, pow(_u(hj, 1), 1.6)) * width + 0.6) + Vector2(-dir.y, dir.x) * (_u(hj, 2) - 0.5) * width * 1.25
		var nm: String = kinds[int(_u(hj, 4) * 1.99)]
		var sz := _size(ctx, nm)
		var s1 := minf(lerpf(0.45, minf(3.2, 0.30 * width + 0.6), pow(_u(hj, 3), 2.2)), SMALL.get(nm, INF)) / maxf(sz.x, sz.z)
		_put(G, nm, p, Vector2.from_angle(_u(hj, 5) * TAU), Vector3(s1, s1 * lerpf(0.8, 1.15, _u(hj, 6)), s1), (_u(hj, 7) - 0.5) * 0.7, (_u(hj, 8) - 0.5) * 0.7,
			lerpf(0.02, 0.26, _u(hj, 9)), hj, tone, row, ctx, out)


static func _box(ctx: Dictionary, name_: String) -> Array:
	return (((ctx["D"] as Dictionary)["meta"] as Dictionary)["own/" + name_] as Dictionary)["aabb"]


static func _size(ctx: Dictionary, name_: String) -> Vector3:
	var b := _box(ctx, name_)
	return Vector3(b[3], b[4], b[5])


## one piece set in the ground: looking along `dir`, leaning back and aslant, its whole underside let in (each low point of it at the turf or under
## it), the lower edge of its front too, and DEEP of its height more (and `more`)
static func _put(G: Object, name_: String, p: Vector2, dir: Vector2, sc: Vector3, back: float, roll: float, more: float, h: int, tone: Vector2,
		row: Object, ctx: Dictionary, out: Array, steepest := UP, cls := "crag") -> void:
	var gates: Dictionary = ctx["gates"]
	var size := _size(ctx, name_)
	var r := 0.5 * Vector2(size.x * sc.x, size.z * sc.z).length()
	var g0: float = G.call("height_at", p.x, p.y)
	var asked := cls == "asked"      # it stands where the station's builder set it: among that station's things, on the bank of its stream
	if bool(gates["keep"]) and not asked and Scatter.kept_out(p.x, p.y, r, ctx, cls, g0):
		return
	if bool(gates["trail"]) and (G.has_method("trail_near") or ctx["trail_near"] is Callable):
		var tn: Vector2 = G.call("trail_near", p.x, p.y) if G.has_method("trail_near") else (ctx["trail_near"] as Callable).call(p.x, p.y)
		if tn.x < Scatter.TRAIL_PAD + r or Scatter.on_way(G, p.x, p.y, r):
			return
	if bool(gates["water"]) and not asked:
		var L: Dictionary = G.call("lake_at", p.x, p.y)
		if (not L.is_empty() and float(L["level"]) - g0 > -0.05) or float(G.call("wet_at", p.x, p.y)) > 0.55:
			return
	var e := maxf(1.0, 0.6 * r)
	var fall := Vector2(float(G.call("height_at", p.x + e, p.y)) - float(G.call("height_at", p.x - e, p.y)),
		float(G.call("height_at", p.x, p.y + e)) - float(G.call("height_at", p.x, p.y - e))) / (2.0 * e)
	var up := 1.0 / sqrt(1.0 + fall.length_squared())
	if bool(gates["face"]) and up < steepest:
		return
	if KRand.mix32(h ^ 0x33) & 1:
		sc.x = -sc.x
	var z := Vector3(dir.x, 0.0, dir.y)
	var B := Basis(Vector3.UP.cross(z).normalized(), Vector3.UP, z) * Basis(Vector3.RIGHT, -back) * Basis(Vector3.BACK, roll) * Basis.from_scale(sc)
	var bb := _box(ctx, name_)
	var o := B * (Vector3(bb[0], bb[1], bb[2]) + 0.5 * size)
	o.y = 0.0
	var meta: Dictionary = ((ctx["D"] as Dictionary)["meta"] as Dictionary)["own/" + name_]
	var sup: Array = meta["sup"]
	var lo := INF
	var hi := -INF
	var crown := -INF      # the highest it stands over the slope it is set in, before it is let in
	for q: Vector3 in sup:
		var v := B * q
		lo = minf(lo, v.y)
		hi = maxf(hi, v.y)
		crown = maxf(crown, v.y - fall.x * (v.x - o.x) - fall.y * (v.z - o.z))
	var y: float = Scatter.seat_y(G, B, sup, p.x - o.x, p.y - o.z)["y"]
	# (the lowest points of a scan taken from in front lie behind: by them alone a cliff of 17 m stood half a metre and more over the turf before its foot,
	# and one saw under it)
	var rim := INF
	for q: Vector3 in meta.get("rim", []):
		var v := B * q
		rim = minf(rim, float(G.call("height_at", p.x - o.x + v.x, p.y - o.z + v.z)) - v.y)
	y = maxf(minf(y, rim), y - RIM_MOST * (hi - lo)) - (hi - lo) * (DEEP + more)
	if y + crown < g0 + SHOWS * (hi - lo):
		return
	var rock: Color = row.call("rock_of", clampf(tone.x + (_u(h, 0x77) - 0.5) * 0.10, 0.0, 1.0), tone.y)
	var soil: Color = row.call("soil_of", up)
	var green: float = (ctx["lie"] as Object).call("green", p.x, p.y, g0)
	out.append({
		"uid": h & 0x7FFFFFFF, "cls": cls, "key": "own/" + name_, "mir": false, "set": "own", "geo": name_, "cover": "crag",
		"xf": Transform3D(B, Vector3(p.x, y, p.y) - o),
		"color": Color(rock.r, rock.g, rock.b, g0),
		"custom": Color(fall.x, fall.y, pack_rgb(soil), floorf(_u(h, 0x99) * 255.99) + 256.0 * floorf(clampf(green, 0.0, 1.0) * 255.99)),
		"r": r, "h": hi - lo,
	})


## a linear colour in one number, eight bits each of its square root
static func pack_rgb(c: Color) -> float:
	return roundf(sqrt(clampf(c.r, 0.0, 1.0)) * 255.0) + 256.0 * roundf(sqrt(clampf(c.g, 0.0, 1.0)) * 255.0) + 65536.0 * roundf(sqrt(clampf(c.b, 0.0, 1.0)) * 255.0)
