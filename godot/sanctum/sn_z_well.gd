extends RefCounted
## THE WELL and THE FORUM in it: one of the building's six shafts of light, two hundred and seventy metres from the farms to the
## sky, and the public square that hangs across it at a hundred and thirty-five, a ring with a hole in it. One reads the State up
## its walls: machines, the white Refuge, the crowd, gunmetal, bronze, silver, gold, the dead, the sealed.
##   THE SUNFALL: the roof's mirrors throw the sun straight down; six hoops of alabaster leaves catch it on the way.
##   the way up is a cage on a wire at one corner: it stops at the eight floors a visitor may see.
## Local axes: the well's middle is the origin, y is the world's; +z lies toward the building's axis (the Roll), -z toward the valley.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Forum := preload("res://sanctum/sn_forum.gd")

const FY := 135.0
const AP := 24.2487           # the well's face
const BK := 27.2487           # the galleries' back wall
const AR := 35.0429           # the arcade's back wall
const EYE := 15.0             # the hole's corner radius
const PLT := 7.0              # the platform's
const INLAY := [6.52, 6.24]    # the black band round it, out and in
const TOP := 345.0
const CORES := [0, 2, 5]      # the faces with a core of cars behind them (sn_sim_plan.gd)
const FACES := [30.0, 90.0, 150.0, 210.0, 270.0, 330.0]    # 1: the Roll; 3: the N prow's way; 4: the valley; 5: the Refuge
const LIFT_A := -2.0943951    # the cage's corner: between the faces 3 and 4
const LIFT_R := 25.9
const STOPS := [[75.0, "the Hanging Farms", -1], [105.0, "the Refuge", 1], [135.0, "the Forum", -1], [150.0, "the Balconies", 1], [255.0, "the Gold Houses", 1], [285.0, "the Ancestors' Gallery", 1], [315.0, "the Long Quiet", 1], [345.0, "the Lantern", 1]]
const BALC := 150.0          # the storey one looks back from, fifteen metres over the square
const KEYS := ["gr.brz", "brass.l", "gr.iron", "gr.ancd", "gr.gilt", "gr.anc", "cream", "ash", "ashd", "sand", "dark", "blk", "bas", "brz", "brzb", "brass", "gilt", "gilt.t", "iron", "verd", "scale", "anc", "ancd", "cer", "cel", "neph", "dam", "velv", "musl", "wood", "carve", "alab", "obs", "cal",
	"f.pale", "f.ring", "f.check", "f.flag", "f.black", "f.cer", "f.loz", "g.warm", "g.white", "g.farm", "g.baf", "g.cyan", "g.dim", "g.neph", "g.day", "soil", "moss", "bark", "parch", "rug",
	"l.ginkgo", "l.willow", "l.fern", "l.frond", "l.palm", "l.greens", "l.tea", "l.grain", "l.vine0", "l.vine1", "l.vine4", "l.lotus",
	"cal", "alab", "obs", "wood", "mask", "blkc", "felt", "pack.a", "pack.b", "glass", "g.lamp", "scr", "bird.w", "brass.r"]      # (the last line: what the Forum's shops sell, sn_forum.gd)


static func materials(mats: Object) -> void:
	for q: Array in [["brz", "metal.bronze.cast", "f4ecc8", 0.8, 0.85], ["iron", "metal.pewter", "6a7076", 0.7, 0.8], ["ancd", "metal.ancient", "ffffff", 0.3, 1.0], ["gilt", "metal.gilt.leaf", "ffffff", 0.6, 1.2], ["anc", "metal.ancient.white.macro", "ffffff", 0.1, 1.0]]:
		mats.call("add", "gr." + q[0], {"s": "sn_grille", "lib": q[1], "tint": q[2], "metal": q[3], "gain": q[4], "rough_add": 0.08, "open": 1.0 if KFxSwitch.on("sn_grille") else 0.0, "gi": Color(0.10, 0.08, 0.05)})
	# the House's great window, from this side: the light of its room comes through the stone, and the sleeper that hangs before it does not
	var oy := ShaderMaterial.new()
	oy.shader = load("res://sanctum/shaders/sn_onyx.gdshader")
	oy.set_shader_parameter("alb", mats.call("tex", "stone.onyx", "albedo"))
	oy.set_shader_parameter("rgh", mats.call("tex", "stone.onyx", "roughness"))
	for q: Array in [["size", FRONT], ["slab", Vector2(2.6, 2.7)], ["tile", 3.0], ["glow", Vector3(1.0, 0.70, 0.36)], ["energy", 1.0], ["dark", 0.26], ["lamp", Vector4(0.0, 7.4, 10.5, 1.0)], ["skin", 0.34], ["figure", 2], ["fig_h", 9.4 - FRONT_Y]]:
		oy.set_shader_parameter(q[0], q[1])
	mats.call("add", "ony.well", {"mat": oy, "gi": Color(0.62, 0.40, 0.18), "emit": Color(1.0, 0.6, 0.25), "e": 0.35, "lit": 1.0})
	# the farms' lamps: the light itself, and the blades across it
	mats.call("add", "g.farm", {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.94, 1.0, 0.88), "energy": 3.4, "tile": 1.0, "rim": 0.9, "lit": 1.0})
	mats.call("add", "g.baf", {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.94, 1.0, 0.88), "energy": 0.62, "tile": 1.0, "rim": 1.0, "lit": 1.0})
	var ward := func(key: String, lib: String, tint: String, o: Dictionary) -> void:
		var m := ShaderMaterial.new()
		m.shader = load("res://sanctum/shaders/sn_ward.gdshader")
		m.set_shader_parameter("alb", mats.call("tex", lib, "albedo"))
		m.set_shader_parameter("rgh", mats.call("tex", lib, "roughness"))
		m.set_shader_parameter("tint", mats.call("lin", tint))
		for q: String in o:
			m.set_shader_parameter(q, o[q])
		mats.call("add", key, {"mat": m, "gi": Color(0.55, 0.52, 0.46), "emit": o.get("glow", Color(1.0, 0.74, 0.44)) if o.get("glow") is Color else Color(1.0, 0.74, 0.44), "e": 0.25 * float(o.get("lit", 0.1))})
	ward.call("w.house", "stone.marble.ashlar", "efe6d4", {"lit": 0.085, "kind": 0, "energy": 1.6})
	ward.call("w.gold", "stone.marble.ashlar", "f4ead6", {"lit": 0.05, "kind": 0, "energy": 1.6, "trim": Vector3(0.50, 0.33, 0.10)})
	ward.call("w.public", "stone.marble.ashlar", "efe6d4", {"lit": 0.72, "kind": 1, "energy": 1.5})
	ward.call("w.white", "cyber.ceramic.surgical", "ffffff", {"lit": 0.42, "kind": 2, "energy": 1.7, "glow": Vector3(0.82, 0.95, 1.0), "trim": Vector3(0.30, 0.32, 0.33), "tile": 2.0})
	ward.call("w.log", "stone.marble.ashlar", "efe6d4", {"lit": 0.62, "kind": 4, "energy": 1.15})
	var sc := ShaderMaterial.new()      # the paper screens of the one public floor one can walk, and who is behind them
	sc.shader = load("res://sanctum/shaders/sn_screen.gdshader")
	sc.set_shader_parameter("alb", mats.call("tex", "paper.parchment", "albedo"))
	sc.set_shader_parameter("foot", BALC)
	mats.call("add", "scr", {"mat": sc, "gi": Color(0.62, 0.52, 0.38), "emit": Color(1.0, 0.74, 0.46), "e": 0.35, "lit": 1.0})
	mats.call("add", "bird.w", {"s": "sn_glow", "lib": "paper.parchment", "glow": Vector3(1.0, 0.96, 0.88), "energy": 0.26, "tile": 0.4, "rim": 1.0, "lit": 1.0})
	var sl := ShaderMaterial.new()
	sl.shader = load("res://sanctum/shaders/sn_sunleaf.gdshader")
	sl.set_shader_parameter("alb", mats.call("tex", "stone.alabaster", "albedo"))
	mats.call("add", "leaf.sun", {"mat": sl, "gi": Color(0.7, 0.66, 0.58), "emit": Color(1.0, 0.92, 0.78), "e": 1.0})
	var w := (((mats.call("spec", "water") as Dictionary)["mat"]) as ShaderMaterial).duplicate() as ShaderMaterial
	w.set_shader_parameter("deep", Vector3(0.012, 0.055, 0.046))
	w.set_shader_parameter("ripple", 0.06)
	w.set_shader_parameter("scale", 1.6)
	mats.call("add", "lens", {"mat": w, "gi": Color(0.05, 0.16, 0.13), "cast": false})
	mats.call("add", "day.big", {"s": "sn_onyx", "lib": "stone.alabaster", "size": Vector2(7.6, 8.4), "slab": Vector2(1.26, 1.4), "tile": 2.6, "lamp": Vector4(0, 6.0, 9.0, 0.7), "glow": Vector3(0.95, 0.96, 0.92),
		"energy": 0.62, "dark": 0.5, "thick": 0.7, "lit": 1.0, "emit": Color(0.95, 0.96, 0.92), "e": 0.9})
	Forum.materials(mats)
	# the storeys over the square empty by degrees, not at a line: four shares of lit panes between the public floors' and the houses'
	for q: Array in [["w.house1", 0.50], ["w.house2", 0.32], ["w.house3", 0.18]]:
		ward.call(q[0], "stone.marble.ashlar", "efe6d4", {"lit": q[1], "kind": 0, "energy": 1.6})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"sky": true, "sun": false, "ambe": 0.22, "skyc": 0.6, "haze": 0.0, "foglen": 160.0}, true)
	z.set("spec", sp)
	z.set_meta("start", [Vector3(0, FY + 0.1, 21.0), 0.0])
	# At the clock one stands IN the shaft, on stone in the full noon, and every way over the square leads past it: there the eye stops down, and the air before
	# it is thinner (the shaft itself thins too: `inside` in sn_fall.gdshader). Until 2026-12-24 it was milk, with the kerb and the lotus burnt white in it
	z.set_meta("airs", [{"box": AABB(Vector3(-7.4, FY - 0.5, -7.4), Vector3(14.8, 8.0, 14.8)), "eye": 0.54, "fog": 1.3}])
	# (the five walkways are no rooms of the plan's, and the arcade's middle is the middle of the court; the tools that look for faults
	# have eyes in both all the same)
	var look: Array = []
	for y: float in [105.0, BALC, 255.0, 285.0, 315.0]:
		for i in 6:
			look.append(["well.at%d" % int(y), Kit.facing_in(deg_to_rad(FACES[i]), y + 1.62, AP) * Vector3(-4.0, 0, -1.2)])
	for i in 6:
		look.append(["well.arcade", Kit.radial(deg_to_rad(FACES[i]) + PI / 6.0, FY + 1.62, 37.2).origin])
	z.set_meta("look", look)
	_walls(k, z)
	_arcade(k, z)
	_deck(k, z)
	Forum.clock(k, z, FY)
	Forum.way(k, FY, LIFT_A, LIFT_R)
	_farm(k)
	var lived: Array = []      # (the doors of these walks that somebody uses have a curtain)
	for d: Dictionary in ((z.call("sim_plan") as RefCounted).get("doors") as Array):
		var at := z.transform.affine_inverse() * (d["xf"] as Transform3D).origin
		if str(d["zone"]) == "well" and (d["kind"] == "leaf" or absf(at.y - BALC) < 1.0):
			lived.append(at)
	_walkways(k, lived)
	_sunfall(k)
	z.call("portieres", k, {"ward": ["port", "brz", 0.12, Vector2.ZERO, "cream", 0.02], "leaf": ["port", "brz", 0.12, Vector2.ZERO, "cream", 0.02],
		"core.g": ["port.k", "brass", 0.16, Vector2(3.44, 4.05), "cream", 0.02], "core.f": ["port.k", "brz", 0.10, Vector2(2.9, 4.4), "ashd", 0.32], "core": ["port.k", "brass", 0.20, Vector2(5.56, 6.9), "cream", 0.02]})
	z.call("stores")
	_birds(z)
	_lift(z)
	Forum.lantern(k, z, Kit.radial(LIFT_A, FY, LIFT_R), STOPS)
	_light(z)


# ------------------------------------------------------------------ the walls: one part a storey, by module
## one storey of gallery, twenty-eight metres long, its face at z = 0, the well at +z: x0..x1 what of it
static func _st(k: Kit, nm: String, stone: String, trim: String, ward: String, x0 := -14.0, x1 := 14.0, o := {}) -> void:
	if k.has_part(nm):
		return
	var p := k.part(nm, 0.0)
	var a := x0 if x0 > -13.9 else -15.74      # (the corner is at 15.732: at 15.73 a hair of daylight stood in it)
	var b := x1 if x1 < 13.9 else 15.74
	p.quad(ward, Vector3(a, 0, -3.0), Vector3(b, 0, -3.0), Vector3(b, 4.6, -3.0), Vector3(a, 4.6, -3.0), Vector3.BACK)
	# (the walk's stone begins where the brink's ends, and the ceiling behind the beam: laid under each other they tear. And only the wall goes a
	# hair into its neighbour: floors that did lay over each other in every corner)
	a = maxf(a, -15.732)
	b = minf(b, 15.732)
	p.quad("ash.u", Vector3(lerpf(x0, a, 0.25 / 3.0), 0, -0.25), Vector3(lerpf(x1, b, 0.25 / 3.0), 0, -0.25), Vector3(b, 0, -3.0), Vector3(a, 0, -3.0), Vector3.UP)
	p.quad("ashd", Vector3(lerpf(x0, a, 0.45 / 3.0), 4.55, -0.45), Vector3(lerpf(x1, b, 0.45 / 3.0), 4.55, -0.45), Vector3(b, 4.55, -3.0), Vector3(a, 4.55, -3.0), Vector3.DOWN)
	p.bx(stone, x0, -0.45, -0.25, x1, 0.0, 0.24, 0.0, "nwe")
	for z: float in [0.050, 0.098]:      # (openwork: one leans on it to look down, and it must not be all that one sees)
		p.quad("gr." + trim, Vector3(x0, 0.0, z), Vector3(x1, 0.0, z), Vector3(x1, 0.94, z), Vector3(x0, 0.94, z), Vector3.BACK)
	p.bx(trim, x0, 0.0, 0.03, x1, 0.055, 0.12, 0.0, "bwe")
	p.bx(trim, x0, 0.94, 0.04, x1, 0.96, 0.11, 0.0, "we")
	p.bx(trim, x0, 1.02, 0.0, x1, 1.05, 0.15, 0.0, "we")      # (slim, and a line of light under it: whoever leans here has come to look down)
	p.bx(stone, x0, 4.12, -0.45, x1, 4.55, 0.10, 0.0, "twe")
	var n := int(roundf((x1 - x0) / 4.0))
	for j in n + 1:
		var x := x0 + (x1 - x0) * j / n
		if absf(x) > 13.9:
			continue
		p.bx(stone, x - 0.20, 0.0, -0.45, x + 0.20, 4.12, 0.02, 0.0, "tb")
		p.bx(stone, x - 0.36, 3.55, -0.45, x + 0.36, 3.85, 0.05, 0.0, "")
		p.bx(stone, x - 0.56, 3.85, -0.45, x + 0.56, 4.12, 0.08, 0.0, "t")
	if x1 < 13.9 or x0 > -13.9:      # an end that stands open
		var e := x1 if x1 < 13.9 else x0
		# (it ends at the back of the House's wall. Through that and flush with its inner face, as it was, it hid the steps of the House's window
		# from the House; only its cheek toward the walk goes on to the walk's own back wall)
		p.bx(stone, e - 0.6, -0.45, -2.3, e + 0.6, 4.55, 0.3, 0.0, "tb")
		p.bx(stone, e - 0.6, -0.45, -3.0, e + 0.6, 4.55, -2.3, 0.0, "tbns" + ("e" if x1 < 13.9 else "w"))


## THE GARDENS (second draft). Twenty-two storeys of one bay were one storey twenty-two times. So on each face, once in every rank, two storeys
## are thrown into one: tall windows, piers the height of both, and before them a terrace with trees in it, a metre and a half out over the
## square. Each stands one storey higher than its neighbour's: they climb the well as a stair does, one turn to a rank
static func garden(i: int, y: float) -> int:      # -1: none; 0: its floor is here; 1: its upper half
	for t in 3:
		var b := 165.0 + 30.0 * t + 5.0 * i
		if b + 10.0 <= 255.0:
			if absf(y - b) < 0.1:
				return 0
			if absf(y - b - 5.0) < 0.1:
				return 1
	return -1


