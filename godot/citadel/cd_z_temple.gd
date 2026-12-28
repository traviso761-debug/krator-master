extends RefCounted
## THE TEMPLE OF THE TURNING (2026-12-24, its inside anew 2026-12-25): *could I revive within me her symphony and song.* It does not call, it sings. One goes in by
## the north door with lowered eyes, turns right and walks round three times, with the sun, the wheel on one's left hand. So all there is to see in that corridor
## lies on its floor: the whole Song, in brass let into black stone, in three lines, one to a round. The walls are smoke-brown and shine at the height of a
## shoulder; the light comes in no higher than the knee and runs along the letters. Whoever has walked the three rounds has read it all, or could have.
## Then comes the middle. It is a white well with a hundred and eight lamps in one line, three times round; and they have been painting it for three hundred years:
## white below, tobacco above that, and from there up black, and the dome is a night. In it turns one wheel nine metres high, black bronze and gold, that has not stood
## still since it was hung; and out of the lantern on it the Song goes round the black walls in light.
## It turns with the sun, so its letters pass one end first *(p)*. Behind it stand the two water wheels that turn it, the room they work for the rest of their time
## (barley, butter, flags), and the monks' eight cells round a yard. Outside: cd_shell_temple.gd. Axes: the zone's own (-112, 1.5, 204): x east, z south, the
## floor at 0, the forest's 0.7 below it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const House := preload("res://citadel/cd_house.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.96, 0.88)
const EVE := {"role": "eve", "by": 0.0}
const ROBE := "wo.#451a15"      # what everybody wears here, sits on and sleeps under
const STONE := "cu.#6f695e"
const DARK := "cu.#3b3630"
const PALE := {"lacquer": "wal", "gold": "brass", "cr": "br", "cloth": "mu.cm", "wood": "wal", "stone": "cu.#6f695e", "tile": "cu.#6f695e", "ceramic": "cu.#54402f"}      # the catalogue's pieces, as they are here
const ROUND := [5, 4, 3, 2, 1, 0, 7, 6]      # the eight walls as one passes them: north-west, west, south-west, south ... north last
const CORE := 8.0           # from the middle to the well's walls
const INNER := 9.4          # to the corridor's inner wall
const OUTER := 13.0         # to its outer one
const FACE := 14.0          # to the outside of the house at the floor (it leans in, LEAN a metre)
const LEAN := 0.05
const LEDGE := 10.6         # where the dome begins
const DOME := 7.9           # how wide
const EYE := 1.1            # and the hole in its crown
const HIGH := 5.0           # the corridor
const SLOT := [0.7, 0.25, 0.95, 0.86, 1.56]      # the low lights: wide; from, to inside; from, to outside (as steep as the winter sun at noon)
const TURN := 52.0          # seconds the wheel takes to go round
const GEAR := 6.0           # the shaft goes round so many times to its once
const SHAFT := 4.4
const WHEELS := [[0.0, 4.4], [4.3, 12.9]]      # the axles of the two in the race
const WR := 3.9
const RACE := [25.9, 27.9]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## corner i of an octagon whose sides lie `ap` from the middle (0 and 1: the ends of the east side; then on by the south)
static func corner(ap: float, i: int) -> Vector2:
	var a := -PI / 8.0 + i * PI / 4.0
	return v2(cos(a), sin(a)) * ap / cos(PI / 8.0)


static func octa(ap: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 8:
		p.append(corner(ap, i))
	return p


## where the low lights stand on side j, from its middle (the north side has the door in it)
static func slots(j: int) -> Array:
	return [-4.35, -2.85, 2.85, 4.35] if j == 6 else [-4.0, -2.0, 0.0, 2.0, 4.0]


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_core(z, k)
	_wheel(z, k)
	_altar(z, k)
	_kora(z, k)
	_drums(z, k)
	_works(z, k)
	_race(z, k)
	_shaft(z, k)
	_cells(z, k)
	z.bounce(Vector3(0, 9.3, 0), Vector3(28.6, 19.4, 28.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0, 2.75, 21.8), Vector3(28.8, 6.2, 7.4), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-9.0, -2.0, 25.6), Vector3(20.0, 24.0, 6.0)), "out": true, "exp": 1.0, "fog": 0.4}, {"box": AABB(Vector3(-31.3, -1.0, 7.0), Vector3(6.7, 16.0, 22.0)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(0.0, 0.05, -11.6), 0.0])


# ------------------------------------------------------------------ the well
static func _core(z: Node3D, k: Cd) -> void:
	var more := {}
	var lit := []
	for t in 3:      # a hundred and eight niches in one line, three times round, thirty-six to a round
		for i in 8:
			var j: int = ROUND[i]
			var n := 1 if j == 6 else 5
			for q in n:
				var x := -(q - (n - 1) * 0.5) * 1.2
				var y := 1.95 + 2.55 * (t + (i + 0.5 - x / 6.627) / 8.0)
				if not more.has(j):
					more[j] = []
				(more[j] as Array).append({"x": x, "y": y, "w": 0.46, "h": 0.72, "head": "persian", "n": 4, "orders": [[0.05, -0.022, STONE]],
					"niche": {"back": "pt.#2a2019", "floor": STONE, "hood": "pt.#17120e", "edge": "pt.#17120e", "tiers": 2, "cells": 5, "deep": 0.27}})
				lit.append([j, x, y])
	(more[2] as Array).append({"x": 0.0, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.70, "sill": ""})      # (the shaft comes through here)
	var r := Rooms.dress(z, "temple.core", {
		"bands": [[0.0, 0.5, DARK, 0.03], [0.5, 99.0, "sootw"]], "wall_h": LEDGE,
		"door": {"g": {"orders": [[0.10, -0.05, STONE], [0.28, 0.10, "basp"], [0.03, 0.02, "bron"]], "rev": "ta.#2a1d14"}}, "wall": []}, {"more": more})
	var cup := "lampling"
	if not k.has_part(cup):
		var p := k.piece(cup, 60.0)
		k.shadeless(cup)
		Parts.turn(p, "brass", [[0.045, 0.0], [0.020, 0.016], [0.014, 0.040], [0.050, 0.075], [0.056, 0.094], [0.044, 0.090]], 12)
		Parts.turn(p, "g.flame", [[0.0, 0.086], [0.011, 0.096], [0.010, 0.126], [0.0, 0.166]], 6)
	for q: Array in lit:
		var w: Dictionary = r["walls"][q[0]]
		k.put(cup, (w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(float(w["L"]) * 0.5 + float(q[1]), float(q[2]) + 0.004, -0.13)))
		k.put(Parts.soot(k, true, 0.52, "soot.n"), (w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(float(w["L"]) * 0.5 + float(q[1]), float(q[2]) + 0.13, -0.262)))
		k.put(Parts.soot(k, false, 1.45), (w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(float(w["L"]) * 0.5 + float(q[1]), float(q[2]) + 0.60, 0.026)))
	for t in 3:      # what so many flames give: four lamps a round
		for q in 4:
			var a := TAU * (q + 0.35 * t) / 4.0 + 0.4
			z.omni(Vector3(cos(a) * 6.9, 2.9 + 2.55 * (t + 0.35), sin(a) * 6.9), WARM, 0.62, 6.5, {"gi": 1.5, "fog": 0.5, "att": 1.2})
	# the floor: dark flags, and round the wheel a ring that feet have polished
	Rooms.flat_hole(k, "cu.#4d473e", r["poly"], Cd.ring(72, 4.72), 0.0)
	k.band("bron", Cd.ring(72, 4.72), Cd.ring(72, 4.69), 0.0)
	k.band("basp", Cd.ring(72, 4.69), Cd.ring(72, 2.99), 0.0)
	k.band("bron", Cd.ring(72, 2.99), Cd.ring(72, 2.96), 0.0)
	k.flat("cu.#4d473e", Cd.ring(72, 2.96), 0.0)
	k.sol_floor(octa(CORE + 0.8), 0.0)
	# the ledge, the dome, the hole in its crown, the neck over it: whoever sings here is heard from it by four mouths
	Rooms.flat_hole(k, "sootw", r["poly"], Cd.ring(96, DOME), LEDGE, false)
	k.lathe("bron", PackedVector2Array([v2(DOME, LEDGE - 0.004), v2(DOME - 0.16, LEDGE + 0.02), v2(DOME - 0.22, LEDGE + 0.12), v2(DOME - 0.14, LEDGE + 0.21), v2(DOME - 0.01, LEDGE + 0.25)]), 96, 0.0, TAU, true)
	var prof := PackedVector2Array()
	var end := acos(EYE / DOME)
	for j in 27:
		var a := end * j / 26.0
		prof.append(v2(DOME * cos(a), LEDGE + 8.0 * sin(a)))
	k.lathe("sootw", prof, 96, 0.0, TAU, true)
	var crown := LEDGE + 8.0 * sin(end)
	k.lathe("bron", PackedVector2Array([v2(EYE + 0.30, crown - 0.12), v2(EYE + 0.10, crown - 0.16), v2(EYE - 0.02, crown - 0.06), v2(EYE - 0.02, crown + 0.05)]), 48, 0.0, TAU, true)
	k.lathe("sootw", PackedVector2Array([v2(EYE, crown), v2(EYE, 22.4)]), 48, 0.0, TAU, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 22.38, 0)))
	k.plate("gl.frost", Cd.ring(48, EYE + 0.02), 0.0, {"pic": true})
	k.pop()
	z.area(Vector3(0, 22.2, 0), Vector3.DOWN, 1.7, 1.7, DAY, 1.3, 24.0, {"role": "day", "gi": 1.0, "fog": 0.5})
	z.beam("Crown", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, crown, 0)), 1.9, 1.9, 13.0, 0.45, {"k": 0.020, "dust": 0.6})
	Rooms.shade_top(z, octa(CORE), 23.0)
	(z.sh as Cd).lathe("shade", PackedVector2Array([v2(DOME + 1.0, LEDGE - 0.2), v2(DOME + 0.7, LEDGE + 4.5), v2(4.6, LEDGE + 8.4), v2(1.9, LEDGE + 9.0), v2(1.9, 23.0)]), 32)
	# a seat the whole way round, a strip of felt on it; and cushions in a ring, for those who stay
	for i in 8:
		var j: int = ROUND[i]
		if j != 6:
			Sets.on(z, r, j, func(L: float) -> void:
				var w := L * 0.5 - 0.23
				k.sb(STONE, -w, 0.38, 0.0, w, 0.46, 0.56, 0.02, "bn")
				k.bx(DARK, -w + 0.06, 0.0, 0.0, w - 0.06, 0.38, 0.46, 0.0, "bnt")
				if j != 2:
					k.bx(ROBE, -w + 0.25, 0.462, 0.06, w - 0.25, 0.490, 0.50, 0.012, "b"))
		for s: float in ([-0.27, 0.0, 0.27] if j != 6 else [-0.33, 0.33]):
			var a := j * PI / 4.0 + s
			k.put(Parts.cushion(k, ROBE, 0.62, 0.62, 0.13, ROBE), Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 5.75, 0.0, sin(a) * 5.75)))
	z.thing({"id": "temple.lamps", "p": Vector3(-5.6, 2.4, -5.6), "kind": "look", "reach": 3.2})
	z.thing({"id": "temple.seat", "p": Vector3(-7.5, 0.6, 0.0), "kind": "sit", "reach": 1.8})
	z.probe(Vector3(0, 9.0, 0), Vector3(16.6, 19.0, 16.6), {"box": true, "interior": true, "off": Vector3(4.6, -5.4, -3.8)})
	z.dust(Vector3(0, 9.0, 0), Vector3(12, 16, 12), 240, Color(1.0, 0.92, 0.8), 0.012)


# ------------------------------------------------------------------ the wheel
## a line of the Song round a drum, as often as it goes, on a strip of `key`
static func _letters(p: Cd, key: String, id: String, r: float, y: float, h: float) -> void:
	var cut: Dictionary = Cd.Song.cut(id)
	var one := p.song_long(id, h)
	var times := maxi(1, floori(TAU * r / (one + h * 0.7)))
	var full := TAU * r / times
	for q in times:
		var n := maxi(maxi(4, ceili(full / 0.17)), ceili(26.0 / times))      # (never fewer sides than the drum has under it, or it swallows them)
		for j in n:
			var a0 := TAU * q / times + TAU / times * j / n
			var a1 := TAU * q / times + TAU / times * (j + 1) / n
			var u0 := float(j) / n * full / one
			var u1 := float(j + 1) / n * full / one
			var x0 := float(cut["x"]) + float(cut["w"]) * u0
			var x1 := float(cut["x"]) + float(cut["w"]) * u1
			if u1 > 1.0:      # (past the line's end: the sheet's bare edge)
				x0 = 1.02
				x1 = 1.02 + (u1 - u0) * float(cut["w"])
			var A := Vector3(sin(a0) * r, y, cos(a0) * r)
			var B := Vector3(sin(a1) * r, y, cos(a1) * r)
			var had := p.buf(key).v.size()
			p.piece_of(key, A, B, B + Vector3(0, h, 0), A + Vector3(0, h, 0), Rect2(x0, cut["y"], x1 - x0, cut["h"]))
			var b := p.buf(key)      # (round like what is under it, and not with so many corners)
			for i in range(had, b.v.size()):
				var v: Vector3 = b.v[i]
				b.n[i] = Vector3(v.x, 0.0, v.z).normalized()


static func _rim(q: Cd, r: float, y: float, h: float, out := 0.06) -> void:
	q.lathe("gilt", PackedVector2Array([v2(r - 0.02, y), v2(r + out * 0.7, y + h * 0.12), v2(r + out, y + h * 0.5), v2(r + out * 0.7, y + h * 0.88), v2(r - 0.02, y + h)]), 96)


