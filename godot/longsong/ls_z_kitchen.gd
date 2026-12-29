extends RefCounted
## THE EIGHT FIRES (PLAN.md, section 5; ZONES.md, `kitchen`): a small Assembly with fires in it. The plan is the great house's, at a third of its size: a round room, eight doors
## or what stands for one, eight fires between them, and one light from the middle of the roof. The cooks say theirs came first.
##   EIGHT HOODS, each a roof of its own, scaled like the roofs outside, stand round the wall as a village stands round a green; every one draws up into its own flue.
##   EIGHT RIBS stand between them with their legs apart, so that a door, or water, or wood, has room between the legs; over the head of it they are one, and go up.
##   THE NINTH CONE is what the eight ribs carry: tile laid herringbone with nothing under it, pale where one works and black where the smoke has gone, and a lantern at the top
##   of it. Eight ribs and eight flues: sixteen lines, and all of them go to the light.
##   THE EIGHTH FIRE is laid and has never been lit. Its hood is white inside.
##   The side rooms (a hatch, a bakery, a scullery) lie under low vaults of the same tile.
## Axes: x east, z south, y up from the floor; the middle of the round room is the origin. Hearth j stands at 22.5 + 45 j degrees; the arches at 45 j.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")
const TAB := preload("res://longsong/ls_z_table.gd")

const R := 8.4
const T := 0.6
const SPR := 4.9                       # up to here the wall stands; from here it leans
const TOP := 13.7                      # the lantern's foot
const RL := 1.16                       # ... and half its breadth
const FORK := {"w": 3.0, "h": 4.4, "rise": 4.4}      # what stands between a rib's legs
const FW := 0.34                       # how broad a leg is
const FD := 0.26                       # ... and how far it stands out
const HY0 := 2.12                      # a hood's rim
const HY1 := 7.7                       # ... and where it is no more than a flue
const HW := 1.80                       # half its breadth at the rim, and how far it comes out
const HD := 2.24
const EIGHTH := 7

const NOTES := [
	{"kind": "look", "id": "eighth", "name": "The eighth hearth", "say": "Look at the wood", "sub": "Laid, and swept round", "p": Vector3(-2.185, 1.4, -5.535), "reach": 2.0, "toward": Vector3(-2.94, 0.62, -7.09), "box": [-3.43, 0.42, -7.54, -2.44, 0.92, -6.64],
		"title": "The eighth", "text": "Split wood, laid crosswise, and kindling under it. The bricks are swept every morning, though nothing falls on them. The hood is white inside; by the flue one sees the sky.\n\nEvery fire in the house has gone out once, except this one. It has not been lit."},
	{"kind": "look", "id": "sand", "name": "Hot sand", "say": "Look at the sand", "sub": "What has run through the sieve", "p": Vector3(-3.30, 1.5, 4.55), "reach": 2.0, "toward": Vector3(-3.99, 0.50, 5.49), "box": [-4.52, 0.30, 4.96, -3.45, 0.66, 6.03],
		"title": "Sand", "text": "What has run through the sieve: sand, fine and grey, and still too hot for a hand. The barley went into it hard, and jumped, and has come out white inside. The sand goes back into the pan.\n\nIt is from downstairs. Nobody has asked downstairs."},
	{"kind": "look", "id": "slate", "name": "A slate", "say": "Look at the slate", "sub": "How many, and of what", "p": Vector3(-7.0, 1.6, -13.2), "reach": 2.1, "toward": Vector3(-8.17, 1.6, -13.75), "box": [-8.22, 0.84, -14.5, -8.05, 2.36, -13.0],
		"title": "In fives", "text": "Sacks, jars, loaves, who is ill, who is away. It is wiped on Manḍē, all but the last line.\n\n*Brother Silence: eight.*\n\nThat one has been there so long that the chalk has gone into the slate."},
	{"kind": "look", "id": "hoop", "name": "An iron hoop", "say": "Look up at the hoop", "sub": "All that a cook has to reach for", "p": Vector3(1.75, 1.8, -1.35), "reach": 2.6, "wide": 0.6, "toward": Vector3(0.6, 2.5, -0.5), "box": [-1.78, 1.70, -1.78, 1.78, 2.76, 1.78],
		"title": "What hangs there", "text": "Ladles, sieves, herbs with their heads down, something red on a string.\n\nWhoever has worked in other kitchens looks up at it once, and then goes on looking. It takes them a while to say what is missing."},
	{"kind": "look", "id": "stone", "name": "A table of granite", "say": "Look at the stone", "sub": "Whatever is put down on it moves", "p": Vector3(-1.6, 1.4, 1.35), "reach": 2.0, "toward": Vector3(-0.6, 0.85, 0.5), "box": [-1.65, 0.0, -1.65, 1.65, 0.93, 1.65],
		"title": "Hollow", "text": "Granite, and hollow in the middle by the breadth of a hand. It was flat when it was brought in. All that has been done to it since is that dough was kneaded on it.\n\nThe cooks say that theirs was the first room, and leave it at that."},
	{"kind": "look", "id": "basins", "name": "Five basins", "say": "Look along the basins", "sub": "Each a little higher than the last", "p": Vector3(-0.3, 1.4, -20.3), "reach": 2.0, "wide": 0.6, "toward": Vector3(-0.3, 0.9, -21.5), "box": [-8.0, 0.0, -22.0, 7.4, 1.36, -21.05],
		"title": "Five waters", "text": "The water comes in at the far end and is handed down. The bowls go the other way.\n\nThe first is for the barley, the second for the butter, the third for the soap, the fourth to be sure. Nobody can say what the fifth is for."},
	{"kind": "look", "id": "loaves", "name": "Loaves on their boards", "say": "Look at the loaves", "sub": "Ten to a board, ten boards", "p": Vector3(4.6, 1.5, 11.55), "reach": 2.0, "toward": Vector3(4.6, 1.35, 10.65), "box": [2.2, 0.34, 10.4, 5.85, 2.08, 10.9],
		"title": "Ninety-nine", "text": "Ten boards, ten to a board, and ninety-nine loaves.\n\nOne has always gone by the time they are counted. They have stopped asking, and bake a hundred."},
	{"kind": "look", "id": "again", "name": "A small pot", "say": "Look at the small pot", "sub": "It stands nearest to the door", "p": Vector3(-10.92, 1.4, -3.80), "reach": 1.9, "toward": Vector3(-11.76, 1.02, -3.74), "box": [-12.0, 0.88, -3.96, -11.52, 1.22, -3.50],
		"title": "The same bowl", "text": "A pot with a lid, for whoever comes back with the same bowl. It is never quite empty.\n\nThere are four things in this house that nobody counts. This is one."},
	{"kind": "look", "id": "eight", "name": "Eight bowls with lids", "say": "Look at the eight bowls", "sub": "On a frame with straps", "p": Vector3(-10.85, 1.4, 6.5), "reach": 1.9, "toward": Vector3(-11.75, 1.2, 6.6), "box": [-12.0, 0.88, 6.18, -11.45, 1.60, 7.02],
		"title": "For one", "text": "Eight bowls, black, with lids, on a frame that goes on somebody's back. They are filled last, so as to be hottest, and go up the hill at noon.\n\nThey are for one person. They come down again at night, all eight, clean."},
	{"kind": "look", "id": "pegs", "name": "Six pegs", "say": "Look at the aprons", "sub": "There are five", "p": Vector3(-4.95, 1.5, -4.95), "reach": 2.0, "toward": Vector3(-6.2, 1.4, -6.2), "box": [-7.1, 0.80, -7.1, -5.35, 1.92, -5.35],
		"title": "Five aprons", "text": "The sixth has gone up to the spring, on somebody, to see why the water was late.\n\nThat was in the autumn. The water came back by itself."},
]

const HOLDS := [
	{"is": "basket", "id": "kit.eight", "p": Vector3(-11.76, 0.90, 5.62), "yaw": 90.0, "w": 0.44, "d": 0.32, "h": 0.26, "name": "What goes up with the eight", "sub": "It is packed before the tables are laid", "says": "Oil for one lamp, butter, tea. On the first cold day of the year, socks.",
		"in": [{"name": "In the basket", "sub": "Somebody up the hill will count them", "with": [["butter", 1], ["tea", 1], ["lamp", 1], ["apricots", 2]]}]},
]
const LIES := [
	["cheese", -11.74, 0.90, 3.82, 20.0, "For whoever was up before the clapper", 2],
	["bun", 2.42, 0.83, 12.88, 30.0, "From the Hands' bakery. It is here to be studied", 1],
	["herbs", 4.86, 0.55, -18.80, 80.0, "The healers will send for them", 1],
]