static func _garden(k: Kit, nm: String, trim: String) -> void:
	var p := k.part(nm, 0.0)
	p.quad("w.log", Vector3(-15.74, 0, -3.0), Vector3(15.74, 0, -3.0), Vector3(15.74, 9.6, -3.0), Vector3(-15.74, 9.6, -3.0), Vector3.BACK)
	p.quad("ash.u", Vector3(-14.14, 0, -0.25), Vector3(14.14, 0, -0.25), Vector3(15.732, 0, -3.0), Vector3(-15.732, 0, -3.0), Vector3.UP)
	p.quad("ashd", Vector3(-14.26, 9.55, -0.45), Vector3(14.26, 9.55, -0.45), Vector3(15.732, 9.55, -3.0), Vector3(-15.732, 9.55, -3.0), Vector3.DOWN)
	p.bx("cream", -14.0, -0.45, -0.25, 14.0, 0.0, 0.24, 0.0, "nwe")
	p.bx("cream", -14.0, 9.12, -0.45, 14.0, 9.55, 0.10, 0.0, "twe")
	for s: float in [-1.0, 1.0]:      # (to both sides of the terrace the parapet goes on as below)
		for z: float in [0.050, 0.098]:
			p.quad("gr." + trim, Vector3(minf(s * 12.0, s * 14.0), 0.0, z), Vector3(maxf(s * 12.0, s * 14.0), 0.0, z), Vector3(maxf(s * 12.0, s * 14.0), 0.94, z), Vector3(minf(s * 12.0, s * 14.0), 0.94, z), Vector3.BACK)
		p.bx(trim, minf(s * 12.0, s * 14.0), 0.94, -0.005, maxf(s * 12.0, s * 14.0), 1.05, 0.155, 0.0, "")
	# the terrace on its brackets, and the trough along its edge
	p.bx("cream", -12.0, -0.34, 0.24, 12.0, 0.0, 1.62, 0.0, "n")
	p.bx("cream", -12.0, 0.0, 0.94, 12.0, 0.62, 1.58, 0.0, "tb")
	p.bx(trim, -12.05, 0.62, 0.90, 12.05, 0.70, 1.64, 0.0, "b")
	p.quad("soil", Vector3(-11.9, 0.705, 1.52), Vector3(11.9, 0.705, 1.52), Vector3(11.9, 0.705, 1.02), Vector3(-11.9, 0.705, 1.02), Vector3.UP)
	for j in 7:
		var x := -12.0 + 4.0 * j
		var e := 0.24 if absf(x) > 11.0 else 0.30
		var c := clampf(x, -12.0 + e, 12.0 - e)
		for q: Array in [[-0.34, -0.72, 1.40], [-0.72, -1.14, 0.92], [-1.14, -1.62, 0.50]]:
			p.bx("cream", c - e, q[1], 0.10, c + e, q[0], q[2], 0.0, "tn")
	# piers, and between them the stepped head of everything else in this house
	for j in 6:
		var x := -10.0 + 4.0 * j
		p.bx("cream", x - 0.24, 0.0, -0.45, x + 0.24, 9.12, 0.02, 0.0, "tb")
		for q: Array in [[7.22, 7.92, 0.44], [7.92, 8.54, 0.74], [8.54, 9.12, 1.10]]:
			p.bx("cream", x - float(q[2]), q[0], -0.45, x + float(q[2]), q[1], 0.05, 0.0, "t" if float(q[1]) > 9.0 else "")
	for s: float in [-1.0, 1.0]:
		for q: Array in [[7.22, 7.92, 12.96], [7.92, 8.54, 12.66], [8.54, 9.12, 12.30]]:
			p.bx("cream", minf(s * float(q[2]), s * 14.0), q[0], -0.45, maxf(s * float(q[2]), s * 14.0), q[1], 0.05, 0.0, "t" if float(q[1]) > 9.0 else "")
	for j in 7:      # a lamp in every bay, on a long rod
		var x := -12.0 + 4.0 * j
		p.bx("g.warm", x - 0.10, 5.10, -1.62, x + 0.10, 5.50, -1.42, 0.0, "")
		p.bx("brz", x - 0.13, 5.50, -1.65, x + 0.13, 5.56, -1.39, 0.0, "")
		p.bx("brz", x - 0.014, 5.56, -1.534, x + 0.014, 9.55, -1.506, 0.0, "tb")


static func _gardens(k: Kit, z: Node3D) -> void:
	for q: Array in [["st_grd0", "iron"], ["st_grd1", "brz"], ["st_grd2", "ancd"]]:
		_garden(k, q[0], q[1])
	var g := RandomNumberGenerator.new()
	g.seed = 1607
	for i in 6:
		for n in 18:
			var y := 165.0 + 5.0 * n
			if garden(i, y) != 0:
				continue
			var f := Kit.facing_in(deg_to_rad(FACES[i]), y, AP)
			k.put("st_grd%d" % clampi(int((y - 165.0) / 30.0), 0, 2), f)
			var lf: String = ["l.ginkgo", "l.tea"][(i + n) % 2]
			for j in 4:
				var s := g.randf_range(0.86, 1.18)
				k.put(Parts.tree(k, lf, 4.4, 1.6, 20 + (i + j) % 3, 0.50, 1.5), f * Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(s, s * g.randf_range(0.9, 1.12), s)), Vector3(-8.0 + 8.0 * j * 0.6667 + g.randf_range(-0.5, 0.5), 0.55, 1.27)))
			for j in 14:
				var s := g.randf_range(0.8, 1.25)
				k.put(Parts.clump(k, ["l.willow", "l.fern", "l.greens"][(j + i) % 3], 0.9, 0.7, 9, j % 3), f * Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(-11.4 + 1.754 * j + g.randf_range(-0.3, 0.3), 0.62, 1.27)))
			for j in 7:
				k.put(Parts.vine(k, 1.9, 2.6 + (j * 5 + i) % 3 * 0.8, (j + n) % 3), f * Transform3D(Basis.IDENTITY, Vector3(-11.0 + 3.6 * j + g.randf_range(-0.7, 0.7), 0.66, 1.66)))
			z.call("omni", f * Vector3(0, 4.6, 0.6), Color(1.0, 0.84, 0.60), 1.5, 13.0, {"att": 0.8, "fog": 0.0, "spec": 0.0, "nogi": true, "far": 190.0, "name": "Garden%d_%d" % [i, n]})


## what people have hung out over the square: an awning, a lamp, a cloth to air. Every bay of the four public floors has something, and
## from there up it thins, storey by storey, to nothing at the tenth
static func _bays(k: Kit) -> void:
	for v in 4:      # down, or half rolled up; in two cloths
		var p := k.part("awn%d" % v, 0.0)
		var key: String = ["dam", "musl", "dam", "velv"][v]
		var out := 1.12 if v < 2 else 0.62
		var drop := 0.90 if v < 2 else 0.42
		var n := Vector3(0, out, drop).normalized()
		for s: float in [1.0, -1.0]:
			p.quad(key, Vector3(-1.62, 3.9 - 0.005 * (1.0 - s), 0.05), Vector3(1.62, 3.9 - 0.005 * (1.0 - s), 0.05), Vector3(1.62, 3.9 - drop, 0.05 + out), Vector3(-1.62, 3.9 - drop, 0.05 + out), n * s)
			p.quad(key, Vector3(-1.62, 3.9 - drop, 0.05 + out), Vector3(1.62, 3.9 - drop, 0.05 + out), Vector3(1.62, 3.65 - drop, 0.05 + out), Vector3(-1.62, 3.65 - drop, 0.05 + out), Vector3(0, 0, s))
		p.tube("brz", PackedVector3Array([Vector3(-1.66, 3.9 - drop, 0.05 + out), Vector3(1.66, 3.9 - drop, 0.05 + out)]), 0.022, 5)
		for x: float in [-1.6, 1.6]:
			p.tube("brz", PackedVector3Array([Vector3(x, 3.2, 0.03), Vector3(x, 3.9 - drop, 0.05 + out)]), 0.014, 5)
	var q := k.part("hung", 0.0)      # a lamp under the balcony above
	q.bx("g.warm", -0.08, 2.9, -1.6, 0.08, 3.2, -1.44, 0.0, "")
	q.bx("brz", -0.11, 3.2, -1.63, 0.11, 3.25, -1.41, 0.0, "")
	q.bx("brz", -0.018, 3.25, -1.538, 0.018, 4.55, -1.502, 0.0, "tb")
	for v in 3:      # a cloth over the parapet
		var p := k.part("airing%d" % v, 0.0)
		var key: String = ["rug", "musl", "felt"][v]
		var w: float = [0.62, 0.46, 0.8][v]
		var L: float = [0.95, 1.20, 0.72][v]
		for s: float in [1.0, -1.0]:
			p.quad(key, Vector3(-w, 1.065, -0.05), Vector3(w, 1.065, -0.05), Vector3(w, 1.065, 0.205), Vector3(-w, 1.065, 0.205), Vector3(0, s, 0))
			p.quad(key, Vector3(-w, 1.065, 0.205), Vector3(w, 1.065, 0.205), Vector3(w * 0.985, 1.065 - L, 0.225), Vector3(-w * 0.985, 1.065 - L, 0.225), Vector3(0, 0, s))
			p.quad(key, Vector3(-w, 1.065, -0.05), Vector3(w, 1.065, -0.05), Vector3(w, 1.065 - L * 0.6, -0.055), Vector3(-w, 1.065 - L * 0.6, -0.055), Vector3(0, 0, -s))      # (cloth: one sees its other side from the gallery below)
	var g := RandomNumberGenerator.new()
	g.seed = 419
	for i in 6:
		for n in 14:
			var y := 145.0 + 5.0 * n
			var share := 0.92 if n < 4 else 0.92 * (1.0 - (n - 3) / 11.0)
			for j in 7:
				var f := Kit.facing_in(deg_to_rad(FACES[i]), y, AP) * Transform3D(Basis.IDENTITY, Vector3(-12.0 + 4.0 * j, 0, 0))
				var a := g.randf()
				var b := g.randf()
				var c := g.randf()
				if garden(i, y) >= 0:
					continue
				var out := y == BALC and j == 3      # (the bay with the balcony)
				if a < share and not ((j == 0 or j == 6) and n in [2, 3]) and not out:      # (a banner hangs on the pier there)
					k.put("awn%d" % ([0, 0, 0, 2, 2, 1, 3][int(a / share * 6.99)]), f)
				if b < share * 0.95 and not (y == BALC and j % 2 == 1):      # (that floor has its own lamps, in every other bay)
					k.put("hung", f)
				if c < 0.10 + 0.10 * share:
					var dx := g.randf_range(-0.9, 0.9)
					if not out:
						k.put("airing%d" % int(b * 2.999), f * Transform3D(Basis.IDENTITY, Vector3(dx, 0, 0)))


## A storey of the works: an iron frame, two pipes, and behind them what the farm is for. The tanks it drinks from; the shelves that want
## no light; the loft where it dries; and the seed of everything that was ever grown here, with a ladder on a rail and one drawer open
const WORKS := ["st_tank", "st_caps", "st_loft", "st_seed"]
const WORK_AT := [0, 1, 2, 0, 3, 1]      # (from the floor up; every face starts two further on)
const DRAWER := Vector3(7.6, 1.11, -1.35)      # the open one, on a storey's own axes: low enough to look into


