extends RefCounted
## THE WATER TOWER (zone "tower"; origin (0, 1.2, 238) of the citadel, x east, z south): all that runs, stands, boils or breathes in the citadel has come down this tower.
## Four rooms, and in none of them is there anything to hear but water:
##   THE GATE OF GOING OUT, at the foot: a line of daylight between two black doors, and across it sixteen seals. It is as old as the palace and has been opened sixteen times
##   ITS STAIRS, down from the upper garden: broad and low, for eight who carry
##   THE WATER ORGAN, over it: one stands inside the instrument. Its walls are stone sawn so thin that the day comes through, before them stand two hundred pipes, black; when
##   the tank in the middle goes over, they breathe. Eight wheels stand round it, and whoever turns one has done something to somebody far off
##   THE BASIN, at the top: an egg of white lime, half of it water. One stands on its equator
## Lead, bronze, lime, old stone. Nothing here was made to be seen: the Keeper of Waters is not asked about ornament.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Old := preload("res://citadel/cd_old.gd")
const Water := preload("res://citadel/cd_water.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")

const STONE := "old.d"
const LIME := "lime.w"
const MADDER := "lw.#93483a"      # (the pipe room: black lead and gilt lips before red walls, on green stone)
const WOOD := "wd.#6b5f4c"
const DAY := Color(0.86, 0.92, 1.0)
const WARM := Color(1.0, 0.78, 0.50)
const TALLOW := Color(1.0, 0.87, 0.68)
const HUE := {"crimson": "cr", "gold": "go", "saffron": "sf", "green": "gr", "turquoise": "tq", "blue": "bl", "violet": "vi", "white": "wh"}

const SPRING := 3.4               # the gate's vault
const LAND := 7.27                # the landing of the stair to the organ
const F1 := 10.0                  # the organ's floor
const TOP1 := 16.0                # and its ceiling
const F2 := 19.2                  # the basin's ledge
const LEVEL := 18.3               # and its water
const CROWN := 22.6               # the ceiling of the two small rooms beside it
const FAR_BIT := 18
const A := 6.2                    # the egg: half as wide
const B := 10.5                   # and half as high, from the water up
const EYE := 1.15
const LIP := 4.95                 # how far the water reaches
const GAP := 0.186                # half a doorway, seen from the middle (radians)
const COLLAR := 0.42              # how thick the dome is at its eye
const WIND := Vector2(7.90, 5.24)      # the winding stair from the organ to the basin: its newel
const WR := 1.06                  # and how wide it is
const NWIN := [-7.45, -4.55, -1.45, 1.45, 4.55, 7.45]      # the thin stones' middles, along the long walls
const WWIN := [-4.65, -1.55, 1.55, 4.65]
const PANE := [0.95, 2.3, 4.75]   # over the floor, wide, high


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the egg's half width at a height
static func egg(y: float) -> float:
	return A * sqrt(maxf(0.0, 1.0 - pow((y - LEVEL) / B, 2.0)))


static func build(z: Node3D) -> void:
	# the world in the water hangs where the organ is, and reaches down into the gate: who sees the one does not see the other
	var foot: Node3D = z.apart("Foot", func() -> void: _gate(z))
	_steps(z)
	var organ: Node3D = z.apart("Organ", func() -> void: _organ(z))
	_basin(z)
	var deep: Node3D = z.apart("Deep", func() -> void: _drowned(z))
	var st := {"up": -1}
	z.tick(func(_dt: float) -> void:
		var cam: Camera3D = z.host.get("cam") if z.host != null else null
		if cam == null:
			return
		var up := int((z.to_local(cam.global_position) as Vector3).y > 15.5)      # (on the winding stair, where one sees neither)
		if up == int(st["up"]):
			return
		st["up"] = up
		foot.visible = up == 0
		organ.visible = up == 0
		deep.visible = up == 1
		for n: Node in z.get_children():
			if n.has_meta("room") and n.has_node("Under"):
				(n.get_node("Under") as Node3D).visible = up == 1)
	z.bounce(Vector3(0.0, 3.8, 0.9), Vector3(10.4, 8.6, 16.8), {"sub": 1, "interior": true, "energy": 0.85, "prop": 0.5})
	z.bounce(Vector3(8.95, 6.0, -0.1), Vector3(7.9, 13.2, 14.0), {"sub": 1, "interior": true, "energy": 0.85, "prop": 0.5})
	z.bounce(Vector3(0.0, 13.0, -0.1), Vector3(19.0, 7.0, 14.0), {"sub": 1, "interior": true, "energy": 0.8, "prop": 0.55})
	# (the basin has no light box: its shell is a finger thick there, and the two small rooms behind it shone through in patches)
	z.set_meta("start", [Vector3(9.0, 3.35, -6.2), 180.0])


# ------------------------------------------------------------------ the Gate of Going Out
static func _gate(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "tower.gate")
	var P: PackedVector2Array = r["poly"]
	k.flat("flag.n", P, 0.0)
	k.sol_floor(P, 0.0)
	var fw := Transform3D.IDENTITY
	for j in 4:
		var a := P[j]
		var b := P[(j + 1) % 4]
		var ops: Array = Rooms.doors(r, a, b, {"door": {"h": Old.door({"sill": "flag.n"})}})
		if j == 2:
			ops.append({"s": 4.5, "w": 4.2, "h": 5.6, "head": "flat", "orders": [[0.34, -0.09, STONE], [0.16, 0.14, STONE]], "rev": STONE, "deep": 0.46, "sill": "", "shut": true})
		if j == 3:      # (a niche with a lamp, as there are in all these walls. This one is not lit)
			ops.append(Old.lamp(5.9, 1.45).merged({"lit": false}, true))
		var fr: Transform3D = Old.wall(z, a, b, r["c"], SPRING + 0.4 if j % 2 == 1 else 7.9, ops, {"seed": 701 + j, "lid": 8.4, "old": 2.35})
		if j == 3:
			fw = fr
	Rooms.ceiling(z, r, P, SPRING, {"k": "vault", "key": LIME, "kind": "persian", "rib": STONE, "gap": 3.9, "rw": 0.34, "rd": 0.10, "end": ""})
	var lamp := Cd.new()
	lamp.put(Stores._lamp(lamp, 0), Transform3D.IDENTITY)
	var stood := fw * Vector3(5.9, 1.455, -0.12)
	var node: Node3D = z.mover("Lamp417", lamp, Transform3D(Basis.IDENTITY, stood))
	k.lathe_at("old.k", v2(stood.x, stood.z), PackedVector2Array([v2(0.060, stood.y + 0.001), v2(0.050, stood.y + 0.001)]), 28)      # (and the ring that its foot has left)
	z.tick(func(_dt: float) -> void:
		node.visible = z.host == null or not bool(z.host.flags.get("lamp:taken", false)))
	z.thing({"id": "tower.lamp", "p": Vector3(-4.2, 1.6, 2.7), "kind": "look"})
	_doors(z, k, Cd.wall_frame(P[2], P[3], r["c"], 0.0))
	# what comes down: four pipes on either hand, cold and wet, as thick as a leg, and round each as many rings as it has a number
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var at := v2(s * 4.23, [-5.6, -3.5, 4.9, 6.9][i])
			k.lathe_at("rf.pb", at, PackedVector2Array([v2(0.235, 0.0), v2(0.235, 0.05), v2(0.150, 0.075), v2(0.137, 0.12), v2(0.137, 5.4)]), 18)
			for y: float in [2.42, 4.60]:      # (wiped joints)
				k.lathe_at("rf.pb", at, PackedVector2Array([v2(0.137, y - 0.11), v2(0.168, y - 0.05), v2(0.172, y + 0.03), v2(0.137, y + 0.12)]), 18)
			for q in i + (1 if s < 0.0 else 5):
				k.lathe_at("bron", at, PackedVector2Array([v2(0.136, 1.38 + 0.034 * q), v2(0.146, 1.385 + 0.034 * q), v2(0.146, 1.397 + 0.034 * q), v2(0.136, 1.402 + 0.034 * q)]), 18)
			k.sol_cyl(Vector3(at.x, 0.0, at.y), 0.16, 3.0)
	z.thing({"id": "tower.pipes", "p": Vector3(4.1, 1.5, 4.9), "kind": "look"})
	for q: Array in [["rill", -4.2, -3.5, 40.0, 1.1], ["rill", 4.2, 4.9, 41.0, 0.9], ["sheet", 4.2, -5.6, 42.0, 0.62], ["pot", -4.2, 6.9, 38.0, 0.9]]:      # (all that runs, falls or boils in the house goes past here)
		z.hears(q[0], Vector3(q[1], 1.7, q[2]), q[3], {"here": true, "pitch": q[4]})
	_bier(z, k)
	# light: that one line. What else there is comes in from the stairs
	z.area(Vector3(0.0, 2.8, 8.42), Vector3(0, 0, -1), 0.10, 5.5, DAY, 7.5, 19.0, {"role": "day", "spec": 1.3, "fog": 1.4, "att": 1.1, "name": "Joint"})
	z.area(Vector3(0.0, 0.10, 6.3), Vector3(0.0, 0.62, 1.0), 0.7, 2.6, DAY, 1.15, 7.0, {"role": "day", "spec": 0.25, "fog": 0.0, "nogi": true, "att": 0.8, "name": "OffTheFloor"})
	z.area(Vector3(4.7, 1.8, 0.2), Vector3(-0.62, 0.10, 1.0), 2.2, 2.4, Color(0.86, 0.92, 1.0), 0.34, 15.0, {"role": "day", "spec": 0.12, "fog": 0.2, "name": "FromTheStairs"})
	z.probe(Vector3(0.0, 3.6, 0.8), Vector3(9.4, 8.6, 16.2), {"box": true, "interior": true, "off": Vector3(0, -1.6, -3.0), "ambc": Color(0.62, 0.68, 0.74), "ambe": 0.055})
	z.dust(Vector3(0, 2.4, 3.6), Vector3(3.0, 4.4, 9.0), 60, Color(0.86, 0.92, 1.0), 0.006)


