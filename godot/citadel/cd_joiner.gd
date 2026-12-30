extends RefCounted
## THE JOINER'S SHOP (2026-12-29). The catalogue's plain furniture stands on the bent legs of a French parlour, one stool like another, and the same red cushion on it in forty rooms.
## So what is sat on, written at, slept in and hung up here is of our own making: turned posts from Khorasan, rush and cane, the carved block seats of the Andes, boards with stepped
## ends, cusped aprons. cd_zone.gd's prop() asks here first (make()); what is not in MAKE comes out of the catalogue as before. Every piece keeps the catalogue's footprint and the
## height of its top, for the rooms have put their own things on them. It faces +z, its back to a wall is at -z.
## What wood it is of the room says (its palette's "wood"), or the house; the wool on it is dyed as the house dyes (DYE), in the Wheel House as the Order does in whose room it stands.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")

## two wools for every house, dark ones: madder, indigo, walnut, weld, as they come out of the vat
const DYE := {"gate": ["2c3d59", "6b2c22"], "court": ["5e2a22", "24463f"], "talar": ["233a55", "6b2a24"], "decree": ["5c1f1c", "8a6a2c"], "waiting": ["1f4a52", "52302a"],
	"feast": ["5a1f26", "7d5c24"], "sultan": ["4e2038", "1f3550"], "divan": ["243c5c", "632a22"], "cups": ["5e2442", "1f4f55"], "upper": ["27402e", "6b2c22"], "tower": ["2c3d59", "7d5c24"],
	"dome": ["1c1b1d", "938b7a"], "ice": ["22384a", "bdb5a2"], "harem": ["5e2c3e", "2a4a58"], "sea": ["1f3a44", "6d4a26"], "kitchen": ["4d3a24", "31414b"], "under": ["31414b", "6b2c22"],
	"way": ["4d3a24", "31414b"], "mint": ["234235", "6d4a22"], "seals": ["5e2a26", "2c3d59"], "vizier": ["1f3560", "b3a78a"], "envoys": ["6d4a1e", "2a3f58"], "guard": ["5e2620", "35424c"],
	"bath": ["1d4a50", "7d4a28"], "yard": ["6d3c20", "2f4a55"], "temple": ["5a1f1c", "8f7a3c"], "street": ["7d3c1e", "1f4a5a"], "night": ["1c2440", "4a4a52"], "rills": ["1f4a52", "7d5c24"],
	"forest": ["27402e", "4d3a24"], "chasm": ["22384a", "6b2c22"], "bowl": ["6b2c22", "7d5c24"]}
## the Wheel House's, from the gold room round by the east: gold, saffron, green, turquoise, blue, violet, white, crimson
const ORDERS := [["8a6a24", "4a1f1c"], ["8c4a1c", "33261c"], ["28452f", "8a6a2c"], ["1f5a5c", "1c1a1d"], ["1f3a66", "8a6a2c"], ["3a2a52", "8f8470"], ["b3a994", "4a4a46"], ["5f1a1c", "b3a78a"]]
const WOOD := {"decree": "blkw", "sultan": "wal", "cups": "wal", "dome": "blkw", "feast": "blkw", "harem": "wal", "guard": "oak.d", "gate": "oak.d", "yard": "elm.g", "kitchen": "elm.g", "ice": "elm.g", "sea": "oak",
	"mint": "oak.d", "seals": "oak.d", "street": "elm.g", "chasm": "wal.o", "bowl": "wal.o", "forest": "wal.o", "rills": "wal.o"}
## which stool a house has: rush from the joiner; the carved block of the south; three legs; two crossed; an hourglass of cane
const STOOL := {"gate": "fold", "court": "fold", "guard": "fold", "decree": "tiana", "sultan": "tiana", "cups": "tiana", "dome": "cane", "harem": "cane", "waiting": "cane", "bath": "cane", "upper": "cane", "tower": "cane",
	"yard": "three", "kitchen": "three", "ice": "three", "sea": "three", "under": "three", "street": "three", "chasm": "three", "way": "three", "seals": "rush", "mint": "rush", "divan": "rush", "feast": "rush", "envoys": "rush"}

## what is made here: [how, and what one bumps into]
const MAKE := {
	"xanadu_common_stool": ["stool", [-0.20, 0.0, -0.20, 0.20, 0.455, 0.20]],
	"xanadu_common_bench": ["bench", [-0.81, 0.0, -0.20, 0.81, 0.472, 0.20]],
	"xanadu_court_desk": ["desk", [-0.75, 0.0, -0.35, 0.75, 1.21, 0.35]],
	"xanadu_common_desk": ["desk", [-0.65, 0.0, -0.33, 0.65, 1.11, 0.33]],
	"xanadu_works_scribe_desk": ["slope", [-0.60, 0.0, -0.30, 0.60, 1.14, 0.30]],
	"jn_high_stool": ["high_stool", [-0.19, 0.0, -0.19, 0.19, 0.705, 0.19]],      # (not in the catalogue: cd_zone.gd `prop` gives the common one where this file is switched off)
	"xanadu_common_workbench": ["workbench", [-0.82, 0.0, -0.35, 0.82, 0.91, 0.35]],
	"xanadu_common_table": ["table", [-0.90, 0.0, -0.47, 0.90, 0.80, 0.47]],
	"xanadu_court_table": ["great_table", [-1.20, 0.0, -0.52, 1.20, 0.815, 0.52]],
	"xanadu_court_low_table": ["low_table", [-0.55, 0.0, -0.39, 0.55, 0.466, 0.39]],
	"xanadu_common_bed": ["bed", [-0.57, 0.0, -1.01, 0.57, 0.62, 1.01]],
	"xanadu_common_robe_rack": ["robe_rack", [-0.80, 0.0, -0.22, 0.80, 1.80, 0.22]],
	"xanadu_court_instrument_rack": ["music_rack", [-0.92, 0.0, -0.16, 0.92, 1.94, 0.16]],
	"xanadu_common_hour_drum": ["drum", [-0.68, 0.0, -0.40, 0.68, 1.88, 0.40]],
	"xanadu_court_birdcage": ["cage", [-0.22, 0.0, -0.22, 0.22, 1.80, 0.22]],
	"xanadu_court_astrolabe": ["astrolabe", [-0.30, 0.0, -0.26, 0.30, 1.52, 0.26]],
	"xanadu_common_water_clock": ["clepsydra", [-0.83, 0.0, -0.36, 0.83, 2.40, 0.36]],
	"xanadu_works_weigh_scale": ["scale", [-0.50, 0.0, -0.22, 0.50, 1.33, 0.22]],
	"xanadu_common_wall_shelves": ["shelves", [-0.60, 0.0, -0.15, 0.60, 1.54, 0.15]],
	"xanadu_book_lectern": ["lectern", [-0.55, 0.0, -0.30, 0.55, 1.15, 0.30]],
	"xanadu_court_dulcimer": ["dulcimer", [-0.47, 0.0, -0.46, 0.47, 0.60, 0.40]],
	"xanadu_common_tool_rack": ["tools", [-0.79, 0.0, -0.18, 0.79, 1.96, 0.12]],
	"xanadu_common_tea_copper": ["samovar", [-0.62, 0.0, -0.50, 0.62, 1.70, 0.52]],
	"xanadu_common_hearth": ["hearth", [-0.75, 0.0, -0.40, 0.75, 1.90, 0.40]],
}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a dye that has been sat on for thirty years: a fifth of it gone, and a little of the light
static func soft(h: String) -> String:
	var c := Color(h)
	var l := c.get_luminance()
	return Color(lerpf(c.r, l, 0.20) * 0.86, lerpf(c.g, l * 0.97, 0.20) * 0.86, lerpf(c.b, l * 0.90, 0.20) * 0.86).to_html(false)


## what whoever makes a piece is told of it: its wood, its metal, two wools, a number of its own, the house it goes to (cd_cabinet.gd asks too)
static func told(z: Node3D, key: String, p: Vector3, pal: Dictionary) -> Dictionary:
	var id: String = z.get("id")
	var h := absi(hash(Vector2i(roundi(p.x * 4.0), roundi(p.z * 4.0))))
	var two: Array = DYE.get(id, ["5e2a22", "2c3d59"])
	if id == "wheel":
		two = ORDERS[posmod(roundi(atan2(p.x, -p.z) / (PI * 0.25)), 8)]
	var room := absi(hash(Vector2i(floori(p.x / 7.0), floori(p.z / 7.0))))
	var c := {"w": str(pal.get("wood", pal.get("wood_", WOOD.get(id, "wal")))), "t": str(pal.get("gold", "brass")), "a": str(two[room % 2]), "b": str(two[(room + 1) % 2]), "n": h % 97, "z": id, "court": key.contains("_court_")}
	const WOODS := ["wal", "wal.o", "oak", "oak.d", "elm.g", "blkw", "maho", "beam", "cdr"]
	if not c["w"] in WOODS:
		c["w"] = WOOD.get(id, "wal")
	if str(pal.get("lacquer", "")) in WOODS:
		c["w"] = str(pal["lacquer"])
	c["a"] = soft(c["a"])
	c["b"] = soft(c["b"])
	return c


## key: the catalogue's name for it; p: where, in the zone's axes. Says whether it was made here
static func make(z: Node3D, k: Cd, key: String, p: Vector3, yaw: float, s: float, pal: Dictionary) -> bool:
	if not MAKE.has(key) or k == null:
		return false
	var id: String = z.get("id")
	var room := absi(hash(Vector2i(floori(p.x / 7.0), floori(p.z / 7.0))))
	var c := told(z, key, p, pal)
	var nm: String = ""
	match str(MAKE[key][0]):
		"stool": nm = stool(k, STOOL.get(id, ["rush", "cane", "tiana", "rush"][room % 4] if id == "wheel" else "rush"), c)
		"bench": nm = bench(k, c)
		"desk": nm = desk(k, c)
		"slope": nm = slope(k, c)
		"high_stool": nm = high_stool(k, c)
		"workbench": nm = workbench(k, c)
		"table": nm = table(k, c)
		"great_table": nm = great_table(k, c)
		"low_table": nm = low_table(k, c)
		"bed": nm = bed(k, c)
		"robe_rack": nm = robe_rack(k, c)
		"music_rack": nm = music_rack(k, c)
		"drum": nm = drum(k, c)
		"cage": nm = cage(k, c)
		"astrolabe": nm = astrolabe(k, c)
		"clepsydra": nm = clepsydra(k, c)
		"scale": nm = scale(k, c)
		"shelves": nm = shelves(k, c)
		"lectern": nm = lectern(k, c)
		"dulcimer": nm = dulcimer(k, c)
		"tools": nm = tools(k, c)
		"samovar": nm = samovar(k, c)
		"hearth": nm = hearth(k, c)
	if nm == "":
		return false
	stand(k, nm, [MAKE[key][1]], p, yaw, s)
	return true


## a piece stood in its room, and what one bumps into when one walks at it: boxes
static func stand(k: Cd, nm: String, boxes: Array, p: Vector3, yaw: float, s: float) -> void:
	k.push(k.xf.affine_inverse() * Transform3D(Basis(Vector3.UP, yaw), p))
	k.put(nm, Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	for b: Array in boxes:
		k.sol_box(float(b[0]) * s, float(b[1]) * s, float(b[2]) * s, float(b[3]) * s, float(b[4]) * s, float(b[5]) * s)
	k.pop()


# ------------------------------------------------------------------ how a board is cut
## the grain of all that was drawn in this stuff since the vertex `from` runs along d; no two boards are out of the same place of the trunk
static func grain(p: Cd, key: String, from: int, d: Vector3) -> void:
	var b := p.buf(key)
	var D := (p.xf.basis * d).normalized()
	var u := b.u
	var t := b.t
	b.u = PackedVector2Array()
	b.t = PackedFloat32Array()
	var off := v2(fposmod(from * 0.0137, 1.0) * 1.7, fposmod(from * 0.0291, 1.0) * 2.3)
	for i in range(from, b.v.size()):
		var a := D.cross(b.n[i])
		if a.length_squared() < 0.03:
			continue
		a = a.normalized()
		u[i] = v2(b.v[i].dot(a), -b.v[i].dot(D)) + off
		t[i * 4] = a.x
		t[i * 4 + 1] = a.y
		t[i * 4 + 2] = a.z
		t[i * 4 + 3] = 1.0
	b.u = u
	b.t = t


static func board(p: Cd, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.004, skip := "") -> void:
	var from := p.buf(key).v.size()
	p.bx(key, x0, y0, z0, x1, y1, z1, ch, skip)
	var s := Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0))
	grain(p, key, from, Vector3.RIGHT if s.x >= s.y and s.x >= s.z else (Vector3.BACK if s.z >= s.y else Vector3.UP))


## a board cut to a line (closed, clockwise as one faces it), from z0 to z1
static func cut(p: Cd, key: String, l: PackedVector2Array, z0: float, z1: float, d := Vector3.UP) -> void:
	var from := p.buf(key).v.size()
	p.plate(key, l, z1)
	p.plate(key, l, z0, {"back": true})
	p.rule(key, Cd.up3(l, z1), Cd.up3(l, z0), 1.0, true, 0.75)
	grain(p, key, from, d)


## a board with steps up both its sides, as they cut a door's foot in the south: w wide, h high, a cusped hole between its feet
static func stepped(w: float, h: float, waist := 0.62, arch := 0.30, up := 0.42) -> PackedVector2Array:
	var a := w * 0.5
	var l := PackedVector2Array()
	var side: Array = [[1.0, 0.0], [1.0, 0.10], [lerpf(1.0, waist, 0.5), 0.10], [lerpf(1.0, waist, 0.5), 0.22], [waist, 0.22], [waist, 0.72], [lerpf(1.0, waist, 0.5), 0.72], [lerpf(1.0, waist, 0.5), 0.86], [1.0, 0.86], [1.0, 1.0]]
	for q: Array in side:
		l.append(v2(-a * float(q[0]), h * float(q[1])))
	for j in range(side.size() - 1, -1, -1):
		l.append(v2(a * float(side[j][0]), h * float(side[j][1])))
	if arch > 0.0:
		var o := Cd.outline("ogee", w * arch, h * up, 6)
		for j in range(o.size() - 1, -1, -1):
			l.append(o[j])
	return l


## the apron under a top: L long, its upper edge at y1, its lower one hanging down in n cusps
static func apron(L: float, y1: float, thin: float, deep: float, n: int) -> PackedVector2Array:
	var l := PackedVector2Array([v2(-L * 0.5, y1 - thin - deep), v2(-L * 0.5, y1), v2(L * 0.5, y1), v2(L * 0.5, y1 - thin - deep)])
	var w := L / n
	for j in range(n - 1, -1, -1):      # (from the right to the left: every bay an ogee, its point up)
		var tall := w * 0.45 * float(Cd.RISE["ogee"]) + 0.0001      # (drawn as high as such an arch is, and then pressed down: a flat one asked for outright would begin below its own foot)
		var o := Cd.outline("ogee", w * 0.90, tall, 5)
		for i in range(o.size() - 1, -1, -1):
			l.append(v2(o[i].x - L * 0.5 + w * (j + 0.5), o[i].y * deep / tall + y1 - thin - deep))
		if j > 0:      # (between two arches one drop, round)
			for i in range(1, 6):
				var a := PI * i / 6.0
				l.append(v2(-L * 0.5 + w * j + cos(a) * w * 0.05, y1 - thin - deep - sin(a) * w * 0.075))
	return l