static func _works(k: Kit, kind: int) -> void:
	var w := k.part(WORKS[kind], 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = 2207 + kind
	w.quad("dark", Vector3(-15.73, -0.03, -3.006), Vector3(15.73, -0.03, -3.006), Vector3(15.73, 5, -3.006), Vector3(-15.73, 5, -3.006), Vector3.BACK)
	for q: Array in [[-0.01, Vector3.UP], [-0.4, Vector3.DOWN]]:      # (its floor runs into the corner behind the pier as the wall does: squared off at the pier it left a hole there)
		w.face("ashd", PackedVector3Array([Vector3(-13.885, q[0], 0.2), Vector3(13.885, q[0], 0.2), Vector3(15.732, q[0], -3.0), Vector3(-15.732, q[0], -3.0)]), q[1])
	w.quad("ashd", Vector3(-13.885, -0.4, 0.2), Vector3(13.885, -0.4, 0.2), Vector3(13.885, -0.01, 0.2), Vector3(-13.885, -0.01, 0.2), Vector3.BACK)
	for j in 8:
		var x := -14.0 + 4.0 * j
		w.bx("iron", maxf(x - 0.18, -14.0), 0.0, -0.4, minf(x + 0.18, 14.0), 4.6, 0.0, 0.0, "tb")
	w.tube("verd", PackedVector3Array([Vector3(-14, 4.42, -0.62), Vector3(14, 4.42, -0.62)]), 0.13, 8)
	w.tube("brz", PackedVector3Array([Vector3(-14, 4.12, -0.62), Vector3(14, 4.12, -0.62)]), 0.08, 8)
	match kind:
		0:
			for j in 7:
				w.push(Transform3D(Basis.IDENTITY, Vector3(-12.0 + 4.0 * j, 0, -1.7)))
				if j % 2 == 0:
					w.lathe("verd", PackedVector2Array([Vector2(1.0, 0.0), Vector2(1.0, 3.2), Vector2(0.8, 3.7), Vector2(0.0, 3.9)]), 20)
					for y: float in [0.5, 1.7, 2.9]:
						w.lathe("brz", PackedVector2Array([Vector2(1.0, y - 0.05), Vector2(1.035, y - 0.05), Vector2(1.035, y + 0.05), Vector2(1.0, y + 0.05)]), 20)
				else:
					w.bx("brzb", -1.2, 0.0, -0.8, 1.2, 2.6, 0.6, 0.05, "b")
					w.bx("g.neph", -0.7, 1.7, 0.6, 0.7, 2.1, 0.62, 0.0, "n")
				w.pop()
		1:
			for q in 3:
				var y := 0.44 + 1.24 * q
				w.bx("ashd", -14.0, y - 0.08, -2.7, 14.0, y, -0.55, 0.0, "new")
				w.bx("g.dim", -13.8, y + 1.10, -0.76, 13.8, y + 1.155, -0.70, 0.0, "tew")      # (one thin lamp under the shelf above, enough to pick by)
				for j in 7:
					for s: float in [-1.0, 1.0]:
						var x := -12.0 + 4.0 * j + 0.90 * s
						w.bx("wood", x - 0.80, y, -2.20, x + 0.80, y + 0.13, -0.70, 0.0, "tb")
						w.quad("soil", Vector3(x - 0.78, y + 0.11, -0.72), Vector3(x + 0.78, y + 0.11, -0.72), Vector3(x + 0.78, y + 0.11, -2.18), Vector3(x - 0.78, y + 0.11, -2.18), Vector3.UP)
						var kd: String = ["musl", "sand", "musl", "cel"][(j * 2 + q * 3 + int(s > 0.0)) % 4]
						for n in 8:
							var r := g.randf_range(0.07, 0.17)
							var at := Vector3(x - 0.62 + 0.40 * (n % 4) + g.randf_range(-0.09, 0.09), y + 0.10, -0.95 - 0.55 * (n / 4) + g.randf_range(-0.12, 0.12))
							w.push(Transform3D(Basis(Vector3(1, 0, 0), g.randf_range(-0.15, 0.25)), at))
							var h := r * g.randf_range(1.1, 1.9)
							w.lathe(kd, PackedVector2Array([Vector2(r * 0.30, 0.0), Vector2(r * 0.26, h), Vector2(r, h * 0.96), Vector2(r * 0.92, h + r * 0.34), Vector2(r * 0.55, h + r * 0.62), Vector2(0.0, h + r * 0.72)]), 8)
							w.pop()
		2:
			for z: float in [-1.05, -2.10]:
				w.bx("wood", -14.0, 3.74, z - 0.05, 14.0, 3.86, z + 0.05, 0.0, "ew")
			w.bx("ashd", -14.0, 0.56, -2.75, 14.0, 0.66, -1.35, 0.0, "new")
			w.bx("ashd", -14.0, 0.0, -2.6, 14.0, 0.56, -1.60, 0.0, "tbnew")
			for j in 7:
				for n in 3:
					var q := g.randf_range(0.85, 1.15)
					w.push(Transform3D(Basis.from_scale(Vector3(q, q * g.randf_range(0.9, 1.15), q)), Vector3(-12.0 + 4.0 * j - 1.05 + 1.05 * n + g.randf_range(-0.1, 0.1), 0.66, -1.95 + g.randf_range(-0.15, 0.15))))
					w.lathe(["cel", "sand", "cel", "verd"][(j + n * 2) % 4], PackedVector2Array([Vector2(0.16, 0.0), Vector2(0.27, 0.16), Vector2(0.29, 0.34), Vector2(0.20, 0.54), Vector2(0.14, 0.58), Vector2(0.17, 0.62), Vector2(0.17, 0.66), Vector2(0.05, 0.71), Vector2(0.0, 0.76)]), 22)
					w.pop()
		_:
			var zf := DRAWER.z
			w.bx("wood", -14.0, 0.0, zf - 0.3, 14.0, 0.30, zf + 0.06, 0.0, "bnew")
			w.bx("wood", -14.0, 4.18, zf - 0.3, 14.0, 4.34, zf + 0.10, 0.0, "new")
			w.quad("dark", Vector3(-14, 0.3, zf), Vector3(14, 0.3, zf), Vector3(14, 4.18, zf), Vector3(-14, 4.18, zf), Vector3.BACK)      # (the shadow between the drawers)
			for c in 34:
				for r in 10:
					var x := -13.6 + 0.80 * c + 0.40
					var y := 0.35 + 0.38 * r
					var out := 0.022
					if c == 26 and r == 2:
						out = 0.46      # the open one: a box one can look into
						w.quad("wood", Vector3(x - 0.36, y + 0.004, zf + out - 0.01), Vector3(x + 0.36, y + 0.004, zf + out - 0.01), Vector3(x + 0.36, y + 0.004, zf), Vector3(x - 0.36, y + 0.004, zf), Vector3.DOWN)
						w.quad("soil", Vector3(x - 0.36, y + 0.05, zf + out), Vector3(x + 0.36, y + 0.05, zf + out), Vector3(x + 0.36, y + 0.05, zf), Vector3(x - 0.36, y + 0.05, zf), Vector3.UP)
						for s: float in [-1.0, 1.0]:
							w.bx("wood", x + s * 0.35 - 0.012, y, zf, x + s * 0.35 + 0.012, y + 0.30, zf + out - 0.02, 0.0, "nsb")
						w.bx("wood", x - 0.375, y, zf + out - 0.02, x + 0.375, y + 0.345, zf + out, 0.0, "b")
					else:
						w.bx("wood", x - 0.375, y, zf, x + 0.375, y + 0.345, zf + out, 0.0, "n")
					w.bx("brass", x - 0.09, y + 0.10, zf + out, x + 0.09, y + 0.125, zf + out + 0.03, 0.0, "n")
					if c == 26 and r == 2:
						continue      # (... which is the one without a label)
					w.quad("parch", Vector3(x - 0.10, y + 0.17, zf + out + 0.002), Vector3(x + 0.10, y + 0.17, zf + out + 0.002), Vector3(x + 0.10, y + 0.26, zf + out + 0.002), Vector3(x - 0.10, y + 0.26, zf + out + 0.002), Vector3.BACK)
			w.tube("brass", PackedVector3Array([Vector3(-13.8, 3.96, zf + 0.16), Vector3(13.8, 3.96, zf + 0.16)]), 0.022, 6)
			for s: float in [-1.0, 1.0]:      # the ladder, a column along from what somebody was looking for
				w.tube("wood", PackedVector3Array([Vector3(DRAWER.x + 1.25 + 0.24 * s, 0.0, zf + 0.92), Vector3(DRAWER.x + 1.25 + 0.24 * s, 4.10, zf + 0.17)]), 0.028, 6)
			for q in 12:
				var t := (q + 1) / 13.0
				w.tube("wood", PackedVector3Array([Vector3(DRAWER.x + 1.01, 4.10 * t, zf + 0.92 - 0.75 * t), Vector3(DRAWER.x + 1.49, 4.10 * t, zf + 0.92 - 0.75 * t)]), 0.018, 6)


## what hangs from the loft's two rails, heads down
static func _sheaves(k: Kit, f: Transform3D, v: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 5100 + v
	for j in 7:
		var what: String = ["l.grain", "l.vine4", "l.grain", "l.tea"][(j + v) % 4]
		for r in 2:
			for n in 5:
				var s := g.randf_range(0.85, 1.15)
				k.put(Parts.clump(k, what, 0.55, 1.05, 7, n % 3), f * Transform3D(Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.RIGHT, PI) * Basis.from_scale(Vector3(s, s, s)), Vector3(-12.0 + 4.0 * j - 1.4 + 0.70 * n, 3.72, -1.05 - 1.05 * r)))


static func _walls(k: Kit, z: Node3D) -> void:
	_st(k, "st_pub", "cream", "brz", "w.public", -14, 14)
	for q: Array in [["st_gun1", "iron", "w.house1"], ["st_gun2", "iron", "w.house2"], ["st_brz2", "brz", "w.house2"], ["st_brz3", "brz", "w.house3"]]:
		_st(k, q[0], "cream", q[1], q[2])
	for q: Array in [["st_gun", "cream", "iron", "w.house"], ["st_brz", "cream", "brz", "w.house"], ["st_sil", "cream", "ancd", "w.house"], ["st_gld", "cream", "gilt", "w.gold"], ["st_wht", "cer", "anc", "w.white"]]:
		_st(k, q[0], q[1], q[2], q[3])
	_st(k, "st_gldL", "cream", "gilt", "w.gold", -14.0, -7.0)
	_st(k, "st_gldR", "cream", "gilt", "w.gold", 7.0, 14.0)
	# the dead: blind, a niche every four metres, something veiled in each
	var d := k.part("st_ded", 0.0)
	var ops: Array = []
	for j in 7:
		ops.append({"s": 2.0 + 4.0 * j, "w": 1.9, "y": 0.6, "h": 3.7, "head": "step", "n": 3, "rise": 0.9, "shut": true, "fill": "dark", "metres": true, "fill_d": 0.95})
	d.wall("ashd", Vector2(-14, 0), Vector2(14, 0), 1.0, 0.0, 5.0, ops, {"at": Vector2(0, 9), "orders": 1, "od": 0.14, "os": 0.2, "solid": false})
	d.bx("ash", -14, 4.6, 0.0, 14, 4.99, 0.26, 0.0, "nwe")      # (a finger under the floor above it)
	for j in 7:
		d.push(Transform3D(Basis.IDENTITY, Vector3(-12.0 + 4.0 * j, 0.6, -0.5)))
		d.lathe("musl" if j % 3 != 1 else "brzb", PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.44, 0.5), Vector2(0.38, 1.1), Vector2(0.44, 1.5), Vector2(0.22, 1.95), Vector2(0.24, 2.25), Vector2(0.14, 2.55), Vector2(0.0, 2.62)]), 10)
		d.pop()
	# the sealed: the same stepped heads as below them, and in each two tall leaves with a bar across; no light
	var s := k.part("st_shut", 0.0)
	var sh: Array = []
	for j in 7:
		sh.append({"s": 2.0 + 4.0 * j, "w": 2.1, "y": 0.34, "h": 4.0, "head": "step", "n": 3, "rise": 0.9, "shut": true, "fill": "brzb", "metres": true, "fill_d": 0.62})
	s.wall("ashd", Vector2(-14, 0), Vector2(14, 0), 0.7, 0.0, 5.0, sh, {"at": Vector2(0, 9), "orders": 1, "od": 0.14, "os": 0.2, "solid": false})
	s.bx("ash", -14, 4.6, 0.0, 14, 4.985, 0.26, 0.0, "nwe")      # (a finger under what lies on it: the topmost carries the roof's paving)
	s.bx("ash", -14, 0.0, 0.0, 14, 0.30, 0.10, 0.0, "nwe")
	for j in 7:
		var x := -12.0 + 4.0 * j
		s.bx("dark", x - 0.012, 0.36, -0.62, x + 0.012, 4.2, -0.612, 0.0, "tbn")
		s.bx("verd", x - 1.04, 1.95, -0.62, x + 1.04, 2.12, -0.50, 0.0, "new")
	for q in 4:
		_works(k, q)
	for i in 6:
		var a := deg_to_rad(FACES[i])
		for q in 54:
			var y := 75.0 + 5.0 * q
			var nm := ""
			if y < 105.0:
				nm = WORKS[WORK_AT[(q + 2 * i) % 6]]
				if nm == "st_loft":
					_sheaves(k, Kit.facing_in(a, y, AP), i * 7 + q)
			elif y < 135.0:
				nm = "st_wht" if y > 106.0 else ""
			elif y < 145.0:
				nm = ""
			elif y < 165.0:
				nm = "st_pub" if y != BALC else ""      # (that one is built: _walkways)
			elif y < 195.0:
				nm = "st_gun1" if y < 176.0 else "st_gun2"
			elif y < 225.0:
				nm = "st_brz2" if y < 201.0 else ("st_brz3" if y < 216.0 else "st_brz")
			elif y < 255.0:
				nm = "st_sil"
			elif y < 285.0:
				nm = "st_gld" if y > 256.0 else ""
				if nm != "" and i == 4:
					k.put("st_gldL", Kit.facing_in(a, y, AP))
					k.put("st_gldR", Kit.facing_in(a, y, AP))
					nm = ""
			elif y < 315.0:
				nm = "st_ded" if y > 286.0 else ""
			else:
				nm = "st_shut" if y > 316.0 else ""
			if nm != "" and garden(i, y) < 0:
				k.put(nm, Kit.facing_in(a, y, AP))
	_bays(k)
	_gardens(k, z)
	# the corners: five stepped piers the whole height, a band of metal where the rank changes
	for i in 6:
		var th := TAU * i / 6.0
		if absf(angle_difference(th, LIFT_A)) < 0.1:
			for s2: float in [-1.0, 1.0]:      # the cage's guides
				k.push(Kit.radial(th, 0.0, LIFT_R))
				k.bx("iron", -0.10, 75.0, minf(s2 * 1.62, s2 * 1.78), 0.10, TOP + 6.0, maxf(s2 * 1.62, s2 * 1.78), 0.0, "tb")
				for q in 27:
					# (each on the edge beam of a storey. Half a metre higher one of them lay across the floor of the Balconies, and through their rail)
					k.bx("iron", 0.0, 79.52 + 10.0 * q, minf(s2 * 1.7, s2 * 2.3), 1.0, 79.72 + 10.0 * q, maxf(s2 * 1.7, s2 * 2.3), 0.0, "")
				k.pop()
			k.push(Kit.radial(th, 0.0, 28.0))      # (no pier here, so the floors of two sides leave a gap between them: the floor of its shaft)
			k.flat("ashd", PackedVector2Array([Vector2(-0.1, 0.0), Vector2(2.60, -1.56), Vector2(3.52, 0.0), Vector2(2.60, 1.56)]), 74.985)
			k.pop()
			continue
		k.push(Kit.radial(th, 0.0, 28.0))
		k.prism("cream", Kit.cruci(0.95, 0.95, 3, 0.22), 75.0, TOP, {"top": false})
		for j in 4:      # (it stands before the end of the wall, and there was nothing to it: one could walk into the pier up to the chin)
			k.sol_box(-0.95 + 0.22 * j, 75.0, -0.29 - 0.22 * j, 0.95 - 0.22 * j, TOP, 0.29 + 0.22 * j)
		for y: float in [105.0, 135.0, 145.0, 165.0, 195.0, 225.0, 255.0, 285.0, 315.0]:
			var mk: String = {105.0: "ancd", 135.0: "brz", 145.0: "brz", 165.0: "iron", 195.0: "brz", 225.0: "ancd", 255.0: "gilt", 285.0: "brzb", 315.0: "verd"}[y]
			k.prism(mk, Kit.cruci(1.08, 1.08, 3, 0.22), y - 0.55, y + 0.25, {"bot": true})
			for j in 4:
				k.sol_box(-1.08 + 0.22 * j, y - 0.55, -0.42 - 0.22 * j, 1.08 - 0.22 * j, y + 0.25, 0.42 + 0.22 * j)
			k.prism("cream", Kit.cruci(1.25, 1.25, 3, 0.24), y - 0.95, y - 0.55, {"bot": true})
		k.pop()
	# greenery that has found its way down from the parapets
	var g := RandomNumberGenerator.new()
	g.seed = 77
	for q in 90:
		var i := g.randi() % 6
		var y := 146.0 + 5.0 * (g.randi() % 24)
		if i == 4 and y > 254.0 or garden(i, y - 1.0) >= 0:
			continue
		var tall := 2.8 + g.randi() % 2
		var x := g.randf_range(-12.5, 12.5)
		if y == BALC + 1.0 and absf(x) < 3.4 or y == BALC + 6.0 and absf(x) < 2.6:      # (nor in front of the balcony)
			continue
		k.put(Parts.vine(k, 1.8, tall, q % 3), Kit.facing_in(deg_to_rad(FACES[i]), y + 0.05, AP) * Transform3D(Basis.IDENTITY, Vector3(x, 0, 0.32)))


# ------------------------------------------------------------------ the arcade
static func _arcade(k: Kit, z: Node3D) -> void:
	# (four steps to a side, all of one width, one deep order in a greyer stone and one line of gold round it: with two shallow ones and the
	# steps of a true arc the heads were a crumble of little corners from across the square)
	var ops: Array = []
	for s: float in [2.9, 7.9, 14.0, 20.1, 25.1]:
		var wide := s == 14.0
		ops.append({"s": s, "w": 5.6 if wide else 3.5, "y": FY, "h": 8.8 if wide else 7.8, "head": "arc", "n": 6 if wide else 4, "rise": 2.8 if wide else 1.9, "even": true})
	for i in 6:
		var a := deg_to_rad(FACES[i])
		k.push(Kit.facing_in(a, 0.0, AP))
		k.wall("cream", Vector2(-14, 0), Vector2(14, 0), 3.0, FY, 145.0, ops, {"at": Vector2(0, 9), "orders": 1, "od": 0.45, "os": 0.3, "back": true, "long": 1.734, "sillkey": "blk", "revkey": "ash"})
		for op: Dictionary in ops:
			k.fillet("gilt", op, 0.304, float(op["s"]) - 14.0, 0.0, 0.07, 0.04)
		k.sweep("cream", PackedVector2Array([Vector2(-14, 0), Vector2(14, 0)]), Kit.prof_string(0.6, 0.4), 144.4, {"at": Vector2(0, 9)})
		for x: float in [-8.6, -3.575, 3.575, 8.6]:       # pilasters between the arches, a lamp on each
			k.sb("cream", x - 0.36, FY, 0.0, x + 0.36, 144.4, 0.24, 0.02, "bn")
			k.bx("brz", x - 0.375, FY + 0.6, 0.0, x + 0.375, FY + 0.72, 0.28, 0.01, "n")
			k.put(Parts.sconce(k), Transform3D(Basis.IDENTITY, Vector3(x, FY + 2.4, 0.24)))
		for s: Vector2 in [Vector2(-9.35, -7.85), Vector2(-4.35, -2.8), Vector2(2.8, 4.35), Vector2(7.85, 9.35)]:      # (their feet on the walk's side: the shops' own base)
			k.sweep("blk", PackedVector2Array([Vector2(s.x, -3.0), Vector2(s.y, -3.0)]), Kit.prof_skirt(0.4, 0.08), FY, {"at": Vector2(0, -9), "caps": true})
		k.pop()
		# where two of these walls meet it is one pier (it was two ends of wall, with a slit on either side of the court's own pier and no floor between them)
		k.push(Kit.radial(a + PI / 6.0, 0.0, 28.0))
		var wedge := PackedVector3Array()
		for y: float in [FY - 1.0, 145.0]:
			wedge.append_array(PackedVector3Array([Vector3(0.0, y, 0.0), Vector3(2.598, y, 1.5), Vector3(3.464, y, 0.0), Vector3(2.598, y, -1.5)]))
		k.sol_hull(wedge)
		k.sweep("blk", PackedVector2Array([Vector2(2.023, -2.496), Vector2(3.464, 0.0), Vector2(2.023, 2.496)]), Kit.prof_skirt(0.4, 0.08), FY, {"at": Vector2(20, 0), "caps": true})
		k.pop()
		# the walk behind it
		k.push(Kit.facing_in(a, 0.0, 0.0))
		var hi := 15.73
		var ho := 20.232
		var hs := (AR + 1.0) * 0.57735 + 0.03      # (the floors of two sides meet at the corner)
		k.face("f.check", PackedVector3Array([Vector3(-hi, FY, -BK), Vector3(hi, FY, -BK), Vector3(ho, FY, -AR), Vector3(-ho, FY, -AR)]), Vector3.UP)
		k.face("ash", PackedVector3Array([Vector3(-hi, FY + 9.0, -BK), Vector3(hi, FY + 9.0, -BK), Vector3(ho, FY + 9.0, -AR), Vector3(-ho, FY + 9.0, -AR)]), Vector3.DOWN)
		k.sol_hull(PackedVector3Array([Vector3(-14, FY - 1.0, -AP + 0.4), Vector3(14, FY - 1.0, -AP + 0.4), Vector3(hs, FY - 1.0, -AR - 1), Vector3(-hs, FY - 1.0, -AR - 1), Vector3(-14, FY, -AP + 0.4), Vector3(14, FY, -AP + 0.4), Vector3(hs, FY, -AR - 1), Vector3(-hs, FY, -AR - 1)]))
		for j in 7:
			var x := -16.8 + 5.6 * j + 2.8
			if j < 6:
				k.bx("ash", x - 0.3, FY + 8.3, -AR, x + 0.3, FY + 9.0, -BK - 0.02, 0.0, "tns")
				for q: Array in [[-AR, 1.0], [-BK, -1.0]]:      # two stones under each end of it: without them it ended in the air
					for r: Array in [[7.94, 8.31, 0.86], [7.58, 7.95, 0.46]]:
						k.bx("cream", x - 0.36, FY + float(r[0]), minf(q[0], float(q[0]) + float(q[1]) * float(r[2])), x + 0.36, FY + float(r[1]), maxf(q[0], float(q[0]) + float(q[1]) * float(r[2])), 0.02, "tn" if float(q[1]) > 0.0 else "ts")
		var axis := i in [1, 4]
		var bw: Array = []
		if axis:
			bw = [{"s": ho, "w": 7.6, "y": FY, "h": 8.4, "head": "step", "n": 5, "rise": 2.6}]
			if i == 4:
				bw[0].merge({"fill": "day.big", "fill_d": 1.1, "shut": true})
		var sold: Array = []      # [its place, where along the wall]
		for j in 7:
			var x := -16.8 + 5.6 * j
			if not (axis and absf(x) < 6.0 or (j == 1 and i in CORES)):      # (the axis' great doors; the cores')
				sold.append([j, x])
		var runs: Array = [[-ho, ho]]
		if axis:
			bw[0]["s"] = 6.2
			k.wall("cream", Vector2(-6.2, -AR), Vector2(6.2, -AR), 0.2 if i == 1 else 1.4, FY, FY + 9.0, bw, {"at": Vector2(0, 0), "orders": 1 if i == 1 else 3, "od": 0.10 if i == 1 else 0.28, "os": 0.22, "sillkey": "brass"})
			runs = [[-ho, -6.2], [6.2, ho]]
		for r: Array in runs:
			var panes: Array = []
			for q: Array in sold:
				if float(q[1]) > float(r[0]) and float(q[1]) < float(r[1]):
					for s: float in [-1.0, 1.0]:
						panes.append({"s": float(q[1]) + s * 1.53 - float(r[0]), "w": 1.35, "y": FY + 1.0, "h": 2.7, "shut": true})
			k.wall("cream", Vector2(r[0], -AR), Vector2(r[1], -AR), 0.2 if i == 1 else 1.0, FY, FY + 9.0, panes, {"at": Vector2(0, 0), "revkey": "wood"})
		k.sweep("blk", PackedVector2Array([Vector2(-ho, -AR), Vector2(-4.4 if axis else ho, -AR)]), Kit.prof_skirt(0.4, 0.08), FY, {"at": Vector2(0, 0)})
		if axis:
			k.sweep("blk", PackedVector2Array([Vector2(4.4, -AR), Vector2(ho, -AR)]), Kit.prof_skirt(0.4, 0.08), FY, {"at": Vector2(0, 0)})
		k.sweep("cream", PackedVector2Array([Vector2(-ho, -AR), Vector2(ho, -AR)]), Kit.prof_steps(3, 0.2, 0.18, false), FY + 8.46, {"at": Vector2(0, 0)})
		k.pop()
		for q: Array in sold:
			k.put(_shop(k, Forum.trade(i, q[0]), not (i == 2 and int(q[0]) == 2)), Kit.facing_in(a, FY, AR) * Transform3D(Basis.IDENTITY, Vector3(q[1], 0, 0)))
			for s: float in [-1.0, 1.0]:
				z.call("omni", Kit.facing_in(a, FY, AR) * Vector3(float(q[1]) + s * 1.53, 3.40, -0.26), Color(1.0, 0.86, 0.66), 0.8 if Forum.trade(i, q[0]) == 1 else 1.9, 3.1, {"att": 0.8, "fog": 0.0, "spec": 0.10, "far": 45.0, "nogi": true, "name": "Shop"})      # (one lamp a shop, behind the door's head: it finds both windows)
		for j in 5:
			k.put(Parts.pendant(k, 2.0, 0.26), Kit.facing_in(a, FY + 9.0, 31.1) * Transform3D(Basis.IDENTITY, Vector3(-11.2 + 5.6 * j, 0, 0)))
		if i == 4:      # the window's armature
			k.push(Kit.facing_in(a, 0.0, AR + 0.95))
			Parts.tracery(k, "brz", {"s": 0.0, "w": 7.6, "y": FY, "h": 8.4, "head": "step", "n": 5, "rise": 2.6}, 6, 1.4, 0.07, 0.10)
			k.pop()
			k.push(Kit.facing_in(a, 0.0, AR - 0.6))
			k.sb("blk", -3.6, FY, -0.3, 3.6, FY + 0.46, 0.3, 0.02, "b")
			k.pop()
	z.call("figure", "res://data/stations/eternian_state/eternian_anker_clock_parade_rig.glb", Kit.facing_in(deg_to_rad(FACES[5]), FY, AR) * Vector3(8.4, 0, 0.62), atan2(-cos(deg_to_rad(FACES[5])), -sin(deg_to_rad(FACES[5]))), 2.5, {"solid": true})
	z.call("use", Kit.facing_in(deg_to_rad(FACES[1]), FY + 1.5, AR) * Vector3(9.67, 0, 0.35), "Look at the masks", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "The mask maker's window", "He makes four a week, for over the door, where every house keeps the faces of its dead. Three of the four are for people who are still alive, and come in to try them on. There was one in the second row with something of my chin. I walked on.", 8.0)
		return true, {"sub": "One peg is empty", "reach": 2.6})
	# ... and by the open drawer the lamp somebody hung on the ladder
	var lamp_f := Kit.facing_in(deg_to_rad(FACES[2]), 75.0, AP)
	k.push(lamp_f * Transform3D(Basis.IDENTITY, Vector3(DRAWER.x + 0.92, 1.86, DRAWER.z + 0.62)))
	k.tube("brass", PackedVector3Array([Vector3(0.0, 0.10, 0.0), Vector3(0.0, 0.22, 0.0), Vector3(0.05, 0.27, -0.01), Vector3(0.11, 0.25, -0.02)]), 0.006, 6)
	k.lathe("brass", PackedVector2Array([Vector2(0.055, -0.10), Vector2(0.055, -0.08), Vector2(0.040, -0.075)]), 14)
	k.lathe("g.lamp", PackedVector2Array([Vector2(0.036, -0.078), Vector2(0.040, 0.0), Vector2(0.036, 0.05)]), 14)
	k.lathe("brass", PackedVector2Array([Vector2(0.052, 0.048), Vector2(0.050, 0.062), Vector2(0.018, 0.10), Vector2(0.0, 0.105)]), 14)
	k.pop()
	z.call("omni", lamp_f * Vector3(DRAWER.x + 0.80, 1.86, DRAWER.z + 0.72), Color(1.0, 0.80, 0.54), 1.6, 3.4, {"att": 1.2, "fog": 0.4, "spec": 0.12})
	z.call("use", Kit.facing_in(deg_to_rad(FACES[2]), 75.0, AP) * Vector3(DRAWER.x, DRAWER.y + 0.2, DRAWER.z + 0.45), "Look in the open drawer", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "The earth in it has been watered", "It is the only one of the three hundred and forty without a label. Somebody is trying something out in it, and has been at it for some time. In the stock return it stands every year as “one drawer, error”. That is my hand. I shall let it stand.", 9.0)
		return true, {"sub": "The seed of everything that was ever grown here", "reach": 3.0})
	z.set_meta("sun_window", Kit.facing_in(deg_to_rad(FACES[4]), FY + 4.5, AR - 0.1))


