extends RefCounted
## THE WATER TOWER from without (2026-12-25; PLAN.md 7). The head of everything: whatever runs, falls, stands or boils in the citadel has been up here first. A block of plain
## brick that stands in an older wall of dark many-cornered stones; high up in it a row of panes of thin stone; and between two shoulders the basin itself, round, with a ribbed dome of
## glazed brick over it that has been left open at the top. To the garden it shows one doorway and a wall down which the water comes without a sound; to the town a shut gate and
## nothing else, at the end of its broadest street. The aqueduct walks into its right shoulder and out of its left one. In the citadel's own metres; the rooms are cd_z_tower.gd.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Old := preload("res://citadel/cd_old.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Land := preload("res://citadel/cd_z_land.gd")

const MID := 238.0               # the basin's middle, from the north wall
const W := 9.6                   # half its width
const E := 13.0                  # the stairs stand on its left hand (as one comes from the palace)
const N := 230.4
const S := 245.0
const PORCH := 247.4             # the gate stands out from the city wall as far as this
const COURT := 4.5
const TOWN := 1.2
const SILL := 11.4               # the first string of glazed brick; over it the windows
const SHOULDER := 19.2           # the second; over it the basin
const TOP := 24.4
const LOW := 15.0                # the stairs' own roof
const DUCT := 18.3               # and what carries the water across it
const R := 6.6
const DRUM := 24.5               # where the dome springs: hardly over the shoulders, so that from the garden one still sees it
const CROWN := 29.9              # and where it stops short: over that is the eye's rim (cd_z_tower.gd), and the sun comes in low
const BODY := {"lean": 0.0, "foot": [], "body": "bk.plain", "frieze": {}, "cap": "cu.sl", "crest": ""}
const NWIN := [-7.45, -4.55, -1.45, 1.45, 4.55, 7.45]
const WWIN := [233.35, 236.45, 239.55, 242.65]
const COPE := "cu.#8b8475"
const LINE := "bk.t"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a pane of thin stone. By day it is a wall like another; when the lamps are lit behind it one sees that it is not
static func pane(x: float, y: float, deep: float) -> Dictionary:
	return {"x": x, "y": y, "w": 2.3, "h": 4.75, "head": "persian", "n": 10, "orders": [[0.20, 0.10, "bk.plain"], [0.055, 0.05, LINE]], "rev": "bk.plain", "deep": deep, "fill": "thin.o", "fill_d": deep - 0.02,
		"pic": false, "shut": true, "sill": "cu.sl"}


## before each pane two lattices of glazed clay, a coarse one of turquoise and close behind it a fine one of cobalt. When the lamps are lit in there every star stands black in a
## window of honey
static func _lattice(k: Cd, w: Dictionary, ops: Array, d: float) -> void:
	k.push(w["fr"])
	for op: Dictionary in ops:
		var l := Cd.line_of(op)
		var c := k.xf * Vector3(float(op["s"]), float(op["y"]) + float(op["h"]) * 0.45, 0.0)      # (a star in the middle of every window)
		var from := v2(0.26 - c.dot((k.xf.basis * Vector3.RIGHT).normalized()), 0.26 + c.y)
		k.plate("ja.tq", l, -d, {"uo": from})
		k.plate("ja.co", l, -d - 0.05, {"uo": from})
	k.pop()


static func slit(x: float, y: float) -> Dictionary:
	return {"x": x, "y": y, "w": 0.46, "h": 1.59, "head": "flat", "orders": [[0.16, 0.06, "old.h"]], "rev": "old.d", "deep": 0.40, "shut": true, "sill": "old.h"}


static func hole(x: float) -> Dictionary:      # (where water goes in or out)
	return {"x": x, "y": 0.02, "w": 0.92, "h": 0.98, "head": "flat", "orders": [[0.18, -0.03, "cal"]], "rev": "cu.sl", "deep": 0.6, "shut": true, "sill": ""}


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	_garden_side(z, k)
	_flanks(z, k)
	_town_side(z, k)
	_shoulders(z, k)
	_duct(z, k)
	_drum(z, k)
	_nest(k)