## a turned post h high. "vase": it swells low down and goes up slender; "bead": straight, with three beads at its joints; "reed": eight-sided and tapering
static func post(p: Cd, key: String, at: Vector3, h: float, r: float, kind := "vase", seg := 12) -> void:
	match kind:
		"vase":
			Parts.turn(p, key, [[r * 0.62, 0.0], [r * 0.80, h * 0.025], [r * 0.80, h * 0.045], [r * 0.52, h * 0.065], [r * 0.60, h * 0.10], [r * 0.92, h * 0.22], [r, h * 0.31], [r * 0.90, h * 0.42], [r * 0.62, h * 0.62], [r * 0.50, h * 0.76],
				[r * 0.74, h * 0.785], [r * 0.74, h * 0.81], [r * 0.52, h * 0.83], [r * 0.80, h * 0.90], [r * 0.80, h]], seg, at)
		"bead":
			var l: Array = [[r * 0.72, 0.0], [r * 0.86, h * 0.03]]
			for y: float in [0.20, 0.52, 0.86]:
				l.append_array([[r * 0.80, h * y - r * 1.9], [r * 0.70, h * y - r * 1.5], [r * 1.08, h * y - r * 1.0], [r * 0.72, h * y - r * 0.5], [r * 1.16, h * y], [r * 0.72, h * y + r * 0.5], [r * 1.08, h * y + r], [r * 0.70, h * y + r * 1.5], [r * 0.80, h * y + r * 1.9]])
			l.append_array([[r * 0.84, h - 0.004], [r * 0.60, h], [0.0, h]])
			Parts.turn(p, key, l, seg, at)
		_:
			p.tube(key, PackedVector3Array([at, at + Vector3(0, h * 0.5, 0), at + Vector3(0, h, 0)]), [r * 0.70, r * 0.86, r], 8, true)


static func rung(p: Cd, key: String, a: Vector3, b: Vector3, r: float) -> void:
	p.tube(key, PackedVector3Array([a, a.lerp(b, 0.22), a.lerp(b, 0.5), a.lerp(b, 0.78), b]), [r * 0.78, r * 0.96, r * 1.24, r * 0.96, r * 0.78], 7)


# ------------------------------------------------------------------ what lies about
static func paper(p: Cd, at: Vector3, yaw: float, w: float, d: float, n: int, seed_ := 1) -> void:
	for j in n:
		p.push(Transform3D(Basis(Vector3.UP, yaw + 0.05 * sin(j * 2.7 + seed_)), at + Vector3(0.004 * sin(j * 1.9 + seed_), 0.004 * j, 0.004 * cos(j * 3.1))))
		p.bx("pp.#%s" % ["cdbf9f", "c4b48f", "d2c6a9"][(j + seed_) % 3], -w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.0038, d * 0.5, 0.0, "b")
		p.pop()


## a written leaf, flat on what lies under it
static func leaf(p: Cd, at: Vector3, yaw: float, w: float, d: float, nr: int) -> void:
	p.push(Transform3D(Basis(Vector3.UP, yaw), at))
	p.piece_of("page.%s" % ["a", "c", "d", "l", "n"][nr % 5], Vector3(-w * 0.5, 0.002, d * 0.5), Vector3(w * 0.5, 0.002, d * 0.5), Vector3(w * 0.5, 0.002, -d * 0.5), Vector3(-w * 0.5, 0.002, -d * 0.5), Rect2(nr, 0, 1, 1))
	p.pop()


static func roll(p: Cd, at: Vector3, yaw: float, l: float, r: float, kind := 3, tie := "") -> void:
	var d := Vector3(cos(yaw), 0, -sin(yaw)) * l * 0.5
	scroll(p, at - d + Vector3(0, r, 0), at + d + Vector3(0, r, 0), r, kind)
	if tie != "":
		p.tube(tie, PackedVector3Array([at - d * 0.05 + Vector3(0, r, 0), at + d * 0.05 + Vector3(0, r, 0)]), r + 0.0014, 12, true)


## a roll from a to b (neither above the other), at either end the turns of the paper; kind: how old (0 brown, 4 new)
static func scroll(p: Cd, a: Vector3, b: Vector3, r: float, kind := 3, seg := 12) -> void:
	const PAPER := ["pp.#4d453a", "pp.#80735e", "pp.#a19376", "pp.#beaf8e", "pp.#d3c8ae"]
	p.tube(PAPER[kind], PackedVector3Array([a, b]), r, seg)
	for s in 2:
		var at := b if s == 0 else a
		var d := (b - a).normalized() * (1.0 if s == 0 else -1.0)
		var across := Vector3.UP.cross(d).normalized()
		var end := PackedVector3Array()
		for i in seg:
			var g := TAU * i / seg
			end.append(at + across * cos(g) * r + Vector3(0, sin(g) * r, 0))
		var E := p.xf * at      # (the picture's middle on the roll's)
		var N := (p.xf.basis * d).normalized()
		var ua := Vector3.UP.cross(N).normalized()
		p.face("rl.%d" % kind, end, d, v2(0.0555 - E.dot(ua), 0.0555 + E.dot(N.cross(ua))))


## a book lying down, its back toward -z
static func tome(p: Cd, at: Vector3, yaw: float, w: float, d: float, h: float, skin_: String) -> void:
	p.push(Transform3D(Basis(Vector3.UP, yaw), at))
	p.bx(skin_, -w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.004, d * 0.5, 0.001)
	p.bx("pp.#c4b592", -w * 0.5 + 0.005, 0.004, -d * 0.5 + 0.004, w * 0.5 - 0.005, h - 0.004, d * 0.5 - 0.005, 0.001, "tb")
	p.bx(skin_, -w * 0.5, h - 0.004, -d * 0.5, w * 0.5, h, d * 0.5, 0.001)
	p.bx(skin_, -w * 0.5, 0.002, -d * 0.5 - 0.004, w * 0.5, h - 0.002, -d * 0.5 + 0.004, 0.002)
	p.pop()


static func ink(p: Cd, at: Vector3, key := "bron") -> void:
	Parts.turn(p, key, [[0.030, 0.0], [0.036, 0.006], [0.038, 0.026], [0.026, 0.038], [0.019, 0.042], [0.021, 0.048], [0.017, 0.048], [0.015, 0.040]], 14, at)
	p.flat("li.d3", Cd.ring(12, 0.016, v2(at.x, at.z)), at.y + 0.041)


static func pens(p: Cd, at: Vector3, clay: String, n := 4) -> void:
	Parts.turn(p, clay, [[0.024, 0.0], [0.030, 0.010], [0.031, 0.055], [0.027, 0.080], [0.029, 0.086], [0.025, 0.086], [0.023, 0.07]], 14, at)
	for j in n:
		var a := j * 2.1 + at.x * 7.0
		p.tube("bamb" if j % 2 == 0 else "horn", PackedVector3Array([at + Vector3(cos(a) * 0.008, 0.03, sin(a) * 0.008), at + Vector3(cos(a) * (0.024 + 0.006 * (j % 3)), 0.175 + 0.012 * (j % 3), sin(a) * 0.026)]), 0.0032, 5, true)


static func pot(p: Cd, at: Vector3, r: float, h: float, key: String) -> void:
	Parts.turn(p, key, [[r * 0.55, 0.0], [r * 0.62, h * 0.03], [r * 0.94, h * 0.30], [r, h * 0.52], [r * 0.86, h * 0.76], [r * 0.60, h * 0.90], [r * 0.66, h], [r * 0.56, h], [r * 0.50, h * 0.88]], 16, at)
	p.flat("void", Cd.ring(12, r * 0.52, v2(at.x, at.z)), at.y + h * 0.90)


# ------------------------------------------------------------------ to sit on
static func stool(k: Cd, kind: String, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_%s_%s_%s" % [kind, w, c["a"] if kind != "rush" and kind != "three" else ""]
	if k.has_part(nm):
		return nm
	var wool := "wo.#" + str(c["a"])
	var second := "wo.#" + str(c["b"])
	var fold := Parts.folded(k, wool, 0.33, 0.27, 2, 0.013) if kind == "tiana" else ""
	var p := k.piece(nm, 46.0)
	match kind:
		"rush":      # a square frame, and on it a seat of twisted rush laid from corner to corner
			const R := 0.170
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					post(p, w, Vector3(sx * R, 0, sz * R), 0.472, 0.0205, "bead", 10)
			for s: float in [-1.0, 1.0]:
				for y: float in [0.120, 0.225]:
					rung(p, w, Vector3(-R, y + 0.030, s * R), Vector3(R, y + 0.030, s * R), 0.0095)
					rung(p, w, Vector3(s * R, y, -R), Vector3(s * R, y, R), 0.0095)
			for q in 4:
				p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Vector3.ZERO))
				var rows: Array = []
				var from := p.buf("rush").v.size()
				for i in 29:      # (fourteen strands to a side; the first go round the frame)
					var t := maxf(0.0, (i - 4) / 24.0)
					var a := (R + 0.006) * (1.0 - t)
					var y := 0.452 - 0.020 * (1.0 - pow(1.0 - t, 2.0)) + (0.0 if i % 2 == 1 else -0.0055)
					var zz := a
					if i < 4:
						zz = R + [0.004, 0.018, 0.020, 0.012][i]
						y = [0.418, 0.426, 0.440, 0.450][i]
						a = R - 0.012
					var row := PackedVector3Array()
					for j in 5:
						row.append(Vector3(lerpf(-a, a, j / 4.0), y, zz))
					rows.append(row)
				p.sheet("rush", rows, false, 1.0)
				grain(p, "rush", from, Vector3.RIGHT)
				p.pop()
		"tiana":      # one block: a foot in three steps, a waist, the same steps upward, and a seat hollowed like a hand
			for q: Array in [[0.196, 0.0, 0.040, 0.176], [0.152, 0.040, 0.078, 0.150], [0.108, 0.078, 0.116, 0.124], [0.066, 0.116, 0.272, 0.096], [0.108, 0.272, 0.306, 0.124], [0.152, 0.306, 0.340, 0.150]]:
				board(p, w, -float(q[0]), q[1], -float(q[3]), q[0], q[2], q[3], 0.005)
			var l := PackedVector2Array([v2(-0.172, 0.340), v2(-0.200, 0.400), v2(-0.212, 0.452)])
			for j in 15:
				var x := lerpf(-0.200, 0.200, j / 14.0)
				l.append(v2(x, 0.422 + 0.036 * pow(absf(x) / 0.200, 2.4)))
			l.append_array([v2(0.212, 0.452), v2(0.200, 0.400), v2(0.172, 0.340)])
			cut(p, w, l, -0.186, 0.186, Vector3.RIGHT)
			for s: float in [-1.0, 1.0]:      # inlaid before and behind: a stepped cross, and a row of lozenges under the edge
				p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
				p.plate("lq.#" + str(c["a"]), Cd.moved(Cd.outline("chak", 0.096, 0.096), v2(0, 0.146)), 0.0964)
				p.plate(str(c["t"]), Cd.moved(Cd.outline("chak", 0.034, 0.034), v2(0, 0.177)), 0.0968)
				for j in 7:
					var x := -0.135 + 0.045 * j
					p.plate("horn" if j % 2 == 0 else "lq.#" + str(c["b"]), PackedVector2Array([v2(x - 0.015, 0.373), v2(x, 0.386), v2(x + 0.015, 0.373), v2(x, 0.360)]), 0.1864)
				p.pop()
			p.put_flat(fold, Transform3D(Basis.IDENTITY, Vector3(0, 0.427, 0)), k)
		"three":      # a slab with a hollow in it and three legs through it, wedged
			p.lathe(w, PackedVector2Array([v2(0.0, 0.398), v2(0.150, 0.398), v2(0.172, 0.408), v2(0.180, 0.426), v2(0.176, 0.446), v2(0.158, 0.455), v2(0.10, 0.447), v2(0.0, 0.441)]), 22)
			for j in 3:
				var a := TAU * j / 3.0 + 0.4
				var up := Vector3(cos(a) * 0.095, 0.410, sin(a) * 0.095)
				var low := Vector3(cos(a) * 0.196, 0.0, sin(a) * 0.196)
				p.tube(w, PackedVector3Array([low, low.lerp(up, 0.45), up]), [0.0145, 0.0205, 0.0170], 8, true)
				p.flat("endg", Cd.ring(8, 0.0165, v2(cos(a) * 0.092, sin(a) * 0.092)), 0.4475)
				p.bx("dead", cos(a) * 0.092 - 0.002, 0.4470, sin(a) * 0.092 - 0.0155, cos(a) * 0.092 + 0.002, 0.4482, sin(a) * 0.092 + 0.0155, 0.0, "b")
			for j in 3:
				var a := TAU * j / 3.0 + 0.4
				var b := a + TAU / 3.0
				p.tube(w, PackedVector3Array([Vector3(cos(a) * 0.168, 0.115 + 0.02 * j, sin(a) * 0.168), Vector3(cos(b) * 0.164, 0.115 + 0.02 * j, sin(b) * 0.164)]), 0.0085, 6)
		"fold":      # two pairs of legs crossed, and a hide between: it goes on a saddle
			for s: float in [-1.0, 1.0]:
				for e: float in [-1.0, 1.0]:
					var line := PackedVector3Array()
					for i in 9:
						var t := i / 8.0
						line.append(Vector3(e * lerpf(-0.188, 0.188, t), 0.436 * (t + 0.055 * sin(TAU * t)), s * (0.150 + 0.011 * e)))
					p.tube(w, line, [0.0150, 0.0125, 0.0115, 0.0130, 0.0150, 0.0130, 0.0115, 0.0125, 0.0140], 8, true)
					Parts.turn(p, str(c["t"]), [[0.0165, 0.0], [0.0175, 0.006], [0.0160, 0.026], [0.0140, 0.030]], 9, Vector3(-e * 0.188, 0, s * (0.150 + 0.011 * e)))
				p.lathe_z(str(c["t"]), Vector3(0, 0.218, s * 0.150 + 0.016), 0.012, 0.003, 10)
				p.lathe_z(str(c["t"]), Vector3(0, 0.218, s * 0.150 - 0.016), 0.012, 0.003, 10)
				for q: Array in [[0.436, 0.0150], [0.030, 0.0100]]:
					p.tube(w, PackedVector3Array([Vector3(s * 0.186, q[0], -0.190), Vector3(s * 0.186, q[0], 0.190)]), q[1], 9, true)
			var rows: Array = []
			for i in 17:
				var u := i / 8.0 - 1.0
				var row := PackedVector3Array()
				var y := 0.4535 - 0.034 * (1.0 - pow(absf(u), 2.2))
				var x := u * 0.186
				if absf(u) > 0.99:
					x = signf(u) * 0.2035
					y = 0.430
				for j in 7:
					var ww := lerpf(-0.166, 0.166, j / 6.0) * (1.0 - 0.10 * (1.0 - u * u))
					row.append(Vector3(x, y + 0.006 * pow(absf(j / 3.0 - 1.0), 2.0) * (1.0 - u * u), ww))
				rows.append(row)
			p.sheet("le.#" + str(c["a"]), rows, false, -1.0, true)
			for s: float in [-1.0, 1.0]:
				for j in 6:
					p.ball(str(c["t"]), Vector3(s * 0.2035, 0.437, -0.13 + 0.052 * j), 0.0052, 7, 0.8)
		_:      # canes crossed into an hourglass, bound at the waist with wool
			for q in 18:
				for s: float in [-1.0, 1.0]:
					var a := TAU * q / 18.0
					var b := a + s * deg_to_rad(104.0)
					p.tube("cane", PackedVector3Array([Vector3(cos(a) * 0.186, 0.012, sin(a) * 0.186), Vector3(cos(b) * 0.180, 0.424, sin(b) * 0.180)]), 0.0048, 4)
			for y: float in [0.012, 0.030, 0.408]:
				Parts.turn(p, "cane", _tore(0.188 if y < 0.1 else 0.183, 0.0085, 6), 26, Vector3(0, y, 0))
			Parts.turn(p, wool, [[0.1215, 0.180], [0.1255, 0.188], [0.1215, 0.200], [0.1225, 0.212]], 24)
			Parts.turn(p, second, [[0.1215, 0.206], [0.1245, 0.215], [0.1245, 0.222], [0.1215, 0.231]], 24)
			Parts.turn(p, wool, [[0.1225, 0.225], [0.1215, 0.237], [0.1255, 0.249], [0.1215, 0.257]], 24)
			Parts.turn(p, "wick", [[0.176, 0.438], [0.150, 0.445], [0.080, 0.441], [0.0, 0.436]], 26)
			for q in 26:      # and wool wound about its edge, turn by turn
				var a := TAU * (q + 0.5) / 26.0
				p.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.184, 0.434, sin(a) * 0.184)))
				p.lathe_z(wool if q % 13 > 2 else second, Vector3.ZERO, 0.0185, 0.0465, 7)
				p.pop()
	return nm


