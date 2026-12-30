extends RefCounted
## THE TWO SQUARES BESIDE THE ROAD (2026-12-29): two pieces of beaten earth between the houses on the shelf under the steps, of which there was nothing to be said until now. In the west
## the dyers have theirs: four vats in a whitewashed platform, a kettle, a rail of yarn, three ropes hung with what has been dyed, and the long pieces out on the ground under stones. In
## the east stands a plane tree with a bench round it, and tea is made there, and women from the terraces sit along the wall with what they have brought down. Between the road and the
## squares, and from the lanes to the road, people have laid stones where they walk (cd_town.gd PATHS). In the land's own axes, which are the world's.
## Off switch: KFxSwitch "cd_squares".
const Cd := preload("res://citadel/cd_kit.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const White := preload("res://citadel/cd_white.gd")
const Town := preload("res://citadel/cd_town.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")

# the dyers'
const ROPES := [-15.9, -18.2, -20.5]               # their x; they run along the road
const POLES := [-122.2, -128.4, -134.6, -140.8]    # ... from pole to pole (z)
const VATS := [-134.9, -136.8, -138.7, -140.6]     # red, blue, yellow, water
const VAT := -24.85
const VR := 0.74
const STAGE := Rect2(-26.5, -141.9, 3.3, 8.4)
const KETTLE := Vector2(-24.4, -144.0)
const POST := Vector2(-21.9, -143.4)               # where it is wrung out
# the tea
const TREE := Vector2(20.4, -141.0)
const ROUND := 2.35                                # the bench round it
const STALL := Vector2(31.3, -145.2)               # against this wall
const BEDS := [[25.0, -137.4, 2.55, "kl.hen"], [15.7, -138.4, -1.95, "kl.sadu"], [29.7, -138.6, 3.05, "kl.awayo"], [35.4, -139.4, 2.70, "kl.brown"]]      # [x, z, which way it is open, its rug]
const WARES := [-157.0, -159.2, -161.4, -163.6]    # the women's cloths (z), at MATS
const MATS := 24.9

## what has been dyed, and the colours it came out in: [colour, how wide, how long], rope by rope, from pole to pole; "" is a gap
const HUNG := [
	[["a5586a", 1.25, 2.95], ["a5586a", 1.25, 3.05], ["7a2a1c", 1.30, 3.10], ["7a2a1c", 1.30, 2.80],
		["cfc8b8", 1.60, 2.60], ["", 0.5, 0], ["7fa0bd", 1.20, 3.00], ["2c4f8a", 1.25, 3.10], ["", 0.4, 0],
		["b5661a", 1.30, 2.85], ["b8902a", 1.30, 3.00], ["b8902a", 1.30, 2.70], ["4c3524", 1.10, 2.40]],
	[["2f5a34", 1.30, 3.00], ["1c7077", 1.25, 2.90], ["1c7077", 1.25, 3.05], ["", 0.9, 0],
		["6e1030", 1.40, 3.10], ["6e1030", 1.40, 2.90], ["4b1530", 1.20, 2.50], ["", 0.7, 0],
		["cfc8b8", 1.30, 2.70], ["2c4f8a", 1.30, 3.05], ["10204e", 1.30, 3.10], ["10204e", 1.20, 2.70]],
	[["b8902a", 1.25, 2.80], ["2f5a34", 1.30, 3.00], ["", 1.6, 0], ["a5586a", 1.20, 2.60],
		["4a2560", 1.35, 3.05], ["4a2560", 1.35, 2.90], ["7a2a1c", 1.25, 2.90], ["", 1.0, 0],
		["1c7077", 1.25, 2.80], ["cfc8b8", 1.45, 2.90], ["b5661a", 1.25, 3.00]]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func g(x: float, z: float) -> float:
	return Ground.town(x, z)


## how high the platform is, and the tree's bench
static func stage() -> float:
	return g(STAGE.end.x, STAGE.end.y) + 0.40


static func bench_y() -> float:
	return g(TREE.x, TREE.y) + 0.45


static func draw(z: Node3D, k: Cd) -> void:
	if not KFxSwitch.on("cd_squares"):
		return
	_stones(k)
	_dyers(z, k)
	_tea(z, k)
	_wares(z, k)


# ------------------------------------------------------------------ stones where people walk
static func _stones(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5512
	for j in Town.PATHS.size():
		var l := PackedVector2Array()
		for q: Vector3 in Cd.bend(Cd.lay3(Town.path_line(j), 0.0), 2.4, 5):
			l.append(v2(q.x, q.z))
		var w: float = Town.PATHS[j][1]
		var many := maxi(3, roundi(w * 2.0 / 0.68))
		var prev: Array = []
		var on := 0.0
		var s := 0.0
		for i in l.size() - 1:
			var long := l[i].distance_to(l[i + 1])
			var d := (l[i + 1] - l[i]) / maxf(long, 1e-4)
			while on + long >= s:
				var c := l[i] + d * (s - on)
				var row: Array = []
				for e in many + 1:
					var out := -w + 2.0 * w * e / many
					row.append(c + d.orthogonal() * (out + rng.randf_range(-0.09, 0.09)) + d * rng.randf_range(-0.10, 0.10))
				if not prev.is_empty():
					for e in many:
						if (e == 0 or e == many - 1) and rng.randf() < 0.16:
							continue
						var poly := PackedVector2Array([prev[e], prev[e + 1], row[e + 1], row[e]])
						var mid: Vector2 = (poly[0] + poly[1] + poly[2] + poly[3]) * 0.25
						var near := PackedVector2Array()
						for q: Vector2 in poly:
							near.append(mid + (q - mid) * (1.0 - 0.042 / maxf(0.12, q.distance_to(mid))))
						if Town.on_avenue(mid.x, mid.y, -0.16):      # (up to the road's own kerb, and just under it)
							continue
						var y := g(mid.x, mid.y) + rng.randf_range(0.022, 0.040)
						k.prism("boul", near if Cd.area2(near) > 0.0 else _turned(near), y - 0.12, y)
				prev = row
				s += rng.randf_range(0.52, 0.70)
			on += long


static func _turned(l: PackedVector2Array) -> PackedVector2Array:
	var out := l.duplicate()
	out.reverse()
	return out


# ------------------------------------------------------------------ the dyers
static func _dyers(z: Node3D, k: Cd) -> void:
	var y := stage()
	# the platform, and the vats in it
	z.mats.call("like", "vat.lime", "lime", {"cs": "cd_vats", "tile": 2.2, "tint": "d2cbbb", "gi": Color(0.42, 0.38, 0.34)})
	z.mats.call("like", "vat.red", "li.tea", {"body": Vector3(0.085, 0.0050, 0.0072), "gi": Color(0.06, 0.004, 0.006)})
	z.mats.call("like", "vat.blue", "li.tea", {"body": Vector3(0.0045, 0.0120, 0.0480), "gi": Color(0.004, 0.01, 0.04)})
	z.mats.call("like", "vat.yel", "li.tea", {"body": Vector3(0.270, 0.1500, 0.0085), "gi": Color(0.2, 0.11, 0.01)})
	var holes: Array = []
	for zz: float in VATS:
		holes.append(Cd.ring(28, VR, v2(VAT, zz)))
	for part: PackedVector2Array in Rooms.cut(_mud(k, STAGE, y, 0.22, 3), holes):
		k.flat("vat.lime", part, y)
	k.sol_box(STAGE.position.x, y - 1.3, STAGE.position.y, STAGE.end.x, y, STAGE.end.y)
	for s: float in [0.0, 1.0]:      # (a step up at either end)
		var zz := STAGE.end.y + 0.36 if s > 0.0 else STAGE.position.y - 0.36
		var h := y - (y - g(VAT, zz)) * 0.5
		k.flat("vat.lime", _mud(k, Rect2(VAT - 0.78, zz - 0.40, 1.56, 0.80), h, 0.14, 7 + int(s)), h)
		k.sol_box(VAT - 0.75, h - 0.8, zz - 0.38, VAT + 0.75, h, zz + 0.38)
	var what := ["vat.red", "vat.blue", "vat.yel", "wa.clear"]
	for j in 4:
		var c := v2(VAT, VATS[j])
		var full: float = [0.17, 0.13, 0.22, 0.10][j]
		k.lathe_at("vat.lime", c, PackedVector2Array([v2(VR + 0.10, y + 0.0), v2(VR + 0.09, y + 0.055), v2(VR + 0.02, y + 0.070), v2(VR - 0.02, y + 0.045), v2(VR - 0.03, y - 0.45)]), 28)
		k.flat(what[j], Cd.ring(28, VR - 0.02, c), y - full)
		k.flat("vat.lime", Cd.ring(20, VR, c), y - 0.45)
	Flow.foam(z, Vector3(VAT - 0.22, y - 0.122, VATS[1] + 0.18), 0.34)
	Flow.foam(z, Vector3(VAT + 0.30, y - 0.122, VATS[1] - 0.24), 0.22)
	# the poles it is stirred with, across the rims, and what waits its turn
	for q: Array in [[0, 0.24, 0.10], [1, -0.20, -0.16], [2, 0.10, 0.22]]:
		var c := Vector3(VAT + float(q[1]), y + 0.10, VATS[q[0]])
		var d := Vector3(sin(q[2]), 0.0, cos(q[2]))
		k.tube("oak", PackedVector3Array([c - d * 0.98, c, c + d * 1.02]), [0.020, 0.022, 0.024], 7, true)
	for q: Array in [["wo.#cbbfa6", -23.62, -135.8, 0.33], ["wo.#cbbfa6", -26.08, -137.7, 0.31], ["wo.#7a2a1c", -26.05, -134.3, 0.33], ["wo.#1d3566", -23.60, -139.6, 0.32], ["wo.#b8902a", -26.06, -141.2, 0.31]]:
		k.put(Shed.basket(k, q[0], q[3]), Transform3D(Basis(Vector3.UP, float(q[2]) * 3.0), Vector3(q[1], y, q[2])))
	_kettle(z, k)
	_yarn(k)
	# where it is wrung: a post with a peg, a length of madder cloth twisted between it and a stick
	var f := g(POST.x, POST.y)
	k.tube("oak", PackedVector3Array([Vector3(POST.x, f - 0.4, POST.y), Vector3(POST.x + 0.01, f + 1.34, POST.y)]), [0.085, 0.072], 10, true)
	k.sol_cyl(Vector3(POST.x, f, POST.y), 0.09, 1.3)
	for s in 4:
		var twist := PackedVector3Array()
		var thick: Array = []
		for i in 29:
			var t := i / 28.0
			var a := TAU * (s / 4.0 + t * 3.4)
			twist.append(Vector3(POST.x - 0.04, f + 1.10 - 0.10 * sin(t * PI) - 0.04 * t, POST.y + 0.06 + 0.98 * t) + Vector3(cos(a), sin(a), 0.0) * (0.017 + 0.013 * sin(t * PI)))
			thick.append(0.020 + 0.006 * sin(t * PI) + 0.004 * sin(i * 1.7 + s * 2.0))
		k.tube("wo.#4a1712", twist, thick, 7, true)
	k.tube("oak", PackedVector3Array([Vector3(POST.x - 0.34, f + 1.09, POST.y + 1.04), Vector3(POST.x + 0.26, f + 1.04, POST.y + 1.04)]), 0.018, 7, true)
	# the ropes
	var pole := _pole(k)
	for r in ROPES.size():
		var x: float = ROPES[r]
		for zz: float in POLES:
			k.put(pole, Transform3D(Basis(Vector3.UP, zz * 1.7 + x) * Basis(Vector3.RIGHT, 0.018 * sin(zz + x)), Vector3(x, g(x, zz), zz)))
			k.sol_cyl(Vector3(x, g(x, zz), zz), 0.10, 3.0)
			for j in 4:
				var a := TAU * j / 4.0 + zz
				k.put("fieldstone_%d" % j, Transform3D(Basis(Vector3.UP, a).scaled(Vector3(0.62, 0.70, 0.62)), Vector3(x + cos(a) * 0.20, g(x, zz) + 0.03, zz + sin(a) * 0.20)))
		var list: Array = HUNG[r]
		var at := 0
		for s in POLES.size() - 1:
			var za: float = POLES[s]
			var zb: float = POLES[s + 1]
			var ya := g(x, za) + 5.02
			var yb := g(x, zb) + 5.02
			var rope := func(zz: float) -> float:
				var t := (zz - za) / (zb - za)
				return lerpf(ya, yb, t) - 0.26 * (1.0 - pow(2.0 * t - 1.0, 2.0))
			var line := PackedVector3Array()
			for i in 13:
				var zz := lerpf(za, zb, i / 12.0)
				line.append(Vector3(x, rope.call(zz), zz))
			k.tube("rope", line, 0.013, 6)
			var here := za - 0.42
			while at < list.size():
				var q: Array = list[at]
				var w: float = q[1]
				if here - w < zb + 0.30:
					break
				if str(q[0]) != "":
					var c := here - w * 0.5
					var nm := _length(k, str(q[0]), w, q[2], at % 3)
					var lean := atan2(float(rope.call(c + w * 0.5)) - float(rope.call(c - w * 0.5)), w)
					k.put(nm, Transform3D(Basis(Vector3.RIGHT, -lean) * Basis(Vector3.UP, PI * 0.5), Vector3(x, float(rope.call(c)) + 0.012, c)))
				here -= w + 0.13
				at += 1
	# the long pieces, on the ground under stones: warps tied and dyed before they are woven, and a plain one between them
	for q: Array in [["ab.blue", -149.0, 15.6, -17.2], ["wo.#6b3a33", -150.45, 12.4, -18.4], ["ab.gold", -151.9, 14.2, -17.6]]:
		_laid(k, q[0], q[3], q[1], q[2])
	z.thing({"id": "land.dye", "p": Vector3(VAT + 0.9, y + 0.3, -137.7), "kind": "look", "reach": 4.6})
	var m: ShaderMaterial = z.mats.mat("vat.lime")
	var V: Array = []
	for j in 4:
		V.append(Vector4(VAT, VATS[j], VR, [1.0, 1.0, 1.0, 0.25][j]))
	m.set_shader_parameter("vat", PackedVector4Array(V))
	m.set_shader_parameter("low", y - 0.42)
	m.set_shader_parameter("dye", PackedVector3Array([Vector3(0.62, 0.11, 0.12), Vector3(0.10, 0.17, 0.52), Vector3(0.92, 0.62, 0.09), Vector3(0.50, 0.48, 0.50)]))


## a block of mud brick under lime, as hands leave it: its corners round, its sides not quite straight, broader at the foot. -> the outline of its flat top, which is still to be drawn
static func _mud(k: Cd, r: Rect2, y: float, rad: float, seed_: int) -> PackedVector2Array:
	var ns := FastNoiseLite.new()
	ns.seed = seed_
	ns.frequency = 0.55
	var l := PackedVector2Array()
	var C: Array = [[r.position + v2(rad, rad), PI], [v2(r.end.x - rad, r.position.y + rad), PI * 1.5], [r.end - v2(rad, rad), 0.0], [v2(r.position.x + rad, r.end.y - rad), PI * 0.5]]
	for j in 4:
		var c: Vector2 = C[j][0]
		for i in 6:
			var a := float(C[j][1]) + PI * 0.5 * i / 5.0
			l.append(c + v2(cos(a), sin(a)) * rad)
		var a1 := float(C[j][1]) + PI * 0.5
		var from := c + v2(cos(a1), sin(a1)) * rad
		var to: Vector2 = (C[(j + 1) % 4][0] as Vector2) + v2(cos(a1), sin(a1)) * rad
		var n := floori(from.distance_to(to) / 0.45)
		for i in range(1, n):
			l.append(from.lerp(to, float(i) / n))
	if Cd.area2(l) * Cd.area2(Cd.ring(8, 1.0)) < 0.0:
		l.reverse()
	var mid := r.get_center()
	var at := func(out: float, h: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for p in l:
			var d := v2(clampf(p.x, r.position.x + rad, r.end.x - rad), clampf(p.y, r.position.y + rad, r.end.y - rad))
			var dir := (p - d).normalized() if p.distance_to(d) > 0.01 else (p - mid).normalized()
			o.append(p + dir * (out + 0.030 * ns.get_noise_3d(p.x * 2.0, h * 3.0, p.y * 2.0)))
		return o
	k.loft("vat.lime", [[at.call(0.09, 0.0), y - 1.3], [at.call(0.055, 0.2), y - 0.42], [at.call(0.022, 0.5), y - 0.16], [at.call(0.0, 0.8), y - 0.055], [at.call(-0.020, 0.9), y - 0.016], [at.call(-0.055, 0.95), y]])
	return at.call(-0.055, 0.95)


static func _pole(k: Cd) -> String:
	var nm := "sq_pole"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.tube("oak", PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0.03, 1.4, 0.01), Vector3(-0.01, 3.4, 0.02), Vector3(0, 4.96, 0)]), [0.088, 0.078, 0.068, 0.056], 9, true)
	for s: float in [-1.0, 1.0]:
		p.tube("oak", PackedVector3Array([Vector3(0, 4.86, 0), Vector3(0.0, 5.04, s * 0.07), Vector3(0.0, 5.26, s * 0.12)]), [0.040, 0.032, 0.020], 7, true)
	for i in 5:
		p.tube("rope", _loop(0.074, 4.70 + 0.024 * i, 9), 0.013, 5)
	return nm


static func _loop(r: float, y: float, n: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in n + 1:
		out.append(Vector3(cos(TAU * i / n) * r, y, sin(TAU * i / n) * r))
	return out


## one length over a rope that runs along its x: the front long, the back shorter, both in folds that open towards the hem
static func _length(k: Cd, dye: String, w: float, h: float, v: int) -> String:
	var nm := "sq_len_%s_%d_%d_%d" % [dye, int(w * 100), int(h * 100), v]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 170.0)
	var ph := v * 2.1 + w * 7.0
	for s: float in [1.0, -1.0]:
		var long: float = h if s > 0.0 else h * ([0.62, 0.84, 0.40][v] as float)
		Parts.cloth(p, "dr.#" + dye, w, long, 12, 12, func(u: float, t: float) -> Vector3:
			var over := minf(1.0, t * 26.0)
			var fold := pow(t, 0.75) * (0.050 * sin(u * TAU * 1.6 + ph) + 0.024 * sin(u * TAU * 3.7 + ph * 1.9))
			var slack := 0.030 * sin(u * PI) * (1.0 - t)
			return Vector3((u - 0.5) * w * (1.0 - 0.05 * sin(t * PI * 0.9)), -t * long + 0.012 * (1.0 - over) - slack + 0.03 * t * sin(u * 5.0 + ph), s * 0.020 * over + s * 0.015 * t + fold * (1.0 if s > 0.0 else 0.8)))
	return nm


## a length spread out on the ground from x westwards
static func _laid(k: Cd, key: String, x: float, zz: float, long: float) -> void:
	var rows: Array = []
	var n := ceili(long / 0.16)
	for j in 6:
		var v := j / 5.0 - 0.5
		var row := PackedVector3Array()
		for i in n + 1:
			var a := x - long * i / n
			var b := zz - v * 1.12 - 0.07 * sin(a * 0.42 + zz)
			var up := 0.022 + 0.058 * pow(absf(sin(a * 1.3 + v * 2.2 + zz * 3.0)), 7.0) + 0.034 * pow(absf(sin(a * 2.9 - v * 1.4 + zz)), 9.0) + 0.012 * sin(a * 5.1 + v * 7.0) + (0.0 if absf(v) < 0.45 else -0.006)
			row.append(Vector3(a, g(a, b) + up, b))
		rows.append(row)
	k.sheet(key, rows, false, -1.0, true)
	for i in 5:
		for s: float in [-0.52, 0.52]:
			var a := x - long * (0.02 + 0.24 * i)
			var b := zz - s * 1.12 - 0.07 * sin(a * 0.42 + zz)
			k.put("fieldstone_%d" % ((i + int(s > 0.0)) % 4), Transform3D(Basis(Vector3.UP, i * 1.9 + s).scaled(Vector3(0.40, 0.44, 0.40)), Vector3(a, g(a, b) + 0.055, b)))


## madder wants heat: a copper on a hearth of brick, and beside it what is burnt under it and what goes into it
static func _kettle(z: Node3D, k: Cd) -> void:
	var c := KETTLE
	var f := g(c.x, c.y)
	k.lathe_at("brk.s", c, PackedVector2Array([v2(0.86, f - 0.3), v2(0.84, f + 0.46), v2(0.78, f + 0.52), v2(0.60, f + 0.53)]), 20)
	k.lathe_at("copp.k", c, PackedVector2Array([v2(0.63, f + 0.50), v2(0.66, f + 0.80), v2(0.71, f + 0.83), v2(0.71, f + 0.85), v2(0.64, f + 0.845), v2(0.60, f + 0.55)]), 26)
	z.mats.call("like", "vat.mad", "li.tea", {"body": Vector3(0.105, 0.0120, 0.0060), "rip": 0.05, "scale": 6.0, "gi": Color(0.07, 0.01, 0.005)})
	k.flat("vat.mad", Cd.ring(24, 0.635, c), f + 0.76)
	k.sol_cyl(Vector3(c.x, f, c.y), 0.86, 0.84)
	var mouth := v2(0.0, -1.0)      # (its mouth looks away from the road)
	k.push(Transform3D(Basis(Vector3.UP, atan2(mouth.x, mouth.y)), Vector3(c.x, f, c.y)))
	k.bx("void", -0.21, 0.02, 0.62, 0.21, 0.33, 0.862, 0.0, "nb")
	k.bx("g.ember", -0.17, 0.03, 0.70, 0.17, 0.075, 0.90, 0.02, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("brk.s", s * 0.29 - 0.07, 0.0, 0.70, s * 0.29 + 0.07, 0.36, 0.95, 0.01, "b")
	k.bx("brk.s", -0.38, 0.34, 0.70, 0.38, 0.45, 0.95, 0.01, "")
	for i in 9:
		k.tube("oak", PackedVector3Array([Vector3(0.62 + 0.09 * (i % 5) - 0.02 * (i / 5), 0.06 + 0.10 * (i / 5), 0.55), Vector3(0.64 + 0.09 * (i % 5), 0.05 + 0.10 * (i / 5), 1.45 + 0.05 * (i % 3))]), 0.042, 7, true)
	k.pop()
	Garden.steam(z, Vector3(c.x, f + 1.05, c.y), 0.40, {"n": 12, "size": 1.0, "up": 0.36, "life": 3.6, "far": 70.0})
	for q: Array in [["wd.#4a2016", 1.18, -0.30, 0.27], ["lw.#10182e", 1.26, 0.34, 0.22]]:
		var x := c.x + float(q[1])
		var zz := c.y + float(q[2])
		k.put(Shed.basket(k, q[0], q[3]), Transform3D(Basis(Vector3.UP, x), Vector3(x, g(x, zz) - 0.01, zz)))


## the yarn, on a rail along the front of the dyers' house: a loop to each colour that has come out right
static func _yarn(k: Cd) -> void:
	const X := -26.62
	var za := -124.2
	var zb := -128.9
	var y := g(X, -126.5) + 2.02
	k.tube("oak", PackedVector3Array([Vector3(X, y, za + 0.12), Vector3(X, y - 0.02, (za + zb) * 0.5), Vector3(X, y, zb - 0.12)]), 0.026, 8, true)
	for zz: float in [za - 0.1, (za + zb) * 0.5, zb + 0.1]:
		k.tube("iron", PackedVector3Array([Vector3(-27.05, y + 0.10, zz), Vector3(X - 0.06, y + 0.09, zz), Vector3(X, y - 0.028, zz), Vector3(X + 0.05, y + 0.03, zz)]), 0.011, 6, true)
	var dyes := ["5e332b", "5e332b", "5e332b", "b9b1a0", "b9b1a0", "1d2740", "1d2740", "1d2740", "1d2740", "8f7c46", "8f7c46", "463a2f", "8d6266", "8d6266", "34585a", "34585a", "5e332b", "3c5376", "3c5376", "463a2f"]
	for i in dyes.size():
		var nm := _hank(k, str(dyes[i]), i % 2)
		var zz := lerpf(za - 0.1, zb + 0.1, (i + 0.5) / dyes.size())
		k.put(nm, Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2 * sin(i * 2.7)), Vector3(X, y - 0.004, zz)))


