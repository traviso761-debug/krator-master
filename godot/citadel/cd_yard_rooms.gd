extends RefCounted
## THE YARD'S ROOMS (2026-12-24). The granary: a desert indoors, nine dunes in nine colours at the angle at which grain lies still, a path of planks over them.
## The laundry: foam. The married servants' houses: a street under a roof, twelve fronts in twelve colours, and at its end a wall that belongs to the children.
## Axes: the yard's (cd_z_yard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Street := preload("res://citadel/cd_z_street.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.90)
const NIGHT := {"role": "eve", "by": 0.0, "nogi": true}
const PLAIN := {"s": {"head": "flat", "orders": [[0.17, -0.03, "maho"]], "rev": "maho"}}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_granary(z, z.k)
	_maize(z, z.k)
	_laundry(z, z.k)
	_families(z, z.k)
	z.set_meta("airs", [
		{"box": AABB(Vector3(14.6, -0.4, -40.2), Vector3(15.6, 7.6, 28.4)), "exp": 1.2, "fog": 4.0},
		{"box": AABB(Vector3(-29.2, -0.4, -40.2), Vector3(18.6, 5.6, 14.4)), "exp": 1.15, "fog": 6.0},
		{"box": AABB(Vector3(-29.2, -0.4, 9.8), Vector3(18.6, 6.4, 34.4)), "exp": 1.15, "fog": 2.0}])


# ------------------------------------------------------------------ the granary
const GRAIN := ["#4a2352", "#d9a531", "#a8442c", "#e9e2cd", "#34406e", "#d8692a", "#1f1a22", "#6b7d35", "#c85a72"]
const BINS := [[15.0, 21.9, -40.0, -34.4], [15.0, 21.9, -34.4, -28.8], [15.0, 21.9, -23.2, -17.6], [15.0, 21.9, -17.6, -12.0], [23.5, 28.9, -40.0, -34.4], [23.5, 28.9, -34.4, -28.8], [23.5, 28.9, -28.8, -23.2], [23.5, 28.9, -23.2, -17.6], [23.5, 28.9, -17.6, -12.0]]
const KIND := [0, 2, 4, 6, 3, 8, 1, 5, 7]


static func _dune(j: int, x: float, w: float) -> float:
	var b: Array = BINS[j]
	var east := float(b[0]) > 22.0
	var back: float = b[1] if east else b[0]
	var way := -1.0 if east else 1.0
	var m: float = (float(b[2]) + float(b[3])) * 0.5
	var h := -9.0
	for q: Array in [[2.0, -0.8 + 0.5 * sin(j * 2.1), 3.55 - 0.35 * (j % 3)], [3.9, 1.35 * (1.0 if j % 2 else -1.0), 2.25 + 0.25 * sin(j * 1.7)]]:
		var c := v2(back + way * float(q[0]), m + float(q[1]))
		var d := v2(x, w).distance_to(c)
		h = maxf(h, float(q[2]) - 0.56 * sqrt(d * d + 0.03))
	return maxf(0.55, h + 0.025 * sin(x * 3.1 + j) * sin(w * 2.7) + 0.018 * sin((x + w) * 7.0))


