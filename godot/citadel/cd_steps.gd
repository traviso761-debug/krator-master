extends RefCounted
## THE SEVEN WATERS (2026-12-28): the way up from the town to the porch, fifty-five metres of it. It was one flight, straight up the hill at forty-five degrees, without a landing
## and without a word to the building over it. Now it does seven times, small, what the forebuilding does once, large: from a landing two flights go out left and right, turn on two
## terraces and come back under it, eight metres lower, to the next. So whoever goes up is asked seven times whether to go left or right, and it makes no difference *(p)*. In the
## middle of every storey the water comes out of the wall and goes down a slab cut in scales into a basin, runs on through the floor and out of the wall below; it is what the
## carriers leave in the trough under the upper town's basin. The mouths are lined in seven colours, red at the lake and violet at the top; the eighth is the spring in the porch,
## and white. Then come the beds beside the great stairs, white at the foot and like wine at the gate, and the round is closed *(p)*.
##   It stands on the town's own ground and nowhere cuts into it (the open world's lies under it as it is); half way up, where the town's terrace runs by at the height of a landing,
## a path goes over to it on either side. World axes. n: the storeys, 0 the uppermost; d: metres off the axis; s: -1 west, 1 east.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Place := preload("res://citadel/cd_place.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const White := preload("res://citadel/cd_white.gd")
const N := Place.STAGES
const TOP := Place.WAY_TOP.y
const H := Place.WAY_DROP / N           # a storey: 7.92 m, forty-six risers of 172 mm
const Z0 := Place.STEPS_FROM            # the back of the uppermost flight, and the face of the lowest one's rail
const ZE := Place.STEPS_TO
const D := (Z0 - ZE) / N                # how far out each storey stands before the one over it
const P := 0.36                         # a rail's thickness
const W := (D - 2.0 * P) * 0.5          # a flight's breadth
const PH := 0.98                        # a rail's height
const IN := 3.0                         # the flights' ends off the axis; the terraces' outer edge, and the uppermost's (under the two basins)
const OUT := 9.9
const END := 13.4
const WIDE := 17.0
const SEAT := 11.65                     # the seats in the wall
const EDGE := Place.PLAZA               # the front of the square at the foot
const GATE := 3                         # the terraces from which the town's own is reached
const STONE := "cu.#8a8073"          # what one walks on
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "soon", "by": 0.0, "nogi": true}      # (the hill takes the sun from the steps an hour before it sets: their lamps are the first to be lit)
const INK := "cu.#2d2826"      # the dark courses under and over the madder: slate, oiled, not ink
## from the top: the mouth's tiles, the glaze round it, the lime of the seats, and what hangs over the rails
const HUES := [
	{"tile": "sx.#432a66", "gz": "gz.#38235a", "lime": "pt.#5a4c70", "boon": ["boon.vi", "boon.vi", "boon.bl"]},
	{"tile": "sx.#1c3a7a", "gz": "gz.#17306a", "lime": "pt.#3f5a86", "boon": ["boon.bl", "boon.bl", "boon.vi"]},
	{"tile": "sx.#11666e", "gz": "gz.#0f5a62", "lime": "pt.#2f6c70", "boon": ["boon.tq", "boon.tq", "boon.bl"]},
	{"tile": "sx.#1d5236", "gz": "gz.#184a30", "lime": "pt.#42684f", "boon": ["boon.gr", "boon.gr", "boon.wh"]},
	{"tile": "leafg.v", "gz": "gz.#7d5c1c", "lime": "pt.#96794a", "boon": ["boon.go", "boon.go", "boon.sf"]},
	{"tile": "sx.#8f5520", "gz": "gz.#7c471a", "lime": "pt.#935f3c", "boon": ["boon.sf", "boon.sf", "boon.go"]},
	{"tile": "sx.#74201f", "gz": "gz.#651b1c", "lime": "pt.#70434b", "boon": ["boon.cr", "boon.cr", "boon.sf"]},
]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the height of a landing (n: whole, down the middle; and a half: the terraces at the sides)
static func y(n: float) -> float:
	return TOP - H * n


## the back of a storey's upper flight, and the wall under that flight's rail, which is the back of its lower one
static func z0(n: int) -> float:
	return Z0 - D * n


static func zf(n: int) -> float:
	return z0(n) - W - P


static func ends(n: int) -> float:
	return WIDE if n == 0 else END


## the way up from the road, a point at every turn; sides: from the lowest storey on, 1 for east, -1 for west
static func way(sides: Array = [1, -1, 1, -1, 1, -1, 1]) -> PackedVector3Array:
	var out := PackedVector3Array([Vector3(0.9, y(N), EDGE + 1.4)])
	for j in N:
		var n := N - 1 - j
		var s: float = sides[j]
		out.append(Vector3(s * (IN - 0.6), y(n + 1), zf(n) - W - P - 0.35))
		out.append(Vector3(s * (IN - 0.6), y(n + 1), zf(n) - W * 0.5))
		out.append(Vector3(s * (OUT + 1.0), y(n + 0.5), zf(n) - W * 0.5))
		out.append(Vector3(s * (OUT + 1.0), y(n + 0.5), z0(n) - W * 0.5))
		out.append(Vector3(s * (IN - 0.6), y(n), z0(n) - W * 0.5))
	out.append(Vector3(0.0, TOP, Z0 + 1.5))
	return out


# ------------------------------------------------------------------ who goes up and down
const OUTSIDE := 58.0                # so far out along the town's road one sees them
const BENCHES := 28                  # two places to each of the fourteen seats

## those who belong to the stair and not to the house: what they are called by, how it is said, their looks, where they stop and what they do there, how they come up, and from when to when they are
## there (hours; before it one sees them come, after it go). They are in nobody's book: nobody feeds them here
const PASSERS := [
	["steps.porter", "who carries things up to the porch", "towns", "m", ["porch", 0, 0, -1.5, -33.6, 0.6, "wait"], "sack", [[8.9, 9.05], [11.75, 11.9], [14.6, 14.8]]],
	["steps.porter", "who carries things up to the porch", "countrywoman", "f", ["porch", 0, 0, -2.0, -34.6, 0.9, "wait"], "basket", [[9.5, 9.65], [12.3, 12.5], [15.2, 15.35]]],
	["steps.porter", "who carries things up to the porch", "towns", "m", ["porch", 0, 0, -1.4, -34.2, 0.3, "wait"], "sack", [[7.3, 7.5], [10.1, 10.3], [13.0, 13.2], [15.9, 16.0]]],
	["steps.porter", "who carries things up to the porch", "countrywoman", "f", ["porch", 0, 0, -2.1, -33.4, 1.2, "wait"], "basket", [[7.9, 8.1], [10.7, 10.85], [13.55, 13.7]]],
	["steps.porter", "who carries things up to the porch", "towns", "m", ["porch", 0, 0, -1.8, -34.0, 0.0, "wait"], "sack", [[8.4, 8.6], [11.2, 11.4], [14.05, 14.2]]],
	["steps.old", "who comes up as far as this", "towns", "m", ["seat", 9], "stroll", [[9.6, 16.4]]],
	["steps.old", "who comes up as far as this", "towns", "m", ["seat", 23], "stroll", [[9.7, 16.4]]],
	["steps.old", "who comes up as far as this", "countrywoman", "f", ["seat", 4], "stroll", [[12.6, 16.9]]],
	["steps.child", "who ought to be on an errand", "child", "f", ["landing", 5, 1.0, 1.15, -2.0, 0.4, "hop|hop|cheer|hop|stand"], "walk", [[13.1, 16.0]]],
	["steps.child", "who ought to be on an errand", "child", "m", ["landing", 5, -1.0, -1.05, -1.7, -0.5, "hop|cheer|hop|stand|hop"], "walk", [[13.15, 16.05]]],
	["steps.tea", "who sells tea on the other side", "towns", "m", ["terrace", 0, -1.0, -12.45, -1.98, 0.15, "wait|tell|talk"], "walk", [[8.2, 17.2]]],
	["steps.idle", "who has come for water", "countrywoman", "f", ["terrace", 0, -1.0, -13.5, -2.3, -0.75, "talk|folded|tell|clasp"], "walk", [[13.4, 15.6]]],
	["steps.idle", "who looks out for a boat", "towns", "f", ["landing", 3, 1.0, 1.7, -3.1, 3.14159, "peer|stand|folded|stand"], "stroll", [[13.8, 16.2]]],
	# and at the foot of the white water, where the harbour comes with its jars (["drum", degrees round it from the lake, metres from its middle, how far one turns away from it, what one does])
	["steps.jar", "who has come for water", "countrywoman", "f", ["drum", -57.0, 7.55, 0.0, "wait|folded|clasp"], "walk", [[6.3, 8.5], [8.85, 11.0], [11.4, 13.6], [13.9, 16.4], [16.8, 18.8]]],
	["steps.jar", "who has come for water", "countrywoman", "f", ["drum", -50.0, 8.25, -0.87, "talk|tell|folded"], "walk", [[6.8, 8.8], [9.2, 10.4], [10.9, 12.6], [13.3, 15.6], [16.0, 18.3]]],
	["steps.jar", "who has come for water", "towns", "m", ["drum", -19.0, 7.55, 0.0, "behind|wait"], "walk", [[6.5, 7.6], [8.0, 10.2], [10.6, 12.9], [13.5, 15.2], [15.6, 17.7], [18.0, 19.0]]],
	["steps.jar", "who has come for water", "countrywoman", "f", ["drum", -14.0, 8.50, 0.1, "folded|wait"], "walk", [[7.0, 9.1], [9.5, 11.8], [12.3, 14.9], [15.3, 17.2], [17.6, 19.1]]],
	["steps.jar", "who has come for water", "towns", "f", ["drum", 1.0, 7.55, 0.0, "wait|clasp"], "walk", [[6.4, 8.1], [8.5, 10.7], [11.2, 13.1], [13.7, 16.0], [16.5, 18.5]]],
	["steps.jar", "who has come for water", "child", "f", ["drum", -3.0, 8.60, 0.6, "hop|stand|peer|hop"], "walk", [[7.4, 8.4], [10.0, 11.5], [13.8, 15.9], [16.6, 17.9]]],
	["steps.jar", "who has come for water", "towns", "m", ["drum", 19.0, 7.55, 0.0, "talk|wait"], "walk", [[6.6, 8.6], [9.0, 10.9], [11.5, 13.4], [14.0, 15.8], [16.2, 18.6]]],
	["steps.jar", "who has come for water", "countrywoman", "f", ["drum", 24.5, 8.20, -0.81, "tell|talk|folded"], "walk", [[7.1, 8.9], [9.4, 11.6], [12.0, 13.8], [14.1, 16.6], [17.0, 18.7]]],
	["steps.jar", "who has come for water", "towns", "f", ["drum", 57.0, 7.55, 0.0, "wait|folded"], "walk", [[6.2, 7.9], [8.3, 10.5], [11.1, 13.3], [13.6, 15.5], [16.1, 18.4]]],
	["steps.jar", "who has come for water", "countrywoman", "f", ["drum", 64.0, 8.40, 0.15, "wait|clasp"], "walk", [[6.9, 9.3], [9.8, 12.2], [12.7, 14.6], [15.0, 17.4], [17.8, 18.9]]],
]


