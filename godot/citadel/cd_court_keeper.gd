extends RefCounted
## THE KEEPER OF WATERS (court.keeper). She lives over the shaft to the Sunless Sea. Her room is round, and its middle is a hole: above it one in the roof, below it eight metres of rock
## and then black water, so that what rains in at the top goes where it belongs. Round the hole goes the stair; half the floor lies over it and half is only a way along the wall, to her
## eight valves. What the sea writes with its pen she has pasted up: one strip of paper, a hand wide, that begins behind the door at the skirting and goes round and round, and by now has
## got into the dome. Past its end there is bare lime.
## Axes: the great court's (cd_z_court.gd): the room's box is x -68..-59, z 13.4..23.4, the floor y 0, the sea at -8. `out` draws what stands over its roof (the world's axes, for
## cd_shell_court.gd). The strip itself is a shader's (cd_tide.gdshader); `lap` says how far along it a place is.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const House := preload("res://citadel/cd_house.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Small := preload("res://citadel/cd_vizier_ledgers.gd")
const Sea := preload("res://citadel/cd_z_sea.gd")
const DAY := Color(0.95, 0.97, 1.0)
const TALLOW := Color(1.0, 0.87, 0.68)
const EVE := {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.0}
const OAK := "oak"
const DARK := "oak.d"
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl"}
const C := Vector2(-63.5, 18.4)
const R := 4.36                          # the wall
const SPRING := 2.90                     # so high it goes up straight ...
const RHO := 3.31                        # ... and then over, in a quarter of a circle, to the edge of the eye
const EYE := R - RHO
const RIM := 8.20                        # the upper edge of the eye's kerb, over the roof
const SKIRT := 0.12
const KERB := "cu.#8b8578"
const HIGH := 0.20                       # a strip of paper
const BEAT := 0.075                      # a breath of the sea on it: twelve hours
const SEAM := -0.42                      # the angle at which it begins, behind the door
const HEAD := Sea.SHAFT_FROM + Sea.SHAFT_TURN * Sea.SHAFT_STEPS + TAU * 2.0      # where the stair comes up
const OPEN := 3.66                       # and over so much of its way there is no floor, or one could not stand upright on it
const NEAR := 1.96                       # the hole: its edge where the floor lies over the stair (so far back that one sees the water past it) ...
const WIDE := 2.54                       # ... and where it does not
const DESK := 1.31                       # what stands where: its angle (0 east, a quarter turn south)
const PEN := 1.92
const SILL := 0.42                       # so much of the way round is the landing at the head of the stair
const BED := 2.27
const LADDER := 0.42


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func at(a: float, r: float, y := 0.0) -> Vector3:
	return Vector3(C.x + cos(a) * r, y, C.y + sin(a) * r)


## how deep the sea breathes at an hour (counted from the first), -1 to 1: the line on her walls
static func tide(hours: float) -> float:
	var t := hours / 12.0
	return (sin(TAU * fposmod(t, 1.0)) + 0.42 * sin(TAU * fposmod(t * 1.0345 + 0.19, 1.0)) + 0.20 * sin(TAU * fposmod(t * 0.5 + 0.06, 1.0))) / 1.62


## how many times the strip has gone round when it passes a place: at the angle a, l metres up along the wall (and on over the dome)
static func lap(a: float, l: float) -> float:
	var phi := fposmod((a - SEAM) / TAU, 1.0)
	return floorf(l / HIGH - phi) + phi