## tarred, nailed, and they do not quite meet
static func _doors(z: Node3D, k: Cd, fs: Transform3D) -> void:
	const M := 4.5
	const F := -0.345
	var nail := k.piece("gatenail", 34.0)
	nail.lathe("fe", PackedVector2Array([v2(0.030, 0.0), v2(0.028, 0.008), v2(0.014, 0.018), v2(0.0, 0.021)]), 9)
	k.push(fs)
	k.bx(STONE, M - 2.1, 0.0, -0.46, M + 2.1, 0.012, 0.05, 0.0, "nb")
	for s: float in [-1.0, 1.0]:      # (what is behind the boards; without it every joint would let the day in, and it is to be this one)
		k.quad("void", Vector3(minf(M + s * 0.014, M + s * 2.1), 0.0, F - 0.04), Vector3(maxf(M + s * 0.014, M + s * 2.1), 0.0, F - 0.04), Vector3(maxf(M + s * 0.014, M + s * 2.1), 5.60, F - 0.04), Vector3(minf(M + s * 0.014, M + s * 2.1), 5.60, F - 0.04), Vector3(0, 0, 1))
	k.quad("slit", Vector3(M - 0.03, 0.02, F - 0.012), Vector3(M + 0.03, 0.02, F - 0.012), Vector3(M + 0.03, 5.60, F - 0.012), Vector3(M - 0.03, 5.60, F - 0.012), Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		var a := M + s * 0.014
		var b := M + s * 2.1
		for i in 6:
			var u := lerpf(a, b, i / 6.0)
			var v := lerpf(a, b, (i + 1) / 6.0)
			var f := F - 0.007 * float((i * 5) % 3) if i > 0 else F
			k.bx("tarr", minf(u, v) + (0.002 if i > 0 or s < 0.0 else 0.0), 0.016, -0.44, maxf(u, v) - (0.002 if i > 0 or s > 0.0 else 0.0), 5.59, f, 0.005, "nb")
		for y: float in [0.38, 1.98, 3.60, 5.14]:
			k.bx("tarr", minf(a + s * 0.05, b), y, F - 0.02, maxf(a + s * 0.05, b), y + 0.27, F + 0.052, 0.014, "n")
			for i in 12:
				for e: float in [0.07, 0.20]:
					k.put("gatenail", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(lerpf(a, b, (i + 0.5) / 12.0), y + e, F + 0.052)))
	# the seals: one was laid over the joint each time the doors had been closed behind somebody. The next one breaks them all; that is how it is known that it was he
	for j in 16:
		var y := 0.80 + 0.262 * j
		var wax: String = "lq.#521a15" if j < 6 else ("lq.#661d17" if j < 11 else "lq.#7a2019")
		if j == 15:
			var disc := PackedVector2Array()
			for i in 26:
				var c := TAU * i / 26.0
				disc.append(v2(M, y) + Vector2.from_angle(c) * 0.104 * (1.0 + 0.04 * sin(c * 3.0 + 1.0) + 0.02 * sin(c * 7.0)))
			Parts.raised(k, "lq.#8f231a", disc, F - 0.01, F + 0.026)
			Parts.raised(k, "lq.#741b14", _moved(Cd.ring(22, 0.066), v2(M, y)), F + 0.02, F + 0.031)
			Parts.raised(k, "lq.#8f231a", _moved(Cd.ring(22, 0.055), v2(M, y)), F + 0.03, F + 0.0325)
			continue
		for s: float in [-1.0, 1.0]:
			var at := v2(M + s * 0.017, y + s * 0.004 * sin(j * 2.3))
			Parts.raised(k, wax, _moved(_half(0.102, s, j), at), F - 0.01, F + 0.024)
			Parts.raised(k, wax, _moved(_half(0.062, s, j), at), F + 0.02, F + 0.029)
	k.pop()
	z.thing({"id": "tower.gate", "p": Vector3(0.0, 1.6, 8.2), "kind": "look", "reach": 3.4})
	z.thing({"id": "tower.seals", "p": Vector3(0.0, 2.4, 8.2), "kind": "read", "reach": 3.0})
	z.thing({"id": "tower.sill", "p": Vector3(1.2, 0.05, 8.4), "kind": "look", "reach": 2.6})


static func _moved(p: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var q := PackedVector2Array()
	for e in p:
		q.append(e + d)
	return q


## one half of a seal that has been broken from top to bottom
static func _half(r: float, s: float, j: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 6:
		var t := i / 5.0
		p.append(v2(s * (0.002 + 0.007 * (1.0 + sin(j * 7.0 + i * 2.6))) if i > 0 and i < 5 else s * 0.003, lerpf(r, -r, t) * 0.985))
	for i in range(1, 13):
		var a := -PI * 0.5 + PI * i / 13.0
		p.append(v2(s * cos(a), sin(a)) * r * (1.0 + 0.05 * sin(a * 3.0 + j * 1.7) + 0.02 * sin(a * 8.0 + j)))
	return p


## what one is carried on. It has been let out twice. And what those wear who carry
static func _bier(z: Node3D, k: Cd) -> void:
	const AT := 2.9
	k.put(Shed.shroud(k, "tower_bier", [[0.865, 0.08, 0.30, 2.6], [0.860, 0.60, 1.30, 5.5], [0.825, 0.735, 1.44, 5.5], [0.55, 0.765, 1.47, 5.0], [0.0, 0.82, 1.53, 4.6]], {"key": "wo.#857c69", "seed": 17, "n": 46, "tag": false}), Transform3D(Basis.IDENTITY, Vector3(0, 0, AT)))
	k.sol_box(-0.8, 0.0, AT - 1.5, 0.8, 0.86, AT + 1.5)
	for x: float in [-0.52, 0.52]:
		k.tube(WOOD, PackedVector3Array([Vector3(x, 0.70, AT - 2.55), Vector3(x, 0.70, AT + 2.55)]), 0.034, 10, true)
		for e: float in [-1.0, 1.0]:      # leather, where the hands go
			k.tube("le.#3f2313", PackedVector3Array([Vector3(x, 0.70, AT + e * 2.05), Vector3(x, 0.70, AT + e * 2.42)]), 0.038, 10, true)
			k.sol_box(x - 0.04, 0.66, AT + e * 2.05 - 0.55, x + 0.04, 0.74, AT + e * 2.05 + 0.5)
	z.thing({"id": "tower.bier", "p": Vector3(-0.86, 0.86, AT), "kind": "sit", "reach": 2.8})
	# along the west wall: eight pairs of shoes of felt, and over them eight straps
	k.bx(WOOD, -4.40, 0.315, -1.95, -4.02, 0.355, 1.95, 0.008)
	for w: float in [-1.8, 0.0, 1.8]:
		k.bx(WOOD, -4.38, 0.0, w - 0.035, -4.04, 0.315, w + 0.035, 0.006, "t")
	k.sol_box(-4.45, 0, -1.95, -4.0, 0.36, 1.95)
	k.bx(WOOD, -4.44, 1.60, -1.95, -4.39, 1.70, 1.95, 0.008, "w")
	for j in 8:
		var w := -1.66 + 0.474 * j
		k.put(Homes._shoes(k, 3, "wo.#6b665b"), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * [1.06, 0.93, 1.13, 0.98, 0.86, 1.19, 1.02, 0.90][j]), Vector3(-4.20, 0.356, w)))      # (of eight sizes)
		k.tube("iron", PackedVector3Array([Vector3(-4.42, 1.65, w), Vector3(-4.30, 1.67, w)]), 0.009, 7, true)
		var rows: Array = []      # (over the peg, down before and behind, and the two ends sewn to a ring)
		for i in 15:
			var t := i / 14.0 * 2.0 - 1.0
			var d := absf(t)
			var y := 1.682 - 0.62 * maxf(d - 0.06, 0.0)
			var x := -4.345 + signf(t) * minf(d * 0.22, 0.030) * (1.0 - 0.8 * smoothstep(0.75, 1.0, d))
			rows.append(PackedVector3Array([Vector3(x, y, w - 0.042), Vector3(x + 0.004, y, w), Vector3(x, y, w + 0.042)]))
		k.sheet("le.#4a2c18", rows, false, 1.0, true)
		k.tube("iron", Cd.bend(PackedVector3Array([Vector3(-4.345, 1.105, w - 0.03), Vector3(-4.345, 1.045, w - 0.03), Vector3(-4.345, 1.045, w + 0.03), Vector3(-4.345, 1.105, w + 0.03)]), 0.02, 3), 0.006, 6)
	z.thing({"id": "tower.shoes", "p": Vector3(-4.1, 0.5, 0.4), "kind": "look", "reach": 2.8})


