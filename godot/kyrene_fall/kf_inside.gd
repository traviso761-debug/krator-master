extends RefCounted
## Inside the main wreck (openworld/kyrene-fall/PLAN.md section 4c), true scale. One way up: the fallen sun tube, a 68 m pipe lying from the
## sand to the hub at 16 degrees, a walk of 2.4 km; then the hub chamber, 670 m over the desert, its lamp, galleries and bulkhead.
## On the south-east wall a valley floor now stands on edge, its town hanging off it, the rest of the town in a slope of rubble at the foot.

const HUB_S := 1000.0
const HUB_R := 260.0
const BACK_S := 1420.0                      # the bulkhead
const DECK := 27.0                          # the deck lies this far under the tube's axis

var h: Node3D
var mouth := 0.78                           # how far down the tube the deck meets the sand: found in build()


func axis(t: float) -> Vector3:                                                 # 0 at the hub, 1 at the buried end
	return h._p(lerpf(HUB_S, -2000.0, t), lerpf(0.0, 420.0, t), lerpf(h.CY, -160.0, t))


func deck(t: float) -> Vector3:
	return axis(t) - Vector3(0, DECK, 0)


func build(host: Node3D, sh: RefCounted, g: Dictionary) -> void:
	h = host
	for k in 4000:
		mouth = 0.70 + k * 0.00006
		var p := deck(mouth)
		if p.y < h.height(p.x, p.z) + 0.1:
			break
	_tube(sh)
	_hub(sh)
	_hanging_town(sh, g)


func _tube(sh: RefCounted) -> void:
	var a := axis(0.0)
	var b := axis(1.0)
	var f := (b - a).normalized()
	var u := Vector3.UP.cross(f).normalized() * 34.0
	var v := f.cross(u)
	var nu := 380
	sh.build({"nu": nu, "nv": 24, "wrap": true,
		"pos": func(i: int, j: int) -> Vector3: return a.lerp(b, float(i) / nu) + (u * cos(TAU * j / 24) + v * sin(TAU * j / 24)) * (1.0 + 0.10 * (h._r(i, j, "tube") - 0.5)),
		"gone": func(i: int, j: int) -> float:
			var t := float(i) / nu
			return 0.42 + 0.7 * exp(-pow((t - mouth - 0.008) / 0.022, 2.0)) + 1.5 * h._noise.get_noise_2d(i * 60.0, j * 70.0) - (0.16 if sin(TAU * j / 24) * signf(v.y) < -0.5 else 0.0),
		"anchor": func(q: Vector3, i: int, _j: int) -> bool: return i == 0 or q.y < h.height(q.x, q.z) - 1.0,
		"skin": 0.60, "rib": 0.95, "ru": 4, "rv": 4, "mu": 20, "wu": 1.6, "wv": 1.4, "mw": 4.0})
	var n := 200                                                                # the deck: a 7 m service way, down to one girder where it has rusted through
	for i in n:
		var p := deck(mouth * i / n)
		var q := deck(mouth * (i + 1) / n)
		var o := (q - p) * 0.02
		var thin: bool = i > 2 and h._r(i, 0, "deck") < 0.16
		sh.beam(p - o - Vector3(0, 0.4, 0), q + o - Vector3(0, 0.4, 0), 1.8 if thin else 7.0, Color(0, 0.15, 0), 0.8)
		var side := Vector3.UP.cross((q - p).normalized()).normalized()
		sh.beam(p + side * 20.0 - Vector3(0, 0.6, 0), p - side * 20.0 - Vector3(0, 0.6, 0), 0.9)      # the cross-girder it lies on, wall to wall
		if not thin and h._r(i, 1, "deck") < 0.7:
			for w in [-3.4, 3.4]:
				sh.beam(p + side * w, p + side * w + Vector3(0, 1.1, 0), 0.10)
				sh.beam(p + side * w + Vector3(0, 1.1, 0), q + side * w + Vector3(0, 1.1, 0), 0.09)


func _disc(s: float, c: float, y: float) -> Vector3:
	return h._p(s, c, h.CY - DECK + y)