static func _wheel(z: Node3D, k: Cd) -> void:
	const R := 2.6
	# what stands still: three steps, a socket of black stone, a ring of water in it that shows which way it goes
	k.lathe(STONE, PackedVector2Array([v2(2.50, 0.0), v2(2.50, 0.14), v2(2.22, 0.15), v2(2.22, 0.29), v2(1.94, 0.30), v2(1.94, 0.44), v2(1.62, 0.45)]), 72)
	k.lathe("basp", PackedVector2Array([v2(1.62, 0.45), v2(1.60, 0.62), v2(1.40, 0.70), v2(1.20, 0.70), v2(1.16, 0.60), v2(0.0, 0.60)]), 72)
	k.sol_cyl(Vector3(0, 0, 0), 2.52, 0.45)
	k.sol_cyl(Vector3(0, 0.45, 0), R + 0.10, 8.4)
	var q := Cd.new()
	# a lotus holds it: two rows of petals
	var rows: Array = []
	for t in 9:
		var s := t / 8.0
		rows.append([Cd.fluted(lerpf(1.10, R + 0.10, pow(s, 0.62)), 24, 0.10 * s + 0.01, 0.0, 6, false), 0.62 + 0.46 * s * s])
	q.loft("gilt", rows)
	q.lathe("bron.d", PackedVector2Array([v2(R - 0.02, 1.02), v2(R, 1.06), v2(R, 3.50), v2(R - 0.04, 3.54), v2(1.9, 3.54)]), 96)
	_rim(q, R, 1.00, 0.17)
	_letters(q, "ink.o", "revive", R + 0.012, 1.21, 0.92)
	_rim(q, R, 2.18, 0.13, 0.045)
	_letters(q, "ink.o", "symphony", R + 0.012, 2.36, 0.92)
	_rim(q, R, 3.36, 0.18)
	# the waist: the great ring with its ninety-six pegs, standing up for the lantern pinion on the shaft
	q.lathe("bron.d", PackedVector2Array([v2(1.95, 3.5), v2(1.95, 5.3)]), 72)
	q.lathe("bron", PackedVector2Array([v2(1.95, 3.60), v2(2.96, 3.60), v2(3.0, 3.64), v2(3.0, 3.78), v2(2.96, 3.82), v2(1.95, 3.82)]), 96)
	for j in 96:
		var a := TAU * j / 96.0
		q.tube("brass", PackedVector3Array([Vector3(cos(a) * 2.86, 3.80, sin(a) * 2.86), Vector3(cos(a) * 2.86, 4.02, sin(a) * 2.86)]), 0.030, 6, true)
	for j in 16:      # struts from the ring to the drum over it
		var a := TAU * (j + 0.5) / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		q.tube("bron", PackedVector3Array([d * 2.02 + Vector3(0, 3.8, 0), d * 2.12 + Vector3(0, 4.6, 0), d * 2.42 + Vector3(0, 5.22, 0)]), 0.045, 8)
	q.lathe("bron.d", PackedVector2Array([v2(1.9, 5.20), v2(R - 0.04, 5.20), v2(R, 5.24), v2(R, 8.36), v2(R - 0.05, 8.42), v2(1.2, 8.42)]), 96)
	_rim(q, R, 5.18, 0.18)
	_letters(q, "ink.o", "loud", R + 0.012, 5.44, 0.80)
	_rim(q, R, 6.32, 0.62, 0.05)
	_letters(q, "ink.o", "circle", R + 0.012, 7.10, 0.76)
	_rim(q, R, 8.00, 0.20)
	for j in 24:      # and one row of bosses, rubbed by nobody: they are out of reach
		var a := TAU * j / 24.0
		var d := Vector3(cos(a), 0, sin(a))
		q.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), d * (R + 0.05) + Vector3(0, 6.63, 0)))
		q.lathe_z("gilt.2", Vector3(0, 0, -0.01), 0.20, 0.030, 24)
		q.pop()
		q.ball("bron.d", d * (R + 0.075) + Vector3(0, 6.63, 0), 0.115, 14)
	# the canopy: pleated, a fringe, a tassel and a bell by turns
	q.dome(["gilt"], Vector3(0, 8.62, 0), Cd.dome_prof("persian", 2.98, 0.92, 9), 32, {"per": 3, "lobe": 0.05})
	q.lathe("bron.d", PackedVector2Array([v2(0.0, 8.56), v2(2.92, 8.56)]), 72)
	_rim(q, 2.92, 8.53, 0.12, 0.07)
	Parts.cloth(q, ROBE, 1.0, 0.5, 160, 3, func(u: float, v: float) -> Vector3:
		var a := -TAU * u
		var rr := 2.93 + 0.045 * v * sin(u * TAU * 48.0)
		return Vector3(cos(a) * rr, 8.54 - 0.40 * v, sin(a) * rr), false, true)
	for j in 24:
		var a := TAU * j / 24.0
		var at := Vector3(cos(a) * 2.96, 8.50, sin(a) * 2.96)
		if j % 2 == 0:
			Parts.tassel(q, ROBE, at, 1.8)
		else:
			q.push(Transform3D(Basis.IDENTITY, at - Vector3(0, 0.52, 0)))
			q.lathe("brass", PackedVector2Array([v2(0.0, -0.05), v2(0.055, -0.05), v2(0.060, -0.03), v2(0.040, 0.02), v2(0.034, 0.06), v2(0.0, 0.085)]), 14)
			q.pop()
			q.tube("brass", PackedVector3Array([at, at - Vector3(0, 0.44, 0)]), 0.005, 4)
	# the rail one pushes by
	var rail := PackedVector3Array()
	for j in 65:
		rail.append(Vector3(cos(TAU * j / 64.0) * 2.98, 1.04, sin(TAU * j / 64.0) * 2.98))
	q.tube("brass", rail, 0.034, 10)
	for j in 24:
		var a := TAU * (j + 0.5) / 24.0
		var d := Vector3(cos(a), 0, sin(a))
		q.tube("brass", PackedVector3Array([d * (R - 0.02) + Vector3(0, 1.10, 0), d * (R + 0.24) + Vector3(0, 1.14, 0), d * 2.98 + Vector3(0, 1.04, 0)]), 0.020, 7)
	var node: Node3D = z.mover("Turning", q, Transform3D.IDENTITY)
	# the lantern on it, pierced with all of the Song (tools/make_fine.py lantern), and above that with holes for stars: nothing of it throws a shadow but what is drawn on
	# its glass. The letters are cut in it the wrong way round, so that they come out right on the wall *(p)*
	var c := Cd.new()
	const L0 := 9.42
	const L1 := 11.10
	const LR := 1.10
	const LAMP := 10.25
	c.lathe("bron", PackedVector2Array([v2(0.5, L0 - 0.30), v2(LR + 0.10, L0 - 0.12), v2(LR + 0.16, L0 - 0.04), v2(LR + 0.10, L0 + 0.02), v2(LR - 0.05, L0 + 0.02)]), 48)
	for j in 48:
		var a0 := TAU * j / 48.0
		var a1 := TAU * (j + 1) / 48.0
		var A := Vector3(sin(a0) * LR, L0, cos(a0) * LR)
		var B := Vector3(sin(a1) * LR, L0, cos(a1) * LR)
		for s in 6:      # (each letter stands in the glass where its light goes through it)
			var y0 := lerpf(L0, L1, s / 6.0)
			var y1 := lerpf(L0, L1, (s + 1) / 6.0)
			var v0 := 0.5 - atan2(y0 - LAMP, LR) / PI
			var v1 := 0.5 - atan2(y1 - LAMP, LR) / PI
			c.piece_of("gl.lantern", Vector3(A.x, y0, A.z), Vector3(B.x, y0, B.z), Vector3(B.x, y1, B.z), Vector3(A.x, y1, A.z), Rect2(j / 48.0, v1, 1.0 / 48.0, v0 - v1))
	for j in 8:
		var a := TAU * j / 8.0
		c.tube("bron", PackedVector3Array([Vector3(sin(a) * (LR + 0.03), L0 - 0.02, cos(a) * (LR + 0.03)), Vector3(sin(a) * (LR + 0.03), L1 + 0.02, cos(a) * (LR + 0.03))]), 0.030, 8)
	c.lathe("bron", PackedVector2Array([v2(LR - 0.05, L1 - 0.02), v2(LR + 0.10, L1 - 0.02), v2(LR + 0.18, L1 + 0.05), v2(LR + 0.10, L1 + 0.12), v2(LR - 0.1, L1 + 0.14)]), 48)
	var cap := Cd.dome_prof("onion", LR, 1.05, 12)
	c.dome(["bron.d"], Vector3(0, L1 + 0.12, 0), cap, 16, {"per": 4, "lobe": 0.05, "rib": "gilt", "rw": 0.012})
	var rng := RandomNumberGenerator.new()
	rng.seed = 108
	for j in 120:      # its cap is pierced too
		var i := rng.randi_range(1, cap.size() - 4)
		var p: Vector2 = (cap[i] as Vector2).lerp(cap[i + 1], rng.randf())
		var d: Vector2 = ((cap[i + 1] as Vector2) - (cap[i] as Vector2)).normalized()
		var a := TAU * rng.randf()
		var n := Vector3(cos(a) * d.y, -d.x, sin(a) * d.y).normalized()
		c.push(Transform3D(Basis.looking_at(-n, Vector3.UP), Vector3(cos(a) * p.x, L1 + 0.12 + p.y, sin(a) * p.x) + n * 0.022))
		c.lathe_z("g.flame", Vector3.ZERO, 0.006 + 0.012 * pow(rng.randf(), 3.0), 0.002, 8)
		c.pop()
	c.put(Parts.finial(c, 1.5), Transform3D(Basis.IDENTITY, Vector3(0, L1 + 1.06, 0)))
	var crown: Node3D = z.mover("TurningCrown", c, Transform3D.IDENTITY)
	for m: Node in crown.get_children():
		if m is GeometryInstance3D:
			(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l: OmniLight3D = z.omni(Vector3(0, LAMP, 0), Color(1.0, 0.88, 0.68), 34.0, 18.0, {"shadow": true, "cube": true, "size": 0.02, "nogi": true, "fog": 0.8, "att": 0.7, "far": 60.0, "spec": 0.0})
	l.light_projector = z.mats.call("art", "pi_lantern")
	z.remove_child(l)
	crown.add_child(l)
	z.omni(Vector3(0, 10.2, 0), Color(1.0, 0.82, 0.60), 0.9, 9.0, {"gi": 1.0, "fog": 0.0})      # (and what leaks from it on every side)
	var st := {"w": 1.0}
	z.set_meta("turning", st)
	z.tick(func(dt: float) -> void:      # with the sun: north, west, south, east. A push goes into the water wheel's gear and is given back to the barley
		st["w"] = lerpf(float(st["w"]), 1.0, 1.0 - exp(-dt * 0.10))
		var a := dt * float(st["w"]) * TAU / TURN
		node.rotate_y(a)
		crown.rotate_y(a))
	z.thing({"id": "temple.wheel", "p": Vector3(0, 1.3, -3.0), "kind": "use", "reach": 2.6, "act": func() -> void: st["w"] = minf(float(st["w"]) + 0.9, 3.0)})


# ------------------------------------------------------------------ honey and milk, and a plate of grey metal
static func _altar(z: Node3D, k: Cd) -> void:
	for q: Array in [[-2.15, "li.honey"], [2.15, "li.milk"]]:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(q[0], 0.0, 6.62)))
		k.put(_offering(k, q[1]), Transform3D.IDENTITY)
		k.pop()
	# between them, on black stone, what fell out of the sky: a plate as long as an arm, grey, not rusted, its nine raised marks worn down to nothing
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 6.75)))
	k.sb("basp", -0.72, 0.0, -0.34, 0.72, 0.16, 0.34, 0.004, "b")
	k.sb("basp", -0.56, 0.16, -0.22, 0.56, 0.98, 0.22, 0.003, "b")
	k.bx("basp", -0.66, 0.98, -0.30, 0.66, 1.06, 0.30, 0.004, "b")
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(s * 0.40, 1.06, 0.12), Vector3(s * 0.40, 1.14, 0.14), Vector3(s * 0.40, 1.72, -0.10), Vector3(s * 0.40, 1.76, -0.08)]), 0.014, 7)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3(0, 1.12, 0.10)))
	var edge := PackedVector2Array([v2(-0.55, 0.02), v2(-0.20, 0.0), v2(0.12, 0.03), v2(0.52, 0.0), v2(0.56, 0.22), v2(0.50, 0.47), v2(0.55, 0.58), v2(0.10, 0.62), v2(-0.26, 0.60), v2(-0.58, 0.63), v2(-0.52, 0.34)])
	k.plate("relic", edge, 0.012, {})
	k.plate("relic", edge, -0.012, {"back": true})
	k.rule("relic", Cd.up3(edge, 0.012), Cd.up3(edge, -0.012), 1.0, true)
	for j in 9:
		var x := -0.42 + 0.093 * j + (0.06 if j > 4 else 0.0)
		k.bx("relic", x - 0.028, 0.25, 0.010, x + 0.028, 0.37, 0.017, 0.004, "n")
	k.pop()
	k.pop()
	z.thing({"id": "temple.relic", "p": Vector3(0, 1.35, 6.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "temple.honey", "p": Vector3(-2.15, 1.1, 6.0), "kind": "use", "reach": 2.0})
	z.thing({"id": "temple.milk", "p": Vector3(2.15, 1.1, 6.0), "kind": "use", "reach": 2.0})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.butter_lamps(k, 1.1, 7, 3, "basp", "bron"), Transform3D(Basis(Vector3.UP, PI), Vector3(s * 3.75, 0.0, 6.6)))
		z.omni(Vector3(s * 3.75, 1.5, 6.1), WARM, 0.5, 4.0, {"gi": 1.0, "fog": 0.4})