# ------------------------------------------------------------------ its stairs
static func _steps(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "tower.steps")
	var P: PackedVector2Array = r["poly"]
	const H := 9.0
	const X0 := 5.6
	const X1 := 12.4
	const N := -6.4
	const HEAD := 12.4            # over the landing it is higher
	k.flat("flag", P, 0.0)
	k.sol_floor(P, 0.0)
	for j in 4:
		var a := P[j]
		var b := P[(j + 1) % 4]
		var ops: Array = Rooms.doors(r, a, b, {"door": {"h": Old.door({"sill": "flag.n"})}})
		var lit: Array = []
		if j == 0:
			ops = [Old.door({"s": 9.0 - X0, "y": 3.3, "w": 2.6, "h": 3.0, "deep": 0.60, "door": true, "open": true})]
		if j == 1:      # two slits that go up with the stair
			lit = [Old.slot(3.2, 7.05, 0.42, 1.55, 0.34, 0.30), Old.slot(6.9, 4.85, 0.42, 1.55, 0.34, 0.30)]
			ops.append_array(lit)
		if j == 2:
			ops.append(Old.lamp(5.4, 1.55))
		var fr: Transform3D = Old.wall(z, a, b, r["c"], H, ops, {"seed": 721 + j, "lid": 12.9, "old": 2.35, "e": 1.6, "reach": 9.0, "col": TALLOW, "lamps": Sets.EVE.merged({"by": 0.22}, true)})
		for op: Dictionary in lit:
			Old.embrasure(z, fr, op, 0.55, [DAY, 2.4, 12.0, 1.2])
	# down from the garden: broad and low, for eight and what they carry
	Sets.flight(z, Vector3(9.0, 3.3, N), v2(0, 1), 2.6, 3.3, 9.0, {"key": STONE, "nose": "cu.#8b8475", "open": true, "soffit": LIME})
	for s: float in [-1.0, 1.0]:      # a rope on either hand, black with holding
		var pts := PackedVector3Array()
		for i in 25:
			var t := i / 24.0
			pts.append(Vector3(9.0 + s * 1.24, lerpf(3.3, 0.0, t) + 0.96 - 0.05 * absf(sin(t * PI * 4.0)), N + 9.0 * t))
		k.tube("rope", pts, 0.019, 7, true)
		for i in 5:
			var t := i / 4.0
			var x := 9.0 + s * 1.24
			k.tube("iron", PackedVector3Array([Vector3(x, lerpf(3.3, 0.0, t) - 0.12, N + 9.0 * t), Vector3(x, lerpf(3.3, 0.0, t) + 0.98, N + 9.0 * t)]), 0.015, 7, true)
		k.sol_hull(PackedVector3Array([Vector3(9.0 + s * 1.22, 3.3, N), Vector3(9.0 + s * 1.30, 3.3, N), Vector3(9.0 + s * 1.22, 4.3, N), Vector3(9.0 + s * 1.30, 4.3, N), Vector3(9.0 + s * 1.22, 0.0, N + 9.0), Vector3(9.0 + s * 1.30, 0.0, N + 9.0),
			Vector3(9.0 + s * 1.22, 1.0, N + 9.0), Vector3(9.0 + s * 1.30, 1.0, N + 9.0)]))
	z.thing({"id": "tower.stairs", "p": Vector3(9.0, 1.4, -0.6), "kind": "look", "reach": 3.0})
	# and up to the organ: along the east wall, a landing, over the door
	Sets.flight(z, Vector3(11.80, LAND, -5.2), v2(0, 1), 1.1, LAND, 10.3, {"key": STONE, "nose": "cu.#8b8475", "open": true, "soffit": LIME, "rail": "iron", "sides": [1.0]})
	k.bx(STONE, 10.98, LAND - 0.24, N, X1, LAND, -5.2, 0.012, "n")
	k.sol_box(10.98, LAND - 0.3, N, X1, LAND, -5.2)
	k.sol_box(10.94, LAND, -5.24, 11.24, LAND + 1.0, -5.16)
	k.tube("iron", PackedVector3Array([Vector3(11.0, LAND + 0.92, -5.24), Vector3(11.25, LAND + 0.92, -5.24)]), 0.024, 8, true)
	Sets.flight(z, Vector3(6.30, F1, -5.82), v2(1, 0), 1.1, F1 - LAND, 4.68, {"key": STONE, "nose": "cu.#8b8475", "open": true, "soffit": LIME, "rail": "iron", "sides": [1.0]})
	# the ceiling, and the way through it
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(X0, N, 9.0, 6.4), [Cd.rect2(6.30, N - 0.1, 9.1, -5.25)]):
		k.flat(LIME, q, H, false)
	k.quad(LIME, Vector3(9.0, H, -5.25), Vector3(6.30, H, -5.25), Vector3(6.30, F1, -5.25), Vector3(9.0, F1, -5.25), Vector3(0, 0, -1))
	k.quad(LIME, Vector3(6.30, H, -5.25), Vector3(6.30, H, N), Vector3(6.30, F1, N), Vector3(6.30, F1, -5.25), Vector3(1, 0, 0))
	k.quad(LIME, Vector3(9.0, H, 6.4), Vector3(9.0, H, -5.25), Vector3(9.0, HEAD, -5.25), Vector3(9.0, HEAD, 6.4), Vector3(1, 0, 0))
	k.quad(LIME, Vector3(X1, H, 6.4), Vector3(9.0, H, 6.4), Vector3(9.0, HEAD, 6.4), Vector3(X1, HEAD, 6.4), Vector3(0, 0, -1))
	k.quad(LIME, Vector3(9.0, F1, N), Vector3(X1, F1, N), Vector3(X1, HEAD, N), Vector3(9.0, HEAD, N), Vector3(0, 0, 1))
	k.quad(LIME, Vector3(6.30, H, N), Vector3(X1, H, N), Vector3(X1, F1, N), Vector3(6.30, F1, N), Vector3(0, 0, 1))
	k.quad(LIME, Vector3(X1, H, N), Vector3(X1, H, 6.4), Vector3(X1, HEAD, 6.4), Vector3(X1, HEAD, N), Vector3(-1, 0, 0))
	k.flat(LIME, Cd.rect2(9.0, N, X1, 6.4), HEAD, false)
	k.sol_box(X1, H, N, X1 + 0.3, HEAD, 6.4)
	k.sol_box(6.3, H, N - 0.4, X1 + 0.3, HEAD, N)
	Rooms.shade_top(z, Cd.rect2(8.4, N, X1, 6.4), HEAD + 0.5)
	z.probe(Vector3(9.0, 4.6, 0.0), Vector3(7.2, 10.0, 13.2), {"box": true, "interior": true, "off": Vector3(-1.6, -1.6, 2.4), "ambc": Color(0.70, 0.72, 0.72), "ambe": 0.10})


# ------------------------------------------------------------------ the Water Organ
static func _pane(s: float) -> Dictionary:
	return {"s": s, "y": F1 + float(PANE[0]), "w": PANE[1], "h": PANE[2], "head": "persian", "n": 9, "orders": [], "rev": LIME, "deep": 0.30, "fill": "thin.s", "fill_d": 0.295, "pic": false}


static func _organ(z: Node3D) -> void:
	var k: Cd = z.k
	const X := 9.0
	const N := 6.4
	var well := Cd.rect2(6.30, -N, X, -5.25)
	var P := Cd.rect2(-X, -N, X, N)
	for q: PackedVector2Array in Rooms.cut(P, [well]):
		k.flat("flag", q, F1)
		k.sol_floor(q, F1, 0.9)
	# the walls: the thin stones on three sides; on the fourth the stairs lie behind it
	for q: Array in [[v2(-X, -N), v2(X, -N), NWIN], [v2(X, N), v2(-X, N), NWIN], [v2(-X, N), v2(-X, -N), WWIN], [v2(X, -N), v2(X, N), []]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, Vector2.ZERO, 0.0)
		var ops: Array = []
		var holes: Array = []
		for x: float in q[2]:
			var op := _pane(L * 0.5 + x)
			ops.append(op)
			holes.append(Cd.hole(op))
		if (q[2] as Array).is_empty():      # (where one comes up)
			holes.append(PackedVector2Array([v2(0.0, F1 - 1.0), v2(1.15, F1 - 1.0), v2(1.15, 12.4), v2(0.0, 12.4)]))
		k.push(fr)
		k.skin(MADDER, 0.0, L, F1, TOP1, holes)
		for op: Dictionary in ops:
			k.opening(op)
		k.sol_box(0.0 if not (q[2] as Array).is_empty() else 1.2, F1, -0.5, L, TOP1, 0.0)
		k.pop()
		Rooms._shade(z, L, TOP1 + 0.4, fr, ops)
	k.flat(LIME, P, TOP1, false)
	Rooms.shade_top(z, P, TOP1 + 0.6)
	# what carries the water: two rows of three arches on old columns
	for x: float in [-3.0, 3.0]:
		for w: float in [-2.05, 2.05]:
			k.put(Old.column(k, 3.6, "serp", 0.42), Transform3D(Basis.IDENTITY, Vector3(x, F1, w)))
			k.sol_box(x - 0.56, F1, w - 0.56, x + 0.56, F1 + 3.6, w + 0.56)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
		Sets.arcade(k, [-N, -2.05, 2.05, N], F1 + 3.6, TOP1, {"t": 0.80, "head": "round", "key": LIME, "gap": 0.5})
		k.pop()
	_pipes(z, k)
	_tank(z, k)
	_wheels(z, k)
	_desk(z, k)
	k.parapet("wal.o", "ja.k", PackedVector3Array([Vector3(6.30, F1, -5.22), Vector3(X, F1, -5.22)]), 1.0, {"gold": "iron"})      # (its other sides are walls, and the stair's own head)
	# light: what the stone lets through; by night four lamps, and the storey shines over the wall like a lantern
	z.area(Vector3(-0.6, 13.3, -5.3), Vector3(0, 0, 1), 16.0, 4.4, Color(1.0, 0.90, 0.74), 0.120, 16.0, {"role": "day", "gi": 1.1, "fog": 0.15, "spec": 0.12, "name": "ThinN"})
	z.area(Vector3(-0.6, 13.3, 5.3), Vector3(0, 0, -1), 16.0, 4.4, Color(0.95, 0.91, 0.82), 0.075, 16.0, {"role": "day", "gi": 1.1, "fog": 0.15, "spec": 0.12, "name": "ThinS"})
	z.area(Vector3(-7.9, 13.3, 0.0), Vector3(1, 0, 0), 11.0, 4.4, Color(1.0, 0.89, 0.72), 0.100, 20.0, {"role": "day", "gi": 1.1, "fog": 0.15, "spec": 0.12, "name": "ThinW"})
	for q: Array in [[-5.8, -3.4], [5.0, -1.6], [-5.8, 3.4], [4.8, 3.0]]:
		k.put(Stores._lantern(k), Transform3D(Basis.IDENTITY, Vector3(q[0], 13.1, q[1])))
		k.tube("iron", PackedVector3Array([Vector3(q[0], 13.1, q[1]), Vector3(q[0], TOP1, q[1])]), 0.005, 5)
		z.omni(Vector3(q[0], 12.8, q[1]), TALLOW, 1.0, 7.5, {"role": "eve", "by": 0.12, "spec": 0.4, "fog": 0.5, "size": 0.05})
	z.probe(Vector3(0.0, 13.0, 0.0), Vector3(18.4, 6.4, 13.2), {"box": true, "interior": true, "off": Vector3(-1.2, -1.2, 3.4), "ambc": Color(0.80, 0.78, 0.72), "ambe": 0.10})