## and how many breaths there are on it up to there (the same sum as in the shader)
static func breaths(q: float) -> float:
	var l := (q + 0.5) * HIGH
	var l0 := SPRING - SKIRT
	var th := maxf(0.0, (l - l0) / RHO)
	return TAU / (BEAT * HIGH) * (R * minf(l, l0) + (R - RHO) * maxf(l - l0, 0.0) + RHO * RHO * sin(th))


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	# the box round it: of that one sees nothing but the doorway
	var r := Rooms.dress(z, "court.keeper", {"bands": [], "door": {"w": {"head": "flat", "orders": [], "rev": "lime.w", "sill": "old.d"}}, "ceil": {"k": "none"}})
	_shell(z, k)
	_floor(z, k)
	_valves(z, k)
	_pen(z, k)
	_desk(z, k)
	_pasting(z, k)
	# how she lives
	var b := at(BED, 3.52)
	var turn := rad_to_deg(atan2(-sin(BED), cos(BED)))
	Rooms.furnish(z, r, [["xanadu_common_bed", b.x - C.x, b.z - C.y, turn]], PALE)
	var h := at(2.66, 3.86)
	Rooms.furnish(z, r, [["xanadu_common_chest", h.x - C.x, h.z - C.y, rad_to_deg(atan2(-cos(2.66), -sin(2.66)))]], PALE)
	z.bounce(Vector3(C.x, 3.25, C.y), Vector3(9.6, 7.1, 10.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(C.x, 3.0, C.y), Vector3(9.0, 6.6, 9.0), {"interior": true, "ambc": Color(0.62, 0.64, 0.64), "ambe": 0.14, "off": Vector3(1.6, -1.0, 1.9)})
	z.thing({"id": "court.keeper.sea", "p": at(0.72, 4.2, 1.75), "kind": "read", "reach": 3.4})
	z.thing({"id": "court.keeper.shaft", "p": at(1.45, 1.5, 0.3), "kind": "look", "reach": 3.0})
	z.thing({"id": "court.keeper.eye", "p": Vector3(C.x, 4.3, C.y), "kind": "look", "reach": 4.2})


# ------------------------------------------------------------------ what is round it
static func _shell(z: Node3D, k: Cd) -> void:
	# the door's case stands out of the wall, whose curve runs past it
	var z0 := 17.45
	var z1 := 18.55
	for q: Array in [[z0 - 0.13, z0], [z1, z1 + 0.13]]:
		k.bx(DARK, -59.38, 0.0, q[0], -58.985, 2.20, q[1], 0.006, "be")
	k.bx(DARK, -59.40, 2.20, z0 - 0.17, -58.985, 2.36, z1 + 0.17, 0.008, "e")
	k.flat("old.d", Cd.rect2(-59.42, z0 - 0.02, -58.98, z1 + 0.02), 0.003)
	var lo := asin((z0 - 0.07 - C.y) / R)
	var hi := asin((z1 + 0.07 - C.y) / R)
	var gap := Cd.rect2((lo - SEAM) * R, -0.5, (hi - SEAM) * R, 2.28)
	var strip: String = z.mats.call("like", "keeper.strip", "tide", {"round_": Vector4(C.x, C.y, R, RHO), "rise_": Vector2(SKIRT, SPRING), "seam": SEAM, "upto": reached(), "calm": quiet(), "beat": BEAT, "high": HIGH, "lime": Vector3(0.080, 0.195, 0.265)})
	Rooms.bent(k, strip, C, R, SEAM, 0.0, TAU * R, SKIRT, SPRING, [gap], 0.28)
	k.arc("old.d", C, R - 0.028, R + 0.05, hi, lo + TAU, SKIRT, SKIRT, 84, {"under": "", "edge": "old.d", "solid": false})
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.y)))
	var prof := PackedVector2Array()
	for j in 25:
		var th := PI * 0.5 * j / 24.0
		prof.append(v2(R - RHO + RHO * cos(th), SPRING + RHO * sin(th)))
	k.lathe(strip, prof, 96, 0.0, TAU, true)
	k.lathe("lime.w", PackedVector2Array([v2(EYE + 0.001, SPRING + RHO), v2(EYE + 0.001, RIM)]), 64, 0.0, TAU, true)
	var over: Cd = z.sh      # (a light in the eye would come through the dome from behind)
	over.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.y)))
	over.lathe("shade", PackedVector2Array([v2(R + 0.10, 0.0), v2(R + 0.10, SPRING), v2(R - 0.42 + 0.10, SPRING + RHO * 0.55), v2(R - RHO * 0.55, SPRING + RHO * 0.90), v2(EYE + 0.05, SPRING + RHO + 0.03), v2(EYE + 0.05, RIM - 0.02)]), 40)
	over.pop()
	k.lathe("cu.sl", PackedVector2Array([v2(EYE + 0.10, SPRING + RHO - 0.012), v2(EYE + 0.09, SPRING + RHO - 0.030), v2(EYE - 0.018, SPRING + RHO - 0.030), v2(EYE - 0.022, SPRING + RHO + 0.05), v2(EYE + 0.002, SPRING + RHO + 0.055)]), 64)
	k.pop()
	# what one cannot walk through
	var n := 24
	for j in n:
		var a0 := hi + 0.02 + (lo + TAU - hi - 0.04) * j / n
		var a1 := hi + 0.02 + (lo + TAU - hi - 0.04) * (j + 1) / n
		var L := k.on_wall(v2(cos(a0), sin(a0)) * (R + 0.02) + C, v2(cos(a1), sin(a1)) * (R + 0.02) + C, C, 0.0)
		k.sol_box(-0.02, 0.0, -0.30, L + 0.02, 3.2, 0.0)
		k.pop()
	k.sol_box(-59.38, 0.0, z0 - 0.45, -58.9, 2.6, z0)
	k.sol_box(-59.38, 0.0, z1, -58.9, 2.6, z1 + 0.45)
	# the light: by the eye, and no other way
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-68.6, 12.8, -58.4, 24.0), [Cd.ring(24, EYE + 0.02, C)]):
		(z.sh as Cd).flat("shade", q, 7.30, true)
	z.spot(Vector3(C.x, 6.98, C.y), Vector3(C.x, 0.0, C.y), DAY, 9.0, 12.0, 78.0, {"role": "day", "shadow": true, "size": 0.55, "gi": 1.2, "fog": 0.5, "edge": 1.3, "spec": 0.0, "name": "KeepersEye"})      # (a round light: a square one in a round hole draws four bows on the dome)
	z.omni(Vector3(C.x, 2.4, C.y), DAY, 2.0, 8.5, {"role": "day", "gi": 0.0, "nogi": true, "fog": 0.0, "spec": 0.0, "name": "OffTheFloor"})
	z.spot(Vector3(C.x, RIM + 0.6, C.y), Vector3(C.x, -8.0, C.y), DAY, 3.0, 20.0, 6.6, {"role": "day", "shadow": true, "gi": 0.3, "fog": 7.0, "edge": 1.4, "spec": 0.0, "name": "KeepersWell"})