## a table of black stone, and on it seven silver bowls in one line, a barleycorn between each and the next, full to a barleycorn under the rim
static func _offering(k: Cd, what: String) -> String:
	var nm := "offering_" + what.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	p.sb("basp", -0.94, 0.0, -0.24, 0.94, 0.10, 0.24, 0.004, "b")
	p.sb("basp", -0.88, 0.10, -0.20, 0.88, 0.80, 0.20, 0.003, "bt")
	p.bx("basp", -0.94, 0.80, -0.25, 0.94, 0.88, 0.25, 0.004)
	p.bx("bron", -0.945, 0.855, -0.255, 0.945, 0.862, 0.255, 0.0)
	for j in 7:
		var c := v2(-0.75 + 0.25 * j, 0.02)
		p.lathe_at("silv", c, PackedVector2Array([v2(0.0, 0.884), v2(0.040, 0.884), v2(0.044, 0.892), v2(0.078, 0.915), v2(0.108, 0.965), v2(0.116, 0.990), v2(0.112, 0.992), v2(0.103, 0.966), v2(0.070, 0.925)]), 26)
		p.flat(what, Cd.ring(26, 0.110, c), 0.981)
	return nm


# ------------------------------------------------------------------ the corridor
static func _kora(z: Node3D, k: Cd) -> void:
	var r := Rooms.rec(z, "temple.kora")
	var door := {"orders": [[0.10, -0.05, STONE], [0.28, 0.10, "basp"], [0.03, 0.02, "bron"]], "rev": "ta.#2a1d14"}
	var bands := [[0.0, 0.5, DARK, 0.03], [0.5, 1.62, "ta.#2a1d14.m"], [1.62, HIGH, "pt.#3d2f23"]]      # (smoke-brown; polished as far up as shoulders reach)
	var sh: Cd = z.sh
	for j in 8:
		# the inner wall, seen from without
		var a := corner(INNER, j)
		var b := corner(INNER, (j + 1) % 8)
		var m := (a + b) * 0.5
		var ops: Array = []
		if j == 6:
			ops.append({"s": a.distance_to(b) * 0.5, "w": 2.4, "h": 4.0, "head": "persian", "n": 14, "deep": 0.70}.merged(door))
		elif j == 2:
			ops.append({"s": a.distance_to(b) * 0.5, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.70, "sill": ""})
		k.wall2(a, b, m * 2.0, 0.0, HIGH, ops, bands, {"t": 0.7})
		# the outer one, seen from within: low lights in it, cut aslant
		var c := corner(OUTER, j)
		var d := corner(OUTER, (j + 1) % 8)
		var L := c.distance_to(d)
		var fr := Cd.wall_frame(c, d, v2(0, 0), 0.0)
		var ops2: Array = []
		for x: float in slots(j):
			ops2.append({"s": L * 0.5 + x, "y": SLOT[1], "w": SLOT[0], "h": float(SLOT[2]) - float(SLOT[1]), "head": "flat", "orders": [], "rev": "pt.wh", "deep": 0.0, "sill": ""})
		if j == 6:
			ops2.append({"s": L * 0.5, "w": 2.8, "h": 4.0, "head": "persian", "n": 14, "deep": 0.40}.merged(door))
		elif j == 2:
			ops2.append({"s": L * 0.5, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.80, "sill": ""})
		k.wall2(c, d, v2(0, 0), 0.0, HIGH, ops2, [[0.0, 1.62, "ta.#2a1d14.m"], [1.62, HIGH, "pt.#3d2f23"]], {"t": 0.6})
		k.push(fr)
		for x: float in slots(j):
			var x0 := L * 0.5 + x - float(SLOT[0]) * 0.5
			var x1 := x0 + float(SLOT[0])
			var zo := func(y: float) -> float: return -(FACE - LEAN * y - OUTER) - 0.012
			var i0 := Vector3(x0, SLOT[1], 0)
			var i1 := Vector3(x1, SLOT[1], 0)
			var i2 := Vector3(x1, SLOT[2], 0)
			var i3 := Vector3(x0, SLOT[2], 0)
			var o0 := Vector3(x0, SLOT[3], zo.call(SLOT[3]))
			var o1 := Vector3(x1, SLOT[3], zo.call(SLOT[3]))
			var o2 := Vector3(x1, SLOT[4], zo.call(SLOT[4]))
			var o3 := Vector3(x0, SLOT[4], zo.call(SLOT[4]))
			k.quad("cu.#8b8475", i0, i1, o1, o0, Vector3(0, 1, 0.8).normalized())
			k.quad("pt.wh", i3, i2, o2, o3, Vector3(0, -1, -0.8).normalized())
			k.quad("pt.wh", i0, o0, o3, i3, Vector3.RIGHT)
			k.quad("pt.wh", i1, o1, o2, i2, Vector3.LEFT)
			for q in 2:      # two bars of iron across it
				var t := 0.35 + 0.3 * q
				k.tube("iron", PackedVector3Array([o0.lerp(o3, t) + Vector3(0, 0, 0.14), o1.lerp(o2, t) + Vector3(0, 0, 0.14)]), 0.011, 6)
			k.put("lampling", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.3), Vector3(L * 0.5 + x - 0.2, 0.32, -0.10)))
		k.pop()
		# what comes in by them: along the floor, and no higher than the knee
		var n := Vector3(-cos(j * PI / 4.0), 0, -sin(j * PI / 4.0))
		var p := -n * (OUTER - 0.03)
		z.area(p + Vector3(0, 0.60, 0), (n - Vector3(0, 0.34, 0)).normalized(), 8.6, 0.55, Color(0.90, 0.95, 1.0), 2.1, 5.2, {"role": "day", "gi": 1.1, "fog": 0.6})
		z.omni(p + n * 0.55 + Vector3(0, 0.62, 0), WARM, 0.60, 5.0, {"role": "eve", "by": 0.10, "gi": 1.0, "fog": 0.4})
		sh.push(fr)
		var holes: Array = []
		for o: Dictionary in ops2:
			holes.append(Cd.hole(o))
		sh.skin("shade", -0.4, L + 0.4, -0.4, HIGH + 0.4, holes, -0.45, {"back": true})
		sh.pop()
	# the floor: the Song
	const A0 := 10.10
	const A1 := 12.30
	_song(k, A0, A1)
	k.band(DARK, octa(A0), octa(INNER), 0.0)
	k.band(DARK, octa(OUTER), octa(A1), 0.0)
	for q: float in [A0, A1]:
		k.band("brass", octa(q + 0.012), octa(q - 0.012), 0.003)
	k.sol_floor(octa(FACE + 0.2), 0.0)
	# overhead: nothing to look at. Rafters, black with the rest
	Rooms.flat_hole(k, "smok.w", octa(OUTER), octa(INNER), HIGH, false)
	for j in 8:
		for s in 6:
			var t := (s + 0.5) / 6.0
			var p0 := corner(INNER, j).lerp(corner(INNER, (j + 1) % 8), t)
			var p1 := corner(OUTER, j).lerp(corner(OUTER, (j + 1) % 8), t)
			var m2 := (p0 + p1) * 0.5
			var dd := (p1 - p0).normalized()
			var hl := p0.distance_to(p1) * 0.5
			k.push(Transform3D(Basis(Vector3(dd.x, 0, dd.y), Vector3.UP, Vector3(-dd.y, 0, dd.x)), Vector3(m2.x, HIGH, m2.y)))
			k.bx("beam.k", -hl - 0.02, -0.17, -0.075, hl + 0.02, 0.0, 0.075, 0.012, "tew")
			k.pop()
	Rooms.shade_top(z, octa(OUTER), HIGH + 0.5)
	# felt in both doors
	k.put(Parts.drapes(k, ROBE, 2.7, 3.7, {"line": "wo.#17110d", "tie": 1.35, "full": 0.40}), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -OUTER - 0.32)))
	k.put(Parts.drapes(k, ROBE, 2.3, 3.7, {"line": "wo.#17110d", "tie": 1.35, "full": 0.36}), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -INNER + 0.55)))
	# whoever keeps the door, and the shelf where one leaves one's shoes
	k.push(Transform3D(Basis.IDENTITY, Vector3(2.35, 0, -OUTER)))
	k.sb("wood", -0.34, 0.0, 0.02, 0.34, 0.05, 0.34, 0.0, "bn")
	k.pop()
	for q: Array in [[-3.0, 0], [-3.45, 1], [3.0, 2], [3.4, 3], [3.8, 1]]:
		k.put(Homes._shoes(k, q[1]), Transform3D(Basis(Vector3.UP, 0.2 * sin(float(q[0]) * 3.0)), Vector3(q[0], 0.0, -OUTER + 0.26)))
	z.thing({"id": "temple.floor", "p": Vector3(-7.9, 0.2, -7.9), "kind": "read", "reach": 3.0})
	z.thing({"id": "temple.eyes", "p": Vector3(-6.9, 2.9, 3.1), "kind": "look", "reach": 3.2})
	for j in 4:
		var a := j * PI * 0.5
		z.probe(Vector3(cos(a) * 11.2, 2.4, sin(a) * 11.2), Vector3(3.6 if j % 2 == 0 else 26.0, 5.0, 26.0 if j % 2 == 0 else 3.6), {"box": true, "interior": true, "off": Vector3(0, -0.6, 0)})


## the whole Song on the floor between the octagons A0 and A1, in three lines, one to a round, the first next to the wheel; their heads are toward it. Each begins and
## ends before the north door and goes the way one walks: by the west and the south
static func _song(k: Cd, A0: float, A1: float) -> void:
	const H := 0.53
	const GAP := 0.09
	const KEY := "lay"
	var T := tan(PI / 8.0)
	var all := PackedStringArray()
	for l: Dictionary in Cd.Song.LINES:
		all.append(l["id"])
	var cuts := [0, 12, 25, all.size()]      # (which lines to which round: so that all three are as full as each other)
	var first := (A0 + A1) * 0.5 - (3.0 * H + 2.0 * GAP) * 0.5
	var ground := Rect2(1.02, 0.0, 0.004, 0.004)
	for r in 4:      # what lies between and beside the lines
		var g0 := A0 if r == 0 else first + r * (H + GAP) - GAP
		var g1 := A1 if r == 3 else first + r * (H + GAP)
		for j in 8:
			k.piece_of(KEY, _x3(corner(g1, (j + 1) % 8)), _x3(corner(g1, j)), _x3(corner(g0, j)), _x3(corner(g0, (j + 1) % 8)), ground)
	for r in 3:
		var a0 := first + r * (H + GAP)
		var a1 := a0 + H
		var side := (a0 + a1) * T                       # as long as a side is at the line's middle
		var round_ := side * 8.0
		var ids := all.slice(cuts[r], cuts[r + 1])
		var used := 0.0
		for id in ids:
			used += k.song_long(id, H)
		var free := (round_ - used) / ids.size()
		var s := 0.0
		for n in ids.size() * 2:
			var c: Dictionary = Cd.Song.cut(ids[n / 2]) if n % 2 == 1 else {"x": 1.02, "y": 0.0, "w": 0.02, "h": 0.02}
			var L := k.song_long(ids[n / 2], H) if n % 2 == 1 else free
			# cut it where the way turns, and into pieces a pace long
			var at := [0.0, L]
			for q in 9:
				var e := side * (q + 0.5) - s
				if e > 0.0 and e < L:
					at.append(e)
			for q in int(L / 0.8):
				at.append((q + 1) * 0.8)
			at.sort()
			for q in at.size() - 1:
				var u0: float = at[q]
				var u1: float = at[q + 1]
				if u1 - u0 < 0.001:
					continue
				var m := fposmod((s + (u0 + u1) * 0.5) / side + 0.5, 8.0)
				var j: int = [6, 5, 4, 3, 2, 1, 0, 7][int(m)]
				var t0 := (s + u0) / side + 0.5 - floorf((s + (u0 + u1) * 0.5) / side + 0.5)
				var t1 := t0 + (u1 - u0) / side
				var P := func(t: float, g: float) -> Vector3: return _x3(corner(g, (j + 1) % 8).lerp(corner(g, j), t)) if j != 6 else _x3(corner(g, 7).lerp(corner(g, 6), t))
				k.piece_of(KEY, P.call(t0, a1), P.call(t1, a1), P.call(t1, a0), P.call(t0, a0), Rect2(float(c["x"]) + float(c["w"]) * u0 / L, c["y"], float(c["w"]) * (u1 - u0) / L, c["h"]))
			s += L
	k.bx("brass", -0.010, -0.01, -A1, 0.010, 0.003, -A0, 0.0, "b")


static func _x3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