## the old stones against the foot of a wall already drawn: as high as they were left
static func _foot(k: Cd, w: Dictionary, high: float, seed_: int, ops: Array) -> void:
	var holes: Array = []
	for op: Dictionary in ops:
		if float(op.get("y", 0.0)) < high:
			holes.append(Cd.hole(op))
	k.push(w["fr"])
	Old.lay(k, w["L"], high, seed_, holes, {"big": 0.92, "deep": 0.075})
	k.pop()


## a string of glazed brick, one course
static func _string(k: Cd, x0: float, z0: float, x1: float, z1: float, y: float, skip := "") -> void:
	k.bx(LINE, x0 - 0.05, y - 0.12, z0 - 0.05, x1 + 0.05, y + 0.12, z1 + 0.05, 0.0, skip)


## the holes the scaffold stood in. They were left open for the next time
static func _putlogs(k: Cd, w: Dictionary, ys: Array, gap: float, keep: Callable) -> void:
	if not k.has_part("putlog"):
		var p := k.piece("putlog", 160.0)
		p.quad("void", Vector3(-0.055, -0.055, 0.004), Vector3(0.055, -0.055, 0.004), Vector3(0.055, 0.055, 0.004), Vector3(-0.055, 0.055, 0.004), Vector3(0, 0, 1))
		p.bx("bk.plain", -0.085, 0.052, 0.0, 0.085, 0.078, 0.022, 0.004, "n")
	var L: float = w["L"]
	var n := int((L - 1.6) / gap)
	k.push(w["fr"])
	for y: float in ys:
		for j in n + 1:
			var x := L * 0.5 + (j - n * 0.5) * gap
			if keep.call(x - L * 0.5, y):
				k.put("putlog", Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0)))
	k.pop()


# ------------------------------------------------------------------ towards the garden
static func _garden_side(z: Node3D, k: Cd) -> void:
	var north := v2(0, N - 40.0)
	# up to the first string: a blind arch, in which the water comes down, and the doorway to the stairs
	var niche := {"x": 1.7, "w": 4.4, "h": 6.0, "head": "persian", "n": 14, "orders": [[0.42, -0.09, "bk.plain"], [0.06, -0.03, LINE], [0.30, 0.14, "bk.plain"]], "rev": "bk.plain", "deep": 0.44, "fill": "bk.plain", "fill_d": 0.44, "pic": false, "sill": ""}
	var way := Old.door({"x": 1.7 - 9.0, "w": 2.6, "h": 3.0, "deep": 0.62, "sill": "flag.n", "door": true})
	var w := Shell.wall(z, v2(-W, N), v2(E, N), north, COURT, SILL, BODY, [niche, way], {"ends": [false, false]})
	_foot(k, w, 2.5, 801, [niche, way])
	k.push(w["fr"])
	var hw := 1.3 + 0.45      # (a floor under the doorway's steps)
	k.quad("flag.n", Vector3(float(way["s"]) - hw, -0.004, 0.02), Vector3(float(way["s"]) + hw, -0.004, 0.02), Vector3(float(way["s"]) + hw, -0.004, -0.2), Vector3(float(way["s"]) - hw, -0.004, -0.2), Vector3.UP)
	k.pop()
	_string(k, -W, N, E, N + 0.2, SILL)
	# over it the six panes
	var ops: Array = []
	for x: float in NWIN:
		ops.append(pane(-x, 12.15 - SILL, 0.80))
	var up := Shell.wall(z, v2(-W, N), v2(W, N), north, SILL, SHOULDER, BODY, ops, {"ends": [false, false]})
	_lattice(k, up, ops, 0.40)
	_putlogs(k, up, [6.55], 2.9, func(_x: float, _y: float) -> bool: return true)
	_putlogs(k, w, [3.3, 5.1], 2.35, func(x: float, _y: float) -> bool: return absf(x - 1.7) > 3.3 and absf(x + 7.3) > 1.7)
	_string(k, -W, N, W, N + 0.2, SHOULDER)
	k.bx("cu.sl", -R, SHOULDER + 0.12, N - 0.10, R, SHOULDER + 0.24, N + 0.5, 0.015, "ew")
	for x: float in [-5.9, 5.9]:      # what the roof sheds
		k.bx("cu.sl", x - 0.09, SHOULDER - 0.42, N - 0.62, x + 0.09, SHOULDER - 0.34, N + 0.05, 0.01, "s")
		for s: float in [-1.0, 1.0]:
			k.bx("cu.sl", x + s * 0.075 - 0.018, SHOULDER - 0.36, N - 0.62, x + s * 0.075 + 0.018, SHOULDER - 0.27, N + 0.05, 0.006, "sb")