## the hole, its edge, and the rings that go out from it
static func _floor(z: Node3D, k: Cd) -> void:
	var a0 := HEAD + OPEN - TAU
	var a1 := HEAD
	k.arc("flag.w", C, NEAR, R + 0.06, a0, a1 - SILL, 0.0, 0.30, 34, {"under": "lime.w", "edge": "old.d"})
	k.arc("flag.w", C, 1.46, R + 0.06, a1 - SILL, a1, 0.0, 0.30, 8, {"under": "lime.w", "edge": "old.d"})
	k.arc("flag.w", C, WIDE, R + 0.06, a1, a1 + OPEN, 0.0, 0.30, 56, {"under": "", "edge": "old.d"})
	for q: Array in [[NEAR, a0, a1 - SILL, 34], [1.46, a1 - SILL, a1, 8], [WIDE, a1 + 0.05, a1 + OPEN, 56]]:
		k.arc(KERB, C, float(q[0]) - 0.012, float(q[0]) + 0.10, q[1], q[2], 0.045, 0.075, q[3], {"under": "", "edge": KERB, "outer": true, "solid": false})
	for q: Array in [[a0, NEAR, WIDE, 1.0], [a1 - SILL, 1.46, NEAR, 1.0]]:
		k.push(Transform3D(Basis(Vector3.UP, -float(q[0])), Vector3(C.x, 0, C.y)))
		k.bx(KERB, float(q[1]) - 0.012, -0.03, -0.012, float(q[2]) + 0.10, 0.0452, 0.10, 0.0, "b")
		k.pop()
	# five beams of oak under what lies over the stair
	for j in 5:
		var a := lerpf(a0 + 0.22, a1 - SILL - 0.16, j / 4.0)
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(C.x, 0, C.y)))
		k.bx("oak.d", NEAR - 0.05, -0.46, -0.07, 2.62, -0.298, 0.07, 0.01, "te")
		k.pop()
	# rings, as they go out from something that has fallen in: the farther the wider apart
	var gaps := 0.24
	var r := NEAR + 0.36
	while r < R - 0.16:
		var from := a0 if r < WIDE + 0.22 else 0.0
		var to := a1 if r < WIDE + 0.22 else TAU
		var n := 48 if to < TAU else 84
		var l := PackedVector3Array()
		var o := PackedVector3Array()
		for j in n + 1:
			var a := lerpf(from + (0.10 if to < TAU else 0.0), to, float(j) / n)
			l.append(at(a, r, 0.003))
			o.append(at(a, r + 0.034, 0.003))
		k.ribbon("cu.#2c4450", l, o)
		r += gaps
		gaps *= 1.22
	# the rail
	var pts := PackedVector3Array()
	for j in 5:
		pts.append(at(lerpf(a1, a1 - SILL + 0.03, j / 4.0), 1.50))
	pts.append(at(a1 - SILL + 0.02, NEAR + 0.03))
	for j in 17:
		pts.append(at(lerpf(a1 - SILL - 0.02, a0 + 0.03, j / 16.0), NEAR + 0.035))
	pts.append(at(a0 + 0.02, WIDE + 0.03))
	for j in range(1, 27):
		pts.append(at(lerpf(a0, a0 - OPEN + 0.10, j / 26.0), WIDE + 0.04))
	k.handrail("bron.d", pts, 0.62, 0.019, 0.96)
	# under it the rock and the stair, for whoever looks down from here while the sea itself is not drawn
	var down: Cd = z.stand_in("sea")
	down.push(Transform3D(Basis.IDENTITY, Vector3(0, -7.0, 0)))
	Sea.shaft(down, C, 7.0, "wa.black")
	down.pop()
	down.cols.clear()
	z.area(at(a0 - OPEN * 0.5, 1.2, -0.40), Vector3.DOWN, 1.9, 1.9, DAY, 4.2, 9.5, {"role": "day", "shadow": true, "gi": 0.6, "fog": 0.4, "spec": 0.0, "name": "KeepersShaft"})
	z.probe(Vector3(C.x, -4.1, C.y), Vector3(5.6, 7.9, 5.6), {"interior": true, "ambc": Color(0.5, 0.6, 0.62), "ambe": 0.05, "off": Vector3(0, -3.3, 0)})
	z.hears("lap", Vector3(C.x, -1.0, C.y), 33.0)