## a place to stop on the way: {on, n, s, at (in front of it), seat, yaw, how, kind, h}; what: ["seat", 0..27] | ["porch"|"terrace"|"landing", storey, side, x, z (from the storey's back), yaw, how]
static func halt(what: Array) -> Dictionary:
	if str(what[0]) == "seat":
		var j := int(what[1])
		var n := 1 + (j % 14) / 2      # (the storey on whose terrace it is: 7 is the square at the foot)
		var s := 1.0 if j % 2 == 0 else -1.0
		var x := s * SEAT + (0.36 if j >= 14 else -0.36)
		var c := y(n + 0.5) if n < N else y(N)
		return {"on": "terrace" if n < N else "foot", "n": n, "s": s, "at": Vector3(x, c, z0(n) - 0.06), "seat": Vector3(x, c + 0.485, z0(n) + 0.66), "yaw": PI, "how": "sit|sittalk|folded|sit", "kind": "seat", "h": 0.485}
	var m := int(what[1])
	var p := Vector3(float(what[3]), TOP, float(what[4]))
	if str(what[0]) != "porch":
		p = Vector3(float(what[3]), y(m + 0.5) if str(what[0]) == "terrace" else y(m), z0(m) + float(what[4]))
	return {"on": str(what[0]), "n": m, "s": float(what[2]), "at": p, "seat": p, "yaw": float(what[5]), "how": str(what[6]), "kind": "at", "h": 0.0}


## one person's way from the gate's terrace down to the town: through the forebuilding, over the porch, left or right on every landing as is their habit, and out along the road.
## `stops`: where they halt on it (`halt`), or {}. {pts, off (to the right of it, by the metre), acc (metres from the terrace), long, stop (how far along it they halt), halt}
static func road(who: int, stops := {}, from := Vector3(2.5, -1.5, -35.5)) -> Dictionary:
	var g := RandomNumberGenerator.new()
	g.seed = 7919 * (who + 1)
	var e := 1.0 if g.randf() < 0.5 else -1.0
	var on := str(stops.get("on", ""))
	var at := int(stops.get("n", -1))
	var to: Vector3 = stops.get("at", Vector3.ZERO)
	var stop := -1
	var L: Array = [[from, 0.0], [Vector3(2.0, -1.5, -32.9), 0.4], [Vector3(e * 2.6, -1.5, -32.0), 0.8], [Vector3(e * 4.5, -1.5, -32.0), 1.0], [Vector3(e * 28.5, -15.5, -32.0), 1.0], [Vector3(e * 29.9, -15.5, -32.65), 0.2],
		[Vector3(e * 30.8, -15.5, -34.0), 0.5], [Vector3(e * 29.9, -15.5, -35.35), 0.2], [Vector3(e * 28.5, -15.5, -36.0), 1.0], [Vector3(e * 4.5, TOP, -36.0), 1.0], [Vector3(0.0, TOP, -36.0), 0.8 if on != "porch" else 0.0]]
	if on == "porch":
		stop = L.size()
		L.append_array([[to, 0.0], [Vector3(0.0, TOP, -36.0), 0.0]])
	L.append_array([[Vector3(0.0, TOP, -40.0), 0.8], [Vector3(0.0, TOP, Z0 - W * 0.5), 1.0]])
	for n in N:
		var s := 1.0 if g.randf() < 0.5 else -1.0
		if at == n and on == "terrace" or at == n + 1 and on == "landing":
			s = float(stops["s"])
		var up := z0(n) - W * 0.5
		var lo := zf(n) - W * 0.5
		var x := s * (OUT + 1.1)
		# (under the uppermost terraces' back walls stand the two troughs, and jars before the one; in every outer corner a cypress)
		var room := 0.3 if n == 0 else 0.6
		var in_ := 0.45 if n == 0 else 0.0
		L.append([Vector3(s * IN, y(n), up), 1.0])
		L.append([Vector3(s * OUT, y(n + 0.5), up - in_), room])
		if at == n and on == "terrace":
			var a := Vector3(to.x, to.y, up - in_)
			L.append([a, 0.0])
			stop = L.size()
			L.append_array([[to, 0.0], [a, 0.0]])
			x = minf(absf(to.x), OUT + 1.1) * s
		else:
			L.append([Vector3(x, y(n + 0.5), up - in_), room])
		L.append([Vector3(x, y(n + 0.5), lo), 0.15])
		L.append([Vector3(s * OUT, y(n + 0.5), lo), 1.0])
		L.append([Vector3(s * IN, y(n + 1), lo), 0.8])
		L.append([Vector3(s * 2.24, y(n + 1), lo), 0.22])
		L.append([Vector3(s * 2.24, y(n + 1), zf(n) - W - P), 0.22])
		if n < N - 1:
			var a := Vector3(s * 2.24, y(n + 1), z0(n + 1) - W * 0.5)
			L.append([a, 0.7 if not (at == n + 1 and on == "landing") else 0.0])
			if at == n + 1 and on == "landing":
				stop = L.size()
				L.append_array([[to, 0.0], [a, 0.0]])
		else:
			if on == "foot":
				L.append([Vector3(s * 2.24, y(N), z0(N) - 2.3), 0.0])
				L.append([Vector3(to.x, to.y, z0(N) - 2.3), 0.0])
				stop = L.size()
				L.append_array([[to, 0.0], [Vector3(to.x, to.y, z0(N) - 2.3), 0.0]])
			L.append([Vector3(s * 2.0, y(N), EDGE + 0.6), 1.0])
	var out := 1.0 if g.randf() < 0.5 else -1.0
	L.append([Vector3(out * 0.8, Place.WAY_FOOT.y, Place.WAY_FOOT.z), 1.0])
	var zz := Place.WAY_FOOT.z - 1.2
	while zz > -166.0:
		L.append([Vector3(out * 0.8, Ground.town(out * 0.8, zz) + 0.03, zz), 1.0])
		zz -= 4.0
	for j in int(OUTSIDE / 4.0):
		var xx := out * (4.0 + 4.0 * j)
		var zt := -171.0
		L.append([Vector3(xx, Ground.town(xx, zt) + 0.03, zt), 1.0])
	return _strung(L, stop, stops)


