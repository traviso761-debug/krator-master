extends RefCounted
## The silver room behind the waiting rooms (PLAN.md section 7): a jewel case one can walk into. Midnight velvet goes up from the drawers on one side, over the vault and down to the
## drawers on the other, and on it hang the house's spoons, forty-two rows of a hundred and one, each turned a hair further than the one beside it: a shoal that turns as one looks.
## They are counted by their shine: a hoop of little flames runs along a rail in the vault's crown, there and back, and a glint goes over them with it.
## At the far end the vault stops short of the wall, and day comes down behind its edge, from where one does not see, on to a silver tray as large as a cart wheel; being hollow it shows
## the whole room, and whoever comes in by the door, upside down.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const House := preload("res://citadel/cd_house.gd")
const Works := preload("res://citadel/cd_temple_works.gd")
const VELVET := "vt.#0c132f"
const LIME := "lw.#a9aaa6"
const HALF := 8.5            # half the room's length (x) ...
const SIDE := 5.9            # ... and half its breadth (z)
const FRONT := 5.42          # how far from the middle the velvet stands
const FOOT := 1.02           # where it begins, over the drawers
const SPRING := 2.42         # where the vault begins ...
const RISE := 2.42           # ... and how high it goes from there
const OPEN := 6.75           # up to where (x) there is a vault; behind that the day comes down
const TOP := 7.85            # the glass over that slit
const SPOONS := [101, 21]    # so many along, so many rows, to a side
const SIZE := 1.42


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the vault's line from the drawers (0) to the crown (1): [z, y] on the side where z is positive, the way into the room, the way up along it
static var _line: Array = []
static func run(t: float) -> Array:
	if _line.is_empty():
		var P := PackedVector2Array([v2(FRONT, FOOT)])
		for i in 65:
			var a := PI * 0.5 * i / 64.0
			P.append(v2(FRONT * cos(a), SPRING + RISE * sin(a)))
		var L := PackedFloat32Array([0.0])
		for i in range(1, P.size()):
			L.append(L[i - 1] + P[i].distance_to(P[i - 1]))
		_line = [P, L]
	var P: PackedVector2Array = _line[0]
	var L: PackedFloat32Array = _line[1]
	var s := clampf(t, 0.0, 1.0) * L[L.size() - 1]
	var i := clampi(L.bsearch(s) - 1, 0, P.size() - 2)
	var up := (P[i + 1] - P[i]).normalized()
	return [P[i].lerp(P[i + 1], (s - L[i]) / maxf(L[i + 1] - L[i], 1e-6)), v2(-up.y, up.x), up]


static func long() -> float:
	run(0.0)
	return (_line[1] as PackedFloat32Array)[-1]