## a loop of so and so many threads, broad and flat: over a rail, and down on either side of it
static func _hank(k: Cd, dye: String, j: int) -> String:
	var nm := "sq_hank_%s_%d" % [dye, j]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 45.0)
	var L: float = 0.92 if j == 0 else 0.84
	for s: float in [-1.0, 1.0]:
		for q in 7:
			var u := (q - 3.0) / 3.0
			var l := PackedVector3Array()
			for e in 8:
				var t := e / 7.0
				l.append(Vector3(u * (0.058 + 0.018 * sin(t * PI)) * (1.0 - 0.28 * smoothstep(0.80, 1.0, t)) + 0.006 * sin(t * 7.0 + q), 0.036 * sqrt(1.0 - t) - L * t * (1.0 - 0.055 * u * u), s * (0.034 * minf(1.0, t * 7.0) - 0.014 * t) + 0.007 * sin(q * 2.3 + t * 4.0)))
			p.tube("wo.#" + dye, l, [0.013, 0.015, 0.016, 0.017, 0.017, 0.018, 0.018, 0.013], 5, true)
	return nm


# ------------------------------------------------------------------ tea under the plane tree
static func _tea(z: Node3D, k: Cd) -> void:
	var f := g(TREE.x, TREE.y)
	var y := bench_y()
	z.grow().put("plane", Vector3(TREE.x, f + 0.18, TREE.y), 0.6, 1.0)
	k.lathe_at("cu.#8a8073", TREE, PackedVector2Array([v2(ROUND - 0.05, f - 0.35), v2(ROUND - 0.05, y - 0.12), v2(ROUND - 0.03, y - 0.10)]), 32)
	k.lathe_at("step.w", TREE, PackedVector2Array([v2(ROUND - 0.05, y - 0.10), v2(ROUND + 0.05, y - 0.08), v2(ROUND + 0.05, y - 0.02), v2(ROUND + 0.02, y), v2(1.30, y + 0.005), v2(1.27, y - 0.02), v2(1.27, y - 0.20)]), 32)
	k.flat("soil", Cd.ring(24, 1.28, TREE), y - 0.10)
	k.sol_cyl(Vector3(TREE.x, f - 0.3, TREE.y), ROUND, y - f + 0.3)
	for q: Array in BEDS:
		var c := Vector3(q[0], g(q[0], q[1]), q[1])
		k.put(_bed(k, q[3]), Transform3D(Basis(Vector3.UP, float(q[2])), c))
	# the stall: against the wall of the house, under a nomads' cloth
	var w := STALL
	var o := g(w.x, w.y + 1.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(w.x, o, w.y)))
	for s: float in [-1.0, 1.0]:
		k.tube("oak", PackedVector3Array([Vector3(s * 1.95, -0.4, 2.55), Vector3(s * 1.95, 2.36, 2.55)]), [0.055, 0.045], 8, true)
		k.sol_cyl(Vector3(s * 1.95, 0, 2.55), 0.07, 2.2)
	k.tube("oak", PackedVector3Array([Vector3(-2.12, 2.36, 2.55), Vector3(2.12, 2.36, 2.55)]), 0.040, 8, true)
	k.tube("oak", PackedVector3Array([Vector3(-2.12, 2.92, 0.05), Vector3(2.12, 2.92, 0.05)]), 0.040, 8, true)
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		for i in 13:
			var u := i / 12.0 * 2.0 - 1.0
			row.append(Vector3(u * 2.12, lerpf(2.965, 2.405, t) - 0.13 * sin(t * PI) * (1.0 - 0.25 * absf(u)), lerpf(0.03, 2.60, t)))
		rows.append(row)
	k.sheet("kl.awayo", rows, false, -1.0, true, true)
	for e in 9:      # (its front edge hangs down in tongues, cut out of whatever there was)
		var x0 := -2.12 + 4.24 * e / 9.0
		var key: String = ["ab.red", "kl.sadu", "ab.gold", "ab.blue", "ab.red", "kl.hen", "ab.green", "ab.gold", "kl.sadu"][e]
		Parts.cloth(k, key, 4.24 / 9.0, 0.36, 6, 5, func(u: float, t: float) -> Vector3:
			var w1 := 1.0 - 0.80 * maxf(0.0, t - 0.45) / 0.55
			return Vector3(x0 + 4.24 / 9.0 * (0.5 + (u - 0.5) * w1), 2.40 - 0.36 * t, 2.61 + 0.02 * sin(u * 5.0 + e) * t))
	k.put(Parts.linen_lamp(k, 1.3, 0.50, "linen.s"), Transform3D(Basis.IDENTITY, Vector3(1.35, 2.34, 2.2)))
	k.pop()
	var stands := func(nm: String, x: float, zz: float, yaw: float) -> void:      # (the square falls away under it: everything stands on its own piece of it)
		k.put(nm, Transform3D(Basis(Vector3.UP, yaw), Vector3(w.x + x, g(w.x + x, w.y + zz) - 0.012, w.y + zz)))
	stands.call(White._jar(k, 0.62), -1.66, 0.50, 1.0)
	stands.call(White._jar(k, 0.50), -1.26, 0.36, 4.0)
	stands.call(White._jar(k, 0.56), -1.58, 1.02, 2.2)
	stands.call(Shed.sack(k, 2), 1.74, 0.52, 0.4)
	stands.call(Shed.sack(k, 1), 1.66, 1.02, 1.3)
	stands.call(Shed.basket(k, "wd.#14110f", 0.21), 1.10, 0.36, 0.8)
	stands.call(_counter(k), -0.35, 1.95, 0.0)      # (the table before it, and on it whatever has just been rinsed)
	# on the wall: what he pours from, what one drinks from, and what people have left with him for the next time
	for q: Array in [[1.52, 2.9], [1.98, 2.5]]:
		var yy := o + float(q[0])
		var half := float(q[1]) * 0.5
		k.bx("oak", w.x - 0.1 - half, yy - 0.03, w.y + 0.02, w.x - 0.1 + half, yy, w.y + 0.25, 0.006, "")
		for s: float in [-0.8, 0.0, 0.8]:
			k.bx("oak", w.x - 0.1 + s * half - 0.02, yy - 0.18, w.y + 0.02, w.x - 0.1 + s * half + 0.02, yy - 0.03, w.y + 0.05, 0.0, "")
			k.bx("oak", w.x - 0.1 + s * half - 0.02, yy - 0.06, w.y + 0.05, w.x - 0.1 + s * half + 0.02, yy - 0.03, w.y + 0.22, 0.0, "")
		var x := -half + 0.13
		var n := 0
		while x < half - 0.10:
			var at := Vector3(w.x - 0.1 + x, yy, w.y + 0.14 + 0.02 * sin(n * 2.1))
			if float(q[0]) > 1.8:
				k.put(Parts.jar(k, [0.20, 0.24, 0.17][n % 3], ["gz.tq", "ja.wh", "gz.oc", "ja.b", "gz.gr"][n % 5], "bron.d"), Transform3D(Basis(Vector3.UP, n * 1.7), at))
				x += 0.235
			elif n % 3 == 2:
				k.put(Parts.cup(k, "gz.wh", 0.052), Transform3D(Basis(Vector3.UP, n * 1.1), at))
				k.put(Parts.cup(k, "gz.tq", 0.052), Transform3D(Basis(Vector3.UP, n * 1.1), at + Vector3(0.11, 0, 0.03)))
				x += 0.24
			else:
				k.put(Parts.ewer(k, [0.24, 0.20, 0.27][n % 3], ["copp.k", "tin", "brass", "copp.k"][n % 4]), Transform3D(Basis(Vector3.UP, 0.8 + n * 0.9), at))
				x += 0.25
			n += 1
	z.prop("xanadu_court_birdcage", Vector3(w.x - 1.56, g(w.x - 1.56, w.y + 1.86) - 0.01, w.y + 1.86), 0.6, 0.92)
	z.prop("xanadu_common_tea_copper", Vector3(w.x + 0.45, o, w.y + 0.62), 0.0, 1.0)
	z.prop("xanadu_common_stool", Vector3(w.x + 1.32, o, w.y + 0.94), 0.4, 1.0)
	z.omni(Vector3(w.x + 0.9, o + 1.75, w.y + 2.2), Color(1.0, 0.77, 0.49), 1.1, 7.0, {"role": "eve", "by": 0.55})
	# after dark: lanterns in the tree
	for q: Array in [[-1.9, 1.6, 4.3], [2.1, -1.3, 4.6]]:
		var p := Vector3(TREE.x + float(q[0]), f + float(q[2]), TREE.y + float(q[1]))
		k.put(Parts.linen_lamp(k, 1.7, 1.6, "linen.s"), Transform3D(Basis.IDENTITY, p))
		z.omni(p - Vector3(0, 2.0, 0), Color(1.0, 0.77, 0.49), 1.5, 10.0, {"role": "eve", "by": 0.55, "shadow": false})
	var gr: Object = z.grow()
	var fall := RandomNumberGenerator.new()
	fall.seed = 31
	for i in 420:      # (it has begun to turn, and nobody sweeps here)
		var a := fall.randf() * TAU
		var d := ROUND + 0.1 + 8.5 * pow(fall.randf(), 1.5)
		var at := v2(TREE.x + sin(a) * d, TREE.y + cos(a) * d)
		if at.x > 26.6 and at.y < -145.0 or at.y > -134.4:
			continue
		gr.put("fallen", Vector3(at.x, g(at.x, at.y) - 0.022, at.y), INF, fall.randf_range(0.6, 1.15))
	for i in 46:
		var a := fall.randf() * TAU
		var d := fall.randf_range(1.35, ROUND)
		gr.put("fallen", Vector3(TREE.x + sin(a) * d, y - 0.026, TREE.y + cos(a) * d), INF, fall.randf_range(0.6, 1.0))
	z.thing({"id": "land.chinar", "p": Vector3(TREE.x - 0.75, y + 1.0, TREE.y + 0.1), "kind": "look", "reach": 4.4})
	z.thing({"id": "land.bench", "p": Vector3(TREE.x - 1.75, y + 0.05, TREE.y - 0.9), "kind": "sit", "reach": 2.4})