## the way of one of those who fetch their water at the drum: from the spout round to the road, and along the boulevard until one loses sight of them
static func well(what: Array) -> Dictionary:
	var a := deg_to_rad(float(what[1]))
	var d := Vector2(sin(a), -cos(a))
	var on := func(p: Vector2) -> Vector3: return Vector3(p.x, Ground.town(p.x, p.y) + 0.10, p.y)
	var c := Vector2(0.0, White.DRUM)
	var to: Vector3 = on.call(c + d * float(what[2]))
	var e := 1.0 if a > 0.0 else -1.0
	var L: Array = [[to, 0.0], [on.call(c + d * 9.4), 0.4], [on.call(Vector2(e * 11.0, -269.4)), 1.0], [on.call(Vector2(e * 15.4, -271.4)), 0.8]]
	for j in 18:
		L.append([on.call(Vector2(e * 16.0, -275.0 - 4.0 * j)), 1.0])
	return _strung(L, 0, {"on": "drum", "at": to, "seat": to, "yaw": -a + float(what[3]), "how": str(what[4]), "kind": "at", "h": 0.0})


## a line of [where, how much one keeps to one's side of it], measured
static func _strung(L: Array, stop: int, stops: Dictionary) -> Dictionary:
	var pts := PackedVector3Array()
	var acc := PackedFloat32Array()
	var off := PackedVector3Array()
	var long := 0.0
	for j in L.size():
		var p: Vector3 = L[j][0]
		if j > 0:
			long += p.distance_to(pts[j - 1])
		pts.append(p)
		acc.append(long)
	for j in L.size():
		var a := _flat(pts[j] - pts[maxi(j - 1, 0)])
		var b := _flat(pts[mini(j + 1, L.size() - 1)] - pts[j])
		if a == Vector3.ZERO:
			a = b
		if b == Vector3.ZERO:
			b = a
		var m := (a + b).normalized().cross(Vector3.UP) if a.dot(b) > -0.9 else a.cross(Vector3.UP)
		off.append(m * float(L[j][1]) / maxf(0.6, m.dot(a.cross(Vector3.UP))))
	return {"pts": pts, "off": off, "acc": acc, "long": long, "stop": acc[stop] if stop >= 0 else -1.0, "halt": stops}


static func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length() > 0.02 else Vector3.ZERO


## how one is seen d metres down one's road (as cd_sim_layer.gd `figure` has it): `side` to the right of its middle, `went` metres walked; going down, or up
static func on_foot(r: Dictionary, d: float, side: float, down: bool, how: String) -> Dictionary:
	var q := along(r, d, side)
	var to: Vector3 = q[1]
	return {"hid": false, "at": q[0], "yaw": atan2(to.x, to.z) + (0.0 if down else PI), "how": how, "went": d if down else float(r["long"]) - d, "kind": "way", "h": 0.0}


## and where they halt; `lot`: 0..1, which of what one does there it is just now
static func halted(r: Dictionary, lot: float) -> Dictionary:
	var h: Dictionary = r["halt"]
	var L := str(h["how"]).split("|")
	return {"hid": false, "at": h["seat"], "yaw": h["yaw"], "how": L[int(lot * L.size()) % L.size()], "went": -1.0, "kind": h["kind"], "h": h["h"]}


## one of those of PASSERS at this minute of the week, or {}
static func passer(c: Dictionary, now: float) -> Dictionary:
	var q: Array = PASSERS[int(c["passer"])]
	if not c.has("road"):
		c["road"] = well(q[4]) if str((q[4] as Array)[0]) == "drum" else road(int(c["i"]), halt(q[4]))
	var r: Dictionary = c["road"]
	var v := float(c["speed"])
	var m := fposmod(now, 1440.0)
	var best := INF
	var up := false
	for w: Array in q[6]:
		var a := float(w[0]) * 60.0
		var b := float(w[1]) * 60.0
		var d := maxf(maxf(a - m, m - b), 0.0) * v
		if d < best:
			best = d
			up = m < a
	if best <= 0.0:
		return halted(r, _lot(int(c["i"]), int(now / (4.0 + 5.0 * _lot(int(c["i"]), 1)))))
	var d := float(r["stop"]) + best
	if d >= float(r["long"]):
		return {}
	return on_foot(r, d, (0.32 + 0.62 * _lot(int(c["i"]), 2)) * (-1.0 if up else 1.0), not up, str(q[5]) if up else "walk")


static func _lot(a: int, b: int) -> float:
	return float(posmod(hash([a, b]), 9973)) / 9973.0


## d metres down one's road, `lane` metres to the right of its middle as one goes down it: [where, the way one faces going down]
static func along(r: Dictionary, d: float, lane: float) -> Array:
	var acc: PackedFloat32Array = r["acc"]
	var pts: PackedVector3Array = r["pts"]
	var off: PackedVector3Array = r["off"]
	var j := clampi(acc.bsearch(d) - 1, 0, pts.size() - 2)
	var t := clampf((d - acc[j]) / maxf(acc[j + 1] - acc[j], 1e-5), 0.0, 1.0)
	var a := pts[j] + off[j] * lane
	var b := pts[j + 1] + off[j + 1] * lane
	return [a.lerp(b, t), b - a]


static func draw(z: Node3D, k: Cd) -> void:
	z.mats.call("like", "g.step", "g.oil", {"eve": 0.02, "soon": true})
	z.mats.call("like", "g.step.n", "g.nook", {"eve": 0.01, "energy": 0.95, "near": Vector2(0.27, 0.16), "soon": true})
	_head(z, k)
	for n in N:
		_front(z, k, n)
		_sides(z, k, n)
		_water(z, k, n)
	for s: float in [-1.0, 1.0]:
		_over(z, k, s)
	_foot(z, k)


# ------------------------------------------------------------------ the mason's part
## a wall in the frame fr, its outline poly; layers: [stuff, the region it covers, how far out]; openings are cut out of it
static func _face(k: Cd, fr: Transform3D, poly: PackedVector2Array, layers: Array, ops := []) -> void:
	k.push(fr)
	var holes: Array = []
	for op: Dictionary in ops:
		k.opening(op)
		holes.append(Cd.hole(op))
	for q: Array in layers:
		for w: PackedVector2Array in Geometry2D.intersect_polygons(poly, q[1]):
			for c: PackedVector2Array in Rooms.cut(w, holes):
				k.plate(str(q[0]), c, float(q[2]))
				_returns(k, str(q[0]), c, float(q[2]), poly)
	k.pop()


## what stands out of a wall has edges: from below one looks up behind a band, and without them at the sky. (Along the wall's own outline another wall or a coping closes it)
static func _returns(k: Cd, key: String, c: PackedVector2Array, out: float, poly: PackedVector2Array) -> void:
	if out < 0.02:
		return
	var way := signf(Cd.area2(c))
	for j in c.size():
		var a := c[j]
		var b := c[(j + 1) % c.size()]
		var d := b - a
		if d.length_squared() < 1e-6 or _on_line((a + b) * 0.5, poly):
			continue
		k.quad(key, Vector3(a.x, a.y, out), Vector3(b.x, b.y, out), Vector3(b.x, b.y, -0.01), Vector3(a.x, a.y, -0.01), Vector3(d.y, -d.x, 0.0).normalized() * way)


static func _on_line(p: Vector2, poly: PackedVector2Array) -> bool:
	for j in poly.size():
		if Geometry2D.get_closest_point_to_segment(p, poly[j], poly[(j + 1) % poly.size()]).distance_squared_to(p) < 1e-5:
			return true
	return false


## a wall that looks north stands in x (west to the right) and y
static func _north(zz: float) -> Transform3D:
	return Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), Vector3(0, 0, zz))


## one that looks east or west: its x runs so that y stays up and one looks at its face
static func _side(s: float, x: float) -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(x, 0, 0))