static func draw(z: Node3D, k: Cd, door: Dictionary) -> void:
	var v := Rooms.dress(z, "waiting.silver", {"floor": {"key": "sil.f", "border": [[0.60, "sil.f"], [0.030, "silv.d"]], "wells": [], "dots": [1.34, ["noir"]]}, "bands": [[0.0, 0.14, "wal"], [0.14, 99.0, LIME]], "door": door})
	Rooms.shade_top(z, v["poly"], TOP + 0.3)
	spoon(k)
	var o := Rooms.p3(v, 0.0, 0.0, 0.0)
	k.push(Transform3D(Basis.IDENTITY, o))
	_vault(k)
	_slit(k)
	for e: float in [1.0, -1.0]:
		_side(k, e)
	_table(z, k, o)
	_ends(z, k, o)
	k.pop()
	_lamps(z, k, o)
	z.probe(o + Vector3(0, 2.5, 0), Vector3(17.2, 5.6, 12.0), {"box": true, "interior": true})
	z.thing({"id": "waiting.spoons", "p": o + Vector3(-1.5, 2.2, -5.3), "kind": "look", "reach": 4.0})
	z.thing({"id": "waiting.tray", "p": o + Vector3(HALF - 0.1, 2.45, 0.0), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the case
static func _vault(k: Cd) -> void:
	var rows: Array = []
	for e: float in [1.0, -1.0]:
		for i in 33:
			if e < 0.0 and i == 0:
				continue
			var q: Array = run((i / 32.0) if e > 0.0 else (1.0 - i / 32.0))
			var row := PackedVector3Array()
			for j in 13:
				row.append(Vector3(lerpf(-HALF + 0.02, OPEN, j / 12.0), (q[0] as Vector2).y, e * (q[0] as Vector2).x))
			rows.append(row)
	k.sheet(VELVET, rows, false, -1.0)
	# where it ends, at either end: an arch of walnut with a line of silver
	for q: Array in [[-HALF + 0.02, -HALF + 0.14, 0.13], [OPEN - 0.02, OPEN + 0.10, 0.17]]:
		var inner := PackedVector3Array()
		var outer := PackedVector3Array()
		for e: float in [1.0, -1.0]:
			for i in 33:
				if e < 0.0 and i == 0:
					continue
				var w: Array = run((i / 32.0) if e > 0.0 else (1.0 - i / 32.0))
				var a: Vector2 = w[0]
				var n: Vector2 = w[1]
				inner.append(Vector3(0.0, a.y + n.y * float(q[2]), e * (a.x + n.x * float(q[2]))))
				outer.append(Vector3(0.0, a.y - n.y * 0.02, e * (a.x - n.x * 0.02)))
		var x0 := Vector3(q[0], 0, 0)
		var x1 := Vector3(q[1], 0, 0)
		for i in inner.size() - 1:
			var mid := (inner[i] + inner[i + 1]) * 0.5
			var into := (mid - (outer[i] + outer[i + 1]) * 0.5).normalized()
			k.quad("wal", outer[i] + x0, inner[i] + x0, inner[i + 1] + x0, outer[i + 1] + x0, Vector3.LEFT)
			k.quad("wal", outer[i] + x1, inner[i] + x1, inner[i + 1] + x1, outer[i + 1] + x1, Vector3.RIGHT)
			k.quad("wal", inner[i] + x0, inner[i] + x1, inner[i + 1] + x1, inner[i + 1] + x0, into)
		for x: float in [float(q[0]) - 0.004, float(q[1]) + 0.004]:
			var line := PackedVector3Array()
			for i in inner.size():
				line.append(inner[i].lerp(outer[i], 0.22) + Vector3(x, 0, 0))
			k.tube("silv", line, 0.007, 6)
	# along the crown a beam, and under it the rail
	# (it is black, and so is the rail: the lamp hangs an arm's length below it, and everything pale up there would be one burning line)
	k.bx("blkw", -HALF + 0.14, SPRING + RISE - 0.11, -0.13, OPEN - 0.02, SPRING + RISE + 0.02, 0.13, 0.010, "t")
	for s: float in [-1.0, 1.0]:
		k.bx("silv.d", -HALF + 0.14, SPRING + RISE - 0.112, s * 0.112 - 0.004, OPEN - 0.02, SPRING + RISE - 0.104, s * 0.112 + 0.004, 0.0, "t")
	k.bx("bron.d", -HALF + 0.20, SPRING + RISE - 0.175, -0.006, OPEN - 0.08, SPRING + RISE - 0.11, 0.006, 0.002, "t")
	k.bx("bron.d", -HALF + 0.20, SPRING + RISE - 0.182, -0.022, OPEN - 0.08, SPRING + RISE - 0.174, 0.022, 0.002)
	# the cord that draws the lamp: over a wheel at either end, and at the door's end down to a drum on the wall
	for x: float in [-HALF + 0.30, OPEN - 0.20]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, SPRING + RISE - 0.26, 0.0)))
		k.lathe("brass", PackedVector2Array([v2(0.0, -0.012), v2(0.060, -0.012), v2(0.060, -0.007), v2(0.050, 0.0), v2(0.060, 0.007), v2(0.060, 0.012), v2(0.0, 0.012)]), 20)
		k.pop()
		k.bx("brass", x - 0.012, SPRING + RISE - 0.27, -0.020, x + 0.012, SPRING + RISE - 0.17, -0.014, 0.0)
		k.bx("brass", x - 0.012, SPRING + RISE - 0.27, 0.014, x + 0.012, SPRING + RISE - 0.17, 0.020, 0.0)
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(-HALF + 0.30, SPRING + RISE - 0.26 + s * 0.050, 0), Vector3(OPEN - 0.20, SPRING + RISE - 0.26 + s * 0.050, 0)]), 0.0035, 5)
	k.tube("rope", PackedVector3Array([Vector3(-HALF + 0.25, SPRING + RISE - 0.27, 0.0), Vector3(-HALF + 0.19, 3.2, 0.72), Vector3(-HALF + 0.12, 1.32, 1.06)]), 0.0035, 5)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-HALF + 0.004, 1.26, 1.10)))      # (the drum, and its crank)
	k.bx("wal", -0.13, -0.16, 0.0, 0.13, 0.16, 0.025, 0.006, "n")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.025)))
	k.lathe("oak", PackedVector2Array([v2(0.055, 0.0), v2(0.050, 0.010), v2(0.042, 0.02), v2(0.042, 0.085), v2(0.050, 0.095), v2(0.055, 0.105), v2(0.0, 0.105)]), 20)
	for i in 7:
		k.lathe("rope", PackedVector2Array([v2(0.042, 0.022 + 0.008 * i), v2(0.0465, 0.026 + 0.008 * i), v2(0.042, 0.030 + 0.008 * i)]), 16)
	k.pop()
	k.tube("brass", PackedVector3Array([Vector3(0, 0, 0.13), Vector3(0, 0, 0.150), Vector3(0.10, 0.05, 0.150), Vector3(0.10, 0.05, 0.225)]), 0.007, 8, true)
	k.pop()