## what one lies on when one drinks tea out of doors: a bed of planks with a rail on three sides, a flat weave over it, two bolsters, and in the middle the tray. Open towards +z
static func _bed(k: Cd, rug: String) -> String:
	var nm := "sq_bed_" + rug
	if k.has_part(nm):
		return nm
	const W := 1.06
	const D := 0.78
	const H := 0.42
	var p := k.piece(nm, 90.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(sx * (W - 0.05), 0, sz * (D - 0.05))))
			var top := 0.92 if sz < 0.0 else 0.74
			p.lathe("wal.o", PackedVector2Array([v2(0.030, -0.02), v2(0.042, 0.03), v2(0.026, 0.09), v2(0.044, 0.20), v2(0.048, 0.32), v2(0.048, 0.44), v2(0.030, 0.48), v2(0.040, 0.56), v2(0.028, top - 0.08), v2(0.040, top - 0.03), v2(0.022, top + 0.03), v2(0.0, top + 0.05)]), 10)
			p.pop()
	p.bx("wal.o", -W, H - 0.13, -D, W, H - 0.02, D, 0.012, "")
	var rail := func(a: Vector3, b: Vector3) -> void:
		var n := roundi(a.distance_to(b) / 0.13)
		for h: float in [0.52, 0.70]:
			p.tube("wal.o", PackedVector3Array([a + Vector3.UP * h, b + Vector3.UP * h]), 0.017, 7)
		for i in range(1, n):
			var c := a.lerp(b, float(i) / n)
			p.tube("wal.o", PackedVector3Array([c + Vector3.UP * (H - 0.02), c + Vector3.UP * 0.56, c + Vector3.UP * 0.61, c + Vector3.UP * 0.66, c + Vector3.UP * 0.70]), [0.010, 0.010, 0.017, 0.010, 0.010], 6)
	rail.call(Vector3(-W + 0.05, 0, -D + 0.05), Vector3(W - 0.05, 0, -D + 0.05))
	for s: float in [-1.0, 1.0]:
		rail.call(Vector3(s * (W - 0.05), 0, -D + 0.05), Vector3(s * (W - 0.05), 0, D - 0.05))
	# the weave: over the planks, and a hand's breadth down in front
	var rows: Array = []
	for j in 15:
		var row := PackedVector3Array()
		for i in 13:
			var u := i / 12.0 * 2.0 - 1.0
			var s := j / 14.0 * (2.0 * D + 0.20)
			var zz := -D + 0.07 + s
			var y := H + 0.008 + 0.006 * sin(u * 7.0 + s * 5.0)
			if zz > D - 0.01:
				y = H - 0.005 - (zz - D + 0.01) * 1.0
				zz = D + 0.012 + 0.008 * sin(u * 9.0)
			row.append(Vector3(u * (W - 0.10), y, zz))
		rows.append(row)
	p.sheet(rug, rows, false, -1.0, true)
	for q: Array in [[-0.52, "ab.red" if rug in ["kl.hen", "kl.awayo"] else "ab.blue"], [0.50, "ab.gold" if rug in ["kl.hen", "kl.brown"] else "ab.green"]]:
		p.put_flat(Parts.bolster(k, q[1], 0.115, 0.78, "wo.#5b4a36"), Transform3D(Basis(Vector3.UP, 0.05 * float(q[0])), Vector3(q[0], H + 0.115, -D + 0.24)), k)
	p.lathe_at("brass", v2(0.04, 0.10), PackedVector2Array([v2(0.0, H + 0.020), v2(0.19, H + 0.020), v2(0.235, H + 0.050), v2(0.240, H + 0.056), v2(0.225, H + 0.052), v2(0.185, H + 0.028), v2(0.0, H + 0.028)]), 22)
	p.put_flat(Parts.ewer(k, 0.24, "copp.k"), Transform3D(Basis(Vector3.UP, 1.1), Vector3(0.02, H + 0.028, 0.05)), k)
	for q: Array in [[0.16, 0.17], [-0.09, 0.19], [0.13, 0.00]]:
		p.put_flat(Parts.cup(k, "gz.wh", 0.052), Transform3D(Basis(Vector3.UP, float(q[0]) * 9.0), Vector3(q[0], H + 0.028, q[1])), k)
	p.sol_box(-W, 0.0, -D, W, H + 0.01, D)
	p.sol_box(-W, H, -D, W, 0.72, -D + 0.10)
	return nm