# ------------------------------------------------------------------ what she works with
## the eight wheels, all alike, each its number in nails; beside each a glass shows how much it lets run
static func _valves(z: Node3D, k: Cd) -> void:
	var step := 0.232
	var mid := -PI * 0.5 - 0.02
	var main := PackedVector3Array()
	for j in 25:
		main.append(at(mid + (j / 24.0 - 0.5) * step * 8.4, R - 0.20, 0.42))
	k.tube("pipe", main, 0.115, 18, true)
	for j in 8:
		var a := mid + (j - 3.5) * step
		k.push(Cd.facing_in(a, 0.0, R, C))
		k.tube("bron", PackedVector3Array([Vector3(-0.10, 0.42, 0.20), Vector3(0.10, 0.42, 0.20)]), 0.132, 18, true)
		k.tube("pipe", PackedVector3Array([Vector3(0, 0.42, 0.20), Vector3(0, 2.62, 0.20), Vector3(0, 2.73, 0.16), Vector3(0, 2.78, 0.06), Vector3(0, 2.78, -0.03)]), 0.050, 14)
		k.tube("bron", PackedVector3Array([Vector3(0, 2.78, 0.0), Vector3(0, 2.78, 0.022)]), 0.085, 16, true)
		k.tube("bron", PackedVector3Array([Vector3(0, 1.10, 0.20), Vector3(0, 1.32, 0.20)]), 0.088, 16, true)
		k.tube("bron", PackedVector3Array([Vector3(0, 1.21, 0.20), Vector3(0, 1.21, 0.42)]), 0.020, 8)
		k.put(k.wheel_part("bron", 6, 0.10), Transform3D(Basis(Vector3(0, 0, 1), j * 0.41).scaled(Vector3.ONE * 0.22), Vector3(0, 1.21, 0.40)))
		var full := 0.10 + 0.80 * fposmod(j * 0.377 + 0.2, 1.0)
		k.tube("glass", PackedVector3Array([Vector3(0.30, 1.0, 0.16), Vector3(0.30, 2.0, 0.16)]), 0.026, 12, true)
		k.tube("cu.#1c2a30", PackedVector3Array([Vector3(0.30, 1.005, 0.16), Vector3(0.30, 1.0 + 0.95 * full, 0.16)]), 0.019, 10, true)
		for y: float in [0.98, 2.0]:
			k.tube("bron", PackedVector3Array([Vector3(0.30, y - 0.02, 0.16), Vector3(0.30, y + 0.04, 0.16)]), 0.034, 12, true)
			k.tube("bron", PackedVector3Array([Vector3(0.30, y + 0.01, 0.16), Vector3(0.03, y + 0.01, 0.19)]), 0.009, 6)
		k.bx("bron.d", -0.085, 2.22, 0.245, 0.085, 2.36, 0.256, 0.003)
		for i in j + 1:
			k.lathe_z("tin", Vector3(-0.051 + 0.034 * (i % 4), 2.31 - 0.040 * (i / 4), 0.255), 0.0085, 0.005, 8)
		k.tube("iron", PackedVector3Array([Vector3(0, 2.29, 0.20), Vector3(0, 2.29, 0.25)]), 0.02, 6)
		k.sol_box(-0.50, 0.0, 0.0, 0.50, 2.4, 0.45)
		k.pop()
	z.thing({"id": "court.valves", "p": at(mid + step * 0.5, R - 0.42, 1.21), "kind": "use", "reach": 2.4})