static func _tore(R: float, r: float, n: int) -> Array:
	var l: Array = []
	for i in n + 1:
		var a := -PI * 0.5 + TAU * i / n
		l.append([R + cos(a) * r, sin(a) * r])
	return l


static func bench(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var soft: bool = not c["z"] in ["guard", "gate", "chasm", "temple"]
	var nm := "jn_bench_%s_%s" % [w, c["a"] if soft else ""]
	if k.has_part(nm):
		return nm
	var pad := Parts.cushion(k, "wo.#" + str(c["a"]), 1.50, 0.35, 0.055, "wo.#" + str(c["b"])) if soft else ""
	var p := k.piece(nm, 60.0)
	var top := 0.424 if soft else 0.472
	for e: float in [-1.0, 1.0]:
		board(p, w, -0.812, top - 0.040, e * 0.101 - 0.099, 0.812, top, e * 0.101 + 0.099, 0.007)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.600, 0, 0)))
		cut(p, w, stepped(0.376, top - 0.040, 0.66, 0.30, 0.42), -0.021, 0.021)
		p.pop()
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, s * 0.128)))
		cut(p, w, apron(1.158, top - 0.040, 0.022, 0.046, 7), -0.011, 0.011, Vector3.RIGHT)
		p.pop()
		board(p, w, s * 0.660 - 0.012, 0.176, -0.010, s * 0.660 + 0.012, 0.262, 0.010, 0.003)      # the wedge that holds it all
	board(p, w, -0.730, 0.192, -0.017, 0.730, 0.246, 0.017, 0.005)
	if soft:
		p.put_flat(pad, Transform3D(Basis.IDENTITY, Vector3(0, top - 0.001, 0)), k)
	return nm


# ------------------------------------------------------------------ to eat at, to work at
static func table(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_table_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	for j in 4:
		var a := -0.462 + 0.231 * j
		board(p, w, -0.812 + 0.004 * (j % 2), 0.752, a + 0.0015, 0.812 - 0.005 * ((j + 1) % 2), 0.798, a + 0.2295, 0.004)
	for s: float in [-1.0, 1.0]:
		board(p, w, minf(s * 0.814, s * 0.900), 0.750, -0.468, maxf(s * 0.814, s * 0.900), 0.798, 0.468, 0.006)      # (a board across the ends of the others)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.610, 0, 0)))
		cut(p, w, stepped(0.80, 0.752, 0.56, 0.28, 0.30), -0.028, 0.028)
		p.pop()
		board(p, w, s * 0.690 - 0.016, 0.205, -0.014, s * 0.690 + 0.016, 0.330, 0.014, 0.004)
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, s * 0.300)))
		cut(p, w, apron(1.164, 0.752, 0.030, 0.060, 5), -0.013, 0.013, Vector3.RIGHT)
		p.pop()
	board(p, w, -0.780, 0.226, -0.022, 0.780, 0.306, 0.022, 0.006)
	return nm


static func great_table(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_great_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var t: String = c["t"]
	for x: float in [-1.08, 0.0, 1.08]:
		for s: float in [-1.0, 1.0]:
			post(p, w, Vector3(x, 0, s * 0.42), 0.655, 0.045, "vase", 14)
			board(p, w, x - 0.040, 0.655, s * 0.42 - 0.040, x + 0.040, 0.760, s * 0.42 + 0.040, 0.005)
			Parts.turn(p, t, [[0.030, 0.0], [0.0385, 0.004], [0.0385, 0.018], [0.031, 0.022]], 14, Vector3(x, 0, s * 0.42))
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, s * 0.440)))
		for x: float in [-0.54, 0.54]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
			cut(p, w, apron(0.998, 0.760, 0.038, 0.070, 5), -0.012, 0.012, Vector3.RIGHT)
			p.pop()
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 1.10, 0, 0)))
		cut(p, w, apron(0.758, 0.760, 0.038, 0.070, 4), -0.012, 0.012, Vector3.RIGHT)
		p.pop()
		rung(p, w, Vector3(-1.08, 0.150, s * 0.42), Vector3(0.0, 0.150, s * 0.42), 0.015)
		rung(p, w, Vector3(0.0, 0.150, s * 0.42), Vector3(1.08, 0.150, s * 0.42), 0.015)
		rung(p, w, Vector3(s * 1.08, 0.110, -0.42), Vector3(s * 1.08, 0.110, 0.42), 0.015)
	rung(p, w, Vector3(0, 0.110, -0.42), Vector3(0, 0.110, 0.42), 0.015)
	_inlaid(p, c, 2.40, 1.04, 0.760, 0.815)
	return nm


## a top with a frame, a line of metal, a strip of marquetry, another line, and hide in the middle
static func _inlaid(p: Cd, c: Dictionary, wide: float, deep: float, y0: float, y1: float, rim := 0.070) -> void:
	var w: String = c["w"]
	var a := wide * 0.5
	var b := deep * 0.5
	for s: float in [-1.0, 1.0]:
		board(p, w, -a, y0, minf(s * b, s * (b - rim)), a, y1, maxf(s * b, s * (b - rim)), 0.007)
		board(p, w, minf(s * a, s * (a - rim)), y0, -b + rim, maxf(s * a, s * (a - rim)), y1, b - rim, 0.007, "ns")
	board(p, w, -a + rim, y0 + 0.004, -b + rim, a - rim, y1 - 0.004, b - rim, 0.0, "ewns")
	var ring := func(key: String, g0: float, g1: float, y: float) -> void:
		var o := Cd.rect2(-a + g0, -b + g0, a - g0, b - g0)
		var i := Cd.rect2(-a + g1, -b + g1, a - g1, b - g1)
		for j in 4:
			p.quad(key, Vector3(o[j].x, y, o[j].y), Vector3(o[(j + 1) % 4].x, y, o[(j + 1) % 4].y), Vector3(i[(j + 1) % 4].x, y, i[(j + 1) % 4].y), Vector3(i[j].x, y, i[j].y), Vector3.UP)
	ring.call(str(c["t"]), rim, rim + 0.004, y1 - 0.0030)
	ring.call("horn" if c["t"] != "bron" else "blkw", rim + 0.004, rim + 0.017, y1 - 0.0032)
	ring.call(str(c["t"]), rim + 0.017, rim + 0.021, y1 - 0.0030)
	p.flat("le.#" + str(c["a"]), Cd.rect2(-a + rim + 0.021, -b + rim + 0.021, a - rim - 0.021, b - rim - 0.021), y1 - 0.0034)


static func low_table(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_low_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var lac := "lq.#" + str(c["a"])
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			board(p, w, sx * 0.500 - 0.021, 0.0, sz * 0.340 - 0.021, sx * 0.500 + 0.021, 0.428, sz * 0.340 + 0.021, 0.005)
	for s: float in [-1.0, 1.0]:      # painted boards between its legs, cut in arches
		for q: Array in [[0.958, 3, Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.340))], [0.638, 2, Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.500, 0, 0))]]:
			p.push(q[2])
			var L: float = q[0]
			var n: int = q[1]
			var holes: Array = []
			for j in n:
				holes.append(Cd.moved(Cd.outline("ogee", L / n - 0.075, 0.262, 7), v2(-L * 0.5 + L / n * (j + 0.5), 0.070)))
			p.skin(lac, -L * 0.5, L * 0.5, 0.045, 0.428, holes, 0.010)
			p.skin(w, -L * 0.5, L * 0.5, 0.045, 0.428, holes, -0.010, {"back": true})
			for l: PackedVector2Array in holes:
				p.rule(lac, Cd.up3(l, 0.010), Cd.up3(l, -0.010), -1.0, true, 0.8)
				var line := Cd.up3(Cd.grow(l, 0.011, true), 0.0112)
				line.append(line[0])
				p.tube(str(c["t"]), line, 0.0016, 4)
			p.pop()
	_inlaid(p, c, 1.10, 0.78, 0.428, 0.466, 0.045)
	return nm


static func workbench(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_work_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var sack := Parts.folded(k, "sk.br" if false else "wo.#" + str(c["b"]), 0.40, 0.30, 4, 0.022)
	var sh := Craft.shears(k, 0.19)
	var p := k.piece(nm, 60.0)
	for j in 3:
		var a := -0.345 + 0.216 * j
		board(p, "scrub", -0.815 + 0.012 * (j % 2), 0.750, a, 0.815 - 0.009 * ((j + 1) % 2), 0.810, a + 0.212, 0.007)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			var foot := Vector3(s * 0.690, 0.0, e * 0.300)
			var head := Vector3(s * 0.620, 0.752, e * 0.210)
			p.tube(w, PackedVector3Array([foot, foot.lerp(head, 0.5), head]), [0.030, 0.034, 0.031], 8, true)
		board(p, w, s * 0.620 - 0.035, 0.690, -0.300, s * 0.620 + 0.035, 0.752, 0.300, 0.005)
		board(p, w, s * 0.668 - 0.016, 0.205, -0.262, s * 0.668 + 0.016, 0.255, 0.262, 0.004)
	for j in 3:
		board(p, w, -0.700, 0.255, -0.240 + 0.162 * j, 0.700, 0.277, -0.240 + 0.162 * j + 0.152, 0.003)
	board(p, w, -0.800, 0.810, -0.345, 0.800, 0.908, -0.322, 0.005, "b")      # the board along its back, and what hangs from it
	for j in 6:
		var x := -0.66 + 0.24 * j
		p.tube(w, PackedVector3Array([Vector3(x, 0.878, -0.325), Vector3(x, 0.884, -0.288)]), 0.0065, 6, true)
	p.tube("rope", PackedVector3Array([Vector3(-0.42, 0.886, -0.300), Vector3(-0.455, 0.850, -0.296), Vector3(-0.42, 0.816, -0.292), Vector3(-0.385, 0.850, -0.296), Vector3(-0.42, 0.886, -0.300)]), 0.006, 5)
	p.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(0.45, 0.810, -0.06)))      # a tray with three pots in it
	board(p, w, -0.20, 0.0, -0.125, 0.20, 0.012, 0.125, 0.002)
	for s: float in [-1.0, 1.0]:
		board(p, w, -0.20, 0.012, s * 0.119 - 0.006, 0.20, 0.048, s * 0.119 + 0.006, 0.002, "b")
		board(p, w, s * 0.194 - 0.006, 0.012, -0.113, s * 0.194 + 0.006, 0.048, 0.113, 0.002, "bns")
	pot(p, Vector3(-0.115, 0.012, 0.0), 0.058, 0.125, "ad.#54402f")
	pot(p, Vector3(0.020, 0.012, 0.02), 0.048, 0.098, "cu.#5b564d")
	pot(p, Vector3(0.130, 0.012, -0.02), 0.052, 0.140, "ad.#54402f")
	p.pop()
	p.put_flat(sack, Transform3D(Basis(Vector3.UP, 0.2), Vector3(-0.38, 0.277, 0.0)), k)
	pot(p, Vector3(0.22, 0.277, 0.02), 0.10, 0.24, "ad.#54402f")
	p.put_flat(sh, Transform3D(Basis(Vector3.UP, -0.7), Vector3(0.02, 0.812, 0.10)), k)
	p.lathe_z("wal.p", Vector3(-0.30, 0.846, 0.09), 0.036, 0.115, 14)      # a mallet lying on its side
	p.tube("wal.p", PackedVector3Array([Vector3(-0.30, 0.846, 0.09), Vector3(-0.46, 0.824, 0.12), Vector3(-0.55, 0.822, 0.14)]), [0.0105, 0.0095, 0.0115], 7, true)
	p.ball("rope", Vector3(-0.08, 0.842, -0.14), 0.032, 10)      # and a ball of twine
	return nm


