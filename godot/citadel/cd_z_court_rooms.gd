extends RefCounted
## THE ROOMS ROUND THE COURT (2026-12-24): the petition clerks, whose ceiling is hung with what the realm has asked for; the gate company's warm room; the house
## of the Keeper of Waters, over the shaft to the Sunless Sea; the two iwans, one towards the Night Garden and one towards Counting Street; and the Lung, under
## the stairs, whose three great bellows are why the fountain breathes. (cd_z_court.gd calls it, in its own axes.)
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Water := preload("res://citadel/cd_water.gd")
const EIGHT := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
const DAY := Color(0.80, 0.90, 1.0)
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.45}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_clerks(z)
	_company(z)
	_keeper(z)
	_iwan(z, -1.0)
	_iwan(z, 1.0)
	_lung(z)


# ------------------------------------------------------------------ the petition clerks
## a cord across the room with petitions pegged to it, each folded in three and sealed with the colour of the ministry it will go to
static func _cord(k: Cd, n: int) -> String:
	var nm := "petitions_%d" % n
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + n
	var line := PackedVector3Array()
	for j in 21:
		var t := j / 20.0
		line.append(Vector3(-4.3 + 8.6 * t, -0.42 * 4.0 * t * (1.0 - t), 0.0))
	p.tube("sk.cr", line, 0.008, 5)
	for j in 34:
		var t := (j + 0.8) / 34.6
		var x := -4.3 + 8.6 * t
		var y := -0.42 * 4.0 * t * (1.0 - t)
		var w := rng.randf_range(0.075, 0.105)
		var h := rng.randf_range(0.20, 0.34)
		var tilt := rng.randf_range(-0.10, 0.10)
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)) * Basis(Vector3.BACK, tilt), Vector3(x, y, 0)))
		var hue: String = EIGHT[rng.randi() % 8]
		p.bx("page.a" if j % 3 else "page.f", -w, -h, -0.004, w, 0.012, 0.004, 0.0)
		p.bx("lq." + hue, -w * 0.32, -h * 0.62, -0.007, w * 0.32, -h * 0.62 + w * 0.64, 0.007, 0.0)
		p.tube("sk." + hue, PackedVector3Array([Vector3(0, -h, 0), Vector3(0.01, -h - rng.randf_range(0.06, 0.16), 0)]), 0.006, 4)
		p.pop()
	return nm