const HINTS := {
	"Stir": {"kind": "use", "id": "stir", "name": "A paddle as long as an oar", "sub": "Right down, and round", "box": [6.2, 0.60, -3.85, 7.98, 2.02, -2.05]},
	"Hold a hand over the sand": {"kind": "use", "id": "jump", "name": "Barley in hot sand", "sub": "It jumps", "box": [-3.95, 0.78, 6.02, -1.88, 1.12, 8.07]},
	"Lift the lid": {"kind": "use", "id": "tinder", "name": "A tinderbox", "sub": "Beside the wood", "box": [-2.30, 0.45, -6.92, -1.96, 0.56, -6.60]},
	"Tap the rim": {"kind": "use", "id": "tap", "name": "A ladle in a pot", "sub": "It is how the house is told", "box": [5.9, 0.70, 1.9, 7.9, 1.45, 3.9]},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	for q: Array in [["m.tvk", 0.15, 0.42, Vector4(44.5, 52.5, 0.80, 0.0)], ["m.tvl", 0.13, 0.35, Vector4(0, 1, 0, 0)]]:      # (the ninth cone, and the low vaults)
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_table_tile.gdshader")
		for t: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
			s.set_shader_parameter(t[0], m.call("tex", "brick.buff", t[1]))
		var a: Color = m.call("avg", "brick.buff")
		s.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
		s.set_shader_parameter("b", q[1])
		s.set_shader_parameter("smoke", q[2])
		s.set_shader_parameter("soot", q[3])
		m.call("add", q[0], {"mat": s, "gi": Color(0.34, 0.20, 0.10) if q[0] == "m.tvk" else Color(0.52, 0.33, 0.17)})
	LsMats.variant(m, "m.brickr", "m.brickr.fire", {"tint": "ecc294", "gain": 0.98, "sat": 0.40, "tile": 1.7})
	LsMats.variant(m, "m.brick", "m.brick.leg", {"tile": 0.95, "tint": "f0cc9c", "gain": 0.82, "nscale": 0.7})
	LsMats.variant(m, "m.bricks", "m.soot", {"tint": "a89888", "gain": 0.20, "sat": 0.4, "rough_add": 0.2})
	LsMats.variant(m, "m.bricks", "m.back", {"tint": "c0a890", "gain": 0.21, "sat": 0.30, "rough_add": 0.15})
	LsMats.variant(m, "m.cone", "m.hood", {"tint": "f4d0ac", "gain": 0.94, "sat": 0.50})
	LsMats.variant(m, "m.terra", "m.terra.rim", {"tint": "f0d0b0", "gain": 0.66, "sat": 0.46})
	LsMats.variant(m, "f.brick", "f.brick.fire", {"tint": "f8e2cc", "gain": 1.15, "sat": 0.58})
	m.call("add", "m.wicker", {"lib": "fibre.wicker", "tile": 0.55, "tint": "ead0a4", "gain": 1.0, "nscale": 0.9, "both": true})
	m.call("add", "m.sack", {"lib": "cloth.weave.burlap", "tile": 0.085, "tint": "e6c898", "gain": 2.1, "nscale": 0.8, "rough_add": 0.15, "spec": 0.1, "macro_k": 0.35, "both": true})      # (twenty-eight threads to the tile: three millimetres a thread)
	var heap := ShaderMaterial.new()
	heap.shader = load("res://longsong/shaders/ls_kitchen_heap.gdshader")
	m.call("add", "m.grain", {"mat": heap, "gi": Color(0.55, 0.42, 0.24)})
	LsMats.variant(m, "m.gran", "m.gran.worn", {"rough_mul": 0.55, "nscale": 0.4, "gain": 1.1})
	LsMats.variant(m, "m.timb", "m.wood.raw", {"tint": "d8b48c", "gain": 1.0, "nscale": 1.1})
	LsMats.variant(m, "m.hone", "m.hone.fire", {"tint": "ecd6b4", "gain": 0.82})
	LsMats.variant(m, "m.lime", "m.lime.flour", {"tint": "fff4e2", "gain": 1.0})
	LsMats.variant(m, "c.white", "c.linen", {"tint": "f0e6d2", "gain": 0.92})
	LsMats.variant(m, "f.flag", "f.flag.scull", {"tint": "e8d2b4", "gain": 1.7, "rough_mul": 0.42, "nscale": 0.8, "tile": 1.7, "slab": Vector2(0.84, 0.60), "joint": 0.008, "joint_col": Vector3(0.09, 0.075, 0.06)})
	LsMats.variant(m, "f.brick", "f.brick.flour", {"tint": "f4e0ca", "gain": 1.32, "sat": 0.42})
	LsMats.variant(m, "m.pale", "m.pale.bowl", {"tint": "f0c890", "gain": 0.88, "sat": 1.1, "tile": 0.5})
	LsMats.variant(m, "m.lime", "m.lime.smoke", {"tint": "ecdcc0", "gain": 0.80})
	LsMats.variant(m, "f.flag", "f.flag.fire", {"tint": "f2d0a4", "gain": 2.0, "rough_mul": 0.70, "tile": 1.7, "slab": Vector2(0.92, 0.66), "joint": 0.008, "joint_col": Vector3(0.09, 0.075, 0.06)})
	LsMats.variant(m, "m.timb", "m.timb.wax", {"tint": "e2a874", "gain": 1.05, "rough_mul": 0.58, "rough_add": 0.04, "nscale": 0.35})
	LsMats.variant(m, "m.brass", "m.brass.cop", {"tint": "f0a070", "gain": 0.95, "rough_add": 0.06})
	LsMats.variant(m, "m.brass2", "m.brass.cop2", {"tint": "f0a070", "gain": 0.95, "rough_add": 0.06})
	m.call("add", "m.ash", {"lib": "ash.hearth", "tile": 1.3, "tint": "f2ece4", "gain": 0.95, "sat": 0.4, "nscale": 0.9, "macro_k": 0.2, "spec": 0.15})
	var gl := ShaderMaterial.new()      # (small tiles, glazed with honey: where it splashes)
	gl.shader = load("res://longsong/shaders/ls_cells_tile.gdshader")
	for q: Array in [["s", 0.115], ["jw", 0.0055], ["bond", 0.5], ["pale", Vector3(0.62, 0.42, 0.19)], ["deep", Vector3(0.36, 0.17, 0.05)], ["odd", Vector3(0.10, 0.17, 0.10)], ["few", 21.0], ["rim", Vector3(0.40, 0.22, 0.11)]]:
		gl.set_shader_parameter(q[0], q[1])
	m.call("add", "m.ash.raked", {"lib": "ash.hearth", "tile": 0.62, "tint": "d8ccc0", "gain": 0.42, "sat": 0.4, "nscale": 1.2, "macro_k": 0.3, "spec": 0.1})
	m.call("add", "m.tile.fire", {"mat": gl, "gi": Color(0.50, 0.31, 0.13)})
	m.call("add", "m.crust", {"lib": "food.crust", "tile": 0.36, "tint": "ffe2bc", "gain": 0.86, "sat": 0.95, "nscale": 0.9, "macro_k": 0.2, "spec": 0.15, "rough_add": 0.1})
	m.call("add", "m.wood.end", {"lib": "wood.endgrain", "tile": 0.34, "tint": "ffe6c2", "gain": 1.45, "sat": 0.9, "nscale": 0.8, "macro_k": 0.3, "spec": 0.15})
	for q: Array in [["m.porr", "faeedc", 1.80], ["m.flour", "fdf6ea", 1.72], ["m.dough", "f6e6c6", 1.50], ["m.heart", "cfe08e", 1.35], ["m.broth", "a8743a", 0.90], ["m.rind", "ecd094", 1.30], ["m.root", "e88a3c", 1.25], ["m.rootw", "f2e4ca", 1.60], ["m.rootr", "94303a", 0.80], ["m.leafy", "7c9a4c", 0.80]]:
		m.call("add", q[0], {"lib": "plaster.white_stucco_02", "tile": 0.8, "tint": q[1], "gain": q[2], "calm": 0.4, "nscale": 0.18 if q[0] in ["m.porr", "m.flour", "m.dough", "m.broth"] else 0.5, "macro_k": 0.35, "rough_mul": 1.0, "spec": 0.25})
	for q: Array in [["m.grit", "f0d6b0", 1.45, 0.55, 0.30], ["m.tea", "6a452c", 0.85, 0.5, 0.20]]:
		m.call("add", q[0], {"lib": "ground.gravelly_sand", "tile": q[4], "tint": q[1], "gain": q[2], "sat": q[3], "nscale": 0.9, "rough_mul": 1.0, "macro_k": 0.25, "spec": 0.2})
	var st := ShaderMaterial.new()
	st.shader = load("res://longsong/shaders/ls_table_steam.gdshader")
	m.call("add", "m.steam", {"mat": st, "cast": false, "gi": Color(0, 0, 0)})
	var wt := ShaderMaterial.new()
	wt.shader = load("res://sanctum/shaders/sn_water.gdshader")
	wt.set_shader_parameter("ripple", 0.010)
	wt.set_shader_parameter("scale", 1.7)
	wt.set_shader_parameter("rough", 0.05)
	m.call("add", "water.b", {"mat": wt, "gi": Color(0.02, 0.03, 0.04), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(-9.4, 0.1, 0.0), -90.0])
	_floor(k)
	_walls(k)
	_ribs(k)
	_web(k)
	_lantern(k)
	_vessels(k)
	_hoods(k)
	var hi := Kit.new()
	var lo := Kit.new()
	_hearths(k, hi, lo)
	_arches(k, z)
	_middle(k)
	_hatch(k, z)
	TAB.apart(k, z, ".bak", func() -> void: _bake(k, z))
	TAB.apart(k, z, ".scu", func() -> void: _scull(k, z))
	_burn(z, hi, lo)
	_light(k, m, z)
	_do(k, z, _grains(z))


static func box2(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


## how far from the middle the ninth cone is, at a height: it stands, and then leans more and more, and is still steep where it ends
static func lean(y: float) -> float:
	return R - (R - RL) * pow(clampf((y - SPR) / (TOP - SPR), 0.0, 1.0), 1.62)


## the wall's frame at an azimuth: x along it (to the right of whoever looks at it), z out of it to the middle of the room
static func side(az: float, r := R) -> Transform3D:
	var a := deg_to_rad(az)
	return Transform3D(Basis(Vector3.UP, P.face(az + 180.0)), Vector3(sin(a) * r, 0, -cos(a) * r))


static func round_(step := 7.5) -> M.Bow:
	return M.Bow.new(Vector2.ZERO, R, 22.5, 382.5, true, step)


const DOORS := [{"az": 360.0, "w": 1.8, "h": 2.5, "rise": 1.4, "nosill": true, "n": 22}, {"az": 180.0, "w": 1.6, "h": 2.5, "rise": 1.4, "nosill": true, "n": 22}, {"az": 270.0, "w": 2.4, "h": 2.8, "rise": 1.6, "nosill": true, "n": 24}]


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit) -> void:
	k.band("f.flag.fire", P._disc(R + 0.02, 48), P._disc(4.72, 48), 0.0)
	k.band("m.hone.fire", P._disc(4.72, 48), P._disc(4.46, 48), 0.002)
	k.band("f.brick.fire", P._disc(4.46, 48), P._disc(2.36, 48), 0.0)
	k.band("m.hone.fire", P._disc(2.36, 48), P._disc(2.10, 48), 0.002)
	k.flat("f.brick.fire", P._disc(2.10, 48), 0.0)
	for j in 8:      # a line of stone from every pair of legs to the middle, worn hollow by whoever walks along it
		k.push(side(45.0 * j))
		k.flat("m.hone.fire", box2(-0.17, -0.02, 0.17, R - 4.70), 0.004)
		k.pop()
	k.sol_floor(P._disc(R + 0.7, 32), 0.0, 0.6)


# ------------------------------------------------------------------ the wall
static func _walls(k: Kit) -> void:
	var run := round_()
	var ops: Array = DOORS.duplicate()
	ops.append({"az": 90.0, "w": 2.24, "h": 3.4, "rise": 2.5, "n": 26, "deep": 0.50, "fill": "m.mosab", "fill_d": 0.50, "nosill": true, "shut": true})
	for az: float in [45.0, 135.0, 225.0, 315.0]:
		ops.append({"az": az, "w": 2.24, "h": 3.4, "rise": 2.5, "n": 26, "deep": 0.50, "fill": "m.lime.smoke", "fill_d": 0.50, "nosill": true, "shut": true})
	M.wall(k, "m.lime.smoke", run, T, 0.0, SPR, ops, {"revkey": "m.lime.smoke", "sillkey": "m.hone.fire"})
	for op: Dictionary in ops:
		M.band(k, "m.mold", run, op, 0.0, 0.09, -0.05, 0.0)
	for j in 8:      # what stands behind each fire: brick, and what eight hundred years have done to it; behind the eighth, whitewash
		var az := 22.5 + 45.0 * j
		var back := "m.lime.flour" if j == EIGHTH else "m.back"
		M.wall(k, back, M.Bow.new(Vector2.ZERO, R - 0.03, az - 9.9, az + 9.9, true, 3.3), 0.02, 0.36, 2.66, [], {"solid": false})
		k.push(side(az))      # (and over the cheeks, as far as the hood's inner skin: from the side one looks in there)
		for e: float in [-1.0, 1.0]:
			var was: Array = []
			for i in 7:
				var y := lerpf(HY0 - 0.02, 2.66, i / 6.0)
				var row: Array = []
				for x: float in [1.436, maxf(1.437, hood(0.03, (y - HY0) / (HY1 - HY0), 0.03).x)]:
					var d := sqrt((R - 0.03) * (R - 0.03) - x * x)
					row.append([Vector3(e * x, y, R - d), Vector3(-e * x, 0, d).normalized(), Vector2(e * x + 1.446, -y)])
				if i > 0:
					var q: Array = [was[0], was[1], row[1], row[0]] if e > 0.0 else [was[1], was[0], row[0], row[1]]
					M.q4(k, back, q.map(func(v: Array) -> Vector3: return v[0]), q.map(func(v: Array) -> Vector3: return v[1]), q.map(func(v: Array) -> Vector2: return v[2]))
				was = row
		k.pop()
	for j in 8:      # a floor in each niche
		if j in [0, 4, 6]:
			continue
		k.push(side(45.0 * j))
		k.flat("m.hone.fire", box2(-1.14, -0.52, 1.14, 0.03), 0.003)
		k.pop()


# ------------------------------------------------------------------ the ribs
## a bar up the ninth cone at an azimuth, from y0 to y1: profile points (across, out of the wall), as shares of w and d there
static func _bar(k: Kit, key: String, az: float, y0: float, y1: float, w0: float, w1: float, d0: float, d1: float, prof: PackedVector2Array, n := 14) -> void:
	var a := deg_to_rad(az)
	var out := Vector3(sin(a), 0, -cos(a))
	var side_ := Vector3(cos(a), 0, sin(a))
	var acc := 0.0
	var was: Array = []
	var m := prof.size()
	var us := PackedFloat32Array([0.0])
	for j in m - 1:
		us.append(us[j] + prof[j].distance_to(prof[j + 1]) * 0.3)
	for i in n + 1:
		var t := i / float(n)
		var y := lerpf(y0, y1, t)
		var r := lean(y)
		var dr := (lean(y + 0.02) - lean(y - 0.02)) / 0.04
		var up := (out * dr + Vector3.UP).normalized()
		var nn := side_.cross(up)
		if nn.dot(out) > 0.0:
			nn = -nn
		var c := out * r + Vector3(0, y, 0)
		var w := lerpf(w0, w1, t)
		var d := lerpf(d0, d1, t)
		var row: Array = []
		for q: Vector2 in prof:
			row.append(c + side_ * q.x * w + nn * q.y * d)
		if i > 0:
			acc += c.distance_to(was[0])
		if i > 0:
			for j in m - 1:
				var e := (prof[j + 1] - prof[j]) * Vector2(w, d)
				var f := Vector2(-e.y, e.x).normalized()
				var n1 := side_ * f.x + nn * f.y
				var n0: Vector3 = side_ * f.x + (was[2] as Vector3) * f.y
				var pr: Array = was[1]
				M.q4(k, key, [pr[j], pr[j + 1], row[j + 1], row[j]], [n0, n0, n1, n1], [Vector2(us[j], -float(was[3])), Vector2(us[j + 1], -float(was[3])), Vector2(us[j + 1], -acc), Vector2(us[j], -acc)])
		was = [c, row, nn, acc]


static func _ribs(k: Kit) -> void:
	var run := round_()
	var leg := FORK.merged({"n": 28})
	for j in 8:
		var op := leg.merged({"az": 45.0 * (j if j > 0 else 8)})
		M.band(k, "m.brick.leg", run, op, 0.0, 0.10, -FD * 0.62, 0.0)
		M.band(k, "m.brickr.fire", run, op, 0.10, 0.10 + FW, -FD, 0.0)
		_bar(k, "m.brickr.fire", 45.0 * j, float(FORK["h"]) + 0.22, TOP + 0.05, 0.46, 0.22, FD, 0.20, PackedVector2Array([Vector2(-0.5, -0.2), Vector2(-0.5, 0.75), Vector2(-0.32, 1.0), Vector2(0.32, 1.0), Vector2(0.5, 0.75), Vector2(0.5, -0.2)]), 18)
		k.push(side(45.0 * j))
		for e: float in [-1.0, 1.0]:      # what each leg stands on
			k.bx("m.hone.fire", e * 1.72 - 0.27, 0.0, -0.10, e * 1.72 + 0.27, 0.34, FD + 0.10, 0.03, "b")
			k.sol_box(e * 1.72 - 0.27, 0.0, -0.10, e * 1.72 + 0.27, 2.0, FD + 0.06)
		k.pop()


# ------------------------------------------------------------------ the ninth cone
static func _web(k: Kit) -> void:
	var n := 16
	var ys: Array = []
	var acc: Array = [0.0]
	for i in n + 1:
		ys.append(lerpf(SPR, TOP, pow(i / float(n), 0.92)))
		if i > 0:
			acc.append(acc[i - 1] + Vector2(lean(ys[i]) - lean(ys[i - 1]), float(ys[i]) - float(ys[i - 1])).length())
	for j in 8:
		var mid := 45.0 * j + 22.5
		for c in 6:
			var a0 := mid - 22.5 + 7.5 * c
			var a1 := a0 + 7.5
			for i in n:
				var p: Array = []
				var nn: Array = []
				var uv: Array = []
				for q: Array in [[a0, i], [a1, i], [a1, i + 1], [a0, i + 1]]:
					var a := deg_to_rad(q[0])
					var y: float = ys[q[1]]
					var r := lean(y)
					var dr := (lean(y + 0.02) - lean(y - 0.02)) / 0.04 if y > SPR + 0.03 else 0.0
					var out := Vector3(sin(a), 0, -cos(a))
					p.append(out * r + Vector3(0, y, 0))
					nn.append((-out + Vector3.UP * dr).normalized())
					uv.append(Vector2(deg_to_rad(float(q[0]) - mid) * r, -float(acc[q[1]])))
				M.q4(k, "m.tvk", p, nn, uv)
	# a string of stone where it begins, broken at every hood and rib by what stands before it
	var ring := PackedVector2Array()
	for j in 96:
		var a := TAU * j / 96.0
		ring.append(Vector2(sin(a), -cos(a)) * R)
	k.lathe("m.hone.fire", PackedVector2Array([Vector2(R + 0.02, SPR - 0.10), Vector2(R - 0.07, SPR - 0.07), Vector2(R - 0.10, SPR), Vector2(R - 0.07, SPR + 0.05), Vector2(R + 0.02, SPR + 0.07)]), 96, 0.0, TAU, true)
	# what the sun sees of it (from within one sees only its inside)
	var skin := PackedVector2Array()
	for i in 9:
		var y := lerpf(TOP + 0.1, SPR, i / 8.0)
		skin.append(Vector2(lean(y) + 0.45, y))
	k.lathe("m.bricks", skin, 32)


# ------------------------------------------------------------------ the lantern
static func _lantern(k: Kit) -> void:
	k.lathe("m.hone.fire", PackedVector2Array([Vector2(RL + 0.16, TOP - 0.24), Vector2(RL - 0.02, TOP - 0.20), Vector2(RL - 0.10, TOP - 0.06), Vector2(RL - 0.10, TOP + 0.10), Vector2(RL + 0.02, TOP + 0.16), Vector2(RL + 0.10, TOP + 0.18)]), 40, 0.0, TAU, true)
	k.lathe("m.brassd", PackedVector2Array([Vector2(RL - 0.09, TOP - 0.02), Vector2(RL - 0.13, TOP), Vector2(RL - 0.13, TOP + 0.03), Vector2(RL - 0.09, TOP + 0.05)]), 40, 0.0, TAU, true)
	k.lathe("p.sky", PackedVector2Array([Vector2(RL + 0.08, TOP + 0.16), Vector2(RL + 0.08, TOP + 1.26)]), 32, 0.0, TAU, true)
	for j in 16:
		var a := TAU * j / 16.0
		k.push(k.at(Vector3(sin(a) * (RL + 0.04), 0, -cos(a) * (RL + 0.04)), -a))
		k.bx("m.beamd", -0.035 if j % 2 else -0.06, TOP + 0.14, -0.05, 0.035 if j % 2 else 0.06, TOP + 1.30, 0.05, 0.0, "tb")
		k.pop()
	k.lathe("m.beamd", PackedVector2Array([Vector2(RL + 0.12, TOP + 1.22), Vector2(RL - 0.04, TOP + 1.24), Vector2(RL - 0.04, TOP + 1.34), Vector2(0.10, TOP + 2.05), Vector2(0.0, TOP + 2.08)]), 32, 0.0, TAU, true)
	k.lathe("m.tile", PackedVector2Array([Vector2(RL + 0.40, TOP + 1.22), Vector2(0.0, TOP + 2.30)]), 24)


# ------------------------------------------------------------------ the eight hoods
## a point of a hood: u from 0 to 1 round it (right to left), t from 0 (its rim) to 1, in: drawn in by so much
static func hood(u: float, t: float, in_ := 0.0) -> Vector3:
	var e := pow(1.0 - t, 2.1)
	var w := 0.24 + (HW - 0.24) * e - in_
	var d := 0.22 + (HD - 0.22) * e - in_
	var y := lerpf(HY0, HY1, t)
	var a := lerpf(-0.10, PI + 0.10, u)
	return Vector3(cos(a) * w, y, R - lean(y) + sin(a) * d)


static func _hood(k: Kit, key: String, within: String) -> String:
	var nm := "kit_hood_%s" % within.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var N := 22
	var L := 14
	for inside in 2:
		var in_ := 0.05 * inside
		if inside == 1:      # (black, and nobody can put their head in)
			L = 7
		for i in L:
			var t0 := pow(i / float(L), 1.25)
			var t1 := pow((i + 1) / float(L), 1.25)
			for j in N:
				var q: Array = []
				var nn: Array = []
				var uv: Array = []
				for c: Array in [[j, t0], [j + 1, t0], [j + 1, t1], [j, t1]]:
					var u := float(c[0]) / N
					var t: float = c[1]
					var v := hood(u, t, in_)
					var du := hood(u + 0.004, t, in_) - hood(u - 0.004, t, in_)
					var dt := hood(u, minf(1.0, t + 0.004), in_) - hood(u, maxf(0.0, t - 0.004), in_)
					var n := du.cross(dt).normalized()
					if n.dot(Vector3(v.x, 0.0, v.z - (R - lean(v.y)) + 0.05)) < 0.0:
						n = -n
					q.append(v)
					nn.append(n if inside == 0 else -n)
					uv.append(Vector2(u * 6.75, -Vector2(6.4 * t, 2.0 * (1.0 - pow(1.0 - t, 2.1))).length()))
				M.q4(p, key if inside == 0 else within, q, nn, uv)
	# its rim: a roll of clay, a tyre of iron that holds it together, and what is between its two skins
	var rim := PackedVector3Array()
	var tyre: Array = [PackedVector3Array(), PackedVector3Array()]
	for j in N + 1:
		var u := j / float(N)
		rim.append(hood(u, 0.0, 0.025) + Vector3(0, -0.01, 0))
		tyre[0].append(hood(u, 0.012, -0.012))
		tyre[1].append(hood(u, 0.034, -0.012))
	p.tube("m.terra.rim", rim, 0.062, 8)
	p.sheet("m.iron2", tyre, false, 1.0, true)
	# the flue
	var fl := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 13:
		var y := lerpf(HY1 - 0.5, TOP - 0.02, j / 12.0)
		fl.append(Vector3(0, y, R - lean(y) + 0.02))
		rr.append(lerpf(0.25, 0.165, j / 12.0))
	p.tube("m.terrad", fl, rr, 12)
	p.lathe_at("m.terra.rim", Vector2(0, R - lean(HY1 - 0.2) + 0.03), PackedVector2Array([Vector2(0.24, HY1 - 0.34), Vector2(0.31, HY1 - 0.30), Vector2(0.33, HY1 - 0.22), Vector2(0.31, HY1 - 0.14), Vector2(0.23, HY1 - 0.10)]), 16)
	return nm


static func _hoods(k: Kit) -> void:
	var c := k.part("kit_cheek", 0.0)      # what carries it, on either side: brick, stepping out
	c.push(c.at(Vector3.ZERO, -PI * 0.5))
	P.slab(c, "m.brickr.fire", PackedVector2Array([Vector2(-0.1, 0.0), Vector2(0.52, 0.0), Vector2(0.54, 0.80), Vector2(0.62, 1.25), Vector2(0.80, 1.68), Vector2(1.16, HY0 - 0.02), Vector2(-0.1, HY0 - 0.02)]), -0.12, 0.12)
	c.pop()
	c.bx("m.hone.fire", -0.16, 0.0, -0.1, 0.16, 0.20, 0.60, 0.02, "nb")
	c.sol_box(-0.13, 0.0, -0.1, 0.13, HY0, 0.6)
	_hearth(k, "kit_hearth", "m.ash", "m.soot")
	_hearth(k, "kit_hearth8", "m.hone.fire", "m.hone.fire")
	for j in 8:
		k.push(side(22.5 + 45.0 * j))
		k.put(_hood(k, "m.hood", "m.lime.flour" if j == EIGHTH else "m.soot"), k.at(Vector3.ZERO))
		k.put("kit_hearth8" if j == EIGHTH else "kit_hearth", k.at(Vector3.ZERO))
		for e: float in [-1.0, 1.0]:
			k.put("kit_cheek", k.at(Vector3(e * 1.50, 0, 0)))
		k.pop()


## a hearth (part): a half round of brick with a lip of stone
static func _hearth(k: Kit, nm: String, floor_: String, within: String) -> void:
	var h := k.part(nm, 0.0)
	var o := PackedVector2Array()
	var i := PackedVector2Array()
	for j in 21:
		var a := PI * j / 20.0
		o.append(Vector2(cos(a) * 1.34, sin(a) * 1.58))
		i.append(Vector2(cos(a) * 1.16, sin(a) * 1.38))
	var ob := o.duplicate()
	ob.append(Vector2(-1.34, -0.1))
	ob.append(Vector2(1.34, -0.1))
	var ib := i.duplicate()
	ib.append(Vector2(-1.16, -0.1))
	ib.append(Vector2(1.16, -0.1))
	h.prism("m.brickr.fire", Kit.scaled(ob, 0.97), 0.0, 0.36, {"top": false})
	h.prism("m.hone.fire", ob, 0.36, 0.46, {"top": false, "bot": true})
	h.band("m.hone.fire", ob, ib, 0.46)
	h.prism(within, ib, 0.40, 0.46, {"in": true, "top": false})
	h.flat(floor_, ib, 0.415)
	h.sol_hull(PackedVector3Array(Array(ob).map(func(q: Vector2) -> Vector3: return Vector3(q.x, 0, q.y)) + Array(ob).map(func(q: Vector2) -> Vector3: return Vector3(q.x, 0.46, q.y))))


# ------------------------------------------------------------------ the vessels
static func _ware(k: Kit, nm: String) -> String:
	var id := "w_" + nm
	if not k.has_part(id):
		Wares.draw(nm, k.part(id, 30.0))
	return id


## a card with steam on it (part), its foot at y 0
static func _steam(k: Kit, w: float, h: float) -> String:
	var nm := "kit_steam_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0)]
	if not k.has_part(nm):
		var p := k.part(nm, 40.0)
		k.shadeless(nm)
		p.pid = 0
		p.panel("m.steam", Vector3(-w * 0.5, 0, 0), Vector3(w * 0.5, 0, 0), Vector3(w * 0.5, h, 0), Vector3(-w * 0.5, h, 0), Vector3.BACK, Vector2(0, 1))
	return nm


static func _vessels(k: Kit) -> void:
	var p := k.part("kit_cauldron", 0.0)      # iron, on three feet, a metre across with its ears
	p.lathe("m.iron2", PackedVector2Array([Vector2(0.0, 0.07), Vector2(0.24, 0.085), Vector2(0.41, 0.19), Vector2(0.465, 0.34), Vector2(0.44, 0.50), Vector2(0.445, 0.53), Vector2(0.50, 0.555), Vector2(0.50, 0.575), Vector2(0.44, 0.575), Vector2(0.415, 0.50), Vector2(0.43, 0.36)]), 30)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		p.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.30, 0.14, sin(a) * 0.30), Vector3(cos(a) * 0.37, 0.0, sin(a) * 0.37)]), 0.030, 6, true)
	for e: float in [-1.0, 1.0]:
		p.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(e * 0.47, 0.46, -0.09), Vector3(e * 0.60, 0.50, -0.09), Vector3(e * 0.60, 0.50, 0.09), Vector3(e * 0.47, 0.46, 0.09)]), 0.05, 4), 0.016, 7)
	p.sol_cyl(Vector3.ZERO, 0.50, 0.57)
	p = k.part("kit_trivet", 40.0)
	p.tube("m.iron", P.circle(0.33, 0.30, 24), 0.018, 6)
	p.tube("m.iron", P.circle(0.17, 0.30, 16), 0.012, 5)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.17, 0.30, sin(a) * 0.17), Vector3(cos(a) * 0.34, 0.295, sin(a) * 0.34), Vector3(cos(a) * 0.39, 0.0, sin(a) * 0.39)]), 0.018, 6, true)
	p = k.part("kit_stock", 60.0)      # a tall pot of copper
	p.lathe("m.brass.cop2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.26, 0.0), Vector2(0.285, 0.03), Vector2(0.285, 0.40), Vector2(0.285, 0.40), Vector2(0.300, 0.41), Vector2(0.300, 0.425), Vector2(0.272, 0.425), Vector2(0.268, 0.36)]), 28)
	for e: float in [-1.0, 1.0]:
		p.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(e * 0.28, 0.33, -0.07), Vector3(e * 0.36, 0.33, -0.07), Vector3(e * 0.36, 0.33, 0.07), Vector3(e * 0.28, 0.33, 0.07)]), 0.03, 4), 0.012, 6)
	p.flat("m.broth", P._disc(0.270, 24), 0.355)
	p = k.part("kit_lid", 50.0)
	p.lathe("m.brass.cop2", PackedVector2Array([Vector2(0.0, 0.05), Vector2(0.20, 0.035), Vector2(0.290, 0.012), Vector2(0.300, 0.0), Vector2(0.304, 0.004), Vector2(0.200, 0.044), Vector2(0.03, 0.060)]), 28)
	p.lathe("m.brass", PackedVector2Array([Vector2(0.03, 0.056), Vector2(0.012, 0.066), Vector2(0.012, 0.080), Vector2(0.030, 0.092), Vector2(0.024, 0.106), Vector2(0.0, 0.110)]), 14)
	p.tube("m.brass", P.circle(0.300, 0.005, 28), 0.0065, 6)
	p = k.part("kit_kettle", 0.0)      # the great one
	p.lathe("m.brass.cop2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.46, 0.11), Vector2(0.49, 0.30), Vector2(0.40, 0.55), Vector2(0.22, 0.68), Vector2(0.20, 0.73), Vector2(0.20, 0.73), Vector2(0.23, 0.75), Vector2(0.20, 0.79), Vector2(0.07, 0.85), Vector2(0.05, 0.89), Vector2(0.075, 0.93), Vector2(0.0, 0.96)]), 36)
	for y: float in [0.115, 0.52]:
		p.lathe("m.brass", PackedVector2Array([Vector2(0.455 if y < 0.3 else 0.405, y - 0.015), Vector2(0.478 if y < 0.3 else 0.425, y - 0.008), Vector2(0.478 if y < 0.3 else 0.420, y + 0.008), Vector2(0.462 if y < 0.3 else 0.398, y + 0.015)]), 36)
	var sp := Kit.bend(PackedVector3Array([Vector3(0.40, 0.20, 0), Vector3(0.66, 0.28, 0), Vector3(0.78, 0.66, 0), Vector3(0.90, 0.70, 0)]), 0.12, 6)
	var rr := PackedFloat32Array()
	for j in sp.size():
		rr.append(lerpf(0.090, 0.036, j / float(sp.size() - 1)))
	p.tube("m.brass.cop2", sp, rr, 12)
	p.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(-0.30, 0.58, 0), Vector3(-0.30, 1.16, 0), Vector3(0.30, 1.16, 0), Vector3(0.30, 0.58, 0)]), 0.22, 7), 0.024, 8)
	p.sol_cyl(Vector3.ZERO, 0.49, 0.9)
	p = k.part("kit_kettle1", 40.0)      # ... and those that go to the tables, a third as large
	p.lathe("m.brass.cop2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.122, 0.0), Vector2(0.166, 0.040), Vector2(0.176, 0.108), Vector2(0.144, 0.198), Vector2(0.079, 0.245), Vector2(0.072, 0.263), Vector2(0.083, 0.270), Vector2(0.066, 0.288), Vector2(0.014, 0.296), Vector2(0.010, 0.306), Vector2(0.017, 0.318), Vector2(0.0, 0.328)]), 20)
	p.lathe("m.brass", PackedVector2Array([Vector2(0.163, 0.036), Vector2(0.172, 0.040), Vector2(0.171, 0.046)]), 20)
	p.tube("m.brass.cop2", Kit.bend(PackedVector3Array([Vector3(0.144, 0.072, 0), Vector3(0.238, 0.101, 0), Vector3(0.281, 0.238, 0), Vector3(0.324, 0.252, 0)]), 0.043, 3), PackedFloat32Array([0.032, 0.029, 0.027, 0.025, 0.023, 0.021, 0.019, 0.017, 0.016, 0.015, 0.014, 0.013]).slice(0, Kit.bend(PackedVector3Array([Vector3(0.144, 0.072, 0), Vector3(0.238, 0.101, 0), Vector3(0.281, 0.238, 0), Vector3(0.324, 0.252, 0)]), 0.043, 3).size()), 8)
	p.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(-0.108, 0.209, 0), Vector3(-0.108, 0.418, 0), Vector3(0.108, 0.418, 0), Vector3(0.108, 0.209, 0)]), 0.079, 4), 0.0086, 6)
	p = k.part("kit_churn", 0.0)      # for the tea: as high as whoever works it
	p.lathe("m.timb.wax", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.125, 0.0), Vector2(0.135, 0.02), Vector2(0.118, 1.02), Vector2(0.118, 1.02), Vector2(0.092, 1.02), Vector2(0.090, 0.90)]), 20)
	for q: Array in [[0.05, 0.137], [0.34, 0.133], [0.66, 0.127], [0.98, 0.121]]:
		p.lathe("m.brass", PackedVector2Array([Vector2(q[1] - 0.004, q[0] - 0.030), Vector2(q[1] + 0.004, q[0] - 0.028), Vector2(q[1] + 0.002, q[0] + 0.028), Vector2(q[1] - 0.006, q[0] + 0.030)]), 20)
	p.lathe("m.timb", PackedVector2Array([Vector2(0.112, 1.00), Vector2(0.112, 1.035), Vector2(0.03, 1.045), Vector2(0.0, 1.045)]), 18)
	p.tube("m.pale", PackedVector3Array([Vector3(0, 1.0, 0), Vector3(0, 1.42, 0)]), 0.014, 7)
	p.tube("m.pale", PackedVector3Array([Vector3(-0.10, 1.42, 0), Vector3(0.10, 1.42, 0)]), 0.017, 7, true)
	p.sol_cyl(Vector3.ZERO, 0.14, 1.1)
	p = k.part("kit_tier", 60.0)      # one basket of a tower of them
	p.lathe("m.wicker", PackedVector2Array([Vector2(0.345, 0.0), Vector2(0.345, 0.115), Vector2(0.345, 0.115), Vector2(0.325, 0.115)]), 28)
	for y: float in [0.016, 0.100]:
		p.lathe("m.pale", PackedVector2Array([Vector2(0.342, y - 0.014), Vector2(0.354, y - 0.012), Vector2(0.354, y + 0.012), Vector2(0.342, y + 0.014)]), 28)
	p = k.part("kit_tlid", 60.0)
	p.lathe("m.wicker", PackedVector2Array([Vector2(0.355, 0.0), Vector2(0.350, 0.03), Vector2(0.22, 0.105), Vector2(0.05, 0.150), Vector2(0.0, 0.155)]), 28)
	p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(-0.05, 0.145, 0), Vector3(-0.04, 0.20, 0), Vector3(0.04, 0.20, 0), Vector3(0.05, 0.145, 0)]), 0.02, 3), 0.009, 5)
	p = k.part("kit_bucket", 40.0)
	p.lathe("m.timb", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.135, 0.0), Vector2(0.165, 0.30), Vector2(0.165, 0.30), Vector2(0.150, 0.30), Vector2(0.125, 0.03), Vector2(0.0, 0.03)]), 18)
	for q: Array in [[0.05, 0.142], [0.24, 0.161]]:
		p.lathe("m.iron", PackedVector2Array([Vector2(q[1] - 0.004, q[0] - 0.014), Vector2(q[1] + 0.003, q[0] - 0.013), Vector2(q[1] + 0.004, q[0] + 0.013), Vector2(q[1] - 0.004, q[0] + 0.014)]), 18)
	p.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(-0.165, 0.27, 0), Vector3(-0.17, 0.42, 0.10), Vector3(0.17, 0.42, 0.10), Vector3(0.165, 0.27, 0)]), 0.10, 5), 0.007, 5)
	p = k.part("kit_split", 26.0)      # a log, split in four
	var q4 := PackedVector2Array([Vector2(-0.055, -0.045), Vector2(0.050, -0.050), Vector2(0.052, 0.020), Vector2(0.010, 0.056), Vector2(-0.045, 0.040)])
	p.push(p.at(Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.prism("m.wood.raw", q4, -0.23, 0.23, {"top": true, "bot": true, "topkey": "m.wood.end", "botkey": "m.wood.end"})
	p.pop()
	p = k.part("kit_sack", 60.0)
	_sack(p)
	p.lathe("m.grain", PackedVector2Array([Vector2(0.244, 0.538), Vector2(0.15, 0.566), Vector2(0.0, 0.584)]), 20)
	p.sol_cyl(Vector3.ZERO, 0.27, 0.6)
	p = k.part("kit_flour", 60.0)
	_bag(p, "c.linen", [[0.0, 0.002], [0.16, 0.0], [0.230, 0.045], [0.262, 0.17], [0.258, 0.30], [0.215, 0.42], [0.125, 0.505], [0.060, 0.545], [0.052, 0.570], [0.075, 0.605], [0.115, 0.655], [0.060, 0.640], [0.0, 0.610]], 1.6)
	p.tube("m.rope", P.circle(0.058, 0.558, 14), 0.010, 5)
	p.sol_cyl(Vector3.ZERO, 0.25, 0.6)
	p = k.part("kit_loaf", 34.0)      # round, floured, cut with a wheel before it goes in
	p.lathe("m.crust", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.105, 0.0), Vector2(0.138, 0.022), Vector2(0.138, 0.050), Vector2(0.105, 0.085), Vector2(0.0, 0.104)]), 14)
	for j in 4:
		var a := PI * j / 4.0
		var w := Vector3(-sin(a), 0, cos(a)) * 0.0050
		for e: float in [-1.0, 1.0]:
			var o := Vector3(cos(a) * 0.112 * e, 0.0815, sin(a) * 0.112 * e)
			p.quad("m.flour", o - w, o + w, Vector3(0, 0.1065, 0) + w, Vector3(0, 0.1065, 0) - w, Vector3(cos(a) * e * 0.2, 1, sin(a) * e * 0.2))
	p = k.part("kit_dough", 34.0)
	p.lathe("m.dough", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.095, 0.0), Vector2(0.118, 0.020), Vector2(0.110, 0.052), Vector2(0.06, 0.080), Vector2(0.0, 0.086)]), 16)
	p = k.part("kit_ladle", 40.0)
	p.tube("m.timb.wax", PackedVector3Array([Vector3(0, 0.02, 0.0), Vector3(0, -0.46, 0.004), Vector3(0, -0.72, 0.012)]), PackedFloat32Array([0.011, 0.010, 0.009]), 6, true)
	p.push(p.at(Vector3(0, -0.78, 0.05)) * Transform3D(Basis(Vector3.RIGHT, 0.9), Vector3.ZERO))
	p.lathe("m.brass.cop2", PackedVector2Array([Vector2(0.0, -0.055), Vector2(0.045, -0.045), Vector2(0.070, -0.018), Vector2(0.078, 0.010)]), 14)
	p.pop()
	p = k.part("kit_herb", 40.0)      # a bunch of something, head down
	for j in 15:
		var a := TAU * j / 15.0 * 4.0
		var s := 0.025 + 0.045 * float(j % 4) / 3.0
		p.tube("m.leafy", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(cos(a) * s * 0.5, -0.14, sin(a) * s * 0.5), Vector3(cos(a) * s * 1.5, -0.30 - 0.05 * (j % 3), sin(a) * s * 1.5)]), PackedFloat32Array([0.004, 0.012, 0.006]), 4, true)
	p.tube("m.rope", PackedVector3Array([Vector3(0, 0.10, 0), Vector3(0, -0.02, 0)]), 0.004, 4)
	p.lathe("m.rope", PackedVector2Array([Vector2(0.010, 0.005), Vector2(0.016, -0.01), Vector2(0.016, -0.03), Vector2(0.010, -0.045)]), 8)
	p = k.part("kit_braid", 40.0)      # ... and of something red
	for j in 20:
		var a := j * 2.4
		var y := -0.05 - 0.030 * j
		p.push(p.at(Vector3(cos(a) * 0.030, y, sin(a) * 0.030), -a) * Transform3D(Basis(Vector3.BACK, 0.75), Vector3.ZERO))
		p.ball("m.rootr", Vector3(0.0, -0.030, 0), 0.0115, 6, 3.2)
		p.pop()
	p.tube("m.rope", PackedVector3Array([Vector3(0, 0.10, 0), Vector3(0, -0.66, 0)]), 0.008, 5)
	p = k.part("kit_sieve", 40.0)
	p.lathe("m.pale", PackedVector2Array([Vector2(0.40, 0.0), Vector2(0.42, 0.0), Vector2(0.42, 0.0), Vector2(0.42, 0.10), Vector2(0.42, 0.10), Vector2(0.40, 0.10), Vector2(0.40, 0.10), Vector2(0.40, 0.0)]), 30)
	p.flat("m.wicker", P._disc(0.402, 30), 0.012)
	p.flat("m.wicker", P._disc(0.402, 30), 0.008, false)