## between a line and the same line, a higher and b higher
static func _strip(line: PackedVector2Array, a: float, b: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in line:
		out.append(p + v2(0, a))
	for j in line.size():
		out.append(line[line.size() - 1 - j] + v2(0, b))
	return out


## what is under a line and over a height
static func _under(line: PackedVector2Array, a: float, low: float) -> PackedVector2Array:
	var out := PackedVector2Array([v2(line[0].x, low), v2(line[line.size() - 1].x, low)])
	for j in line.size():
		var q := line[line.size() - 1 - j]
		out.append(v2(q.x, maxf(q.y + a, low + 0.001)))
	return out


## dark stones of many corners up to a level, lime over them, and along the line of the treads the madder band between two lines of slate that the forebuilding has
static func _coat(line: PackedVector2Array, level: float) -> Array:
	var far := Cd.rect2(-200.0, -400.0, 200.0, level)
	return [["poly", far, 0.09], ["cu.sl", Cd.rect2(-200.0, level, 200.0, level + 0.13), 0.13], ["pt.wh", _under(line, -0.14, level + 0.13), 0.0],
		[INK, _strip(line, -0.14, -0.02), 0.10], ["pt.ma", _strip(line, -0.02, PH - 0.18), 0.06], [INK, _strip(line, PH - 0.18, PH), 0.12]]


## the rail over a wall: its inner face, its coping, what one leans against. pts: the line of the treads in the wall's own plane; n: the way to its inner side
static func _rail(k: Cd, pts: PackedVector3Array, n: Vector3) -> void:
	var up := Vector3(0, PH, 0)
	for j in pts.size() - 1:
		var a := pts[j]
		var b := pts[j + 1]
		var i := n * P
		k.quad("pt.wh", a + i - Vector3(0, 0.25, 0), b + i - Vector3(0, 0.25, 0), b + i + up * 0.82, a + i + up * 0.82, n)
		var o := n * 0.055
		k.quad(INK, a + i + o + up * 0.82, b + i + o + up * 0.82, b + i + o + up, a + i + o + up, n)
		var t := (b - a).cross(n)
		k.quad(INK, a + up - n * 0.12, b + up - n * 0.12, b + up + i + o, a + up + i + o, t * signf(t.y))
		k.sol_hull(PackedVector3Array([a - Vector3(0, 0.6, 0), b - Vector3(0, 0.6, 0), a - Vector3(0, 0.6, 0) + i, b - Vector3(0, 0.6, 0) + i, a + up, b + up, a + up + i, b + up + i]))


## where a rail begins, turns or ends: a square post with a stepped cap of slate
static func _post(k: Cd, x: float, yy: float, zz: float, r := 0.30, foot := 0.3) -> void:
	k.bx("pt.wh", x - r, yy - foot, zz - r, x + r, yy + PH + 0.12, zz + r, 0.02, "tb")
	k.bx("pt.ma", x - r - 0.012, yy + PH - 0.42, zz - r - 0.012, x + r + 0.012, yy + PH + 0.0, zz + r + 0.012, 0.0, "tb")
	for j in 3:
		var q := r + 0.06 - 0.10 * j
		k.bx(INK, x - q, yy + PH + 0.12 + 0.09 * j, zz - q, x + q, yy + PH + 0.21 + 0.09 * j, zz + q, 0.012, "b")
	k.sol_box(x - r, yy - foot, zz - r, x + r, yy + PH + 0.3, zz + r)


## a lamp in the wall beside the steps: one to every eighth of them
static func _lamps(z: Node3D, k: Cd, zz: float, at: Array) -> Array:
	var out: Array = []
	for q: Vector2 in at:
		out.append({"s": q.x, "y": q.y, "w": 0.36, "h": 0.46, "head": "trap", "deep": 0.26, "rev": "sootw", "fill": "sootw", "fill_d": 0.26, "sill": "cu.sl", "orders": [[0.08, -0.05, "cu.sl"]], "pic": false, "shut": true})
		if not k.has_part("step_lamp"):
			var p := k.piece("step_lamp")
			Parts.oil_cup(p, Vector3(0, 0.012, 0), 1.25, "g.step", "bron")
			# (and the lime of the niche with the flame's light on it: strongest at the foot, gone under the lintel. By day it is lime)
			var l := Cd.outline("trap", 0.352, 0.455, 2)
			p.plate("g.step.n", l, -0.124)
			p.rule("g.step.n", Cd.up3(l, 0.118), Cd.up3(l, -0.124), -1.0, true)
		k.push(_north(zz))
		k.put("step_lamp", Transform3D(Basis.IDENTITY, Vector3(q.x, q.y, -0.13)))
		k.pop()
	return out


# ------------------------------------------------------------------ the walls one sees from the lake
static func _front(z: Node3D, k: Cd, n: int) -> void:
	var a := y(n)
	var m := y(n + 0.5)
	var b := y(n + 1)
	var c := y(n + 1.5) if n < N - 1 else b
	var hue: Dictionary = HUES[n]
	# under the upper flights: a lozenge, and in the middle of it the water's mouth
	var line := PackedVector2Array([v2(-OUT, m), v2(-IN, a), v2(IN, a), v2(OUT, m)])
	var poly := PackedVector2Array([v2(-OUT, m - 0.4), v2(-IN, b - 0.4), v2(IN, b - 0.4), v2(OUT, m - 0.4), v2(OUT, m + PH), v2(IN, a + PH), v2(-IN, a + PH), v2(-OUT, m + PH)])
	var ops: Array = [{"s": 0.0, "y": b, "w": 3.1, "h": 5.75, "head": "persian", "n": 16, "deep": 0.98, "rev": hue["tile"], "fill": hue["tile"], "fill_d": 0.98, "sill": "", "pic": false, "shut": true,
		"orders": [[0.12, -0.12, "cal"], [0.30, 0.18, hue["gz"]], [0.07, 0.05, "cal"], [0.34, 0.10, "haft"], [0.06, 0.05, "cal"]]}]
	var at: Array = []
	for d: float in [5.2, 7.7]:
		for s: float in [-1.0, 1.0]:
			at.append(v2(s * d, b + (m - b) * (d - IN) / (OUT - IN) + 1.5))
	ops.append_array(_lamps(z, k, zf(n), at))
	_face(k, _north(zf(n)), poly, _coat(line, b + 1.2), ops)
	var pts := PackedVector3Array()
	for p in line:
		pts.append(Vector3(p.x, p.y, zf(n)))
	_rail(k, pts, Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		_post(k, s * OUT, m, zf(n) + P * 0.5)
		_post(k, s * IN, a, zf(n) + P * 0.5, 0.26)
		k.sol_hull(PackedVector3Array([Vector3(s * IN, b - 0.6, zf(n)), Vector3(s * OUT, m - 0.6, zf(n)), Vector3(s * OUT, m, zf(n)), Vector3(s * IN, a, zf(n)),
			Vector3(s * IN, b - 0.6, zf(n) + 0.8), Vector3(s * OUT, m - 0.6, zf(n) + 0.8), Vector3(s * OUT, m, zf(n) + 0.8), Vector3(s * IN, a, zf(n) + 0.8)]))
	k.sol_box(-IN, b - 0.6, zf(n), IN, a, zf(n) + 0.8)
	# a gilt wheel over it, on the rail
	k.push(_north(zf(n)).translated_local(Vector3(0, a + 0.39, 0.06)))
	k.lathe_z(INK, Vector3(0, 0, 0.02), 0.60, 0.05, 28)
	k.put(k.wheel_part("gilt", 8, 0.16), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.54), Vector3(0, 0, 0.05)))
	k.pop()
	# under the lower flights and the terraces: a seat in the stones, out of the wind, for whoever has come so far
	var e := ends(n)
	for s: float in [-1.0, 1.0]:
		var u := -s      # (seen from the north, east lies to the left)
		var l2 := PackedVector2Array([v2(u * IN, b), v2(u * OUT, m), v2(u * e, m)])
		var low := _ground(s * e, z0(n + 1)) - 1.4
		var p2 := PackedVector2Array([v2(u * IN, b - 0.4), v2(u * OUT, c - 0.4), v2(u * END, c - 0.4)])
		if e > END:
			p2.append_array(PackedVector2Array([v2(u * END, low), v2(u * e, low)]))
		p2.append_array(PackedVector2Array([v2(u * e, m + PH), v2(u * OUT, m + PH), v2(u * IN, b + PH)]))
		var o2: Array = [{"s": u * SEAT, "y": c, "w": 1.62, "h": 2.35, "head": "trap", "deep": 1.05, "rev": hue["lime"], "fill": hue["lime"], "fill_d": 1.05, "sill": "", "pic": false, "shut": true,
			"orders": [[0.20, -0.09, "cu.sl"]]}]
		var a2: Array = []
		for d: float in [6.5, 8.7]:
			a2.append(v2(u * d, (b + (c - b) * (d - IN) / (OUT - IN) + 1.42) if n < N - 1 else b + 2.1))
		o2.append_array(_lamps(z, k, z0(n + 1), a2))
		_face(k, _north(z0(n + 1)), p2, _coat(l2, b if n < N - 1 else b + 1.2), o2)
		_seat(z, k, s, n, c)
		_rail(k, PackedVector3Array([Vector3(s * IN, b, z0(n + 1)), Vector3(s * OUT, m, z0(n + 1)), Vector3(s * e, m, z0(n + 1))]), Vector3(0, 0, 1))
		_post(k, s * IN, b, z0(n + 1) + P * 0.5, 0.26)
		_post(k, s * (e - 0.20), m, z0(n + 1) + 0.20, 0.34)
		k.put(Parts.stand_lamp(k, 0.8, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, Vector3(s * (e - 0.20), m + PH + 0.38, z0(n + 1) + 0.20)))
		# solid, with the seat left open
		k.sol_hull(PackedVector3Array([Vector3(s * IN, b - 0.6, z0(n + 1)), Vector3(s * OUT, c - 0.6, z0(n + 1)), Vector3(s * OUT, m, z0(n + 1)), Vector3(s * IN, b, z0(n + 1)),
			Vector3(s * IN, b - 0.6, z0(n + 1) + 0.6), Vector3(s * OUT, c - 0.6, z0(n + 1) + 0.6), Vector3(s * OUT, m, z0(n + 1) + 0.6), Vector3(s * IN, b, z0(n + 1) + 0.6)]))
		for q: Vector2 in [v2(OUT, SEAT - 0.81), v2(SEAT + 0.81, e)]:
			k.sol_box(minf(s * q.x, s * q.y), c - 0.6, z0(n + 1), maxf(s * q.x, s * q.y), m, z0(n + 1) + 1.05)
		k.sol_box(s * SEAT - 0.81, c + 2.3, z0(n + 1), s * SEAT + 0.81, m, z0(n + 1) + 1.05)
		k.sol_box(s * SEAT - 0.9, c - 0.6, z0(n + 1) + 1.05, s * SEAT + 0.9, m, z0(n + 1) + 1.45)
		k.sol_box(s * SEAT - 0.81, c - 0.6, z0(n + 1), s * SEAT + 0.81, c, z0(n + 1) + 1.05)      # (and its floor: one's feet are in there too)