## where the day comes down: from the vault's edge to the end wall, white, and at the top glass
static func _slit(k: Cd) -> void:
	var y0 := SPRING + 0.2
	for e: float in [-1.0, 1.0]:      # (over the walls that the room has already)
		k.quad(LIME, Vector3(OPEN, 5.0, e * SIDE), Vector3(HALF, 5.0, e * SIDE), Vector3(HALF, TOP, e * SIDE), Vector3(OPEN, TOP, e * SIDE), Vector3(0, 0, -e))
	k.quad(LIME, Vector3(HALF, 5.0, -SIDE), Vector3(HALF, 5.0, SIDE), Vector3(HALF, TOP, SIDE), Vector3(HALF, TOP, -SIDE), Vector3.LEFT)
	# the vault's back, seen from below its edge
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(OPEN + 0.09, 0.0, 0.0)))
	var over := PackedVector2Array([v2(-SIDE, TOP), v2(-SIDE, y0)])
	for e: float in [1.0, -1.0]:
		for i in 25:
			if e < 0.0 and i == 0:
				continue
			var q: Vector2 = run(lerpf(0.10, 1.0, i / 24.0) if e > 0.0 else lerpf(1.0, 0.10, i / 24.0))[0]
			over.append(v2(-e * q.x, q.y))
	over.append_array(PackedVector2Array([v2(SIDE, y0), v2(SIDE, TOP)]))
	over.reverse()
	k.plate(LIME, over, 0.0)
	k.pop()
	k.flat("gl.sky", Cd.rect2(OPEN + 0.1, -SIDE, HALF, SIDE), TOP - 0.02, false)
	for j in 9:
		var zz := -SIDE + 2.0 * SIDE * j / 8.0
		k.bx("iron", OPEN + 0.1, TOP - 0.07, zz - 0.02, HALF, TOP - 0.02, zz + 0.02, 0.0, "t")