## a sack of barley, open: it stands on its two sewn corners, is widest where the weight is, and its mouth has been rolled down, so that the cloth hangs in pleats under the
## roll. Two stripes of madder are woven down each side: the house's sacks go to the valley, and come back.
static func _sack(p: Kit) -> void:
	var prof := [[0.0, 0.004, 0.0, 0.0], [0.20, 0.0, 0.0, 0.0], [0.264, 0.016, 0.0, 0.0], [0.292, 0.070, 0.0, 0.0], [0.301, 0.150, 0.012, 0.0], [0.295, 0.250, 0.030, 0.0], [0.280, 0.350, 0.055, 0.1],
		[0.262, 0.440, 0.085, 0.4], [0.248, 0.502, 0.105, 0.9], [0.266, 0.508, 0.070, 1.0], [0.285, 0.534, 0.050, 1.0], [0.286, 0.563, 0.050, 1.0], [0.268, 0.586, 0.055, 1.0], [0.248, 0.584, 0.055, 1.0], [0.236, 0.555, 0.040, 0.9], [0.233, 0.520, 0.0, 0.6]]      # [radius, height, how deep a pleat is, how much of the roll's unevenness]
	var cols: Array = []      # [angle, what is woven from here on]
	for side_ in 2:
		var o := PI * side_
		for a: float in [0.0, 0.21, 0.42, 0.63, 0.84, 1.05]:
			cols.append([o + a, "m.sack"])
		for q: Array in [[1.22, "c.maro"], [1.29, "m.sack"], [1.37, "c.maro"], [1.44, "m.sack"]]:
			cols.append([o + float(q[0]), q[1]])
		for a: float in [1.62, 1.84, 2.06, 2.28, 2.50, 2.72, 2.93]:
			cols.append([o + a, "m.sack"])
	cols.append([TAU, ""])
	var from := 0
	while from < cols.size() - 1:
		var to := from + 1
		while to < cols.size() - 1 and str(cols[to][1]) == str(cols[from][1]):
			to += 1
		var rows: Array = []
		for q: Array in prof:
			var row := PackedVector3Array()
			for c in range(from, to + 1):
				var a: float = cols[c][0]
				var b := a + 0.06 * sin(3.0 * a + 1.0) + 0.04 * sin(5.0 * a + 2.0)
				var low := 1.0 - smoothstep(0.0, 0.42, float(q[1]))
				var f := 1.0 - float(q[2]) * (pow(absf(cos(3.5 * b + 0.3)), 3.0) + 0.55 * pow(absf(cos(2.5 * b + 1.7)), 4.0) - 0.45) + low * 0.050 * cos(2.0 * a) + float(q[3]) * 0.022 * cos(3.0 * a + 0.8)
				var ear := 0.042 * exp(-pow(sin(a) / 0.20, 2.0)) * (1.0 - smoothstep(0.03, 0.13, float(q[1]))) * (1.0 if float(q[0]) > 0.1 else 0.0)      # the corners
				var r := float(q[0]) * f + ear
				row.append(Vector3(cos(a) * r, float(q[1]) + float(q[3]) * (0.013 * cos(2.0 * a + 0.4) + 0.008 * cos(5.0 * a + 2.0)), sin(a) * r))
			rows.append(row)
		p.sheet(str(cols[from][1]), rows, false, -1.0)
		from = to


## a sack that is tied: what is in it pushes it out below, and its own mouth gathers it above. prof: [radius, height]
static func _bag(p: Kit, key: String, prof: Array, folds: float) -> void:
	var rows: Array = []
	var top := float(prof[prof.size() - 1][1])
	for i in prof.size():
		var row := PackedVector3Array()
		var t := clampf(float(prof[i][1]) / top, 0.0, 1.0)
		for c in 21:
			var a := TAU * c / 20.0
			var f := 1.0 + folds * (0.012 + 0.060 * t * t) * (cos(a * 7.0 + 1.3 * t) + 0.6 * cos(a * 11.0 + 2.0)) + 0.045 * (1.0 - t) * cos(a * 2.0 + 0.7) + 0.02 * cos(a * 3.0 + 4.0 * t)
			row.append(Vector3(cos(a) * float(prof[i][0]) * f, float(prof[i][1]) + 0.012 * t * cos(a * 5.0 + 1.0) * minf(1.0, float(prof[i][0]) * 8.0), sin(a) * float(prof[i][0]) * f))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)


## roots of one sort in a heap (drawn where the kit stands): r across, n of them
static func _heap(k: Kit, sort: String, r: float, n: int, seed_: int) -> void:
	var nm := "kit_root_" + sort
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		match sort:
			"carrot":
				p.lathe("m.root", PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.008, -0.09), Vector2(0.022, 0.02), Vector2(0.026, 0.07), Vector2(0.018, 0.09), Vector2(0.0, 0.092)]), 8)
				p.tube("m.leafy", PackedVector3Array([Vector3(0, 0.09, 0), Vector3(0.012, 0.13, 0.004)]), 0.008, 4)
			"turnip":
				p.lathe("m.rootw", PackedVector2Array([Vector2(0.0, -0.075), Vector2(0.010, -0.055), Vector2(0.048, -0.015), Vector2(0.056, 0.015), Vector2(0.050, 0.030)]), 10)
				p.lathe("m.rootr", PackedVector2Array([Vector2(0.050, 0.030), Vector2(0.030, 0.050), Vector2(0.0, 0.054)]), 10)
				p.tube("m.leafy", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0.015, 0.10, 0.01)]), 0.010, 4)
			"onion":
				p.lathe("m.crust", PackedVector2Array([Vector2(0.0, -0.045), Vector2(0.030, -0.036), Vector2(0.048, 0.0), Vector2(0.034, 0.030), Vector2(0.010, 0.048), Vector2(0.004, 0.070), Vector2(0.0, 0.072)]), 10)
			_:
				p.lathe("m.heart", PackedVector2Array([Vector2(0.0, -0.085), Vector2(0.052, -0.072), Vector2(0.092, -0.015), Vector2(0.086, 0.040), Vector2(0.046, 0.080), Vector2(0.0, 0.090)]), 11)
				for i in 7:      # the outer leaves: they let go of the heart one after another, and turn their edges out
					var az := TAU * i / 7.0 * 3.0 + 0.2 * (i % 2)
					var open_ := 0.10 + 0.13 * (i / 3)
					var rows: Array = []
					for tier in 5:
						var v := tier / 4.0
						var row := PackedVector3Array()
						for c in 5:
							var u := c / 2.0 - 1.0
							var a := az + u * lerpf(0.42, 0.80, sin(v * PI * 0.62))
							var out := 0.030 + 0.072 * sin(minf(v * 1.9, 1.0) * PI * 0.5) + open_ * 0.30 * v * v + 0.004 * absf(u) + (0.007 * sin(u * 7.0 + i) if tier == 4 else 0.0)
							var y := -0.088 + 0.150 * v * (1.0 - 0.32 * open_) - 0.020 * u * u * v - open_ * 0.10 * v * v + (0.007 * cos(u * 8.0 + i * 2.0) if tier == 4 else 0.0)
							row.append(Vector3(cos(a) * out, y, sin(a) * out))
						rows.append(row)
					p.sheet("m.leafy" if i > 2 else "m.heart", rows, false, -1.0, true)
	for j in n:
		var h := absi(hash([sort, j, seed_]))
		var q := sqrt((j + 0.5) / n)
		var a := j * 2.39996 + seed_
		var up := (1.0 - q * q) * r * 0.42
		var stands := sort == "cabbage"      # (what is round and heavy sits; the rest lies as it fell)
		k.put(nm, k.at(Vector3(cos(a) * q * r * 0.86, up + (0.082 if stands else 0.02), sin(a) * q * r * 0.86), h % 7) * Transform3D(Basis(Vector3(1, 0, 0), 0.10 + 0.13 * (h % 5) if stands else 1.25 + 0.1 * (h % 5)), Vector3.ZERO))


## a fire on the ash of a hearth: what burns, in the house; the flames, in a kit of their own
static func _fire(k: Kit, hi: Kit, lo: Kit, p: Vector3, s := 1.0, cap := 9.0) -> void:      # cap: no flame is longer (there is a pan over it)
	k.push(k.at(p) * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	for j in 6:
		var a := TAU * j / 6.0 + 0.4
		k.push(k.at(Vector3(cos(a) * 0.15, 0.05, sin(a) * 0.15), -a + PI * 0.5) * Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3.ZERO))
		k.bx("m.soot", -0.042, -0.035, -0.20, 0.042, 0.040, 0.20, 0.012)
		k.pop()
	for j in 12:
		if j == 8:      # (it would lie within a log)
			continue
		var a := j * 2.4
		var q := 0.26 * sqrt((j + 0.5) / 12.0)
		k.ball("g.valve", Vector3(cos(a) * q, 0.02 + 0.03 * (1.0 - q * 3.0), sin(a) * q), 0.040 + 0.012 * sin(j * 3.0), 6, 0.7)
	for q: Array in [[0.0, 0.0, 0.27, 0.72], [-0.17, 0.10, 0.17, 0.44], [0.18, -0.04, 0.18, 0.50], [0.02, 0.17, 0.14, 0.34]]:
		hi.put(P.flame(hi, q[2] * s, minf(q[3] * s, cap), "flame.b"), Transform3D(Basis.IDENTITY, k.xf * Vector3(q[0], 0.04, q[1])))
	for q: Array in [[0.03, 0.05, 0.13, 0.26], [-0.12, -0.02, 0.09, 0.17]]:
		lo.put(P.flame(lo, q[2] * s, q[3] * s, "flame.b"), Transform3D(Basis.IDENTITY, k.xf * Vector3(q[0], 0.04, q[1])))
	k.pop()


# ------------------------------------------------------------------ what each of them cooks
const ASH := 0.415
static func _hearths(k: Kit, hi: Kit, lo: Kit) -> void:
	for j in 8:
		k.push(side(22.5 + 45.0 * j))
		match j:
			0: _roots(k, hi, lo)
			1: _porridge(k, hi, lo)
			2: _soup(k, hi, lo)
			3: _dumplings(k, hi, lo)
			4: _barley(k, hi, lo)
			5: _tea(k, hi, lo)
			6: _broth(k, hi, lo)
			7: _eighth(k)
		k.pop()


static func _roots(k: Kit, hi: Kit, lo: Kit) -> void:      # what the hill gives: on a plate of iron, turned with a wooden spade
	_fire(k, hi, lo, Vector3(0, ASH, 0.72), 0.95, 0.36)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.52, 0.86, 0.72 + sin(a) * 0.52), Vector3(cos(a) * 0.60, ASH, 0.72 + sin(a) * 0.60)]), 0.024, 6, true)
	k.push(k.at(Vector3(0, 0.86, 0.72)))
	k.lathe("m.iron2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.60, 0.0), Vector2(0.70, 0.030), Vector2(0.71, 0.055), Vector2(0.69, 0.055), Vector2(0.59, 0.020), Vector2(0.0, 0.016)]), 36)
	k.push(k.at(Vector3(-0.18, 0.05, 0.05)))
	_heap(k, "carrot", 0.34, 17, 3)
	k.pop()
	k.push(k.at(Vector3(0.30, 0.05, -0.10)))
	_heap(k, "turnip", 0.24, 10, 5)
	k.pop()
	k.tube("m.pale", PackedVector3Array([Vector3(0.12, 0.05, 0.42), Vector3(0.22, 0.09, 0.66), Vector3(0.30, 0.15, 0.85)]), PackedFloat32Array([0.016, 0.014, 0.016]), 7, true)
	k.push(k.at(Vector3(0.06, 0.045, 0.30), 0.33))
	k.bx("m.pale", -0.07, -0.008, -0.14, 0.07, 0.006, 0.12, 0.006)
	k.pop()
	k.pop()
	for q: Array in [[-1.52, 1.62, "turnip", 14], [1.60, 1.46, "carrot", 20], [1.36, 2.02, "onion", 20]]:
		k.put(P.basket(k, 0.27, 0.34), k.at(Vector3(q[0], 0, q[1]), q[0]))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.27, 0.34)
		k.push(k.at(Vector3(q[0], 0.34, q[1])))
		_heap(k, q[2], 0.24, q[3], int(float(q[0]) * 10.0))
		k.pop()


static func _porridge(k: Kit, hi: Kit, lo: Kit) -> void:
	_fire(k, hi, lo, Vector3(0, ASH, 0.70), 0.95)
	k.push(k.at(Vector3(0, ASH + 0.20, 0.70)))
	k.put("kit_cauldron", k.at(Vector3.ZERO) * Transform3D(Basis.from_scale(Vector3(1.28, 1.12, 1.28)), Vector3.ZERO))
	k.lathe("m.porr", PackedVector2Array([Vector2(0.555, 0.55), Vector2(0.44, 0.565), Vector2(0.20, 0.560), Vector2(0.0, 0.575)]), 30)
	for q: Array in [[0.20, 0.12, 0.05], [-0.24, 0.05, 0.06], [0.05, -0.26, 0.045], [-0.08, 0.28, 0.04]]:      # (it breathes)
		k.ball("m.porr", Vector3(q[0], 0.555, q[1]), q[2], 10, 0.5)
	# the paddle, and it stands by itself
	k.tube("m.pale", PackedVector3Array([Vector3(0.10, 0.50, 0.05), Vector3(0.30, 1.00, 0.40), Vector3(0.42, 1.34, 0.62)]), PackedFloat32Array([0.022, 0.019, 0.021]), 8, true)
	k.pop()
	for e: float in [-1.0, 1.0]:      # what it stands on: iron, over the fire
		k.bx("m.iron", e * 0.34 - 0.03, ASH, 0.22, e * 0.34 + 0.03, ASH + 0.27, 0.28, 0.0)
		k.bx("m.iron", e * 0.34 - 0.03, ASH, 1.12, e * 0.34 + 0.03, ASH + 0.27, 1.18, 0.0)
		k.bx("m.iron", e * 0.34 - 0.03, ASH + 0.20, 0.20, e * 0.34 + 0.03, ASH + 0.26, 1.20, 0.004)
	hi.put(_steam(hi, 0.9, 1.1), Transform3D(Basis.IDENTITY, k.xf * Vector3(0.05, 1.18, 0.72)))
	_stool(k, -1.50, 1.70, 0.4, 0.72)
	k.put(P.jar(k, 0.13, 0.26, "m.pot"), k.at(Vector3(-1.50, 0.45, 1.70)))


static func _soup(k: Kit, hi: Kit, lo: Kit) -> void:
	for q: Array in [[-0.46, 0.62, 1.20, false], [0.44, 0.56, 1.05, true]]:
		_fire(k, hi, lo, Vector3(q[0], ASH, q[1]), 0.62)
		k.put("kit_trivet", k.at(Vector3(q[0], ASH, q[1])) * Transform3D(Basis.from_scale(Vector3(q[2], 1.1, q[2])), Vector3.ZERO))
		k.put("kit_stock", k.at(Vector3(q[0], ASH + 0.34, q[1]), 0.6 if q[3] else -0.5) * Transform3D(Basis.from_scale(Vector3(q[2], float(q[2]) * 1.05, q[2])), Vector3.ZERO))
		if q[3]:
			k.put("kit_lid", k.at(Vector3(float(q[0]) + 0.03, ASH + 0.34 + 0.425 * 1.10, float(q[1]) + 0.02)) * Transform3D(Basis(Vector3(0, 0, 1), 0.07).scaled(Vector3.ONE * float(q[2])), Vector3.ZERO))
	hi.put(_steam(hi, 0.7, 1.2), Transform3D(Basis.IDENTITY, k.xf * Vector3(-0.46, ASH + 0.70, 0.62)))
	k.put("kit_ladle", k.at(Vector3(-0.30, ASH + 1.22, 0.52), 0.7) * Transform3D(Basis(Vector3.BACK, -0.30), Vector3.ZERO))
	# the open one's lid: on its edge on the stone, and against it
	var foot := Vector3(-0.882, 0.46, 1.050)
	var rise := (Vector3(-0.700, 1.142, 0.864) - foot).normalized()
	var out := rise.cross(Vector3(0.714, 0, 0.700)).normalized()
	if out.y < 0.0:
		out = -out
	k.put("kit_lid", Transform3D(Basis(out.cross(-rise), out, -rise).scaled(Vector3.ONE * 1.20), foot + rise * 0.365))
	k.sol_cyl(Vector3(-0.80, 0.0, 0.98), 0.22, 1.10)
	# what goes into it next, on a board across two trestles
	k.push(k.at(Vector3(1.66, 0, 1.92), -0.72))
	k.bx("m.pale", -0.55, 0.74, -0.26, 0.55, 0.785, 0.26, 0.012)
	for e: float in [-0.38, 0.38]:
		k.bx("m.timb", e - 0.03, 0.0, -0.22, e + 0.03, 0.74, -0.16, 0.0, "tb")
		k.bx("m.timb", e - 0.03, 0.0, 0.16, e + 0.03, 0.74, 0.22, 0.0, "tb")
		k.bx("m.timb", e - 0.02, 0.30, -0.20, e + 0.02, 0.36, 0.20, 0.0)
	k.sol_box(-0.55, 0.0, -0.26, 0.55, 0.78, 0.26)
	for j in 34:      # cut green
		var h := absi(hash([j, "cut"]))
		k.bx("m.leafy", -0.38 + 0.0100 * (h % 31), 0.785, -0.15 + 0.010 * (h / 31 % 27), -0.36 + 0.0100 * (h % 31), 0.792 + 0.006 * (h % 4), -0.135 + 0.010 * (h / 31 % 27), 0.0, "b")
	k.push(k.at(Vector3(0.30, 0.79, 0.0)))
	_heap(k, "cabbage", 0.17, 2, 2)
	k.pop()
	k.bx("m.brassd", -0.02, 0.786, 0.10, 0.17, 0.789, 0.145, 0.0)
	k.tube("m.timb", PackedVector3Array([Vector3(0.17, 0.795, 0.122), Vector3(0.28, 0.795, 0.122)]), 0.012, 6, true)
	k.pop()


static func _dumplings(k: Kit, hi: Kit, lo: Kit) -> void:
	for q: Array in [[-0.48, 0.66, 6], [0.48, 0.60, 5]]:
		_fire(k, hi, lo, Vector3(q[0], ASH, q[1]), 0.60)
		k.put("kit_trivet", k.at(Vector3(q[0], ASH, q[1])) * Transform3D(Basis.from_scale(Vector3(1.1, 1.0, 1.1)), Vector3.ZERO))
		k.push(k.at(Vector3(q[0], ASH + 0.30, q[1])))
		k.lathe("m.iron", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.20, 0.01), Vector2(0.34, 0.09), Vector2(0.385, 0.18), Vector2(0.385, 0.20), Vector2(0.345, 0.20)]), 28)
		for i in int(q[2]):
			k.put("kit_tier", k.at(Vector3(0.006 * (i % 3 - 1), 0.20 + 0.118 * i, 0.006 * (i % 2)), i * 1.1))
		k.put("kit_tlid", k.at(Vector3(0, 0.20 + 0.118 * int(q[2]), 0), 0.3))
		hi.put(_steam(hi, 0.95, 1.2), Transform3D(Basis.IDENTITY, k.xf * Vector3(0, 0.20 + 0.118 * int(q[2]) + 0.05, 0.05)))
		k.pop()
	# those that go in next: ninety, in rows, on a cloth
	k.push(k.at(Vector3(-1.62, 0, 1.92), 0.72))
	k.bx("m.pale", -0.52, 0.76, -0.30, 0.52, 0.80, 0.30, 0.012)
	for e: float in [-0.38, 0.38]:
		k.bx("m.timb", e - 0.03, 0.0, -0.24, e + 0.03, 0.76, -0.18, 0.0, "tb")
		k.bx("m.timb", e - 0.03, 0.0, 0.18, e + 0.03, 0.76, 0.24, 0.0, "tb")
		k.bx("m.timb", e - 0.02, 0.30, -0.20, e + 0.02, 0.36, 0.20, 0.0)
	k.sol_box(-0.52, 0.0, -0.30, 0.52, 0.80, 0.30)
	k.bx("c.white", -0.47, 0.80, -0.26, 0.47, 0.806, 0.26, 0.0, "b")
	var d := k.part("kit_dump", 16.0)
	var folds: Array = []
	for q: Array in [[0.0230, 0.0, 0.0, 0.0], [0.0325, 0.010, 0.03, 0.0], [0.0260, 0.026, 0.20, 0.35], [0.0070, 0.036, 0.34, 0.95], [0.0, 0.043, 0.0, 1.2]]:      # (nine pleats, turned together at the top: [radius, height, how deep, how far round])
		var ring := PackedVector3Array()
		for c in 19:
			var a := TAU * c / 18.0 + float(q[3])
			var r := float(q[0]) * (1.0 + float(q[2]) * (0.5 if c % 2 == 0 else -0.5))
			ring.append(Vector3(cos(a) * r, q[1], sin(a) * r))
		folds.append(ring)
	d.sheet("m.dough", folds, true, -1.0)
	for r in 7:
		for c in 13:
			if r == 6 and c > 11:
				continue
			k.put("kit_dump", k.at(Vector3(-0.42 + 0.070 * c, 0.806, -0.215 + 0.072 * r), c * 0.7 + r))
	k.pop()