## how high the town's ground lies there
static func _ground(x: float, zz: float) -> float:
	return minf(Ground.town(x, zz), minf(Ground.town(x, zz - 3.0), Ground.town(x, zz + 3.0)))


## in the niche a bench of slate with a blanket on it, a lamp over it, and what somebody has left
static func _seat(z: Node3D, k: Cd, s: float, n: int, c: float) -> void:
	var zz := z0(n + 1)
	var x := s * SEAT
	k.sb("cu.sl", x - 0.80, c, zz + 0.42, x + 0.80, c + 0.45, zz + 1.04, 0.025, "bs")
	k.bx(["wo.#5c342b", "wo.#2f4a56", "wo.#6f5a34", "wo.#4a3a52"][(n * 2 + int(s > 0.0)) % 4], x - 0.66, c + 0.45, zz + 0.46, x + 0.66, c + 0.485, zz + 0.98, 0.012, "b")
	k.put(Parts.talc_lamp(k, 1.2, 0.46, "talc.s"), Transform3D(Basis.IDENTITY, Vector3(x, c + 2.33, zz + 0.62)))
	z.omni(Vector3(x, c + 1.75, zz + 0.30), WARM, 0.9, 5.5, EVE.merged({"spec": 0.1}))
	z.thing({"id": "land.seat", "p": Vector3(x, c + 0.55, zz + 0.62), "kind": "sit", "reach": 1.9})


# ------------------------------------------------------------------ the flights, the terraces, their outer walls
static func _sides(z: Node3D, k: Cd, n: int) -> void:
	var a := y(n)
	var m := y(n + 0.5)
	var e := ends(n)
	for s: float in [-1.0, 1.0]:
		_flight(k, Vector3(s * IN, a, z0(n) - W * 0.5), s, n)
		_flight(k, Vector3(s * OUT, m, zf(n) - W * 0.5), -s, n)
		var fl := Cd.rect2(minf(s * OUT, s * e), zf(n) - W, maxf(s * OUT, s * e), z0(n) + (0.05 if n == 0 else 0.0))
		_floor(k, fl, m, 0.42, "pb.star" if n % 2 == 0 else "pb.rose")
		k.sol_floor(fl, m, 0.7)
		# its outer wall, down to the hill
		var z1 := z0(n + 1)
		var z2 := z0(n)
		var low := minf(_ground(s * e, z1), _ground(s * e, (z1 + z2) * 0.5)) - 1.4
		var line := PackedVector2Array([v2(-s * z2, m), v2(-s * z1, m)])
		var level := y(n + 1) if n < N - 1 else y(n + 1) + 1.2
		var ops: Array = []
		var rail: Array = [[z1, z2]]
		var poly := PackedVector2Array([v2(-s * z2, low), v2(-s * z1, low), v2(-s * z1, m + PH), v2(-s * z2, m + PH)])
		if n == GATE:      # (half way up: a way out to the town's terrace)
			var g1 := z2 - 0.45
			var g0 := g1 - 1.9
			rail = [[z1, g0], [g1, z2]]
			poly = PackedVector2Array([v2(-s * z2, low), v2(-s * z1, low), v2(-s * z1, m + PH), v2(-s * g0, m + PH), v2(-s * g0, m - 0.03), v2(-s * g1, m - 0.03), v2(-s * g1, m + PH), v2(-s * z2, m + PH)])
			_path(z, k, s, m, g0, g1)
		_face(k, _side(s, s * e), poly, _coat(line, level), ops)
		for q: Array in rail:
			_rail(k, PackedVector3Array([Vector3(s * e, m, q[0]), Vector3(s * e, m, q[1])]), Vector3(-s, 0, 0))
		k.sol_box(minf(s * e, s * (e - P)), low, z1, maxf(s * e, s * (e - P)), m - 0.05, z2)
		# its corner toward the lake
		for q: Array in [["poly", low, level, 0.15], ["cu.sl", level, level + 0.13, 0.18], ["pt.wh", level + 0.13, m - 0.14, 0.09]]:
			var t: float = q[3]
			k.bx(str(q[0]), minf(s * (e + t), s * (e - 0.55)), float(q[1]), z1 - t, maxf(s * (e + t), s * (e - 0.55)), float(q[2]), z1 + 0.55, 0.02, "tb")
		_green(z, k, s, n)


## a flight down from `at`, the way s along x: treads of stone, risers of tile in the colour of the storey
static func _flight(k: Cd, at: Vector3, s: float, n: int) -> void:
	const M := 23
	var r := H * 0.5 / M
	var g := (OUT - IN) / M
	for j in M:
		var x0 := at.x + s * g * j
		var yy := at.y - r * (j + 1)
		# (as one sees it coming up: its lower left corner first)
		var l := Vector3(x0, yy, at.z - s * W * 0.5)
		var q := Vector3(x0, yy, at.z + s * W * 0.5)
		# (the tile is let into the riser between two treads: their edges, of stone and a hand's breadth thick, stand out over it)
		const LIP := 0.052
		k.piece_of("rs.steps", q, l, l + Vector3(0, r - LIP, 0), q + Vector3(0, r - LIP, 0), Rect2(0.32 * float((j * 5) % 7), 0.16 * n + 0.018, W, 0.124))
		var o := Vector3(s * 0.024, 0, 0)
		var up := Vector3(0, r - LIP, 0)
		var top := Vector3(0, r, 0)
		k.quad(STONE, l + up + o, q + up + o, q + top + o, l + top + o, Vector3(s, 0, 0))
		k.quad(STONE, l + up, q + up, q + up + o, l + up + o, Vector3.DOWN)
		k.quad(STONE, l + top, q + top, q + top + o, l + top + o, Vector3.UP)
		var yt := yy + (0.005 if j == M - 1 else 0.0)
		k.quad(STONE, Vector3(x0, yt, at.z - W * 0.5), Vector3(x0, yt, at.z + W * 0.5), Vector3(x0 + s * g, yt, at.z + W * 0.5), Vector3(x0 + s * g, yt, at.z - W * 0.5), Vector3.UP)
	var pts := PackedVector3Array()
	for zz: float in [-W * 0.5, W * 0.5]:
		pts.append(at + Vector3(0, 0, zz))
		pts.append(at + Vector3(0, -0.7, zz))
		pts.append(at + Vector3(s * (OUT - IN), -H * 0.5, zz))
		pts.append(at + Vector3(s * (OUT - IN), -H * 0.5 - 0.7, zz))
	k.sol_hull(pts)