# ------------------------------------------------------------------ what hangs on it
static func _side(k: Cd, e: float) -> void:
	# below, the drawers, and on them a gutter of silver with little flames
	for q in 10:
		k.put(Holds.shut(k, "drawers", {"w": 1.62, "d": 0.50, "h": 0.94, "of": "wal", "trim": "silv", "cols": 2, "rows": 4}), Transform3D(Basis(Vector3.UP, PI if e > 0.0 else 0.0), Vector3(-7.425 + 1.65 * q, 0.0, e * (SIDE - 0.26))))
	k.push(Transform3D(Basis(Vector3.UP, PI if e > 0.0 else 0.0), Vector3(0, 0, e * SIDE)))
	k.sol_box(-8.26, 0.0, 0.0, 8.26, 0.94, 0.52)
	k.pop()
	k.bx("wal", -HALF, 0.94, minf(e * (FRONT - 0.02), e * SIDE), HALF, FOOT, maxf(e * (FRONT - 0.02), e * SIDE), 0.0, "b")
	for q: Array in [[-0.055, -0.049, 0.022], [0.049, 0.055, 0.022], [-0.055, 0.055, 0.004]]:
		var a := e * (FRONT - 0.075) + float(q[0])
		k.bx("silv", -HALF + 0.3, 0.940, a, OPEN - 0.1, 0.940 + float(q[2]), a + float(q[1]) - float(q[0]), 0.0, "b")
	for j in 14:
		Parts.oil_cup(k, Vector3(-7.7 + 1.075 * j, 1.012, e * (FRONT - 0.075)), 0.62, "g.oil", "silv")
	var S := long()
	for row in SPOONS[1]:
		var w: Array = run((0.24 + (S - 0.50) * row / (int(SPOONS[1]) - 1.0)) / S)
		var a: Vector2 = w[0]
		var n := Vector3(0, (w[1] as Vector2).y, e * (w[1] as Vector2).x)
		var down := -Vector3(0, (w[2] as Vector2).y, e * (w[2] as Vector2).x)
		var B := Basis(down.cross(n), down, n)
		for q in SPOONS[0]:
			var turn := 1.02 * sin(q * 0.158 + 0.42 * row + (0.0 if e > 0.0 else 1.3)) * cos(row * 0.205 - q * 0.021) * e
			k.put("spoon", Transform3D((B * Basis(Vector3.BACK, turn)).scaled(Vector3.ONE * SIZE), Vector3(lerpf(-8.14, OPEN - 0.24, q / (int(SPOONS[0]) - 1.0)), a.y, e * a.x) + n * 0.020))


## a table spoon: its bowl's middle in the origin, its handle to +y, its hollow to +z. It rests with its shoulders on two hooks
static func spoon(k: Cd) -> void:
	if k.has_part("spoon"):
		return
	var p := k.piece("spoon", 26.0)
	var rows: Array = []
	for i in 5:      # the bowl
		var t := i / 4.0
		var row := PackedVector3Array()
		for j in 11:
			var a := TAU * j / 10.0
			row.append(Vector3(cos(a) * 0.0215 * t, sin(a) * 0.0290 * t * (1.0 - 0.10 * sin(a)), 0.0085 * (t * t - 1.0)))
		rows.append(row)
	p.sheet("silv", rows, true, -1.0)
	var back: Array = []
	for i in 6:      # the handle, broadest at its end
		var t: float = [0.0, 0.3, 0.6, 0.80, 0.94, 1.0][i]
		var w := lerpf(0.0042, 0.0030, t) + 0.0062 * smoothstep(0.62, 0.92, t) * (1.0 - 0.7 * smoothstep(0.94, 1.0, t))
		var y := 0.027 + 0.112 * t
		var zz := 0.010 * sin(PI * t) - 0.004 * t
		back.append(PackedVector3Array([Vector3(-w, y, zz - 0.001), Vector3(-w * 0.4, y, zz + 0.0022), Vector3(w * 0.4, y, zz + 0.0022), Vector3(w, y, zz - 0.001)]))
	p.sheet("silv", back, false, 1.0)
	for x: float in [-0.013, 0.013]:
		p.tube("brass", PackedVector3Array([Vector3(x, 0.036, -0.014), Vector3(x, 0.036, 0.004), Vector3(x, 0.031, 0.006)]), 0.0015, 4)