static func _barley(k: Kit, hi: Kit, lo: Kit) -> void:      # the sand is hot; the barley goes in, and jumps
	_fire(k, hi, lo, Vector3(0, ASH, 0.76), 1.0, 0.32)
	for j in 4:
		var a := TAU * j / 4.0 + 0.7
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.56, 0.80, 0.76 + sin(a) * 0.56), Vector3(cos(a) * 0.62, ASH, 0.76 + sin(a) * 0.62)]), 0.026, 6, true)
	k.push(k.at(PAN))
	k.lathe("m.iron2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.55, 0.01), Vector2(0.72, 0.10), Vector2(0.77, 0.17), Vector2(0.75, 0.17), Vector2(0.70, 0.11)]), 40)
	k.lathe("m.grit", PackedVector2Array([Vector2(0.705, 0.110), Vector2(0.62, 0.100), Vector2(0.34, 0.118), Vector2(0.0, 0.140)]), 36)
	for e: float in [-1.0, 1.0]:
		k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(e * 0.74, 0.14, -0.14), Vector3(e * 0.92, 0.18, -0.14), Vector3(e * 0.92, 0.18, 0.14), Vector3(e * 0.74, 0.14, 0.14)]), 0.06, 4), 0.018, 7)
	k.tube("m.pale", PackedVector3Array([Vector3(-0.22, 0.12, 0.28), Vector3(-0.36, 0.24, 0.60), Vector3(-0.44, 0.31, 0.79)]), PackedFloat32Array([0.015, 0.014, 0.017]), 7, true)
	k.push(k.at(Vector3(-0.19, 0.125, 0.22), -0.40))
	k.bx("m.pale", -0.11, -0.010, -0.09, 0.11, 0.020, 0.08, 0.006)
	k.pop()
	k.pop()
	# the sieve: over a second pan, that catches the sand; and another, that is empty, against the brick
	k.push(k.at(Vector3(1.58, 0, 1.80), 0.6))
	k.lathe("m.iron2", PackedVector2Array([Vector2(0.0, 0.34), Vector2(0.36, 0.345), Vector2(0.46, 0.42), Vector2(0.48, 0.46), Vector2(0.46, 0.46)]), 30)
	k.lathe("m.grit", PackedVector2Array([Vector2(0.42, 0.395), Vector2(0.20, 0.430), Vector2(0.0, 0.455)]), 24)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.timb", PackedVector3Array([Vector3(cos(a) * 0.36, 0.36, sin(a) * 0.36), Vector3(cos(a) * 0.44, 0.0, sin(a) * 0.44)]), 0.024, 6, true)
	k.put("kit_sieve", k.at(Vector3(0.02, 0.50, 0.0), 0.5) * Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3.ZERO))
	k.lathe("m.grain", PackedVector2Array([Vector2(0.36, 0.520), Vector2(0.20, 0.555), Vector2(0.0, 0.575)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.46, 0.55)
	k.pop()
	k.put("kit_sieve", k.at(Vector3(1.44, 0.42, 0.72), -PI * 0.5) * Transform3D(Basis(Vector3.RIGHT, 1.35), Vector3.ZERO))
	for q: Array in [[-1.56, 1.52, 0.0], [-1.86, 1.98, 1.0], [-1.34, 2.08, 2.0]]:
		k.put("kit_sack", k.at(Vector3(q[0], 0, q[1]), q[2]) * Transform3D(Basis.from_scale(Vector3(0.86, 0.90, 0.86)), Vector3.ZERO))


const PAN := Vector3(0, 0.80, 0.76)
static func _tea(k: Kit, hi: Kit, lo: Kit) -> void:
	_fire(k, hi, lo, Vector3(0.0, ASH, 0.72), 0.95)
	for e: float in [-1.0, 1.0]:
		k.bx("m.iron", e * 0.30 - 0.03, ASH, 0.26, e * 0.30 + 0.03, ASH + 0.30, 0.32, 0.0)
		k.bx("m.iron", e * 0.30 - 0.03, ASH, 1.10, e * 0.30 + 0.03, ASH + 0.30, 1.16, 0.0)
		k.bx("m.iron", e * 0.30 - 0.03, ASH + 0.26, 0.22, e * 0.30 + 0.03, ASH + 0.32, 1.20, 0.004)
	k.put("kit_kettle", k.at(Vector3(0, ASH + 0.32, 0.72), -0.9))
	hi.put(_steam(hi, 0.5, 0.9), Transform3D(Basis.IDENTITY, k.xf * Vector3(0.52, ASH + 1.02, 1.34)))
	_stool(k, 1.55, 1.75, 0.2, 0.60)
	k.put(_ware(k, "tea"), k.at(Vector3(1.50, 0.45, 1.72), 0.5))
	k.put(_ware(k, "salt"), k.at(Vector3(1.61, 0.45, 1.83), 1.5))


static func _broth(k: Kit, hi: Kit, lo: Kit) -> void:      # small, and apart: for the infirmary
	_fire(k, hi, lo, Vector3(-0.10, ASH, 0.70), 0.55)
	k.put("kit_trivet", k.at(Vector3(-0.10, ASH, 0.70)) * Transform3D(Basis.from_scale(Vector3(0.85, 0.85, 0.85)), Vector3.ZERO))
	k.push(k.at(Vector3(-0.10, ASH + 0.26, 0.70)))
	k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.13, 0.0), Vector2(0.20, 0.07), Vector2(0.205, 0.16), Vector2(0.165, 0.23), Vector2(0.175, 0.25), Vector2(0.15, 0.25)]), 24)
	k.lathe("m.pot", PackedVector2Array([Vector2(0.17, 0.25), Vector2(0.10, 0.285), Vector2(0.025, 0.300), Vector2(0.03, 0.325), Vector2(0.0, 0.335)]), 20)
	k.pop()
	hi.put(_steam(hi, 0.35, 0.8), Transform3D(Basis.IDENTITY, k.xf * Vector3(-0.05, ASH + 0.55, 0.72)))
	# a tray with two bowls and a cloth; a mortar; what the healers have sent up
	k.push(k.at(Vector3(0.80, 0.46, 0.86), -0.35))
	k.bx("m.lacr", -0.24, 0.0, -0.16, 0.24, 0.018, 0.16, 0.006)
	for e: float in [-1.0, 1.0]:
		k.put(_ware(k, "bowl"), k.at(Vector3(e * 0.105, 0.018, 0.0)))
	k.pop()
	k.push(k.at(Vector3(-0.86, 0.46, 0.80)))
	k.lathe("m.hone.fire", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.0), Vector2(0.075, 0.03), Vector2(0.105, 0.13), Vector2(0.115, 0.15), Vector2(0.115, 0.15), Vector2(0.090, 0.15), Vector2(0.060, 0.07), Vector2(0.0, 0.05)]), 20)
	k.tube("m.timb", PackedVector3Array([Vector3(0.0, 0.08, 0.0), Vector3(0.09, 0.27, 0.03)]), PackedFloat32Array([0.026, 0.018]), 8, true)
	k.pop()
	for j in 3:
		k.put("kit_herb", k.at(Vector3(-0.62 + 0.30 * j, 1.98, 1.72 + 0.05 * (j % 2)), j))
	k.tube("m.timb", PackedVector3Array([Vector3(-1.2, 2.04, 1.40), Vector3(-0.60, 2.04, 1.74), Vector3(0.0, 2.04, 1.80), Vector3(0.3, 2.04, 1.76)]), 0.014, 6, true)
	_stool(k, 1.42, 1.72, 0.7)


static func _oval(x: float, z: float, a: float, b: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 20:
		p.append(Vector2(x + a * cos(TAU * j / 20.0), z + b * sin(TAU * j / 20.0)))
	return p


static func _stool(k: Kit, x: float, z: float, yaw: float, h := 0.45) -> void:      # h: with whatever stands on it
	k.put(P.stool(k), k.at(Vector3(x, 0, z), yaw))
	k.sol_cyl(Vector3(x, 0, z), 0.19, h)


## THE EIGHTH: laid, and swept round
static func _eighth(k: Kit) -> void:
	for l in 5:
		for i in 4:
			var h := absi(hash([l, i, "laid"]))
			k.push(k.at(Vector3(0, ASH + 0.120 + 0.112 * l, 0.74), PI * 0.5 * (l % 2)))
			k.put("kit_split", k.at(Vector3(-0.225 + 0.15 * i, 0, 0), 0.03 * (h % 5 - 2)) * Transform3D(Basis(Vector3.BACK, h % 6).scaled(Vector3(1.12, 1.12, 1.34)), Vector3.ZERO))
			k.pop()
	for e: float in [-1.0, 1.0]:      # (two stones, so that air can come under it)
		k.bx("m.hone.fire", e * 0.24 - 0.05, ASH - 0.002, 0.44, e * 0.24 + 0.05, ASH + 0.062, 1.04, 0.012, "b")
	var hole := PackedVector2Array()      # (no smoke has ever gone up it: one sees the sky. It ends between the hood's two skins)
	for j in 17:
		var q := hood(j / 16.0, (6.9 - HY0) / (HY1 - HY0), 0.03)
		hole.append(Vector2(q.x, q.z))
	k.flat("p.sky", hole, 6.9, false)
	for j in 26:      # kindling, under it and through it
		var a := j * 2.4
		k.tube("m.pale", PackedVector3Array([Vector3(cos(a) * 0.36, ASH + 0.01, 0.74 + sin(a) * 0.36), Vector3(cos(a + 0.5) * 0.06, ASH + 0.12 + 0.01 * (j % 5), 0.74 + sin(a + 0.5) * 0.06)]), 0.007, 4)
	# the tinderbox, on the stone
	k.push(k.at(BOX, 0.35))
	k.bx("m.brass", -0.085, 0.0, -0.055, 0.085, 0.030, 0.055, 0.005, "t")
	for q: Array in [[-0.085, -0.055, -0.080, 0.055], [0.080, -0.055, 0.085, 0.055], [-0.085, -0.055, 0.085, -0.050], [-0.085, 0.050, 0.085, 0.055]]:
		k.bx("m.brass", q[0], 0.028, q[1], q[2], 0.040, q[3], 0.0, "b")
	k.flat("c.dark", box2(-0.081, -0.051, 0.081, 0.051), 0.026)
	k.bx("m.bas", -0.070, 0.026, -0.030, -0.034, 0.037, 0.026, 0.006, "b")
	k.tube("m.iron2", Kit.bend(PackedVector3Array([Vector3(-0.012, 0.031, 0.034), Vector3(0.022, 0.031, 0.034), Vector3(0.022, 0.031, -0.034), Vector3(-0.012, 0.031, -0.034)]), 0.014, 4), 0.0045, 6, true)
	k.ball("m.reed", Vector3(0.054, 0.029, 0.004), 0.019, 9, 0.45)
	k.pop()
	k.push(k.at(Vector3(-1.52, 0.0, 1.10), 0.4) * Transform3D(Basis(Vector3.BACK, -0.10), Vector3.ZERO))      # the little broom that is for nothing else
	k.tube("m.timb.wax", PackedVector3Array([Vector3(0, 0.34, 0), Vector3(0, 1.12, 0)]), 0.012, 7, true)
	k.lathe("m.reed", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.085, 0.0), Vector2(0.075, 0.10), Vector2(0.034, 0.32), Vector2(0.020, 0.40), Vector2(0.0, 0.40)]), 14)
	k.tube("c.saff", P.circle(0.036, 0.31, 12), 0.007, 5)
	k.pop()


const BOX := Vector3(0.62, 0.46, 1.34)


# ------------------------------------------------------------------ between the legs of the ribs
static func _arches(k: Kit, z: Variant) -> void:
	# east: water, out of the hill
	k.push(side(90.0))
	k.bx("m.hone.fire", -1.06, 0.0, -0.50, 1.06, 0.12, 0.62, 0.02, "nb")
	for q: Array in [[-1.0, -0.86, -0.48, 0.52], [0.86, 1.0, -0.48, 0.52], [-0.86, 0.86, 0.38, 0.52], [-0.86, 0.86, -0.48, -0.36]]:
		k.bx("m.hone.fire", q[0], 0.12, q[2], q[1], 0.84, q[3], 0.0, "b")
	k.sweep("m.hone.fire", box2(-1.02, -0.5, 1.02, 0.54), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.03, 0.02), Vector2(0.03, 0.055), Vector2(0.0, 0.075)]), 0.76, {"closed": true})
	k.flat("water.b", box2(-0.87, -0.37, 0.87, 0.39), 0.755)
	k.sol_box(-1.02, 0.0, -0.50, 1.02, 0.84, 0.54)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, 1.30, -0.50), Vector3(0, 1.32, -0.16), Vector3(0, 1.20, -0.10)]), 0.06, 5), PackedFloat32Array([0.036, 0.034, 0.032, 0.031, 0.030, 0.030, 0.030, 0.032]).slice(0, Kit.bend(PackedVector3Array([Vector3(0, 1.30, -0.50), Vector3(0, 1.32, -0.16), Vector3(0, 1.20, -0.10)]), 0.06, 5).size()), 10)
	k.lathe_z("m.brass", Vector3(0, 1.30, -0.498), 0.085, 0.02, 22)
	k.tube("glass", PackedVector3Array([Vector3(0, 1.20, -0.10), Vector3(0, 1.05, -0.085), Vector3(0, 0.90, -0.08), Vector3(0, 0.755, -0.078)]), PackedFloat32Array([0.022, 0.018, 0.016, 0.018]), 8)
	k.put("kit_bucket", k.at(Vector3(-1.32, 0, 0.92), 0.5))
	k.put("kit_bucket", k.at(Vector3(-1.02, 0, 1.16), 1.9))
	k.put("kit_bucket", k.at(Vector3(0.62, 0.84, 0.10), 0.2))
	k.pop()
	# north-east: whatever is small, and strong
	k.push(side(45.0))
	for i in 5:
		var y := 0.62 + 0.42 * i
		var hw := 1.06 if y < 0.9 else 1.10 * sqrt(clampf((3.36 - y - 0.22) / 2.5, 0.0, 1.0)) - 0.03
		k.bx("m.timb.wax", -hw, y, -0.48, hw, y + 0.035, -0.10, 0.006, "n")
		for j in int(hw * 2.0 / 0.19):
			var h := absi(hash([i, j, "spice"]))
			if h % 13 == 0:
				continue
			k.put(P.jar(k, 0.075, 0.17 + 0.03 * (i % 2), ["m.pot", "m.white", "m.pot", "m.terrad"][h % 4]), k.at(Vector3(-hw + 0.12 + 0.19 * j, y + 0.035, -0.28 + 0.02 * (h % 4)), h % 6))
	k.bx("m.timb", -1.05, 0.0, -0.48, 1.05, 0.52, 0.04, 0.012, "nb")
	for j in 6:
		k.bx("m.timb.wax", -1.02 + 0.343 * j, 0.06, 0.03, -1.02 + 0.343 * j + 0.325, 0.47, 0.055, 0.008, "n")
		k.lathe_z("m.brass", Vector3(-1.02 + 0.343 * j + 0.162, 0.30, 0.055), 0.018, 0.022, 10)
	k.sol_box(-1.05, 0.0, -0.48, 1.05, 0.52, 0.05)
	k.put("kit_braid", k.at(Vector3(0.98, 1.92, 0.02)))
	k.put("kit_braid", k.at(Vector3(-0.98, 1.92, 0.02), 1.0))
	k.pop()
	# south-east: what is burnt
	k.push(side(135.0))
	var under: Array = []      # (whoever needs some takes it from the right, by the soup: there it goes down in steps. And nothing lies on air)
	for r in 16:
		var y := 0.055 + 0.112 * r
		var hw := 1.06 if y < 0.9 else 1.12 * sqrt(clampf((3.36 - y - 0.06) / 2.5, 0.0, 1.0)) - 0.04
		var row: Array = []
		for j in int(hw * 2.0 / 0.118):
			var h := absi(hash([r, j, "wood"]))
			var x := -hw + 0.06 + 0.118 * j
			if r > 9 and x > 0.80 - 0.30 * (r - 10) + 0.06 * (h % 3 - 1):
				continue
			if r > 0 and not (under.any(func(u: float) -> bool: return u > x - 0.115 and u < x + 0.02) and under.any(func(u: float) -> bool: return u < x + 0.115 and u > x - 0.02)):
				continue
			row.append(x)
			k.put("kit_split", k.at(Vector3(x, y, -0.24 + 0.012 * (h % 5 - 2))) * Transform3D(Basis(Vector3.BACK, h % 6), Vector3.ZERO))
		under = row
	k.sol_box(-1.08, 0.0, -0.50, 1.08, 1.7, 0.02)
	k.put(P.basket(k, 0.30, 0.38), k.at(Vector3(1.10, 0, 0.62)))
	for j in 9:
		k.put("kit_split", k.at(Vector3(1.10 + 0.07 * (j % 3 - 1), 0.30 + 0.05 * (j / 3), 0.62 + 0.09 * (j / 3 - 1)), 0.3 * j) * Transform3D(Basis(Vector3.RIGHT, 0.9), Vector3.ZERO))
	k.pop()
	# south-west: the churns, in a row
	k.push(side(225.0))
	k.bx("m.hone.fire", -1.10, 0.0, -0.50, 1.10, 0.10, 0.34, 0.02, "nb")
	for j in 6:
		k.put("kit_churn", k.at(Vector3(-0.85 + 0.34 * j, 0.10, -0.02 + 0.03 * (j % 2)), j))
	k.bx("m.timb.wax", -0.82, 1.80, -0.48, 0.82, 1.835, -0.16, 0.006, "n")
	for j in 6:      # tea, in bricks
		for i in 4 - j % 2:
			k.bx("m.tea", -0.74 + 0.24 * j, 1.836 + 0.056 * i, -0.42, -0.74 + 0.24 * j + 0.21, 1.836 + 0.056 * i + 0.052, -0.20 + 0.01 * (i % 2), 0.006)
	k.pop()
	# north-west: aprons, and brooms
	k.push(side(315.0))
	k.bx("m.timb.wax", -0.94, 1.78, -0.49, 0.94, 1.90, -0.455, 0.008, "n")
	for j in 6:
		var x := -0.78 + 0.312 * j
		k.tube("m.timb", PackedVector3Array([Vector3(x, 1.84, -0.46), Vector3(x, 1.86, -0.36)]), 0.013, 6, true)
		if j == 4:
			continue
		k.put(_apron(k, ["c.white", "c.wool", "c.grey"][j % 3]), k.at(Vector3(x, 1.86, -0.40)))
	for q: Array in [[-0.98, -0.12, 0.10], [0.96, -0.08, -0.12]]:
		k.put(_ware(k, "broom"), k.at(Vector3(q[0], 0.0, q[1]), 0.4) * Transform3D(Basis(Vector3.BACK, q[2]), Vector3.ZERO))
	k.pop()


## an apron on its peg (part)
static func _apron(k: Kit, key: String) -> String:
	var nm := "kit_apron_" + key.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var rows: Array = []
	for j in 8:
		var t := j / 7.0
		var w := lerpf(0.06, 0.17, smoothstep(0.0, 0.4, t))
		var row := PackedVector3Array()
		for c in 13:
			var u := -1.0 + c / 6.0
			row.append(Vector3(u * w, 0.0 - 0.94 * t, 0.012 + 0.030 * t * sin(c * 1.4 + 0.6) + 0.02 * (1.0 - u * u)))
		rows.append(row)
	p.sheet(key, rows, false, 1.0, true)
	p.tube(key, PackedVector3Array([Vector3(-0.05, -0.01, 0.01), Vector3(0, 0.03, 0.0), Vector3(0.05, -0.01, 0.01)]), 0.006, 5)
	return nm


# ------------------------------------------------------------------ the middle
static func _middle(k: Kit) -> void:
	# granite, and hollow: what one puts down on it goes to the middle by itself
	k.lathe("m.grand", PackedVector2Array([Vector2(0.66, 0.0), Vector2(0.70, 0.05), Vector2(0.60, 0.12), Vector2(0.46, 0.34), Vector2(0.50, 0.54), Vector2(1.10, 0.68), Vector2(1.52, 0.72), Vector2(1.60, 0.76), Vector2(1.62, 0.86), Vector2(1.60, 0.90), Vector2(1.54, 0.912)]), 56)
	k.lathe("m.gran.worn", PackedVector2Array([Vector2(1.54, 0.912), Vector2(1.44, 0.902), Vector2(1.20, 0.872), Vector2(0.80, 0.838), Vector2(0.40, 0.820), Vector2(0.0, 0.815)]), 56)
	k.sol_cyl(Vector3.ZERO, 1.60, 0.88)
	k.lathe("m.flour", PackedVector2Array([Vector2(0.66, 0.8315), Vector2(0.40, 0.826), Vector2(0.0, 0.828)]), 40)
	for q: Array in [[0.10, -0.16, 1.5], [-0.24, 0.06, 1.0], [0.20, 0.22, 1.1], [-0.08, 0.34, 0.9]]:
		k.put("kit_dough", k.at(Vector3(q[0], 0.826, q[1]), q[2]) * Transform3D(Basis.from_scale(Vector3.ONE * float(q[2])), Vector3.ZERO))
	var a0 := 0.35
	for j in 6:      # a bowl for each of them: they eat standing
		var a := TAU * j / 6.0 + a0
		k.put(_ware(k, "bowl"), k.at(Vector3(cos(a) * 1.30, 0.884, sin(a) * 1.30), a) * Transform3D(Basis(Vector3(-sin(a), 0, cos(a)), 0.0), Vector3.ZERO))
	k.push(k.at(Vector3(0.86, 0.850, -0.62), 0.4))
	k.bx("m.pale", -0.26, 0.0, -0.17, 0.26, 0.028, 0.17, 0.008)
	k.push(k.at(Vector3(-0.08, 0.05, 0.0)))
	_heap(k, "onion", 0.13, 6, 4)
	k.pop()
	k.pop()
	k.push(k.at(Vector3(-0.92, 0.858, -0.52)))
	k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 0.0), Vector2(0.24, 0.07), Vector2(0.27, 0.13), Vector2(0.27, 0.13), Vector2(0.25, 0.13), Vector2(0.20, 0.06), Vector2(0.0, 0.03)]), 24)
	k.lathe("m.leafy", PackedVector2Array([Vector2(0.24, 0.10), Vector2(0.12, 0.155), Vector2(0.0, 0.17)]), 12)
	for j in 40:
		var h := absi(hash([j, "bowl"]))
		var q := sqrt((j + 0.5) / 40.0) * 0.205
		k.push(k.at(Vector3(cos(j * 2.39996) * q, 0.172 - 1.35 * q * q, sin(j * 2.39996) * q), 0.7 * (h % 9)) * Transform3D(Basis(Vector3.RIGHT, 0.12 * (h / 9 % 7 - 3)), Vector3.ZERO))
		k.bx("m.leafy" if h % 3 else "m.heart", -0.020, -0.002, -0.008, 0.016 + 0.004 * (h % 4), 0.004, 0.008, 0.0, "b")
		k.pop()
	k.pop()
	k.put(P.jar(k, 0.12, 0.24, "m.white"), k.at(Vector3(-0.60, 0.836, 0.80)))
	k.put(_ware(k, "salt"), k.at(Vector3(0.55, 0.836, 0.86), 0.6))
	# over it a hoop: all that a cook has to reach for
	var y := 2.62
	k.tube("m.iron", P.circle(1.36, y, 48), 0.020, 7)
	k.tube("m.iron", P.circle(1.36, y + 0.09, 48), 0.010, 5)
	for j in 24:
		var a := TAU * j / 24.0
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 1.36, y, sin(a) * 1.36), Vector3(cos(a) * 1.36, y + 0.09, sin(a) * 1.36)]), 0.006, 4)
	for j in 4:
		var a := TAU * j / 4.0 + 0.4
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 1.36, y + 0.09, sin(a) * 1.36), Vector3(cos(a) * 0.05, y + 1.75, sin(a) * 0.05)]), 0.007, 5)
	k.tube("m.iron", P.circle(0.06, y + 1.78, 14), 0.012, 5)
	k.tube("m.iron", PackedVector3Array([Vector3(0, y + 1.80, 0), Vector3(0, TOP + 1.9, 0)]), 0.008, 5)
	for j in 22:
		var a := TAU * (j + 0.5) / 22.0
		var h := absi(hash([j, "hoop"]))
		var f := k.at(Vector3(cos(a) * 1.36, y - 0.03, sin(a) * 1.36), -a + PI * 0.5)
		match [0, 1, 0, 2, 0, 1, 3, 0, 2, 1, 0][j % 11]:
			0: k.put("kit_ladle", f * Transform3D(Basis.from_scale(Vector3.ONE * (0.62 + 0.05 * (h % 5))), Vector3.ZERO))
			1: k.put("kit_herb", f)
			2: k.put("kit_braid", f * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3.ZERO))
			3: k.put("kit_sieve", f * Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * 0.42), Vector3(0, -0.24, 0)))


# ------------------------------------------------------------------ the rooms behind the round one
const HXA := -12.0                     # the hatch: between the Refectory's wall and the round one's
const HXB := -9.9
const HZ := 8.0
const BA := Vector2(-9.0, 10.4)        # the bakery
const BB := Vector2(7.6, 16.4)
const BS := 2.62
const BH := 1.33
const SA := Vector2(-8.2, -22.0)       # the scullery: its vault springs from the wall on the kitchen's side, and leans against the piers between the windows
const SB := Vector2(7.6, -10.4)
const SH0 := 2.62
const SH1 := 4.38
const BAY := 3.16