## the pen: a wire over two wheels to a float on the sea, a drum of paper that a clock turns round
static func _pen(z: Node3D, k: Cd) -> void:
	var o := at(PEN, 2.44)
	k.push(Transform3D(Basis(Vector3.UP, PI - PEN), o))      # (x toward the hole)
	k.bx("old.d", -0.24, 0.0, -0.24, 0.24, 0.80, 0.24, 0.012, "b")
	k.bx("bron.d", -0.20, 0.80, -0.20, 0.20, 0.93, 0.20, 0.008, "b")
	k.lathe("bron", PackedVector2Array([v2(0.155, 0.93), v2(0.155, 0.945), v2(0.142, 0.948)]), 32)
	var week: String = z.mats.call("like", "keeper.week", "tide", {"round_": Vector4(o.x, o.z, 0.14, 0.05), "rise_": Vector2(0.945, 9.0), "seam": 0.3, "upto": 9.0, "calm": -99.0, "beat": 0.063, "high": 0.22})
	k.lathe(week, PackedVector2Array([v2(0.140, 0.945), v2(0.140, 1.165)]), 32)
	k.lathe("bron", PackedVector2Array([v2(0.142, 1.162), v2(0.155, 1.165), v2(0.155, 1.180), v2(0.02, 1.184), v2(0.012, 1.24), v2(0.0, 1.245)]), 32)
	for s: float in [-0.13, 0.13]:      # the two rods the pen runs on
		k.tube("tin", PackedVector3Array([Vector3(0.215, 0.90, s), Vector3(0.215, 1.62, s)]), 0.005, 7)
	k.bx("bron", 0.195, 1.60, -0.15, 0.235, 1.63, 0.15, 0.003)
	k.sol_box(-0.26, 0.0, -0.26, 0.26, 1.2, 0.26)
	# an arm of iron, as on a ship; two wheels on it; and the wire goes down between the stair and nothing
	var over := 2.34
	var a := 0.215
	var b := 1.27
	k.tube("fe", PackedVector3Array([Vector3(-0.30, 0.0, 0), Vector3(-0.30, 2.24, 0), Vector3(-0.27, 2.40, 0), Vector3(-0.18, 2.50, 0), Vector3(-0.02, 2.54, 0), Vector3(1.40, 2.54, 0)]), 0.020, 10, true)
	k.lathe_at("fe", v2(-0.30, 0.0), PackedVector2Array([v2(0.075, 0.0), v2(0.07, 0.02), v2(0.03, 0.03), v2(0.026, 0.09)]), 14)
	k.tube("fe", PackedVector3Array([Vector3(-0.29, 1.86, 0), Vector3(0.34, 2.53, 0)]), 0.010, 6)
	_line(k)
	for x: float in [a + 0.06, b - 0.06]:
		k.put(k.wheel_part("bron", 5, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(0.06, 0.06, 0.06)), Vector3(x, over, 0)))
		k.tube("iron", PackedVector3Array([Vector3(x, over, -0.02), Vector3(x, over, 0.02), Vector3(x, over + 0.19, 0.02)]), 0.004, 5)
	k.tube("iron", PackedVector3Array([Vector3(a + 0.06, over + 0.062, 0), Vector3(b - 0.06, over + 0.062, 0)]), 0.0022, 4)
	k.tube("iron", PackedVector3Array([Vector3(b, over, 0), Vector3(b, -7.94, 0)]), 0.0022, 4)
	k.push(Transform3D(Basis.IDENTITY, Vector3(b, -7.98, 0)))
	k.lathe("copp.w", PackedVector2Array([v2(0.135, -0.02), v2(0.13, 0.02), v2(0.09, 0.055), v2(0.03, 0.07), v2(0.0, 0.074)]), 20)
	k.pop()
	var pen := Cd.new()
	pen.bx("bron", -0.018, -0.022, -0.145, 0.018, 0.022, 0.145, 0.003)
	pen.bx("bron.d", -0.020, 0.022, -0.03, 0.020, 0.075, 0.03, 0.003)      # (a weight on it, or the sea would not be able to lower it)
	pen.tube("pt.#a99f8c", PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(-0.045, 0.012, 0.0), Vector3(-0.0725, 0.0, 0.0)]), PackedFloat32Array([0.006, 0.004, 0.0012]), 7, true)
	pen.tube("iron", PackedVector3Array([Vector3(0, 0.075, 0), Vector3(0, over - 1.055, 0)]), 0.0022, 4)
	var node: Node3D = z.mover("Pen", pen, k.xf * Transform3D(Basis.IDENTITY, Vector3(a, 1.055, 0)))
	k.pop()
	z.tick(func(_dt: float) -> void:
		if z.host != null:
			node.position.y = 1.055 + 0.075 * tide(float(z.host.sim_day) * 24.0 + float(z.host.sim_hour)))
	z.thing({"id": "court.keeper.pen", "p": o + Vector3(0, 1.1, 0), "kind": "look", "reach": 2.4})