# ------------------------------------------------------------------ what is being done
static func _table(z: Node3D, k: Cd, o: Vector3) -> void:
	for x: float in [-2.8, 0.0, 2.8]:
		k.put(Works.table(k, 2.76, 1.04, "scrub"), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
		k.sol_box(x - 1.38, 0.0, -0.52, x + 1.38, 0.80, 0.52)
	for j in 6:
		k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.7 * j), Vector3([-2.05, 0.70, 3.40, -3.40, -0.65, 2.05][j], 0.0, -1.15 if j < 3 else 1.1)))
	# the one too many, on a cloth of its own
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(-3.75, 0.800, -0.05)))
	k.put(Parts.rug(k, "vt.#40101a", 0.42, 0.42), Transform3D(Basis.IDENTITY, Vector3(0, 0.002, 0)))
	k.put("spoon", Transform3D((Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.5)).scaled(Vector3.ONE * SIZE), Vector3(0, 0.026, 0)))
	k.pop()
	z.thing({"id": "waiting.spoon", "p": o + Vector3(-3.75, 0.82, -0.05), "kind": "look", "reach": 2.2})
	# whiting and rags, what is dull and what is bright
	k.put(Parts.folded(k, "felt.m", 1.30, 0.74, 1, 0.008), Transform3D(Basis(Vector3.UP, 0.03), Vector3(-1.25, 0.800, 0.0)))
	k.put(Parts.folded(k, "felt.m", 1.40, 0.72, 1, 0.008), Transform3D(Basis(Vector3.UP, -0.04), Vector3(2.45, 0.800, 0.02)))
	for q: Array in [["dull", -1.72, -0.18, 0.30], ["dull", -1.52, 0.10, 0.24], ["dull", -1.78, 0.17, 0.27], ["bright", -0.86, -0.12, 0.30], ["bright", -0.74, 0.18, 0.24], ["bright", 2.10, 0.20, 0.32], ["dull", 2.94, -0.16, 0.26], ["dull", 2.86, 0.22, 0.30]]:
		k.put(Parts.ewer(k, q[3], "silv" if q[0] == "bright" else "silv.d"), Transform3D(Basis(Vector3.UP, 9.0 * float(q[1])), Vector3(q[1], 0.808, q[2])))
	for q: Array in [[-0.10, 0.30, 0.20], [0.72, -0.28, 0.17], [1.72, -0.24, 0.20], [3.62, 0.05, 0.22]]:
		k.put(charger(k, q[2], "silv.d" if q[0] > 3.0 else "silv"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.802, q[1])))
		k.put(charger(k, q[2], "silv.d" if q[0] > 3.0 else "silv"), Transform3D(Basis(Vector3.UP, 0.4), Vector3(q[0] + 0.006, 0.814, q[1] - 0.004)))
	for q: Array in [[-1.18, -0.34], [0.18, 0.02], [2.56, -0.30]]:
		k.lathe_at("ja.w", v2(q[0], q[1]), PackedVector2Array([v2(0.0, 0.800), v2(0.045, 0.800), v2(0.062, 0.815), v2(0.078, 0.850), v2(0.074, 0.852), v2(0.060, 0.836), v2(0.0, 0.834)]), 20)
		k.lathe_at("lime.w", v2(q[0], q[1]), PackedVector2Array([v2(0.062, 0.838), v2(0.030, 0.848), v2(0.0, 0.852)]), 14)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for j in 9:
		k.put(rag(k, j % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(-1.05 + 0.60 * j + rng.randf_range(-0.12, 0.12), 0.801, rng.randf_range(-0.40, 0.40))))