## the hundred and eight small wheels on its inner wall: whoever passes with a hand out sets them going, and they run down one after the other
static func _drums(z: Node3D, k: Cd) -> void:
	var p := Cd.new()
	p.lathe("copp.w", PackedVector2Array([v2(0.0, 0.02), v2(0.146, 0.02), v2(0.163, 0.036), v2(0.163, 0.600), v2(0.150, 0.622), v2(0.0, 0.640)]), 22)
	for y: float in [0.098, 0.522]:      # (two rings, bright where the hands go)
		p.lathe("brass", PackedVector2Array([v2(0.162, y - 0.017), v2(0.172, y - 0.010), v2(0.172, y + 0.010), v2(0.162, y + 0.017)]), 22)
	p.lathe("brass", PackedVector2Array([v2(0.030, 0.636), v2(0.026, 0.655), v2(0.036, 0.675), v2(0.022, 0.700), v2(0.0, 0.708)]), 12)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		p.tube("wal", PackedVector3Array([Vector3(cos(a) * 0.08, 0.036, sin(a) * 0.08), Vector3(cos(a) * 0.205, 0.036, sin(a) * 0.205)]), 0.010, 6, true)
	_letters(p, "ink.r", "sea", 0.1662, 0.19, 0.24)
	var at: Array = []
	for i in 8:
		var j: int = ROUND[i]
		var a := corner(INNER, j)
		var b := corner(INNER, (j + 1) % 8)
		var m := (a + b) * 0.5
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, m * 2.0, 0.0)
		var xs: Array = []
		if j == 6:
			for s: float in [-1.0, 1.0]:
				for q in 5:
					xs.append(L * 0.5 + s * (1.86 + 0.425 * q))
		else:
			for q in 14:
				xs.append(L * 0.5 + (q - 6.5) * 0.515)
		xs.sort()
		var runs: Array = [[float(xs[0]) - 0.30, float(xs[-1]) + 0.30]] if j != 6 else [[float(xs[0]) - 0.26, float(xs[4]) + 0.26], [float(xs[5]) - 0.26, float(xs[9]) + 0.26]]
		k.push(fr)
		for run: Array in runs:      # they stand between two shelves of dark wood
			k.bx("wood", run[0], 0.66, 0.0, run[1], 0.72, 0.42, 0.008, "n")
			k.bx("wood", run[0], 1.58, 0.0, run[1], 1.65, 0.46, 0.008, "n")
			k.sol_box(run[0], 0.55, 0.0, run[1], 1.70, 0.44)
			var n := maxi(1, roundi((float(run[1]) - float(run[0])) / 1.8))
			for q in n + 1:
				var x := lerpf(float(run[0]) + 0.05, float(run[1]) - 0.05, float(q) / n)
				k.bx("wood", x - 0.045, 0.40, 0.0, x + 0.045, 0.66, 0.30, 0.006, "n")
				k.bx("wood", x - 0.04, 0.72, 0.0, x + 0.04, 1.58, 0.07, 0.0, "ntb")
		k.pop()
		for x: float in xs:
			at.append(fr * Vector3(x, 0.745, 0.235))
	var built := Node3D.new()
	built.name = "SmallWheels"
	z.add_child(built)
	var am := Cd._mesh(p, z.mats, p.bufs.keys())
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = am
	mm.instance_count = at.size()
	var turn := PackedFloat32Array()
	var way := PackedFloat32Array()
	turn.resize(at.size())
	way.resize(at.size())
	for j in at.size():
		way[j] = fposmod(j * 2.399, TAU)
		mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, way[j]), at[j]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta("moves", true)
	built.add_child(mi)
	# ONE OF THEM, BY THE NORTH DOOR, TURNS THE OTHER WAY, and never quite stops. Round its head is tied a strip of black hair, with nine knots in it
	var odd := 0
	for j in at.size():
		if (at[j] as Vector3).distance_to(Vector3(2.3, 0.7, -9.0)) < (at[odd] as Vector3).distance_to(Vector3(2.3, 0.7, -9.0)):
			odd = j
	var hk := Cd.new()
	var tied: Cd = hk.parts[House.over(hk)]
	var tail := MeshInstance3D.new()
	tail.name = "NineKnots"
	tail.mesh = Cd._mesh(tied, z.mats, tied.bufs.keys())
	tail.layers = z.call("layers")
	tail.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	tail.set_meta("moves", true)
	tail.transform = Transform3D(Basis(Vector3.UP, way[odd]), at[odd])
	built.add_child(tail)
	z.thing({"id": "temple.back", "p": (at[odd] as Vector3) + Vector3(0.0, 0.62, -0.10), "kind": "look", "reach": 1.9})
	var st := {"turn": turn, "way": way, "at": at, "last": Vector3.INF}
	z.set_meta("drums", st)
	z.tick(func(dt: float) -> void:
		var h: Node = z.host
		var T: PackedFloat32Array = st["turn"]
		var W: PackedFloat32Array = st["way"]
		if h != null and h.get("cam") != null:
			var e: Vector3 = z.global_transform.affine_inverse() * (h.get("cam") as Node3D).global_position
			var last: Vector3 = st["last"]
			var v := 0.0 if last == Vector3.INF else minf(e.distance_to(last) / maxf(dt, 0.001), 3.0)
			if e.y < HIGH and v > 0.25:
				for j in at.size():
					var q: Vector3 = at[j]
					if Vector2(e.x - q.x, e.z - q.z).length_squared() < 0.95:
						T[j] = maxf(T[j], 2.0 + 2.6 * v)
			st["last"] = e
		T[odd] = maxf(T[odd], 0.62)
		for j in T.size():
			if T[j] > 0.02:
				T[j] *= exp(-dt * 0.32)
				W[j] = fposmod(W[j] + T[j] * dt * (1.0 if j != odd else -1.0), TAU)
				mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, W[j]), at[j]))
		tail.transform = Transform3D(Basis(Vector3.UP, W[odd]), at[odd])
		st["turn"] = T
		st["way"] = W)
	var all := func() -> void:
		var T: PackedFloat32Array = st["turn"]
		for j in T.size():
			T[j] = 7.0 + 2.0 * sin(j * 1.3)
		st["turn"] = T
	z.thing({"id": "temple.drums", "p": Vector3(-9.6, 1.2, 0.0), "kind": "use", "reach": 2.4, "act": all})