## what one sees through the doorway from the other end of the garden, while the rooms are put away: that it is dark in there
static func stand_in(k: Cd) -> void:
	k.quad("void", Vector3(10.8, COURT - 0.1, 231.06), Vector3(7.2, COURT - 0.1, 231.06), Vector3(7.2, 7.9, 231.06), Vector3(10.8, 7.9, 231.06), Vector3(0, 0, -1))


# ------------------------------------------------------------------ its two sides
static func _flanks(z: Node3D, k: Cd) -> void:
	# the left one, with the four panes; the aqueduct leaves over two of them
	var w := Shell.wall(z, v2(-W, N), v2(-W, 244.0), v2(-60, MID), 3.8, SILL, BODY, [], {"ends": [false, false]})
	_foot(k, w, 3.2, 811, [])
	_string(k, -W, N, -W + 0.2, S, SILL)
	var ops: Array = []
	for zz: float in WWIN:
		ops.append(pane(zz - (N + S) * 0.5, 12.15 - SILL, 0.24))
	var up := Shell.wall(z, v2(-W, N), v2(-W, S), v2(-60, MID), SILL, SHOULDER, BODY, ops, {"ends": [false, false]})
	_lattice(k, up, ops, 0.09)
	_putlogs(k, up, [6.55], 2.9, func(_x: float, _y: float) -> bool: return true)
	_string(k, -W, N, -W + 0.2, S, SHOULDER)
	# the right one: the stairs, lower by two storeys, and what carries the water over them
	const A := 238.6
	w = Shell.wall(z, v2(E, N), v2(E, 244.0), v2(60, MID), 3.8, LOW, BODY, [slit((N + 244.0) * 0.5 - 234.8, 8.25 - 3.8), slit((N + 244.0) * 0.5 - 238.5, 6.05 - 3.8)], {"ends": [false, false], "solid": false})
	Shell.wall(z, v2(E, A), v2(E, 244.0), v2(60, MID), LOW, DUCT, BODY, [], {"ends": [false, false], "solid": false})
	k.sol_box(E - 0.5, 3.8, N, E, LOW, 238.6)
	k.sol_box(E - 0.5, 3.8, 238.6, E, DUCT, 244.0)      # (hollow behind it: the Keeper's stair goes up there)
	_foot(k, w, 3.2, 821, [])
	Shell.wall(z, v2(W, N), v2(E, N), v2(11, 200), SILL, LOW, BODY, [], {"ends": [false, false], "solid": false})
	Shell.wall(z, v2(W, N), v2(W, S), v2(60, MID), LOW - 0.4, SHOULDER, BODY, [], {"ends": [false, false], "solid": false})
	_string(k, W - 0.2, N, W, S, SHOULDER)