static func _counter(k: Cd) -> String:
	var nm := "sq_counter"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		for t: float in [-0.20, 0.20]:
			p.tube("oak", PackedVector3Array([Vector3(s * 0.92, 0, t * 1.2), Vector3(s * 0.86, 0.80, t)]), 0.034, 8, true)
		p.bx("oak", s * 0.89 - 0.03, 0.22, -0.22, s * 0.89 + 0.03, 0.28, 0.22, 0.006, "")
	for i in 3:
		p.bx("oak", -1.05, 0.80, -0.30 + 0.205 * i, 1.05, 0.838, -0.30 + 0.205 * i + 0.196, 0.006, "")
	p.bx("oak", -0.86, 0.235, -0.03, 0.86, 0.285, 0.03, 0.006, "")
	for i in 14:      # (cups, upside down, on a cloth)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(-0.86 + 0.095 * (i % 7) + 0.03 * (i / 7), 0.898, -0.10 + 0.13 * (i / 7))))
		p.put_flat(Parts.cup(k, "gz.wh" if i % 5 else "gz.tq", 0.052), Transform3D.IDENTITY, k)
		p.pop()
	p.sheet("mu.#b7ad95", [PackedVector3Array([Vector3(-0.94, 0.842, 0.14), Vector3(-0.55, 0.846, 0.15), Vector3(-0.12, 0.842, 0.13)]), PackedVector3Array([Vector3(-0.95, 0.842, -0.20), Vector3(-0.55, 0.845, -0.21), Vector3(-0.13, 0.842, -0.19)])], false, 1.0, true)
	p.put_flat(Parts.ewer(k, 0.30, "copp.k"), Transform3D(Basis(Vector3.UP, 2.3), Vector3(0.62, 0.838, -0.04)), k)
	p.put_flat(Parts.dish(k, "bread", 0.20, "gz.oc"), Transform3D(Basis.IDENTITY, Vector3(0.22, 0.838, -0.02)), k)
	p.sol_box(-1.05, 0.0, -0.30, 1.05, 0.84, 0.31)
	return nm