## a floor: a kerb of cut stone round river pebbles set on edge
static func _floor(k: Cd, r: PackedVector2Array, yy: float, wide: float, what: String) -> void:
	var inn := Cd.inset(r, wide)
	k.band(STONE, r, inn, yy)
	k.flat(what, inn, yy - 0.004)


## in the corner of each terrace a cypress in a trough of marble, and over the rail, down the wall toward the lake, what flowers in the colour of the storey
static func _green(z: Node3D, k: Cd, s: float, n: int) -> void:
	var e := ends(n)
	var m := y(n + 0.5)
	var hue: Dictionary = HUES[n]
	var x := s * (e - 1.25)
	var zz := z0(n + 1) + P + 0.72
	var r := Cd.rect2(x - 0.72, zz - 0.62, x + 0.72, zz + 0.62)
	k.prism("cal", r, m, m + 0.52, {"top": false, "bot": false})
	k.band("cal", r, Cd.inset(r, 0.13), m + 0.52)
	k.flat("soil", Cd.inset(r, 0.13), m + 0.46)
	k.sol_box(x - 0.72, m, zz - 0.62, x + 0.72, m + 0.52, zz + 0.62)
	var g: RefCounted = z.grow()
	g.put("cypress", Vector3(x, m + 0.42, zz), INF, 0.60 + 0.07 * sin(n * 2.3 + s))
	g.bed(["sprig", str(hue["boon"][0])], Cd.inset(r, 0.2), m + 0.46, 0.24, {"drift": 0.6, "s": 0.7})
	var fr := _north(z0(n + 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + n * 2 + int(s > 0.0)
	var top := m + PH + 0.08
	# vines spill only out of the marble trough's own soil (e - 1.97 .. e - 0.53), never out of bare stair parapet stone
	for j in 5:
		var u := -s * lerpf(e - 0.55, e - 1.90, j / 4.0) + rng.randf_range(-0.14, 0.14)
		var long := rng.randf_range(1.6, 4.1) * (1.0 - 0.08 * j)
		var way_ := PackedVector2Array([v2(u, top), v2(u + rng.randf_range(-0.24, 0.24), top - long * 0.5), v2(u + rng.randf_range(-0.38, 0.38), top - long)])
		g.climb(fr, way_, 1.0 - 0.05 * j, str(hue["boon"][rng.randi() % 3]), {"gap": 0.21, "deep": 0.36, "share": 0.66, "s": 1.12})
	# (and along the trough's own coping lip where it spills over)
	g.climb(fr, PackedVector2Array([v2(-s * (e - 0.55), top - 0.04), v2(-s * (e - 1.92), top - 0.06)]), 0.45, str(hue["boon"][0]), {"gap": 0.19, "deep": 0.26, "share": 0.5})


## half way up: from the terrace a few steps' length of paving out to where the town's own begins
static func _path(z: Node3D, k: Cd, s: float, m: float, g0: float, g1: float) -> void:
	var x0 := s * (END - 0.40)
	var x1 := s * 19.5
	var r := Cd.rect2(minf(s * (END + 0.1), x1), g0 - 0.7, maxf(s * (END + 0.1), x1), g1 + 1.6)
	k.flat(STONE, r, m - 0.004)
	k.flat(STONE, Cd.rect2(minf(x0, s * (END + 0.1)), g0, maxf(x0, s * (END + 0.1)), g1), m + 0.002)
	k.prism("poly", r, m - 3.4, m - 0.004, {"top": false, "bot": false})
	k.sol_floor(r, m, 3.0)
	Parts.trodden(k, [v2(s * (OUT + 1.4), (g0 + g1) * 0.5), v2(s * END, (g0 + g1) * 0.5), v2(s * 16.0, (g0 + g1) * 0.5 + 0.2), v2(s * 19.2, (g0 + g1) * 0.5 + 0.6)], 1.1, m)
	for zz: float in [g0, g1]:
		_post(k, s * (END - P * 0.5), m, zz, 0.27)
		k.put(Parts.stand_lamp(k, 0.8, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, Vector3(s * (END - P * 0.5), m + PH + 0.38, zz)))
	z.omni(Vector3(s * (END + 0.6), m + 2.2, (g0 + g1) * 0.5), WARM, 0.9, 7.0, EVE)
	z.thing({"id": "land.gate", "p": Vector3(s * END, m + 1.1, (g0 + g1) * 0.5), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the water down the middle
static func _water(z: Node3D, k: Cd, n: int) -> void:
	var b := y(n + 1)
	var hue: Dictionary = HUES[n]
	k.push(_north(zf(n)).translated_local(Vector3(0, b, 0)))
	# a slab cut in scales, out of the depth of the niche and down into the basin
	var slab: Array = []
	for j in 41:
		var t := j / 40.0
		var up := 0.020 * absf(sin(t * PI * 20.0))
		slab.append(PackedVector3Array([Vector3(-0.82, 4.65 - 4.05 * t + up * 0.6, -0.80 + 2.75 * t + up), Vector3(0.82, 4.65 - 4.05 * t + up * 0.6, -0.80 + 2.75 * t + up)]))
	k.sheet("wa.chute", slab, false, -1.0)
	var cheek := PackedVector2Array([v2(-0.96, 0.0), v2(2.28, 0.0), v2(2.28, 0.72), v2(2.04, 0.88), v2(-0.74, 4.96), v2(-0.96, 4.96)])
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)), Vector3.ZERO))
		k.prism("cal", cheek, minf(s * 0.80, s * 1.02), maxf(s * 0.80, s * 1.02))
		k.pop()
		var inlay := PackedVector2Array([v2(-0.62, 0.30), v2(1.86, 0.30), v2(1.86, 0.56), v2(-0.62, 4.20)])
		k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(s * 1.02, 0, 0)))
		var own := PackedVector2Array()
		for p in inlay:
			own.append(v2(-s * p.x, p.y))
		k.plate("gilt.2", Cd.inset(own, -0.022) if Cd.area2(own) > 0.0 else Cd.inset(own, 0.022), 0.003)
		k.plate(str(hue["gz"]), own, 0.006)
		k.pop()
	# the mouth over it: a lip of bronze, and a shell of gold leaf behind
	k.bx("bron", -0.80, 4.92, -0.97, 0.80, 4.98, -0.58, 0.015)
	k.bx("bron", -0.88, 4.92, -0.97, -0.78, 5.16, -0.60, 0.015)
	k.bx("bron", 0.78, 4.92, -0.97, 0.88, 5.16, -0.60, 0.015)
	# the basin, in which one could wash one's face
	var outer := _cut_off(Cd.rect2(-1.62, 1.34, 1.62, 3.44), 0.42)
	var inner := _cut_off(Cd.rect2(-1.43, 1.53, 1.43, 3.25), 0.35)
	k.push(Transform3D(Basis(Vector3(1, 0, 0), Vector3.UP, Vector3(0, 0, 1)), Vector3.ZERO))
	k.prism("cal", outer, 0.0, 0.50, {"top": false, "bot": false})
	k.band("cal", outer, inner, 0.50)
	k.prism(str(hue["gz"]), inner, 0.10, 0.50, {"top": false, "bot": false, "in": true})
	k.flat("wa.pool", inner, 0.40)
	# and out of it by a gilt lip into the runnel in the floor
	k.bx("gilt", -0.13, 0.375, 3.21, 0.13, 0.392, 3.56, 0.004)
	k.bx("blk", -0.13, 0.392, 3.435, 0.13, 0.506, 3.444, 0.0)
	k.pop()
	k.pop()
	var zz := zf(n)
	k.sol_hull(PackedVector3Array([Vector3(-1.02, b, zz + 0.9), Vector3(1.02, b, zz + 0.9), Vector3(-1.02, b, zz - 2.28), Vector3(1.02, b, zz - 2.28), Vector3(-1.02, b + 0.8, zz - 2.28), Vector3(1.02, b + 0.8, zz - 2.28),
		Vector3(-1.02, b + 4.9, zz + 0.9), Vector3(1.02, b + 4.9, zz + 0.9), Vector3(-1.02, b + 4.9, zz + 0.74), Vector3(1.02, b + 4.9, zz + 0.74)]))
	k.sol_box(-1.62, b, zz - 3.44, 1.62, b + 0.50, zz - 1.34)
	var f := Flow.new()
	f.sheet(PackedVector3Array([Vector3(0.74, b + 4.99, zz + 0.60), Vector3(0.25, b + 4.99, zz + 0.60), Vector3(-0.25, b + 4.99, zz + 0.60), Vector3(-0.74, b + 4.99, zz + 0.60)]), Vector3(0, 0, -0.5), b + 4.36, {"dense": 0.7, "air": 0.25, "seg": 6, "grain": 0.5})
	f.sheet(PackedVector3Array([Vector3(0.10, b + 0.395, zz - 3.56), Vector3(-0.10, b + 0.395, zz - 3.56)]), Vector3(0, 0, -0.35), b - 0.02, {"dense": 0.8, "air": 0.2, "seg": 6, "grain": 0.4})
	f.build(z, "Water%d" % n, {"rate": 1.2, "far": 160.0})
	Flow.foam(z, Vector3(0, b + 0.41, zz - 2.12), 0.78)
	z.omni(Vector3(0, b + 3.0, zz - 0.9), WARM, 1.5, 8.0, EVE.merged({"spec": 0.0}))      # (it hangs a metre before a sheet of water: in that it would be a white spot)
	z.thing({"id": "land.water", "p": Vector3(0, b + 1.6, zz - 2.5), "kind": "look", "reach": 3.4})
	# the landing it stands on, and the runnel through it
	var front := zf(n) - D + 0.02 if n < N - 1 else EDGE + 0.05
	var to := z0(n + 1) - W if n < N - 1 else ZE
	for s: float in [-1.0, 1.0]:
		_floor(k, Cd.rect2(minf(s * 0.27, s * IN), to, maxf(s * 0.27, s * IN), zf(n)), b, 0.40, "pb.scale")
	k.flat(STONE, Cd.rect2(-0.27, zz - 3.45, 0.27, zz), b)
	_runnel(k, 0.0, zz - 3.45, front, b)
	k.sol_floor(Cd.rect2(-IN, to, IN, zf(n)), b, 0.7)