# ------------------------------------------------------------------ the shaft from the water to the wheel
static func _shaft(z: Node3D, k: Cd) -> void:
	var q := Cd.new()
	var z0 := 2.62
	var z1 := 29.2
	q.tube("bron", PackedVector3Array([Vector3(0, 0, z0), Vector3(0, 0, 15.0), Vector3(0, 0, z1)]), 0.115, 16, true)
	for zz: float in [3.55, 8.3, 9.1, 11.2, 13.3, 15.9, 19.2, 25.3]:
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zz)))
		q.lathe_z("brass", Vector3(0, 0, -0.05), 0.20, 0.10, 20)
		q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		q.lathe_z("brass", Vector3(0, 0, -0.05), 0.20, 0.10, 20)
		q.pop()
		q.pop()
	# the lantern pinion: two discs and sixteen staves
	for zz: float in [2.66, 3.10]:
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zz)))
		q.lathe_z("wal.p", Vector3(0, 0, -0.03), 0.56, 0.06, 32)
		q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		q.lathe_z("wal.p", Vector3(0, 0, -0.03), 0.56, 0.06, 32)
		q.pop()
		q.pop()
	for j in 16:
		var a := TAU * j / 16.0
		q.tube("brass", PackedVector3Array([Vector3(cos(a) * 0.46, sin(a) * 0.46, 2.68), Vector3(cos(a) * 0.46, sin(a) * 0.46, 3.08)]), 0.030, 6)
	# in the works: a pulley for each of the three belts, a cam for the bellows
	for c: Array in [[19.9, 0.62], [21.2, 0.50], [22.5, 0.50]]:
		q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, c[0])))
		var r: float = c[1]
		q.lathe("wal.p", PackedVector2Array([v2(0.0, -0.14), v2(r - 0.02, -0.14), v2(r + 0.02, -0.12), v2(r, -0.09), v2(r + 0.012, 0.0), v2(r, 0.09), v2(r + 0.02, 0.12), v2(r - 0.02, 0.14), v2(0.0, 0.14)]), 32)
		q.pop()
	var node: Node3D = z.mover("Shaft", q, Transform3D(Basis.IDENTITY, Vector3(0, SHAFT, 0)))
	var st: Dictionary = z.get_meta("turning")
	var ph := {"a": 0.0}
	z.set_meta("shaft", ph)
	z.tick(func(dt: float) -> void:
		var a := dt * float(st["w"]) * TAU / TURN * GEAR
		ph["a"] = float(ph["a"]) + a
		node.rotate_object_local(Vector3.BACK, a))
	# where it lies: a stirrup of iron from each wall's port, and a pair of legs behind the pinion
	for zz: float in [3.55]:
		for s: float in [-1.0, 1.0]:
			k.tube("iron", PackedVector3Array([Vector3(s * 0.22, SHAFT, zz), Vector3(s * 0.30, SHAFT - 0.3, zz), Vector3(s * 0.62, 0.46, zz + 0.5), Vector3(s * 0.66, 0.0, zz + 0.52)]), 0.045, 9)
		k.tube("iron", PackedVector3Array([Vector3(-0.42, 1.9, zz + 0.27), Vector3(0.42, 1.9, zz + 0.27)]), 0.030, 8)
	for zz: float in [11.2]:
		for s: float in [-1.0, 1.0]:
			k.tube("iron", PackedVector3Array([Vector3(s * 0.23, SHAFT, zz), Vector3(s * 0.30, SHAFT + 0.34, zz), Vector3(s * 0.30, HIGH - 0.16, zz)]), 0.030, 8)
	k.tube("iron", PackedVector3Array([Vector3(-0.30, SHAFT + 0.34, 11.2), Vector3(0.30, SHAFT + 0.34, 11.2)]), 0.016, 7)      # (its cross-bar: it is warm there)
	for s: float in [0.10, 0.215]:
		k.put(Craft.sock(k, "kn.#7a4a32", 0.25), Transform3D(Basis(Vector3.UP, PI + 0.10 * sin(s * 40.0)), Vector3(s, SHAFT + 0.345, 11.182)))
	k.sol_box(-0.8, 0.0, 3.4, 0.8, 1.2, 4.2)
	z.thing({"id": "temple.shaft", "p": Vector3(0, 2.2, 11.2), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ what the wheels do besides
static func _sack(k: Cd, key := "mu.cm") -> String:
	var nm := "sack_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rows: Array = []
	for t in 15:
		var s := t / 14.0
		var r := lerpf(0.25 * (0.84 + 0.30 * sin(PI * pow(minf(s / 0.80, 1.0), 0.8))), 0.052 + 0.085 * smoothstep(0.86, 1.0, s), smoothstep(0.62, 0.86, s))
		var row := PackedVector3Array()
		for c in 19:
			var a := TAU * c / 18.0
			var frill := 1.0 + 0.22 * cos(a * 6.0) * smoothstep(0.70, 1.0, s)
			row.append(Vector3(cos(a) * r * frill * lerpf(1.15, 1.0, s) * (1.0 + 0.03 * cos(a * 5.0 + s * 3.0)), 0.74 * s, sin(a) * r * frill * lerpf(0.88, 1.0, s) * (1.0 + 0.04 * sin(a * 4.0))))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, true)
	var neck := PackedVector3Array()
	for c in 13:
		neck.append(Vector3(cos(TAU * c / 12.0) * 0.062, 0.636, sin(TAU * c / 12.0) * 0.058))
	p.tube("rope", neck, 0.009, 5)
	p.sol_box(-0.27, 0.0, -0.21, 0.27, 0.72, 0.21)
	return nm


static func _works(z: Node3D, k: Cd) -> void:
	const Z0 := 18.4
	const Z1 := 25.2
	const H := 5.6
	var poly := Cd.rect2(-14.0, Z0, 14.0, Z1)
	var r := {"id": "temple.mill", "poly": poly, "y": 0.0, "h": H, "c": v2(0, (Z0 + Z1) * 0.5), "b": Rect2(-14, Z0, 28, Z1 - Z0), "links": (Rooms.rec(z, "temple.mill") as Dictionary)["links"], "name": "the works"}
	var glass := func(x: float) -> Dictionary: return {"x": x, "y": 2.1, "w": 0.95, "h": 1.7, "head": "persian", "n": 8, "orders": [[0.16, 0.05, "cu.sl"]], "rev": "pt.wh", "deep": 0.55, "sill": "cu.sl", "open": true}
	r["walls"] = Rooms.walls(z, r, {"bands": [[0.0, 1.15, DARK, 0.03], [1.15, 99.0, "wipes"]], "wall": [], "door": {"w": {"orders": [[0.13, 0.06, "cu.cm"]], "rev": "cu.cm"}, "g": {"orders": [[0.13, 0.06, "cu.cm"]], "rev": "cu.cm"}}},
		{"win": {3: [glass.call(0.0)], 0: [glass.call(-8.4), glass.call(8.4)]},
		"more": {0: [{"x": 0.0, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.66, "sill": ""}],
			2: [{"x": 0.0, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.7, "sill": ""},
				{"x": 3.35, "y": 0.95, "w": 3.6, "h": 4.1, "head": "round", "n": 16, "orders": [[0.26, 0.06, "cu.cm"]], "rev": "cu.cm", "deep": 0.7, "sill": "cu.sl"},
				{"x": -3.35, "y": 0.95, "w": 3.6, "h": 4.1, "head": "round", "n": 16, "orders": [[0.26, 0.06, "cu.cm"]], "rev": "cu.cm", "deep": 0.7, "sill": "cu.sl"}]}})
	Rooms.ceiling(z, r, poly, H, {"k": "beams", "beam": "beam.k", "board": "smok.w", "bracket": "beam.k", "gold": "beam.k", "gap": 1.75, "h": 0.30, "w": 0.22})
	Rooms.shade_top(z, poly, H + 0.4)
	# the floor, and the tail water in its channel under a grating
	for q: PackedVector2Array in Rooms.cut(poly, [Cd.rect2(-0.5, Z0 - 0.1, 0.5, Z1 + 0.1)]):
		k.flat("cu.gy", q, 0.0)
	for s: float in [-1.0, 1.0]:
		k.quad("cu.sl", Vector3(s * 0.5, -0.45, Z0), Vector3(s * 0.5, -0.45, Z1), Vector3(s * 0.5, 0.0, Z1), Vector3(s * 0.5, 0.0, Z0), Vector3(-s, 0, 0))
	Flow.ribbon(k, "wa.rill", PackedVector2Array([v2(0, Z1 + 0.8), v2(0, Z0 - 1.1)]), 1.0, -0.13)
	for q in 46:
		k.bx("iron", -0.52, -0.035, Z0 + 0.11 + q * 0.146, 0.52, 0.0, Z0 + 0.15 + q * 0.146, 0.0, "bew")
	k.sol_floor(poly, 0.0)
	z.area(Vector3(3.35, 2.9, Z1 + 0.5), Vector3(0, -0.1, -1), 3.4, 3.6, DAY, 0.85, 9.0, {"role": "day", "gi": 1.2})
	z.area(Vector3(-3.35, 2.9, Z1 + 0.5), Vector3(0, -0.1, -1), 3.4, 3.6, DAY, 0.85, 9.0, {"role": "day", "gi": 1.2})
	z.area(Vector3(-13.8, 2.9, r["c"].y), Vector3(1, -0.2, 0), 0.9, 1.6, DAY, 1.6, 7.0, {"role": "day", "gi": 1.2})
	for x: float in [-9.6, 9.0]:
		Sets.hung(z, r, "glass", x, -0.6, H - 0.3, 1.9, 0.8, 7.0, {"glow": "g.oil", "key": "iron", "role": {"role": "eve", "by": 0.45}})
	z.probe(Vector3(0, 2.8, r["c"].y), Vector3(28.0, 5.8, 7.0), {"box": true, "interior": true, "off": Vector3(-3.0, 0.4, -1.0)})
	# --- barley: two stones, a hopper over them, a chest that fills
	k.push(Transform3D(Basis.IDENTITY, Vector3(-6.4, 0, 20.9)))
	k.sb("poly", -1.35, 0.0, -1.35, 1.35, 0.62, 1.35, 0.02, "b")
	k.sb("poly", -1.05, 0.0, 1.35, 0.15, 0.31, 1.80, 0.02, "bn")
	k.lathe("cu.cm", PackedVector2Array([v2(1.02, 0.62), v2(1.05, 0.66), v2(1.05, 0.92), v2(0.99, 0.96)]), 48)
	k.lathe("wood", PackedVector2Array([v2(1.12, 0.62), v2(1.12, 0.90)]), 24)
	k.lathe("wood", PackedVector2Array([v2(1.12, 0.90), v2(1.06, 0.90)]), 24)
	k.sol_cyl(Vector3(0, 0.6, 0), 1.12, 0.75)
	for a: float in [0.6, 2.2, 3.9, 5.4]:
		k.tube("wood", PackedVector3Array([Vector3(cos(a) * 1.0, 0.9, sin(a) * 1.0), Vector3(cos(a) * 0.72, 1.62, sin(a) * 0.72)]), 0.034, 7)
	k.taper("wal.p", Cd.rect2(-0.16, -0.16, 0.16, 0.16), 1.32, Cd.rect2(-0.62, -0.62, 0.62, 0.62), 1.98, {"top": false, "bot": false})
	k.taper("wal.p", Cd.rect2(-0.13, -0.13, 0.13, 0.13), 1.34, Cd.rect2(-0.59, -0.59, 0.59, 0.59), 1.98, {"top": false, "bot": false, "in": true})
	k.band("wal.p", Cd.rect2(-0.62, -0.62, 0.62, 0.62), Cd.rect2(-0.59, -0.59, 0.59, 0.59), 1.98)
	k.flat("food.white", Cd.rect2(-0.49, -0.49, 0.49, 0.49), 1.84)
	k.tube("mu.cm", PackedVector3Array([Vector3(1.0, 0.84, 0.35), Vector3(1.30, 0.74, 0.5), Vector3(1.52, 0.50, 0.62), Vector3(1.60, 0.42, 0.66)]), [0.13, 0.12, 0.10, 0.10], 9)
	k.sb("wal.p", 1.42, 0.0, 0.2, 2.30, 0.46, 1.12, 0.012, "bt")
	k.flat("food.white", Cd.rect2(1.45, 0.23, 2.27, 1.09), 0.40)
	k.pop()
	var stone := Cd.new()
	stone.lathe("cu.gy", PackedVector2Array([v2(0.98, 0.0), v2(1.0, 0.04), v2(1.0, 0.26), v2(0.96, 0.30), v2(0.26, 0.33), v2(0.22, 0.30), v2(0.22, 0.1)]), 48)
	stone.tube("iron", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.42, 0)]), 0.05, 10, true)
	stone.bx("iron", -0.30, 0.28, -0.045, 0.30, 0.345, 0.045, 0.01)
	var runner: Node3D = z.mover("Runner", stone, Transform3D(Basis.IDENTITY, Vector3(-6.4, 0.965, 20.9)))
	z.hears("mill", Vector3(-6.4, 1.0, 20.9), 52.0, {"here": true, "pitch": 1.42})
	# --- butter: three churns in a row, their staffs going up and down on one crank
	var staffs: Array = []
	for j in 3:
		var c := Vector3(-11.9, 0, 19.7 + 1.05 * j)
		k.push(Transform3D(Basis.IDENTITY, c))
		k.lathe("wal.p", PackedVector2Array([v2(0.26, 0.0), v2(0.27, 0.02), v2(0.21, 1.05), v2(0.235, 1.09), v2(0.19, 1.10), v2(0.05, 1.10)]), 20)
		for y: float in [0.10, 0.42, 0.74, 1.0]:
			var rr := 0.27 - 0.06 * y
			k.lathe("brass", PackedVector2Array([v2(rr, y - 0.022), v2(rr + 0.014, y - 0.018), v2(rr + 0.014, y + 0.018), v2(rr, y + 0.022)]), 24)
		k.sol_cyl(Vector3.ZERO, 0.28, 1.1)
		k.pop()
		var s := Cd.new()
		s.tube("wood", PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 1.25, 0)]), 0.028, 8, true)
		s.tube("wood", PackedVector3Array([Vector3(-0.17, 1.14, 0), Vector3(0.17, 1.14, 0)]), 0.022, 7, true)
		staffs.append(z.mover("Churn%d" % j, s, Transform3D(Basis.IDENTITY, c + Vector3(0, 1.3, 0))))
	k.bx("wood", -12.05, 3.0, 18.45, -11.75, 3.2, 22.6, 0.01)
	for j in 3:
		k.put(Parts.jar(k, 0.42, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(-13.4, 0.0, 19.4 + 0.62 * j)))
	z.prop("xanadu_common_table", Vector3(-13.3, 0.0, 22.6), PI * 0.5, 1.0, PALE)
	k.put(Shed.basket(k, "bread", 0.22), Transform3D(Basis.IDENTITY, Vector3(-13.2, 0.80, 22.3)))
	# --- flags: the press, the blocks, and what it has printed today hung up to dry
	z.prop("xanadu_common_press", Vector3(8.6, 0.0, 20.0), 0.0, 1.0, PALE)
	z.thing({"id": "temple.wipes", "p": Vector3(9.9, 1.8, 18.45), "kind": "look", "reach": 3.0})
	z.prop("xanadu_common_tablet_rack", Vector3(11.6, 0.0, 18.8), 0.0, 1.0, PALE)
	z.prop("xanadu_common_tablet_rack", Vector3(12.9, 0.0, 18.8), 0.0, 1.0, PALE)
	z.prop("xanadu_common_workbench", Vector3(5.9, 0.0, 18.95), 0.0, 1.0, PALE)
	for j in 5:
		Garden.flags(k, Vector3(3.2, 3.95, 19.2 + 1.15 * j), Vector3(13.7, 4.05, 19.0 + 1.15 * j), 0.16, 0.37)
	for j in 8:
		k.bx(["mu.cm", "mu.#c9bda3", "mu.#b7a98c"][j % 3], 9.9 + 0.36 * (j % 4), 0.78 + 0.05 * (j / 4), 19.75, 10.22 + 0.36 * (j % 4), 0.82 + 0.05 * (j / 4), 20.2, 0.004)
	z.prop("xanadu_common_table", Vector3(10.6, 0.0, 19.98), 0.0, 1.0, PALE)
	# --- breath: two bellows as long as a bed. By day they blow the smith's fire of whoever asks; by night the upper wheel fills them, and four mouths sing
	var lungs: Array = []
	for j in 2:
		var b := Cd.new()
		_bellows(b)
		lungs.append(z.mover("Bellows%d" % j, b, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(11.4, 0.42, 22.0 + 1.5 * j))))
		k.sb("wood", 10.05, 0.0, 21.62 + 1.5 * j, 12.8, 0.42, 21.78 + 1.5 * j, 0.01, "b")
		k.sb("wood", 10.05, 0.0, 22.22 + 1.5 * j, 12.8, 0.42, 22.38 + 1.5 * j, 0.01, "b")
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(9.9, 0.50, 22.0), Vector3(9.3, 0.50, 22.0), Vector3(9.3, 0.50, 23.5), Vector3(9.9, 0.50, 23.5)]), 0.2, 6), 0.075, 12)
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(9.3, 0.50, 22.75), Vector3(7.4, 0.50, 22.75), Vector3(7.4, 5.0, 22.75), Vector3(7.4, 5.0, 18.3)]), 0.35, 8), 0.12, 16)
	for y: float in [1.2, 2.6, 4.0]:
		k.lathe_at("brass", v2(7.4, 22.75), PackedVector2Array([v2(0.12, y), v2(0.155, y + 0.01), v2(0.155, y + 0.07), v2(0.12, y + 0.08)]), 18)
	k.sol_cyl(Vector3(7.4, 0, 22.75), 0.16, 3.0)
	# --- the store: what is in the sacks is what there is
	for q: Array in [[-9.1, 24.5, 0.1], [-9.75, 24.55, -0.2], [-10.4, 24.5, 0.3], [-11.05, 24.6, 0.0], [-9.4, 23.95, 0.5], [-10.1, 23.95, 0.1], [-10.8, 23.9, -0.3], [-9.1, 24.0, 0.2]]:
		k.put(_sack(k), Transform3D(Basis(Vector3.UP, float(q[2])), Vector3(q[0], 0.0, q[1])))
	for q: Array in [[-9.5, 24.5, 1.4], [-10.2, 24.52, 1.7]]:
		k.put(_sack(k), Transform3D(Basis(Vector3.UP, float(q[2])) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], 0.92, q[1] - 0.3)))
	z.prop("xanadu_works_weigh_scale", Vector3(-12.6, 0.0, 24.6), PI, 1.0, PALE)
	z.prop("xanadu_common_stool", Vector3(-4.4, 0.0, 20.2), 0.4, 1.0, PALE)
	z.prop("xanadu_common_stool", Vector3(7.0, 0.0, 20.4), 1.1, 1.0, PALE)
	k.put(Parts.jar(k, 0.7, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(13.4, 0.0, 21.0)))
	# belts from the shaft to what they drive
	for q: Array in [[19.9, 0.62, Vector3(-6.4, 2.6, 19.9), 0.30, "Runner"], [21.2, 0.50, Vector3(-11.9, 3.1, 21.2), 0.22, ""], [22.5, 0.50, Vector3(8.7, 1.9, 22.5), 0.26, ""]]:
		var to: Vector3 = q[2]
		var c := Vector3(0, SHAFT, q[0])
		var d := (to - c).normalized()
		var nn := Vector3(-d.y, d.x, 0.0)
		for s: float in [-1.0, 1.0]:
			var p0 := c + nn * s * float(q[1])
			var p1 := to + nn * s * float(q[3])
			for e: float in [-1.0, 1.0]:
				k.quad("strapl", p0 - Vector3(0, 0, 0.055), p0 + Vector3(0, 0, 0.055), p1 + Vector3(0, 0, 0.055), p1 - Vector3(0, 0, 0.055), nn * e)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), to))
		k.lathe("wal.p", PackedVector2Array([v2(0.0, -0.12), v2(float(q[3]) - 0.01, -0.12), v2(float(q[3]) - 0.01, 0.12), v2(0.0, 0.12)]), 24)
		k.pop()
	k.tube("iron", PackedVector3Array([Vector3(-6.4, 1.9, 20.9), Vector3(-6.4, 2.6, 20.9), Vector3(-6.4, 2.75, 20.9)]), 0.05, 10, true)
	k.tube("iron", PackedVector3Array([Vector3(-6.4, 2.6, 19.7), Vector3(-6.4, 2.6, 21.1)]), 0.045, 10, true)
	for q: Array in [[-6.4, 2.6, 19.75], [-11.9, 3.1, 21.0], [8.7, 1.9, 22.3], [8.7, 1.9, 22.75]]:
		k.tube("wood", PackedVector3Array([Vector3(q[0], float(q[1]) - 0.05, q[2]), Vector3(q[0], H, q[2])]), 0.05, 8)
	var ph: Dictionary = {}
	z.tick(func(_dt: float) -> void:
		if ph.is_empty():
			ph.merge(z.get_meta("shaft", {"a": 0.0}))
		var a := float((z.get_meta("shaft", {"a": 0.0}) as Dictionary)["a"])
		runner.rotation.y = -a * 2.0
		for j in 3:
			(staffs[j] as Node3D).position.y = 1.3 + 0.24 * sin(a * 2.2 + TAU * j / 3.0)
		for j in 2:
			(lungs[j] as Node3D).scale.y = 0.72 + 0.28 * sin(a * 0.8 + PI * j))
	z.thing({"id": "temple.stones", "p": Vector3(-6.4, 1.2, 22.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "temple.press", "p": Vector3(8.6, 1.0, 20.9), "kind": "use", "reach": 2.2})
	z.thing({"id": "temple.bellows", "p": Vector3(10.4, 1.0, 22.8), "kind": "look", "reach": 2.4})
	z.thing({"id": "temple.churns", "p": Vector3(-11.4, 1.0, 20.7), "kind": "look", "reach": 2.0})


## a bellows 2.5 long, 1 wide, its nose at -z, breathing up to 0.9 high (whoever draws it squeezes it in y)
static func _bellows(b: Cd) -> void:
	var out := PackedVector2Array([v2(-0.10, -1.25), v2(0.10, -1.25), v2(0.42, -0.75), v2(0.50, 0.35), v2(0.40, 1.05), v2(0.20, 1.25), v2(-0.20, 1.25), v2(-0.40, 1.05), v2(-0.50, 0.35), v2(-0.42, -0.75)])
	b.prism("wal.p", out, 0.0, 0.05)
	var n := 9
	for j in n:      # the folds: leather, in and out
		var y0 := 0.05 + 0.80 * j / n
		var y1 := 0.05 + 0.80 * (j + 1) / n
		var g0 := Cd.inset(out, 0.02 if j % 2 == 0 else 0.13)
		var g1 := Cd.inset(out, 0.13 if j % 2 == 0 else 0.02)
		b.taper("le.#4a3018", g0, y0, g1, y1, {"top": false, "bot": false})
	b.prism("wal.p", out, 0.85, 0.90)
	for x: float in [-0.22, 0.22]:
		b.bx("brass", x - 0.03, 0.90, -0.9, x + 0.03, 0.915, 1.1, 0.0, "b")
	b.lathe_at("brass", v2(0, 0.4), PackedVector2Array([v2(0.16, 0.90), v2(0.16, 0.925), v2(0.02, 0.93), v2(0.02, 1.02), v2(0.0, 1.03)]), 20)


# ------------------------------------------------------------------ the two wheels
## one of them, its axle along z, its middle at the origin: forty buckets, two rims, sixteen arms
static func _water_wheel(q: Cd, w: float) -> void:
	const N := 40
	for s: float in [-1.0, 1.0]:
		var zz := s * w * 0.5
		for t in 2:      # the shrouds
			var r0: float = [WR - 0.50, WR - 0.44][t]
			var r1: float = [WR, WR - 0.06][t]
			var a: Array = []
			var o := PackedVector3Array()
			var i := PackedVector3Array()
			for c in 81:
				var an := TAU * c / 80.0
				o.append(Vector3(cos(an) * r1, sin(an) * r1, zz + s * (0.05 if t == 0 else 0.06)))
				i.append(Vector3(cos(an) * r0, sin(an) * r0, zz + s * (0.05 if t == 0 else 0.06)))
			a = [i, o]
			q.sheet("woodw" if t == 0 else "wetm", a, true, s, true)
		var o2 := PackedVector3Array()
		var i2 := PackedVector3Array()
		for c in 81:
			var an := TAU * c / 80.0
			o2.append(Vector3(cos(an) * WR, sin(an) * WR, zz + s * 0.05))
			i2.append(Vector3(cos(an) * WR, sin(an) * WR, zz - s * 0.02))
		q.sheet("iron", [i2, o2], true, -s)
		for j in 8:
			var a2 := TAU * j / 8.0
			q.push(Transform3D(Basis(Vector3.BACK, a2), Vector3(0, 0, zz)))
			q.bx("woodw", 0.25, -0.085, -0.055, WR - 0.46, 0.085, 0.055, 0.012, "ew")
			q.bx("woodw", 1.55, -0.68, -0.045, 1.71, 0.68, 0.045, 0.01)
			q.pop()
	for j in N:      # a bucket: a floor and a slanting face
		var a := TAU * j / N
		var P := func(r: float, da: float, zz: float) -> Vector3: return Vector3(cos(a + da) * r, sin(a + da) * r, zz)
		var h := w * 0.5
		var st := TAU / N
		for e: float in [-1.0, 1.0]:
			q.quad("wetm", P.call(WR - 0.47, 0.0, -h), P.call(WR - 0.47, 0.0, h), P.call(WR - 0.02, st * 0.95, h), P.call(WR - 0.02, st * 0.95, -h), Vector3(-sin(a), cos(a), 0) * e)
			q.quad("woodw", P.call(WR - 0.47, 0.0, -h), P.call(WR - 0.47, 0.0, h), P.call(WR - 0.47, st, h), P.call(WR - 0.47, st, -h), Vector3(cos(a), sin(a), 0) * -e)
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	q.lathe("wal.o", PackedVector2Array([v2(0.30, -w * 0.5 - 0.16), v2(0.34, -w * 0.5 - 0.12), v2(0.34, w * 0.5 + 0.12), v2(0.30, w * 0.5 + 0.16)]), 20)
	q.pop()


## the outline of the stone frames on either side of them, stepped, as at the great river wheels far to the north
static func frame_line() -> PackedVector2Array:
	return PackedVector2Array([v2(-8.0, -1.3), v2(9.8, -1.3), v2(9.8, 6.2), v2(8.8, 6.2), v2(8.8, 8.6), v2(7.7, 8.6), v2(7.7, 11.2), v2(6.7, 11.2), v2(6.7, 14.9), v2(0.95, 14.9), v2(0.95, 16.9), v2(-0.95, 16.9), v2(-0.95, 12.6), v2(-2.8, 12.6), v2(-2.8, 10.2), v2(-4.6, 10.2), v2(-4.6, 8.2), v2(-6.4, 8.2), v2(-6.4, 6.2), v2(-8.0, 6.2)])


static func _arch(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	var l := Cd.outline("round" if w > 1.6 else "persian", w, h, 10)
	return Cd.moved(l, v2(x, y))


## the two frames themselves (they stand out of doors, so the shells draw them: cd_shell_temple.gd)
static func frames(k: Cd) -> void:
	var line := frame_line()
	var holes: Array = [_arch(3.35, 0.95, 3.6, 4.1), _arch(-3.35, 0.95, 3.6, 4.1), _arch(-6.9, 0.95, 1.2, 3.4), _arch(7.9, 0.95, 1.5, 3.9), _arch(2.35, 8.9, 1.9, 4.9), _arch(5.75, 8.9, 1.0, 4.5), _arch(-1.9, 7.2, 1.2, 3.6), _arch(-4.0, 6.2, 0.9, 2.5), _arch(4.3, 6.1, 1.5, 2.2)]
	for w: Array in WHEELS:
		var c := PackedVector2Array()
		for j in 20:
			c.append(v2(float(w[0]) + cos(TAU * j / 20.0) * 0.24, float(w[1]) + sin(TAU * j / 20.0) * 0.24))
		holes.append(c)
	var fz: Array = [[RACE[0] - 0.7, RACE[0]], [RACE[1], RACE[1] + 0.8]]
	for e in 2:
		var z0: float = fz[e][0]
		var z1: float = fz[e][1]
		var n := line.size()
		for side in 2:
			var zz := z0 if side == 0 else z1
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zz)))
			for part: PackedVector2Array in _less(line, holes):
				if e == 0 and side == 0:      # (the works' own wall stands before its lower part)
					for up: PackedVector2Array in Geometry2D.intersect_polygons(part, Cd.rect2(-40, 5.9, 40, 40)):
						k.plate("cu.cm", up, 0.0, {"back": true})
				else:
					k.plate("cu.cm", part, 0.0, {"back": side == 0})
			k.pop()
		for j in n:      # its edges, a coping of slate on every step
			var a := line[j]
			var b := line[(j + 1) % n]
			if a.y < -1.2 and b.y < -1.2:
				continue
			var out := (b - a).orthogonal().normalized()
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.05, line):
				out = -out
			k.quad("cu.cm", Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1), Vector3(out.x, out.y, 0))
			if absf(a.y - b.y) < 0.01:
				k.bx("cu.sl", minf(a.x, b.x) - 0.07, a.y - 0.02, z0 - 0.07, maxf(a.x, b.x) + 0.07, a.y + 0.10, z1 + 0.07, 0.012)
		for h: PackedVector2Array in holes:
			if e == 0 and (h[0] as Vector2).y < 1.2 and absf((h[0] as Vector2).x) < 5.4:      # (the works' two great arches bring their own reveals)
				continue
			var up0 := PackedVector3Array()
			var up1 := PackedVector3Array()
			for p: Vector2 in h:
				up0.append(Vector3(p.x, p.y, z0))
				up1.append(Vector3(p.x, p.y, z1))
			k.rule("cu.gy", up0, up1, -1.0 if Cd.area2(h) > 0.0 else 1.0, true)
	k.sol_box(-8.0, -1.3, RACE[1], 9.8, 6.2, float(RACE[1]) + 0.8)
	k.sol_box(-8.0, 5.6, float(RACE[0]) - 0.7, 9.8, 6.2, RACE[0])