static func _clerks(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for j in 7:
		win.append({"x": -11.4 + 3.8 * j, "y": 2.15, "w": 1.25, "h": 2.0, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.13, 0.05, "pt.nv"]], "rev": "pt.wh", "deep": 0.42, "fill": "ja.w", "fill_d": 0.36, "lamp": [DAY, 1.2, 9.5, 0.4]})
	var r := Rooms.dress(z, "court.clerks", {
		"floor": {"key": "terr", "border": [[0.30, "cu.sl"], [0.05, "brass"]]},
		"bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 1.30, "pt.nv"], [1.30, 1.36, "gilt", 0.02], [1.36, 9.0, "pt.wh"]],
		"wall_h": 4.7, "ceil": {"k": "beams", "beam": "lq.cr", "bracket": "lq.nv", "gold": "gilt", "gap": 1.75, "board": "nstar", "h": 0.26, "w": 0.18}}, {"win": {3: win}})
	k.sol_floor(r["poly"], 0.0)
	for j in 15:      # what the realm has asked for
		k.put(_cord(k, j % 4), Transform3D(Basis.IDENTITY if j % 2 == 0 else Basis(Vector3.UP, PI), Rooms.p3(r, 0.0, 4.02 + 0.10 * (j % 3), -12.6 + 1.8 * j)))
	for s: float in [-1.0, 1.0]:      # eight desks, a hanging lamp to every pair
		for j in 4:
			var zz := -9.9 + 4.4 * j + (2.2 if j > 1 else 0.0)
			z.prop("xanadu_works_scribe_desk", Rooms.p3(r, s * 1.75, 0, zz), -s * PI * 0.5)
			z.prop("xanadu_common_stool", Rooms.p3(r, s * 2.55, 0, zz), s * 0.4)
			if s > 0.0:
				Sets.hung(z, r, "glass", 0.0, zz, 4.7, 1.9, 1.5, 7.0, {"s": 1.3, "glow": "g.amber", "role": EVE, "gi": 1.0, "shadow": j == 1})
	for q: Array in [[-13.8, -7.4], [7.4, 13.8]]:      # what has been answered, on either side of the door; what has not, on the wall by the windows
		Sets.shelves(z, r, 1, q[0], q[1], 3.1, ["scrolls", "books", "scrolls"], {"d": 0.40, "bay": 1.6})
	Sets.shelves(z, r, 1, -6.2, -1.6, 2.2, ["books", "scrolls"], {"d": 0.36, "bay": 1.55})
	Sets.shelves(z, r, 1, 1.6, 6.2, 2.2, ["scrolls", "books"], {"d": 0.36, "bay": 1.55})
	Sets.shelves(z, r, 0, -4.2, 4.2, 3.4, ["scrolls"], {"d": 0.40, "bay": 1.4})
	k.put(Craft.book_wheel(k, 1.05, 2.3, "nv", ["pt.cr", "pt.go", "pt.gr", "pt.bl"], 5), Transform3D(Basis.IDENTITY, Rooms.p3(r, 0.0, 0.0, 11.4)))      # eight pockets, eight ministries: it is turned, and what lies uppermost goes
	k.sol_cyl(Rooms.p3(r, 0.0, 0.0, 11.4), 1.1, 2.4)
	Rooms.furnish(z, r, [["xanadu_common_tea_copper", -3.2, 13.0, 160.0], ["xanadu_common_bench", 3.4, 13.4, 180.0], ["xanadu_works_tally_board", -4.2, 9.2, 90.0, 1.4], ["xanadu_common_table", 0.0, -1.0, 90.0], ["xanadu_common_books", 0.1, -1.4, 20.0, 0.80], ["xanadu_common_ladder", 3.9, -8.6, 90.0]])
	k.put(Craft.abacus(k, 0.6, 0.4, 9, 3), Transform3D(Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, -1.2), Rooms.p3(r, 0.0, 0.84, -0.4)))
	k.put(Parts.rug(k, "strp", 1.5, 19.0), Transform3D(Basis.IDENTITY, Rooms.p3(r, 0, 0.004, -2.0)))
	z.probe(Rooms.p3(r, 0, 2.3, 0), Vector3(9.4, 5.2, 28.4), {"box": true, "interior": true, "ambc": Color(0.62, 0.68, 0.82), "ambe": 0.34, "off": Vector3(0, -0.4, 1.0)})
	z.thing({"id": "court.petitions", "p": Rooms.p3(r, 0.0, 1.7, -4.0), "kind": "read", "reach": 3.0})
	z.thing({"id": "court.sorter", "p": Rooms.p3(r, 0.0, 1.3, 10.4), "kind": "use", "reach": 2.2})
	z.thing({"id": "court.ledger", "p": Rooms.p3(r, 0.1, 0.95, -1.4), "kind": "read"})