## her sounding line hangs from the same arm: out of its tub, three times round a cleat on the post, over a wheel of its own, and down
static func _line(k: Cd) -> void:
	var y := 2.54
	k.put(k.wheel_part("bron", 5, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(0.075, 0.075, 0.10)), Vector3(1.06, y - 0.16, 0.10)))
	k.tube("iron", PackedVector3Array([Vector3(1.06, y - 0.16, 0.13), Vector3(1.06, y - 0.16, 0.0), Vector3(1.06, y, 0.0)]), 0.006, 6)
	k.bx("bron", -0.345, 1.10, -0.022, -0.32, 1.28, 0.022, 0.003)
	k.tube("bron", PackedVector3Array([Vector3(-0.37, 1.10, 0), Vector3(-0.37, 1.28, 0)]), 0.011, 8, true)
	var l := PackedVector3Array([Vector3(-0.62, 0.22, 0.10), Vector3(-0.55, 0.55, 0.06), Vector3(-0.42, 1.00, 0.02)])
	for j in 19:      # (an eight, three times)
		var a := TAU * j / 6.0
		l.append(Vector3(-0.372 + 0.0 * a, 1.19 + 0.062 * cos(a * 0.5), 0.016 * sin(a)))
	l.append(Vector3(-0.32, 1.34, 0.03))
	for j in 7:
		var a := PI * (1.0 - j / 6.0)
		l.append(Vector3(1.06 + cos(a) * 0.077, y - 0.16 + sin(a) * 0.077, 0.10))
	l.append(Vector3(1.137, -4.0, 0.10))
	l.append(Vector3(1.137, -8.02, 0.10))
	k.tube("rope", l, 0.0058, 6)
	for j in 5:      # a red rag to every fathom
		var ry := 1.72 - 1.83 * j
		k.tube("wo.#74261f", PackedVector3Array([Vector3(1.137, ry - 0.022, 0.10), Vector3(1.137, ry + 0.022, 0.10)]), 0.0125, 8, true)
		for s: float in [-1.0, 1.0]:
			for e: float in [-1.0, 1.0]:
				k.quad("wo.#74261f", Vector3(1.138, ry, 0.10), Vector3(1.142, ry - 0.105, 0.10 + 0.020 * s), Vector3(1.142, ry - 0.115, 0.10 + 0.042 * s), Vector3(1.138, ry + 0.006, 0.10 + 0.014 * s), Vector3(e, 0, 0))
	k.put(_tub(k), Transform3D(Basis.IDENTITY, Vector3(-0.66, 0.0, 0.10)))
	var coil := PackedVector3Array()
	for j in 85:
		var a := TAU * j / 14.0
		var rr := 0.120 - 0.055 * absf(sin(j * 0.09))
		coil.append(Vector3(-0.66 + cos(a) * rr, 0.150 + 0.0011 * j, 0.10 + sin(a) * rr))
	k.tube("rope", coil, 0.0060, 5)


## a tub of staves with two hoops, and nothing in it
static func _tub(k: Cd) -> String:
	var nm := "keepertub"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("stave", PackedVector2Array([v2(0.150, 0.0), v2(0.172, 0.285), v2(0.158, 0.288), v2(0.158, 0.270), v2(0.140, 0.030)]), 22)
	p.lathe("stave", PackedVector2Array([v2(0.141, 0.031), v2(0.0, 0.031)]), 22)
	for y: float in [0.055, 0.215]:
		p.lathe("iron", PackedVector2Array([v2(0.151 + y * 0.077, y), v2(0.1545 + y * 0.077, y + 0.002), v2(0.1555 + y * 0.077, y + 0.020), v2(0.152 + y * 0.077, y + 0.022)]), 22)
	return nm