## a pipe l metres long; r: how thick. It stands on the point of a cone; over the cone its front is pressed flat, and there is its mouth
static func _pipe(k: Cd, j: int, l: float, r: float) -> String:
	var nm := "organpipe_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	const FT := 0.34
	var h := r * 0.78                          # the mouth's height
	var cutz := r * 0.64                       # how flat
	var up := FT + 0.016 + h
	var rows: Array = []
	for q: Array in [[0.0, 0.018, 1.0], [FT * 0.55, 0.0, 1.0], [FT - 0.115, 0.0, 1.0], [FT - 0.055, 0.0, 0.5], [FT, r, 0.0], [up, r, 0.0], [up + r * 0.8, r, 0.34], [up + r * 1.6, r, 0.68], [up + r * 2.4, r, 1.0], [l, r, 1.0]]:
		var y: float = q[0]
		var ry := float(q[1]) if float(q[1]) > 0.0 else lerpf(0.018, r, y / FT)
		var zmax := lerpf(minf(cutz, ry), ry, float(q[2]))
		var row := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			row.append(Vector3(sin(a) * ry, y, minf(cos(a) * ry, zmax)))
		rows.append(row)
	p.sheet("pipe", rows, true, 1.0)
	for q: Vector2i in [Vector2i(2, 4), Vector2i(5, 8)]:      # its lips, gilt: a short leaf under the mouth and a long one over it
		var leaf: Array = []
		for i in range(q.x, q.y + 1):
			var row: PackedVector3Array = rows[i]
			var ry: float = row[10].z * -1.0
			var zmax: float = row[0].z
			var w := sqrt(maxf(ry * ry - zmax * zmax, 0.0)) * 0.97
			leaf.append(PackedVector3Array([Vector3(-w, row[0].y, zmax + 0.0014), Vector3(0.0, row[0].y, zmax + 0.0016), Vector3(w, row[0].y, zmax + 0.0014)]))
		p.sheet("gilt.2", leaf, false, 1.0, true)
	p.lathe("pipe", PackedVector2Array([v2(r, l), v2(r - 0.004, l + 0.002), v2(r - 0.006, l - 0.10)]), 14)
	p.lathe("void", PackedVector2Array([v2(0.0, l - 0.10), v2(r - 0.004, l - 0.10)]), 14)
	var w := sqrt(maxf(r * r - cutz * cutz, 0.0)) * 0.94
	p.quad("void", Vector3(-w, FT + 0.008, cutz + 0.0012), Vector3(w, FT + 0.008, cutz + 0.0012), Vector3(w, up - 0.004, cutz + 0.0012), Vector3(-w, up - 0.004, cutz + 0.0012), Vector3(0, 0, 1))
	return nm


## rank after rank all round the room, their tops one long wave
static func _pipes(z: Node3D, k: Cd) -> void:
	const Y := F1 + 0.62
	const IN := 0.52
	var lines := [
		PackedVector2Array([v2(4.60, -6.4 + IN), v2(-9.0 + IN, -6.4 + IN), v2(-9.0 + IN, 6.4 - IN), v2(6.30, 6.4 - IN)]),
		PackedVector2Array([v2(9.0 - IN, 3.30), v2(9.0 - IN, -4.55)])]
	var tot := 0.0
	for l: PackedVector2Array in lines:
		for i in l.size() - 1:
			tot += l[i].distance_to(l[i + 1])
	# sixteen makes
	const M := 16
	var lens: Array = []
	var rads: Array = []
	for j in M:
		var l := 1.28 * pow(5.15 / 1.28, float(j) / (M - 1))
		lens.append(l)
		rads.append(0.043 * pow(l / 1.28, 0.86))
	var puff := k.piece("organbreath", 60.0)
	puff.panel("breath", Vector3(-0.20, 0.0, 0.0), Vector3(0.20, 0.0, 0.0), Vector3(0.20, 1.1, 0.0), Vector3(-0.20, 1.1, 0.0), Vector3(0, 0, 1))
	var s := 0.0
	var n := 0
	for l: PackedVector2Array in lines:
		for i in l.size() - 1:
			var a := l[i]
			var b := l[i + 1]
			var L := a.distance_to(b)
			var d := (b - a) / L
			var into := v2(-d.y, d.x)
			if into.dot(-(a + b) * 0.5) < 0.0:
				into = -into
			var turn := Basis(Vector3.UP, atan2(into.x, into.y))
			# the chest they stand on
			var e0 := 0.0 if i == 0 else -0.42
			var e1 := L if i == l.size() - 2 else L + 0.42
			k.push(Transform3D(Basis(Vector3(into.y, 0, -into.x), Vector3.UP, Vector3(into.x, 0, into.y)), Vector3(a.x, F1, a.y)))
			var g := signf(Vector2(into.y, -into.x).dot(d))
			var x0 := minf(e0 * g, e1 * g)
			var x1 := maxf(e0 * g, e1 * g)
			k.bx("pipe", x0, 0.0, -0.40, x1, 0.56, 0.36, 0.010, "nb")      # (sheets of lead, folded into one another)
			k.bx("tarr", x0, 0.56, -0.44, x1, 0.62, 0.40, 0.010, "n")
			k.bx("tarr", x0, 0.0, -0.40, x1, 0.09, 0.385, 0.008, "nbt")
			k.sol_box(x0, 0.0, -0.5, x1, 2.4, 0.38)
			var m := int((x1 - x0) / 0.92)
			for q in m:
				k.bx("pipe", lerpf(x0, x1, (q + 0.5) / m) - 0.012, 0.09, 0.355, lerpf(x0, x1, (q + 0.5) / m) + 0.012, 0.56, 0.374, 0.006, "n")
			k.pop()
			var u := 0.10
			while u < L - 0.10:
				var t := (s + u) / tot
				var f := 0.5 - 0.5 * cos(TAU * t * 3.0) * (0.80 + 0.20 * cos(TAU * t)) + 0.07 * sin(TAU * t * 11.0)
				var j := clampi(roundi(f * (M - 1)), 0, M - 1)
				var r: float = rads[j]
				u += r + 0.016
				if u + r > L - 0.02:
					break
				var p := a + d * u
				var fr := Transform3D(turn, Vector3(p.x, Y, p.y))
				k.put(_pipe(k, j, lens[j], r), fr)
				if n % 3 == 1:
					k.put("organbreath", fr * Transform3D(Basis.IDENTITY, Vector3(0, 0.40, r)))
				n += 1
				u += r + 0.016
			s += L
	k.shadeless("organbreath")
	z.set_meta("pipes", n)
	z.thing({"id": "tower.pipes.organ", "p": Vector3(-7.9, 12.2, 0.0), "kind": "look", "reach": 3.4})
	z.hears("pipes", Vector3(-8.2, 12.6, 0.0), 66.0, {"here": true, "breath": true})      # (when the tank goes over they all breathe out together)
	z.thing({"id": "tower.stone", "p": Vector3(-1.5, 12.6, 5.6), "kind": "look", "reach": 3.4})