## where a straight wall's opening meets the round wall's: an arch of stone over the joint, and a threshold worn by whoever carries
static func _joint(k: Kit, az: float, w: float, h: float, rise: float, far: float) -> void:
	k.push(side(az))
	for e: float in [-1.0, 1.0]:
		M.band(k, "m.hone.fire", M.Flat.new(Vector2(-w * 0.5, -0.56), Vector2(w * 0.5, -0.56), Vector2(0, -0.56 + 4.0 * e)), {"s": w * 0.5, "w": w, "h": h, "rise": rise, "n": 22}, -0.012, 0.17, -0.10, 0.0)
	# (its floor ends where the round one does: that has 48 sides)
	var hw := w * 0.5 + 0.09
	var edge := PackedVector2Array([Vector2(-hw, -far), Vector2(hw, -far)])
	var V := [Vector2(0, -0.02), Vector2(1.099, 0.052), Vector2(2.18, 0.267)]
	edge.append(Vector2(hw, lerpf(V[0].y, V[1].y, hw / V[1].x) if hw < V[1].x else lerpf(V[1].y, V[2].y, (hw - V[1].x) / (V[2].x - V[1].x))))
	if hw > V[1].x:
		edge.append(V[1])
	edge.append(V[0])
	if hw > V[1].x:
		edge.append(Vector2(-V[1].x, V[1].y))
	edge.append(Vector2(-hw, edge[2].y))
	k.flat("f.flag.fire", edge, 0.0)
	k.bx("m.hone.fire", -w * 0.5, -0.03, -0.76, w * 0.5, 0.012, -0.36, 0.006, "b")
	k.pop()


## a bar along a line of points: prof (across, toward the room) in shares of w and d
static func _along(k: Kit, key: String, pts: PackedVector3Array, across: Vector3, room: Vector3, w: float, d: float, prof: PackedVector2Array) -> void:
	var us := PackedFloat32Array([0.0])
	for j in prof.size() - 1:
		us.append(us[j] + (prof[j] * Vector2(w, d)).distance_to(prof[j + 1] * Vector2(w, d)))
	var acc := 0.0
	var row0: Array = []
	var n0 := Vector3.ZERO
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var nn := across.cross(t).normalized()
		if nn.dot(room) < 0.0:
			nn = -nn
		var row: Array = []
		for q: Vector2 in prof:
			row.append(pts[i] + across * q.x * w + nn * q.y * d)
		if i > 0:
			var l := pts[i].distance_to(pts[i - 1])
			for j in prof.size() - 1:
				var e := (prof[j + 1] - prof[j]) * Vector2(w, d)
				var f := Vector2(-e.y, e.x).normalized()
				M.q4(k, key, [row0[j], row0[j + 1], row[j + 1], row[j]], [across * f.x + n0 * f.y, across * f.x + n0 * f.y, across * f.x + nn * f.y, across * f.x + nn * f.y],
					[Vector2(us[j], -acc), Vector2(us[j + 1], -acc), Vector2(us[j + 1], -acc - l), Vector2(us[j], -acc - l)])
			acc += l
		row0 = row
		n0 = nn


## a lantern on its rod, and under its lid the ring that its part leaves out
static func _hung(k: Kit, drop: float, r: float, h: float, at: Vector3) -> void:
	k.put(P.lantern(k, drop, r, h), k.at(at))
	k.push(k.at(at))
	k.band("m.brassl", P._disc(r * 1.02, 20), P._disc(r * 0.92, 20), -drop - 0.018, false)
	k.pop()


const SQUARE := [Vector2(-0.5, -0.1), Vector2(-0.5, 0.85), Vector2(-0.38, 1.0), Vector2(0.38, 1.0), Vector2(0.5, 0.85), Vector2(0.5, -0.1)]


# ------------------------------------------------------------------ the hatch
static func _hatch(k: Kit, z: Variant) -> void:
	k.flat("f.flag.fire", box2(HXA, -HZ, HXB, HZ), 0.0)
	k.flat("f.flag.fire", box2(HXA - 0.5, -6.72, HXA, -5.28), 0.0)
	k.sol_floor(box2(HXA - 0.5, -HZ - 0.2, HXB + 1.4, HZ + 0.2), 0.0, 0.6)
	var mid := Vector2((HXA + HXB) * 0.5, 0)
	M.wall(k, "m.lime.smoke", M.Flat.new(Vector2(HXA, -HZ), Vector2(HXA, HZ), mid), 0.5, 0.0, 2.9, [{"s": 2.0, "w": 1.4, "h": 2.5, "rise": 1.35, "nosill": true, "n": 20, "trim": ["m.hone.fire", 0.14, 0.03]}])
	M.wall(k, "m.lime.smoke", M.Flat.new(Vector2(HXB, -HZ), Vector2(HXB, HZ), mid), 0.95, 0.0, 2.9, [{"s": HZ, "w": 2.4, "h": 2.8, "rise": 1.6, "nosill": true, "n": 24, "trim": ["m.hone.fire", 0.16, 0.03]}])
	M.vault(k, "m.tvl", Vector2(mid.x, -HZ - 0.06), Vector2(mid.x, HZ + 0.06), HXB - HXA, 2.9, 1.4)      # (into the walls: a lunette is not cut at the same points as the vault, and the sky would be seen between)
	for e: float in [-1.0, 1.0]:
		var win := [{"s": (HXB - HXA) * 0.5, "w": 0.96, "y": 1.16, "h": 2.36, "rise": 1.7, "n": 24, "shut": true, "fill": "p.dayw", "fill_d": 0.34, "net": "x.quarry", "net_d": 0.32, "trim": ["m.hone.fire", 0.11, 0.03]}]
		M.tympanum(k, "m.lime.smoke", Vector2(mid.x, e * HZ), Vector2(1, 0), mid, HXB - HXA, 2.9, 1.4, 0.0, win if e > 0.0 else [], {"t": 0.4, "sillkey": "m.hone.fire"})      # (to the south there is a yard)
		for q: float in [2.0, 5.0]:
			M.rib(k, "m.brickr.fire", Vector3(mid.x, 2.9 - 0.02, e * q), Vector3.RIGHT, HXB - HXA - 0.24, 1.28, 0.30, 0.16, {"solid": false})
			for s: float in [-1.0, 1.0]:
				k.bx("m.hone.fire", mid.x + s * 1.05 - 0.14, 2.76, e * q - 0.19, mid.x + s * 1.05 + 0.14, 2.89, e * q + 0.19, 0.02)
	_joint(k, 270.0, 2.4, 2.8, 1.6, 1.5)
	for x: float in [HXA, HXB]:
		for g: Array in ([[-HZ, -6.84], [-5.16, HZ]] if x == HXA else [[-HZ, -1.36], [1.36, HZ]]):
			k.bx("m.hone.fire", minf(x, x + (0.05 if x == HXA else -0.05)), 0.0, g[0], maxf(x, x + (0.05 if x == HXA else -0.05)), 0.24, g[1], 0.012, "b")
	# what goes to the table, and what has come back: bowls, forty to a board
	var st := k.part("kit_stack", 30.0)
	var pr := PackedVector2Array([Vector2(0.034, 0.0), Vector2(0.066, 0.030)])
	for j in 6:      # (a rim is an edge, and not a wave)
		var y := 0.064 + 0.021 * j
		pr.append_array(PackedVector2Array([Vector2(0.0795, y), Vector2(0.0795, y), Vector2(0.0700, y + 0.004), Vector2(0.0700, y + 0.004)]))
	pr.append(Vector2(0.030, 0.118))
	pr.append(Vector2(0.0, 0.114))
	st.lathe("m.pale.bowl", pr, 16)
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(HXB, 0, e * 4.7), -PI * 0.5))      # (x along the wall, z out of it)
		for y: float in [0.62, 1.06, 1.50, 1.94]:
			k.bx("m.timb.wax", -2.70, y, 0.0, 2.70, y + 0.035, 0.34, 0.006, "n")
		for x: float in [-2.68, -0.92, 0.92, 2.68]:
			k.bx("m.timb", x - 0.025, 0.24, 0.0, x + 0.025, 2.16, 0.30, 0.004, "n")
		k.sol_box(-2.72, 0.24, 0.0, 2.72, 2.1, 0.34)
		for y in 4:
			for x in 20:
				var h := absi(hash([e, x, y, "stack"]))
				var px := -2.56 + 0.2695 * x
				if absf(absf(px) - 0.92) < 0.10 or h % 9 == 0:
					continue
				var top := 0.62 + 0.44 * y + 0.035
				if y == 3 and x % 5 == 2:
					k.put(P.jar(k, 0.10, 0.20, "m.pot"), k.at(Vector3(px, top, 0.17)))
				elif y == 0:
					if x % 2 == 0:
						k.put("kit_stock", k.at(Vector3(px, top, 0.17), h % 6) * Transform3D(Basis.from_scale(Vector3(0.5, 0.62, 0.5)), Vector3.ZERO))
				else:
					k.put("kit_stack", k.at(Vector3(px, top, 0.13 + 0.05 * (h % 2)), h % 7))
		k.pop()
	# on the other hand, stone: what is being put out
	k.push(k.at(Vector3(HXA, 0, 1.4), PI * 0.5))      # (x runs north)
	k.bx("m.hone.fire", -6.0, 0.82, 0.0, 5.4, 0.90, 0.46, 0.014, "n")
	k.bx("m.lime.smoke", -6.0, 0.24, 0.0, 5.4, 0.30, 0.42, 0.0, "nb")
	for x: float in [-5.94, -3.66, -1.38, 0.90, 3.18, 5.34]:
		k.bx("m.brickr.fire", x - 0.06, 0.0, 0.0, x + 0.06, 0.82, 0.42, 0.0, "nbt")
	k.sol_box(-6.0, 0.0, 0.0, 5.4, 0.90, 0.46)
	# over it glaze, and a rail; and for each of the eight tables a place of its own under its own sign (the same discs of clay stand on the tables). Two have been fetched
	k.bx("m.tile.fire", -6.0, 0.90, 0.0, 5.4, 1.38, 0.020, 0.0, "nb")
	k.bx("m.timb.wax", -6.02, 1.38, 0.0, 5.42, 1.45, 0.050, 0.010, "n")
	for x: float in [-6.0, 5.4]:
		k.bx("m.timb.wax", x - 0.022, 0.90, 0.0, x + 0.022, 1.385, 0.036, 0.006, "nbt")
	for n in 8:
		var c := 4.25 - 1.05 * n
		k.lathe_z("m.terra", Vector3(c, 1.74, 0.0), 0.165, 0.030, 32)
		k.lathe_z("m.timb.wax", Vector3(c, 1.74, 0.0), 0.185, 0.014, 32)
		k.put(P.sigil(k, SIGN[n], "m.lime", false), k.at(Vector3(c, 1.74, 0.0302)) * Transform3D(Basis.from_scale(Vector3(0.265, 0.265, 0.22)), Vector3.ZERO))
		for e: float in [-0.30, 0.30]:      # (a cloth to carry the kettle by, and a ladle)
			k.tube("m.timb", PackedVector3Array([Vector3(c + e, 1.415, 0.045), Vector3(c + e, 1.43, 0.115)]), 0.010, 6, true)
		if n % 3 != 1:
			k.put("kit_ladle", k.at(Vector3(c + 0.30, 1.425, 0.095)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.54), Vector3.ZERO))
		if n in [2, 5]:
			continue
		k.put(P.basket(k, 0.21, 0.24), k.at(Vector3(c + 0.18, 0.90, 0.25), c))
		for j in 5:
			k.put("kit_loaf", k.at(Vector3(c + 0.18 + 0.075 * cos(j * 2.4 + n), 1.10 + 0.055 * (j / 2), 0.25 + 0.07 * sin(j * 2.4 + n)), j) * Transform3D(Basis(Vector3.RIGHT, 0.5 * sin(j * 1.7 + n)).scaled(Vector3.ONE * 0.86), Vector3.ZERO))
		if n != 6:
			k.put("kit_kettle1", k.at(Vector3(c - 0.24, 0.90, 0.25), 0.9 + 0.35 * (n * 3 % 5)))
	for x: float in [-5.0, -2.8, -1.6, 0.4, 2.6, 4.4]:
		k.put(P.basket(k, 0.26, 0.36), k.at(Vector3(x, 0.30, 0.24)))
	# nearest to the door a small pot, for whoever comes back with the same bowl
	k.push(k.at(Vector3(5.13, 0.90, 0.24), 0.5))
	k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.105, 0.0), Vector2(0.128, 0.018), Vector2(0.146, 0.080), Vector2(0.142, 0.150), Vector2(0.128, 0.186), Vector2(0.138, 0.196)]), 26)
	k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.138, 0.196), Vector2(0.142, 0.202), Vector2(0.110, 0.222), Vector2(0.040, 0.240), Vector2(0.012, 0.243), Vector2(0.010, 0.254), Vector2(0.020, 0.268), Vector2(0.014, 0.280), Vector2(0.0, 0.283)]), 26)
	for e: float in [0.0, PI]:
		k.push(k.at(Vector3(0, 0.125, 0), e))
		k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0.140, 0.0, -0.045), Vector3(0.185, 0.012, -0.045), Vector3(0.185, 0.012, 0.045), Vector3(0.140, 0.0, 0.045)]), 0.02, 3), 0.0065, 6)
		k.pop()
	k.pop()
	# eight, with lids, on a frame one can carry on one's back
	k.push(k.at(EIGHT_AT))
	for y: float in [0.02, 0.30]:
		k.bx("m.pale", -0.36, y, -0.17, 0.36, y + 0.018, 0.17, 0.004)
	for x: float in [-0.36, 0.36]:
		k.bx("m.timb", x - 0.018, 0.0, -0.18, x + 0.018, 0.66, -0.14, 0.004)
		k.bx("m.timb", x - 0.018, 0.0, 0.14, x + 0.018, 0.56, 0.18, 0.004)
	var lb := k.part("kit_lidded", 40.0)
	lb.lathe("m.lack", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.036, 0.0), Vector2(0.036, 0.014), Vector2(0.066, 0.032), Vector2(0.080, 0.080), Vector2(0.083, 0.082), Vector2(0.083, 0.092), Vector2(0.066, 0.112), Vector2(0.028, 0.124), Vector2(0.024, 0.138), Vector2(0.0, 0.140)]), 20)
	lb.lathe("m.gilt", PackedVector2Array([Vector2(0.0832, 0.083), Vector2(0.0846, 0.087), Vector2(0.0832, 0.091)]), 20)
	for j in 8:
		k.put("kit_lidded", k.at(Vector3(-0.255 + 0.17 * (j % 4), 0.038 + 0.28 * (j / 4), 0.0), j))
	for e: float in [-1.0, 1.0]:
		k.tube("c.saff", Kit.bend(PackedVector3Array([Vector3(e * 0.20, 0.64, -0.17), Vector3(e * 0.22, 0.50, -0.30), Vector3(e * 0.24, 0.10, -0.26), Vector3(e * 0.22, 0.02, -0.17)]), 0.10, 5), 0.016, 6)
	k.bx("m.timb", -0.36, 0.60, -0.175, 0.36, 0.65, -0.145, 0.006)
	k.pop()
	k.pop()
	_lame(k)
	for q: float in [-3.5, 3.5]:
		_hung(k, 0.55, 0.17, 0.40, Vector3(mid.x, 4.24, q))
		z.omni(Vector3(mid.x, 3.30, q), Color(1.0, 0.68, 0.38), 2.0, 5.8, {"att": 1.2, "fog": 0.5, "gi": 1 if q > 0.0 else 0, "shadow": false})
	var d: Dictionary = P.door(z, "HatchDoor", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(HXA - 0.5, 0, -6.0)), 1.4, 2.5, {"rise": 1.35, "ring": 2, "back": 0.46, "near": 1.6,
		"no": ["The kitchen's side of the hatch", "Somebody puts a bun through the gap, and shuts it again.\n\nWhoever has swept, or carried, or eaten at the long tables, is asked in."]})
	z.tick(func(_dt: float) -> void: d["side"] = 1.0)


## one of the trucks (ls_z_table.gd, `_truck`), on its end against the wall and with three wheels: the fourth lies before it
static func _lame(k: Kit) -> void:
	var w := k.part("kit_twheel", 40.0)
	w.lathe_z("m.timb", Vector3.ZERO, 0.130, 0.07, 18, true)
	w.lathe_z("m.iron2", Vector3(0, 0, 0.004), 0.140, 0.062, 18, true)
	w.lathe_z("m.iron", Vector3(0, 0, -0.012), 0.035, 0.094, 10, true)
	var stand := Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(-11.20, 0.0, -7.873)) * Transform3D(Basis(Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)), Vector3(0, 0.62, 0.34))
	k.push(stand)
	k.bx("m.timb", -0.62, 0.26, -0.37, 0.62, 0.34, 0.37, 0.012)
	for x: float in [-0.42, 0.42]:
		k.tube("m.iron", PackedVector3Array([Vector3(x, 0.14, -0.36), Vector3(x, 0.14, 0.36)]), 0.018, 8, true)
		for e: float in [-0.22, 0.22]:
			k.bx("m.timb", x - 0.05, 0.10, e - 0.03, x + 0.05, 0.27, e + 0.03, 0.006)
		for e: float in [-1.0, 1.0]:
			if x > 0.0 and e > 0.0:
				continue
			k.put("kit_twheel", k.at(Vector3(x, 0.14, e * 0.31 - 0.035)))
	k.bx("m.iron", 0.50, 0.245, -0.06, 0.60, 0.262, 0.06, 0.004)      # (where the bar goes in)
	k.pop()
	k.sol_box(-11.62, 0.0, -HZ, -10.78, 1.26, -7.48)
	k.put("kit_twheel", Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-11.52, 0.012, -7.16)))
	# its bar, in the corner
	k.push(Transform3D(Basis(Vector3.BACK, 0.13) * Basis(Vector3.RIGHT, -0.10), Vector3(-11.72, 0.0, -7.80)))
	k.tube("m.timb", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0.02, 0.38, 0.02), Vector3(0.0, 1.05, 0.0)]), 0.024, 8, true)
	k.tube("m.timb", PackedVector3Array([Vector3(-0.13, 1.05, 0), Vector3(0.22, 1.05, 0)]), 0.020, 8, true)
	k.pop()
	# with what: grease, a mallet, a rag
	k.lathe_at("m.pot", Vector2(-11.18, -7.22), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.060, 0.0), Vector2(0.078, 0.050), Vector2(0.070, 0.095), Vector2(0.078, 0.108), Vector2(0.066, 0.108), Vector2(0.060, 0.085), Vector2(0.0, 0.080)]), 18)
	k.tube("m.pale", PackedVector3Array([Vector3(-11.18, 0.078, -7.22), Vector3(-11.10, 0.215, -7.19)]), 0.008, 6, true)
	k.push(k.at(Vector3(-10.92, 0.036, -7.24), 0.7))
	k.tube("m.pale", PackedVector3Array([Vector3(-0.17, 0.0, 0), Vector3(0.12, 0.0, 0)]), 0.012, 7, true)
	k.tube("m.timb", PackedVector3Array([Vector3(0.15, 0.0, -0.075), Vector3(0.15, 0.0, 0.075)]), 0.036, 12, true)
	k.pop()
	k.put(_towel(k), k.at(Vector3(-11.525, 1.066, -7.782)) * Transform3D(Basis.from_scale(Vector3(0.26, 0.42, 0.95)), Vector3.ZERO))      # (over the end of the axle)
	# over it: two wheels that will do, and a tray for whoever has nothing else to carry
	k.push(k.at(Vector3(-10.95, 0, -HZ)))
	k.bx("m.timb.wax", -0.86, 1.72, 0.0, 0.86, 1.80, 0.030, 0.008, "n")
	for x: float in [-0.70, -0.30, 0.10, 0.55]:
		k.tube("m.timb.wax", PackedVector3Array([Vector3(x, 1.755, 0.02), Vector3(x, 1.772, 0.125)]), 0.011, 6, true)
	for x: float in [-0.70, -0.30]:      # (they hang by their naves)
		k.put("kit_twheel", k.at(Vector3(x, 1.735, 0.036)))
	k.tube("m.rope", _loop(Vector3(0.10, 1.775, 0.075), 0.100, 0.34), 0.010, 5)
	k.tube("m.rope", _loop(Vector3(0.10, 1.775, 0.095), 0.085, 0.30), 0.010, 5)
	k.tube("m.rope", _loop(Vector3(0.10, 1.775, 0.058), 0.090, 0.37), 0.010, 5)
	k.put(P.basket(k, 0.21, 0.24), k.at(Vector3(0.55, 1.56, 0.13)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.12), Vector3(0, 0, -0.10)))
	k.put("kit_sieve", k.at(Vector3(0.0, 2.66, 0.022)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * 1.12), Vector3.ZERO))
	k.tube("m.timb.wax", PackedVector3Array([Vector3(0, 3.095, 0.0), Vector3(0, 3.110, 0.14)]), 0.012, 6, true)
	k.pop()