## a rag, dropped: how 0-2; one of them is black with what came off
static func rag(k: Cd, how: int) -> String:
	var nm := "sil_rag_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	Parts.cloth(p, ["mu.#b9b1a0", "mu.#8f897c", "mu.#3d3b38"][how], 0.24, 0.20, 14, 12, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 0.24
		var y := (v - 0.5) * 0.20
		var h := 0.010 + 0.016 * sin(x * 46.0 + how * 2.0 + y * 20.0) * sin(y * 38.0 + how) + 0.012 * sin(x * 21.0 - y * 33.0 + how * 1.3)
		return Vector3(x * (0.86 + 0.10 * sin(y * 30.0 + how)), maxf(0.003, h), y * (0.90 + 0.12 * cos(x * 26.0))), true, true)
	return nm


## a silver plate, r across from its middle, its hollow up
static func charger(k: Cd, r: float, key: String) -> String:
	var nm := "charger_%s_%d" % [key, roundi(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(r * 0.62, 0.0), v2(r * 0.74, 0.012), v2(r * 0.985, 0.020), v2(r, 0.023), v2(r * 0.985, 0.026), v2(r * 0.95, 0.024), v2(r * 0.76, 0.016), v2(r * 0.66, 0.006), v2(r * 0.63, 0.005), v2(0.0, 0.004)]), 36)
	return nm


## a dish without any ornament, looking to +y; from the great one outwards it is bright on ever less of its breadth (0-3), and always on the side towards that one. e: on which side it hangs
static func phase(k: Cd, i: int, e: float) -> String:
	var nm := "sil_phase_%d_%d" % [i, int(e)]
	if k.has_part(nm):
		return nm
	const R := 0.285
	var p := k.piece(nm, 60.0)
	var c: float = [-0.62, -0.12, 0.40, 0.80][i]      # where the line is, as a part of half its breadth
	var bright: Array = []
	var dull: Array = []
	for j in 25:
		var a := lerpf(-PI * 0.5, PI * 0.5, j / 24.0)
		var h := R * sin(a)
		var w := maxf(R * cos(a), 0.0012)
		for q: Array in [[bright, c, 1.0], [dull, -1.0, c]]:
			var row := PackedVector3Array()
			for n in 9:
				var x := w * lerpf(q[1], q[2], n / 8.0) * e      # (its x runs to the north, where e is -1)
				var r := sqrt(x * x + h * h)
				row.append(Vector3(x, 0.014 + 0.030 * pow(r / R, 2.0), h))
			(q[0] as Array).append(row)
	p.sheet("silv.m", bright, false, -e)
	p.sheet("silv.k", dull, false, -e)
	p.lathe("silv", PackedVector2Array([v2(R - 0.012, 0.002), v2(R + 0.026, 0.040), v2(R + 0.034, 0.047), v2(R + 0.030, 0.054), v2(R + 0.018, 0.052), v2(R - 0.002, 0.043)]), 48)
	for a: float in [0.62, PI - 0.62, -PI * 0.5]:      # (three hooks)
		p.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
		p.bx("iron", R + 0.030, -0.018, -0.008, R + 0.042, 0.058, 0.008, 0.002)
		p.bx("iron", R + 0.008, 0.052, -0.008, R + 0.042, 0.060, 0.008, 0.002)
		p.pop()
	return nm


