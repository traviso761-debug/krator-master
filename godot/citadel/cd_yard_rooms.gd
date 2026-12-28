extends RefCounted
## THE YARD'S ROOMS (2026-12-25, PLAN.md 2a). The granary: a desert indoors, nine dunes in the nine browns, reds and blacks that grain has, at the angle at which it lies
## still, a path of planks over them; its front is plaited with last year's maize. The laundry: a white room full of steam and hung with sheets. The married servants'
## street, under a roof: twelve houses that are one house twelve times, six of them limed with cochineal and the six across from them with ochre, and at its end the boards on which every child of it has been measured.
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
const PLAIN := {"s": {"head": "flat", "orders": [[0.17, -0.03, "beam.k"]], "rev": "beam.k"}}
const PALE := {"lacquer": "wal", "gold": "brass", "cr": "br", "cloth": "mu.cm", "wood": "wal"}      # the catalogue's pieces, as a yard has them
const LIME := "pt.#cdc3ae"                # lime, some winters old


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
const GRAIN := ["#2a231d", "#bf9c57", "#6a2f22", "#d8caa6", "#3b3e4c", "#a47c50", "#4a3423", "#6b6040", "#8a6446"]      # black barley, millet, red quinoa, white quinoa, blue maize, wheat, buckwheat, lentils, rye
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
		win.append({"x": x, "y": 4.35, "w": 1.35, "h": 1.75, "head": "round", "n": 8, "orders": [[0.12, -0.03, "beam.k"]], "rev": LIME, "deep": 0.5, "open": true, "sill": "beam.k", "lamp": [Color(0.94, 0.97, 1.0), 1.6, 14.0, 1.2]})
	var r := Rooms.dress(z, "yard.granary", {"floor": {"key": "floorw"}, "bands": [[0.0, 0.22, "beam.k"], [0.22, 3.0, "smok.w"], [3.0, 3.16, "beam.k"], [3.16, 99.0, LIME]], "door": PLAIN,
		"ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.87, "board": "smok.w", "h": 0.36, "w": 0.28}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	# timber bins: posts, planks slotted between them, as many as the grain needs
	for q: Array in [[15.0, 21.9, -34.4], [15.0, 21.9, -28.8], [15.0, 21.9, -23.2], [15.0, 21.9, -17.6], [23.5, 28.9, -34.4], [23.5, 28.9, -28.8], [23.5, 28.9, -23.2], [23.5, 28.9, -17.6]]:
		k.bx("smok.w", q[0], 0.0, float(q[2]) - 0.05, q[1], 2.6, float(q[2]) + 0.05, 0.0, "b")
		k.sol_box(q[0], 0.0, float(q[2]) - 0.06, q[1], 2.9, float(q[2]) + 0.06)
		for x: float in [float(q[0]) + 0.1, (float(q[0]) + float(q[1])) * 0.5, float(q[1])]:
			k.bx("beam.k", x - 0.09, 0.0, float(q[2]) - 0.11, x + 0.09, 2.95, float(q[2]) + 0.11, 0.015, "b")
	for j in BINS.size():
		var b: Array = BINS[j]
		var x: float = b[1] if float(b[1]) < 22.0 else b[0]
		var top := 1.05 + 0.25 * ((j * 2) % 3)
		for i in int(top / 0.25 + 0.5):
			k.bx("smok.w", x - 0.035, 0.25 * i + 0.004, float(b[2]) + 0.1, x + 0.035, 0.25 * i + 0.246, float(b[3]) - 0.1, 0.006)
		k.sol_box(x - 0.08, 0.0, b[2], x + 0.08, 2.0, b[3])
		var m: float = (float(b[2]) + float(b[3])) * 0.5
		k.bx("beam.k", x - 0.09, 0.0, m - 0.09, x + 0.09, 2.95, m + 0.09, 0.015, "b")
		# on that post a measure: a pip of horn for every hand of grain, a nail where the year ought to end
		var s := 1.0 if x < 22.0 else -1.0
		for i in 13:
			k.ball("iron" if i == 9 else "horn", Vector3(x + s * 0.095, 0.25 + 0.2 * i, m), 0.022 if i == 9 else 0.013, 7)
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
		k.lathe("bu.#a8916a", PackedVector2Array([v2(0.10, 4.5), v2(0.13, 4.7), v2(0.12, 5.3), v2(0.17, 5.8), v2(0.42, 6.66)]), 14)
		k.lathe("iron", PackedVector2Array([v2(0.105, 4.49), v2(0.125, 4.50), v2(0.125, 4.54), v2(0.105, 4.55)]), 14)
		k.pop()
	# three of them are running
	for q: Array in [[6, "li.honey.f", 0.030], [4, "li.milk.f", 0.026], [7, "li.grain", 0.026]]:
		var b: Array = BINS[q[0]]
		var px: float = float(b[1]) - 2.0
		var pz: float = (float(b[2]) + float(b[3])) * 0.5 - 0.8 + 0.5 * sin(int(q[0]) * 2.1)
		var y0 := _dune(q[0], px, pz)
		k.lathe_at(q[1], v2(px, pz), PackedVector2Array([v2(float(q[2]) * 1.5, y0 - 0.02), v2(q[2], y0 + 0.6), v2(float(q[2]) * 0.9, 4.52)]), 9)
	# the path over them, and the stair up to it
	k.bx("smok.w", 21.92, 2.92, -39.7, 23.48, 3.0, -12.3, 0.0)
	k.sol_box(21.92, 2.86, -39.7, 23.48, 3.0, -12.3)
	for w: float in [-39.6, -37.2, -34.4, -31.6, -28.8, -26.0, -23.2, -20.4, -17.6, -14.8, -12.4]:
		k.bx("beam.k", 21.8, 2.72, w - 0.08, 23.6, 2.92, w + 0.08, 0.01)
		for x: float in [21.86, 23.54]:
			if x < 22.0 and w > -26.5 and w < -23.6:
				continue
			k.bx("beam.k", x - 0.05, 0.0 if absf(w + 26.0) > 1.0 or x > 23.0 else 2.9, w - 0.05, x + 0.05, 4.02, w + 0.05, 0.01, "b")
	for s: Array in [[21.86, -39.6, -25.0], [21.86, -23.4, -12.4], [23.54, -39.6, -12.4]]:
		for y: float in [3.5, 4.0]:
			k.tube("rope" if y < 3.8 else "beam.k", PackedVector3Array([Vector3(s[0], y, s[1]), Vector3(s[0], y, s[2])]), 0.016 if y < 3.8 else 0.030, 6, true)
		k.sol_box(float(s[0]) - 0.04, 3.0, s[1], float(s[0]) + 0.04, 4.0, s[2])
	Sets.flight(z, Vector3(21.92, 3.0, -24.2), v2(-1, 0), 1.3, 3.0, 4.4, {"key": "floorw", "open": true, "rail": "beam.k", "line": "beam.k"})
	# where it is measured in and out: the scale, the clerk, nine samples in a row, one sack always half way up
	Rooms.furnish(z, r, [["xanadu_works_weigh_scale", -5.9, 2.1, 90.0], ["xanadu_works_scribe_desk", -6.4, -1.9, 90.0], ["xanadu_common_stool", -5.6, -1.9, 0.0], ["xanadu_works_tally_board", -3.4, -2.55, 0.0, 1.0]], PALE)
	for j in 9:
		k.put(Shed.basket(k, "sd." + str(GRAIN[j]), 0.16), Transform3D(Basis(Vector3.UP, j), Vector3(17.3 + 0.44 * j, 0.62, -28.40)))
	k.bx("beam.k", 17.0, 0.0, -28.66, 21.2, 0.62, -28.14, 0.015, "b")
	k.sol_box(17.0, 0.0, -28.7, 21.2, 0.9, -28.1)
	k.put(Shed.sack(k, 0), Transform3D(Basis(Vector3.UP, 0.5), Vector3(19.6, 1.55, -26.7)))
	k.tube("rope", PackedVector3Array([Vector3(19.6, 2.25, -26.7), Vector3(19.6, 6.5, -26.7)]), 0.016, 6)
	for q: Array in [[16.0, -24.0, 3], [18.9, -25.9, 0], [16.4, -27.2, 1]]:
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.0, q[1])))
	k.put(Street._cat(k, 2), Transform3D(Basis(Vector3.UP, 2.2), Vector3(24.6, _dune(6, 24.6, -27.4) + 0.0, -27.4)))
	k.put(Street._cat(k, 0), Transform3D(Basis(Vector3.UP, 0.4), Vector3(22.7, 3.0, -37.8)))
	# the owl's perch: a beam across the corner, white under it. She is entered in the books, and in only at night
	k.bx("beam.k", 26.6, 5.90, -21.47, 28.9, 6.02, -21.33, 0.01)
	for i in 7:
		var x := 27.05 + 0.17 * i
		k.strap("lime", PackedVector3Array([Vector3(x, 6.0, -21.325), Vector3(x + 0.004, 5.90 - 0.03 * (i % 3), -21.325)]), PackedVector3Array([Vector3.BACK, Vector3.BACK]), 0.016 + 0.010 * (i % 3), 0.003, 0.001)
	z.dust(Vector3(22.5, 3.6, -33.0), Vector3(13.0, 5.0, 12.0), 260, Color(1.0, 0.93, 0.80), 0.010)
	for q: Array in [[22.7, 5.9, -33.0], [22.7, 5.9, -19.0], [17.6, 5.6, -25.6]]:
		k.put(Parts.glass_lamp(k, 6.9 - float(q[1]), 1.2, "g.amber", "iron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 6.62, q[2])))
		z.omni(Vector3(q[0], float(q[1]) - 0.5, q[2]), WARM, 1.9, 10.0, {"role": "eve", "by": 0.35, "nogi": true, "shadow": float(q[2]) < -30.0})
	z.area(Vector3(22.5, 6.5, -20.0), Vector3(0, -1, 0), 12.0, 14.0, Color(1.0, 0.95, 0.84), 0.16, 9.0, {"role": "day", "nogi": true, "spec": 0.2})
	z.probe(Vector3(21.95, 3.6, -26.0), Vector3(14.3, 7.6, 28.4), {"interior": true, "box": true, "ambc": Color(0.86, 0.82, 0.76), "ambe": 0.40, "off": Vector3(0, 0.6, 0)})
	z.thing({"id": "granary.dunes", "p": Vector3(24.6, 1.8, -26.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "granary.samples", "p": Vector3(19.0, 0.9, -28.3), "kind": "take", "reach": 2.0})
	z.thing({"id": "granary.perch", "p": Vector3(27.6, 6.0, -21.4), "kind": "look", "reach": 7.0})
	z.thing({"id": "granary.posts", "p": Vector3(23.4, 2.0, -26.0), "kind": "read", "reach": 2.4})


## the front of it: plaits of maize from under the eaves to the height of a man's knee, cob by cob as they came off the field: old gold, wine black, some bone, some rust
const COB := ["#c4943a", "#b07c28", "#d2ac58", "#8f6424", "#bd8a34", "#2a1a22", "#34202a", "#ddcfa8", "#662a1c"]


static func _maize(z: Node3D, k: Cd) -> void:
	var st: Dictionary = {"lean": 0.0, "foot": [["poly", 1.1, 0.12]], "body": "pt.wh", "frieze": {"key": "beam.k", "h": 0.60, "line": "cu.bk", "end": "wal"}, "cap": "cu.bk", "crest": ""}
	var out: Array = []
	for x: float in [-5.4, -1.8, 1.8, 5.4]:
		out.append({"x": x, "y": 4.35, "w": 1.35, "h": 1.75, "head": "round", "n": 8, "orders": [[0.12, -0.03, "cu.bk"]], "rev": LIME, "deep": 0.4, "sill": "cu.gy"})
	Shell.block(z, Cd.rect2(14.3, -40.8, 29.6, -11.2), 0.0, 8.4, st, {0: out}, {"gold": "", "doors": {"yard.yard": {"head": "flat", "orders": [[0.30, -0.10, "beam.k"], [0.08, -0.05, "wal"]], "rev": "beam.k", "sill": ""}}})
	Roofs.life(z, Rect2(15.0, -40.0, 13.8, 28.0), 7.8, 34, {"kinds": ["dry", "dry", "dry", "birds", "catch", "chim"], "fill": 0.8, "hue": "go"})
	for j in 7:
		var p := k.piece("braid_%d" % j, 46.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 90 + j
		p.tube("husk", PackedVector3Array([Vector3(0, 0.0, 0.02), Vector3(0.01, -0.55, 0.05), Vector3(0, -1.12, 0.03)]), [0.030, 0.040, 0.022], 6, true)
		for i in 14:      # the cobs, left and right by turns, each a little out from the wall
			var a := (0.50 if i % 2 else -0.50) + rng.randf_range(-0.14, 0.14)
			var y := -0.03 - 0.071 * i
			var c := rng.randi_range(0, 4) if rng.randf() < 0.70 else rng.randi_range(5, 8)
			p.push(Transform3D(Basis(Vector3.BACK, a) * Basis(Vector3.RIGHT, -0.34 + rng.randf_range(-0.10, 0.10)), Vector3(0.026 * signf(a), y, 0.062)))
			p.lathe("sd." + str(COB[c]), PackedVector2Array([v2(0.0, -0.225), v2(0.019, -0.210), v2(0.036, -0.10), v2(0.032, 0.0)]), 7)
			p.lathe("husk", PackedVector2Array([v2(0.036, -0.022), v2(0.026, 0.026), v2(0.0, 0.062)]), 6)
			p.pop()
	var L := 29.0
	var n := 90
	var pick := RandomNumberGenerator.new()
	pick.seed = 5
	k.push(Cd.wall_frame(v2(14.3, -40.6), v2(14.3, -11.4), v2(0, -26), 0.0))      # (x runs south)
	for row in 6:
		var y := 1.28 + 1.03 * (row + 1)
		for s: Array in ([[0.1, 12.95], [16.25, L + 0.1]] if row < 3 else [[0.1, L + 0.1]]):
			k.bx("beam.k", s[0], y + 0.01, 0.0, s[1], y + 0.06, 0.07, 0.0)
			k.quad("husk", Vector3(float(s[0]) + 0.1, y - 1.02, 0.012), Vector3(float(s[1]) - 0.1, y - 1.02, 0.012), Vector3(float(s[1]) - 0.1, y + 0.02, 0.012), Vector3(float(s[0]) + 0.1, y + 0.02, 0.012), Vector3.BACK)
		for i in n:
			var x := 0.28 + (L - 0.36) * i / (n - 1.0)
			if row < 3 and x > 12.85 and x < 16.35:
				continue
			k.put("braid_%d" % (pick.randi() % 7), Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 5.0 + row)), Vector3(x, y, 0.03)))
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
	p.lathe("smok.w", PackedVector2Array([v2(r * 0.92, 0.0), v2(r, h), v2(r - 0.05, h), v2(r * 0.90, 0.12), v2(0.0, 0.12)]), 36)
	p.lathe("suds", PackedVector2Array([v2(r - 0.055, h * 0.80), v2(r * 0.5, h * 0.82), v2(0.0, h * 0.81)]), 36)      # (what is in it)
	for y: float in [0.12, 0.5, 0.86]:
		var w := lerpf(r * 0.92, r, y)
		p.lathe("iron", PackedVector2Array([v2(w - 0.004, h * y - 0.028), v2(w + 0.012, h * y - 0.024), v2(w + 0.012, h * y + 0.024), v2(w - 0.002, h * y + 0.028)]), 36)
	return nm


static func _laundry(z: Node3D, k: Cd) -> void:
	var win: Array = []
	for x: float in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		win.append({"x": x, "y": 3.72, "w": 1.9, "h": 0.86, "head": "flat", "orders": [[0.09, -0.03, "beam.k"]], "rev": "pt.wh", "deep": 0.5, "open": true, "sill": "beam.k", "lamp": [Color(0.96, 0.97, 1.0), 2.2, 11.0, 2.4]})
	var r := Rooms.dress(z, "yard.laundry", {"floor": {"key": "cu.gy", "border": [[0.5, "cu.sl"]]}, "bands": [[0.0, 0.14, "cu.sl"], [0.14, 99.0, "pi.thrown"]], "door": PLAIN,
		"ceil": {"k": "beams", "beam": "pt.wh", "bracket": "pt.wh", "gold": "iron", "gap": 1.8, "board": "pt.wh", "h": 0.30, "w": 0.22}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	# along the north wall the troughs, water running from one to the next; into the last one goes the blue, without which nothing is white
	for j in 5:
		var x := -28.0 + 3.1 * j
		var y := 0.90 - 0.07 * j
		k.bx("cu.#8d8a82", x, 0.0, -39.9, x + 2.9, y, -39.72, 0.02, "b")
		k.bx("cu.#8d8a82", x, 0.0, -38.95, x + 2.9, y, -38.77, 0.02, "b")
		k.bx("cu.#8d8a82", x, 0.0, -39.75, x + 0.18, y, -38.93, 0.02, "b")
		k.bx("cu.#8d8a82", x + 2.72, 0.0, -39.75, x + 2.9, y - 0.05, -38.93, 0.02, "b")
		k.flat("wa.blue" if j == 4 else "wa.trough", Cd.rect2(x + 0.17, -39.74, x + 2.73, -38.94), y - 0.06)
		k.sol_box(x, 0.0, -39.9, x + 2.9, y, -38.77)
		for i in 2:      # washboards
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(x + 0.7 + 1.5 * i, y - 0.04, -38.96)))
			k.bx("smok.w", -0.2, 0.0, -0.02, 0.2, 0.52, 0.02, 0.004)
			for q in 8:
				k.bx("smok.w", -0.17, 0.05 + 0.055 * q, 0.02, 0.17, 0.075 + 0.055 * q, 0.034, 0.0)
			k.pop()
	var f := Flow.new()
	f.arc(Vector3(-27.86, 1.52, -39.33), Vector3(0.5, 0.0, 0.0), 0.84, 0.024, 0.05)
	f.arc(Vector3(-27.86, 1.52, -39.12), Vector3(0.5, 0.0, 0.0), 0.84, 0.024, 0.05)
	f.build(z, "Troughs", {"rate": 1.4, "far": 40.0})
	for w: float in [-39.33, -39.12]:
		k.tube("copp", PackedVector3Array([Vector3(-28.98, 1.55, w), Vector3(-28.1, 1.55, w), Vector3(-27.88, 1.50, w)]), 0.035, 8)
	# six tubs, linen in each and hanging over its edge; a paddle standing in it
	var turn := [0.0, 1.1, 2.7, 3.9, 5.2, 6.6]
	for j in 6:
		var c := Vector3(-23.6 + 4.1 * (j % 3), 0.0, -35.6 + 4.5 * (j / 3))
		k.put(tub(k, 1.05, 0.86), Transform3D(Basis(Vector3.UP, turn[j]), c))
		k.sol_cyl(c, 1.08, 1.0)
		foam(k, c + Vector3(0.2 * cos(turn[j]), 0.665, 0.2 * sin(turn[j])), 0.66, 0.58, 0.11 + 0.03 * (j % 3), turn[j])
		for i in 3:
			var a: float = turn[j] * 2.0 + i * 2.1
			var key: String = ["mu.wh", "mu.cm", "mu.wh", "mu.#26334c", "mu.wh", "mu.cm", "mu.wh"][(j * 2 + i) % 7]
			var fold := func(q: float, t: float) -> Vector3:      # a length of it, out of the water and over the rim
				var b := a + (q - 0.5) * 0.42
				var y: float = [0.70, 0.78, 0.885, 0.885, 0.70, 0.48, 0.30][int(t * 6.0 + 0.01)]
				var d: float = [0.62, 0.84, 0.985, 1.065, 1.085, 1.075, 1.07][int(t * 6.0 + 0.01)]
				var wave := 0.020 * sin(q * 15.0 + j) * minf(1.0, t * 1.6)
				return c + Vector3(cos(b) * (d + wave), y - 0.05 * sin(q * 6.0 + i) * t, sin(b) * (d + wave))
			Parts.cloth(k, key, 0.42, 0.9, 10, 6, fold, true, true)
		k.tube("smok.w", PackedVector3Array([c + Vector3(-0.3, 0.6, 0.2), c + Vector3(-0.72 + 0.16 * j, 2.2, 0.5)]), [0.030, 0.022], 7, true)
	# the coppers, in a range of brick against the west wall
	k.bx("bk.plain", -29.0, 0.0, -36.9, -27.3, 0.95, -28.4, 0.03, "bw")
	k.bx("cu.gy", -29.0, 0.95, -37.0, -27.2, 1.03, -28.3, 0.02, "bw")
	k.sol_box(-29.0, 0.0, -37.0, -27.2, 1.4, -28.3)
	for j in 3:
		var c := Vector3(-28.1, 1.03, -35.4 + 2.75 * j)
		k.push(Transform3D(Basis.IDENTITY, c))
		k.lathe("copp", PackedVector2Array([v2(0.74, 0.0), v2(0.80, 0.18), v2(0.82, 0.42), v2(0.86, 0.46), v2(0.84, 0.50), v2(0.78, 0.46), v2(0.74, 0.20)]), 36)
		k.lathe("suds", PackedVector2Array([v2(0.77, 0.34), v2(0.4, 0.355), v2(0.0, 0.35)]), 30)
		k.pop()
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-27.28, 0.16, c.z)))
		k.plate("g.ember", Cd.outline("round", 0.62, 0.52, 8), 0.004)
		k.mould("iron", Cd.outline("round", 0.62, 0.52, 8), Cd.prof_flat(0.0, 0.08, 0.05, 0.01), false)
		for i in 4:
			k.bx("iron", -0.22 + 0.13 * i, 0.0, 0.03, -0.20 + 0.13 * i, 0.44, 0.05, 0.0)
		k.pop()
		Garden.steam(z, c + Vector3(0, 0.5, 0), 0.9, {"n": 18, "size": 1.9, "up": 0.5, "a": 0.13, "life": 5.0, "far": 30.0})
	k.push(Transform3D(Basis.IDENTITY, Vector3(-28.62, 0.0, -37.45)))
	k.bx("bk.plain", -0.36, 0.0, -0.36, 0.36, 5.2, 0.36, 0.02, "tb")
	k.pop()
	z.omni(Vector3(-26.4, 0.6, -32.6), Color(1.0, 0.44, 0.16), 1.6, 4.5, {"nogi": true})
	# the mangle: two rollers as thick as a man, a wheel to turn them
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-13.0, 0.0, -37.4)))
	for s: float in [-1.0, 1.0]:
		k.bx("beam.k", s * 1.15 - 0.10, 0.0, -0.42, s * 1.15 + 0.10, 1.95, 0.42, 0.03, "b")
	k.bx("beam.k", -1.25, 1.88, -0.18, 1.25, 2.12, 0.18, 0.03)
	for y: float in [0.86, 1.36]:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, y, 0)))
		k.lathe("floorw", PackedVector2Array([v2(0.0, -1.05), v2(0.235, -1.05), v2(0.235, 1.05), v2(0.0, 1.05)]), 26)
		k.pop()
	k.bx("mu.wh", -0.8, 1.085, -0.9, 0.8, 1.125, 0.95, 0.0)
	k.quad("mu.wh", Vector3(-0.8, 0.30, 0.955), Vector3(0.8, 0.30, 0.955), Vector3(0.8, 1.12, 0.952), Vector3(-0.8, 1.12, 0.952), Vector3.BACK)
	k.put(k.wheel_part("iron", 8, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.72), Vector3(1.27, 1.36, 0)))
	k.sol_box(-1.3, 0.0, -0.5, 1.45, 2.1, 0.5)
	k.pop()
	# ironing, folding, and who gets what. At the end of the second table lies one sheet, folded as small as it goes: the Sultan's
	for j in 2:
		var w := -28.4
		var x := -23.4 + 5.4 * j
		k.bx("floorw", x - 1.9, 0.86, w - 0.55, x + 1.9, 0.92, w + 0.55, 0.01)
		k.bx("mu.wh", x - 1.85, 0.92, w - 0.52, x + 1.85, 0.945, w + 0.52, 0.0)
		for q: Array in [[-1.75, -0.42], [1.75, -0.42], [-1.75, 0.42], [1.75, 0.42]]:
			k.bx("beam.k", x + float(q[0]) - 0.05, 0.0, w + float(q[1]) - 0.05, x + float(q[0]) + 0.05, 0.86, w + float(q[1]) + 0.05, 0.01, "b")
		k.sol_box(x - 1.9, 0.0, w - 0.55, x + 1.9, 1.2, w + 0.55)
		for i in (6 if j == 0 else 4):
			for q in 5 + (i * 5 + j) % 7:
				var a := x - 1.7 + 0.58 * i
				k.bx("mu.#26334c" if (i + j) % 6 == 4 else ("mu.cm" if (i + j) % 3 == 1 else "mu.wh"), a, 0.945 + 0.034 * q, w - 0.42 + 0.02 * sin(q * 9.0), a + 0.44, 0.977 + 0.034 * q, w - 0.02 + 0.02 * sin(q * 9.0), 0.010)
		for i in 2:      # irons
			k.push(Transform3D(Basis(Vector3.UP, 0.5 + i), Vector3(x + 0.3 + 0.7 * i, 0.95, w + 0.30)))
			k.prism("iron", PackedVector2Array([v2(-0.055, -0.09), v2(0.055, -0.09), v2(0.055, 0.02), v2(0.0, 0.13), v2(-0.055, 0.02)]), 0.0, 0.055, {})
			k.tube("beam.k", PackedVector3Array([Vector3(0, 0.05, -0.06), Vector3(0, 0.13, -0.05), Vector3(0, 0.13, 0.05), Vector3(0, 0.05, 0.06)]), 0.012, 6)
			k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(-16.78, 0.945, -28.32)))      # by itself, on a dark cloth, one packet no larger than a book: his
	k.bx("vt.#3a1420", -0.30, 0.0, -0.25, 0.30, 0.005, 0.25, 0.002, "b")
	for q in 13:
		k.bx("mu.wh", -0.092 + 0.0015 * sin(q * 5.0), 0.006 + 0.0052 * q, -0.130 + 0.0015 * sin(q * 3.0), 0.092 + 0.0015 * sin(q * 4.0), 0.0106 + 0.0052 * q, 0.130, 0.0018)
	k.bx("mu.wh", -0.095, 0.0055, -0.131, -0.086, 0.073, 0.131, 0.003)      # (the last fold, round all the others)
	k.bx("rd.madder", -0.0965, 0.0045, -0.014, 0.0940, 0.0755, 0.014, 0.001, "b")
	k.pop()
	Sets.shelves(z, r, 2, -8.6, -2.4, 2.2, ["cloth", "cloth", "boxes"], {"wood": "wal", "d": 0.5})
	# lines from wall to wall under the ceiling, one behind the other, and nothing on them but sheets
	for j in 4:
		var w: float = [-37.35, -33.35, -30.05, -27.3][j]
		k.tube("rope", PackedVector3Array([Vector3(-28.9, 4.45, w), Vector3(-20.0, 4.32, w), Vector3(-11.1, 4.45, w)]), 0.010, 4)
		for i in 8:
			var x := -26.4 + 2.02 * i
			if j == 0 and i > 5 or j == 3 and (i < 2 or i > 5):
				continue
			var h := 1.86 + 0.10 * sin(i * 2.0 + j)
			Parts.cloth(k, "mu.cm" if (i * 3 + j * 2) % 7 == 3 else "mu.wh", 1.92, h, 11, 8, func(u: float, v: float) -> Vector3: return Vector3(x + (u - 0.5) * 1.92, 4.34 - 0.012 * absf(x + 20.0) * -1.0 - v * h - 0.03 * sin(u * PI) * (1.0 - v), w + (0.05 * sin(u * 8.0 + i) + 0.03 * sin(u * 17.0 + j)) * (0.25 + 0.75 * v) + 0.02), true, true)
	Garden.steam(z, Vector3(-21.0, 2.6, -33.0), 6.0, {"n": 22, "size": 3.4, "up": 0.12, "a": 0.045, "life": 9.0, "far": 30.0})
	for q: Array in [[-24.0, -32.0], [-16.0, -34.6]]:
		k.put(Parts.glass_lamp(k, 1.1, 1.2, "g.amber", "iron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.72, q[1])))
		z.omni(Vector3(q[0], 3.3, q[1]), Color(1.0, 0.88, 0.70), 1.5, 9.0, {"role": "eve", "by": 0.25, "nogi": true})
	z.probe(Vector3(-20.0, 2.6, -33.0), Vector3(18.4, 5.6, 14.4), {"interior": true, "box": true, "ambc": Color(0.90, 0.91, 0.94), "ambe": 0.50, "off": Vector3(0, 0.6, 0)})
	z.thing({"id": "laundry.walls", "p": Vector3(-20.0, 1.8, -39.7), "kind": "look", "reach": 5.0})
	z.thing({"id": "laundry.blue", "p": Vector3(-14.2, 0.7, -39.3), "kind": "look", "reach": 2.4})
	z.thing({"id": "laundry.mangle", "p": Vector3(-13.0, 1.3, -36.8), "kind": "use", "reach": 2.2})
	z.thing({"id": "laundry.sheet", "p": Vector3(-16.8, 1.3, -28.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "laundry.coppers", "p": Vector3(-27.4, 1.3, -32.6), "kind": "look", "reach": 2.6})
	z.hears("pot", Vector3(-27.5, 1.2, -34.6), 54.0, {"here": true, "pitch": 0.72})
	z.hears("pot", Vector3(-27.5, 1.2, -31.2), 52.0, {"here": true, "pitch": 0.80})


# ------------------------------------------------------------------ the street indoors
const LEFT := -21.4                      # the two sides of the street
const RIGHT := -18.6
const EAVE := 5.5
const COAT := [["pt.#9c6066", "pt.#92565c", "pt.#a46a6e"], ["pt.#bd9e6c", "pt.#c2a676", "pt.#b59460"]]      # one side of the street has cochineal in its lime and the other ochre, slaked in different years; so each has the other's light in its windows
const SHUT := "wd.#335a5e"                 # and all of them the same blue on their shutters
const WOVEN := ["mu.#3a4a63", "mu.cm", "wo.#5d4a3a", "mu.#2c3a54"]


## linen of the house on a line across the street: undyed, washed out, one piece in the yard's blue
static func _wash(k: Cd, j: int) -> String:
	var nm := "wash_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.tube("rope", PackedVector3Array([Vector3(-1.36, 2.24, 0), Vector3(0, 2.12, 0), Vector3(1.36, 2.24, 0)]), 0.008, 4)
	var x := -1.16
	var i := 0
	while x < 1.0:
		var w: float = [0.62, 0.34, 0.80, 0.44, 0.52][(i * 2 + j) % 5]
		var h: float = [0.70, 1.02, 0.86, 0.56, 1.16][(i + j * 2) % 5]
		if x + w > 1.24:
			break
		var x0 := x
		Parts.cloth(p, "mu.#3a4a63" if (i + j * 2) % 5 == 3 else ("mu.cm" if (i + j) % 2 else "mu.wh"), w, h, 5, 5, func(u: float, v: float) -> Vector3:
			var a := x0 + u * w
			return Vector3(a, 2.17 - 0.05 * (1.0 - absf(a) / 1.36) - v * h, 0.02 + 0.03 * sin(u * 7.0 + i + j) * v), true, true)
		x += w + 0.07
		i += 1
	return nm


## a pair of house shoes, toes to +z; s: a man's 1.0, a child's 0.55
static func _shoes(k: Cd, j: int, as_ := "") -> String:
	var key: String = as_ if as_ != "" else ["le.#3f2313", "le.#22180f", "le.#5a3a22", "felt.b"][j % 4]
	var nm := "shoes_%d" % (j % 4) + as_.replace("#", "").replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, s * 0.05), Vector3(s * 0.062, 0.0, 0.0)))
		var sole := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			sole.append(v2(cos(a) * (0.038 + 0.008 * maxf(0.0, sin(a))), sin(a) * 0.135))
		p.prism("le.#1c130c", sole, 0.0, 0.012, {})
		var rows: Array = []
		for i in 7:      # the upper: high at the heel, low at the toe, open on top
			var t := i / 6.0
			var row := PackedVector3Array()
			for q in 9:
				var a := PI * q / 8.0
				var h: float = lerpf(0.055, 0.030, t) if t < 0.95 else 0.014
				var w: float = (0.036 + 0.009 * sin(t * PI)) * (1.0 if t < 0.95 else 0.35)
				row.append(Vector3(cos(a) * w, 0.012 + sin(a) * h * (1.0 if t > 0.45 or absf(cos(a)) > 0.75 else 0.72), lerpf(-0.120, 0.128, t)))
			rows.append(row)
		p.sheet(key, rows, false, 1.0, true)
		p.pop()
	return nm