## the tank in the middle: it fills for a minute, goes over by itself and is empty in half of one. Nobody has to do anything
static func _tank(z: Node3D, k: Cd) -> void:
	const R := 1.08
	var y0 := F1 + 0.42
	k.prism("old.h", Cd.ring(24, 1.42), F1, y0, {"ch": 0.03, "bot": false})
	k.lathe("copp.k", PackedVector2Array([v2(R + 0.05, y0), v2(R + 0.05, y0 + 0.09), v2(R, y0 + 0.12), v2(R, y0 + 2.62), v2(R + 0.04, y0 + 2.66), v2(R + 0.04, y0 + 2.78), v2(R * 0.93, y0 + 2.98), v2(R * 0.70, y0 + 3.16), v2(R * 0.40, y0 + 3.27), v2(0.17, y0 + 3.31), v2(0.17, y0 + 3.31), v2(0.17, TOP1 + 0.02)]), 40)
	k.sol_cyl(Vector3(0, F1, 0), 1.42, 4.0)
	var rivet := k.piece("tankrivet", 24.0)
	rivet.lathe("bron.d", PackedVector2Array([v2(0.017, 0.0), v2(0.014, 0.008), v2(0.0, 0.011)]), 7)
	for y: float in [0.62, 1.30, 1.98]:
		k.lathe("bron.d", PackedVector2Array([v2(R, y0 + y - 0.055), v2(R + 0.014, y0 + y - 0.05), v2(R + 0.014, y0 + y + 0.05), v2(R, y0 + y + 0.055)]), 40)
		for i in 40:
			for e: float in [-0.026, 0.026]:
				var a := TAU * (i + (0.5 if e > 0.0 else 0.0)) / 40.0
				k.put("tankrivet", Transform3D(Basis(Quaternion(Vector3.UP, Vector3(cos(a), 0, sin(a)))), Vector3(cos(a) * (R + 0.013), y0 + y + e, sin(a) * (R + 0.013))))
	for q: Array in [[0.0, 0.30], [0.0, 0.24]]:
		k.lathe("bron", PackedVector2Array([v2(0.17, y0 + 3.36 + q[1]), v2(0.235, y0 + 3.37 + q[1]), v2(0.235, y0 + 3.41 + q[1]), v2(0.17, y0 + 3.42 + q[1])]), 24)
	# the siphon itself: up out of the lid, over, and down through the floor
	var w := Cd.bend(PackedVector3Array([Vector3(-0.52, y0 + 3.10, 0.52), Vector3(-0.52, y0 + 4.35, 0.52), Vector3(-1.18, y0 + 4.35, 1.18), Vector3(-1.18, F1 - 0.05, 1.18)]), 0.42, 8)
	k.tube("bron", w, 0.105, 16)
	for y: float in [F1 + 0.02, F1 + 1.9, y0 + 3.45]:
		var c := Vector3(-1.18, y, 1.18) if y < y0 + 3.4 else Vector3(-0.52, y, 0.52)
		k.lathe_at("bron", v2(c.x, c.z), PackedVector2Array([v2(0.105, y), v2(0.150, y + 0.004), v2(0.150, y + 0.036), v2(0.105, y + 0.040)]), 16)
	# its glass
	var g := v2(cos(-0.72), sin(-0.72)) * (R + 0.15)
	var gd := g.normalized()
	var gs := v2(-gd.y, gd.x)
	for s: float in [-1.0, 1.0]:
		var at := g + gs * 0.040 * s
		k.tube("bron", PackedVector3Array([Vector3(at.x, y0 + 0.2, at.y), Vector3(at.x, y0 + 2.62, at.y)]), 0.006, 6)
	k.push(Transform3D(Basis(Vector3(gs.x, 0, gs.y), Vector3.UP, Vector3(gs.x, 0, gs.y).cross(Vector3.UP)), Vector3(g.x, 0.0, g.y) - Vector3(gd.x, 0, gd.y) * 0.034))
	k.quad("noir", Vector3(-0.038, y0 + 0.24, 0), Vector3(0.038, y0 + 0.24, 0), Vector3(0.038, y0 + 2.60, 0), Vector3(-0.038, y0 + 2.60, 0), Vector3(0, 0, 1))
	k.quad("noir", Vector3(0.038, y0 + 0.24, 0), Vector3(-0.038, y0 + 0.24, 0), Vector3(-0.038, y0 + 2.60, 0), Vector3(0.038, y0 + 2.60, 0), Vector3(0, 0, -1))
	k.pop()
	for y: float in [0.16, 2.58]:
		k.lathe_at("bron", g, PackedVector2Array([v2(0.0, y0 + y), v2(0.052, y0 + y), v2(0.052, y0 + y + 0.10), v2(0.0, y0 + y + 0.10)]), 14)
		k.tube("bron", PackedVector3Array([Vector3(g.x, y0 + y + 0.05, g.y), Vector3(g.x * 0.86, y0 + y + 0.05, g.y * 0.86)]), 0.022, 8)
	var q := Cd.new()
	q.lathe("gz.#2f5f63", PackedVector2Array([v2(0.024, 0.0), v2(0.024, 2.30), v2(0.0, 2.30)]), 12)
	var col: Node3D = z.mover("TankLevel", q, Transform3D(Basis.IDENTITY, Vector3(g.x, y0 + 0.26, g.y)))
	for i in 9:      # (marks, on a strip of bronze behind it)
		k.tube("bron", PackedVector3Array([Vector3(g.x * 0.93, y0 + 0.36 + 0.26 * i, g.y * 0.93), Vector3(g.x * 0.93 - g.y * 0.05, y0 + 0.36 + 0.26 * i, g.y * 0.93 + g.x * 0.05)]), 0.004, 5)
	z.thing({"id": "tower.tank", "p": Vector3(g.x, F1 + 1.7, g.y), "kind": "look", "reach": 3.2})
	z.hears("rill", Vector3(0.0, F1 + 1.6, 0.0), 47.0, {"here": true, "pitch": 0.8})
	var st := {"t": 0.0, "was": 0.0}
	var m := z.mats.call("mat", "breath") as ShaderMaterial
	z.tick(func(dt: float) -> void:
		var c: Dictionary = st
		if z.host != null and (z.host.get("zones") as Dictionary).has("court") and ((z.host.get("zones") as Dictionary)["court"] as Node).has_meta("breath"):
			c = ((z.host.get("zones") as Dictionary)["court"] as Node).get_meta("breath")      # (it is one water: when the court's fountain stands, this tank is running out)
		else:
			st["t"] = float(st["t"]) + minf(dt, 0.05)
		var t: float = c["t"]
		var p := fposmod(t, Water.FILL + Water.BURST)
		col.scale = Vector3(1.0, p / Water.FILL if p < Water.FILL else maxf(0.02, 1.0 - (p - Water.FILL) / Water.BURST), 1.0) + Vector3(0, 0.02, 0)
		var go := Water.breath(t)
		m.set_shader_parameter("go", go)
		m.set_shader_parameter("t", maxf(0.0, p - Water.FILL))
		if go > 0.0 and float(st["was"]) <= 0.0 and z.host != null:
			z.host.call("sound", "breath", z.to_global(Vector3(0, F1 + 2.0, 0)), 0.0)
		st["was"] = go)


## eight wheels, sunwise from the north. What each does is not written on it; the stone in its hub is all one is told
const SAYS := {
	"crimson": ["Far below, the roaring stops.", "It takes a while. Then it begins again, far below."],
	"gold": ["Somewhere the lamps go out, one street after another.", "The lamps come back."],
	"saffron": ["The court's prayer wheels slow down. It will be some time before anybody dares to mention it.", "The wheels take up where they left off."],
	"green": ["In the first garden the channels grow still.", "In the first garden the channels begin to run."],
	"turquoise": ["Nothing. The Still Water has never shown whether anybody feeds it.", "Nothing."],
	"blue": ["The Dome loses its shadow, from the edges inward.", "The Dome has its shadow again."],
	"violet": ["The tank goes over, and nobody breathes.", "Something, everywhere, lets go its breath."]}


static func _wheels(z: Node3D, k: Cd) -> void:
	const R := 2.62
	var post := k.piece("valvepost", 60.0)
	post.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.19, 0.0), v2(0.19, 0.025), v2(0.085, 0.05), v2(0.060, 0.12), v2(0.055, 0.80), v2(0.075, 0.84), v2(0.095, 0.90), v2(0.095, 1.00), v2(0.060, 1.06), v2(0.0, 1.075)]), 18)
	for j in 8:
		var v: Dictionary = Water.VALVES[j]
		var id: String = v["id"]
		var a := TAU * j / 8.0
		var o := Vector3(sin(a), 0, -cos(a))
		var at := Vector3(o.x * R, F1, o.z * R)
		k.put("valvepost", Transform3D(Basis.IDENTITY, at))
		k.sol_cyl(at, 0.16, 1.1)
		var n := (o * cos(0.42) + Vector3.UP * sin(0.42)).normalized()
		var side := Vector3.UP.cross(n).normalized()
		var fr := Transform3D(Basis(side, n.cross(side), n), at + Vector3(0, 0.95, 0) + n * 0.075)
		k.push(fr)
		k.lathe_z("bron", Vector3(0, 0, -0.06), 0.034, 0.09, 12)
		k.pop()
		var q := Cd.new()
		q.put(q.wheel_part("bron", 6, 0.10), Transform3D(Basis.from_scale(Vector3(0.27, 0.27, 0.27)), Vector3(0, 0, 0.016)))
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.050)))
		q.lathe_z("bron", Vector3.ZERO, 0.040, 0.012, 14)
		q.pop()
		q.ball("gz." + str(HUE[id]), Vector3(0, 0, 0.062), 0.024, 12, 0.8)
		var w: Node3D = z.mover("Valve_" + id, q, fr)
		# where its water goes: a strip in the floor, under the pipes and away
		var e := v2(o.x, o.z)
		var side2 := v2(-e.y, e.x) * 0.030
		k.flat("bron", PackedVector2Array([e * 1.42 - side2, e * 1.42 + side2, e * (R - 0.18) + side2, e * (R - 0.18) - side2]), F1 + 0.004)
		if id == "white":      # (it goes to the kitchens, the baths and the household: it does not turn, and the hand is worn into it from trying)
			z.use(at + Vector3(0, 1.0, 0), "Turn the white wheel", func() -> bool:
				z.host.call("toast", "It does not turn. It is the only one for which they have a name down here, and the name is “ours”.")
				return true)
			continue
		var st := {"on": true, "busy": false}
		z.use(at + Vector3(0, 1.0, 0), "Turn the %s wheel" % id, func() -> bool:
			if st["busy"]:
				return true
			st["busy"] = true
			st["on"] = not st["on"]
			(z.host.get("flags") as Dictionary)["shut:" + id] = not st["on"]
			z.host.call("sound", "brass_turn", z.to_global(at + Vector3(0, 1, 0)), 0.0)
			var tw := w.create_tween()
			var way := -1.0 if st["on"] else 1.0
			tw.tween_method(func(u: float) -> void: w.transform = fr * Transform3D(Basis(Vector3.BACK, u), Vector3.ZERO), 0.0, way * TAU * 2.25, 2.6).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func() -> void:
				st["busy"] = false
				z.host.call("toast", (SAYS[id] as Array)[1 if st["on"] else 0]))
			return true)
	z.thing({"id": "tower.wheels", "p": Vector3(0.0, F1 + 1.0, R), "kind": "look", "reach": 2.0})