## (the stairs' own roof and the part under the water, which stands higher)
static func _stairs_roof(z: Node3D, k: Cd) -> void:
	var a := 238.6
	var roof := Cd.rect2(W, N, E, a)
	k.flat("terrw", roof, LOW - 0.35)
	k.sol_floor(roof, LOW - 0.35, 0.3)
	for q: Array in [[W, N - 0.08, E + 0.08, N + 0.32], [E - 0.32, N + 0.32, E + 0.08, a]]:
		k.bx("cu.sl", q[0], LOW, q[1], q[2], LOW + 0.12, q[3], 0.015, "")
	k.quad("bk.plain", Vector3(E - 0.24, LOW - 0.35, N + 0.24), Vector3(W, LOW - 0.35, N + 0.24), Vector3(W, LOW, N + 0.24), Vector3(E - 0.24, LOW, N + 0.24), Vector3(0, 0, 1))
	k.quad("bk.plain", Vector3(E - 0.24, LOW - 0.35, a), Vector3(E - 0.24, LOW - 0.35, N + 0.24), Vector3(E - 0.24, LOW, N + 0.24), Vector3(E - 0.24, LOW, a), Vector3(-1, 0, 0))
	# the wall of the higher part, over that roof
	k.quad("bk.plain", Vector3(E, LOW - 0.35, a), Vector3(W, LOW - 0.35, a), Vector3(W, DUCT, a), Vector3(E, DUCT, a), Vector3(0, 0, -1))
	k.sol_box(W, LOW - 0.4, a, E, DUCT, 244.0)
	k.flat("terrw", Cd.rect2(W, a, E, 244.0), DUCT)