static func _runnel(k: Cd, x: float, za: float, zb: float, yy: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.flat("cal", Cd.rect2(minf(x + s * 0.13, x + s * 0.27), zb, maxf(x + s * 0.13, x + s * 0.27), za), yy + 0.003)
		k.quad("cal", Vector3(x + s * 0.13, yy - 0.09, za), Vector3(x + s * 0.13, yy - 0.09, zb), Vector3(x + s * 0.13, yy + 0.003, zb), Vector3(x + s * 0.13, yy + 0.003, za), Vector3(-s, 0, 0))
	Flow.ribbon(k, "wa.trough", PackedVector2Array([v2(x, za), v2(x, zb)]), 0.26, yy - 0.035)


## a rectangle without its corners
static func _cut_off(r: PackedVector2Array, c: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in r.size():
		var p := r[j]
		var a := (r[(j + r.size() - 1) % r.size()] - p).normalized()
		var b := (r[(j + 1) % r.size()] - p).normalized()
		out.append(p + a * c)
		out.append(p + b * c)
	return out


# ------------------------------------------------------------------ the head of it, before the porch
static func _head(z: Node3D, k: Cd) -> void:
	var fl := Cd.rect2(-7.1, Z0, 7.1, -38.0)
	var disc := Cd.ring(8, 1.9, v2(0, -42.9), PI / 8.0)
	for p: PackedVector2Array in Rooms.cut(fl, [Cd.rect2(-4.5, -39.62, 4.5, -37.0), disc]):
		k.flat(STONE, p, TOP)
	k.flat("pb.star", disc, TOP - 0.004)
	k.flat(STONE, Cd.rect2(-IN, Z0 - W, IN, Z0), TOP)
	k.sol_floor(Cd.rect2(-7.1, Z0, 7.1, -38.0), TOP, 0.9)
	k.sol_floor(Cd.rect2(-IN, Z0 - W, IN, Z0), TOP, 0.9)
	Parts.trodden(k, [v2(0.0, -39.9), v2(-0.1, -43.0), v2(-1.0, -46.0), v2(-IN, -46.7)], 1.0, TOP)
	Parts.trodden(k, [v2(0.0, -39.9), v2(0.1, -43.0), v2(1.0, -46.0), v2(IN, -46.7)], 0.9, TOP)
	var m := y(0.5)
	for s: float in [-1.0, 1.0]:
		var u := -s
		# the wall down to the first flight, and the rail over it as far as the basin's rim
		var line := PackedVector2Array([v2(u * IN, TOP), v2(u * 7.1, TOP)])
		var at := func(d: float) -> float: return TOP + (m - TOP) * (d - IN) / (OUT - IN)
		var poly := PackedVector2Array([v2(u * IN, TOP - 0.4), v2(u * 7.2, float(at.call(7.2)) - 0.4), v2(u * 7.2, TOP + PH), v2(u * IN, TOP + PH)])
		_face(k, _north(Z0), poly, _coat(line, m), [])
		_rail(k, PackedVector3Array([Vector3(s * IN, TOP, Z0), Vector3(s * 7.1, TOP, Z0)]), Vector3(0, 0, 1))
		_post(k, s * IN, TOP, Z0 + P * 0.5, 0.26)
		k.sol_hull(PackedVector3Array([Vector3(s * IN, TOP - 0.6, Z0), Vector3(s * OUT, m - 0.6, Z0), Vector3(s * OUT, TOP, Z0), Vector3(s * IN, TOP, Z0),
			Vector3(s * IN, TOP - 0.6, Z0 + 0.6), Vector3(s * OUT, m - 0.6, Z0 + 0.6), Vector3(s * OUT, TOP, Z0 + 0.6), Vector3(s * IN, TOP, Z0 + 0.6)]))
	z.thing({"id": "land.steps", "p": Vector3(0.0, TOP + 1.0, zf(0) + 0.4), "kind": "look", "reach": 2.8})


## under the basins of the forebuilding (cd_fore.gd `_basin`): on the west terrace the trough their six spouts run into; on the east nobody's, with boards on it
static func _over(z: Node3D, k: Cd, s: float) -> void:
	var m := y(0.5)
	var zn := Z0 - 1.12
	var r := Cd.rect2(minf(s * 10.05, s * 16.1), zn, maxf(s * 10.05, s * 16.1), Z0 - 0.02)
	var inn := Cd.inset(r, 0.15)
	k.prism("cu.sl", r, m, m + 0.62, {"top": false, "bot": false})
	k.band("cu.sl", r, inn, m + 0.62)
	k.prism("cu.sl", inn, m + 0.12, m + 0.62, {"top": false, "bot": false, "in": true})
	k.sol_box(r[0].x, m, r[0].y, r[2].x, m + 0.62, r[2].y)
	# the corner over the terrace, beside the basin
	k.bx("poly", minf(s * 16.42, s * WIDE), -52.0, Z0 - 0.10, maxf(s * 16.42, s * WIDE), -28.70, -38.1, 0.03, "b")
	k.bx(INK, minf(s * 16.40, s * (WIDE + 0.06)), -28.70, Z0 - 0.16, maxf(s * 16.40, s * (WIDE + 0.06)), -28.54, -38.1, 0.02, "b")
	if s < 0.0:
		k.flat("wa.trough", inn, m + 0.50)
		for j in 4:      # (jars somebody has set down)
			var p := Vector3(-10.9 - j * 0.62 - (0.5 if j == 3 else 0.0), m, zn - 0.42 - 0.08 * sin(j * 5.0))
			k.put(Parts.jar(k, [0.52, 0.58, 0.46, 0.55][j], ["ad.#8a5a3c", "ad.#7a4a34", "gz.#1f5a57", "ad.#96684a"][j], ["ad.#6a4430", "ad.#5c3a2a", "gz.nv", "ad.#74503a"][j]), Transform3D(Basis(Vector3.UP, j * 1.7), p))
			k.sol_cyl(p, 0.20, 0.5)
		z.thing({"id": "land.trough", "p": Vector3(-13.2, m + 0.9, zn + 0.3), "kind": "use", "reach": 2.4})
		return
	# (the brother's is dry. Somebody has laid boards over it, set nine cups on them and a kettle beside, and gone across for water)
	k.flat("cu.sl", inn, m + 0.12)
	for j in 3:
		k.bx("oak", 10.3 + j * 0.05, m + 0.62, zn + 0.06 + j * 0.33, 14.1 - j * 0.07, m + 0.665, zn + 0.37 + j * 0.33, 0.006, "b")
	var top := m + 0.665
	k.bx("wo.#7a2f2a", 11.5, top, zn + 0.02, 12.9, top + 0.006, zn + 0.86, 0.0, "b")
	var cup := k.piece("tea_cup")
	cup.lathe("gz.#24466e", PackedVector2Array([v2(0.0, 0.056), v2(0.020, 0.056), v2(0.022, 0.062), v2(0.026, 0.061), v2(0.027, 0.052), v2(0.038, 0.030), v2(0.044, 0.0), v2(0.041, 0.0)]), 14)
	for j in 9:
		k.put("tea_cup", Transform3D(Basis.IDENTITY, Vector3(11.72 + 0.12 * (j % 3) + 0.006 * sin(j * 4.0), top + 0.006, zn + 0.20 + 0.13 * (j / 3))))
	k.lathe_at("gz.wh", v2(12.50, zn + 0.32), PackedVector2Array([v2(0.0, top + 0.012), v2(0.05, top + 0.012), v2(0.085, top + 0.026), v2(0.088, top + 0.024), v2(0.05, top + 0.006), v2(0.0, top + 0.006)]), 20)
	for q: Array in [[12.48, 0.30, 0.0], [12.52, 0.33, 0.001], [12.505, 0.29, 0.004]]:
		k.lathe_at("coin.s", v2(q[0], zn + float(q[1])), PackedVector2Array([v2(0.0, top + 0.0150 + float(q[2])), v2(0.0125, top + 0.0150 + float(q[2])), v2(0.0130, top + 0.0132 + float(q[2]))]), 14)
	var at := Vector3(14.85, m, zn - 0.15)
	k.push(Transform3D(Basis(Vector3.UP, 0.5), at))
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.22), Vector3(cos(a) * 0.13, 0.20, sin(a) * 0.13), Vector3(cos(a) * 0.19, 0.42, sin(a) * 0.19)]), 0.012, 6, true)
	k.lathe("fe", PackedVector2Array([v2(0.0, 0.33), v2(0.12, 0.35), v2(0.21, 0.43), v2(0.24, 0.48), v2(0.26, 0.48), v2(0.255, 0.46)]), 24)
	k.lathe("g.ember", PackedVector2Array([v2(0.215, 0.455), v2(0.12, 0.475), v2(0.0, 0.485)]), 16)
	k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.52), v2(0.11, 0.52), v2(0.155, 0.56), v2(0.165, 0.63), v2(0.135, 0.70), v2(0.075, 0.735), v2(0.070, 0.75), v2(0.045, 0.765), v2(0.012, 0.772), v2(0.018, 0.790), v2(0.0, 0.798)]), 24)
	k.tube("copp.k", PackedVector3Array([Vector3(0.14, 0.60, 0.0), Vector3(0.21, 0.63, 0.0), Vector3(0.245, 0.71, 0.0), Vector3(0.275, 0.735, 0.0)]), [0.030, 0.022, 0.015, 0.012], 10, true)
	k.tube("fe", PackedVector3Array([Vector3(0.0, 0.715, 0.09), Vector3(0.0, 0.85, 0.105), Vector3(0.0, 0.905, 0.0), Vector3(0.0, 0.85, -0.105), Vector3(0.0, 0.715, -0.09)]), 0.007, 6)
	k.pop()
	k.sol_cyl(at, 0.26, 0.8)
	k.put(_stool(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(13.4, m, zn - 0.62)))
	z.thing({"id": "land.tea", "p": Vector3(12.2, m + 0.8, zn + 0.3), "kind": "look", "reach": 2.4})