## the boards at the street's end: a column to each house, a notch for each child at each new year, from the knee to the brow, for as long as there has been a street
static func _notches(z: Node3D, k: Cd) -> void:
	k.push(Cd.wall_frame(v2(LEFT, 44.0), v2(RIGHT, 44.0), v2(-20, 20), 0.0))
	k.skin(LIME, 0.0, 2.8, 0.0, 5.5, [], 0.01)
	for j in 6:
		k.bx("smok.w", 0.14 + 0.42 * j, 0.10, 0.0, 0.552 + 0.42 * j, 2.36 + 0.02 * sin(j * 5.0), 0.045 + 0.004 * sin(j * 3.0), 0.006)
	k.bx("beam.k", 0.10, 2.36, 0.0, 2.70, 2.48, 0.10, 0.012)
	k.bx("beam.k", 0.10, 0.0, 0.0, 2.70, 0.12, 0.08, 0.012, "b")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1207
	for house in 12:
		var x := 0.245 + 0.2095 * house
		k.bx("cu.bk", x - 0.0035, 0.42, 0.044, x + 0.0035, 2.02, 0.0525, 0.0)      # (the line they stand against)
		for child in 11:
			var h := rng.randf_range(0.66, 0.78)
			var way := -1.0 if child % 2 else 1.0
			for year in rng.randi_range(5, 11):
				var w := rng.randf_range(0.022, 0.040)
				k.bx("horn" if child > 8 else "plank", minf(x + way * 0.006, x + way * w), h, 0.044, maxf(x + way * 0.006, x + way * w), h + 0.0035, 0.0535, 0.0)
				h += rng.randf_range(0.055, 0.105)
				if h > 1.86:
					break
	k.pop()
	z.area(Vector3(-20.0, 3.4, 42.6), Vector3(0, -0.5, 1), 1.6, 0.8, DAY, 0.8, 4.0, {"role": "day", "nogi": true, "spec": 0.1})
	z.omni(Vector3(-20.0, 2.75, 43.1), WARM, 0.9, 3.6, NIGHT)