# ------------------------------------------------------------------ to write at
## a clerk's desk: turned legs, spindles at both sides, a shelf below; on its top, along the back, a loft of arches in which the papers sit like pigeons. Three of them, by what lies on it
static func desk(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var court: bool = c["court"]
	var v: int = c["n"] % 3
	var nm := "jn_desk_%s_%s_%d_%d" % [w, c["a"], int(court), v]
	if k.has_part(nm):
		return nm
	var beads := Craft.abacus(k, 0.30, 0.17, 9, 5) if v == 2 else ""
	var p := k.piece(nm, 70.0)
	var a := 0.75 if court else 0.65
	var b := 0.35 if court else 0.33
	var t: String = c["t"]
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var at := Vector3(sx * (a - 0.050), 0, sz * (b - 0.050))
			post(p, w, at, 0.640, 0.032, "vase", 12)
			board(p, w, at.x - 0.028, 0.640, at.z - 0.028, at.x + 0.028, 0.762, at.z + 0.028, 0.004)
			if court:
				Parts.turn(p, t, [[0.022, 0.0], [0.0285, 0.004], [0.0285, 0.016], [0.023, 0.019]], 12, at)
		for j in 5:      # the spindles
			post(p, w, Vector3(sx * (a - 0.050), 0.190, lerpf(-b + 0.115, b - 0.115, j / 4.0)), 0.462, 0.0105, "vase", 8)
		board(p, w, sx * (a - 0.050) - 0.014, 0.160, -b + 0.050, sx * (a - 0.050) + 0.014, 0.192, b - 0.050, 0.003)
		board(p, w, sx * (a - 0.050) - 0.014, 0.650, -b + 0.050, sx * (a - 0.050) + 0.014, 0.762, b - 0.050, 0.003)
	board(p, w, -a + 0.055, 0.166, -b + 0.030, a - 0.055, 0.186, -0.030, 0.003)      # (the shelf keeps to the back: here one has one's feet)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, b - 0.046)))
	cut(p, w, apron(a * 2.0 - 0.156, 0.762, 0.034, 0.066, 7 if court else 5), -0.010, 0.010, Vector3.RIGHT)
	p.pop()
	board(p, w, -a + 0.078, 0.690, -b + 0.036, a - 0.078, 0.762, -b + 0.058, 0.003)
	if court:
		_inlaid(p, c, a * 2.0, b * 2.0, 0.762, 0.802, 0.045)
	else:
		for j in 3:
			var d := b * 2.0 / 3.0
			board(p, w, -a, 0.762, -b + d * j, a, 0.800, -b + d * (j + 1) - 0.002, 0.004)
	# the loft
	var top := 1.150 if court else 1.060
	var n := 6 if court else 5
	var L := a * 2.0 - 0.050
	var za := -b + 0.012
	var zb := -b + 0.180
	var bay := L / n
	var holes: Array = []
	for j in n:
		holes.append(Cd.moved(Cd.outline("ogee", bay - 0.040, top - 0.800 - 0.075, 6), v2(-L * 0.5 + bay * (j + 0.5), 0.836)))
	var from := p.buf(w).v.size()
	p.skin(w, -L * 0.5, L * 0.5, 0.800, top, holes, zb)
	for l: PackedVector2Array in holes:
		p.rule(w, Cd.up3(l, zb), Cd.up3(l, zb - 0.014), -1.0, true, 0.8)
	grain(p, w, from, Vector3.RIGHT)
	board(p, w, -L * 0.5, 0.800, za, L * 0.5, top, za + 0.010, 0.0)
	for s: float in [-1.0, 1.0]:
		board(p, w, s * L * 0.5 - 0.008, 0.800, za, s * L * 0.5 + 0.008, top, zb + 0.002, 0.003, "b")
	for j in n - 1:
		board(p, w, -L * 0.5 + bay * (j + 1) - 0.005, 0.836, za + 0.010, -L * 0.5 + bay * (j + 1) + 0.005, top - 0.02, zb - 0.014, 0.0, "tbn")
	board(p, w, -L * 0.5, 0.826, za + 0.010, L * 0.5, 0.836, zb - 0.002, 0.0, "nsb")
	board(p, w, -L * 0.5 - 0.022, top, za - 0.006, L * 0.5 + 0.022, top + 0.020, zb + 0.026, 0.006)
	if court:      # stepped merlons along its top, and a line of metal under them
		p.crest(w, PackedVector2Array([v2(-L * 0.5 + 0.01, zb - 0.02), v2(L * 0.5 - 0.01, zb - 0.02)]), top + 0.020, 0.062, 0.040, {"kind": "step", "t": 0.014})
		p.bx(t, -L * 0.5, top - 0.016, zb + 0.001, L * 0.5, top - 0.012, zb + 0.003, 0.0, "n")
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + v + n * 7
	for j in n:
		var x := -L * 0.5 + bay * (j + 0.5)
		var what := (j * 2 + v) % 5
		if what < 2:      # rolls
			for q in 5:
				var r := rng.randf_range(0.013, 0.018)
				var px := x + (q % 3 - 1) * 0.037 + (0.018 if q > 2 else 0.0)
				var y := 0.836 + r + (0.031 if q > 2 else 0.0)
				scroll(p, Vector3(px, y, za + 0.02), Vector3(px, y, zb - 0.012 - rng.randf_range(0.0, 0.03)), r, [3, 2, 4, 3, 2][(q + j) % 5], 10)
		elif what == 2:      # papers on their side
			for q in 6:
				paper(p, Vector3(x + rng.randf_range(-0.012, 0.012), 0.836 + 0.017 * q, (za + zb) * 0.5), rng.randf_range(-0.06, 0.06), bay - 0.075, 0.125, 4, q + j)
				p.tube("wo.#" + str(c["a"] if q % 2 else c["b"]), PackedVector3Array([Vector3(x - 0.02, 0.8525 + 0.017 * q, za + 0.03), Vector3(x - 0.02, 0.8525 + 0.017 * q, zb - 0.018)]), 0.0010, 4)
		elif what == 3:      # books
			for q in 3:
				tome(p, Vector3(x + rng.randf_range(-0.006, 0.006), 0.836 + 0.036 * q, (za + zb) * 0.5 + 0.01), PI + rng.randf_range(-0.05, 0.05), bay - 0.072 - 0.012 * q, 0.13, 0.035, ["le.#3f2616", "le.#2a1a14", "le.#" + str(c["b"])][(q + j) % 3])
		else:
			pot(p, Vector3(x, 0.836, (za + zb) * 0.5 + 0.01), 0.045, 0.10, "gz.#" + str(c["b"]))
	# and on the top what is being done today
	ink(p, Vector3(a - 0.20, 0.802, 0.02), "bron")
	pens(p, Vector3(a - 0.11, 0.802, -0.06), "cu.#5b564d", 4)
	if v == 0:
		leaf(p, Vector3(0.02, 0.803, 0.12), 0.05, 0.22, 0.30, 11 + v)
		paper(p, Vector3(-0.36, 0.802, 0.04), 0.10, 0.23, 0.31, 9, 3)
		p.lathe_at("bron", v2(-0.33, 0.02), PackedVector2Array([v2(0.0, 0.838), v2(0.020, 0.838), v2(0.022, 0.846), v2(0.010, 0.858), v2(0.012, 0.872), v2(0.0, 0.878)]), 12)      # (a weight, or they would be on the floor)
	elif v == 1:
		tome(p, Vector3(-0.40, 0.802, 0.05), 0.2, 0.30, 0.22, 0.045, "le.#2a1a14")
		tome(p, Vector3(-0.39, 0.847, 0.05), -0.1, 0.26, 0.19, 0.032, "le.#" + str(c["b"]))
		leaf(p, Vector3(0.05, 0.803, 0.11), -0.08, 0.20, 0.28, 23)
		roll(p, Vector3(0.05, 0.803, -0.08), 0.12, 0.30, 0.012, 3, "wo.#" + str(c["a"]))
	else:
		p.put_flat(beads, Transform3D(Basis(Vector3.UP, 0.22) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.36, 0.816, 0.17)), k)
		leaf(p, Vector3(0.06, 0.803, 0.10), 0.02, 0.24, 0.30, 7)
		paper(p, Vector3(0.36, 0.802, 0.17), -0.3, 0.12, 0.16, 6, 8)
	return nm


## where a clerk stands, or sits high: a slope with a lip to it, a ledge at the back for the ink, a shelf for what is finished with, and a rung in front for one's feet. (He is at +z, as at
## every desk made here)
static func slope(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var t: String = c["t"]
	var v: int = c["n"] % 3
	var nm := "jn_slope_%s_%s_%d" % [w, c["a"], v]
	if k.has_part(nm):
		return nm
	var beads := Craft.abacus(k, 0.26, 0.15, 9, 5) if v == 2 else ""
	var p := k.piece(nm, 70.0)
	const A := 0.600
	const LOW := 0.985      # the slope's edges, at z .30 and z -.15
	const HIGH := 1.115
	var tilt := atan2(HIGH - LOW, 0.45)
	var L := v2(0.45, HIGH - LOW).length()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			post(p, w, Vector3(sx * 0.535, 0, sz * 0.245), 0.880, 0.030, "vase", 12)
			board(p, w, sx * 0.535 - 0.026, 0.880, sz * 0.245 - 0.026, sx * 0.535 + 0.026, 0.950, sz * 0.245 + 0.026, 0.004)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sx * 0.535, 0, 0)))      # its cheek, sawn to the slope (x runs to the back)
		cut(p, w, PackedVector2Array([v2(-0.268, 0.892), v2(-0.180, 0.872), v2(-0.090, 0.900), v2(0.0, 0.872), v2(0.090, 0.900), v2(0.180, 0.872), v2(0.268, 0.892), v2(0.280, HIGH - 0.026), v2(0.150, HIGH - 0.026), v2(-0.285, LOW - 0.022)]), -0.011, 0.011, Vector3.RIGHT)
		p.pop()
		rung(p, w, Vector3(sx * 0.535, 0.150, -0.245), Vector3(sx * 0.535, 0.150, 0.245), 0.013)
		for z_: float in [-0.12, 0.0, 0.12]:
			post(p, w, Vector3(sx * 0.535, 0.522, z_), 0.360, 0.0100, "vase", 8)
	rung(p, w, Vector3(-0.535, 0.236, 0.245), Vector3(0.535, 0.236, 0.245), 0.0150)
	rung(p, w, Vector3(-0.535, 0.236, -0.245), Vector3(0.535, 0.236, -0.245), 0.0130)
	board(p, w, -0.560, 0.500, -0.262, 0.560, 0.522, 0.150, 0.003)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.258)))
	cut(p, w, apron(1.020, LOW - 0.020, 0.036, 0.060, 5), -0.009, 0.009, Vector3.RIGHT)
	p.pop()
	board(p, w, -0.520, 0.930, -0.272, 0.520, HIGH - 0.026, -0.254, 0.003)
	# its back, which is what whoever has been summoned sees of it: framed, five fields, and in each a cusped arch cut through to the cloth behind
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.262)))
	board(p, w, -0.560, 0.522, -0.012, 0.560, 0.566, 0.022, 0.004)
	board(p, w, -0.560, 0.846, -0.012, 0.560, 0.890, 0.022, 0.004)
	board(p, w, -0.560, 0.890, -0.012, 0.560, HIGH - 0.026, 0.012, 0.003)
	for i in 6:
		var x := lerpf(-0.538, 0.538, i / 5.0)
		board(p, w, x - 0.022, 0.566, -0.012, x + 0.022, 0.846, 0.020, 0.003)
	p.bx("vt.#" + str(["2a1420", "14242c", "2a2414"][v]), -0.538, 0.560, -0.010, 0.538, 0.850, -0.004)
	for i in 5:
		var c0 := lerpf(-0.538, 0.538, (i + 0.5) / 5.0)
		var h0 := PackedVector2Array(Cd.moved(Cd.outline("cusp", 0.118, 0.212, 6), v2(c0, 0.590)))
		p.skin(w, c0 - 0.086, c0 + 0.086, 0.566, 0.846, [h0], 0.012)
		var a0 := PackedVector3Array()
		var b0 := PackedVector3Array()
		for q in h0:
			a0.append(Vector3(q.x, q.y, 0.012))
			b0.append(Vector3(q.x, q.y, -0.004))
		p.rule(w, a0, b0, -1.0, true)
		p.lathe_z(t, Vector3(c0, 0.920 + 0.052, 0.012), 0.021, 0.007, 14)
	for i in 14:      # and along the upper board a row of small bosses
		p.lathe_z(t, Vector3(lerpf(-0.525, 0.525, i / 13.0), 0.868, 0.022), 0.0065, 0.004, 8)
	p.pop()
	board(p, w, -A, HIGH - 0.026, -0.300, A, HIGH, -0.148, 0.004)
	for sx: float in [-1.0, 0.0, 1.0]:      # a rail of metal, so that nothing rolls off at the back
		p.tube(t, PackedVector3Array([Vector3(sx * 0.57, HIGH - 0.004, -0.284), Vector3(sx * 0.57, HIGH + 0.050, -0.284)]), 0.0042, 7)
	p.tube(t, PackedVector3Array([Vector3(-0.592, HIGH + 0.050, -0.284), Vector3(0.0, HIGH + 0.050, -0.284), Vector3(0.592, HIGH + 0.050, -0.284)]), 0.0050, 8, true)
	# what is finished with
	var rng := RandomNumberGenerator.new()
	rng.seed = 70 + v
	for j in 4:
		tome(p, Vector3(-0.30 + rng.randf_range(-0.012, 0.012), 0.522 + 0.040 * j, -0.06), rng.randf_range(-0.10, 0.10), 0.30 - 0.018 * j, 0.23, 0.039, ["le.#3f2616", "le.#2a1a14", "le.#" + str(c["b"]), "le.#33241a"][(j + v) % 4])
	for q in 6:
		var x := 0.12 + 0.045 * (q % 3) + (0.0225 if q > 2 else 0.0)
		scroll(p, Vector3(x, 0.543 + 0.036 * floori(q / 3.0), -0.23), Vector3(x + 0.004, 0.543 + 0.036 * floori(q / 3.0), 0.10 + rng.randf_range(-0.03, 0.03)), 0.020, [3, 2, 4, 3, 2, 3][q], 10)
	pot(p, Vector3(0.42, 0.522, -0.08), 0.070, 0.165, "gz.#" + str(c["b"]))
	# the ink, the pens, the sand
	ink(p, Vector3(0.36, HIGH, -0.225), "bron")
	pens(p, Vector3(0.47, HIGH, -0.220), "cu.#5b564d", 4)
	Parts.turn(p, "copp.k", [[0.020, 0.0], [0.030, 0.006], [0.032, 0.034], [0.024, 0.046], [0.027, 0.052], [0.020, 0.050], [0.0, 0.046]], 14, Vector3(0.26, HIGH, -0.222))
	# the slope itself, and on it what is being done today
	p.push(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, LOW, 0.300)))
	for j in 3:
		board(p, w, -A, -0.024, -L + L / 3.0 * j, A, 0.0, -L + L / 3.0 * (j + 1) - 0.002, 0.003)
	board(p, w, -A, -0.024, -0.004, A, 0.020, 0.016, 0.004)
	match v:
		0:      # the great ledger, open
			p.bx("le.#3f2616", -0.250, 0.0, -0.385, 0.250, 0.007, -0.030, 0.002)
			for s: float in [-1.0, 1.0]:
				p.bx("pp.#b8a882", minf(0.0, s * 0.240), 0.007, -0.378, maxf(0.0, s * 0.240), 0.022 if s < 0.0 else 0.015, -0.038, 0.0, "b")
				var y := 0.0226 if s < 0.0 else 0.0156
				var x0 := -0.238 if s < 0.0 else 0.003
				p.piece_of("page.f" if s < 0.0 else "page.h", Vector3(x0, y, -0.040), Vector3(x0 + 0.235, y, -0.040), Vector3(x0 + 0.235, y, -0.376), Vector3(x0, y, -0.376), Rect2(6.0 if s < 0.0 else 9.0, 0, 1, 1))
			paper(p, Vector3(0.42, 0.001, -0.20), -0.12, 0.16, 0.24, 8, 5)
		1:
			paper(p, Vector3(-0.34, 0.001, -0.20), 0.06, 0.21, 0.30, 12, 3)
			leaf(p, Vector3(0.03, 0.001, -0.19), 0.02, 0.24, 0.33, 27)
			p.tube(t, PackedVector3Array([Vector3(-0.35, 0.021, -0.30), Vector3(-0.18, 0.021, -0.29)]), 0.006, 8, true)
			roll(p, Vector3(0.38, 0.001, -0.10), 1.45, 0.24, 0.015, 3, "wo.#" + str(c["a"]))
		_:
			leaf(p, Vector3(0.05, 0.001, -0.20), -0.04, 0.24, 0.32, 31)
			p.put_flat(beads, Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.32, 0.014, -0.13)), k)
			paper(p, Vector3(0.40, 0.001, -0.22), 0.16, 0.15, 0.21, 6, 8)
	p.pop()
	return nm


## a stool as high as a counter wants it: four legs that stand apart, rungs between them, a seat turned out of one piece, hide nailed over it
static func high_stool(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var t: String = c["t"]
	var nm := "jn_high_%s_%s" % [w, t]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 46.0)
	const TOP := 0.655
	var at := func(j: int, y: float) -> Vector3:
		var r := lerpf(0.172, 0.104, y / TOP)
		return Vector3(r if j == 0 or j == 3 else -r, y, r if j < 2 else -r)
	for j in 4:
		p.tube(w, PackedVector3Array([at.call(j, 0.0), at.call(j, 0.10), at.call(j, 0.33), at.call(j, 0.56), at.call(j, TOP)]), [0.0125, 0.0155, 0.0200, 0.0160, 0.0135], 10, true)
		rung(p, w, at.call(j, 0.205 if j % 2 == 0 else 0.240), at.call((j + 1) % 4, 0.205 if j % 2 == 0 else 0.240), 0.0105)
		rung(p, w, at.call(j, 0.430 if j % 2 == 0 else 0.462), at.call((j + 1) % 4, 0.430 if j % 2 == 0 else 0.462), 0.0090)
	Parts.turn(p, w, [[0.0, 0.648], [0.110, 0.648], [0.160, 0.658], [0.178, 0.674], [0.176, 0.690], [0.166, 0.696]], 28)
	Parts.turn(p, "le.#3a271b", [[0.170, 0.690], [0.169, 0.698], [0.140, 0.703], [0.080, 0.698], [0.0, 0.693]], 28)
	for j in 20:
		var a := TAU * j / 20.0
		p.ball(t, Vector3(cos(a) * 0.1715, 0.692, sin(a) * 0.1715), 0.0042, 6, 0.8)
	return nm


