extends RefCounted
## THE WINDOW OVER THE BLACK WATER: the state bedchamber's one opening without glass, on the palace's axis, over the door to the Upper Garden. Half a room of ten sides
## hangs on the outside of the wall: seven steps of beam ends carry it out, five cusped arches look at the tower, at the snow and along the water both ways, over each there is a pane
## of coloured glass, and a seat goes round under them. Whoever lies in the barge has it on the right hand, past the gauze (cd_z_sultan.gd _bed).
## THE BED IS AS GOOD AS NEW, AND SO IS THE SEAT, BUT FOR ONE PLACE. From there one looks down on the walk, as far as it goes (cd_z_upper.gd: sixteen trees, and a hole).
##   out(z)       what hangs before the wall, all of it, drawn with the outsides (cd_shell_palace.gd _wheel): so it is there for the garden too when the rooms behind it are not
##   hole()       the opening it needs in the outer wall
##   into(z)      the floor that goes out through the wall, its light, what one reads and where one sits (the Sultan's own zone)
## World axes; F is its floor.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const F := 11.9            # its floor: the bedchamber's
const C := 215.95          # its middle, on the axis: the wall leans, its face is at 216.07 by the floor and at 215.87 under the ceiling
const R := 2.44            # to its corners, from outside
const T := 0.16            # its boards
const W := 3.3             # the arch in the wall
const H := 3.9
const SILL := 0.80
const HEAD := 3.00         # so high go the boards the arches are cut in
const TOP := 4.30          # the ceiling
const SEAT := 0.62         # how deep the seat is
const RED := "wd.#8a3322"
const TEAL := "wd.#1f6a68"
const WARM := Color(1.0, 0.77, 0.49)
const DAY := Color(0.80, 0.90, 1.0)
const STEPS := [0.52, 0.88, 1.22, 1.54, 1.84, 2.12, 2.36]      # how far out each of the seven goes
const RISE := 0.27
const GLASS := ["gl.flame", "gl.honey", "gl.warm", "gl.honey", "gl.flame"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## its outline, r to the corners: from inside the wall round and back into the wall, from east to west: corners 1 to 6 are the bay's own
static func line(r: float, back := 0.5, c := C) -> PackedVector2Array:
	var out := PackedVector2Array([v2(r, c - back)])
	for j in 6:
		var a := PI * j / 5.0
		out.append(v2(cos(a) * r, c + sin(a) * r))
	out.append(v2(-r, c - back))
	return out


## the opening in the outer wall (cd_shell.gd: x from the wall's middle, y from its foot)
static func hole(foot: float) -> Dictionary:
	return {"x": 0.0, "y": F - foot, "w": W + 0.04, "h": H + 0.02, "head": "persian", "n": 16, "door": true, "shut": false, "rev": "leafs.v", "deep": 0.42, "sill": "",
		"orders": [[0.045, -0.035, "silv"], [0.15, 0.05, "haft"], [0.035, 0.03, "silv"]]}


## the stars in the dome over the bed, [how far round, how far down from the crown, how large]: one for each he had learnt the name of as a boy. The dome has them on both its sides
static func stars() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var out_: Array = []
	for j in 210:
		var a := rng.randf() * TAU
		var t := acos(rng.randf_range(0.10, 0.985))
		out_.append([a, t, [0.022, 0.028, 0.038, 0.062][rng.randi() % 4]])
	return out_


# ------------------------------------------------------------------ from outside
static func out(z: Node3D) -> void:
	var k: Cd = z.k
	_steps(k)
	var o := line(R)
	var i := line(R - T)
	var far := func(a: Vector2, b: Vector2) -> Vector2: return v2(0, C) + ((a + b) * 0.5 - v2(0, C)) * 4.0
	# what one walks on, and under it the last of the steps
	k.prism("cu.bk", line(R + 0.05), F - 0.18, F - 0.05, {"top": false, "bot": true})
	k.prism("gilt", line(R + 0.075), F - 0.05, F - 0.015, {"top": true, "bot": true})
	k.sol_floor(i, F, 0.18)
	# the boards, five sides of them, each with an arch and a pane
	var deep := T * cos(PI * 0.1)
	for j in range(1, 6):
		var L := k.on_wall(o[j], o[j + 1], far.call(o[j], o[j + 1]), F)
		var s := L * 0.5
		# the parapet: a panel of tile in a frame
		var panel := {"s": s, "y": 0.13, "w": L - 0.30, "h": 0.52, "head": "flat", "orders": [[0.022, -0.012, "gilt"]], "rev": RED, "deep": 0.035, "fill": "kash", "fill_d": 0.035, "pic": false, "shut": true}
		k.skin(RED, 0.0, L, -0.02, SILL, [Cd.hole(panel)])
		k.opening(panel)
		if j == 3:
			k.put(k.wheel_part("gilt", 8, 0.16), Transform3D(Basis.IDENTITY.scaled(Vector3(0.19, 0.19, 0.19)), Vector3(s, 0.39, -0.030)))
		var arch := _arch(s, L, deep)
		k.skin(RED, 0.0, L, SILL, HEAD, [Cd.hole(arch)])
		k.opening(arch)
		var pane := _pane(s, str(GLASS[j - 1]) + ".o", 0.075)
		k.skin(RED, 0.0, L, HEAD, 4.02, [Cd.hole(pane)])
		k.opening(pane)
		k.skin("cu.bk", 0.0, L, 4.02, 4.46)
		# under the eaves the ends of its rafters
		for q in 6:
			var x := L * (q + 0.5) / 6.0
			k.bx(RED, x - 0.038, 4.37, 0.0, x + 0.038, 4.455, 0.46, 0.0, "n")
			k.quad("pt.wh", Vector3(x - 0.030, 4.378, 0.463), Vector3(x + 0.030, 4.378, 0.463), Vector3(x + 0.030, 4.447, 0.463), Vector3(x - 0.030, 4.447, 0.463), Vector3.BACK)
		k.sol_box(0.0, -0.18, -T, L, TOP, 0.0)
		k.pop()
		# and what of it one sees from the seat
		L = k.on_wall(i[j], i[j + 1], v2(0, C + 0.6), F)
		s = L * 0.5
		k.skin("kash", 0.0, L, 0.30, SILL)
		var arch2 := _arch(s, L, 0.0)
		arch2["w"] = float(arch["w"])
		arch2["head"] = "persian"
		arch2["n"] = 8
		k.skin(RED, 0.0, L, SILL, HEAD, [Cd.hole(arch2)])
		k.opening(arch2)
		var pane2 := _pane(s, str(GLASS[j - 1]), 0.055)
		k.skin(RED, 0.0, L, HEAD, TOP + 0.02, [Cd.hole(pane2)])
		k.opening(pane2)
		k.pop()
	# all that goes round: the sill, a moulding over the arches, one over the panes, and between the eaves and that one the Song
	var e := v2(100.0, C)
	k.sweep(RED, o, PackedVector2Array([v2(0.0, -0.05), v2(0.05, -0.012), v2(0.075, -0.012), v2(0.075, 0.05), v2(-T, 0.05)]), F + SILL, {"at": e})
	k.sweep(RED, i, PackedVector2Array([v2(0.0, -0.035), v2(0.045, 0.0), v2(0.045, 0.05), v2(0.0, 0.05)]), F + SILL, {"at": v2(0, C)})
	k.sweep("gilt", o, PackedVector2Array([v2(0.075, 0.008), v2(0.083, 0.012), v2(0.083, 0.026), v2(0.075, 0.030)]), F + SILL, {"at": e})
	for q: Array in [[HEAD - 0.02, o, e], [HEAD - 0.02, i, v2(0, C)], [3.98, o, e]]:
		k.sweep(RED, q[1], PackedVector2Array([v2(0.0, 0.0), v2(0.035, 0.03), v2(0.035, 0.05), v2(0.0, 0.05)]), F + float(q[0]), {"at": q[2]})
		k.sweep("gilt", q[1], PackedVector2Array([v2(0.0, 0.05), v2(0.052, 0.055), v2(0.052, 0.085), v2(0.0, 0.10)]), F + float(q[0]), {"at": q[2]})
	_letters(k, o)
	# at the corners thin columns, inside and out
	var hc := HEAD - SILL - 0.07
	var post := k.column("flute", hc, 0.042, {"key": RED, "gold": "gilt", "cap": 0.075})
	for j in range(1, 7):
		var d := (o[j] - v2(0, C)).normalized()
		k.put(post, Transform3D(Basis.IDENTITY, Vector3(o[j].x + d.x * 0.012, F + SILL + 0.05, o[j].y + d.y * 0.012)))
		if j > 1 and j < 6:
			k.put(post, Transform3D(Basis.IDENTITY, Vector3(i[j].x - d.x * 0.010, F + SILL + 0.05, i[j].y - d.y * 0.010)))
	_seat(k, i)
	_over(k, i)
	_roof(k)
	# by night one lamp: it is seen from the end of the garden
	k.put(Parts.glass_lamp(k, 1.05, 0.52, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(0, F + TOP - 0.06, C + 0.92)))
	z.omni(Vector3(0, F + 2.72, C + 0.92), WARM, 1.15, 6.5, {"role": "eve", "by": 0.0, "fog": 0.5, "name": "BayLamp"})
	# (and what stands in for the room behind it, when that is not drawn)
	var st: Cd = z.stand_in("sultan")
	st.taper("void", Cd.rect2(-2.6, 212.6, 2.6, 215.4), F - 0.05, Cd.rect2(-2.6, 212.6, 2.6, 215.4), F + 4.9, {"in": true, "top": false, "bot": false})
	st.flat("void", Cd.rect2(-2.6, 212.6, 2.6, 215.4), F + 4.9, false)
	st.taper("lw.#4c4840", Cd.rect2(14.0, 213.0, 17.0, 215.42), F - 0.05, Cd.rect2(14.0, 213.0, 17.0, 215.42), F + 3.0, {"in": true, "top": false, "bot": false})      # (and for the plain room)
	st.flat("lw.#4c4840", Cd.rect2(14.0, 213.0, 17.0, 215.42), F + 3.0, false)


static func _arch(s: float, L: float, deep: float) -> Dictionary:
	return {"s": s, "y": SILL + 0.044, "w": L - 0.31, "h": HEAD - SILL - 0.154, "head": "cusp", "orders": [[0.020, -0.010, "gilt"]], "rev": RED, "deep": deep, "fringe": RED, "fringe_edge": "gilt"}


static func _pane(s: float, art: String, deep: float) -> Dictionary:
	return {"s": s, "y": 3.20, "w": 0.76, "h": 0.70, "head": "persian", "orders": [[0.018, -0.010, "gilt"]], "rev": RED, "deep": deep, "fill": art, "fill_d": deep, "pic": true, "shut": true}


## seven steps, each a row of beam ends in the dark under a painted board, each further out than the one below
static func _steps(k: Cd) -> void:
	var n := STEPS.size()
	for t in n:
		var r: float = STEPS[t]
		var y1 := F - 0.18 - RISE * (n - 1 - t)
		var y0 := y1 - RISE
		var a := line(r - 0.11)
		k.prism("cu.bk", a, y0, y0 + 0.13, {"top": false, "bot": true})
		for j in range(1, 6):
			var L := k.on_wall(a[j], a[j + 1], v2(0, C) + ((a[j] + a[j + 1]) * 0.5 - v2(0, C)) * 6.0, y0)
			var m := maxi(1, roundi(L / 0.20))
			for q in m:
				var x := L * (q + 0.5) / m
				k.bx("pt.wh", x - 0.046, 0.022, 0.0, x + 0.046, 0.114, 0.088, 0.0, "n")
			k.pop()
		var b := line(r)
		k.prism(RED if t % 2 == 0 else TEAL, b, y0 + 0.13, y1, {"top": t < n - 1, "bot": true})
		k.prism("gilt", line(r + 0.010), y0 + 0.126, y0 + 0.148, {"top": true, "bot": true})
	var foot := F - 0.18 - RISE * n
	k.lathe_at("gilt", v2(0, C + 0.30), PackedVector2Array([v2(0.0, foot - 0.30), v2(0.035, foot - 0.275), v2(0.045, foot - 0.23), v2(0.03, foot - 0.19), v2(0.085, foot - 0.13), v2(0.125, foot - 0.06), v2(0.135, foot + 0.01)]), 20)


## the shadow of the dome, midway on the waves: one line of the Song from wall to wall, west to east
static func _letters(k: Cd, o: PackedVector2Array) -> void:
	var h := 0.30
	var way := PackedVector2Array()
	for j in range(6, 0, -1):
		way.append(o[j])
	var side := way[0].distance_to(way[1])
	var all := side * 5.0
	var gap := (all - Cd.song_long("shadow", h) - Cd.song_long("midway", h)) * 0.5
	var at := func(s: float) -> Array:
		var j := clampi(int(s / side), 0, 4)
		var p := way[j].lerp(way[j + 1], s / side - j)
		var q := (p - v2(0, C)).normalized() * 0.012
		return [Vector3(p.x + q.x, F + 4.06, p.y + q.y), Vector3.UP]
	var nn := func(s: float) -> Vector3:
		var j := clampi(int(s / side), 0, 4)
		var m := (way[j] + way[j + 1]) * 0.5 - v2(0, C)
		return Vector3(m.x, 0, m.y).normalized()
	k.song_along("ink.b", ["shadow", "midway"], h, at, nn, -gap * 0.5, gap, 0.10)
	for j in range(1, 7):      # (the band is broken at the corners: a round rod stands before each)
		k.tube("gilt", PackedVector3Array([Vector3(o[j].x, F + 4.05, o[j].y), Vector3(o[j].x, F + 4.38, o[j].y)]), 0.024, 8)


## the seat, five pads on a chest that goes round. The one at the left-hand end, as one looks out, has been sat through
static func _seat(k: Cd, i: PackedVector2Array) -> void:
	var q := line(R - T - SEAT)
	for j in range(1, 6):
		var L := k.on_wall(q[j], q[j + 1], v2(0, C - 2.0), F)      # (its front, seen from the middle)
		var op := {"s": L * 0.5, "y": 0.07, "w": L - 0.16, "h": 0.22, "head": "flat", "orders": [[0.014, -0.008, "gilt"]], "rev": RED, "deep": 0.03, "fill": "kash", "fill_d": 0.03, "pic": false, "shut": true}
		k.skin(RED, 0.0, L, 0.0, 0.38, [Cd.hole(op)])
		k.opening(op)
		k.pop()
		var a := v2(0, C)
		var hull := PackedVector3Array()
		for p: Vector2 in [q[j], q[j + 1], i[j], i[j + 1]]:
			for y: float in [0.0, 0.48]:
				hull.append(Vector3(p.x, F + y, p.y))
		k.sol_hull(hull)
		_pad(k, "ab.gold", a + (q[j] - a) * 0.985, a + (q[j + 1] - a) * 0.985, a + (i[j + 1] - a) * 0.985, a + (i[j] - a) * 0.985, 0.38, 0.115, 0.045 if j == 1 else 0.0)
		# cushions against the parapet: two to a side; where somebody sits every day they have been pushed to one end, one on the other
		var m := (i[j] + i[j + 1]) * 0.5
		var in_ := (v2(0, C) - m).normalized()
		var yaw := atan2(in_.x, in_.y)
		var along := (i[j] - i[j + 1]).normalized()
		var keys: Array = [["rd.madder", "ab.blue"], ["ab.red", "rd.sea"], ["rd.madder", "ab.red"], ["rd.sea", "ab.red"], ["ab.blue", "rd.madder"]][j - 1]
		for s in 2:
			var c := Parts.cushion(k, str(keys[s]), 0.52, 0.44, 0.15, "wo.#54201a")
			var off := (-0.32 if s == 0 else 0.33)
			var p := m + along * off + in_ * 0.13
			var lean := 1.18 + 0.05 * sin(j * 3.1 + s * 1.7)
			if j == 1:
				p = m - along * (0.40 + 0.02 * s) + in_ * (0.13 + 0.10 * s)
				lean = 1.18 - 0.13 * s
			k.put(c, Transform3D(Basis(Vector3.UP, yaw + 0.05 * sin(j * 2.3 + s * 4.0)) * Basis(Vector3.RIGHT, lean), Vector3(p.x, F + 0.515, p.y)))


## a pad of silk cut to its place: a, b its front corners, c, d those behind them; h thick from y up; sat: how deep it has been sat in, toward d's end
static func _pad(k: Cd, key: String, a: Vector2, b: Vector2, c: Vector2, d: Vector2, y: float, h: float, sat: float) -> void:
	const N := 26
	var rows: Array = []
	var bf := k.buf(key)
	var from := bf.v.size()
	for q in N + 1:
		var v := 0.5 - 0.5 * cos(PI * q / N)
		var row := PackedVector3Array()
		for g in N + 1:
			var u := 0.5 - 0.5 * cos(PI * g / N)
			var p := a.lerp(b, u).lerp(d.lerp(c, u), v)
			var e := pow(maxf(0.0, 1.0 - pow(absf(2.0 * u - 1.0), 14.0)), 0.40) * pow(maxf(0.0, 1.0 - pow(absf(2.0 * v - 1.0), 9.0)), 0.40)
			var up := h * e * (1.0 + 0.05 * sin(u * 11.0) * sin(v * 8.0 + u * 3.0))
			if sat > 0.0:
				var w := exp(-pow((u - 0.42) / 0.23, 2.0) - pow((v - 0.55) / 0.34, 2.0))
				up -= sat * w * (1.0 + 0.10 * sin(u * 40.0 + v * 17.0))
			row.append(Vector3(p.x, F + y + up, p.y))
		rows.append(row)
	var r0: PackedVector3Array = rows[N / 2]
	var r1: PackedVector3Array = rows[N / 2 + 1]
	var turn := (r0[N / 2 + 1] - r0[N / 2]).cross(r1[N / 2] - r0[N / 2]).y
	k.sheet(key, rows, false, 1.0 if turn > 0.0 else -1.0)
	# the silk's figures run along the seat, in metres
	var x := (b - a).normalized()
	var o := v2(-x.y, x.x)
	for g in range(from, bf.u.size()):
		var p := v2(bf.v[g].x, bf.v[g].z) - a
		bf.u[g] = v2(p.dot(x), p.dot(o))
	if sat > 0.0:      # through the silk, at last: the wool shows where one sits
		var m := a.lerp(b, 0.42).lerp(d.lerp(c, 0.42), 0.55)
		var worn := PackedVector2Array()
		for g in 34:
			var t := TAU * g / 34.0
			var rr := 1.0 + 0.16 * sin(t * 3.0 + 0.7) + 0.11 * sin(t * 7.0 + 2.0) + 0.07 * sin(t * 13.0)
			worn.append(m + x * cos(t) * 0.165 * rr + o * sin(t) * 0.125 * rr)
		var tri := Geometry2D.triangulate_polygon(worn)
		for g in range(0, tri.size(), 3):
			var f := PackedVector3Array()
			for s in 3:
				var p := worn[tri[g + s]]
				f.append(Vector3(p.x, F + y + h * 1.0 - sat * exp(-pow((p - m).length() / 0.36, 2.0)) + 0.006, p.y))
			k.face("wo.#8f7f63", f, Vector3.UP)


## its ceiling: five fields of painted cedar between the beams that carry the roof
static func _over(k: Cd, i: PackedVector2Array) -> void:
	k.flat("cedar.d", i, F + TOP, false)
	var c := v2(0, C - 0.10)
	for j in range(1, 7):
		var p := i[j]
		var d := (p - c).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(c.x, F + TOP, c.y)))
		k.bx(RED, 0.0, -0.09, -0.040, c.distance_to(p), 0.0, 0.040, 0.0, "te")
		k.bx("gilt", 0.0, -0.096, -0.012, c.distance_to(p), -0.09, 0.012, 0.0, "te")
		k.pop()
	k.sweep(RED, i, PackedVector2Array([v2(0.0, -0.13), v2(0.03, -0.11), v2(0.05, -0.05), v2(0.05, 0.0)]), F + TOP, {"at": v2(0, C)})
	k.lathe_at("gilt", v2(0, C + 0.92), PackedVector2Array([v2(0.0, F + TOP - 0.12), v2(0.05, F + TOP - 0.11), v2(0.09, F + TOP - 0.06), v2(0.16, F + TOP - 0.03), v2(0.17, F + TOP - 0.001)]), 20)