# ------------------------------------------------------------------ towards the town
static func _town_side(z: Node3D, k: Cd) -> void:
	var south := v2(0, S + 60.0)
	# the gate's porch. Nothing is written on it. It has been opened sixteen times, always from within
	var gate := {"x": 0.0, "y": TOWN - 0.6, "w": 4.4, "h": 5.8, "head": "trap", "orders": [[0.55, -0.12, "old.d"], [0.34, 0.16, "old.d"]], "rev": "old.d", "deep": 0.30, "shut": true, "sill": ""}
	var w := Shell.wall(z, v2(-W, PORCH), v2(W, PORCH), south, 0.6, 10.6, BODY, [gate], {"ends": [false, false]})
	_foot(k, w, 4.1, 831, [gate])
	_putlogs(k, w, [5.6, 7.8], 2.4, func(x: float, _y: float) -> bool: return absf(x) > 3.5)
	k.push(w["fr"])
	var L: float = w["L"]
	for s: float in [-1.0, 1.0]:      # two leaves as they are within, tarred, nailed; no ring, no lock
		for i in 6:
			var u := L * 0.5 + s * lerpf(0.012, 2.22, i / 6.0)
			var v := L * 0.5 + s * lerpf(0.012, 2.22, (i + 1) / 6.0)
			k.bx("tarr", minf(u, v) + 0.002, 0.62, -0.42, maxf(u, v) - 0.002, 6.5, -0.30 - 0.007 * float((i * 5) % 3), 0.006, "nb")
		for y: float in [0.98, 2.58, 4.20, 5.74]:
			k.bx("tarr", minf(L * 0.5 + s * 0.06, L * 0.5 + s * 2.22), y, -0.32, maxf(L * 0.5 + s * 0.06, L * 0.5 + s * 2.22), y + 0.27, -0.245, 0.014, "n")
			for i in 12:
				for e: float in [0.07, 0.20]:
					if not k.has_part("townnail"):
						k.piece("townnail", 60.0).lathe("fe", PackedVector2Array([v2(0.030, 0.0), v2(0.028, 0.008), v2(0.014, 0.018), v2(0.0, 0.021)]), 9)
					k.put("townnail", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(L * 0.5 + s * lerpf(0.10, 2.16, (i + 0.5) / 12.0), y + e, -0.245)))
	k.quad("void", Vector3(L * 0.5 - 2.3, 0.6, -0.425), Vector3(L * 0.5 + 2.3, 0.6, -0.425), Vector3(L * 0.5 + 2.3, 6.5, -0.425), Vector3(L * 0.5 - 2.3, 6.5, -0.425), Vector3(0, 0, 1))
	k.pop()
	_string(k, -W, 244.0, W, PORCH, 10.6)
	for q: Array in [[v2(-W, 244.0), v2(-W, PORCH), v2(-60, 246), 841], [v2(W, 244.0), v2(W, PORCH), v2(60, 246), 851]]:
		var c := Shell.wall(z, q[0], q[1], q[2], 0.6, 10.6, BODY, [], {"ends": [false, false]})
		_foot(k, c, 3.7, int(q[3]), [])
	k.bx("cu.sl", -W - 0.10, 10.72, PORCH - 0.5, W + 0.10, 10.84, PORCH + 0.12, 0.015, "")
	k.quad("rf.pb", Vector3(-W, 10.80, PORCH - 0.1), Vector3(W, 10.80, PORCH - 0.1), Vector3(W, 11.62, S - 0.05), Vector3(-W, 11.62, S - 0.05), Vector3(0, 0.95, 0.3))
	for s: float in [-1.0, 1.0]:
		k.panel("bk.plain", Vector3(s * W, 10.6, S), Vector3(s * W, 10.6, PORCH), Vector3(s * W, 10.80, PORCH), Vector3(s * W, 11.62, S), Vector3(s, 0, 0))
	# the narrow piece of it beside the stairs
	Shell.wall(z, v2(W, 244.0), v2(E, 244.0), south, 0.6, DUCT, BODY, [], {"ends": [false, false], "solid": false})
	# over the porch the six panes, and more wall
	var ops: Array = []
	for x: float in NWIN:
		ops.append(pane(x, 12.15 - 10.6, 0.24))
	var up := Shell.wall(z, v2(-W, S), v2(W, S), south, 10.6, SHOULDER, BODY, ops, {"ends": [false, false]})
	_lattice(k, up, ops, 0.09)
	_putlogs(k, up, [7.35], 2.9, func(_x: float, _y: float) -> bool: return true)
	_string(k, -W, S - 0.2, W, S, SHOULDER)
	k.bx("cu.sl", -R, SHOULDER + 0.12, S - 0.5, R, SHOULDER + 0.24, S + 0.10, 0.015, "ew")
	Shell.wall(z, v2(W, 244.0), v2(W, S), v2(60, S), DUCT - 0.4, SHOULDER, BODY, [], {"ends": [false, false], "solid": false})
	Shell.wall(z, v2(W, 244.0), v2(W, S), v2(60, S), 10.6, DUCT - 0.4, BODY, [], {"ends": [false, false], "solid": false})
	# the ground before it: the same flags as within. It is the only threshold in the town on which grass grows
	const X0 := -11.0
	const X1 := 13.4
	k.quad("flag", Vector3(X0, 1.302, 251.0), Vector3(X1, 1.302, 251.0), Vector3(X1, 1.222, 248.0), Vector3(X0, 1.222, 248.0), Vector3.UP)
	k.quad("flag", Vector3(X0, 1.222, 248.0), Vector3(X1, 1.222, 248.0), Vector3(X1, TOWN + 0.012, 243.9), Vector3(X0, TOWN + 0.012, 243.9), Vector3.UP)
	k.sol_hull(PackedVector3Array([Vector3(X0, 0.6, 243.9), Vector3(X1, 0.6, 243.9), Vector3(X0, TOWN + 0.012, 243.9), Vector3(X1, TOWN + 0.012, 243.9), Vector3(X0, 0.6, 251.0), Vector3(X1, 0.6, 251.0), Vector3(X0, 1.302, 251.0), Vector3(X1, 1.302, 251.0)]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 247
	for i in 260:
		var a := absf(rng.randfn(0.0, 0.40))
		var x := rng.randf_range(-3.4, 3.4) * (1.0 + a * 0.5)
		var zz := PORCH + 0.10 + a * 4.2
		if zz < 251.0:
			z.grow().put("bent", Vector3(x, 1.205 + maxf(0.0, zz - 248.0) * 0.027, zz), INF, rng.randf_range(0.45, 1.0) * (1.0 - 0.35 * a))
	z.thing({"id": "tower.out.gate", "p": Vector3(0.0, 2.8, PORCH + 0.1), "kind": "look", "reach": 7.0})


# ------------------------------------------------------------------ over the second string
static func _shoulders(z: Node3D, k: Cd) -> void:
	_stairs_roof(z, k)
	var m := (N + S) * 0.5
	var none := {"behind": false, "gold": "", "roof": "terrw", "solid": true}
	var west := Shell.block(z, Cd.rect2(-W, N, -R, S), SHOULDER, TOP, BODY, {3: [slit(232.6 - m, 2.45), slit(239.4 - m, 2.45), hole(241.6 - m)], 1: [Shell.gap(m - MID, 0.0, 2.7, 4.1, 0.1)]}, none.merged({"hollow": [1]}))
	var east := Shell.block(z, Cd.rect2(R, N, W, S), SHOULDER, TOP, BODY, {1: [slit(m - 234.6, 2.45), hole(m - 241.6), hole(m - 239.5)], 3: [Shell.gap(MID - m, 0.0, 2.7, 4.1, 0.1)]}, none.merged({"hollow": [3]}))
	for w: Dictionary in [west[0], east[0], west[2], east[2]]:
		_putlogs(k, w, [1.6, 3.6], 1.2, func(_x: float, _y: float) -> bool: return true)
	for s: float in [-1.0, 1.0]:
		for y: float in [TOP - 0.62]:
			k.bx(LINE, minf(s * (R - 0.04), s * (W + 0.04)), y - 0.12, N - 0.04, maxf(s * (R - 0.04), s * (W + 0.04)), y + 0.12, S + 0.04, 0.0, "")
	# the deck round the foot of the drum. What is within the drum is the basin's room and has a floor of its own, and water in the middle of it (this deck once ran on over that)
	var drum := Cd.ring(96, R, v2(0, MID))
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-R, N + 0.2, R, S - 0.2), [drum]):
		k.flat("terrw", q, SHOULDER + 0.02)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-R, N, R, S), [drum]):
		k.sol_floor(q, SHOULDER + 0.02, 0.4)