# ------------------------------------------------------------------ the gate company, who are called the Biwer after their cry
static func _company(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for j in 5:
		win.append({"x": -10.4 + 5.2 * j, "y": 2.6, "w": 0.9, "h": 1.4, "head": "trap", "orders": [[0.14, -0.03, "pt.bk"]], "rev": "ad.wh", "deep": 0.42, "fill": "ja.k", "fill_d": 0.36, "lamp": [DAY, 0.7, 8.0, 0.4]})
	var r := Rooms.dress(z, "court.company", {
		"floor": {"key": "plank", "border": [[0.35, "cu.sl"]]},
		"bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 1.60, "pt.cr"], [1.60, 1.66, "pt.bk", 0.02], [1.66, 9.0, "ad.oc"]],
		"wall_h": 4.6, "ceil": {"k": "beams", "beam": "beam", "bracket": "lq.cr", "gold": "lq.go", "gap": 1.4, "board": "plank", "h": 0.30, "w": 0.24}}, {"win": {1: win}})
	k.sol_floor(r["poly"], 0.0)
	# where they sleep: one warm shelf the length of the wall, eight beds on it, its flue under them
	var y := 0.52
	k.sb("ad.oc", r["c"].x + 2.2, 0.0, r["c"].y + 0.8, r["c"].x + 4.5, y - 0.05, r["c"].y + 13.9, 0.0, "tbe")
	k.bx("maho", r["c"].x + 2.12, y - 0.07, r["c"].y + 0.7, r["c"].x + 4.5, y, r["c"].y + 13.95, 0.02, "be")
	for j in 8:
		var c := Rooms.p3(r, 3.32, y, 1.7 + 1.62 * j)
		k.bx("da." + str(["cr", "nv"][j % 2]), c.x - 1.02, y, c.z - 0.42, c.x + 1.02, y + 0.12, c.z + 0.42, 0.05, "b")
		k.bx(["rg.andes", "strp", "kale", "harl"][j % 4], c.x - 0.98, y + 0.12, c.z - 0.40, c.x + 0.42, y + 0.17, c.z + 0.40, 0.02, "b")
		k.put(Parts.bolster(k, ["sk.go", "sk.cr", "sk.tq"][j % 3], 0.085, 0.30), Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(0.80, 0.18, 0)))
		if j % 3 == 1:
			k.put(Parts.arm_lamp(k, "g.oil", "iron"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Rooms.p3(r, 4.48, 1.85, 1.7 + 1.62 * j)))
		z.prop("xanadu_common_chest", Rooms.p3(r, 1.55, 0, 1.7 + 1.62 * j), -PI * 0.5, 0.62)
	# where they eat, and what they carry
	Rooms.furnish(z, r, [["xanadu_common_table", 0.0, -5.4, 90.0], ["xanadu_common_table", 0.0, -7.3, 90.0], ["xanadu_common_bench", -1.05, -5.4, 90.0], ["xanadu_common_bench", -1.05, -7.2, 90.0], ["xanadu_common_bench", 1.05, -5.4, 90.0],
		["xanadu_common_bench", 1.05, -7.2, 90.0], ["xanadu_common_weapon_rack", -3.0, -13.4, 0.0], ["xanadu_common_weapon_rack", -0.9, -13.4, 0.0], ["xanadu_common_weapon_rack", 1.2, -13.4, 0.0],
		["xanadu_common_hearth", 3.7, -8.6, -90.0], ["xanadu_common_alarm_gong", -3.4, 3.0, 90.0], ["xanadu_common_hour_drum", -3.2, 6.0, 90.0], ["xanadu_war_powder_keg_rack", -3.9, 11.6, 90.0], ["xanadu_common_tea_copper", 3.4, -11.6, -90.0]])
	Sets.tray(z, r, 0.0, -6.3, ["pilaf", "bread", "soup", "nuts"], {"r": 0.42, "h": 0.80, "key": "copp"})
	for j in 5:      # their harness, and over it the two eyes they go under
		k.put(Regalia.armour(k, "cr" if j % 2 == 0 else "bk", "gilt"), Transform3D(Basis(Vector3.UP, PI * 0.5), Rooms.p3(r, -3.95, 0, -12.2 + 1.7 * j)))
	k.sol_box(r["c"].x - 4.5, 0.0, r["c"].y - 12.9, r["c"].x - 3.5, 1.9, r["c"].y - 4.7)
	Sets.on(z, r, 0, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.55, 3.55, 0.02)))
			k.lathe_z("lq.wh", Vector3.ZERO, 0.62, 0.05, 40)
			k.lathe_z("lq.tq", Vector3(0, 0, 0.05), 0.40, 0.03, 36)
			k.lathe_z("lq.bk", Vector3(0, 0, 0.08), 0.22, 0.02, 30)
			k.lathe_z("mi", Vector3(0.08, 0.09, 0.10), 0.05, 0.01, 14)
			k.pop())
	Sets.hung(z, r, "wheel", 0.0, -6.3, 4.6, 1.7, 2.8, 9.0, {"r": 0.8, "n": 10, "role": EVE, "shadow": true})
	Sets.hung(z, r, "glass", 0.0, 4.0, 4.6, 1.5, 1.3, 7.0, {"glow": "g.rose", "role": EVE})
	Sets.hung(z, r, "glass", 0.0, 10.5, 4.6, 1.5, 1.3, 7.0, {"glow": "g.rose", "role": EVE})
	z.omni(Rooms.p3(r, 3.1, 0.7, -8.6), Color(1.0, 0.42, 0.16), 2.2, 6.0, {"gi": 1.4})
	z.probe(Rooms.p3(r, 0, 2.3, 0), Vector3(9.4, 5.2, 28.4), {"box": true, "interior": true, "ambc": Color(0.80, 0.52, 0.36), "ambe": 0.20, "off": Vector3(0, -0.4, 0)})
	z.thing({"id": "court.company.eyes", "p": Rooms.p3(r, 0, 2.4, -13.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "court.company.drum", "p": Rooms.p3(r, -2.6, 1.0, 6.0), "kind": "use"})
	z.thing({"id": "court.company.beds", "p": Rooms.p3(r, 2.3, 0.7, 6.6), "kind": "look"})


# ------------------------------------------------------------------ the Keeper of Waters
static func _keeper(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "court.keeper", {
		"bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 1.50, "kash"], [1.50, 1.56, "copp", 0.02], [1.56, 9.0, "pt.dg"]],
		"wall_h": 4.6, "ceil": {"k": "beams", "beam": "plank", "bracket": "copp", "gold": "copp", "gap": 1.25, "board": "pt.wh", "h": 0.24, "w": 0.16}},
		{"win": {3: [{"x": -2.6, "y": 1.7, "w": 1.2, "h": 2.1, "head": "persian", "orders": [[0.12, 0.04, "copp"]], "rev": "pt.wh", "deep": 0.42, "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [Color(0.70, 0.92, 1.0), 1.1, 9.0, 0.5]}, {"x": 2.6, "y": 1.7, "w": 1.2, "h": 2.1, "head": "persian", "orders": [[0.12, 0.04, "copp"]], "rev": "pt.wh", "deep": 0.42, "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [Color(0.70, 0.92, 1.0), 1.1, 9.0, 0.5]}]}})
	var c: Vector2 = r["c"]
	# the floor, and the well of the stair in its middle: the sea's own light comes up it
	var hole := Cd.ring(32, 1.72, c)
	for q: PackedVector2Array in Rooms.cut(r["poly"], [hole]):
		k.flat("plank", q, 0.0)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(c.x - 4.6, c.y - 5.1, c.x + 4.6, c.y + 5.1), [Cd.ring(12, 1.72, c)]):
		k.sol_floor(q, 0.0)
	k.lathe_at("copp", c, PackedVector2Array([v2(1.70, -0.5), v2(1.70, 0.05), v2(1.76, 0.09), v2(1.84, 0.05), v2(1.84, 0.0)]), 40)
	var rail := PackedVector3Array()
	for j in 45:      # (the stair comes up on the south-east, and there it is open)
		var th := 1.35 + (TAU - 1.15) * j / 44.0
		rail.append(Vector3(c.x + cos(th) * 1.80, 0.95, c.y + sin(th) * 1.80))
		if j % 4 == 0:
			k.tube("brass", PackedVector3Array([rail[-1] - Vector3(0, 0.90, 0), rail[-1]]), 0.014, 6)
		if j % 4 == 0 and j < 44:
			var t2 := 1.35 + (TAU - 1.15) * (j + 2) / 44.0
			k.sol_cyl(Vector3(c.x + cos(t2) * 1.80, 0.0, c.y + sin(t2) * 1.80), 0.27, 1.0)
	k.tube("copp", rail, 0.024, 8, true)
	z.omni(Vector3(c.x, -1.4, c.y), Color(0.25, 0.80, 1.0), 2.4, 6.5, {"gi": 1.0})
	z.spot(Vector3(c.x, -3.0, c.y), Vector3(c.x, 4.6, c.y), Color(0.30, 0.85, 1.0), 9.0, 9.0, 26.0, {"fog": 0.6})
	# the eight valves, each the colour of what it lets run; a glass beside every one shows how much
	Sets.on(z, r, 0, func(L: float) -> void:
		k.tube("copp", PackedVector3Array([Vector3(-L * 0.5 + 0.2, 0.42, 0.20), Vector3(L * 0.5 - 0.2, 0.42, 0.20)]), 0.115, 16, true)
		for j in 8:
			var x := -3.64 + 1.04 * j
			var hue: String = EIGHT[j]
			k.tube("copp", PackedVector3Array([Vector3(x, 0.42, 0.20), Vector3(x, 2.55, 0.20)]), 0.055, 12)
			k.tube("brass", PackedVector3Array([Vector3(x, 1.10, 0.20), Vector3(x, 1.32, 0.20)]), 0.095, 12, true)
			k.tube("brass", PackedVector3Array([Vector3(x, 1.21, 0.20), Vector3(x, 1.21, 0.42)]), 0.022, 8)
			k.put(k.wheel_part("lq." + hue, 8, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.235), Vector3(x, 1.21, 0.40)))
			k.tube("glass", PackedVector3Array([Vector3(x + 0.30, 1.0, 0.16), Vector3(x + 0.30, 2.3, 0.16)]), 0.042, 10, true)
			k.tube("sy." + hue, PackedVector3Array([Vector3(x + 0.30, 1.01, 0.16), Vector3(x + 0.30, 1.35 + 0.8 * fposmod(j * 0.377 + 0.2, 1.0), 0.16)]), 0.030, 10, true)
			for yy: float in [0.98, 2.30]:
				k.tube("brass", PackedVector3Array([Vector3(x + 0.30, yy, 0.16), Vector3(x + 0.30, yy + 0.05, 0.16)]), 0.055, 10, true)
			k.bx("lq." + hue, x - 0.13, 2.62, 0.03, x + 0.13, 2.78, 0.05, 0.01))
	k.sol_box(c.x - 4.5, 0.0, c.y - 5.0, c.x + 4.5, 2.4, c.y - 4.55)
	Rooms.furnish(z, r, [["xanadu_common_bed", -3.75, 3.7, 0.0], ["xanadu_common_water_clock", 3.4, -2.6, -90.0], ["xanadu_works_scribe_desk", 1.6, 4.4, 180.0], ["xanadu_common_stool", 1.5, 3.6, 0.3], ["xanadu_common_robe_rack", -1.4, 4.7, 180.0], ["xanadu_common_jug", 3.9, 3.6, 40.0]])
	Sets.shelves(z, r, 2, -4.2, -2.6, 2.3, ["books", "jars", "scrolls"], {"d": 0.34})
	Sets.carpet(z, r, "rg.river", 1.6, 2.4, -2.9, -2.9, 0.0)
	Sets.pot(z, r, "fern", 3.8, 1.7, 0.6, "gz.tq", "copp", 1.3)
	Sets.pot(z, r, "snail", -4.0, -0.2, 0.55, "gz.dg", "copp", 1.4)
	Sets.hung(z, r, "glass", 1.6, 3.4, 4.6, 2.2, 1.3, 6.0, {"glow": "g.amber", "role": EVE})
	Sets.hung(z, r, "glass", -2.4, -2.8, 4.6, 2.0, 1.1, 6.0, {"glow": "g.sky", "role": EVE, "col": Color(0.7, 0.92, 1.0)})
	z.probe(Rooms.p3(r, 0, 2.3, 0), Vector3(9.4, 5.2, 10.4), {"box": true, "interior": true, "ambc": Color(0.42, 0.70, 0.78), "ambe": 0.26, "off": Vector3(1.5, 0.0, 2.4)})
	z.thing({"id": "court.valves", "p": Rooms.p3(r, 0.0, 1.3, -4.4), "kind": "use", "reach": 2.6})
	z.thing({"id": "court.waterbook", "p": Rooms.p3(r, 1.6, 1.1, 4.3), "kind": "read"})