## the Keeper's own corner: a desk to stand at, a book, a stool nobody else sits on
static func _desk(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-6.3, F1, 2.9)))
	for x: float in [-0.42, 0.42]:
		for w: float in [-0.24, 0.24]:
			k.bx(WOOD, x - 0.028, 0.0, w - 0.028, x + 0.028, 0.98, w + 0.028, 0.006, "t")
	k.bx(WOOD, -0.44, 0.20, -0.26, 0.44, 0.235, 0.26, 0.006)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 1.02, 0)))
	k.bx(WOOD, -0.52, -0.03, -0.32, 0.52, 0.0, 0.32, 0.008)
	k.bx(WOOD, -0.52, 0.0, 0.29, 0.52, 0.03, 0.32, 0.006, "b")
	k.bx("hide", -0.30, 0.001, -0.20, 0.30, 0.012, 0.22, 0.003, "b")
	for s: float in [-1.0, 1.0]:      # a book kept for a very long time in one hand after another
		var rows: Array = []
		for i in 9:
			var t := i / 8.0
			rows.append(PackedVector3Array([Vector3(s * 0.285 * t, 0.014 + 0.050 * pow(sin(PI * clampf(0.06 + 0.94 * t, 0.0, 1.0)), 0.7) * (1.0 - 0.5 * t), -0.185), Vector3(s * 0.285 * t, 0.014 + 0.050 * pow(sin(PI * clampf(0.06 + 0.94 * t, 0.0, 1.0)), 0.7) * (1.0 - 0.5 * t), 0.205)]))
		k.sheet("page.xanadu" if z.mats.call("spec", "page.xanadu").size() > 0 else "pp.cm", rows, false, s)
	k.pop()
	k.lathe_at("gz.#2a2f33", v2(0.44, -0.20), PackedVector2Array([v2(0.0, 1.075), v2(0.034, 1.075), v2(0.036, 1.12), v2(0.022, 1.13), v2(0.0, 1.125)]), 12)
	k.sol_box(-0.5, 0, -0.3, 0.5, 1.05, 0.3)
	# below: slates, a kettle that is only for tea
	for i in 5:
		k.bx("cu.sl", -0.40 + 0.030 * i, 0.236, -0.20, -0.385 + 0.030 * i, 0.50, 0.18, 0.003)
	k.lathe_at("tin", v2(0.18, 0.0), PackedVector2Array([v2(0.0, 0.236), v2(0.10, 0.236), v2(0.115, 0.27), v2(0.105, 0.36), v2(0.055, 0.40), v2(0.02, 0.405), v2(0.015, 0.425), v2(0.0, 0.43)]), 18)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(-7.15, F1, 2.7)))
	for i in 3:
		var a := TAU * i / 3.0
		k.tube(WOOD, PackedVector3Array([Vector3(cos(a) * 0.20, 0.0, sin(a) * 0.20), Vector3(cos(a) * 0.10, 0.60, sin(a) * 0.10)]), 0.018, 8)
	k.lathe(WOOD, PackedVector2Array([v2(0.0, 0.595), v2(0.17, 0.595), v2(0.18, 0.62), v2(0.16, 0.635), v2(0.0, 0.628)]), 20)
	k.sol_cyl(Vector3.ZERO, 0.18, 0.62)
	k.pop()
	z.thing({"id": "tower.book", "p": Vector3(-6.3, F1 + 1.1, 2.9), "kind": "read"})


# ------------------------------------------------------------------ the basin
static func _basin(z: Node3D) -> void:
	var own: Cd = z.k
	var m: Cd = z.mirrored(LEVEL, FAR_BIT)
	const X := 9.0
	const W := 6.4
	const IN := 6.78                                             # the two small rooms begin here
	const DOOR := 22.05                                          # the doors' heads
	# all that stands over the water is drawn twice
	z.k = m
	var k: Cd = m
	var low := PackedVector2Array()
	for i in 9:
		var y := lerpf(F2 - 0.02, DOOR, i / 8.0)
		low.append(v2(egg(y), y))
	for q: Array in [[GAP, PI - GAP], [PI + GAP, TAU - GAP]]:
		k.lathe("egg.l", low, 60, q[0], q[1], true)      # (it has stood as high as the doors' heads, once: up to there the lime has a shade of its own)
	var high := PackedVector2Array()
	var end := LEVEL + B * sqrt(1.0 - pow(EYE / A, 2.0))
	for i in 31:
		var t := lerpf(asin((DOOR - LEVEL) / B), asin((end - LEVEL) / B), i / 30.0)
		high.append(v2(A * cos(t), LEVEL + B * sin(t)))
	k.lathe("egg", high, 120, 0.0, TAU, true)
	k.lathe(LIME, PackedVector2Array([v2(EYE, end), v2(EYE, end + COLLAR)]), 48, 0.0, TAU, true)
	k.lathe("bron", PackedVector2Array([v2(EYE + 0.02, end - 0.035), v2(EYE - 0.03, end - 0.03), v2(EYE - 0.03, end + 0.05), v2(EYE + 0.01, end + 0.06)]), 48, 0.0, TAU, true)
	# noon: a wire let into the lime from the ledge up to the eye. By how high on it the light stands the Keeper knows the day
	var wire := PackedVector3Array()
	for i in 40:
		var y := lerpf(F2, end - 0.05, i / 39.0)
		wire.append(Vector3(0.0, y, egg(y) - 0.004))
	k.tube("bron", wire, 0.0075, 5)
	# over the doors, twice round: the shadow of the dome of pleasure floated midway on the waves. In the water it stands on its head, and is no harder to read
	var hi := 0.46
	var R0 := egg(DOOR + 0.06) - 0.012
	var lean := (egg(DOOR + 0.06) - egg(DOOR + 0.06 + hi)) / hi
	var ids := ["shadow", "midway", "shadow", "midway"]
	var long := 0.0
	for id: String in ids:
		long += Cd.song_long(id, hi)
	k.song_along("ink.e", ids, hi, func(s: float) -> Array:
		var a := s / R0
		return [Vector3(cos(a) * R0, DOOR + 0.06, sin(a) * R0), Vector3(-cos(a) * lean, 1.0, -sin(a) * lean)],
		func(s: float) -> Vector3: return Vector3(-cos(s / R0), -lean, -sin(s / R0)), 0.3, (TAU * R0 - long) / ids.size(), 0.10)
	for y: float in [DOOR + 0.045, DOOR + 0.075 + hi]:      # (a wire of bronze over it and under)
		var hoop := PackedVector3Array()
		for i in 97:
			var a := TAU * i / 96.0
			hoop.append(Vector3(cos(a) * (egg(y) - 0.006), y, sin(a) * (egg(y) - 0.006)))
		k.tube("bron", hoop, 0.009, 5)
	# how high the water stands: it has left a white lip there
	k.lathe("sint", PackedVector2Array([v2(LIP + 0.056, LEVEL - 0.012), v2(LIP + 0.030, LEVEL + 0.012), v2(LIP + 0.026, LEVEL + 0.030), v2(LIP + 0.044, LEVEL + 0.055), v2(LIP + 0.040, LEVEL + 0.085), v2(LIP + 0.058, LEVEL + 0.110)]), 72, 0.0, TAU, true)
	# the ledge: dark, thin, and nothing under it to be seen
	var seg := 72
	for i in seg:
		var a0 := TAU * i / seg
		var a1 := TAU * (i + 1) / seg
		var p0 := Vector2.from_angle(a0)
		var p1 := Vector2.from_angle(a1)
		var ro := egg(F2) + 0.05
		k.flat("old.h", PackedVector2Array([p0 * LIP, p1 * LIP, p1 * ro, p0 * ro]), F2)
	k.lathe("old.h", PackedVector2Array([v2(LIP, F2 - 0.10), v2(LIP, F2)]), seg, 0.0, TAU, true)
	k.lathe("egg.l", PackedVector2Array([v2(LIP + 0.06, LEVEL - 0.02), v2(LIP + 0.06, F2 - 0.10)]), seg, 0.0, TAU, true)
	k.lathe("old.h", PackedVector2Array([v2(LIP, F2 - 0.10), v2(LIP + 0.08, F2 - 0.10)]), seg)
	# a rail at the height of a knee
	var ring := PackedVector3Array()
	for i in seg + 1:
		var a := TAU * i / seg
		ring.append(Vector3(cos(a) * (LIP + 0.09), F2 + 0.44, sin(a) * (LIP + 0.09)))
	k.tube("bron", ring, 0.013, 7)
	for i in 24:
		var a := TAU * (i + 0.5) / 24.0
		var p := Vector3(cos(a) * (LIP + 0.09), F2, sin(a) * (LIP + 0.09))
		k.tube("bron", PackedVector3Array([p, p + Vector3(0, 0.44, 0)]), 0.008, 6)
	# eight rods down to eight mouths under the water, each as deep as it was thought to matter
	for j in 8:
		var a := PI * 0.5 + (j + 0.5) * TAU / 16.0
		var p := Vector3(cos(a) * (LIP - 0.03), 0, sin(a) * (LIP - 0.03))
		k.tube("bron", PackedVector3Array([Vector3(p.x, LEVEL - 0.01, p.z), Vector3(p.x, F2 + 0.70, p.z)]), 0.011, 7, true)
		k.push(Transform3D(Basis(Vector3.UP, -a - PI * 0.5), Vector3(p.x, F2 + 0.74, p.z)))
		k.tube("bron", Cd.bend(PackedVector3Array([Vector3(-0.05, 0, 0), Vector3(-0.05, 0.10, 0), Vector3(0.05, 0.10, 0), Vector3(0.05, 0, 0), Vector3(-0.05, 0, 0)]), 0.03, 3), 0.008, 6)
		k.pop()
	# two flames, by the doors
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 5.72, F2, 1.55)
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, p))
		z.lamp_under(z.omni(p + Vector3(-s * 0.10, 0.24, 0), TALLOW, 1.15, 11.0, {"role": "eve", "by": 0.0, "spec": 0.5, "fog": 0.4, "flick": 0.25, "size": 0.02, "nogi": true, "name": "Ledge%d" % int(s + 1)}), LEVEL, FAR_BIT)
	# the doorways, through the thickness of it: they too are seen in the water
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var rows: Array = []
			for i in 9:
				var y := lerpf(F2, DOOR, i / 8.0)
				rows.append(PackedVector3Array([Vector3(s * egg(y) * cos(GAP), y, t * egg(y) * sin(GAP)), Vector3(s * IN, y, t * 1.12)]))
			k.sheet("egg.l", rows, false, -s * t)
		var arc := PackedVector2Array()
		for i in 9:
			var a := lerpf(-GAP, GAP, i / 8.0)
			arc.append(v2(s * egg(DOOR) * cos(a), egg(DOOR) * sin(a)))
		arc.append(v2(s * IN, 1.12))
		arc.append(v2(s * IN, -1.12))
		k.flat("egg.l", arc, DOOR, false)
	z.k = own
	k = own
	for s: float in [-1.0, 1.0]:
		k.flat("old.h", PackedVector2Array([v2(s * 6.05, -1.13), v2(s * 6.05, 1.13), v2(s * IN, 1.13), v2(s * IN, -1.13)]), F2 + 0.002)
		k.sol_floor(PackedVector2Array([v2(s * 6.05, -1.13), v2(s * 6.05, 1.13), v2(s * IN, 1.13), v2(s * IN, -1.13)]), F2, 0.4)
	# the water, and what closes it below
	var pool := Cd.ring(seg, LIP + 0.06)
	k.flat("wa.eye", pool, LEVEL)
	_adrift(z)
	# what one walks on, what one walks against
	for i in 24:
		var a0 := TAU * i / 24.0
		var a1 := TAU * (i + 1) / 24.0
		var p0 := Vector2.from_angle(a0)
		var p1 := Vector2.from_angle(a1)
		k.sol_floor(PackedVector2Array([p0 * LIP, p1 * LIP, p1 * 6.3, p0 * 6.3]), F2, 0.4)
		k.sol_hull(_wedge(p0, p1, LIP + 0.04, LIP + 0.14, F2, F2 + 1.0))
		var am := (a0 + a1) * 0.5
		if absf(sin(am)) > sin(GAP) + 0.02:
			k.sol_hull(_wedge(p0, p1, 6.02, 6.5, F2, F2 + 3.2))
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.sol_box(minf(s * 5.9, s * IN), F2, minf(t * 1.14, t * 1.9), maxf(s * 5.9, s * IN), F2 + 3.0, maxf(t * 1.14, t * 1.9))
	k.sol_floor(Cd.ring(12, LIP), LEVEL - 1.2)
	# light: the sky through the eye; the sun, a round of it, going about the wall
	var down := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, end + COLLAR, 0))
	z.lamp_under(z.area(Vector3(0, end - 0.1, 0), Vector3(0, -1, 0), 2.0, 2.0, DAY, 1.5, 24.0, {"role": "day", "gi": 1.3, "fog": 0.6, "spec": 0.4, "att": 1.0, "name": "Sky"}), LEVEL, FAR_BIT)
	z.lamp_under(z.area(Vector3(0, LEVEL + 0.12, 0), Vector3(0, 1, 0), 8.0, 8.0, DAY, 0.085, 15.0, {"role": "day", "gi": 0.6, "fog": 0.0, "spec": 0.0, "name": "OffTheWater"}), LEVEL, FAR_BIT)
	z.glass_sun("Eye", down, EYE * 2.0, EYE * 2.0, "gl_open", 115.0, Vector3(-6.1, LEVEL + 0.4, -6.1), Vector3(6.1, end + 0.4, 6.1), {"k": 0.0010, "round": true, "back": 2.0, "back_r": 13.0, "floor": F2, "mean": Color(1.0, 0.94, 0.84), "sat": 1.0})
	_under_sun(z)
	z.probe(Vector3(0.0, 23.6, 0.0), Vector3(12.6, 11.6, 12.6), {"box": false, "interior": true, "off": Vector3(0, -2.0, 0), "ambc": Color(0.84, 0.87, 0.90), "ambe": 0.20, "far": 16.0})
	z.thing({"id": "tower.basin", "p": Vector3(5.2, LEVEL, 0.0), "kind": "look", "reach": 3.2})
	z.thing({"id": "tower.noon", "p": Vector3(0.0, F2 + 1.5, 5.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "tower.rods", "p": Vector3(-4.9, F2 + 0.8, 1.0), "kind": "look", "reach": 2.8})
	_sides(z, k, X, W, IN)


## what one sees through the doors in the water: the dark, and at the end of each short passage a piece of lit lime
static func _drowned(z: Node3D) -> void:
	var k: Cd = z.k
	const RIM := A + 0.5
	for q: Array in [[0.166, PI - 0.166], [PI + 0.166, TAU - 0.166]]:
		k.lathe("void", PackedVector2Array([v2(RIM, LEVEL - 5.0), v2(RIM, LEVEL - 0.1)]), 32, q[0], q[1], true)
	var top := 2.0 * LEVEL - F2
	var foot := 2.0 * LEVEL - 22.05
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 6.80, foot - 0.06, 1.16)
		var b := Vector3(s * 6.80, foot - 0.06, -1.16)
		k.quad("egg", a, b, b + Vector3(0, top - foot + 0.12, 0), a + Vector3(0, top - foot + 0.12, 0), Vector3(-s, 0, 0))
		z.omni(Vector3(s * 5.7, (top + foot) * 0.5 - 0.3, 0.0), DAY, 0.42, 2.6, {"role": "day", "nogi": true, "spec": 0.0, "fog": 0.0, "name": "Drowned%d" % int(s + 1)})