## one shop of the arcade, 5.6 m: a door, two lit windows, its sign, a lamp, a bench outside. Its wall is z = 0
static func _shop(k: Kit, v: int, bench := true) -> String:
	var nm := "shop_%d%s" % [v, "" if bench else "n"]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 90.0)
	for s: float in [-1.0, 1.0]:
		p.bx("cream", minf(s * 2.8, s * 2.35), 0.4, 0.0, maxf(s * 2.8, s * 2.35), 7.4, 0.22, 0.02, "nb")
		p.bx("blk", minf(s * 2.8, s * 2.3), 0.0, 0.0, maxf(s * 2.8, s * 2.3), 0.44, 0.28, 0.015, "nb")
		p.sol_box(minf(s * 2.8, s * 2.3), 0.0, 0.0, maxf(s * 2.8, s * 2.3), 0.44, 0.28)
		p.sol_box(minf(s * 2.8, s * 2.35), 0.44, 0.0, maxf(s * 2.8, s * 2.35), 7.4, 0.22)
		var xa := minf(s * 2.2, s * 0.86)
		var xb := maxf(s * 2.2, s * 0.86)
		p.bx("wood" if v % 2 == 0 else "brzb", xa, 0.0, 0.0, xb, 0.92, 0.14, 0.02, "nb")
		p.bx("brz", xa, 0.92, 0.0, xb, 1.0, 0.20, 0.01, "n")
		for x: float in [xa, xb - 0.05]:
			p.bx("brz", x, 1.0, 0.0, x + 0.05, 3.7, 0.13, 0.008, "n")
		p.bx("brz", minf(s * 2.19, s * 2.36), 0.0, -0.12, maxf(s * 2.19, s * 2.36), 3.72, 0.09, 0.0, "tb")      # (between the front and the stone there is no slit to look into)
		p.bx("brz", minf(s * 0.776, s * 0.87), 0.0, -0.12, maxf(s * 0.776, s * 0.87), 3.72, 0.11, 0.0, "tb")
		p.push(Transform3D(Basis.IDENTITY, Vector3((xa + xb) * 0.5, 1.0, 0.0)))
		Forum.window(p, v, s)
		p.pop()
	p.bx("brz", -2.25, 3.7, 0.0, 2.25, 3.84, 0.2, 0.01, "n")
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.78, 0, 0.07)))
	Parts.leaf(p, 0.775, 3.4, "brz" if v % 3 != 1 else "verd")
	p.pop()
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.78, 0, 0.07)))
	Parts.leaf(p, 0.775, 3.4, "brz" if v % 3 != 1 else "verd", true)
	p.pop()
	p.bx("brz", -0.82, 3.4, 0.0, 0.82, 3.7, 0.16, 0.01, "n")
	# the sign, and a stepped hood over all of it
	p.bx("brzb", -1.5, 4.05, 0.0, 1.5, 5.15, 0.10, 0.015, "n")
	p.panel("sign%d" % v, Vector3(-1.38, 4.15, 0.106), Vector3(1.38, 4.15, 0.106), Vector3(1.38, 5.05, 0.106), Vector3(-1.38, 5.05, 0.106), Vector3.BACK)
	for j in 3:
		p.bx("cream", -2.35 + 0.3 * j, 5.5 + 0.34 * j, 0.0, 2.35 - 0.3 * j, 5.84 + 0.34 * j, 0.16 + 0.1 * j, 0.02, "n")
		p.bx("gilt.t", -2.354 + 0.3 * j, 5.494 + 0.34 * j, 0.05, 2.354 - 0.3 * j, 5.532 + 0.34 * j, 0.172 + 0.1 * j, 0.0, "n")      # (white steps on a white wall were six loose chips: their ends)
	p.sol_box(-2.4, 0.0, 0.0, 2.4, 3.8, 0.2)
	if v % 2 == 0 and bench:       # (the provisioner has his sacks there)
		p.bx("blk", 1.0, 0.40, 0.55, 2.3, 0.48, 0.95, 0.015)
		for x: float in [1.2, 2.1]:
			p.bx("ash", x - 0.08, 0.0, 0.6, x + 0.08, 0.40, 0.9, 0.01, "tb")
		p.sol_box(1.0, 0.0, 0.55, 2.3, 0.48, 0.95)
	return nm


# ------------------------------------------------------------------ the square
static func _hole() -> PackedVector2Array:
	return Plan.ngon(6, 1.84, rad_to_deg(LIFT_A) + 30.0, Vector2(cos(LIFT_A), sin(LIFT_A)) * LIFT_R)


## a landing of the cage: two posts beside its gate, as near as they can stand, and on one of them the lever that calls it. (On the walks there were two
## bollards, a stride before the gate, and nothing beside it: eighteen centimetres of air to each hand, two hundred metres deep; and "Call the lift" had
## nothing to pull)
static func _landing(k: Kit, y: float, side: float, key: String) -> void:
	k.push(Kit.radial(LIFT_A, y, LIFT_R))
	var x := _gate_x(side)
	for s: float in [-1.0, 1.0]:
		k.sb(key, x - 0.10, 0.0, minf(s * 0.76, s * 1.00), x + 0.10, 1.16, maxf(s * 0.76, s * 1.00), 0.012, "b")
		k.bx("brass", x - 0.12, 1.16, minf(s * 0.74, s * 1.02), x + 0.12, 1.20, maxf(s * 0.74, s * 1.02), 0.01, "")
	var f := x + side * 0.10
	k.bx("brass", minf(f, f + side * 0.012), 0.74, 0.82, maxf(f, f + side * 0.012), 1.06, 0.94, 0.003, "")
	k.tube("brass", PackedVector3Array([Vector3(f, 0.90, 0.88), Vector3(f + side * 0.10, 0.99, 0.88)]), 0.011, 6)
	k.ball("obs", Vector3(f + side * 0.108, 0.997, 0.88), 0.030, 10)
	k.pop()


static func _gate_x(side: float) -> float:
	return 1.50 if side > 0.0 else -1.66


## where the cage comes through a floor: a bronze rail round the hole, open where the gate is, and a sill to step over
static func _shaft(k: Kit, y: float) -> void:
	k.push(Kit.radial(LIFT_A, y, LIFT_R))
	var hx := Plan.ngon(6, 1.94, 30.0)
	for j in 6:
		var a := hx[j]
		var b := hx[(j + 1) % 6]
		var m := (a + b) * 0.5
		if m.x < -1.0 and absf(m.y) < 0.2:
			continue
		if y < FY:      # (the farms' is in the corner of two walls: it runs into them, and there is none behind the cage)
			if m.x > 1.0 and absf(m.y) < 0.2:
				continue
			if m.x > 0.2:
				if a.x > b.x:
					a = b.lerp(a, 0.63)
				else:
					b = a.lerp(b, 0.63)
		Parts.rails(k, a, b, 0.0, 1.94)
	k.bx("brz", -1.62, -0.16, -0.92, -1.385, 0.004, 0.92, 0.0, "b")
	k.pop()
	_landing(k, y, -1.0, "brz")