static func _families(z: Node3D, k: Cd) -> void:
	var r := Rooms.dress(z, "yard.families", {"bands": [[0.0, 0.14, "cu.gy"], [0.14, 99.0, LIME]], "door": PLAIN}, {"win": {1: [-14.333, -9.0, -3.667, 3.667, 9.0, 14.333].map(func(x: float) -> Dictionary:      # (each loft on that side looks out over the yard)
		return {"x": x, "y": 3.34, "w": 0.82, "h": 1.02, "head": "round", "n": 8, "orders": [[0.09, -0.03, "beam.k"]], "rev": "pt.wh", "deep": 0.4, "fill": "ja.k", "fill_d": 0.2, "pic": false, "shut": true, "sill": "beam.k", "lamp": [DAY, 0.9, 5.0]})}})
	k.sol_floor(r["poly"], 0.0)
	k.flat("cobb", Cd.rect2(LEFT, 10.0, RIGHT, 44.0), 0.004)
	k.flat("cobb", Cd.rect2(RIGHT, 26.0, -11.0, 28.0), 0.004)
	Flow.ribbon(k, "cu.sl", PackedVector2Array([v2(-20.0, 10.0), v2(-20.0, 44.0)]), 0.36, 0.010)
	for q: Array in [[-29.0, 10.0, LEFT, 44.0], [RIGHT, 10.0, -11.0, 26.0], [RIGHT, 28.0, -11.0, 44.0]]:
		k.flat("floorw", Cd.rect2(q[0], q[1], q[2], q[3]), 0.006)
		k.flat("smok.w", Cd.rect2(q[0], q[1], q[2], q[3]), EAVE, false)
	k.flat("smok.w", Cd.rect2(RIGHT, 26.0, -11.0, 28.0), 2.85, false)
	# the light of the street comes in along its whole ridge
	for s: float in [-1.0, 1.0]:
		var x := -20.0 + s * 1.4
		k.quad("win", Vector3(x, 5.62, 10.0), Vector3(x, 5.62, 44.0), Vector3(-20.0, 6.45, 44.0), Vector3(-20.0, 6.45, 10.0), Vector3(-s * 0.5, -1, 0))
		k.bx("beam.k", minf(x, x - s * 0.12), EAVE - 0.18, 10.0, maxf(x, x - s * 0.12), 5.66, 44.0, 0.0, "ns")
	for j in 18:
		var w := 10.05 + 2.0 * j - (0.1 if j == 17 else 0.0)
		for s: float in [-1.0, 1.0]:
			k.tube("beam.k", PackedVector3Array([Vector3(-20.0 + s * 1.4, 5.58, w), Vector3(-20.0, 6.41, w)]), 0.035, 5)
		if j % 2 == 0:
			k.bx("beam.k", LEFT, 5.40, w - 0.06, RIGHT, 5.54, w + 0.06, 0.01, "ew")
	k.tube("beam.k", PackedVector3Array([Vector3(-20.0, 6.42, 10.0), Vector3(-20.0, 6.42, 44.0)]), 0.05, 6)
	for w: float in [10.0, 44.0]:
		k.face(LIME, PackedVector3Array([Vector3(LEFT, 5.5, w), Vector3(RIGHT, 5.5, w), Vector3(-20.0, 6.5, w)]), Vector3(0, 0, 1.0 if w < 20.0 else -1.0))
	for j in 5:
		z.area(Vector3(-20.0, 5.7, 13.4 + 6.8 * j), Vector3(0, -1, 0), 2.4, 6.4, DAY, 1.5, 9.0, {"role": "day", "nogi": true, "fog": 0.8, "spec": 0.3})
	# over it on the roof: a ridge of panes
	for s: float in [-1.0, 1.0]:
		k.quad("glass", Vector3(-20.0 + s * 1.5, 7.0, 10.4), Vector3(-20.0 + s * 1.5, 7.0, 44.2), Vector3(-20.0, 7.9, 44.2), Vector3(-20.0, 7.9, 10.4), Vector3(s, 1, 0))
	for j in 12:
		for s: float in [-1.0, 1.0]:
			k.tube("beam.k", PackedVector3Array([Vector3(-20.0 + s * 1.5, 7.02, 10.4 + 3.07 * j), Vector3(-20.0, 7.93, 10.4 + 3.07 * j)]), 0.04, 5)
	k.tube("beam.k", PackedVector3Array([Vector3(-20.0, 7.93, 10.3), Vector3(-20.0, 7.93, 44.3)]), 0.05, 6, true)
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
		k.skin("pt.#7d7462", 0.0, L, 0.0, 1.1, [], 0.012)
		k.skin(LIME, 0.0, L, 0.0, 2.85, [])
		k.bx("beam.k", 0.6, 1.72, 0.0, L - 0.6, 1.80, 0.03, 0.005)
		for i in 9:
			var x := 0.9 + (L - 1.8) * i / 8.0
			k.tube("iron", PackedVector3Array([Vector3(x, 1.76, 0.02), Vector3(x, 1.74, 0.10), Vector3(x, 1.79, 0.13)]), 0.010, 5, true)
			if w < 27.0 and i in [2, 3, 5, 6]:      # (nothing hangs before the wall the children are allowed)
				continue
			if (i + int(w)) % 3 != 0:
				k.put(Craft.robe(k, ["wo.#5e4430", "wo.#2c3a54", "wo.#77684f", "wo.#3a322b"][i % 4], "wo.#c9bb9d", 1.05), Transform3D(Basis(Vector3.UP, 0.1 * sin(i * 3.0)), Vector3(x, 1.76, 0.14)))
			else:
				k.put(_shoes(k, i), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.05), Vector3(x, 0.004, 0.22)))
		k.pop()
	var over := k.on_wall(v2(RIGHT, 26.0), v2(RIGHT, 28.0), v2(-20, 27), 0.0)      # (over its mouth the wall goes on, on a beam)
	k.skin(LIME, 0.0, over, 2.85, EAVE, [])
	k.bx("beam.k", -0.14, 2.68, -0.12, over + 0.14, 2.94, 0.05, 0.012)
	k.pop()
	# washing from house to house, the whole length of it
	for j in 7:
		k.put(_wash(k, j), Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.0)), Vector3(-20.0, 1.95 + 0.16 * (j % 3), 12.6 + 4.7 * j)))
	# its two ends: a tap, and the boards
	k.push(Cd.wall_frame(v2(LEFT, 10.0), v2(RIGHT, 10.0), v2(-20, 20), 0.0))
	k.skin(LIME, 0.0, 2.8, 0.0, 5.5, [], 0.01)
	k.bx("cu.#77746c", 0.5, 0.0, 0.0, 2.3, 0.62, 0.62, 0.03, "b")
	k.flat("wa.trough", Cd.rect2(0.62, 0.02, 2.18, 0.50), 0.63)
	k.sol_box(0.5, 0.0, 0.0, 2.3, 0.65, 0.62)
	k.bx("cu.#77746c", 1.02, 0.95, 0.0, 1.78, 1.86, 0.07, 0.02)
	k.tube("brass", PackedVector3Array([Vector3(1.4, 1.42, 0.05), Vector3(1.4, 1.44, 0.26), Vector3(1.4, 1.34, 0.30)]), [0.035, 0.030, 0.036], 8)
	k.bx("beam.k", 0.6, 2.24, 0.0, 2.2, 2.30, 0.34, 0.01)
	for i in 12:      # a lamp for each house: whoever comes home last puts theirs out
		k.put(_little_lamp(k, i % 5 != 3), Transform3D(Basis.IDENTITY, Vector3(0.74 + 0.12 * i, 2.30, 0.18 + 0.03 * (i % 2))))
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(-20.0, 1.32, 10.30), Vector3(0.0, -0.2, 0.0), 0.63, 0.016, 0.022)
	f.build(z, "Tap", {"rate": 1.2, "far": 30.0})
	z.omni(Vector3(-20.0, 2.7, 10.9), WARM, 0.8, 4.0, {"nogi": true})
	_notches(z, k)
	k.push(Cd.wall_frame(v2(RIGHT, 26.0), v2(-11.0, 26.0), v2(-15, 27), 0.0))      # the wall they are allowed
	preload("res://citadel/cd_traces.gd").kids(k, 1.15, 0.20, 0.0165)      # (before the grey lime, which stands out by a finger)
	k.pop()
	z.thing({"id": "families.chalk", "p": Vector3(-14.85, 0.85, 26.10), "kind": "look", "reach": 2.8})
	for j in 6:
		var w := 13.0 + 5.7 * j
		z.omni(Vector3(-20.0, 3.3, w), WARM, 1.3, 7.0, NIGHT)
	z.probe(Vector3(-20.0, 3.1, 27.0), Vector3(18.4, 6.8, 34.4), {"interior": true, "box": true, "ambc": Color(0.92, 0.88, 0.82), "ambe": 0.42, "off": Vector3(0, 0.2, 0)})
	z.thing({"id": "families.notches", "p": Vector3(-20.0, 1.3, 43.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "families.tap", "p": Vector3(-20.0, 1.3, 10.4), "kind": "use", "reach": 2.0})
	z.thing({"id": "families.lamps", "p": Vector3(-20.0, 2.4, 10.3), "kind": "look", "reach": 3.0})
	z.thing({"id": "families.shoes", "p": Vector3(-21.2, 0.3, 15.6), "kind": "look", "reach": 2.4})


## a clay saucer with a wick, burning or not
static func _little_lamp(k: Cd, lit: bool) -> String:
	var nm := "wick_%d" % int(lit)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	k.shadeless(nm)
	p.lathe("cu.#7d4a30", PackedVector2Array([v2(0.0, 0.0), v2(0.024, 0.0), v2(0.042, 0.022), v2(0.044, 0.030), v2(0.036, 0.026), v2(0.0, 0.016)]), 12)
	if lit:
		p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.024), v2(0.007, 0.034), v2(0.006, 0.052), v2(0.0, 0.074)]), 6)
	return nm