## eaves of turquoise tile, and in the middle of them a small ribbed dome like the ones on the corners of the house
static func _roof(k: Cd) -> void:
	var a := line(R + 0.62)
	k.taper("rf.tq", a, F + 4.50, line(1.25), F + 5.10, {"top": false, "bot": false})
	k.flat("lead.p", line(1.25), F + 5.09, true)
	k.taper("gilt", a, F + 4.455, a, F + 4.50, {"top": false, "bot": false})
	k.band("cdr", a, line(R - 0.04), F + 4.455, false)
	for j in range(1, 7):      # (a roll of tile down every edge)
		var lo := a[j]
		var hi := line(1.25)[j]
		k.tube("gz.tq", PackedVector3Array([Vector3(lo.x, F + 4.515, lo.y), Vector3(hi.x, F + 5.115, hi.y)]), 0.045, 8, true)
	var c := v2(0, C + 1.06)
	k.lathe_at("bk.l", c, PackedVector2Array([v2(0.94, F + 4.72), v2(0.94, F + 5.24)]), 40)
	k.lathe_at("gilt", c, PackedVector2Array([v2(0.945, F + 5.18), v2(1.00, F + 5.22), v2(1.00, F + 5.27), v2(0.90, F + 5.31)]), 40)
	k.dome(["gz.tq"], Vector3(c.x, F + 5.27, c.y), Cd.dome_prof("onion", 0.93, 1.22, 14), 16, {"lobe": 0.06, "per": 4})
	k.put(Parts.finial(k, 0.95, "gilt"), Transform3D(Basis.IDENTITY, Vector3(c.x, F + 5.27 + 1.18, c.y)))