func _hub(sh: RefCounted) -> void:
	var pos := func(i: int, j: int) -> Vector3: return _disc(HUB_S + 10.0 * i, -240.0 + 10.0 * j, 0.0)
	sh.build({"nu": 42, "nv": 48, "pos": pos,                                   # the chamber floor, fallen in on both sides of the way through
		"gone": func(i: int, j: int) -> float:
			if absi(j - 24) <= 2 or (i >= 34 and i <= 37) or (j >= 41 and j <= 45):
				return 0.0
			return 0.30 + 1.3 * h._noise.get_noise_2d(i * 75.0 + 300.0, j * 75.0),
		"soil": func(i: int, j: int) -> float: return 0.35 * h._r(i / 3, j / 3, "drift"),
		"anchor": func(_q: Vector3, _i: int, j: int) -> bool: return j == 0 or j == 48, "skin": 0.50, "rib": 0.8, "ru": 3, "rv": 6, "wu": 1.6, "wv": 1.6})
	sh.beam(deck(0.005) - Vector3(0, 0.4, 0), _disc(HUB_S + 1.0, 0.0, 0.42), 7.0, Color(0, 0.15, 0), 0.8)      # a plate up over the door sill
	for k in 15:                                                                # deep girders under it, wall to wall
		var s := HUB_S + 30.0 * k
		sh.beam(_disc(s, -256.0, -5.0), _disc(s, 256.0, -5.0), 3.0, Color(0, 0, 0), 8.0)
	for lv in [1, 2]:                                                           # two galleries along both walls, and the ramps to them on the right
		var y: float = 45.0 * lv
		var edge := sqrt(HUB_R * HUB_R - pow(y - DECK, 2.0))
		for side in [-1.0, 1.0]:
			for k in 21:
				if side < 0.0 and h._r(k, lv, "gal") < 0.3:
					continue
				var c: float = side * (edge - 13.0)
				sh.beam(_disc(HUB_S + 20.0 * k, c, y - 0.4), _disc(HUB_S + 20.0 * k + 20.3, c, y - 0.4), 26.0, Color(0, 0.2, 0), 0.8)
				sh.beam(_disc(HUB_S + 20.0 * k, side * (edge - 26.0), y - 0.6), _disc(HUB_S + 20.0 * k, side * (edge + 2.0), y - 14.0), 1.2)
				sh.beam(_disc(HUB_S + 20.0 * k, side * (edge - 26.0), y + 1.2), _disc(HUB_S + 20.0 * k + 20.0, side * (edge - 26.0), y + 1.2), 0.16)
	for r in ramps():
		sh.beam(r[0] - Vector3(0, 0.4, 0), r[1] - Vector3(0, 0.4, 0), 9.0, Color(0, 0.2, 0), 0.8)
	var land := landing()                                                       # and the landing between them, clear of both
	sh.beam(land[0] - Vector3(0, 0.4, 0), land[1] - Vector3(0, 0.4, 0), 12.0, Color(0, 0.2, 0), 0.8)
	# the lamp that lit the sun tube: a cage 70 m in radius on eight struts, its glass long gone
	var o: Vector3 = _disc(HUB_S + 210.0, 0.0, 95.0)
	var ball := func(i: int, j: int) -> Vector3:
		var th := PI * i / 16.0
		var ph := TAU * j / 28.0
		return o + (Vector3(h._ax.x, 0, h._ax.y) * cos(th) + Vector3(h._side.x, 0, h._side.y) * sin(th) * cos(ph) + Vector3.UP * sin(th) * sin(ph)) * 70.0
	sh.build({"nu": 16, "nv": 28, "wrap": true, "pos": ball, "gone": func(i: int, j: int) -> float: return 0.45 + 1.4 * h._noise.get_noise_2d(i * 110.0, j * 110.0 + 900.0),
		"anchor": func(_q: Vector3, i: int, _j: int) -> bool: return i == 0 or i == 16, "skin": 0.36, "rib": 0.95, "ru": 1, "rv": 2, "mu": 4, "wu": 1.0, "wv": 1.3, "mw": 3.0})
	for k in 8:
		var a := TAU * k / 8.0 + 0.42
		var d := Vector3(h._side.x, 0, h._side.y) * cos(a) + Vector3.UP * sin(a)
		var centre: Vector3 = h._p(HUB_S + 210.0, 0.0, h.CY)
		sh.beam(o + d * 66.0, centre + d * 258.0, 5.0)
	var wall := func(i: int, j: int) -> Vector3:                                # the bulkhead, with its one doorway
		var r := HUB_R * i / 20.0
		return h._p(BACK_S + 6.0 * h._noise.get_noise_2d(i * 40.0, j * 40.0), r * cos(TAU * j / 48.0), h.CY + r * sin(TAU * j / 48.0))
	sh.build({"nu": 20, "nv": 48, "wrap": true, "pos": wall, "gone": func(i: int, j: int) -> float: return 1.5 if i < 3 else 0.28 + 1.1 * h._noise.get_noise_2d(i * 90.0, j * 60.0 + 500.0),
		"anchor": func(_q: Vector3, i: int, _j: int) -> bool: return i == 20, "skin": 0.55, "rib": 0.9, "ru": 4, "rv": 4, "wu": 2.4, "wv": 3.0})
	for k in 60:                                                                # what fell from above: cabinets, ducting, frames
		var s: float = HUB_S + 25.0 + 380.0 * h._r(k, 1, "junk")
		var c: float = 215.0 * (h._r(k, 2, "junk") * 2.0 - 1.0)
		if absf(c) < 32.0 or c > 140.0 or s > 1310.0:                             # clear of the way through and the ramps
			continue
		var p := _disc(s, c, 0.0)
		var w := Vector3(h._r(k, 3, "junk") - 0.5, 0.15 * h._r(k, 5, "junk"), h._r(k, 4, "junk") - 0.5).normalized()
		sh.beam(p, p + w * (4.0 + 14.0 * h._r(k, 6, "junk")), 2.0 + 3.0 * h._r(k, 7, "junk"), Color(0, 0, 0), 2.0 + 5.0 * h._r(k, 8, "junk"))