## what the storks let fall: it lies on the water, and since the water does not stand quite still it goes about, once in a quarter of an hour. Nobody fishes it out
static func _adrift(z: Node3D) -> void:
	var a := Cd.new()
	a.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(2.35, 0.0, 0.6)))
	for t: float in [-1.0, 1.0]:      # a feather, belly down, its two ends off the water
		var rows: Array = []
		for i in 15:
			var u := i / 14.0
			var x := lerpf(-0.085, 0.150, u)
			var w := (0.030 if t > 0.0 else 0.019) * pow(sin(PI * clampf(u * 0.94 + 0.04, 0.0, 1.0)), 0.45)
			var y := 0.004 + 1.45 * (x - 0.03) * (x - 0.03)
			rows.append(PackedVector3Array([Vector3(x, y, 0.0), Vector3(x - 0.010, y + 0.0045, t * w * 0.55), Vector3(x - 0.026, y + 0.002, t * w)]))
		a.sheet("pt.#cdc8bb.m", rows, false, -t, true)
	var quill := PackedVector3Array()
	for i in 12:
		var x := lerpf(-0.150, 0.146, i / 11.0)
		quill.append(Vector3(x, 0.0055 + 1.45 * (x - 0.03) * (x - 0.03), 0.0))
	a.tube("pt.#8f8874.m", quill, [0.0022, 0.0022, 0.0021, 0.0020, 0.0018, 0.0016, 0.0014, 0.0012, 0.0010, 0.0008, 0.0006, 0.0004], 5)
	a.pop()
	for q: Array in [[1.72, 1.55, 0.4, 0.46], [1.86, 1.66, 1.5, 0.30], [1.60, 1.82, -0.3, 0.24], [-2.9, -1.9, 2.2, 0.38]]:      # and sticks that did not hold
		var d := Vector3(cos(float(q[2])), 0, sin(float(q[2]))) * float(q[3]) * 0.5
		var p := Vector3(q[0], 0.001, q[1])
		a.tube("willow", PackedVector3Array([p - d, p - d * 0.2 + Vector3(0.012, 0.004, 0.008), p + d]), 0.0052, 5)
	var n: Node3D = z.mover("Adrift", a, Transform3D(Basis.IDENTITY, Vector3(0, LEVEL + 0.002, 0)))
	var st := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		n.rotation.y = 0.0070 * float(st["t"]) + 0.05 * sin(float(st["t"]) * 0.031))


static func _wedge(p0: Vector2, p1: Vector2, r0: float, r1: float, y0: float, y1: float) -> PackedVector3Array:
	var h := PackedVector3Array()
	for y: float in [y0, y1]:
		for p: Vector2 in [p0, p1]:
			h.append(Vector3(p.x * r0, y, p.y * r0))
			h.append(Vector3(p.x * r1, y, p.y * r1))
	return h


## the sun's round once more for the world under the water: it goes where the other goes
static func _under_sun(z: Node3D) -> void:
	var g: Dictionary = z.glass[z.glass.size() - 1]
	var l: SpotLight3D = g["lamp"]
	var d := l.duplicate() as SpotLight3D
	d.name = "EyeUnder"
	d.light_cull_mask = 1 << FAR_BIT
	d.shadow_enabled = false
	d.light_volumetric_fog_energy = 0.0
	d.light_bake_mode = Light3D.BAKE_DISABLED
	d.spot_range = 13.5
	d.spot_attenuation = 0.0
	l.get_parent().add_child(d)
	z.tick(func(_dt: float) -> void:
		d.visible = l.visible and g["at"] != Vector3.ZERO
		if not d.visible:
			return
		# (a lamp of its own at the drowned eye, wide open: its cone is what falls through)
		var s: Vector3 = g["at"]
		var fr: Transform3D = g["fr"]
		var eye := Vector3(fr.origin.x, 2.0 * LEVEL - (fr.origin.y - COLLAR), fr.origin.z)
		var way := Vector3(-s.x, s.y, -s.z)
		const BACK := 26.0
		d.position = eye - way * BACK
		d.basis = Basis.looking_at(way, Vector3.RIGHT if absf(way.y) > 0.95 else Vector3.UP)
		d.spot_range = BACK + 13.0
		d.spot_angle = rad_to_deg(atan(EYE * 0.86 / BACK))
		d.spot_angle_attenuation = 0.05
		d.light_projector = null
		d.light_energy = l.light_energy
		d.light_color = l.light_color)