## a table that goes along with the wall
static func _desk(z: Node3D, k: Cd) -> void:
	var a0 := DESK - 0.44
	var a1 := DESK + 0.40
	k.arc(OAK, C, 3.64, 4.30, a0, a1, 0.752, 0.045, 16, {"under": DARK, "edge": DARK, "solid": false})
	k.arc(DARK, C, 4.02, 4.22, a0 + 0.03, a1 - 0.03, 0.22, 0.03, 14, {"solid": false})
	for a: float in [a0 + 0.05, DESK - 0.02, a1 - 0.05]:
		k.push(Cd.facing_in(a, 0.0, 0.0, C))
		for r: float in [3.72, 4.23]:
			k.bx(DARK, -0.028, 0.0, -r - 0.028, 0.028, 0.708, -r + 0.028, 0.004, "tb")
		k.bx(DARK, -0.018, 0.62, -4.21, 0.018, 0.708, -3.74, 0.0, "t")
		k.bx(DARK, -0.018, 0.16, -4.21, 0.018, 0.20, -3.74, 0.0)
		k.pop()
	for j in 6:
		var a := lerpf(a0, a1, (j + 0.5) / 6.0)
		k.push(Cd.facing_in(a, 0.0, 0.0, C))
		k.sol_box(-0.31, 0.0, -4.32, 0.31, 0.752, -3.62)
		k.pop()
	# the day book, open at today
	var pg := {"size": Vector2(0.20, 0.29), "edge": Vector4(0.024, 0.030, 0.018, 0.034), "pitch": 0.0155, "high": 0.0085}
	var left: String = z.mats.call("like", "keeper.l", "page.b", pg.merged({"written": 1.0, "fresh": 0.3}))
	var right: String = z.mats.call("like", "keeper.r", "page.b", pg.merged({"written": 0.42, "fresh": 0.9}))
	k.put(House.book(k, "waterbook", 0.20, 0.29, Vector2(0.030, 0.022), [left, right], "le.#2b3f45"), Cd.facing_in(DESK, 0.753, 3.86, C))
	k.put(Small.pot(k, false), Cd.facing_in(DESK + 0.085, 0.752, 3.96, C))
	k.put(Small.candle(k), Cd.facing_in(DESK - 0.105, 0.752, 4.02, C))
	k.put(Small.chair(k), Cd.facing_in(DESK - 0.03, 0.0, 3.18, C) * Transform3D(Basis(Vector3.UP, 0.12), Vector3.ZERO))
	z.omni(at(DESK - 0.105, 4.0, 1.02), TALLOW, 0.95, 5.0, EVE)
	# a little of the sea, one bottle a day: one sees nothing in them
	k.push(Cd.facing_in(DESK - 0.30, 0.752, 4.12, C))
	k.bx(DARK, -0.26, 0.0, -0.045, 0.26, 0.018, 0.045, 0.002, "b")
	k.bx(DARK, -0.26, 0.085, -0.040, 0.26, 0.095, 0.040, 0.002)
	for s: float in [-0.25, 0.25]:
		k.bx(DARK, s - 0.008, 0.018, -0.040, s + 0.008, 0.095, 0.040, 0.0, "tb")
	for j in 7:
		var x := -0.21 + 0.07 * j
		k.lathe_at("glass", v2(x, 0.0), PackedVector2Array([v2(0.0, 0.019), v2(0.020, 0.019), v2(0.021, 0.024), v2(0.021, 0.128), v2(0.010, 0.142), v2(0.010, 0.158)]), 14)
		if j < 6:
			k.lathe_at("cu.#0d1518", v2(x, 0.0), PackedVector2Array([v2(0.0, 0.021), v2(0.0185, 0.021), v2(0.0185, 0.116), v2(0.0, 0.117)]), 12)
			k.lathe_at("husk", v2(x, 0.0), PackedVector2Array([v2(0.0085, 0.150), v2(0.0105, 0.170), v2(0.0, 0.171)]), 10)
	k.pop()
	# rolls that she has still to paste, in a tub, and three on the table
	k.push(Cd.facing_in(DESK + 0.27, 0.752, 3.98, C))
	for j in 3:
		k.push(Transform3D(Basis(Vector3.UP, 0.10 * j - 0.06), Vector3(0.0, 0.031 if j < 2 else 0.084, [-0.034, 0.034, 0.0][j])))
		k.tube("pp.#c4bba4", PackedVector3Array([Vector3(-0.10, 0, 0), Vector3(0.10, 0, 0)]), 0.031, 14, true)
		k.tube("wo.#74261f", PackedVector3Array([Vector3(-0.012, 0, 0), Vector3(0.012, 0, 0)]), 0.0322, 14)
		k.pop()
	k.pop()
	k.put(_tub(k), Cd.facing_in(DESK + 0.56, 0.0, 3.96, C))
	for j in 7:
		var q := at(DESK + 0.56, 3.96, 0.0) + Vector3(cos(j * 2.4), 0, sin(j * 2.4)) * 0.085 * (0.0 if j == 0 else 1.0)
		var lean := Vector3(cos(j * 2.4), 0, sin(j * 2.4)) * 0.045
		k.tube("pp.#c4bba4" if j % 3 else "pp.#a89d82", PackedVector3Array([q + Vector3(0, 0.05, 0), q + lean + Vector3(0, 0.34 + 0.03 * sin(j * 1.9), 0)]), 0.027, 12, true)
	# a lantern on a hook over it
	k.push(Cd.facing_in(DESK + 0.17, 0.0, R, C))
	k.tube("iron", PackedVector3Array([Vector3(0, 2.32, 0.0), Vector3(0, 2.36, 0.22), Vector3(0, 2.33, 0.34), Vector3(0, 2.28, 0.34)]), 0.008, 6)
	k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, Vector3(0, 2.28, 0.34)))
	z.omni(Vector3(0, 2.02, 0.50), TALLOW, 1.5, 7.5, EVE)
	k.pop()
	z.thing({"id": "court.waterbook", "p": at(DESK, 3.86, 0.80), "kind": "read", "reach": 2.2})