# ------------------------------------------------------------------ how the water comes and goes
static func _duct(z: Node3D, k: Cd) -> void:
	# in from the right, over the stairs: the aqueduct's own channel goes on to the wall
	for q: Array in [[241.6, 1.25, 0.46, 19.5, 0.42, 0.62], [239.5, 0.62, 0.46, 19.45, 0.0, 0.24]]:
		var c: float = q[0]
		var o: float = q[1]
		var i: float = q[2]
		var y: float = q[3]
		for s: float in [-1.0, 1.0]:
			k.quad("bk.plain", Vector3(E + 0.02, DUCT, c + s * o), Vector3(W, DUCT, c + s * o), Vector3(W, y + float(q[4]), c + s * o), Vector3(E + 0.02, y + float(q[4]), c + s * o), Vector3(0, 0, s))
			k.quad("cu.sl", Vector3(E + 0.02, y - 0.5, c + s * i), Vector3(W - 0.6, y - 0.5, c + s * i), Vector3(W - 0.6, y + float(q[4]) + 0.04, c + s * i), Vector3(E + 0.02, y + float(q[4]) + 0.04, c + s * i), Vector3(0, 0, -s))
			k.bx("cal" if o > 1.0 else COPE, W - 0.02, y + float(q[4]), minf(c + s * i, c + s * (o + (0.12 if o > 1.0 else 0.0))), E + (0.0 if o > 1.0 else -0.4), y + float(q[5]), maxf(c + s * i, c + s * (o + (0.12 if o > 1.0 else 0.0))), 0.015, "w")
		k.quad("void", Vector3(W - 0.58, y - 0.6, c + 0.5), Vector3(W - 0.58, y - 0.6, c - 0.5), Vector3(W - 0.58, y + 1.0, c - 0.5), Vector3(W - 0.58, y + 1.0, c + 0.5), Vector3(1, 0, 0))
	k.quad("bk.plain", Vector3(E, DUCT - 0.02, 240.12), Vector3(E, DUCT - 0.02, 238.88), Vector3(E, 19.45, 238.88), Vector3(E, 19.45, 240.12), Vector3(1, 0, 0))
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(E, 241.6), v2(W - 0.6, 241.6)]), 0.92, [19.5, 19.5])
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(W - 0.6, 239.5), v2(E - 0.4, 239.5)]), 0.92, [19.45, 19.45])
	k.sol_box(W, DUCT, 238.88, E, 20.1, 242.85)
	# and out on the left, to the wheel and the gardens
	k.quad("void", Vector3(-W + 0.58, 18.9, 241.1), Vector3(-W + 0.58, 18.9, 242.1), Vector3(-W + 0.58, 20.5, 242.1), Vector3(-W + 0.58, 20.5, 241.1), Vector3(-1, 0, 0))
	for s: float in [-1.0, 1.0]:
		k.quad("cu.sl", Vector3(-W + 0.6, 19.0, 241.6 + s * 0.46), Vector3(-W, 19.0, 241.6 + s * 0.46), Vector3(-W, 20.2, 241.6 + s * 0.46), Vector3(-W + 0.6, 20.2, 241.6 + s * 0.46), Vector3(0, 0, -s))
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(-W + 0.6, 241.6), v2(-W, 241.6)]), 0.92, [19.5, 19.5])