static func _deck(k: Kit, z: Node3D) -> void:
	var o := Plan.hexagon(28.0)
	var e := Plan.hexagon(EYE)
	var hole := _hole()
	k.prism("ash", hole, FY - 1.2, FY - 0.004, {"in": true, "top": false})      # (the floor's own thickness round the lift: from the walk below one looks up into it)
	for j in 6:
		var q := PackedVector2Array([o[j], o[(j + 1) % 6], e[(j + 1) % 6], e[j]])
		for r: PackedVector2Array in Geometry2D.clip_polygons(q, hole):
			k.flat("f.pale", r, FY)      # (one floor, and in it one green line: sn_forum.gd, way)
			k.flat("ash", r, FY - 1.2, false)
			k.sol_floor(r, FY, 1.2)
		# the eye's edge: a stepped fascia, a kerb, bronze rail
		var c2 := Vector2.ZERO
		k.sweep("ash", PackedVector2Array([e[j], e[(j + 1) % 6]]), PackedVector2Array([Vector2(-0.8, -1.2), Vector2(0, -1.2), Vector2(0, -1.2), Vector2(0, -0.7), Vector2(0.14, -0.7), Vector2(0.14, -0.1), Vector2(0.22, -0.1), Vector2(0.22, 0.10), Vector2(-0.3, 0.10), Vector2(-0.3, 0.0)]), FY, {"at": c2})
	for j in 6:      # beams under it, from the wall to the eye
		var a := deg_to_rad(FACES[j])
		k.push(Kit.facing_in(a, FY, 0.0))
		for x: float in [-9.0, -3.0, 3.0, 9.0]:
			var zi := -maxf(13.2, EYE * 0.866 + 0.3)
			if absf(x) > 7.6:
				zi = -(absf(x) * 1.7320508 + 0.4)
			k.bx("ash", x - 0.35, -2.1, -AP, x + 0.35, -1.2, zi, 0.0, "t")
			for q: Array in [[-2.1, -2.8, 3.0], [-2.8, -3.6, 2.1], [-3.6, -4.5, 1.2]]:      # (and what carries the beam: three stones out of the wall, each a stride farther than the one under it)
				k.bx("ash", x - 0.45, q[1], -AP, x + 0.45, q[0], -AP + float(q[2]), 0.0, "tn")
		k.pop()
	# three bridges to a platform in the light; where there is none the rail runs on
	var gaps := [1, 3, 5]
	for j in 6:
		var a := deg_to_rad(FACES[j])
		k.push(Kit.facing_in(a, FY, 0.0))
		var ae := EYE * 0.8660254
		var ap := PLT * 0.8660254
		if j in gaps:
			for s: float in [-1.0, 1.0]:
				Parts.rails(k, Vector2(s * 7.3, -ae - 0.12), Vector2(s * 1.7, -ae - 0.12), 0.10, 1.9)
				Parts.rails(k, Vector2(s * 1.62, -ae - 0.1), Vector2(s * 1.62, -ap + 0.1), 0.0, 1.75)
			k.quad("f.trav", Vector3(-1.75, 0.0, -ae), Vector3(1.75, 0.0, -ae), Vector3(1.75, 0.0, -ap), Vector3(-1.75, 0.0, -ap), Vector3.UP)
			for x: float in [-1.32, 1.32]:      # (they run on over the platform's edge into its own band)
				k.quad("blk", Vector3(x - 0.10, 0.004, -ae), Vector3(x + 0.10, 0.004, -ae), Vector3(x + 0.10, 0.004, -INLAY[0] * 0.8660254), Vector3(x - 0.10, 0.004, -INLAY[0] * 0.8660254), Vector3.UP)
			k.bx("ash", -1.75, -0.5, -ae, 1.75, 0.0, -ap, 0.0, "tns")
			k.bx("brz", -1.78, -0.32, -ae, 1.78, -0.16, -ap, 0.0, "tbns")
			for q in 4:      # the arch that carries it
				k.bx("ash", -1.2, -0.5 - 0.32 * (4 - q), -ae + 0.0, 1.2, -0.5 - 0.32 * (3 - q), -ae + 0.9 * (q + 1), 0.0, "tn")
				k.bx("ash", -1.2, -0.5 - 0.32 * (4 - q), -ap - 0.9 * (q + 1), 1.2, -0.5 - 0.32 * (3 - q), -ap, 0.0, "ts")
			k.sol_box(-1.75, -0.6, -ae - 0.4, 1.75, 0.0, -ap + 0.4)
		else:
			Parts.rails(k, Vector2(-7.3, -ae - 0.12), Vector2(7.3, -ae - 0.12), 0.10, 1.9)
		k.pop()
	# the platform: a kerb to sit on round a pool, the hours turning in the middle of it
	var pl := Plan.hexagon(PLT)
	k.flat("f.trav", pl, FY)
	# two bands of black and a thread of brass, for whoever looks down on it from the storeys. The noon falls here, and pale stone under it keeps neither
	# joint nor edge; black does
	k.band("blk", Plan.hexagon(INLAY[0]), Plan.hexagon(INLAY[1]), FY + 0.004)
	k.band("brass", Plan.hexagon(6.10), Plan.hexagon(6.04), FY + 0.004)
	k.band("blk", Plan.hexagon(5.26), Plan.hexagon(5.04), FY + 0.004)
	k.prism("ash", pl, FY - 1.0, FY, {"top": false, "bot": true})
	k.prism("brz", Plan.hexagon(PLT + 0.06), FY - 0.42, FY - 0.24, {"bot": true})
	for j in 4:
		k.taper("ash", Plan.hexagon(PLT - 0.9 * (j + 1)), FY - 1.0 - 0.55 * (j + 1), Plan.hexagon(PLT - 0.9 * j), FY - 1.0 - 0.55 * j, {"bot": true, "top": false})
	k.sol_floor(pl, FY, 1.0)
	for j in [0, 2, 4]:
		var a := deg_to_rad(FACES[j])
		k.push(Kit.facing_in(a, FY, 0.0))
		Parts.rails(k, Vector2(-3.3, -PLT * 0.866 + 0.12), Vector2(3.3, -PLT * 0.866 + 0.12), 0.0, 1.65)
		k.pop()
	for j: int in gaps:
		k.push(Kit.facing_in(deg_to_rad(FACES[j]), FY, 0.0))
		for s: float in [-1.0, 1.0]:
			Parts.rails(k, Vector2(s * 1.66, -PLT * 0.866 + 0.12), Vector2(s * 3.3, -PLT * 0.866 + 0.12), 0.0, 1.64)
		k.pop()
	_shaft(k, FY)
	for j in 6:
		var a := deg_to_rad(FACES[j])
		k.push(Kit.facing_in(a, FY, 0.0))
		k.sb("cal", -2.42, 0.0, -4.19, 2.42, 0.46, -3.62, 0.03, "b")
		k.pop()
	k.flat("lens", Plan.hexagon(4.2), FY + 0.30)
	var g := RandomNumberGenerator.new()
	g.seed = 31
	for j in 16:      # lotus on the pool
		var a := TAU * j / 16.0 + g.randf_range(-0.15, 0.15)
		var r := g.randf_range(2.3, 3.4)
		var c := Vector3(cos(a) * r, FY + 0.315 + 0.002 * j, sin(a) * r)
		var s := g.randf_range(0.26, 0.40)
		var th := g.randf() * TAU
		var u := Vector3(cos(th), 0, sin(th)) * s
		var v := Vector3(-sin(th), 0, cos(th)) * s
		k.panel("l.lotus", c - u - v, c + u - v, c + u + v, c - u + v, Vector3.UP)
	# trees at the corners, but not the lift's; low tubs at the middles; benches, tables for the stones game
	for j in 6:
		var th := TAU * j / 6.0
		if absf(angle_difference(th, LIFT_A)) < 0.1:
			continue
		var c := Vector3(cos(th) * 22.2, FY, sin(th) * 22.2)
		k.put(k.stands(Parts.tub(k, 1.7, 0.64, "cal", true)), k.at(c, 0.0))
		k.put(k.stands(Parts.tree(k, "l.ginkgo", 8.4, 3.0, j, 0.62)), k.at(c + Vector3(0, 0.5, 0), 1.1 * j))
		for q in 5:
			var a := TAU * q / 5.0 + j
			k.put(Parts.clump(k, "l.fern", 0.9, 0.7, 9, q % 3), k.at(c + Vector3(cos(a) * 0.95, 0.52, sin(a) * 0.95), a))
	for j in 6:
		var a := deg_to_rad(FACES[j])
		var f := Kit.facing_in(a, FY, 16.2)
		if j in gaps:
			for s: float in [-1.0, 1.0]:
				k.put(k.stands(Parts.lamp(k, "g.warm", 3.1)), f * Transform3D(Basis.IDENTITY, Vector3(s * 2.5, 0, 1.6)))
				k.put(k.stands(Parts.tub(k, 0.85, 0.6, "cal")), f * Transform3D(Basis.IDENTITY, Vector3(s * 5.4, 0, 1.2)))
				for q in 3:
					k.put(k.stands(Parts.clump(k, "l.willow", 0.8, 0.95, 8, q)), f * Transform3D(Basis(Vector3.UP, q * 2.0), Vector3(s * 5.4 + 0.25 * cos(q * 2.1), 0.5, 1.2 + 0.25 * sin(q * 2.1))))
			continue
		for s: float in [-1.0, 1.0]:
			k.put(k.stands(Parts.bench(k, 2.4, "blk", "cal")), f * Transform3D(Basis.IDENTITY, Vector3(s * 4.0, 0, 1.6)))
		if j == 4:
			_kiosk(k, z, f * Transform3D(Basis.IDENTITY, Vector3(0.0, 0, -4.2)))
			continue
		for q in 3:
			_game(k, Kit.facing_in(a, FY, 19.4 + 0.5 * (q % 2)) * Transform3D(Basis(Vector3.UP, 0.3 * (q - 1)), Vector3(-5.0 + 5.0 * q, 0, 0)))
	# vines down the hole
	for j in 6:
		var a := deg_to_rad(FACES[j])
		for q in 10:
			var x := -6.6 + 1.46 * q
			if j in gaps and absf(x) < 2.4:
				continue
			k.put(Parts.vine(k, 1.7, 3 + (q * 5 + j) % 3, q % 3), Kit.facing_in(a, FY - 0.05, EYE * 0.866 - 0.24) * Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
	# banners on the five piers, over the crowd's heads
	for i in 6:
		var th := TAU * i / 6.0
		if absf(angle_difference(th, LIFT_A)) < 0.1:
			continue
		k.push(Kit.facing_in(th, 163.0, 26.78))
		k.tube("brass", PackedVector3Array([Vector3(-1.5, 0.05, 0.0), Vector3(1.5, 0.05, 0.0)]), 0.045, 8, true)
		Parts.banner(k, 2.4, 9.0)
		k.pop()


## a table for the stones game: a board of pale and black, four stools
static func _game(k: Kit, t: Transform3D) -> void:
	if not k.has_part("game"):
		var p := k.part("game", 60.0)
		p.prism("blk", Kit.cruci(0.42, 0.42, 2, 0.08), 0.0, 0.10)
		p.prism("cal", Kit.cruci(0.20, 0.20, 2, 0.05), 0.10, 0.64, {"top": false})
		p.bx("blk", -0.50, 0.64, -0.50, 0.50, 0.71, 0.50, 0.012)
		for i in 8:
			for j in 8:
				if (i + j) % 2 == 0:
					p.quad("cal", Vector3(-0.4 + 0.1 * i, 0.7125, -0.4 + 0.1 * j), Vector3(-0.3 + 0.1 * i, 0.7125, -0.4 + 0.1 * j), Vector3(-0.3 + 0.1 * i, 0.7125, -0.3 + 0.1 * j), Vector3(-0.4 + 0.1 * i, 0.7125, -0.3 + 0.1 * j), Vector3.UP)
		for q: Array in [[0, 1, "brass"], [2, 1, "brass"], [3, 3, "brass"], [5, 2, "neph"], [4, 5, "neph"], [6, 6, "neph"], [1, 4, "brass"], [5, 6, "neph"]]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(-0.35 + 0.1 * int(q[0]), 0.7125, -0.35 + 0.1 * int(q[1]))))
			p.prism(q[2], Parts._hex(0.034), 0.0, 0.03)
			p.prism(q[2], Parts._hex(0.018), 0.03, 0.075)
			p.pop()
		for j in 4:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * j), Vector3.ZERO))
			p.prism("cal", Kit.cruci(0.20, 0.20, 2, 0.04, Vector2(0, 0.98)), 0.0, 0.40)
			p.prism("velv", Kit.cruci(0.19, 0.19, 2, 0.04, Vector2(0, 0.98)), 0.40, 0.46)
			p.sol_box(-0.2, 0.0, 0.78, 0.2, 0.46, 1.18)
			p.pop()
		p.sol_box(-0.5, 0.0, -0.5, 0.5, 0.72, 0.5)
	k.put(k.stands("game"), t)


## the tea kiosk: four bronze posts, a stepped roof, a counter round three sides, the brazier, jars
static func _kiosk(k: Kit, z: Node3D, t: Transform3D) -> void:
	var p := k.part("kiosk", 0.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.pier("brz", Vector2(sx * 1.7, sz * 1.3), 0.0, 2.75, 0.09, 0.09, 2, 0.025, {"base": 2, "bs": 0.04, "bh": 0.1, "head": 2, "hs": 0.05, "hh": 0.08})
	for j in 5:
		var gx := 2.35 - 0.42 * j
		var gz := 1.95 - 0.36 * j
		p.bx("verd" if j % 2 == 0 else "brz", -gx, 2.75 + 0.20 * j, -gz, gx, 2.95 + 0.20 * j, gz, 0.02, "")
	p.bx("gilt", -0.12, 3.75, -0.12, 0.12, 4.15, 0.12, 0.02, "b")
	p.sb("wood", -1.7, 0.0, 0.95, 1.7, 0.98, 1.30, 0.015, "b")
	p.sb("wood", -1.7, 0.0, -1.3, -1.35, 0.98, 0.95, 0.015, "b")
	p.sb("wood", 1.35, 0.0, -1.3, 1.7, 0.98, 0.95, 0.015, "b")
	p.bx("blk", -1.78, 0.98, 0.88, 1.78, 1.04, 1.40, 0.012)
	p.bx("blk", -1.78, 0.98, -1.3, -1.28, 1.04, 0.88, 0.012)
	p.bx("blk", 1.28, 0.98, -1.3, 1.78, 1.04, 0.88, 0.012)
	var g := RandomNumberGenerator.new()
	g.seed = 8
	for j in 11:
		p.push(Transform3D(Basis.IDENTITY, Vector3(-1.5 + 0.3 * j, 1.04, 1.16 + g.randf_range(-0.1, 0.1))))
		if j % 3 == 0:
			p.lathe("cel", PackedVector2Array([Vector2(0.05, 0.0), Vector2(0.11, 0.06), Vector2(0.12, 0.16), Vector2(0.07, 0.24), Vector2(0.05, 0.27), Vector2(0.08, 0.28), Vector2(0.0, 0.33)]), 14)
		else:
			p.lathe("cel" if j % 2 == 0 else "cal", PackedVector2Array([Vector2(0.025, 0.0), Vector2(0.03, 0.02), Vector2(0.055, 0.07), Vector2(0.05, 0.07), Vector2(0.0, 0.02)]), 12)
		p.pop()
	k.put(k.stands("kiosk"), t)
	z.call("prop", "et_common_tea_brazier", t * Vector3(-0.62, 0, -0.35), 0.0)
	z.call("use", t * Vector3(0, 1.2, 1.5), "Take a bowl of tea", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "Tea", "Grown sixty metres below this floor, and smoked over larch. Nobody asks for money. I looked about for somebody to ask, and then for a box to put it in, and then I drank it rather quickly, as one drinks something one has taken.", 6.0)
		return true, {"sub": "The kettle is hot", "reach": 2.6})
	z.call("omni", t * Vector3(0, 2.4, 0.2), Color(1.0, 0.78, 0.5), 0.9, 5.0, {"att": 1.2, "fog": 0.3, "far": 60.0})


# ------------------------------------------------------------------ the farms, sixty metres under it
static func _farm(k: Kit) -> void:
	var o := Plan.hexagon(28.0)
	# the lift ends here, in a shallow pit with a rail round it. (Its gate stood by itself on the open floor, anybody could walk in under the cage, and the
	# cage's floor came down exactly onto this one)
	var hole := _hole()
	for j in 6:
		for r: PackedVector2Array in Geometry2D.clip_polygons(PackedVector2Array([Vector2.ZERO, o[j], o[(j + 1) % 6]]), hole):
			k.flat("f.flag", r, 75.0)
	k.prism("ash", hole, 74.70, 74.996, {"in": true, "top": false})
	k.flat("ashd", hole, 74.70)
	_shaft(k, 75.0)
	k.sol_floor(o, 75.0, 1.0)
	for i in 6:
		k.push(Kit.facing_in(deg_to_rad(FACES[i]), 75.0, AP))
		k.sol_box(-14.5, 0.0, -1.0, 14.5, 5.0, 0.05)
		k.sb("ashd", -13.9, 0.0, 0.0, 13.9, 1.0, 0.25, 0.0, "nb")
		k.pop()
	var crop := ["l.greens", "l.tea", "l.grain", "l.greens", "l.fern"]
	for i in 6:
		var a := deg_to_rad(FACES[i])
		for q in 4:
			var ap := 8.6 + 3.7 * q
			var hw := ap * 0.57735 - 1.1
			if q == 3 and (i == 3 or i == 4):      # (two beds stop short of the corner where the lift comes down)
				hw -= 2.4
			k.push(Kit.facing_in(a, 75.0, ap))
			k.sb("ash", -hw, 0.0, -0.75, hw, 0.62, 0.75, 0.03, "b")
			k.bx("brz", -hw - 0.012, 0.40, -0.762, hw + 0.012, 0.46, 0.762, 0.0, "b")
			k.quad("soil", Vector3(-hw + 0.12, 0.625, -0.63), Vector3(hw - 0.12, 0.625, -0.63), Vector3(hw - 0.12, 0.625, 0.63), Vector3(-hw + 0.12, 0.625, 0.63), Vector3.UP)
			# the lamp over the bed: a long bronze trough on two hangers, its light well up inside, blades across it: one sees the beds lit and
			# not the lamps
			k.bx("brz", -hw, 3.62, -0.20, hw, 3.72, 0.20)
			for s: float in [-1.0, 1.0]:
				k.bx("brz", -hw, 3.40, minf(s * 0.185, s * 0.20), hw, 3.62, maxf(s * 0.185, s * 0.20), 0.0, "tn" if s > 0.0 else "ts")
				k.quad("g.baf", Vector3(-hw + 0.012, 3.402, s * 0.184), Vector3(hw - 0.012, 3.402, s * 0.184), Vector3(hw - 0.012, 3.62, s * 0.184), Vector3(-hw + 0.012, 3.62, s * 0.184), Vector3(0, 0, -s))
				k.bx("brz", minf(s * (hw - 0.015), s * hw), 3.40, -0.185, maxf(s * (hw - 0.015), s * hw), 3.62, 0.185, 0.0, "t")
			k.quad("g.farm", Vector3(-hw + 0.05, 3.615, -0.15), Vector3(hw - 0.05, 3.615, -0.15), Vector3(hw - 0.05, 3.615, 0.15), Vector3(-hw + 0.05, 3.615, 0.15), Vector3.DOWN)
			var nb := int(hw * 2.0 / 0.30)
			for j in range(1, nb):
				k.bx("g.baf", -hw + hw * 2.0 * j / nb - 0.004, 3.43, -0.184, -hw + hw * 2.0 * j / nb + 0.004, 3.60, 0.184, 0.0, "tns")
			for s: float in [-1.0, 1.0]:
				k.bx("brz", s * hw * 0.8 - 0.02, 0.6, -0.72, s * hw * 0.8 + 0.02, 3.70, -0.68, 0.0, "b")
				k.bx("brz", s * hw * 0.8 - 0.02, 3.62, -0.68, s * hw * 0.8 + 0.02, 3.66, -0.20, 0.0, "")
			k.pop()
			var c: String = crop[(i + q * 2) % 5]
			var n := int(hw * 2.0 / 0.62)
			for j in n:
				for zz: float in [-0.3, 0.3]:
					k.put(Parts.clump(k, c, 0.72, 0.85 if c == "l.grain" else 0.6, 7, (j + q) % 3), Kit.facing_in(a, 75.60, ap) * Transform3D(Basis(Vector3.UP, j * 2.3 + zz), Vector3(-hw + 0.45 + 0.62 * j, 0, zz)))
	# the pool the light falls to at last
	k.prism("bas", Plan.hexagon(5.6), 75.0, 75.45, {"top": false})
	k.band("bas", Plan.hexagon(5.6), Plan.hexagon(5.0), 75.45)
	k.prism("bas", Plan.hexagon(5.0), 75.0, 75.45, {"top": false, "in": true})
	k.flat("lens", Plan.hexagon(5.0), 75.3)
	k.sol_hull(PackedVector3Array(Array(Plan.hexagon(5.6)).map(func(v: Vector2) -> Vector3: return Vector3(v.x, 75.0, v.y)) + Array(Plan.hexagon(5.6)).map(func(v: Vector2) -> Vector3: return Vector3(v.x, 76.1, v.y))))


# ------------------------------------------------------------------ the galleries one walks
## which openings the back wall has: stop height -> face -> [{s (from the wall's left end), w, h}]
static func doors_at(y: float, i: int) -> Array:
	if y == 105.0 and i == 5:
		return [{"s": 15.73, "w": 3.0, "y": y, "h": 3.4}]
	if y == 255.0 and i == 4:
		return [{"s": 15.73, "w": 12.0, "y": y, "h": 4.9, "nosill": true}]
	if y == 285.0 and i == 3:
		return [{"s": 15.73, "w": 5.0, "y": y, "h": 4.3}]
	if y == 315.0 and i == 3:
		return [{"s": 4.4, "w": 2.2, "y": y, "h": 3.0}]
	return []


## a door on a walk that is shut and stays so: two leaves, worked on the one side anybody sees
static func _shut(k: Kit, key: String) -> String:
	var nm := "shut_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		for s: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.948, 0, 0)))
			Parts.leaf(p, 0.945, 3.385, key, s > 0.0, 1, 1)
			p.pop()
		k.shadeless(nm)
	return nm


# ------------------------------------------------------------------ the Balconies
## the outline of the bay that is pushed out, x along the side, y out over the square; drawn in by d. Its corners are cut at sixty degrees, as
## everything is here, and its back stays in the wall
static func _bay(d := 0.0, back := 0.20) -> PackedVector2Array:
	var e := 2.20 - d
	var f := 2.24 - d
	var c := 2.5253 - d      # (how far the cut is from the middle of the wall)
	var ze := (c - 0.8660254 * e) / 0.5
	var xf := (c - 0.5 * f) / 0.8660254
	return PackedVector2Array([Vector2(-e, back), Vector2(e, back), Vector2(e, ze), Vector2(xf, f), Vector2(-xf, f), Vector2(-e, ze)])