## as far as this she has got: the ladder, the paste, and the end of the strip, that hangs down until she comes back to it
static func _pasting(z: Node3D, k: Cd) -> void:
	k.put(Small.ladder(k, 5.10, 1.36), Cd.facing_in(LADDER, 0.0, 2.12, C))
	k.push(Cd.facing_in(LADDER, 0.0, 2.12, C))
	k.sol_hull(PackedVector3Array([Vector3(-0.26, 0, 0.05), Vector3(0.26, 0, 0.05), Vector3(-0.26, 0, -0.10), Vector3(0.26, 0, -0.10), Vector3(-0.26, 2.2, -0.52), Vector3(0.26, 2.2, -0.52), Vector3(-0.26, 2.2, -0.66), Vector3(0.26, 2.2, -0.66)]))
	k.put(_tub(k), Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 0.72), Vector3(-0.40, 3.60, -1.02)))
	k.lathe_at("pt.#b3ab97", v2(-0.40, -1.02), PackedVector2Array([v2(0.108, 3.758), v2(0.07, 3.762), v2(0.0, 3.760)]), 16)
	k.tube("oak", PackedVector3Array([Vector3(-0.44, 3.64, -1.04), Vector3(-0.33, 3.98, -0.94)]), 0.009, 6, true)
	k.tube("iron", PackedVector3Array([Vector3(-0.52, 3.80, -1.02), Vector3(-0.44, 3.98, -1.04), Vector3(-0.30, 4.03, -1.07), Vector3(-0.20, 4.05, -1.08)]), 0.006, 5)
	k.pop()
	# where it ends
	var q := reached()
	var l := (q + 0.5) * HIGH
	var th := (l - (SPRING - SKIRT)) / RHO
	var a := SEAM + TAU * fposmod(q, 1.0)
	var top := at(a, R - RHO + RHO * cos(th) - 0.02, SPRING + RHO * sin(th) - 0.02)
	k.push(Cd.facing_in(a, 0.0, 0.0, C))
	var r0 := v2(top.x - C.x, top.z - C.y).length()
	var one := PackedVector3Array()
	var two := PackedVector3Array()
	for j in 13:      # it comes off the dome, turns over and hangs
		var t := j / 12.0
		var y := top.y - 1.62 * t
		var out := -r0 + 0.10 * sin(t * 5.0) * (1.0 - t) + 0.05 * t
		one.append(Vector3(0.02 + 0.10 * smoothstep(0.0, 0.25, t), y + 0.07 * (1.0 - smoothstep(0.0, 0.25, t)), out))
		two.append(Vector3(0.02 + 0.30 * smoothstep(0.0, 0.25, t), y - 0.07 * (1.0 - smoothstep(0.0, 0.25, t)), out + 0.02))
	k.sheet("pp.#c4bba4", [one, two], false, 1.0, true)
	k.tube("pp.#c4bba4", PackedVector3Array([one[-1] + Vector3(-0.002, -0.028, 0.0), two[-1] + Vector3(0.002, -0.028, 0.0)]), 0.033, 14, true)
	k.pop()
	# beside her bed the line is level for four days
	var qa := BED + 0.235
	var n := lap(qa, 1.40)
	z.thing({"id": "court.keeper.quiet", "p": at(qa + 0.07, R - 0.03, SKIRT + (n + 0.5) * HIGH), "kind": "read", "reach": 2.4})


## how far the strip has got: to the ladder's head
static func reached() -> float:
	return lap(LADDER + 0.10, SPRING - SKIRT + RHO * 0.775)


static func quiet() -> float:
	return breaths(lap(BED + 0.235, 1.40))


# ------------------------------------------------------------------ over the roof
## a kerb, limed like the house, with slate on it, and four hoops of iron across, that nobody may fall in who hangs out petitions up here (the world's axes; `deck` the roof's height)
static func out(_z: Node3D, k: Cd, deck: float) -> void:
	var y := RIM - 1.5
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.y + 60.0)))
	k.lathe("lead.p", PackedVector2Array([v2(1.66, deck + 0.004), v2(1.44, deck + 0.02), v2(1.42, deck + 0.16)]), 40)
	k.lathe("oc.w", PackedVector2Array([v2(1.415, deck - 0.1), v2(1.39, y)]), 40)
	k.lathe("cu.sl", PackedVector2Array([v2(1.39, y - 0.03), v2(1.48, y - 0.02), v2(1.49, y + 0.05), v2(EYE - 0.02, y + 0.07), v2(EYE - 0.02, y - 0.06)]), 40)
	k.sol_cyl(Vector3(0, deck, 0), 1.46, y + 0.05 - deck)
	for j in 4:
		var hoop := PackedVector3Array()
		var d := Vector2.from_angle(PI * j / 4.0 + 0.2)
		for i in 17:
			var a := PI * i / 16.0
			hoop.append(Vector3(d.x * cos(a) * 1.24, y + 0.06 + 0.62 * sin(a), d.y * cos(a) * 1.24))
		k.tube("fe", hoop, 0.012, 6)
	k.pop()