# ------------------------------------------------------------------ the basin's own wall, and the dome
static func _drum(z: Node3D, k: Cd) -> void:
	var c := v2(0, MID)
	const H := 1.20                  # the letters
	var y1 := DRUM - 0.62 - H
	# (it stands open where the basin's two doors go out through it, under the shoulders: 2026-12-26, one had walked through a brick wall there)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
	const G := 0.176
	for q: Array in [[G, PI - G], [PI + G, TAU - G]]:
		k.lathe("bk.uloz", PackedVector2Array([v2(R, SHOULDER), v2(R, y1 - 0.24)]), 46, q[0], q[1])
		k.lathe(LINE, PackedVector2Array([v2(R, y1 - 0.24), v2(R + 0.05, y1 - 0.24), v2(R + 0.05, y1), v2(R, y1)]), 46, q[0], q[1])
	k.pop()
	# where the river ran: the one line of the Song that is about this house, twice round
	var RL := R + 0.02
	var long := Cd.song_long("alph", H)
	var ids := ["alph", "alph"]      # (once towards the garden, once towards the town)
	var gap := (TAU * RL - 2.0 * long) / 2.0
	k.song_along("ink.n", ids, H, func(s: float) -> Array:
		var a := -s / RL
		return [Vector3(c.x + cos(a) * RL, y1, c.y + sin(a) * RL), Vector3.UP], func(s: float) -> Vector3: return Vector3(cos(-s / RL), 0, sin(-s / RL)), (PI * 0.5 * RL) - long * 0.5, gap, 0.10, 2.0 * RL * sin(G))
	k.lathe_at("bk.plain", c, PackedVector2Array([v2(R, y1 + H), v2(R + 0.10, y1 + H), v2(R + 0.10, y1 + H + 0.14), v2(R + 0.20, y1 + H + 0.14), v2(R + 0.20, y1 + H + 0.28), v2(R + 0.30, y1 + H + 0.28), v2(R + 0.30, y1 + H + 0.44)]), 96)
	k.lathe_at("cu.sl", c, PackedVector2Array([v2(R + 0.30, DRUM - 0.18), v2(R + 0.42, DRUM - 0.18), v2(R + 0.42, DRUM - 0.04), v2(R + 0.02, DRUM + 0.06)]), 96)
	# the dome: thirty-six ribs of glazed brick, a hand's breadth of shadow between them
	var prof := PackedVector2Array()
	for j in 23:
		var t := j / 22.0
		prof.append(v2(R + 0.02, 0.0).bezier_interpolate(v2(R + 0.62, 2.55), v2(5.05, 4.75), v2(1.40, CROWN - DRUM), t))
	k.dome([LINE], Vector3(0, DRUM, MID), prof, 36, {"lobe": 0.085, "per": 6})
	k.lathe_at("bron", c, PackedVector2Array([v2(1.62, CROWN - 0.10), v2(1.60, CROWN + 0.04), v2(1.46, CROWN + 0.16), v2(1.28, CROWN + 0.16), v2(1.18, CROWN + 0.08), v2(1.17, CROWN - 0.20)]), 48)
	k.sol_cyl(Vector3(0, SHOULDER + 3.3, MID), R, DRUM - SHOULDER - 3.3)      # (under that one walks about in it: the basin's room has walls of its own)
	k.sol_cyl(Vector3(0, DRUM, MID), 6.2, 3.4)
	# somebody has to go up there: rungs of iron
	var a := deg_to_rad(-62.0)
	var u := Vector3(cos(a), 0, sin(a))
	var side := Vector3(-u.z, 0, u.x)
	var line := PackedVector3Array()
	for j in 22:
		line.append(Vector3(0, 0, MID) + u * (R + 0.16) + Vector3.UP * lerpf(SHOULDER + 0.3, DRUM - 0.7, j / 21.0))
	line.append(Vector3(0, 0, MID) + u * (R + 0.62) + Vector3.UP * (DRUM - 0.3))
	line.append(Vector3(0, 0, MID) + u * (R + 0.62) + Vector3.UP * (DRUM + 0.1))
	for j in range(2, 22):
		line.append(Vector3(0, 0, MID) + u * (prof[j].x + 0.42) + Vector3.UP * (DRUM + prof[j].y + 0.10))
	for p in line:
		k.tube("iron", PackedVector3Array([p - side * 0.19, p + side * 0.19]), 0.013, 5)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		for p in line:
			rail.append(p + side * 0.19 * s)
		k.tube("iron", rail, 0.015, 5)