## what one does all day, on a nail by one's door: 0 a broom, 1 a ladle and a pan, 2 keys, 3 a lantern, 4 a harness strap, 5 a hoe
static func _trade(k: Cd, j: int) -> String:
	var nm := "trade_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("iron", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, -0.01, 0.06), Vector3(0, 0.02, 0.08)]), 0.006, 5, true)
	match j:
		0:
			p.tube("floorw", PackedVector3Array([Vector3(0, 0.02, 0.06), Vector3(0.02, -1.05, 0.07)]), 0.012, 6, true)
			p.lathe_at("straw", v2(0.02, 0.07), PackedVector2Array([v2(0.0, -1.50), v2(0.105, -1.49), v2(0.080, -1.25), v2(0.028, -1.04), v2(0.016, -1.0)]), 14)
			p.lathe_at("rope", v2(0.02, 0.07), PackedVector2Array([v2(0.050, -1.14), v2(0.056, -1.12), v2(0.046, -1.09)]), 14)
		1:
			p.lathe_z("iron", Vector3(0.0, -0.36, 0.03), 0.17, 0.035, 26)
			p.tube("iron", PackedVector3Array([Vector3(0, -0.20, 0.05), Vector3(0, 0.0, 0.06)]), 0.010, 6)
			p.tube("copp", PackedVector3Array([Vector3(0.17, 0.0, 0.05), Vector3(0.17, -0.42, 0.06)]), 0.007, 6, true)
			p.ball("copp", Vector3(0.17, -0.46, 0.08), 0.045, 12, 0.75)
		2:
			p.tube("iron", PackedVector3Array(Array(Cd.up3(Cd.ring(16, 0.07, v2(0, -0.06)), 0.07)) + [Vector3(0.07 * cos(0.0), -0.06, 0.07)]), 0.005, 5)
			for i in 7:
				var a := -PI * 0.5 + 0.22 * (i - 3)
				p.tube("iron", PackedVector3Array([Vector3(0.07 * cos(a), -0.06 + 0.07 * sin(a), 0.07 + 0.004 * i), Vector3(0.07 * cos(a) + 0.02 * (i - 3), -0.24 - 0.02 * (i % 3), 0.07 + 0.004 * i)]), 0.0055, 5, true)
				p.bx("iron", 0.07 * cos(a) + 0.02 * (i - 3), -0.24 - 0.02 * (i % 3), 0.068 + 0.004 * i, 0.07 * cos(a) + 0.02 * (i - 3) + 0.022, -0.215 - 0.02 * (i % 3), 0.074 + 0.004 * i, 0.0)
		3:
			p.lathe_at("iron", v2(0, 0.07), PackedVector2Array([v2(0.0, -0.36), v2(0.065, -0.36), v2(0.065, -0.34), v2(0.0, -0.34)]), 12)
			p.lathe_at("gl.frost", v2(0, 0.07), PackedVector2Array([v2(0.045, -0.34), v2(0.058, -0.26), v2(0.045, -0.18)]), 12)
			p.lathe_at("iron", v2(0, 0.07), PackedVector2Array([v2(0.06, -0.18), v2(0.04, -0.13), v2(0.0, -0.11)]), 12)
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				p.tube("iron", PackedVector3Array([Vector3(cos(a) * 0.062, -0.35, 0.07 + sin(a) * 0.062), Vector3(cos(a) * 0.062, -0.17, 0.07 + sin(a) * 0.062)]), 0.004, 4)
			p.tube("iron", PackedVector3Array([Vector3(0, -0.11, 0.07), Vector3(0, 0.0, 0.07)]), 0.005, 5)
		4:
			p.tube("le.#3f2313", PackedVector3Array([Vector3(0, 0.0, 0.05), Vector3(-0.10, -0.28, 0.05), Vector3(-0.08, -0.62, 0.05), Vector3(0, -0.74, 0.06), Vector3(0.09, -0.60, 0.05), Vector3(0.10, -0.28, 0.05), Vector3(0, 0.0, 0.05)]), 0.016, 6)
			for q: Array in [[-0.085, -0.60], [0.0, -0.75], [0.092, -0.58]]:
				p.ball("brass", Vector3(q[0], q[1], 0.075), 0.026, 10)
		_:
			p.tube("floorw", PackedVector3Array([Vector3(0, 0.05, 0.06), Vector3(0.03, -1.35, 0.07)]), 0.014, 6, true)
			p.bx("iron", -0.07, 0.03, 0.04, 0.07, 0.05, 0.22, 0.004)
	return nm