static func _stool(k: Cd) -> String:
	if k.has_part("tea_stool"):
		return "tea_stool"
	var p := k.piece("tea_stool")
	p.lathe("oak", PackedVector2Array([v2(0.0, 0.36), v2(0.165, 0.36), v2(0.175, 0.35), v2(0.175, 0.325), v2(0.16, 0.315), v2(0.0, 0.315)]), 20)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("oak", PackedVector3Array([Vector3(cos(a) * 0.165, 0.0, sin(a) * 0.165), Vector3(cos(a) * 0.105, 0.32, sin(a) * 0.105)]), [0.017, 0.021], 8, true)
	p.sol_cyl(Vector3.ZERO, 0.17, 0.36)
	return "tea_stool"


# ------------------------------------------------------------------ the foot
static func _foot(z: Node3D, k: Cd) -> void:
	var b := y(N)
	var out := EDGE
	for s: float in [-1.0, 1.0]:
		_floor(k, Cd.rect2(minf(s * 0.27, s * END), out, maxf(s * 0.27, s * END), ZE), b, 0.55, "pb.star")
	k.sol_floor(Cd.rect2(-END, out, END, ZE), b, 1.2)
	# round the square a kerb one can sit on, but for where the road comes in
	for s: float in [-1.0, 1.0]:
		k.sb("poly", minf(s * END, s * (END + 0.5)), b - 2.0, out, maxf(s * END, s * (END + 0.5)), b + 0.40, ZE - 0.02, 0.03, "b")
		k.sb("poly", minf(s * 6.2, s * (END + 0.5)), b - 2.0, out - 0.5, maxf(s * 6.2, s * (END + 0.5)), b + 0.40, out, 0.03, "b")
		k.bx("cu.sl", minf(s * (END - 0.03), s * (END + 0.54)), b + 0.40, out - 0.54, maxf(s * (END - 0.03), s * (END + 0.54)), b + 0.47, ZE - 0.02, 0.02, "b")
		k.bx("cu.sl", minf(s * 6.14, s * (END - 0.03)), b + 0.40, out - 0.54, maxf(s * 6.14, s * (END - 0.03)), b + 0.47, out + 0.03, 0.02, "b")
		# at either side of the road's end a post with a wheel on it
		var x := s * 6.0
		k.prism("poly", Cd.ring(8, 0.62, v2(x, out - 0.25), PI / 8.0), b - 1.8, b + 0.8, {"bot": false})
		k.put(Parts.chorten(k, 2.6, "pt.wh", "gilt"), Transform3D(Basis.IDENTITY, Vector3(x, b + 0.8, out - 0.25)))
		k.sol_cyl(Vector3(x, b - 1.0, out - 0.25), 0.62, 4.4)
	# one step down to the road, half of it in its dust
	k.bx(STONE, -5.5, b - 0.60, out - 0.40, 5.5, b - 0.075, out, 0.012, "bs")
	k.quad(STONE, Vector3(-5.5, b - 0.18, out), Vector3(5.5, b - 0.18, out), Vector3(5.5, b, out), Vector3(-5.5, b, out), Vector3(0, 0, -1))
	k.sol_hull(PackedVector3Array([Vector3(-5.5, b, out), Vector3(5.5, b, out), Vector3(-5.5, b - 0.35, out - 0.72), Vector3(5.5, b - 0.35, out - 0.72), Vector3(-5.5, b - 1.2, out), Vector3(5.5, b - 1.2, out), Vector3(-5.5, b - 1.2, out - 0.72), Vector3(5.5, b - 1.2, out - 0.72)]))
	# what the seven leave over: a spout in the wall and a long trough for the beasts, which go no further
	for s: float in [1.0]:
		var r := Cd.rect2(4.3, ZE - 1.0, 9.5, ZE - 0.05)
		var inn := Cd.inset(r, 0.14)
		k.prism("cu.sl", r, b, b + 0.66, {"top": false, "bot": false})
		k.band("basp", r, inn, b + 0.66)      # (polished)
		k.prism("cu.sl", inn, b + 0.1, b + 0.66, {"top": false, "bot": false, "in": true})
		k.flat("wa.trough", inn, b + 0.55)
		k.sol_box(4.3, b, ZE - 1.0, 9.5, b + 0.66, ZE - 0.05)
		k.tube("bron", PackedVector3Array([Vector3(6.9, b + 1.02, ZE + 0.02), Vector3(6.9, b + 1.03, ZE - 0.30), Vector3(6.9, b + 0.96, ZE - 0.44)]), [0.07, 0.055, 0.05], 10, true)
		var f := Flow.new()
		f.arc(Vector3(6.9, b + 0.95, ZE - 0.45), Vector3(0, 0.0, -0.4), b + 0.56, 0.03, 0.05, 6, 8)
		f.build(z, "Beasts", {"rate": 1.4, "far": 60.0})
	z.thing({"id": "land.beasts", "p": Vector3(6.9, b + 0.9, ZE - 0.7), "kind": "look", "reach": 2.6})