## A BALCONY (third draft). The storey one looks down from had a rail and a lattice, and the first thing one saw of the square was those two; and
## nobody could have stood there, because the lift did not stop. So it stops, and on each side of the well one bay is pushed out by two metres:
## glass instead of the lattice, one rail five centimetres thick, and nothing else between a visitor and the whole of the Forum. It rests on the
## columns' line, on three stones to each side, as the gardens above it do
static func _balcony(k: Kit) -> String:
	if k.has_part("balcony"):
		return "balcony"
	var p := k.part("balcony", 0.0)
	p.flat("f.pale", _bay(), 0.0)
	p.prism("cream", _bay(), -0.16, 0.0, {"top": false, "bot": true})
	p.prism("brz", _bay(0.05), -0.19, -0.16, {"top": false})
	p.prism("cream", _bay(0.09), -0.40, -0.19, {"top": false, "bot": true})
	p.prism("cream", _bay(0.66), -0.58, -0.40, {"top": false, "bot": true})
	p.sol_floor(_bay(), 0.0, 0.5)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[-0.40, -0.74, 1.10], [-0.74, -1.10, 0.72], [-1.10, -1.50, 0.38]]:
			p.bx("cream", s * 2.0 - 0.165, q[1], 0.0, s * 2.0 + 0.165, q[0], q[2], 0.0, "tn")
	# its lamp is under it: what lies below has the light, and what stands on it is not dazzled
	var hex := func(r: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for v: Vector2 in Plan.hexagon(r):
			o.append(v + Vector2(0.0, 0.92))
		return o
	p.prism("brz", hex.call(0.36), -0.63, -0.58, {"top": false})
	p.band("brz", hex.call(0.36), hex.call(0.28), -0.63, false)
	p.flat("g.lantern", hex.call(0.285), -0.615, false)
	# glass on a shoe of bronze; four thin posts where the panes turn; the rail
	var g := _bay(0.07, 0.0)
	var way: Array[Vector2] = [g[1], g[2], g[3], g[4], g[5], g[0]]
	var rail := PackedVector3Array()
	for j in 6:
		var c := way[j]
		rail.append(Vector3(c.x, 1.05, c.y))
		if j in [1, 2, 3, 4]:
			p.tube("brz", PackedVector3Array([Vector3(c.x, 0.0, c.y), Vector3(c.x, 1.03, c.y)]), 0.011, 6)
		if j == 5:
			continue
		var n := way[j + 1]
		var m := (c + n) * 0.5
		var h := c.distance_to(n) * 0.5
		var d := (n - c).normalized()
		p.push(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(m.x, 0, m.y)))
		p.bx("brz", -h, 0.0, -0.026, h, 0.075, 0.026, 0.0, "bwe")
		p.quad("glass", Vector3(-h, 0.075, 0), Vector3(h, 0.075, 0), Vector3(h, 1.03, 0), Vector3(-h, 1.03, 0), Vector3.BACK)
		p.sol_box(-h - 0.02, 0.0, -0.045, h + 0.02, 1.1, 0.045)
		p.pop()
	p.tube("brass.r", rail, 0.025, 10, true)
	# and what people come out here for: a stand, the forms on it, and a few folded already
	p.push(Transform3D(Basis(Vector3.UP, 0.62), Vector3(-1.56, 0, 0.86)))
	p.prism("brz", Parts._hex(0.17), 0.0, 0.035)
	p.prism("brz", Parts._hex(0.12), 0.035, 0.06)
	p.tube("brz", PackedVector3Array([Vector3(0, 0.06, 0), Vector3(0, 0.90, 0)]), 0.020, 8)
	p.bx("brz", -0.22, 0.90, -0.16, 0.22, 0.915, 0.16, 0.0, "")
	for q: Array in [[-0.22, -0.16, 0.22, -0.145], [-0.22, 0.145, 0.22, 0.16], [-0.22, -0.145, -0.205, 0.145], [0.205, -0.145, 0.22, 0.145]]:
		p.bx("brass", q[0], 0.915, q[1], q[2], 0.955, q[3], 0.0, "b")
	for j in 5:
		p.push(Transform3D(Basis(Vector3.UP, 0.05 * (j % 3 - 1)), Vector3(-0.085 + 0.004 * j, 0.9152 + 0.0016 * j, 0.01)))
		p.bx("parch", -0.095, 0.0, -0.125, 0.095, 0.0015, 0.125, 0.0, "b")
		p.pop()
	for q: Array in [[0.12, 0.952, -0.05, 0.4], [0.10, 0.952, 0.09, 2.5]]:
		p.push(Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2])))
		Parts.bird(p, "bird.w")
		p.pop()
	p.sol_cyl(Vector3.ZERO, 0.15, 1.0)
	p.pop()
	return "balcony"


## the parapet of the storeys round it, to stand behind: x0..x1 at the height y, on a side's own axes
static func _parapet(k: Kit, x0: float, x1: float, y: float, trim: String) -> void:
	for z: float in [0.050, 0.098]:
		k.quad("gr." + trim, Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y + 0.94, z), Vector3(x0, y + 0.94, z), Vector3.BACK)
	k.bx(trim, x0, y, 0.03, x1, y + 0.055, 0.12, 0.0, "b")
	k.bx(trim, x0, y + 0.94, 0.04, x1, y + 0.96, 0.11, 0.0, "")
	k.bx(trim, x0, y + 1.02, 0.0, x1, y + 1.05, 0.15, 0.0, "")
	k.sol_box(x0, y, 0.0, x1, y + 1.1, 0.15)


## the windows of the storey people live on: one to a bay, where no door is, paper behind bronze, and a bench under every other one
static func _screens(k: Kit, y: float, zb: float, xb: float, doors: Array, trim: String) -> Array:
	var out: Array = []
	for j in 7:
		var c := -12.0 + 4.0 * j
		if doors.any(func(x: float) -> bool: return absf(x - c) < 1.95):
			continue
		var op := {"s": c, "w": 1.9, "y": y + 0.62, "h": 2.7, "head": "step", "n": 3, "rise": 0.78, "even": true}
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zb - 0.215)))
		Parts.tracery(k, trim, op, 3, 0.54, 0.032, 0.05)
		k.pop()
		if j % 2 == 0 and absf(c) < 11.0 or j == 3:
			k.put(Parts.bench(k, 2.2, "cal", "cream"), Transform3D(Basis.IDENTITY, Vector3(c, y, zb + 0.33)))
		var w := op.duplicate()
		w.merge({"s": xb + c, "fill": "scr", "fill_d": 0.27, "metres": true, "shut": true}, true)
		out.append(w)
	return out


## PAPER BIRDS (*proposed*). On this floor they have stopped queueing: they fold the form, and let it go over the square. Each is a glider: it
## turns once round the well while it sinks fifteen metres, in and out of the noon light, and comes down on the pool round the clock, where it
## stays until it is needed again. A visitor lets one go himself; otherwise somebody does, now and then, from another side
const FORMS := ["“Could the lamp outside ward six be mended.”", "“My name is spelt wrong in the Register. I have begun to answer to it.”",
	"“Nothing is the matter. I wanted somebody to read this.”", "“This is my ninth. I handed in the others.”"]
static func _birds(z: Node3D) -> void:
	var host: Node = z.get("host")
	var g := RandomNumberGenerator.new()
	g.seed = 1912
	var fly: Array = []
	for j in 6:
		var q := Kit.new()
		q.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), Vector3.ZERO))
		Parts.bird(q, "bird.w")
		q.pop()
		var n: Node3D = z.call("mover", "Flier%d" % j, q, Transform3D(Basis.IDENTITY, Vector3(0, FY - 30.0, 0)))
		n.visible = false
		fly.append({"n": n, "t": -1.0, "went": -1.0e9 + j})
	var st := {"next": 9.0, "form": 0, "t": 0.0}
	var step := func(b: Dictionary, dt: float) -> void:
		var n: Node3D = b["n"]
		b["t"] = float(b["t"]) + dt
		var f: float = float(b["t"]) / float(b["T"])
		if f >= 1.0:      # on the water: it turns with whatever turns there
			n.transform = Transform3D(Basis(Vector3.UP, float(b["yaw"]) + 0.05 * (float(b["t"]) - float(b["T"]))).scaled(Vector3.ONE), Vector3(cos(b["a"]) * float(b["r1"]), FY + 0.335, sin(b["a"]) * float(b["r1"])))
			return
		var sink: float = (float(b["r0"]) - float(b["r1"])) / float(b["T"])
		var r: float = float(b["r0"]) - sink * float(b["t"])
		var along := sqrt(maxf(0.04, 2.1 * 2.1 - sink * sink))
		b["a"] = float(b["a"]) + float(b["way"]) * along / maxf(r, 2.2) * dt
		var a: float = b["a"]
		var bob := 0.24 * sin(float(b["t"]) * 1.15 + float(b["ph"])) * smoothstep(0.0, 0.08, f) * smoothstep(1.0, 0.86, f)
		var y: float = lerpf(b["y0"], FY + 0.335, f) + bob
		var dir := Vector3(-sin(a), 0, cos(a)) * float(b["way"]) * along - Vector3(cos(a), 0, sin(a)) * sink
		dir.y = (FY + 0.335 - float(b["y0"])) / float(b["T"]) * 0.5 + bob * 0.9
		b["yaw"] = atan2(-dir.x, -dir.z)
		var roll: float = float(b["way"]) * -0.30 + 0.22 * sin(float(b["t"]) * 1.9 + float(b["ph"]) * 2.0)
		n.transform = Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP) * Basis(Vector3.BACK, roll), Vector3(cos(a) * r, y, sin(a) * r))
	var go := func(i: int, dx := 0.0) -> Dictionary:
		var b: Dictionary = fly[0]
		for q: Dictionary in fly:
			if float(q["went"]) < float(b["went"]):
				b = q
		var from := Kit.facing_in(deg_to_rad(FACES[i]), BALC + 1.42, AP - 2.42) * Vector3(dx, 0, 0)
		b.merge({"t": 0.0, "T": g.randf_range(25.0, 30.0), "went": st["t"], "r0": Vector2(from.x, from.z).length(), "r1": g.randf_range(2.15, 3.1), "a": atan2(from.z, from.x), "y0": from.y,
			"way": 1.0 if g.randf() < 0.5 else -1.0, "ph": g.randf() * TAU, "yaw": 0.0}, true)
		(b["n"] as Node3D).visible = true
		step.call(b, 0.0)
		return b
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		for b: Dictionary in fly:
			if float(b["t"]) >= 0.0:
				step.call(b, dt)
		var e: Vector3 = z.to_local(host.call("eye_feet"))
		if e.y < FY - 6.0 or e.y > BALC + 30.0:
			return      # (nobody is there to see it)
		st["next"] = float(st["next"]) - dt
		if float(st["next"]) <= 0.0:
			st["next"] = g.randf_range(19.0, 38.0)
			var i := g.randi() % 6
			if e.y > BALC - 3.0 and Kit.facing_in(deg_to_rad(FACES[i]), BALC, AP - 1.5).origin.distance_to(e) < 9.0:
				i = (i + 3) % 6      # (it comes from somebody else's side)
			go.call(i, g.randf_range(-0.8, 0.8)))
	for i in 6:
		z.call("use", Kit.facing_in(deg_to_rad(FACES[i]), BALC + 1.0, AP) * Vector3(-1.56, 0, 0.86), "Fold one and let it go", func(_c: Dictionary) -> bool:
			go.call(i)
			host.call("set_flag", "bird_let_go", true)
			host.call("sound", "cloth", z.transform * (Kit.facing_in(deg_to_rad(FACES[i]), BALC + 1.3, AP - 2.2).origin), 0.35)
			var n: int = st["form"]
			st["form"] = n + 1
			host.call("toast", "It goes out over the square", "On the wing it said: %s%s" % [FORMS[n % 4], "" if n > 0 else " Nobody who lives up here queues any more, and the forms are good paper. I know what it costs by the sheet. It flew very well."], 9.0)
			return true, {"sub": "Petition forms", "reach": 2.4})
	# (a batch's "do": one in the air before the balcony one stands on, so many seconds out)
	z.set_meta("bird", func(t: float) -> void:
		var b: Dictionary = go.call(4, 0.4)
		b["way"] = 1.0
		for q in int(t / 0.05):
			step.call(b, 0.05))
	# the warm air in the well goes up; one that has been carried as far as the Gold Houses, and what somebody did with it
	z.call("use", Kit.facing_in(deg_to_rad(FACES[4]), 255.05, AP) * LOST, "Pick it up", func(_c: Dictionary) -> bool:
		host.call("toast", "A form, folded into a bird", "At night the air in the well goes up, and now and then it takes one along. This one has been opened, smoothed flat, and folded again along the same lines by somebody who was learning how. So one of the Illustrious has sat here on the floor with a petition on their knee, and given it their whole attention.", 12.0)
		return true, {"sub": "On the floor by the rail", "reach": 2.0})


const LOST := Vector3(9.3, 0.0, -0.72)      # where on the House's walk it lies