static func _race(z: Node3D, k: Cd) -> void:
	# the pit
	k.flat("wetr", Cd.rect2(-8.0, RACE[0], 9.8, RACE[1]), -1.0)
	for x: float in [-6.4, 8.2]:
		k.bx("cu.cm", x - 0.3 if x > 0.0 else x - 1.6, -1.0, RACE[0], x + 1.6 if x > 0.0 else x + 0.3, 0.45, RACE[1], 0.0, "bns")
		k.sol_box(x - 0.3, -1.0, RACE[0], x + 0.3, 1.6, RACE[1])
	for s: float in [1.0, -1.0]:      # its walls, wet to the sill of the arches
		var zz := float(RACE[0]) + 0.004 if s > 0.0 else float(RACE[1]) - 0.004
		k.quad("wetr", Vector3(-6.1, -1.0, zz), Vector3(7.9, -1.0, zz), Vector3(7.9, 0.92, zz), Vector3(-6.1, 0.92, zz), Vector3(0, 0, s))
	Flow.ribbon(k, "wa.chute", PackedVector2Array([v2(7.9, 26.9), v2(-6.1, 26.9)]), 2.0, -0.13)
	# the wheels
	var nodes: Array = []
	var w := 1.45
	for j in 2:
		var q := Cd.new()
		_water_wheel(q, w)
		if j == 1:      # (the upper one's own axle; the lower's is the shaft itself)
			q.tube("bron", PackedVector3Array([Vector3(0, 0, -1.9), Vector3(0, 0, 1.9)]), 0.115, 14, true)
		nodes.append(z.mover("WaterWheel%d" % j, q, Transform3D(Basis.IDENTITY, Vector3(WHEELS[j][0], WHEELS[j][1], 26.9))))
		z.hears("mill", Vector3(WHEELS[j][0], WHEELS[j][1], 26.9), 58.0, {"here": true, "pitch": 0.94 + 0.10 * j})
	z.tick(func(_dt: float) -> void:
		var a := float((z.get_meta("shaft", {"a": 0.0}) as Dictionary)["a"])
		(nodes[0] as Node3D).rotation.z = a
		(nodes[1] as Node3D).rotation.z = -a * 0.93)
	# the flume: over from the leat on the wall, round a corner, on to the upper wheel; what that lets go runs back on to the lower
	var top := float(WHEELS[1][1]) + WR + 0.34
	var low := float(WHEELS[0][1]) + WR + 0.30
	_flume(k)
	var f := Flow.new()
	var edge := func(x: float, y: float, hw: float) -> PackedVector3Array:
		var e := PackedVector3Array()
		for j in 7:
			e.append(Vector3(x, y, 26.9 - hw + 2.0 * hw * j / 6.0))
		return e
	f.sheet(edge.call(3.76, top + 0.18, 0.27), Vector3(1.4, 0, 0), top - 0.38, {"seg": 4, "dense": 0.9})
	f.sheet(edge.call(0.14, low + 0.19, 0.60), Vector3(-1.4, 0, 0), low - 0.32, {"seg": 4, "dense": 0.9})
	# what the buckets spill as they go down: the upper one's on its east side, the lower's on its west
	for q: Array in [[1.0, WHEELS[1], low + 0.2], [-1.0, WHEELS[0], -0.12]]:
		for j in 7:
			var a := 0.15 - 1.35 * j / 6.0
			var x := float(q[1][0]) + float(q[0]) * cos(a) * (WR + 0.02)
			var y := float(q[1][1]) + sin(a) * (WR + 0.02)
			if y > float(q[2]) + 0.2:
				f.sheet(edge.call(x, y, 0.66 - 0.05 * (j % 3)), Vector3(float(q[0]) * (0.25 + 0.1 * j), 0, 0), float(q[2]), {"seg": 7, "dense": 0.30 + 0.09 * j, "air": 0.6, "grain": 2.6})
	f.build(z, "RaceWater", {"rate": 1.6, "far": 90.0, "opacity": 0.8})
	Flow.foam(z, Vector3(-2.6, -0.10, 26.9), 1.4)
	Flow.spray(z, Vector3(-2.6, 0.2, 26.9), 1.1, {"amount": 90, "wide": 1.2, "spread": 40.0, "size": 0.05, "far": 40.0})
	Flow.spray(z, Vector3(6.6, low + 0.3, 26.9), 0.6, {"amount": 50, "wide": 0.8, "spread": 40.0, "size": 0.04, "far": 40.0})
	for q: Array in [[-7.0, 6.35, 25.5], [9.2, 6.35, 25.5], [-5.4, 8.35, 28.3], [8.2, 8.75, 28.3], [-3.6, 10.35, 25.5]]:      # what grows where it is always wet
		for j in 3:
			(z.grow() as RefCounted).call("put", ["fern", "mossh", "curtain"][j], Vector3(float(q[0]) + 0.25 * (j - 1), q[1], float(q[2]) + 0.2 * (j - 1)), INF, 0.8)
	z.thing({"id": "temple.wheels", "p": Vector3(3.35, 1.8, 25.0), "kind": "look", "reach": 2.8})