## two boards cut into one another, that stand open like a pair of hands, and on them a book as wide as one's arms
static func lectern(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_lectern_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	const T := 0.62      # (how far each leans)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, s * T) * Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.62, 0)))
		# (in the board's own frame: x along the book's height, y up the board)
		var l := PackedVector2Array([v2(-0.255, -0.700), v2(-0.255, -0.600), v2(-0.215, -0.600), v2(-0.215, -0.500), v2(-0.175, -0.500), v2(-0.175, -0.120), v2(-0.262, -0.060), v2(-0.262, 0.500), v2(-0.200, 0.545), v2(-0.120, 0.520), v2(0.0, 0.585), v2(0.120, 0.520), v2(0.200, 0.545), v2(0.262, 0.500), v2(0.262, -0.060), v2(0.175, -0.120), v2(0.175, -0.500), v2(0.215, -0.500), v2(0.215, -0.600), v2(0.255, -0.600), v2(0.255, -0.700)])
		var o := Cd.outline("ogee", 0.260, 0.400, 8)
		for j in range(o.size() - 1, -1, -1):
			l.append(o[j] + v2(0, -0.700))
		cut(p, w, l, -0.016, 0.016)
		p.pop()
	p.tube(str(c["t"]), PackedVector3Array([Vector3(0, 0.62, -0.20), Vector3(0, 0.62, 0.20)]), 0.012, 10, true)
	# the book: two halves on the two boards, their leaves bending in to the back
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for i in 9:
			var u := i / 8.0
			var d := 0.045 + 0.455 * u
			var x := s * (d * sin(T) * 1.0 + 0.0)
			var y := 0.62 + d * cos(T) + 0.052 * (1.0 - pow(u, 3.0)) * (0.35 + 0.65 * smoothstep(0.0, 0.18, u))
			rows.append(PackedVector3Array([Vector3(x, y, 0.235), Vector3(x, y, -0.235)]))
		for i in 8:      # (the page is written, line after line)
			var A: PackedVector3Array = rows[i]
			var B: PackedVector3Array = rows[i + 1]
			var u0 := i / 8.0
			var u1 := (i + 1) / 8.0
			if s > 0.0:
				p.piece_of("page.%s" % ("f" if s > 0.0 else "h"), A[0], B[0], B[1], A[1], Rect2(5.0 + u0, 0, u1 - u0, 1))
			else:
				p.piece_of("page.%s" % ("f" if s > 0.0 else "h"), B[0], A[0], A[1], B[1], Rect2(8.0 + 1.0 - u1, 0, u1 - u0, 1))
		for e: float in [-1.0, 1.0]:      # the leaves' edges
			var line := PackedVector3Array()
			var low := PackedVector3Array()
			for i in 9:
				var q: Vector3 = (rows[i] as PackedVector3Array)[0 if e > 0.0 else 1]
				line.append(q)
				var d := 0.045 + 0.455 * i / 8.0
				low.append(Vector3(s * d * sin(T), 0.62 + d * cos(T) + 0.017, q.z))
			for i in 8:
				p.quad("pp.#b8a882", low[i], low[i + 1], line[i + 1], line[i], Vector3(0, 0, e))
		p.push(Transform3D(Basis(Vector3.BACK, -s * T), Vector3(0, 0.62, 0)))
		p.bx("le.#" + str(c["a"]), minf(s * 0.017, s * 0.026), 0.030, -0.247, maxf(s * 0.017, s * 0.026), 0.512, 0.247, 0.002)
		p.pop()
	p.tube("wo.#" + str(c["b"]), PackedVector3Array([Vector3(0.02, 0.76, 0.05), Vector3(0.03, 0.74, 0.24), Vector3(0.035, 0.62, 0.262), Vector3(0.03, 0.47, 0.266)]), [0.003, 0.004, 0.004, 0.006], 5, true)
	return nm


# ------------------------------------------------------------------ to sleep in, to hang one's coat on
static func bed(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_bed_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var head := Parts.pillow(k, "mu.#cfc4aa", 0.66, 0.34, 0.10)
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		post(p, w, Vector3(s * 0.535, 0, -0.965), 0.930, 0.034, "vase", 12)
		post(p, w, Vector3(s * 0.535, 0, 0.965), 0.590, 0.034, "vase", 12)
		p.ball(w, Vector3(s * 0.535, 0.952, -0.965), 0.026, 10)
		p.ball(w, Vector3(s * 0.535, 0.610, 0.965), 0.026, 10)
		board(p, w, s * 0.535 - 0.016, 0.270, -0.950, s * 0.535 + 0.016, 0.372, 0.950, 0.005)
	for e: float in [-0.965, 0.965]:
		board(p, w, -0.520, 0.270, e - 0.016, 0.520, 0.372, e + 0.016, 0.005)
	for y: float in [0.560, 0.872]:
		board(p, w, -0.515, y, -0.978, 0.515, y + 0.034, -0.952, 0.004)
	for j in 11:
		post(p, w, Vector3(lerpf(-0.44, 0.44, j / 10.0), 0.592, -0.965), 0.282, 0.012, "vase", 8)
	for j in 9:      # its cords
		p.tube("rope", PackedVector3Array([Vector3(-0.52, 0.352, -0.86 + 0.215 * j), Vector3(0.52, 0.352, -0.86 + 0.215 * j)]), 0.007, 5)
	p.bx("mu.#a89a7c", -0.512, 0.362, -0.945, 0.512, 0.470, 0.945, 0.030)
	# the blanket, over the edge on both sides and turned back at the head
	var rows: Array = []
	for j in 15:
		var zz := lerpf(-0.52, 0.952, j / 14.0)
		var row := PackedVector3Array()
		for i in 17:
			var u := i / 8.0 - 1.0
			var x := u * 0.68
			var y := 0.486 + 0.004 * sin(zz * 9.0 + u * 3.0) + 0.006 * sin(zz * 4.0 - u * 5.0)
			if absf(x) > 0.525:
				y -= (absf(x) - 0.525) * 1.15
				x = signf(x) * (0.558 + 0.006 * sin(zz * 14.0 + signf(u)))
			row.append(Vector3(x, y, zz))
		rows.append(row)
	p.sheet("wo.#" + str(c["a"]), rows, false, -1.0, true)
	rows = []
	for j in 4:
		var row := PackedVector3Array()
		for i in 17:
			var u := i / 8.0 - 1.0
			var x := u * 0.68
			var y: float = 0.486 + [0.004, 0.012, 0.013, 0.005][j]
			if absf(x) > 0.525:
				y -= (absf(x) - 0.525) * 1.15
				x = signf(x) * (0.561 + 0.006 * sin(j + signf(u)))
			row.append(Vector3(x, y, [-0.530, -0.522, -0.40, -0.385][j]))
		rows.append(row)
	p.sheet("mu.#cfc4aa", rows, false, -1.0, true)
	p.put_flat(head, Transform3D(Basis(Vector3.UP, 0.04), Vector3(0.0, 0.468, -0.745)), k)
	return nm


static func robe_rack(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var v: int = c["n"] % 5
	var nm := "jn_robes_%s_%s_%d" % [w, c["a"], v]
	if k.has_part(nm):
		return nm
	# (one house's coats: its two dyes, black, and linen nobody has dyed)
	var cloths: Array = ["vt.#" + str(c["a"]), "wo.#" + str(c["b"]), "ln.#8f846c", "wo.#" + str(c["a"]), "vt.#2a2522", "wo.#" + str(c["b"]), "ln.#80765f", "vt.#" + str(c["b"])]
	var coats: Array = []
	for j in 7:
		coats.append(Craft.robe(k, cloths[(j * 3 + v) % 8], ["br.horn", "ln.#80765f", "br.gold", "br.horn"][(j + v) % 4]))
	var hat := Craft.turban(k, "mu.#c9bda0", "gz.tq")
	var p := k.piece(nm, 70.0)
	for s: float in [-1.0, 1.0]:
		post(p, w, Vector3(s * 0.755, 0.045, 0), 1.700, 0.026, "bead", 12)
		board(p, w, s * 0.755 - 0.030, 0.0, -0.205, s * 0.755 + 0.030, 0.050, 0.205, 0.010)
	for y: float in [0.115, 1.640]:
		p.tube(w, PackedVector3Array([Vector3(-0.755, y, 0), Vector3(0.755, y, 0)]), 0.0155, 9, true)
	for j in 4:
		board(p, w, -0.790, 1.748, -0.190 + 0.098 * j, 0.790, 1.764, -0.190 + 0.098 * j + 0.082, 0.003)
	for j in 7:
		p.put_flat(str(coats[j]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.10 * sin(j * 2.3 + v)), Vector3(-0.60 + 0.196 * j + 0.03 * sin(j * 4.1 + v), 1.605, 0)), k)
	p.put_flat(hat, Transform3D(Basis(Vector3.UP, 0.4), Vector3(-0.42, 1.764, 0.0)), k)
	for q: Array in [[0.16, 0.19, 0.11, c["a"]], [0.50, 0.16, 0.13, c["b"]]]:      # hat boxes, of bent wood
		Parts.turn(p, "lq.#" + str(q[3]), [[float(q[1]) - 0.004, 0.0], [float(q[1]) - 0.004, float(q[2]) * 0.62], [float(q[1]), float(q[2]) * 0.62], [float(q[1]), float(q[2])], [float(q[1]) - 0.012, float(q[2]) + 0.006], [0.0, float(q[2]) + 0.010]], 24, Vector3(q[0], 1.764, 0))
	return nm


static func shelves(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_shelves_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var towel := Parts.folded(k, "mu.#bdb196", 0.30, 0.20, 5, 0.020)
	var wool := Parts.folded(k, "wo.#" + str(c["a"]), 0.28, 0.20, 4, 0.024)
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.585, 0, 0)))
		cut(p, w, PackedVector2Array([v2(-0.13, 0.0), v2(-0.13, 1.36), v2(-0.09, 1.42), v2(-0.05, 1.42), v2(0.0, 1.50), v2(0.15, 1.54), v2(0.15, 0.0), v2(0.05, 0.0), v2(0.0, 0.07), v2(-0.05, 0.0)]), -0.013, 0.013)
		p.pop()
	for y: float in [0.150, 0.560, 0.950, 1.290]:
		board(p, w, -0.572, y, -0.140, 0.572, y + 0.022, 0.128, 0.004)
	board(p, w, -0.572, 0.0, -0.148, 0.572, 1.500, -0.140, 0.0, "")
	pot(p, Vector3(-0.40, 1.312, -0.01), 0.060, 0.125, "gz.#" + str(c["b"]))
	pot(p, Vector3(-0.24, 1.312, 0.00), 0.050, 0.105, "gz.#" + str(c["b"]))
	for j in 6:
		Parts.turn(p, "ad.#54402f", [[0.030, 0.0], [0.034, 0.010], [0.068, 0.040], [0.072, 0.046], [0.066, 0.046], [0.030, 0.014]], 18, Vector3(0.10, 1.312 + 0.020 * j, 0.0))
	pot(p, Vector3(0.36, 1.312, 0.0), 0.070, 0.090, "cu.#5b564d")
	p.put_flat(towel, Transform3D(Basis.IDENTITY, Vector3(-0.36, 0.972, 0.0)), k)
	p.put_flat(wool, Transform3D(Basis(Vector3.UP, 0.05), Vector3(0.02, 0.972, 0.0)), k)
	for j in 3:
		roll(p, Vector3(0.36, 0.972 + 0.034 * (j / 2), 0.03 * (j % 2) - 0.02), 0.1 * j, 0.28, 0.018, 3 - j % 2, "wo.#" + str(c["b"]))
	for q: Array in [[-0.38, 0.115, 0.26, "ad.#54402f"], [-0.10, 0.10, 0.22, "cu.#5b564d"], [0.36, 0.12, 0.24, "ad.#5f4a37"]]:
		pot(p, Vector3(q[0], 0.582, -0.005), q[1], q[2], q[3])
	Parts.turn(p, "wick", [[0.100, 0.0], [0.118, 0.02], [0.128, 0.14], [0.124, 0.16], [0.116, 0.15], [0.106, 0.03]], 20, Vector3(0.13, 0.582, 0.0))
	for q: Array in [[-0.32, 0.12, 0.28, "ad.#5f4a37"], [0.30, 0.125, 0.30, "ad.#54402f"]]:
		pot(p, Vector3(q[0], 0.172, -0.005), q[1], q[2], q[3])
	return nm


# ------------------------------------------------------------------ what makes music
static func music_rack(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_music_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var ud := Craft.lute(k, 0)
	var tar := Craft.lute(k, 1)
	var reb := Craft.lute(k, 2)
	var p := k.piece(nm, 70.0)
	for s: float in [-1.0, 1.0]:
		post(p, w, Vector3(s * 0.880, 0.050, -0.06), 1.840, 0.028, "bead", 12)
		board(p, w, s * 0.880 - 0.034, 0.0, -0.155, s * 0.880 + 0.034, 0.052, 0.140, 0.010)
	p.bx("wo.#" + str(c["a"]), -0.855, 0.300, -0.082, 0.855, 1.830, -0.070, 0.004)      # cloth behind them, or they would scratch
	for y: float in [0.270, 1.800]:
		board(p, w, -0.862, y, -0.088, 0.862, y + 0.062, -0.052, 0.006)
	for q: Array in [[-0.66, 1.780, tar], [-0.36, 1.740, ud], [0.02, 1.780, reb], [0.34, 1.780, tar], [0.66, 1.740, ud]]:
		p.tube("bron", PackedVector3Array([Vector3(q[0], q[1], -0.070), Vector3(q[0], float(q[1]) + 0.006, -0.036)]), 0.0040, 6, true)
		p.put_flat(q[2], Transform3D(Basis(Vector3.BACK, 0.025 * sin(float(q[0]) * 9.0)), Vector3(q[0], q[1], -0.068)), k)
	for q: Array in [[-0.36, 0.640, 0.215], [0.66, 0.620, 0.190]]:      # two drums one holds in the hand
		var R: float = q[2]
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], q[1], -0.060)))
		p.lathe(w, PackedVector2Array([v2(R, 0.0), v2(R + 0.003, 0.04), v2(R, 0.078), v2(R - 0.007, 0.080)]), 34)
		p.pop()
		p.plate("hide.#b09a78", Cd.moved(Cd.ring(34, R - 0.005), v2(q[0], q[1])), 0.0195)
		p.plate("hide.#8a7252", Cd.moved(Cd.ring(20, R * 0.32), v2(float(q[0]) + 0.02, float(q[1]) - 0.03)), 0.0200)
		for j in 5:
			var a := TAU * j / 5.0 + 0.5
			p.ball("brass", Vector3(float(q[0]) + cos(a) * float(q[2]), float(q[1]) + sin(a) * float(q[2]), -0.02), 0.012, 8, 0.5)
	for j in 3:      # and flutes, tied up
		p.tube("cane", PackedVector3Array([Vector3(0.00 + 0.030 * j, 0.360, -0.055), Vector3(-0.02 + 0.034 * j, 0.930 - 0.08 * j, -0.050)]), 0.0115, 9, true)
	p.tube("wo.#" + str(c["b"]), PackedVector3Array([Vector3(-0.026, 0.62, -0.050), Vector3(0.030, 0.63, -0.034), Vector3(0.080, 0.62, -0.050)]), 0.004, 5)
	return nm