static func _walkways(k: Kit, lived: Array) -> void:
	k.push(Kit.facing_in(deg_to_rad(FACES[4]), 255.0, AP) * Transform3D(Basis(Vector3.UP, 0.8).scaled(Vector3.ONE * 1.5), LOST + Vector3(0, 0.035, 0)))
	Parts.bird(k, "bird.w")
	k.pop()
	for q: Array in [[105.0, "cer", "anc", "f.cer", "ancd", "g.white"], [BALC, "cream", "cream", "f.pale", "brz", "g.warm"], [255.0, "cream", "cream", "f.pale", "gilt", "g.warm"], [285.0, "ashd", "ash", "f.black", "brzb", "g.dim"], [315.0, "dark", "ashd", "f.flag", "verd", "g.dim"]]:
		var y: float = q[0]
		# (where the lift runs there is no pier, and between the ends of the two beams one saw the floor overhead from its back: the key between them)
		var cn := Vector2(cos(LIFT_A), sin(LIFT_A))
		var e3 := Kit.facing_in(deg_to_rad(FACES[3]), 0.0, AP) * Vector3(14, 0, -0.45)
		var e4 := Kit.facing_in(deg_to_rad(FACES[4]), 0.0, AP) * Vector3(-14, 0, -0.45)
		k.prism(q[2], PackedVector2Array([cn * 28.0, Vector2(e3.x, e3.z), cn * ((AP + 0.45) / cos(PI / 6.0)), Vector2(e4.x, e4.z)]), y + 4.12, y + 4.55, {"top": false, "bot": true})
		for i in 6:
			var a := deg_to_rad(FACES[i])
			var ops: Array = doors_at(y, i)
			var big := y == 255.0 and i == 4
			k.push(Kit.facing_in(a, 0.0, AP))
			var zf := -2.6 if big else -3.0      # (the House's floor comes forty centimetres out to meet it)
			var xf := 14.0 + 1.73 * (0.2 - zf) / 3.2
			k.face(q[3], PackedVector3Array([Vector3(-14, y, 0.2), Vector3(14, y, 0.2), Vector3(xf, y, zf), Vector3(-xf, y, zf)]), Vector3.UP)
			var own := y < 110.0 or y > 300.0      # (the storeys under the other two bring a ceiling of their own, from 45 cm behind the edge)
			k.bx(q[2], -14, y - 0.45, -0.3 if own else -0.45, 14, y - 0.004, 0.24, 0.0, "nwe")      # (with its top: the floor ends four centimetres short of its face)
			if own:
				k.face(q[2], PackedVector3Array([Vector3(-14.17, y - 0.45, -0.3), Vector3(14.17, y - 0.45, -0.3), Vector3(15.73, y - 0.45, -3), Vector3(-15.73, y - 0.45, -3)]), Vector3.DOWN)
			elif y == 285.0 and i == 4:            # (but not over the House's wide window)
				k.face(q[2], PackedVector3Array([Vector3(-7, y - 0.45, -0.45), Vector3(7, y - 0.45, -0.45), Vector3(7, y - 0.45, -3), Vector3(-7, y - 0.45, -3)]), Vector3.DOWN)
			k.sol_hull(PackedVector3Array([Vector3(-14, y - 0.5, 0.24), Vector3(14, y - 0.5, 0.24), Vector3(16.3, y - 0.5, -4), Vector3(-16.3, y - 0.5, -4), Vector3(-14, y, 0.24), Vector3(14, y, 0.24), Vector3(16.3, y, -4), Vector3(-16.3, y, -4)]))
			for w: Array in ([[-14.0, 14.0]] if not big else [[-14.0, -7.0], [7.0, 14.0]]):      # (before the House the ceiling is only under the two wings: between them is its window)
				var w0: float = w[0]
				var w1: float = w[1]
				k.face(q[2], PackedVector3Array([Vector3(w0 - (0.26 if w0 < -13.9 else 0.0), y + 4.55, -0.45), Vector3(w1 + (0.26 if w1 > 13.9 else 0.0), y + 4.55, -0.45),
					Vector3(w1 + (1.74 if w1 > 13.9 else 0.0), y + 4.55, -3), Vector3(w0 - (1.74 if w0 < -13.9 else 0.0), y + 4.55, -3)]), Vector3.DOWN)
				k.bx(q[2], w0, y + 4.12, -0.45, w1, y + 4.55, 0.10, 0.0, ("t" if big else "twe"))
			if not big:
				if y in [105.0, BALC, 255.0]:
					pass
				else:
					k.bx(q[2], -14, y + 4.55, -0.3, 14, y + 5.0, 0.0, 0.0, "twe")
			# the back wall: shut doors along it, and the ones that lead somewhere. A room behind has a wall of its own there, and the two are the two
			# faces of ONE: this face stands forward of that one by the wall's whole thickness, and each brings its reveal to the middle
			var jut := Plan.jut(y, i)
			var zb := -3.0 + jut
			var xb := 15.74 + jut * 0.57735      # (to the next side's wall, and a hair into it)
			var wd: Array = ops.duplicate(true)
			if jut > 0.0:
				wd[0]["s"] = xb
				wd[0]["deep"] = 0.32 if big else 0.25
				ops = wd.duplicate()
			var mine: Array = []      # (the doors people have on this side, by their place along it)
			if y == BALC:
				for v: Vector3 in lived:
					var lp := k.xf.affine_inverse() * v
					if absf(lp.y - y) < 1.0 and absf(lp.z + 3.0) < 0.5 and absf(lp.x) < 14.0:
						mine.append(lp.x)
				wd = _screens(k, y, zb, xb, mine, q[4])
			for x: float in ([-10.5, -5.4, 5.4, 10.5] if y != BALC else []):
				var s := xb + x
				var clash := false
				for op: Dictionary in ops:
					clash = clash or absf(float(op["s"]) - s) < float(op["w"]) * 0.5 + 1.4
				if clash:
					continue
				wd.append({"s": s, "w": 1.9, "y": y, "h": 3.4, "fill": "brzb" if y > 256.0 or y < 254.0 else "brz", "metres": true, "fill_d": 0.34, "shut": true})
			# in each of them its two leaves: white glaze over the clinic, bronze by the House, black bronze where the dead stand, green at the top
			var leaves: String = {105.0: "cel", BALC: "", 255.0: "brz", 285.0: "brzb", 315.0: "verd"}[y]
			for op: Dictionary in ([{"s": xb - 10.5, "shut": true}, {"s": xb + 10.5, "shut": true}] if big else (wd if leaves != "" else [])):
				var foot3 := Vector3(float(op["s"]) - xb, y + 0.008, zb - 0.24)
				if op.get("shut", false) and not lived.any(func(p: Vector3) -> bool: return p.distance_to(k.xf * foot3) < 1.0):
					k.put(_shut(k, leaves), Transform3D(Basis.IDENTITY, foot3))
			var foot: Array = [Vector2(-xb, xb)]
			if big:
				var l := xb - 6.9
				for s: float in [-1.0, 1.0]:      # (a wing to each side, a door in each, and the House's front between them)
					k.wall(q[1], Vector2(-xb if s < 0.0 else 6.9, zb), Vector2(-6.9 if s < 0.0 else xb, zb), 0.5, y, y + 4.55, [{"s": l - 3.6 if s < 0.0 else 3.6, "w": 1.9, "y": y, "h": 3.4, "fill": "brz", "metres": true, "fill_d": 0.34, "shut": true}],
						{"at": Vector2(0, 9), "orders": 1, "od": 0.12, "os": 0.14, "sillkey": q[4]})
				_front(k, y, q)
				foot = [Vector2(-xb, -7.3), Vector2(7.3, xb)]
			else:
				k.wall(q[1], Vector2(-xb, zb), Vector2(xb, zb), 0.5, y, y + 4.55, wd, {"at": Vector2(0, 9), "orders": 1, "od": 0.12, "os": 0.14, "sillkey": q[4]})
			if not big and not ops.is_empty():
				var m: float = float(ops[0]["s"]) - xb
				var hw: float = float(ops[0]["w"]) * 0.5 + 0.2
				foot = [Vector2(-xb, m - hw), Vector2(m + hw, xb)]
			if y == BALC:      # (it stops at the frame of a door with a curtain; the cars' have a wide one)
				foot = []
				var from := -xb
				mine.sort()
				for x: float in mine:
					var hw := 0.80 if x > -11.5 else 1.72
					foot.append(Vector2(from, x - hw))
					from = x + hw
				foot.append(Vector2(from, xb))
			for g: Vector2 in foot:
				k.sweep(q[4], PackedVector2Array([Vector2(g.x, zb), Vector2(g.y, zb)]), Kit.prof_skirt(0.3, 0.06), y, {"at": Vector2(0, 9), "caps": true})
			# columns and the rail; at the lift's corner the rail stops short
			var x0 := -14.0
			var x1 := 14.0
			if i == 4:
				x0 = -12.9
			elif i == 3:
				x1 = 12.9
			if y == BALC:
				_parapet(k, x0, -2.13, y, q[4])
				_parapet(k, 2.13, x1, y, q[4])
				k.put(_balcony(k), Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
			else:
				Parts.rails(k, Vector2(x0, 0.1), Vector2(x1, 0.1), y, 2.0, q[4])
			for x: float in ([-10.0, -6.0, -2.0, 2.0, 6.0, 10.0] if not big else [-10.0, 10.0]):
				k.bx(q[2], x - 0.20, y, -0.45, x + 0.20, y + 4.12, 0.0, 0.0, "tb")
				k.bx(q[2], x - 0.40, y + 3.55, -0.45, x + 0.40, y + 3.85, 0.04, 0.0, "")
				k.bx(q[2], x - 0.60, y + 3.85, -0.45, x + 0.60, y + 4.12, 0.08, 0.0, "t")
				k.sol_box(x - 0.2, y, -0.45, x + 0.2, y + 4.0, 0.0)
			k.pop()
			for x: float in [-8.0, 0.0, 8.0]:
				if big and x == 0.0:
					continue
				k.put(Parts.drum(k, 1.1, 0.17, q[5]), Kit.facing_in(a, y + 4.55, AP + 1.6) * Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
			if y in [105.0, BALC, 255.0]:
				# a palm in the corner between this side and the next, as far in as it goes. (Two to a corner, along the walls, stood across from
				# the corner's pier: the way round that was two hands wide, and nobody had noticed as long as one could walk through the pier)
				var b := (i + 1) % 6
				var th2 := deg_to_rad(FACES[i] + 30.0)
				if jut == 0.0 and Plan.jut(y, b) == 0.0 and absf(angle_difference(th2, LIFT_A)) > 0.1:      # (where a wall steps forward the walk is two metres wide)
					k.put(Parts.tub(k, 0.5, 0.55, "cal" if y > 200.0 else "cer"), Kit.radial(th2, y, 30.88))
					k.put(Parts.clump(k, "l.palm", 1.1, 1.5, 7, i % 3), Kit.radial(th2, y + 0.45, 30.88))
		# the step from the gallery's corner to the cage
		k.push(Kit.radial(LIFT_A, y))
		k.sb(q[4], LIFT_R + 1.385, -0.16, -0.95, 28.3, 0.004, 0.95, 0.0, "")
		k.pop()
		_landing(k, y, 1.0, q[4])


## THE HOUSE'S FRONT on the Well, from the walk at its door up to the walk above: the door, the great window over it, three gilt niches. Inside, the
## window glows behind a gilded sleeper six metres high; from out here one sees it glow, and the sleeper's shadow in it. Every gallery opposite has
## it before its eyes, and so has the lift for thirty metres
const FRONT := Vector2(10.4, 16.4)      # the window, wide and high
const FRONT_Y := 6.2                    # its sill, over the walk
static func _front(k: Kit, y: float, q: Array) -> void:
	const Z := -2.0
	var ops: Array = [{"s": 7.0, "w": 12.0, "y": y, "h": 4.9, "nosill": true, "deep": 0.62},
		{"s": 7.0, "w": FRONT.x, "y": y + FRONT_Y, "h": FRONT.y, "head": "step", "n": 4, "rise": 4.0, "fill": "ony.well", "fill_d": 0.36, "shut": true, "deep": 0.38}]
	for x: float in [-3.9, 0.0, 3.9]:
		ops.append({"s": 7.0 + x, "w": 2.6, "y": y + 25.9, "h": 2.4, "head": "step", "n": 3, "rise": 0.9, "fill": "gilt", "fill_d": 0.30, "metres": true, "shut": true})
	k.wall(q[1], Vector2(-7.0, Z), Vector2(7.0, Z), 0.7, y, y + 29.56, ops, {"at": Vector2(0, 9), "orders": 2, "od": 0.12, "os": 0.16, "sillkey": "gilt"})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, Z - 0.22)))
	Parts.tracery(k, "brz", {"s": 0.0, "w": FRONT.x, "y": y + FRONT_Y, "h": FRONT.y, "head": "step", "n": 4, "rise": 4.0}, 4, 2.7, 0.12, 0.16)
	k.pop()
	k.bx("gilt", -6.42, y + 5.50, Z - 0.02, 6.42, y + 5.60, Z + 0.016, 0.0, "nwe")
	k.bx("gilt", -6.42, y + 24.55, Z - 0.02, 6.42, y + 24.65, Z + 0.016, 0.0, "nwe")
	# the piers of the storeys to both sides come down here: a stout one under each, and what one sees of it from below
	for s: float in [-1.0, 1.0]:
		k.quad(q[1], Vector3(s * 7.002, y, Z - 0.36), Vector3(s * 7.002, y, Z), Vector3(s * 7.002, y + 29.56, Z), Vector3(s * 7.002, y + 29.56, Z - 0.36), Vector3(s, 0, 0))      # (it stands a foot forward of its wings)
		k.bx(q[2], s * 7.0 - 0.36, y, -0.45, s * 7.0 + 0.36, y + 3.55, 0.06, 0.0, "tb")
		k.bx(q[2], s * 7.0 - 0.46, y + 3.55, -0.50, s * 7.0 + 0.46, y + 3.85, 0.12, 0.0, "")
		k.bx(q[2], s * 7.0 - 0.60, y + 3.85, -0.50, s * 7.0 + 0.60, y + 4.56, 0.20, 0.0, "t")
		k.sol_box(s * 7.0 - 0.36, y, -0.45, s * 7.0 + 0.36, y + 4.0, 0.06)
		k.face(q[2], PackedVector3Array([Vector3(s * 6.4, y + 4.55, Z), Vector3(s * 7.0, y + 4.55, Z), Vector3(s * 7.0, y + 4.55, 0.3), Vector3(s * 6.4, y + 4.55, 0.3)]), Vector3.DOWN)


# ------------------------------------------------------------------ the Sunfall
static func rings() -> Array:
	return [[332.0, 14.0, 44], [304.0, 13.0, 42], [276.0, 12.0, 38], [248.0, 11.0, 36], [220.0, 10.0, 32], [192.0, 9.0, 30]]


static func _sunfall(k: Kit) -> void:
	var lf := k.part("sunleaf", 0.0)
	lf.quad("leaf.sun", Vector3(-0.42, -3.0, 0), Vector3(0.42, -3.0, 0), Vector3(0.52, -0.2, 0), Vector3(-0.52, -0.2, 0), Vector3.BACK)
	lf.face("leaf.sun", PackedVector3Array([Vector3(-0.42, -3.0, 0), Vector3(0.42, -3.0, 0), Vector3(0.0, -3.7, 0)]), Vector3.BACK)
	lf.bx("brass", -0.56, -0.2, -0.03, 0.56, -0.12, 0.03, 0.0)
	lf.bx("brass", -0.008, -0.12, -0.008, 0.008, 0.6, 0.008, 0.0, "tb")
	var g := RandomNumberGenerator.new()
	g.seed = 4242
	for q: Array in rings():
		var y: float = q[0]
		var r: float = q[1]
		var n: int = q[2]
		for m in 2:
			var rr := r - 2.6 * m
			var pts := PackedVector3Array()
			for v: Vector2 in Plan.hexagon(rr, 30.0 * m):
				pts.append(Vector3(v.x, y + 0.9 * m, v.y))
			for j in 6:
				k.tube("brz", PackedVector3Array([pts[j], pts[(j + 1) % 6]]), 0.09, 8)
			var nn := n if m == 0 else int(n * 0.6)
			for j in nn:
				var t := 6.0 * (j + 0.5) / nn
				var a := pts[int(t)]
				var b := pts[(int(t) + 1) % 6]
				var c := a.lerp(b, fposmod(t, 1.0)) + Vector3(0, -0.55 - g.randf_range(0.0, 1.4), 0)
				k.put("sunleaf", Transform3D(Basis(Vector3.UP, atan2(-c.x, -c.z) + g.randf_range(-0.8, 0.8)) * Basis(Vector3.RIGHT, g.randf_range(-0.12, 0.35)), c))
	for j in 6:      # the wires
		var a := TAU * j / 6.0 + PI / 6.0
		var pts := PackedVector3Array([Vector3(cos(a) * 12.6, TOP + 22.0, sin(a) * 12.6)])
		for q: Array in rings():
			pts.append(Vector3(cos(a), 0, sin(a)) * float(q[1]) * 0.866 + Vector3(0, q[0], 0))
		k.tube("brz", pts, 0.028, 5)


# ------------------------------------------------------------------ the cage
static func _lift(z: Node3D) -> void:
	var host: Node = z.get("host")
	var base := Kit.radial(LIFT_A, 0.0, LIFT_R)
	var c := Kit.new()
	var hx := Plan.ngon(6, 1.5, 30.0)
	c.prism("brz", Plan.ngon(6, 1.56, 30.0), -0.22, -0.02, {"bot": true})
	c.flat("f.loz", hx, 0.0)
	c.prism("brass", Plan.ngon(6, 1.53, 30.0), -0.04, 0.0, {"top": false})
	for j in 6:
		var v := hx[j]
		c.prism("brz", Kit.cruci(0.055, 0.055, 2, 0.015, v), 0.0, 2.75, {"top": false})
		if j in [0, 2, 3, 5] or true:
			var w := hx[(j + 1) % 6]
			var d := (w - v).normalized()
			var am := rad_to_deg(atan2(v.y + w.y, v.x + w.x))
			var door := absf(am) < 5.0 or absf(absf(am) - 180.0) < 5.0
			c.push(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3((v.x + w.x) * 0.5, 0, (v.y + w.y) * 0.5)))
			c.bx("brz", -0.75, 2.5, -0.05, 0.75, 2.75, 0.05, 0.01, "")
			if not door:
				c.bx("brzb", -0.72, 0.0, -0.03, 0.72, 0.92, 0.03, 0.01, "b")
				c.bx("brass", -0.74, 0.92, -0.06, 0.74, 0.98, 0.06, 0.01, "")
				for m in 9:
					c.bx("brz", -0.64 + 0.16 * m - 0.008, 0.98, -0.008, -0.64 + 0.16 * m + 0.008, 2.5, 0.008, 0.0, "tb")
				for y: float in [1.5, 2.0]:
					c.bx("brz", -0.72, y - 0.01, -0.012, 0.72, y + 0.01, 0.012, 0.0, "")
				c.sol_box(-0.75, 0.0, -0.05, 0.75, 2.5, 0.05)
			c.pop()
	for j in 4:
		c.prism("verd" if j % 2 == 0 else "brz", Plan.ngon(6, 1.62 - 0.36 * j, 30.0), 2.75 + 0.18 * j, 2.93 + 0.18 * j, {"bot": true})
	c.prism("g.warm", Plan.ngon(6, 0.30, 30.0), 2.60, 2.75, {"bot": true, "top": false})
	c.tube("iron", PackedVector3Array([Vector3(0, 3.4, 0), Vector3(0, 5.0, 0)]), 0.05, 8)
	c.sol_box(-1.35, -0.3, -1.35, 1.35, 0.0, 1.35)
	c.sol_box(-1.35, 2.75, -1.35, 1.35, 3.0, 1.35)
	for s: float in [-1.0, 1.0]:      # two levers: up and down
		c.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0, s * 1.08)))
		c.bx("brz", -0.10, 0.0, -0.06, 0.10, 0.95, 0.06, 0.01, "b")
		c.prism("brass", Parts._hex(0.12), 0.95, 1.0)
		c.tube("brass", PackedVector3Array([Vector3(0, 1.0, 0), Vector3(-0.1, 1.28, 0)]), 0.014, 6)
		c.ball("obs", Vector3(-0.1, 1.3, 0), 0.035, 10)
		c.pop()
	var cage: Node3D = z.call("mover", "Cage", c, base * Transform3D(Basis.IDENTITY, Vector3(0, FY, 0)), true)
	var gate_kit := func(high: float) -> Kit:
		var g := Kit.new()
		for m in 7:
			g.bx("brz", -0.66 + 0.22 * m - 0.012, 0.03, -0.012, -0.66 + 0.22 * m + 0.012, 1.25, 0.012, 0.0, "tb")
		for y: float in [0.06, 0.66, 1.22]:
			g.bx("brass", -0.70, y - 0.02, -0.018, 0.70, y + 0.02, 0.018, 0.0, "")
		g.sol_box(-0.72, 0.0, -0.05, 0.72, high, 0.05)
		return g
	var gates: Array = []
	for s: float in [-1.0, 1.0]:      # the cage's own two gates: outward (+x) and inward (-x)
		var gt := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 1.30, 0, 0))
		var n: Node3D = z.call("mover", "CageGate%d" % int(s), gate_kit.call(2.3), gt, true)
		n.get_parent().remove_child(n)
		cage.add_child(n)
		n.transform = gt
		gates.append({"n": n, "side": s, "xf": gt, "open": 0.0})
	# the landings' gates, one a stop
	var land: Array = []
	for i in STOPS.size():
		var y: float = STOPS[i][0]
		var side: float = float(STOPS[i][2])
		var t := base * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(_gate_x(side), y, 0))
		var n: Node3D = z.call("mover", "Landing%d" % i, gate_kit.call(1.27), t, true)      # (it sinks 1.3 m into the floor)
		land.append({"n": n, "xf": t, "open": 0.0})
	# the lift's brain
	var st := {"y": FY, "v": 0.0, "to": 2, "at": 2, "wait": 0.0}
	z.set_meta("lift", st)
	var lamp: Light3D = z.call("omni", base * Vector3(0, FY + 2.3, 0), Color(1.0, 0.8, 0.55), 0.55, 4.5, {"nogi": true, "fog": 0.2, "name": "CageLamp"})
	var up: Dictionary = {}
	var dn: Dictionary = {}
	var go := func(i: int) -> void:
		if i >= 0 and i < STOPS.size() and i != int(st["to"]):
			st["to"] = i
			st["at"] = -1
			st["wait"] = 0.9
			host.call("sound", "lift_go", (z as Node3D).transform * (base * Vector3(0, st["y"], 0)), 1.0)
	st["go"] = go
	up = z.call("use", base * Vector3(0, FY + 1.2, 1.0), "Up", func(_c: Dictionary) -> bool:
		go.call(int(st["at"]) + 1)
		return true, {"reach": 1.9, "until": func() -> bool: return int(st["at"]) < 0 or int(st["at"]) >= STOPS.size() - 1 or not bool(st.get("aboard", false))})
	dn = z.call("use", base * Vector3(0, FY + 1.2, -1.0), "Down", func(_c: Dictionary) -> bool:
		go.call(int(st["at"]) - 1)
		return true, {"reach": 1.9, "until": func() -> bool: return int(st["at"]) <= 0 or not bool(st.get("aboard", false))})
	for i in STOPS.size():
		var side: float = float(STOPS[i][2])
		z.call("use", base * Vector3(_gate_x(side) + side * 0.2, float(STOPS[i][0]) + 1.0, 0.88), "Call the lift", func(_c: Dictionary) -> bool:
			go.call(i)
			return true, {"reach": 2.8, "sub": str(STOPS[i][1]).capitalize(), "until": func() -> bool: return int(st["to"]) == i or bool(st.get("aboard", false))})
	(z.get("pticks") as Array).append(func(dt: float) -> void:
		var w: CharacterBody3D = host.get("walker")
		var inv := ((z as Node3D).transform * base).affine_inverse()
		var lp: Vector3 = inv * w.global_position
		var aboard: bool = Vector2(lp.x, lp.z).length() < 1.42 and lp.y > float(st["y"]) - 0.6 and lp.y < float(st["y"]) + 2.4
		st["aboard"] = aboard
		st["wait"] = maxf(0.0, float(st["wait"]) - dt)
		var ty: float = STOPS[int(st["to"])][0]
		var dy := 0.0
		if int(st["at"]) < 0 and float(st["wait"]) <= 0.0:
			var left := ty - float(st["y"])
			var vmax := minf(8.5, sqrt(2.0 * 2.2 * absf(left)) + 0.05)
			st["v"] = move_toward(float(st["v"]), signf(left) * vmax, 2.6 * dt if absf(float(st["v"])) < vmax else 9.0 * dt)
			dy = float(st["v"]) * dt
			if absf(left) <= absf(dy) + 0.004:
				dy = left
				st["v"] = 0.0
				st["at"] = int(st["to"])
				host.call("sound", "lift_stop", (z as Node3D).transform * (base * Vector3(0, ty, 0)), 1.0)
				if aboard:
					host.call("lift_arrived", STOPS[int(st["to"])][0], str(STOPS[int(st["to"])][1]))
			st["y"] = float(st["y"]) + dy
		if dy != 0.0:
			cage.position = base * Vector3(0, st["y"], 0)
			lamp.position = base * Vector3(0, float(st["y"]) + 2.3, 0)
			if aboard:
				w.global_position += Vector3(0, dy, 0)
		up["p"] = base * Vector3(0, float(st["y"]) + 1.2, 1.0)
		dn["p"] = base * Vector3(0, float(st["y"]) + 1.2, -1.0)
		var at: int = st["at"]
		up["sub"] = "" if at < 0 or at >= STOPS.size() - 1 else str(STOPS[at + 1][1]).capitalize()
		dn["sub"] = "" if at <= 0 else str(STOPS[at - 1][1]).capitalize()
		for g: Dictionary in gates:
			var want := 1.0 if at >= 0 and float(STOPS[at][2]) == float(g["side"]) else 0.0
			g["open"] = move_toward(g["open"], want, dt * 1.5)
			(g["n"] as Node3D).transform = (g["xf"] as Transform3D).translated_local(Vector3(0, 2.32 * float(g["open"]), 0))
		for i in land.size():
			var g: Dictionary = land[i]
			g["open"] = move_toward(g["open"], 1.0 if at == i else 0.0, dt * 1.5)
			(g["n"] as Node3D).transform = (g["xf"] as Transform3D).translated_local(Vector3(0, -1.3 * float(g["open"]), 0)))