static func _granary(z: Node3D, k: Cd) -> void:
	var win: Array = []
	for x: float in [-5.4, -1.8, 1.8, 5.4]:
		win.append({"x": x, "y": 4.35, "w": 1.35, "h": 1.75, "head": "round", "n": 8, "orders": [[0.12, -0.03, "maho"]], "rev": "pt.#ece5d6", "deep": 0.5, "open": true, "sill": "maho", "lamp": [Color(0.94, 0.97, 1.0), 1.6, 14.0, 1.2]})
	var r := Rooms.dress(z, "yard.granary", {"floor": {"key": "plank"}, "bands": [[0.0, 0.22, "maho"], [0.22, 3.0, "pt.#ece5d6"], [3.0, 3.16, "maho"], [3.16, 99.0, "pt.#ece5d6"]], "door": PLAIN,
		"ceil": {"k": "beams", "beam": "maho", "bracket": "maho", "gold": "iron", "gap": 1.87, "board": "plank", "h": 0.36, "w": 0.28}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	# timber bins: posts, planks slotted between them, as many as the grain needs
	for q: Array in [[15.0, 21.9, -34.4], [15.0, 21.9, -28.8], [15.0, 21.9, -23.2], [15.0, 21.9, -17.6], [23.5, 28.9, -34.4], [23.5, 28.9, -28.8], [23.5, 28.9, -23.2], [23.5, 28.9, -17.6]]:
		k.bx("plank", q[0], 0.0, float(q[2]) - 0.05, q[1], 2.6, float(q[2]) + 0.05, 0.0, "b")
		k.sol_box(q[0], 0.0, float(q[2]) - 0.06, q[1], 2.9, float(q[2]) + 0.06)
		for x: float in [float(q[0]) + 0.1, (float(q[0]) + float(q[1])) * 0.5, float(q[1])]:
			k.bx("maho", x - 0.09, 0.0, float(q[2]) - 0.11, x + 0.09, 2.95, float(q[2]) + 0.11, 0.015, "b")
	for j in BINS.size():
		var b: Array = BINS[j]
		var x: float = b[1] if float(b[1]) < 22.0 else b[0]
		var top := 1.05 + 0.25 * ((j * 2) % 3)
		for i in int(top / 0.25 + 0.5):
			k.bx("plank", x - 0.035, 0.25 * i + 0.004, float(b[2]) + 0.1, x + 0.035, 0.25 * i + 0.246, float(b[3]) - 0.1, 0.006)
		k.sol_box(x - 0.08, 0.0, b[2], x + 0.08, 2.0, b[3])
		var m: float = (float(b[2]) + float(b[3])) * 0.5
		k.bx("maho", x - 0.09, 0.0, m - 0.09, x + 0.09, 2.95, m + 0.09, 0.015, "b")
		# on that post a measure: a bone pip for every hand of grain, a red one where the year ought to end
		var s := 1.0 if x < 22.0 else -1.0
		for i in 13:
			k.ball("lq.cr" if i == 9 else "cal", Vector3(x + s * 0.095, 0.25 + 0.2 * i, m), 0.020 if i == 9 else 0.014, 7)
		# the dune
		var rows: Array = []
		for a in 23:
			var w := lerpf(b[2], b[3], a / 22.0)
			var row := PackedVector3Array()
			for i in 25:
				var xx := lerpf(b[0], b[1], i / 24.0)
				row.append(Vector3(xx, _dune(j, xx, w), w))
			rows.append(row)
		k.sheet("sd." + str(GRAIN[KIND[j]]), rows, false, -1.0)
		# the sock it comes in by
		var east := float(b[0]) > 22.0
		var px: float = (float(b[1]) - 2.0) if east else (float(b[0]) + 2.0)
		var pz: float = m - 0.8 + 0.5 * sin(j * 2.1)
		k.push(Transform3D(Basis.IDENTITY, Vector3(px, 0, pz)))
		k.lathe("bu.#d8c39a", PackedVector2Array([v2(0.10, 4.5), v2(0.13, 4.7), v2(0.12, 5.3), v2(0.17, 5.8), v2(0.42, 6.66)]), 14)
		k.lathe("iron", PackedVector2Array([v2(0.105, 4.49), v2(0.125, 4.50), v2(0.125, 4.54), v2(0.105, 4.55)]), 14)
		k.pop()
	# three of them are running
	for q: Array in [[6, "li.honey.f", 0.030], [4, "li.milk.f", 0.026], [7, "li.d1", 0.026]]:
		var b: Array = BINS[q[0]]
		var px: float = float(b[1]) - 2.0
		var pz: float = (float(b[2]) + float(b[3])) * 0.5 - 0.8 + 0.5 * sin(int(q[0]) * 2.1)
		var y0 := _dune(q[0], px, pz)
		k.lathe_at(q[1], v2(px, pz), PackedVector2Array([v2(float(q[2]) * 1.5, y0 - 0.02), v2(q[2], y0 + 0.6), v2(float(q[2]) * 0.9, 4.52)]), 9)
	# the path over them, and the stair up to it
	k.bx("plank", 21.92, 2.92, -39.7, 23.48, 3.0, -12.3, 0.0)
	k.sol_box(21.92, 2.86, -39.7, 23.48, 3.0, -12.3)
	for w: float in [-39.6, -37.2, -34.4, -31.6, -28.8, -26.0, -23.2, -20.4, -17.6, -14.8, -12.4]:
		k.bx("maho", 21.8, 2.72, w - 0.08, 23.6, 2.92, w + 0.08, 0.01)
		for x: float in [21.86, 23.54]:
			if x < 22.0 and w > -26.5 and w < -23.6:
				continue
			k.bx("maho", x - 0.05, 0.0 if absf(w + 26.0) > 1.0 or x > 23.0 else 2.9, w - 0.05, x + 0.05, 4.02, w + 0.05, 0.01, "b")
	for s: Array in [[21.86, -39.6, -25.0], [21.86, -23.4, -12.4], [23.54, -39.6, -12.4]]:
		for y: float in [3.5, 4.0]:
			k.tube("rope" if y < 3.8 else "maho", PackedVector3Array([Vector3(s[0], y, s[1]), Vector3(s[0], y, s[2])]), 0.016 if y < 3.8 else 0.030, 6, true)
		k.sol_box(float(s[0]) - 0.04, 3.0, s[1], float(s[0]) + 0.04, 4.0, s[2])
	Sets.flight(z, Vector3(21.92, 3.0, -24.2), v2(-1, 0), 1.3, 3.0, 4.4, {"key": "plank", "open": true, "rail": "maho", "line": "maho"})
	# where it is measured in and out: the scale, the clerk, nine samples in a row, one sack always half way up
	Rooms.furnish(z, r, [["xanadu_works_weigh_scale", -5.9, 2.1, 90.0], ["xanadu_works_scribe_desk", -6.4, -1.9, 90.0], ["xanadu_common_stool", -5.6, -1.9, 0.0], ["xanadu_works_tally_board", -3.4, -2.55, 0.0, 1.0]])
	for j in 9:
		k.put(Shed.basket(k, "sd." + str(GRAIN[j]), 0.16), Transform3D(Basis(Vector3.UP, j), Vector3(17.3 + 0.44 * j, 0.62, -28.40)))
	k.bx("maho", 17.0, 0.0, -28.66, 21.2, 0.62, -28.14, 0.015, "b")
	k.sol_box(17.0, 0.0, -28.7, 21.2, 0.9, -28.1)
	k.put(Shed.sack(k, 0), Transform3D(Basis(Vector3.UP, 0.5), Vector3(19.6, 1.55, -26.7)))
	k.tube("rope", PackedVector3Array([Vector3(19.6, 2.25, -26.7), Vector3(19.6, 6.5, -26.7)]), 0.016, 6)
	for q: Array in [[16.0, -24.0, 3], [18.9, -25.9, 0], [16.4, -27.2, 1]]:
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.0, q[1])))
	k.put(Street._cat(k, 2), Transform3D(Basis(Vector3.UP, 2.2), Vector3(24.6, _dune(6, 24.6, -27.4) + 0.0, -27.4)))
	k.put(Street._cat(k, 0), Transform3D(Basis(Vector3.UP, 0.4), Vector3(22.7, 3.0, -37.8)))
	k.put(owl(k), Transform3D(Basis(Vector3.UP, -1.9), Vector3(27.3, 6.02, -21.4)))
	k.bx("maho", 26.9, 5.94, -21.46, 27.7, 6.02, -21.34, 0.01)
	z.dust(Vector3(22.5, 3.6, -33.0), Vector3(13.0, 5.0, 12.0), 260, Color(1.0, 0.93, 0.80), 0.010)
	for q: Array in [[22.7, 5.9, -33.0], [22.7, 5.9, -19.0], [17.6, 5.6, -25.6]]:
		k.put(Parts.glass_lamp(k, 6.9 - float(q[1]), 1.2, "g.amber", "iron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 6.62, q[2])))
		z.omni(Vector3(q[0], float(q[1]) - 0.5, q[2]), WARM, 1.9, 10.0, {"role": "eve", "by": 0.35, "nogi": true, "shadow": float(q[2]) < -30.0})
	z.area(Vector3(22.5, 6.5, -20.0), Vector3(0, -1, 0), 12.0, 14.0, Color(1.0, 0.95, 0.84), 0.16, 9.0, {"role": "day", "nogi": true, "spec": 0.2})
	z.probe(Vector3(21.95, 3.6, -26.0), Vector3(14.3, 7.6, 28.4), {"interior": true, "box": true, "ambc": Color(0.86, 0.82, 0.76), "ambe": 0.40, "off": Vector3(0, 0.6, 0)})
	z.thing({"id": "granary.dunes", "p": Vector3(24.6, 1.8, -26.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "granary.samples", "p": Vector3(19.0, 0.9, -28.3), "kind": "take", "reach": 2.0})
	z.thing({"id": "granary.owl", "p": Vector3(27.3, 6.1, -21.4), "kind": "look", "reach": 7.0})
	z.thing({"id": "granary.posts", "p": Vector3(23.4, 2.0, -26.0), "kind": "read", "reach": 2.4})


static func owl(k: Cd) -> String:
	if k.has_part("owl"):
		return "owl"
	var p := k.piece("owl", 40.0)
	p.ball("wo.#d8b98a", Vector3(0, 0.13, 0), 0.105, 14, 1.35)
	p.ball("wo.#e9d9ba", Vector3(0, 0.30, 0.01), 0.090, 14, 0.95)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, s * 0.42), Vector3(s * 0.036, 0.305, 0.066)))
		p.lathe_z("pt.wh", Vector3.ZERO, 0.046, 0.012, 14)
		p.lathe_z("gz.go", Vector3(0, 0, 0.012), 0.021, 0.006, 12)
		p.lathe_z("obs", Vector3(0, 0, 0.018), 0.012, 0.004, 10)
		p.pop()
		p.tube("wo.#a97c4c", PackedVector3Array([Vector3(s * 0.05, 0.36, 0.02), Vector3(s * 0.075, 0.425, 0.01)]), [0.022, 0.003], 6, true)
		p.push(Transform3D(Basis(Vector3.BACK, s * 0.12) * Basis.from_scale(Vector3(0.35, 1.0, 0.8)), Vector3(s * 0.098, 0.13, -0.01)))
		p.ball("wo.#a97c4c", Vector3.ZERO, 0.10, 12, 1.4)
		p.pop()
		p.tube("gz.oc", PackedVector3Array([Vector3(s * 0.035, 0.02, 0.05), Vector3(s * 0.035, 0.0, 0.085)]), 0.010, 5, true)
	p.tube("gz.oc", PackedVector3Array([Vector3(0, 0.30, 0.095), Vector3(0, 0.275, 0.118)]), [0.012, 0.002], 6, true)
	return "owl"