## the dulcimer: the instrument the Decree is about. A flat box of walnut, wider before than behind, strung with brass and steel over two rows of little bridges; two hammers as light as spoons
static func dulcimer(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_dulcimer_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var pad := Parts.cushion(k, "vt.#" + str(c["a"]), 0.52, 0.40, 0.10, str(c["t"]))
	var p := k.piece(nm, 60.0)
	const Y := 0.462
	for s: float in [-1.0, 1.0]:      # two crossed feet
		for e: float in [-1.0, 1.0]:
			p.tube(w, PackedVector3Array([Vector3(s * 0.300, 0.0, 0.10 + e * 0.170), Vector3(s * 0.300, 0.230, 0.10), Vector3(s * 0.300, Y, 0.10 - e * 0.130)]), [0.016, 0.012, 0.015], 8, true)
		p.tube(str(c["t"]), PackedVector3Array([Vector3(s * 0.300 - 0.022, 0.230, 0.10), Vector3(s * 0.300 + 0.022, 0.230, 0.10)]), 0.012, 9, true)
	rung(p, w, Vector3(-0.300, 0.230, 0.10), Vector3(0.300, 0.230, 0.10), 0.011)
	var l := PackedVector2Array([v2(-0.450, 0.290), v2(-0.265, -0.090), v2(0.265, -0.090), v2(0.450, 0.290)])      # (x, z)
	var from := p.buf(w).v.size()
	p.prism(w, l, Y, Y + 0.070, {"top": false, "bot": true})
	grain(p, w, from, Vector3.RIGHT)
	from = p.buf("lutew").v.size()
	p.flat("lutew", Cd.inset(l, 0.012), Y + 0.0685)
	grain(p, "lutew", from, Vector3.RIGHT)
	var o := PackedVector3Array()
	for q in l:
		o.append(Vector3(q.x, Y + 0.070, q.y))
	o.append(o[0])
	p.tube("horn", o, 0.0042, 6)
	for s: float in [-1.0, 1.0]:      # two roses
		var at := v2(s * 0.150, 0.070)
		p.flat("blk", Cd.ring(20, 0.030, at), Y + 0.0690)
		for j in 3:
			var R := 0.030 - 0.010 * j
			var ring := PackedVector3Array()
			for i in 21:
				ring.append(Vector3(at.x + cos(TAU * i / 20.0) * R, Y + 0.0700, at.y + sin(TAU * i / 20.0) * R))
			p.tube("horn", ring, 0.0014, 4)
		for i in 8:
			var a := TAU * i / 8.0
			p.tube("lutew", PackedVector3Array([Vector3(at.x, Y + 0.0700, at.y), Vector3(at.x + cos(a) * 0.030, Y + 0.0700, at.y + sin(a) * 0.030)]), 0.0014, 4)
	for i in 18:      # the strings, the low ones over the right row, the high ones over the left
		var t := i / 17.0
		var zz := lerpf(0.262, -0.062, t)
		var half := lerpf(0.436, 0.279, t) - 0.012
		var hi := i % 2 == 0
		var bx := lerpf(0.190, 0.085, t) * (1.0 if hi else -1.0)
		for e: float in [-0.0022, 0.0022]:
			p.tube("brass" if hi else "steel", PackedVector3Array([Vector3(-half, Y + 0.076, zz + e), Vector3(bx, Y + 0.0935, zz + e), Vector3(half, Y + 0.076, zz + e)]), 0.00065, 3)
		Parts.turn(p, "maho", [[0.0075, 0.0], [0.0080, 0.004], [0.0040, 0.010], [0.0060, 0.017], [0.0030, 0.0225]], 8, Vector3(bx, Y + 0.069, zz))
		for s: float in [-1.0, 1.0]:
			p.ball("iron", Vector3(s * half, Y + 0.0755, zz), 0.0036, 5)
	for s: float in [-1.0, 1.0]:      # the hammers
		var line := PackedVector3Array([Vector3(s * 0.050, Y + 0.104, 0.050), Vector3(s * 0.070, Y + 0.100, 0.160), Vector3(s * 0.082, Y + 0.106, 0.262)])
		p.tube(w, line, [0.0032, 0.0028, 0.0050], 6, true)
		p.tube(w, PackedVector3Array([line[0], line[0] + Vector3(-s * 0.003, 0.010, -0.022)]), [0.0045, 0.0065], 6, true)
	p.put_flat(pad, Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.26)), k)
	return nm


## the drum of the hours, hung in its frame, its two skins to the front and the back
static func drum(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_drum_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var C := Vector3(0, 0.960, 0)
	for s: float in [-1.0, 1.0]:
		board(p, w, s * 0.610 - 0.055, 0.0, -0.390, s * 0.610 + 0.055, 0.090, 0.390, 0.014)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.610, 0.090, 0)))
		cut(p, w, PackedVector2Array([v2(-0.24, 0.0), v2(-0.17, 0.10), v2(-0.10, 0.13), v2(-0.055, 0.24), v2(-0.055, 1.62), v2(0.055, 1.62), v2(0.055, 0.24), v2(0.10, 0.13), v2(0.17, 0.10), v2(0.24, 0.0)]), -0.032, 0.032)
		p.pop()
		p.tube("iron", PackedVector3Array([Vector3(s * 0.300, 1.700, 0), Vector3(s * 0.330, 1.330, 0)]), 0.0075, 6)
	board(p, w, -0.600, 0.120, -0.030, 0.600, 0.200, 0.030, 0.008)
	var l := PackedVector2Array([v2(-0.780, 1.800), v2(-0.800, 1.860), v2(-0.720, 1.850), v2(-0.640, 1.800), v2(0.640, 1.800), v2(0.720, 1.850), v2(0.800, 1.860), v2(0.780, 1.800), v2(0.700, 1.750), v2(0.640, 1.700), v2(-0.640, 1.700), v2(-0.700, 1.750)])
	cut(p, w, l, -0.050, 0.050, Vector3.RIGHT)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), C))      # the barrel: staves, lacquered, bellied
	var body: Array = []
	for i in 13:
		var t := i / 6.0 - 1.0
		body.append(v2(0.455 - 0.055 * t * t, 0.265 * t))
	p.lathe("lq.#" + str(c["a"]), PackedVector2Array(body), 40)
	for e: float in [-1.0, 1.0]:
		var skin_: Array = [v2(0.408, e * 0.215), v2(0.405, e * 0.262), v2(0.392, e * 0.272), v2(0.20, e * 0.269), v2(0.0, e * 0.268)]
		if e < 0.0:
			skin_.reverse()
		p.lathe("hide", PackedVector2Array(skin_), 40)
		for ring in 2:
			for j in 44:
				var a := TAU * (j + 0.5 * ring) / 44.0
				var r := 0.4115 if ring == 0 else 0.4185
				p.ball(str(c["t"]), Vector3(cos(a) * r, e * (0.228 - 0.024 * ring), sin(a) * r), 0.0085, 6, 0.7)
	for y: float in [-0.10, 0.10]:
		p.lathe("iron", PackedVector2Array([v2(0.4535, y - 0.014), v2(0.4575, y - 0.012), v2(0.4575, y + 0.012), v2(0.4535, y + 0.014)]), 40)
	p.pop()
	for e: float in [-1.0, 1.0]:      # where it is struck the skin has gone dark
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), C))
		p.plate("hide.#7a6248", Cd.ring(28, 0.105, v2(0.01, -0.02)), 0.2735)
		p.pop()
	p.tube("wal.p", PackedVector3Array([Vector3(0.690, 1.420, 0.02), Vector3(0.700, 1.08, 0.025), Vector3(0.700, 0.98, 0.025)]), [0.011, 0.012, 0.014], 8, true)      # its stick on a nail
	p.ball("le.#3f2616", Vector3(0.700, 0.945, 0.025), 0.042, 12)
	p.tube("rope", PackedVector3Array([Vector3(0.690, 1.40, 0.02), Vector3(0.672, 1.47, 0.008), Vector3(0.690, 1.40, 0.018)]), 0.0035, 4)
	return nm


# ------------------------------------------------------------------ what is looked at
static func cage(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_cage_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 46.0)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube(w, PackedVector3Array([Vector3(cos(a) * 0.220, 0.0, sin(a) * 0.220), Vector3(cos(a) * 0.140, 0.052, sin(a) * 0.140), Vector3(cos(a) * 0.02, 0.105, sin(a) * 0.02)]), [0.013, 0.015, 0.018], 7, true)
	post(p, w, Vector3(0, 0.085, 0), 0.985, 0.027, "vase", 14)
	Parts.turn(p, w, [[0.02, 1.052], [0.105, 1.074], [0.196, 1.082], [0.204, 1.090], [0.204, 1.124], [0.196, 1.128], [0.0, 1.126]], 32)
	p.flat("hay", Cd.ring(20, 0.188), 1.1285)
	var up := func(t: float) -> Vector2:      # (the wires' line: straight, then over)
		if t < 0.62:
			return v2(0.190, 1.128 + 0.360 * t / 0.62)
		var a := (t - 0.62) / 0.38 * PI * 0.5
		return v2(0.190 * cos(a), 1.488 + 0.215 * sin(a))
	for j in 34:
		var a := TAU * j / 34.0
		if j in [8, 9, 10]:      # (its door)
			continue
		var line := PackedVector3Array()
		for i in 12:
			var q: Vector2 = up.call(i / 11.0)
			line.append(Vector3(cos(a) * q.x, q.y, sin(a) * q.x))
		p.tube("brass", line, 0.0013, 3)
	for t: float in [0.30, 0.62, 0.80]:
		var q: Vector2 = up.call(t)
		var ring := PackedVector3Array()
		for i in 35:
			ring.append(Vector3(cos(TAU * i / 34.0) * q.x, q.y, sin(TAU * i / 34.0) * q.x))
		p.tube("brass", ring, 0.0021, 4)
	Parts.turn(p, "brass", [[0.0, 1.696], [0.020, 1.700], [0.024, 1.708], [0.010, 1.722], [0.014, 1.732], [0.0, 1.742]], 12)
	var loop := PackedVector3Array()
	for i in 13:
		loop.append(Vector3(cos(TAU * i / 12.0) * 0.020, 1.760 + sin(TAU * i / 12.0) * 0.020, 0))
	p.tube("brass", loop, 0.0024, 5)
	p.tube(w, PackedVector3Array([Vector3(-0.186, 1.262, 0.03), Vector3(0.186, 1.262, 0.03)]), 0.0050, 6)
	p.tube(w, PackedVector3Array([Vector3(-0.05, 1.415, -0.180), Vector3(-0.05, 1.415, 0.180)]), 0.0045, 6)
	finch(p, Vector3(0.045, 1.267, 0.03), 0.5, "vt.#6d5238", "vt.#8f3f24")
	finch(p, Vector3(-0.05, 1.4195, -0.05), 2.4, "vt.#5a5140", "vt.#a08a55")
	Parts.turn(p, "gz.wh", [[0.022, 0.0], [0.030, 0.006], [0.032, 0.026], [0.029, 0.026], [0.026, 0.008]], 12, Vector3(0.10, 1.128, -0.10))
	return nm


## a small bird, sitting, its feet at `at`: a hand's breadth from beak to tail
static func finch(p: Cd, at: Vector3, yaw: float, coat: String, breast: String) -> void:
	p.push(Transform3D(Basis(Vector3.UP, yaw), at))
	var rows: Array = []
	for q: Array in [[-0.030, 0.020, 0.0], [-0.024, 0.026, 0.010], [-0.010, 0.033, 0.0185], [0.006, 0.041, 0.0205], [0.018, 0.050, 0.0185], [0.026, 0.060, 0.0140], [0.0305, 0.068, 0.0135], [0.0345, 0.075, 0.0125], [0.0375, 0.0805, 0.0075], [0.0385, 0.0825, 0.0]]:
		var row := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			row.append(Vector3(cos(a) * float(q[2]) * 0.92, float(q[1]) + sin(a) * float(q[2]) * 0.80, float(q[0]) - sin(a) * float(q[2]) * 0.62))
		rows.append(row)
	p.sheet(coat, rows, true, 1.0, true)
	p.ball(breast, Vector3(0, 0.0415, 0.0135), 0.0168, 10, 1.05)
	p.tube("horn", PackedVector3Array([Vector3(0, 0.0725, 0.045), Vector3(0, 0.0700, 0.0555)]), [0.0040, 0.0006], 6)
	for s: float in [-1.0, 1.0]:
		p.ball("blk", Vector3(s * 0.0098, 0.0755, 0.0420), 0.0019, 5)
		p.tube("horn", PackedVector3Array([Vector3(s * 0.007, 0.026, 0.004), Vector3(s * 0.007, 0.0, 0.008)]), 0.0011, 4)
		p.face(coat, PackedVector3Array([Vector3(s * 0.0185, 0.050, 0.016), Vector3(s * 0.0205, 0.030, 0.000), Vector3(s * 0.0120, 0.016, -0.046), Vector3(s * 0.0150, 0.034, -0.030)]), Vector3(s, 0.1, 0))
	p.bx(coat, -0.0065, 0.0125, -0.070, 0.0065, 0.0155, -0.022, 0.001)
	p.pop()


## the heavens as one can hang them on a hook: a plate of brass with the hours round its rim, and over it, pierced, the net of the stars
static func astrolabe(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_astrolabe_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for j in 3:
		var a := TAU * j / 3.0 + PI * 0.5
		p.tube(w, PackedVector3Array([Vector3(cos(a) * 0.280, 0.0, sin(a) * 0.255), Vector3(cos(a) * 0.190, 0.060, sin(a) * 0.175), Vector3(cos(a) * 0.03, 0.135, sin(a) * 0.03)]), [0.017, 0.020, 0.026], 8, true)
	post(p, w, Vector3(0, 0.110, 0), 0.740, 0.040, "vase", 16)
	Parts.turn(p, w, [[0.030, 0.850], [0.052, 0.862], [0.052, 0.880], [0.034, 0.890], [0.022, 0.905], [0.0, 0.906]], 16)
	const C := Vector3(0, 1.180, 0.0)
	const R := 0.245
	for s: float in [-1.0, 1.0]:      # a fork that holds it
		var line := PackedVector3Array()
		for i in 13:
			var a := -PI * 0.5 + s * PI * 0.94 * i / 12.0
			line.append(Vector3(cos(a) * 0.282, C.y + sin(a) * 0.290, -0.002))
		p.tube("bron", line, 0.0075, 7)
	p.tube("bron", PackedVector3Array([Vector3(-0.055, C.y + 0.285, 0), Vector3(0.0, C.y + 0.330, 0), Vector3(0.055, C.y + 0.285, 0)]), 0.0065, 6)
	p.tube("brass", PackedVector3Array([Vector3(0, C.y + 0.322, 0.0), Vector3(0, C.y + 0.262, 0.0)]), 0.0045, 6)
	p.push(Transform3D(Basis(Vector3.UP, 0.10), C))
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("brass", PackedVector2Array([v2(0.0, -0.0080), v2(R - 0.002, -0.0080), v2(R, -0.0065), v2(R, 0.0065), v2(R - 0.002, 0.0080), v2(0.0, 0.0080)]), 56)
	p.pop()
	p.plate("bron", Cd.ring(48, R - 0.030), 0.0086)      # the plate, darker than its rim
	for j in 48:      # the hours, and between them the half ones
		var a := TAU * j / 48.0
		var o := v2(cos(a), sin(a))
		var q := o * (R - 0.0265)
		p.tube("blk", PackedVector3Array([Vector3(q.x, q.y, 0.0088), Vector3(o.x * (R - (0.006 if j % 4 == 0 else 0.016)), o.y * (R - (0.006 if j % 4 == 0 else 0.016)), 0.0088)]), 0.0009, 3)
	for q: Array in [[0.0, -0.36, 0.40], [0.0, -0.22, 0.30], [0.0, -0.11, 0.225], [0.0, -0.03, 0.160], [0.0, 0.03, 0.105]]:      # circles of height, cut into the plate
		var line := PackedVector3Array()
		for i in 41:
			var a := TAU * i / 40.0
			var u := v2(float(q[0]) + cos(a) * float(q[2]), float(q[1]) + sin(a) * float(q[2]))
			if u.length() < R - 0.032:
				line.append(Vector3(u.x, u.y, 0.0090))
			elif line.size() > 1:
				p.tube("brass", line, 0.0007, 3)
				line = PackedVector3Array()
			else:
				line = PackedVector3Array()
		if line.size() > 1:
			p.tube("brass", line, 0.0007, 3)
	for q: Array in [[0.0, 0.0, 0.198, 0.0050], [0.020, 0.052, 0.128, 0.0075], [0.0, 0.0, 0.040, 0.0045]]:      # the net: the great ring, the sun's road set off to one side, the hub
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 41:
			var a := TAU * i / 40.0
			outer.append(v2(float(q[0]) + cos(a) * float(q[2]), float(q[1]) + sin(a) * float(q[2])))
			inner.append(v2(float(q[0]) + cos(a) * (float(q[2]) - float(q[3])), float(q[1]) + sin(a) * (float(q[2]) - float(q[3]))))
		for i in 40:
			p.quad("gilt", Vector3(outer[i].x, outer[i].y, 0.0125), Vector3(outer[i + 1].x, outer[i + 1].y, 0.0125), Vector3(inner[i + 1].x, inner[i + 1].y, 0.0125), Vector3(inner[i].x, inner[i].y, 0.0125), Vector3.BACK)
	for j in 3:
		var a := PI * j / 3.0 + 0.35
		p.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.196, sin(a) * 0.196, 0.0120), Vector3(-cos(a) * 0.196, -sin(a) * 0.196, 0.0120)]), 0.0020, 4)
	for j in 15:      # its pointers: a flame for every star that has a name
		var a := j * 2.399 + 0.6
		var r := 0.070 + 0.112 * fposmod(j * 0.618, 1.0)
		var at := v2(cos(a), sin(a)) * r
		var d := v2(cos(a + 1.1), sin(a + 1.1))
		var n := v2(-d.y, d.x)
		var tip := at + d * 0.034 + n * 0.008
		p.face("gilt", PackedVector3Array([Vector3(at.x - n.x * 0.006, at.y - n.y * 0.006, 0.0128), Vector3(tip.x, tip.y, 0.0128), Vector3(at.x + n.x * 0.006, at.y + n.y * 0.006, 0.0128)]), Vector3.BACK)
	p.push(Transform3D(Basis(Vector3.BACK, 0.72), Vector3.ZERO))      # the rule across it, and the pin
	p.bx("brass", -R + 0.004, -0.0062, 0.0135, R - 0.004, 0.0062, 0.0155, 0.0008)
	p.pop()
	p.lathe_z("bron", Vector3(0, 0, 0.017), 0.013, 0.006, 14)
	p.pop()
	return nm