# ------------------------------------------------------------------ the two ends
static func _ends(z: Node3D, k: Cd, o: Vector3) -> void:
	# beside the door what is larger than a spoon: plates on edge, three shelves to a side
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-HALF, 0.0, 0.0)))      # (its x runs to the north; it looks into the room)
	for s: float in [-1.0, 1.0]:
		var a := 1.42 if s < 0.0 else 1.16
		k.sol_box(minf(s * a, s * 4.86), 0.0, 0.0, maxf(s * a, s * 4.86), 2.7, 0.36)
		for q: Array in [[0.14, 1.0], [0.92, 1.0], [1.66, 1.0], [2.34, 0.86]]:
			var far := lerpf(a, 4.86, q[1])
			k.bx("wal", minf(s * a, s * far), q[0], 0.0, maxf(s * a, s * far), float(q[0]) + 0.045, 0.34, 0.004, "n")
			k.bx("silv", minf(s * a, s * far), float(q[0]) + 0.075, 0.300, maxf(s * a, s * far), float(q[0]) + 0.083, 0.306, 0.0)
		for x: float in [a, 0.5 * (a + 4.86), 4.86]:
			k.bx("wal", s * x - 0.03, 0.0, 0.0, s * x + 0.03, 2.38 if x < 4.8 else 2.02, 0.34, 0.004, "n")
		for row in 3:
			var n: int = [5, 6, 7][row]
			var r: float = [0.32, 0.29, 0.25][row]
			for i in n:
				var x := lerpf(a + 0.36, 4.50, i / (n - 1.0))
				k.put(charger(k, r - 0.03 * (i % 2), "silv" if (i * 3 + row) % 7 != 3 else "silv.d"), Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.20), Vector3(s * x, [0.185, 0.965, 1.705][row] + r - 0.03 * (i % 2) - 0.004, 0.115)))
		for i in 5:
			k.put(Parts.ewer(k, 0.30 - 0.03 * (i % 2), "silv"), Transform3D(Basis(Vector3.UP, 1.1 * i), Vector3(s * lerpf(a + 0.3, 4.0, i / 4.0), 2.385, 0.17)))
	k.pop()
	# at the other end, in the day, the tray
	k.push(Transform3D(Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), Vector3(HALF - 0.05, 2.78, 0.0)).scaled_local(Vector3.ONE * 1.32))
	var prof := PackedVector2Array([v2(1.30, 0.06), v2(1.335, 0.13), v2(1.330, 0.20), v2(1.300, 0.225), v2(1.268, 0.212), v2(1.245, 0.196)])
	for i in 41:
		var r := 1.24 * (1.0 - i / 40.0)
		var y := 0.022 + 0.168 * pow(r / 1.24, 2.0)
		if i in [6, 13, 14, 27]:
			y += 0.004
		prof.append(v2(r, y))
	k.lathe("silv.m", prof, 96)
	for q: Array in [[1.248, 0.200], [1.05, 0.146], [0.83, 0.100], [0.40, 0.044]]:
		var line := PackedVector3Array()
		for i in 97:
			line.append(Vector3(cos(TAU * i / 96.0) * float(q[0]), q[1], sin(TAU * i / 96.0) * float(q[0])))
		k.tube("gilt", line, 0.006 if q[0] < 1.2 else 0.011, 6)
	k.pop()
	for a: float in [0.55, PI - 0.55, -PI * 0.5]:      # (the hooks that hold it)
		k.push(Transform3D(Basis(Vector3.LEFT, a), Vector3(HALF, 2.78, 0.0)))
		k.bx("iron", -0.40, -0.04, 1.69, -0.35, 0.04, 1.80, 0.004)
		k.bx("iron", -0.40, -0.04, 1.77, 0.0, 0.04, 1.80, 0.004)
		k.pop()
	# on either side of it four plain dishes, following the vault down, each rubbed up to a line and no farther: the giant as he is at eight hours of the day, and the tray is he when full
	for e: float in [-1.0, 1.0]:
		for i in 4:
			var t := deg_to_rad([50.0, 36.0, 22.5, 9.5][i])
			k.put(phase(k, i, e), Transform3D(Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), Vector3(HALF - 0.02, 2.30 + 1.80 * sin(t), e * 4.52 * cos(t))))
	z.thing({"id": "waiting.phases", "p": o + Vector3(HALF - 0.1, 2.75, -3.9), "kind": "look", "reach": 4.6})
	# (to the north of it stands the silver chest, cd_wares_text.gd HOLDS) and to the south the desk with the book
	var leaf: String = z.mats.call("like", "sil.leaf", "page.b", {"size": Vector2(0.24, 0.34), "written": 0.62})
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(HALF - 0.78, 0.0, 3.1)))
	k.put(House.desk(k, "sil_desk", "wal", House.book(k, "sil_book", 0.24, 0.34, v2(0.034, 0.020), [leaf, leaf], "le.#22304a")), Transform3D.IDENTITY)
	k.sol_box(-0.36, 0.0, -0.26, 0.36, 1.05, 0.26)
	k.pop()
	z.thing({"id": "waiting.silver", "p": o + Vector3(HALF - 0.78, 1.02, 3.1), "kind": "read"})