## the front of it: braids of maize from under the eaves to the height of a man's knee, five colours in stepped diamonds
static func _maize(z: Node3D, k: Cd) -> void:
	var st: Dictionary = {"lean": 0.0, "foot": [["poly", 1.1, 0.12]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.72, "line": "cu.bk", "end": "pt.go"}, "cap": "cu.bk", "crest": ""}
	var out: Array = []
	for x: float in [-5.4, -1.8, 1.8, 5.4]:
		out.append({"x": x, "y": 4.35, "w": 1.35, "h": 1.75, "head": "round", "n": 8, "orders": [[0.12, -0.03, "cu.bk"]], "rev": "pt.#ece5d6", "deep": 0.4, "sill": "cu.gy"})
	Shell.block(z, Cd.rect2(14.3, -40.8, 29.6, -11.2), 0.0, 8.4, st, {0: out}, {"gold": "", "doors": {"yard.yard": {"head": "flat", "orders": [[0.30, -0.10, "maho"], [0.10, -0.05, "gz.go"]], "rev": "maho", "sill": ""}}})
	Roofs.life(z, Rect2(15.0, -40.0, 13.8, 28.0), 7.8, 34, {"kinds": ["dry", "dry", "dry", "birds", "catch", "chim"], "fill": 0.8, "hue": "go"})
	var hue := ["#e8b437", "#b4392a", "#3c2a5e", "#efe3c0", "#d9742c"]
	for j in 5:
		var p := k.piece("braid_%d" % j, 46.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 90 + j
		p.tube("husk", PackedVector3Array([Vector3(0, 0.0, 0.02), Vector3(0.01, -0.55, 0.05), Vector3(0, -1.12, 0.03)]), [0.030, 0.040, 0.022], 6, true)
		for i in 14:      # the cobs, left and right by turns, each a little out from the wall
			var a := (0.50 if i % 2 else -0.50) + rng.randf_range(-0.14, 0.14)
			var y := -0.03 - 0.071 * i
			p.push(Transform3D(Basis(Vector3.BACK, a) * Basis(Vector3.RIGHT, -0.34 + rng.randf_range(-0.10, 0.10)), Vector3(0.026 * signf(a), y, 0.062)))
			p.lathe("sd." + str(hue[j]), PackedVector2Array([v2(0.0, -0.225), v2(0.019, -0.210), v2(0.033, -0.14), v2(0.038, -0.05), v2(0.032, 0.0)]), 7)
			p.lathe("husk", PackedVector2Array([v2(0.036, -0.022), v2(0.030, 0.018), v2(0.012, 0.055), v2(0.0, 0.062)]), 6)
			p.pop()
	var L := 29.0
	var n := 90
	k.push(Cd.wall_frame(v2(14.3, -40.6), v2(14.3, -11.4), v2(0, -26), 0.0))      # (x runs south)
	for row in 6:
		var y := 1.28 + 1.03 * (row + 1)
		k.bx("maho", 0.1, y + 0.01, 0.0, L + 0.1, y + 0.06, 0.06, 0.0) if row < 3 else null
		for s: Array in ([[0.1, 12.95], [16.25, L + 0.1]] if row < 3 else [[0.1, L + 0.1]]):
			k.bx("maho", s[0], y + 0.01, 0.0, s[1], y + 0.06, 0.07, 0.0)
		for i in n:
			var x := 0.28 + (L - 0.36) * i / (n - 1.0)
			if row < 3 and x > 12.85 and x < 16.35:
				continue
			# stepped diamonds: how many steps from the nearest middle
			var u := absf(fposmod(x + 0.0, 5.8) - 2.9) / 0.483
			var v := absf(row - 2.5)
			var ring := int(u / 1.0 + v * 1.55)
			var j: int = [1, 0, 3, 2, 4, 0, 1, 2, 3, 0][ring % 10]
			k.put("braid_%d" % j, Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 5.0 + row)), Vector3(x, y, 0.03)))
			var w := (L - 0.36) / (n - 1.0) * 0.5
			k.quad("sd." + str(hue[j]), Vector3(x - w, y - 1.02, 0.012), Vector3(x + w, y - 1.02, 0.012), Vector3(x + w, y, 0.012), Vector3(x - w, y, 0.012), Vector3.BACK)
	k.pop()
	z.thing({"id": "granary.front", "p": Vector3(14.0, 2.4, -31.0), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ the laundry
static func foam(k: Cd, c: Vector3, a: float, b: float, h: float, sd: float, key := "suds") -> void:
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		for i in 37:
			var g := TAU * i / 36.0
			var q := pow(cos(t * PI * 0.5), 0.55)
			var bump := 1.0 + 0.13 * sin(g * 3.0 + sd + t * 2.0) + 0.09 * sin(g * 5.0 - sd * 2.0 + t * 7.0) + 0.05 * absf(sin(g * 8.0 + t * 11.0 + sd))
			row.append(c + Vector3(cos(g) * a * q * bump, h * sin(t * PI * 0.5) * (1.0 + 0.10 * sin(g * 2.0 + sd) + 0.05 * sin(g * 7.0 + t * 6.0)) if j < 12 else h, sin(g) * b * q * bump))
		rows.append(row)
	k.sheet(key, rows, true, -1.0)


static func tub(k: Cd, r: float, h: float) -> String:
	var nm := "tub_%d_%d" % [int(r * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("plank", PackedVector2Array([v2(r * 0.92, 0.0), v2(r, h), v2(r - 0.05, h), v2(r * 0.90, 0.12), v2(0.0, 0.12)]), 36)
	p.lathe("suds", PackedVector2Array([v2(r - 0.055, h * 0.80), v2(r * 0.5, h * 0.82), v2(0.0, h * 0.81)]), 36)      # (what is in it)
	for y: float in [0.12, 0.5, 0.86]:
		var w := lerpf(r * 0.92, r, y)
		p.lathe("copp", PackedVector2Array([v2(w - 0.004, h * y - 0.028), v2(w + 0.012, h * y - 0.024), v2(w + 0.012, h * y + 0.024), v2(w - 0.002, h * y + 0.028)]), 36)
	return nm


static func _laundry(z: Node3D, k: Cd) -> void:
	var win: Array = []
	for x: float in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		win.append({"x": x, "y": 3.72, "w": 1.9, "h": 0.86, "head": "flat", "orders": [[0.09, -0.03, "pt.wh"]], "rev": "pt.wh", "deep": 0.5, "open": true, "sill": "pt.wh", "lamp": [Color(0.92, 0.97, 1.0), 2.2, 11.0, 2.0]})
	var r := Rooms.dress(z, "yard.laundry", {"floor": {"key": "cu.gy", "border": [[0.5, "cu.sl"]]}, "bands": [[0.0, 0.14, "cu.sl"], [0.14, 1.5, "pt.#2a66a8"], [1.5, 1.56, "cal"], [1.56, 99.0, "pt.wh"]], "door": {"s": {"head": "flat", "orders": [[0.17, -0.03, "pt.#2a66a8"]], "rev": "pt.wh"}},
		"ceil": {"k": "beams", "beam": "pt.wh", "bracket": "pt.wh", "gold": "pt.#2a66a8", "gap": 1.8, "board": "pt.#dfe9ee", "h": 0.30, "w": 0.22}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	# along the north wall the troughs, water running from one to the next
	for j in 5:
		var x := -28.0 + 3.1 * j
		var y := 0.90 - 0.07 * j
		k.bx("cu.wh", x, 0.0, -39.9, x + 2.9, y, -39.72, 0.02, "b")
		k.bx("cu.wh", x, 0.0, -38.95, x + 2.9, y, -38.77, 0.02, "b")
		k.bx("cu.wh", x, 0.0, -39.75, x + 0.18, y, -38.93, 0.02, "b")
		k.bx("cu.wh", x + 2.72, 0.0, -39.75, x + 2.9, y - 0.05, -38.93, 0.02, "b")
		k.flat("wa.run", Cd.rect2(x + 0.17, -39.74, x + 2.73, -38.94), y - 0.06)
		k.sol_box(x, 0.0, -39.9, x + 2.9, y, -38.77)
		if j % 2 == 0:
			foam(k, Vector3(x + 1.9, y - 0.08, -39.33), 0.72, 0.34, 0.34, j * 1.3)
		for i in 2:      # washboards
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(x + 0.7 + 1.5 * i, y - 0.04, -38.96)))
			k.bx("plank", -0.2, 0.0, -0.02, 0.2, 0.52, 0.02, 0.004)
			for q in 8:
				k.bx("plank", -0.17, 0.05 + 0.055 * q, 0.02, 0.17, 0.075 + 0.055 * q, 0.034, 0.0)
			k.pop()
	var f := Flow.new()
	f.arc(Vector3(-27.86, 1.52, -39.33), Vector3(0.5, 0.0, 0.0), 0.84, 0.024, 0.05)
	f.arc(Vector3(-27.86, 1.52, -39.12), Vector3(0.5, 0.0, 0.0), 0.84, 0.024, 0.05)
	f.build(z, "Troughs", {"rate": 1.4, "far": 40.0})
	for w: float in [-39.33, -39.12]:
		k.tube("copp", PackedVector3Array([Vector3(-28.98, 1.55, w), Vector3(-28.1, 1.55, w), Vector3(-27.88, 1.50, w)]), 0.035, 8)
	# six tubs, each with its own mountain
	var hues := [0.0, 1.1, 2.7, 3.9, 5.2, 6.6]
	for j in 6:
		var c := Vector3(-23.6 + 4.1 * (j % 3), 0.0, -35.6 + 4.5 * (j / 3))
		k.put(tub(k, 1.05, 0.86), Transform3D(Basis(Vector3.UP, hues[j]), c))
		k.sol_cyl(c, 1.08, 1.4)
		var h: float = [0.85, 1.45, 0.62, 1.15, 0.72, 1.62][j]
		foam(k, c + Vector3(0, 0.70, 0), 1.10, 1.10, h, hues[j])
		foam(k, c + Vector3(0.32 * cos(hues[j]), 0.70 + h * 0.55, 0.32 * sin(hues[j])), 0.62, 0.60, h * 0.62, hues[j] + 2.0)
		for i in 2:      # what is in it: an arm of crimson, a corner of gold
			var a: float = hues[j] * 2.0 + i * 2.6
			k.tube(["sk.cr", "sk.go", "sk.tq", "tow.1", "sk.vi", "sk.sf"][(j + i * 2) % 6], PackedVector3Array([c + Vector3(cos(a) * 0.7, 0.85, sin(a) * 0.7), c + Vector3(cos(a) * 1.02, 0.95, sin(a) * 1.02), c + Vector3(cos(a) * 1.10, 0.70, sin(a) * 1.10), c + Vector3(cos(a) * 1.12, 0.36, sin(a) * 1.12)]), [0.08, 0.10, 0.09, 0.05], 8, true)
		k.tube("bamb", PackedVector3Array([c + Vector3(-0.3, 0.8, 0.2), c + Vector3(-0.9 + 0.3 * j, 2.3, 0.6)]), 0.024, 7, true)
	# one has gone over, and nobody has the heart to stop it: down the side, over the floor, a tongue of it toward the door
	foam(k, Vector3(-14.5, -0.05, -31.0), 1.9, 1.35, 0.85, 1.7)
	foam(k, Vector3(-13.4, -0.05, -32.2), 1.2, 0.9, 0.42, 4.1)
	foam(k, Vector3(-12.5, -0.05, -32.8), 0.6, 0.45, 0.20, 0.6)
	# the coppers, in a range of brick against the west wall
	k.bx("brkr", -29.0, 0.0, -36.9, -27.3, 0.95, -28.4, 0.03, "bw")
	k.bx("cu.gy", -29.0, 0.95, -37.0, -27.2, 1.03, -28.3, 0.02, "bw")
	k.sol_box(-29.0, 0.0, -37.0, -27.2, 1.4, -28.3)
	for j in 3:
		var c := Vector3(-28.1, 1.03, -35.4 + 2.75 * j)
		k.push(Transform3D(Basis.IDENTITY, c))
		k.lathe("copp", PackedVector2Array([v2(0.74, 0.0), v2(0.80, 0.18), v2(0.82, 0.42), v2(0.86, 0.46), v2(0.84, 0.50), v2(0.78, 0.46), v2(0.74, 0.20)]), 36)
		k.lathe("wa.milk", PackedVector2Array([v2(0.77, 0.34), v2(0.0, 0.34)]), 30)
		k.pop()
		foam(k, c + Vector3(0.15, 0.30, 0.1), 0.52, 0.46, 0.22 + 0.10 * j, j * 2.2)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-27.28, 0.16, c.z)))
		k.plate("g.ember", Cd.outline("round", 0.62, 0.52, 8), 0.004)
		k.mould("iron", Cd.outline("round", 0.62, 0.52, 8), Cd.prof_flat(0.0, 0.08, 0.05, 0.01), false)
		for i in 4:
			k.bx("iron", -0.22 + 0.13 * i, 0.0, 0.03, -0.20 + 0.13 * i, 0.44, 0.05, 0.0)
		k.pop()
		Garden.steam(z, c + Vector3(0, 0.5, 0), 0.7, {"n": 12, "size": 1.3, "up": 0.5, "a": 0.10, "life": 4.0, "far": 30.0})
	k.tube("brkr", PackedVector3Array([Vector3(-28.7, 1.0, -37.4), Vector3(-28.7, 5.0, -37.4)]), 0.30, 8)
	z.omni(Vector3(-26.4, 0.6, -32.6), Color(1.0, 0.44, 0.16), 1.6, 4.5, {"nogi": true})
	# the mangle: two rollers as thick as a man, a wheel to turn them
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-13.0, 0.0, -37.4)))
	for s: float in [-1.0, 1.0]:
		k.bx("maho", s * 1.15 - 0.10, 0.0, -0.42, s * 1.15 + 0.10, 1.95, 0.42, 0.03, "b")
	k.bx("maho", -1.25, 1.88, -0.18, 1.25, 2.12, 0.18, 0.03)
	for y: float in [0.86, 1.36]:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, y, 0)))
		k.lathe("plank", PackedVector2Array([v2(0.0, -1.05), v2(0.235, -1.05), v2(0.235, 1.05), v2(0.0, 1.05)]), 26)
		k.pop()
	k.bx("mu.wh", -0.8, 1.085, -0.9, 0.8, 1.125, 0.95, 0.0)
	k.quad("mu.wh", Vector3(-0.8, 0.30, 0.955), Vector3(0.8, 0.30, 0.955), Vector3(0.8, 1.12, 0.952), Vector3(-0.8, 1.12, 0.952), Vector3.BACK)
	k.put(k.wheel_part("lq.cr", 8, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.72), Vector3(1.27, 1.36, 0)))
	k.sol_box(-1.3, 0.0, -0.5, 1.45, 2.1, 0.5)
	k.pop()
	# ironing, folding, and who gets what
	for j in 2:
		var w := -28.4
		var x := -23.4 + 5.4 * j
		k.bx("plank", x - 1.9, 0.86, w - 0.55, x + 1.9, 0.92, w + 0.55, 0.01)
		k.bx("mu.wh", x - 1.85, 0.92, w - 0.52, x + 1.85, 0.945, w + 0.52, 0.0)
		for q: Array in [[-1.75, -0.42], [1.75, -0.42], [-1.75, 0.42], [1.75, 0.42]]:
			k.bx("maho", x + float(q[0]) - 0.05, 0.0, w + float(q[1]) - 0.05, x + float(q[0]) + 0.05, 0.86, w + float(q[1]) + 0.05, 0.01, "b")
		k.sol_box(x - 1.9, 0.0, w - 0.55, x + 1.9, 1.2, w + 0.55)
		for i in 6:
			for q in 3 + (i * 5 + j) % 4:
				k.bx(["mu.wh", "tow.0", "mu.cm", "da.cr", "tow.2", "mu.tq"][(i + j) % 6], x - 1.7 + 0.58 * i, 0.945 + 0.052 * q, w - 0.42 + 0.02 * sin(q * 9.0), x - 1.26 + 0.58 * i, 0.993 + 0.052 * q, w - 0.02 + 0.02 * sin(q * 9.0), 0.012)
		for i in 2:      # irons
			k.push(Transform3D(Basis(Vector3.UP, 0.5 + i), Vector3(x + 0.3 + 0.7 * i, 0.95, w + 0.30)))
			k.prism("iron", PackedVector2Array([v2(-0.055, -0.09), v2(0.055, -0.09), v2(0.055, 0.02), v2(0.0, 0.13), v2(-0.055, 0.02)]), 0.0, 0.055, {})
			k.tube("maho", PackedVector3Array([Vector3(0, 0.05, -0.06), Vector3(0, 0.13, -0.05), Vector3(0, 0.13, 0.05), Vector3(0, 0.05, 0.06)]), 0.012, 6)
			k.pop()
	Sets.shelves(z, r, 2, -8.6, -2.4, 2.2, ["cloth", "cloth", "boxes"], {"wood": "pt.wh", "d": 0.5})
	# lines from wall to wall under the ceiling, sheets on them like the inside of a cloud
	for j in 3:
		var w: float = [-33.4, -29.9, -37.0][j]
		k.tube("rope", PackedVector3Array([Vector3(-28.9, 4.45, w), Vector3(-20.0, 4.30, w), Vector3(-11.1, 4.45, w)]), 0.010, 4)
		for i in 7:
			var x := -26.6 + 2.35 * i
			var h := 1.05 + 0.35 * sin(i * 2.0 + j)
			var key: String = ["mu.wh", "mu.wh", "tow.1", "mu.wh", "mu.#bcd4e6"][(i * 2 + j) % 5]
			Parts.cloth(k, key, 1.7, h, 9, 8, func(u: float, v: float) -> Vector3: return Vector3(x + (u - 0.5) * 1.7, 4.33 - v * h, w + 0.05 * sin(u * 8.0 + i) * v + 0.02), true, true)
	# bubbles: they go up from the tubs and find the door
	_bubbles(z, Vector3(-19.5, 1.9, -33.4), Vector3(6.0, 0.4, 3.4), 70, Vector3(0.12, 0.10, 0.02))
	_bubbles(z, Vector3(-11.6, 1.4, -33.0), Vector3(0.8, 0.6, 0.6), 16, Vector3(0.42, 0.13, 0.0))
	for q: Array in [[-24.0, -32.0], [-16.0, -34.6]]:
		k.put(Parts.glass_lamp(k, 1.1, 1.2, "g.amber", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.72, q[1])))
		z.omni(Vector3(q[0], 3.3, q[1]), Color(1.0, 0.88, 0.70), 1.5, 9.0, {"role": "eve", "by": 0.25, "nogi": true})
	z.probe(Vector3(-20.0, 2.6, -33.0), Vector3(18.4, 5.6, 14.4), {"interior": true, "box": true, "ambc": Color(0.78, 0.88, 1.0), "ambe": 0.52, "off": Vector3(0, 0.6, 0)})
	z.thing({"id": "laundry.foam", "p": Vector3(-14.8, 1.0, -31.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "laundry.mangle", "p": Vector3(-13.0, 1.3, -36.8), "kind": "use", "reach": 2.2})
	z.thing({"id": "laundry.linen", "p": Vector3(-23.4, 1.1, -28.6), "kind": "look", "reach": 2.4})
	z.thing({"id": "laundry.coppers", "p": Vector3(-27.4, 1.3, -32.6), "kind": "look", "reach": 2.6})


static func _bubbles(z: Node3D, c: Vector3, half: Vector3, n: int, way: Vector3) -> void:
	var g := GPUParticles3D.new()
	g.name = "Bubbles"
	g.amount = n
	g.lifetime = 9.0
	g.preprocess = 9.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = half
	m.direction = way.normalized()
	m.spread = 24.0
	m.initial_velocity_min = way.length() * 0.6
	m.initial_velocity_max = way.length() * 1.5
	m.gravity = Vector3.ZERO
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.05
	m.turbulence_noise_scale = 1.6
	m.scale_min = 0.25
	m.scale_max = 1.0
	g.process_material = m
	var s := SphereMesh.new()
	s.radius = 0.055
	s.height = 0.110
	s.radial_segments = 16
	s.rings = 8
	s.material = z.mats.mat("bubb")
	g.draw_pass_1 = s
	g.position = c
	g.layers = z.layers()
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_aabb = AABB(-half - Vector3(4, 2, 4), half * 2.0 + Vector3(8, 6, 8))
	g.visibility_range_end = 40.0
	z.add_child(g)


# ------------------------------------------------------------------ the street indoors
const LEFT := -21.4                      # the two sides of the street
const RIGHT := -18.6
const EAVE := 5.5
const COAT := ["pt.#c4573a", "pt.#2f8f8a", "pt.#e0b03c", "pt.#7a4a86", "pt.#6f9a4a", "pt.#d97f9a", "pt.#3f6fa8", "pt.#dcd2bc", "pt.#d9742c", "pt.#4f8f6a", "pt.#b8384a", "pt.#8fb6c6"]


static func _families(z: Node3D, k: Cd) -> void:
	var r := Rooms.dress(z, "yard.families", {"bands": [[0.0, 0.14, "cu.gy"], [0.14, 99.0, "pt.#ece5d6"]], "door": PLAIN}, {"win": {1: [-14.333, -9.0, -3.667, 3.667, 9.0, 14.333].map(func(x: float) -> Dictionary:      # (each loft on that side looks out over the yard)
		return {"x": x, "y": 3.34, "w": 0.82, "h": 1.02, "head": "round", "n": 8, "orders": [[0.09, -0.03, "pt.wh"]], "rev": "pt.wh", "deep": 0.4, "fill": "ja.wh", "fill_d": 0.2, "pic": false, "shut": true, "sill": "maho", "lamp": [DAY, 0.9, 5.0]})}})
	k.sol_floor(r["poly"], 0.0)
	k.flat("cobb", Cd.rect2(LEFT, 10.0, RIGHT, 44.0), 0.004)
	k.flat("cobb", Cd.rect2(RIGHT, 26.0, -11.0, 28.0), 0.004)
	Flow.ribbon(k, "cu.gy", PackedVector2Array([v2(-20.0, 10.0), v2(-20.0, 44.0)]), 0.36, 0.010)
	for q: Array in [[-29.0, 10.0, LEFT, 44.0], [RIGHT, 10.0, -11.0, 26.0], [RIGHT, 28.0, -11.0, 44.0]]:
		k.flat("plank", Cd.rect2(q[0], q[1], q[2], q[3]), 0.006)
		k.flat("plank", Cd.rect2(q[0], q[1], q[2], q[3]), EAVE, false)
	k.flat("plank", Cd.rect2(RIGHT, 26.0, -11.0, 28.0), 2.85, false)
	# the light of the street comes in along its whole ridge
	for s: float in [-1.0, 1.0]:
		var x := -20.0 + s * 1.4
		k.quad("win", Vector3(x, 5.62, 10.0), Vector3(x, 5.62, 44.0), Vector3(-20.0, 6.45, 44.0), Vector3(-20.0, 6.45, 10.0), Vector3(-s * 0.5, -1, 0))
		k.bx("maho", minf(x, x - s * 0.12), EAVE - 0.18, 10.0, maxf(x, x - s * 0.12), 5.66, 44.0, 0.0, "ns")
	for j in 18:
		var w := 10.05 + 2.0 * j - (0.1 if j == 17 else 0.0)
		for s: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(-20.0 + s * 1.4, 5.58, w), Vector3(-20.0, 6.41, w)]), 0.035, 5)
		k.bx("maho", LEFT, 5.40, w - 0.06, RIGHT, 5.54, w + 0.06, 0.01, "ew") if j % 2 == 0 else null
	k.tube("maho", PackedVector3Array([Vector3(-20.0, 6.42, 10.0), Vector3(-20.0, 6.42, 44.0)]), 0.05, 6)
	for w: float in [10.0, 44.0]:
		k.face("pt.#ece5d6", PackedVector3Array([Vector3(LEFT, 5.5, w), Vector3(RIGHT, 5.5, w), Vector3(-20.0, 6.5, w)]), Vector3(0, 0, 1.0 if w < 20.0 else -1.0))
	for j in 5:
		z.area(Vector3(-20.0, 5.7, 13.4 + 6.8 * j), Vector3(0, -1, 0), 2.4, 6.4, DAY, 1.5, 9.0, {"role": "day", "nogi": true, "fog": 0.8, "spec": 0.3})
	# over it on the roof: a ridge of panes
	for s: float in [-1.0, 1.0]:
		k.quad("glass", Vector3(-20.0 + s * 1.5, 7.0, 10.4), Vector3(-20.0 + s * 1.5, 7.0, 44.2), Vector3(-20.0, 7.9, 44.2), Vector3(-20.0, 7.9, 10.4), Vector3(s, 1, 0))
		k.quad("win.o", Vector3(-20.0 + s * 1.46, 6.98, 10.4), Vector3(-20.0 + s * 1.46, 6.98, 44.2), Vector3(-20.0, 7.86, 44.2), Vector3(-20.0, 7.86, 10.4), Vector3(s, 1, 0)) if z.mats.SPEC.has("win.o") else null
	for j in 12:
		for s: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(-20.0 + s * 1.5, 7.02, 10.4 + 3.07 * j), Vector3(-20.0, 7.93, 10.4 + 3.07 * j)]), 0.04, 5)
	k.tube("maho", PackedVector3Array([Vector3(-20.0, 7.93, 10.3), Vector3(-20.0, 7.93, 44.3)]), 0.05, 6, true)
	# twelve houses: six on the west, three and three on the east with the passage between
	var n := 0
	for j in 6:
		_house(z, k, n, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(LEFT, 0.0, 10.0 + 34.0 / 6.0 * (j + 0.5))), 34.0 / 6.0, 7.6)
		n += 1
	for j in 6:
		_house(z, k, n, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(RIGHT, 0.0, (10.0 if j < 3 else 28.0) + 16.0 / 3.0 * ((j % 3) + 0.5))), 16.0 / 3.0, 7.6)
		n += 1
	# the passage's own walls, coats and boots in it
	for w: float in [26.0, 28.0]:
		var L := k.on_wall(v2(RIGHT, w), v2(-11.0, w), v2(-14, 27), 0.0)
		k.skin("pt.#6f9a4a", 0.0, L, 0.0, 1.1, [], 0.012)
		k.skin("pt.#ece5d6", 0.0, L, 0.0, 2.85, [])
		k.bx("maho", 0.6, 1.72, 0.0, L - 0.6, 1.80, 0.03, 0.005)
		for i in 9:
			var x := 0.9 + (L - 1.8) * i / 8.0
			k.tube("brass", PackedVector3Array([Vector3(x, 1.76, 0.02), Vector3(x, 1.74, 0.10), Vector3(x, 1.79, 0.13)]), 0.010, 5, true)
			if (i + int(w)) % 3 != 0:
				k.put(Craft.robe(k, ["wo.#8a5a3a", "wo.#5a6a7a", "wo.#a83a3a", "wo.#6a7a4a"][i % 4], "sk.go", 1.05), Transform3D(Basis(Vector3.UP, 0.1 * sin(i * 3.0)), Vector3(x, 1.76, 0.14)))
			else:
				k.put(Sets.boots(k, ["cr", "bl", "br"][i % 3]), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.22)))
		k.pop()
	# washing from house to house, the whole length of it
	for j in 7:
		k.put(Roofs._line(k, j % 4), Transform3D(Basis(Vector3.UP, 0.18 * sin(j * 2.0)).scaled(Vector3(0.62, 0.8, 1.0)), Vector3(-20.0, 2.35 + 0.25 * (j % 3), 12.6 + 4.7 * j)))
	# its two ends: a tap, and the wall that is the children's
	k.push(Cd.wall_frame(v2(LEFT, 10.0), v2(RIGHT, 10.0), v2(-20, 20), 0.0))
	k.skin("pt.#3f6fa8", 0.0, 2.8, 0.0, 5.5, [], 0.01)
	k.bx("cu.gy", 0.5, 0.0, 0.0, 2.3, 0.62, 0.62, 0.03, "b")
	k.flat("wa.tarn", Cd.rect2(0.62, 0.02, 2.18, 0.50), 0.63)
	k.sol_box(0.5, 0.0, 0.0, 2.3, 0.65, 0.62)
	k.lathe_z("gz.go", Vector3(1.4, 1.42, 0.0), 0.30, 0.05, 26)
	k.lathe_z("gz.cr", Vector3(1.4, 1.42, 0.05), 0.20, 0.03, 22)
	k.tube("brass", PackedVector3Array([Vector3(1.4, 1.42, 0.05), Vector3(1.4, 1.44, 0.26), Vector3(1.4, 1.34, 0.30)]), [0.035, 0.030, 0.036], 8)
	k.put(Parts.butter_lamps(k, 1.2, 7, 2), Transform3D(Basis.IDENTITY, Vector3(1.4, 2.3, 0.22)))
	k.bx("maho", 0.6, 2.24, 0.0, 2.2, 2.30, 0.5, 0.01)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(-20.0, 1.32, 10.30), Vector3(0.0, -0.2, 0.0), 0.63, 0.016, 0.022)
	f.build(z, "Tap", {"rate": 1.2, "far": 30.0})
	z.omni(Vector3(-20.0, 2.7, 10.9), WARM, 0.8, 4.0, {"nogi": true})
	k.push(Cd.wall_frame(v2(LEFT, 44.0), v2(RIGHT, 44.0), v2(-20, 20), 0.0))
	k.skin("pt.#3b4148", 0.0, 2.8, 0.0, 5.5, [], 0.01)
	k.piece_of("pi.chalk", Vector3(0.0, 0.14, 0.016), Vector3(2.8, 0.14, 0.016), Vector3(2.8, 2.04, 0.016), Vector3(0.0, 2.04, 0.016), Rect2(0, 0, 1, 1))
	k.pop()
	z.area(Vector3(-20.0, 3.4, 42.6), Vector3(0, -0.5, 1), 1.6, 0.8, DAY, 0.8, 4.0, {"role": "day", "nogi": true, "spec": 0.1})
	# hopscotch, a ball, a kite that has been up there since the spring
	for j in 7:
		var q := v2(-20.35 if j % 3 == 1 else (-19.65 if j % 3 == 2 else -20.0), 36.0 + 0.52 * (j - (1 if j % 3 == 2 else 0)))
		k.band("pt.wh", Cd.moved(Cd.rect2(-0.24, -0.24, 0.24, 0.24), q), Cd.moved(Cd.rect2(-0.215, -0.215, 0.215, 0.215), q), 0.016)
	k.ball("wo.#c2453a", Vector3(-20.9, 0.11, 33.8), 0.11, 14)
	k.push(Transform3D(Basis(Vector3.BACK, 0.7) * Basis(Vector3.RIGHT, 0.5), Vector3(-19.2, 5.15, 22.4)))
	for s: float in [-1.0, 1.0]:
		k.face("pp.#d9483a", PackedVector3Array([Vector3(0, 0.34, 0), Vector3(-0.26, 0, 0), Vector3(0.26, 0, 0)]), Vector3(0, 0, s))
		k.face("pp.#e8b23c", PackedVector3Array([Vector3(0, -0.42, 0), Vector3(-0.26, 0, 0), Vector3(0.26, 0, 0)]), Vector3(0, 0, s))
	k.tube("sk.tq", PackedVector3Array([Vector3(0, -0.42, 0), Vector3(0.12, -0.8, 0.05), Vector3(-0.05, -1.2, 0.0), Vector3(0.1, -1.6, 0.05)]), 0.010, 4)
	k.pop()
	for j in 6:
		var w := 13.0 + 5.7 * j
		z.omni(Vector3(-20.0, 3.3, w), WARM, 1.3, 7.0, NIGHT)
	z.probe(Vector3(-20.0, 3.1, 27.0), Vector3(18.4, 6.8, 34.4), {"interior": true, "box": true, "ambc": Color(0.92, 0.88, 0.82), "ambe": 0.46, "off": Vector3(0, 0.2, 0)})
	z.thing({"id": "families.chalk", "p": Vector3(-20.0, 1.1, 43.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "families.tap", "p": Vector3(-20.0, 1.3, 10.4), "kind": "use", "reach": 2.0})
	z.thing({"id": "families.kite", "p": Vector3(-19.2, 5.1, 22.4), "kind": "look", "reach": 5.0})


## one of them: fr stands in the street at the middle of its front, +z out into the street; w wide, d deep
static func _house(z: Node3D, k: Cd, n: int, fr: Transform3D, w: float, d: float) -> void:
	var hue: String = COAT[(n * 5) % 12]
	var s := 1.0 if n % 2 == 0 else -1.0      # the door left or right
	k.push(fr)
	var door := {"s": s * w * 0.24, "w": 1.0, "h": 2.05, "head": "flat", "orders": [[0.13, -0.035, "pt.bk"]], "rev": "pt.wh", "deep": 0.32, "sill": ""}
	var win := {"s": -s * w * 0.20, "y": 1.02, "w": 1.15, "h": 1.10, "head": "flat", "orders": [[0.11, -0.035, "pt.bk"]], "rev": "pt.wh", "deep": 0.32, "sill": "maho"}
	var loft := {"s": -s * w * 0.06, "y": 3.55, "w": 0.85, "h": 0.95, "head": "round" if n % 3 == 0 else "flat", "n": 8, "orders": [[0.10, -0.03, "pt.wh"]], "rev": "pt.wh", "deep": 0.32, "sill": "maho"}
	var holes := [Cd.hole(door), Cd.hole(win), Cd.hole(loft)]
	k.skin(hue, -w * 0.5, w * 0.5, 0.0, EAVE, holes)
	k.skin("pt.#5a4a3e", -w * 0.5, w * 0.5, 0.0, 0.42, [PackedVector2Array([v2(s * w * 0.24 - 0.64, 0.0), v2(s * w * 0.24 - 0.64, 0.42), v2(s * w * 0.24 + 0.64, 0.42), v2(s * w * 0.24 + 0.64, 0.0)])], 0.012)
	for op: Dictionary in [door, win, loft]:
		k.opening(op)
	# its inside face, its sides, its back
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.32)))
	var back := func(op: Dictionary) -> PackedVector2Array:
		var l: PackedVector2Array = Cd.moved(Cd.outline(op["head"], op["w"], op["h"], 8), v2(-float(op["s"]), float(op.get("y", 0.0))))
		return l
	k.skin("pt.#ece5d6", -w * 0.5, w * 0.5, 0.0, EAVE, [back.call(door), back.call(win), back.call(loft)])
	k.pop()
	for q: Array in [[-w * 0.5, s * w * 0.24 - 0.5], [s * w * 0.24 + 0.5, w * 0.5]]:
		k.sol_box(q[0], 0.0, -0.32, q[1], 3.0, 0.0)
	k.sol_box(-w * 0.5, 2.05, -0.32, w * 0.5, 5.4, 0.0)
	for e: float in [-1.0, 1.0]:
		k.quad("pt.#ece5d6", Vector3(e * (w * 0.5 - 0.08), 0, -d), Vector3(e * (w * 0.5 - 0.08), 0, -0.32), Vector3(e * (w * 0.5 - 0.08), EAVE, -0.32), Vector3(e * (w * 0.5 - 0.08), EAVE, -d), Vector3(-e, 0, 0))
		k.sol_box(minf(e * w * 0.5, e * (w * 0.5 - 0.1)), 0.0, -d, maxf(e * w * 0.5, e * (w * 0.5 - 0.1)), 5.4, 0.0)
	for e: float in [-1.0, 1.0]:
		var x := e * (w * 0.5 - 0.10)
		k.quad(hue, Vector3(x, 0, -d), Vector3(x, 0, -0.32), Vector3(x, 1.12, -0.32), Vector3(x, 1.12, -d), Vector3(-e, 0, 0))
		k.bx("pt.bk", minf(x, x - e * 0.02), 1.10, -d, maxf(x, x - e * 0.02), 1.15, -0.32, 0.0, "ns")
	k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (w * 0.5 - 0.10), 0.0, -5.55)))      # (over the bed's foot, what they are proud of)
	k.put(Parts.hanging(k, ["br.wheel", "br.eight", "br.pea", "br.horn", "rugt"][n % 5], 0.86, 0.95, "maho"), Transform3D(Basis.IDENTITY, Vector3(0.0, 1.28, 0.02)))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(-s * (w * 0.5 - 0.10), 0.0, -1.55)))
	for y: float in [1.52, 1.92]:
		k.bx("maho", -0.60, y, 0.0, 0.60, y + 0.035, 0.22, 0.006)
		for i in 7:
			var x := -0.50 + 0.165 * i
			if (n + i) % 3 == 0 and y > 1.7:
				k.put(Parts.jar(k, 0.24, ["gz.go", "gz.tq", "gz.cr", "gz.wh"][(n + i) % 4], "gz.nv"), Transform3D(Basis.IDENTITY, Vector3(x, y + 0.035, 0.12)))
			else:
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3(x, y + 0.035, 0.06)))
				k.lathe_z(["gz.wh", "gz.go", "gz.tq", "gz.wh", "gz.gr"][(n * 2 + i) % 5], Vector3(0, 0.105, 0.0), 0.105, 0.012, 16)
				k.lathe_z(["gz.bl", "gz.cr", "gz.nv", "gz.or", "gz.wh"][(n + i) % 5], Vector3(0, 0.105, 0.012), 0.05, 0.004, 12)
				k.pop()
	k.pop()
	# a brow over the door, a curtain in it, shutters, a box of flowers under each window
	k.put(Shell.brow(k, 1.5, ["cr", "tq", "go", "vi", "gr", "bl"][n % 6]), Transform3D(Basis.IDENTITY, Vector3(s * w * 0.24, 2.22, 0.0)))
	k.put(Parts.drapes(k, ["da.cr", "da.tq", "da.go", "da.vi"][n % 4], 0.98, 2.0, {"line": "mu.cm"}), Transform3D(Basis.IDENTITY, Vector3(s * w * 0.24, 0.02, -0.20)))
	for op: Dictionary in [win, loft]:
		for e: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, e * 0.22), Vector3(float(op["s"]) + e * (float(op["w"]) * 0.5 + 0.13), op["y"], 0.045)))
			k.bx(COAT[(n * 5 + 4) % 12], minf(0.0, e * float(op["w"]) * 0.44), 0.0, 0.0, maxf(0.0, e * float(op["w"]) * 0.44), op["h"], 0.03, 0.005)
			for i in 3:
				k.bx("pt.wh", minf(e * 0.05, e * (float(op["w"]) * 0.44 - 0.05)), 0.12 + 0.32 * i, 0.03, maxf(e * 0.05, e * (float(op["w"]) * 0.44 - 0.05)), 0.32 + 0.32 * i, 0.037, 0.0)
			k.pop()
		k.bx("maho", float(op["s"]) - float(op["w"]) * 0.55, float(op["y"]) - 0.30, 0.02, float(op["s"]) + float(op["w"]) * 0.55, float(op["y"]) - 0.06, 0.24, 0.01)
	k.pop()
	for op: Dictionary in [win, loft]:
		for i in 4:
			var q := fr * Vector3(float(op["s"]) + (i - 1.5) * 0.27, float(op["y"]) - 0.09, 0.13)
			z.grow().put(["cup.cr", "daisy", "poppy", "cup.go", "aster", "cup.pk"][(n + i * 2) % 6], q, INF, 0.62)
	k.push(fr)
	# in it: two beds side by side at the back behind curtains, a loft over them with a ladder, a hearth, a carpet
	k.bx("plank", -w * 0.5 + 0.08, 2.50, -d, w * 0.5 - 0.08, 2.60, -d + 3.3, 0.0, "new")
	k.sol_box(-w * 0.5, 2.45, -d, w * 0.5, 2.60, -d + 3.3)
	k.bx("maho", -w * 0.5 + 0.08, 2.34, -d + 3.12, w * 0.5 - 0.08, 2.52, -d + 3.32, 0.01, "ew")
	for x: float in [-w * 0.5 + 0.15, 0.0, w * 0.5 - 0.15]:
		k.bx("maho", x - 0.06, 0.0, -d + 3.16, x + 0.06, 3.35, -d + 3.28, 0.01, "b")
		k.sol_box(x - 0.06, 0.0, -d + 3.16, x + 0.06, 2.5, -d + 3.28)
	k.tube("maho", PackedVector3Array([Vector3(-w * 0.5 + 0.1, 3.30, -d + 3.22), Vector3(w * 0.5 - 0.9, 3.30, -d + 3.22)]), 0.025, 6)
	k.put(Craft.ladder(k, 3.3, 0.7), Transform3D(Basis.IDENTITY, Vector3(w * 0.5 - 0.55, 0.0, -d + 4.05)))
	for e: float in [-1.0, 1.0]:
		var c := e * w * 0.245
		k.bx("maho", c - w * 0.225, 0.0, -d + 0.06, c + w * 0.225, 0.42, -d + 1.24, 0.02, "bn")
		k.bx(["vt.cr", "vt.bl", "vt.gr", "da.sf"][(n + int(e > 0.0)) % 4], c - w * 0.215, 0.42, -d + 0.08, c + w * 0.215, 0.60, -d + 1.20, 0.05, "b")
		k.put(Parts.cushion(k, "mu.cm", 0.5, 0.36, 0.16, "sk.cr"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c - w * 0.15, 0.60, -d + 0.62)))
		k.sol_box(c - w * 0.225, 0.0, -d, c + w * 0.225, 0.6, -d + 1.24)
	k.put(Parts.rug(k, ["rp.cr", "rp.bl", "rp.gr", "rp.sf"][n % 4], 1.7, 2.3, ["rp.nv", "rp.cr", "rp.go", "rp.tq"][n % 4]), Transform3D(Basis(Vector3.UP, 0.08 * s), Vector3(0.1 * s, 0.012, -2.7)))
	k.put(Parts.tray_table(k, 0.36, 0.34, "copp"), Transform3D(Basis.IDENTITY, Vector3(0.1 * s, 0.02, -2.6)))
	for i in 3:
		var a := i * 2.1 + n
		k.put(Parts.cushion(k, ["da.cr", "da.tq", "da.go", "da.vi", "da.gr"][(n + i) % 5], 0.46, 0.46, 0.13), Transform3D(Basis(Vector3.UP, a), Vector3(0.1 * s + cos(a) * 0.72, 0.02, -2.6 + sin(a) * 0.72)))
	k.put(Parts.jar(k, 0.62, ["gz.tq", "gz.go", "gz.gr"][n % 3], "gz.nv"), Transform3D(Basis.IDENTITY, Vector3(-s * (w * 0.5 - 0.45), 0.0, -0.75)))
	k.put(Parts.arm_lamp(k, "g.amber", "brass"), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (w * 0.5 - 0.09), 1.75, -2.4)))
	k.pop()
	var yaw := fr.basis.get_euler().y
	var list: Array = [["xanadu_common_hearth", -s * (w * 0.5 - 0.62), -3.1, s * 90.0], ["xanadu_common_chest", s * (w * 0.5 - 0.50), -1.35, -s * 90.0]]
	list.append([["xanadu_common_loom", s * (w * 0.5 - 0.75), -3.35, -s * 90.0], ["xanadu_common_scroll_rack", s * (w * 0.5 - 0.42), -3.3, -s * 90.0], ["xanadu_common_table", s * (w * 0.5 - 0.62), -3.3, 90.0], ["xanadu_common_tool_rack", s * (w * 0.5 - 0.36), -3.3, -s * 90.0]][n % 4])
	for q: Array in list:
		z.prop(str(q[0]), fr * Vector3(q[1], 0.006, q[2]), yaw + deg_to_rad(float(q[3])))
	z.omni(fr * Vector3(0.0, 1.9, -2.7), WARM, 1.0, 4.6, {"role": "eve", "by": 0.45, "nogi": true})