# ------------------------------------------------------------------ from the room (the zone's own axes: its floor is y 0, C lies at `c`)
static func arch() -> Dictionary:
	return {"x": 0.0, "w": W, "h": H, "head": "persian", "n": 16, "open": true, "door": true, "sill": "", "rev": "leafs.v", "deep": 0.70,
		"orders": [[0.06, -0.05, "silv"], [0.24, 0.05, "gn.nv"], [0.05, 0.05, "silv"]]}


## the ground of the room that goes on out through the wall: for the lines in its floor (cd_z_sultan.gd _wake)
static func under(p: Vector2, c: float, wall: float) -> bool:
	if p.y > wall and p.y <= c + 0.02:
		return absf(p.x) < W * 0.5 - 0.02
	return p.y > c and p.distance_to(v2(0, c)) < (R - T - SEAT) * cos(PI * 0.1) - 0.04


static func into(z: Node3D) -> void:
	var k: Cd = z.k
	var c := C - 193.0
	var wall := 22.0
	var i := line(R - T, 0.0, c)
	var floor_ := PackedVector2Array([v2(W * 0.5, wall)])
	floor_.append(v2(W * 0.5, c))
	floor_.append_array(i.slice(1, 7))
	floor_.append(v2(-W * 0.5, c))
	floor_.append(v2(-W * 0.5, wall))
	k.flat(Rooms.sawn(z, "blk"), floor_, 0.0)
	k.quad("silv", Vector3(-W * 0.5, 0.004, wall + 0.05), Vector3(W * 0.5, 0.004, wall + 0.05), Vector3(W * 0.5, 0.004, wall - 0.01), Vector3(-W * 0.5, 0.004, wall - 0.01), Vector3.UP)
	k.sol_floor(Cd.rect2(-W * 0.5, wall - 0.05, W * 0.5, c + 0.3), 0.0, 0.2)
	# the day comes in by it, along the floor as far as the bed and past it
	z.area(Vector3(0, 2.0, c + 0.10), Vector3(0, -0.10, -1).normalized(), 3.1, 3.3, DAY, 1.5, 17.0, {"role": "day", "shadow": true, "spec": 0.0, "fog": 1.0, "gi": 1.4, "size": 0.4, "name": "Bay"})
	z.omni(Vector3(0, 2.72, c + 0.92), WARM, 1.0, 6.0, {"role": "eve", "by": 0.0, "spec": 0.25, "fog": 0.0, "nogi": true, "name": "BayLampIn"})
	z.thing({"id": "sultan.bay", "p": Vector3(0.0, 1.45, c + 1.55), "kind": "look", "reach": 3.4})
	z.thing({"id": "sultan.bay.seat", "p": Vector3(1.78, 0.52, c + 0.60), "kind": "sit", "reach": 2.2})