## the water clock: four coppers on a stair, each dripping into the next, and in the last a float that lifts a rod past the marks of the hours
static func clepsydra(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_clock_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var steps: Array = [[-0.610, 1.560], [-0.210, 1.060], [0.190, 0.560]]      # (where each stands: x, the height of its board)
	for i in 3:
		var x: float = steps[i][0]
		var y: float = steps[i][1]
		board(p, w, x - 0.200, y - 0.034, -0.250, x + 0.200, y, 0.250, 0.006)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				if sx > 0.0 or i == 0:
					p.tube(w, PackedVector3Array([Vector3(x + sx * 0.180, 0, sz * 0.225), Vector3(x + sx * 0.180, y - 0.03, sz * 0.225)]), 0.0215, 8, true)
		for sz: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, sz * 0.225)))
			cut(p, w, apron(0.318, y - 0.034, 0.030, 0.052, 2), -0.010, 0.010, Vector3.RIGHT)
			p.pop()
	for sz: float in [-1.0, 1.0]:
		board(p, w, -0.790, 0.120, sz * 0.225 - 0.012, 0.370, 0.165, sz * 0.225 + 0.012, 0.003)
	for i in 3:
		var at := Vector3(steps[i][0], steps[i][1], 0)
		Parts.turn(p, "copp.k", [[0.070, 0.0], [0.088, 0.008], [0.086, 0.022], [0.122, 0.046], [0.170, 0.098], [0.186, 0.152], [0.176, 0.208], [0.140, 0.252], [0.100, 0.276], [0.092, 0.296], [0.108, 0.322], [0.136, 0.340], [0.140, 0.350], [0.132, 0.350], [0.100, 0.326]], 34, at)
		Parts.turn(p, "bron", [[0.0960, 0.281], [0.1010, 0.287], [0.0945, 0.293]], 26, at)
		p.flat("wa.black", Cd.ring(20, 0.106, v2(at.x, 0)), at.y + 0.330)
		# the beak it drips from, and the thread of drops
		var a := at + Vector3(0.165, 0.060, 0)
		var e := at + Vector3(0.285, 0.022, 0)
		p.tube("bron", PackedVector3Array([a, a.lerp(e, 0.5) + Vector3(0, 0.008, 0), e]), [0.019, 0.013, 0.0085], 9, true)
	Parts.turn(p, "copp.k", [[0.120, 0.0], [0.140, 0.010], [0.128, 0.040], [0.118, 0.060], [0.126, 0.090], [0.138, 0.300], [0.150, 0.500], [0.168, 0.560], [0.172, 0.574], [0.160, 0.574], [0.142, 0.52]], 34, Vector3(0.590, 0.0, 0))
	for q in 14:      # (fluted, as a flower's throat is)
		var a := TAU * q / 14.0
		p.tube("copp.k", PackedVector3Array([Vector3(0.590 + cos(a) * 0.124, 0.080, sin(a) * 0.124), Vector3(0.590 + cos(a) * 0.137, 0.290, sin(a) * 0.137), Vector3(0.590 + cos(a) * 0.150, 0.490, sin(a) * 0.150)]), [0.0030, 0.0065, 0.0040], 5, true)
	p.flat("wa.black", Cd.ring(24, 0.144, v2(0.590, 0)), 0.500)
	# the rod with its finger, and the board of the hours: twelve pips of horn, every third a double one
	p.tube("bamb", PackedVector3Array([Vector3(0.590, 0.470, 0), Vector3(0.590, 1.560, 0)]), 0.0065, 6, true)
	p.lathe_at("wal.p", v2(0.590, 0), PackedVector2Array([v2(0.0, 0.492), v2(0.070, 0.496), v2(0.074, 0.510), v2(0.0, 0.518)]), 16)
	p.tube("bron", PackedVector3Array([Vector3(0.590, 1.555, 0), Vector3(0.650, 1.572, 0), Vector3(0.712, 1.560, 0)]), [0.0080, 0.0060, 0.0024], 7, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.765, 0, 0)))
	cut(p, w, PackedVector2Array([v2(-0.045, 0.0), v2(-0.045, 2.200), v2(-0.075, 2.240), v2(-0.020, 2.290), v2(0.0, 2.380), v2(0.020, 2.290), v2(0.075, 2.240), v2(0.045, 2.200), v2(0.045, 0.0)]), -0.020, 0.012)
	board(p, w, -0.130, 0.0, -0.230, 0.055, 0.048, 0.230, 0.008)
	p.plate("lq.#" + str(c["a"]), PackedVector2Array([v2(-0.036, 0.740), v2(-0.036, 2.170), v2(0.036, 2.170), v2(0.036, 0.740)]), 0.0126)
	for j in 12:
		var y := 0.810 + 0.118 * j
		for q in (2 if j % 3 == 2 else 1):
			p.plate("horn", Cd.ring(12, 0.0085, v2((q - 0.5) * 0.026 if j % 3 == 2 else 0.0, y)), 0.0134)
	p.pop()
	return nm


static func scale(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_scale_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	board(p, w, -0.360, 0.018, -0.200, 0.360, 0.040, 0.200, 0.006)
	board(p, w, -0.330, 0.040, -0.175, 0.330, 0.118, 0.175, 0.003, "b")
	board(p, w, -0.345, 0.118, -0.190, 0.345, 0.134, 0.190, 0.006)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.ball(w, Vector3(sx * 0.315, 0.012, sz * 0.160), 0.020, 8, 0.7)
	p.bx("bron", -0.030, 0.076, 0.175, 0.030, 0.084, 0.187, 0.002)
	Parts.turn(p, "brass", [[0.062, 0.134], [0.064, 0.142], [0.040, 0.156], [0.018, 0.180], [0.024, 0.200], [0.015, 0.225], [0.0125, 0.62], [0.0115, 1.120], [0.021, 1.135], [0.021, 1.150], [0.012, 1.165], [0.012, 1.215], [0.018, 1.230], [0.006, 1.262], [0.0, 1.300]], 18)
	const T := 0.045      # (the left one is the heavier)
	p.push(Transform3D(Basis(Vector3.BACK, T), Vector3(0, 1.190, 0.018)))
	for s: float in [-1.0, 1.0]:
		p.tube("brass", PackedVector3Array([Vector3.ZERO, Vector3(s * 0.12, 0.020, 0), Vector3(s * 0.28, 0.012, 0), Vector3(s * 0.40, -0.004, 0), Vector3(s * 0.418, 0.012, 0), Vector3(s * 0.408, 0.022, 0)]), [0.0100, 0.0085, 0.0062, 0.0046, 0.0036, 0.0028], 7, true)
	p.tube("brass", PackedVector3Array([Vector3.ZERO, Vector3(0, -0.130, 0)]), [0.0042, 0.0012], 5)
	p.lathe_z("bron", Vector3.ZERO, 0.019, 0.012, 14)
	p.pop()
	for s: float in [-1.0, 1.0]:
		var top := Vector3(s * 0.402 * cos(T), 1.190 + s * 0.402 * sin(T) - 0.004, 0.018)
		var low := top - Vector3(0, 0.620, 0)
		for j in 3:
			var a := TAU * j / 3.0 + 0.4
			p.tube("bron", PackedVector3Array([top, low + Vector3(cos(a) * 0.128, 0.012, sin(a) * 0.128)]), 0.0011, 4)
		Parts.turn(p, "brass", [[0.0, -0.016], [0.070, -0.012], [0.112, 0.000], [0.131, 0.014], [0.134, 0.016], [0.130, 0.017], [0.110, 0.004], [0.0, -0.011]], 26, low)
		if s < 0.0:
			for q: Array in [[0.0, 0.0, 0.030], [0.050, 0.030, 0.022], [0.020, -0.055, 0.018]]:
				_weight(p, low + Vector3(q[0], -0.010, q[1]), q[2])
	for j in 7:      # and the others, by size
		_weight(p, Vector3(-0.27 + 0.082 * j, 0.134, 0.125), 0.031 - 0.0034 * j)
	return nm


static func _weight(p: Cd, at: Vector3, r: float) -> void:
	Parts.turn(p, "bron", [[0.0, 0.0], [r * 0.86, 0.0], [r, r * 0.12], [r * 0.92, r * 1.3], [r * 0.60, r * 1.55], [r * 0.22, r * 1.62], [r * 0.20, r * 1.90], [r * 0.34, r * 2.15], [0.0, r * 2.4]], 14, at)


# ------------------------------------------------------------------ what one works with
## a wall of tools on their pegs. Three sorts of trade: the smith's, the joiner's, whoever keeps a garden or a store
static func tools(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var trade: int = {"mint": 0, "ice": 0, "yard": 1, "waiting": 1, "sultan": 1, "bowl": 2, "street": 2}.get(c["z"], int(c["n"]) % 3)
	var v: int = c["n"] % 2
	var nm := "jn_tools_%s_%d_%d" % [w, trade, v]
	if k.has_part(nm):
		return nm
	var sh := Craft.shears(k, 0.26, "iron")
	var p := k.piece(nm, 60.0)
	var from := 0
	for j in 5:      # upright boards, none quite as broad as the next
		var x0: float = [-0.780, -0.480, -0.150, 0.165, 0.470][j]
		var x1: float = [-0.480, -0.150, 0.165, 0.470, 0.780][j]
		board(p, w, x0 + 0.0015, 0.300 + 0.006 * (j % 2), -0.176, x1 - 0.0015, 1.900 - 0.008 * ((j + 1) % 2), -0.156, 0.003)
	p.bx("dead", -0.775, 0.312, -0.1785, 0.775, 1.888, -0.1765, 0.0, "n")
	for y: float in [0.420, 1.780]:
		board(p, w, -0.770, y, -0.156, 0.770, y + 0.060, -0.138, 0.004)
	board(p, w, -0.590, 0.700, -0.156, 0.780, 0.722, 0.050, 0.005)      # a shelf under them
	for x: float in [-0.50, 0.06, 0.62]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
		cut(p, w, PackedVector2Array([v2(-0.040, 0.700), v2(0.156, 0.700), v2(0.156, 0.560), v2(0.120, 0.575)]), -0.010, 0.010)
		p.pop()
	var peg := func(x: float, y: float) -> void:
		p.tube(w, PackedVector3Array([Vector3(x, y, -0.150), Vector3(x, y + 0.010, -0.092)]), 0.0080, 6, true)
	var helve := func(x: float, y0: float, y1: float, lean := 0.0) -> void:      # a handle, worn thin where the hand goes
		p.tube("wal.p", PackedVector3Array([Vector3(x + lean, y0, -0.118), Vector3(x + lean * 0.6, lerpf(y0, y1, 0.35), -0.118), Vector3(x, y1, -0.118)]), [0.0165, 0.0130, 0.0150], 8, true)
	var Y := 1.660
	match trade:
		0:
			for q: Array in [[-0.53, 0.090, 0.030], [-0.39, 0.070, 0.024], [-0.27, 0.056, 0.020]]:      # hammers by weight
				helve.call(q[0], Y - 0.42, Y)
				p.bx("iron", float(q[0]) - float(q[1]), Y - 0.028, -0.118 - float(q[2]), float(q[0]) + float(q[1]) * 0.7, Y + 0.028, -0.118 + float(q[2]), 0.006)
				peg.call(float(q[0]) - 0.03, Y - 0.045)
				peg.call(float(q[0]) + 0.03, Y - 0.045)
			for q: Array in [[-0.12, 0.62, 0.030], [0.06, 0.70, 0.012], [0.24, 0.56, 0.045]]:      # tongs
				for s: float in [-1.0, 1.0]:
					p.tube("fe", PackedVector3Array([Vector3(float(q[0]) + s * 0.030, Y - float(q[1]), -0.118 + s * 0.004), Vector3(float(q[0]) + s * 0.024, Y - 0.20, -0.118 + s * 0.004), Vector3(float(q[0]), Y - 0.100, -0.118 + s * 0.005), Vector3(float(q[0]) - s * float(q[2]), Y - 0.045, -0.118 + s * 0.004), Vector3(float(q[0]) - s * 0.008, Y + 0.010, -0.118)]), [0.0075, 0.0080, 0.0110, 0.0085, 0.0075], 7, true)
				peg.call(q[0], Y - 0.13)
			for j in 5:      # punches and files in loops of leather
				var x := 0.42 + 0.062 * j
				p.tube("steel" if j % 2 else "iron", PackedVector3Array([Vector3(x, Y - 0.28 + 0.02 * j, -0.128), Vector3(x, Y - 0.04, -0.128)]), 0.0075, 6, true)
				p.tube("wal.p", PackedVector3Array([Vector3(x, Y - 0.04, -0.128), Vector3(x, Y + 0.05, -0.128)]), [0.0100, 0.0135], 8, true)
			p.bx("le.#3f2616", 0.38, Y - 0.115, -0.156, 0.71, Y - 0.075, -0.114, 0.004)
		1:
			for q: Array in [[-0.53, 0.52], [-0.34, 0.40]]:      # saws in their frames
				var L: float = q[1]
				var x: float = q[0]
				p.tube("wal.p", PackedVector3Array([Vector3(x, Y, -0.118), Vector3(x, Y - L, -0.118)]), 0.0095, 7, true)
				for y: float in [Y, Y - L]:
					p.tube("wal.p", PackedVector3Array([Vector3(x - 0.075, y, -0.118), Vector3(x + 0.050, y, -0.118)]), 0.0115, 7, true)
				p.bx("steel", x - 0.080, Y - L, -0.1195, x - 0.056, Y, -0.1175, 0.0)
				p.tube("rope", PackedVector3Array([Vector3(x + 0.044, Y, -0.118), Vector3(x + 0.040, Y - L * 0.5, -0.118), Vector3(x + 0.044, Y - L, -0.118)]), 0.0036, 5)
				peg.call(x + 0.01, Y - 0.018)
			helve.call(-0.16, Y - 0.40, Y)      # an adze, a mallet
			p.bx("iron", -0.250, Y - 0.018, -0.135, -0.115, Y + 0.014, -0.100, 0.004)
			peg.call(-0.13, Y - 0.032)
			helve.call(0.06, Y - 0.32, Y - 0.02)
			p.lathe_at("wal", v2(0.06, -0.118), PackedVector2Array([v2(0.0, Y - 0.105), v2(0.046, Y - 0.10), v2(0.050, Y - 0.02), v2(0.046, Y + 0.045), v2(0.0, Y + 0.05)]), 16)
			p.tube("wal", PackedVector3Array([Vector3(0.24, Y, -0.122), Vector3(0.24, Y - 0.34, -0.122)]), 0.0095, 6, true)      # a square
			p.tube("wal", PackedVector3Array([Vector3(0.24, Y - 0.34, -0.122), Vector3(0.42, Y - 0.34, -0.122)]), 0.0080, 6, true)
			peg.call(0.252, Y - 0.05)
			for j in 5:      # chisels
				var x := 0.47 + 0.058 * j
				p.bx("steel", x - 0.0055 - 0.0012 * j, Y - 0.25, -0.128, x + 0.0055 + 0.0012 * j, Y - 0.05, -0.123, 0.001)
				p.tube("wal.p", PackedVector3Array([Vector3(x, Y - 0.05, -0.1255), Vector3(x, Y, -0.1255), Vector3(x, Y + 0.05, -0.1255)]), [0.0105, 0.0145, 0.0120], 8, true)
			p.bx("le.#3f2616", 0.43, Y - 0.150, -0.156, 0.74, Y - 0.110, -0.112, 0.004)
		_:
			for q: Array in [[-0.50, 0.86, 0], [-0.33, 0.80, 1], [-0.17, 0.84, 2]]:      # a rake, a hoe, a broom: heads up
				var x: float = q[0]
				helve.call(x, Y - float(q[1]), Y)
				if int(q[2]) == 0:
					p.bx("wal.p", x - 0.115, Y - 0.012, -0.130, x + 0.115, Y + 0.014, -0.106, 0.004)
					for j in 9:
						p.tube("wal.p", PackedVector3Array([Vector3(x - 0.10 + 0.025 * j, Y, -0.112), Vector3(x - 0.10 + 0.025 * j, Y - 0.004, -0.052)]), 0.0042, 5, true)
				elif int(q[2]) == 1:
					p.bx("iron", x - 0.070, Y - 0.006, -0.122, x + 0.070, Y + 0.105, -0.114, 0.003)
				else:
					Parts.turn(p, "cane", [[0.014, -0.02], [0.022, 0.02], [0.046, 0.14], [0.052, 0.20], [0.0, 0.205]], 12, Vector3(x, Y - 0.05, -0.110))
				peg.call(x - 0.025, Y - 0.14)
				peg.call(x + 0.025, Y - 0.14)
			for j in 3:      # a coil of rope
				var ring := PackedVector3Array()
				for i in 21:
					var a := TAU * i / 20.0
					ring.append(Vector3(0.10 + cos(a) * (0.105 + 0.006 * j), Y - 0.10 + sin(a) * (0.145 + 0.005 * j), -0.128 + 0.014 * j))
				p.tube("rope", ring, 0.0085, 6)
			peg.call(0.10, Y + 0.030)
			for q: Array in [[0.36, 0.30], [0.50, 0.24]]:      # two sickles
				var arc := PackedVector3Array()
				for i in 9:
					var a := PI * (0.05 + 0.92 * i / 8.0)
					arc.append(Vector3(float(q[0]) + 0.075 - cos(a) * 0.075, Y - 0.03 + sin(a) * 0.105, -0.122))
				p.tube("steel", arc, [0.0040, 0.0060, 0.0072, 0.0076, 0.0074, 0.0066, 0.0052, 0.0034, 0.0010], 5)
				p.tube("wal.p", PackedVector3Array([Vector3(q[0], Y - 0.02, -0.122), Vector3(q[0], Y - 0.15, -0.122)]), [0.0100, 0.0130], 8, true)
				peg.call(float(q[0]) + 0.075, Y + 0.055)
			Parts.turn(p, "wick", [[0.0, 0.0], [0.10, 0.006], [0.150, 0.030], [0.156, 0.036], [0.146, 0.034], [0.0, 0.014]], 24, Vector3(0.62, 0.722, -0.05))
	p.put_flat(sh, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.300 if trade != 2 else 0.695, 1.240, -0.142)), k)
	peg.call(0.300 if trade != 2 else 0.695, 1.225)
	# and on the shelf what is small
	for q: Array in [[-0.51, 0.062, 0.150, "ad.#54402f"], [-0.38, 0.050, 0.110, "cu.#5b564d"], [-0.27, 0.046, 0.130, "ad.#5f4a37"]]:
		pot(p, Vector3(q[0], 0.722, -0.055), q[1], q[2], q[3])
	p.push(Transform3D(Basis(Vector3.UP, 0.1 - 0.25 * v), Vector3(0.02, 0.722, -0.050)))
	board(p, w, -0.150, 0.0, -0.080, 0.150, 0.092, 0.080, 0.003, "bt")
	board(p, w, -0.156, 0.092, -0.086, 0.156, 0.106, 0.086, 0.003)
	p.bx("iron", -0.018, 0.074, 0.080, 0.018, 0.100, 0.085, 0.001)
	p.pop()
	for j in 3:
		p.ball("rope", Vector3(0.300 + 0.075 * j, 0.758 - 0.004 * j, -0.05 + 0.02 * (j % 2)), 0.036 - 0.004 * j, 9)
	for j in 4:      # what is long stands beside it
		p.tube(["cane", "wal.p", "cane", "bamb.o"][j], PackedVector3Array([Vector3(-0.745 + 0.036 * j, 0.0, 0.030 - 0.03 * (j % 2)), Vector3(-0.752 + 0.030 * j, 0.80, -0.055 - 0.01 * (j % 2)), Vector3(-0.755 + 0.028 * j, 1.50 - 0.09 * j, -0.124)]), 0.0100 + 0.0014 * (j % 3), 6, true)
	return nm