## a coil, hanging from a peg
static func _loop(p: Vector3, w: float, h: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in 21:
		var a := TAU * j / 20.0
		out.append(p + Vector3(sin(a) * w * (0.55 + 0.45 * (1.0 - cos(a)) * 0.5), -h * (1.0 - cos(a)) * 0.5, 0.006 * sin(a * 3.0)))
	return out


const EIGHT_AT := Vector3(-5.2, 0.90, 0.25)
const SIGN := [5, 6, 8, 4, 7, 11, 14, 9]      # the eight tables, as ls_z_table.gd has them: wheel, hourglass, barley, water, mountain, star, seed, sun


# ------------------------------------------------------------------ the bakery
static func _bake(k: Kit, z: Variant) -> void:
	var c := (BA + BB) * 0.5
	k.flat("f.brick.flour", box2(BA.x, BA.y, BB.x, BB.y), 0.0)
	k.flat("f.brick.flour", box2(BB.x, 13.36, 9.0, 14.64), 0.0)
	k.sol_floor(box2(BA.x - 0.2, 9.0, BB.x + 0.2, BB.y + 0.2), 0.0, 0.6)
	k.sol_floor(box2(BB.x - 0.2, 13.2, 9.2, 14.8), 0.0, 0.6)
	M.wall(k, "m.lime.flour", M.Flat.new(BA, Vector2(BB.x, BA.y), c), 1.45, 0.0, BS, [{"s": -BA.x, "w": 1.6, "h": 2.5, "rise": 1.4, "nosill": true, "n": 22, "trim": ["m.hone.fire", 0.15, 0.03]}])
	M.wall(k, "m.lime.flour", M.Flat.new(Vector2(BA.x, BB.y), BB, c), 0.5, 0.0, BS)
	M.tympanum(k, "m.lime.flour", Vector2(BA.x, c.y), Vector2(0, 1), c, 6.0, BS, BH, 0.0, [{"s": 3.0, "w": 1.36, "y": 1.86, "h": 1.70, "rise": 1.35, "n": 24, "shut": true, "fill": "p.dayw", "fill_d": 0.42, "net": "x.quarry", "net_d": 0.40,
		"trim": ["m.hone.fire", 0.12, 0.03]}], {"t": 0.5, "sillkey": "m.hone.fire"})      # (to the west there is the yard)
	# on either side of that window what flour goes through, from coarse to fine, and what dough rises in, from large to small
	var pf := k.part("kit_proof", 40.0)
	var coil := PackedVector2Array([Vector2(0.285, 0.0)])
	for j in 9:
		var a := PI * 0.5 * (j + 0.5) / 9.0
		var b := PI * 0.5 * (j + 1.0) / 9.0
		coil.append(Vector2(0.302 * cos(a), 0.004 + 0.128 * sin(a)))
		coil.append(Vector2(0.288 * cos(b), 0.118 * sin(b)))
	pf.lathe("m.wicker", coil, 22)
	k.push(k.at(Vector3(BA.x, 0, c.y), PI * 0.5))      # (x runs north)
	for e: float in [-1.0, 1.0]:
		for j in 4:
			var r: float = [0.37, 0.31, 0.25, 0.19][j]
			var x: float = e * float([1.16, 1.88, 2.46, 2.84][j])
			var y: float = [2.04, 1.88, 1.72, 1.52][j]
			k.tube("m.timb", PackedVector3Array([Vector3(x, y + r - 0.035, 0.0), Vector3(x, y + r - 0.015, 0.14)]), 0.012, 6, true)
			k.put("kit_sieve" if e < 0.0 else "kit_proof", k.at(Vector3(x, y, 0.012)) * Transform3D(Basis(Vector3.BACK, 0.4 * j) * Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * (r / (0.42 if e < 0.0 else 0.30))), Vector3.ZERO))
	k.pop()
	M.tympanum(k, "m.lime.flour", Vector2(BB.x, c.y), Vector2(0, 1), c, 6.0, BS, BH, 0.0, [{"s": 3.6, "w": 1.2, "h": 2.4, "rise": 1.3, "nosill": true}, NICHE], {"t": 1.4, "sillkey": "m.hone.fire"})
	_leaven(k, z)
	_joint(k, 180.0, 1.6, 2.5, 1.4, 2.0)
	# the vault, and along its crown a slot of oiled paper
	for q: Array in [[BA.x - 0.06, -SLOT, 0.0, 1.0], [-SLOT, SLOT, 0.0, 0.5 - SLOTW], [-SLOT, SLOT, 0.5 + SLOTW, 1.0], [SLOT, BB.x + 0.06, 0.0, 1.0]]:
		M.vault(k, "m.tvl", Vector2(q[0], c.y), Vector2(q[1], c.y), 6.0, BS, BH, {"from": q[2], "to": q[3]})
	var hw := SLOTW * 6.0
	var y0 := BS + BH * (1.0 - pow(SLOTW * 2.0, 2.0))
	var y1 := BS + BH + 0.55
	for e: float in [-1.0, 1.0]:
		k.quad("m.lime.flour", Vector3(-SLOT, y0, c.y + e * hw), Vector3(SLOT, y0, c.y + e * hw), Vector3(SLOT, y1, c.y + e * hw), Vector3(-SLOT, y1, c.y + e * hw), Vector3(0, 0, -e))
		k.quad("m.lime.flour", Vector3(e * SLOT, y0, c.y - hw), Vector3(e * SLOT, y0, c.y + hw), Vector3(e * SLOT, y1, c.y + hw), Vector3(e * SLOT, y1, c.y - hw), Vector3(-e, 0, 0))
		k.bx("m.beam", -SLOT - 0.09, y0 - 0.07, c.y + e * (hw + 0.045) - 0.055, SLOT + 0.09, y0 + 0.05, c.y + e * (hw + 0.045) + 0.055, 0.012)
		k.bx("m.beam", e * (SLOT + 0.045) - 0.055, y0 - 0.07, c.y - hw, e * (SLOT + 0.045) + 0.055, y0 + 0.05, c.y + hw, 0.012)
	k.flat("p.dayw", box2(-SLOT, c.y - hw, SLOT, c.y + hw), y1, false)
	for j in 9:
		var x := -SLOT + SLOT * 2.0 * (j + 0.5) / 9.0
		k.bx("m.beam", x - 0.022, y1 - 0.07, c.y - hw, x + 0.022, y1 - 0.01, c.y + hw, 0.0, "ns")
	for x: float in [-5.9, -SLOT - 0.32, SLOT + 0.32, 5.2]:
		M.rib(k, "m.brickr.fire", Vector3(x, BS - 0.16, c.y), Vector3(0, 0, 1), 6.0, BH, 0.36, 0.20, {"solid": false})
		for e: float in [-1.0, 1.0]:
			k.bx("m.hone.fire", x - 0.24, BS - 0.36, minf(c.y + e * 3.0, c.y + e * 2.80), x + 0.24, BS - 0.14, maxf(c.y + e * 3.0, c.y + e * 2.80), 0.03)
	for q: Array in [[-8.98, -0.92, BA.y, 1.0], [0.92, 7.58, BA.y, 1.0], [-8.98, 7.58, BB.y, -1.0]]:
		k.bx("m.hone.fire", q[0], 0.0, minf(q[2], float(q[2]) + 0.05 * float(q[3])), q[1], 0.24, maxf(q[2], float(q[2]) + 0.05 * float(q[3])), 0.012, "b")
	_ovens(k, z)
	# the loaves: ten to a board, ten boards
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 3.9 + (0.0 if s < 0.0 else 0.1), 0, BA.y)))
		for x: float in [-1.62, 1.62]:
			for e: float in [0.05, 0.40]:
				k.bx("m.timb", x - 0.03, 0.0, e - 0.025, x + 0.03, 2.05, e + 0.025, 0.006, "b")
			for i in 5:
				k.bx("m.timb", x - 0.025, 0.36 + 0.36 * i, 0.03, x + 0.025, 0.40 + 0.36 * i, 0.44, 0.0)
		k.sol_box(-1.66, 0.0, 0.0, 1.66, 2.0, 0.46)
		for i in 5:
			k.bx("m.pale", -1.72, 0.40 + 0.36 * i, 0.06, 1.72, 0.425 + 0.36 * i, 0.42, 0.006)
			for j in 10:
				var h := absi(hash([s, i, j, "loaf"]))
				if s > 0.0 and i == 3 and j == 7:      # (ninety-nine)
					continue
				k.put("kit_loaf", k.at(Vector3(-1.53 + 0.34 * j + 0.012 * (h % 3), 0.425 + 0.36 * i, 0.235 + 0.012 * (h % 5 - 2)), h % 7) * Transform3D(Basis.from_scale(Vector3(1.0 + 0.03 * (h % 4), 0.95 + 0.05 * (h % 4), 1.0 + 0.03 * (h / 5 % 4))), Vector3.ZERO))
		k.pop()
	# the table where it is worked
	k.push(k.at(Vector3(0, 0, 12.55)))
	k.bx("m.pale", -2.7, 0.76, -0.46, 2.7, 0.83, 0.46, 0.014)
	for x: float in [-2.4, 0.0, 2.4]:
		P.slab_leg(k, "m.timb", x, 0.70, 0.76)
	k.sol_box(-2.7, 0.0, -0.46, 2.7, 0.83, 0.46)
	for q: Array in [[-1.55, 0.02, 0.62], [0.35, -0.04, 0.56], [1.75, 0.03, 0.44]]:      # (flour)
		k.lathe_at("m.flour", Vector2(q[0], q[1]), PackedVector2Array([Vector2(q[2] * 0.68, 0.8312), Vector2(float(q[2]) * 0.4, 0.8335), Vector2(0.0, 0.834)]), 18)
	for j in 18:      # (weighed by hand, so no two are alike)
		var h := absi(hash([j, "dough"]))
		k.put("kit_dough", k.at(Vector3(-2.45 + 0.245 * (j % 9) + 0.010 * (h % 5 - 2), 0.832, -0.24 + 0.24 * (j / 9) + 0.012 * (h / 7 % 5 - 2)), j) * Transform3D(Basis.from_scale(Vector3(0.93 + 0.035 * (h % 4), 0.90 + 0.05 * (h / 11 % 5), 0.95 + 0.03 * (h / 5 % 4))), Vector3.ZERO))
	k.put("kit_dough", k.at(Vector3(0.62, 0.832, 0.02)) * Transform3D(Basis.from_scale(Vector3(2.3, 2.0, 1.9)), Vector3.ZERO))
	k.push(k.at(Vector3(1.42, 0.83, 0.16), 0.5))      # the wheel that is pressed into each before it goes in
	P.wheel(k, 0.085, {"key": "m.timb", "d": 0.026, "glass": false, "lobes": false, "both": true})
	k.pop()
	k.lathe_at("m.pot", Vector2(2.2, -0.14), PackedVector2Array([Vector2(0.0, 0.83), Vector2(0.11, 0.83), Vector2(0.19, 0.90), Vector2(0.21, 0.97), Vector2(0.21, 0.97), Vector2(0.19, 0.97), Vector2(0.15, 0.90), Vector2(0.0, 0.87)]), 20)
	k.lathe_at("m.flour", Vector2(2.2, -0.14), PackedVector2Array([Vector2(0.185, 0.945), Vector2(0.08, 0.985), Vector2(0.0, 0.995)]), 16)
	k.pop()
	# troughs, in which it rises under a cloth; flour
	for j in 2:
		k.push(k.at(Vector3(-7.9, 0, 12.1 + 2.35 * j), PI * 0.5))
		for e: float in [-1.0, 1.0]:
			k.bx("m.timb", e * 0.86 - 0.04, 0.0, -0.30, e * 0.86 + 0.04, 0.50, 0.30, 0.012, "b")
			P.slope(k, "m.timb.wax", Vector3(-1.0, 0.66, e * 0.36), Vector3(1.0, 0.66, e * 0.36), 0.04, 0.34, true)
			k.bx("m.timb.wax", e * 1.0 - 0.025, 0.46, -0.36, e * 1.0 + 0.025, 0.84, 0.36, 0.006)
		k.bx("m.timb.wax", -1.0, 0.46, -0.34, 1.0, 0.50, 0.34, 0.0)
		k.sol_box(-1.02, 0.0, -0.38, 1.02, 0.84, 0.38)
		var rows: Array = []
		for r in 9:
			var v := -1.0 + r / 4.0
			var row := PackedVector3Array()
			for q in 17:
				var u := -1.0 + q / 8.0
				var up := (1.0 - pow(absf(u), 3.0)) * (1.0 - pow(absf(v), 2.4))
				row.append(Vector3(u * 0.985, 0.815 + 0.15 * up + 0.006 * sin(u * 19.0 + v * 3.0), v * 0.40 + (0.0 if absf(v) < 0.99 else 0.0)))
			rows.append(row)
		k.sheet("c.linen", rows, false, 1.0, true)
		k.pop()
	for q: Array in [[-8.55, 10.92], [-7.98, 10.88], [-8.62, 16.05], [-8.06, 16.08], [-7.50, 16.02], [-6.94, 16.07], [-8.36, 15.50], [-7.78, 15.52], [-6.40, 16.05]]:
		k.put("kit_flour", k.at(Vector3(q[0], 0, q[1]), float(q[0]) * 3.0 + float(q[1])))
	k.put(_ware(k, "broom"), k.at(Vector3(7.36, 0, 10.68), -1.1) * Transform3D(Basis(Vector3.BACK, 0.10), Vector3.ZERO))
	_hung(k, 0.5, 0.20, 0.46, Vector3(-5.0, BS + BH - 0.02, c.y))
	_hung(k, 0.5, 0.20, 0.46, Vector3(4.2, BS + BH - 0.02, c.y))


## THE LEAVEN has a place of its own in the wall, with a lamp in it, as the saints have in the great house: seven crocks under cloths, one for each day. The one in use has come up over its rim
const NICHE := {"s": 1.36, "w": 1.56, "y": 0.88, "h": 1.34, "rise": 1.12, "n": 26, "shut": true, "deep": 0.36, "fill": "m.lime.flour", "fill_d": 0.36, "trim": ["m.hone.fire", 0.12, 0.03]}

static func _leaven(k: Kit, z: Variant) -> void:
	for how in 2:      # 0: under its cloth; 1: open
		var p := k.part("kit_leaven_%d" % how, 40.0)
		p.lathe("m.terra", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.092, 0.0), Vector2(0.092, 0.0), Vector2(0.118, 0.030), Vector2(0.136, 0.110), Vector2(0.134, 0.190), Vector2(0.116, 0.236), Vector2(0.116, 0.236), Vector2(0.126, 0.250), Vector2(0.124, 0.266), Vector2(0.108, 0.268), Vector2(0.104, 0.240)]), 20)
		p.lathe("m.tile.fire", PackedVector2Array([Vector2(0.1372, 0.120), Vector2(0.1378, 0.150), Vector2(0.1362, 0.185)]), 20)      # (a band of glaze)
		if how == 0:
			var rows: Array = []
			for r in 7:      # tied down under the rim, and standing out below the string
				var q: Array = [[0.030, 0.292], [0.080, 0.288], [0.118, 0.274], [0.130, 0.254], [0.121, 0.236], [0.134, 0.214], [0.150, 0.186]][r]
				var row := PackedVector3Array()
				for c in 25:
					var a := TAU * c / 24.0
					var f := 1.0 + (0.06 if r > 4 else 0.0) * sin(a * 8.0) * (r - 4)
					row.append(Vector3(cos(a) * float(q[0]) * f, float(q[1]) - (0.010 * cos(a * 4.0 + 0.8) if r == 6 else 0.0), sin(a) * float(q[0]) * f))
				rows.append(row)
			p.sheet("c.linen", rows, true, 1.0, true)
			p.flat("c.linen", P._disc(0.031, 24), 0.292)
			p.tube("c.saff", P.circle(0.124, 0.236, 20), 0.0055, 5)
			for e: float in [-1.0, 1.0]:
				p.tube("c.saff", PackedVector3Array([Vector3(0.004 * e, 0.236, 0.127), Vector3(0.022 * e, 0.205, 0.156), Vector3(0.028 * e, 0.160, 0.158)]), 0.0045, 4, true)
		else:
			p.lathe("m.dough", PackedVector2Array([Vector2(0.139, 0.238), Vector2(0.151, 0.254), Vector2(0.140, 0.284), Vector2(0.112, 0.312), Vector2(0.060, 0.330), Vector2(0.0, 0.334)]), 20)
	k.push(k.at(Vector3(BB.x, 0, BA.y + float(NICHE["s"])), -PI * 0.5))      # (x runs south, z into the room)
	var y0 := float(NICHE["y"])
	k.bx("m.timb.wax", -0.655, 1.400, -0.355, 0.655, 1.430, -0.085, 0.006, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("m.timb", e * 0.40 - 0.022, 1.330, -0.355, e * 0.40 + 0.022, 1.400, -0.150, 0.006, "n")
	for q: Array in [[0, -0.55, y0, -0.17, 1.12], [0, -0.21, y0, -0.18, 1.20], [1, 0.36, y0, -0.15, 1.20], [0, -0.42, 1.430, -0.21, 0.86], [0, -0.14, 1.430, -0.20, 0.92], [0, 0.15, 1.430, -0.21, 0.88], [0, 0.43, 1.430, -0.20, 0.80]]:
		k.put("kit_leaven_%d" % int(q[0]), k.at(Vector3(q[1], q[2], q[3]), 0.7 * sin(float(q[1]) * 31.0)) * Transform3D(Basis.from_scale(Vector3.ONE * float(q[4])), Vector3.ZERO))
	k.bx("c.linen", 0.535, y0, -0.27, 0.735, y0 + 0.026, -0.06, 0.010)      # (its cloth, folded)
	P.light_butter(k, Vector3(0.075, y0, -0.115), 0.0, 0.9)
	# under it two bins with sloping lids, the barley's and the seed's
	for e: float in [0.0, 1.0]:
		var x0 := -0.765 + 0.775 * e
		k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)), Vector3(x0, 0, 0)))      # (out of the wall, along it, up)
		k.prism("m.timb.wax", PackedVector2Array([Vector2(0, 0.05), Vector2(0.44, 0.05), Vector2(0.44, 0.53), Vector2(0, 0.70)]), 0.0, 0.755, {"bot": true})
		k.prism("m.timb.wax", PackedVector2Array([Vector2(0, 0.702), Vector2(0.475, 0.518), Vector2(0.475, 0.545), Vector2(0, 0.729)]), -0.006 * (1.0 - e), 0.755 + 0.006 * e, {"bot": true})
		for q: float in [0.07, 0.64]:      # (what keeps the boards of its lid together)
			k.prism("m.timb", PackedVector2Array([Vector2(0.05, 0.709), Vector2(0.43, 0.562), Vector2(0.43, 0.580), Vector2(0.05, 0.727)]), q, q + 0.05, {"bot": true})
		k.pop()
		for q: float in [x0 + 0.03, x0 + 0.725]:
			k.bx("m.timb", q - 0.03, 0.0, 0.0, q + 0.03, 0.535, 0.452, 0.006, "nb")
		k.bx("m.timb", x0 + 0.06, 0.0, 0.02, x0 + 0.695, 0.05, 0.40, 0.0, "nbt")
		k.lathe_z("m.timb", Vector3(x0 + 0.3775, 0.533, 0.475), 0.017, 0.024, 10)
		k.put(P.sigil(k, 8 if e < 0.5 else 14, "m.soot", false), k.at(Vector3(x0 + 0.3775, 0.285, 0.4395)) * Transform3D(Basis.from_scale(Vector3(0.27, 0.27, 0.10)), Vector3.ZERO))
	k.sol_box(-0.78, 0.0, 0.0, 0.78, 0.60, 0.45)
	for q: Array in [[-0.36, 0.66, 0.15, 0.3], [-0.24, 0.60, 0.08, 1.4], [-0.46, 0.58, 0.06, 2.0]]:      # (what has been spilt)
		k.push(k.at(Vector3(q[0], 0.0015, q[1]), q[3]) * Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.66)), Vector3.ZERO))
		k.lathe("m.flour", PackedVector2Array([Vector2(float(q[2]), 0.0), Vector2(float(q[2]) * 0.7, 0.004), Vector2(0.0, 0.007)]), 13)
		k.pop()
	# beside it what one rolls, cuts and brushes with
	k.push(k.at(Vector3(1.22, 1.56, 0.0)))
	k.bx("m.timb.wax", -0.28, -0.026, 0.0, 0.28, 0.026, 0.028, 0.006, "n")
	for x: float in [-0.19, 0.0, 0.19]:
		k.tube("m.timb.wax", PackedVector3Array([Vector3(x, 0.0, 0.02), Vector3(x, 0.012, 0.085)]), 0.009, 6, true)
	k.tube("m.rope", PackedVector3Array([Vector3(-0.19, 0.012, 0.060), Vector3(-0.19, -0.045, 0.060)]), 0.003, 4)
	k.tube("m.pale", PackedVector3Array([Vector3(-0.19, -0.045, 0.060), Vector3(-0.19, -0.105, 0.060), Vector3(-0.19, -0.107, 0.060), Vector3(-0.19, -0.405, 0.060), Vector3(-0.19, -0.407, 0.060), Vector3(-0.19, -0.465, 0.060)]), PackedFloat32Array([0.013, 0.014, 0.029, 0.029, 0.014, 0.012]), 12, true)
	k.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.012, 0.060), Vector3(0.0, -0.045, 0.060)]), 0.003, 4)
	k.bx("m.timb", -0.068, -0.082, 0.047, 0.068, -0.045, 0.073, 0.008)
	k.bx("m.iron2", -0.066, -0.185, 0.0582, 0.066, -0.080, 0.0618, 0.0, "t")
	k.tube("m.pale", PackedVector3Array([Vector3(0.19, 0.022, 0.060), Vector3(0.19, -0.17, 0.060)]), 0.010, 7, true)
	k.bx("m.pale", 0.135, -0.225, 0.047, 0.245, -0.165, 0.073, 0.006)
	k.bx("m.wicker", 0.139, -0.295, 0.050, 0.241, -0.225, 0.070, 0.0, "t")
	k.pop()
	k.pop()
	z.omni(Vector3(BB.x + 0.02, y0 + 0.30, BA.y + float(NICHE["s"]) + 0.06), Color(1.0, 0.62, 0.30), 0.34, 1.7, {"att": 1.1, "fog": 0.0, "gi": 0, "shadow": false})


const SLOT := 2.75
const SLOTW := 0.10
const OVEN := 2.25                     # they stand so far to either side
const OZ := 16.55
const OR := 1.72
const OH := 2.46


## two ovens, each a hive of brick, half in the wall
static func _ovens(k: Kit, z: Variant) -> void:
	for s: float in [-1.0, 1.0]:
		var pr := PackedVector2Array()
		for j in 15:
			var y := OH * (1.0 - pow(1.0 - j / 14.0, 1.6))
			pr.append(Vector2(OR * sqrt(maxf(0.0, 1.0 - y / OH)), y))
		var cut := 0      # (open where its mouth is, as high as the arch before it)
		while pr[cut].y < 1.40:
			cut += 1
		k.push(k.at(Vector3(s * OVEN, 0, OZ)))
		k.lathe("m.brickr.fire", pr.slice(0, cut + 1), 36, -PI * 0.5 + 0.40, PI * 1.5 - 0.40)
		k.lathe("m.brickr.fire", pr.slice(cut), 40)
		k.pop()
		k.sol_hull(PackedVector3Array(Array(P._disc(OR, 14)).map(func(q: Vector2) -> Vector3: return Vector3(s * OVEN + q.x, 0, OZ + q.y)) + Array(P._disc(OR * 0.6, 14)).map(func(q: Vector2) -> Vector3: return Vector3(s * OVEN + q.x, 1.7, OZ + q.y))))
		k.push(k.at(Vector3(s * OVEN, 0, OZ - OR), PI))      # (z into the room; the hive's foremost point at 0)
		M.rib(k, "m.brickr.fire", Vector3(0, 0, -0.30), Vector3.RIGHT, 1.10, 1.62, 1.10, 0.26, {"top": true, "solid": false, "n": 30})
		var ty := [{"s": 0.55, "w": 0.52, "h": 0.36, "y": 0.10, "rise": 0.22, "deep": 0.4, "n": 20, "shut": true}, {"s": 0.55, "w": 0.66, "h": 0.50, "y": 0.86, "rise": 0.36, "deep": 0.44, "n": 26, "shut": true}]
		M.tympanum(k, "m.soot", Vector2(0, -0.12), Vector2(1, 0), Vector2(0, 3), 1.10, 0.0, 1.62, 0.0, ty, {"t": 0.5, "revkey": "m.soot"})
		k.bx("m.hone.fire", -0.74, 0.74, -0.14, 0.74, 0.84, 0.46, 0.02)      # the sill, and what holds it
		for e: float in [-1.0, 1.0]:
			k.bx("m.brickr.fire", e * 0.62 - 0.11, 0.0, -0.1, e * 0.62 + 0.11, 0.74, 0.34, 0.0, "bt")
		k.sol_box(-0.85, 0.0, -0.5, 0.85, 1.7, 0.36)
		k.push(k.at(Vector3(0.03 * s, 0.098, -0.31)) * Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.72)), Vector3.ZERO))      # (what has been raked out)
		k.lathe("m.ash.raked", PackedVector2Array([Vector2(0.262, 0.0), Vector2(0.225, 0.022), Vector2(0.17, 0.060), Vector2(0.105, 0.088), Vector2(0.05, 0.110), Vector2(0.0, 0.116)]), 19)
		k.pop()
		k.quad("m.soot", Vector3(-0.3, 0.1, -0.5), Vector3(0.3, 0.1, -0.5), Vector3(0.3, 0.5, -0.5), Vector3(-0.3, 0.5, -0.5), Vector3.BACK)
		if s < 0.0:      # within: its floor, its own dark vault, and fire at the back
			k.flat("m.ash", _oval(0.0, -1.02, 0.80, 0.92), 0.862)
			var inn := PackedVector2Array()
			for j in 11:
				var y := 0.78 * (1.0 - pow(1.0 - j / 10.0, 1.5))
				inn.append(Vector2(0.76 * sqrt(maxf(0.0, 1.0 - y / 0.78)), 0.862 + y))
			var c2 := 0
			while inn[c2].y < 1.34:
				c2 += 1
			k.push(k.at(Vector3(0, 0, -1.02)) * Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.68)), Vector3.ZERO))      # (no deeper than the wall behind it)
			k.lathe("m.soot", inn.slice(0, c2 + 1), 26, PI * 0.5 + 0.47, PI * 2.5 - 0.47, true)
			k.lathe("m.soot", inn.slice(c2), 26, 0.0, TAU, true)
			k.pop()
			k.push(k.at(Vector3(0.02, 0.858, -1.31)) * Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.44)), Vector3.ZERO))
			k.lathe("g.valve", PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.40, 0.045), Vector2(0.30, 0.050), Vector2(0.20, 0.085), Vector2(0.10, 0.075), Vector2(0.0, 0.10)]), 15)      # (what is left of the fire, raked to the back)
			k.pop()
			for j in 5:
				k.push(k.at(Vector3(-0.26 + 0.14 * j, 0.925 + 0.012 * (j % 2), -1.28 + 0.03 * (j % 3)), 0.5 + j * 1.3))
				k.bx("m.soot", -0.11, -0.026, -0.030, 0.11, 0.026, 0.030, 0.008)
				k.pop()
			for j in 5:
				k.put("kit_loaf", k.at(Vector3([-0.30, 0.02, 0.33, -0.16, 0.18][j], 0.866, [-0.94, -0.98, -0.92, -0.62, -0.60][j]), j))
		else:      # (the other is being heated: one sees as much of it as its door lets out)
			k.quad("g.valve", Vector3(-0.33, 0.865, -0.42), Vector3(0.33, 0.865, -0.42), Vector3(0.33, 1.13, -0.42), Vector3(-0.33, 1.13, -0.42), Vector3.BACK)
			k.quad("m.soot", Vector3(-0.33, 1.13, -0.42), Vector3(0.33, 1.13, -0.42), Vector3(0.33, 1.40, -0.42), Vector3(-0.33, 1.40, -0.42), Vector3.BACK)
			k.quad("m.ash", Vector3(-0.33, 0.862, -0.42), Vector3(0.33, 0.862, -0.42), Vector3(0.33, 0.862, -0.10), Vector3(-0.33, 0.862, -0.10), Vector3.UP)
		# its door: iron, on two hinges. One stands open, one ajar
		k.push(k.at(Vector3(-0.35, 0.86, -0.10), -1.95 if s < 0.0 else -0.24))
		k.push(k.at(Vector3(0.35, 0, 0)))
		var plate := PackedVector2Array([Vector2(-0.34, 0.0), Vector2(0.34, 0.0), Vector2(0.34, 0.15)])
		for j in 11:
			var u := 1.0 - (j + 1) / 6.0
			plate.append(Vector2(0.34 * u, 0.15 + 0.36 * (1.0 - u * u)))
		P.slab(k, "m.iron2", plate, 0.0, 0.022)
		for y: float in [0.10, 0.27]:
			k.bx("m.iron", -0.36, y, 0.02, 0.24, y + 0.035, 0.034, 0.003)
		k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0.20, 0.13, 0.03), Vector3(0.20, 0.13, 0.09), Vector3(0.20, 0.27, 0.09), Vector3(0.20, 0.27, 0.03)]), 0.02, 3), 0.010, 6)
		k.pop()
		k.pop()
		k.pop()
	# between them, wood; and what one puts them in and takes them out with, as long as the oven is deep
	for r in 8:
		for j in 6:
			var h := absi(hash([r, j, "bw"]))
			k.put("kit_split", k.at(Vector3(-0.31 + 0.122 * j, 0.055 + 0.112 * r, 16.12 + 0.012 * (h % 5))) * Transform3D(Basis(Vector3.BACK, h % 6), Vector3.ZERO))
	k.sol_box(-0.42, 0.0, 15.85, 0.42, 1.0, 16.4)
	for q: Array in [[-0.30, 0.10], [0.16, -0.07], [0.42, -0.13]]:
		k.push(k.at(Vector3(q[0], 0.0, 15.78)) * Transform3D(Basis(Vector3.BACK, q[1]) * Basis(Vector3.RIGHT, 0.20), Vector3.ZERO))
		k.tube("m.pale", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 1.95, 0)]), 0.015, 7, true)
		P.slab(k, "m.pale", PackedVector2Array([Vector2(-0.03, 1.9), Vector2(0.03, 1.9), Vector2(0.15, 2.04), Vector2(0.16, 2.34), Vector2(0.10, 2.42), Vector2(-0.10, 2.42), Vector2(-0.16, 2.34), Vector2(-0.15, 2.04)]), -0.008, 0.008)
		k.pop()
	z.omni(Vector3(-OVEN, 1.28, OZ - 0.80), Color(1.0, 0.52, 0.22), 0.62, 2.4, {"att": 1.0, "fog": 0.0, "gi": 0, "shadow": false})      # (within)
	z.omni(Vector3(-OVEN, 1.15, OZ - OR - 0.62), Color(1.0, 0.50, 0.21), 0.9, 3.6, {"att": 1.3, "fog": 0.6, "gi": 1, "shadow": false})
	z.omni(Vector3(OVEN - 0.30, 1.08, OZ - OR - 0.34), Color(1.0, 0.50, 0.20), 0.45, 3.0, {"att": 1.3, "fog": 0.5, "gi": 0, "shadow": false})