## floor to the first gallery, first to second: each a straight 15 degree ramp
func ramps() -> Array:
	var e1 := sqrt(HUB_R * HUB_R - pow(45.0 - DECK, 2.0)) - 32.0
	var e2 := sqrt(HUB_R * HUB_R - pow(90.0 - DECK, 2.0)) - 30.0
	return [[_disc(1350.0, 190.0, 0.0), _disc(1180.0, e1, 45.0)], [_disc(1180.0, e1 - 12.0, 45.0), _disc(1350.0, e2, 90.0)]]


func landing() -> Array:
	var e1 := sqrt(HUB_R * HUB_R - pow(45.0 - DECK, 2.0)) - 32.0
	return [_disc(1174.0, e1 + 8.0, 45.0), _disc(1174.0, e1 - 18.0, 45.0)]


## the way in, a point every 2 m: up the tube, over the chamber floor, up both ramps to the high gallery
func route() -> PackedVector3Array:
	var out := PackedVector3Array()
	var legs := [deck(mouth), deck(0.0), _disc(1355.0, 0.0, 0.0), _disc(1355.0, 190.0, 0.0)]
	var e1 := sqrt(HUB_R * HUB_R - pow(45.0 - DECK, 2.0)) - 32.0
	var up := ramps()
	legs.append_array([up[0][0], up[0][1], _disc(1174.0, e1, 45.0), _disc(1174.0, e1 - 12.0, 45.0), up[1][0], up[1][1]])
	for k in legs.size() - 1:
		var n := maxi(1, int(legs[k].distance_to(legs[k + 1]) / 2.0))
		for i in n:
			out.append(legs[k].lerp(legs[k + 1], float(i) / n))
	out.append(legs[-1])
	return out


## the valley that ended up as a wall: houses standing out of it sideways wherever its floor still holds
func _hanging_town(sh: RefCounted, g: Dictionary) -> void:
	var n := 0
	for i in range(12, 98):
		for j in range(44, 78):
			if j % 4 == 0 or i % 5 == 0 or h._r(i, j, "hang") < 0.35 or not g.up.has(i * g.w + j) or not g.up.has(i * g.w + j + 1):
				continue
			var p: Vector3 = (g.pts[i * g.w + j] + g.pts[(i + 1) * g.w + j + 1]) * 0.5
			var along: Vector3 = (g.pts[(i + 1) * g.w + j] - g.pts[i * g.w + j]).normalized()
			var up: Vector3 = along.cross(g.pts[i * g.w + j + 1] - g.pts[i * g.w + j]).normalized()
			if up.dot(h._p(h.TAIL + 50.0 * i, 0.0, h.CY) - p) < 0.0:
				up = -up                                                        # its old up: toward the axis
			h._shell_house(sh, p, Basis(along, up, along.cross(up)), 1000 + i, j, 1.5)
			n += 1
	var m := 0
	for k in 420:                                                               # and what let go, in a slope at the foot
		var s := lerpf(-2900.0, 1300.0, h._r(k, 1, "talus"))
		var out := 620.0 * pow(h._r(k, 2, "talus"), 1.6)
		var w: Vector2 = h._xz(s, 3010.0 - out)
		var y: float = h.height(w.x, w.y)
		var b := Basis.from_euler(Vector3(1.3 * (h._r(k, 3, "talus") - 0.5), TAU * h._r(k, 4, "talus"), 1.3 * (h._r(k, 5, "talus") - 0.5)))
		h._shell_house(sh, Vector3(w.x, y - 2.0, w.y), b, 2000 + k, 7, 0.8 + h._r(k, 6, "talus"))
		m += 1
	print("inside the wreck: %d houses hanging on the wall, %d in the rubble under it, a way in of %d m" % [n, m, route().size() * 2])