## east: where one comes up, and where it comes in. West: where it goes out, and the eight marks
static func _sides(z: Node3D, k: Cd, X: float, W: float, IN: float) -> void:
	const ZIN := 3.6              # the aqueduct's middle
	const ZTWO := 1.5             # the second channel, to the Chasm
	for s: float in [-1.0, 1.0]:
		var P := Cd.rect2(minf(s * IN, s * X), -W, maxf(s * IN, s * X), W)
		var holes: Array = []
		var runs: Array = [[ZIN, 0.46]] if s < 0.0 else [[ZIN, 0.46], [ZTWO, 0.40]]
		for q: Array in runs:
			holes.append(Cd.rect2(minf(s * IN, s * X) - 0.1, float(q[0]) - float(q[1]), maxf(s * IN, s * X) + 0.1, float(q[0]) + float(q[1])))
		if s > 0.0:
			holes.append(Cd.ring(24, WR, WIND))
		var parts: Array = [P]
		for h: PackedVector2Array in holes:
			var nx: Array = []
			for q: PackedVector2Array in parts:
				nx.append_array(Rooms.cut(q, [h]))
			parts = nx
		for q: PackedVector2Array in parts:
			k.flat("old.h", q, F2)
			k.sol_floor(q, F2, 0.5)
		for q: Array in runs:      # the channel, and over it something to walk on
			var c: float = q[0]
			var w: float = q[1]
			var a := minf(s * 5.0, s * (X + 0.6))
			var b := maxf(s * 5.0, s * (X + 0.6))
			for t: float in [-1.0, 1.0]:
				k.quad(STONE, Vector3(a, LEVEL - 0.30, c + t * w), Vector3(b, LEVEL - 0.30, c + t * w), Vector3(b, F2, c + t * w), Vector3(a, F2, c + t * w), Vector3(0, 0, -t))
			Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(X + 0.6, c), v2(IN, c), v2(5.0, c)]) if s > 0.0 and c > 2.0 else PackedVector2Array([v2(s * 5.0, c), v2(s * IN, c), v2(s * (X + 0.6), c)]), w * 2.0, LEVEL + 0.004)
			for i in 9:      # bars of bronze, a hand apart
				var x := s * (IN + 0.16 + 0.19 * i)
				k.bx("bron", x - 0.022, F2 - 0.045, c - w - 0.05, x + 0.022, F2 + 0.003, c + w + 0.05, 0.004, "b")
			k.sol_box(minf(s * (IN - 0.1), s * X), F2 - 0.1, c - w - 0.1, maxf(s * (IN - 0.1), s * X), F2, c + w + 0.1)
		# the walls: lime, a slit or two; on the inner one the door
		for e in 4:
			var a := P[e]
			var b := P[(e + 1) % 4]
			var fr := Cd.wall_frame(a, b, P[0].lerp(P[2], 0.5), 0.0)
			var L := a.distance_to(b)
			var ops: Array = []
			var hol: Array = []
			var inner: bool = (e == 3) if s > 0.0 else (e == 1)
			var outer: bool = (e == 1) if s > 0.0 else (e == 3)
			var lit: Array = []
			if inner:
				ops.append({"s": W, "w": 2.24, "h": 22.05 - F2, "head": "flat"})
				hol.append(PackedVector2Array([v2(W - 1.12, F2 - 0.02), v2(W + 1.12, F2 - 0.02), v2(W + 1.12, 22.05), v2(W - 1.12, 22.05)]))
			if outer:
				lit = [Old.slot(W + (-3.4 if s > 0.0 else 5.4), F2 + 1.25, 0.42, 1.55, 0.34, 0.30)]
				if s < 0.0:
					lit.append(Old.slot(W - 1.4, F2 + 1.25, 0.42, 1.55, 0.34, 0.30))
				ops.append_array(lit)
				for op: Dictionary in lit:
					hol.append(Cd.hole(op))
			k.push(fr)
			k.skin(LIME, 0.0, L, F2, CROWN, hol)
			if inner:
				k.sol_box(0.0, F2, -0.3, W - 1.12, CROWN, 0.0)
				k.sol_box(W + 1.12, F2, -0.3, L, CROWN, 0.0)
				k.mould(STONE, PackedVector2Array([v2(W - 1.12, F2), v2(W - 1.12, 22.05), v2(W + 1.12, 22.05), v2(W + 1.12, F2)]), Cd.prof_flat(0.0, 0.20, 0.05, 0.008), false)
			else:
				k.sol_box(0.0, F2, -0.4, L, CROWN, 0.0)
			k.pop()
			for op: Dictionary in lit:
				Old.embrasure(z, fr, op, 0.55, [DAY, 2.4, 3.1, 0.6])
			Rooms._shade(z, L, CROWN + 0.3, fr, lit)
		k.flat(LIME, P, CROWN, false)
		Rooms.shade_top(z, P, CROWN + 0.6)
		z.probe(Vector3(s * (IN + X) * 0.5, 20.9, 0.0), Vector3(2.6, 3.8, 13.2), {"box": true, "interior": true, "ambc": Color(0.80, 0.83, 0.86), "ambe": 0.14})
	# the winding stair: a drum of lime through the organ's room, its door to the west
	const C := WIND
	const N := 50
	var dth := deg_to_rad(23.4)
	k.helix(STONE, C, 0.09, WR, F1, -PI * 0.5 - N * dth, dth, (F2 - F1) / N, N, {"thick": 0.07})
	k.helix_head(STONE, C, 0.09, WR + 0.01, F2, -PI * 0.5, 0.80)
	k.lathe_at(STONE, C, PackedVector2Array([v2(0.095, F1), v2(0.095, F2 + 0.95), v2(0.0, F2 + 1.0)]), 12)
	var gap := deg_to_rad(36.0)
	const R0 := WR + 0.03
	const R1 := WR + 0.13
	for q: Array in [[WR + 0.03, true], [WR + 0.13, false]]:
		var r: float = q[0]
		k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0, C.y)))
		k.lathe(LIME, PackedVector2Array([v2(r, F1), v2(r, F1 + 2.35)]), 40, PI + gap, PI * 3.0 - gap, q[1])
		k.lathe(LIME, PackedVector2Array([v2(r, F1 + 2.35), v2(r, F2 if q[1] else TOP1)]), 48, 0.0, TAU, q[1])
		k.pop()
	for t: float in [-1.0, 1.0]:      # its door's two cheeks and its head
		var a := PI + t * gap
		var u := v2(cos(a), sin(a))
		k.quad(STONE, Vector3(C.x + u.x * R0, F1, C.y + u.y * R0), Vector3(C.x + u.x * R1, F1, C.y + u.y * R1), Vector3(C.x + u.x * R1, F1 + 2.35, C.y + u.y * R1), Vector3(C.x + u.x * R0, F1 + 2.35, C.y + u.y * R0), Vector3(u.y * t, 0, -u.x * t))
	var head := PackedVector2Array()
	for i in 7:
		head.append(C + Vector2.from_angle(PI + lerpf(-gap, gap, i / 6.0)) * R0)
	for i in 7:
		head.append(C + Vector2.from_angle(PI + lerpf(gap, -gap, i / 6.0)) * R1)
	k.flat(STONE, head, F1 + 2.35, false)
	for i in 16:      # what one leans on
		var a0 := PI + gap + (TAU - gap * 2.0) * i / 16.0
		var a1 := PI + gap + (TAU - gap * 2.0) * (i + 1) / 16.0
		var h := PackedVector3Array()
		for y: float in [F1, F2]:
			for a: float in [a0, a1]:
				for r: float in [WR + 0.02, WR + 0.16]:
					h.append(Vector3(C.x + cos(a) * r, y, C.y + sin(a) * r))
		k.sol_hull(h)
	for i in 3:      # (over the door the drum goes round)
		var h := PackedVector3Array()
		for a: float in [PI - gap + gap * 2.0 * i / 3.0, PI - gap + gap * 2.0 * (i + 1) / 3.0]:
			for y: float in [F1 + 2.35, F2]:
				for r: float in [WR + 0.02, WR + 0.16]:
					h.append(Vector3(C.x + cos(a) * r, y, C.y + sin(a) * r))
		k.sol_hull(h)
	k.sol_cyl(Vector3(C.x, F1, C.y), 0.09, F2 - F1 + 0.95)
	for y: float in [F1 + 2.2, F1 + 5.6]:
		z.omni(Vector3(C.x, y, C.y - 0.5), TALLOW, 0.5, 3.4, {"nogi": true, "spec": 0.2, "size": 0.03})
	# round the hole where it comes out: a rail but for the way north
	var rail := PackedVector3Array()
	for i in 25:
		var a := -PI * 0.5 + deg_to_rad(46.0) + (TAU - deg_to_rad(92.0)) * i / 24.0
		rail.append(Vector3(C.x + cos(a) * (WR + 0.05), F2 + 0.95, C.y + sin(a) * (WR + 0.05)))
	k.tube("iron", rail, 0.020, 8, true)
	for i in range(0, 25, 3):
		k.tube("iron", PackedVector3Array([rail[i] - Vector3(0, 0.95, 0), rail[i]]), 0.012, 6)
	for i in range(0, 24, 3):
		k.sol_hull(PackedVector3Array([rail[i], rail[i] - Vector3(0, 0.95, 0), rail[i + 3], rail[i + 3] - Vector3(0, 0.95, 0), rail[i] + (rail[i] - Vector3(C.x, rail[i].y, C.y)) * 0.05, rail[i + 3] + (rail[i + 3] - Vector3(C.x, rail[i].y, C.y)) * 0.05]))
	_marks(z, k)


## on the west wall: eight rods of bronze, on each a ring at the height at which its mouth lies in the basin, and beside them the water in a glass. When it falls they go
## dry one after the other, from the highest. It has been arranged in advance who is to do without first
static func _marks(z: Node3D, k: Cd) -> void:
	k.push(Cd.wall_frame(v2(-9.0, -6.4), v2(-9.0, 6.4), v2(0, 0), F2))      # (s runs from the south northward)
	var x0 := 9.0
	k.bx("basp", x0 - 0.16, 0.62, 0.0, x0 + 1.86, 2.12, 0.028, 0.006, "n")
	var order: Array = Water.VALVES.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["sill"] > b["sill"])
	for j in 8:
		var v: Dictionary = order[j]
		var x := x0 + 0.02 + 0.205 * j
		k.tube("bron", PackedVector3Array([Vector3(x, 0.70, 0.050), Vector3(x, 2.04, 0.050)]), 0.0055, 6, true)
		var y := 0.76 + 1.0 * float(v["sill"])
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3(x, y, 0.050)))
		k.lathe("bron", PackedVector2Array([v2(0.006, -0.012), v2(0.020, -0.010), v2(0.024, 0.0), v2(0.020, 0.010), v2(0.006, 0.012)]), 12)
		k.pop()
		k.ball("gz." + str(HUE[v["id"]]), Vector3(x, 2.05, 0.050), 0.0125, 10, 0.9)
	var g := x0 + 1.70
	k.lathe_at("glass", v2(g, 0.062), PackedVector2Array([v2(0.021, 0.70), v2(0.021, 2.04)]), 12)
	k.lathe_at("lq.#16343a", v2(g, 0.062), PackedVector2Array([v2(0.0, 0.70), v2(0.0155, 0.70), v2(0.0155, 1.86), v2(0.0, 1.865)]), 10)
	for y: float in [0.68, 2.02]:
		k.lathe_at("bron", v2(g, 0.062), PackedVector2Array([v2(0.0, y), v2(0.030, y), v2(0.030, y + 0.045), v2(0.0, y + 0.045)]), 12)
	k.pop()
	z.thing({"id": "tower.marks", "p": Vector3(-8.8, F2 + 1.5, -3.5), "kind": "read", "reach": 3.0})