# ------------------------------------------------------------------ the two iwans
static func _iwan(z: Node3D, e: float) -> void:
	var k: Cd = z.k
	var night := e < 0.0
	var metal := "silv" if night else "gilt"
	var r := Rooms.dress(z, "court.iwan_w" if night else "court.iwan_e", {
		"floor": {"key": "cu.sl" if night else "cu.cm", "border": [[0.4, "blk" if night else "reda"], [0.06, "silv" if night else "brass"]], "pic": ["fi.wave" if night else "fi.chak", 6.4, 6.4, "circle"], "rim": "silv" if night else "brass"},
		"bands": [[0.0, 0.2, "blk", 0.03], [0.2, 1.7, "opart" if night else "zell"], [1.7, 1.78, metal, 0.03], [1.78, 7.4, "ta.nv" if night else "ta.sf"], [7.4, 7.46, metal, 0.03], [7.46, 9.0, "ta.nv" if night else "ta.sf"]],
		"frieze": {"ids": ["midway", "mingled"] if night else ["miles", "mazy"], "y": 7.55, "h": 0.72, "key": "ink.w" if night else "ink.r", "gold": metal},
		"at": {"court.arc_w": {"head": "persian", "orders": [[0.09, -0.05, metal], [0.34, 0.04, "mbro"], [0.08, 0.06, metal]], "rev": "ta.wh"}, "court.arc_e": {"head": "persian", "orders": [[0.09, -0.05, metal], [0.34, 0.04, "haft"], [0.08, 0.06, metal]], "rev": "ta.wh"},
			"night.garden": {"head": "persian", "orders": [[0.09, -0.05, metal], [0.34, 0.04, "mbro"], [0.08, 0.06, metal]], "rev": "ta.wh", "deep": 0.9}, "street.count": {"head": "persian", "orders": [[0.09, -0.05, metal], [0.34, 0.04, "haft"], [0.08, 0.06, metal]], "rev": "ta.wh", "deep": 0.9}},
		"wall": [{"what": "niche", "w": 1.3, "h": 2.7, "y": 2.3, "head": "persian", "gap": 1.1, "orders": [[0.05, -0.03, metal], [0.12, 0.04, "gz.tq" if night else "gz.go"]], "niche": {"back": "pi.deep" if night else "pi.scale", "hood": ["st.wh", "gz.nv" if night else "gz.sf"], "edge": metal, "deep": 0.55, "tiers": 4, "cells": 5, "floor": "cal"}}],
		"wall_h": 8.5, "ceil": {"k": "dome", "r": 3.8, "soffit": "ta.nv" if night else "ta.sf", "ring": ["st.wh", "gz.nv" if night else "gz.go"], "tiers": 4, "hi": 1.3, "out": 0.2, "drum": 0.6, "dkey": "ta.nv" if night else "ta.sf", "h": 2.9, "cells_dome": ["st.wh", "gz.nv"] if night else ["st.wh", "gz.go"], "dtiers": 9, "dcells": 24}})
	k.sol_floor(r["poly"], 0.0)
	Sets.niches(z, r, func(j: int, _op: Dictionary) -> void:
		if j % 2 == 0:
			k.put(Parts.jar(k, 1.15, "gz.wh" if night else "gz.tq", metal), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.28)))
		else:
			k.put(Parts.stand_lamp(k, 1.3, "g.sky" if night else "g.amber", metal), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.28))))
	for j: int in [0, 2]:      # who waits for a friend waits here
		Sets.seat(z, r, j, -4.0, 4.0, {"base": "gz.nv" if night else "gz.cr", "bed": "vt.nv" if night else "vt.cr", "cushions": ["da.wh", "sk.tq", "da.nv"] if night else ["da.go", "sk.sf", "da.cr"], "d": 0.9})
		Sets.tray(z, r, 0.0, -5.2 if j == 0 else 5.2, ["nuts", "fruit"] if j == 0 else ["sweets", "bread"], {"r": 0.36, "h": 0.40, "key": metal, "ewer": true})
	var post := Regalia.standard(k, "bl" if night else "go", 3.7)
	for s: float in [-1.0, 1.0]:
		for x: float in [-3.7, 3.7]:
			k.put(post, Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Rooms.p3(r, x, 0, s * 3.4)))
	Sets.hung(z, r, "star", 0.0, 0.0, 11.0, 4.2, 5.0, 13.0, {"r": 0.62, "glow": "g.white" if night else "g.amber", "key": metal, "role": EVE, "shadow": true, "col": Color(0.86, 0.92, 1.0) if night else WARM})
	z.probe(Rooms.p3(r, 0, 5.0, 0), Vector3(9.9, 12.0, 14.4), {"box": true, "interior": true, "ambc": Color(0.56, 0.70, 0.96) if night else Color(0.96, 0.76, 0.48), "ambe": 0.36, "off": Vector3(0, -3.0, 0)})
	z.thing({"id": "court.iwan." + ("w" if night else "e"), "p": Rooms.p3(r, 0, 1.4, 0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the Lung
static func _lung(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "court.lung", {
		"floor": {"key": "wetr"}, "bands": [[0.0, 1.0, "poly"], [1.0, 1.08, "copp", 0.03], [1.08, 9.0, "pt.dg"]],
		"wall_h": 2.7, "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "copp", "gap": 1.5, "board": "poly", "h": 0.16, "w": 0.24}})
	k.sol_floor(r["poly"], 0.0)
	var c: Vector2 = r["c"]
	# the pipe from the tank on the south wall, forty centimetres of copper, and what goes on to the fountain
	k.tube("copp", PackedVector3Array([Vector3(c.x - 13.4, 0.55, c.y + 1.35), Vector3(c.x + 9.8, 0.55, c.y + 1.35)]), 0.20, 20, true)
	for j in 12:
		k.tube("brass", PackedVector3Array([Vector3(c.x - 12.6 + 2.0 * j, 0.55, c.y + 1.35), Vector3(c.x - 12.5 + 2.0 * j, 0.55, c.y + 1.35)]), 0.245, 20, true)
	k.sol_box(c.x - 13.5, 0.0, c.y + 1.05, c.x + 9.9, 0.8, c.y + 1.7)
	# three bellows of oxhide and copper hoops: they fill for a minute, and then they are let go
	var bag := Cd.new()
	var prof := PackedVector2Array([v2(0.0, 0.0), v2(0.84, 0.0)])
	for j in 9:
		prof.append(v2(0.95, 0.11 * j + 0.055))
		prof.append(v2(0.82, 0.11 * j + 0.11))
	prof.append(v2(0.0, 0.99))
	bag.lathe("vt.cr", prof, 40)
	for j in 9:
		bag.lathe("copp", PackedVector2Array([v2(0.945, 0.11 * j + 0.040), v2(0.972, 0.11 * j + 0.055), v2(0.945, 0.11 * j + 0.070)]), 40)
	var bags: Array = []
	for j in 3:
		var p := Vector3(c.x - 7.4 + 5.2 * j, 0.34, c.y - 0.45)
		k.push(Transform3D(Basis.IDENTITY, p))
		k.lathe("cu.sl", PackedVector2Array([v2(1.12, -0.34), v2(1.12, -0.08), v2(1.02, -0.02), v2(0.0, -0.02)]), 40)
		k.tube("copp", PackedVector3Array([Vector3(0, -0.12, 0.9), Vector3(0, -0.12, 1.4), Vector3(0, 0.21, 1.8)]), 0.10, 14)
		for a in 3:      # the guides its lid runs on, and the lamp-black mark of how deep it breathed last
			var th := TAU * a / 3.0 + 0.5
			k.tube("iron", PackedVector3Array([Vector3(cos(th) * 1.06, -0.05, sin(th) * 1.06), Vector3(cos(th) * 1.06, 2.05, sin(th) * 1.06)]), 0.024, 8)
		k.sol_cyl(Vector3(0, -0.34, 0), 1.12, 2.2)
		k.pop()
		var m: Node3D = z.mover("Bellows%d" % j, bag, Transform3D(Basis.IDENTITY, p))
		var lid := Cd.new()
		lid.lathe("gbeat", PackedVector2Array([v2(1.10, -0.03), v2(1.13, 0.0), v2(1.10, 0.05), v2(0.7, 0.10), v2(0.3, 0.20), v2(0.10, 0.24), v2(0.08, 0.34), v2(0.0, 0.36)]), 40)
		var top: Node3D = z.mover("Lid%d" % j, lid, Transform3D(Basis.IDENTITY, p + Vector3(0, 1.0, 0)))
		bags.append([m, top, p])
	z.tick(func(_dt: float) -> void:
		var st: Dictionary = z.get_meta("breath", {"t": 0.0})
		var t := fposmod(float(st["t"]), Water.FILL + Water.BURST)
		var full := 0.0
		if t < Water.FILL:
			full = smoothstep(0.0, 1.0, t / Water.FILL)
		else:
			full = 1.0 - clampf((t - Water.FILL) / Water.BURST, 0.0, 1.0)
		for q: Array in bags:
			var h := lerpf(0.42, 1.42, full)
			(q[0] as Node3D).scale = Vector3(1.0, h, 1.0)
			(q[1] as Node3D).position = (q[2] as Vector3) + Vector3(0, 0.99 * h, 0))
	# the valve of the Breath, violet, as wide as a man's arms
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x + 8.2, 1.35, c.y + 1.1)))
	k.tube("brass", PackedVector3Array([Vector3(0, -0.7, -0.3), Vector3(0, 0.0, -0.3), Vector3(0, 0.0, 0.0)]), 0.05, 10)
	k.put(k.wheel_part("lq.vi", 8, 0.07), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3.ZERO))
	k.pop()
	Rooms.furnish(z, r, [["xanadu_common_tool_rack", 10.8, 1.5, 180.0], ["xanadu_common_stool", 9.4, -0.6, 0.0], ["xanadu_common_bench", 11.6, -1.4, 0.0]])
	for x: float in [-10.6, -4.8, 0.4, 5.6, 11.0]:
		Sets.arm(z, r, 0, x, 1.95, 1.5, 6.0, {"key": "copp", "role": {}})
	z.omni(Rooms.p3(r, -2.2, 0.4, 0.9), Color(1.0, 0.45, 0.20), 0.8, 7.0, {"gi": 1.0})
	z.probe(Rooms.p3(r, 0, 1.3, 0), Vector3(27.6, 3.0, 4.2), {"box": true, "interior": true, "ambc": Color(0.80, 0.50, 0.34), "ambe": 0.12, "off": Vector3(4.0, 0.2, 0)})
	z.thing({"id": "court.lung", "p": Rooms.p3(r, 0.4, 1.4, -0.9), "kind": "look", "reach": 2.6})
	z.thing({"id": "court.breath", "p": Rooms.p3(r, 8.2, 1.35, 0.9), "kind": "use"})