# ------------------------------------------------------------------ light
static func _lamps(z: Node3D, k: Cd, o: Vector3) -> void:
	for e: float in [1.0, -1.0]:      # from the gutters, up over the velvet
		z.area(o + Vector3(-0.8, 1.06, e * (FRONT - 0.16)), Vector3(0.0, 0.93, -e * 0.36), 14.6, 0.20, Color(1.0, 0.86, 0.66), 3.0, 6.5, {"raw": true, "gi": 1.4, "spec": 0.8, "fog": 0.0, "nogi": false})
	z.area(o + Vector3(0.5 * (OPEN + HALF), TOP - 0.06, 0.0), Vector3.DOWN, 1.4, 11.0, Color(0.90, 0.96, 1.0), 2.6, 11.0, {"role": "day", "shadow": true, "gi": 1.6, "spec": 0.0, "fog": 0.8, "name": "Slit"})
	z.omni(o + Vector3(7.7, 6.2, 0.0), Color(0.90, 0.96, 1.0), 0.7, 6.0, {"role": "day", "spec": 0.0, "nogi": true, "fog": 0.0})
	# the lamp that runs along the rail
	var up := Cd.new()
	for x: float in [-0.10, 0.10]:
		for s: float in [-1.0, 1.0]:
			up.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, -0.045, s * 0.015)))
			up.lathe("brass", PackedVector2Array([v2(0.0, -0.005), v2(0.030, -0.005), v2(0.030, 0.005), v2(0.0, 0.005)]), 16)
			up.pop()
	for s: float in [-1.0, 1.0]:
		up.bx("iron", -0.13, -0.16, s * 0.030 - 0.003, 0.13, -0.03, s * 0.030 + 0.003, 0.002)
	up.bx("iron", -0.13, -0.166, -0.033, 0.13, -0.158, 0.033, 0.002)
	up.put(Parts.hoop_lamp(up, 0.30, 10, 0.62, "silv", "g.oil"), Transform3D(Basis.IDENTITY, Vector3(0, -0.165, 0)))
	var y := SPRING + RISE - 0.13
	var mover: Node3D = z.mover("CountLamp", up, k.xf * Transform3D(Basis.IDENTITY, o + Vector3(0, y, 0)))
	var lamp: Light3D = z.omni(o + Vector3(0, y - 0.86, 0), Color(1.0, 0.84, 0.60), 2.6, 9.5, {"raw": true, "spec": 1.3, "nogi": true, "fog": 0.4, "size": 0.0, "name": "Count"})
	var at := [0.35, 1.0, 1.0]      # (where in its round, how fast, how fast it is to go)
	z.tick(func(dt: float) -> void:
		at[1] = move_toward(at[1], at[2], dt * 0.8)
		at[0] = fposmod(float(at[0]) + dt * float(at[1]) * TAU / 74.0, TAU)
		var x := -0.85 + 6.75 * sin(at[0])
		mover.position.x = o.x + x
		lamp.position.x = o.x + x)
	z.thing({"id": "waiting.lamp", "p": o + Vector3(-HALF + 0.12, 1.26, 1.10), "kind": "use", "act": func() -> void: at[2] = 0.0 if float(at[2]) > 0.5 else 1.0})