## the two troughs and the trestles: from a bronze mouth in the aqueduct's side to the upper wheel; under that, back to the lower
static func _flume(k: Cd) -> void:
	var top := float(WHEELS[1][1]) + WR + 0.34
	var low := float(WHEELS[0][1]) + WR + 0.30
	var way := PackedVector2Array([v2(0, 36.2), v2(0, 26.9), v2(3.75, 26.9)])
	_trough(k, way, top, 0.60)
	Flow.ribbon(k, "wa.rill", way, 0.56, top + 0.18)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 17.62, 36.36)))      # the mouth: a lip of bronze a hand above the trough
	k.bx("bron", -0.30, -0.24, -0.42, 0.30, -0.16, 0.02, 0.01, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("bron", s * 0.27 - 0.03, -0.18, -0.42, s * 0.27 + 0.03, 0.16, 0.02, 0.01, "n")
	k.bx("bron", -0.40, -0.34, -0.03, 0.40, 0.30, 0.02, 0.02, "n")
	k.quad("wa.rill", Vector3(-0.24, 0.0, 0.0), Vector3(0.24, 0.0, 0.0), Vector3(0.24, -0.03, -0.42), Vector3(-0.24, -0.03, -0.42), Vector3.UP)
	k.quad("wa.fall", Vector3(-0.24, -0.03, -0.42), Vector3(0.24, -0.03, -0.42), Vector3(0.24, 17.32 - 17.62 + 0.18, -0.55), Vector3(-0.24, 17.32 - 17.62 + 0.18, -0.55), Vector3(0, 0.2, -1).normalized())
	k.pop()
	for zz: float in [31.2, 33.7]:      # it stands on two trestles
		for s: float in [-1.0, 1.0]:
			k.tube("woodw", PackedVector3Array([Vector3(s * 1.5, -1.0, zz), Vector3(s * 0.36, top - 0.10, zz)]), 0.12, 8)
		for y: float in [3.4, 7.2, 11.0, 14.6]:
			var hw := lerpf(1.5, 0.36, (y + 1.0) / (top + 0.9)) + 0.18
			k.bx("woodw", -hw, y - 0.07, zz - 0.06, hw, y + 0.07, zz + 0.06, 0.01)
		for y: float in [3.4, 7.2, 11.0]:
			var h0 := lerpf(1.5, 0.36, (y + 1.0) / (top + 0.9))
			var h1 := lerpf(1.5, 0.36, (y + 4.6) / (top + 0.9))
			k.tube("woodw", PackedVector3Array([Vector3(-h0, y, zz + 0.09), Vector3(h1, y + 3.6, zz + 0.09)]), 0.05, 6)
	_trough(k, PackedVector2Array([v2(8.0, 26.9), v2(0.15, 26.9)]), low, 1.30)
	Flow.ribbon(k, "wa.rill", PackedVector2Array([v2(8.0, 26.9), v2(0.15, 26.9)]), 1.24, low + 0.19)


## what is left standing of all this while the temple's rooms are put away (cd_z_shells.gd)
static func from_afar(k: Cd) -> void:
	_flume(k)
	for j in 2:
		k.push(Transform3D(Basis.IDENTITY, Vector3(WHEELS[j][0], WHEELS[j][1], 26.9)))
		_water_wheel(k, 1.45)
		k.pop()
	k.flat("wetr", Cd.rect2(-8.0, RACE[0], 9.8, RACE[1]), -0.2)


## a polygon less some holes, in pieces that can be filled
static func _less(poly: PackedVector2Array, holes: Array) -> Array:
	var all: Array = []
	var xs: Array = []      # (cut into upright strips through the middle of every hole, so that no piece has a hole in it)
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for p in h:
			b = b.expand(p)
		xs.append(b.get_center().x)
	xs.sort()
	xs = [-100.0] + xs + [100.0]
	for j in xs.size() - 1:
		if float(xs[j + 1]) - float(xs[j]) < 1e-3:
			continue
		var todo: Array = Geometry2D.intersect_polygons(poly, Cd.rect2(xs[j], -100, xs[j + 1], 100))
		for h: PackedVector2Array in holes:
			var next: Array = []
			for q: PackedVector2Array in todo:
				next.append_array(Geometry2D.clip_polygons(q, h))
			todo = next
		for q: PackedVector2Array in todo:
			if absf(Cd.area2(q)) > 1e-3:
				all.append(q)
	return all


## an open trough of planks along a line, its floor at y, w wide inside
static func _trough(k: Cd, line: PackedVector2Array, y: float, w: float) -> void:
	for j in line.size() - 1:
		var a := line[j]
		var b := line[j + 1]
		var d := (b - a).normalized()
		var L := a.distance_to(b)
		k.push(Transform3D(Basis.looking_at(Vector3(-d.x, 0, -d.y), Vector3.UP), Vector3(a.x, y, a.y)))
		var h := w * 0.5
		var z0 := -h if j > 0 else 0.0
		var z1 := L + (h if j < line.size() - 2 else 0.0)
		k.bx("woodw", -h - 0.07, -0.09, z0, h + 0.07, 0.0, z1, 0.0)
		for s: float in [-1.0, 1.0]:
			var lo := z0 if j == 0 or s < 0.0 else h
			k.bx("woodw", minf(s * h, s * (h + 0.07)), 0.0, lo, maxf(s * h, s * (h + 0.07)), 0.36, z1 if j == line.size() - 2 or s < 0.0 else z1 - w, 0.0, "b")
		var n := maxi(1, int(L / 1.3))
		for q in n:
			k.bx("iron", -h - 0.085, -0.105, (q + 0.5) * L / n - 0.03, h + 0.085, 0.37, (q + 0.5) * L / n + 0.03, 0.0, "t")
		k.pop()


# ------------------------------------------------------------------ the monks' yard
const CELLS := [[-36.0, 8.0, -31.6, 12.5, 1], [-36.0, 13.0, -31.6, 17.5, 1], [-36.0, 18.4, -31.6, 22.9, 1], [-36.0, 23.4, -31.6, 28.0, 1],
	[-24.4, 8.0, -20.0, 12.2, 3], [-24.4, 12.7, -20.0, 16.7, 3], [-24.4, 19.3, -20.0, 23.3, 3], [-24.4, 23.8, -20.0, 28.0, 3]]      # x0, z0, x1, z1, the side its door is on
const CEIL := 3.1


## the eight Orders have not agreed on a colour, and up to as high as the abbot reaches each cell has its own: blue (the Azure Dream), crimson (the Flashing Eye), white (the White Lily),
## saffron (the History Monks), gold (the Beacon), green (the Viridian Thought), violet (the Violet Storm), turquoise (the Iridescent)
const OF_ORDER := ["lw.#566476", "lw.#6b4743", "lw.#cfc8b8", "lw.#a08e66", "lw.#a09a74", "lw.#5d695c", "lw.#5d5667", "lw.#5a7877"]


static func _cells(z: Node3D, k: Cd) -> void:
	const X0 := -31.1
	const X1 := -24.9
	var g: RefCounted = z.grow()
	for j in CELLS.size():
		_cell(z, k, j)
	# the walls between them, as they are seen from the yard: whitewash over adobe, bare earth at the foot where the rain jumps
	var bands: Array = [[0.0, 0.42, "ad.#6b4a34", 0.02], [0.42, 3.75, "pt.wh"]]
	for e in 2:
		var x := X0 if e == 0 else X1
		var ops: Array = []
		for c: Array in CELLS:
			if (int(c[4]) == 1) != (e == 0):
				continue
			var mz := (float(c[1]) + float(c[3])) * 0.5
			var s := (28.0 - mz) if e == 0 else (mz - 8.0)
			ops.append({"s": s, "w": 0.95, "h": 2.15, "head": "trap", "orders": [[0.16, -0.03, "cu.bk"]], "rev": "pt.wh", "deep": 0.25})
			ops.append({"s": s + (1.45 if e == 0 else -1.45), "y": 1.15, "w": 0.62, "h": 0.74, "head": "trap", "orders": [[0.14, -0.03, "cu.bk"]], "rev": "pt.wh", "deep": 0.25, "sill": "cu.bk"})
		if e == 1:
			ops.append({"s": 10.0, "w": 1.5, "h": 2.6, "head": "persian", "n": 10, "orders": [[0.22, 0.05, "cu.sl"]], "rev": "pt.wh", "deep": 0.3})
		k.wall2(v2(x, 28.0), v2(x, 8.0), v2(-28.0, 18.0), 0.0, 3.75, ops, bands, {"t": 0.4})
	for q: Array in [[8.0, 1], [28.0, -1]]:
		k.wall2(v2(X0, q[0]), v2(X1, q[0]), v2(-28.0, 18.0), 0.0, 3.75, [], bands, {"t": 0.4})
	# the way in, between two cells
	k.flat("cu.gy", Cd.rect2(X1, 17.2, -18.7, 18.8), 0.0)
	for q: Array in [[17.2, 1.0], [18.8, -1.0]]:
		k.quad("pt.wh", Vector3(X1, 0, q[0]), Vector3(-19.4, 0, q[0]), Vector3(-19.4, 2.62, q[0]), Vector3(X1, 2.62, q[0]), Vector3(0, 0, q[1]))
		k.sol_box(X1, 0.0, float(q[0]) - 0.4 if q[1] > 0.0 else q[0], -19.0, 2.7, q[0] if q[1] > 0.0 else float(q[0]) + 0.4)
	k.quad("smok.w", Vector3(X1, 2.62, 17.2), Vector3(-19.0, 2.62, 17.2), Vector3(-19.0, 2.62, 18.8), Vector3(X1, 2.62, 18.8), Vector3.DOWN)
	# the yard: cobbles, a tree somebody planted as a twig, a stone to wash at, what was washed
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(X0, 8.0, X1, 28.0), [Cd.ring(24, 1.15, v2(-28.0, 13.2))]):
		k.flat("cobb", q, 0.0)
	k.sol_floor(Cd.rect2(-36.3, 7.7, -18.7, 28.3), 0.0)
	k.flat("soil", Cd.ring(24, 1.15, v2(-28.0, 13.2)), 0.02)
	k.lathe_at(STONE, v2(-28.0, 13.2), PackedVector2Array([v2(1.40, 0.0), v2(1.40, 0.34), v2(1.36, 0.38), v2(1.10, 0.38), v2(1.10, 0.0)]), 40)
	k.sol_cyl(Vector3(-28.0, 0, 13.2), 1.40, 0.38)
	g.call("put", "bodhi", Vector3(-28.0, 0.02, 13.2), 0.6, 0.62)
	g.call("bed", ["mossh", "clover"], Cd.ring(12, 0.95, v2(-28.0, 13.2)), 0.03, 0.22)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-28.0, 0, 22.8)))
	k.lathe("cu.gy", PackedVector2Array([v2(0.95, 0.0), v2(0.98, 0.05), v2(0.92, 0.62), v2(0.98, 0.70), v2(0.84, 0.72), v2(0.80, 0.60), v2(0.0, 0.58)]), 40)
	k.flat("wa.still", Cd.ring(36, 0.80), 0.64)
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(0, 0.6, 0), Vector3(0, 1.18, 0), Vector3(0.34, 1.18, 0), Vector3(0.34, 1.06, 0)]), 0.12, 6), 0.022, 10)
	k.pop()
	k.sol_cyl(Vector3(-28.0, 0, 22.8), 0.98, 0.72)
	var f := Flow.new()
	f.arc(Vector3(-27.66, 1.05, 22.8), Vector3(0.05, -0.1, 0), 0.64, 0.012, 0.018, 5, 8)
	f.build(z, "YardSpout", {"rate": 1.2, "far": 30.0})
	for q: Array in [[-30.7, 25.9, -25.3, 26.2, 2.25]]:      # the line: six lengths of wool, all one red, each washed a different number of times
		var a := Vector3(q[0], q[4], q[1])
		var b := Vector3(q[2], q[4], q[3])
		k.tube("cu.bk", PackedVector3Array([a, a.lerp(b, 0.5) - Vector3(0, 0.12, 0), b]), 0.008, 4)
		for j in 6:
			var t := (j + 0.7) / 6.6
			var c := a.lerp(b, t) - Vector3(0, 0.48 * t * (1.0 - t), 0)
			var wide := 0.62 + 0.10 * sin(j * 2.1)
			var tall := 1.15 + 0.12 * cos(j * 1.7)
			Parts.cloth(k, ["wo.#4f1d18", "wo.#5c2a20", "wo.#451a15", "wo.#6a3a2c", "wo.#4a1c17", "wo.#5a2720"][j], wide, tall, 8, 8, func(u: float, v: float) -> Vector3:
				return c + Vector3((u - 0.5) * wide, -v * tall, 0.05 * sin(u * 9.0 + j) * v + 0.06 * v * v), true, true)
	# a roof on posts along the west side, to sit under when it rains
	for j in 6:
		var zz := 9.0 + 3.6 * j
		k.sb("wood", X0 + 1.16, 0.0, zz - 0.07, X0 + 1.30, 2.45, zz + 0.07, 0.012, "b")
	k.bx("wood", X0 + 1.13, 2.45, 8.0, X0 + 1.33, 2.62, 28.0, 0.01, "ns")
	k.push(Transform3D(Basis(Vector3.BACK, -0.16), Vector3(X0, 2.90, 0)))
	k.bx("smok.w", 0.0, 0.0, 8.0, 1.62, 0.05, 28.0, 0.0, "ns")
	k.pop()
	for j in 3:
		z.prop("xanadu_common_bench", Vector3(X0 + 0.34, 0.0, [12.9, 17.95, 23.1][j]), PI * 0.5, 1.0, PALE)
	k.put(Parts.jar(k, 0.9, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(-25.4, 0.0, 8.7)))
	k.put(Parts.jar(k, 0.6, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(-26.0, 0.0, 8.5)))
	Garden.flags(k, Vector3(X0, 3.7, 8.2), Vector3(X1, 3.7, 17.0), 0.5)
	Garden.flags(k, Vector3(X1, 3.7, 19.0), Vector3(X0, 3.7, 27.6), 0.5)
	for q: Array in [[-28.0, 2.6, 18.0], [-25.2, 2.2, 9.4]]:
		z.omni(Vector3(q[0], q[1], q[2]), WARM, 0.8, 7.0, {"role": "eve", "by": 0.0, "nogi": true})
	z.probe(Vector3(-28.0, 2.6, 18.0), Vector3(6.4, 5.4, 20.2), {"box": true, "interior": false})
	z.thing({"id": "temple.cells", "p": Vector3(X0 + 0.05, 1.7, 15.4), "kind": "look", "reach": 3.0})
	z.thing({"id": "temple.yard", "p": Vector3(-28.0, 1.2, 14.6), "kind": "look", "reach": 2.6})