# ------------------------------------------------------------------ the scullery
static func rake(z: float) -> float:      # how high its vault is there
	var q := clampf((z - SA.y) / (SB.y - SA.y), 0.0, 1.0)
	return SH0 + (SH1 - SH0) * (1.0 - q * q)


static func _scull(k: Kit, z: Variant) -> void:
	var c := (SA + SB) * 0.5
	k.flat("f.flag.scull", box2(SA.x, SA.y, SB.x, SB.y), 0.0)
	k.flat("f.flag.scull", box2(SA.x - 0.6, -16.72, SA.x, -15.28), 0.0)
	k.flat("f.flag.scull", box2(SB.x, -16.62, 9.0, -15.38), 0.0)
	k.sol_floor(box2(SA.x - 0.7, SA.y - 0.2, SB.x + 1.5, -8.9), 0.0, 0.6)
	M.wall(k, "m.lime.smoke", M.Flat.new(Vector2(SA.x, SB.y), SB, c), 1.45, 0.0, SH0, [{"s": -SA.x, "w": 1.8, "h": 2.5, "rise": 1.4, "nosill": true, "n": 22, "trim": ["m.hone.fire", 0.15, 0.03]}])
	_joint(k, 0.0, 1.8, 2.5, 1.4, 2.0)
	var ops: Array = []
	for b in 5:
		ops.append({"s": BAY * (b + 0.5), "w": 2.02, "y": 1.36, "h": 2.76, "rise": 2.0, "n": 22, "shut": true, "fill": "p.sky", "fill_d": 0.46, "net": "x.quarry", "net_d": 0.44, "frame": ["m.beam", 0.08, 0.12, 0.34]})
	M.wall(k, "m.lime.smoke", M.Flat.new(SA, Vector2(SB.x, SA.y), c), 0.6, 0.0, SH1, ops, {"back": true, "sillkey": "m.hone.fire"})
	for q: Array in [[SA.x, 0.6, 1.4, 2.4, 1.0], [SB.x, 1.4, 1.2, 2.4, -1.0]]:
		M.wall(k, "m.lime.smoke", M.Flat.new(Vector2(q[0], SA.y), Vector2(q[0], SB.y), c), q[1], 0.0, SH0, [{"s": 6.0, "w": q[2], "h": q[3], "rise": 1.3, "nosill": true, "n": 20, "trim": ["m.hone.fire", 0.14, 0.03]}])
		var n := Vector3(q[4], 0, 0)
		for j in 18:
			var z0 := lerpf(SA.y, SB.y, j / 18.0)
			var z1 := lerpf(SA.y, SB.y, (j + 1) / 18.0)
			var u: float = -float(q[4])
			M.q4(k, "m.lime.smoke", [Vector3(q[0], SH0, z0), Vector3(q[0], SH0, z1), Vector3(q[0], rake(z1), z1), Vector3(q[0], rake(z0), z0)], [n, n, n, n], [Vector2(u * z0, -SH0), Vector2(u * z1, -SH0), Vector2(u * z1, -rake(z1)), Vector2(u * z0, -rake(z0))])
	M.vault(k, "m.tvl", Vector2(SA.x - 0.06, SA.y), Vector2(SB.x + 0.06, SA.y), 2.0 * (SB.y - SA.y), SH0, SH1 - SH0, {"from": 0.5, "to": 1.0, "n": 26})
	# the ribs, and the piers they lean on; between them the basins, and over each its window
	for j in range(0, 6):
		var x := SA.x + BAY * j + (0.17 if j == 0 else (-0.17 if j == 5 else 0.0))
		var pts := PackedVector3Array()
		for i in 21:
			var zz := lerpf(SB.y, SA.y, i / 20.0)
			pts.append(Vector3(x, rake(zz) + 0.01, zz))
		_along(k, "m.brickr.fire", pts, Vector3.RIGHT, Vector3.DOWN, 0.34, 0.24, PackedVector2Array(SQUARE))
		k.bx("m.hone.fire", x - 0.22, SH0 - 0.44, SB.y - 0.20, x + 0.22, SH0 - 0.20, SB.y + 0.02, 0.03)
		k.bx("m.brickr.fire", x - 0.17, 0.0, SA.y, x + 0.17, SH1 - 0.2, SA.y + 0.80, 0.03, "nb")
		k.bx("m.hone.fire", x - 0.21, SH1 - 0.52, SA.y, x + 0.21, SH1 - 0.36, SA.y + 0.86, 0.03, "n")
		k.sol_box(x - 0.17, 0.0, SA.y, x + 0.17, 3.0, SA.y + 0.80)
	for q: Array in [[SA.x + 0.02, -1.06], [1.06, SB.x - 0.02]]:
		k.bx("m.hone.fire", q[0], 0.0, SB.y - 0.05, q[1], 0.24, SB.y, 0.012, "b")
	for b in 5:
		_basin(k, b)
	for q: Array in RACKS:
		k.put(_rack(k), k.at(Vector3(q[0], 0, q[1])))
	_drying(k)
	_larder(k)
	_hoist(k, z)
	_pegs(k)
	for q: Array in [[-3.4, -15.9], [3.6, -15.9]]:
		_hung(k, 0.8, 0.20, 0.46, Vector3(q[0], rake(q[1]) - 0.02, q[1]))
		z.lit(z.omni(Vector3(q[0], rake(q[1]) - 1.52, q[1]), Color(1.0, 0.68, 0.38), 2.0, 8.5, {"att": 1.2, "fog": 0.5, "shadow": q[0] < 0.0, "gi": 1 if q[0] < 0.0 else 0}), "night", 0.10)


## one of the five: the water comes into the last, and goes from each into the next, down to the drain by the hoist
static func _basin(k: Kit, b: int) -> void:
	var xa := SA.x + BAY * b + (0.34 if b == 0 else 0.17)
	var xb := SA.x + BAY * (b + 1) - (0.34 if b == 4 else 0.17)
	var zf := SA.y + 0.78
	var wy := 0.74 + 0.02 * b
	k.bx("m.hone.fire", xa, 0.0, zf - 0.02, xb, 0.93, zf + 0.10, 0.022, "b")
	k.bx("m.hone.fire", xa, 0.0, zf + 0.10, xb, 0.10, zf + 0.26, 0.012, "nb")
	k.flat("water.b", box2(xa, SA.y, xb, zf - 0.02), wy)
	k.sol_box(xa, 0.0, SA.y, xb, 0.93, zf + 0.10)
	var u := xa
	M.q4(k, "m.mosa", [Vector3(xa, wy - 0.02, SA.y + 0.012), Vector3(xb, wy - 0.02, SA.y + 0.012), Vector3(xb, 1.355, SA.y + 0.012), Vector3(xa, 1.355, SA.y + 0.012)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK],
		[Vector2(0, 0.0), Vector2((xb - u) * 1.33, 0.0), Vector2((xb - u) * 1.33, -(1.355 - wy + 0.02) * 1.33), Vector2(0, -(1.355 - wy + 0.02) * 1.33)])
	var x := (xa + xb) * 0.5
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(x, 1.20, SA.y), Vector3(x, 1.22, SA.y + 0.26), Vector3(x, 1.10, SA.y + 0.31)]), 0.05, 5), 0.021, 9)
	k.lathe_z("m.brass", Vector3(x, 1.20, SA.y + 0.013), 0.048, 0.016, 16)
	k.tube("glass", PackedVector3Array([Vector3(x, 1.10, SA.y + 0.31), Vector3(x, 0.94, SA.y + 0.325), Vector3(x, wy, SA.y + 0.33)]), PackedFloat32Array([0.012, 0.008, 0.009]), 7)
	for j in 7 - b:      # what is in it: fewer and fewer
		var h := absi(hash([b, j, "wash"]))
		k.put("kit_wet", k.at(Vector3(xa + 0.24 + (xb - xa - 0.48) * float(h % 101) / 101.0, wy - 0.030 + 0.008 * (h % 3), SA.y + 0.16 + 0.46 * float(h / 101 % 53) / 53.0), h % 6) * Transform3D(Basis(Vector3.RIGHT, 0.5 * sin(h * 0.7)), Vector3.ZERO))
	for j in 2:
		k.put("kit_stack", k.at(Vector3(xa + 0.30 + 0.20 * j + 0.3 * (b % 2), 0.93, zf + 0.04 - 0.0), j + b))
	if b < 4:      # what each lets into the next: a notch in the pier, and the water in it
		k.bx("m.hone.fire", xb - 0.01, wy + 0.01, SA.y + 0.24, xb + 0.35, wy + 0.10, SA.y + 0.54, 0.0, "ew")


const RACKS := [[-1.85, -18.55], [1.85, -18.55], [-1.85, -13.1], [1.85, -13.1]]


## what they dry on: two sides, eight rails to a side, fifteen bowls to a rail
static func _rack(k: Kit) -> String:
	if k.has_part("kit_rack"):
		return "kit_rack"
	var p := k.part("kit_rack", 0.0)
	for e: float in [-1.0, 1.0]:
		for i in 8:
			var y := 0.30 + 0.225 * i
			var x := e * (0.40 - 0.034 * i)
			p.bx("m.timb.wax", x - 0.012, y, -1.275, x + 0.012, y + 0.020, 1.275, 0.0)
			p.bx("m.timb.wax", x - e * 0.095 - 0.012, y + 0.075, -1.275, x - e * 0.095 + 0.012, y + 0.095, 1.275, 0.0)
		for s: float in [-1.0, 1.0]:
			P.slope(p, "m.timb", Vector3(e * 0.445, 0.0, s * 1.29), Vector3(e * 0.10, 2.10, s * 1.29), 0.05, 0.06, true)
			P.slope(p, "m.timb", Vector3(e * 0.3330, 0.20, s * 1.29), Vector3(e * 0.0520, 2.06, s * 1.29), 0.04, 0.06, true)      # (what the inner rails lie in)
	for s: float in [-1.0, 1.0]:
		p.bx("m.timb", -0.38, 0.20, s * 1.29 - 0.02, 0.38, 0.26, s * 1.29 + 0.02, 0.0)
		p.bx("m.timb", -0.24, 1.08, s * 1.29 - 0.02, 0.24, 1.13, s * 1.29 + 0.02, 0.0)
	p.bx("m.timb", -0.09, 2.06, -1.42, 0.09, 2.13, 1.42, 0.012)
	p.bx("m.iron", -0.42, 0.012, -1.24, 0.42, 0.030, 1.24, 0.0, "b")      # a tray for what drips
	p.sol_box(-0.43, 0.0, -1.32, 0.43, 2.1, 1.32)
	return "kit_rack"


## three sittings of three hundred and twenty: nine hundred and sixty, less those that are elsewhere
static func _drying(k: Kit) -> void:
	var b := k.part("kit_wet", 26.0)
	b.lathe("m.pale.bowl", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.038, 0.0), Vector2(0.076, 0.066), Vector2(0.068, 0.062), Vector2(0.0, 0.012)]), 11)
	for r in 4:
		for e: float in [-1.0, 1.0]:
			for i in 8:
				for j in 15:
					var h := absi(hash([r, e, i, j, "dry"]))
					if h % 17 == 0 or (r == 1 and e < 0.0 and i > 3 and j > 9):
						continue
					var p := Vector3(float(RACKS[r][0]) + e * (0.40 - 0.034 * i - 0.075), 0.30 + 0.225 * i + 0.094, float(RACKS[r][1]) - 1.155 + 0.165 * j)
					k.put("kit_wet", k.at(p, e * PI * 0.5 + 0.05 * (h % 5 - 2)) * Transform3D(Basis(Vector3.RIGHT, 1.95 + 0.05 * (h / 5 % 3)), Vector3(0, 0, -0.02)))


static func _larder(k: Kit) -> void:      # the cool end: what keeps
	for q: Array in [[-19.4, 0], [-12.75, 1]]:
		k.push(k.at(Vector3(SB.x, 0, q[0]), -PI * 0.5))
		for y: float in [0.50, 0.98, 1.46, 1.94]:
			k.bx("m.timb.wax", -1.72, y, 0.0, 1.72, y + 0.04, 0.46, 0.006, "n")
		for x: float in [-1.70, 0.0, 1.70]:
			k.bx("m.timb", x - 0.03, 0.0, 0.0, x + 0.03, 2.10, 0.42, 0.004, "nb")
		k.sol_box(-1.74, 0.0, 0.0, 1.74, 2.0, 0.46)
		for i in 4:
			var y := 0.54 + 0.48 * i
			for j in 9:
				var h := absi(hash([q[1], i, j, "larder"]))
				var x := -1.50 + 0.375 * j
				if absf(x) < 0.12:
					continue
				if h % 8 == 0:
					continue
				match (i + int(q[1]) * 2) % 4:
					0: k.put(P.jar(k, 0.15, 0.32, ["m.pot", "m.terrad"][h % 2]), k.at(Vector3(x, y, 0.22), h % 6))
					1: k.put(P.jar(k, 0.12, 0.25, ["m.white", "m.pot", "m.lack"][h % 3]), k.at(Vector3(x, y, 0.20), h % 6))
					2:      # cheeses, in cloth
						k.lathe_at("m.rind", Vector2(x, 0.23), PackedVector2Array([Vector2(0.0, y), Vector2(0.13, y), Vector2(0.15, y + 0.02), Vector2(0.15, y + 0.09), Vector2(0.13, y + 0.115), Vector2(0.0, y + 0.118)]), 18)
						if h % 3 == 0:
							k.lathe_at("m.rind", Vector2(x + 0.01, 0.235), PackedVector2Array([Vector2(0.0, y + 0.118), Vector2(0.12, y + 0.118), Vector2(0.14, y + 0.138), Vector2(0.14, y + 0.20), Vector2(0.12, y + 0.22), Vector2(0.0, y + 0.223)]), 18)
					3:
						k.put(P.basket(k, 0.16, 0.20), k.at(Vector3(x, y, 0.23), h % 6))
						k.push(k.at(Vector3(x, y + 0.17, 0.23)))
						_heap(k, ["onion", "turnip", "carrot"][h % 3], 0.13, 5, h % 9)
						k.pop()
		k.pop()
	for q: Array in [[6.9, -11.05, 0.36, 0.92], [6.05, -10.95, 0.32, 0.84], [5.3, -11.0, 0.34, 0.88], [4.55, -10.92, 0.28, 0.70]]:      # standing jars: salt, oil, what is in brine
		k.put(P.jar(k, q[2], q[3], "m.pot"), k.at(Vector3(q[0], 0, q[1]), q[0]))
		k.sol_cyl(Vector3(q[0], 0, q[1]), q[2], q[3])
	# tomorrow's roots, half done
	k.push(k.at(Vector3(4.75, 0, -19.1), 0.12))
	k.bx("m.timb.wax", -0.55, 0.50, -0.42, 0.55, 0.55, 0.42, 0.012)
	for e: float in [-0.42, 0.42]:
		P.slab_leg(k, "m.timb", e, 0.62, 0.50)
	k.sol_box(-0.55, 0.0, -0.42, 0.55, 0.55, 0.42)
	k.push(k.at(Vector3(-0.24, 0.55, 0.04)))
	_heap(k, "carrot", 0.24, 12, 8)
	k.pop()
	k.lathe_at("m.pot", Vector2(0.28, -0.06), PackedVector2Array([Vector2(0.0, 0.55), Vector2(0.12, 0.55), Vector2(0.20, 0.61), Vector2(0.22, 0.70), Vector2(0.22, 0.70), Vector2(0.20, 0.70), Vector2(0.16, 0.61), Vector2(0.0, 0.58)]), 20)
	k.push(k.at(Vector3(0.28, 0.63, -0.06)))
	_heap(k, "turnip", 0.17, 7, 1)
	k.pop()
	for q: Array in [[-0.98, 0.10], [0.98, -0.16], [0.10, 0.90]]:
		_stool(k, q[0], q[1], q[0])
	k.pop()
	for q: Array in [[5.85, -18.0, "turnip"], [5.95, -20.1, "cabbage"], [3.55, -20.1, "carrot"]]:
		k.put(P.basket(k, 0.32, 0.42), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.32, 0.42)
		k.push(k.at(Vector3(q[0], 0.40, q[1])))
		_heap(k, q[2], 0.28, 14 if q[2] != "cabbage" else 7, 3)
		k.pop()


static func _hoist(k: Kit, z: Variant) -> void:      # what has come up, and what is written down about it
	for q: Array in [[-7.75, -11.0, 0.0], [-7.12, -10.95, 1.0], [-6.5, -11.02, 2.0], [-5.88, -10.96, 3.0], [-7.78, -11.62, 4.0], [-7.16, -11.58, 5.0], [-6.52, -11.64, 0.6], [-7.74, -12.24, 1.4], [-7.83, -12.90, 2.2], [-5.83, -12.24, 3.6], [-5.86, -11.60, 0.3], [-7.10, -12.22, 5.1], [-6.46, -12.26, 3.3]]:
		k.put("kit_sack", k.at(Vector3(q[0], 0, q[1]), q[2]))
	# the slate
	k.push(k.at(Vector3(SA.x, 0, -13.75), PI * 0.5))
	k.bx("m.timb.wax", -0.72, 0.92, 0.0, 0.72, 2.34, 0.035, 0.008, "n")
	k.bx("m.black", -0.66, 0.98, 0.030, 0.66, 2.28, 0.040, 0.002, "n")
	k.bx("m.timb.wax", -0.72, 0.86, 0.0, 0.72, 0.90, 0.10, 0.008, "n")
	for q: Array in [[0.18, 0.012], [0.05, 0.010], [-0.33, 0.012]]:
		k.tube("c.white", PackedVector3Array([Vector3(q[0], 0.908, 0.06), Vector3(float(q[0]) + 0.05, 0.908, 0.065)]), float(q[1]) * 0.7, 5, true)
	for l in 8:      # (strokes, five to a bundle; the last line has eight, and always has)
		var n: int = [31, 27, 34, 22, 16, 29, 12, 8][l]
		var y := 2.16 - 0.155 * l
		k.push(k.at(Vector3(-0.58, y, 0.0415)) * Transform3D(Basis.from_scale(Vector3(0.085, 0.085, 1.0)), Vector3.ZERO))
		P.wheel(k, 0.4, {"key": "c.white", "d": 0.004, "glass": false, "lobes": false}) if l == 7 else k.quad("c.white", Vector3(-0.4, -0.3, 0), Vector3(0.4, -0.3, 0), Vector3(0.3, 0.3, 0), Vector3(-0.3, 0.3, 0), Vector3.BACK)
		k.pop()
		for j in n:
			var x := -0.46 + 0.017 * (j % 5) + 0.114 * (j / 5) + 0.0
			var lean_ := 0.004 * (absi(hash([l, j])) % 3 - 1)
			if j % 5 == 4:
				k.quad("c.white", Vector3(x - 0.080, y - 0.030, 0.0415), Vector3(x - 0.076, y - 0.034, 0.0415), Vector3(x - 0.004, y + 0.032, 0.0415), Vector3(x - 0.008, y + 0.036, 0.0415), Vector3.BACK)
			else:
				k.quad("c.white", Vector3(x, y - 0.035, 0.0415), Vector3(x + 0.0050, y - 0.035, 0.0415), Vector3(x + 0.0050 + lean_, y + 0.035, 0.0415), Vector3(x + lean_, y + 0.035, 0.0415), Vector3.BACK)
	k.pop()
	k.push(k.at(Vector3(SA.x, 0, -12.72), PI * 0.5))      # (whoever writes on it needs a lamp by day as well: that wall has its back to the windows)
	k.put(P.sconce(k), k.at(Vector3(0, 1.86, 0.012)))
	k.pop()
	z.omni(Vector3(SA.x + 0.42, 2.05, -12.74), Color(1.0, 0.70, 0.40), 1.25, 4.6, {"att": 1.3, "fog": 0.5, "shadow": false})
	# the balance: one lever, two pans
	k.push(k.at(Vector3(-6.4, 0, -13.7), 0.9))
	k.bx("m.timb", -0.34, 0.0, -0.05, 0.34, 0.07, 0.05, 0.01, "b")
	k.bx("m.timb", -0.05, 0.0, -0.30, 0.05, 0.07, 0.30, 0.01, "b")
	k.tube("m.timb.wax", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 1.62, 0)]), PackedFloat32Array([0.045, 0.032]), 10, true)
	k.push(k.at(Vector3(0, 1.56, 0.0)) * Transform3D(Basis(Vector3.BACK, 0.07), Vector3.ZERO))
	k.tube("m.brass", PackedVector3Array([Vector3(-0.62, 0.0, 0.05), Vector3(0.0, 0.045, 0.05), Vector3(0.62, 0.0, 0.05)]), PackedFloat32Array([0.011, 0.020, 0.011]), 8, true)
	k.lathe_z("m.brass", Vector3(0, 0.045, 0.02), 0.035, 0.07, 14)
	k.pop()
	for e: float in [-1.0, 1.0]:
		var top := Vector3(e * 0.62, 1.56 + e * 0.043, 0.05)
		for j in 3:
			var a := TAU * j / 3.0
			k.tube("m.brassd", PackedVector3Array([top, top + Vector3(cos(a) * 0.21, -0.66, sin(a) * 0.21)]), 0.0035, 4)
		k.lathe_at("m.brass", Vector2(top.x, top.z), PackedVector2Array([Vector2(0.0, top.y - 0.72), Vector2(0.14, top.y - 0.705), Vector2(0.225, top.y - 0.655), Vector2(0.225, top.y - 0.655), Vector2(0.20, top.y - 0.665), Vector2(0.0, top.y - 0.705)]), 22)
	k.sol_box(-0.84, 0.0, -0.18, 0.84, 1.7, 0.28)
	k.pop()
	# towels, over a rail
	k.push(k.at(Vector3(SA.x, 0, -19.2), PI * 0.5))
	k.tube("m.timb", PackedVector3Array([Vector3(-0.95, 1.62, 0.10), Vector3(0.95, 1.62, 0.10)]), 0.017, 8, true)
	for e: float in [-0.90, 0.90]:
		k.bx("m.timb", e - 0.02, 1.58, 0.0, e + 0.02, 1.66, 0.12, 0.004, "n")
	for j in 4:
		k.put(_towel(k), k.at(Vector3(-0.66 + 0.44 * j, 1.62, 0.10), 0.0) * Transform3D(Basis.from_scale(Vector3(0.92 + 0.05 * (j % 3), 0.86 + 0.10 * (j * 5 % 3), 1.0)), Vector3.ZERO))
	k.pop()