# ------------------------------------------------------------------ and what is sold along the wall
## four women from the terraces, each behind her cloth. What they have is what grows up there (cd_andenes.gd)
static func _wares(_z: Node3D, k: Cd) -> void:
	for j in WARES.size():
		var zz: float = WARES[j]
		var y := g(MATS, zz)
		var turn := 0.06 * sin(j * 2.3)
		k.push(Transform3D(Basis(Vector3.UP, turn), Vector3(MATS, y, zz)))
		var rows: Array = []
		for a in 7:
			var row := PackedVector3Array()
			for b in 9:
				var u := b / 8.0 - 0.5
				var v := a / 6.0 - 0.5
				row.append(Vector3(v * 1.16 * -1.0, 0.022 + 0.05 * (0.5 - b / 8.0) * 0.0 + 0.012 * sin(u * 9.0 + v * 7.0 + j) + (g(MATS - v * 1.16, zz + u * 1.62) - y), u * 1.62))
			rows.append(row)
		k.sheet(["kl.awayo", "kl.hen", "kl.awayo", "kl.brown"][j], rows, false, -1.0, true)
		k.pop()
		var lay := func(nm: String, dx: float, dz: float, up := 0.03) -> void:
			k.put(nm, Transform3D(Basis(Vector3.UP, dz * 7.0 + j), Vector3(MATS + dx, g(MATS + dx, zz + dz) + up, zz + dz)))
		match j:
			0:
				lay.call(Shed.gourds(k, "food.squash", 4, 0.80), -0.10, -0.36)
				lay.call(_pile(k, "root", 26, 0.52), -0.16, 0.42)
				lay.call(Shed.basket(k, "onion", 0.20), 0.34, 0.50, 0.02)
			1:
				lay.call(_pile(k, "orange", 34, 0.60), -0.14, -0.38)
				lay.call(_pile(k, "pome", 24, 0.50), -0.18, 0.34)
				lay.call(Shed.basket(k, "plum", 0.21), 0.36, 0.02, 0.02)
			2:
				lay.call(Shed.basket(k, "green", 0.24), -0.20, -0.48, 0.02)
				lay.call(Shed.basket(k, "pear", 0.24), -0.18, 0.06, 0.02)
				lay.call(_pile(k, "saff", 30, 0.44), -0.14, 0.55)
			3:
				lay.call(_pile(k, "nut", 60, 0.46), -0.16, -0.40)
				lay.call(Shed.gourds(k, "food.squash", 3, 0.66), -0.12, 0.34)
				lay.call(Shed.basket(k, "onion", 0.22), 0.34, -0.06, 0.02)