## one cell: whitewash, a bed, a lamp, a shelf, and one thing that is its owner's
static func _cell(z: Node3D, k: Cd, j: int) -> void:
	var c: Array = CELLS[j]
	var x0: float = c[0]
	var z0: float = c[1]
	var x1: float = c[2]
	var z1: float = c[3]
	var west := int(c[4]) == 1
	var m := v2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	var poly := Cd.rect2(x0, z0, x1, z1)
	for e in 4:
		var a := poly[e]
		var b := poly[(e + 1) % 4]
		var ops: Array = []
		if e == int(c[4]):
			var fr := Cd.wall_frame(a, b, m, 0.0)
			var s := (fr.affine_inverse() * Vector3(x1 if west else x0, 0, m.y)).x
			# (the window is on the same hand of the door as it is outside: seen from in here, the other)
			ops.append({"s": s, "w": 0.95, "h": 2.15, "head": "trap", "orders": [], "rev": "pt.wh", "deep": 0.25})
			ops.append({"s": s - (1.45 if west else -1.45), "y": 1.15, "w": 0.62, "h": 0.74, "head": "trap", "orders": [], "rev": "pt.wh", "deep": 0.25, "sill": "pt.wh"})
		k.wall2(a, b, m, 0.0, CEIL, ops, [[0.0, 0.10, DARK, 0.015], [0.10, 2.28, OF_ORDER[j]], [2.28, 2.30, "pt.#1f1914"], [2.30, CEIL, "pt.wh"]], {"t": 0.3})
	k.flat("cu.#5c5449", poly, 0.0)
	Rooms.ceiling(z, {"poly": poly, "y": 0.0, "h": CEIL, "c": m, "b": Rect2(x0, z0, x1 - x0, z1 - z0), "id": "", "links": []}, poly, CEIL, {"k": "beams", "beam": "beam.k", "board": "smok.w", "bracket": "beam.k", "gold": "beam.k", "gap": 0.9, "h": 0.16, "w": 0.13})
	Rooms.shade_top(z, poly, CEIL + 0.3)
	var back := x0 if west else x1      # the wall across from the door
	var way := 1.0 if west else -1.0    # into the room from it
	var bed := PALE.duplicate()
	bed["cloth"] = ROBE
	z.prop("xanadu_common_bed", Vector3(back + way * 0.72, 0.0, z0 + 1.25), 0.0, 1.0, bed)
	k.put(Parts.stand_lamp(k, 0.5, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(back + way * 0.35, 0.0, z0 + 2.7)))
	z.omni(Vector3(back + way * 0.6, 1.2, z0 + 2.7), WARM, 0.62, 4.4, {"nogi": true, "fog": 0.3})
	var dx := x1 if west else x0
	if j != 7:      # (his is folded in the chest)
		k.put(Parts.drapes(k, ROBE, 0.95, 2.05, {"tie": 1.1, "full": 0.34, "tail": ""}), Transform3D(Basis(Vector3.UP, PI * 0.5 * way), Vector3(dx + way * 0.10, 0.0, m.y)))
	z.area(Vector3(dx - way * 0.02, 1.3, m.y), Vector3(-way, -0.1, 0), 0.9, 2.0, DAY, 0.55, 5.0, {"role": "day", "nogi": true})
	z.probe(Vector3(m.x, 1.6, m.y), Vector3(x1 - x0, CEIL + 0.2, z1 - z0), {"interior": true, "box": true, "ambc": Color(0.95, 0.86, 0.74), "ambe": 0.24, "off": Vector3.ZERO})
	var at := func(u: float, y: float, w: float) -> Vector3: return Vector3(back + way * u, y, z0 + w)      # u: from the back wall into the room
	var face := PI * 0.5 * way
	match j:
		0:      # a cage, whose door has been open for six years. It comes back to sleep *(p)*
			z.prop("xanadu_court_birdcage", at.call(0.6, 0.0, 3.8), face, 1.0, PALE)
			k.put(Shed.basket(k, "sd.#a98a55", 0.13), Transform3D(Basis.IDENTITY, at.call(1.15, 0.0, 3.55)))
		1:      # a drum, and marks on the wall where he has been asked to stop
			z.prop("xanadu_common_hour_drum", at.call(1.2, 0.0, 3.5), face + 0.3, 1.0, PALE)
			z.prop("xanadu_common_stool", at.call(2.4, 0.0, 3.3), 0.4, 1.0, PALE)
			var coal := RandomNumberGenerator.new()
			coal.seed = 44
			for row in 4:
				for f in 7:
					if row == 3 and f > 3:
						break
					for s in (4 if row < 3 or f < 3 else 2):      # (in fours. The last four has two, so far)
						var w := 2.72 + 0.215 * f + 0.034 * s + coal.randf_range(-0.004, 0.004)
						var y := 1.92 - 0.17 * row + coal.randf_range(-0.008, 0.008)
						var h := coal.randf_range(0.075, 0.105)
						var lean := coal.randf_range(-0.012, 0.020)
						k.quad("pt.#1b1714", at.call(0.0035, y, w), at.call(0.0035, y, w + 0.0075), at.call(0.0035, y + h, w + 0.0075 + lean), at.call(0.0035, y + h, w + lean), Vector3(way, 0, 0))
		2:      # clay figures the length of a thumb, stamped one a day
			var fig := _figure(k)
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			for s in 6:
				var y := 0.55 + 0.38 * s
				k.bx("wood", x0 + 0.02, y - 0.03, z0 + 2.95, x0 + 0.30, y, z1 - 0.10, 0.0)
				for q in 26:
					for d in 2:
						if s == 5 and q > 14:      # (the last shelf is not full yet)
							continue
						k.put(fig, Transform3D(Basis(Vector3.UP, face + rng.randf_range(-0.2, 0.2)).scaled(Vector3.ONE * rng.randf_range(0.9, 1.15)), Vector3(x0 + 0.09 + 0.12 * d, y, z0 + 3.02 + q * 0.055)))
			z.prop("xanadu_common_table", at.call(1.7, 0.0, 3.9), 0.0, 1.0, PALE)
			for q in 9:
				k.put(fig, Transform3D(Basis(Vector3.UP, q * 1.3), at.call(1.3 + 0.12 * (q % 5), 0.80, 3.8 + 0.12 * (q / 5))))
		3:      # books, on every flat thing including the floor
			k.put(Craft.bookcase(k, 1.5, 2.2, 5, 31, {"wood": "wood", "keys": ["le.#3f2313", "le.#22180f", "le.#54331c", "le.#5e4a33", "le.#2b1a15", "le.#6b5638", "le.#33261a"]}), Transform3D(Basis(Vector3.UP, face), at.call(0.02, 0.0, 3.7)))
			var rng := RandomNumberGenerator.new()
			rng.seed = 9
			for q: Array in [[1.5, 4.0, 9], [1.9, 3.6, 6], [2.2, 4.1, 12], [2.6, 3.5, 4], [1.6, 0.7, 7], [3.2, 4.1, 5]]:
				for s in int(q[2]):
					var o: Vector3 = at.call(q[0], 0.045 * s, q[1])
					k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), o))
					k.bx(["le.#3f2313", "le.#22180f", "wo.#6a5a45", "le.#54331c", "wo.#451a15", "wo.#8b7c63"][rng.randi() % 6], -0.15, 0.0, -0.10, 0.15, 0.042, 0.10, 0.004)
					k.bx("page.a", -0.145, 0.006, -0.103, 0.145, 0.036, 0.09, 0.0, "tb")
					k.pop()
		4:      # a telescope, pointed at the wall by day so that nobody bumps it
			z.prop("jimjam_court_telescope", at.call(1.3, 0.0, 3.3), 0.9, 1.0, PALE)
			z.prop("xanadu_common_desk", at.call(2.9, 0.0, 3.6), 0.0, 1.0, PALE)
		5:      # a garden in a tray
			k.push(Transform3D(Basis.IDENTITY, at.call(1.0, 0.0, 3.2)))
			k.sb("wood", -0.75, 0.44, -0.55, 0.75, 0.58, 0.55, 0.01, "b")
			for sx: float in [-0.65, 0.65]:
				for sz: float in [-0.45, 0.45]:
					k.bx("wood", sx - 0.04, 0.0, sz - 0.04, sx + 0.04, 0.44, sz + 0.04, 0.0, "tb")
			var hill: Array = []
			for a in 9:
				var row := PackedVector3Array()
				for b in 13:
					var x := -0.72 + 1.44 * b / 12.0
					var y := -0.52 + 1.04 * a / 8.0
					row.append(Vector3(x, 0.565 + 0.10 * exp(-pow((x - 0.3) / 0.25, 2.0) - pow((y + 0.1) / 0.25, 2.0)) + 0.06 * exp(-pow((x + 0.4) / 0.2, 2.0) - pow(y / 0.3, 2.0)), y))
				hill.append(row)
			k.sheet("velm", hill, false, -1.0)
			# a lake; a tree of moss on the hill; a path from the lake up to a wall, no longer than a hand, with a gate in it
			k.lathe_at("river", v2(-0.36, 0.33), PackedVector2Array([v2(0.150, 0.566), v2(0.146, 0.577), v2(0.128, 0.579), v2(0.122, 0.570)]), 26)
			k.flat("wa.still", Cd.ring(26, 0.127, v2(-0.36, 0.33)), 0.5735, true)
			k.tube("bark.c", PackedVector3Array([Vector3(0.30, 0.655, -0.06), Vector3(0.315, 0.700, -0.055), Vector3(0.300, 0.752, -0.070), Vector3(0.325, 0.800, -0.065)]), [0.011, 0.008, 0.006, 0.004], 7)
			for q: Array in [[0.33, 0.812, -0.065, 0.048], [0.272, 0.770, -0.080, 0.036], [0.362, 0.768, -0.040, 0.033], [0.305, 0.788, -0.020, 0.030]]:
				k.ball("moss", Vector3(q[0], q[1], q[2]), q[3], 12, 0.62)
			var trail := PackedVector3Array()
			var wide := PackedVector3Array()
			for i in 13:
				var t := i / 12.0
				var x := lerpf(-0.18, 0.56, t) + 0.05 * sin(t * 6.0)
				var w := lerpf(0.36, 0.22, t) + 0.07 * sin(t * 4.4)
				trail.append(Vector3(x, 0.568 + 0.004, w - 0.016))
				wide.append(Vector3(x, 0.568 + 0.004, w + 0.016))
			k.rule("sand", trail, wide, 1.0)
			for q: Array in [[0.02, 0.198], [0.262, 0.46]]:      # (on either hand of the gate)
				k.bx("pt.wh", 0.590, 0.560, q[0], 0.606, 0.622, q[1], 0.001, "b")
				k.bx("cu.bk", 0.586, 0.622, q[0], 0.610, 0.628, q[1], 0.001)
			for w: float in [0.198, 0.262]:
				k.bx("wal", 0.588, 0.560, w - 0.004, 0.608, 0.652, w + 0.004, 0.0, "b")
			k.bx("wal", 0.586, 0.650, 0.186, 0.610, 0.658, 0.274, 0.001)
			k.push(Transform3D(Basis(Vector3.UP, 0.75), Vector3(0.598, 0.563, 0.203)))      # it stands open
			k.bx("wd.#7d2a1e", -0.0025, 0.0, 0.0, 0.0025, 0.080, 0.052, 0.0)
			k.pop()
			k.lathe_at("brass", v2(0.735, 0.30), PackedVector2Array([v2(0.0100, 0.580), v2(0.0096, 0.584), v2(0.0082, 0.598), v2(0.0056, 0.6040), v2(0.0, 0.6055)]), 14)      # his watering can
			for q: Array in [[0.05, 0.57, 0.2, 0.16, 0], [-0.1, 0.57, 0.3, 0.10, 2], [0.45, 0.60, -0.25, 0.13, 1]]:
				k.put(Garden.boulder(k, q[4]), Transform3D(Basis(Vector3.UP, 1.0).scaled(Vector3.ONE * float(q[3])), Vector3(q[0], q[1], q[2])))
			k.pop()
			k.put(Parts.ewer(k, 0.24, "bron"), Transform3D(Basis.IDENTITY, at.call(2.1, 0.0, 3.5)))
		6:      # boots with nails in them, a rope, a picture of the mountain he fell off
			k.put(Sets.boots(k, "le.#3a2a1c"), Transform3D(Basis(Vector3.UP, face + 0.15), at.call(0.38, 0.0, 3.02)))
			var other := Transform3D(Basis(Vector3.UP, face - 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), at.call(0.52, 0.10, 3.62))      # (the older pair lie on their backs, and show what is under them)
			k.put(Sets.boots(k, "le.#54402a"), other)
			for s: float in [-1.0, 1.0]:
				for i in 11:
					var a := TAU * i / 11.0
					k.ball("fe", other * Vector3(s * 0.075 + cos(a) * 0.036, -0.002, -0.002 + sin(a) * 0.125), 0.0052, 6)
			var coil := PackedVector3Array()
			for q in 97:
				var a := TAU * q / 16.0
				coil.append((at.call(0.10 + 0.012 * sin(q * 0.4), 1.7, 3.4) as Vector3) + Vector3(0, cos(a) * (0.26 + 0.008 * sin(q)), sin(a) * 0.17))
			k.tube("rope", coil, 0.012, 6)
			k.push(Transform3D(Basis(Vector3.UP, face), at.call(0.012, 1.35, 1.25)))
			k.bx("wood", -0.62, -0.02, 0.0, 0.62, 0.86, 0.03, 0.0, "n")
			k.panel(z.mats.call("pic", "pi.peak", 1.16, 0.80, {}), Vector3(-0.58, 0.02, 0.034), Vector3(0.58, 0.02, 0.034), Vector3(0.58, 0.82, 0.034), Vector3(-0.58, 0.82, 0.034), Vector3.BACK)
			k.pop()
		7:      # packed. He has been about to leave for eleven years *(p)*
			z.prop("xanadu_common_chest", at.call(1.1, 0.0, 3.4), face, 1.0, PALE)
			z.prop("xanadu_common_chest", at.call(2.5, 0.0, 3.7), face + PI * 0.5, 1.0, PALE)
			z.prop("xanadu_court_strongbox", at.call(3.3, 0.0, 0.9), face + PI, 1.0, PALE)
	z.thing({"id": "temple.cell.%d" % (j + 1), "p": at.call(1.6, 1.0, 3.2), "kind": "look", "reach": 2.8})


## a figure of clay as long as a thumb
static func _figure(k: Cd) -> String:
	var nm := "clay_figure"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	k.shadeless(nm)
	Parts.turn(p, "terr", [[0.022, 0.0], [0.024, 0.010], [0.015, 0.030], [0.017, 0.044], [0.007, 0.054], [0.011, 0.066], [0.008, 0.078], [0.0, 0.086]], 7)
	return nm