## along the wall to the kitchen: what is wanted every hour, on pegs; and the boards, on end
static func _pegs(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, SB.y), PI))      # (x to the west, z into the room)
	for q: Array in [[-6.9, -1.45], [1.45, 5.0]]:
		k.bx("m.timb.wax", q[0], 1.74, 0.0, q[1], 1.82, 0.035, 0.008, "n")
		var n := roundi((float(q[1]) - float(q[0])) / 0.42)
		for j in n:
			var x := lerpf(q[0], q[1], (j + 0.5) / n)
			var h := absi(hash([j, n, "peg"]))
			k.tube("m.timb.wax", PackedVector3Array([Vector3(x, 1.775, 0.03), Vector3(x, 1.79, 0.105)]), 0.010, 6, true)
			match [0, 1, 0, 2, 3, 0, 1, 4][h % 8]:
				0: k.put(_towel(k), k.at(Vector3(x, 1.775, 0.085)) * Transform3D(Basis.from_scale(Vector3(0.62, 0.80 + 0.08 * (h % 4), 0.7)), Vector3.ZERO))
				1: k.put("kit_sieve", k.at(Vector3(x, 1.48, 0.055)) * Transform3D(Basis(Vector3.RIGHT, 1.50).scaled(Vector3.ONE * 0.62), Vector3.ZERO))
				2: k.put("kit_ladle", k.at(Vector3(x, 1.79, 0.075), 0.2 * (h % 5)))
				3: k.put("kit_herb", k.at(Vector3(x, 1.77, 0.085), h % 6))
	for j in 4:      # boards for forty bowls, on end
		k.push(k.at(Vector3(2.0 + 0.09 * j, 0.0, 0.40 - 0.03 * j), 0.05 * (j % 2)) * Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3.ZERO))
		k.bx("m.pale", -0.21, 0.0, -0.014, 0.21, 1.52 + 0.05 * (j % 3), 0.014, 0.006)
		k.pop()
	k.sol_box(1.75, 0.0, 0.0, 2.55, 1.5, 0.44)
	k.pop()


static func _towel(k: Kit) -> String:
	if k.has_part("kit_towel"):
		return "kit_towel"
	var p := k.part("kit_towel", 40.0)
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		for c in 11:
			var u := -1.0 + c / 5.0
			var f := 0.012 * sin(c * 1.9)
			if t < 0.42:
				row.append(Vector3(u * 0.185, -0.62 * (1.0 - t / 0.42), -0.022 + f * (1.0 - t / 0.42)))
			elif t < 0.58:
				var a := PI * (t - 0.42) / 0.16
				row.append(Vector3(u * 0.185, 0.020 * sin(a), -0.020 * cos(a)))
			else:
				row.append(Vector3(u * 0.185, -0.74 * (t - 0.58) / 0.42, 0.022 + f * (t - 0.58) / 0.42))
		rows.append(row)
	p.sheet("c.linen", rows, false, 1.0, true)
	return "kit_towel"


# ------------------------------------------------------------------ the barley, that jumps
static func _grains(z: Variant) -> ShaderMaterial:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mm.mesh = q
	mm.instance_count = 900
	for j in 900:
		var h := absi(hash([j, "grain"]))
		mm.set_instance_transform(j, Transform3D.IDENTITY)
		mm.set_instance_custom_data(j, Color(float(h % 997) / 997.0, float(h / 997 % 991) / 991.0, float(h / 31 % 983) / 983.0, float(h / 77 % 101) / 101.0))
	mm.custom_aabb = AABB(Vector3(-0.8, -0.1, -0.8), Vector3(1.6, 0.6, 1.6))
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_kitchen_grain.gdshader")
	var mi := MultiMeshInstance3D.new()
	mi.name = "Barley"
	mi.multimesh = mm
	mi.material_override = s
	mi.transform = side(22.5 + 45.0 * 4) * Transform3D(Basis.IDENTITY, PAN + Vector3(0, 0.122, 0))
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta("moves", true)
	(z as Node3D).add_child(mi)
	return s


# ------------------------------------------------------------------ the light
## when they burn: from the hour of the clapper to the last bowl, high; in the night low; and on Tarsde not at all
static func burning(day: float, h: float) -> int:
	if posmod(int(floorf(day)), 7) == 3:
		return 0
	return 2 if h > 4.2 and h < 20.2 else 1


static func _burn(z: Variant, hi: Kit, lo: Kit) -> void:
	var host: Node = z.host
	var a: Node3D = z.mover("FiresHigh", hi)
	var b: Node3D = z.mover("FiresLow", lo)
	var lamps: Array = []
	for j in 7:
		var p := side(22.5 + 45.0 * j) * Vector3(0, 0.98, 1.06)
		var att := 1.15
		if j in [0, 4]:      # (over a pan the lamp may not stand close)
			p = side(22.5 + 45.0 * j) * Vector3(0, 1.40, 1.34)
		elif j in [1, 5]:      # (before cauldron and kettle, under the belly: at 0.98 it would stand in the porridge. So near to iron and ash it may not grow as fast)
			p = side(22.5 + 45.0 * j) * Vector3(0, 0.66, 1.24 if j == 1 else 1.18)
			att = 0.55
		var e: float = [2.8, 1.8, 2.4, 2.4, 3.0, 1.8, 1.5][j]
		lamps.append([z.omni(p, Color(1.0, 0.63, 0.33), e, 6.6, {"att": att, "fog": 0.7, "shadow": j in [1, 2, 3, 5], "cube": j in [1, 5]}), e])
	var was := [-1]
	var set_ := func() -> void:
		var now := burning(float(host.get("sim_day")), float(host.get("sim_hour")))
		if now == was[0]:
			return
		was[0] = now
		a.visible = now == 2
		b.visible = now == 1
		for q: Array in lamps:
			(q[0] as Light3D).light_energy = float(q[1]) * [0.0, 0.60, 1.0][now]
			(q[0] as Light3D).visible = now > 0
	set_.call()
	z.tick(func(_dt: float) -> void: set_.call())


static func _light(_k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	host.call("with_day", "p.dayw", "up", 1.0, 0.02)
	var sky := Color(0.88, 0.93, 1.0)
	# the round room: one hole at the top, and what comes down by it is blue with smoke
	var day: Light3D = z.lit(z.area(Vector3(0, TOP + 0.5, 0), Vector3(0, -1, 0.02), 2.0, 2.0, sky, 2.6, 24.0, {"spec": 0.1, "fog": 1.0}), "day", 0.03)
	z.lit(z.spot(Vector3(0.30, TOP + 0.3, -0.22), Vector3.ZERO, sky, 12.0, 26.0, 54.0, {"att": 1.0, "edge": 0.7, "shadow": true, "size": 0.45, "spec": 0.1, "fog": 0.0}), "day", 0.0)      # (the part of it that throws a shadow. A wide lamp's shadow is folded into a round map, and from up here the fold lay black across the vault. And not in the middle: there hangs the rod of the hoop, and a lamp that stands in a thing gives no bounce)
	z.fall("Day", Vector3.ZERO, Vector2(0.84, 1.75), Vector2(TOP, 1.02), day, {"k": 0.027, "e": 1.0, "edge": 0.75, "streak": 0.5, "dust": 0.7})
	var moon: Light3D = z.lit(z.area(Vector3(0, TOP + 0.5, 0), Vector3(0, -1, 0.02), 2.0, 2.0, Color(0.60, 0.72, 1.0), 0.95, 24.0, {"spec": 0.25, "fog": 1.0, "gi": 0}), "night", 0.0)
	z.fall("Moon", Vector3.ZERO, Vector2(0.84, 1.75), Vector2(TOP, 1.02), moon, {"k": 0.022, "e": 1.0, "edge": 0.75, "streak": 0.4, "dust": 0.4})
	z.dust(Vector3(0, 6.0, 0), Vector3(5, 9, 5), 160, Color(0.9, 0.94, 1.0), 0.010)
	# the eighth: seven flues have smoke in them, and one has the sky
	var f8 := side(337.5)
	var by: Light3D = z.lit(z.area(f8 * Vector3(0, 5.3, R - lean(5.3) + 0.30), Vector3(0, -1, 0.01), 0.62, 0.5, sky, 3.4, 7.0, {"spec": 0.2, "fog": 0.6}), "day", 0.03)
	z.fall("Eighth", f8 * Vector3(0, 0, 0.74), Vector2(0.46, 0.66), Vector2(5.2, 0.30), by, {"k": 0.030, "e": 1.0, "edge": 0.8, "streak": 0.3, "dust": 0.8})
	# the passage to the hatch: a window on the yard, at its end
	z.lit(z.area(Vector3((HXA + HXB) * 0.5, 2.35, HZ - 0.07), Vector3(0.0, -0.16, -1), 0.82, 1.9, sky, 2.6, 15.0, {"spec": 0.35, "fog": 0.9, "shadow": true}), "day", 0.02)
	# the bakery: a slot of paper over the table
	z.lit(z.area(Vector3(0, BS + BH + 0.42, 13.4), Vector3(0.0, -1, 0.02), SLOT * 1.9, SLOTW * 11.0, Color(1.0, 0.96, 0.88), 2.9, 11.0, {"spec": 0.15, "fog": 0.8, "shadow": true, "blur": 1.6}), "day", 0.03)
	z.lit(z.area(Vector3(BA.x + 0.07, 2.70, 13.4), Vector3(1.0, -0.30, 0.0), 1.2, 1.4, sky, 1.9, 9.0, {"spec": 0.3, "fog": 0.8, "shadow": true}), "day", 0.03)
	z.lit(z.omni(Vector3(-5.0, 2.95, 13.4), Color(1.0, 0.68, 0.38), 1.5, 6.5, {"att": 1.2, "fog": 0.5, "shadow": false, "gi": 0}), "night", 0.10)
	z.lit(z.omni(Vector3(4.2, 2.95, 13.4), Color(1.0, 0.68, 0.38), 1.5, 6.5, {"att": 1.2, "fog": 0.5, "shadow": false}), "night", 0.10)
	z.dust(Vector3(0, 2.0, 13.4), Vector3(9, 3, 4), 160, Color(1.0, 0.95, 0.86), 0.008)
	# the scullery: five windows to the north, and at noon the sun by them, over the water and between the bowls
	for b in 5:
		z.lit(z.area(Vector3(SA.x + BAY * (b + 0.5), 2.75, SA.y + 0.12), Vector3(0, -0.10, 1), 2.0, 2.3, sky, 0.95, 16.0, {"spec": 0.3, "fog": 0.8, "shadow": b % 2 == 0, "blur": 1.6}), "day", 0.03)
	z.lit(z.area(Vector3(-0.3, 1.7, -17.2), Vector3(0, 0.22, -1), 14.0, 2.2, Color(1.0, 0.93, 0.82), 0.13, 8.0, {"spec": 0.0, "fog": 0.0, "gi": 0}), "day", 0.0)
	var sun: SpotLight3D = z.sun("Sun", Vector3(-0.3, 2.7, SA.y - 0.4), 8.6, 10.5, {"az": Vector2(-80, 80), "reach": 26.0, "soft": 0.10})
	var wins: Array = []
	for b in 5:
		wins.append([SB.x - (SA.x + BAY * (b + 0.5)), 1.86, 1.44, 2.62, 1.9, 0.0])
	z.shafts("Beams", Transform3D(Basis(Vector3.UP, PI), Vector3(SB.x, 0, SA.y)), wins, sun, Vector3(SA.x, 0.02, SA.y), Vector3(SB.x, SH1 - 0.1, SB.y), {"k": 0.0036, "thick": 0.6, "grey": 0.15, "net": 0.8})
	for q: Array in [[Vector3(-0.3, SH1 + 0.42, -16.2), Vector3(17.4, 0.3, 13.0)], [Vector3(SA.x - 0.75, 2.4, -16.2), Vector3(0.2, 4.6, 12.4)], [Vector3(9.15, 2.4, -16.2), Vector3(0.2, 4.6, 12.4)]]:      # (what the sun sees of the roof and of either end)
		z.cast_only.append([Transform3D(Basis.IDENTITY, q[0]), q[1]])
	z.dust(Vector3(-0.3, 2.0, -17.0), Vector3(15, 3.6, 9), 200, Color(1.0, 0.95, 0.86), 0.008)
	var no: Array = TAB.tails(["m.brass", "m.brass.cop", "m.brass.cop2", "x.quarry", "g.valve"], [".bak", ".scu"])
	# (they overlap by half a metre, in the thickness of the walls between, and there the one goes over into the other: where one ends and the next begins there is a toothed line
	# round the arch. The two smaller begin where the round wall has ended, so that no mesh of the round room lies in three)
	z.bounce(Vector3(-1.57, 7.6, 0), Vector3(20.94, 16.0, 19.0), {"energy": 0.95, "prop": 0.58, "without": no})
	z.bounce(Vector3(0.1, 2.2, -15.81), Vector3(18.4, 5.4, 13.58), {"energy": 1.05, "prop": 0.6, "more": true, "without": no})
	z.bounce(Vector3(-0.2, 2.3, 13.06), Vector3(18.8, 5.6, 8.08), {"energy": 1.1, "prop": 0.6, "more": true, "without": no})
	z.probe(Vector3(0, 7.0, 0), Vector3(17.0, 14.0, 17.0), {"off": Vector3(0, -4.0, 0), "far": 40.0})
	z.probe(Vector3(-0.3, 2.2, -16.2), Vector3(16.0, 4.6, 11.8), {"off": Vector3(0, -0.4, 0), "far": 30.0})
	z.probe(Vector3(-0.7, 2.1, 13.4), Vector3(16.8, 4.4, 6.2), {"off": Vector3(0, -0.4, 0), "far": 26.0})


# ------------------------------------------------------------------ what there is to do
static func still(host: Node) -> bool:
	return burning(float(host.get("sim_day")), float(host.get("sim_hour"))) == 0


static func _do(k: Kit, z: Variant, sand: ShaderMaterial) -> void:
	var host: Node = z.host
	var at := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	var A := func(az: float, p: Vector3) -> Vector3: return side(az) * p
	# the porridge
	var paddle: Vector3 = A.call(67.5, Vector3(0.36, 1.55, 1.12))
	z.use(A.call(67.5, Vector3(0.42, 1.4, 2.25)), "Stir", func(_c: Dictionary) -> bool:
		if still(host):
			host.call("toast", "It has set", "The paddle stands up in it by itself. On Tarsḍē the fires are out, and it is eaten cold, in slices.", 6.0)
			return true
		host.call("sound", "wood", at.call(paddle), 0.7)
		host.call("pass_time", 0.25, "It sets at the bottom", "The paddle is as long as an oar, and has to go right down, and round, and right down again. Otherwise it sets at the bottom, and then everybody has a piece of it.\n\nAfter a while somebody took the paddle back, and nodded.", Callable())
		return true, {"sub": "Somebody has to", "reach": 2.0, "toward": paddle})
	# the sand: warmth from one's own hand, and it begins to jump
	var hot := [0.0]
	var pan: Vector3 = A.call(202.5, PAN + Vector3(0, 0.12, 0))
	z.use(A.call(202.5, Vector3(-0.35, 1.4, 2.25)), "Hold a hand over the sand", func(_c: Dictionary) -> bool:
		if still(host):
			host.call("toast", "Cold", "It lies quite still, as sand does elsewhere.", 5.0)
			return true
		hot[0] = 1.0
		host.call("sound", "coin", at.call(pan), 0.35)
		host.call("toast", "Nearly", "The heat comes up to meet it. Round where one's hand is the barley has begun to jump, a grain, and a grain, and then all of them.\n\nThe cook has not looked up. *Nearly,* says the cook.", 7.0)
		return true, {"sub": "Not too near", "reach": 2.0, "toward": pan})
	z.tick(func(dt: float) -> void:
		hot[0] = maxf(0.0, float(hot[0]) - dt * 0.09)
		sand.set_shader_parameter("stir", smoothstep(0.0, 0.7, float(hot[0])))
		sand.set_shader_parameter("hot", [0.0, 0.22, 1.0][burning(float(host.get("sim_day")), float(host.get("sim_hour")))]))
	# the rim of a pot: it is how the house is told
	var rim: Vector3 = A.call(112.5, Vector3(-0.30, 1.28, 0.70))
	z.use(A.call(112.5, Vector3(-0.45, 1.4, 2.25)), "Tap the rim", func(_c: Dictionary) -> bool:
		if still(host):
			host.call("toast", "Nobody", "On Tarsḍē it is not done. A cook has put a hand over the ladle, and shaken a head, and smiled.", 6.0)
			return true
		host.call("sound", "bowl", at.call(rim), 0.9)
		var h: float = host.get("sim_hour")
		if h > 11.0 and h < 13.6:
			host.call("toast", "It is ready", "Once, with a ladle, on the rim. In the next room somebody strikes a cloud of bronze, and nine hundred and eighty-eight people put down what they are doing.", 7.0)
		else:
			host.call("toast", "It is not ready", "Sixteen heads have come round, and then, one after another, gone back.\n\nEverybody in the room knows who that was.", 7.0)
		return true, {"sub": "A small sound", "reach": 2.0, "toward": rim})
	# the eighth's tinderbox
	var f: Transform3D = side(337.5) * Transform3D(Basis(Vector3.UP, 0.35), BOX)
	var lid := Kit.new()
	lid.bx("m.brass", -0.087, 0.0, 0.0, 0.087, 0.014, 0.114, 0.004)
	lid.push(lid.at(Vector3(0, 0.014, 0.057)))
	P.wheel(lid, 0.040, {"key": "m.gilt", "d": 0.0025, "glass": false, "lobes": false})
	lid.pop()
	var hinge := f * Transform3D(Basis.IDENTITY, Vector3(0, 0.040, -0.057))
	var cover: Node3D = z.mover("Tinderbox", lid, hinge)
	var open := [0.0, 0.0]      # (how far; how long yet)
	z.use(A.call(337.5, Vector3(0.75, 1.3, 2.35)), "Lift the lid", func(_c: Dictionary) -> bool:
		open[1] = 7.0
		host.call("sound", "latch", at.call(f.origin), 0.4)
		host.call("toast", "New", "A flint that has never been struck, a steel without a scratch, tinder as dry as paper. The tinder is changed every spring.\n\nThe lid goes down again without a sound. Somebody oils the hinge.", 8.0)
		return true, {"sub": "Brass, and polished", "reach": 1.9, "toward": f.origin})
	z.tick(func(dt: float) -> void:
		if open[1] <= 0.0 and open[0] <= 0.0:
			return
		open[1] = maxf(0.0, float(open[1]) - dt)
		open[0] = move_toward(float(open[0]), 1.0 if float(open[1]) > 0.0 else 0.0, dt * 1.4)
		cover.transform = hinge * Transform3D(Basis(Vector3.RIGHT, -1.95 * smoothstep(0.0, 1.0, float(open[0]))), Vector3.ZERO))
	# nobody leaves with nothing
	var been := [false]
	z.snare(Vector3.ZERO, 6.4, func() -> void: been[0] = true, {"again": true})
	var bun := func() -> void:
		host.call("set_flag", "kit_bun")
		host.call("give", "bun", 1)
		host.call("sound", "cloth", at.call(Vector3(0, 1, 0)), 0.3)
		if still(host):
			host.call("toast", "A bun", "It is cold today, and there is no telling who put it in one's hand. Everybody is looking at something else.", 7.0)
		else:
			host.call("toast", "A bun", "It is warm, and it is in one's hand, and nobody is near enough to have put it there.\n\nIt is not one of theirs. *Those are better,* says a cook, to a pot.", 8.0)
	for q: Array in [[Vector3(-10.0, 0, 0), Vector3(1.1, 1.6, 1.6)], [Vector3(0, 0, 10.2), Vector3(1.2, 1.6, 1.0)], [Vector3(0, 0, -10.2), Vector3(1.2, 1.6, 1.0)]]:
		z.snare(q[0], q[1], bun, {"again": true, "when": func() -> bool: return been[0] and not bool(host.call("has", "kit_bun"))})


# ------------------------------------------------------------------ who works here, and what is kept
static func places() -> Array:
	var cook: Array = []
	for j in 7:
		var az := 22.5 + 45.0 * j
		for e: float in [-1.0, 1.0]:
			var p := side(az) * Vector3(e * 0.52, 0.0, 2.16)
			cook.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), az])
	for a: float in [150.0, 330.0]:
		var p := side(a, 2.16) * Vector3.ZERO
		cook.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), fposmod(a + 180.0, 360.0)])
	var eat: Array = []
	for j in 6:
		var a := TAU * j / 6.0 + 0.35
		eat.append([snappedf(cos(a) * 2.12, 0.001), 0.0, snappedf(sin(a) * 2.12, 0.001), snappedf(fposmod(rad_to_deg(atan2(-cos(a), sin(a))), 360.0), 0.1)])
	var clean: Array = []
	for q: Array in [[0, -0.6], [0, 0.6], [1, -0.6], [1, 0.6], [2, -0.6], [2, 0.6], [3, 0.0], [4, 0.0]]:
		clean.append([snappedf(SA.x + BAY * (float(q[0]) + 0.5) + float(q[1]), 0.001), 0.0, -20.62, 0.0])
	return [
		{"id": "kit.cook", "room": "kit.round", "name": "At one of the seven", "acts": ["WORK"], "work": "cook", "pose": "stand", "h": 0.0, "at": cook},
		{"id": "kit.eat", "room": "kit.round", "name": "Round the stone: cooks eat standing", "acts": ["EAT"], "work": "", "pose": "stand", "h": 0.0, "at": eat},
		{"id": "kit.bake", "room": "kit.bake", "name": "The bakery", "acts": ["WORK"], "work": "cook", "pose": "stand", "h": 0.0, "at": [[-1.7, 0.0, 11.72, 180.0], [0.4, 0.0, 11.72, 180.0], [2.0, 0.0, 11.72, 180.0], [-2.25, 0.0, 13.72, 180.0], [2.25, 0.0, 13.72, 180.0]]},
		{"id": "kit.clean", "room": "kit.scull", "name": "At a basin", "acts": ["WORK"], "work": "clean", "pose": "stand", "h": 0.0, "at": clean},
		{"id": "kit.out", "room": "kit.hatch", "name": "At the hatch", "acts": ["WORK"], "work": "carry", "pose": "stand", "h": 0.0, "at": [[-10.95, 0.0, -2.6, 270.0], [-10.95, 0.0, 3.0, 270.0], [-10.85, 0.0, -4.6, 90.0]]},
		{"id": "kit.in", "room": "kit.scull", "name": "What the hoist has brought", "acts": ["WORK"], "work": "carry", "pose": "stand", "h": 0.0, "at": [[-6.9, 0.0, -14.6, 180.0], [-5.2, 0.0, -11.9, 135.0], [5.6, 0.0, -14.6, 90.0]]},
	]


static func stores() -> Array:
	var out: Array = [
		{"id": "kit.barley", "room": "kit.scull", "kind": "sack", "good": "barley", "kg": 975.0, "m3": 1.56, "p": [-6.52, 0.0, -11.64], "n": 13},
		{"id": "kit.roast", "room": "kit.round", "kind": "sack", "good": "barley", "kg": 225.0, "m3": 0.36, "p": [-1.6, 0.0, 6.9], "n": 3},
		{"id": "kit.flour", "room": "kit.bake", "kind": "sack", "good": "tsampa", "kg": 405.0, "m3": 0.81, "p": [-8.3, 0.0, 15.8], "n": 9},
		{"id": "kit.jar", "room": "kit.scull", "kind": "jar", "good": "tsampa", "kg": 195.0, "m3": 0.39, "p": [6.05, 0.0, -10.95], "n": 2},
		{"id": "kit.salt", "room": "kit.scull", "kind": "jar", "good": "salt", "kg": 120.0, "m3": 0.11, "p": [6.9, 0.0, -11.05], "n": 1},
		{"id": "kit.butter", "room": "kit.scull", "kind": "shelf", "good": "butter", "kg": 150.0, "m3": 0.17, "p": [7.35, 1.0, -12.75], "n": 18},
		{"id": "kit.tea", "room": "kit.round", "kind": "shelf", "good": "tea_bricks", "kg": 42.0, "m3": 0.05, "p": [-5.9, 1.84, 5.9], "n": 21},
		{"id": "kit.roots", "room": "kit.round", "kind": "basket", "good": "vegetables", "kg": 110.0, "m3": 0.20, "p": [4.4, 0.0, -5.4], "n": 3},
		{"id": "kit.larder", "room": "kit.scull", "kind": "basket", "good": "vegetables", "kg": 190.0, "m3": 0.36, "p": [5.9, 0.0, -19.0], "n": 17},
		{"id": "kit.wood", "room": "kit.round", "kind": "stack", "good": "fuelwood", "kg": 560.0, "m3": 1.25, "p": [5.5, 0.0, 5.5], "n": 1},
		{"id": "kit.wood2", "room": "kit.bake", "kind": "stack", "good": "fuelwood", "kg": 125.0, "m3": 0.28, "p": [0.0, 0.0, 16.15], "n": 1},
		{"id": "kit.kettle", "room": "kit.round", "kind": "kettle", "good": "butter_tea", "kg": 290.0, "m3": 0.29, "p": [-6.9, 0.74, 2.9], "n": 1},
		{"id": "kit.churns", "room": "kit.round", "kind": "churn", "good": "butter_tea", "kg": 180.0, "m3": 0.18, "p": [-5.9, 0.1, 5.9], "n": 6},
	]
	return out