static func _pile(k: Cd, what: String, n: int, wide: float) -> String:
	var nm := "sq_pile_%s_%d" % [what, n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	Parts.heaped(p, what, n, wide, 0.0, {"nut": 0.026, "saff": 0.040, "root": 0.050, "pome": 0.046, "orange": 0.043}.get(what, 0.045), hash(nm))
	return nm


# ------------------------------------------------------------------ who is here (cd_lanes.gd walks them to it from their own doors)
## where one walks on the two squares: lines, each of which hangs with its first point on those before it (or on the streets)
static func walks() -> Array:
	var out: Array = []
	var line := func(q: Array) -> void:      # [x, z(, how high, if it is not the ground)] ...
		var l := PackedVector3Array()
		for p: Array in q:
			l.append(Vector3(p[0], float(p[2]) if p.size() > 2 else g(p[0], p[1]) + 0.02, p[1]))
		out.append(l)
	# the dyers': in from the path, between the ropes, to the rail; and over the platform from step to step
	var y := stage()
	line.call([[-14.4, -146.8], [-17.05, -146.9], [-19.35, -146.8], [-21.2, -146.7], [-22.9, -147.6], [-22.9, -148.1]])
	line.call([[-17.05, -146.9], [-17.05, -142.0], [-17.05, -134.0], [-17.05, -126.4]])
	line.call([[-19.35, -146.8], [-19.35, -141.0], [-19.35, -133.0], [-19.35, -125.0]])
	line.call([[-21.2, -146.7], [-22.62, -144.6], [-22.55, -142.6], [-22.3, -137.0], [-22.2, -132.6], [-23.0, -130.4], [-24.9, -129.2], [-25.75, -127.4]])
	line.call([[-22.62, -144.6], [-23.0, -145.3], [-23.6, -145.0]])
	line.call([[-22.2, -132.6], [-24.4, -132.3], [-24.7, -133.1, y - 0.2], [-23.95, -134.0, y], [-23.73, -134.9, y], [-23.73, -138.7, y], [-23.73, -140.6, y], [-24.4, -141.6, y], [-24.3, -142.3, y - 0.2], [-23.3, -142.8], [-22.55, -142.6]])
	# the tea: round the tree, to the stall and in behind its table, along the wall with the women's cloths, and between those
	line.call([[15.6, -146.4], [18.4, -146.6], [21.6, -147.2], [23.5, -149.8], [23.7, -154.0], [23.7, -158.1], [23.7, -164.6]])
	var ring: Array = [[18.4, -146.6]]
	for j in 13:
		var a := TAU * j / 12.0 + PI
		ring.append([TREE.x + sin(a) * 3.35, TREE.y + cos(a) * 3.35])
	line.call(ring)
	line.call([ring[4], [27.0, -141.4], [30.9, -141.9], [32.62, -141.9], [35.0, -141.6]])
	line.call([[32.62, -141.9], [32.62, -143.3], [32.0, -143.95], [31.2, -143.98], [30.85, -143.98]])
	for zz: float in WARES:
		line.call([[23.7, zz + 1.1], [24.9, zz + 1.1], [26.05, zz + 1.08], [26.05, zz + 0.1]])
	return out


## [{line, look, sex, from, to, stays: [[where, yaw, what one does, "at"|"seat", height of the seat, minutes, how one goes on], ...]}, ...]
static func people() -> Array:
	var y := stage()
	var at := func(x: float, zz: float) -> Vector3: return Vector3(x, g(x, zz) + 0.02, zz)
	var out: Array = []
	var E := PI * 0.5      # (looking east; -E looks west)
	var first: Array = BEDS[0]
	var serve := Vector3(first[0], 0, first[1]) + Basis(Vector3.UP, float(first[2])) * Vector3(0.0, 0, 1.28)
	out.append({"line": "town.dyer", "look": "gardener", "sex": "m", "from": 7.0, "to": 18.2, "stays": [
		[Vector3(VAT + 1.12, y, VATS[1] - 0.05), -E, "stir|stir|stand|stir", "at", 0.0, 46.0, "walk"], [Vector3(VAT + 1.14, y, VATS[0] + 0.02), -E, "stir|stir|folded", "at", 0.0, 34.0, "sack"], [at.call(-19.4, -133.0), E, "lamp|lamp|stand", "at", 0.0, 17.0, "walk"]]})
	out.append({"line": "town.dyer", "look": "petitioner", "sex": "f", "from": 7.4, "to": 17.8, "stays": [
		[at.call(POST.x + 0.10, POST.y + 1.38), PI, "crank|crank|crank|stand", "at", 0.0, 38.0, "sack"], [at.call(-17.1, -126.4), E, "lamp|stand|lamp", "at", 0.0, 21.0, "walk"], [Vector3(VAT + 1.12, y, VATS[2]), -E, "stir|stir|water", "at", 0.0, 30.0, "sack"]]})
	out.append({"line": "town.dyer", "look": "countrywoman", "sex": "f", "from": 6.9, "to": 18.0, "stays": [
		[at.call(KETTLE.x + 0.80, KETTLE.y - 1.0), -0.675, "stir|stir|folded|stir", "at", 0.0, 52.0, "walk"], [at.call(-25.75, -127.4), -E, "lamp|talk|folded", "at", 0.0, 16.0, "basket"]]})
	out.append({"line": "town.dyer", "look": "towns", "sex": "m", "from": 9.6, "to": 16.4, "stays": [
		[at.call(-22.9, -148.1), PI - 0.2, "folded|clasp|tell|folded", "at", 0.0, 60.0, "stroll"], [at.call(-20.0, -147.9), PI + 0.3, "tell|folded", "at", 0.0, 32.0, "stroll"]]})
	# under the tree: whoever makes the tea, those on the beds, and those on the stone
	var brews: Array = [
		[at.call(STALL.x - 0.45, STALL.y + 1.22), 0.0, "behind|behind|talk|behind", "at", 0.0, 72.0, "tray"], [at.call(serve.x, serve.z), float(first[2]) + PI, "bow|stand", "at", 0.0, 3.0, "walk"], [at.call(STALL.x - 0.10, STALL.y + 1.22), 0.0, "behind|give|behind", "at", 0.0, 55.0, "tray"],
		[at.call(TREE.x - 0.2, TREE.y + 2.75), PI, "bow|stand", "at", 0.0, 3.0, "walk"]]
	out.append({"line": "town.tea", "look": "usher", "sex": "m", "from": 6.6, "to": 20.4, "stays": brews + brews + brews + brews + brews})
	var j := 0
	for q: Array in BEDS:
		var turn: float = q[2]
		var c := Vector3(q[0], g(q[0], q[1]), q[1])
		var X := Basis(Vector3.UP, turn)
		out.append({"line": "town.guest", "look": ["caller", "towns", "petitioner", "towns"][j], "sex": ["m", "m", "f", "m"][j], "from": [8.4, 9.2, 10.4, 13.0][j], "to": [19.4, 18.0, 17.6, 19.8][j], "stays": [
			[c + X * Vector3(-0.50, 0.44, -0.22), turn, "gab|sup|cross|gab", "at", 0.0, 118.0, "stroll", c + X * Vector3(-0.50, 0.02, 1.16)]]})
		if j != 3:
			out.append({"line": "town.guest", "look": ["towns", "caller", "countrywoman"][j], "sex": ["m", "f", "f"][j], "from": [8.7, 9.4, 10.2][j], "to": [19.2, 17.8, 17.4][j], "stays": [
				[c + X * Vector3(0.52, 0.43, 0.58), turn, "sitdrink|sittalk|sit|hark", "seat", 0.43, 96.0, "stroll"]]})
		j += 1
	for q: Array in [[3.70, "petitioner", "m", 9.8], [4.35, "countrywoman", "f", 10.6], [0.55, "towns", "f", 12.2]]:
		var a: float = q[0]
		var d := Vector3(sin(a), 0, cos(a))
		out.append({"line": "town.guest", "look": q[1], "sex": q[2], "from": q[3], "to": 18.6, "stays": [
			[Vector3(TREE.x, bench_y(), TREE.y) + d * (ROUND - 0.24), a, "sit|sittalk|folded|sitdrink|doze", "seat", 0.45, 74.0, "stroll"]]})
	# the women with their cloths; and one who cannot decide
	for i in WARES.size():
		out.append({"line": "town.ware", "look": "countrywoman", "sex": "f", "from": 7.2 + 0.3 * i, "to": 17.4 - 0.2 * i, "stays": [
			[at.call(MATS + 1.12, float(WARES[i]) + 0.05), -E, "cross|gab|cross|mend" if i % 2 == 0 else "gab|cross|cross", "at", 0.0, 212.0, "basket"]]})
	out.append({"line": "town.goer", "look": "caller", "sex": "f", "from": 9.0, "to": 17.2, "stays": [
		[at.call(MATS - 1.15, WARES[1]), E, "folded|clasp|talk", "at", 0.0, 13.0, "stroll"], [at.call(MATS - 1.20, float(WARES[2]) + 0.1), E, "talk|folded", "at", 0.0, 11.0, "stroll"], [at.call(MATS - 1.15, WARES[0]), E, "bow|talk|folded", "at", 0.0, 9.0, "basket"]]})
	return out