# ------------------------------------------------------------------ fire and tea
## the tea copper: charcoal burns in a pipe through its middle, so that it never quite stops boiling. It stands on a hearth of lime with a slab on it; two taps, a stone to catch the drops
static func samovar(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jn_samovar_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	p.bx("lime.w", -0.560, 0.0, -0.440, 0.560, 0.640, 0.400, 0.030, "bt")
	p.bx("cu.#5b564d", -0.600, 0.640, -0.470, 0.600, 0.700, 0.460, 0.010)
	# a mouth for the wood that is kept there
	var hole := Cd.moved(Cd.outline("ogee", 0.44, 0.42, 7), v2(0, 0.070))
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.4004)))
	p.plate("fireback", Cd.grow(hole, 0.030, true), 0.0)
	p.plate("void", hole, 0.0012)
	for j in 7:
		p.lathe_z("bark.o" if j % 2 else "split", Vector3(-0.138 + 0.092 * (j % 4) + (0.046 if j > 3 else 0.0), 0.116 + (0.078 if j > 3 else 0.0), -0.012), 0.041, 0.05, 11)
	p.pop()
	var at := Vector3(0, 0.700, -0.040)
	Parts.turn(p, "copp.k", [[0.215, 0.0], [0.225, 0.012], [0.205, 0.036], [0.170, 0.060], [0.185, 0.086], [0.265, 0.150], [0.312, 0.250], [0.322, 0.350], [0.300, 0.450], [0.250, 0.525], [0.205, 0.560], [0.205, 0.586], [0.222, 0.592], [0.222, 0.606], [0.190, 0.614]], 40, at)
	Parts.turn(p, "copp.k", [[0.216, 0.606], [0.205, 0.640], [0.150, 0.690], [0.096, 0.722], [0.080, 0.728]], 32, at)
	Parts.turn(p, "copp.k", [[0.074, 0.710], [0.072, 0.880], [0.092, 0.894], [0.092, 0.912], [0.074, 0.918], [0.070, 0.918], [0.066, 0.88]], 22, at)
	p.flat("g.lees", Cd.ring(16, 0.066, v2(at.x, at.z)), at.y + 0.872)
	for y: float in [0.150, 0.350, 0.572]:
		var r: float = {0.150: 0.266, 0.350: 0.3225, 0.572: 0.206}[y]
		Parts.turn(p, "bron", [[r - 0.002, y - 0.009], [r + 0.006, y], [r - 0.002, y + 0.009]], 40, at)
	for s: float in [-1.0, 1.0]:      # its ears
		var ear := PackedVector3Array()
		for i in 9:
			var a := PI * i / 8.0
			ear.append(at + Vector3(s * (0.300 + 0.075 * sin(a)), 0.410 + 0.070 * cos(a), 0))
		p.tube("bron", ear, 0.0095, 7)
		# and its two taps
		var t := at + Vector3(s * 0.115, 0.205, 0.255)
		p.tube("bron", PackedVector3Array([t, t + Vector3(0, -0.004, 0.090), t + Vector3(0, -0.016, 0.128), t + Vector3(0, -0.052, 0.138)]), [0.019, 0.013, 0.012, 0.010], 9, true)
		p.tube("bron", PackedVector3Array([t + Vector3(0, 0.010, 0.080), t + Vector3(0, 0.050, 0.080)]), 0.0070, 6)
		p.tube("bron", PackedVector3Array([t + Vector3(-0.030, 0.052, 0.080), t + Vector3(0.030, 0.052, 0.080)]), 0.0058, 6, true)
	p.bx("cu.#3f3a34", -0.210, 0.700, 0.310, 0.210, 0.722, 0.450, 0.005, "b")
	for q in 3:      # bowls, upside down on a cloth; a brick of tea with a corner gone; a ladle
		for j in 4 - q:
			Parts.turn(p, "gz.#" + str(c["b"] if (j + q) % 3 else c["a"]), [[0.052, 0.0], [0.053, 0.004], [0.044, 0.030], [0.024, 0.043], [0.024, 0.050], [0.019, 0.050], [0.0, 0.044]], 18, Vector3(0.420 + 0.003 * sin(j * 2.0), 0.704 + 0.026 * j, 0.300 - 0.125 * q))
	p.bx("ln.#8f8468", 0.345, 0.700, -0.010, 0.500, 0.7035, 0.375, 0.0, "b")
	p.bx("soil.k", -0.520, 0.700, 0.120, -0.370, 0.738, 0.225, 0.006, "b")
	p.bx("soil.k", -0.515, 0.738, 0.125, -0.420, 0.774, 0.220, 0.006, "b")
	pot(p, Vector3(-0.440, 0.700, 0.320), 0.062, 0.110, "gz.#" + str(c["b"]))
	p.tube("copp.k", PackedVector3Array([Vector3(-0.46, 0.704, -0.05), Vector3(-0.42, 0.715, -0.26), Vector3(-0.40, 0.735, -0.38)]), 0.0060, 6, true)
	return nm


## a hearth of clay and lime against the wall, with a throat that goes up like a neck
static func hearth(k: Cd, c: Dictionary) -> String:
	var nm := "jn_hearth_%s" % c["a"]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var L := "lime.w"
	var arch := Cd.moved(Cd.outline("round", 0.560, 0.500, 8), v2(0, 0.130))
	# the block, with its mouth; what is over it leans in and becomes the throat
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.330)))
	p.skin(L, -0.700, 0.700, 0.0, 0.760, [arch], 0.0)
	p.rule("fireback", Cd.up3(arch, 0.0), Cd.up3(arch, -0.400), -1.0, true, 0.8)
	p.plate("fireback", Cd.grow(arch, 0.01, true), -0.399)
	p.skin("soot", -0.62, 0.62, 0.32, 0.715, [arch], 0.004, {"uo": v2(0.0, 0.34)})      # (what has come out of it over the years)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.bx(L, minf(s * 0.700, s * 0.699), 0.0, -0.390, maxf(s * 0.700, s * 0.699), 0.760, 0.330, 0.0, "tbns" + ("w" if s > 0.0 else "e"))
	p.bx(L, -0.745, 0.0, -0.390, 0.745, 0.110, 0.395, 0.025, "b")      # the step before it
	p.bx("cu.#5b564d", -0.735, 0.720, -0.390, 0.735, 0.762, 0.365, 0.012, "n")      # the slab where the pots are set down
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var a := lerpf(0.560, 0.205, smoothstep(0.0, 0.62, t)) + 0.02 * sin(t * 5.0)
		var b := lerpf(0.480, 0.260, smoothstep(0.0, 0.62, t))
		var row := PackedVector3Array()
		for i in 15:      # (half a round, its back at the wall)
			var an := PI * i / 14.0
			var e := 0.62
			row.append(Vector3(-signf(cos(an)) * pow(absf(cos(an)), e) * a, 0.762 + 1.138 * t, -0.390 + pow(sin(an), e) * b))
		rows.append(row)
	p.sheet(L, rows, false, 1.0)
	for q: Array in [[0.10, "a"], [0.155, "b"]]:      # two lines painted round it by whoever did the room, and gone over every spring
		var t := float(q[0])
		var line: Array = []
		for e: float in [t, t + 0.024]:
			var row := PackedVector3Array()
			var a := lerpf(0.560, 0.205, smoothstep(0.0, 0.62, e)) + 0.02 * sin(e * 5.0) + 0.002
			var b := lerpf(0.480, 0.260, smoothstep(0.0, 0.62, e)) + 0.002
			for i in 15:
				var an := PI * i / 14.0
				row.append(Vector3(-signf(cos(an)) * pow(absf(cos(an)), 0.62) * a, 0.762 + 1.138 * e, -0.390 + pow(sin(an), 0.62) * b))
			line.append(row)
		p.sheet("lw.#" + str(c[q[1]]), line, false, 1.0)
	# the fire that was: ash, two logs burnt through, embers
	p.bx("ash", -0.262, 0.110, -0.040, 0.262, 0.146, 0.330, 0.010, "b")
	for q: Array in [[-0.17, 0.05, 0.12, 0.20], [0.16, 0.08, -0.10, 0.22], [-0.10, 0.18, 0.14, 0.06]]:
		p.tube("burnt", PackedVector3Array([Vector3(q[0], 0.176, q[1]), Vector3(q[2], 0.192, q[3])]), [0.036, 0.028], 8, true)
	p.flat("g.ember", Cd.ring(12, 0.085, v2(0.0, 0.13)), 0.1475)
	# a pot over it on three feet, a kettle on the slab
	p.lathe_at("fe", v2(0.0, 0.13), PackedVector2Array([v2(0.0, 0.262), v2(0.10, 0.268), v2(0.150, 0.320), v2(0.158, 0.390), v2(0.138, 0.440), v2(0.150, 0.456), v2(0.140, 0.460), v2(0.128, 0.438)]), 22)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.10, 0.285, 0.13 + sin(a) * 0.10), Vector3(cos(a) * 0.135, 0.146, 0.13 + sin(a) * 0.135)]), [0.012, 0.008], 6, true)
	p.flat("food.bread", Cd.ring(18, 0.132, v2(0.0, 0.13)), 0.432)
	p.lathe_at("copp.k", v2(0.500, 0.12), PackedVector2Array([v2(0.0, 0.762), v2(0.085, 0.764), v2(0.112, 0.800), v2(0.105, 0.860), v2(0.060, 0.898), v2(0.044, 0.902), v2(0.044, 0.912), v2(0.012, 0.922), v2(0.014, 0.938), v2(0.0, 0.944)]), 22)
	p.tube("copp.k", PackedVector3Array([Vector3(0.400, 0.812, 0.12), Vector3(0.350, 0.842, 0.12), Vector3(0.326, 0.884, 0.12)]), [0.018, 0.013, 0.009], 8, true)
	var bow := PackedVector3Array()
	for i in 11:
		bow.append(Vector3(0.500 + cos(PI * i / 10.0) * 0.080, 0.884 + sin(PI * i / 10.0) * 0.095, 0.12))
	p.tube("copp.k", bow, 0.0060, 6)
	pot(p, Vector3(-0.560, 0.762, 0.14), 0.085, 0.170, "ad.#54402f")
	return nm