## the storks'. Somebody has given them a cart's wheel to begin on, so that they need not begin on the eye. They have built out over it all the same
static func _nest(k: Cd) -> void:
	var a := deg_to_rad(38.0)
	var c := Vector3(cos(a) * 1.98, CROWN + 0.32, MID + sin(a) * 1.98)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for j in 3:      # what the wheel stands on
		var b := a + (j - 1) * 0.42
		k.tube("iron", PackedVector3Array([Vector3(cos(b) * 1.52, CROWN + 0.04, MID + sin(b) * 1.52), c + Vector3(cos(b), 0, sin(b)) * (0.10 if j == 1 else 0.05) + Vector3(-sin(b), 0, cos(b)) * 0.28 * (j - 1)]), 0.016, 6)
	var rim := PackedVector3Array()
	for j in 25:
		rim.append(c + Vector3(cos(TAU * j / 24.0), 0, sin(TAU * j / 24.0)) * 0.60)
	k.tube("beam", rim, 0.040, 6)
	for j in 8:
		k.tube("beam", PackedVector3Array([c, c + Vector3(cos(TAU * j / 8.0), 0, sin(TAU * j / 8.0)) * 0.60]), 0.020, 5)
	for j in 120:
		var t := rng.randf()
		var b := rng.randf() * TAU
		var r := lerpf(0.34, 0.74, sqrt(rng.randf()))
		var p := c + Vector3(cos(b) * r, 0.05 + 0.40 * t * (0.55 + 0.45 * r / 0.74), sin(b) * r)
		var d := Vector3(-sin(b), rng.randf_range(-0.16, 0.16), cos(b)).rotated(Vector3.UP, rng.randf_range(-0.55, 0.55)).normalized()
		var l := rng.randf_range(0.26, 0.62)
		k.tube(["willow", "beam", "willow"][j % 3], PackedVector3Array([p - d * l, p + Vector3(0, rng.randf_range(-0.03, 0.05), 0), p + d * l]), rng.randf_range(0.006, 0.013), 4)
	k.lathe_at("straw", v2(c.x, c.z), PackedVector2Array([v2(0.62, c.y + 0.10), v2(0.46, c.y + 0.36), v2(0.30, c.y + 0.25), v2(0.0, c.y + 0.20)]), 14)