## one of them: fr stands in the street at the middle of its front, +z out into the street; w wide, d deep
static func _house(z: Node3D, k: Cd, n: int, fr: Transform3D, w: float, d: float) -> void:
	var hue: String = COAT[n / 6][(n * 5) % 3]
	var s := 1.0 if n % 2 == 0 else -1.0      # the door left or right
	k.push(fr)
	var door := {"s": s * w * 0.24, "w": 1.0, "h": 2.05, "head": "flat", "orders": [[0.12, -0.05, "beam.k"]], "rev": "beam.k", "deep": 0.32, "sill": "cu.gy"}
	var win := {"s": -s * w * 0.20, "y": 1.02, "w": 1.15, "h": 1.10, "head": "flat", "orders": [[0.09, -0.045, "beam.k"]], "rev": LIME, "deep": 0.32, "sill": "beam.k"}
	var loft := {"s": -s * w * 0.06, "y": 3.55, "w": 0.85, "h": 0.95, "head": "flat", "orders": [[0.08, -0.04, "beam.k"]], "rev": LIME, "deep": 0.32, "sill": "beam.k"}
	var holes := [Cd.hole(door), Cd.hole(win), Cd.hole(loft)]
	k.skin(hue, -w * 0.5, w * 0.5, 0.0, EAVE, holes)
	k.skin("pt.#6f6554", -w * 0.5, w * 0.5, 0.0, 0.42, [PackedVector2Array([v2(s * w * 0.24 - 0.64, 0.0), v2(s * w * 0.24 - 0.64, 0.42), v2(s * w * 0.24 + 0.64, 0.42), v2(s * w * 0.24 + 0.64, 0.0)])], 0.012)
	for op: Dictionary in [door, win, loft]:
		k.opening(op)
	k.bx("beam.k", -w * 0.5, 2.92, 0.0, w * 0.5, 3.06, 0.07, 0.01, "ew")      # (the floor of the loft comes through)
	for i in 9:
		k.bx("beam.k", -w * 0.5 + w * (i + 0.5) / 9.0 - 0.055, 2.76, 0.0, -w * 0.5 + w * (i + 0.5) / 9.0 + 0.055, 2.92, 0.16, 0.008)
	# its inside face, its sides, its back
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.32)))
	var back := func(op: Dictionary) -> PackedVector2Array:
		var l: PackedVector2Array = Cd.moved(Cd.outline(op["head"], op["w"], op["h"], 8), v2(-float(op["s"]), float(op.get("y", 0.0))))
		return l
	k.skin(LIME, -w * 0.5, w * 0.5, 0.0, EAVE, [back.call(door), back.call(win), back.call(loft)])
	k.pop()
	for q: Array in [[-w * 0.5, s * w * 0.24 - 0.5], [s * w * 0.24 + 0.5, w * 0.5]]:
		k.sol_box(q[0], 0.0, -0.32, q[1], 3.0, 0.0)
	k.sol_box(-w * 0.5, 2.05, -0.32, w * 0.5, 5.4, 0.0)
	for e: float in [-1.0, 1.0]:
		k.quad(LIME, Vector3(e * (w * 0.5 - 0.08), 0, -d), Vector3(e * (w * 0.5 - 0.08), 0, -0.32), Vector3(e * (w * 0.5 - 0.08), EAVE, -0.32), Vector3(e * (w * 0.5 - 0.08), EAVE, -d), Vector3(-e, 0, 0))
		k.sol_box(minf(e * w * 0.5, e * (w * 0.5 - 0.1)), 0.0, -d, maxf(e * w * 0.5, e * (w * 0.5 - 0.1)), 5.4, 0.0)
	var dado: String = ["pt.#7d7462", "pt.#6a4434", "pt.#4d5c66", "pt.#8b7b58"][n % 4]
	for e: float in [-1.0, 1.0]:
		var x := e * (w * 0.5 - 0.10)
		k.quad(dado, Vector3(x, 0, -d), Vector3(x, 0, -0.32), Vector3(x, 1.12, -0.32), Vector3(x, 1.12, -d), Vector3(-e, 0, 0))
		k.bx("beam.k", minf(x, x - e * 0.02), 1.10, -d, maxf(x, x - e * 0.02), 1.15, -0.32, 0.0, "ns")
	k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (w * 0.5 - 0.10), 0.0, -5.55)))      # (over the bed's foot, what they are proud of)
	k.put(Parts.hanging(k, ["kl.sadu", "br.horn", "kl.awayo", "br.pang", "kl.brown"][n % 5], 0.86, 0.95, "beam.k"), Transform3D(Basis.IDENTITY, Vector3(0.0, 1.28, 0.02)))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(-s * (w * 0.5 - 0.10), 0.0, -1.55)))
	for y: float in [1.52, 1.92]:
		k.bx("wal", -0.60, y, 0.0, 0.60, y + 0.035, 0.22, 0.006)
		for i in 7:
			var x := -0.50 + 0.165 * i
			if (n + i) % 3 == 0 and y > 1.7:
				k.put(Parts.jar(k, 0.24, ["cu.#7d4a30", "gz.#d6d0c0", "cu.#54402f"][(n + i) % 3], "cu.#54402f"), Transform3D(Basis.IDENTITY, Vector3(x, y + 0.035, 0.12)))
			else:      # (their plates: white, with the blue of the dyers' yard on them)
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3(x, y + 0.035, 0.06)))
				k.lathe_z("gz.#d6d0c0", Vector3(0, 0.105, 0.0), 0.105, 0.012, 16)
				k.lathe_z("gz.#24355a", Vector3(0, 0.105, 0.012), 0.042, 0.003, 12)
				k.pop()
	k.pop()
	# a brow over the door, a curtain in it, shutters, a box of green things under each window
	k.put(Shell.brow(k, 1.5, "wh"), Transform3D(Basis.IDENTITY, Vector3(s * w * 0.24, 2.22, 0.0)))
	k.put(Parts.drapes(k, WOVEN[n % 4], 0.98, 2.0, {"line": "mu.cm", "rod": "beam.k"}), Transform3D(Basis.IDENTITY, Vector3(s * w * 0.24, 0.02, -0.20)))
	k.put(_trade(k, (n * 5 + 1) % 6), Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.24 + 0.82), 1.92, 0.0)))
	for op: Dictionary in [win, loft]:
		for e: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, e * 0.22), Vector3(float(op["s"]) + e * (float(op["w"]) * 0.5 + 0.13), op["y"], 0.045)))
			var a := minf(0.0, e * float(op["w"]) * 0.44)
			var b := maxf(0.0, e * float(op["w"]) * 0.44)
			k.bx(SHUT, a, 0.0, 0.0, b, op["h"], 0.028, 0.005)
			for y: float in [0.14, 0.80]:
				k.bx(SHUT, a + 0.03, y, 0.026, b - 0.03, y + 0.07, 0.044, 0.004)
			k.pop()
		k.bx(SHUT, float(op["s"]) - float(op["w"]) * 0.55, float(op["y"]) - 0.30, 0.02, float(op["s"]) + float(op["w"]) * 0.55, float(op["y"]) - 0.06, 0.24, 0.01)
	# shoes on the step: as many pairs as are at home
	var home: int = [3, 5, 2, 6, 4, 7, 1, 5, 4, 3, 6, 2][n]
	k.bx("cu.#77746c", s * w * 0.24 - 0.62, 0.0, 0.0, s * w * 0.24 + 0.62, 0.075, 0.34, 0.015, "b")
	for i in home:
		var size: float = [1.05, 0.96, 0.72, 0.60, 0.82, 0.50, 0.66][i]
		k.put(_shoes(k, n + i * 3), Transform3D(Basis(Vector3.UP, PI + 0.16 * sin(i * 5.0 + n)).scaled(Vector3.ONE * size), Vector3(s * (w * 0.24 - 0.84 - 0.27 * i), 0.004, 0.17)))
	k.pop()
	for op: Dictionary in [win, loft]:
		for i in 4:
			var q := fr * Vector3(float(op["s"]) + (i - 1.5) * 0.27, float(op["y"]) - 0.09, 0.13)
			z.grow().put(["sprig", "greens", "tea", "salvia"][(n + i * 2) % 4], q, INF, 0.55)
	k.push(fr)
	# in it: two beds side by side at the back behind curtains, a loft over them with a ladder, a hearth, a carpet
	k.bx("smok.w", -w * 0.5 + 0.08, 2.50, -d, w * 0.5 - 0.08, 2.60, -d + 3.3, 0.0, "new")
	k.sol_box(-w * 0.5, 2.45, -d, w * 0.5, 2.60, -d + 3.3)
	k.bx("beam.k", -w * 0.5 + 0.08, 2.34, -d + 3.12, w * 0.5 - 0.08, 2.52, -d + 3.32, 0.01, "ew")
	for x: float in [-w * 0.5 + 0.15, 0.0, w * 0.5 - 0.15]:
		k.bx("beam.k", x - 0.06, 0.0, -d + 3.16, x + 0.06, 3.35, -d + 3.28, 0.01, "b")
		k.sol_box(x - 0.06, 0.0, -d + 3.16, x + 0.06, 2.5, -d + 3.28)
	k.tube("beam.k", PackedVector3Array([Vector3(-w * 0.5 + 0.1, 3.30, -d + 3.22), Vector3(w * 0.5 - 0.9, 3.30, -d + 3.22)]), 0.025, 6)
	k.put(Craft.ladder(k, 3.3, 0.7), Transform3D(Basis.IDENTITY, Vector3(w * 0.5 - 0.55, 0.0, -d + 4.05)))
	for e: float in [-1.0, 1.0]:
		var c := e * w * 0.245
		k.bx("wal", c - w * 0.225, 0.0, -d + 0.06, c + w * 0.225, 0.42, -d + 1.24, 0.02, "bn")
		k.bx(["wo.#4a3a2e", "wo.#2c3a54", "wo.#6b5a44", "wo.#5a2a24"][(n + int(e > 0.0)) % 4], c - w * 0.215, 0.42, -d + 0.08, c + w * 0.215, 0.60, -d + 1.20, 0.05, "b")
		k.put(Parts.pillow(k, "mu.cm", 0.54, 0.36, 0.13), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c - w * 0.15, 0.60, -d + 0.62)))
		z.bed(Vector3(c, 0.61, -d + 0.62), Vector3.RIGHT, {"house": n})
		k.sol_box(c - w * 0.225, 0.0, -d, c + w * 0.225, 0.6, -d + 1.24)
	k.put(Parts.rug(k, ["rp.#5a1f1c", "kl.brown", "rp.#26334c", "kl.awayo"][n % 4], 1.7, 2.3, ["rp.#1f1a1c", "wo.#3a322b", "rp.#6b5136", "wo.#3a322b"][n % 4]), Transform3D(Basis(Vector3.UP, 0.08 * s), Vector3(0.1 * s, 0.012, -2.7)))
	k.put(Parts.tray_table(k, 0.36, 0.34, "copp"), Transform3D(Basis.IDENTITY, Vector3(0.1 * s, 0.02, -2.6)))
	for i in 3:
		var a := i * 2.1 + n
		k.put(Parts.cushion(k, ["wo.#5a2a24", "wo.#2c3a54", "wo.#7a5f3a", "wo.#4a3a2e"][(n + i) % 4], 0.46, 0.46, 0.13), Transform3D(Basis(Vector3.UP, a), Vector3(0.1 * s + cos(a) * 0.72, 0.02, -2.6 + sin(a) * 0.72)))
	k.put(Parts.jar(k, 0.62, ["cu.#7d4a30", "cu.#54402f", "gz.#d6d0c0"][n % 3], "cu.#54402f"), Transform3D(Basis.IDENTITY, Vector3(-s * (w * 0.5 - 0.45), 0.0, -0.75)))
	k.put(Parts.arm_lamp(k, "g.amber", "brass"), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (w * 0.5 - 0.09), 1.75, -2.4)))
	k.pop()
	var yaw := fr.basis.get_euler().y
	var list: Array = [["xanadu_common_hearth", -s * (w * 0.5 - 0.62), -3.1, s * 90.0], ["xanadu_common_chest", s * (w * 0.5 - 0.50), -1.35, -s * 90.0]]
	list.append([["xanadu_common_loom", s * (w * 0.5 - 0.75), -3.35, -s * 90.0], ["xanadu_common_scroll_rack", s * (w * 0.5 - 0.42), -3.3, -s * 90.0], ["xanadu_common_table", s * (w * 0.5 - 0.62), -3.3, 90.0], ["xanadu_common_tool_rack", s * (w * 0.5 - 0.36), -3.3, -s * 90.0]][n % 4])
	for q: Array in list:
		z.prop(str(q[0]), fr * Vector3(q[1], 0.006, q[2]), yaw + deg_to_rad(float(q[3])), 1.0, PALE.merged({"ceramic": "pt.cm"}) if str(q[0]).ends_with("hearth") else PALE)
	z.omni(fr * Vector3(0.0, 1.9, -2.7), WARM, 1.0, 4.6, {"role": "eve", "by": 0.45, "nogi": true})