# ------------------------------------------------------------------ light
## The net of light that moving water throws on a ceiling, made as light makes it: a sheet of rays, each bent by the slope of a dozen small waves
## and counted where it lands. The waves go a whole number of times into the tile, so it has no seam; its meshes are a foot wide under the clock's head, six metres
## over the pool. (The first net was cells of noise: it read as blots)
static func caustic() -> ImageTexture:
	const N := 256
	const WAVES := 12
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var dx := PackedFloat32Array()
	var dy := PackedFloat32Array()
	var sum := PackedFloat32Array()
	var co := PackedFloat32Array()
	var si := PackedFloat32Array()
	dx.resize(N * N)
	dy.resize(N * N)
	sum.resize(N * N)
	co.resize(N)
	si.resize(N)
	for w in WAVES:
		var dir := TAU * (w + rng.randf()) / WAVES
		var k := lerpf(15.0, 27.0, rng.randf())
		var kx := roundf(k * cos(dir))
		var ky := roundf(k * sin(dir))
		var ph := rng.randf() * TAU
		var amp := 0.36 * N / TAU / (kx * kx + ky * ky)
		for x in N:
			co[x] = cos(TAU * kx * x / N + ph)
			si[x] = sin(TAU * kx * x / N + ph)
		for y in N:
			var cy := cos(TAU * ky * y / N) * amp
			var sy := sin(TAU * ky * y / N) * amp
			for x in N:
				var g := si[x] * cy + co[x] * sy
				dx[y * N + x] += kx * g
				dy[y * N + x] += ky * g
	for y in N:
		for x in N:
			var px := x + dx[y * N + x]
			var py := y + dy[y * N + x]
			var x0 := posmod(floori(px), N)
			var y0 := posmod(floori(py), N)
			var fx := px - floorf(px)
			var fy := py - floorf(py)
			var x1 := (x0 + 1) % N
			var y1 := (y0 + 1) % N
			sum[y0 * N + x0] += (1.0 - fx) * (1.0 - fy)
			sum[y0 * N + x1] += fx * (1.0 - fy)
			sum[y1 * N + x0] += (1.0 - fx) * fy
			sum[y1 * N + x1] += fx * fy
	# as many rays as there are pixels leave fine dotted lines where they thin out: once over it, 1 2 1, along the rows and then down the columns
	var soft := PackedFloat32Array()
	soft.resize(N * N)
	for y in N:
		for x in N:
			soft[y * N + x] = sum[y * N + x] * 0.5 + (sum[y * N + (x + 1) % N] + sum[y * N + (x + N - 1) % N]) * 0.25
	var px8 := PackedByteArray()
	px8.resize(N * N * 4)
	px8.fill(255)
	for y in N:
		for x in N:
			var i := y * N + x
			var lit := soft[i] * 0.5 + (soft[(i + N) % (N * N)] + soft[(i + N * N - N) % (N * N)]) * 0.25
			var v := int(255.0 * minf(1.0, pow(lit * 0.31, 1.3)))
			px8[i * 4] = v
			px8[i * 4 + 1] = v
			px8[i * 4 + 2] = v
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, px8)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func _light(z: Node3D) -> void:
	var sun := Color(1.0, 0.985, 0.95)      # (white, and it has to look it: everything behind one was amber, green or black)
	var day := Color(0.86, 0.94, 1.0)
	var am := Color(1.0, 0.82, 0.58)
	var fall: Light3D = z.call("spot", Vector3(0, 366.0, 0.01), Vector3(0, FY, 0), sun, 5.2, 420.0, 3.0, {"shadow": true, "fog": 1.6, "att": 0.0, "edge": 0.5, "size": 1.8, "gi": 1.6, "name": "Sunfall", "bias": 0.08, "nbias": 2.0})
	# ... and what one sees of it on its way: from hoop to hoop, on to the island and the clock
	var thrown: Array = [fall]      # all that comes down from the mirrors: lamps, and what one sees of them in the air
	thrown.append(z.call("fall", "SunfallAir", Vector3.ZERO, Vector2(FY + 0.8, 5.6), Vector2(344.0, 14.4), fall, {"k": 0.015, "e": 1.0, "edge": 0.35, "streak": 0.6}))
	# five leaves of the lowest hoop hang askew, and each throws a patch of it out on to the floor, among the tables. (From under the leaves' own feet:
	# put among them, a lamp saw the back of a mirror and nothing else)
	for q: Array in [[0, 3.4, 19.6, 3.4], [2, -4.6, 20.4, 3.0], [3, 6.2, 22.6, 2.5], [5, -7.0, 21.6, 2.8], [1, 9.0, 23.0, 2.2]]:
		var to := Kit.facing_in(deg_to_rad(FACES[q[0]]), FY, q[2]) * Vector3(q[1], 0, 0)
		var from := Vector3(to.x, 0, to.z).normalized() * 8.0 + Vector3(0, 185.6, 0)
		var one: Light3D = z.call("spot", from, to, sun, q[3], 80.0, 3.1, {"shadow": true, "fog": 0.6, "att": 0.0, "edge": 0.35, "size": 0.5, "gi": 1.0, "spec": 0.2, "name": "Astray%d" % int(q[0])})
		var len := from.distance_to(to)
		thrown.append(one)
		thrown.append(z.call("fall", "AstrayAir%d" % int(q[0]), Vector3.ZERO, Vector2(0.4, 2.7), Vector2(len, 0.7), one, {"k": 0.020, "e": 0.9, "edge": 0.5, "xf": Transform3D(Basis(Quaternion(Vector3.UP, (from - to).normalized())), to)}))
	# A SHAFT OF LIGHT IS A CONTRAST. With the storeys behind it lit from the middle as brightly as itself it was a haze, whatever was done to it. So
	# what the hoops give off dies on the way down, as daylight does in a well, and the square has its light from below: off the island the sun falls on
	var dim := KFxSwitch.on("sn_noon")      # (off: the square as it was until 2026-12-24, even and blue)
	var off := Color(0.97, 0.985, 1.0)
	for q: Array in rings():      # what each hoop of leaves gives off
		var e := 0.2 + 1.8 * pow(clampf((float(q[0]) - 220.0) / 112.0, 0.0, 1.0), 1.5)
		thrown.append(z.call("omni", Vector3(0, float(q[0]) - 3.0, 0), off if dim else sun, e if dim else 2.0, 44.0, {"att": 0.6, "fog": 0.05, "spec": 0.1, "nogi": true, "name": "Hoop%d" % int(q[0])}))
	thrown.append(z.call("omni", Vector3(0, 170.0, 0), off if dim else sun, 0.28 if dim else 1.9, 58.0, {"att": 0.6, "fog": 0.05, "spec": 0.1, "gi": 0.5}))
	# what else comes down a well: the sky, on whatever lies flat. From high up and no wider than the square, so that floor, tables, hoods and trees have it
	# and the storeys do not. (Without it one could not see the people at the tables for the sun behind them; and without its shadows they hovered)
	if dim:
		thrown.append(z.call("spot", Vector3(0, FY + 45.0, 0.01), Vector3(0, FY, 0), Color(0.92, 0.965, 1.0), 1.1, 100.0, 36.0, {"shadow": true, "casts": Kit.STANDS, "soft": 0.12,
			"att": 0.0, "edge": 0.6, "fog": 0.0, "spec": 0.15, "gi": 0.8, "name": "DownTheWell", "stands": "the sky over the well"}))
	# back off the square: what the lit pool and floor throw up
	thrown.append(z.call("omni", Vector3(0, FY + 7.0, 0), off if dim else sun, 4.0 if dim else 1.0, 32.0, {"att": 0.8, "fog": 0.05, "spec": 0.0, "nogi": true, "name": "OffTheIsland"}))
	# the pool throws the noon back up, as a net of light that sways. The noon falls straight down, so straight up is where it goes: under the clock's own head,
	# and not on to anybody's ceiling. (The engine looks a projector's picture up with the matrix of the lamp's shadow: without a shadow such a lamp is simply out.
	# This one was, for two drafts. It casts for nobody, so nothing is drawn into its map)
	var ca: Light3D = z.call("spot", Vector3(0, FY + 0.35, 0), Vector3(0, FY + 30.0, 0.01), Color(0.86, 1.0, 0.95), 3.0, 14.0, 30.0, {"shadow": true, "casts": 0,
		"att": 0.3, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "Caustic", "stands": "the water round the clock"})
	ca.light_projector = caustic()
	thrown.append(ca)
	# how much of it comes: 1 at noon, 0 with every mirror turned away (sn_z_roof.gd, the wheel)
	var leaves: ShaderMaterial = (z.get("mats") as Object).call("mat", "leaf.sun")
	z.set_meta("noon", func(k: float) -> void:
		leaves.set_shader_parameter("noon", k)
		for q: Variant in thrown:
			if q is Light3D:
				if not (q as Light3D).has_meta("noon"):
					(q as Light3D).set_meta("noon", (q as Light3D).light_energy)
				(q as Light3D).light_energy = float((q as Light3D).get_meta("noon")) * maxf(k, 0.02)
			elif q is MeshInstance3D:
				var m := (q as MeshInstance3D).material_override as ShaderMaterial
				if not m.has_meta("noon"):
					m.set_meta("noon", m.get_shader_parameter("k"))
				m.set_shader_parameter("k", float(m.get_meta("noon")) * k))
	# it swims where it is (a hand's breadth a second at the Balconies), and turns a little. It casts no shadow: that costs nothing
	var up := ca.basis
	var swum := [0.0]
	z.call("tick", func(dt: float) -> void:
		swum[0] += dt
		var t: float = swum[0]
		ca.basis = up * Basis(Vector3.BACK, t * 0.003) * Basis(Vector3.RIGHT, 0.016 * sin(t * 0.61)) * Basis(Vector3.UP, 0.016 * sin(t * 0.47 + 1.3)))
	var sw: Transform3D = z.get_meta("sun_window")
	z.call("area", sw.origin, sw.basis.z, 7.2, 8.0, day, 0.55, 26.0, {"shadow": true, "fog": 0.8, "spec": 0.0, "name": "SunWindow"})      # (more, and every step of the arches has a white line under it)
	for i in 6:
		var a := deg_to_rad(FACES[i])
		for x: float in [-11.2, 0.0, 11.2]:
			# (paler than the lamps upstairs: with no white light over it, the arcade was orange)
			z.call("omni", Kit.facing_in(a, FY + 6.4, 31.1) * Vector3(x, 0, 0), Color(1.0, 0.90, 0.74) if dim else am, 0.72 if dim else 0.75, 11.0, {"att": 1.0, "fog": 0.2, "far": 80.0, "gi": 0.7, "spec": 0.08, "name": "Arch%d_%d" % [i, roundi(x)]})
		for y: float in [105.0, BALC, 255.0, 285.0, 315.0]:
			var c: Color = {105.0: day, BALC: am, 255.0: am, 285.0: am, 315.0: Color(0.7, 0.82, 0.95)}[y]
			var e: float = {105.0: 1.0, BALC: 0.8, 255.0: 1.0, 285.0: 0.42, 315.0: 0.30}[y]
			for x: float in [-8.0, 8.0]:
				z.call("omni", Kit.facing_in(a, y + 3.1, AP + 1.6) * Vector3(x, 0, 0), c, e, 8.5, {"att": 1.0, "fog": 0.2, "far": 45.0, "nogi": true})
	# the House's day, out through its open door on to the walk (and the walk's lamps go in: sn_z_house.gd, _light)
	var hd := Kit.facing_in(deg_to_rad(FACES[4]), 257.4, BK - 0.1)
	z.call("area", hd.origin, hd.basis.z, 11.6, 4.4, Color(0.90, 0.95, 1.0), 0.085, 10.0, {"fog": 0.2, "spec": 0.06, "nogi": true, "far": 60.0})
	# the farms' lamps, white over green
	for i in 6:
		z.call("omni", Kit.facing_in(deg_to_rad(FACES[i]), 78.2, 14.0) * Vector3.ZERO, Color(0.88, 1.0, 0.86), 2.2, 15.0, {"att": 0.9, "fog": 0.6, "far": 130.0, "nogi": true})
		z.call("omni", Kit.facing_in(deg_to_rad(FACES[i]), 118.0, 15.0) * Vector3.ZERO, day, 1.6, 24.0, {"att": 0.7, "fog": 0.2, "nogi": true})
	# (interior, though the well is open at the top: this box ends 170 m below it, and what is not "interior" gets the sky's light from wherever a ray
	# leaves the box. The marble was lit half as blue again as the bluest lamp here)
	z.call("bounce", Vector3(0, 150.0, 0), Vector3(82.0, 44.0, 82.0), {"interior": dim, "energy": 0.55 if dim else 0.3, "prop": 0.55})
	z.call("probe", Vector3(0, FY + 14.0, 0), Vector3(82.0, 31.0, 82.0), {"off": Vector3(6.0, -10.0, 8.0), "interior": false, "box": false, "far": 240.0})
	# ... and the shaft over it and under it: what a bronze post or a storey's floor shows there is the wall across from it, and the sky only straight
	# up. Without these every one of them showed the sky, whichever way it faced: blue posts, and floors like water
	for y: float in [103.5, 195.0, 256.0, 317.0]:
		z.call("probe", Vector3(0, y, 0), Vector3(82.0, 62.0, 82.0), {"off": Vector3(3.4, -4.0, 2.2), "interior": false, "box": false, "far": 200.0, "blend": 4.0})
	# a walkway has a ceiling: what its polished floor shows is the well, not the sky (the black one was as blue as a lake); and the bounced
	# light of the room behind a door ends in the door (it ended in the middle of the walk, in a line)
	for q: Array in [[105.0, Color(0.84, 0.92, 1.0), 0.24], [BALC, Color(1.0, 0.94, 0.84), 0.24], [255.0, Color(1.0, 0.94, 0.84), 0.24], [285.0, Color(0.86, 0.90, 1.0), 0.15], [315.0, Color(0.78, 0.87, 1.0), 0.10]]:
		z.call("probe", Vector3(0, float(q[0]) + 2.05, 0), Vector3(65.0, 5.3, 57.0), {"off": Vector3(3.0, -0.3, 2.0), "box": false, "far": 70.0, "blend": 0.25, "ambc": q[1], "ambe": q[2]})
	z.call("dust", Vector3(0, FY + 16.0, 0), Vector3(20, 32, 20), 700, Color(1.0, 0.97, 0.9), 0.03)
